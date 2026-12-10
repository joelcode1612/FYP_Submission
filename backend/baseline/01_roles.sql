-- Application roles for a fresh SiteWise installation.
-- No passwords are included; configure authentication after install.
-- Idempotent: safe to re-run.
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='anon') THEN CREATE ROLE anon NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='authenticated') THEN CREATE ROLE authenticated NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='service_role') THEN CREATE ROLE service_role NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_schema_reader') THEN CREATE ROLE p1_schema_reader NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_m2_runtime') THEN CREATE ROLE p1_m2_runtime NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_ee01_runtime') THEN CREATE ROLE p1_ee01_runtime NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_owner') THEN CREATE ROLE p1ai_owner NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_engine') THEN CREATE ROLE p1ai_engine NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_runtime') THEN CREATE ROLE p1ai_runtime NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1ai_audit') THEN CREATE ROLE p1ai_audit NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_e2e') THEN CREATE ROLE sitewise_e2e NOLOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='p1_cq_publisher') THEN CREATE ROLE p1_cq_publisher LOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_ee01_reader') THEN CREATE ROLE sitewise_ee01_reader LOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_explanation_reader') THEN CREATE ROLE sitewise_explanation_reader LOGIN; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='sitewise_routing_connector') THEN CREATE ROLE sitewise_routing_connector LOGIN; END IF; END $$;

-- Verified role memberships from the authoritative development schema.
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_auth_members m JOIN pg_roles u ON u.oid=m.member JOIN pg_roles g ON g.oid=m.roleid WHERE u.rolname='sitewise_ee01_reader' AND g.rolname='p1_ee01_runtime') THEN GRANT p1_ee01_runtime TO sitewise_ee01_reader; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_auth_members m JOIN pg_roles u ON u.oid=m.member JOIN pg_roles g ON g.oid=m.roleid WHERE u.rolname='sitewise_explanation_reader' AND g.rolname='p1ai_runtime') THEN GRANT p1ai_runtime TO sitewise_explanation_reader; END IF; END $$;
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_auth_members m JOIN pg_roles u ON u.oid=m.member JOIN pg_roles g ON g.oid=m.roleid WHERE u.rolname='sitewise_routing_connector' AND g.rolname='sitewise_e2e') THEN GRANT sitewise_e2e TO sitewise_routing_connector; END IF; END $$;
