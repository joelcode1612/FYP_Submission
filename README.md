# SiteWise — FYP Source Submission

SiteWise is a property marketplace with location intelligence, property verification, recommendation, questionnaire research and report generation. One FastAPI service serves the compiled Jaspr web client and the REST API on port 8090; a Flutter mobile client uses the same API.

## Architecture

- `backend/src/sitewise/` — FastAPI application, services, repositories, ML loaders.
- `fyp_jaspr_web/` — Jaspr client (`lib/`) and static web assets (`web/`).
- `fyp_mobile_app/` — Flutter mobile client.
- `shared_logic/` — framework-independent Dart domain and application logic.
- `backend/baseline/` — compatibility schema baseline used by the legacy reduced installer; do not combine it with the full package on the same database.
- `data/spatial/` — database installation directory. The large full database package is not published to GitHub and must be obtained separately; its `install.sql` is the future authoritative entry point but is currently blocked while extraction is incomplete. `install_reduced_spatial.sql` is temporarily retained for the reduced demonstration procedure; `data/spatial/recovery/` holds the analytical records that procedure omits and must be applied after it.
- `docs/` — installation, database, architecture, ML, demonstration and limitations.

## Prerequisites

Python 3.11+, PostgreSQL 18 with PostGIS 3.6 / pgRouting 4, Dart SDK 3.12+, Flutter, Node.js, and a Supabase project for authentication. See `docs/INSTALLATION.md` and `docs/DATABASE_SETUP.md`.

## PostgreSQL and Spatial Extension Setup

### Required Database Software

| Component | Version |
|---|---|
| PostgreSQL | 18 (64-bit) |
| PostGIS | 3.6.2 (original target); 3.7.0 (successful reduced-data import) |
| pgRouting | 4.0.1 (original target); 4.0.3 (successful reduced-data import) |
| Database port | 5432 (recommended) |
| Database encoding | UTF8 |

Download the PostGIS bundle specifically for PostgreSQL 18:

https://download.osgeo.org/postgis/windows/pg18/

Ensure that the following PostgreSQL extensions are available:

- PostGIS
- PostGIS Raster
- PostGIS Topology
- pgRouting
- pgcrypto
- hstore
- fuzzystrmatch

If multiple PostgreSQL versions are installed, ensure the application connects to PostgreSQL 18. If another PostgreSQL instance occupies port 5432, configure a different available port for that instance or update the application connection settings accordingly.

Verify the PostgreSQL server version before proceeding.

```sql
SELECT version(), current_database(), inet_server_port();
```

Verify the required extensions:

```sql
SELECT name, default_version, installed_version
FROM pg_available_extensions
WHERE name IN (
    'postgis',
    'postgis_raster',
    'postgis_topology',
    'pgrouting',
    'pgcrypto',
    'hstore',
    'fuzzystrmatch'
)
ORDER BY name;
```

The query must return seven rows. The installed_version column may initially be empty because the baseline SQL scripts activate the extensions.

### Configure UTF-8 Encoding

Before executing any database installation SQL scripts on Windows, configure PowerShell to use UTF-8:

```powershell
chcp 65001
$env:PGCLIENTENCODING = "UTF8"
```

This prevents character encoding errors when importing geographical records containing multilingual characters.

### Create the Demonstration Database

```powershell
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"

& "C:\Program Files\PostgreSQL\18\bin\createdb.exe" `
    -h localhost -p 5432 -U postgres `
    -E UTF8 SiteWise_Demo
```

Use a new, empty database. Do not overwrite an existing development database.

### Install the Database Schema

Run the following commands from the repository root:

```powershell
$env:PGCLIENTENCODING = "UTF8"

$files = Get-ChildItem backend\baseline\*.sql |
    Sort-Object Name

foreach ($file in $files) {
    Write-Host "Installing $($file.Name)..."

    & $psql -h localhost -p 5432 -U postgres `
        -d SiteWise_Demo `
        -v ON_ERROR_STOP=1 `
        -f $file.FullName

    if ($LASTEXITCODE -ne 0) {
        throw "Installation failed: $($file.Name)"
    }
}
```

### Import the Reduced Spatial Dataset

```powershell
$env:PGCLIENTENCODING = "UTF8"

& $psql -h localhost -p 5432 -U postgres `
    -d SiteWise_Demo `
    -v ON_ERROR_STOP=1 `
    -f data\spatial\install_reduced_spatial.sql

if ($LASTEXITCODE -ne 0) {
    throw "Spatial data installation failed."
}

Write-Host "Spatial data installation completed." `
    -ForegroundColor Green
```

### Required Software Versions

| Software | Required or verified version |
|---|---|
| Python | 3.11+ (installation verified with 3.12.0) |
| PostgreSQL | 18 (64-bit) |
| PostGIS | 3.6.2 (3.7.0 verified for reduced-data import) |
| pgRouting | 4.0.1 (4.0.3 verified for reduced-data import) |
| Flutter SDK | 3.44.6 |
| Dart SDK | 3.12.2 |
| Node.js | 22 recommended |
| Java JDK | 17 LTS |
| Android SDK | Required for mobile development |
| Supabase | Configured project |

### Flutter and Dart SDK Configuration

The project requires Flutter 3.44.6 with its bundled Dart SDK 3.12.2.

Download the required Flutter SDK from the official archive:

https://docs.flutter.dev/install/archive

Flutter 3.47.0 and Dart 3.13.0 are incompatible with the project's pinned build_web_compilers 4.8.0 dependency.

If another Flutter version is already installed, extract Flutter 3.44.6 into a separate directory. Do not merge or overwrite the existing SDK.

Configure the SDK path in PowerShell:

```powershell
$env:Path = "C:\Users\HP\flutter_3.44.6\bin;$env:Path"
```

Adjust the path according to the actual extraction directory.

Verify the active SDK versions:

```powershell
where.exe flutter
where.exe dart
flutter --version
dart --version
```

Expected versions:

- Flutter 3.44.6
- Dart 3.12.2

Resolve the project dependencies from the repository root:

```powershell
flutter pub get
```

The message "Got dependencies!" indicates successful package resolution. Warnings about newer package versions do not indicate installation failure.

Do not upgrade the existing dependencies or modify pubspec.yaml solely to accommodate a newer Flutter or Dart SDK.

Run the automated installer in the same PowerShell session:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-sitewise.ps1 -Profile full
```

The temporary PATH configuration must be reapplied when opening a new PowerShell terminal.

### Database Installation Troubleshooting

| Error | Solution |
|---|---|
| PostGIS extension is unavailable | Install the PostGIS bundle for PostgreSQL 18. |
| pgRouting extension is unavailable | Verify that pgRouting is included in the installed bundle. |
| PostgreSQL 16 is detected instead of PostgreSQL 18 | Verify the server port and connection settings. |
| WIN1252 to UTF8 character conversion error | Set PGCLIENTENCODING to UTF8 before executing SQL scripts. |
| Access denied when stopping PostgreSQL services | Run PowerShell as Administrator. |
| Duplicate records after a failed import | Verify transaction rollback or repeat the installation using a fresh database. |

The reduced spatial dataset installation has been successfully executed on Windows with PostgreSQL 18, PostGIS 3.7.0, pgRouting 4.0.3 and UTF-8 client encoding.

Full-system compatibility and complete database restoration remain subject to further verification.

## Quick start

```powershell
python -m venv backend\.venv
backend\.venv\Scripts\python.exe -m pip install -e "backend[dev]"

Copy-Item backend\.env.example backend\.env
# Fill in backend/.env, including DATABASE_URL and a private SECRET_KEY.
# Never commit backend/.env.

cd fyp_jaspr_web\tool
npm ci
cd ..\..
dart pub get
node fyp_jaspr_web\tool\gen_auth_config.js
node fyp_mobile_app\tool\ensure_sitewise_dev_config.js

cd fyp_jaspr_web
dart run jaspr_cli:jaspr build
cd ..

# For the current reduced demonstration procedure, apply backend/baseline/*.sql,
# then data/spatial/install_reduced_spatial.sql, then the analytical recovery
# package data/spatial/recovery/02_import_missing_analytics.sql, as described in
# docs/DATABASE_SETUP.md. The recovery step is required: without it the
# Recommendations dropdown offers one state instead of four.
# The complete data/spatial/install.sql procedure remains blocked until extraction finishes.

.\verify-installation.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\run-sitewise.ps1 -Port 8090
```

Full startup and verification commands are in `docs/INSTALLATION.md` and `REQUIRED_INSTALLATION_FILES.md`.

## Demonstration and limitations

See `docs/DEMONSTRATION.md` and `docs/LIMITATIONS.md`. The reduced installer carries the full 824-property catalogue across four regions but omits two analytical relations; `data/spatial/recovery/` restores them and must be applied after it. The complete database package is present in `data/spatial/` but remains incomplete until the outstanding extraction units are finished. Simulated evaluation records are not installed by default and must never be presented as customer research.
<<<<<<< Updated upstream

Scope assessment: the approved submission dataset excludes nine local-research / Admin Location Intelligence staging tables (fnb_a.graph, fyp_features.buildings_study, popfeat.feat, popfeat.pairs, public.open_buildings, public.planet_osm_line, public.planet_osm_nodes, public.planet_osm_ways, public.psense_edges_undir; 103,526,297 records). Two tables required by active network-feature code (fyp_features.walk_vertices, public.psense_edges; 13,385,786 records) remain pending extraction. This is not a complete replica of the original database and the full installer remains blocked.

## Database for teammates

GitHub provides source code plus the lightweight resources in `data/spatial/` (`schema.sql`, `install.sql`, `verify_installation.sql`, `README.md`). The 350 numbered SQL files and `data_manifest.csv` are not in GitHub and must be obtained from the owner through a private channel; no authorized download location exists yet. Place them directly in `data/spatial/data/` and `data/spatial/` respectively, preserving filenames. Verify with `.\install-sitewise.ps1 -VerifyDatabasePackage -VerifyDatabaseChecksums` from the repository root. See `docs/DATABASE_SETUP.md` for PostgreSQL/PostGIS/pgRouting creation, restoration, Supabase and launch steps. Do not use `install_reduced_spatial.sql` and `install.sql` on the same database.
=======
>>>>>>> Stashed changes
