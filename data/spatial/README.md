# SiteWise FYP database package

PostgreSQL 18, PostGIS 3.6.2, pgRouting 4.0.1 required.

Status: **INCOMPLETE** - 462 of 473 tables extracted; install.sql blocks installation. This full package is not published to GitHub; obtain it separately from the owner. Previously extracted records were revalidated against a fresh source snapshot; no source changes were detected.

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

The full package is approximately 17 GiB and is intentionally not published to GitHub. It must be transferred through an owner-approved external distribution mechanism, then extracted directly into `data/spatial/`. Verify every SQL file against `data_manifest.csv` (size and SHA-256) before installation. Do not publish private records, authentication data or restricted media.
