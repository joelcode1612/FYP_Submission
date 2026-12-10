# SiteWise fresh-install database baseline

This directory is the single authoritative database initialization path for a
fresh installation. It was generated from a read-only schema dump of the
verified PostgreSQL 18.4 development database and contains no passwords,
owners or private connection details.

## Apply in order to an EMPTY database

```sh
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/00_extensions.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/01_roles.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/02_schemas_types.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/02b_functions.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/03_tables_core.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/04_tables_spatial.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/05_constraints_indexes.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/06_functions.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/07_views_triggers.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/08_rls_grants.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/09_seed_reference.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/10_tracking_heads.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f backend/baseline/11_verification.sql
```

Dependency order: extensions and schemas first, then functions (needed by table
CHECK constraints), then tables, constraints/indexes, triggers, policies and
grants. `06_functions.sql` verifies the function set installed by `02b_functions.sql`.

## Migration tracking

The baseline creates the schema directly. Tracking tables are intentionally
left empty. No historical revision is marked applied because its SQL was not
executed. Existing-development-database upgrades are outside this package and
remain in the original FYP repository.

## Separate identity database

`supabase` authentication is an external service. The application requires
`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`,
`SUPABASE_JWKS_URL` and `SUPABASE_JWT_AUDIENCES`. Initializing this PostgreSQL
database alone does not make authentication functional. See
`docs/DATABASE_SETUP.md`.

## Reduced geographical data

The spatial tables created here are empty. The reduced, dependency-complete
geographical dataset is installed separately from `data/spatial/`.
