# SiteWise — Required Installation Files and Launch Inventory

This document is based on the actual startup scripts, configuration loaders, dependency manifests and runtime resource paths in this repository. It distinguishes files supplied by the repository from files that an operator must create or obtain. No credential values are included.

## A. Already included in the repository

The following are obtained when cloning this repository; do not copy them manually:

- Backend application: `backend/src/sitewise/`
- Backend dependency manifest: `backend/pyproject.toml`
- Backend environment template: `backend/.env.example`
- Backend launcher: `backend/start-api.ps1`
- Database installation directory and reduced fallback: `data/spatial/README.md` and `data/spatial/install_reduced_spatial.sql`. The large complete package files are not published to GitHub; obtain them separately as described in section F.
- Legacy reduced-install baseline: `backend/baseline/*.sql` and `backend/baseline/README.md`
- Runtime datasets: `backend/data/final_datasets/*.csv`
- Active ML resources: `backend/src/sitewise/ml/*.joblib`, `backend/src/sitewise/ml/frozen_pu_shap_background.json`, model metadata/feature files, `backend/ml_reference/glsm_shared/SHAP_Background_PU_64.csv`, and `MODEL_REGISTRY.json`
- Optional WorldPop acquisition script and checksum manifest: `backend/scripts/data/fetch_worldpop_agesex.py`, `backend/local_data/pu_gap_recovery/manifests/download_manifest.csv`
- Jaspr web application: `fyp_jaspr_web/lib/`, `fyp_jaspr_web/web/`, `fyp_jaspr_web/pubspec.yaml`
- Web configuration generators: `fyp_jaspr_web/tool/gen_auth_config.js`, `auth_client.js`, `package.json`, `package-lock.json`, `build_release.ps1`
- Flutter mobile application: `fyp_mobile_app/lib/`, `assets/`, platform directories, `tool/`, `config/`, `pubspec.yaml`
- Shared Dart package: `shared_logic/lib/`, `shared_logic/pubspec.yaml`
- Documentation: `README.md`, `docs/*.md`, `REQUIRED_INSTALLATION_FILES.md`
- Root workspace and launch files: `pubspec.yaml`, `pubspec.lock`, `package.json`, `run-sitewise.ps1`, `run-sitewise.cmd`, `install-sitewise.ps1`, `verify-installation.ps1`, `.fvmrc`, `.nvmrc`, `tooling/`

Verification:

```powershell
git status --short
git ls-files backend/baseline backend/data/final_datasets backend/src/sitewise/ml
```

## B. Manually copied files

No source file from another SiteWise installation is required for a clean checkout. The published installation resources are:

- `backend/baseline/` — legacy reduced-install baseline
- `data/spatial/install_reduced_spatial.sql` — temporarily retained reduced demonstration installer
- `data/spatial/recovery/` — analytical records the reduced installer omits (`restore_missing_analytics.sql` plus the import, verification and eligibility scripts); required after the reduced install
- `data/spatial/README.md` — database package status, acquisition and installation guidance

The large complete database package is not included in the GitHub checkout; only `data/spatial/schema.sql`, `install.sql`, `verify_installation.sql`, `install_reduced_spatial.sql` and `README.md` are published. Distribution is planned through a private GitHub Release in `joelcode1612/FYP_Submission_Database` at preview tag `sitewise-database-v1-preview`, with individual SQL file assets. The private repository and preview release now exist: https://github.com/joelcode1612/FYP_Submission_Database/releases/tag/sitewise-database-v1-preview. Acquisition is available to authorized recipients. The preview is incomplete: data_part_001.sql, data_part_002.sql, data_part_107.sql, data_part_108.sql, data_part_176.sql, data_part_183.sql and data_part_209.sql are withheld pending privacy review. After owner authorization, install GitHub CLI, authenticate, and run `.\install-sitewise.ps1 -AcquireDatabase`; the helper places files at `data/spatial/data/data_part_*.sql` and `data/spatial/data_manifest.csv` and verifies SHA-256. Verify again with `.\install-sitewise.ps1 -VerifyDatabasePackage -VerifyDatabaseChecksums` (exit 0 = verified, 3 = missing, 1 = mismatch). Full restoration is blocked until the two essential network tables are extracted; the temporarily deferred records are limited to local-research / Admin Location Intelligence staging tables.

If age-band population features are enabled, obtain the WorldPop raster files from the source named in `backend/src/sitewise/services/age_band_raster_service.py` and the checksum manifest named above. These are external data, not repository files. Their target directory is selected by `SITEWISE_AGE_RASTER_DIR` in `backend/.env`.

## C. Configuration templates

### Backend environment

- Template source: `backend/.env.example`
- Operator-created destination: `backend/.env`
- Modification required: yes
- Contains sensitive configuration: yes
- Verification:

```powershell
Copy-Item backend\.env.example backend\.env
Test-Path backend\.env
```

Required values include `DATABASE_URL`, Supabase URL/keys, Google OAuth public client IDs, `SECRET_KEY` and `GOOGLE_MAPS_API_KEY`. Database feature-specific DSNs are commented out unless that feature is deliberately enabled. Do not commit `backend/.env`; it is ignored.

### Mobile environment template

- Template source: `fyp_mobile_app/config/sitewise_dev.env.example`
- Input consumed through `backend/.env`
- Modification required: only if device-specific API host settings are needed
- Contains sensitive configuration: no, when restricted to public client values
- Verification:

```powershell
Get-Content fyp_mobile_app\config\sitewise_dev.env.example
```

### Web authentication configuration

`fyp_jaspr_web/web/auth-config.json` is generated from `backend/.env` by `fyp_jaspr_web/tool/gen_auth_config.js`. It contains only Supabase public values and is ignored by Git.

### Google Maps configuration

No `map-config.js` generator or runtime reference exists in the submitted implementation. The server reads `GOOGLE_MAPS_API_KEY` from `backend/.env` in `backend/src/sitewise/services/address_validation_service.py`. Do not create `fyp_jaspr_web/web/map-config.js` unless a future implementation adds and verifies a generator for it.

### Supabase and TokenHarbor

Supabase values are supplied in `backend/.env` and consumed by the backend and the two configuration generators. TokenHarbor is optional and uses `TOKENHARBOR_API_KEY` in the same file. A Supabase project with matching authentication configuration is required for login; the application database alone is not sufficient.

## D. Automatically generated files

| Generated path | Generator | Manual copy required |
|---|---|---|
| `fyp_jaspr_web/web/auth-config.json` | `node fyp_jaspr_web/tool/gen_auth_config.js` | No |
| `fyp_mobile_app/assets/config/sitewise_dev.json` | `node fyp_mobile_app/tool/ensure_sitewise_dev_config.js` | No |
| `fyp_jaspr_web/build/jaspr/` | `dart run jaspr_cli:jaspr build` or `fyp_jaspr_web/tool/build_release.ps1` | No |

`fyp_mobile_app/assets/config/dev.json` is not present and has no generator in this implementation. All three generated paths above are ignored by Git and must remain excluded from the submission.

Generation commands:

```powershell
node fyp_jaspr_web\tool\gen_auth_config.js
node fyp_mobile_app\tool\ensure_sitewise_dev_config.js
cd fyp_jaspr_web
dart run jaspr_cli:jaspr build
cd ..
```

## E. External software dependencies

| Software | Required version | Verification command |
|---|---|---|
| Python | 3.11+ (verified 3.13.14) | `python --version` |
| Node.js | 20+ (repository pins 22; verified 22.23.4) | `node --version` |
| Dart SDK | 3.12+ (verified 3.12.2) | `dart --version` |
| Flutter | 3.44.6 per `.fvmrc` (verified 3.44.6) | `flutter --version` |
| PostgreSQL | 18.4 with PostGIS 3.6 and pgRouting 4 | `psql --version` |
| Java | 17 LTS for Android builds (verified 17.0.12) | `java -version` |
| Android SDK | Platform tools and a supported Android platform | `adb version` |
| Supabase | Externally hosted project | `SUPABASE_URL` in local `.env` |

Install Python, Node.js and Flutter from their official distributions. Use the PostgreSQL installer that provides `psql`, PostGIS and pgRouting, then add `psql` to `PATH`. On this verification machine, `psql` was not on `PATH`; database application was therefore not executed.

Repository-local installation commands:

```powershell
python -m venv backend\.venv
backend\.venv\Scripts\python.exe -m pip install -e "backend[dev]"
cd fyp_jaspr_web\tool
npm ci
cd ..\..
dart pub get
```

The backend environment is isolated at `backend/.venv`. Node packages are local to `fyp_jaspr_web/tool/node_modules`. Neither directory is submitted.

## F. Database installation resources

The default demonstration database is included directly in `data/spatial/demo.sql` and installed by `install.sql`. The complete original database package is optional, large, and installed by `install_full.sql` after acquisition from the private release. Do not describe the demo as a complete restoration or apply both installers to the same database.

Scope assessment: the approved submission dataset excludes nine local-research staging tables (fnb_a.graph, fyp_features.buildings_study, popfeat.feat, popfeat.pairs, public.open_buildings, public.planet_osm_line, public.planet_osm_nodes, public.planet_osm_ways, public.psense_edges_undir; 103,526,297 records). Two tables required by active network-feature code (fyp_features.walk_vertices, public.psense_edges; 13,385,786 records) remain pending extraction. This is not a complete replica of the original database and the full installer remains blocked.

Future full-database procedure, after extraction is completed and `install.sql` is unblocked:

```powershell
psql "$env:DATABASE_URL" -v ON_ERROR_STOP=1 -f data\spatial\install.sql
psql "$env:DATABASE_URL" -v ON_ERROR_STOP=1 -f data\spatial\verify_installation.sql
```

Current reduced demonstration procedure:

```powershell
$files = Get-ChildItem backend\baseline\*.sql | Sort-Object Name
foreach ($file in $files) {
  psql "$env:DATABASE_URL" -v ON_ERROR_STOP=1 -f $file.FullName
}
psql "$env:DATABASE_URL" -v ON_ERROR_STOP=1 -f data\spatial\install_reduced_spatial.sql
```

Do not run these commands against `Final_Location_Analysis`. Use an empty, separately named database. Authentication remains dependent on the external Supabase project.

## G. Final launch procedure

```powershell
git clone https://github.com/joelcode1612/FYP_Submission.git
cd FYP_Submission

python -m venv backend\.venv
backend\.venv\Scripts\python.exe -m pip install -e "backend[dev]"

Copy-Item backend\.env.example backend\.env
# Fill in backend/.env. Never commit it.

cd fyp_jaspr_web\tool
npm ci
cd ..\..

dart pub get
node fyp_jaspr_web\tool\gen_auth_config.js
node fyp_mobile_app\tool\ensure_sitewise_dev_config.js
cd fyp_jaspr_web
dart run jaspr_cli:jaspr build
cd ..

# For the current reduced demonstration path, apply backend/baseline and
# data/spatial/install_reduced_spatial.sql as shown in section F.
# The full data/spatial/install_full.sql path remains blocked until extraction completes.

.\verify-installation.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\run-sitewise.ps1 -Port 8090
Invoke-RestMethod http://localhost:8090/health
```

The inspected launcher accepts the exact command `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\run-sitewise.ps1 -Port 8090`. The check-only form is:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\run-sitewise.ps1 -CheckOnly
```

For the mobile client:

```powershell
cd fyp_mobile_app
flutter pub get
flutter run
```

Database-dependent startup and functional workflows remain unverified until a configured database is supplied. A successful preflight check does not establish database readiness.

Demonstration account provisioning resources are `backend/scripts/provision_demo_accounts.sql` and `backend/scripts/verify_demo_accounts.sql`. They map the UUIDs in the separately generated auth manifest to application roles after database restoration. See `docs/DATABASE_SETUP.md` for the post-migration execution procedure and for the MFA and property-relationship steps that remain outside SQL.
