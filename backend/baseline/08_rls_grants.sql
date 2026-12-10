-- Generated from verified PostgreSQL 18.4 schema of Final_Location_Analysis.
-- Fresh-install baseline only. No credentials or owner information included.

-- Name: operations; Type: ROW SECURITY; Schema: cp12; Owner: -
--

ALTER TABLE cp12.operations ENABLE ROW LEVEL SECURITY;

--
-- Name: operations owner_scope; Type: POLICY; Schema: cp12; Owner: -
--

CREATE POLICY owner_scope ON cp12.operations FOR SELECT TO p1_m2_runtime USING ((owner_id = cp12.actor()));


--
-- Name: routing_design_candidates rd_candidates_app; Type: POLICY; Schema: project1; Owner: -
--

CREATE POLICY rd_candidates_app ON project1.routing_design_candidates TO sitewise_e2e USING (true) WITH CHECK (true);


--
-- Name: routing_design_events rd_events_app; Type: POLICY; Schema: project1; Owner: -
--

CREATE POLICY rd_events_app ON project1.routing_design_events TO sitewise_e2e USING (true) WITH CHECK (true);


--
-- Name: routing_design_rules rd_rules_app; Type: POLICY; Schema: project1; Owner: -
--

CREATE POLICY rd_rules_app ON project1.routing_design_rules TO sitewise_e2e USING (true) WITH CHECK (true);


--
-- Name: routing_design_candidates; Type: ROW SECURITY; Schema: project1; Owner: -
--

ALTER TABLE project1.routing_design_candidates ENABLE ROW LEVEL SECURITY;

--
-- Name: routing_design_events; Type: ROW SECURITY; Schema: project1; Owner: -
--

ALTER TABLE project1.routing_design_events ENABLE ROW LEVEL SECURITY;

--
-- Name: routing_design_rules; Type: ROW SECURITY; Schema: project1; Owner: -
--

ALTER TABLE project1.routing_design_rules ENABLE ROW LEVEL SECURITY;

--
-- Name: attempt_receipts; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.attempt_receipts ENABLE ROW LEVEL SECURITY;

--
-- Name: attempts; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.attempts ENABLE ROW LEVEL SECURITY;

--
-- Name: qg_explanation_audit audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY audit_read ON project1_ai.qg_explanation_audit FOR SELECT TO p1ai_audit USING (true);


--
-- Name: qg_explanation_audit_events audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY audit_read ON project1_ai.qg_explanation_audit_events FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_authorization_consumptions; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_authorization_consumptions ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_objective_dispositions; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_objective_dispositions ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_raw_responses; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_raw_responses ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_real_data_authorizations; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_real_data_authorizations ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_result_findings; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_result_findings ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_result_sources; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_result_sources ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_result_validations; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_result_validations ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_results; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_results ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_validation_diagnostics; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.bdj_validation_diagnostics ENABLE ROW LEVEL SECURITY;

--
-- Name: bdj_real_data_authorizations engine_all; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY engine_all ON project1_ai.bdj_real_data_authorizations TO p1ai_engine USING (true) WITH CHECK (true);


--
-- Name: explanation_result_validations; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.explanation_result_validations ENABLE ROW LEVEL SECURITY;

--
-- Name: explanation_results; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.explanation_results ENABLE ROW LEVEL SECURITY;

--
-- Name: finding_provenance; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.finding_provenance ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_objective_autogeneration; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.m2_objective_autogeneration ENABLE ROW LEVEL SECURITY;

--
-- Name: qg_explanation_audit owner_admin_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_admin_read ON project1_ai.qg_explanation_audit FOR SELECT TO p1ai_owner USING (true);


--
-- Name: qg_explanation_audit_events owner_admin_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_admin_read ON project1_ai.qg_explanation_audit_events FOR SELECT TO p1ai_owner USING (true);


--
-- Name: attempt_receipts owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.attempt_receipts USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: attempts owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.attempts USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_authorization_consumptions owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_authorization_consumptions USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_objective_dispositions owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_objective_dispositions USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_raw_responses owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_raw_responses USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_real_data_authorizations owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_real_data_authorizations FOR SELECT TO p1_m2_runtime USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = bdj_real_data_authorizations.assessment_id) AND (a.owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)))));


--
-- Name: bdj_result_findings owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_result_findings USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_result_sources owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_result_sources USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_result_validations owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_result_validations USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_results owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_results USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: bdj_validation_diagnostics owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.bdj_validation_diagnostics USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: explanation_result_validations owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.explanation_result_validations USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: explanation_results owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.explanation_results USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: finding_provenance owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.finding_provenance USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_objective_autogeneration owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.m2_objective_autogeneration USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: qg_dispatch_outcomes owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.qg_dispatch_outcomes USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: qg_explanation_audit owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.qg_explanation_audit USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: qg_explanation_audit_events owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.qg_explanation_audit_events USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: runs owner_scope; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY owner_scope ON project1_ai.runs USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: qg_dispatch_outcomes; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.qg_dispatch_outcomes ENABLE ROW LEVEL SECURITY;

--
-- Name: qg_explanation_audit; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.qg_explanation_audit ENABLE ROW LEVEL SECURITY;

--
-- Name: qg_explanation_audit_events; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.qg_explanation_audit_events ENABLE ROW LEVEL SECURITY;

--
-- Name: runs; Type: ROW SECURITY; Schema: project1_ai; Owner: -
--

ALTER TABLE project1_ai.runs ENABLE ROW LEVEL SECURITY;

--
-- Name: attempt_receipts technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.attempt_receipts FOR SELECT TO p1ai_audit USING (true);


--
-- Name: attempts technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.attempts FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_objective_dispositions technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_objective_dispositions FOR SELECT USING (true);


--
-- Name: bdj_raw_responses technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_raw_responses FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_real_data_authorizations technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_real_data_authorizations FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_result_findings technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_result_findings FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_result_sources technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_result_sources FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_result_validations technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_result_validations FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_results technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_results FOR SELECT TO p1ai_audit USING (true);


--
-- Name: bdj_validation_diagnostics technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.bdj_validation_diagnostics FOR SELECT USING (true);


--
-- Name: explanation_result_validations technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.explanation_result_validations FOR SELECT TO p1ai_audit USING (true);


--
-- Name: explanation_results technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.explanation_results FOR SELECT TO p1ai_audit USING (true);


--
-- Name: finding_provenance technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.finding_provenance FOR SELECT TO p1ai_audit USING (true);


--
-- Name: m2_objective_autogeneration technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.m2_objective_autogeneration FOR SELECT USING (true);


--
-- Name: runs technical_audit_read; Type: POLICY; Schema: project1_ai; Owner: -
--

CREATE POLICY technical_audit_read ON project1_ai.runs FOR SELECT TO p1ai_audit USING (true);


--
-- Name: assessment_workflow_projection; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.assessment_workflow_projection ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_answer_revisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_answer_revisions ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_release_authority_events cq_authority_owner; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_authority_owner ON public.cq_release_authority_events USING (((owner_user_id = public.project1_actor()) OR ((scope = 'FIELDING'::text) AND (EXISTS ( SELECT 1
   FROM public.cq_participants p
  WHERE ((p.campaign_id = cq_release_authority_events.campaign_id) AND (p.respondent_user_id = public.project1_actor()))))))) WITH CHECK (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.cq_campaigns c
  WHERE ((c.id = cq_release_authority_events.campaign_id) AND (c.owner_user_id = public.project1_actor()) AND (c.release_id = cq_release_authority_events.release_id) AND (c.assessment_id = cq_release_authority_events.assessment_id))))));


--
-- Name: cq_bank_versions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_bank_versions ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_campaigns; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_campaigns ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_collection_state; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_collection_state ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_collection_state cq_collection_state_owner_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_collection_state_owner_insert ON public.cq_collection_state FOR INSERT TO p1_ee01_runtime WITH CHECK ((EXISTS ( SELECT 1
   FROM public.cq_campaigns c
  WHERE ((c.id = cq_collection_state.campaign_id) AND ((c.owner_user_id)::text = current_setting('project1.actor_id'::text, true))))));


--
-- Name: cq_collection_state cq_collection_state_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_collection_state_owner_read ON public.cq_collection_state FOR SELECT TO p1_ee01_runtime USING ((EXISTS ( SELECT 1
   FROM public.cq_campaigns c
  WHERE ((c.id = cq_collection_state.campaign_id) AND ((c.owner_user_id)::text = current_setting('project1.actor_id'::text, true))))));


--
-- Name: cq_collection_state cq_collection_state_owner_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_collection_state_owner_update ON public.cq_collection_state FOR UPDATE TO p1_ee01_runtime USING ((EXISTS ( SELECT 1
   FROM public.cq_campaigns c
  WHERE ((c.id = cq_collection_state.campaign_id) AND ((c.owner_user_id)::text = current_setting('project1.actor_id'::text, true)))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.cq_campaigns c
  WHERE ((c.id = cq_collection_state.campaign_id) AND ((c.owner_user_id)::text = current_setting('project1.actor_id'::text, true))))));


--
-- Name: cq_collection_state cq_collection_state_publisher_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_collection_state_publisher_read ON public.cq_collection_state FOR SELECT TO p1_cq_publisher USING ((EXISTS ( SELECT 1
   FROM public.cq_campaigns c
  WHERE ((c.id = cq_collection_state.campaign_id) AND ((c.owner_user_id)::text = current_setting('project1.actor_id'::text, true))))));


--
-- Name: cq_consent_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_consent_events ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_effective_answers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_effective_answers ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_lifecycle_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_lifecycle_events ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_manifest_releases; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_manifest_releases ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_campaigns cq_owner_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_owner_insert ON public.cq_campaigns FOR INSERT TO p1_ee01_runtime WITH CHECK ((((owner_user_id)::text = current_setting('project1.actor_id'::text, true)) AND public.cq_assessment_owned_by_actor(assessment_id)));


--
-- Name: cq_participants cq_owner_invite_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_owner_invite_insert ON public.cq_participants FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_campaign_owned_by_actor(campaign_id));


--
-- Name: cq_campaigns cq_participant_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_participant_read ON public.cq_campaigns FOR SELECT TO p1_ee01_runtime USING (public.cq_actor_is_participant(id));


--
-- Name: cq_participants; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_participants ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_presentations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_presentations ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_question_assignments cq_publisher_assignment_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_assignment_insert ON public.cq_question_assignments FOR INSERT TO p1_cq_publisher WITH CHECK (public.cq_publication_release_owned(release_id));


--
-- Name: cq_question_assignments cq_publisher_assignment_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_assignment_read ON public.cq_question_assignments FOR SELECT TO p1_cq_publisher USING (public.cq_publication_release_owned(release_id));


--
-- Name: cq_bank_versions cq_publisher_bank_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_bank_insert ON public.cq_bank_versions FOR INSERT TO p1_cq_publisher WITH CHECK ((NULLIF(current_setting('project1.actor_id'::text, true), ''::text) IS NOT NULL));


--
-- Name: cq_bank_versions cq_publisher_bank_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_bank_read ON public.cq_bank_versions FOR SELECT TO p1_cq_publisher USING (((version)::text IN ( SELECT (cq_manifest_releases.manifest_json ->> 'bank_version'::text)
   FROM public.cq_manifest_releases)));


--
-- Name: cq_campaigns cq_publisher_campaign_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_campaign_insert ON public.cq_campaigns FOR INSERT TO p1_cq_publisher WITH CHECK ((((owner_user_id)::text = current_setting('project1.actor_id'::text, true)) AND public.cq_assessment_owned_by_actor(assessment_id) AND public.cq_publication_release_owned(release_id)));


--
-- Name: cq_campaigns cq_publisher_campaign_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_campaign_read ON public.cq_campaigns FOR SELECT TO p1_cq_publisher USING (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)));


--
-- Name: cq_manifest_releases cq_publisher_release_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_release_insert ON public.cq_manifest_releases FOR INSERT TO p1_cq_publisher WITH CHECK (public.cq_publication_manifest_owned(manifest_json));


--
-- Name: cq_manifest_releases cq_publisher_release_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_publisher_release_read ON public.cq_manifest_releases FOR SELECT TO p1_cq_publisher USING (public.cq_publication_manifest_owned(manifest_json));


--
-- Name: cq_question_assignments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_question_assignments ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_rejected_answer_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_rejected_answer_events ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_release_authority_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_release_authority_events ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_render_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_render_events ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_answer_revisions cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_answer_revisions FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_consent_events cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_consent_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_effective_answers cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_effective_answers FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_lifecycle_events cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_lifecycle_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_presentations cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_presentations FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_rejected_answer_events cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_rejected_answer_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_render_events cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_render_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_routing_decisions cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_routing_decisions FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_session_controls cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_session_controls FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_sessions cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_sessions FOR INSERT TO p1_ee01_runtime WITH CHECK ((((respondent_user_id)::text = current_setting('project1.actor_id'::text, true)) AND (release_id = public.cq_participant_campaign_release(campaign_id))));


--
-- Name: cq_stimulus_deliveries cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_stimulus_deliveries FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_submission_receipts cq_respondent_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_insert ON public.cq_submission_receipts FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_effective_answers cq_respondent_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_update ON public.cq_effective_answers FOR UPDATE TO p1_ee01_runtime USING (public.cq_session_respondent(session_id)) WITH CHECK (public.cq_session_respondent(session_id));


--
-- Name: cq_sessions cq_respondent_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY cq_respondent_update ON public.cq_sessions FOR UPDATE TO p1_ee01_runtime USING (public.cq_session_respondent(id)) WITH CHECK (public.cq_session_respondent(id));


--
-- Name: cq_routing_decisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_routing_decisions ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_session_controls; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_session_controls ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_sessions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_stimulus_deliveries; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_stimulus_deliveries ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_submission_receipts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_submission_receipts ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_synthetic_cases; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_synthetic_cases ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_synthetic_execution_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_synthetic_execution_events ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_synthetic_execution_grants; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_synthetic_execution_grants ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_synthetic_import_records; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_synthetic_import_records ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_synthetic_import_retirements; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_synthetic_import_retirements ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_synthetic_import_runs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_synthetic_import_runs ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_synthetic_preview_grants; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cq_synthetic_preview_grants ENABLE ROW LEVEL SECURITY;

--
-- Name: ee01_category_cells ee01_actor; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_actor ON public.ee01_category_cells TO p1_ee01_runtime USING ((snapshot_id IN ( SELECT ee01_measurement_snapshots.id
   FROM public.ee01_measurement_snapshots))) WITH CHECK ((snapshot_id IN ( SELECT ee01_measurement_snapshots.id
   FROM public.ee01_measurement_snapshots)));


--
-- Name: ee01_measurement_snapshots ee01_actor; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_actor ON public.ee01_measurement_snapshots TO p1_ee01_runtime USING (((owner_user_id)::text = current_setting('project1.actor_id'::text, true))) WITH CHECK ((((owner_user_id)::text = current_setting('project1.actor_id'::text, true)) AND (EXISTS ( SELECT 1
   FROM public.cq_campaigns c
  WHERE ((c.id = ee01_measurement_snapshots.campaign_id) AND (c.assessment_id = ee01_measurement_snapshots.assessment_id) AND (c.release_id = ee01_measurement_snapshots.release_id))))));


--
-- Name: ee01_report_readbacks ee01_actor; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_actor ON public.ee01_report_readbacks TO p1_ee01_runtime USING ((snapshot_id IN ( SELECT ee01_measurement_snapshots.id
   FROM public.ee01_measurement_snapshots))) WITH CHECK ((snapshot_id IN ( SELECT ee01_measurement_snapshots.id
   FROM public.ee01_measurement_snapshots)));


--
-- Name: ee01_source_units ee01_actor; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_actor ON public.ee01_source_units TO p1_ee01_runtime USING ((snapshot_id IN ( SELECT ee01_measurement_snapshots.id
   FROM public.ee01_measurement_snapshots))) WITH CHECK ((snapshot_id IN ( SELECT ee01_measurement_snapshots.id
   FROM public.ee01_measurement_snapshots)));


--
-- Name: ee01_category_cells; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ee01_category_cells ENABLE ROW LEVEL SECURITY;

--
-- Name: ee01_measurement_snapshots; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ee01_measurement_snapshots ENABLE ROW LEVEL SECURITY;

--
-- Name: cq_answer_revisions ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_answer_revisions FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_bank_versions ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_bank_versions FOR SELECT TO p1_ee01_runtime USING (((version)::text IN ( SELECT (cq_manifest_releases.manifest_json ->> 'bank_version'::text)
   FROM public.cq_manifest_releases)));


--
-- Name: cq_campaigns ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_campaigns FOR SELECT TO p1_ee01_runtime USING (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)));


--
-- Name: cq_consent_events ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_consent_events FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_lifecycle_events ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_lifecycle_events FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_manifest_releases ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_manifest_releases FOR SELECT TO p1_ee01_runtime USING ((id IN ( SELECT cq_campaigns.release_id
   FROM public.cq_campaigns)));


--
-- Name: cq_presentations ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_presentations FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_question_assignments ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_question_assignments FOR SELECT TO p1_ee01_runtime USING ((release_id IN ( SELECT cq_campaigns.release_id
   FROM public.cq_campaigns)));


--
-- Name: cq_rejected_answer_events ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_rejected_answer_events FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_render_events ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_render_events FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_session_controls ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_session_controls FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_sessions ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_sessions FOR SELECT TO p1_ee01_runtime USING ((public.cq_campaign_owned_by_actor(campaign_id) OR public.cq_session_respondent(id) OR public.cq_synthetic_can_read('cq_campaigns'::text, campaign_id)));


--
-- Name: cq_stimulus_deliveries ee01_owner_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ee01_owner_read ON public.cq_stimulus_deliveries FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: ee01_report_readbacks; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ee01_report_readbacks ENABLE ROW LEVEL SECURITY;

--
-- Name: ee01_source_units; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ee01_source_units ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_research_clarifications insert_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY insert_scope ON public.m2_research_clarifications FOR INSERT WITH CHECK ((objective_id IN ( SELECT m2_confirmed_uncertainties.id
   FROM public.m2_confirmed_uncertainties)));


--
-- Name: m2_research_objective_sources insert_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY insert_scope ON public.m2_research_objective_sources FOR INSERT WITH CHECK ((objective_id IN ( SELECT m2_confirmed_uncertainties.id
   FROM public.m2_confirmed_uncertainties)));


--
-- Name: m2_research_revisions insert_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY insert_scope ON public.m2_research_revisions FOR INSERT WITH CHECK ((parent_id IN ( SELECT m2_confirmed_uncertainties.id
   FROM public.m2_confirmed_uncertainties)));


--
-- Name: m2_answer_revisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_answer_revisions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_assessment_links; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_assessment_links ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_assessments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_assessments ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_bdj_evaluations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_bdj_evaluations ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_bdj_findings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_bdj_findings ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_bdj_objective_admissions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_bdj_objective_admissions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_bdj_objective_decisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_bdj_objective_decisions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_bdj_objective_proposals; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_bdj_objective_proposals ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_business_context_builds; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_business_context_builds ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_business_contexts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_business_contexts ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_candidate_owner_reviews; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_candidate_owner_reviews ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_candidate_review_assignments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_candidate_review_assignments ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_clarification_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_clarification_events ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_confirmation_snapshots; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_confirmation_snapshots ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_confirmed_uncertainties; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_confirmed_uncertainties ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_desired_options; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_desired_options ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_instrument_versions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_instrument_versions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_item_versions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_item_versions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_measurement_decisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_measurement_decisions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_measurement_specs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_measurement_specs ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_active_question; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_active_question ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_authorizations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_authorizations ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_candidate_reviews; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_candidate_reviews ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_candidates; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_candidates ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_consent_consumptions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_consent_consumptions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_consent_grants; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_consent_grants ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_live_question_revisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_live_question_revisions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_recovery_exceptions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_recovery_exceptions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_v7_execution_consents; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_v7_execution_consents ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_v7_pool_decisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_v7_pool_decisions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_v7_questions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_v7_questions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_qg_v7_runs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_v7_runs ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_research_clarifications; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_research_clarifications ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_research_objective_sources; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_research_objective_sources ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_research_revisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_research_revisions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_restored_v3_justification_decisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_restored_v3_justification_decisions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_review_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_review_events ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_review_question_versions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.m2_review_question_versions ENABLE ROW LEVEL SECURITY;

--
-- Name: m2_restored_v3_justification_decisions owned_decisions; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owned_decisions ON public.m2_restored_v3_justification_decisions USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_restored_v3_justification_decisions.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK (((decided_by = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM (public.m2_assessments a
     JOIN public.m2_confirmation_snapshots c ON ((c.assessment_id = a.id)))
  WHERE ((a.id = m2_restored_v3_justification_decisions.assessment_id) AND (c.id = m2_restored_v3_justification_decisions.confirmation_id) AND (c.assessment_revision = m2_restored_v3_justification_decisions.assessment_revision) AND (a.revision = m2_restored_v3_justification_decisions.assessment_revision) AND (a.confirmed_revision = m2_restored_v3_justification_decisions.assessment_revision) AND (a.owner_user_id = m2_restored_v3_justification_decisions.decided_by))))));


--
-- Name: m2_qg_v7_questions owned_questions; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owned_questions ON public.m2_qg_v7_questions USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_v7_questions.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_v7_questions.assessment_id) AND (a.owner_user_id = public.project1_actor()))))));


--
-- Name: m2_qg_v7_runs owned_runs; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owned_runs ON public.m2_qg_v7_runs USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_v7_runs.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_v7_runs.assessment_id) AND (a.owner_user_id = public.project1_actor()))))));


--
-- Name: assessment_workflow_projection owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.assessment_workflow_projection USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_answer_revisions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_answer_revisions USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_answer_revisions.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_answer_revisions.assessment_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_assessment_links owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_assessment_links USING ((user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_assessments owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_assessments USING ((owner_user_id = public.project1_actor())) WITH CHECK ((owner_user_id = public.project1_actor()));


--
-- Name: m2_bdj_evaluations owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_bdj_evaluations USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_bdj_evaluations.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_bdj_evaluations.assessment_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_bdj_findings owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_bdj_findings USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_bdj_findings.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_bdj_findings.assessment_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_bdj_objective_admissions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_bdj_objective_admissions USING ((actor_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((actor_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_bdj_objective_decisions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_bdj_objective_decisions USING ((decided_by = public.project1_actor())) WITH CHECK ((decided_by = public.project1_actor()));


--
-- Name: m2_bdj_objective_proposals owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_bdj_objective_proposals USING (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_bdj_objective_proposals.assessment_id) AND (a.owner_user_id = public.project1_actor())))))) WITH CHECK (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_bdj_objective_proposals.assessment_id) AND (a.owner_user_id = public.project1_actor()))))));


--
-- Name: m2_business_context_builds owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_business_context_builds USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_business_context_builds.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_business_context_builds.assessment_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_business_contexts owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_business_contexts USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_business_contexts.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_business_contexts.assessment_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_candidate_owner_reviews owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_candidate_owner_reviews FOR SELECT USING ((candidate_id IN ( SELECT m2_review_question_versions.id
   FROM public.m2_review_question_versions)));


--
-- Name: m2_clarification_events owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_clarification_events USING ((assessment_id IN ( SELECT m2_assessments.id
   FROM public.m2_assessments))) WITH CHECK ((assessment_id IN ( SELECT m2_assessments.id
   FROM public.m2_assessments)));


--
-- Name: m2_confirmation_snapshots owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_confirmation_snapshots USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_confirmation_snapshots.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_confirmation_snapshots.assessment_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_confirmed_uncertainties owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_confirmed_uncertainties USING ((EXISTS ( SELECT 1
   FROM (public.m2_confirmation_snapshots s
     JOIN public.m2_assessments a ON ((a.id = s.assessment_id)))
  WHERE ((s.id = m2_confirmed_uncertainties.confirmation_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM (public.m2_confirmation_snapshots s
     JOIN public.m2_assessments a ON ((a.id = s.assessment_id)))
  WHERE ((s.id = m2_confirmed_uncertainties.confirmation_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_desired_options owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_desired_options FOR SELECT USING ((question_version IN ( SELECT m2_review_question_versions.id
   FROM public.m2_review_question_versions)));


--
-- Name: m2_measurement_decisions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_measurement_decisions USING ((actor_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((actor_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_measurement_specs owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_measurement_specs USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_active_question owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_active_question USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_authorizations owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_authorizations USING ((issued_by = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((issued_by = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_candidate_reviews owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_candidate_reviews USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_candidates owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_candidates USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_consent_consumptions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_consent_consumptions USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_consent_grants owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_consent_grants USING ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((owner_user_id = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_live_question_revisions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_live_question_revisions USING (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_live_question_revisions.assessment_id) AND (a.owner_user_id = public.project1_actor())))))) WITH CHECK (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_live_question_revisions.assessment_id) AND (a.owner_user_id = public.project1_actor()))))));


--
-- Name: m2_qg_recovery_exceptions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_recovery_exceptions USING ((authorized_by = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid)) WITH CHECK ((authorized_by = (NULLIF(current_setting('project1.actor_id'::text, true), ''::text))::uuid));


--
-- Name: m2_qg_v7_execution_consents owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_v7_execution_consents USING (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_v7_execution_consents.assessment_id) AND (a.owner_user_id = public.project1_actor())))))) WITH CHECK (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM ((((public.m2_assessments a
     JOIN public.m2_confirmation_snapshots s ON ((s.assessment_id = a.id)))
     JOIN public.m2_business_contexts c ON (((c.assessment_id = a.id) AND (c.confirmation_id = s.id))))
     JOIN public.m2_business_context_builds b ON (((b.assessment_id = a.id) AND (b.confirmation_id = s.id) AND (b.context_id = c.context_id))))
     JOIN public.m2_instrument_versions i ON (((i.id = a.instrument_id) AND ((i.approval_state)::text = 'AUTHORIZED'::text))))
  WHERE ((a.id = m2_qg_v7_execution_consents.assessment_id) AND (a.owner_user_id = public.project1_actor()) AND (a.revision = m2_qg_v7_execution_consents.assessment_revision) AND (a.confirmed_revision = a.revision) AND (s.id = m2_qg_v7_execution_consents.confirmation_id) AND (s.assessment_revision = a.revision) AND (c.context_id = m2_qg_v7_execution_consents.context_id) AND ((c.packet_hash)::text = m2_qg_v7_execution_consents.context_packet_hash) AND ((c.snapshot_digest)::text = (s.snapshot_digest)::text) AND ((c.lifecycle_status)::text = 'PERSISTED'::text) AND (c.assessment_revision = a.revision) AND (b.assessment_revision = a.revision) AND ((b.status)::text = 'PERSISTED'::text))))));


--
-- Name: m2_qg_v7_pool_decisions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_qg_v7_pool_decisions USING (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_qg_v7_pool_decisions.assessment_id) AND (a.owner_user_id = public.project1_actor())))))) WITH CHECK (((owner_user_id = public.project1_actor()) AND (EXISTS ( SELECT 1
   FROM public.m2_qg_v7_questions q
  WHERE ((q.question_row_id = m2_qg_v7_pool_decisions.question_row_id) AND (q.assessment_id = m2_qg_v7_pool_decisions.assessment_id) AND (q.owner_user_id = public.project1_actor()))))));


--
-- Name: m2_research_clarifications owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_research_clarifications FOR SELECT USING ((objective_id IN ( SELECT m2_confirmed_uncertainties.id
   FROM public.m2_confirmed_uncertainties)));


--
-- Name: m2_research_objective_sources owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_research_objective_sources FOR SELECT USING ((objective_id IN ( SELECT m2_confirmed_uncertainties.id
   FROM public.m2_confirmed_uncertainties)));


--
-- Name: m2_research_revisions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_research_revisions FOR SELECT USING ((parent_id IN ( SELECT m2_confirmed_uncertainties.id
   FROM public.m2_confirmed_uncertainties)));


--
-- Name: m2_review_events owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_review_events USING ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_review_events.assessment_id) AND (a.owner_user_id = public.project1_actor()))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM public.m2_assessments a
  WHERE ((a.id = m2_review_events.assessment_id) AND (a.owner_user_id = public.project1_actor())))));


--
-- Name: m2_review_question_versions owner_scope; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY owner_scope ON public.m2_review_question_versions FOR SELECT USING ((objective_id IN ( SELECT m2_confirmed_uncertainties.id
   FROM public.m2_confirmed_uncertainties)));


--
-- Name: m2_instrument_versions reference_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reference_read ON public.m2_instrument_versions FOR SELECT USING (true);


--
-- Name: m2_item_versions reference_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY reference_read ON public.m2_item_versions FOR SELECT USING (true);


--
-- Name: cq_campaigns synthetic_campaign_grant; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_campaign_grant ON public.cq_campaigns FOR SELECT TO p1_ee01_runtime USING (public.cq_synthetic_can_read('cq_campaigns'::text, id));


--
-- Name: cq_synthetic_preview_grants synthetic_developer_self; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_developer_self ON public.cq_synthetic_preview_grants FOR SELECT TO p1_ee01_runtime USING (((developer_user_id)::text = current_setting('project1.actor_id'::text, true)));


--
-- Name: cq_synthetic_execution_events synthetic_execution_append; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_append ON public.cq_synthetic_execution_events FOR INSERT TO p1_ee01_runtime WITH CHECK ((public.cq_synthetic_can_execute(session_id) AND ((developer_user_id)::text = current_setting('project1.actor_id'::text, true))));


--
-- Name: cq_answer_revisions synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_answer_revisions FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_consent_events synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_consent_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_effective_answers synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_effective_answers FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_lifecycle_events synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_lifecycle_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_presentations synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_presentations FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_rejected_answer_events synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_rejected_answer_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_render_events synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_render_events FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_routing_decisions synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_routing_decisions FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_stimulus_deliveries synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_stimulus_deliveries FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_submission_receipts synthetic_execution_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_insert ON public.cq_submission_receipts FOR INSERT TO p1_ee01_runtime WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_participants synthetic_execution_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_read ON public.cq_participants FOR SELECT TO p1_ee01_runtime USING ((public.cq_campaign_owned_by_actor(campaign_id) OR ((respondent_user_id)::text = current_setting('project1.actor_id'::text, true)) OR public.cq_synthetic_can_read('cq_campaigns'::text, campaign_id)));


--
-- Name: cq_routing_decisions synthetic_execution_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_read ON public.cq_routing_decisions FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_synthetic_cases synthetic_execution_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_read ON public.cq_synthetic_cases FOR SELECT TO p1_ee01_runtime USING ((run_id IN ( SELECT cq_synthetic_execution_grants.run_id
   FROM public.cq_synthetic_execution_grants)));


--
-- Name: cq_synthetic_execution_events synthetic_execution_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_read ON public.cq_synthetic_execution_events FOR SELECT TO p1_ee01_runtime USING ((run_id IN ( SELECT cq_synthetic_execution_grants.run_id
   FROM public.cq_synthetic_execution_grants)));


--
-- Name: cq_synthetic_execution_grants synthetic_execution_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_read ON public.cq_synthetic_execution_grants FOR SELECT TO p1_ee01_runtime USING (((developer_user_id)::text = current_setting('project1.actor_id'::text, true)));


--
-- Name: cq_effective_answers synthetic_execution_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_update ON public.cq_effective_answers FOR UPDATE TO p1_ee01_runtime USING (public.cq_synthetic_can_execute(session_id)) WITH CHECK (public.cq_synthetic_can_execute(session_id));


--
-- Name: cq_sessions synthetic_execution_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_execution_update ON public.cq_sessions FOR UPDATE TO p1_ee01_runtime USING (public.cq_synthetic_can_execute(id)) WITH CHECK (public.cq_synthetic_can_execute(id));


--
-- Name: ee01_measurement_snapshots synthetic_generated_snapshot_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_generated_snapshot_read ON public.ee01_measurement_snapshots FOR SELECT TO p1_ee01_runtime USING (((scope = 'ISOLATED_TEST'::text) AND ((metadata_json ->> 'origin'::text) = 'SYNTHETIC_TEST'::text) AND ((metadata_json ->> 'real_reportable'::text) = 'false'::text) AND ((metadata_json ->> 'synthetic_run_id'::text) IN ( SELECT (cq_synthetic_preview_grants.run_id)::text AS run_id
   FROM public.cq_synthetic_preview_grants))));


--
-- Name: cq_synthetic_import_runs synthetic_granted_run; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_granted_run ON public.cq_synthetic_import_runs FOR SELECT TO p1_ee01_runtime USING ((run_id IN ( SELECT cq_synthetic_preview_grants.run_id
   FROM public.cq_synthetic_preview_grants)));


--
-- Name: cq_synthetic_import_records synthetic_owner; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_owner ON public.cq_synthetic_import_records FOR SELECT TO p1_ee01_runtime USING ((run_id IN ( SELECT cq_synthetic_import_runs.run_id
   FROM public.cq_synthetic_import_runs)));


--
-- Name: cq_synthetic_import_retirements synthetic_owner; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_owner ON public.cq_synthetic_import_retirements FOR SELECT TO p1_ee01_runtime USING ((run_id IN ( SELECT cq_synthetic_import_runs.run_id
   FROM public.cq_synthetic_import_runs)));


--
-- Name: cq_synthetic_import_runs synthetic_owner; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_owner ON public.cq_synthetic_import_runs FOR SELECT TO p1_ee01_runtime USING (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)));


--
-- Name: cq_effective_answers synthetic_owner_inspection; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_owner_inspection ON public.cq_effective_answers FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: cq_submission_receipts synthetic_owner_inspection; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_owner_inspection ON public.cq_submission_receipts FOR SELECT TO p1_ee01_runtime USING ((session_id IN ( SELECT cq_sessions.id
   FROM public.cq_sessions)));


--
-- Name: ee01_measurement_snapshots synthetic_snapshot_grant; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY synthetic_snapshot_grant ON public.ee01_measurement_snapshots FOR SELECT TO p1_ee01_runtime USING (public.cq_synthetic_can_read('ee01_measurement_snapshots'::text, id));


--
-- PostgreSQL database dump complete
--

-- Privileges captured from the verified schema (no passwords).
GRANT USAGE ON SCHEMA cp12 TO p1_m2_runtime;
GRANT USAGE ON SCHEMA project1 TO sitewise_e2e;
GRANT USAGE ON SCHEMA project1_ai TO p1ai_engine;
GRANT USAGE ON SCHEMA project1_ai TO p1_m2_runtime;
GRANT USAGE ON SCHEMA project1_ai TO p1ai_runtime;
GRANT USAGE ON SCHEMA project1_ai TO p1ai_audit;
GRANT USAGE ON SCHEMA project1_ai TO p1ai_owner;
REVOKE ALL ON FUNCTION cp12.actor() FROM PUBLIC;
GRANT ALL ON FUNCTION cp12.actor() TO p1_m2_runtime;
REVOKE ALL ON FUNCTION cp12.complete(k uuid, a uuid, market_proof text) FROM PUBLIC;
GRANT ALL ON FUNCTION cp12.complete(k uuid, a uuid, market_proof text) TO p1_m2_runtime;
REVOKE ALL ON FUNCTION cp12.gate_key() FROM PUBLIC;
GRANT ALL ON FUNCTION cp12.gate_key() TO p1_m2_runtime;
GRANT ALL ON FUNCTION cp12.gate_key() TO p1ai_runtime;
REVOKE ALL ON FUNCTION cp12.inspect(a uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION cp12.inspect(a uuid) TO p1_m2_runtime;
REVOKE ALL ON FUNCTION cp12.market_barrier() FROM PUBLIC;
GRANT ALL ON FUNCTION cp12.market_barrier() TO p1_m2_runtime;
GRANT ALL ON FUNCTION cp12.market_barrier() TO p1ai_runtime;
REVOKE ALL ON FUNCTION cp12.proof(stage text, k uuid, a uuid, actor uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION cp12.remove_draft(k uuid, a uuid, market_proof text) FROM PUBLIC;
GRANT ALL ON FUNCTION cp12.remove_draft(k uuid, a uuid, market_proof text) TO p1_m2_runtime;
REVOKE ALL ON FUNCTION cp12.reserve(k uuid, a uuid, market_proof text) FROM PUBLIC;
GRANT ALL ON FUNCTION cp12.reserve(k uuid, a uuid, market_proof text) TO p1_m2_runtime;
REVOKE ALL ON FUNCTION cp12.write_barrier() FROM PUBLIC;
REVOKE ALL ON FUNCTION project1_ai.bdj_consumption_owner_guard() FROM PUBLIC;
GRANT ALL ON FUNCTION project1_ai.bdj_real_auth_guard() TO p1ai_engine;
GRANT ALL ON FUNCTION project1_ai.deny_mutation() TO p1ai_engine;
REVOKE ALL ON FUNCTION public.cp13b_additional_finding_guard() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.cp13b_restored_authority_guard() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.cq_actor_is_participant(cid uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_actor_is_participant(cid uuid) TO p1_ee01_runtime;
REVOKE ALL ON FUNCTION public.cq_assessment_owned_by_actor(aid uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_assessment_owned_by_actor(aid uuid) TO p1_ee01_runtime;
GRANT ALL ON FUNCTION public.cq_assessment_owned_by_actor(aid uuid) TO p1_cq_publisher;
REVOKE ALL ON FUNCTION public.cq_campaign_owned_by_actor(cid uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_campaign_owned_by_actor(cid uuid) TO p1_ee01_runtime;
GRANT ALL ON FUNCTION public.cq_campaign_owned_by_actor(cid uuid) TO p1_cq_publisher;
REVOKE ALL ON FUNCTION public.cq_collection_closed(p_campaign_id uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_collection_closed(p_campaign_id uuid) TO p1_ee01_runtime;
REVOKE ALL ON FUNCTION public.cq_is_synthetic_campaign(cid uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_is_synthetic_campaign(cid uuid) TO p1_ee01_runtime;
REVOKE ALL ON FUNCTION public.cq_participant_campaign_release(cid uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_participant_campaign_release(cid uuid) TO p1_ee01_runtime;
REVOKE ALL ON FUNCTION public.cq_publication_manifest_owned(m jsonb) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_publication_manifest_owned(m jsonb) TO p1_cq_publisher;
REVOKE ALL ON FUNCTION public.cq_publication_release_owned(r uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_publication_release_owned(r uuid) TO p1_cq_publisher;
REVOKE ALL ON FUNCTION public.cq_session_respondent(sid uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_session_respondent(sid uuid) TO p1_ee01_runtime;
REVOKE ALL ON FUNCTION public.cq_synthetic_can_execute(sid uuid) FROM PUBLIC;
GRANT ALL ON FUNCTION public.cq_synthetic_can_execute(sid uuid) TO p1_ee01_runtime;
REVOKE ALL ON FUNCTION public.cq_synthetic_profile_guard() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.m2_workflow_cq_change() FROM PUBLIC;
GRANT ALL ON FUNCTION public.m2_workflow_cq_change() TO p1_cq_publisher;
REVOKE ALL ON FUNCTION public.refresh_m2_workflow(aid uuid) FROM PUBLIC;
GRANT SELECT ON TABLE cp12.operations TO p1_m2_runtime;
GRANT SELECT ON TABLE project1.rd_schema_migrations TO sitewise_e2e;
GRANT SELECT,INSERT,UPDATE ON TABLE project1.routing_design_candidates TO sitewise_e2e;
GRANT SELECT,INSERT ON TABLE project1.routing_design_events TO sitewise_e2e;
GRANT SELECT,INSERT,UPDATE ON TABLE project1.routing_design_rules TO sitewise_e2e;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.attempt_receipts TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.attempt_receipts TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.attempts TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.attempts TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_authorization_consumptions TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.bdj_authorization_consumptions TO p1ai_runtime;
GRANT SELECT ON TABLE project1_ai.bdj_authorization_consumptions TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_objective_dispositions TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.bdj_objective_dispositions TO p1ai_runtime;
GRANT SELECT ON TABLE project1_ai.bdj_objective_dispositions TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_raw_responses TO p1ai_engine;
GRANT INSERT ON TABLE project1_ai.bdj_raw_responses TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_real_data_authorizations TO p1ai_engine;
GRANT SELECT ON TABLE project1_ai.bdj_real_data_authorizations TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_result_findings TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.bdj_result_findings TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_result_sources TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.bdj_result_sources TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_result_validations TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.bdj_result_validations TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_results TO p1ai_engine;
GRANT SELECT ON TABLE project1_ai.bdj_results TO p1_m2_runtime;
GRANT SELECT,INSERT ON TABLE project1_ai.bdj_results TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.bdj_validation_diagnostics TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.bdj_validation_diagnostics TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.explanation_result_validations TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.explanation_result_validations TO p1ai_runtime;
GRANT SELECT ON TABLE project1_ai.explanation_result_validations TO p1ai_audit;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.explanation_results TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.explanation_results TO p1ai_runtime;
GRANT SELECT ON TABLE project1_ai.explanation_results TO p1ai_audit;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.finding_provenance TO p1ai_engine;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.m2_objective_autogeneration TO p1ai_engine;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.m2_objective_autogeneration TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.qg_dispatch_outcomes TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.qg_dispatch_outcomes TO p1ai_runtime;
GRANT SELECT ON TABLE project1_ai.qg_dispatch_outcomes TO p1ai_audit;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.runs TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE project1_ai.runs TO p1ai_runtime;
GRANT UPDATE(id) ON TABLE project1_ai.runs TO p1ai_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.schema_versions TO p1ai_engine;
GRANT SELECT,INSERT,UPDATE ON TABLE project1_ai.synthetic_trial_authority TO p1ai_engine;
GRANT SELECT ON TABLE project1_ai.synthetic_trial_authority TO p1ai_runtime;
GRANT SELECT ON TABLE public.assessment TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.assessment_workflow_projection TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.assessment_workflow_projection TO p1_m2_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_answer_revisions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_bank_versions TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_bank_versions TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.cq_campaigns TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_campaigns TO p1_m2_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_campaigns TO p1_cq_publisher;
GRANT SELECT,INSERT,UPDATE ON TABLE public.cq_collection_state TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_collection_state TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.cq_consent_events TO p1_ee01_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.cq_effective_answers TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_lifecycle_events TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_manifest_releases TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_manifest_releases TO p1_m2_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_manifest_releases TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.cq_participants TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_presentations TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_question_assignments TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_question_assignments TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.cq_rejected_answer_events TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_release_authority_events TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_render_events TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_routing_decisions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_schema_migrations TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_session_controls TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_sessions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_sessions TO p1_m2_runtime;
GRANT UPDATE(revision) ON TABLE public.cq_sessions TO p1_ee01_runtime;
GRANT UPDATE(state) ON TABLE public.cq_sessions TO p1_ee01_runtime;
GRANT UPDATE(consented) ON TABLE public.cq_sessions TO p1_ee01_runtime;
GRANT UPDATE(consent_version) ON TABLE public.cq_sessions TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_stimulus_deliveries TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_submission_receipts TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_submission_receipts TO p1_m2_runtime;
GRANT SELECT ON TABLE public.cq_synthetic_cases TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.cq_synthetic_execution_events TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_synthetic_execution_grants TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_synthetic_import_records TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_synthetic_import_retirements TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_synthetic_import_runs TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_synthetic_preview_grants TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.ee01_category_cells TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.ee01_measurement_snapshots TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.ee01_report_readbacks TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.ee01_source_units TO p1_ee01_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_answer_revisions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_answer_revisions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_answer_revisions TO p1_cq_publisher;
GRANT SELECT ON TABLE public.m2_assessment_links TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_assessment_links TO p1_m2_runtime;
GRANT UPDATE(link_id) ON TABLE public.m2_assessment_links TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_assessments TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_assessments TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_assessments TO p1_cq_publisher;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_bdj_evaluations TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_bdj_evaluations TO p1_ee01_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_bdj_findings TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_bdj_findings TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_bdj_objective_admissions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_bdj_objective_admissions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_bdj_objective_admissions TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.m2_bdj_objective_decisions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_bdj_objective_decisions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_bdj_objective_decisions TO p1_cq_publisher;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_bdj_objective_proposals TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_bdj_objective_proposals TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_bdj_objective_proposals TO p1_cq_publisher;
GRANT SELECT ON TABLE public.m2_business_context_builds TO p1_ee01_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_business_context_builds TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_business_context_builds TO p1_cq_publisher;
GRANT SELECT ON TABLE public.m2_business_contexts TO p1_ee01_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_business_contexts TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_business_contexts TO p1_cq_publisher;
GRANT SELECT ON TABLE public.m2_candidate_owner_reviews TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_candidate_owner_reviews TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_candidate_review_assignments TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_candidate_review_assignments TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_clarification_events TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_clarification_events TO p1_ee01_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_confirmation_snapshots TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_confirmation_snapshots TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_confirmation_snapshots TO p1_cq_publisher;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_confirmed_uncertainties TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_confirmed_uncertainties TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_desired_options TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_desired_options TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_instrument_versions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_instrument_versions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_item_versions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_item_versions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_item_versions TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.m2_measurement_decisions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_measurement_decisions TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_measurement_specs TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_measurement_specs TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_qg_active_question TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_active_question_current TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_qg_authorizations TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_authorizations TO p1_ee01_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_qg_candidate_reviews TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_candidate_reviews TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_qg_candidate_reviews TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.m2_qg_candidates TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_candidates TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_qg_candidates TO p1_cq_publisher;
GRANT SELECT,INSERT ON TABLE public.m2_qg_consent_consumptions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_consent_consumptions TO p1ai_engine;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_qg_consent_grants TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_consent_grants TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE public.m2_qg_live_question_revisions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_recovery_exceptions TO p1_m2_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_qg_v7_execution_consents TO p1_m2_runtime;
GRANT UPDATE(consumed_at) ON TABLE public.m2_qg_v7_execution_consents TO p1_m2_runtime;
GRANT UPDATE(revoked_at) ON TABLE public.m2_qg_v7_execution_consents TO p1_m2_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_qg_v7_pool_decisions TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_qg_v7_questions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_v7_questions TO p1ai_engine;
GRANT SELECT,INSERT ON TABLE public.m2_qg_v7_runs TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_qg_v7_runs TO p1ai_engine;
GRANT SELECT ON TABLE public.m2_research_clarifications TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_research_clarifications TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_research_objective_sources TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_research_objective_sources TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_research_revisions TO p1_ee01_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_research_revisions TO p1_m2_runtime;
GRANT SELECT,INSERT ON TABLE public.m2_restored_v3_justification_decisions TO p1_m2_runtime;
GRANT SELECT,INSERT,UPDATE ON TABLE public.m2_review_events TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_review_events TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_review_question_versions TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_review_question_versions TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_workflow_campaigns TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_workflow_campaigns TO p1_m2_runtime;
GRANT SELECT ON TABLE public.m2_workflow_summary TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.m2_workflow_summary TO p1_m2_runtime;
