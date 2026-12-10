-- Application functions must exist before tables whose CHECK constraints call them.
-- Function bodies are not validated at creation time here; tables are created later.
SET check_function_bodies = false;

CREATE FUNCTION cp12.actor() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$ SELECT nullif(current_setting('project1.actor_id',true),'')::uuid $$;


--
-- Name: complete(uuid, uuid, text); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.complete(k uuid, a uuid, market_proof text) RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public', 'cp12'
    AS $$
DECLARE o record;
BEGIN
 SELECT * INTO o FROM cp12.operations WHERE operation_id=k FOR UPDATE;
 IF NOT FOUND OR o.owner_id IS DISTINCT FROM cp12.actor() OR o.assessment_id<>a THEN RAISE EXCEPTION 'DISCARD_OWNER_OR_KEY_MISMATCH'; END IF;
 IF market_proof IS NULL OR market_proof IS DISTINCT FROM cp12.proof('COMPLETE',k,a,o.owner_id) THEN RAISE EXCEPTION 'DISCARD_HANDOFF_INVALID'; END IF;
 IF o.m2_id IS NOT NULL AND (EXISTS(SELECT FROM public.m2_assessments WHERE id=o.m2_id) OR EXISTS(SELECT FROM public.m2_assessment_links WHERE m2_assessment_id=o.m2_id) OR EXISTS(SELECT FROM public.m2_answer_revisions WHERE assessment_id=o.m2_id)) THEN RAISE EXCEPTION 'DISCARD_DSS_POSTCONDITION'; END IF;
 UPDATE cp12.operations SET phase='COMPLETE',completed_at=coalesce(completed_at,clock_timestamp()) WHERE operation_id=k;
 RETURN 'COMPLETE';
END $$;


--
-- Name: gate_key(); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.gate_key() RETURNS bigint
    LANGUAGE sql IMMUTABLE PARALLEL SAFE
    AS $$ SELECT hashtextextended('cp12.write-gate/1', 12) $$;


--
-- Name: inspect(uuid); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.inspect(a uuid) RETURNS uuid
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public', 'cp12'
    AS $_$
DECLARE l record; m record; t record; n bigint; mid uuid; needles text[]; filter text;
BEGIN
 IF NOT EXISTS(SELECT FROM cp12.handoff_key) THEN RAISE EXCEPTION 'DISCARD_HANDOFF_NOT_PROVISIONED'; END IF;
 IF NOT EXISTS(SELECT FROM cp12.target_reviews WHERE assessment_id=a AND owner_id=cp12.actor()) THEN RAISE EXCEPTION 'DISCARD_TARGET_RETENTION_UNVERIFIED'; END IF;
 IF NOT EXISTS(SELECT FROM cp12.policy WHERE approved AND external_references_verified AND length(btrim(receipt))>0) THEN RAISE EXCEPTION 'DISCARD_RETENTION_OR_EXTERNAL_REFS_UNVERIFIED'; END IF;
 SELECT * INTO l FROM public.m2_assessment_links WHERE marketplace_assessment_id=a AND revoked_at IS NULL;
 IF NOT FOUND THEN
   IF EXISTS(SELECT FROM public.m2_assessment_links WHERE marketplace_assessment_id=a) THEN RAISE EXCEPTION 'DISCARD_HISTORICAL_LINK_PROTECTED'; END IF;
 ELSE
   IF l.user_id IS DISTINCT FROM cp12.actor() THEN RAISE EXCEPTION 'DISCARD_OWNER_MISMATCH'; END IF;
   SELECT * INTO m FROM public.m2_assessments WHERE id=l.m2_assessment_id;
   IF NOT FOUND OR m.owner_user_id IS DISTINCT FROM cp12.actor() THEN RAISE EXCEPTION 'DISCARD_M2_OWNER_MISMATCH'; END IF;
   IF m.confirmed_revision IS NOT NULL THEN RAISE EXCEPTION 'DISCARD_ALREADY_CONFIRMED'; END IF;
   IF (SELECT count(*) FROM public.m2_assessment_links WHERE m2_assessment_id=m.id)<>1 THEN RAISE EXCEPTION 'DISCARD_SHARED_OR_HISTORICAL_LINK'; END IF;
   mid:=m.id;
 END IF;
 SELECT array_agg('%'||ref::text||'%') INTO needles FROM (
   SELECT a ref UNION SELECT mid WHERE mid IS NOT NULL
   UNION SELECT id FROM public.m2_answer_revisions WHERE assessment_id=mid
   UNION SELECT projection_id FROM public.assessment_workflow_projection WHERE assessment_id=mid
   UNION SELECT link_id FROM public.m2_assessment_links WHERE m2_assessment_id=mid) refs;
 FOR t IN SELECT n.nspname,c.relname FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname NOT IN ('pg_catalog','information_schema','cp12') AND n.nspname NOT LIKE 'pg_%' AND c.relkind IN ('r','p') LOOP
   IF NOT EXISTS(SELECT FROM cp12.guarded_relations WHERE relation_oid=to_regclass(format('%I.%I',t.nspname,t.relname))) THEN RAISE EXCEPTION 'DISCARD_SCHEMA_INVENTORY_CHANGED'; END IF;
   filter:='true';
   IF t.nspname='public' THEN
     IF t.relname='m2_assessments' THEN filter:='r.id IS DISTINCT FROM $2';
     ELSIF t.relname=ANY(ARRAY['m2_answer_revisions','assessment_workflow_projection']) THEN filter:='r.assessment_id IS DISTINCT FROM $2';
     ELSIF t.relname='m2_assessment_links' THEN filter:='r.m2_assessment_id IS DISTINCT FROM $2'; END IF;
   END IF;
   EXECUTE format('SELECT count(*) FROM %I.%I r WHERE (%s) AND lower(to_jsonb(r)::text) LIKE ANY($1)',t.nspname,t.relname,filter) INTO n USING needles,mid;
   IF n>0 THEN RAISE EXCEPTION 'DISCARD_PROTECTED_OR_UNKNOWN_REFERENCE'; END IF;
 END LOOP;
 RETURN mid;
END $_$;


--
-- Name: market_barrier(); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.market_barrier() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public', 'cp12'
    AS $$
DECLARE v text; o record;
BEGIN
 FOR v IN SELECT DISTINCT x[1] FROM regexp_matches(lower(coalesce(to_jsonb(OLD)::text,'')||coalesce(to_jsonb(NEW)::text,'')),'([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})','g') x ORDER BY 1 LOOP
  PERFORM pg_advisory_xact_lock(hashtextextended(v,12));
  SELECT * INTO o FROM cp12.operations WHERE assessment_id=v::uuid;
  IF FOUND AND NOT coalesce(o.cleanup_xid=pg_current_xact_id_if_assigned(),false) THEN RAISE EXCEPTION 'DISCARD_IN_PROGRESS'; END IF;
 END LOOP;
 IF TG_TABLE_SCHEMA='public' AND TG_TABLE_NAME='assessment' AND TG_OP='DELETE' THEN
  IF NOT EXISTS(SELECT FROM cp12.operations WHERE assessment_id=OLD.assessment_id AND cleanup_xid=pg_current_xact_id_if_assigned()) THEN RAISE EXCEPTION 'DISCARD_COORDINATOR_REQUIRED'; END IF;
 END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END $$;


--
-- Name: proof(text, uuid, uuid, uuid); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.proof(stage text, k uuid, a uuid, actor uuid) RETURNS text
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'cp12'
    AS $$
 SELECT encode(public.hmac(convert_to(stage||':'||k::text||':'||a::text||':'||actor::text,'UTF8'),secret,'sha256'),'hex') FROM cp12.handoff_key
$$;


--
-- Name: remove_draft(uuid, uuid, text); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.remove_draft(k uuid, a uuid, market_proof text) RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public', 'cp12'
    AS $$
DECLARE mid uuid; o record; v text; t record;
BEGIN
 PERFORM pg_advisory_xact_lock(hashtextextended(a::text,12));
 SELECT * INTO o FROM cp12.operations WHERE operation_id=k FOR UPDATE;
 IF FOUND THEN
   IF o.assessment_id<>a OR o.owner_id IS DISTINCT FROM cp12.actor() THEN RAISE EXCEPTION 'DISCARD_OWNER_OR_KEY_MISMATCH'; END IF;
   IF o.phase IN ('DSS_REMOVED','COMPLETE') THEN RETURN cp12.proof('DSS_REMOVED',k,a,o.owner_id); END IF;
 END IF;
 IF market_proof IS NULL OR market_proof IS DISTINCT FROM cp12.proof('PREPARED',k,a,cp12.actor()) THEN RAISE EXCEPTION 'DISCARD_HANDOFF_INVALID'; END IF;
 -- Hold a short table write barrier while scanning semantic child-ID refs.
 -- Lock timeouts roll back this Dss transaction and preserve recoverable intent.
 PERFORM set_config('lock_timeout','3s',true);
 FOR t IN SELECT n.nspname,c.relname FROM cp12.guarded_relations g JOIN pg_class c ON c.oid=g.relation_oid JOIN pg_namespace n ON n.oid=c.relnamespace ORDER BY n.nspname,c.relname LOOP
  EXECUTE format('LOCK TABLE %I.%I IN SHARE ROW EXCLUSIVE MODE',t.nspname,t.relname);
 END LOOP;
 mid:=cp12.inspect(a);
 IF mid IS NOT NULL THEN PERFORM pg_advisory_xact_lock(hashtextextended(mid::text,12)); PERFORM 1 FROM public.m2_assessments WHERE id=mid FOR UPDATE; mid:=cp12.inspect(a); END IF;
 INSERT INTO cp12.operations(operation_id,assessment_id,owner_id,m2_id,phase,policy_receipt)
 SELECT k,a,cp12.actor(),mid,'PREPARED',receipt FROM cp12.policy ON CONFLICT(operation_id) DO NOTHING;
 UPDATE cp12.operations SET cleanup_xid=pg_current_xact_id() WHERE operation_id=k;
 PERFORM set_config('cp12.operation',k::text,true);
 IF mid IS NOT NULL THEN
   DELETE FROM public.assessment_workflow_projection WHERE assessment_id=mid;
   DELETE FROM public.m2_answer_revisions WHERE assessment_id=mid;
   DELETE FROM public.m2_assessment_links WHERE m2_assessment_id=mid AND marketplace_assessment_id=a AND user_id=cp12.actor();
   DELETE FROM public.m2_assessments WHERE id=mid AND owner_user_id=cp12.actor();
 END IF;
 UPDATE cp12.operations SET phase='DSS_REMOVED' WHERE operation_id=k;
 RETURN cp12.proof('DSS_REMOVED',k,a,cp12.actor());
END $$;


--
-- Name: reserve(uuid, uuid, text); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.reserve(k uuid, a uuid, market_proof text) RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public', 'cp12'
    AS $$
DECLARE mid uuid; o record;
BEGIN
 PERFORM pg_advisory_xact_lock(hashtextextended(a::text,12));
 SELECT * INTO o FROM cp12.operations WHERE operation_id=k FOR UPDATE;
 IF FOUND THEN
   IF o.assessment_id<>a OR o.owner_id IS DISTINCT FROM cp12.actor() THEN RAISE EXCEPTION 'DISCARD_OWNER_OR_KEY_MISMATCH'; END IF;
   RETURN o.phase;
 END IF;
 IF market_proof IS NULL OR market_proof IS DISTINCT FROM cp12.proof('PREPARED',k,a,cp12.actor()) THEN RAISE EXCEPTION 'DISCARD_HANDOFF_INVALID'; END IF;
 mid:=cp12.inspect(a);
 IF mid IS NOT NULL THEN
  PERFORM pg_advisory_xact_lock(hashtextextended(mid::text,12));
  PERFORM 1 FROM public.m2_assessments WHERE id=mid FOR UPDATE;
  mid:=cp12.inspect(a);
 END IF;
 INSERT INTO cp12.operations(operation_id,assessment_id,owner_id,m2_id,phase,policy_receipt)
 SELECT k,a,cp12.actor(),mid,'PREPARED',receipt FROM cp12.policy;
 RETURN 'PREPARED';
END $$;


--
-- Name: write_barrier(); Type: FUNCTION; Schema: cp12; Owner: -
--

CREATE FUNCTION cp12.write_barrier() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public', 'cp12'
    AS $$
DECLARE v text; data text; o record;
BEGIN
 data:=lower(coalesce(to_jsonb(OLD)::text,'')||coalesce(to_jsonb(NEW)::text,''));
 FOR v IN SELECT DISTINCT x[1] FROM regexp_matches(data,'([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})','g') x ORDER BY 1 LOOP
  PERFORM pg_advisory_xact_lock(hashtextextended(v,12));
  SELECT * INTO o FROM cp12.operations WHERE (m2_id=v::uuid OR assessment_id=v::uuid) AND phase IN ('PREPARED','DSS_REMOVED','COMPLETE') LIMIT 1;
  IF FOUND AND NOT coalesce(o.phase='PREPARED' AND o.cleanup_xid=pg_current_xact_id_if_assigned(),false) THEN RAISE EXCEPTION 'DISCARD_IN_PROGRESS'; END IF;
 END LOOP;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END $$;


--
-- Name: levels_to_num(text); Type: FUNCTION; Schema: popfeat; Owner: -
--

CREATE FUNCTION popfeat.levels_to_num(raw text) RETURNS numeric
    LANGUAGE sql IMMUTABLE PARALLEL SAFE
    AS $$
    SELECT CASE WHEN MAX(t.v) IS NULL THEN NULL
                ELSE LEAST(GREATEST(MAX(t.v), 1), 150) END
    FROM (SELECT ((regexp_matches(raw, '([0-9]+([.][0-9]+)?)', 'g'))[1])::numeric AS v) t
$$;


--
-- Name: rd_immutable_record(); Type: FUNCTION; Schema: project1; Owner: -
--

CREATE FUNCTION project1.rd_immutable_record() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    RAISE EXCEPTION 'routing design lifecycle history is append-only';
END $$;


--
-- Name: bdj_consumption_owner_guard(); Type: FUNCTION; Schema: project1_ai; Owner: -
--

CREATE FUNCTION project1_ai.bdj_consumption_owner_guard() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
    actual_owner  uuid;
    row_expires   timestamptz;
    legacy_spent  timestamptz;
BEGIN
    SELECT m.owner_user_id, a.expires_at, a.consumed_at
      INTO actual_owner, row_expires, legacy_spent
      FROM project1_ai.bdj_real_data_authorizations a
      JOIN public.m2_assessments m ON m.id = a.assessment_id
     WHERE a.id = NEW.authorization_id;

    IF actual_owner IS NULL THEN
        RAISE EXCEPTION 'BDJ_AUTHORIZATION_OWNER_UNRESOLVED'
            USING ERRCODE = '42501';
    END IF;

    IF actual_owner <> NEW.owner_user_id THEN
        RAISE EXCEPTION 'BDJ_AUTHORIZATION_NOT_OWNED_BY_ACTOR'
            USING ERRCODE = '42501';
    END IF;

    -- Expiry is checked here, not only in load(), because this is the only
    -- place that shares a transaction with the attempt reservation.
    --
    -- clock_timestamp(), not now(): now() is the TRANSACTION START time, so a
    -- long-running transaction would compare expiry against a timestamp from
    -- before the row expired and accept it. clock_timestamp() is the actual
    -- wall clock at the moment of the insert.
    IF row_expires IS NULL OR row_expires <= clock_timestamp() THEN
        RAISE EXCEPTION 'BDJ_AUTHORIZATION_EXPIRED'
            USING ERRCODE = '42501';
    END IF;

    -- A row spent before mechanism B existed must not be spendable again
    -- through the new table: that would be a second use of one authorization.
    IF legacy_spent IS NOT NULL THEN
        RAISE EXCEPTION 'BDJ_AUTHORIZATION_ALREADY_CONSUMED'
            USING ERRCODE = '23505';
    END IF;

    RETURN NEW;
END
$$;


--
-- Name: bdj_real_auth_guard(); Type: FUNCTION; Schema: project1_ai; Owner: -
--

CREATE FUNCTION project1_ai.bdj_real_auth_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NEW.assessment_id IS DISTINCT FROM OLD.assessment_id
     OR NEW.assessment_revision IS DISTINCT FROM OLD.assessment_revision
     OR NEW.source_fingerprint IS DISTINCT FROM OLD.source_fingerprint
     OR NEW.ruleset_version IS DISTINCT FROM OLD.ruleset_version
     OR NEW.rules_sha256 IS DISTINCT FROM OLD.rules_sha256
     OR NEW.prompt_sha256 IS DISTINCT FROM OLD.prompt_sha256
     OR NEW.expires_at IS DISTINCT FROM OLD.expires_at THEN
    RAISE EXCEPTION 'Authorisation binding is immutable; issue a new authorisation'
      USING ERRCODE='55000';
  END IF;
  RETURN NEW;
END $$;


--
-- Name: deny_mutation(); Type: FUNCTION; Schema: project1_ai; Owner: -
--

CREATE FUNCTION project1_ai.deny_mutation() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$ BEGIN
  RAISE EXCEPTION 'Workflow history is append-only';
END $$;


--
-- Name: deny_mutation_qg_explanation(); Type: FUNCTION; Schema: project1_ai; Owner: -
--

CREATE FUNCTION project1_ai.deny_mutation_qg_explanation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    RAISE EXCEPTION
        'QG_EXPLANATION_AUDIT_IS_APPEND_ONLY: % on % is refused; record a new row instead',
        TG_OP, TG_TABLE_NAME
        USING ERRCODE = 'restrict_violation';
END;
$$;


--
-- Name: cp13b_additional_finding_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cp13b_additional_finding_guard() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog', 'public'
    AS $_$
BEGIN
 IF NEW.objective_id ~ '^AO0[4-7]$' AND NOT EXISTS (
   SELECT 1 FROM public.m2_business_contexts c,
   LATERAL jsonb_array_elements(c.packet_json->'deterministic_findings') f
   WHERE c.context_id=NEW.context_id AND c.assessment_id=NEW.assessment_id
     AND f->>'id'=NEW.finding_key AND f->>'map'=NEW.objective_id
 ) THEN RAISE EXCEPTION 'Additional approval requires its confirmed finding' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $_$;


--
-- Name: cp13b_restored_authority_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cp13b_restored_authority_guard() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE actor uuid;
BEGIN
 IF TG_OP='UPDATE' THEN
  IF (to_jsonb(NEW)-'consumed_at'-'revoked_at'-'consumed_candidate_id') IS DISTINCT FROM
     (to_jsonb(OLD)-'consumed_at'-'revoked_at'-'consumed_candidate_id') THEN
   RAISE EXCEPTION 'Restored approval binding is immutable' USING ERRCODE='55000';
  END IF;
  RETURN NEW;
 END IF;
 IF NEW.restored_decision_id IS NULL THEN RETURN NEW; END IF;
 IF TG_TABLE_NAME='m2_qg_v7_execution_consents' THEN actor:=NEW.owner_user_id;
 ELSE actor:=NEW.issued_by; END IF;
 IF NOT EXISTS (
  SELECT 1 FROM public.m2_restored_v3_justification_decisions d
  WHERE d.decision_id=NEW.restored_decision_id AND d.assessment_id=NEW.assessment_id
    AND d.objective_id=NEW.objective_id AND d.decision='APPROVED' AND d.decided_by=actor
    AND NOT EXISTS (SELECT 1 FROM public.m2_restored_v3_justification_decisions newer
      WHERE newer.assessment_id=d.assessment_id AND newer.objective_id=d.objective_id
        AND newer.decided_at>d.decided_at)
 ) THEN RAISE EXCEPTION 'Restored approval is not current or belongs to another scope' USING ERRCODE='23514'; END IF;
 IF TG_TABLE_NAME='m2_qg_authorizations' THEN
  IF NOT EXISTS (SELECT 1 FROM public.m2_qg_v7_execution_consents g
    WHERE g.consent_id=NEW.v7_consent_id AND g.restored_decision_id=NEW.restored_decision_id
      AND g.consent_block->>'contract_version'=NEW.consent_version)
  THEN RAISE EXCEPTION 'Restored approval does not match consent' USING ERRCODE='23514'; END IF;
 END IF;
 RETURN NEW;
END $$;


--
-- Name: cq_actor_is_participant(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_actor_is_participant(cid uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.cq_participants p
     WHERE p.campaign_id = cid
       AND p.respondent_user_id::text = current_setting('project1.actor_id', true)
  )
$$;


--
-- Name: cq_assessment_owned_by_actor(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_assessment_owned_by_actor(aid uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.m2_assessments a
     WHERE a.id = aid
       AND a.owner_user_id::text = current_setting('project1.actor_id', true)
  )
$$;


--
-- Name: cq_campaign_owned_by_actor(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_campaign_owned_by_actor(cid uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.cq_campaigns c
     WHERE c.id = cid
       AND c.owner_user_id::text = current_setting('project1.actor_id', true)
  )
$$;


--
-- Name: cq_collection_closed(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_collection_closed(p_campaign_id uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.cq_collection_state
         WHERE campaign_id = p_campaign_id
           AND lifecycle_state = 'ENDED')
$$;


--
-- Name: cq_immutable_record(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_immutable_record() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN RAISE EXCEPTION 'Versioned CQ records are append-only' USING ERRCODE='55000'; END $$;


--
-- Name: cq_is_synthetic_campaign(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_is_synthetic_campaign(cid uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
 SELECT EXISTS(SELECT 1 FROM public.cq_synthetic_import_records
 WHERE table_name='cq_campaigns' AND record_key->>'id'=cid::text);
$$;


--
-- Name: cq_participant_campaign_release(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_participant_campaign_release(cid uuid) RETURNS uuid
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
  SELECT c.release_id
    FROM public.cq_campaigns c
   WHERE c.id = cid
     AND EXISTS (SELECT 1 FROM public.cq_participants x
                  WHERE x.campaign_id = cid
                    AND x.respondent_user_id::text = current_setting('project1.actor_id', true))
$$;


--
-- Name: cq_publication_manifest_owned(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_publication_manifest_owned(m jsonb) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.m2_assessments a
     WHERE a.id::text = (m -> 'assignment' ->> 'assessment_id')
       AND a.owner_user_id::text = current_setting('project1.actor_id', true)
  )
$$;


--
-- Name: cq_publication_release_owned(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_publication_release_owned(r uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.cq_manifest_releases x
      JOIN public.m2_assessments a
        ON a.id::text = (x.manifest_json -> 'assignment' ->> 'assessment_id')
     WHERE x.id = r
       AND a.owner_user_id::text = current_setting('project1.actor_id', true)
  )
$$;


--
-- Name: cq_release_authority_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_release_authority_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM public.cq_campaigns c JOIN public.cq_manifest_releases r ON r.id=c.release_id
  WHERE c.id=NEW.campaign_id AND c.release_id=NEW.release_id AND c.assessment_id=NEW.assessment_id
  AND c.owner_user_id=NEW.owner_user_id AND NEW.owner_user_id=public.project1_actor()
  AND r.manifest_hash=NEW.manifest_hash AND (
   r.source_class='ADOPTED' OR (
    r.source_class='SYNTHETIC_FIXTURE' AND NEW.scope='FIELDING'
    AND NEW.policy_json->>'version'='CQ_BOUNDED_HUMAN_DEVELOPMENT_PRETEST/1'
    AND NEW.policy_json->>'development_only'='true'
    AND NEW.policy_json->>'production_fielding_authorized'='false'
    AND NEW.policy_json->>'research_mode'='COGNITIVE_PRETEST'
    AND NEW.policy_json->>'campaign_id'=NEW.campaign_id::text
    AND NEW.policy_json->>'owner_user_id'=NEW.owner_user_id::text
    AND NEW.policy_json->>'release_id'=NEW.release_id::text
    AND NEW.policy_json->>'manifest_hash'=NEW.manifest_hash
    AND NEW.policy_json->>'synthetic_instrument_run_id'=r.manifest_json#>>'{synthetic_test,run_id}'
    AND jsonb_typeof(NEW.policy_json->'respondent_user_ids')='array'
    AND jsonb_array_length(NEW.policy_json->'respondent_user_ids')=1
    AND EXISTS(SELECT 1 FROM public.users u
      WHERE u.user_id::text=NEW.policy_json#>>'{respondent_user_ids,0}'
        AND u.user_id<>NEW.owner_user_id AND u.account_status='active')
    AND (NEW.policy_json->>'expires_at')::timestamptz<=now()+interval '24 hours'
    AND (NEW.action='REVOKE' OR (NEW.policy_json->>'expires_at')::timestamptz>now())
    AND NEW.policy_json#>>'{consent_notice,human_development_pretest}'='true'
    AND NEW.policy_json#>>'{consent_notice,approval_state}'='APPROVED'
    AND NEW.policy_json#>>'{consent_notice,approved_for_scope}'='true'
    AND jsonb_typeof(NEW.policy_json#>'{consent_notice,disclosures}')='array'
    AND jsonb_array_length(NEW.policy_json#>'{consent_notice,disclosures}')>=6
   )))
 THEN RAISE EXCEPTION 'CQ_AUTHORITY_RELEASE_BINDING_INVALID'; END IF;
 RETURN NEW;
END $$;


--
-- Name: cq_session_respondent(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_session_respondent(sid uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
  SELECT EXISTS (
    SELECT 1
      FROM public.cq_sessions s
      JOIN public.cq_participants p
        ON p.campaign_id = s.campaign_id
       AND p.respondent_user_id = s.respondent_user_id
     WHERE s.id = sid
       AND s.respondent_user_id::text = current_setting('project1.actor_id', true)
  )
$$;


--
-- Name: cq_session_update_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_session_update_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF ROW(NEW.id,NEW.campaign_id,NEW.release_id,NEW.respondent_user_id,NEW.locale,NEW.created_at)
    IS DISTINCT FROM ROW(OLD.id,OLD.campaign_id,OLD.release_id,OLD.respondent_user_id,OLD.locale,OLD.created_at)
    OR NEW.revision!=OLD.revision+1
    OR (OLD.state!='ACTIVE' AND NEW.state NOT IN (OLD.state,'WITHDRAWN')) THEN
  RAISE EXCEPTION 'CQ identity is immutable and revision transitions are controlled' USING ERRCODE='55000';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: cq_source_bank_immutable_record(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_source_bank_immutable_record() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 RAISE EXCEPTION 'Versioned CQ source banks are append-only' USING ERRCODE='55000';
END $$;


--
-- Name: cq_synthetic_can_execute(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_synthetic_can_execute(sid uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
 SELECT EXISTS(SELECT 1 FROM public.cq_synthetic_cases x JOIN public.cq_synthetic_execution_grants g ON g.run_id=x.run_id
 WHERE x.session_id=sid AND x.session_id::text=current_setting('project1.synthetic_session_id',true)
 AND x.run_id::text=current_setting('project1.synthetic_run_id',true)
 AND g.developer_user_id::text=current_setting('project1.actor_id',true)
 AND NOT EXISTS(SELECT 1 FROM public.cq_synthetic_import_retirements z WHERE z.run_id=x.run_id));
$$;


--
-- Name: cq_synthetic_can_read(text, uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_synthetic_can_read(target_table text, target_id uuid) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
 SELECT EXISTS(SELECT 1 FROM public.cq_synthetic_import_records r
 JOIN public.cq_synthetic_preview_grants g ON g.run_id=r.run_id
 WHERE r.table_name=target_table AND r.record_key->>'id'=target_id::text
 AND g.developer_user_id::text=current_setting('project1.actor_id',true)
 AND NOT EXISTS(SELECT 1 FROM public.cq_synthetic_import_retirements x WHERE x.run_id=r.run_id));
$$;


--
-- Name: cq_synthetic_profile_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cq_synthetic_profile_guard() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
BEGIN
 IF (NEW.account_status<>'suspended' OR NEW.email_verified) AND
 (EXISTS(SELECT 1 FROM public.cq_synthetic_import_records WHERE table_name='users' AND record_key->>'user_id'=NEW.user_id::text)
 OR EXISTS(SELECT 1 FROM public.cq_sessions s JOIN public.cq_synthetic_cases x ON x.session_id=s.id WHERE s.respondent_user_id=NEW.user_id)) THEN
  RAISE EXCEPTION 'SYNTHETIC_PROFILE_NOT_LOGIN_ACCOUNT' USING ERRCODE='42501';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: ee01_source_binding_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ee01_source_binding_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE snap ee01_measurement_snapshots; BEGIN
 SELECT * INTO snap FROM ee01_measurement_snapshots WHERE id=NEW.snapshot_id;
 IF snap.id IS NULL OR NOT EXISTS(SELECT 1 FROM cq_sessions s WHERE s.id=NEW.session_id AND s.campaign_id=snap.campaign_id)
 OR (NEW.render_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM cq_render_events r WHERE r.id=NEW.render_id AND r.session_id=NEW.session_id AND r.slot_id=snap.slot_id))
 OR (NEW.answer_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM cq_answer_revisions a WHERE a.id=NEW.answer_id AND a.session_id=NEW.session_id AND a.slot_id=snap.slot_id))
 OR (NEW.rejected_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM cq_rejected_answer_events a WHERE a.id=NEW.rejected_id AND a.session_id=NEW.session_id AND a.slot_id=snap.slot_id)) THEN
  RAISE EXCEPTION 'EE01 source binding mismatch' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: fn_create_buffer(double precision, double precision, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_create_buffer(p_longitude double precision, p_latitude double precision, p_radius_meters integer DEFAULT 1000) RETURNS TABLE(center_point public.geometry, buffer_geom public.geometry, buffer_radius_meters integer, buffer_area_sqkm double precision)
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF p_longitude NOT BETWEEN -180 AND 180 THEN
        RAISE EXCEPTION 'Longitude must be between -180 and 180.';
    END IF;
    IF p_latitude NOT BETWEEN -90 AND 90 THEN
        RAISE EXCEPTION 'Latitude must be between -90 and 90.';
    END IF;
    IF p_radius_meters <= 0 THEN
        RAISE EXCEPTION 'Radius must be greater than zero.';
    END IF;

    RETURN QUERY
    WITH location AS (
        SELECT ST_SetSRID(ST_MakePoint(p_longitude, p_latitude), 4326) AS geom
    ),
    buffered AS (
        SELECT geom, ST_Buffer(geom::geography, p_radius_meters) AS buffer_geog
        FROM location
    )
    SELECT
        geom,
        ST_SetSRID(buffer_geog::geometry, 4326)::geometry(Polygon,4326),
        p_radius_meters,
        ROUND((ST_Area(buffer_geog) / 1000000.0)::numeric, 4)::double precision
    FROM buffered;
END;
$$;


--
-- Name: fn_get_complete_urban_analysis(public.geometry); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_get_complete_urban_analysis(p_buffer public.geometry) RETURNS TABLE(total_buildings bigint, building_coverage_percentage double precision, avg_building_compactness double precision, residential_building_count bigint, commercial_building_count bigint, industrial_building_count bigint, unclassified_building_count bigint, commercial_ratio double precision, fb_competitors_count bigint, foot_traffic_generators bigint, urban_density_level text)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_buffer_area_sqm DOUBLE PRECISION;
    v_min_lat DOUBLE PRECISION; v_max_lat DOUBLE PRECISION;
    v_min_lon DOUBLE PRECISION; v_max_lon DOUBLE PRECISION;
BEGIN
    IF p_buffer IS NULL THEN RAISE EXCEPTION 'Buffer cannot be NULL.'; END IF;
    IF NOT ST_IsValid(p_buffer) THEN RAISE EXCEPTION 'Invalid buffer geometry.'; END IF;
    IF ST_SRID(p_buffer) <> 4326 THEN RAISE EXCEPTION 'Buffer must use SRID 4326.'; END IF;

    v_buffer_area_sqm := ST_Area(p_buffer::geography);
    SELECT ST_YMin(p_buffer), ST_YMax(p_buffer), ST_XMin(p_buffer), ST_XMax(p_buffer)
      INTO v_min_lat, v_max_lat, v_min_lon, v_max_lon;

    RETURN QUERY
    WITH bbox_buildings AS (
        SELECT ctid AS row_id, area_in_meters, geom
        FROM open_buildings
        WHERE latitude BETWEEN v_min_lat - 0.01 AND v_max_lat + 0.01
          AND longitude BETWEEN v_min_lon - 0.01 AND v_max_lon + 0.01
    ),
    classified_google_buildings AS (
        SELECT
            ob.row_id,
            ob.area_in_meters,
            ob.geom,
            CASE
                WHEN osm.building IN ('residential','house','apartments','detached','terrace')
                     OR osm.landuse = 'residential' THEN 'Residential'
                WHEN osm.building IN ('commercial','retail','office','supermarket','hotel')
                     OR osm.shop IS NOT NULL
                     OR osm.amenity IN ('bank','marketplace') THEN 'Commercial'
                WHEN osm.building IN ('industrial','warehouse','manufactory')
                     OR osm.landuse = 'industrial' THEN 'Industrial'
                ELSE 'Unclassified'
            END AS building_usage
        FROM bbox_buildings ob
        LEFT JOIN planet_osm_polygon osm
          ON ST_Intersects(osm.way, ST_SetSRID(ob.geom, 4326))
        WHERE ST_Intersects(ST_SetSRID(ob.geom, 4326), p_buffer)
    ),
    building_stats AS (
        SELECT
            COUNT(*)::BIGINT AS total_count,
            COALESCE(SUM(area_in_meters), 0) AS total_area,
            COALESCE(AVG(4 * pi() * area_in_meters / NULLIF(POWER(ST_Perimeter(ST_SetSRID(geom,4326)::geography), 2), 0)), 0) AS avg_compactness,
            COUNT(CASE WHEN building_usage = 'Residential' THEN 1 END)::BIGINT AS res_count,
            COUNT(CASE WHEN building_usage = 'Commercial' THEN 1 END)::BIGINT AS comm_count,
            COUNT(CASE WHEN building_usage = 'Industrial' THEN 1 END)::BIGINT AS ind_count,
            COUNT(CASE WHEN building_usage = 'Unclassified' THEN 1 END)::BIGINT AS unclass_count
        FROM classified_google_buildings
    ),
    osm_poi_stats AS (
        SELECT
            COUNT(CASE WHEN amenity IN ('restaurant','cafe','fast_food','bar','pub','food_court') THEN 1 END)::BIGINT AS competitors,
            COUNT(CASE WHEN amenity IN ('university','college','school')
                            OR office IS NOT NULL
                            OR railway = 'station'
                            OR highway = 'bus_stop' THEN 1 END)::BIGINT AS generators
        FROM planet_osm_point
        WHERE ST_Intersects(way, p_buffer)
    )
    SELECT
        bs.total_count,
        ROUND((bs.total_area / NULLIF(v_buffer_area_sqm, 0))::numeric * 100, 2)::DOUBLE PRECISION AS building_coverage_percentage,
        ROUND(bs.avg_compactness::numeric, 4)::DOUBLE PRECISION,
        bs.res_count,
        bs.comm_count,
        bs.ind_count,
        bs.unclass_count,
        ROUND((bs.comm_count::numeric / NULLIF(bs.res_count + bs.comm_count + bs.ind_count, 0))::numeric * 100, 2)::DOUBLE PRECISION AS commercial_ratio,
        poi.competitors,
        poi.generators,
        CASE
            WHEN (bs.total_area / NULLIF(v_buffer_area_sqm, 0) * 100) < 10.0 THEN 'Low Density Suburban'
            WHEN (bs.total_area / NULLIF(v_buffer_area_sqm, 0) * 100) < 30.0 THEN 'Medium Density Urban'
            ELSE 'High Density Commercial/Downtown'
        END
    FROM building_stats bs
    CROSS JOIN osm_poi_stats poi;
END;
$$;


--
-- Name: fn_get_complete_urban_analysis(double precision, double precision, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_get_complete_urban_analysis(p_latitude double precision, p_longitude double precision, p_radius_meters integer DEFAULT 1000) RETURNS TABLE(total_buildings bigint, building_coverage_percentage double precision, avg_building_compactness double precision, residential_building_count bigint, commercial_building_count bigint, industrial_building_count bigint, unclassified_building_count bigint, commercial_ratio double precision, fb_competitors_count bigint, foot_traffic_generators bigint, urban_density_level text)
    LANGUAGE plpgsql
    AS $$
DECLARE v_buf GEOMETRY(Polygon,4326);
BEGIN
    SELECT buffer_geom INTO v_buf FROM fn_create_buffer(p_longitude, p_latitude, p_radius_meters);
    RETURN QUERY SELECT * FROM fn_get_complete_urban_analysis(v_buf);
END;
$$;


--
-- Name: fn_get_population_analysis(public.geometry); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_get_population_analysis(p_buffer public.geometry) RETURNS TABLE(estimated_population double precision, average_population double precision, minimum_population double precision, maximum_population double precision, populated_pixel_count bigint, buffer_area_sqkm double precision, population_density double precision, population_level text)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_area_sqkm DOUBLE PRECISION;
BEGIN
    IF p_buffer IS NULL THEN RAISE EXCEPTION 'Buffer cannot be NULL.'; END IF;
    IF NOT ST_IsValid(p_buffer) THEN RAISE EXCEPTION 'Invalid buffer geometry.'; END IF;
    IF ST_SRID(p_buffer) <> 4326 THEN RAISE EXCEPTION 'Buffer must use SRID 4326.'; END IF;

    v_area_sqkm := ST_Area(p_buffer::geography) / 1000000.0;

    RETURN QUERY
    WITH clipped_raster AS (
        SELECT ST_Clip(rast, p_buffer, TRUE) AS rast
        FROM worldpop_2025_constrained
        WHERE ST_Intersects(rast, p_buffer)
    ),
    stats AS (
        SELECT (ST_SummaryStatsAgg(rast,1,TRUE)).*
        FROM clipped_raster
    )
    SELECT
        COALESCE(sum,0),
        COALESCE(mean,0),
        COALESCE(min,0),
        COALESCE(max,0),
        COALESCE(count,0)::BIGINT,
        ROUND(v_area_sqkm::numeric,4)::DOUBLE PRECISION,
        ROUND((COALESCE(sum,0) / NULLIF(v_area_sqkm,0))::numeric, 2)::DOUBLE PRECISION,
        CASE
            WHEN COALESCE(sum,0) < 500 THEN 'Very Low'
            WHEN COALESCE(sum,0) < 2000 THEN 'Low'
            WHEN COALESCE(sum,0) < 5000 THEN 'Medium'
            WHEN COALESCE(sum,0) < 10000 THEN 'High'
            ELSE 'Very High'
        END
    FROM stats
    UNION ALL
    SELECT 0,0,0,0,0, ROUND(v_area_sqkm::numeric,4)::DOUBLE PRECISION, 0, 'Very Low'
    WHERE NOT EXISTS (SELECT 1 FROM stats);
END;
$$;


--
-- Name: fn_get_population_analysis(double precision, double precision, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_get_population_analysis(p_latitude double precision, p_longitude double precision, p_radius_meters integer DEFAULT 1000) RETURNS TABLE(est_population double precision, avg_population double precision, min_population double precision, max_population double precision, pixel_count bigint, area_sqkm double precision, density double precision, level text)
    LANGUAGE plpgsql
    AS $$
DECLARE v_buf GEOMETRY(Polygon,4326);
BEGIN
    SELECT b.buffer_geom INTO v_buf FROM fn_create_buffer(p_longitude, p_latitude, p_radius_meters) b;
    RETURN QUERY
        SELECT r.estimated_population, r.average_population, r.minimum_population,
               r.maximum_population, r.populated_pixel_count, r.buffer_area_sqkm,
               r.population_density, r.population_level
        FROM fn_get_population_analysis(v_buf) r;
END;
$$;


--
-- Name: fn_income_analysis(text, text, date); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_income_analysis(p_district text, p_state text DEFAULT NULL::text, p_date date DEFAULT NULL::date) RETURNS TABLE(district_name text, state_name text, analysis_date date, mean_income numeric, median_income numeric, income_gap numeric, income_gap_ratio numeric, purchasing_power text, income_level text, market_segment text, data_confidence text, data_recency_days integer)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_latest_date date;
    v_national_mean numeric(12,2);
    v_national_median numeric(12,2);
    v_mean numeric(12,2);
    v_median numeric(12,2);
    v_gap numeric(12,2);
    v_gap_ratio numeric(5,2);
    v_purchasing_power text;
    v_income_level text;
    v_market_segment text;
    v_confidence text;
    v_recency_days integer;
BEGIN
    IF p_date IS NULL THEN
        SELECT MAX(date) INTO v_latest_date
        FROM public.hh_income_district
        WHERE district = p_district
          AND (p_state IS NULL OR state = p_state);
        IF v_latest_date IS NULL THEN
            SELECT MAX(date) INTO v_latest_date FROM public.hh_income_district;
        END IF;
    ELSE
        v_latest_date := p_date;
    END IF;

    SELECT AVG(income_mean)::numeric(12,2), AVG(income_median)::numeric(12,2)
      INTO v_national_mean, v_national_median
      FROM public.hh_income_district WHERE date = v_latest_date;

    SELECT income_mean, income_median
      INTO v_mean, v_median
      FROM public.hh_income_district
      WHERE district = p_district
        AND (p_state IS NULL OR state = p_state)
        AND date = v_latest_date;

    IF v_mean IS NULL THEN
        v_mean := v_national_mean; v_median := v_national_median;
    END IF;

    v_gap := v_mean - v_median;
    v_gap_ratio := CASE WHEN v_median > 0 THEN ROUND((v_mean / v_median)::numeric, 2) ELSE 1.00 END;

    IF v_mean >= 8000 THEN v_purchasing_power := 'High';
    ELSIF v_mean >= 4500 THEN v_purchasing_power := 'Medium';
    ELSE v_purchasing_power := 'Low'; END IF;

    IF v_mean >= v_national_mean * 1.2 THEN v_income_level := 'Top 20%';
    ELSIF v_mean >= v_national_mean * 0.8 THEN v_income_level := 'Middle 60%';
    ELSE v_income_level := 'Bottom 20%'; END IF;

    IF v_mean >= 10000 THEN v_market_segment := 'Premium';
    ELSIF v_mean >= 5000 THEN v_market_segment := 'Mass';
    ELSE v_market_segment := 'Economy'; END IF;

    v_recency_days := (CURRENT_DATE - v_latest_date);
    IF v_recency_days <= 90 THEN v_confidence := 'Recent';
    ELSIF v_recency_days <= 365 THEN v_confidence := 'Moderate';
    ELSE v_confidence := 'Stale'; END IF;

    RETURN QUERY SELECT
        p_district, COALESCE(p_state, 'Unknown'), v_latest_date,
        v_mean, v_median, v_gap, v_gap_ratio,
        v_purchasing_power, v_income_level, v_market_segment,
        v_confidence, v_recency_days;
END;
$$;


--
-- Name: m2_bcb_freeze_definition(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_bcb_freeze_definition() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE inst uuid;
BEGIN
  IF TG_TABLE_NAME='m2_item_versions' THEN
    IF TG_OP='INSERT' THEN inst:=NEW.instrument_id; ELSE inst:=OLD.instrument_id; END IF;
  ELSE inst:=OLD.id; END IF;
  IF EXISTS(SELECT 1 FROM public.m2_assessments WHERE instrument_id=inst) THEN
    -- Instrument withdrawal may change approval_state; wording/codebooks stay immutable.
    IF TG_OP='UPDATE' AND TG_TABLE_NAME='m2_instrument_versions'
       AND to_jsonb(NEW)-'approval_state'=to_jsonb(OLD)-'approval_state' THEN RETURN NEW; END IF;
    RAISE EXCEPTION 'An in-use M2 definition is immutable; create a new instrument version' USING ERRCODE='55000';
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END $$;


--
-- Name: m2_bcb_initialize_status(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_bcb_initialize_status() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog', 'public'
    AS $$
BEGIN
  INSERT INTO public.m2_business_context_builds(confirmation_id,assessment_id,owner_user_id,assessment_revision,status)
    VALUES(NEW.id,NEW.assessment_id,NEW.actor_user_id,NEW.assessment_revision,'PENDING');
  RETURN NEW;
END $$;


--
-- Name: m2_bcb_reject_mutation(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_bcb_reject_mutation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF TG_OP='DELETE' AND TG_TABLE_SCHEMA='public' AND TG_TABLE_NAME IN ('m2_answer_revisions','assessment_workflow_projection')
 AND current_user=pg_get_userbyid((SELECT proowner FROM pg_proc WHERE oid='cp12.remove_draft(uuid,uuid,text)'::regprocedure))
 AND EXISTS(SELECT FROM cp12.operations WHERE operation_id::text=current_setting('cp12.operation',true) AND m2_id=OLD.assessment_id AND phase='PREPARED' AND cleanup_xid=pg_current_xact_id_if_assigned()) THEN RETURN OLD; END IF;
 RAISE EXCEPTION 'Versioned M2/BCB source records are append-only' USING ERRCODE='55000';
END $$;


--
-- Name: m2_bdj_admission_reject_mutation(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_bdj_admission_reject_mutation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  RAISE EXCEPTION 'Objective admissions are append-only' USING ERRCODE = '55000';
END $$;


--
-- Name: m2_bdj_proposal_source_binding(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_bdj_proposal_source_binding() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public', 'pg_temp'
    AS $$
DECLARE
  run_source text;
BEGIN
  IF NEW.run_id IS NULL THEN
    RETURN NEW;
  END IF;
  SELECT source_fingerprint INTO run_source
    FROM project1_ai.runs WHERE id = NEW.run_id;
  IF run_source IS NULL THEN
    -- The run FK will refuse this row; nothing to compare against here.
    RETURN NEW;
  END IF;
  IF btrim(NEW.source_fingerprint) <> run_source THEN
    RAISE EXCEPTION 'BDJ_PROPOSAL_SOURCE_MISMATCH'
      USING HINT = 'A proposal must be written against the source its run recorded.';
  END IF;
  RETURN NEW;
END $$;


--
-- Name: m2_phase3b_reject_mutation(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_phase3b_reject_mutation() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  RAISE EXCEPTION 'Table % is append-only', TG_TABLE_NAME USING ERRCODE = '55000';
END $$;


--
-- Name: m2_qg_active_question_one_live(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_active_question_one_live() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    live_id uuid;
BEGIN
    -- Serialise competing inserts for this objective across sessions. Transaction
    -- scoped: released on commit or rollback, so a refused insert holds no lock.
    PERFORM pg_advisory_xact_lock(
        hashtextextended(NEW.assessment_id::text || ':' || NEW.objective_id, 0));

    SELECT q.selection_id
      INTO live_id
      FROM public.m2_qg_active_question q
     WHERE q.assessment_id = NEW.assessment_id
       AND q.objective_id  = NEW.objective_id
       AND NOT EXISTS (SELECT 1
                         FROM public.m2_qg_active_question s
                        WHERE s.supersedes = q.selection_id)
     LIMIT 1;

    -- Allowed: no live selection, or this insert replaces exactly that one.
    IF live_id IS NOT NULL AND live_id IS DISTINCT FROM NEW.supersedes THEN
        RAISE EXCEPTION
            'QG_ACTIVE_QUESTION_EXISTS: objective % already has an active selected question %',
            NEW.objective_id, live_id
            USING ERRCODE = '23505',
                  HINT = 'Supersede the live selection explicitly, or withdraw it first.';
    END IF;

    RETURN NEW;
END
$$;


--
-- Name: m2_qg_authorization_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_authorization_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'QG authorizations cannot be deleted' USING ERRCODE = '55000';
  END IF;
  IF NEW.authorization_id IS DISTINCT FROM OLD.authorization_id
     OR NEW.assessment_id IS DISTINCT FROM OLD.assessment_id
     OR NEW.confirmation_id IS DISTINCT FROM OLD.confirmation_id
     OR NEW.assessment_revision IS DISTINCT FROM OLD.assessment_revision
     OR NEW.source_fingerprint IS DISTINCT FROM OLD.source_fingerprint
     OR NEW.context_id IS DISTINCT FROM OLD.context_id
     OR NEW.context_packet_hash IS DISTINCT FROM OLD.context_packet_hash
     OR NEW.objective_id IS DISTINCT FROM OLD.objective_id
     OR NEW.objective_admission_id IS DISTINCT FROM OLD.objective_admission_id
     OR NEW.measurement_id IS DISTINCT FROM OLD.measurement_id
     OR NEW.measurement_version IS DISTINCT FROM OLD.measurement_version
     OR NEW.prompt_version IS DISTINCT FROM OLD.prompt_version
     OR NEW.prompt_sha256 IS DISTINCT FROM OLD.prompt_sha256
     OR NEW.issued_at IS DISTINCT FROM OLD.issued_at
     OR NEW.expires_at IS DISTINCT FROM OLD.expires_at
     OR NEW.purpose IS DISTINCT FROM OLD.purpose
     OR NEW.scope IS DISTINCT FROM OLD.scope
     OR NEW.consent_version IS DISTINCT FROM OLD.consent_version
     OR NEW.consent_digest IS DISTINCT FROM OLD.consent_digest
     -- Added by 20261124_05. Without these a caller could re-point a live
     -- authorization at a different approval, which is the defect this
     -- migration exists to close.
     OR NEW.objective_decision_id IS DISTINCT FROM OLD.objective_decision_id
     OR NEW.objective_kind IS DISTINCT FROM OLD.objective_kind
     OR NEW.measurement_basis IS DISTINCT FROM OLD.measurement_basis THEN
    RAISE EXCEPTION 'QG authorization binding columns are immutable'
      USING ERRCODE = '55000';
  END IF;
  IF OLD.consumed_at IS NOT NULL THEN
    RAISE EXCEPTION 'QG authorization already consumed' USING ERRCODE = '55000';
  END IF;
  IF NEW.consumed_at IS NULL THEN
    RAISE EXCEPTION 'The only permitted update is consumption' USING ERRCODE = '55000';
  END IF;
  RETURN NEW;
END
$$;


--
-- Name: m2_qg_consent_consumption_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_consent_consumption_guard() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE
    grant_owner uuid;
    grant_scope varchar(64);
    grant_purpose varchar(64);
BEGIN
    IF TG_OP <> 'INSERT' THEN
        RAISE EXCEPTION 'QG consent consumptions are append-only'
            USING ERRCODE = '55000';
    END IF;

    SELECT owner_user_id, scope, purpose
      INTO grant_owner, grant_scope, grant_purpose
      FROM public.m2_qg_consent_grants
     WHERE consent_id = NEW.consent_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'QG consent % does not exist', NEW.consent_id
            USING ERRCODE = '23503';
    END IF;

    IF grant_owner IS DISTINCT FROM NEW.owner_user_id THEN
        RAISE EXCEPTION 'QG consent consumption owner does not own the grant'
            USING ERRCODE = '42501';
    END IF;

    RETURN NEW;
END
$$;


--
-- Name: m2_qg_consent_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_consent_guard() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE
    decided    varchar(20);
    decider    uuid;
    snap_rev   integer;
    snap_owner uuid;
    snap_digest varchar(120);
BEGIN
    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'QG consent grants cannot be deleted'
            USING ERRCODE = '55000';
    END IF;

    IF TG_OP = 'INSERT' THEN
        -- The authority must be a genuine approval by this owner, on this
        -- confirmation. Python derives the same facts, but a principal holding
        -- INSERT could bypass Python entirely, so the check is repeated here.
        SELECT d.decision, d.decided_by
          INTO decided, decider
          FROM public.m2_bdj_objective_decisions d
         WHERE d.decision_id = NEW.objective_decision_id
           AND d.confirmation_id = NEW.confirmation_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'QG consent names objective decision % which does not '
                            'belong to confirmation %',
                            NEW.objective_decision_id, NEW.confirmation_id
                USING ERRCODE = '23503';
        END IF;

        IF decided IS DISTINCT FROM 'APPROVED' THEN
            -- A refused objective cannot authorise generation, and therefore
            -- cannot carry a consent grant either.
            RAISE EXCEPTION 'QG consent requires an APPROVED objective decision '
                            '(decision is %)', decided
                USING ERRCODE = '23514';
        END IF;

        IF decider IS DISTINCT FROM NEW.owner_user_id THEN
            RAISE EXCEPTION 'QG consent must be granted by the owner who approved '
                            'the objective'
                USING ERRCODE = '42501';
        END IF;

        SELECT s.assessment_revision, s.actor_user_id, s.snapshot_digest
          INTO snap_rev, snap_owner, snap_digest
          FROM public.m2_confirmation_snapshots s
         WHERE s.id = NEW.confirmation_id
           AND s.assessment_id = NEW.assessment_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'confirmation % does not belong to assessment %',
                            NEW.confirmation_id, NEW.assessment_id
                USING ERRCODE = '23503';
        END IF;

        IF snap_rev IS DISTINCT FROM NEW.assessment_revision THEN
            RAISE EXCEPTION 'QG consent revision % does not match confirmed revision %',
                            NEW.assessment_revision, snap_rev
                USING ERRCODE = '23514';
        END IF;

        IF snap_owner IS DISTINCT FROM NEW.owner_user_id THEN
            RAISE EXCEPTION 'QG consent owner does not own the confirmation'
                USING ERRCODE = '42501';
        END IF;

        IF snap_digest IS DISTINCT FROM NEW.bcb_digest THEN
            RAISE EXCEPTION 'QG consent BCB digest does not match confirmation %',
                            NEW.confirmation_id
                USING ERRCODE = '23514';
        END IF;

        RETURN NEW;
    END IF;

    -- UPDATE. Binding columns are immutable; the one permitted transition is
    -- revocation, which records a withdrawal without erasing the grant.
    IF NEW.consent_id <> OLD.consent_id
       OR NEW.assessment_id <> OLD.assessment_id
       OR NEW.assessment_revision <> OLD.assessment_revision
       OR NEW.confirmation_id <> OLD.confirmation_id
       OR NEW.bcb_digest <> OLD.bcb_digest
       OR NEW.objective_decision_id <> OLD.objective_decision_id
       OR NEW.objective_kind IS DISTINCT FROM OLD.objective_kind
       OR NEW.objective_id IS DISTINCT FROM OLD.objective_id
       OR NEW.owner_user_id <> OLD.owner_user_id
       OR NEW.purpose IS DISTINCT FROM OLD.purpose
       OR NEW.scope IS DISTINCT FROM OLD.scope
       OR NEW.disclosure_purpose IS DISTINCT FROM OLD.disclosure_purpose
       OR NEW.disclosure_scope IS DISTINCT FROM OLD.disclosure_scope
       OR NEW.entire_context_packet IS DISTINCT FROM OLD.entire_context_packet
       OR NEW.contract_version IS DISTINCT FROM OLD.contract_version
       OR NEW.provider IS DISTINCT FROM OLD.provider
       OR NEW.model IS DISTINCT FROM OLD.model
       OR NEW.endpoint IS DISTINCT FROM OLD.endpoint
       OR NEW.prompt_version IS DISTINCT FROM OLD.prompt_version
       OR NEW.prompt_sha256 IS DISTINCT FROM OLD.prompt_sha256
       OR NEW.max_attempts IS DISTINCT FROM OLD.max_attempts
       OR NEW.expires_at IS DISTINCT FROM OLD.expires_at
       OR NEW.granted_at IS DISTINCT FROM OLD.granted_at
       OR NEW.request_id IS DISTINCT FROM OLD.request_id
       OR NEW.consent_digest IS DISTINCT FROM OLD.consent_digest
       OR NEW.consent_block IS DISTINCT FROM OLD.consent_block THEN
        RAISE EXCEPTION 'QG consent binding columns are immutable'
            USING ERRCODE = '55000';
    END IF;

    IF OLD.revoked_at IS NOT NULL THEN
        RAISE EXCEPTION 'QG consent already revoked' USING ERRCODE = '55000';
    END IF;

    IF NEW.revoked_at IS NULL THEN
        RAISE EXCEPTION 'The only permitted update is revocation'
            USING ERRCODE = '55000';
    END IF;

    RETURN NEW;
END
$$;


--
-- Name: m2_qg_distinct_count(text[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_distinct_count(text[]) RETURNS integer
    LANGUAGE sql IMMUTABLE STRICT
    AS $_$ SELECT count(DISTINCT element)::int FROM unnest($1) AS element $_$;


--
-- Name: m2_qg_live_revision_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_live_revision_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $_$
DECLARE p public.m2_qg_v7_questions; c public.m2_qg_v7_questions; r public.m2_qg_v7_runs;
BEGIN
 IF NEW.correction_kind='CAPTURED_REVALIDATION' THEN
  SELECT * INTO c FROM public.m2_qg_v7_questions WHERE question_row_id=NEW.child_question_id;
  SELECT * INTO r FROM public.m2_qg_v7_runs WHERE run_id=c.run_id;
  IF NEW.parent_question_id IS NOT NULL OR c.question_row_id IS NULL OR r.run_id IS NULL
   OR NEW.owner_user_id<>public.project1_actor() OR c.owner_user_id<>NEW.owner_user_id
   OR c.assessment_id<>NEW.assessment_id OR r.assessment_id<>c.assessment_id
   OR r.owner_user_id<>c.owner_user_id OR r.confirmation_id<>c.confirmation_id
   OR r.assessment_revision<>c.assessment_revision OR r.execution_mode<>'LIVE'
   OR c.state<>'UNDER_REVIEW' OR NEW.parent_sha256<>r.output_sha256
   OR NEW.child_sha256<>c.question_sha256
   OR NEW.validation_json->>'result' IS DISTINCT FROM 'VALID'
   OR NEW.validation_json->>'scope' IS DISTINCT FROM 'CAPTURED_REVALIDATION'
   OR (r.receipt_json->'raw_response' IS NOT NULL AND r.receipt_json->'raw_response'<>'null'::jsonb
       AND NEW.validation_json->'captured_candidate' IS DISTINCT FROM r.receipt_json->'raw_response')
   OR ((r.receipt_json->'raw_response' IS NULL OR r.receipt_json->'raw_response'='null'::jsonb) AND (
      NEW.validation_json->>'source_capture_sha256' IS NULL
      OR NEW.validation_json->>'source_capture_sha256' !~ '^[a-f0-9]{64}$'
      OR NEW.validation_json->>'authorization_id' IS DISTINCT FROM r.qg_authorization_id::text
      OR NEW.validation_json#>>'{provider_verification,found}' IS DISTINCT FROM 'true'
      OR NEW.validation_json#>>'{provider_verification,integrity,ok}' IS DISTINCT FROM 'true'
      OR NEW.validation_json#>>'{provider_verification,integrity,upstream_model}' IS DISTINCT FROM r.model_requested
      OR NEW.validation_json->>'fabricated_bytes' IS DISTINCT FROM '0'))
   OR c.question_json->'legacy_candidate' IS DISTINCT FROM NEW.validation_json->'validated_candidate'
   OR c.question_json->>'stem' IS DISTINCT FROM NEW.validation_json->'captured_candidate'->>'question'
   OR (SELECT jsonb_agg(jsonb_build_object('code',v->>'code','label',v->>'label') ORDER BY n)
        FROM jsonb_array_elements(c.question_json->'options') WITH ORDINALITY AS opts(v,n))
     IS DISTINCT FROM (SELECT jsonb_agg(jsonb_build_object('code',v->>'code','label',v->>'label') ORDER BY n)
        FROM jsonb_array_elements(NEW.validation_json#>'{captured_candidate,fixed_measurement,options}') WITH ORDINALITY AS opts(v,n))
   OR NOT EXISTS(SELECT 1 FROM public.m2_assessments a WHERE a.id=c.assessment_id
      AND a.owner_user_id=public.project1_actor() AND a.revision=c.assessment_revision AND a.confirmed_revision=a.revision)
   OR NOT EXISTS(SELECT 1 FROM public.m2_qg_authorizations a WHERE a.authorization_id=r.qg_authorization_id
      AND a.assessment_id=c.assessment_id AND a.objective_id=c.objective_id
      AND a.issued_by=c.owner_user_id AND a.consumed_at IS NOT NULL)
  THEN RAISE EXCEPTION 'QG_CAPTURED_REVALIDATION_BINDING_INVALID'; END IF;
  RETURN NEW;
 END IF;
 SELECT * INTO p FROM public.m2_qg_v7_questions WHERE question_row_id=NEW.parent_question_id;
 SELECT * INTO c FROM public.m2_qg_v7_questions WHERE question_row_id=NEW.child_question_id;
 IF p.question_row_id IS NULL OR c.question_row_id IS NULL
 OR p.owner_user_id<>public.project1_actor() OR c.owner_user_id<>p.owner_user_id
 OR NEW.owner_user_id<>p.owner_user_id OR NEW.assessment_id<>p.assessment_id
 OR c.assessment_id<>p.assessment_id OR c.confirmation_id<>p.confirmation_id
 OR c.assessment_revision<>p.assessment_revision OR c.objective_id<>p.objective_id
 OR c.run_id<>p.run_id OR c.state<>'UNDER_REVIEW'
 OR p.question_sha256<>NEW.parent_sha256 OR c.question_sha256<>NEW.child_sha256
 OR (CASE WHEN NEW.correction_kind='DERIVED_DENOMINATOR' THEN p.question_json #- '{measurement_rules,denominator_codes}' #- '{measurement_rules,non_substantive_codes}' WHEN NEW.correction_kind='DERIVED_ORDERING' THEN p.question_json-'options' ELSE p.question_json END -'temp_key' #- '{measurement_rules,interpretation}'
      #- '{legacy_candidate,fixed_measurement,interpretation}'
      #- '{legacy_candidate,construct_interpretation}')
    IS DISTINCT FROM
    (CASE WHEN NEW.correction_kind='DERIVED_DENOMINATOR' THEN c.question_json #- '{measurement_rules,denominator_codes}' #- '{measurement_rules,non_substantive_codes}' WHEN NEW.correction_kind='DERIVED_ORDERING' THEN c.question_json-'options' ELSE c.question_json END -'temp_key' #- '{measurement_rules,interpretation}'
      #- '{legacy_candidate,fixed_measurement,interpretation}'
      #- '{legacy_candidate,construct_interpretation}')
 OR NEW.validation_json->>'result' IS DISTINCT FROM 'VALID'
 OR NOT EXISTS(SELECT 1 FROM public.m2_assessments a WHERE a.id=p.assessment_id
   AND a.owner_user_id=public.project1_actor() AND a.revision=p.assessment_revision AND a.confirmed_revision=a.revision)
 OR NOT EXISTS(SELECT 1 FROM public.m2_qg_v7_runs original_run WHERE original_run.run_id=p.run_id AND original_run.execution_mode='LIVE')
 THEN RAISE EXCEPTION 'QG_LIVE_REVISION_BINDING_INVALID'; END IF;
 IF NEW.correction_kind='DERIVED_ORDERING' AND (
    NEW.validation_json->>'scope' IS DISTINCT FROM 'DERIVED_ORDERING'
    OR (SELECT jsonb_agg(value ORDER BY value->>'code') FROM jsonb_array_elements(p.question_json->'options'))
       IS DISTINCT FROM (SELECT jsonb_agg(value ORDER BY value->>'code') FROM jsonb_array_elements(c.question_json->'options'))
 ) THEN RAISE EXCEPTION 'QG_REVISION_OPTION_PERMUTATION_REQUIRED'; END IF;
 IF NEW.correction_kind='DERIVED_DENOMINATOR' AND (
   NEW.validation_json->>'scope' IS DISTINCT FROM 'DERIVED_DENOMINATOR'
   OR jsonb_array_length(c.question_json#>'{measurement_rules,denominator_codes}')=0
   OR EXISTS(SELECT 1 FROM jsonb_array_elements_text(c.question_json#>'{measurement_rules,denominator_codes}') d
      JOIN jsonb_array_elements_text(c.question_json#>'{measurement_rules,non_substantive_codes}') n ON d.value=n.value)
   OR EXISTS((SELECT value->>'code' FROM jsonb_array_elements(c.question_json->'options')) EXCEPT
      (SELECT value FROM jsonb_array_elements_text(c.question_json#>'{measurement_rules,denominator_codes}')
       UNION SELECT value FROM jsonb_array_elements_text(c.question_json#>'{measurement_rules,non_substantive_codes}')))
   OR EXISTS((SELECT value FROM jsonb_array_elements_text(c.question_json#>'{measurement_rules,denominator_codes}')
       UNION SELECT value FROM jsonb_array_elements_text(c.question_json#>'{measurement_rules,non_substantive_codes}')) EXCEPT
      (SELECT value->>'code' FROM jsonb_array_elements(c.question_json->'options')))
 ) THEN RAISE EXCEPTION 'QG_REVISION_DENOMINATOR_PARTITION_INVALID'; END IF;
 RETURN NEW;
END $_$;


--
-- Name: m2_qg_objective_authority_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_objective_authority_guard() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE
  row_owner  uuid;
  decision   text;
  decided_by uuid;
BEGIN
  IF NEW.objective_decision_id IS NULL THEN
    RETURN NEW;
  END IF;

  IF TG_TABLE_NAME = 'm2_qg_candidates' THEN
    row_owner := NEW.owner_user_id;
  ELSE
    row_owner := NEW.issued_by;
  END IF;

  SELECT d.decision, d.decided_by
    INTO decision, decided_by
    FROM public.m2_bdj_objective_decisions d
   WHERE d.decision_id = NEW.objective_decision_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'objective_decision_id % does not name a decision',
                    NEW.objective_decision_id USING ERRCODE = '23503';
  END IF;
  IF decision IS DISTINCT FROM 'APPROVED' THEN
    RAISE EXCEPTION 'objective decision % is %, not APPROVED: a refused '
                    'objective cannot authorise generation',
                    NEW.objective_decision_id, decision USING ERRCODE = '23514';
  END IF;
  IF decided_by IS DISTINCT FROM row_owner THEN
    RAISE EXCEPTION 'objective decision % was made by another owner; an '
                    'approval authorises only the person who gave it',
                    NEW.objective_decision_id USING ERRCODE = '42501';
  END IF;

  RETURN NEW;
END
$$;


--
-- Name: m2_qg_review_requires_intention(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_review_requires_intention() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    candidate_format text;
BEGIN
    IF NEW.decision IS DISTINCT FROM 'APPROVE_FOR_REVIEW' THEN
        RETURN NEW;
    END IF;

    SELECT c.response_format
      INTO candidate_format
      FROM public.m2_qg_candidates c
     WHERE c.candidate_id = NEW.candidate_id;

    -- No candidate row: the foreign key will refuse this write with a clearer
    -- error than this function could.
    IF candidate_format IS NULL THEN
        RETURN NEW;
    END IF;

    IF NEW.expected_option_codes IS NULL
       OR cardinality(NEW.expected_option_codes) = 0 THEN
        RAISE EXCEPTION
            'QG_OWNER_INTENTION_REQUIRED: an approved question must record the '
            'owner''s intended option (candidate %, format %)',
            NEW.candidate_id, candidate_format
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: m2_qg_v7_authority_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_v7_authority_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF TG_OP='UPDATE' THEN
  IF NEW.v7_consent_id IS DISTINCT FROM OLD.v7_consent_id THEN
   RAISE EXCEPTION 'V7 authority is immutable' USING ERRCODE='55000'; END IF;
  RETURN NEW;
 END IF;
 IF NEW.v7_consent_id IS NOT NULL AND NOT EXISTS (
  SELECT 1 FROM public.m2_qg_v7_execution_consents g
  JOIN public.m2_confirmation_snapshots s ON s.id=g.confirmation_id
  JOIN public.m2_assessments a ON a.id=g.assessment_id AND a.owner_user_id=g.owner_user_id
  JOIN public.m2_business_context_builds b ON b.assessment_id=a.id AND b.confirmation_id=s.id AND b.context_id=g.context_id
  JOIN public.m2_business_contexts c ON c.context_id=g.context_id AND c.assessment_id=a.id AND c.confirmation_id=s.id
  WHERE g.consent_id=NEW.v7_consent_id AND g.owner_user_id=NEW.issued_by
    AND g.assessment_id=NEW.assessment_id AND g.confirmation_id=NEW.confirmation_id
    AND g.assessment_revision=NEW.assessment_revision AND g.context_id=NEW.context_id
    AND g.context_packet_hash=NEW.context_packet_hash AND s.snapshot_digest=NEW.source_fingerprint
    AND g.objective_id=NEW.objective_id AND g.prompt_version=NEW.prompt_version
    AND a.revision=g.assessment_revision AND a.confirmed_revision=a.revision
    AND s.assessment_revision=a.revision AND c.assessment_revision=a.revision
    AND b.assessment_revision=a.revision AND b.status='PERSISTED' AND c.lifecycle_status='PERSISTED'
    AND c.packet_hash=g.context_packet_hash AND c.snapshot_digest=s.snapshot_digest
    AND g.prompt_sha256=NEW.prompt_sha256 AND g.consent_digest=NEW.consent_digest
    AND NEW.consent_version IN ('qg-v7-execution-consent/1','qg-v7-execution-consent/2')
    AND NEW.consent_version=g.consent_block->>'contract_version'
    AND g.consumed_at IS NULL AND g.revoked_at IS NULL AND g.expires_at>now() AND NEW.expires_at<=g.expires_at) THEN
  RAISE EXCEPTION 'V7 execution authority does not match consent' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;


--
-- Name: m2_qg_v7_execution_consent_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_v7_execution_consent_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION 'V7 consent history is immutable' USING ERRCODE='55000'; END IF;
 IF (to_jsonb(NEW)-'consumed_at'-'revoked_at') IS DISTINCT FROM (to_jsonb(OLD)-'consumed_at'-'revoked_at') THEN
  RAISE EXCEPTION 'V7 consent binding is immutable' USING ERRCODE='55000'; END IF;
 IF NOT ((OLD.consumed_at IS NULL AND NEW.consumed_at IS NOT NULL AND OLD.revoked_at IS NULL
           AND NEW.revoked_at IS NOT DISTINCT FROM OLD.revoked_at)
      OR (OLD.revoked_at IS NULL AND NEW.revoked_at IS NOT NULL
           AND NEW.consumed_at IS NOT DISTINCT FROM OLD.consumed_at)) THEN
  RAISE EXCEPTION 'Only one-way consumption or revocation is allowed' USING ERRCODE='55000'; END IF;
 RETURN NEW;
END $$;


--
-- Name: m2_qg_v7_questions_guard(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_v7_questions_guard() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'QG_V7_QUESTION_APPEND_ONLY' USING ERRCODE = 'restrict_violation';
    END IF;
    IF NEW.run_id <> OLD.run_id
       OR NEW.assessment_id <> OLD.assessment_id
       OR NEW.confirmation_id <> OLD.confirmation_id
       OR NEW.assessment_revision <> OLD.assessment_revision
       OR NEW.objective_id <> OLD.objective_id
       OR NEW.temp_key <> OLD.temp_key
       OR NEW.question_sha256 <> OLD.question_sha256
       OR NEW.question_json <> OLD.question_json THEN
        RAISE EXCEPTION 'QG_V7_QUESTION_IMMUTABLE' USING ERRCODE = 'restrict_violation';
    END IF;
    IF OLD.state <> 'UNDER_REVIEW' THEN
        -- A decision is taken once. Changing it would rewrite review history.
        RAISE EXCEPTION 'QG_V7_QUESTION_ALREADY_DECIDED' USING ERRCODE = 'restrict_violation';
    END IF;
    IF NEW.state = 'UNDER_REVIEW' THEN
        RAISE EXCEPTION 'QG_V7_QUESTION_NO_TRANSITION' USING ERRCODE = 'restrict_violation';
    END IF;
    RETURN NEW;
END $$;


--
-- Name: m2_qg_v7_runs_append_only(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_qg_v7_runs_append_only() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    RAISE EXCEPTION 'QG_V7_RUN_APPEND_ONLY' USING ERRCODE = 'restrict_violation';
END $$;


--
-- Name: m2_restored_v3_decisions_immutable(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_restored_v3_decisions_immutable() RETURNS trigger
    LANGUAGE plpgsql
    AS $$ BEGIN
 RAISE EXCEPTION 'Restored V3 justification decisions are append-only';
 END $$;


--
-- Name: m2_workflow_change(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_workflow_change() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE rowdata jsonb; aid uuid; uid uuid;
BEGIN
 rowdata:=CASE WHEN TG_OP='DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;
 IF TG_TABLE_NAME='m2_assessments' THEN aid:=(rowdata->>'id')::uuid;
 ELSIF rowdata ? 'assessment_id' THEN aid:=(rowdata->>'assessment_id')::uuid;
 ELSE
 uid:=coalesce(rowdata->>'objective_id',rowdata->>'parent_id')::uuid;
 IF uid IS NULL THEN SELECT objective_id INTO uid FROM public.m2_review_question_versions WHERE id=coalesce(rowdata->>'candidate_id',rowdata->>'question_version')::uuid; END IF;
 SELECT c.assessment_id INTO aid FROM public.m2_confirmed_uncertainties u JOIN public.m2_confirmation_snapshots c ON c.id=u.confirmation_id WHERE u.id=uid;
 END IF;
 PERFORM public.refresh_m2_workflow(aid);
 RETURN NULL;
END $$;


--
-- Name: m2_workflow_cq_change(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.m2_workflow_cq_change() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE aid uuid; cid uuid;
BEGIN
 IF TG_TABLE_NAME='cq_campaigns' THEN cid:=NEW.id; aid:=NEW.assessment_id;
 ELSIF TG_TABLE_NAME='cq_sessions' THEN cid:=NEW.campaign_id;
 ELSE SELECT campaign_id INTO cid FROM public.cq_sessions WHERE id=NEW.session_id;
 END IF;
 IF public.cq_is_synthetic_campaign(cid) THEN RETURN NULL; END IF;
 IF aid IS NULL THEN SELECT assessment_id INTO aid FROM public.cq_campaigns WHERE id=cid; END IF;
 PERFORM public.refresh_m2_workflow(aid);
 RETURN NULL;
END $$;


--
-- Name: planet_osm_index_bucket(bigint[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.planet_osm_index_bucket(bigint[]) RETURNS bigint[]
    LANGUAGE sql IMMUTABLE
    AS $_$  SELECT ARRAY(SELECT DISTINCT    unnest($1) >> 5)$_$;


--
-- Name: planet_osm_member_ids(jsonb, character); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.planet_osm_member_ids(jsonb, character) RETURNS bigint[]
    LANGUAGE sql IMMUTABLE
    AS $_$  SELECT array_agg((el->>'ref')::int8)   FROM jsonb_array_elements($1) AS el    WHERE el->>'type' = $2$_$;


--
-- Name: project1_actor(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.project1_actor() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$ SELECT nullif(current_setting('project1.actor_id', true), '')::uuid $$;


--
-- Name: refresh_m2_workflow(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.refresh_m2_workflow(aid uuid) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE s record; prev record; fingerprint text;
BEGIN
 PERFORM 1 FROM public.m2_assessments WHERE id=aid FOR UPDATE;
 SELECT * INTO s FROM public.m2_workflow_summary WHERE assessment_id=aid;
 IF NOT FOUND THEN RETURN; END IF;
 fingerprint:=encode(sha256(convert_to(s.summary::text,'UTF8')),'hex');
 SELECT projection_sequence,source_fingerprint INTO prev FROM public.assessment_workflow_projection
 WHERE assessment_id=aid ORDER BY projection_sequence DESC LIMIT 1;
 IF prev.source_fingerprint IS DISTINCT FROM fingerprint THEN
 INSERT INTO public.assessment_workflow_projection(assessment_id,owner_user_id,assessment_revision,projection_sequence,source_fingerprint,projection_data)
 VALUES(aid,s.owner_user_id,s.revision,coalesce(prev.projection_sequence,0)+1,fingerprint,s.summary);
 END IF;
END $$;


SET default_table_access_method = heap;

--
