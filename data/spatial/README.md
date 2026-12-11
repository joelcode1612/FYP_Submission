# SiteWise FYP database package

PostgreSQL 18, PostGIS 3.6.2, pgRouting 4.0.1 required.

Status: **DEMO READY (restoration verified)** - `install.sql` applies `schema.sql` plus the self-contained `demo.sql`; an isolated `SiteWise_Demo` restoration passed integrity and feature-equivalence checks. The separate full original database package remains incomplete and is installed only with `install_full.sql` after acquiring the private release.

Scope assessment: the approved submission dataset excludes nine local-research staging tables (fnb_a.graph, fyp_features.buildings_study, popfeat.feat, popfeat.pairs, public.open_buildings, public.planet_osm_line, public.planet_osm_nodes, public.planet_osm_ways, public.psense_edges_undir; 103,526,297 records). Two tables required by active network-feature code (fyp_features.walk_vertices, public.psense_edges; 13,385,786 records) remain pending extraction. This is not a complete replica of the original database and the full installer remains blocked.

The manifest records per-table `functional_class`, `scope_disposition` and `assessment_basis`. Excluded tables retain their schema definitions but have no extracted records; `verify_installation.sql` reports them as expected-empty scope declarations.

## Create a fresh database (PowerShell)

```powershell
$env:PGPASSWORD = Read-Host "PostgreSQL password"
& "C:\Program Files\PostgreSQL\18\bin\createdb.exe" -h localhost -p 5432 -U postgres SiteWise_Restored
# Run the following psql commands from the FYP_Submission repository root.
```

## Install

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -p 5432 -U postgres -d SiteWise_Restored -f data\spatial\install.sql
```

## Verify

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -p 5432 -U postgres -d SiteWise_Restored -f data\spatial\verify_installation.sql
```

Configure the application connection string to database `SiteWise_Restored` on localhost:5432 with the application's own credentials.

## Temporary reduced spatial installer

`install_reduced_spatial.sql` is retained as an older reduced resource and must not be combined with the demo or full installer. `install.sql` is the default demo installer; `install_full.sql` is the blocked complete-database installer.

The reduced installer previously installed 120,149 rows (~79 MB) for the eight Kota Damansara demonstration properties after `backend/baseline/*.sql`. It set `owner_user_id` to NULL for bundled properties and omitted respondent answers, device identifiers, credentials and WorldPop raster tiles. Do not apply it together with the full installation procedure to the same database.

## Database package distribution

Default demonstration installation: `data/spatial/install.sql` applies `schema.sql` and the included `demo.sql` (8 authoritative demonstration properties, 256 records across 15 tables, 7.9 MB). It does not download the private extended package and does not require GitHub CLI. Admin Location Intelligence analysis is deferred; normal property verification, approval, rejection and publication remain available. The complete original database remains optional through `install_full.sql` and the private `FYP_Submission_Database` release. The optional extended package is incomplete and is available only to authorized recipients through https://github.com/joelcode1612/FYP_Submission_Database/releases/tag/sitewise-database-v1-preview.
