-- Generated from verified PostgreSQL 18.4 schema of Final_Location_Analysis.
-- Fresh-install baseline only. No credentials or owner information included.

-- Name: guarded_relations guarded_relations_pkey; Type: CONSTRAINT; Schema: cp12; Owner: -
--

ALTER TABLE ONLY cp12.guarded_relations
    ADD CONSTRAINT guarded_relations_pkey PRIMARY KEY (relation_oid);


--
-- Name: handoff_key handoff_key_pkey; Type: CONSTRAINT; Schema: cp12; Owner: -
--

ALTER TABLE ONLY cp12.handoff_key
    ADD CONSTRAINT handoff_key_pkey PRIMARY KEY (singleton);


--
-- Name: operations operations_assessment_id_key; Type: CONSTRAINT; Schema: cp12; Owner: -
--

ALTER TABLE ONLY cp12.operations
    ADD CONSTRAINT operations_assessment_id_key UNIQUE (assessment_id);


--
-- Name: operations operations_m2_id_key; Type: CONSTRAINT; Schema: cp12; Owner: -
--

ALTER TABLE ONLY cp12.operations
    ADD CONSTRAINT operations_m2_id_key UNIQUE (m2_id);


--
-- Name: operations operations_pkey; Type: CONSTRAINT; Schema: cp12; Owner: -
--

ALTER TABLE ONLY cp12.operations
    ADD CONSTRAINT operations_pkey PRIMARY KEY (operation_id);


--
-- Name: policy policy_pkey; Type: CONSTRAINT; Schema: cp12; Owner: -
--

ALTER TABLE ONLY cp12.policy
    ADD CONSTRAINT policy_pkey PRIMARY KEY (singleton);


--
-- Name: target_reviews target_reviews_pkey; Type: CONSTRAINT; Schema: cp12; Owner: -
--

ALTER TABLE ONLY cp12.target_reviews
    ADD CONSTRAINT target_reviews_pkey PRIMARY KEY (assessment_id);


--
-- Name: features features_pkey; Type: CONSTRAINT; Schema: demand_gen; Owner: -
--

ALTER TABLE ONLY demand_gen.features
    ADD CONSTRAINT features_pkey PRIMARY KEY (subject_id);


--
-- Name: pois_raw pois_raw_pkey; Type: CONSTRAINT; Schema: demand_gen; Owner: -
--

ALTER TABLE ONLY demand_gen.pois_raw
    ADD CONSTRAINT pois_raw_pkey PRIMARY KEY (poi_pk);


--
-- Name: subjects subjects_pkey; Type: CONSTRAINT; Schema: demand_gen; Owner: -
--

ALTER TABLE ONLY demand_gen.subjects
    ADD CONSTRAINT subjects_pkey PRIMARY KEY (subject_id);


--
-- Name: candidate_group candidate_group_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.candidate_group
    ADD CONSTRAINT candidate_group_pkey PRIMARY KEY (candidate_id);


--
-- Name: district_stats district_stats_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.district_stats
    ADD CONSTRAINT district_stats_pkey PRIMARY KEY (district_code);


--
-- Name: duplicate_review duplicate_review_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.duplicate_review
    ADD CONSTRAINT duplicate_review_pkey PRIMARY KEY (review_id);


--
-- Name: evidence evidence_outlet_key_provider_evidence_reference_key; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.evidence
    ADD CONSTRAINT evidence_outlet_key_provider_evidence_reference_key UNIQUE (outlet_key, provider, evidence_reference);


--
-- Name: evidence evidence_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.evidence
    ADD CONSTRAINT evidence_pkey PRIMARY KEY (evidence_id);


--
-- Name: extraction_batches extraction_batches_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.extraction_batches
    ADD CONSTRAINT extraction_batches_pkey PRIMARY KEY (batch_id);


--
-- Name: f_population f_population_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.f_population
    ADD CONSTRAINT f_population_pkey PRIMARY KEY (outlet_key);


--
-- Name: fnb_outlet fnb_outlet_key_uq; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.fnb_outlet
    ADD CONSTRAINT fnb_outlet_key_uq UNIQUE (outlet_key);


--
-- Name: fnb_outlet fnb_outlet_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.fnb_outlet
    ADD CONSTRAINT fnb_outlet_pkey PRIMARY KEY (outlet_id);


--
-- Name: fnb_outlet_stage fnb_outlet_stage_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.fnb_outlet_stage
    ADD CONSTRAINT fnb_outlet_stage_pkey PRIMARY KEY (source_name, source_record_id);


--
-- Name: label_decision_log label_decision_log_outlet_key_label_rule_version_key; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.label_decision_log
    ADD CONSTRAINT label_decision_log_outlet_key_label_rule_version_key UNIQUE (outlet_key, label_rule_version);


--
-- Name: label_decision_log label_decision_log_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.label_decision_log
    ADD CONSTRAINT label_decision_log_pkey PRIMARY KEY (log_id);


--
-- Name: osm_edit_times osm_edit_times_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.osm_edit_times
    ADD CONSTRAINT osm_edit_times_pkey PRIMARY KEY (source_record_id);


--
-- Name: outlet_positive_label outlet_positive_label_key_uq; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_positive_label
    ADD CONSTRAINT outlet_positive_label_key_uq UNIQUE (outlet_key);


--
-- Name: outlet_positive_label outlet_positive_label_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_positive_label
    ADD CONSTRAINT outlet_positive_label_pkey PRIMARY KEY (outlet_id);


--
-- Name: outlet_source_ids outlet_source_ids_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_source_ids
    ADD CONSTRAINT outlet_source_ids_pkey PRIMARY KEY (source_provider, source_object_type, source_record_id);


--
-- Name: outlet_verification outlet_verification_key_uq; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_verification
    ADD CONSTRAINT outlet_verification_key_uq UNIQUE (outlet_key);


--
-- Name: outlet_verification outlet_verification_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_verification
    ADD CONSTRAINT outlet_verification_pkey PRIMARY KEY (outlet_id);


--
-- Name: overture_match overture_match_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.overture_match
    ADD CONSTRAINT overture_match_pkey PRIMARY KEY (outlet_key, overture_id);


--
-- Name: overture_places overture_places_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.overture_places
    ADD CONSTRAINT overture_places_pkey PRIMARY KEY (overture_id);


--
-- Name: prohibited_source_quarantine prohibited_source_quarantine_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.prohibited_source_quarantine
    ADD CONSTRAINT prohibited_source_quarantine_pkey PRIMARY KEY (quarantine_id);


--
-- Name: property_geospatial_feature property_geospatial_feature_key_uq; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.property_geospatial_feature
    ADD CONSTRAINT property_geospatial_feature_key_uq UNIQUE (property_key);


--
-- Name: property_geospatial_feature property_geospatial_feature_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.property_geospatial_feature
    ADD CONSTRAINT property_geospatial_feature_pkey PRIMARY KEY (property_id);


--
-- Name: property_geospatial_feature property_geospatial_feature_sample_uq; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.property_geospatial_feature
    ADD CONSTRAINT property_geospatial_feature_sample_uq UNIQUE (sample_key);


--
-- Name: refresh_run refresh_run_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.refresh_run
    ADD CONSTRAINT refresh_run_pkey PRIMARY KEY (run_id);


--
-- Name: source_absence source_absence_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.source_absence
    ADD CONSTRAINT source_absence_pkey PRIMARY KEY (source_name, source_record_id, source_release);


--
-- Name: source_snapshot source_snapshot_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.source_snapshot
    ADD CONSTRAINT source_snapshot_pkey PRIMARY KEY (snapshot_id);


--
-- Name: source_snapshot source_snapshot_source_name_source_release_key; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.source_snapshot
    ADD CONSTRAINT source_snapshot_source_name_source_release_key UNIQUE (source_name, source_release);


--
-- Name: stage_runs stage_runs_pkey; Type: CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.stage_runs
    ADD CONSTRAINT stage_runs_pkey PRIMARY KEY (stage);


--
-- Name: addresses addresses_address_uuid_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.addresses
    ADD CONSTRAINT addresses_address_uuid_key UNIQUE (address_uuid);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- Name: agent_listing_assignment agent_listing_assignment_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.agent_listing_assignment
    ADD CONSTRAINT agent_listing_assignment_pkey PRIMARY KEY (listing_id);


--
-- Name: ai_explanation ai_explanation_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.ai_explanation
    ADD CONSTRAINT ai_explanation_pkey PRIMARY KEY (explanation_id);


--
-- Name: assessment assessment_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.assessment
    ADD CONSTRAINT assessment_pkey PRIMARY KEY (assessment_id);


--
-- Name: capture_frame_images capture_frame_images_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_frame_images
    ADD CONSTRAINT capture_frame_images_pkey PRIMARY KEY (frame_id);


--
-- Name: capture_frame_matches capture_frame_matches_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_frame_matches
    ADD CONSTRAINT capture_frame_matches_pkey PRIMARY KEY (session_id, target_a, target_b);


--
-- Name: capture_frames capture_frames_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_frames
    ADD CONSTRAINT capture_frames_pkey PRIMARY KEY (id);


--
-- Name: capture_frames capture_frames_session_id_target_index_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_frames
    ADD CONSTRAINT capture_frames_session_id_target_index_key UNIQUE (session_id, target_index);


--
-- Name: capture_retention_runs capture_retention_runs_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_retention_runs
    ADD CONSTRAINT capture_retention_runs_pkey PRIMARY KEY (id);


--
-- Name: capture_sessions capture_sessions_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_sessions
    ADD CONSTRAINT capture_sessions_pkey PRIMARY KEY (id);


--
-- Name: district_demographic district_demographic_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.district_demographic
    ADD CONSTRAINT district_demographic_pkey PRIMARY KEY (district_id);


--
-- Name: dosm_flood_impact dosm_flood_impact_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.dosm_flood_impact
    ADD CONSTRAINT dosm_flood_impact_pkey PRIMARY KEY (report_year, geo_level, state_name, district_name, metric);


--
-- Name: entrepreneur_preferences entrepreneur_preferences_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.entrepreneur_preferences
    ADD CONSTRAINT entrepreneur_preferences_pkey PRIMARY KEY (preference_id);


--
-- Name: favorite_property favorite_property_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.favorite_property
    ADD CONSTRAINT favorite_property_pkey PRIMARY KEY (favorite_id);


--
-- Name: listing_change_audit listing_change_audit_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_audit
    ADD CONSTRAINT listing_change_audit_pkey PRIMARY KEY (audit_id);


--
-- Name: listing_change_request listing_change_request_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_request
    ADD CONSTRAINT listing_change_request_pkey PRIMARY KEY (change_request_id);


--
-- Name: ml_explanation_cache ml_explanation_cache_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.ml_explanation_cache
    ADD CONSTRAINT ml_explanation_cache_pkey PRIMARY KEY (cache_key);


--
-- Name: nearby_competitor nearby_competitor_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.nearby_competitor
    ADD CONSTRAINT nearby_competitor_pkey PRIMARY KEY (competitor_id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: panorama_jobs panorama_jobs_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.panorama_jobs
    ADD CONSTRAINT panorama_jobs_pkey PRIMARY KEY (id);


--
-- Name: panoramas panoramas_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.panoramas
    ADD CONSTRAINT panoramas_pkey PRIMARY KEY (panorama_id);


--
-- Name: panoramas panoramas_session_id_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.panoramas
    ADD CONSTRAINT panoramas_session_id_key UNIQUE (session_id);


--
-- Name: property_enquiry property_enquiry_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_enquiry
    ADD CONSTRAINT property_enquiry_pkey PRIMARY KEY (enquiry_id);


--
-- Name: property_enrichment_category property_enrichment_category_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_enrichment_category
    ADD CONSTRAINT property_enrichment_category_pkey PRIMARY KEY (property_id, category);


--
-- Name: property_feature_freshness property_feature_freshness_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_feature_freshness
    ADD CONSTRAINT property_feature_freshness_pkey PRIMARY KEY (property_id);


--
-- Name: property_features property_features_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_features
    ADD CONSTRAINT property_features_pkey PRIMARY KEY (id);


--
-- Name: property_features property_features_property_id_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_features
    ADD CONSTRAINT property_features_property_id_key UNIQUE (property_id);


--
-- Name: property_foot_traffic property_foot_traffic_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_foot_traffic
    ADD CONSTRAINT property_foot_traffic_pkey PRIMARY KEY (traffic_id);


--
-- Name: property_geospatial_features property_geospatial_features_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_geospatial_features
    ADD CONSTRAINT property_geospatial_features_pkey PRIMARY KEY (id);


--
-- Name: property_geospatial_features property_geospatial_features_property_id_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_geospatial_features
    ADD CONSTRAINT property_geospatial_features_property_id_key UNIQUE (property_id);


--
-- Name: property_listing_sources property_listing_sources_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_listing_sources
    ADD CONSTRAINT property_listing_sources_pkey PRIMARY KEY (id);


--
-- Name: property_listing_verification property_listing_verification_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_listing_verification
    ADD CONSTRAINT property_listing_verification_pkey PRIMARY KEY (property_id);


--
-- Name: property_photos property_photos_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_photos
    ADD CONSTRAINT property_photos_pkey PRIMARY KEY (id);


--
-- Name: property_subject_links property_subject_links_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_subject_links
    ADD CONSTRAINT property_subject_links_pkey PRIMARY KEY (property_id);


--
-- Name: property_subject_links property_subject_links_sitewise_property_id_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_subject_links
    ADD CONSTRAINT property_subject_links_sitewise_property_id_key UNIQUE (sitewise_property_id);


--
-- Name: property_subject_links property_subject_links_subject_id_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_subject_links
    ADD CONSTRAINT property_subject_links_subject_id_key UNIQUE (subject_id);


--
-- Name: property_verification property_verification_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_verification
    ADD CONSTRAINT property_verification_pkey PRIMARY KEY (verification_id);


--
-- Name: provider_verification provider_verification_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.provider_verification
    ADD CONSTRAINT provider_verification_pkey PRIMARY KEY (user_id);


--
-- Name: recommendation_result recommendation_result_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.recommendation_result
    ADD CONSTRAINT recommendation_result_pkey PRIMARY KEY (result_id);


--
-- Name: rental_properties rental_properties_listing_id_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.rental_properties
    ADD CONSTRAINT rental_properties_listing_id_key UNIQUE (listing_id);


--
-- Name: rental_properties rental_properties_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.rental_properties
    ADD CONSTRAINT rental_properties_pkey PRIMARY KEY (id);


--
-- Name: assessment uq_assessment_user_property; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.assessment
    ADD CONSTRAINT uq_assessment_user_property UNIQUE (user_id, property_id);


--
-- Name: favorite_property uq_favorite_property_user_property; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.favorite_property
    ADD CONSTRAINT uq_favorite_property_user_property UNIQUE (user_id, property_id);


--
-- Name: notifications uq_notifications_event_recipient; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.notifications
    ADD CONSTRAINT uq_notifications_event_recipient UNIQUE (event_reference, recipient_user_id);


--
-- Name: property_verification uq_property_verification_property; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_verification
    ADD CONSTRAINT uq_property_verification_property UNIQUE (property_id);


--
-- Name: verification_document uq_verification_document_storage_key; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_document
    ADD CONSTRAINT uq_verification_document_storage_key UNIQUE (storage_key);


--
-- Name: verification_audit verification_audit_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_audit
    ADD CONSTRAINT verification_audit_pkey PRIMARY KEY (audit_id);


--
-- Name: verification_document verification_document_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_document
    ADD CONSTRAINT verification_document_pkey PRIMARY KEY (document_id);


--
-- Name: virtual_tour virtual_tour_pkey; Type: CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.virtual_tour
    ADD CONSTRAINT virtual_tour_pkey PRIMARY KEY (tour_id);


--
-- Name: building_support building_support_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.building_support
    ADD CONSTRAINT building_support_pkey PRIMARY KEY (source_record_type, source_record_id);


--
-- Name: gtfs_routes gtfs_routes_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.gtfs_routes
    ADD CONSTRAINT gtfs_routes_pkey PRIMARY KEY (route_uid);


--
-- Name: gtfs_stops gtfs_stops_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.gtfs_stops
    ADD CONSTRAINT gtfs_stops_pkey PRIMARY KEY (stop_uid);


--
-- Name: gtfs_trips gtfs_trips_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.gtfs_trips
    ADD CONSTRAINT gtfs_trips_pkey PRIMARY KEY (trip_uid);


--
-- Name: prop_input prop_input_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.prop_input
    ADD CONSTRAINT prop_input_pkey PRIMARY KEY (source_record_id);


--
-- Name: prop_input_v2 prop_input_v2_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.prop_input_v2
    ADD CONSTRAINT prop_input_v2_pkey PRIMARY KEY (source_record_id);


--
-- Name: property_population_spatial property_population_spatial_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.property_population_spatial
    ADD CONSTRAINT property_population_spatial_pkey PRIMARY KEY (source_record_type, source_record_id);


--
-- Name: we_edges we_edges_pkey; Type: CONSTRAINT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.we_edges
    ADD CONSTRAINT we_edges_pkey PRIMARY KEY (id);


--
-- Name: building_density building_density_pkey; Type: CONSTRAINT; Schema: mrf_2026_11_06; Owner: -
--

ALTER TABLE ONLY mrf_2026_11_06.building_density
    ADD CONSTRAINT building_density_pkey PRIMARY KEY (subject_id);


--
-- Name: building_density_prior_comparison building_density_prior_comparison_pkey; Type: CONSTRAINT; Schema: mrf_2026_11_06; Owner: -
--

ALTER TABLE ONLY mrf_2026_11_06.building_density_prior_comparison
    ADD CONSTRAINT building_density_prior_comparison_pkey PRIMARY KEY (subject_id);


--
-- Name: gtfs_osm_reconciliation gtfs_osm_reconciliation_pkey; Type: CONSTRAINT; Schema: mrf_2026_11_06; Owner: -
--

ALTER TABLE ONLY mrf_2026_11_06.gtfs_osm_reconciliation
    ADD CONSTRAINT gtfs_osm_reconciliation_pkey PRIMARY KEY (feed, gtfs_stop_id);


--
-- Name: gtfs_service_check gtfs_service_check_pkey; Type: CONSTRAINT; Schema: mrf_2026_11_06; Owner: -
--

ALTER TABLE ONLY mrf_2026_11_06.gtfs_service_check
    ADD CONSTRAINT gtfs_service_check_pkey PRIMARY KEY (feed);


--
-- Name: gtfs_stops_current gtfs_stops_current_pkey; Type: CONSTRAINT; Schema: mrf_2026_11_06; Owner: -
--

ALTER TABLE ONLY mrf_2026_11_06.gtfs_stops_current
    ADD CONSTRAINT gtfs_stops_current_pkey PRIMARY KEY (feed, stop_id);


--
-- Name: transportation_recovery transportation_recovery_pkey; Type: CONSTRAINT; Schema: mrf_2026_11_06; Owner: -
--

ALTER TABLE ONLY mrf_2026_11_06.transportation_recovery
    ADD CONSTRAINT transportation_recovery_pkey PRIMARY KEY (subject_id, column_name);


--
-- Name: walk_reverification walk_reverification_pkey; Type: CONSTRAINT; Schema: mrf_2026_11_06; Owner: -
--

ALTER TABLE ONLY mrf_2026_11_06.walk_reverification
    ADD CONSTRAINT walk_reverification_pkey PRIMARY KEY (subject_id);


--
-- Name: agg agg_pkey; Type: CONSTRAINT; Schema: popfeat; Owner: -
--

ALTER TABLE ONLY popfeat.agg
    ADD CONSTRAINT agg_pkey PRIMARY KEY (id, cls, radius);


--
-- Name: buf buf_pkey; Type: CONSTRAINT; Schema: popfeat; Owner: -
--

ALTER TABLE ONLY popfeat.buf
    ADD CONSTRAINT buf_pkey PRIMARY KEY (id);


--
-- Name: district district_pkey; Type: CONSTRAINT; Schema: popfeat; Owner: -
--

ALTER TABLE ONLY popfeat.district
    ADD CONSTRAINT district_pkey PRIMARY KEY (id);


--
-- Name: pop_disc pop_disc_pkey; Type: CONSTRAINT; Schema: popfeat; Owner: -
--

ALTER TABLE ONLY popfeat.pop_disc
    ADD CONSTRAINT pop_disc_pkey PRIMARY KEY (id, r);


--
-- Name: property_pass_locations property_pass_locations_pkey; Type: CONSTRAINT; Schema: popfeat; Owner: -
--

ALTER TABLE ONLY popfeat.property_pass_locations
    ADD CONSTRAINT property_pass_locations_pkey PRIMARY KEY (canonical_property_id);


--
-- Name: routing_design_candidates rd_candidates_call_candidate_uniq; Type: CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.routing_design_candidates
    ADD CONSTRAINT rd_candidates_call_candidate_uniq UNIQUE (call_id, candidate_id);


--
-- Name: rd_schema_migrations rd_schema_migrations_pkey; Type: CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.rd_schema_migrations
    ADD CONSTRAINT rd_schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: routing_design_candidates routing_design_candidates_pkey; Type: CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.routing_design_candidates
    ADD CONSTRAINT routing_design_candidates_pkey PRIMARY KEY (id);


--
-- Name: routing_design_events routing_design_events_pkey; Type: CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.routing_design_events
    ADD CONSTRAINT routing_design_events_pkey PRIMARY KEY (id);


--
-- Name: routing_design_rules routing_design_rules_pkey; Type: CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.routing_design_rules
    ADD CONSTRAINT routing_design_rules_pkey PRIMARY KEY (id);


--
-- Name: attempt_receipts attempt_receipts_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.attempt_receipts
    ADD CONSTRAINT attempt_receipts_pkey PRIMARY KEY (run_id, attempt_no);


--
-- Name: attempts attempts_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.attempts
    ADD CONSTRAINT attempts_pkey PRIMARY KEY (run_id, attempt_no);


--
-- Name: attempts attempts_run_id_owner_user_id_attempt_no_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.attempts
    ADD CONSTRAINT attempts_run_id_owner_user_id_attempt_no_key UNIQUE (run_id, owner_user_id, attempt_no);


--
-- Name: attempts attempts_run_stage_slot_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.attempts
    ADD CONSTRAINT attempts_run_stage_slot_key UNIQUE (run_id, stage, attempt_slot);


--
-- Name: bdj_authorization_consumptions bdj_authorization_consumptions_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_authorization_consumptions
    ADD CONSTRAINT bdj_authorization_consumptions_pkey PRIMARY KEY (authorization_id);


--
-- Name: bdj_objective_dispositions bdj_objective_dispositions_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_objective_dispositions
    ADD CONSTRAINT bdj_objective_dispositions_pkey PRIMARY KEY (run_id, attempt_no);


--
-- Name: bdj_raw_responses bdj_raw_responses_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_raw_responses
    ADD CONSTRAINT bdj_raw_responses_pkey PRIMARY KEY (result_id);


--
-- Name: bdj_real_data_authorizations bdj_real_data_authorizations_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_real_data_authorizations
    ADD CONSTRAINT bdj_real_data_authorizations_pkey PRIMARY KEY (id);


--
-- Name: bdj_result_findings bdj_result_findings_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_result_findings
    ADD CONSTRAINT bdj_result_findings_pkey PRIMARY KEY (result_id, finding_id);


--
-- Name: bdj_result_sources bdj_result_sources_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_result_sources
    ADD CONSTRAINT bdj_result_sources_pkey PRIMARY KEY (result_id, source_rank);


--
-- Name: bdj_result_validations bdj_result_validations_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_result_validations
    ADD CONSTRAINT bdj_result_validations_pkey PRIMARY KEY (result_id, check_no);


--
-- Name: bdj_results bdj_results_one_per_attempt; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_results
    ADD CONSTRAINT bdj_results_one_per_attempt UNIQUE (run_id, attempt_no);


--
-- Name: bdj_results bdj_results_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_results
    ADD CONSTRAINT bdj_results_pkey PRIMARY KEY (result_id);


--
-- Name: bdj_validation_diagnostics bdj_validation_diagnostics_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_validation_diagnostics
    ADD CONSTRAINT bdj_validation_diagnostics_pkey PRIMARY KEY (result_id, ordinal);


--
-- Name: explanation_result_validations explanation_result_validations_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.explanation_result_validations
    ADD CONSTRAINT explanation_result_validations_pkey PRIMARY KEY (result_id, rule_id);


--
-- Name: explanation_results explanation_results_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.explanation_results
    ADD CONSTRAINT explanation_results_pkey PRIMARY KEY (result_id);


--
-- Name: finding_provenance finding_provenance_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.finding_provenance
    ADD CONSTRAINT finding_provenance_pkey PRIMARY KEY (finding_id);


--
-- Name: m2_objective_autogeneration m2_objective_autogeneration_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.m2_objective_autogeneration
    ADD CONSTRAINT m2_objective_autogeneration_pkey PRIMARY KEY (assessment_id);


--
-- Name: qg_dispatch_outcomes qg_dispatch_outcomes_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_dispatch_outcomes
    ADD CONSTRAINT qg_dispatch_outcomes_pkey PRIMARY KEY (outcome_id);


--
-- Name: qg_dispatch_outcomes qg_dispatch_outcomes_run_id_attempt_no_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_dispatch_outcomes
    ADD CONSTRAINT qg_dispatch_outcomes_run_id_attempt_no_key UNIQUE (run_id, attempt_no);


--
-- Name: qg_explanation_audit qg_explanation_audit_audit_owner_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_explanation_audit
    ADD CONSTRAINT qg_explanation_audit_audit_owner_key UNIQUE (audit_id, owner_user_id);


--
-- Name: qg_explanation_audit_events qg_explanation_audit_events_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_explanation_audit_events
    ADD CONSTRAINT qg_explanation_audit_events_pkey PRIMARY KEY (event_id);


--
-- Name: qg_explanation_audit qg_explanation_audit_idempotent; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_explanation_audit
    ADD CONSTRAINT qg_explanation_audit_idempotent UNIQUE (idempotency_key);


--
-- Name: qg_explanation_audit qg_explanation_audit_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_explanation_audit
    ADD CONSTRAINT qg_explanation_audit_pkey PRIMARY KEY (audit_id);


--
-- Name: qg_explanation_audit_events qg_explanation_event_idempotent; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_explanation_audit_events
    ADD CONSTRAINT qg_explanation_event_idempotent UNIQUE (audit_id, event_kind, actor_user_id);


--
-- Name: runs runs_id_assessment_id_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.runs
    ADD CONSTRAINT runs_id_assessment_id_key UNIQUE (id, assessment_id);


--
-- Name: runs runs_id_assessment_revision_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.runs
    ADD CONSTRAINT runs_id_assessment_revision_key UNIQUE (id, assessment_revision);


--
-- Name: runs runs_id_owner_user_id_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.runs
    ADD CONSTRAINT runs_id_owner_user_id_key UNIQUE (id, owner_user_id);


--
-- Name: runs runs_owner_user_id_work_identity_key; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.runs
    ADD CONSTRAINT runs_owner_user_id_work_identity_key UNIQUE (owner_user_id, work_identity);


--
-- Name: runs runs_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.runs
    ADD CONSTRAINT runs_pkey PRIMARY KEY (id);


--
-- Name: schema_versions schema_versions_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.schema_versions
    ADD CONSTRAINT schema_versions_pkey PRIMARY KEY (version);


--
-- Name: synthetic_trial_authority synthetic_trial_authority_pkey; Type: CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.synthetic_trial_authority
    ADD CONSTRAINT synthetic_trial_authority_pkey PRIMARY KEY (run_id);


--
-- Name: address address_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.address
    ADD CONSTRAINT address_pkey PRIMARY KEY (address_id);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: assessment assessment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment
    ADD CONSTRAINT assessment_pkey PRIMARY KEY (assessment_id);


--
-- Name: assessment_workflow_projection assessment_workflow_projectio_assessment_id_projection_sequ_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_workflow_projection
    ADD CONSTRAINT assessment_workflow_projectio_assessment_id_projection_sequ_key UNIQUE (assessment_id, projection_sequence);


--
-- Name: assessment_workflow_projection assessment_workflow_projection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_workflow_projection
    ADD CONSTRAINT assessment_workflow_projection_pkey PRIMARY KEY (projection_id);


--
-- Name: cq_answer_revisions cq_answer_revisions_id_session_id_slot_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_answer_revisions
    ADD CONSTRAINT cq_answer_revisions_id_session_id_slot_id_key UNIQUE (id, session_id, slot_id);


--
-- Name: cq_answer_revisions cq_answer_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_answer_revisions
    ADD CONSTRAINT cq_answer_revisions_pkey PRIMARY KEY (id);


--
-- Name: cq_answer_revisions cq_answer_revisions_session_id_request_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_answer_revisions
    ADD CONSTRAINT cq_answer_revisions_session_id_request_id_key UNIQUE (session_id, request_id);


--
-- Name: cq_answer_revisions cq_answer_revisions_session_id_revision_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_answer_revisions
    ADD CONSTRAINT cq_answer_revisions_session_id_revision_key UNIQUE (session_id, revision);


--
-- Name: cq_bank_versions cq_bank_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_bank_versions
    ADD CONSTRAINT cq_bank_versions_pkey PRIMARY KEY (version);


--
-- Name: cq_campaigns cq_campaigns_id_release_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_campaigns
    ADD CONSTRAINT cq_campaigns_id_release_id_key UNIQUE (id, release_id);


--
-- Name: cq_campaigns cq_campaigns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_campaigns
    ADD CONSTRAINT cq_campaigns_pkey PRIMARY KEY (id);


--
-- Name: cq_campaigns cq_campaigns_release_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_campaigns
    ADD CONSTRAINT cq_campaigns_release_id_key UNIQUE (release_id);


--
-- Name: cq_collection_state cq_collection_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_collection_state
    ADD CONSTRAINT cq_collection_state_pkey PRIMARY KEY (campaign_id);


--
-- Name: cq_consent_events cq_consent_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_consent_events
    ADD CONSTRAINT cq_consent_events_pkey PRIMARY KEY (id);


--
-- Name: cq_consent_events cq_consent_events_session_id_request_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_consent_events
    ADD CONSTRAINT cq_consent_events_session_id_request_id_key UNIQUE (session_id, request_id);


--
-- Name: cq_consent_events cq_consent_events_session_id_revision_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_consent_events
    ADD CONSTRAINT cq_consent_events_session_id_revision_key UNIQUE (session_id, revision);


--
-- Name: cq_effective_answers cq_effective_answers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_effective_answers
    ADD CONSTRAINT cq_effective_answers_pkey PRIMARY KEY (session_id, slot_id);


--
-- Name: cq_lifecycle_events cq_lifecycle_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_lifecycle_events
    ADD CONSTRAINT cq_lifecycle_events_pkey PRIMARY KEY (id);


--
-- Name: cq_lifecycle_events cq_lifecycle_events_session_id_request_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_lifecycle_events
    ADD CONSTRAINT cq_lifecycle_events_session_id_request_id_key UNIQUE (session_id, request_id);


--
-- Name: cq_lifecycle_events cq_lifecycle_events_session_id_revision_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_lifecycle_events
    ADD CONSTRAINT cq_lifecycle_events_session_id_revision_key UNIQUE (session_id, revision);


--
-- Name: cq_manifest_releases cq_manifest_releases_manifest_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_manifest_releases
    ADD CONSTRAINT cq_manifest_releases_manifest_hash_key UNIQUE (manifest_hash);


--
-- Name: cq_manifest_releases cq_manifest_releases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_manifest_releases
    ADD CONSTRAINT cq_manifest_releases_pkey PRIMARY KEY (id);


--
-- Name: cq_participants cq_participants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_participants
    ADD CONSTRAINT cq_participants_pkey PRIMARY KEY (campaign_id, respondent_user_id);


--
-- Name: cq_presentations cq_presentations_id_session_id_slot_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_presentations
    ADD CONSTRAINT cq_presentations_id_session_id_slot_id_key UNIQUE (id, session_id, slot_id);


--
-- Name: cq_presentations cq_presentations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_presentations
    ADD CONSTRAINT cq_presentations_pkey PRIMARY KEY (id);


--
-- Name: cq_presentations cq_presentations_session_id_revision_slot_id_context_digest_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_presentations
    ADD CONSTRAINT cq_presentations_session_id_revision_slot_id_context_digest_key UNIQUE (session_id, revision, slot_id, context_digest);


--
-- Name: cq_question_assignments cq_question_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_question_assignments
    ADD CONSTRAINT cq_question_assignments_pkey PRIMARY KEY (release_id, slot_id);


--
-- Name: cq_rejected_answer_events cq_rejected_answer_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_rejected_answer_events
    ADD CONSTRAINT cq_rejected_answer_events_pkey PRIMARY KEY (id);


--
-- Name: cq_rejected_answer_events cq_rejected_answer_events_session_id_request_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_rejected_answer_events
    ADD CONSTRAINT cq_rejected_answer_events_session_id_request_id_key UNIQUE (session_id, request_id);


--
-- Name: cq_release_authority_events cq_release_authority_events_event_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_release_authority_events
    ADD CONSTRAINT cq_release_authority_events_event_id_key UNIQUE (event_id);


--
-- Name: cq_release_authority_events cq_release_authority_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_release_authority_events
    ADD CONSTRAINT cq_release_authority_events_pkey PRIMARY KEY (event_no);


--
-- Name: cq_render_events cq_render_events_display_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_render_events
    ADD CONSTRAINT cq_render_events_display_id_key UNIQUE (display_id);


--
-- Name: cq_render_events cq_render_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_render_events
    ADD CONSTRAINT cq_render_events_pkey PRIMARY KEY (id);


--
-- Name: cq_routing_decisions cq_routing_decisions_id_session_id_revision_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_routing_decisions
    ADD CONSTRAINT cq_routing_decisions_id_session_id_revision_key UNIQUE (id, session_id, revision);


--
-- Name: cq_routing_decisions cq_routing_decisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_routing_decisions
    ADD CONSTRAINT cq_routing_decisions_pkey PRIMARY KEY (id);


--
-- Name: cq_routing_decisions cq_routing_decisions_session_id_revision_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_routing_decisions
    ADD CONSTRAINT cq_routing_decisions_session_id_revision_key UNIQUE (session_id, revision);


--
-- Name: cq_schema_migrations cq_schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_schema_migrations
    ADD CONSTRAINT cq_schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: cq_session_controls cq_session_controls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_session_controls
    ADD CONSTRAINT cq_session_controls_pkey PRIMARY KEY (session_id);


--
-- Name: cq_sessions cq_sessions_campaign_id_respondent_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_sessions
    ADD CONSTRAINT cq_sessions_campaign_id_respondent_user_id_key UNIQUE (campaign_id, respondent_user_id);


--
-- Name: cq_sessions cq_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_sessions
    ADD CONSTRAINT cq_sessions_pkey PRIMARY KEY (id);


--
-- Name: cq_stimulus_deliveries cq_stimulus_deliveries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_stimulus_deliveries
    ADD CONSTRAINT cq_stimulus_deliveries_pkey PRIMARY KEY (id);


--
-- Name: cq_stimulus_deliveries cq_stimulus_deliveries_session_id_kind_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_stimulus_deliveries
    ADD CONSTRAINT cq_stimulus_deliveries_session_id_kind_key UNIQUE (session_id, kind);


--
-- Name: cq_submission_receipts cq_submission_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_submission_receipts
    ADD CONSTRAINT cq_submission_receipts_pkey PRIMARY KEY (id);


--
-- Name: cq_submission_receipts cq_submission_receipts_session_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_submission_receipts
    ADD CONSTRAINT cq_submission_receipts_session_id_key UNIQUE (session_id);


--
-- Name: cq_synthetic_cases cq_synthetic_cases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_cases
    ADD CONSTRAINT cq_synthetic_cases_pkey PRIMARY KEY (session_id);


--
-- Name: cq_synthetic_cases cq_synthetic_cases_run_id_case_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_cases
    ADD CONSTRAINT cq_synthetic_cases_run_id_case_key_key UNIQUE (run_id, case_key);


--
-- Name: cq_synthetic_execution_events cq_synthetic_execution_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_execution_events
    ADD CONSTRAINT cq_synthetic_execution_events_pkey PRIMARY KEY (id);


--
-- Name: cq_synthetic_execution_grants cq_synthetic_execution_grants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_execution_grants
    ADD CONSTRAINT cq_synthetic_execution_grants_pkey PRIMARY KEY (run_id, developer_user_id);


--
-- Name: cq_synthetic_import_records cq_synthetic_import_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_import_records
    ADD CONSTRAINT cq_synthetic_import_records_pkey PRIMARY KEY (table_name, record_key_hash);


--
-- Name: cq_synthetic_import_records cq_synthetic_import_records_run_id_table_name_source_key_ha_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_import_records
    ADD CONSTRAINT cq_synthetic_import_records_run_id_table_name_source_key_ha_key UNIQUE (run_id, table_name, source_key_hash);


--
-- Name: cq_synthetic_import_retirements cq_synthetic_import_retirements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_import_retirements
    ADD CONSTRAINT cq_synthetic_import_retirements_pkey PRIMARY KEY (run_id);


--
-- Name: cq_synthetic_import_runs cq_synthetic_import_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_import_runs
    ADD CONSTRAINT cq_synthetic_import_runs_pkey PRIMARY KEY (run_id);


--
-- Name: cq_synthetic_preview_grants cq_synthetic_preview_grants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_preview_grants
    ADD CONSTRAINT cq_synthetic_preview_grants_pkey PRIMARY KEY (run_id, developer_user_id);


--
-- Name: district_age_population district_age_population_nk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.district_age_population
    ADD CONSTRAINT district_age_population_nk UNIQUE (state, district, date, age);


--
-- Name: district_population district_population_nk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.district_population
    ADD CONSTRAINT district_population_nk UNIQUE (state, district, date);


--
-- Name: diva_roads diva_roads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diva_roads
    ADD CONSTRAINT diva_roads_pkey PRIMARY KEY (gid);


--
-- Name: dun_income dun_income_nk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dun_income
    ADD CONSTRAINT dun_income_nk UNIQUE (state, parlimen, dun, date);


--
-- Name: ee01_category_cells ee01_category_cells_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_category_cells
    ADD CONSTRAINT ee01_category_cells_pkey PRIMARY KEY (snapshot_id, code);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_fingerprint_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_fingerprint_key UNIQUE (fingerprint);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_id_owner_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_id_owner_user_id_key UNIQUE (id, owner_user_id);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_pkey PRIMARY KEY (id);


--
-- Name: ee01_report_readbacks ee01_report_readbacks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_report_readbacks
    ADD CONSTRAINT ee01_report_readbacks_pkey PRIMARY KEY (id);


--
-- Name: ee01_report_readbacks ee01_report_readbacks_snapshot_id_context_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_report_readbacks
    ADD CONSTRAINT ee01_report_readbacks_snapshot_id_context_hash_key UNIQUE (snapshot_id, context_hash);


--
-- Name: ee01_source_units ee01_source_units_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_source_units
    ADD CONSTRAINT ee01_source_units_pkey PRIMARY KEY (snapshot_id, session_id);


--
-- Name: landscan_2024 enforce_max_extent_rast; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.landscan_2024
    ADD CONSTRAINT enforce_max_extent_rast CHECK ((public.st_envelope(rast) OPERATOR(public.@) '0103000020E6100000010000000500000000000000008066C02545F8FFFF7F56C000000000008066C0931DEFEEEE6E5540DF44F8FFFF7F6640931DEFEEEE6E5540DF44F8FFFF7F66402545F8FFFF7F56C000000000008066C02545F8FFFF7F56C0'::public.geometry)) NOT VALID;


--
-- Name: worldpop_2025_constrained enforce_max_extent_rast; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.worldpop_2025_constrained
    ADD CONSTRAINT enforce_max_extent_rast CHECK ((public.st_envelope(rast) OPERATOR(public.@) '0103000020E61000000100000005000000442A1F6503E95840C6E9A87159F2EB3F442A1F6503E95840C234E3CC1E851D406D934CB31ED15D40C234E3CC1E851D406D934CB31ED15D40C6E9A87159F2EB3F442A1F6503E95840C6E9A87159F2EB3F'::public.geometry)) NOT VALID;


--
-- Name: gadm_country gadm_country_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gadm_country
    ADD CONSTRAINT gadm_country_pkey PRIMARY KEY (gid);


--
-- Name: gadm_districts gadm_districts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gadm_districts
    ADD CONSTRAINT gadm_districts_pkey PRIMARY KEY (gid);


--
-- Name: gadm_states gadm_states_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gadm_states
    ADD CONSTRAINT gadm_states_pkey PRIMARY KEY (gid);


--
-- Name: hh_income_district hh_income_district_nk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hh_income_district
    ADD CONSTRAINT hh_income_district_nk UNIQUE (state, district, date);


--
-- Name: labor_force_statistics_district labor_force_statistics_district_nk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.labor_force_statistics_district
    ADD CONSTRAINT labor_force_statistics_district_nk UNIQUE (state, district, date);


--
-- Name: landscan_2024 landscan_2024_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.landscan_2024
    ADD CONSTRAINT landscan_2024_pkey PRIMARY KEY (rid);


--
-- Name: m2_answer_revisions m2_answer_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_answer_revisions
    ADD CONSTRAINT m2_answer_revisions_pkey PRIMARY KEY (id);


--
-- Name: m2_assessment_links m2_assessment_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessment_links
    ADD CONSTRAINT m2_assessment_links_pkey PRIMARY KEY (link_id);


--
-- Name: m2_assessments m2_assessments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessments
    ADD CONSTRAINT m2_assessments_pkey PRIMARY KEY (id);


--
-- Name: m2_bdj_evaluations m2_bdj_evaluations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_evaluations
    ADD CONSTRAINT m2_bdj_evaluations_pkey PRIMARY KEY (id);


--
-- Name: m2_bdj_findings m2_bdj_findings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_findings
    ADD CONSTRAINT m2_bdj_findings_pkey PRIMARY KEY (id);


--
-- Name: m2_bdj_objective_admissions m2_bdj_objective_admissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_admissions
    ADD CONSTRAINT m2_bdj_objective_admissions_pkey PRIMARY KEY (admission_id);


--
-- Name: m2_bdj_objective_decisions m2_bdj_objective_decisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_decisions
    ADD CONSTRAINT m2_bdj_objective_decisions_pkey PRIMARY KEY (decision_id);


--
-- Name: m2_bdj_objective_proposals m2_bdj_objective_proposals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_proposals
    ADD CONSTRAINT m2_bdj_objective_proposals_pkey PRIMARY KEY (proposal_id);


--
-- Name: m2_business_context_builds m2_business_context_builds_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_context_builds
    ADD CONSTRAINT m2_business_context_builds_pkey PRIMARY KEY (confirmation_id);


--
-- Name: m2_business_contexts m2_business_contexts_packet_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_contexts
    ADD CONSTRAINT m2_business_contexts_packet_hash_key UNIQUE (packet_hash);


--
-- Name: m2_business_contexts m2_business_contexts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_contexts
    ADD CONSTRAINT m2_business_contexts_pkey PRIMARY KEY (context_id);


--
-- Name: m2_candidate_owner_reviews m2_candidate_owner_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_candidate_owner_reviews
    ADD CONSTRAINT m2_candidate_owner_reviews_pkey PRIMARY KEY (candidate_id);


--
-- Name: m2_candidate_review_assignments m2_candidate_review_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_candidate_review_assignments
    ADD CONSTRAINT m2_candidate_review_assignments_pkey PRIMARY KEY (candidate_id, reviewer_id);


--
-- Name: m2_clarification_events m2_clarification_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_clarification_events
    ADD CONSTRAINT m2_clarification_events_pkey PRIMARY KEY (id);


--
-- Name: m2_confirmation_snapshots m2_confirmation_snapshots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmation_snapshots
    ADD CONSTRAINT m2_confirmation_snapshots_pkey PRIMARY KEY (id);


--
-- Name: m2_confirmed_uncertainties m2_confirmed_uncertainties_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmed_uncertainties
    ADD CONSTRAINT m2_confirmed_uncertainties_pkey PRIMARY KEY (id);


--
-- Name: m2_desired_options m2_desired_options_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_desired_options
    ADD CONSTRAINT m2_desired_options_pkey PRIMARY KEY (question_version);


--
-- Name: m2_instrument_versions m2_instrument_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_instrument_versions
    ADD CONSTRAINT m2_instrument_versions_pkey PRIMARY KEY (id);


--
-- Name: m2_item_versions m2_item_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_item_versions
    ADD CONSTRAINT m2_item_versions_pkey PRIMARY KEY (id);


--
-- Name: m2_measurement_decisions m2_measurement_decisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_measurement_decisions
    ADD CONSTRAINT m2_measurement_decisions_pkey PRIMARY KEY (decision_id);


--
-- Name: m2_qg_active_question m2_qg_active_question_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_active_question
    ADD CONSTRAINT m2_qg_active_question_pkey PRIMARY KEY (selection_id);


--
-- Name: m2_qg_authorizations m2_qg_authorizations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_authorizations
    ADD CONSTRAINT m2_qg_authorizations_pkey PRIMARY KEY (authorization_id);


--
-- Name: m2_qg_candidate_reviews m2_qg_candidate_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_candidate_reviews
    ADD CONSTRAINT m2_qg_candidate_reviews_pkey PRIMARY KEY (candidate_id, reviewer_id);


--
-- Name: m2_qg_candidates m2_qg_candidates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_candidates
    ADD CONSTRAINT m2_qg_candidates_pkey PRIMARY KEY (candidate_id);


--
-- Name: m2_qg_consent_consumptions m2_qg_consent_consumptions_authorization_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_consumptions
    ADD CONSTRAINT m2_qg_consent_consumptions_authorization_key UNIQUE (authorization_id);


--
-- Name: m2_qg_consent_consumptions m2_qg_consent_consumptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_consumptions
    ADD CONSTRAINT m2_qg_consent_consumptions_pkey PRIMARY KEY (consent_id);


--
-- Name: m2_qg_consent_grants m2_qg_consent_grants_owner_pair_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_grants
    ADD CONSTRAINT m2_qg_consent_grants_owner_pair_key UNIQUE (consent_id, owner_user_id);


--
-- Name: m2_qg_consent_grants m2_qg_consent_grants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_grants
    ADD CONSTRAINT m2_qg_consent_grants_pkey PRIMARY KEY (consent_id);


--
-- Name: m2_qg_consent_grants m2_qg_consent_grants_request_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_grants
    ADD CONSTRAINT m2_qg_consent_grants_request_key UNIQUE (assessment_id, request_id);


--
-- Name: m2_qg_live_question_revisions m2_qg_live_question_revisions_child_question_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_live_question_revisions
    ADD CONSTRAINT m2_qg_live_question_revisions_child_question_id_key UNIQUE (child_question_id);


--
-- Name: m2_qg_live_question_revisions m2_qg_live_question_revisions_parent_question_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_live_question_revisions
    ADD CONSTRAINT m2_qg_live_question_revisions_parent_question_id_key UNIQUE (parent_question_id);


--
-- Name: m2_qg_live_question_revisions m2_qg_live_question_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_live_question_revisions
    ADD CONSTRAINT m2_qg_live_question_revisions_pkey PRIMARY KEY (revision_id);


--
-- Name: m2_qg_recovery_exceptions m2_qg_recovery_exceptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_recovery_exceptions
    ADD CONSTRAINT m2_qg_recovery_exceptions_pkey PRIMARY KEY (exception_id);


--
-- Name: m2_qg_v7_execution_consents m2_qg_v7_execution_consents_assessment_id_request_id_object_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_execution_consents
    ADD CONSTRAINT m2_qg_v7_execution_consents_assessment_id_request_id_object_key UNIQUE (assessment_id, request_id, objective_id);


--
-- Name: m2_qg_v7_execution_consents m2_qg_v7_execution_consents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_execution_consents
    ADD CONSTRAINT m2_qg_v7_execution_consents_pkey PRIMARY KEY (consent_id);


--
-- Name: m2_qg_v7_pool_decisions m2_qg_v7_pool_decisions_event_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_pool_decisions
    ADD CONSTRAINT m2_qg_v7_pool_decisions_event_id_key UNIQUE (event_id);


--
-- Name: m2_qg_v7_pool_decisions m2_qg_v7_pool_decisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_pool_decisions
    ADD CONSTRAINT m2_qg_v7_pool_decisions_pkey PRIMARY KEY (event_no);


--
-- Name: m2_qg_v7_questions m2_qg_v7_questions_body_once; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_questions
    ADD CONSTRAINT m2_qg_v7_questions_body_once UNIQUE (assessment_id, confirmation_id, assessment_revision, question_sha256);


--
-- Name: m2_qg_v7_questions m2_qg_v7_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_questions
    ADD CONSTRAINT m2_qg_v7_questions_pkey PRIMARY KEY (question_row_id);


--
-- Name: m2_qg_v7_questions m2_qg_v7_questions_run_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_questions
    ADD CONSTRAINT m2_qg_v7_questions_run_key UNIQUE (run_id, temp_key);


--
-- Name: m2_qg_v7_runs m2_qg_v7_runs_authorization_once; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_runs
    ADD CONSTRAINT m2_qg_v7_runs_authorization_once UNIQUE (qg_authorization_id);


--
-- Name: m2_qg_v7_runs m2_qg_v7_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_runs
    ADD CONSTRAINT m2_qg_v7_runs_pkey PRIMARY KEY (run_id);


--
-- Name: m2_research_clarifications m2_research_clarifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_clarifications
    ADD CONSTRAINT m2_research_clarifications_pkey PRIMARY KEY (objective_id);


--
-- Name: m2_research_objective_sources m2_research_objective_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_objective_sources
    ADD CONSTRAINT m2_research_objective_sources_pkey PRIMARY KEY (objective_id);


--
-- Name: m2_research_revisions m2_research_revisions_child_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_revisions
    ADD CONSTRAINT m2_research_revisions_child_id_key UNIQUE (child_id);


--
-- Name: m2_research_revisions m2_research_revisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_revisions
    ADD CONSTRAINT m2_research_revisions_pkey PRIMARY KEY (parent_id);


--
-- Name: m2_restored_v3_justification_decisions m2_restored_v3_justification__assessment_id_confirmation_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_restored_v3_justification_decisions
    ADD CONSTRAINT m2_restored_v3_justification__assessment_id_confirmation_id_key UNIQUE (assessment_id, confirmation_id, finding_key);


--
-- Name: m2_restored_v3_justification_decisions m2_restored_v3_justification_decisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_restored_v3_justification_decisions
    ADD CONSTRAINT m2_restored_v3_justification_decisions_pkey PRIMARY KEY (decision_id);


--
-- Name: m2_review_events m2_review_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_events
    ADD CONSTRAINT m2_review_events_pkey PRIMARY KEY (id);


--
-- Name: m2_review_question_versions m2_review_question_versions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_question_versions
    ADD CONSTRAINT m2_review_question_versions_pkey PRIMARY KEY (id);


--
-- Name: m2_review_question_versions m2_review_question_versions_supersedes_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_question_versions
    ADD CONSTRAINT m2_review_question_versions_supersedes_key UNIQUE (supersedes);


--
-- Name: ml_explanation_cache ml_explanation_cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ml_explanation_cache
    ADD CONSTRAINT ml_explanation_cache_pkey PRIMARY KEY (cache_key);


--
-- Name: osm2pgsql_properties osm2pgsql_properties_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.osm2pgsql_properties
    ADD CONSTRAINT osm2pgsql_properties_pkey PRIMARY KEY (property);


--
-- Name: m2_measurement_specs pk_measurement_spec; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_measurement_specs
    ADD CONSTRAINT pk_measurement_spec PRIMARY KEY (measurement_id, measurement_version);


--
-- Name: planet_osm_nodes planet_osm_nodes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planet_osm_nodes
    ADD CONSTRAINT planet_osm_nodes_pkey PRIMARY KEY (id);


--
-- Name: planet_osm_rels planet_osm_rels_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planet_osm_rels
    ADD CONSTRAINT planet_osm_rels_pkey PRIMARY KEY (id);


--
-- Name: planet_osm_ways planet_osm_ways_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planet_osm_ways
    ADD CONSTRAINT planet_osm_ways_pkey PRIMARY KEY (id);


--
-- Name: pr_car_iso pr_car_iso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_car_iso
    ADD CONSTRAINT pr_car_iso_pkey PRIMARY KEY (rid);


--
-- Name: pr_done pr_done_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_done
    ADD CONSTRAINT pr_done_pkey PRIMARY KEY (rid);


--
-- Name: pr_props pr_props_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_props
    ADD CONSTRAINT pr_props_pkey PRIMARY KEY (rid);


--
-- Name: pr_props pr_props_subject_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_props
    ADD CONSTRAINT pr_props_subject_id_key UNIQUE (subject_id);


--
-- Name: pr_walk_iso pr_walk_iso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_walk_iso
    ADD CONSTRAINT pr_walk_iso_pkey PRIMARY KEY (rid);


--
-- Name: pr_wd_hit pr_wd_hit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_wd_hit
    ADD CONSTRAINT pr_wd_hit_pkey PRIMARY KEY (rid, canon_uid);


--
-- Name: pr_wd_hit_x pr_wd_hit_x_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_wd_hit_x
    ADD CONSTRAINT pr_wd_hit_x_pkey PRIMARY KEY (rid, canon_uid);


--
-- Name: pr_wt_reach pr_wt_reach_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_wt_reach
    ADD CONSTRAINT pr_wt_reach_pkey PRIMARY KEY (rid, vid);


--
-- Name: pr_xdone pr_xdone_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_xdone
    ADD CONSTRAINT pr_xdone_pkey PRIMARY KEY (rid);


--
-- Name: psense_outlets psense_outlets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.psense_outlets
    ADD CONSTRAINT psense_outlets_pkey PRIMARY KEY (row_no);


--
-- Name: psense_outlets psense_outlets_subject_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.psense_outlets
    ADD CONSTRAINT psense_outlets_subject_id_key UNIQUE (subject_id);


--
-- Name: psense_routes psense_routes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.psense_routes
    ADD CONSTRAINT psense_routes_pkey PRIMARY KEY (subject_id, kind);


--
-- Name: psense_snap psense_snap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.psense_snap
    ADD CONSTRAINT psense_snap_pkey PRIMARY KEY (grp, vid, profile);


--
-- Name: pz_coords pz_coords_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pz_coords
    ADD CONSTRAINT pz_coords_pkey PRIMARY KEY (k);


--
-- Name: pz_geo pz_geo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pz_geo
    ADD CONSTRAINT pz_geo_pkey PRIMARY KEY (subject_id);


--
-- Name: pz_landscan pz_landscan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pz_landscan
    ADD CONSTRAINT pz_landscan_pkey PRIMARY KEY (k);


--
-- Name: pz_props pz_props_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pz_props
    ADD CONSTRAINT pz_props_pkey PRIMARY KEY (subject_id);


--
-- Name: pz_worldpop pz_worldpop_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pz_worldpop
    ADD CONSTRAINT pz_worldpop_pkey PRIMARY KEY (k);


--
-- Name: pzu_landscan pzu_landscan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pzu_landscan
    ADD CONSTRAINT pzu_landscan_pkey PRIMARY KEY (k);


--
-- Name: pzu_points pzu_points_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pzu_points
    ADD CONSTRAINT pzu_points_pkey PRIMARY KEY (k);


--
-- Name: pzu_worldpop pzu_worldpop_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pzu_worldpop
    ADD CONSTRAINT pzu_worldpop_pkey PRIMARY KEY (k);


--
-- Name: state_hies state_hies_nk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.state_hies
    ADD CONSTRAINT state_hies_nk UNIQUE (state, date);


--
-- Name: state_population state_population_nk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.state_population
    ADD CONSTRAINT state_population_nk UNIQUE (state, date);


--
-- Name: sw_positive_fnb_population_features sw_positive_fnb_population_features_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sw_positive_fnb_population_features
    ADD CONSTRAINT sw_positive_fnb_population_features_pkey PRIMARY KEY (subject_id);


--
-- Name: u955_landscan u955_landscan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.u955_landscan
    ADD CONSTRAINT u955_landscan_pkey PRIMARY KEY (k);


--
-- Name: ug_feed ug_feed_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ug_feed
    ADD CONSTRAINT ug_feed_pkey PRIMARY KEY (feed);


--
-- Name: ug_route ug_route_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ug_route
    ADD CONSTRAINT ug_route_pkey PRIMARY KEY (feed, route_id);


--
-- Name: ug_stop ug_stop_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ug_stop
    ADD CONSTRAINT ug_stop_pkey PRIMARY KEY (stop_uid);


--
-- Name: m2_bdj_objective_admissions uq_admission_once; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_admissions
    ADD CONSTRAINT uq_admission_once UNIQUE (proposal_id);


--
-- Name: m2_bdj_objective_admissions uq_admission_request; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_admissions
    ADD CONSTRAINT uq_admission_request UNIQUE (assessment_id, request_id);


--
-- Name: assessment uq_assessment_user_property; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment
    ADD CONSTRAINT uq_assessment_user_property UNIQUE (user_id, property_id);


--
-- Name: m2_business_contexts uq_bcb_full_source; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_contexts
    ADD CONSTRAINT uq_bcb_full_source UNIQUE (context_id, confirmation_id, assessment_id, assessment_revision, owner_user_id);


--
-- Name: m2_bdj_objective_decisions uq_bdj_decision_confirmation; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_decisions
    ADD CONSTRAINT uq_bdj_decision_confirmation UNIQUE (decision_id, confirmation_id);


--
-- Name: m2_bdj_objective_proposals uq_bdj_proposal_admission_identity; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_proposals
    ADD CONSTRAINT uq_bdj_proposal_admission_identity UNIQUE (proposal_id, assessment_id, confirmation_id, source_fingerprint);


--
-- Name: m2_bdj_objective_decisions uq_bdj_proposal_decision; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_decisions
    ADD CONSTRAINT uq_bdj_proposal_decision UNIQUE (proposal_id);


--
-- Name: m2_answer_revisions uq_m2_answer_revision; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_answer_revisions
    ADD CONSTRAINT uq_m2_answer_revision UNIQUE (assessment_id, item_version_id, assessment_revision);


--
-- Name: m2_assessments uq_m2_assessment_owner; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessments
    ADD CONSTRAINT uq_m2_assessment_owner UNIQUE (id, owner_user_id);


--
-- Name: m2_bdj_evaluations uq_m2_bdj_evaluation; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_evaluations
    ADD CONSTRAINT uq_m2_bdj_evaluation UNIQUE (assessment_id, assessment_revision, evaluator_version);


--
-- Name: m2_bdj_findings uq_m2_bdj_rule_revision; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_findings
    ADD CONSTRAINT uq_m2_bdj_rule_revision UNIQUE (assessment_id, assessment_revision, rule_id, rule_version);


--
-- Name: m2_clarification_events uq_m2_clarification_request; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_clarification_events
    ADD CONSTRAINT uq_m2_clarification_request UNIQUE (assessment_id, request_id);


--
-- Name: m2_clarification_events uq_m2_clarification_sequence; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_clarification_events
    ADD CONSTRAINT uq_m2_clarification_sequence UNIQUE (assessment_id, assessment_revision, event_sequence);


--
-- Name: m2_confirmation_snapshots uq_m2_confirmation_revision; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmation_snapshots
    ADD CONSTRAINT uq_m2_confirmation_revision UNIQUE (assessment_id, assessment_revision);


--
-- Name: m2_confirmation_snapshots uq_m2_confirmation_source; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmation_snapshots
    ADD CONSTRAINT uq_m2_confirmation_source UNIQUE (id, assessment_id, assessment_revision, actor_user_id);


--
-- Name: m2_bdj_findings uq_m2_finding_source; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_findings
    ADD CONSTRAINT uq_m2_finding_source UNIQUE (id, assessment_id, assessment_revision);


--
-- Name: m2_instrument_versions uq_m2_instrument_code_version; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_instrument_versions
    ADD CONSTRAINT uq_m2_instrument_code_version UNIQUE (code, version_tag);


--
-- Name: m2_item_versions uq_m2_item_instrument_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_item_versions
    ADD CONSTRAINT uq_m2_item_instrument_key UNIQUE (instrument_id, item_key);


--
-- Name: m2_review_events uq_m2_review_revision; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_events
    ADD CONSTRAINT uq_m2_review_revision UNIQUE (assessment_id, assessment_revision);


--
-- Name: m2_qg_authorizations uq_qg_auth_request; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_authorizations
    ADD CONSTRAINT uq_qg_auth_request UNIQUE (assessment_id, request_id);


--
-- Name: ur_car_iso ur_car_iso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ur_car_iso
    ADD CONSTRAINT ur_car_iso_pkey PRIMARY KEY (rid);


--
-- Name: ur_done ur_done_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ur_done
    ADD CONSTRAINT ur_done_pkey PRIMARY KEY (rid);


--
-- Name: ur_walk_iso ur_walk_iso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ur_walk_iso
    ADD CONSTRAINT ur_walk_iso_pkey PRIMARY KEY (rid);


--
-- Name: ur_wd_hit ur_wd_hit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ur_wd_hit
    ADD CONSTRAINT ur_wd_hit_pkey PRIMARY KEY (rid, canon_uid);


--
-- Name: ur_wd_hit_x ur_wd_hit_x_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ur_wd_hit_x
    ADD CONSTRAINT ur_wd_hit_x_pkey PRIMARY KEY (rid, canon_uid);


--
-- Name: ur_wt_reach ur_wt_reach_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ur_wt_reach
    ADD CONSTRAINT ur_wt_reach_pkey PRIMARY KEY (rid, vid);


--
-- Name: ur_xdone ur_xdone_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ur_xdone
    ADD CONSTRAINT ur_xdone_pkey PRIMARY KEY (rid);


--
-- Name: usense_props usense_props_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usense_props
    ADD CONSTRAINT usense_props_pkey PRIMARY KEY (rid);


--
-- Name: usense_props usense_props_subject_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usense_props
    ADD CONSTRAINT usense_props_subject_id_key UNIQUE (subject_id);


--
-- Name: user_tokens user_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_tokens
    ADD CONSTRAINT user_tokens_pkey PRIMARY KEY (token_id);


--
-- Name: user_tokens user_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_tokens
    ADD CONSTRAINT user_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: worldpop_2025_constrained worldpop_2025_constrained_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worldpop_2025_constrained
    ADD CONSTRAINT worldpop_2025_constrained_pkey PRIMARY KEY (rid);


--
-- Name: recovery_values recovery_values_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.recovery_values
    ADD CONSTRAINT recovery_values_pkey PRIMARY KEY (subject_id, column_name);


--
-- Name: rx_availability_1849 rx_availability_1849_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_availability_1849
    ADD CONSTRAINT rx_availability_1849_pkey PRIMARY KEY (subject_id);


--
-- Name: rx_car_iso rx_car_iso_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_car_iso
    ADD CONSTRAINT rx_car_iso_pkey PRIMARY KEY (track, rid);


--
-- Name: rx_characteristics_955 rx_characteristics_955_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_characteristics_955
    ADD CONSTRAINT rx_characteristics_955_pkey PRIMARY KEY (subject_id);


--
-- Name: rx_competitor_category_map rx_competitor_category_map_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_competitor_category_map
    ADD CONSTRAINT rx_competitor_category_map_pkey PRIMARY KEY (source_column, raw_value, normalized_class, rule);


--
-- Name: rx_competitor_dedupe rx_competitor_dedupe_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_competitor_dedupe
    ADD CONSTRAINT rx_competitor_dedupe_pkey PRIMARY KEY (candidate_id);


--
-- Name: rx_competitor_features_1849 rx_competitor_features_1849_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_competitor_features_1849
    ADD CONSTRAINT rx_competitor_features_1849_pkey PRIMARY KEY (subject_id);


--
-- Name: rx_competitor_outlets rx_competitor_outlets_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_competitor_outlets
    ADD CONSTRAINT rx_competitor_outlets_pkey PRIMARY KEY (candidate_id);


--
-- Name: rx_density_955 rx_density_955_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_density_955
    ADD CONSTRAINT rx_density_955_pkey PRIMARY KEY (subject_id);


--
-- Name: rx_feature rx_feature_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_feature
    ADD CONSTRAINT rx_feature_pkey PRIMARY KEY (track, rid, column_name);


--
-- Name: rx_matrix_1849_recovered rx_matrix_1849_recovered_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_matrix_1849_recovered
    ADD CONSTRAINT rx_matrix_1849_recovered_pkey PRIMARY KEY (subject_id);


--
-- Name: rx_parking_audit rx_parking_audit_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_parking_audit
    ADD CONSTRAINT rx_parking_audit_pkey PRIMARY KEY (topic, value);


--
-- Name: rx_parking_recovery_1849 rx_parking_recovery_1849_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_parking_recovery_1849
    ADD CONSTRAINT rx_parking_recovery_1849_pkey PRIMARY KEY (subject_id);


--
-- Name: rx_q1_q5_scores_955 rx_q1_q5_scores_955_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_q1_q5_scores_955
    ADD CONSTRAINT rx_q1_q5_scores_955_pkey PRIMARY KEY (subject_id);


--
-- Name: rx_walk_iso rx_walk_iso_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_walk_iso
    ADD CONSTRAINT rx_walk_iso_pkey PRIMARY KEY (track, rid);


--
-- Name: rx_walk_poly rx_walk_poly_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_walk_poly
    ADD CONSTRAINT rx_walk_poly_pkey PRIMARY KEY (track, rid);


--
-- Name: rx_wd_hit rx_wd_hit_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_wd_hit
    ADD CONSTRAINT rx_wd_hit_pkey PRIMARY KEY (track, rid, canon_uid);


--
-- Name: rx_wd_hit_x rx_wd_hit_x_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_wd_hit_x
    ADD CONSTRAINT rx_wd_hit_x_pkey PRIMARY KEY (track, rid, canon_uid);


--
-- Name: rx_worldpop_status rx_worldpop_status_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_worldpop_status
    ADD CONSTRAINT rx_worldpop_status_pkey PRIMARY KEY (track, subject_id, colname);


--
-- Name: rx_wp_overlay rx_wp_overlay_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_wp_overlay
    ADD CONSTRAINT rx_wp_overlay_pkey PRIMARY KEY (track, rid, colname);


--
-- Name: rx_wt_reach rx_wt_reach_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.rx_wt_reach
    ADD CONSTRAINT rx_wt_reach_pkey PRIMARY KEY (track, rid, vid);


--
-- Name: status_1849 status_1849_pkey; Type: CONSTRAINT; Schema: rcv_2026_11_09; Owner: -
--

ALTER TABLE ONLY rcv_2026_11_09.status_1849
    ADD CONSTRAINT status_1849_pkey PRIMARY KEY (subject_id, column_name);


--
-- Name: subject_features subject_features_pkey; Type: CONSTRAINT; Schema: sitewise_analytics; Owner: -
--

ALTER TABLE ONLY sitewise_analytics.subject_features
    ADD CONSTRAINT subject_features_pkey PRIMARY KEY (subject_id);


--
-- Name: transit_stop_reconciliation transit_stop_reconciliation_pkey; Type: CONSTRAINT; Schema: sitewise_analytics; Owner: -
--

ALTER TABLE ONLY sitewise_analytics.transit_stop_reconciliation
    ADD CONSTRAINT transit_stop_reconciliation_pkey PRIMARY KEY (canonical_identity);


--
-- Name: pois_master_poi_category_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX pois_master_poi_category_idx ON demand_gen.pois_master USING btree (poi_category);


--
-- Name: pois_master_rep_geom_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX pois_master_rep_geom_idx ON demand_gen.pois_master USING gist (rep_geom);


--
-- Name: pois_master_rep_geom_idx1; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX pois_master_rep_geom_idx1 ON demand_gen.pois_master USING gist (((rep_geom)::public.geography));


--
-- Name: pois_raw_cat_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX pois_raw_cat_idx ON demand_gen.pois_raw USING btree (poi_category);


--
-- Name: pois_raw_geog_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX pois_raw_geog_idx ON demand_gen.pois_raw USING gist (((rep_geom)::public.geography));


--
-- Name: states_way_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX states_way_idx ON demand_gen.states USING gist (way);


--
-- Name: subject_poi_pairs_poi_category_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX subject_poi_pairs_poi_category_idx ON demand_gen.subject_poi_pairs USING btree (poi_category);


--
-- Name: subject_poi_pairs_subject_id_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX subject_poi_pairs_subject_id_idx ON demand_gen.subject_poi_pairs USING btree (subject_id);


--
-- Name: subjects_geom_idx; Type: INDEX; Schema: demand_gen; Owner: -
--

CREATE INDEX subjects_geom_idx ON demand_gen.subjects USING gist (geom);


--
-- Name: candidates_cat_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX candidates_cat_idx ON fnb_a.candidates USING btree (outlet_category);


--
-- Name: candidates_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX candidates_geom_idx ON fnb_a.candidates USING gist (geom);


--
-- Name: coord_check_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX coord_check_key_idx ON fnb_a.coord_check USING btree (outlet_key);


--
-- Name: demand_pois_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX demand_pois_geom_idx ON fnb_a.demand_pois USING gist (geom);


--
-- Name: district_income_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX district_income_key_idx ON fnb_a.district_income USING btree (state_key, district_key);


--
-- Name: dup_pairs_a_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX dup_pairs_a_idx ON fnb_a.dup_pairs USING btree (a_id);


--
-- Name: evidence_outlet_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX evidence_outlet_idx ON fnb_a.evidence USING btree (outlet_key);


--
-- Name: f_demand_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX f_demand_key_idx ON fnb_a.f_demand USING btree (outlet_key);


--
-- Name: f_roads_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX f_roads_key_idx ON fnb_a.f_roads USING btree (outlet_key);


--
-- Name: f_socioeconomic_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX f_socioeconomic_key_idx ON fnb_a.f_socioeconomic USING btree (outlet_key);


--
-- Name: f_transit_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX f_transit_key_idx ON fnb_a.f_transit USING btree (outlet_key);


--
-- Name: fnb_outlet_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX fnb_outlet_geom_idx ON fnb_a.fnb_outlet USING gist (geom);


--
-- Name: fnb_outlet_region_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX fnb_outlet_region_idx ON fnb_a.fnb_outlet USING btree (study_region);


--
-- Name: graph_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX graph_geom_idx ON fnb_a.graph USING gist (geom);


--
-- Name: graph_id_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX graph_id_idx ON fnb_a.graph USING btree (id);


--
-- Name: graph_nodes_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX graph_nodes_geom_idx ON fnb_a.graph_nodes USING gist (geom);


--
-- Name: graph_nodes_id_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX graph_nodes_id_idx ON fnb_a.graph_nodes USING btree (node_id);


--
-- Name: graph_source_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX graph_source_idx ON fnb_a.graph USING btree (source);


--
-- Name: graph_target_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX graph_target_idx ON fnb_a.graph USING btree (target);


--
-- Name: idx_duplicate_review_incoming; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX idx_duplicate_review_incoming ON fnb_a.duplicate_review USING btree (incoming_source_name, incoming_record_id);


--
-- Name: idx_fnb_outlet_natural_key; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX idx_fnb_outlet_natural_key ON fnb_a.fnb_outlet USING btree (source_provider, source_record_id);


--
-- Name: idx_fnb_outlet_stage_coords; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX idx_fnb_outlet_stage_coords ON fnb_a.fnb_outlet_stage USING btree (latitude, longitude);


--
-- Name: idx_refresh_run_started; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX idx_refresh_run_started ON fnb_a.refresh_run USING btree (started_at DESC);


--
-- Name: ix_sw_outlet_source_outlet_id; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX ix_sw_outlet_source_outlet_id ON fnb_a.outlet_source_ids USING btree (outlet_id);


--
-- Name: major_roads_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX major_roads_geom_idx ON fnb_a.major_roads USING gist (geom);


--
-- Name: net_edges_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX net_edges_geom_idx ON fnb_a.net_edges USING gist (geom);


--
-- Name: net_nodes_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX net_nodes_geom_idx ON fnb_a.net_nodes USING gist (geom);


--
-- Name: outlet_canonical_gid_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_canonical_gid_idx ON fnb_a.outlet_canonical USING btree (group_root);


--
-- Name: outlet_geo_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_geo_geom_idx ON fnb_a.outlet_geo USING gist (geom);


--
-- Name: outlet_geo_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_geo_key_idx ON fnb_a.outlet_geo USING btree (outlet_key);


--
-- Name: outlet_labels_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_labels_key_idx ON fnb_a.outlet_labels USING btree (outlet_key);


--
-- Name: outlet_labels_v2_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_labels_v2_key_idx ON fnb_a.outlet_labels_v2 USING btree (outlet_key);


--
-- Name: outlet_names_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_names_geom_idx ON fnb_a.outlet_names USING gist (geom);


--
-- Name: outlet_names_id_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_names_id_idx ON fnb_a.outlet_names USING btree (candidate_id);


--
-- Name: outlet_node_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_node_key_idx ON fnb_a.outlet_node USING btree (outlet_key);


--
-- Name: outlet_positive_label_outcome_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_positive_label_outcome_idx ON fnb_a.outlet_positive_label USING btree (label_outcome);


--
-- Name: outlet_scope_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_scope_key_idx ON fnb_a.outlet_scope USING btree (outlet_key);


--
-- Name: outlet_scope_region_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_scope_region_idx ON fnb_a.outlet_scope USING btree (study_region, main_category, verification_status);


--
-- Name: outlet_verification_status_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlet_verification_status_idx ON fnb_a.outlet_verification USING btree (verification_status);


--
-- Name: outlets_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlets_geom_idx ON fnb_a.outlets USING gist (geom);


--
-- Name: outlets_group_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX outlets_group_idx ON fnb_a.outlets USING btree (group_root);


--
-- Name: ov_places_lonlat_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX ov_places_lonlat_idx ON fnb_a.overture_places USING btree (longitude, latitude);


--
-- Name: ov_places_name_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX ov_places_name_idx ON fnb_a.overture_places USING btree (lower(name_primary));


--
-- Name: property_geospatial_feature_region_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX property_geospatial_feature_region_idx ON fnb_a.property_geospatial_feature USING btree (study_region);


--
-- Name: pu_competitors_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX pu_competitors_geom_idx ON fnb_a.pu_competitors USING gist (geom);


--
-- Name: pu_features_key_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX pu_features_key_idx ON fnb_a.pu_features USING btree (sample_key);


--
-- Name: pu_points_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX pu_points_geom_idx ON fnb_a.pu_points USING gist (geom);


--
-- Name: pu_points_kind_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX pu_points_kind_idx ON fnb_a.pu_points USING btree (kind);


--
-- Name: road_junctions_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX road_junctions_geom_idx ON fnb_a.road_junctions USING gist (geom);


--
-- Name: study_area_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX study_area_geom_idx ON fnb_a.study_area USING gist (geom);


--
-- Name: transit_poi_node_id_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX transit_poi_node_id_idx ON fnb_a.transit_poi_node USING btree (poi_id);


--
-- Name: transit_pois_geom_idx; Type: INDEX; Schema: fnb_a; Owner: -
--

CREATE INDEX transit_pois_geom_idx ON fnb_a.transit_pois USING gist (way);


--
-- Name: capture_frame_matches_session_state_idx; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX capture_frame_matches_session_state_idx ON fyp.capture_frame_matches USING btree (session_id, state);


--
-- Name: fyp_rental_properties_catalogue_id_uq; Type: INDEX; Schema: fyp; Owner: -
--

CREATE UNIQUE INDEX fyp_rental_properties_catalogue_id_uq ON fyp.rental_properties USING btree (catalogue_id);


--
-- Name: idx_360_frames_session; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_360_frames_session ON fyp.capture_frames USING btree (session_id);


--
-- Name: idx_360_jobs_session; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_360_jobs_session ON fyp.panorama_jobs USING btree (session_id);


--
-- Name: idx_360_sessions_property; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_360_sessions_property ON fyp.capture_sessions USING btree (property_id);


--
-- Name: idx_capture_frames_cloud_pending; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_capture_frames_cloud_pending ON fyp.capture_frames USING btree (cloud_sync_status) WHERE ((cloud_sync_status)::text = 'pending'::text);


--
-- Name: idx_panoramas_property; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_panoramas_property ON fyp.panoramas USING btree (property_id);


--
-- Name: idx_pec_category_status; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_pec_category_status ON fyp.property_enrichment_category USING btree (category, status);


--
-- Name: idx_pec_property; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_pec_property ON fyp.property_enrichment_category USING btree (property_id);


--
-- Name: idx_pec_status; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_pec_status ON fyp.property_enrichment_category USING btree (status);


--
-- Name: idx_photos_property; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_photos_property ON fyp.property_photos USING btree (property_id);


--
-- Name: idx_property_enquiry_created; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_property_enquiry_created ON fyp.property_enquiry USING btree (created_at DESC);


--
-- Name: idx_property_enquiry_property; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_property_enquiry_property ON fyp.property_enquiry USING btree (property_id);


--
-- Name: idx_property_enquiry_status; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_property_enquiry_status ON fyp.property_enquiry USING btree (status);


--
-- Name: idx_provider_verification_status; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_provider_verification_status ON fyp.provider_verification USING btree (status);


--
-- Name: idx_rp_city; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_rp_city ON fyp.rental_properties USING btree (city);


--
-- Name: idx_rp_geom; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_rp_geom ON fyp.rental_properties USING gist (geom);


--
-- Name: idx_rp_owner; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_rp_owner ON fyp.rental_properties USING btree (owner_id);


--
-- Name: idx_rp_price; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_rp_price ON fyp.rental_properties USING btree (rental_price);


--
-- Name: idx_rp_state; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_rp_state ON fyp.rental_properties USING btree (state);


--
-- Name: idx_rp_status; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX idx_rp_status ON fyp.rental_properties USING btree (verification_status, is_published);


--
-- Name: ix_agent_listing_assignment_agent; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_agent_listing_assignment_agent ON fyp.agent_listing_assignment USING btree (agent_id);


--
-- Name: ix_assessment_property_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_assessment_property_id ON fyp.assessment USING btree (property_id);


--
-- Name: ix_assessment_updated_at; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_assessment_updated_at ON fyp.assessment USING btree (updated_at);


--
-- Name: ix_assessment_user_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_assessment_user_id ON fyp.assessment USING btree (user_id);


--
-- Name: ix_listing_change_audit_actor_user_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_listing_change_audit_actor_user_id ON fyp.listing_change_audit USING btree (actor_user_id);


--
-- Name: ix_listing_change_audit_change_request_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_listing_change_audit_change_request_id ON fyp.listing_change_audit USING btree (change_request_id);


--
-- Name: ix_listing_change_audit_created_at; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_listing_change_audit_created_at ON fyp.listing_change_audit USING btree (created_at);


--
-- Name: ix_listing_change_audit_listing_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_listing_change_audit_listing_id ON fyp.listing_change_audit USING btree (listing_id);


--
-- Name: ix_listing_change_request_listing_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_listing_change_request_listing_id ON fyp.listing_change_request USING btree (listing_id);


--
-- Name: ix_listing_change_request_proposed_by; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_listing_change_request_proposed_by ON fyp.listing_change_request USING btree (proposed_by);


--
-- Name: ix_listing_change_request_status; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_listing_change_request_status ON fyp.listing_change_request USING btree (status);


--
-- Name: ix_ml_explanation_cache_claimed_at; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_ml_explanation_cache_claimed_at ON fyp.ml_explanation_cache USING btree (claimed_at);


--
-- Name: ix_ml_explanation_cache_property_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_ml_explanation_cache_property_id ON fyp.ml_explanation_cache USING btree (property_id);


--
-- Name: ix_ml_explanation_cache_status; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_ml_explanation_cache_status ON fyp.ml_explanation_cache USING btree (status);


--
-- Name: ix_notifications_recipient_created; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_notifications_recipient_created ON fyp.notifications USING btree (recipient_user_id, created_at);


--
-- Name: ix_notifications_recipient_unread; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_notifications_recipient_unread ON fyp.notifications USING btree (recipient_user_id, is_read);


--
-- Name: ix_property_verification_submitted_by; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_property_verification_submitted_by ON fyp.property_verification USING btree (submitted_by);


--
-- Name: ix_recommendation_result_batch; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_recommendation_result_batch ON fyp.recommendation_result USING btree (batch_id);


--
-- Name: ix_recommendation_result_user_batch; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_recommendation_result_user_batch ON fyp.recommendation_result USING btree (user_id, batch_id);


--
-- Name: ix_rental_properties_postcode; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_rental_properties_postcode ON fyp.rental_properties USING btree (postcode);


--
-- Name: ix_sw_listing_sources_property_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_sw_listing_sources_property_id ON fyp.property_listing_sources USING btree (property_id);


--
-- Name: ix_verification_audit_created_at; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_verification_audit_created_at ON fyp.verification_audit USING btree (created_at);


--
-- Name: ix_verification_audit_property_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_verification_audit_property_id ON fyp.verification_audit USING btree (property_id);


--
-- Name: ix_verification_audit_verification_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_verification_audit_verification_id ON fyp.verification_audit USING btree (verification_id);


--
-- Name: ix_verification_document_property_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_verification_document_property_id ON fyp.verification_document USING btree (property_id);


--
-- Name: ix_verification_document_verification_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX ix_verification_document_verification_id ON fyp.verification_document USING btree (verification_id);


--
-- Name: rental_properties_owner_user_idx; Type: INDEX; Schema: fyp; Owner: -
--

CREATE INDEX rental_properties_owner_user_idx ON fyp.rental_properties USING btree (owner_user_id);


--
-- Name: uq_panorama_jobs_session_live; Type: INDEX; Schema: fyp; Owner: -
--

CREATE UNIQUE INDEX uq_panorama_jobs_session_live ON fyp.panorama_jobs USING btree (session_id) WHERE (status = ANY (ARRAY['queued'::text, 'processing'::text]));


--
-- Name: uq_rental_properties_draft_request_key; Type: INDEX; Schema: fyp; Owner: -
--

CREATE UNIQUE INDEX uq_rental_properties_draft_request_key ON fyp.rental_properties USING btree (draft_request_key) WHERE (draft_request_key IS NOT NULL);


--
-- Name: uq_sw_listing_source_external_id; Type: INDEX; Schema: fyp; Owner: -
--

CREATE UNIQUE INDEX uq_sw_listing_source_external_id ON fyp.property_listing_sources USING btree (source_platform, source_listing_id) WHERE (source_listing_id IS NOT NULL);


--
-- Name: all_points_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX all_points_geom_idx ON fyp_features.all_points USING gist (geom);


--
-- Name: bufs_g3000_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX bufs_g3000_idx ON fyp_features.bufs USING gist (g3000);


--
-- Name: buildings_study_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX buildings_study_geom_idx ON fyp_features.buildings_study USING gist (geom);


--
-- Name: gat_trip_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX gat_trip_idx ON fyp_features.gtfs_active_trips USING btree (trip_uid, daytype);


--
-- Name: gdep_stop_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX gdep_stop_idx ON fyp_features.gtfs_dep USING btree (stop_uid, daytype);


--
-- Name: gsm_gix; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX gsm_gix ON fyp_features.gtfs_stop_modes USING gist (geom);


--
-- Name: gst_stop_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX gst_stop_idx ON fyp_features.gtfs_stop_times USING btree (stop_uid);


--
-- Name: gst_trip_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX gst_trip_idx ON fyp_features.gtfs_stop_times USING btree (trip_uid);


--
-- Name: gtfs_stops_gix; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX gtfs_stops_gix ON fyp_features.gtfs_stops USING gist (geom);


--
-- Name: iso_edges_source_record_id_cost_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX iso_edges_source_record_id_cost_idx ON fyp_features.iso_edges USING btree (source_record_id, cost);


--
-- Name: node_cost_source_record_id_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX node_cost_source_record_id_node_idx ON fyp_features.node_cost USING btree (source_record_id, node);


--
-- Name: osm_transit_pts_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX osm_transit_pts_geom_idx ON fyp_features.osm_transit_pts_v2 USING gist (geom);


--
-- Name: ped_deg_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX ped_deg_node_idx ON fyp_features.ped_deg USING btree (node);


--
-- Name: ped_junctions_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX ped_junctions_geom_idx ON fyp_features.ped_junctions_v2 USING gist (geom);


--
-- Name: pilot_reach_start_vid_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX pilot_reach_start_vid_node_idx ON fyp_features.pilot_reach USING btree (start_vid, node);


--
-- Name: prop_comp_source_record_id_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_comp_source_record_id_idx ON fyp_features.prop_comp USING btree (source_record_id);


--
-- Name: prop_input_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_input_geom_idx ON fyp_features.prop_input USING gist (geom);


--
-- Name: prop_reach2_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_reach2_node_idx ON fyp_features.prop_reach2 USING btree (node);


--
-- Name: prop_reach2_start_vid_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_reach2_start_vid_node_idx ON fyp_features.prop_reach2 USING btree (start_vid, node);


--
-- Name: prop_reach_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_reach_idx ON fyp_features.prop_reach USING btree (start_vid, node);


--
-- Name: prop_reach_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_reach_node_idx ON fyp_features.prop_reach USING btree (node);


--
-- Name: prop_snap2_start_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_snap2_start_node_idx ON fyp_features.prop_snap2 USING btree (start_node);


--
-- Name: prop_stop_source_record_id_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX prop_stop_source_record_id_idx ON fyp_features.prop_stop USING btree (source_record_id);


--
-- Name: road_deg_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX road_deg_node_idx ON fyp_features.road_deg USING btree (node);


--
-- Name: road_junctions_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX road_junctions_geom_idx ON fyp_features.road_junctions_v2 USING gist (geom);


--
-- Name: roads_v2_way_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX roads_v2_way_idx ON fyp_features.roads_v2 USING gist (way);


--
-- Name: stop_snap_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX stop_snap_node_idx ON fyp_features.stop_snap USING btree (node_id);


--
-- Name: study_area_gix; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX study_area_gix ON fyp_features.study_area USING gist (geom);


--
-- Name: walk_deg_node_id_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_deg_node_id_idx ON fyp_features.walk_deg USING btree (node_id);


--
-- Name: walk_edges_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_edges_geom_idx ON fyp_features.walk_edges USING gist (way);


--
-- Name: walk_edges_source_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_edges_source_idx ON fyp_features.walk_edges USING btree (source);


--
-- Name: walk_edges_target_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_edges_target_idx ON fyp_features.walk_edges USING btree (target);


--
-- Name: walk_nodes_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_nodes_geom_idx ON fyp_features.walk_nodes USING gist (geom);


--
-- Name: walk_nodes_xy_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_nodes_xy_idx ON fyp_features.walk_nodes USING btree (x, y);


--
-- Name: walk_vertices_geom_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_vertices_geom_idx ON fyp_features.walk_vertices USING gist (geom);


--
-- Name: walk_vertices_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_vertices_node_idx ON fyp_features.walk_vertices USING btree (node_id);


--
-- Name: walk_vertices_xy_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX walk_vertices_xy_idx ON fyp_features.walk_vertices USING btree (x, y);


--
-- Name: we_components_node_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX we_components_node_idx ON fyp_features.we_components USING btree (node);


--
-- Name: we_edges_source_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX we_edges_source_idx ON fyp_features.we_edges USING btree (source);


--
-- Name: we_edges_target_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX we_edges_target_idx ON fyp_features.we_edges USING btree (target);


--
-- Name: we_edges_way_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX we_edges_way_idx ON fyp_features.we_edges USING gist (way);


--
-- Name: wsp_prop_idx; Type: INDEX; Schema: fyp_features; Owner: -
--

CREATE INDEX wsp_prop_idx ON fyp_features.walk_stop_pairs USING btree (source_record_id);


--
-- Name: gtfs_osm_reconciliation_gtfs_geom_idx; Type: INDEX; Schema: mrf_2026_11_06; Owner: -
--

CREATE INDEX gtfs_osm_reconciliation_gtfs_geom_idx ON mrf_2026_11_06.gtfs_osm_reconciliation USING gist (gtfs_geom);


--
-- Name: buf_b1000_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX buf_b1000_idx ON popfeat.buf USING gist (b1000);


--
-- Name: buf_b3000_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX buf_b3000_idx ON popfeat.buf USING gist (b3000);


--
-- Name: buf_b300_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX buf_b300_idx ON popfeat.buf USING gist (b300);


--
-- Name: buf_b500_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX buf_b500_idx ON popfeat.buf USING gist (b500);


--
-- Name: feat_way_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX feat_way_idx ON popfeat.feat USING gist (way);


--
-- Name: in_study_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX in_study_idx ON popfeat.in_study USING btree (osm_id);


--
-- Name: node_cands_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX node_cands_idx ON popfeat.node_cands USING gist (way);


--
-- Name: node_src_way_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX node_src_way_idx ON popfeat.node_src USING gist (way);


--
-- Name: pairs_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX pairs_idx ON popfeat.pairs USING btree (id);


--
-- Name: poly_cands_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX poly_cands_idx ON popfeat.poly_cands USING gist (way);


--
-- Name: poly_src_osm_id_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX poly_src_osm_id_idx ON popfeat.poly_src USING btree (osm_id);


--
-- Name: property_pass_locations_geom_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX property_pass_locations_geom_idx ON popfeat.property_pass_locations USING gist (geom);


--
-- Name: study_rings_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX study_rings_idx ON popfeat.study_rings USING gist (g);


--
-- Name: tiles2_env_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX tiles2_env_idx ON popfeat.tiles2 USING gist (env);


--
-- Name: tiles_env_idx; Type: INDEX; Schema: popfeat; Owner: -
--

CREATE INDEX tiles_env_idx ON popfeat.tiles USING gist (env);


--
-- Name: rd_candidates_assessment_idx; Type: INDEX; Schema: project1; Owner: -
--

CREATE INDEX rd_candidates_assessment_idx ON project1.routing_design_candidates USING btree (assessment_id, question_id) WHERE (assessment_id IS NOT NULL);


--
-- Name: rd_candidates_call_idx; Type: INDEX; Schema: project1; Owner: -
--

CREATE INDEX rd_candidates_call_idx ON project1.routing_design_candidates USING btree (call_id);


--
-- Name: rd_candidates_status_idx; Type: INDEX; Schema: project1; Owner: -
--

CREATE INDEX rd_candidates_status_idx ON project1.routing_design_candidates USING btree (status, owner_review_required);


--
-- Name: rd_events_candidate_idx; Type: INDEX; Schema: project1; Owner: -
--

CREATE INDEX rd_events_candidate_idx ON project1.routing_design_events USING btree (candidate_id, created_at);


--
-- Name: rd_rules_one_active_per_question; Type: INDEX; Schema: project1; Owner: -
--

CREATE UNIQUE INDEX rd_rules_one_active_per_question ON project1.routing_design_rules USING btree (assessment_id, question_id) WHERE (status = 'ACTIVE'::text);


--
-- Name: attempts_run_attempt_stage_key; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE UNIQUE INDEX attempts_run_attempt_stage_key ON project1_ai.attempts USING btree (run_id, attempt_no, stage);


--
-- Name: bdj_results_assessment_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX bdj_results_assessment_idx ON project1_ai.bdj_results USING btree (assessment_id, assessment_revision, created_at DESC);


--
-- Name: bdj_results_owner_recent_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX bdj_results_owner_recent_idx ON project1_ai.bdj_results USING btree (owner_user_id, created_at DESC);


--
-- Name: explanation_results_current_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX explanation_results_current_idx ON project1_ai.explanation_results USING btree (assessment_id, snapshot_id, question_id, created_at DESC) WHERE (stale_reason IS NULL);


--
-- Name: explanation_results_owner_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX explanation_results_owner_idx ON project1_ai.explanation_results USING btree (owner_user_id, created_at DESC);


--
-- Name: ix_bdj_auth_consumption_run; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX ix_bdj_auth_consumption_run ON project1_ai.bdj_authorization_consumptions USING btree (run_id);


--
-- Name: ix_bdj_real_auth_lookup; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX ix_bdj_real_auth_lookup ON project1_ai.bdj_real_data_authorizations USING btree (assessment_id, assessment_revision, expires_at);


--
-- Name: ix_bdj_validation_diagnostics_result; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX ix_bdj_validation_diagnostics_result ON project1_ai.bdj_validation_diagnostics USING btree (result_id, stage, ordinal);


--
-- Name: qg_explanation_audit_candidate_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX qg_explanation_audit_candidate_idx ON project1_ai.qg_explanation_audit USING btree (assessment_id, candidate_id, recorded_at DESC);


--
-- Name: qg_explanation_audit_owner_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX qg_explanation_audit_owner_idx ON project1_ai.qg_explanation_audit USING btree (owner_user_id, recorded_at DESC);


--
-- Name: qg_explanation_event_audit_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX qg_explanation_event_audit_idx ON project1_ai.qg_explanation_audit_events USING btree (audit_id, occurred_at DESC);


--
-- Name: qg_explanation_event_owner_idx; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE INDEX qg_explanation_event_owner_idx ON project1_ai.qg_explanation_audit_events USING btree (owner_user_id, occurred_at DESC);


--
-- Name: uq_bdj_real_auth_live; Type: INDEX; Schema: project1_ai; Owner: -
--

CREATE UNIQUE INDEX uq_bdj_real_auth_live ON project1_ai.bdj_real_data_authorizations USING btree (assessment_id, assessment_revision, source_fingerprint, ruleset_version, rules_sha256, prompt_sha256) WHERE (consumed_at IS NULL);


--
-- Name: _fnb_pts_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX _fnb_pts_geom_idx ON public._fnb_pts USING gist (geom);


--
-- Name: _poi_bus_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX _poi_bus_geom_idx ON public._poi_bus USING gist (way);


--
-- Name: _wp_tiles_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX _wp_tiles_geom_idx ON public._wp_tiles USING gist (geom);


--
-- Name: cq_release_authority_events_campaign_id_scope_event_no_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cq_release_authority_events_campaign_id_scope_event_no_idx ON public.cq_release_authority_events USING btree (campaign_id, scope, event_no DESC);


--
-- Name: diva_roads_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX diva_roads_geom_idx ON public.diva_roads USING gist (geom);


--
-- Name: gadm_country_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX gadm_country_geom_idx ON public.gadm_country USING gist (geom);


--
-- Name: gadm_districts_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX gadm_districts_geom_idx ON public.gadm_districts USING gist (geom);


--
-- Name: gadm_states_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX gadm_states_geom_idx ON public.gadm_states USING gist (geom);


--
-- Name: idx_combined_roads_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_combined_roads_category ON public.combined_roads USING btree (road_category);


--
-- Name: idx_combined_roads_geom; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_combined_roads_geom ON public.combined_roads USING gist (geom);


--
-- Name: idx_hier_district; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hier_district ON public.malaysia_admin_hierarchy USING btree (district_code);


--
-- Name: idx_hier_geom; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hier_geom ON public.malaysia_admin_hierarchy USING gist (geom);


--
-- Name: idx_hier_state; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hier_state ON public.malaysia_admin_hierarchy USING btree (state_code);


--
-- Name: ix_assessment_property_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_assessment_property_id ON public.assessment USING btree (property_id);


--
-- Name: ix_assessment_updated_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_assessment_updated_at ON public.assessment USING btree (updated_at);


--
-- Name: ix_assessment_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_assessment_user_id ON public.assessment USING btree (user_id);


--
-- Name: ix_bcb_owner_assessment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bcb_owner_assessment ON public.m2_business_contexts USING btree (owner_user_id, assessment_id, created_at);


--
-- Name: ix_bdj_admissions_actor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bdj_admissions_actor ON public.m2_bdj_objective_admissions USING btree (actor_user_id, assessment_id);


--
-- Name: ix_bdj_admissions_confirmation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bdj_admissions_confirmation ON public.m2_bdj_objective_admissions USING btree (confirmation_id, created_at);


--
-- Name: ix_bdj_decisions_actor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bdj_decisions_actor ON public.m2_bdj_objective_decisions USING btree (decided_by, decided_at);


--
-- Name: ix_bdj_decisions_proposal; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bdj_decisions_proposal ON public.m2_bdj_objective_decisions USING btree (proposal_id);


--
-- Name: ix_bdj_proposals_evaluation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bdj_proposals_evaluation ON public.m2_bdj_objective_proposals USING btree (evaluation_id);


--
-- Name: ix_bdj_proposals_owner_assessment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_bdj_proposals_owner_assessment ON public.m2_bdj_objective_proposals USING btree (owner_user_id, assessment_id, confirmation_revision);


--
-- Name: ix_cq_answer_history; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cq_answer_history ON public.cq_answer_revisions USING btree (session_id, revision);


--
-- Name: ix_cq_lifecycle_cutoff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cq_lifecycle_cutoff ON public.cq_lifecycle_events USING btree (session_id, created_at, revision);


--
-- Name: ix_cq_participant; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cq_participant ON public.cq_participants USING btree (respondent_user_id, campaign_id);


--
-- Name: ix_cq_rejected_cutoff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cq_rejected_cutoff ON public.cq_rejected_answer_events USING btree (session_id, slot_id, created_at);


--
-- Name: ix_cq_render_cutoff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cq_render_cutoff ON public.cq_render_events USING btree (session_id, slot_id, created_at);


--
-- Name: ix_cq_synthetic_execution_session; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cq_synthetic_execution_session ON public.cq_synthetic_execution_events USING btree (session_id, revision, created_at);


--
-- Name: ix_cq_synthetic_run_records; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_cq_synthetic_run_records ON public.cq_synthetic_import_records USING btree (run_id, table_name);


--
-- Name: ix_ee01_scope; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_ee01_scope ON public.ee01_measurement_snapshots USING btree (owner_user_id, assessment_id, campaign_id, cutoff);


--
-- Name: ix_m2_answer_revisions_assessment_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_answer_revisions_assessment_id ON public.m2_answer_revisions USING btree (assessment_id);


--
-- Name: ix_m2_assessments_owner_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_assessments_owner_user_id ON public.m2_assessments USING btree (owner_user_id);


--
-- Name: ix_m2_confirmation_assessment_revision; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_confirmation_assessment_revision ON public.m2_confirmation_snapshots USING btree (assessment_id, assessment_revision);


--
-- Name: ix_m2_evaluations_assessment_revision; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_evaluations_assessment_revision ON public.m2_bdj_evaluations USING btree (assessment_id, assessment_revision);


--
-- Name: ix_m2_findings_assessment_revision; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_findings_assessment_revision ON public.m2_bdj_findings USING btree (assessment_id, assessment_revision);


--
-- Name: ix_m2_link_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_link_user ON public.m2_assessment_links USING btree (user_id);


--
-- Name: ix_m2_review_events_assessment_revision; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_review_events_assessment_revision ON public.m2_review_events USING btree (assessment_id, assessment_revision);


--
-- Name: ix_m2_uncertainties_confirmation_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_m2_uncertainties_confirmation_id ON public.m2_confirmed_uncertainties USING btree (confirmation_id);


--
-- Name: ix_measurement_decisions_measure; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_measurement_decisions_measure ON public.m2_measurement_decisions USING btree (measurement_id, measurement_version, decided_at);


--
-- Name: ix_measurement_specs_objective; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_measurement_specs_objective ON public.m2_measurement_specs USING btree (objective_id, status);


--
-- Name: ix_ml_explanation_cache_claimed_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_ml_explanation_cache_claimed_at ON public.ml_explanation_cache USING btree (claimed_at);


--
-- Name: ix_ml_explanation_cache_property_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_ml_explanation_cache_property_id ON public.ml_explanation_cache USING btree (property_id);


--
-- Name: ix_ml_explanation_cache_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_ml_explanation_cache_status ON public.ml_explanation_cache USING btree (status);


--
-- Name: ix_qg_auth_binding; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_qg_auth_binding ON public.m2_qg_authorizations USING btree (assessment_id, objective_id, measurement_id, measurement_version, source_fingerprint, prompt_version);


--
-- Name: ix_qg_candidates_assessment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_qg_candidates_assessment ON public.m2_qg_candidates USING btree (assessment_id, objective_id, created_at);


--
-- Name: ix_qg_candidates_authorization; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_qg_candidates_authorization ON public.m2_qg_candidates USING btree (qg_authorization_id);


--
-- Name: ix_qg_recovery_exception_scope; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_qg_recovery_exception_scope ON public.m2_qg_recovery_exceptions USING btree (assessment_id, objective_id, objective_decision_id);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: landscan_2024_st_convexhull_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX landscan_2024_st_convexhull_idx ON public.landscan_2024 USING gist (public.st_convexhull(rast));


--
-- Name: m2_bdj_objective_proposals_attempt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX m2_bdj_objective_proposals_attempt_idx ON public.m2_bdj_objective_proposals USING btree (assessment_id, run_id, attempt_no) WHERE (run_id IS NOT NULL);


--
-- Name: m2_qg_active_question_candidate_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX m2_qg_active_question_candidate_idx ON public.m2_qg_active_question USING btree (candidate_id);


--
-- Name: m2_qg_active_question_live_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX m2_qg_active_question_live_idx ON public.m2_qg_active_question USING btree (assessment_id, objective_id);


--
-- Name: m2_qg_active_question_supersedes_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX m2_qg_active_question_supersedes_key ON public.m2_qg_active_question USING btree (supersedes);


--
-- Name: m2_qg_candidate_reviews_reviewer_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX m2_qg_candidate_reviews_reviewer_idx ON public.m2_qg_candidate_reviews USING btree (reviewer_id);


--
-- Name: m2_qg_candidates_one_unresolved_additional; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX m2_qg_candidates_one_unresolved_additional ON public.m2_qg_candidates USING btree (assessment_id, objective_id, confirmation_id, assessment_revision) WHERE (((objective_id)::text ~~ 'proposal:%'::text) AND ((candidate_state)::text = ANY (ARRAY[('GENERATED'::character varying)::text, ('STRUCTURALLY_VALID'::character varying)::text, ('VALIDATED'::character varying)::text, ('UNDER_REVIEW'::character varying)::text])));


--
-- Name: m2_qg_v7_pool_decisions_assessment_id_question_row_id_event_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX m2_qg_v7_pool_decisions_assessment_id_question_row_id_event_idx ON public.m2_qg_v7_pool_decisions USING btree (assessment_id, question_row_id, event_no DESC);


--
-- Name: m2_qg_v7_questions_objective_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX m2_qg_v7_questions_objective_idx ON public.m2_qg_v7_questions USING btree (assessment_id, objective_id, created_at);


--
-- Name: pf_pop_driveg_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pf_pop_driveg_idx ON public.pf_pop USING gist (drive_isochrone_10min_geom);


--
-- Name: pf_pop_walkg_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pf_pop_walkg_idx ON public.pf_pop USING gist (walk_isochrone_10min_geom);


--
-- Name: planet_osm_line_osm_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_line_osm_id_idx ON public.planet_osm_line USING btree (osm_id);


--
-- Name: planet_osm_line_way_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_line_way_idx ON public.planet_osm_line USING gist (way);


--
-- Name: planet_osm_point_osm_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_point_osm_id_idx ON public.planet_osm_point USING btree (osm_id);


--
-- Name: planet_osm_point_way_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_point_way_idx ON public.planet_osm_point USING gist (way);


--
-- Name: planet_osm_polygon_osm_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_polygon_osm_id_idx ON public.planet_osm_polygon USING btree (osm_id);


--
-- Name: planet_osm_polygon_way_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_polygon_way_idx ON public.planet_osm_polygon USING gist (way);


--
-- Name: planet_osm_rels_node_members_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_rels_node_members_idx ON public.planet_osm_rels USING gin (public.planet_osm_member_ids(members, 'N'::character(1))) WITH (fastupdate=off);


--
-- Name: planet_osm_rels_way_members_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_rels_way_members_idx ON public.planet_osm_rels USING gin (public.planet_osm_member_ids(members, 'W'::character(1))) WITH (fastupdate=off);


--
-- Name: planet_osm_roads_osm_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_roads_osm_id_idx ON public.planet_osm_roads USING btree (osm_id);


--
-- Name: planet_osm_roads_way_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_roads_way_idx ON public.planet_osm_roads USING gist (way);


--
-- Name: planet_osm_ways_nodes_bucket_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX planet_osm_ways_nodes_bucket_idx ON public.planet_osm_ways USING gin (public.planet_osm_index_bucket(nodes)) WITH (fastupdate=off);


--
-- Name: pp_ls_drive10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pp_ls_drive10_rid_idx ON public.pp_ls_drive10 USING btree (rid);


--
-- Name: pp_ls_walk10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pp_ls_walk10_rid_idx ON public.pp_ls_walk10 USING btree (rid);


--
-- Name: pp_wp_drive10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pp_wp_drive10_rid_idx ON public.pp_wp_drive10 USING btree (rid);


--
-- Name: pp_wp_drive15_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pp_wp_drive15_rid_idx ON public.pp_wp_drive15 USING btree (rid);


--
-- Name: pp_wp_walk10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pp_wp_walk10_rid_idx ON public.pp_wp_walk10 USING btree (rid);


--
-- Name: pp_wp_walk15_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pp_wp_walk15_rid_idx ON public.pp_wp_walk15 USING btree (rid);


--
-- Name: pr_hit_dk_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pr_hit_dk_idx ON public.pr_hit USING btree (dk);


--
-- Name: pr_hit_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pr_hit_rid_idx ON public.pr_hit USING btree (rid);


--
-- Name: pr_props_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pr_props_geom_idx ON public.pr_props USING gist (geom);


--
-- Name: pr_props_state_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pr_props_state_idx ON public.pr_props USING btree (state);


--
-- Name: pr_snap_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX pr_snap_rid_idx ON public.pr_snap USING btree (rid);


--
-- Name: pr_walk_poly_g600_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pr_walk_poly_g600_idx ON public.pr_walk_poly USING gist (g600);


--
-- Name: pr_walk_poly_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pr_walk_poly_idx ON public.pr_walk_poly USING gist (g900);


--
-- Name: pr_wt_reach_vid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pr_wt_reach_vid_idx ON public.pr_wt_reach USING btree (vid);


--
-- Name: psense_assign_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX psense_assign_idx ON public.psense_assign USING btree (id);


--
-- Name: psense_comp_strong_node_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_comp_strong_node_idx ON public.psense_comp_strong USING btree (node);


--
-- Name: psense_comp_walk_node_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_comp_walk_node_idx ON public.psense_comp_walk USING btree (node);


--
-- Name: psense_edges_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_geom_idx ON public.psense_edges USING gist (geom);


--
-- Name: psense_edges_scomp_strong_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_scomp_strong_idx ON public.psense_edges USING btree (scomp_strong);


--
-- Name: psense_edges_scomp_walk_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_scomp_walk_idx ON public.psense_edges USING btree (scomp_walk);


--
-- Name: psense_edges_source_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_source_idx ON public.psense_edges USING btree (source);


--
-- Name: psense_edges_target_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_target_idx ON public.psense_edges USING btree (target);


--
-- Name: psense_edges_undir_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_undir_geom_idx ON public.psense_edges_undir USING gist (geom);


--
-- Name: psense_edges_undir_scomp_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_undir_scomp_idx ON public.psense_edges_undir USING btree (scomp_und);


--
-- Name: psense_edges_undir_source_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_undir_source_idx ON public.psense_edges_undir USING btree (source);


--
-- Name: psense_edges_undir_target_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_edges_undir_target_idx ON public.psense_edges_undir USING btree (target);


--
-- Name: psense_links_pair_subj_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_links_pair_subj_idx ON public.psense_links_pair USING btree (subject_id);


--
-- Name: psense_links_subj_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_links_subj_idx ON public.psense_links USING btree (subject_id);


--
-- Name: psense_oneway_rev_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX psense_oneway_rev_idx ON public.psense_oneway_rev USING btree (osm_id);


--
-- Name: psense_outlets_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_outlets_geom_idx ON public.psense_outlets USING gist (geom);


--
-- Name: psense_parking_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_parking_geom_idx ON public.psense_parking USING gist (geom);


--
-- Name: psense_stations_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_stations_geom_idx ON public.psense_stations USING gist (geom);


--
-- Name: psense_street_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_street_geom_idx ON public.psense_street_parking USING gist (geom);


--
-- Name: psense_verts_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_verts_geom_idx ON public.psense_verts USING gist (geom);


--
-- Name: psense_verts_match_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_verts_match_idx ON public.psense_verts USING btree (round((public.st_x(geom))::numeric, 7), round((public.st_y(geom))::numeric, 7));


--
-- Name: psense_vin_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_vin_geom_idx ON public.psense_vin USING gist (geom);


--
-- Name: psense_vkey_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_vkey_idx ON public.psense_vkey USING btree (x, y, vid);


--
-- Name: psense_vnet_car_dst_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_vnet_car_dst_geom_idx ON public.psense_vnet_car_dst USING gist (geom);


--
-- Name: psense_vnet_car_out_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_vnet_car_out_geom_idx ON public.psense_vnet_car_out USING gist (geom);


--
-- Name: psense_vnet_undir_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_vnet_undir_geom_idx ON public.psense_vnet_undir USING gist (geom);


--
-- Name: psense_vnet_walk_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_vnet_walk_geom_idx ON public.psense_vnet_walk USING gist (geom);


--
-- Name: psense_vout_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX psense_vout_geom_idx ON public.psense_vout USING gist (geom);


--
-- Name: pz_coords_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pz_coords_geom_idx ON public.pz_coords USING gist (geom);


--
-- Name: pz_props_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pz_props_geom_idx ON public.pz_props USING gist (geom);


--
-- Name: pzu_points_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pzu_points_geom_idx ON public.pzu_points USING gist (geom);


--
-- Name: uf_pop_driveg_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX uf_pop_driveg_idx ON public.uf_pop USING gist (drive_isochrone_10min_geom);


--
-- Name: uf_pop_walkg_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX uf_pop_walkg_idx ON public.uf_pop USING gist (walk_isochrone_10min_geom);


--
-- Name: ug_st_stop_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_st_stop_idx ON public.ug_stop_time USING btree (stop_uid);


--
-- Name: ug_st_trip_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_st_trip_idx ON public.ug_stop_time USING btree (feed, trip_id);


--
-- Name: ug_stop_feed_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_feed_idx ON public.ug_stop USING btree (feed);


--
-- Name: ug_stop_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_geom_idx ON public.ug_stop USING gist (geom);


--
-- Name: ug_stop_parent_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_parent_idx ON public.ug_stop USING btree (feed, parent_station);


--
-- Name: ug_stop_ref_canon_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_ref_canon_geom_idx ON public.ug_stop_ref USING gist (canon_geom);


--
-- Name: ug_stop_ref_canon_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_ref_canon_idx ON public.ug_stop_ref USING btree (canon_uid);


--
-- Name: ug_stop_ref_uid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_ref_uid_idx ON public.ug_stop_ref USING btree (stop_uid);


--
-- Name: ug_stop_snap_uid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_snap_uid_idx ON public.ug_stop_snap USING btree (canon_uid);


--
-- Name: ug_stop_snap_vid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_stop_snap_vid_idx ON public.ug_stop_snap USING btree (vid);


--
-- Name: ug_svc_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_svc_idx ON public.ug_service_date USING btree (feed, ymd, service_id);


--
-- Name: ug_trip_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_trip_id_idx ON public.ug_trip USING btree (feed, trip_id);


--
-- Name: ug_trip_svc_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ug_trip_svc_idx ON public.ug_trip USING btree (feed, service_id);


--
-- Name: up_ls_drive10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX up_ls_drive10_rid_idx ON public.up_ls_drive10 USING btree (rid);


--
-- Name: up_ls_walk10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX up_ls_walk10_rid_idx ON public.up_ls_walk10 USING btree (rid);


--
-- Name: up_wp_drive10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX up_wp_drive10_rid_idx ON public.up_wp_drive10 USING btree (rid);


--
-- Name: up_wp_drive15_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX up_wp_drive15_rid_idx ON public.up_wp_drive15 USING btree (rid);


--
-- Name: up_wp_walk10_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX up_wp_walk10_rid_idx ON public.up_wp_walk10 USING btree (rid);


--
-- Name: up_wp_walk15_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX up_wp_walk15_rid_idx ON public.up_wp_walk15 USING btree (rid);


--
-- Name: uq_m2_link_m2_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_m2_link_m2_active ON public.m2_assessment_links USING btree (m2_assessment_id) WHERE (revoked_at IS NULL);


--
-- Name: uq_m2_link_marketplace_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_m2_link_marketplace_active ON public.m2_assessment_links USING btree (marketplace_assessment_id) WHERE (revoked_at IS NULL);


--
-- Name: uq_qg_authorization_v7_consent; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_qg_authorization_v7_consent ON public.m2_qg_authorizations USING btree (v7_consent_id) WHERE (v7_consent_id IS NOT NULL);


--
-- Name: uq_qg_recovery_exception_active; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_qg_recovery_exception_active ON public.m2_qg_recovery_exceptions USING btree (prior_authorization_id) WHERE (revoked_at IS NULL);


--
-- Name: ur_carnode_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_carnode_geom_idx ON public.ur_carnode USING gist (geom);


--
-- Name: ur_comp_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_comp_idx ON public.ur_comp USING btree (grp, component, n);


--
-- Name: ur_fac_route_dk_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_fac_route_dk_idx ON public.ur_fac_route USING btree (dk, ymd);


--
-- Name: ur_fac_service_dk_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ur_fac_service_dk_idx ON public.ur_fac_service USING btree (dk);


--
-- Name: ur_facility_dk_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ur_facility_dk_idx ON public.ur_facility USING btree (dk);


--
-- Name: ur_facility_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_facility_geom_idx ON public.ur_facility USING gist (geom);


--
-- Name: ur_hit_dk_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_hit_dk_idx ON public.ur_hit USING btree (dk);


--
-- Name: ur_hit_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_hit_rid_idx ON public.ur_hit USING btree (rid);


--
-- Name: ur_road_cat_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_road_cat_idx ON public.ur_road USING btree (road_category);


--
-- Name: ur_road_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_road_geom_idx ON public.ur_road USING gist (geom);


--
-- Name: ur_road_major_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_road_major_geom_idx ON public.ur_road USING gist (geom) WHERE is_major;


--
-- Name: ur_road_major_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_road_major_idx ON public.ur_road USING btree (is_major);


--
-- Name: ur_snap_rid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ur_snap_rid_idx ON public.ur_snap USING btree (rid);


--
-- Name: ur_stop_dk_uid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_stop_dk_uid_idx ON public.ur_stop_dk USING btree (stop_uid);


--
-- Name: ur_vdeg_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_vdeg_geom_idx ON public.ur_vdeg USING gist (geom);


--
-- Name: ur_vdeg_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_vdeg_idx ON public.ur_vdeg USING btree (vid);


--
-- Name: ur_walk_poly_g600_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_walk_poly_g600_idx ON public.ur_walk_poly USING gist (g600);


--
-- Name: ur_walk_poly_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_walk_poly_idx ON public.ur_walk_poly USING gist (g900);


--
-- Name: ur_walknode_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_walknode_geom_idx ON public.ur_walknode USING gist (geom);


--
-- Name: ur_wt_reach_vid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ur_wt_reach_vid_idx ON public.ur_wt_reach USING btree (vid);


--
-- Name: usense_props_geom_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usense_props_geom_idx ON public.usense_props USING gist (geom);


--
-- Name: usense_props_state_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX usense_props_state_idx ON public.usense_props USING btree (state);


--
-- Name: worldpop_2025_constrained_st_convexhull_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX worldpop_2025_constrained_st_convexhull_idx ON public.worldpop_2025_constrained USING gist (public.st_convexhull(rast));


--
-- Name: rx_wt_reach_vid_idx; Type: INDEX; Schema: rcv_2026_11_09; Owner: -
--

CREATE INDEX rx_wt_reach_vid_idx ON rcv_2026_11_09.rx_wt_reach USING btree (track, vid);


--
-- Name: ix_sw_subject_features_competition; Type: INDEX; Schema: sitewise_analytics; Owner: -
--

CREATE INDEX ix_sw_subject_features_competition ON sitewise_analytics.subject_features USING btree (competitor_count_500m);


--
-- Name: ix_sw_subject_features_kind; Type: INDEX; Schema: sitewise_analytics; Owner: -
--

CREATE INDEX ix_sw_subject_features_kind ON sitewise_analytics.subject_features USING btree (sample_class, canonical_property_id);


--
-- Name: ix_sw_transit_stops_geom; Type: INDEX; Schema: sitewise_analytics; Owner: -
--

CREATE INDEX ix_sw_transit_stops_geom ON sitewise_analytics.transit_stop_reconciliation USING gist (geom);


--
-- Name: outlet_positive_label outlet_positive_label_outlet_fk; Type: FK CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_positive_label
    ADD CONSTRAINT outlet_positive_label_outlet_fk FOREIGN KEY (outlet_id) REFERENCES fnb_a.fnb_outlet(outlet_id) ON DELETE CASCADE;


--
-- Name: outlet_source_ids outlet_source_ids_outlet_id_fkey; Type: FK CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_source_ids
    ADD CONSTRAINT outlet_source_ids_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES fnb_a.fnb_outlet(outlet_id) ON DELETE CASCADE;


--
-- Name: outlet_verification outlet_verification_outlet_fk; Type: FK CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.outlet_verification
    ADD CONSTRAINT outlet_verification_outlet_fk FOREIGN KEY (outlet_id) REFERENCES fnb_a.fnb_outlet(outlet_id) ON DELETE CASCADE;


--
-- Name: property_geospatial_feature property_geospatial_feature_property_fk; Type: FK CONSTRAINT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.property_geospatial_feature
    ADD CONSTRAINT property_geospatial_feature_property_fk FOREIGN KEY (property_key) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: agent_listing_assignment agent_listing_assignment_listing_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.agent_listing_assignment
    ADD CONSTRAINT agent_listing_assignment_listing_id_fkey FOREIGN KEY (listing_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: ai_explanation ai_explanation_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.ai_explanation
    ADD CONSTRAINT ai_explanation_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: assessment assessment_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.assessment
    ADD CONSTRAINT assessment_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: capture_frame_matches capture_frame_matches_session_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_frame_matches
    ADD CONSTRAINT capture_frame_matches_session_id_fkey FOREIGN KEY (session_id) REFERENCES fyp.capture_sessions(id) ON DELETE CASCADE;


--
-- Name: capture_frames capture_frames_session_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_frames
    ADD CONSTRAINT capture_frames_session_id_fkey FOREIGN KEY (session_id) REFERENCES fyp.capture_sessions(id) ON DELETE CASCADE;


--
-- Name: entrepreneur_preferences entrepreneur_preferences_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.entrepreneur_preferences
    ADD CONSTRAINT entrepreneur_preferences_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: favorite_property favorite_property_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.favorite_property
    ADD CONSTRAINT favorite_property_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: capture_frame_images fk_capture_frame_images_frame; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.capture_frame_images
    ADD CONSTRAINT fk_capture_frame_images_frame FOREIGN KEY (frame_id) REFERENCES fyp.capture_frames(id) ON DELETE CASCADE;


--
-- Name: property_subject_links fyp_psl_catalogue_id_fk; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_subject_links
    ADD CONSTRAINT fyp_psl_catalogue_id_fk FOREIGN KEY (sitewise_property_id) REFERENCES fyp.rental_properties(catalogue_id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- Name: listing_change_audit listing_change_audit_actor_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_audit
    ADD CONSTRAINT listing_change_audit_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES public.users(user_id);


--
-- Name: listing_change_audit listing_change_audit_change_request_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_audit
    ADD CONSTRAINT listing_change_audit_change_request_id_fkey FOREIGN KEY (change_request_id) REFERENCES fyp.listing_change_request(change_request_id);


--
-- Name: listing_change_audit listing_change_audit_listing_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_audit
    ADD CONSTRAINT listing_change_audit_listing_id_fkey FOREIGN KEY (listing_id) REFERENCES fyp.rental_properties(id);


--
-- Name: listing_change_request listing_change_request_listing_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_request
    ADD CONSTRAINT listing_change_request_listing_id_fkey FOREIGN KEY (listing_id) REFERENCES fyp.rental_properties(id);


--
-- Name: listing_change_request listing_change_request_proposed_by_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_request
    ADD CONSTRAINT listing_change_request_proposed_by_fkey FOREIGN KEY (proposed_by) REFERENCES public.users(user_id);


--
-- Name: listing_change_request listing_change_request_reviewed_by_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.listing_change_request
    ADD CONSTRAINT listing_change_request_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES public.users(user_id);


--
-- Name: notifications notifications_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.notifications
    ADD CONSTRAINT notifications_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id);


--
-- Name: notifications notifications_recipient_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.notifications
    ADD CONSTRAINT notifications_recipient_user_id_fkey FOREIGN KEY (recipient_user_id) REFERENCES public.users(user_id);


--
-- Name: panorama_jobs panorama_jobs_session_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.panorama_jobs
    ADD CONSTRAINT panorama_jobs_session_id_fkey FOREIGN KEY (session_id) REFERENCES fyp.capture_sessions(id) ON DELETE CASCADE;


--
-- Name: panoramas panoramas_session_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.panoramas
    ADD CONSTRAINT panoramas_session_id_fkey FOREIGN KEY (session_id) REFERENCES fyp.capture_sessions(id) ON DELETE CASCADE;


--
-- Name: property_enquiry property_enquiry_enquirer_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_enquiry
    ADD CONSTRAINT property_enquiry_enquirer_user_id_fkey FOREIGN KEY (enquirer_user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: property_enquiry property_enquiry_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_enquiry
    ADD CONSTRAINT property_enquiry_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_enrichment_category property_enrichment_category_property_fk; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_enrichment_category
    ADD CONSTRAINT property_enrichment_category_property_fk FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_feature_freshness property_feature_freshness_property_fk; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_feature_freshness
    ADD CONSTRAINT property_feature_freshness_property_fk FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_features property_features_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_features
    ADD CONSTRAINT property_features_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_geospatial_features property_geospatial_features_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_geospatial_features
    ADD CONSTRAINT property_geospatial_features_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_listing_sources property_listing_sources_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_listing_sources
    ADD CONSTRAINT property_listing_sources_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_listing_verification property_listing_verification_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_listing_verification
    ADD CONSTRAINT property_listing_verification_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_listing_verification property_listing_verification_reviewer_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_listing_verification
    ADD CONSTRAINT property_listing_verification_reviewer_user_id_fkey FOREIGN KEY (reviewer_user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: property_photos property_photos_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_photos
    ADD CONSTRAINT property_photos_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_subject_links property_subject_links_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_subject_links
    ADD CONSTRAINT property_subject_links_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id) ON DELETE CASCADE;


--
-- Name: property_subject_links property_subject_links_subject_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_subject_links
    ADD CONSTRAINT property_subject_links_subject_id_fkey FOREIGN KEY (subject_id) REFERENCES demand_gen.subjects(subject_id) ON DELETE SET NULL;


--
-- Name: property_verification property_verification_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_verification
    ADD CONSTRAINT property_verification_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id);


--
-- Name: property_verification property_verification_reviewed_by_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_verification
    ADD CONSTRAINT property_verification_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES public.users(user_id);


--
-- Name: property_verification property_verification_submitted_by_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_verification
    ADD CONSTRAINT property_verification_submitted_by_fkey FOREIGN KEY (submitted_by) REFERENCES public.users(user_id);


--
-- Name: provider_verification provider_verification_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.provider_verification
    ADD CONSTRAINT provider_verification_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: recommendation_result recommendation_result_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.recommendation_result
    ADD CONSTRAINT recommendation_result_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: rental_properties rental_properties_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.rental_properties
    ADD CONSTRAINT rental_properties_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: verification_audit verification_audit_admin_user_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_audit
    ADD CONSTRAINT verification_audit_admin_user_id_fkey FOREIGN KEY (admin_user_id) REFERENCES public.users(user_id);


--
-- Name: verification_audit verification_audit_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_audit
    ADD CONSTRAINT verification_audit_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id);


--
-- Name: verification_audit verification_audit_verification_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_audit
    ADD CONSTRAINT verification_audit_verification_id_fkey FOREIGN KEY (verification_id) REFERENCES fyp.property_verification(verification_id);


--
-- Name: verification_document verification_document_property_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_document
    ADD CONSTRAINT verification_document_property_id_fkey FOREIGN KEY (property_id) REFERENCES fyp.rental_properties(id);


--
-- Name: verification_document verification_document_uploaded_by_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_document
    ADD CONSTRAINT verification_document_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES public.users(user_id);


--
-- Name: verification_document verification_document_verification_id_fkey; Type: FK CONSTRAINT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.verification_document
    ADD CONSTRAINT verification_document_verification_id_fkey FOREIGN KEY (verification_id) REFERENCES fyp.property_verification(verification_id);


--
-- Name: routing_design_events routing_design_events_candidate_id_fkey; Type: FK CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.routing_design_events
    ADD CONSTRAINT routing_design_events_candidate_id_fkey FOREIGN KEY (candidate_id) REFERENCES project1.routing_design_candidates(id);


--
-- Name: routing_design_rules routing_design_rules_candidate_id_fkey; Type: FK CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.routing_design_rules
    ADD CONSTRAINT routing_design_rules_candidate_id_fkey FOREIGN KEY (candidate_id) REFERENCES project1.routing_design_candidates(id);


--
-- Name: routing_design_rules routing_design_rules_superseded_by_fkey; Type: FK CONSTRAINT; Schema: project1; Owner: -
--

ALTER TABLE ONLY project1.routing_design_rules
    ADD CONSTRAINT routing_design_rules_superseded_by_fkey FOREIGN KEY (superseded_by) REFERENCES project1.routing_design_rules(id);


--
-- Name: attempt_receipts attempt_receipts_run_id_owner_user_id_attempt_no_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.attempt_receipts
    ADD CONSTRAINT attempt_receipts_run_id_owner_user_id_attempt_no_fkey FOREIGN KEY (run_id, owner_user_id, attempt_no) REFERENCES project1_ai.attempts(run_id, owner_user_id, attempt_no);


--
-- Name: attempts attempts_run_id_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.attempts
    ADD CONSTRAINT attempts_run_id_owner_user_id_fkey FOREIGN KEY (run_id, owner_user_id) REFERENCES project1_ai.runs(id, owner_user_id);


--
-- Name: bdj_authorization_consumptions bdj_authorization_consumptions_authorization_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_authorization_consumptions
    ADD CONSTRAINT bdj_authorization_consumptions_authorization_id_fkey FOREIGN KEY (authorization_id) REFERENCES project1_ai.bdj_real_data_authorizations(id);


--
-- Name: bdj_objective_dispositions bdj_objective_dispositions_attempt_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_objective_dispositions
    ADD CONSTRAINT bdj_objective_dispositions_attempt_fkey FOREIGN KEY (run_id, owner_user_id, attempt_no) REFERENCES project1_ai.attempts(run_id, owner_user_id, attempt_no);


--
-- Name: bdj_raw_responses bdj_raw_responses_result_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_raw_responses
    ADD CONSTRAINT bdj_raw_responses_result_id_fkey FOREIGN KEY (result_id) REFERENCES project1_ai.bdj_results(result_id) ON DELETE RESTRICT;


--
-- Name: bdj_result_findings bdj_result_findings_finding_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_result_findings
    ADD CONSTRAINT bdj_result_findings_finding_id_fkey FOREIGN KEY (finding_id) REFERENCES public.m2_bdj_findings(id);


--
-- Name: bdj_result_findings bdj_result_findings_result_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_result_findings
    ADD CONSTRAINT bdj_result_findings_result_id_fkey FOREIGN KEY (result_id) REFERENCES project1_ai.bdj_results(result_id) ON DELETE RESTRICT;


--
-- Name: bdj_result_sources bdj_result_sources_result_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_result_sources
    ADD CONSTRAINT bdj_result_sources_result_id_fkey FOREIGN KEY (result_id) REFERENCES project1_ai.bdj_results(result_id) ON DELETE RESTRICT;


--
-- Name: bdj_result_validations bdj_result_validations_result_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_result_validations
    ADD CONSTRAINT bdj_result_validations_result_id_fkey FOREIGN KEY (result_id) REFERENCES project1_ai.bdj_results(result_id) ON DELETE RESTRICT;


--
-- Name: bdj_results bdj_results_assessment_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_results
    ADD CONSTRAINT bdj_results_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: bdj_results bdj_results_attempt_fk; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_results
    ADD CONSTRAINT bdj_results_attempt_fk FOREIGN KEY (run_id, owner_user_id, attempt_no) REFERENCES project1_ai.attempts(run_id, owner_user_id, attempt_no);


--
-- Name: bdj_validation_diagnostics bdj_validation_diagnostics_result_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.bdj_validation_diagnostics
    ADD CONSTRAINT bdj_validation_diagnostics_result_id_fkey FOREIGN KEY (result_id) REFERENCES project1_ai.bdj_results(result_id);


--
-- Name: explanation_result_validations explanation_result_validations_result_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.explanation_result_validations
    ADD CONSTRAINT explanation_result_validations_result_id_fkey FOREIGN KEY (result_id) REFERENCES project1_ai.explanation_results(result_id) ON DELETE RESTRICT;


--
-- Name: explanation_results explanation_results_attempt_fk; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.explanation_results
    ADD CONSTRAINT explanation_results_attempt_fk FOREIGN KEY (run_id, owner_user_id, attempt_no) REFERENCES project1_ai.attempts(run_id, owner_user_id, attempt_no);


--
-- Name: finding_provenance finding_provenance_assessment_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.finding_provenance
    ADD CONSTRAINT finding_provenance_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: finding_provenance finding_provenance_finding_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.finding_provenance
    ADD CONSTRAINT finding_provenance_finding_id_fkey FOREIGN KEY (finding_id) REFERENCES public.m2_bdj_findings(id);


--
-- Name: finding_provenance finding_provenance_run_id_owner_user_id_attempt_no_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.finding_provenance
    ADD CONSTRAINT finding_provenance_run_id_owner_user_id_attempt_no_fkey FOREIGN KEY (run_id, owner_user_id, attempt_no) REFERENCES project1_ai.attempts(run_id, owner_user_id, attempt_no);


--
-- Name: qg_dispatch_outcomes qg_dispatch_outcomes_run_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_dispatch_outcomes
    ADD CONSTRAINT qg_dispatch_outcomes_run_id_fkey FOREIGN KEY (run_id) REFERENCES project1_ai.runs(id);


--
-- Name: qg_explanation_audit_events qg_explanation_audit_events_audit_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_explanation_audit_events
    ADD CONSTRAINT qg_explanation_audit_events_audit_id_fkey FOREIGN KEY (audit_id) REFERENCES project1_ai.qg_explanation_audit(audit_id);


--
-- Name: qg_explanation_audit_events qg_explanation_event_parent; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.qg_explanation_audit_events
    ADD CONSTRAINT qg_explanation_event_parent FOREIGN KEY (audit_id, owner_user_id) REFERENCES project1_ai.qg_explanation_audit(audit_id, owner_user_id);


--
-- Name: runs runs_assessment_id_fkey; Type: FK CONSTRAINT; Schema: project1_ai; Owner: -
--

ALTER TABLE ONLY project1_ai.runs
    ADD CONSTRAINT runs_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: assessment assessment_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment
    ADD CONSTRAINT assessment_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: assessment_workflow_projection assessment_workflow_projection_assessment_id_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment_workflow_projection
    ADD CONSTRAINT assessment_workflow_projection_assessment_id_owner_user_id_fkey FOREIGN KEY (assessment_id, owner_user_id) REFERENCES public.m2_assessments(id, owner_user_id);


--
-- Name: cq_answer_revisions cq_answer_revisions_display_id_session_id_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_answer_revisions
    ADD CONSTRAINT cq_answer_revisions_display_id_session_id_slot_id_fkey FOREIGN KEY (display_id, session_id, slot_id) REFERENCES public.cq_presentations(id, session_id, slot_id);


--
-- Name: cq_answer_revisions cq_answer_revisions_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_answer_revisions
    ADD CONSTRAINT cq_answer_revisions_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_campaigns cq_campaigns_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_campaigns
    ADD CONSTRAINT cq_campaigns_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: cq_campaigns cq_campaigns_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_campaigns
    ADD CONSTRAINT cq_campaigns_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES public.users(user_id);


--
-- Name: cq_campaigns cq_campaigns_release_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_campaigns
    ADD CONSTRAINT cq_campaigns_release_id_fkey FOREIGN KEY (release_id) REFERENCES public.cq_manifest_releases(id);


--
-- Name: cq_collection_state cq_collection_state_campaign_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_collection_state
    ADD CONSTRAINT cq_collection_state_campaign_id_fkey FOREIGN KEY (campaign_id) REFERENCES public.cq_campaigns(id) ON DELETE RESTRICT;


--
-- Name: cq_consent_events cq_consent_events_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_consent_events
    ADD CONSTRAINT cq_consent_events_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_effective_answers cq_effective_answers_answer_event_id_session_id_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_effective_answers
    ADD CONSTRAINT cq_effective_answers_answer_event_id_session_id_slot_id_fkey FOREIGN KEY (answer_event_id, session_id, slot_id) REFERENCES public.cq_answer_revisions(id, session_id, slot_id);


--
-- Name: cq_effective_answers cq_effective_answers_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_effective_answers
    ADD CONSTRAINT cq_effective_answers_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_lifecycle_events cq_lifecycle_events_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_lifecycle_events
    ADD CONSTRAINT cq_lifecycle_events_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_participants cq_participants_campaign_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_participants
    ADD CONSTRAINT cq_participants_campaign_id_fkey FOREIGN KEY (campaign_id) REFERENCES public.cq_campaigns(id);


--
-- Name: cq_participants cq_participants_respondent_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_participants
    ADD CONSTRAINT cq_participants_respondent_user_id_fkey FOREIGN KEY (respondent_user_id) REFERENCES public.users(user_id);


--
-- Name: cq_presentations cq_presentations_decision_id_session_id_revision_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_presentations
    ADD CONSTRAINT cq_presentations_decision_id_session_id_revision_fkey FOREIGN KEY (decision_id, session_id, revision) REFERENCES public.cq_routing_decisions(id, session_id, revision);


--
-- Name: cq_presentations cq_presentations_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_presentations
    ADD CONSTRAINT cq_presentations_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_question_assignments cq_question_assignments_bank_version_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_question_assignments
    ADD CONSTRAINT cq_question_assignments_bank_version_fkey FOREIGN KEY (bank_version) REFERENCES public.cq_bank_versions(version);


--
-- Name: cq_question_assignments cq_question_assignments_release_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_question_assignments
    ADD CONSTRAINT cq_question_assignments_release_id_fkey FOREIGN KEY (release_id) REFERENCES public.cq_manifest_releases(id);


--
-- Name: cq_rejected_answer_events cq_rejected_answer_events_display_id_session_id_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_rejected_answer_events
    ADD CONSTRAINT cq_rejected_answer_events_display_id_session_id_slot_id_fkey FOREIGN KEY (display_id, session_id, slot_id) REFERENCES public.cq_presentations(id, session_id, slot_id);


--
-- Name: cq_rejected_answer_events cq_rejected_answer_events_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_rejected_answer_events
    ADD CONSTRAINT cq_rejected_answer_events_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_release_authority_events cq_release_authority_events_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_release_authority_events
    ADD CONSTRAINT cq_release_authority_events_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: cq_release_authority_events cq_release_authority_events_campaign_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_release_authority_events
    ADD CONSTRAINT cq_release_authority_events_campaign_id_fkey FOREIGN KEY (campaign_id) REFERENCES public.cq_campaigns(id);


--
-- Name: cq_release_authority_events cq_release_authority_events_release_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_release_authority_events
    ADD CONSTRAINT cq_release_authority_events_release_id_fkey FOREIGN KEY (release_id) REFERENCES public.cq_manifest_releases(id);


--
-- Name: cq_render_events cq_render_events_display_id_session_id_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_render_events
    ADD CONSTRAINT cq_render_events_display_id_session_id_slot_id_fkey FOREIGN KEY (display_id, session_id, slot_id) REFERENCES public.cq_presentations(id, session_id, slot_id);


--
-- Name: cq_render_events cq_render_events_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_render_events
    ADD CONSTRAINT cq_render_events_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_routing_decisions cq_routing_decisions_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_routing_decisions
    ADD CONSTRAINT cq_routing_decisions_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_session_controls cq_session_controls_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_session_controls
    ADD CONSTRAINT cq_session_controls_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_sessions cq_sessions_campaign_id_release_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_sessions
    ADD CONSTRAINT cq_sessions_campaign_id_release_id_fkey FOREIGN KEY (campaign_id, release_id) REFERENCES public.cq_campaigns(id, release_id);


--
-- Name: cq_sessions cq_sessions_campaign_id_respondent_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_sessions
    ADD CONSTRAINT cq_sessions_campaign_id_respondent_user_id_fkey FOREIGN KEY (campaign_id, respondent_user_id) REFERENCES public.cq_participants(campaign_id, respondent_user_id);


--
-- Name: cq_stimulus_deliveries cq_stimulus_deliveries_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_stimulus_deliveries
    ADD CONSTRAINT cq_stimulus_deliveries_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_submission_receipts cq_submission_receipts_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_submission_receipts
    ADD CONSTRAINT cq_submission_receipts_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_synthetic_cases cq_synthetic_cases_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_cases
    ADD CONSTRAINT cq_synthetic_cases_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.cq_synthetic_import_runs(run_id);


--
-- Name: cq_synthetic_cases cq_synthetic_cases_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_cases
    ADD CONSTRAINT cq_synthetic_cases_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: cq_synthetic_execution_events cq_synthetic_execution_events_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_execution_events
    ADD CONSTRAINT cq_synthetic_execution_events_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.cq_synthetic_import_runs(run_id);


--
-- Name: cq_synthetic_execution_events cq_synthetic_execution_events_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_execution_events
    ADD CONSTRAINT cq_synthetic_execution_events_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_synthetic_cases(session_id);


--
-- Name: cq_synthetic_execution_grants cq_synthetic_execution_grants_run_id_developer_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_execution_grants
    ADD CONSTRAINT cq_synthetic_execution_grants_run_id_developer_user_id_fkey FOREIGN KEY (run_id, developer_user_id) REFERENCES public.cq_synthetic_preview_grants(run_id, developer_user_id);


--
-- Name: cq_synthetic_import_records cq_synthetic_import_records_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_import_records
    ADD CONSTRAINT cq_synthetic_import_records_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.cq_synthetic_import_runs(run_id);


--
-- Name: cq_synthetic_import_retirements cq_synthetic_import_retirements_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_import_retirements
    ADD CONSTRAINT cq_synthetic_import_retirements_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.cq_synthetic_import_runs(run_id);


--
-- Name: cq_synthetic_import_runs cq_synthetic_import_runs_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_import_runs
    ADD CONSTRAINT cq_synthetic_import_runs_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES public.users(user_id);


--
-- Name: cq_synthetic_preview_grants cq_synthetic_preview_grants_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cq_synthetic_preview_grants
    ADD CONSTRAINT cq_synthetic_preview_grants_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.cq_synthetic_import_runs(run_id);


--
-- Name: ee01_category_cells ee01_category_cells_snapshot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_category_cells
    ADD CONSTRAINT ee01_category_cells_snapshot_id_fkey FOREIGN KEY (snapshot_id) REFERENCES public.ee01_measurement_snapshots(id);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_campaign_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_campaign_id_fkey FOREIGN KEY (campaign_id) REFERENCES public.cq_campaigns(id);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES public.users(user_id);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_release_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_release_id_fkey FOREIGN KEY (release_id) REFERENCES public.cq_manifest_releases(id);


--
-- Name: ee01_measurement_snapshots ee01_measurement_snapshots_release_id_slot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_measurement_snapshots
    ADD CONSTRAINT ee01_measurement_snapshots_release_id_slot_id_fkey FOREIGN KEY (release_id, slot_id) REFERENCES public.cq_question_assignments(release_id, slot_id);


--
-- Name: ee01_report_readbacks ee01_report_readbacks_snapshot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_report_readbacks
    ADD CONSTRAINT ee01_report_readbacks_snapshot_id_fkey FOREIGN KEY (snapshot_id) REFERENCES public.ee01_measurement_snapshots(id);


--
-- Name: ee01_source_units ee01_source_units_answer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_source_units
    ADD CONSTRAINT ee01_source_units_answer_id_fkey FOREIGN KEY (answer_id) REFERENCES public.cq_answer_revisions(id);


--
-- Name: ee01_source_units ee01_source_units_rejected_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_source_units
    ADD CONSTRAINT ee01_source_units_rejected_id_fkey FOREIGN KEY (rejected_id) REFERENCES public.cq_rejected_answer_events(id);


--
-- Name: ee01_source_units ee01_source_units_render_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_source_units
    ADD CONSTRAINT ee01_source_units_render_id_fkey FOREIGN KEY (render_id) REFERENCES public.cq_render_events(id);


--
-- Name: ee01_source_units ee01_source_units_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_source_units
    ADD CONSTRAINT ee01_source_units_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.cq_sessions(id);


--
-- Name: ee01_source_units ee01_source_units_snapshot_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ee01_source_units
    ADD CONSTRAINT ee01_source_units_snapshot_id_fkey FOREIGN KEY (snapshot_id) REFERENCES public.ee01_measurement_snapshots(id);


--
-- Name: m2_bdj_objective_admissions fk_admission_proposal_identity; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_admissions
    ADD CONSTRAINT fk_admission_proposal_identity FOREIGN KEY (proposal_id, assessment_id, confirmation_id, source_fingerprint) REFERENCES public.m2_bdj_objective_proposals(proposal_id, assessment_id, confirmation_id, source_fingerprint);


--
-- Name: m2_business_contexts fk_bcb_confirmation_source; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_contexts
    ADD CONSTRAINT fk_bcb_confirmation_source FOREIGN KEY (confirmation_id, assessment_id, assessment_revision, owner_user_id) REFERENCES public.m2_confirmation_snapshots(id, assessment_id, assessment_revision, actor_user_id);


--
-- Name: m2_confirmation_snapshots fk_m2_confirmation_actor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmation_snapshots
    ADD CONSTRAINT fk_m2_confirmation_actor FOREIGN KEY (actor_user_id) REFERENCES public.users(user_id) ON DELETE RESTRICT;


--
-- Name: m2_confirmation_snapshots fk_m2_confirmation_owner; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmation_snapshots
    ADD CONSTRAINT fk_m2_confirmation_owner FOREIGN KEY (assessment_id, actor_user_id) REFERENCES public.m2_assessments(id, owner_user_id);


--
-- Name: m2_assessment_links fk_m2_link_assessment_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessment_links
    ADD CONSTRAINT fk_m2_link_assessment_user FOREIGN KEY (m2_assessment_id, user_id) REFERENCES public.m2_assessments(id, owner_user_id) ON DELETE RESTRICT;


--
-- Name: m2_assessment_links fk_m2_link_created_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessment_links
    ADD CONSTRAINT fk_m2_link_created_by FOREIGN KEY (created_by) REFERENCES public.users(user_id) ON DELETE RESTRICT;


--
-- Name: m2_assessment_links fk_m2_link_revoked_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessment_links
    ADD CONSTRAINT fk_m2_link_revoked_by FOREIGN KEY (revoked_by) REFERENCES public.users(user_id) ON DELETE RESTRICT;


--
-- Name: m2_assessment_links fk_m2_link_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessment_links
    ADD CONSTRAINT fk_m2_link_user FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE RESTRICT;


--
-- Name: m2_assessments fk_m2_owner_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessments
    ADD CONSTRAINT fk_m2_owner_user FOREIGN KEY (owner_user_id) REFERENCES public.users(user_id) ON DELETE RESTRICT;


--
-- Name: m2_review_events fk_m2_review_actor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_events
    ADD CONSTRAINT fk_m2_review_actor FOREIGN KEY (actor_user_id) REFERENCES public.users(user_id) ON DELETE RESTRICT;


--
-- Name: m2_review_events fk_m2_review_owner; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_events
    ADD CONSTRAINT fk_m2_review_owner FOREIGN KEY (assessment_id, actor_user_id) REFERENCES public.m2_assessments(id, owner_user_id);


--
-- Name: m2_confirmed_uncertainties fk_m2_uncertainty_actor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmed_uncertainties
    ADD CONSTRAINT fk_m2_uncertainty_actor FOREIGN KEY (actor_user_id) REFERENCES public.users(user_id) ON DELETE RESTRICT;


--
-- Name: m2_measurement_decisions fk_measurement_decision_spec; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_measurement_decisions
    ADD CONSTRAINT fk_measurement_decision_spec FOREIGN KEY (measurement_id, measurement_version) REFERENCES public.m2_measurement_specs(measurement_id, measurement_version);


--
-- Name: m2_answer_revisions m2_answer_revisions_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_answer_revisions
    ADD CONSTRAINT m2_answer_revisions_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_answer_revisions m2_answer_revisions_item_version_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_answer_revisions
    ADD CONSTRAINT m2_answer_revisions_item_version_id_fkey FOREIGN KEY (item_version_id) REFERENCES public.m2_item_versions(id);


--
-- Name: m2_assessments m2_assessments_instrument_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_assessments
    ADD CONSTRAINT m2_assessments_instrument_id_fkey FOREIGN KEY (instrument_id) REFERENCES public.m2_instrument_versions(id);


--
-- Name: m2_bdj_evaluations m2_bdj_evaluations_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_evaluations
    ADD CONSTRAINT m2_bdj_evaluations_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_bdj_findings m2_bdj_findings_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_findings
    ADD CONSTRAINT m2_bdj_findings_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_bdj_objective_decisions m2_bdj_objective_decisions_proposal_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_decisions
    ADD CONSTRAINT m2_bdj_objective_decisions_proposal_id_fkey FOREIGN KEY (proposal_id) REFERENCES public.m2_bdj_objective_proposals(proposal_id);


--
-- Name: m2_bdj_objective_proposals m2_bdj_objective_proposals_assessment_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_proposals
    ADD CONSTRAINT m2_bdj_objective_proposals_assessment_fkey FOREIGN KEY (run_id, assessment_id) REFERENCES project1_ai.runs(id, assessment_id) ON DELETE RESTRICT;


--
-- Name: m2_bdj_objective_proposals m2_bdj_objective_proposals_attempt_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_proposals
    ADD CONSTRAINT m2_bdj_objective_proposals_attempt_fkey FOREIGN KEY (run_id, attempt_no, attempt_stage) REFERENCES project1_ai.attempts(run_id, attempt_no, stage) ON DELETE RESTRICT;


--
-- Name: m2_bdj_objective_proposals m2_bdj_objective_proposals_owner_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_proposals
    ADD CONSTRAINT m2_bdj_objective_proposals_owner_fkey FOREIGN KEY (run_id, owner_user_id) REFERENCES project1_ai.runs(id, owner_user_id) ON DELETE RESTRICT;


--
-- Name: m2_bdj_objective_proposals m2_bdj_objective_proposals_revision_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_bdj_objective_proposals
    ADD CONSTRAINT m2_bdj_objective_proposals_revision_fkey FOREIGN KEY (run_id, confirmation_revision) REFERENCES project1_ai.runs(id, assessment_revision) ON DELETE RESTRICT;


--
-- Name: m2_business_context_builds m2_business_context_builds_confirmation_id_assessment_id_a_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_context_builds
    ADD CONSTRAINT m2_business_context_builds_confirmation_id_assessment_id_a_fkey FOREIGN KEY (confirmation_id, assessment_id, assessment_revision, owner_user_id) REFERENCES public.m2_confirmation_snapshots(id, assessment_id, assessment_revision, actor_user_id);


--
-- Name: m2_business_context_builds m2_business_context_builds_context_id_confirmation_id_asse_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_context_builds
    ADD CONSTRAINT m2_business_context_builds_context_id_confirmation_id_asse_fkey FOREIGN KEY (context_id, confirmation_id, assessment_id, assessment_revision, owner_user_id) REFERENCES public.m2_business_contexts(context_id, confirmation_id, assessment_id, assessment_revision, owner_user_id);


--
-- Name: m2_business_context_builds m2_business_context_builds_context_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_business_context_builds
    ADD CONSTRAINT m2_business_context_builds_context_id_fkey FOREIGN KEY (context_id) REFERENCES public.m2_business_contexts(context_id);


--
-- Name: m2_candidate_owner_reviews m2_candidate_owner_reviews_candidate_id_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_candidate_owner_reviews
    ADD CONSTRAINT m2_candidate_owner_reviews_candidate_id_reviewer_id_fkey FOREIGN KEY (candidate_id, reviewer_id) REFERENCES public.m2_candidate_review_assignments(candidate_id, reviewer_id);


--
-- Name: m2_candidate_review_assignments m2_candidate_review_assignments_candidate_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_candidate_review_assignments
    ADD CONSTRAINT m2_candidate_review_assignments_candidate_id_fkey FOREIGN KEY (candidate_id) REFERENCES public.m2_review_question_versions(id);


--
-- Name: m2_clarification_events m2_clarification_events_assessment_id_actor_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_clarification_events
    ADD CONSTRAINT m2_clarification_events_assessment_id_actor_user_id_fkey FOREIGN KEY (assessment_id, actor_user_id) REFERENCES public.m2_assessments(id, owner_user_id);


--
-- Name: m2_clarification_events m2_clarification_events_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_clarification_events
    ADD CONSTRAINT m2_clarification_events_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_clarification_events m2_clarification_events_finding_id_assessment_id_assessmen_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_clarification_events
    ADD CONSTRAINT m2_clarification_events_finding_id_assessment_id_assessmen_fkey FOREIGN KEY (finding_id, assessment_id, assessment_revision) REFERENCES public.m2_bdj_findings(id, assessment_id, assessment_revision);


--
-- Name: m2_confirmation_snapshots m2_confirmation_snapshots_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmation_snapshots
    ADD CONSTRAINT m2_confirmation_snapshots_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_confirmed_uncertainties m2_confirmed_uncertainties_confirmation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_confirmed_uncertainties
    ADD CONSTRAINT m2_confirmed_uncertainties_confirmation_id_fkey FOREIGN KEY (confirmation_id) REFERENCES public.m2_confirmation_snapshots(id);


--
-- Name: m2_desired_options m2_desired_options_question_version_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_desired_options
    ADD CONSTRAINT m2_desired_options_question_version_fkey FOREIGN KEY (question_version) REFERENCES public.m2_review_question_versions(id);


--
-- Name: m2_item_versions m2_item_versions_instrument_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_item_versions
    ADD CONSTRAINT m2_item_versions_instrument_id_fkey FOREIGN KEY (instrument_id) REFERENCES public.m2_instrument_versions(id);


--
-- Name: m2_qg_active_question m2_qg_active_question_candidate_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_active_question
    ADD CONSTRAINT m2_qg_active_question_candidate_id_fkey FOREIGN KEY (candidate_id) REFERENCES public.m2_qg_candidates(candidate_id) ON DELETE RESTRICT;


--
-- Name: m2_qg_active_question m2_qg_active_question_supersedes_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_active_question
    ADD CONSTRAINT m2_qg_active_question_supersedes_fkey FOREIGN KEY (supersedes) REFERENCES public.m2_qg_active_question(selection_id) ON DELETE RESTRICT;


--
-- Name: m2_qg_authorizations m2_qg_authorizations_objective_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_authorizations
    ADD CONSTRAINT m2_qg_authorizations_objective_admission_id_fkey FOREIGN KEY (objective_admission_id) REFERENCES public.m2_bdj_objective_admissions(admission_id);


--
-- Name: m2_qg_authorizations m2_qg_authorizations_objective_decision_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_authorizations
    ADD CONSTRAINT m2_qg_authorizations_objective_decision_fkey FOREIGN KEY (objective_decision_id, confirmation_id) REFERENCES public.m2_bdj_objective_decisions(decision_id, confirmation_id);


--
-- Name: m2_qg_authorizations m2_qg_authorizations_restored_decision_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_authorizations
    ADD CONSTRAINT m2_qg_authorizations_restored_decision_id_fkey FOREIGN KEY (restored_decision_id) REFERENCES public.m2_restored_v3_justification_decisions(decision_id);


--
-- Name: m2_qg_authorizations m2_qg_authorizations_v7_consent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_authorizations
    ADD CONSTRAINT m2_qg_authorizations_v7_consent_id_fkey FOREIGN KEY (v7_consent_id) REFERENCES public.m2_qg_v7_execution_consents(consent_id);


--
-- Name: m2_qg_candidate_reviews m2_qg_candidate_reviews_candidate_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_candidate_reviews
    ADD CONSTRAINT m2_qg_candidate_reviews_candidate_id_fkey FOREIGN KEY (candidate_id) REFERENCES public.m2_qg_candidates(candidate_id) ON DELETE RESTRICT;


--
-- Name: m2_qg_candidates m2_qg_candidates_objective_admission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_candidates
    ADD CONSTRAINT m2_qg_candidates_objective_admission_id_fkey FOREIGN KEY (objective_admission_id) REFERENCES public.m2_bdj_objective_admissions(admission_id);


--
-- Name: m2_qg_candidates m2_qg_candidates_objective_decision_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_candidates
    ADD CONSTRAINT m2_qg_candidates_objective_decision_fkey FOREIGN KEY (objective_decision_id, confirmation_id) REFERENCES public.m2_bdj_objective_decisions(decision_id, confirmation_id);


--
-- Name: m2_qg_candidates m2_qg_candidates_qg_authorization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_candidates
    ADD CONSTRAINT m2_qg_candidates_qg_authorization_id_fkey FOREIGN KEY (qg_authorization_id) REFERENCES public.m2_qg_authorizations(authorization_id);


--
-- Name: m2_qg_consent_consumptions m2_qg_consent_consumptions_authorization_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_consumptions
    ADD CONSTRAINT m2_qg_consent_consumptions_authorization_fkey FOREIGN KEY (authorization_id) REFERENCES public.m2_qg_authorizations(authorization_id) ON DELETE RESTRICT;


--
-- Name: m2_qg_consent_consumptions m2_qg_consent_consumptions_grant_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_consumptions
    ADD CONSTRAINT m2_qg_consent_consumptions_grant_fkey FOREIGN KEY (consent_id, owner_user_id) REFERENCES public.m2_qg_consent_grants(consent_id, owner_user_id) ON DELETE RESTRICT;


--
-- Name: m2_qg_consent_grants m2_qg_consent_grants_assessment_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_grants
    ADD CONSTRAINT m2_qg_consent_grants_assessment_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id) ON DELETE RESTRICT;


--
-- Name: m2_qg_consent_grants m2_qg_consent_grants_confirmation_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_grants
    ADD CONSTRAINT m2_qg_consent_grants_confirmation_fkey FOREIGN KEY (confirmation_id) REFERENCES public.m2_confirmation_snapshots(id) ON DELETE RESTRICT;


--
-- Name: m2_qg_consent_grants m2_qg_consent_grants_decision_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_consent_grants
    ADD CONSTRAINT m2_qg_consent_grants_decision_fkey FOREIGN KEY (objective_decision_id, confirmation_id) REFERENCES public.m2_bdj_objective_decisions(decision_id, confirmation_id) ON DELETE RESTRICT;


--
-- Name: m2_qg_live_question_revisions m2_qg_live_question_revisions_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_live_question_revisions
    ADD CONSTRAINT m2_qg_live_question_revisions_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_qg_live_question_revisions m2_qg_live_question_revisions_child_question_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_live_question_revisions
    ADD CONSTRAINT m2_qg_live_question_revisions_child_question_id_fkey FOREIGN KEY (child_question_id) REFERENCES public.m2_qg_v7_questions(question_row_id);


--
-- Name: m2_qg_live_question_revisions m2_qg_live_question_revisions_parent_question_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_live_question_revisions
    ADD CONSTRAINT m2_qg_live_question_revisions_parent_question_id_fkey FOREIGN KEY (parent_question_id) REFERENCES public.m2_qg_v7_questions(question_row_id);


--
-- Name: m2_qg_recovery_exceptions m2_qg_recovery_exceptions_prior_authorization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_recovery_exceptions
    ADD CONSTRAINT m2_qg_recovery_exceptions_prior_authorization_id_fkey FOREIGN KEY (prior_authorization_id) REFERENCES public.m2_qg_authorizations(authorization_id);


--
-- Name: m2_qg_v7_execution_consents m2_qg_v7_execution_consents_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_execution_consents
    ADD CONSTRAINT m2_qg_v7_execution_consents_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_qg_v7_execution_consents m2_qg_v7_execution_consents_confirmation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_execution_consents
    ADD CONSTRAINT m2_qg_v7_execution_consents_confirmation_id_fkey FOREIGN KEY (confirmation_id) REFERENCES public.m2_confirmation_snapshots(id);


--
-- Name: m2_qg_v7_execution_consents m2_qg_v7_execution_consents_context_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_execution_consents
    ADD CONSTRAINT m2_qg_v7_execution_consents_context_id_fkey FOREIGN KEY (context_id) REFERENCES public.m2_business_contexts(context_id);


--
-- Name: m2_qg_v7_execution_consents m2_qg_v7_execution_consents_restored_decision_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_execution_consents
    ADD CONSTRAINT m2_qg_v7_execution_consents_restored_decision_id_fkey FOREIGN KEY (restored_decision_id) REFERENCES public.m2_restored_v3_justification_decisions(decision_id);


--
-- Name: m2_qg_v7_pool_decisions m2_qg_v7_pool_decisions_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_pool_decisions
    ADD CONSTRAINT m2_qg_v7_pool_decisions_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_qg_v7_pool_decisions m2_qg_v7_pool_decisions_confirmation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_pool_decisions
    ADD CONSTRAINT m2_qg_v7_pool_decisions_confirmation_id_fkey FOREIGN KEY (confirmation_id) REFERENCES public.m2_confirmation_snapshots(id);


--
-- Name: m2_qg_v7_pool_decisions m2_qg_v7_pool_decisions_question_row_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_pool_decisions
    ADD CONSTRAINT m2_qg_v7_pool_decisions_question_row_id_fkey FOREIGN KEY (question_row_id) REFERENCES public.m2_qg_v7_questions(question_row_id);


--
-- Name: m2_qg_v7_questions m2_qg_v7_questions_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_questions
    ADD CONSTRAINT m2_qg_v7_questions_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_qg_v7_questions m2_qg_v7_questions_confirmation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_questions
    ADD CONSTRAINT m2_qg_v7_questions_confirmation_id_fkey FOREIGN KEY (confirmation_id) REFERENCES public.m2_confirmation_snapshots(id);


--
-- Name: m2_qg_v7_questions m2_qg_v7_questions_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_questions
    ADD CONSTRAINT m2_qg_v7_questions_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.m2_qg_v7_runs(run_id);


--
-- Name: m2_qg_v7_runs m2_qg_v7_runs_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_runs
    ADD CONSTRAINT m2_qg_v7_runs_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_qg_v7_runs m2_qg_v7_runs_confirmation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_runs
    ADD CONSTRAINT m2_qg_v7_runs_confirmation_id_fkey FOREIGN KEY (confirmation_id) REFERENCES public.m2_confirmation_snapshots(id);


--
-- Name: m2_qg_v7_runs m2_qg_v7_runs_instrument_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_runs
    ADD CONSTRAINT m2_qg_v7_runs_instrument_id_fkey FOREIGN KEY (instrument_id) REFERENCES public.m2_instrument_versions(id);


--
-- Name: m2_qg_v7_runs m2_qg_v7_runs_qg_authorization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_qg_v7_runs
    ADD CONSTRAINT m2_qg_v7_runs_qg_authorization_id_fkey FOREIGN KEY (qg_authorization_id) REFERENCES public.m2_qg_authorizations(authorization_id);


--
-- Name: m2_research_clarifications m2_research_clarifications_objective_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_clarifications
    ADD CONSTRAINT m2_research_clarifications_objective_id_fkey FOREIGN KEY (objective_id) REFERENCES public.m2_research_objective_sources(objective_id);


--
-- Name: m2_research_objective_sources m2_research_objective_sources_objective_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_objective_sources
    ADD CONSTRAINT m2_research_objective_sources_objective_id_fkey FOREIGN KEY (objective_id) REFERENCES public.m2_confirmed_uncertainties(id);


--
-- Name: m2_research_revisions m2_research_revisions_child_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_revisions
    ADD CONSTRAINT m2_research_revisions_child_id_fkey FOREIGN KEY (child_id) REFERENCES public.m2_research_objective_sources(objective_id);


--
-- Name: m2_research_revisions m2_research_revisions_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_research_revisions
    ADD CONSTRAINT m2_research_revisions_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.m2_research_clarifications(objective_id);


--
-- Name: m2_restored_v3_justification_decisions m2_restored_v3_justification__confirmation_id_assessment_i_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_restored_v3_justification_decisions
    ADD CONSTRAINT m2_restored_v3_justification__confirmation_id_assessment_i_fkey FOREIGN KEY (confirmation_id, assessment_id, assessment_revision, decided_by) REFERENCES public.m2_confirmation_snapshots(id, assessment_id, assessment_revision, actor_user_id);


--
-- Name: m2_restored_v3_justification_decisions m2_restored_v3_justification__context_id_confirmation_id_a_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_restored_v3_justification_decisions
    ADD CONSTRAINT m2_restored_v3_justification__context_id_confirmation_id_a_fkey FOREIGN KEY (context_id, confirmation_id, assessment_id, assessment_revision, decided_by) REFERENCES public.m2_business_contexts(context_id, confirmation_id, assessment_id, assessment_revision, owner_user_id);


--
-- Name: m2_restored_v3_justification_decisions m2_restored_v3_justification_decisions_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_restored_v3_justification_decisions
    ADD CONSTRAINT m2_restored_v3_justification_decisions_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_restored_v3_justification_decisions m2_restored_v3_justification_decisions_confirmation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_restored_v3_justification_decisions
    ADD CONSTRAINT m2_restored_v3_justification_decisions_confirmation_id_fkey FOREIGN KEY (confirmation_id) REFERENCES public.m2_confirmation_snapshots(id);


--
-- Name: m2_review_events m2_review_events_assessment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_events
    ADD CONSTRAINT m2_review_events_assessment_id_fkey FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id);


--
-- Name: m2_review_question_versions m2_review_question_versions_objective_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_question_versions
    ADD CONSTRAINT m2_review_question_versions_objective_id_fkey FOREIGN KEY (objective_id) REFERENCES public.m2_research_objective_sources(objective_id);


--
-- Name: m2_review_question_versions m2_review_question_versions_supersedes_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.m2_review_question_versions
    ADD CONSTRAINT m2_review_question_versions_supersedes_fkey FOREIGN KEY (supersedes) REFERENCES public.m2_review_question_versions(id);


--
-- Name: user_tokens user_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_tokens
    ADD CONSTRAINT user_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: subject_features subject_features_subject_id_fkey; Type: FK CONSTRAINT; Schema: sitewise_analytics; Owner: -
--

ALTER TABLE ONLY sitewise_analytics.subject_features
    ADD CONSTRAINT subject_features_subject_id_fkey FOREIGN KEY (subject_id) REFERENCES demand_gen.subjects(subject_id) ON DELETE CASCADE;


--
