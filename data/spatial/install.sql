-- SiteWise FYP database installation script
\set ON_ERROR_STOP on

-- PACKAGE STATUS: DEMO (self-contained)
-- Admin Location Intelligence analysis records are intentionally deferred.
-- Use install_full.sql with the separately acquired extended package for the complete database.

-- Fresh-installation guard
DO $$ BEGIN IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname='fyp') THEN
  RAISE EXCEPTION 'Destination is not empty: schema fyp exists. Use a fresh database.';
END IF; END $$;

-- Application roles (no passwords embedded)
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_cq_publisher') THEN CREATE ROLE p1_cq_publisher LOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_ee01_runtime') THEN CREATE ROLE p1_ee01_runtime NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_m2_runtime') THEN CREATE ROLE p1_m2_runtime NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_audit') THEN CREATE ROLE p1ai_audit NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_engine') THEN CREATE ROLE p1ai_engine NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_owner') THEN CREATE ROLE p1ai_owner NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_e2e') THEN CREATE ROLE sitewise_e2e NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='anon') THEN CREATE ROLE anon NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='authenticated') THEN CREATE ROLE authenticated NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='service_role') THEN CREATE ROLE service_role NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_schema_reader') THEN CREATE ROLE p1_schema_reader NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_runtime') THEN CREATE ROLE p1ai_runtime NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_ee01_reader') THEN CREATE ROLE sitewise_ee01_reader LOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_explanation_reader') THEN CREATE ROLE sitewise_explanation_reader LOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_routing_connector') THEN CREATE ROLE sitewise_routing_connector LOGIN; END IF; END $$;

-- 1-3. PRE-DATA schema
\set sitewise_pre on
\set sitewise_post off
\ir schema.sql

-- 4. Self-contained demonstration records
\ir demo.sql

-- 5. Sequence state restoration (source snapshot values for extracted tables)
SELECT pg_catalog.setval('fnb_a.candidates_candidate_id_seq', 19538, true);
SELECT pg_catalog.setval('fnb_a.duplicate_review_review_id_seq', 1, false);
SELECT pg_catalog.setval('fnb_a.evidence_evidence_id_seq', 65870, true);
SELECT pg_catalog.setval('fnb_a.extraction_batches_batch_id_seq', 1, false);
SELECT pg_catalog.setval('fnb_a.label_decision_log_log_id_seq', 19419, true);
SELECT pg_catalog.setval('fnb_a.prohibited_source_quarantine_quarantine_id_seq', 1, true);
SELECT pg_catalog.setval('fnb_a.source_snapshot_snapshot_id_seq', 85, true);
SELECT pg_catalog.setval('fyp.property_enquiry_enquiry_id_seq', 459, true);
SELECT pg_catalog.setval('fyp.property_features_id_seq', 1, true);
SELECT pg_catalog.setval('fyp.property_geospatial_features_id_seq', 17491, true);
SELECT pg_catalog.setval('fyp.property_photos_id_seq', 6163, true);
SELECT pg_catalog.setval('fyp.rental_properties_id_seq', 12224, true);
SELECT pg_catalog.setval('fyp_features.walk_edges_id_seq', 1147624, true);
SELECT pg_catalog.setval('fyp_features.we_edges_id_seq', 880106, true);
SELECT pg_catalog.setval('public.diva_roads_gid_seq', 1300, true);
SELECT pg_catalog.setval('public.gadm_country_gid_seq', 1, true);
SELECT pg_catalog.setval('public.gadm_districts_gid_seq', 144, true);
SELECT pg_catalog.setval('public.gadm_states_gid_seq', 16, true);
SELECT pg_catalog.setval('public.landscan_2024_rid_seq', 6539, true);
SELECT pg_catalog.setval('public.pr_props_rid_seq', 894, true);
SELECT pg_catalog.setval('public.usense_props_rid_seq', 955, true);
SELECT pg_catalog.setval('public.worldpop_2025_constrained_rid_seq', 2677, true);

-- 6. POST-DATA schema: constraints, indexes, triggers, RLS
\set sitewise_pre off
\set sitewise_post on
\ir schema.sql

-- 7. Application permissions
GRANT USAGE ON SCHEMA cp12, demand_gen, fnb_a, fyp, fyp_features, mrf_2026_11_06,
  popfeat, project1, project1_ai, rcv_2026_11_09, sitewise_analytics, topology
  TO p1_cq_publisher, p1_ee01_runtime, p1_m2_runtime, p1ai_audit, p1ai_engine,
  p1ai_owner, sitewise_e2e, p1_schema_reader, p1ai_runtime, sitewise_ee01_reader,
  sitewise_explanation_reader, sitewise_routing_connector;

-- 8. Verification
\ir verify_demo_installation.sql
