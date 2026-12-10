-- Generated from verified PostgreSQL 18.4 schema of Final_Location_Analysis.
-- Fresh-install baseline only. No credentials or owner information included.

-- Name: catalogue_properties; Type: VIEW; Schema: fyp; Owner: -
--

CREATE VIEW fyp.catalogue_properties AS
 SELECT COALESCE(catalogue_id, (id)::text) AS id,
    name AS title,
    address,
    city,
    state,
    postcode,
    rental_price AS rental_rm,
    size_sqft,
    latitude,
    longitude,
    property_type,
    COALESCE(NULLIF(btrim(COALESCE(catalogue_image_url, ''::text)), ''::text), ( SELECT ph.url
           FROM fyp.property_photos ph
          WHERE ((ph.property_id = p.id) AND (ph.url IS NOT NULL) AND (btrim(ph.url) <> ''::text))
          ORDER BY ph.is_primary DESC NULLS LAST, ph.id
         LIMIT 1)) AS image_url,
    catalogue_source_url AS source_url,
    catalogue_suitability_score AS suitability_score,
    catalogue_dataset_validation AS dataset_validation,
    catalogue_source_workbook AS source_workbook,
    catalogue_source_sheet AS source_sheet,
    catalogue_source_row AS source_row,
    catalogue_source_data AS source_data,
    catalogue_imported_at AS imported_at,
    id AS rental_property_id,
    COALESCE(catalogue_id, (id)::text) AS public_property_id,
    catalogue_id,
    verification_status,
    is_published,
    published_at
   FROM fyp.rental_properties p
  WHERE (((verification_status)::text = 'approved'::text) AND (is_published IS TRUE));


--
-- Name: property_inference_features; Type: VIEW; Schema: fyp; Owner: -
--

CREATE VIEW fyp.property_inference_features AS
 SELECT g.property_id,
    r.subject_id,
    r.canonical_property_id,
    r.competitor_count_500m,
    r.competitor_count_1000m,
    r.cafe_count_500m,
    r.restaurant_count_500m,
    r.fast_food_count_500m,
    r.nearest_competitor_distance_m,
    r.bus_stops_500m_walk,
    r.rail_stations_1km_walk,
    r.nearest_transit_walk_m,
    r.nearest_major_road_m,
    r.road_length_density_500m_km_km2,
    r.building_footprint_density_500m,
    r.building_count_500m,
    r.parking_facilities_500m,
    r.nearest_parking_distance_m,
    r.district_income_median_myr,
    r.analysis_status,
    r.parking_status,
    r.reference_coverage,
    r.self_exclusion_status,
    r.feature_snapshot_at,
    r.inventory_snapshot_at,
    r.source_file,
    r.other_features,
    r.imported_at
   FROM (fyp.property_geospatial_features g
     CROSS JOIN LATERAL jsonb_to_record(g.pu_inference_snapshot) r(subject_id text, canonical_property_id text, competitor_count_500m integer, competitor_count_1000m integer, cafe_count_500m integer, restaurant_count_500m integer, fast_food_count_500m integer, nearest_competitor_distance_m numeric, bus_stops_500m_walk integer, rail_stations_1km_walk integer, nearest_transit_walk_m numeric, nearest_major_road_m numeric, road_length_density_500m_km_km2 numeric, building_footprint_density_500m numeric, building_count_500m integer, parking_facilities_500m integer, nearest_parking_distance_m numeric, district_income_median_myr numeric, analysis_status text, parking_status text, reference_coverage text, self_exclusion_status text, feature_snapshot_at date, inventory_snapshot_at timestamp with time zone, source_file text, other_features jsonb, imported_at timestamp with time zone))
  WHERE (g.pu_inference_snapshot IS NOT NULL);


--
-- Name: research_catalogue_properties; Type: VIEW; Schema: fyp; Owner: -
--

CREATE VIEW fyp.research_catalogue_properties AS
 SELECT catalogue_id AS id,
    name AS title,
    address,
    city,
    state,
    postcode,
    rental_price AS rental_rm,
    size_sqft,
    latitude,
    longitude,
    property_type,
    catalogue_image_url AS image_url,
    catalogue_source_url AS source_url,
    catalogue_suitability_score AS suitability_score,
    catalogue_dataset_validation AS dataset_validation,
    catalogue_source_workbook AS source_workbook,
    catalogue_source_sheet AS source_sheet,
    catalogue_source_row AS source_row,
    catalogue_source_data AS source_data,
    catalogue_imported_at AS imported_at,
    id AS rental_property_id
   FROM fyp.rental_properties
  WHERE (catalogue_id IS NOT NULL);


--
-- Name: v_property_analysis; Type: VIEW; Schema: fyp; Owner: -
--

CREATE VIEW fyp.v_property_analysis AS
 SELECT p.id AS property_id,
    p.catalogue_id AS research_catalogue_id,
    p.name,
    p.address,
    p.city,
    p.state,
    p.property_type,
    p.rental_price,
    p.size_sqft,
    p.latitude,
    p.longitude,
    p.verification_status,
    p.is_published,
    (g.property_id IS NOT NULL) AS has_geospatial_row,
    g.population_500m AS current_population_500m,
    g.population_1km AS current_population_1km,
    g.competitor_count_500m AS current_competitor_count_500m,
    g.competitor_count_1km AS current_competitor_count_1km,
    g.demand_generator_count_500m AS current_demand_generator_count_500m,
    g.demand_generator_count_1km AS current_demand_generator_count_1km,
    g.last_calculated_at AS current_features_calculated_at,
    g.research_source_subject_id,
    g.research_source_imported_at,
    g.research_snapshot_at,
    g.research_snapshot,
    (g.research_snapshot #> '{subject_features,other_features}'::text[]) AS research_other_features,
    (g.research_snapshot #> '{subject_features,nearest_transit_walk_m}'::text[]) AS research_transit_walk_m,
    (g.research_snapshot #> '{subject_features,parking_facilities_500m}'::text[]) AS research_parking_500m,
    (g.research_snapshot #> '{subject_features,competitor_count_500m}'::text[]) AS research_competitors_500m,
    (g.research_snapshot #> '{subject_features,analysis_status}'::text[]) AS research_analysis_status,
    (g.research_snapshot #> '{demand_gen_features}'::text[]) AS research_demand_features,
    (g.research_snapshot #> '{population_features}'::text[]) AS research_population_features
   FROM (fyp.rental_properties p
     LEFT JOIN fyp.property_geospatial_features g ON ((g.property_id = p.id)));


--
-- Name: final; Type: VIEW; Schema: popfeat; Owner: -
--

CREATE VIEW popfeat.final AS
 SELECT l.canonical_property_id,
    round((COALESCE(d5.pop_exact, (0)::double precision))::numeric, 2) AS a1_pop_ring_0_500m,
    round(((COALESCE(d10.pop_exact, (0)::double precision) - COALESCE(d5.pop_exact, (0)::double precision)))::numeric, 2) AS a2_pop_ring_500_1km,
    round(((COALESCE(d30.pop_exact, (0)::double precision) - COALESCE(d10.pop_exact, (0)::double precision)))::numeric, 2) AS a3_pop_ring_1km_3km,
    NULL::text AS a4_pop_growth_rate_5yr,
    round((COALESCE(res.floor_wt, (0)::double precision))::numeric, 1) AS a5_residential_floor_area_500m,
    round((COALESCE(off.floor_wt, (0)::double precision))::numeric, 1) AS a6_office_floor_area_500m,
    COALESCE(sch.n_int, 0) AS a7_schools_count_1km,
    COALESCE(uni.n_int, 0) AS a8_universities_count_3km,
    round((COALESCE(com.floor_wt, (0)::double precision))::numeric, 1) AS a9_commercial_floor_area_300m,
    d.district_code,
    d.district_name,
    d.state_name,
    l.state,
    l.postcode,
    (l.geom IS NULL) AS geom_missing,
    d5.pop_exact AS p500_exact,
    d5.pop_core AS p500_core,
    d5.pop_touch AS p500_touch,
    d5.n_px AS p500_px,
    d10.pop_exact AS p1000_exact,
    d10.pop_core AS p1000_core,
    d10.pop_touch AS p1000_touch,
    d10.n_px AS p1000_px,
    d30.pop_exact AS p3000_exact,
    d30.pop_core AS p3000_core,
    d30.pop_touch AS p3000_touch,
    d30.n_px AS p3000_px,
    COALESCE(res.n_int, 0) AS res_n_int,
    COALESCE(res.n_ctd, 0) AS res_n_ctd,
    COALESCE(res.n_levels, 0) AS res_lv,
    COALESCE(res.n_node, 0) AS res_node,
    res.floor_int AS res_floor_int,
    res.floor_ctd AS res_floor_ctd,
    res.floor_wt AS res_floor_wt,
    res.fp_int AS res_fp,
    COALESCE(off.n_int, 0) AS off_n_int,
    COALESCE(off.n_ctd, 0) AS off_n_ctd,
    COALESCE(off.n_levels, 0) AS off_lv,
    COALESCE(off.n_node, 0) AS off_node,
    off.floor_int AS off_floor_int,
    off.floor_ctd AS off_floor_ctd,
    COALESCE(com.n_int, 0) AS com_n_int,
    COALESCE(com.n_ctd, 0) AS com_n_ctd,
    COALESCE(com.n_levels, 0) AS com_lv,
    COALESCE(com.n_node, 0) AS com_node,
    com.floor_int AS com_floor_int,
    com.floor_ctd AS com_floor_ctd,
    com.fp_int AS com_fp,
    COALESCE(sch.n_int, 0) AS sch_n_int,
    COALESCE(sch.n_ctd, 0) AS sch_n_ctd,
    COALESCE(sch.n_node, 0) AS sch_node,
    sch.floor_ctd AS sch_floor,
    sch.fp_int AS sch_fp,
    COALESCE(uni.n_int, 0) AS uni_n_int,
    COALESCE(uni.n_ctd, 0) AS uni_n_ctd,
    COALESCE(uni.n_node, 0) AS uni_node,
    uni.floor_ctd AS uni_floor
   FROM (((((((((popfeat.property_pass_locations l
     LEFT JOIN popfeat.district d ON ((d.id = l.canonical_property_id)))
     LEFT JOIN popfeat.pop_disc d5 ON (((d5.id = l.canonical_property_id) AND (d5.r = 500))))
     LEFT JOIN popfeat.pop_disc d10 ON (((d10.id = l.canonical_property_id) AND (d10.r = 1000))))
     LEFT JOIN popfeat.pop_disc d30 ON (((d30.id = l.canonical_property_id) AND (d30.r = 3000))))
     LEFT JOIN popfeat.agg res ON (((res.id = l.canonical_property_id) AND (res.cls = 'RES'::text))))
     LEFT JOIN popfeat.agg off ON (((off.id = l.canonical_property_id) AND (off.cls = 'OFF'::text))))
     LEFT JOIN popfeat.agg com ON (((com.id = l.canonical_property_id) AND (com.cls = 'COM'::text))))
     LEFT JOIN popfeat.agg sch ON (((sch.id = l.canonical_property_id) AND (sch.cls = 'SCH'::text))))
     LEFT JOIN popfeat.agg uni ON (((uni.id = l.canonical_property_id) AND (uni.cls = 'UNI'::text))));


--
-- Name: qg_explanation_view_state; Type: VIEW; Schema: project1_ai; Owner: -
--

CREATE VIEW project1_ai.qg_explanation_view_state AS
 SELECT a.audit_id,
    a.assessment_id,
    a.candidate_id,
    a.owner_user_id,
    a.outcome,
    a.recorded_at AS generated_at,
    a.served,
    (d.audit_id IS NOT NULL) AS displayed,
    d.occurred_at AS displayed_at,
    (r.audit_id IS NOT NULL) AS owner_reviewed,
    r.occurred_at AS owner_reviewed_at,
        CASE
            WHEN (d.audit_id IS NOT NULL) THEN 'VIEWED'::text
            WHEN a.served THEN 'SERVED_NOT_VIEWED'::text
            ELSE 'GENERATED_NOT_SERVED'::text
        END AS view_state
   FROM ((project1_ai.qg_explanation_audit a
     LEFT JOIN project1_ai.qg_explanation_audit_events d ON (((d.audit_id = a.audit_id) AND (d.event_kind = 'DISPLAYED'::text))))
     LEFT JOIN project1_ai.qg_explanation_audit_events r ON (((r.audit_id = a.audit_id) AND (r.event_kind = 'OWNER_REVIEWED'::text))));


--
-- Name: m2_qg_active_question_current; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.m2_qg_active_question_current WITH (security_invoker='true') AS
 SELECT selection_id,
    assessment_id,
    objective_id,
    objective_kind,
    objective_decision_id,
    candidate_id,
    owner_user_id,
    confirmation_id,
    assessment_revision,
    context_id,
    context_packet_hash,
    source_fingerprint,
    selected_by,
    rationale,
    supersedes,
    recorded_at
   FROM public.m2_qg_active_question q
  WHERE (NOT (EXISTS ( SELECT 1
           FROM public.m2_qg_active_question s
          WHERE (s.supersedes = q.selection_id))));


--
-- Name: m2_workflow_campaigns; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.m2_workflow_campaigns WITH (security_invoker='true') AS
 SELECT c.assessment_id,
    c.owner_user_id,
    jsonb_agg(jsonb_build_object('campaign_id', c.id, 'release_id', c.release_id, 'manifest_hash', r.manifest_hash, 'source_class', r.source_class, 'sessions', ( SELECT count(*) AS count
           FROM public.cq_sessions s
          WHERE (s.campaign_id = c.id)), 'receipts', ( SELECT count(*) AS count
           FROM (public.cq_submission_receipts t
             JOIN public.cq_sessions s ON ((s.id = t.session_id)))
          WHERE (s.campaign_id = c.id))) ORDER BY c.id) AS campaigns
   FROM (public.cq_campaigns c
     JOIN public.cq_manifest_releases r ON ((r.id = c.release_id)))
  GROUP BY c.assessment_id, c.owner_user_id;


--
-- Name: m2_workflow_summary; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.m2_workflow_summary WITH (security_invoker='true') AS
 SELECT a.id AS assessment_id,
    a.owner_user_id,
    a.revision,
    jsonb_build_object('assessment', jsonb_build_object('id', a.id, 'revision', a.revision, 'confirmed_revision', a.confirmed_revision, 'instrument_version', i.version_tag), 'review_events', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', v.id, 'revision', v.assessment_revision) ORDER BY v.created_at, v.id) AS jsonb_agg
           FROM public.m2_review_events v
          WHERE (v.assessment_id = a.id)), '[]'::jsonb), 'clarifications', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', v.id, 'revision', v.assessment_revision, 'finding', v.finding_id, 'decision', v.decision, 'sequence', v.event_sequence) ORDER BY v.assessment_revision, v.event_sequence) AS jsonb_agg
           FROM public.m2_clarification_events v
          WHERE (v.assessment_id = a.id)), '[]'::jsonb), 'confirmations', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', c.id, 'revision', c.assessment_revision, 'digest', c.snapshot_digest) ORDER BY c.id) AS jsonb_agg
           FROM public.m2_confirmation_snapshots c
          WHERE (c.assessment_id = a.id)), '[]'::jsonb), 'contexts', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', b.context_id, 'revision', b.assessment_revision, 'hash', b.packet_hash, 'status', b.lifecycle_status, 'attributes', (b.packet_json #> '{business_description,source_question_ids}'::text[])) ORDER BY b.context_id) AS jsonb_agg
           FROM public.m2_business_contexts b
          WHERE (b.assessment_id = a.id)), '[]'::jsonb), 'builds', COALESCE(( SELECT jsonb_agg(jsonb_build_object('confirmation', b.confirmation_id, 'revision', b.assessment_revision, 'status', b.status, 'reason', b.last_code, 'attempts', b.attempt_count) ORDER BY b.confirmation_id) AS jsonb_agg
           FROM public.m2_business_context_builds b
          WHERE (b.assessment_id = a.id)), '[]'::jsonb), 'bdj_evaluations', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', e.id, 'revision', e.assessment_revision, 'rule_version', e.evaluator_version) ORDER BY e.id) AS jsonb_agg
           FROM public.m2_bdj_evaluations e
          WHERE (e.assessment_id = a.id)), '[]'::jsonb), 'findings', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', f.id, 'revision', f.assessment_revision, 'type', f.issue_type, 'decision', f.review_state, 'sources', f.source_answer_ids) ORDER BY f.id) AS jsonb_agg
           FROM public.m2_bdj_findings f
          WHERE (f.assessment_id = a.id)), '[]'::jsonb), 'objectives', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', u.id, 'revision', c.assessment_revision, 'confirmation', c.id, 'origin', (s.provenance ->> 'origin'::text), 'parent', (s.provenance ->> 'parent_objective_id'::text), 'exploration_used', (s.provenance -> 'exploration_used'::text), 'limitation_recorded', (l.objective_id IS NOT NULL), 'child', r.child_id) ORDER BY u.id) AS jsonb_agg
           FROM ((((public.m2_confirmation_snapshots c
             JOIN public.m2_confirmed_uncertainties u ON ((u.confirmation_id = c.id)))
             JOIN public.m2_research_objective_sources s ON ((s.objective_id = u.id)))
             LEFT JOIN public.m2_research_clarifications l ON ((l.objective_id = u.id)))
             LEFT JOIN public.m2_research_revisions r ON ((r.parent_id = u.id)))
          WHERE (c.assessment_id = a.id)), '[]'::jsonb), 'candidates', COALESCE(( SELECT jsonb_agg(jsonb_build_object('id', q.id, 'objective', u.id, 'revision', c.assessment_revision, 'supersedes', q.supersedes, 'desired_option', d.option_code, 'qj_route', (receipt.data #>> '{evaluation,qj,route}'::text[]), 'bank_outcome', (receipt.data #>> '{evaluation,bank}'::text[]), 'candidate_decision', (receipt.data #>> '{evaluation,qg,decision}'::text[]), 'source_version', (receipt.data #>> '{candidate,source_version}'::text[]), 'owner_decision', v.decision, 'decision_time', to_char((v.recorded_at AT TIME ZONE 'UTC'::text), 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'::text)) ORDER BY q.id) AS jsonb_agg
           FROM (((((public.m2_confirmation_snapshots c
             JOIN public.m2_confirmed_uncertainties u ON ((u.confirmation_id = c.id)))
             JOIN public.m2_review_question_versions q ON ((q.objective_id = u.id)))
             CROSS JOIN LATERAL ( SELECT
                        CASE
                            WHEN (q.source_receipt IS JSON OBJECT) THEN (q.source_receipt)::jsonb
                            ELSE NULL::jsonb
                        END AS data) receipt)
             LEFT JOIN public.m2_desired_options d ON ((d.question_version = q.id)))
             LEFT JOIN public.m2_candidate_owner_reviews v ON ((v.candidate_id = q.id)))
          WHERE (c.assessment_id = a.id)), '[]'::jsonb), 'campaigns', ( SELECT cq.campaigns
           FROM public.m2_workflow_campaigns cq
          WHERE ((cq.assessment_id = a.id) AND (cq.owner_user_id = a.owner_user_id))), 'llm_execution', 'NOT_VERIFIED', 'scientific_review', 'NOT_VERIFIED', 'fielding', 'NOT_VERIFIED', 'report_admission', 'NOT_VERIFIED') AS summary
   FROM (public.m2_assessments a
     JOIN public.m2_instrument_versions i ON ((i.id = a.instrument_id)));


--
-- Name: vw_latest_district_statistics; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vw_latest_district_statistics AS
 WITH pop AS (
         SELECT DISTINCT ON (district_population.state, district_population.district) district_population.state,
            district_population.district,
            district_population.date AS population_as_of,
            district_population.population_persons
           FROM public.district_population
          ORDER BY district_population.state, district_population.district, district_population.date DESC
        ), age_agg AS (
         SELECT district_age_population.state,
            district_age_population.district,
            district_age_population.date AS age_as_of,
            sum(district_age_population.population_persons) AS denom,
            count(*) FILTER (WHERE ((district_age_population.age)::text = ANY ((ARRAY['20-24'::character varying, '25-29'::character varying, '30-34'::character varying])::text[]))) AS bands,
            sum(district_age_population.population_persons) FILTER (WHERE ((district_age_population.age)::text = ANY ((ARRAY['20-24'::character varying, '25-29'::character varying, '30-34'::character varying])::text[]))) AS num
           FROM public.district_age_population
          GROUP BY district_age_population.state, district_age_population.district, district_age_population.date
        ), age_latest AS (
         SELECT DISTINCT ON (age_agg.state, age_agg.district) age_agg.state,
            age_agg.district,
            age_agg.age_as_of,
            ((age_agg.num / NULLIF(age_agg.denom, (0)::numeric)) * (100)::numeric) AS pct_age_20_34
           FROM age_agg
          WHERE ((age_agg.denom > (0)::numeric) AND (age_agg.bands = 3))
          ORDER BY age_agg.state, age_agg.district, age_agg.age_as_of DESC
        ), inc AS (
         SELECT DISTINCT ON (hh_income_district.state, hh_income_district.district) hh_income_district.state,
            hh_income_district.district,
            hh_income_district.date AS income_as_of,
            hh_income_district.income_mean,
            hh_income_district.income_median
           FROM public.hh_income_district
          WHERE ((hh_income_district.income_mean IS NOT NULL) OR (hh_income_district.income_median IS NOT NULL))
          ORDER BY hh_income_district.state, hh_income_district.district, hh_income_district.date DESC
        ), hies AS (
         SELECT DISTINCT ON (hh_income_district.state, hh_income_district.district) hh_income_district.state,
            hh_income_district.district,
            hh_income_district.date AS hies_as_of,
            hh_income_district.expenditure_mean,
            hh_income_district.gini,
            hh_income_district.poverty
           FROM public.hh_income_district
          WHERE ((hh_income_district.expenditure_mean IS NOT NULL) OR (hh_income_district.gini IS NOT NULL) OR (hh_income_district.poverty IS NOT NULL))
          ORDER BY hh_income_district.state, hh_income_district.district, hh_income_district.date DESC
        ), lfs AS (
         SELECT DISTINCT ON (labor_force_statistics_district.state, labor_force_statistics_district.district) labor_force_statistics_district.state,
            labor_force_statistics_district.district,
            labor_force_statistics_district.date AS lfs_as_of,
            labor_force_statistics_district.p_rate,
            labor_force_statistics_district.u_rate,
            labor_force_statistics_district.ep_ratio
           FROM public.labor_force_statistics_district
          WHERE ((labor_force_statistics_district.p_rate IS NOT NULL) OR (labor_force_statistics_district.u_rate IS NOT NULL) OR (labor_force_statistics_district.ep_ratio IS NOT NULL))
          ORDER BY labor_force_statistics_district.state, labor_force_statistics_district.district, labor_force_statistics_district.date DESC
        )
 SELECT p.state,
    p.district,
    p.population_as_of,
    p.population_persons,
    a.age_as_of,
    a.pct_age_20_34,
    i.income_mean,
    i.income_median,
    i.income_as_of,
    h.expenditure_mean,
    h.gini,
    h.poverty,
    h.hies_as_of,
    l.p_rate,
    l.u_rate,
    l.ep_ratio,
    l.lfs_as_of
   FROM ((((pop p
     LEFT JOIN age_latest a USING (state, district))
     LEFT JOIN inc i USING (state, district))
     LEFT JOIN hies h USING (state, district))
     LEFT JOIN lfs l USING (state, district));


--
-- Name: routing_design_events rd_events_append_only; Type: TRIGGER; Schema: project1; Owner: -
--

CREATE TRIGGER rd_events_append_only BEFORE DELETE OR UPDATE ON project1.routing_design_events FOR EACH ROW EXECUTE FUNCTION project1.rd_immutable_record();


--
-- Name: bdj_authorization_consumptions bdj_auth_consumption_append_only; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER bdj_auth_consumption_append_only BEFORE DELETE OR UPDATE ON project1_ai.bdj_authorization_consumptions FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: bdj_authorization_consumptions bdj_consumption_owner_guard; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER bdj_consumption_owner_guard BEFORE INSERT ON project1_ai.bdj_authorization_consumptions FOR EACH ROW EXECUTE FUNCTION project1_ai.bdj_consumption_owner_guard();


--
-- Name: bdj_real_data_authorizations bdj_real_auth_binding_immutable; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER bdj_real_auth_binding_immutable BEFORE UPDATE ON project1_ai.bdj_real_data_authorizations FOR EACH ROW EXECUTE FUNCTION project1_ai.bdj_real_auth_guard();


--
-- Name: attempt_receipts cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.attempt_receipts FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: attempts cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.attempts FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: bdj_raw_responses cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.bdj_raw_responses FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: bdj_result_findings cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.bdj_result_findings FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: bdj_result_sources cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.bdj_result_sources FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: bdj_result_validations cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.bdj_result_validations FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: bdj_results cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.bdj_results FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: finding_provenance cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.finding_provenance FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: runs cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.runs FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: schema_versions cp12_barrier; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON project1_ai.schema_versions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: attempt_receipts immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.attempt_receipts FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: attempts immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.attempts FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: bdj_objective_dispositions immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.bdj_objective_dispositions FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: bdj_raw_responses immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.bdj_raw_responses FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: bdj_result_findings immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.bdj_result_findings FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: bdj_result_sources immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.bdj_result_sources FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: bdj_result_validations immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.bdj_result_validations FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: bdj_results immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.bdj_results FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: explanation_result_validations immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.explanation_result_validations FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: explanation_results immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.explanation_results FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: finding_provenance immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.finding_provenance FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: qg_dispatch_outcomes immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.qg_dispatch_outcomes FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: runs immutable_history; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER immutable_history BEFORE DELETE OR UPDATE ON project1_ai.runs FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation();


--
-- Name: qg_explanation_audit qg_explanation_audit_append_only; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER qg_explanation_audit_append_only BEFORE DELETE OR UPDATE ON project1_ai.qg_explanation_audit FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation_qg_explanation();


--
-- Name: qg_explanation_audit qg_explanation_audit_no_truncate; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER qg_explanation_audit_no_truncate BEFORE TRUNCATE ON project1_ai.qg_explanation_audit FOR EACH STATEMENT EXECUTE FUNCTION project1_ai.deny_mutation_qg_explanation();


--
-- Name: qg_explanation_audit_events qg_explanation_event_append_only; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER qg_explanation_event_append_only BEFORE DELETE OR UPDATE ON project1_ai.qg_explanation_audit_events FOR EACH ROW EXECUTE FUNCTION project1_ai.deny_mutation_qg_explanation();


--
-- Name: qg_explanation_audit_events qg_explanation_event_no_truncate; Type: TRIGGER; Schema: project1_ai; Owner: -
--

CREATE TRIGGER qg_explanation_event_no_truncate BEFORE TRUNCATE ON project1_ai.qg_explanation_audit_events FOR EACH STATEMENT EXECUTE FUNCTION project1_ai.deny_mutation_qg_explanation();


--
-- Name: assessment_workflow_projection cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.assessment_workflow_projection FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_answer_revisions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_answer_revisions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_bank_versions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_bank_versions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_campaigns cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_campaigns FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_consent_events cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_consent_events FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_effective_answers cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_effective_answers FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_lifecycle_events cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_lifecycle_events FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_manifest_releases cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_manifest_releases FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_participants cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_participants FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_presentations cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_presentations FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_question_assignments cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_question_assignments FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_rejected_answer_events cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_rejected_answer_events FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_render_events cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_render_events FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_routing_decisions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_routing_decisions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_schema_migrations cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_schema_migrations FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_session_controls cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_session_controls FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_sessions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_sessions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_stimulus_deliveries cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_stimulus_deliveries FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_submission_receipts cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_submission_receipts FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_synthetic_cases cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_synthetic_cases FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_synthetic_execution_events cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_synthetic_execution_events FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_synthetic_execution_grants cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_synthetic_execution_grants FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_synthetic_import_records cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_synthetic_import_records FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_synthetic_import_retirements cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_synthetic_import_retirements FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_synthetic_import_runs cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_synthetic_import_runs FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: cq_synthetic_preview_grants cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.cq_synthetic_preview_grants FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: ee01_category_cells cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.ee01_category_cells FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: ee01_measurement_snapshots cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.ee01_measurement_snapshots FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: ee01_report_readbacks cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.ee01_report_readbacks FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: ee01_source_units cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.ee01_source_units FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_answer_revisions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_answer_revisions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_assessment_links cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_assessment_links FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_assessments cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_assessments FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_bdj_evaluations cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_bdj_evaluations FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_bdj_findings cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_bdj_findings FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_business_context_builds cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_business_context_builds FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_business_contexts cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_business_contexts FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_candidate_owner_reviews cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_candidate_owner_reviews FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_candidate_review_assignments cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_candidate_review_assignments FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_clarification_events cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_clarification_events FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_confirmation_snapshots cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_confirmation_snapshots FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_confirmed_uncertainties cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_confirmed_uncertainties FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_desired_options cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_desired_options FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_instrument_versions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_instrument_versions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_item_versions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_item_versions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_research_clarifications cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_research_clarifications FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_research_objective_sources cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_research_objective_sources FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_research_revisions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_research_revisions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_review_events cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_review_events FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_review_question_versions cp12_barrier; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp12_barrier BEFORE INSERT OR DELETE OR UPDATE ON public.m2_review_question_versions FOR EACH ROW EXECUTE FUNCTION cp12.write_barrier();


--
-- Name: m2_restored_v3_justification_decisions cp13b_additional_finding_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp13b_additional_finding_guard BEFORE INSERT ON public.m2_restored_v3_justification_decisions FOR EACH ROW EXECUTE FUNCTION public.cp13b_additional_finding_guard();


--
-- Name: m2_qg_authorizations cp13b_restored_authority_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp13b_restored_authority_guard BEFORE INSERT OR UPDATE ON public.m2_qg_authorizations FOR EACH ROW EXECUTE FUNCTION public.cp13b_restored_authority_guard();


--
-- Name: m2_qg_v7_execution_consents cp13b_restored_authority_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cp13b_restored_authority_guard BEFORE INSERT OR UPDATE ON public.m2_qg_v7_execution_consents FOR EACH ROW EXECUTE FUNCTION public.cp13b_restored_authority_guard();


--
-- Name: cq_answer_revisions cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_answer_revisions FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_campaigns cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_campaigns FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_consent_events cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_consent_events FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_lifecycle_events cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_lifecycle_events FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_manifest_releases cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_manifest_releases FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_participants cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_participants FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_presentations cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_presentations FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_question_assignments cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_question_assignments FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_rejected_answer_events cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_rejected_answer_events FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_render_events cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_render_events FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_routing_decisions cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_routing_decisions FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_session_controls cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_session_controls FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_stimulus_deliveries cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_stimulus_deliveries FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_submission_receipts cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_submission_receipts FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_synthetic_cases cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_synthetic_cases FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_synthetic_execution_events cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_synthetic_execution_events FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_synthetic_execution_grants cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_synthetic_execution_grants FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_synthetic_import_records cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_synthetic_import_records FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_synthetic_import_retirements cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_synthetic_import_retirements FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_synthetic_import_runs cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_synthetic_import_runs FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_synthetic_preview_grants cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.cq_synthetic_preview_grants FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: ee01_category_cells cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.ee01_category_cells FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: ee01_measurement_snapshots cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.ee01_measurement_snapshots FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: ee01_report_readbacks cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.ee01_report_readbacks FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: ee01_source_units cq_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_append_only BEFORE DELETE OR UPDATE ON public.ee01_source_units FOR EACH ROW EXECUTE FUNCTION public.cq_immutable_record();


--
-- Name: cq_release_authority_events cq_authority_binding; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_authority_binding BEFORE INSERT ON public.cq_release_authority_events FOR EACH ROW EXECUTE FUNCTION public.cq_release_authority_guard();


--
-- Name: cq_sessions cq_session_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_session_guard BEFORE UPDATE ON public.cq_sessions FOR EACH ROW EXECUTE FUNCTION public.cq_session_update_guard();


--
-- Name: cq_bank_versions cq_source_bank_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_source_bank_append_only BEFORE DELETE OR UPDATE ON public.cq_bank_versions FOR EACH ROW EXECUTE FUNCTION public.cq_source_bank_immutable_record();


--
-- Name: users cq_synthetic_login_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER cq_synthetic_login_guard BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.cq_synthetic_profile_guard();


--
-- Name: ee01_source_units ee01_source_binding; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER ee01_source_binding BEFORE INSERT ON public.ee01_source_units FOR EACH ROW EXECUTE FUNCTION public.ee01_source_binding_guard();


--
-- Name: cq_release_authority_events immutable_cq_authority; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER immutable_cq_authority BEFORE DELETE OR UPDATE ON public.cq_release_authority_events FOR EACH ROW EXECUTE FUNCTION public.m2_qg_v7_runs_append_only();


--
-- Name: m2_restored_v3_justification_decisions immutable_decisions; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER immutable_decisions BEFORE DELETE OR UPDATE ON public.m2_restored_v3_justification_decisions FOR EACH ROW EXECUTE FUNCTION public.m2_restored_v3_decisions_immutable();


--
-- Name: m2_qg_live_question_revisions immutable_live_revision; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER immutable_live_revision BEFORE DELETE OR UPDATE ON public.m2_qg_live_question_revisions FOR EACH ROW EXECUTE FUNCTION public.m2_qg_v7_runs_append_only();


--
-- Name: m2_qg_v7_pool_decisions immutable_pool_decisions; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER immutable_pool_decisions BEFORE DELETE OR UPDATE ON public.m2_qg_v7_pool_decisions FOR EACH ROW EXECUTE FUNCTION public.m2_qg_v7_runs_append_only();


--
-- Name: assessment_workflow_projection immutable_projection; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER immutable_projection BEFORE DELETE OR UPDATE ON public.assessment_workflow_projection FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_qg_live_question_revisions live_revision_binding; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER live_revision_binding BEFORE INSERT ON public.m2_qg_live_question_revisions FOR EACH ROW EXECUTE FUNCTION public.m2_qg_live_revision_guard();


--
-- Name: m2_answer_revisions m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_answer_revisions FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_bdj_evaluations m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_bdj_evaluations FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_bdj_findings m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_bdj_findings FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_business_contexts m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_business_contexts FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_clarification_events m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_clarification_events FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_confirmation_snapshots m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_confirmation_snapshots FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_confirmed_uncertainties m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_confirmed_uncertainties FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_review_events m2_bcb_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_append_only BEFORE DELETE OR UPDATE ON public.m2_review_events FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_confirmation_snapshots m2_bcb_confirmation_status; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_confirmation_status AFTER INSERT ON public.m2_confirmation_snapshots FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_initialize_status();


--
-- Name: m2_instrument_versions m2_bcb_instrument_version; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_instrument_version BEFORE DELETE OR UPDATE ON public.m2_instrument_versions FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_freeze_definition();


--
-- Name: m2_item_versions m2_bcb_item_version; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bcb_item_version BEFORE INSERT OR DELETE OR UPDATE ON public.m2_item_versions FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_freeze_definition();


--
-- Name: m2_bdj_objective_admissions m2_bdj_admission_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bdj_admission_append_only BEFORE DELETE OR UPDATE ON public.m2_bdj_objective_admissions FOR EACH ROW EXECUTE FUNCTION public.m2_bdj_admission_reject_mutation();


--
-- Name: m2_bdj_objective_proposals m2_bdj_proposal_source_binding_trg; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_bdj_proposal_source_binding_trg BEFORE INSERT OR UPDATE OF run_id, source_fingerprint ON public.m2_bdj_objective_proposals FOR EACH ROW EXECUTE FUNCTION public.m2_bdj_proposal_source_binding();


--
-- Name: m2_research_clarifications m2_clarification_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_clarification_append_only BEFORE DELETE OR UPDATE ON public.m2_research_clarifications FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_measurement_decisions m2_measurement_decisions_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_measurement_decisions_append_only BEFORE DELETE OR UPDATE ON public.m2_measurement_decisions FOR EACH ROW EXECUTE FUNCTION public.m2_phase3b_reject_mutation();


--
-- Name: m2_measurement_specs m2_measurement_specs_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_measurement_specs_append_only BEFORE DELETE OR UPDATE ON public.m2_measurement_specs FOR EACH ROW EXECUTE FUNCTION public.m2_phase3b_reject_mutation();


--
-- Name: m2_research_objective_sources m2_objective_source_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_objective_source_append_only BEFORE DELETE OR UPDATE ON public.m2_research_objective_sources FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_candidate_owner_reviews m2_owner_review_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_owner_review_append_only BEFORE DELETE OR UPDATE ON public.m2_candidate_owner_reviews FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_qg_active_question m2_qg_active_question_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_active_question_append_only BEFORE DELETE OR UPDATE ON public.m2_qg_active_question FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_qg_active_question m2_qg_active_question_one_live; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_active_question_one_live BEFORE INSERT ON public.m2_qg_active_question FOR EACH ROW EXECUTE FUNCTION public.m2_qg_active_question_one_live();


--
-- Name: m2_qg_authorizations m2_qg_authorization_guard_trg; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_authorization_guard_trg BEFORE DELETE OR UPDATE ON public.m2_qg_authorizations FOR EACH ROW EXECUTE FUNCTION public.m2_qg_authorization_guard();


--
-- Name: m2_qg_authorizations m2_qg_authorizations_authority_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_authorizations_authority_guard BEFORE INSERT ON public.m2_qg_authorizations FOR EACH ROW EXECUTE FUNCTION public.m2_qg_objective_authority_guard();


--
-- Name: m2_qg_candidates m2_qg_candidates_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_candidates_append_only BEFORE DELETE OR UPDATE ON public.m2_qg_candidates FOR EACH ROW EXECUTE FUNCTION public.m2_phase3b_reject_mutation();


--
-- Name: m2_qg_candidates m2_qg_candidates_authority_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_candidates_authority_guard BEFORE INSERT ON public.m2_qg_candidates FOR EACH ROW EXECUTE FUNCTION public.m2_qg_objective_authority_guard();


--
-- Name: m2_qg_consent_consumptions m2_qg_consent_consumption_guard_trg; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_consent_consumption_guard_trg BEFORE INSERT OR DELETE OR UPDATE ON public.m2_qg_consent_consumptions FOR EACH ROW EXECUTE FUNCTION public.m2_qg_consent_consumption_guard();


--
-- Name: m2_qg_consent_grants m2_qg_consent_guard_trg; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_consent_guard_trg BEFORE INSERT OR DELETE OR UPDATE ON public.m2_qg_consent_grants FOR EACH ROW EXECUTE FUNCTION public.m2_qg_consent_guard();


--
-- Name: m2_qg_candidate_reviews m2_qg_review_requires_intention_trg; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_review_requires_intention_trg BEFORE INSERT OR UPDATE ON public.m2_qg_candidate_reviews FOR EACH ROW EXECUTE FUNCTION public.m2_qg_review_requires_intention();


--
-- Name: m2_qg_v7_questions m2_qg_v7_questions_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_v7_questions_guard BEFORE DELETE OR UPDATE ON public.m2_qg_v7_questions FOR EACH ROW EXECUTE FUNCTION public.m2_qg_v7_questions_guard();


--
-- Name: m2_qg_v7_runs m2_qg_v7_runs_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_qg_v7_runs_append_only BEFORE DELETE OR UPDATE ON public.m2_qg_v7_runs FOR EACH ROW EXECUTE FUNCTION public.m2_qg_v7_runs_append_only();


--
-- Name: m2_review_question_versions m2_question_version_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_question_version_append_only BEFORE DELETE OR UPDATE ON public.m2_review_question_versions FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: m2_research_revisions m2_revision_append_only; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER m2_revision_append_only BEFORE DELETE OR UPDATE ON public.m2_research_revisions FOR EACH ROW EXECUTE FUNCTION public.m2_bcb_reject_mutation();


--
-- Name: cq_campaigns refresh_cq_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_cq_workflow AFTER INSERT ON public.cq_campaigns DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_cq_change();


--
-- Name: cq_sessions refresh_cq_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_cq_workflow AFTER INSERT ON public.cq_sessions DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_cq_change();


--
-- Name: cq_submission_receipts refresh_cq_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_cq_workflow AFTER INSERT ON public.cq_submission_receipts DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_cq_change();


--
-- Name: m2_assessments refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_assessments DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_bdj_evaluations refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_bdj_evaluations DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_bdj_findings refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_bdj_findings DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_business_context_builds refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_business_context_builds DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_business_contexts refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_business_contexts DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_candidate_owner_reviews refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_candidate_owner_reviews DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_clarification_events refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_clarification_events DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_confirmation_snapshots refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_confirmation_snapshots DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_desired_options refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_desired_options DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_research_clarifications refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_research_clarifications DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_research_objective_sources refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_research_objective_sources DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_research_revisions refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_research_revisions DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_review_events refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_review_events DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_review_question_versions refresh_workflow; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER refresh_workflow AFTER INSERT OR DELETE OR UPDATE ON public.m2_review_question_versions DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.m2_workflow_change();


--
-- Name: m2_qg_authorizations v7_authority_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER v7_authority_guard BEFORE INSERT OR UPDATE ON public.m2_qg_authorizations FOR EACH ROW EXECUTE FUNCTION public.m2_qg_v7_authority_guard();


--
-- Name: m2_qg_v7_execution_consents v7_execution_consent_guard; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER v7_execution_consent_guard BEFORE DELETE OR UPDATE ON public.m2_qg_v7_execution_consents FOR EACH ROW EXECUTE FUNCTION public.m2_qg_v7_execution_consent_guard();


--
