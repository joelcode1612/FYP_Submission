# Database setup

## Fresh installation

The future authoritative full installation entry point is `data/spatial/install.sql`. The large full database package is not published to GitHub; obtain it through an owner-approved separate distribution channel before using it. It is currently blocked because the full extraction is incomplete. Do not treat it as installable until `install.sql` reports the package complete. The legacy `backend/baseline/` path remains available for the temporary reduced demonstration procedure only. It was generated from a read-only schema dump of the verified PostgreSQL 18.4 development database and contains no passwords or owner information.

Apply in order with `ON_ERROR_STOP=1`:

```
00_extensions.sql      01_roles.sql            02_schemas_types.sql
02b_functions.sql      03_tables_core.sql      04_tables_spatial.sql
05_constraints_indexes.sql  06_functions.sql   07_views_triggers.sql
08_rls_grants.sql      09_seed_reference.sql   10_tracking_heads.sql
11_verification.sql
```

Functions are installed before tables because table CHECK constraints call them. `06_functions.sql` verifies the installed function set. `11_verification.sql` raises an exception if critical objects are missing.

## Migration tracking

Tracking tables are created EMPTY. No historical revision is stamped: the baseline creates the schema directly, and its state is verified by `11_verification.sql`. Existing-development-database upgrade migrations remain in the original development repository and are deliberately not part of this submission. Do not use them to initialize a fresh database.

## Reduced geographical data

`data/spatial/install_reduced_spatial.sql` is temporarily retained for the legacy reduced demonstration path. It installs a dependency-complete subset covering the eight Kota Damansara demonstration properties and a ~0.02 degree spatial envelope after `backend/baseline/*.sql`. It contains 120,149 rows (~79 MB), sets `owner_user_id` to NULL for bundled properties, and omits respondent answers, device identifiers, credentials and WorldPop raster tiles. Do not apply the reduced procedure and the full package procedure to the same database.

WorldPop raster tiles are not redistributed here. Acquire and load them with `backend/scripts/data/fetch_worldpop_agesex.py` following its module docstring if age-band population features are required.

## Identity database

Authentication uses an external Supabase project. Configure `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`, `SUPABASE_JWKS_URL` and `SUPABASE_JWT_AUDIENCES`. Initializing this PostgreSQL database alone does not make login functional. Deployment-time identity migrations belong to the deployment environment, not the assignment source repository.
