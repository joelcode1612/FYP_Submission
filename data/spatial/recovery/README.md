# Analytical recovery package

Restores the two analytical relations that `install_reduced_spatial.sql` does not
carry and that the recommendation path cannot work without. Apply it after the
baseline and the reduced spatial install; without it the Recommendations
dropdown offers exactly one state.

## Why it is needed

`RecommendationSearchService.facets()` counts its options over the **PU-gated**
population. The gate is not a score threshold — it is feature resolution:
`expanded_scores_many()` must resolve all 64 Expanded64_v2 inputs, and a property
that cannot is excluded rather than imputed.

Three of those inputs, `pop_500m`, `pop_1000m` and `pop_3000m`, have exactly one
persisted source: `fyp_features.property_population_spatial`, through
`WORLDPOP_EQUIVALENTS` in `backend/src/sitewise/ml/property_features.py`. They are
not imputable. The reduced installer populates the catalogue (824 properties),
the subject mapping (813), the inference snapshot (815) and the enrichment rows,
but leaves that table empty, so 813 of 814 properties fail the policy check and
the facet universe collapses to the single operational listing `11992` — which
is why the only option reads "Kuala Lumpur".

| relation | original database | after `install_reduced_spatial.sql` | after this package |
|---|---:|---:|---:|
| `fyp_features.property_population_spatial` | 6,410 | 0 | 813 |
| `demand_gen.features` | 1,849 | 0 | 813 |
| `demand_gen.subjects` | 1,849 | 1,849 | 1,849 |
| `fyp.property_subject_links` | 813 | 813 | 813 |
| `fyp.property_geospatial_features` | 815 | 815 | 815 |

The package carries one `SITEWISE_U_PROPERTY` extract per catalogue property
rather than the original's two extracts per id: the resolver prefers that extract
(`ORDER BY (source_record_type <> 'SITEWISE_U_PROPERTY')`) and
`CatalogRepository._VERIFIED_DISTRICT_SQL` requires it, so the twin
`PROPERTY_UNLABELED` rows add nothing the application reads. `demand_gen.features`
is scoped to the 813 linked subjects; the other 1,036 of the original 1,849 are
not in the catalogue.

## Files

| file | role | writes? |
|---|---|---|
| `restore_missing_analytics.sql` | **the package** — 813 population rows + 813 demand rows, staged then merged with conflict detection | yes, on apply |
| `01_generate_restore_sql.sql` | regenerates the package from the database's own persisted WorldPop extraction | no (SELECT only) |
| `02_import_missing_analytics.sql` | applies the package in one transaction and gates on exact coverage | yes |
| `03_verify_restore.sql` | record-level verification: coverage, integrity, conflicts, gate | no |
| `04_check_eligibility.py` | calls the real resolver and the real facet service | no |

## Installation sequence

From the repository root, in a PowerShell session with `PGCLIENTENCODING` set to
UTF-8 (see `docs/DATABASE_SETUP.md`):

```powershell
$env:PGPASSWORD = "<password>"
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
$db   = "<TARGET_DB>"

# 1. baseline schema
Get-ChildItem backend\baseline\*.sql | Sort-Object Name | ForEach-Object {
    & $psql -h localhost -p 5432 -U postgres -d $db -v ON_ERROR_STOP=1 -f $_.FullName
    if ($LASTEXITCODE -ne 0) { throw "baseline failed: $($_.Name)" }
}

# 2. reduced spatial data (catalogue, links, snapshots, subjects)
& $psql -h localhost -p 5432 -U postgres -d $db -v ON_ERROR_STOP=1 `
    -f data\spatial\install_reduced_spatial.sql
if ($LASTEXITCODE -ne 0) { throw "spatial install failed" }

# 3. analytical recovery  <-- the step this directory exists for
& $psql -h localhost -p 5432 -U postgres -d $db -v ON_ERROR_STOP=1 `
    -f data\spatial\recovery\02_import_missing_analytics.sql
if ($LASTEXITCODE -ne 0) { throw "analytics recovery failed" }

# 4. verify
& $psql -h localhost -p 5432 -U postgres -d $db -v ON_ERROR_STOP=1 `
    -f data\spatial\recovery\03_verify_restore.sql

backend\.venv\Scripts\python.exe data\spatial\recovery\04_check_eligibility.py
```

Step 4 must print `PASS` and exit 0. `02` must be run from any directory —
it resolves the package with `\ir`, relative to itself.

Expected notices from step 3:

```
restore: population 813 staged, 813 inserted, 0 already present; demand 813 staged, 813 inserted
population coverage: 813 of 813 (demand: 813 of 813)
```

Expected result of step 4: 813 of 814 properties scored, and the facet dropdown
offering `Selangor 271`, `W.P. Kuala Lumpur 234`, `Pulau Pinang 189`,
`Johor 118`.

## Where the values come from

The original database is not required. `install_reduced_spatial.sql` preserves
`fyp.property_geospatial_features.pu_inference_snapshot`, and that snapshot still
carries the original WorldPop R2025A extraction for every property under

```
pu_inference_snapshot -> other_features -> landscan_property_2024_licence_pending
```

with `pop_500m`, `pop_1000m`, `pop_2000m`, `pop_3000m`, the four ring bands, the
1 km density, the district join key and the provenance string. `01` rebuilds the
table from those measurements using only documented identities:

```
pop_ring_0_500m      = block.pop_ring_0_500m
pop_ring_500_1km     = block.pop_ring_500_1000m
pop_ring_1km_3km     = pop_total_3km - pop_total_1km
pop_density_km2      = round(pop_total_1km / pi(), 1)
pop_density_500m_km2 = pop_500m / (pi() * 0.25)
pop_density_3km_km2  = pop_total_3km / (pi() * 9)
```

The outer ring is the **difference of the totals**, not the sum of the two inner
rings — the original table stores the difference, and the two disagree in the
last digit.

Fidelity evidence, all reproducible:

* Eight original rows of `property_population_spatial` survive in
  `~/Documents/SiteWise_Design_Deliverables/database_backups/20261201T073215Z/recoverable.sql`
  (COPY block, same schema lineage). Six of them are properties in this
  catalogue, and the package reproduces **55 of their 56 columns exactly** for
  all six; the 56th is the deliberate omission below.
* The 813 demand-generator vectors in the package are identical to the 14 counts
  already recorded in `fyp.property_inference_features.other_features` for all
  813 properties, and identical to
  `backend/data/final_datasets/SiteWise_Location_Suitability_Dataset.csv`.
* The 237 snapshots that also carry a `worldpop_property_2025` block agree with
  the package's rings on all 237.

## Deliberate omissions

These stay NULL rather than being guessed. None of them affects eligibility or
ranking; the resolver never reads them.

| column(s) | reason |
|---|---|
| six `pop_age_*_1km` bands | the database uses `35_54`/`55_64`/`65plus`, the model uses `35_49`/`50_64`/`65_plus`; different definitions are not equivalents |
| `residential_*` (7 columns) | the database columns were produced by a different method than the model's training values; the model imputes them instead |
| `ambient_population_1km`, `ambient_to_resident_ratio_1km` | LandScan, licence-prohibited for this use |
| `population_raster_coverage_pct` | the snapshot records four per-buffer coverages and the original column's basis cannot be established from the migrated copy |
| `gadm_*`, `pop_total_200m`, `pop_core_share_500m_1km`, `pop_growth_5yr`, POI counts | not part of the persisted extraction |

## Safety properties

* **Additive.** The package only inserts. No `UPDATE`, `DELETE`, `TRUNCATE` or
  DDL against application tables; the only DDL is two session-local temp tables,
  dropped at the end of the merge.
* **Conflict-safe.** Before merging, the package compares every staged row with
  the target on the primary key. If a row already exists with different values it
  raises, names the ids, and the surrounding transaction rolls back — it never
  silently keeps the older row.
* **Idempotent.** `ON CONFLICT DO NOTHING` on the real primary keys; a second run
  inserts 0 and reports `813 already present`.
* **Exact gate.** `02` computes the expected coverage from the target catalogue
  (properties that carry a persisted extraction) and rolls back unless the
  covered count equals it — no hard-coded 813.
* **Rollback.** Everything is in one transaction. To undo after a committed run:

  ```sql
  DELETE FROM fyp_features.property_population_spatial
  WHERE source_record_type = 'SITEWISE_U_PROPERTY'
    AND source_snapshot_id = 'WorldPop_R2025A_v1_MYS_2025'
    AND source_record_id IN (SELECT id FROM fyp.catalogue_properties);
  DELETE FROM demand_gen.features
  WHERE feature_version = 'demand_gen_replay_from_inference_snapshot';
  ```

  Both deletes are scoped to rows this package wrote; rows from any other source
  are untouched.

## Known residual limitation

`EP-02175` (Johor Bahru) remains ineligible after the restore, so Johor reports
118 rather than 119. Its `walk_isochrone_area_10min_km2` is flagged
`walk10_isochrone_zero_or_invalid` and its `worldpop_walk_reachable_10min` is one
of the 55 documented gaps in `backend/ml_reference/training_population_bridge_1849.csv`.
Both are non-imputable, so the live resolver excludes it in the original database
too; this is not caused by the migration and is not fixed by this package.
