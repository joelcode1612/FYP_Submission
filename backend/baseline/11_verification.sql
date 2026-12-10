-- Post-install verification. Run after 00..10 with ON_ERROR_STOP=1.
-- Fails if critical extensions, schemas, tables, functions, policies or roles are absent.

DO $$
DECLARE
  n int;
BEGIN
  SELECT count(*) INTO n FROM pg_extension WHERE extname IN ('postgis','postgis_raster','postgis_topology','pgrouting','pgcrypto','hstore','fuzzystrmatch');
  IF n < 7 THEN RAISE EXCEPTION 'required extensions missing: found %', n; END IF;

  SELECT count(*) INTO n FROM pg_namespace WHERE nspname IN ('fyp','fyp_features','project1','project1_ai','cp12','sitewise_analytics');
  IF n < 6 THEN RAISE EXCEPTION 'required application schemas missing: found %', n; END IF;

  SELECT count(*) INTO n FROM information_schema.tables WHERE table_schema IN ('fyp','project1','project1_ai','cp12','public');
  IF n < 250 THEN RAISE EXCEPTION 'expected application tables missing: found %', n; END IF;

  SELECT count(*) INTO n FROM pg_proc p JOIN pg_namespace ns ON ns.oid=p.pronamespace
   WHERE ns.nspname='public' AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid='pg_proc'::regclass AND d.objid=p.oid AND d.deptype='e');
  IF n < 50 THEN RAISE EXCEPTION 'application functions missing: found %', n; END IF;

  SELECT count(*) INTO n FROM pg_policy;
  IF n < 100 THEN RAISE EXCEPTION 'RLS policies missing: found %', n; END IF;

  SELECT count(*) INTO n FROM pg_trigger WHERE NOT tgisinternal;
  IF n < 100 THEN RAISE EXCEPTION 'application triggers missing: found %', n; END IF;

  SELECT count(*) INTO n FROM pg_roles WHERE rolname IN ('p1_cq_publisher','sitewise_ee01_reader','sitewise_explanation_reader','sitewise_routing_connector');
  IF n < 4 THEN RAISE EXCEPTION 'application roles missing: found %', n; END IF;

  SELECT count(*) INTO n FROM public.district_population;
  IF n < 100 THEN RAISE EXCEPTION 'reference seed data missing: found %', n; END IF;

  RAISE NOTICE 'BASELINE_VERIFICATION_PASS tables=% functions=% policies=% triggers=%',
    (SELECT count(*) FROM information_schema.tables WHERE table_schema NOT LIKE 'pg_%' AND table_schema<>'information_schema'),
    (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid=p.pronamespace WHERE ns.nspname='public' AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid='pg_proc'::regclass AND d.objid=p.oid AND d.deptype='e')),
    (SELECT count(*) FROM pg_policy), (SELECT count(*) FROM pg_trigger WHERE NOT tgisinternal);
END $$;
