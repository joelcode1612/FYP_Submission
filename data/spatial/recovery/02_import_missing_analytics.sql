-- ============================================================================
-- SiteWise — apply the incremental analytical restore package
--
-- RUN AGAINST THE MIGRATED DATABASE, after backend/baseline/*.sql and
-- data/spatial/install_reduced_spatial.sql.
--
-- Reads the generated file from this directory:
--     restore_missing_analytics.sql
--
-- Guarantees
--   * one transaction — a failure leaves the target exactly as it was;
--   * additive only — no DDL, no UPDATE, no DELETE, no TRUNCATE;
--   * idempotent — a second run inserts nothing;
--   * conflict-safe — the package itself refuses to merge over a pre-existing
--     row whose values differ, instead of silently keeping the old one;
--   * exact gate — the transaction is rolled back unless every catalogue
--     property that has a persisted WorldPop extraction ends up with all three
--     rings, counted against the target's own catalogue (no hard-coded total).
--
-- Usage (PowerShell, from data\spatial\recovery):
--   $env:PGPASSWORD = "<password>"
--   & "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -p 5432 -U postgres `
--       -d <TARGET_DB> -v ON_ERROR_STOP=1 -f 02_import_missing_analytics.sql
-- ============================================================================

\set ON_ERROR_STOP on
\encoding UTF8
\pset pager off

-- ---------------------------------------------------------------------------
-- Pre-flight: what the target holds now, and what the package must achieve.
-- ---------------------------------------------------------------------------
DO $$
DECLARE
    v_pop  bigint;
    v_dem  bigint;
    v_cat  bigint;
    v_link bigint;
    v_exp  bigint;
BEGIN
    SELECT count(*) INTO v_pop  FROM fyp_features.property_population_spatial;
    SELECT count(*) INTO v_dem  FROM demand_gen.features;
    SELECT count(*) INTO v_cat  FROM fyp.catalogue_properties;
    SELECT count(*) INTO v_link FROM fyp.property_subject_links WHERE match_verified IS TRUE;
    SELECT count(*) INTO v_exp
    FROM fyp.catalogue_properties c
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
    WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending')
          ? 'pop_ring_0_500m';

    RAISE NOTICE 'target before: population=%, demand=%, catalogue=%, verified links=%',
        v_pop, v_dem, v_cat, v_link;
    RAISE NOTICE 'expected population coverage: % properties carry a persisted WorldPop extraction', v_exp;

    IF v_cat = 0 THEN
        RAISE EXCEPTION 'fyp.catalogue_properties is empty: wrong target database.';
    END IF;
    IF v_exp = 0 THEN
        RAISE EXCEPTION
            'No property carries a persisted WorldPop extraction; the package cannot be verified against this catalogue.';
    END IF;
    IF v_link = 0 THEN
        RAISE EXCEPTION 'No verified property_subject_links: restore the subject mapping first.';
    END IF;
    IF v_pop >= v_exp AND v_dem >= v_link THEN
        RAISE NOTICE 'Both relations already look complete; this run will only fill gaps.';
    END IF;
END $$;

-- ---------------------------------------------------------------------------
-- Apply
-- ---------------------------------------------------------------------------
BEGIN;

\ir restore_missing_analytics.sql

-- ---------------------------------------------------------------------------
-- Exact acceptance gate.
--
-- "Covered" means the resolver can actually use the row: one population row per
-- catalogue id, preferring the SITEWISE_U_PROPERTY extract, with
-- pop_ring_0_500m, pop_total_1km and pop_total_3km all present. Those three are
-- the WORLDPOP_EQUIVALENTS of pop_500m / pop_1000m / pop_3000m and are not
-- imputable, so a property without them is excluded from ranking and facets.
--
-- The expected total is computed from the target catalogue, not hard-coded.
-- ---------------------------------------------------------------------------
DO $$
DECLARE
    v_exp_pop   bigint;
    v_cov_pop   bigint;
    v_missing   text;
    v_exp_dem   bigint;
    v_cov_dem   bigint;
BEGIN
    SELECT count(*) INTO v_exp_pop
    FROM fyp.catalogue_properties c
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
    WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending')
          ? 'pop_ring_0_500m';

    WITH ranked AS (
        SELECT p.source_record_id,
               p.pop_ring_0_500m, p.pop_total_1km, p.pop_total_3km,
               row_number() OVER (
                   PARTITION BY p.source_record_id
                   ORDER BY (p.source_record_type <> 'SITEWISE_U_PROPERTY'),
                            p.source_record_type
               ) AS rn
        FROM fyp_features.property_population_spatial p
        WHERE p.source_record_id IN (SELECT id FROM fyp.catalogue_properties)
    ),
    covered AS (
        SELECT source_record_id
        FROM ranked
        WHERE rn = 1
          AND pop_ring_0_500m IS NOT NULL
          AND pop_total_1km  IS NOT NULL
          AND pop_total_3km  IS NOT NULL
    )
    SELECT count(*) INTO v_cov_pop FROM covered;

    SELECT string_agg(c.id, ', ' ORDER BY c.id) INTO v_missing
    FROM fyp.catalogue_properties c
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
    WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending')
          ? 'pop_ring_0_500m'
      AND NOT EXISTS (
            SELECT 1 FROM fyp_features.property_population_spatial p
            WHERE p.source_record_id = c.id
              AND p.pop_ring_0_500m IS NOT NULL
              AND p.pop_total_1km  IS NOT NULL
              AND p.pop_total_3km  IS NOT NULL
      );

    SELECT count(*) INTO v_exp_dem
    FROM fyp.property_subject_links l
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = l.sitewise_property_id
    WHERE l.match_verified IS TRUE
      AND (g.pu_inference_snapshot->'other_features' ? 'office_pois_500m');

    SELECT count(*) INTO v_cov_dem
    FROM demand_gen.features f
    WHERE f.subject_id IN (
        SELECT l.subject_id FROM fyp.property_subject_links l WHERE l.match_verified IS TRUE
    );

    RAISE NOTICE 'population coverage: % of % (demand: % of %)',
        v_cov_pop, v_exp_pop, v_cov_dem, v_exp_dem;

    IF v_cov_pop <> v_exp_pop THEN
        RAISE EXCEPTION
            'Population coverage %/% is not exact. Uncovered ids: %. Rolling back.',
            v_cov_pop, v_exp_pop, left(v_missing, 400);
    END IF;
    IF v_cov_dem < v_exp_dem THEN
        RAISE EXCEPTION
            'Demand coverage %/% is incomplete. Rolling back.', v_cov_dem, v_exp_dem;
    END IF;
END $$;

COMMIT;

ANALYZE fyp_features.property_population_spatial;
ANALYZE demand_gen.features;

\echo ''
\echo 'Restore applied and gated. Next:'
\echo '  03_verify_restore.sql      -- record-level verification (read-only)'
\echo '  04_check_eligibility.py    -- actual resolver check (read-only)'
\echo 'Then restart the API so the per-process ranking cache is rebuilt.'
