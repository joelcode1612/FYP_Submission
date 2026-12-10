# SiteWise — FYP Source Submission

SiteWise is a property marketplace with location intelligence, property verification, recommendation, questionnaire research and report generation. One FastAPI service serves the compiled Jaspr web client and the REST API on port 8090; a Flutter mobile client uses the same API.

## Architecture

- `backend/src/sitewise/` — FastAPI application, services, repositories, ML loaders.
- `fyp_jaspr_web/` — Jaspr client (`lib/`) and static web assets (`web/`).
- `fyp_mobile_app/` — Flutter mobile client.
- `shared_logic/` — framework-independent Dart domain and application logic.
- `backend/baseline/` — the single authoritative fresh-install database baseline.
- `data/spatial/` — reduced, dependency-complete geographical dataset.
- `docs/` — installation, database, architecture, ML, demonstration and limitations.

## Prerequisites

Python 3.11+, PostgreSQL 18 with PostGIS 3.6 / pgRouting 4, Dart SDK 3.12+, Flutter, Node.js, and a Supabase project for authentication. See `docs/INSTALLATION.md` and `docs/DATABASE_SETUP.md`.

## Quick start

```sh
# 1. Create an empty database and apply the baseline in filename order.
#    See docs/DATABASE_SETUP.md for the full command list.

# 2. Load the reduced geographical dataset after the baseline.
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f data/spatial/install_reduced_spatial.sql

# 3. Backend
python -m venv .venv
.venv/Scripts/pip install -e "backend[dev]"
cp backend/.env.example backend/.env    # fill in values; never commit .env

# 4. Web client
cd fyp_jaspr_web && dart pub get && dart run jaspr_cli:jaspr build

# 5. Start the root run-sitewise.ps1 launcher on port 8090
```

Full startup and verification commands are in `docs/INSTALLATION.md`.

## Demonstration and limitations

See `docs/DEMONSTRATION.md` and `docs/LIMITATIONS.md`. The dataset is a reduced Kota Damansara demonstration set, not a nationwide production dataset. Simulated evaluation records are not installed by default and must never be presented as customer research.
