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

See `docs/DATABASE_SETUP.md`. The default entry point is `data/spatial/install.sql`, which applies `schema.sql` and `demo.sql` to an EMPTY database and calls `verify_demo_installation.sql`. The optional complete database uses `install_full.sql` with the separately acquired private release; it remains blocked. Do not apply demo, reduced and full installers to the same database.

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

Default demonstration installation: `data/spatial/install.sql` applies `schema.sql` and the included `demo.sql` (8 authoritative demonstration properties, 229 records, 8.1 MB). It does not download the private extended package and does not require GitHub CLI. Admin Location Intelligence analysis is deferred; normal property verification, approval, rejection and publication remain available. The complete original database remains optional through `install_full.sql` and the private `FYP_Submission_Database` release. Authorized extended installation: authenticate GitHub CLI and run `.\install-sitewise.ps1 -AcquireDatabase`; the private preview release is https://github.com/joelcode1612/FYP_Submission_Database/releases/tag/sitewise-database-v1-preview.
