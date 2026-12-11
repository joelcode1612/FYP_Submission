# SiteWise FYP database package

PostgreSQL 18, PostGIS 3.6.2, pgRouting 4.0.1 required.

Status: **INCOMPLETE** - 462 of 473 tables extracted; install.sql blocks installation. This full package is not published to GitHub; obtain it separately from the owner. Previously extracted records were revalidated against a fresh source snapshot; no source changes were detected.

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

`install_reduced_spatial.sql` is retained temporarily from the previous reduced package. It is not the authoritative installer. The complete package entry point is `data/spatial/install.sql`, and it remains blocked until extraction is complete.

The reduced installer previously installed 120,149 rows (~79 MB) for the eight Kota Damansara demonstration properties after `backend/baseline/*.sql`. It set `owner_user_id` to NULL for bundled properties and omitted respondent answers, device identifiers, credentials and WorldPop raster tiles. Do not apply it together with the full installation procedure to the same database.

## Database package distribution

The complete package is approximately 17 GiB and is not stored in Git history. `schema.sql`, `install.sql`, `verify_installation.sql` and these instructions are lightweight and published in the source repository. Distribution is planned through a private GitHub Release in `joelcode1612/FYP_Submission_Database` at preview tag `sitewise-database-v1-preview`, with each numbered SQL file published as an individual asset and `data_manifest.csv` alongside them. The private repository and preview release now exist: https://github.com/joelcode1612/FYP_Submission_Database/releases/tag/sitewise-database-v1-preview. The preview is incomplete: data_part_001.sql, data_part_002.sql, data_part_107.sql, data_part_108.sql, data_part_176.sql, data_part_183.sql and data_part_209.sql are withheld pending privacy review. After owner authorization, authenticate GitHub CLI and run `.\install-sitewise.ps1 -AcquireDatabase`; the helper places assets directly into `data/spatial/` and `data/spatial/data/` with unchanged filenames and verifies SHA-256. Confirm with `.\install-sitewise.ps1 -VerifyDatabasePackage -VerifyDatabaseChecksums` (exit 0 = verified, 3 = missing, 1 = mismatch). Do not publish private records, authentication data or restricted media to the public repository. The temporarily deferred records are limited to the nine local-research / Admin Location Intelligence staging tables listed above; the reduced installer must not be combined with the full reconstruction on the same database.
