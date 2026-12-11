# Database setup

## Fresh installation

The future authoritative full installation entry point is `data/spatial/install.sql`. The large full database package is not published to GitHub; obtain it through an owner-approved separate distribution channel before using it. It is currently blocked because the full extraction is incomplete. Do not treat it as installable until `install.sql` reports the package complete. The legacy `backend/baseline/` path remains available for the temporary reduced demonstration procedure only. It was generated from a read-only schema dump of the verified PostgreSQL 18.4 development database and contains no passwords or owner information.

Scope assessment: the approved submission dataset excludes nine local-research / Admin Location Intelligence staging tables (fnb_a.graph, fyp_features.buildings_study, popfeat.feat, popfeat.pairs, public.open_buildings, public.planet_osm_line, public.planet_osm_nodes, public.planet_osm_ways, public.psense_edges_undir; 103,526,297 records). Two tables required by active network-feature code (fyp_features.walk_vertices, public.psense_edges; 13,385,786 records) remain pending extraction. This is not a complete replica of the original database and the full installer remains blocked.

## Teammate installation sequence

1. Clone `https://github.com/joelcode1612/FYP_Submission.git`. The checkout contains the source and the lightweight files in `data/spatial/`; it does not contain `data/data_part_*.sql` or `data_manifest.csv`.
2. Obtain the approved SQL package from the planned private GitHub Release in `joelcode1612/FYP_Submission_Database` at preview tag `sitewise-database-v1-preview`; each SQL file is a separate release asset. The private repository and preview release now exist: https://github.com/joelcode1612/FYP_Submission_Database/releases/tag/sitewise-database-v1-preview. Acquisition is available to authorized recipients. The preview is incomplete: data_part_001.sql, data_part_002.sql, data_part_107.sql, data_part_108.sql, data_part_176.sql, data_part_183.sql and data_part_209.sql are withheld pending privacy review. After the owner grants access, install GitHub CLI, run `gh auth login`, then `.\install-sitewise.ps1 -AcquireDatabase`. The helper places numbered files at `data/spatial/data/data_part_*.sql` and the manifest at `data/spatial/data_manifest.csv`, preserving filenames and verifying SHA-256.
3. Verify from the repository root: `.\install-sitewise.ps1 -VerifyDatabasePackage -VerifyDatabaseChecksums`. Exit 0 means content verified; exit 3 means files are missing; exit 1 means SHA-256 mismatch. Do not restore an unverified package.
4. Install PostgreSQL 18 with PostGIS 3.6 and pgRouting 4, then create a new empty database for SiteWise. Never target the original development database.
5. Full restoration is currently blocked: `data/spatial/install.sql` exits with an explicit `RAISE EXCEPTION` until the two essential network tables are extracted. When unblocked, run `psql "$env:DATABASE_URL" -v ON_ERROR_STOP=1 -f data\spatial\install.sql`, then `-f data\spatial\verify_installation.sql`. Do not run `install_reduced_spatial.sql` on the same database.
6. Copy `backend/.env.example` to `backend/.env` and set `DATABASE_URL`, `SECRET_KEY`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`, `SUPABASE_JWKS_URL` and `SUPABASE_JWT_AUDIENCES`. Configure the external Supabase authentication project separately; the PostgreSQL database alone does not enable login.
7. Run `.\install-sitewise.ps1`, then `.\verify-installation.ps1`, then `.\run-sitewise.ps1`. The application health endpoint should return `ok` once the database and environment are configured.

Only Admin Location Intelligence / local-research staging records are temporarily deferred; supported property, geospatial, recommendation, assessment, questionnaire and reporting modules require the essential records still pending extraction. Functional equivalence is expected by inspection only until restoration is executed and verified.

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

`data/spatial/install_reduced_spatial.sql` is temporarily retained for the legacy reduced demonstration path. Applied after `backend/baseline/*.sql`, it installs 120,149 rows (~79 MB): the full 824-property catalogue across four regions (Selangor, W.P. Kuala Lumpur, Pulau Pinang, Johor), 813 verified property-subject links, 815 inference snapshots, 1,849 research subjects, 8,146 enrichment rows and the supporting OSM/GTFS relations. It sets `owner_user_id` to NULL for bundled properties, and omits respondent answers, device identifiers, credentials and WorldPop raster tiles. Do not apply the reduced procedure and the full package procedure to the same database.

## Analytical recovery (required after the reduced install)

The reduced installer does not carry `fyp_features.property_population_spatial` or
`demand_gen.features`. Those two relations are the only persisted source of the
`pop_500m` / `pop_1000m` / `pop_3000m` inputs that `expanded_scores_many()`
requires, so without them every research property fails the feature-resolution
gate: the Recommendations dropdown offers one state instead of four, and the
district evidence panel has no join key.

Apply the recovery package immediately after `install_reduced_spatial.sql`:

```powershell
$env:PGPASSWORD = "<password>"
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
$db   = "<TARGET_DB>"

& $psql -h localhost -p 5432 -U postgres -d $db `
    -v ON_ERROR_STOP=1 -f data\spatial\recovery\02_import_missing_analytics.sql

& $psql -h localhost -p 5432 -U postgres -d $db `
    -v ON_ERROR_STOP=1 -f data\spatial\recovery\03_verify_restore.sql

backend\.venv\Scripts\python.exe data\spatial\recovery\04_check_eligibility.py
```

It adds 813 population rows and 813 demand rows in one transaction, refuses to
overwrite a pre-existing row that disagrees, and rolls back unless coverage is
exact. Expect `population coverage: 813 of 813` from the import, `PASS` from the
verification and exit code 0 from the eligibility check, which drives the real
`expanded_scores_many()` and `facets()` rather than re-implementing them. Restart
the API afterwards so the per-process ranking cache is rebuilt.
`data/spatial/recovery/README.md` documents the provenance of the values and the
verification criteria.

WorldPop raster tiles are not redistributed here. Acquire and load them with `backend/scripts/data/fetch_worldpop_agesex.py` following its module docstring if age-band population features are required.

## Identity database

Authentication uses an external Supabase project. Configure `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY`, `SUPABASE_JWKS_URL` and `SUPABASE_JWT_AUDIENCES`. Initializing this PostgreSQL database alone does not make login functional. Deployment-time identity migrations belong to the deployment environment, not the assignment source repository.

## Demonstration account database provisioning

The Supabase authentication identities are created separately by `backend/scripts/provision_demo_accounts_v3.py`; `%LOCALAPPDATA%\SiteWise\demo_account_auth.json` supplies the UUIDs. Do not recreate those identities or reset their passwords.

After the application database has been restored, run `backend/scripts/provision_demo_accounts.sql` in the Supabase project PostgreSQL database (authoritative `public.users` and `public.agent`), then run `backend/scripts/verify_demo_accounts.sql` there. If the migrated local database also needs its reconciliation mirror pre-seeded, run the same two scripts against that database; the backend otherwise recreates the mirror on first authenticated request. Both scripts are idempotent and abort on unexpected UUID, email, role or status conflicts.

PowerShell example for the migrated local database, run from the repository root with the password supplied interactively:

```powershell
$env:PGPASSWORD = Read-Host "PostgreSQL password"
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -p 5432 -U postgres -d SiteWise_Restored -v ON_ERROR_STOP=1 -f backend\scripts\provision_demo_accounts.sql
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -p 5432 -U postgres -d SiteWise_Restored -v ON_ERROR_STOP=1 -f backend\scripts\verify_demo_accounts.sql
```

Use the Supabase SQL editor for authoritative profiles if direct database access is not exposed. These scripts store no passwords, tokens or keys. They do not enroll MFA: Administrator, Property Owner and Property Agent require verified TOTP (`aal2`) before staff/provider access. Property ownership and agent listing assignments must be established through the supported application workflows, and provider verification must be reviewed by an administrator; no approval is fabricated by SQL.
