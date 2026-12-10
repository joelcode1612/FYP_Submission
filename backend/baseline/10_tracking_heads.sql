-- Migration tracking structures for future upgrades.
--
-- The fresh-install baseline is the ONLY supported initialization path.
-- Tracking tables are created by 03_tables_core.sql and are intentionally LEFT EMPTY:
-- no historical migration is marked applied because this baseline creates the
-- corresponding schema directly and that state is verified by 11_verification.sql.
-- Do not stamp alembic_version or rd_schema_migrations here. Upgrade procedures
-- for existing development databases remain in the original FYP repository.

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='public' AND table_name='alembic_version') THEN
    RAISE EXCEPTION 'alembic_version tracking table is missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema='project1' AND table_name='rd_schema_migrations') THEN
    RAISE EXCEPTION 'rd_schema_migrations tracking table is missing';
  END IF;
END $$;
