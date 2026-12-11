# Installation

## Prerequisites

- Python 3.11+ (verified with 3.13)
- PostgreSQL 18.4 with PostGIS 3.6, pgRouting 4.0, pgcrypto, hstore, fuzzystrmatch
- Dart SDK 3.12+ and Flutter 3.44.6
- Node.js 20+ (repository pins 22)
- Supabase project for authentication (external identity provider)

The complete file-by-file inventory and exact PowerShell launch sequence are in `REQUIRED_INSTALLATION_FILES.md`.

## Backend

```powershell
python -m venv backend\.venv
backend\.venv\Scripts\python.exe -m pip install -e "backend[dev]"
Copy-Item backend\.env.example backend\.env
# Fill in DATABASE_URL, Supabase values and a private SECRET_KEY. Never commit backend/.env.
```

## Database

See `docs/DATABASE_SETUP.md`. The future authoritative full entry point is `data/spatial/install.sql`, with verification via `data/spatial/verify_installation.sql`; it is currently blocked because extraction is incomplete. The temporarily retained reduced demonstration path applies `backend/baseline/*.sql` in filename order to an EMPTY database, then `data/spatial/install_reduced_spatial.sql`. Do not apply both procedures to the same database or to the live development database.

Scope assessment: the approved submission dataset excludes nine local-research staging tables (fnb_a.graph, fyp_features.buildings_study, popfeat.feat, popfeat.pairs, public.open_buildings, public.planet_osm_line, public.planet_osm_nodes, public.planet_osm_ways, public.psense_edges_undir; 103,526,297 records). Two tables required by active network-feature code (fyp_features.walk_vertices, public.psense_edges; 13,385,786 records) remain pending extraction. This is not a complete replica of the original database and the full installer remains blocked.

## Web

```powershell
cd fyp_jaspr_web\tool
npm ci
cd ..\..
dart pub get
cd fyp_jaspr_web
dart run jaspr_cli:jaspr build
cd ..
```

The launcher requires `fyp_jaspr_web/build/jaspr/index.html`; build it before starting the server. `fyp_jaspr_web/web/auth-config.json` is generated from `backend/.env` by `fyp_jaspr_web/tool/gen_auth_config.js`.

## Mobile

```powershell
node fyp_mobile_app\tool\ensure_sitewise_dev_config.js
cd fyp_mobile_app
flutter pub get
flutter run
```

The generated `fyp_mobile_app/assets/config/sitewise_dev.json` is declared in `pubspec.yaml` and must exist before a Flutter build.

## Start

From the repository root:

```powershell
.\verify-installation.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\run-sitewise.ps1 -Port 8090
```

`GET http://localhost:8090/health` should return `ok` once the configured database is available. Database-dependent checks are suspended by default in the verification script.

## Demonstration accounts

After database restoration, provision the four demonstration profiles with `backend/scripts/provision_demo_accounts.sql` and check them with `backend/scripts/verify_demo_accounts.sql`. The authoritative target is the configured Supabase project database; the same scripts may be applied to the migrated local reconciliation mirror. See `docs/DATABASE_SETUP.md` for commands, prerequisites and the MFA/property-relationship limitations that SQL cannot satisfy.

## Database package acquisition (required before restoration)

The cloned repository does not contain the numbered SQL data files or `data_manifest.csv`. Distribution is planned through a private GitHub Release: repository `joelcode1612/FYP_Submission_Database`, preview tag `sitewise-database-v1-preview`, with each SQL file published as a separate asset. The private repository and preview release now exist: https://github.com/joelcode1612/FYP_Submission_Database/releases/tag/sitewise-database-v1-preview. Acquisition is available to authorized recipients. The preview is incomplete: data_part_001.sql, data_part_002.sql, data_part_107.sql, data_part_108.sql, data_part_176.sql, data_part_183.sql and data_part_209.sql are withheld pending privacy review. Once the owner grants access, install and authenticate GitHub CLI (`gh auth login`), then run `.\install-sitewise.ps1 -AcquireDatabase` from the repository root. The helper downloads assets directly to `data/spatial/data/`, verifies size and SHA-256 against the downloaded manifest, skips already verified files and fails clearly on missing or corrupted assets. Confirm with `.\install-sitewise.ps1 -VerifyDatabasePackage -VerifyDatabaseChecksums` (exit 3 = missing, 1 = mismatch). Full restoration is blocked until the essential extraction is complete. Only the local-research / Admin Location Intelligence staging tables listed in `docs/DATABASE_SETUP.md` are deferred; the reduced installer is not a substitute for the approved package.
