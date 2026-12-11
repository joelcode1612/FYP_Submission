-- SiteWise FYP database installation script
\set ON_ERROR_STOP on

-- PACKAGE STATUS: INCOMPLETE
DO $$
BEGIN
  RAISE EXCEPTION 'SiteWise complete SQL package is BLOCKED: 7 authorized-withheld SQL parts (001, 002, 107, 108, 176, 183, 209) are not remotely published. All 473 extraction units are extracted and 775 SQL parts are verified remotely, but exact original replication is not available until those parts are authorized.';
END $$;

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

-- 4. DATA files in order
\ir data/data_part_001.sql
\ir data/data_part_002.sql
\ir data/data_part_003.sql
\ir data/data_part_004.sql
\ir data/data_part_005.sql
\ir data/data_part_006.sql
\ir data/data_part_007.sql
\ir data/data_part_008.sql
\ir data/data_part_009.sql
\ir data/data_part_010.sql
\ir data/data_part_011.sql
\ir data/data_part_012.sql
\ir data/data_part_013.sql
\ir data/data_part_014.sql
\ir data/data_part_015.sql
\ir data/data_part_016.sql
\ir data/data_part_017.sql
\ir data/data_part_018.sql
\ir data/data_part_019.sql
\ir data/data_part_020.sql
\ir data/data_part_021.sql
\ir data/data_part_022.sql
\ir data/data_part_023.sql
\ir data/data_part_024.sql
\ir data/data_part_025.sql
\ir data/data_part_026.sql
\ir data/data_part_027.sql
\ir data/data_part_028.sql
\ir data/data_part_029.sql
\ir data/data_part_030.sql
\ir data/data_part_031.sql
\ir data/data_part_032.sql
\ir data/data_part_033.sql
\ir data/data_part_034.sql
\ir data/data_part_035.sql
\ir data/data_part_036.sql
\ir data/data_part_037.sql
\ir data/data_part_038.sql
\ir data/data_part_039.sql
\ir data/data_part_040.sql
\ir data/data_part_041.sql
\ir data/data_part_042.sql
\ir data/data_part_043.sql
\ir data/data_part_044.sql
\ir data/data_part_045.sql
\ir data/data_part_046.sql
\ir data/data_part_047.sql
\ir data/data_part_048.sql
\ir data/data_part_049.sql
\ir data/data_part_050.sql
\ir data/data_part_051.sql
\ir data/data_part_052.sql
\ir data/data_part_053.sql
\ir data/data_part_054.sql
\ir data/data_part_055.sql
\ir data/data_part_056.sql
\ir data/data_part_057.sql
\ir data/data_part_058.sql
\ir data/data_part_059.sql
\ir data/data_part_060.sql
\ir data/data_part_061.sql
\ir data/data_part_062.sql
\ir data/data_part_063.sql
\ir data/data_part_064.sql
\ir data/data_part_065.sql
\ir data/data_part_066.sql
\ir data/data_part_067.sql
\ir data/data_part_068.sql
\ir data/data_part_069.sql
\ir data/data_part_070.sql
\ir data/data_part_071.sql
\ir data/data_part_072.sql
\ir data/data_part_073.sql
\ir data/data_part_074.sql
\ir data/data_part_075.sql
\ir data/data_part_076.sql
\ir data/data_part_077.sql
\ir data/data_part_078.sql
\ir data/data_part_079.sql
\ir data/data_part_080.sql
\ir data/data_part_081.sql
\ir data/data_part_082.sql
\ir data/data_part_083.sql
\ir data/data_part_084.sql
\ir data/data_part_085.sql
\ir data/data_part_086.sql
\ir data/data_part_087.sql
\ir data/data_part_088.sql
\ir data/data_part_089.sql
\ir data/data_part_090.sql
\ir data/data_part_091.sql
\ir data/data_part_092.sql
\ir data/data_part_093.sql
\ir data/data_part_094.sql
\ir data/data_part_095.sql
\ir data/data_part_096.sql
\ir data/data_part_097.sql
\ir data/data_part_098.sql
\ir data/data_part_099.sql
\ir data/data_part_100.sql
\ir data/data_part_101.sql
\ir data/data_part_102.sql
\ir data/data_part_103.sql
\ir data/data_part_104.sql
\ir data/data_part_105.sql
\ir data/data_part_106.sql
\ir data/data_part_107.sql
\ir data/data_part_108.sql
\ir data/data_part_109.sql
\ir data/data_part_110.sql
\ir data/data_part_111.sql
\ir data/data_part_112.sql
\ir data/data_part_113.sql
\ir data/data_part_114.sql
\ir data/data_part_115.sql
\ir data/data_part_116.sql
\ir data/data_part_117.sql
\ir data/data_part_118.sql
\ir data/data_part_119.sql
\ir data/data_part_120.sql
\ir data/data_part_121.sql
\ir data/data_part_122.sql
\ir data/data_part_123.sql
\ir data/data_part_124.sql
\ir data/data_part_125.sql
\ir data/data_part_126.sql
\ir data/data_part_127.sql
\ir data/data_part_128.sql
\ir data/data_part_129.sql
\ir data/data_part_130.sql
\ir data/data_part_131.sql
\ir data/data_part_132.sql
\ir data/data_part_133.sql
\ir data/data_part_134.sql
\ir data/data_part_135.sql
\ir data/data_part_136.sql
\ir data/data_part_137.sql
\ir data/data_part_138.sql
\ir data/data_part_139.sql
\ir data/data_part_140.sql
\ir data/data_part_141.sql
\ir data/data_part_142.sql
\ir data/data_part_143.sql
\ir data/data_part_144.sql
\ir data/data_part_145.sql
\ir data/data_part_146.sql
\ir data/data_part_147.sql
\ir data/data_part_148.sql
\ir data/data_part_149.sql
\ir data/data_part_150.sql
\ir data/data_part_151.sql
\ir data/data_part_152.sql
\ir data/data_part_153.sql
\ir data/data_part_154.sql
\ir data/data_part_155.sql
\ir data/data_part_156.sql
\ir data/data_part_157.sql
\ir data/data_part_158.sql
\ir data/data_part_159.sql
\ir data/data_part_160.sql
\ir data/data_part_161.sql
\ir data/data_part_162.sql
\ir data/data_part_163.sql
\ir data/data_part_164.sql
\ir data/data_part_165.sql
\ir data/data_part_166.sql
\ir data/data_part_167.sql
\ir data/data_part_168.sql
\ir data/data_part_169.sql
\ir data/data_part_170.sql
\ir data/data_part_171.sql
\ir data/data_part_172.sql
\ir data/data_part_173.sql
\ir data/data_part_174.sql
\ir data/data_part_175.sql
\ir data/data_part_176.sql
\ir data/data_part_177.sql
\ir data/data_part_178.sql
\ir data/data_part_179.sql
\ir data/data_part_180.sql
\ir data/data_part_181.sql
\ir data/data_part_182.sql
\ir data/data_part_183.sql
\ir data/data_part_184.sql
\ir data/data_part_185.sql
\ir data/data_part_186.sql
\ir data/data_part_187.sql
\ir data/data_part_188.sql
\ir data/data_part_189.sql
\ir data/data_part_190.sql
\ir data/data_part_191.sql
\ir data/data_part_192.sql
\ir data/data_part_193.sql
\ir data/data_part_194.sql
\ir data/data_part_195.sql
\ir data/data_part_196.sql
\ir data/data_part_197.sql
\ir data/data_part_198.sql
\ir data/data_part_199.sql
\ir data/data_part_200.sql
\ir data/data_part_201.sql
\ir data/data_part_202.sql
\ir data/data_part_203.sql
\ir data/data_part_204.sql
\ir data/data_part_205.sql
\ir data/data_part_206.sql
\ir data/data_part_207.sql
\ir data/data_part_208.sql
\ir data/data_part_209.sql
\ir data/data_part_210.sql
\ir data/data_part_211.sql
\ir data/data_part_212.sql
\ir data/data_part_213.sql
\ir data/data_part_214.sql
\ir data/data_part_215.sql
\ir data/data_part_216.sql
\ir data/data_part_217.sql
\ir data/data_part_218.sql
\ir data/data_part_219.sql
\ir data/data_part_220.sql
\ir data/data_part_221.sql
\ir data/data_part_222.sql
\ir data/data_part_223.sql
\ir data/data_part_224.sql
\ir data/data_part_225.sql
\ir data/data_part_226.sql
\ir data/data_part_227.sql
\ir data/data_part_228.sql
\ir data/data_part_229.sql
\ir data/data_part_230.sql
\ir data/data_part_231.sql
\ir data/data_part_232.sql
\ir data/data_part_233.sql
\ir data/data_part_234.sql
\ir data/data_part_235.sql
\ir data/data_part_236.sql
\ir data/data_part_237.sql
\ir data/data_part_238.sql
\ir data/data_part_239.sql
\ir data/data_part_240.sql
\ir data/data_part_241.sql
\ir data/data_part_242.sql
\ir data/data_part_243.sql
\ir data/data_part_244.sql
\ir data/data_part_245.sql
\ir data/data_part_246.sql
\ir data/data_part_247.sql
\ir data/data_part_248.sql
\ir data/data_part_249.sql
\ir data/data_part_250.sql
\ir data/data_part_251.sql
\ir data/data_part_252.sql
\ir data/data_part_253.sql
\ir data/data_part_254.sql
\ir data/data_part_255.sql
\ir data/data_part_256.sql
\ir data/data_part_257.sql
\ir data/data_part_258.sql
\ir data/data_part_259.sql
\ir data/data_part_260.sql
\ir data/data_part_261.sql
\ir data/data_part_262.sql
\ir data/data_part_263.sql
\ir data/data_part_264.sql
\ir data/data_part_265.sql
\ir data/data_part_266.sql
\ir data/data_part_267.sql
\ir data/data_part_268.sql
\ir data/data_part_269.sql
\ir data/data_part_270.sql
\ir data/data_part_271.sql
\ir data/data_part_272.sql
\ir data/data_part_273.sql
\ir data/data_part_274.sql
\ir data/data_part_275.sql
\ir data/data_part_276.sql
\ir data/data_part_277.sql
\ir data/data_part_278.sql
\ir data/data_part_279.sql
\ir data/data_part_280.sql
\ir data/data_part_281.sql
\ir data/data_part_282.sql
\ir data/data_part_283.sql
\ir data/data_part_284.sql
\ir data/data_part_285.sql
\ir data/data_part_286.sql
\ir data/data_part_287.sql
\ir data/data_part_288.sql
\ir data/data_part_289.sql
\ir data/data_part_290.sql
\ir data/data_part_291.sql
\ir data/data_part_292.sql
\ir data/data_part_293.sql
\ir data/data_part_294.sql
\ir data/data_part_295.sql
\ir data/data_part_296.sql
\ir data/data_part_297.sql
\ir data/data_part_298.sql
\ir data/data_part_299.sql
\ir data/data_part_300.sql
\ir data/data_part_301.sql
\ir data/data_part_302.sql
\ir data/data_part_303.sql
\ir data/data_part_304.sql
\ir data/data_part_305.sql
\ir data/data_part_306.sql
\ir data/data_part_307.sql
\ir data/data_part_308.sql
\ir data/data_part_309.sql
\ir data/data_part_310.sql
\ir data/data_part_311.sql
\ir data/data_part_312.sql
\ir data/data_part_313.sql
\ir data/data_part_314.sql
\ir data/data_part_315.sql
\ir data/data_part_316.sql
\ir data/data_part_317.sql
\ir data/data_part_318.sql
\ir data/data_part_319.sql
\ir data/data_part_320.sql
\ir data/data_part_321.sql
\ir data/data_part_322.sql
\ir data/data_part_323.sql
\ir data/data_part_324.sql
\ir data/data_part_325.sql
\ir data/data_part_326.sql
\ir data/data_part_327.sql
\ir data/data_part_328.sql
\ir data/data_part_329.sql
\ir data/data_part_330.sql
\ir data/data_part_331.sql
\ir data/data_part_332.sql
\ir data/data_part_333.sql
\ir data/data_part_334.sql
\ir data/data_part_335.sql
\ir data/data_part_336.sql
\ir data/data_part_337.sql
\ir data/data_part_338.sql
\ir data/data_part_339.sql
\ir data/data_part_340.sql
\ir data/data_part_341.sql
\ir data/data_part_342.sql
\ir data/data_part_343.sql
\ir data/data_part_344.sql
\ir data/data_part_345.sql
\ir data/data_part_346.sql
\ir data/data_part_347.sql
\ir data/data_part_348.sql
\ir data/data_part_349.sql
\ir data/data_part_350.sql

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
\ir verify_installation.sql
