# SiteWise — FYP Source Submission

SiteWise is a property marketplace with location intelligence, property verification, recommendation, questionnaire research and report generation. One FastAPI service serves the compiled Jaspr web client and the REST API on port 8090; a Flutter mobile client uses the same API.

## Architecture

- `backend/src/sitewise/` — FastAPI application, services, repositories, ML loaders.
- `fyp_jaspr_web/` — Jaspr client (`lib/`) and static web assets (`web/`).
- `fyp_mobile_app/` — Flutter mobile client.
- `shared_logic/` — framework-independent Dart domain and application logic.
- `backend/baseline/` — compatibility schema baseline used by the legacy reduced installer; do not combine it with the full package on the same database.
- `data/spatial/` — database installation directory. The large full database package is not published to GitHub and must be obtained separately; its `install.sql` is the future authoritative entry point but is currently blocked while extraction is incomplete. `install_reduced_spatial.sql` is temporarily retained for the reduced demonstration procedure.
- `docs/` — installation, database, architecture, ML, demonstration and limitations.

## Prerequisites

Python 3.11+, PostgreSQL 18 with PostGIS 3.6 / pgRouting 4, Dart SDK 3.12+, Flutter, Node.js, and a Supabase project for authentication. See `docs/INSTALLATION.md` and `docs/DATABASE_SETUP.md`.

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

# For the current reduced demonstration procedure, apply backend/baseline/*.sql
# then data/spatial/install_reduced_spatial.sql as described in docs/DATABASE_SETUP.md.
# The complete data/spatial/install.sql procedure remains blocked until extraction finishes.

.\verify-installation.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\run-sitewise.ps1 -Port 8090
```

Full startup and verification commands are in `docs/INSTALLATION.md` and `REQUIRED_INSTALLATION_FILES.md`.

## Demonstration and limitations

See `docs/DEMONSTRATION.md` and `docs/LIMITATIONS.md`. The reduced installer bundles a Kota Damansara demonstration subset. The complete database package is present in `data/spatial/` but remains incomplete until the outstanding extraction units are finished. Simulated evaluation records are not installed by default and must never be presented as customer research.

Scope assessment: the approved submission dataset excludes nine local-research / Admin Location Intelligence staging tables (fnb_a.graph, fyp_features.buildings_study, popfeat.feat, popfeat.pairs, public.open_buildings, public.planet_osm_line, public.planet_osm_nodes, public.planet_osm_ways, public.psense_edges_undir; 103,526,297 records). Two tables required by active network-feature code (fyp_features.walk_vertices, public.psense_edges; 13,385,786 records) remain pending extraction. This is not a complete replica of the original database and the full installer remains blocked.

## Database for teammates

GitHub provides source code plus the lightweight resources in `data/spatial/` (`schema.sql`, `install.sql`, `verify_installation.sql`, `README.md`). The 350 numbered SQL files and `data_manifest.csv` are not in GitHub and must be obtained from the owner through a private channel; no authorized download location exists yet. Place them directly in `data/spatial/data/` and `data/spatial/` respectively, preserving filenames. Verify with `.\install-sitewise.ps1 -VerifyDatabasePackage -VerifyDatabaseChecksums` from the repository root. See `docs/DATABASE_SETUP.md` for PostgreSQL/PostGIS/pgRouting creation, restoration, Supabase and launch steps. Do not use `install_reduced_spatial.sql` and `install.sql` on the same database.
