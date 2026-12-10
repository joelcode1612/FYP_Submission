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
