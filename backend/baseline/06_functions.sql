-- Application functions are installed in 02b_functions.sql because several
-- table CHECK constraints call them during table creation. This file verifies
-- that the expected application function set is present.

DO $$
DECLARE n int;
BEGIN
  SELECT count(*) INTO n FROM pg_proc p JOIN pg_namespace ns ON ns.oid=p.pronamespace
   WHERE ns.nspname='public' AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid='pg_proc'::regclass AND d.objid=p.oid AND d.deptype='e');
  IF n < 50 THEN RAISE EXCEPTION 'application functions missing: found %', n; END IF;
  RAISE NOTICE 'FUNCTIONS_VERIFY_PASS count=%', n;
END $$;
