-- Strict post-install checks for the specific reduced FYP submission dataset.
-- Not a verifier for the incomplete full spatial package or a populated live DB.
\set ON_ERROR_STOP on
BEGIN READ ONLY;
DO $verify$
DECLARE
    instrument_id_value constant uuid := '0ec2dd5f-384c-5aae-a3ee-d83bbc885358';
    n bigint;
BEGIN
    IF current_database() <> 'Final_Location_Analysis' THEN
        RAISE EXCEPTION 'Wrong database: %', current_database();
    END IF;
    IF current_setting('server_encoding') <> 'UTF8' THEN
        RAISE EXCEPTION 'Expected UTF8 database encoding';
    END IF;
    IF current_setting('server_version_num')::integer / 10000 <> 18 THEN
        RAISE EXCEPTION 'Expected PostgreSQL 18';
    END IF;
    SELECT count(*) INTO n FROM pg_extension WHERE extname IN
      ('postgis','postgis_raster','postgis_topology','pgrouting','pgcrypto','hstore','fuzzystrmatch');
    IF n <> 7 THEN RAISE EXCEPTION 'Expected seven required extensions, found %', n; END IF;
    IF NOT EXISTS (SELECT 1 FROM public.m2_instrument_versions
       WHERE id = instrument_id_value AND code = 'M2V3_RESTORED'
         AND version_tag = 'M2V3-RESTORED-06c074e10dc6' AND approval_state = 'AUTHORIZED'
         AND schema_digest = '2fc19f3af04c454286b31b36c9b7fae7c86aa2c08ec1b8698e5840030d218c30') THEN
        RAISE EXCEPTION 'Authorized M2V3 instrument absent or inconsistent';
    END IF;
    SELECT count(*) INTO n FROM public.m2_instrument_versions
     WHERE code = 'M2V3_RESTORED' AND version_tag = 'M2V3-RESTORED-06c074e10dc6' AND approval_state = 'AUTHORIZED';
    IF n <> 1 THEN RAISE EXCEPTION 'Expected one authorized M2V3 version, found %', n; END IF;
    SELECT count(*) INTO n FROM public.m2_item_versions WHERE instrument_id = instrument_id_value;
    IF n <> 14 THEN RAISE EXCEPTION 'Expected 14 M2V3 items, found %', n; END IF;
    SELECT count(*) INTO n FROM information_schema.columns
     WHERE table_schema = 'public' AND column_name = 'prompt_version' AND data_type = 'text'
       AND table_name IN ('m2_qg_authorizations','m2_qg_candidates','m2_qg_consent_grants',
                          'm2_qg_v7_execution_consents','m2_qg_v7_runs');
    IF n <> 5 THEN RAISE EXCEPTION 'Expected five QG prompt_version text columns, found %', n; END IF;
    IF to_regclass('public.m2_qg_recovery_acknowledgements') IS NULL THEN
        RAISE EXCEPTION 'Recovery acknowledgement migration missing';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE oid = 'public.m2_qg_recovery_acknowledgements'::regclass AND relrowsecurity) THEN
        RAISE EXCEPTION 'Recovery acknowledgement RLS is not enabled';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_m2_runtime' AND NOT rolsuper AND NOT rolbypassrls) THEN
        RAISE EXCEPTION 'Restricted p1_m2_runtime role unavailable or overprivileged';
    END IF;
    IF NOT has_table_privilege('p1_m2_runtime','public.m2_qg_recovery_acknowledgements','SELECT')
       OR NOT has_table_privilege('p1_m2_runtime','public.m2_qg_recovery_acknowledgements','INSERT')
       OR has_table_privilege('p1_m2_runtime','public.m2_qg_recovery_acknowledgements','UPDATE')
       OR has_table_privilege('p1_m2_runtime','public.m2_qg_recovery_acknowledgements','DELETE')
       OR has_table_privilege('p1_m2_runtime','public.m2_qg_recovery_acknowledgements','TRUNCATE') THEN
        RAISE EXCEPTION 'Recovery acknowledgement runtime grants differ from expected append-only contract';
    END IF;
    IF NOT has_table_privilege('p1_m2_runtime','public.m2_instrument_versions','SELECT')
       OR NOT has_table_privilege('p1_m2_runtime','public.m2_item_versions','SELECT') THEN
        RAISE EXCEPTION 'M2 runtime cannot read instrument definitions';
    END IF;
    SELECT count(*) INTO n FROM fyp.rental_properties;
    IF n <> 824 THEN RAISE EXCEPTION 'Expected 824 reduced rental properties, found %', n; END IF;
    SELECT count(*) INTO n FROM fyp.addresses;
    IF n <> 813 THEN RAISE EXCEPTION 'Expected 813 reduced addresses, found %', n; END IF;
    SELECT count(*) INTO n FROM fyp.property_photos;
    IF n <> 5058 THEN RAISE EXCEPTION 'Expected 5058 reduced property photos, found %', n; END IF;
END;
$verify$;
-- Verifies role assumption by the installation login, not arbitrary app logins.
SET LOCAL ROLE p1_m2_runtime;
SELECT current_user AS effective_runtime_role;
RESET ROLE;
SELECT current_database() AS database_name, current_setting('server_encoding') AS encoding;
SELECT extname, extversion FROM pg_extension WHERE extname IN ('postgis','pgrouting') ORDER BY extname;
SELECT 'REDUCED_DATABASE_VERIFICATION_PASS' AS result;
COMMIT;
