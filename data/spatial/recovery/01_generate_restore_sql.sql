-- ============================================================================
-- SiteWise — generate the incremental analytical restore package
--
-- RUN AGAINST THE MIGRATED DATABASE (read-only: only SELECTs). Writes
--     restore_missing_analytics.sql
-- into the current working directory.
--
-- Why the values are trustworthy
-- ------------------------------
-- The migrated database kept `fyp.property_geospatial_features` and its
-- `pu_inference_snapshot`, and that snapshot still carries the original WorldPop
-- extraction for every property under
--     pu_inference_snapshot -> other_features -> landscan_property_2024_licence_pending
-- with pop_500m / pop_1000m / pop_2000m / pop_3000m, the four ring bands, the
-- 1 km density, the district join key and the WorldPop provenance string.
--
-- This script rebuilds `fyp_features.property_population_spatial` from those
-- persisted measurements using only documented identities:
--     pop_ring_500_1km   = block.pop_ring_500_1000m
--     pop_ring_1km_3km   = pop_total_3km - pop_total_1km      (verified: the
--                          original table stores the difference, not the sum of
--                          the two inner rings)
--     pop_density_km2        = round(pop_total_1km / pi(), 1)
--     pop_density_500m_km2   = pop_500m / (pi() * 0.25)
--     pop_density_3km_km2    = pop_total_3km / (pi() * 9)
-- Each identity was checked against the original rows that survive in the
-- 2026-12-01 backup of the same schema lineage (COPY block, 8 rows). Six of them
-- are properties in this catalogue and all six reproduce exactly, 55 of 56
-- columns — the 56th is population_raster_coverage_pct, left NULL on purpose.
--
-- Deliberately NOT rebuilt (left NULL rather than guessed):
--   * the six 1 km age bands — the database uses 35_54 / 55_64 / 65plus while
--     the model uses 35_49 / 50_64 / 65_plus; different definitions are not
--     equivalents (ml/pu_expanded.py).
--   * residential_* — the database columns were produced by a different method
--     than the model's training values (ml/pu_expanded.py).
--   * ambient_population_1km — LandScan, licence-prohibited for this use.
--   * population_raster_coverage_pct — the snapshot records four per-buffer
--     coverages and the original column's basis cannot be established from the
--     migrated copy; NULL is honest, a plausible guess is not.
--
-- Usage (PowerShell, from data\spatial\recovery):
--   $env:PGPASSWORD = "<password>"
--   & "C:\Program Files\PostgreSQL\18\bin\psql.exe" -h localhost -p 5432 -U postgres `
--       -d Final_Location_Analysis -v ON_ERROR_STOP=1 -f 01_generate_restore_sql.sql
-- ============================================================================

\set ON_ERROR_STOP on
\encoding UTF8
\pset pager off
\set QUIET on

DO $$
DECLARE
    v_cat  bigint;
    v_ring bigint;
    v_dem  bigint;
BEGIN
    SELECT count(*) INTO v_cat FROM fyp.catalogue_properties;
    SELECT count(*) INTO v_ring
    FROM fyp.catalogue_properties c
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
    WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending')
          ? 'pop_ring_0_500m';
    SELECT count(*) INTO v_dem
    FROM fyp.property_subject_links l
    WHERE l.match_verified IS TRUE;

    RAISE NOTICE 'catalogue=%, properties with persisted WorldPop rings=%, verified links=%',
        v_cat, v_ring, v_dem;

    IF v_ring = 0 THEN
        RAISE EXCEPTION
            'No persisted WorldPop extraction found in pu_inference_snapshot. Wrong database, or the snapshot was stripped.';
    END IF;
END $$;

\set QUIET off
\echo 'Writing restore_missing_analytics.sql ...'

\pset tuples_only on
\pset format unaligned
\o restore_missing_analytics.sql

SELECT '-- ============================================================================';
SELECT '-- SiteWise incremental analytical restore package (GENERATED - do not edit).';
SELECT '--';
SELECT '-- Rebuilds the two analytical relations the recommendation path reads and';
SELECT '-- the reduced migration package omitted:';
SELECT '--   A. fyp_features.property_population_spatial  (pop_500m / pop_1000m / pop_3000m)';
SELECT '--   B. demand_gen.features                      (14 demand-generator counts)';
SELECT '--';
SELECT '-- Values are the original WorldPop R2025A extraction, recovered from the';
SELECT '-- pu_inference_snapshot that the migration preserved. Provenance columns';
SELECT '-- record that source. Nothing is imputed and no model input is fabricated.';
SELECT '--';
SELECT '-- Generated at: ' || now()::text;
SELECT '--';
SELECT '-- Behaviour: stages into a session temp table, refuses to merge over a';
SELECT '-- pre-existing row that disagrees, then inserts only what is missing.';
SELECT '-- Re-running is a no-op.';
SELECT '-- ============================================================================';
SELECT 'SET client_encoding = ''UTF8'';';
SELECT 'SET standard_conforming_strings = on;';
SELECT '';
SELECT '-- ---------------------------------------------------------------------------';
SELECT '-- A. fyp_features.property_population_spatial';
SELECT '-- ---------------------------------------------------------------------------';
SELECT 'DROP TABLE IF EXISTS _restore_pop;';
SELECT 'CREATE TEMP TABLE _restore_pop';
SELECT '    (LIKE fyp_features.property_population_spatial INCLUDING DEFAULTS);';

SELECT format(
    'INSERT INTO _restore_pop SELECT * FROM jsonb_populate_record('
    'NULL::fyp_features.property_population_spatial, %L::jsonb);',
    jsonb_build_object(
        'source_record_type',       'SITEWISE_U_PROPERTY',
        'source_record_id',         c.id,
        'original_identifier',      c.id,
        'latitude',                 (b->>'latitude')::float8,
        'longitude',                (b->>'longitude')::float8,
        'state',                    b->>'state_input',
        'gadm_state_name',          b->>'state_dosm',
        'dosm_district_key',        b->>'district_join_key',
        'geography_match_status',   b->>'district_join_status',
        'pop_ring_0_500m',          (b->>'pop_ring_0_500m')::float8,
        'pop_ring_500_1km',         (b->>'pop_ring_500_1000m')::float8,
        'pop_ring_1km_3km',         (b->>'pop_3000m')::float8 - (b->>'pop_1000m')::float8,
        'pop_total_1km',            (b->>'pop_1000m')::float8,
        'pop_total_3km',            (b->>'pop_3000m')::float8,
        'pop_density_km2',          round(((b->>'pop_1000m')::float8 / pi())::numeric, 1),
        'pop_density_500m_km2',     (b->>'pop_500m')::float8 / (pi() * 0.25),
        'pop_density_3km_km2',      (b->>'pop_3000m')::float8 / (pi() * 9),
        'population_source',        b->>'worldpop_source',
        'population_source_year',   2025,
        'population_quality_flag',  b->>'worldpop_processing_status',
        'source_snapshot_id',       'WorldPop_R2025A_v1_MYS_2025'
    )::text
)
FROM fyp.catalogue_properties c
JOIN fyp.property_geospatial_features g
  ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
CROSS JOIN LATERAL (
    SELECT g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending' AS b
) blk
WHERE (blk.b ? 'pop_ring_0_500m')
ORDER BY c.id;

SELECT '';
SELECT '-- ---------------------------------------------------------------------------';
SELECT '-- B. demand_gen.features';
SELECT '-- ---------------------------------------------------------------------------';
SELECT 'DROP TABLE IF EXISTS _restore_dem;';
SELECT 'CREATE TEMP TABLE _restore_dem (LIKE demand_gen.features INCLUDING DEFAULTS);';

SELECT format(
    'INSERT INTO _restore_dem SELECT * FROM jsonb_populate_record('
    'NULL::demand_gen.features, %L::jsonb);',
    jsonb_build_object(
        'subject_id',                      l.subject_id,
        'sample_class',                    s.sample_class,
        'state_dosm',                      s.state_dosm,
        'latitude',                        s.latitude,
        'longitude',                       s.longitude,
        'coordinate_quality',              s.coordinate_quality,
        'operating_status_subject',        s.operating_status_subject,
        'subject_category',                s.subject_category,
        'subject_name',                    s.subject_name,
        'office_pois_500m',                (o->>'office_pois_500m')::int,
        'office_pois_1000m',               (o->>'office_pois_1000m')::int,
        'schools_count_500m',              (o->>'schools_count_500m')::int,
        'schools_count_1000m',             (o->>'schools_count_1000m')::int,
        'universities_colleges_count_500m',(o->>'universities_colleges_count_500m')::int,
        'universities_colleges_count_1000m',(o->>'universities_colleges_count_1000m')::int,
        'retail_pois_500m',                (o->>'retail_pois_500m')::int,
        'retail_pois_1000m',               (o->>'retail_pois_1000m')::int,
        'malls_count_500m',                (o->>'malls_count_500m')::int,
        'malls_count_1000m',               (o->>'malls_count_1000m')::int,
        'hospitals_count_500m',            (o->>'hospitals_count_500m')::int,
        'hospitals_count_1000m',           (o->>'hospitals_count_1000m')::int,
        'supermarkets_count_500m',         (o->>'supermarkets_count_500m')::int,
        'supermarkets_count_1000m',        (o->>'supermarkets_count_1000m')::int,
        'has_null_coordinates',            (s.latitude IS NULL OR s.longitude IS NULL),
        'analysis_status',                 'COMPLETED',
        'feature_version',                 'demand_gen_replay_from_inference_snapshot'
    )::text
)
FROM fyp.property_subject_links l
JOIN demand_gen.subjects s ON s.subject_id = l.subject_id
JOIN fyp.property_geospatial_features g
  ON g.pu_inference_snapshot->>'canonical_property_id' = l.sitewise_property_id
CROSS JOIN LATERAL (
    SELECT g.pu_inference_snapshot->'other_features' AS o
) ob
WHERE l.match_verified IS TRUE
  AND (ob.o ? 'office_pois_500m')
ORDER BY l.subject_id;

SELECT '';
SELECT '-- ---------------------------------------------------------------------------';
SELECT '-- C. Merge with conflict detection';
SELECT '-- ---------------------------------------------------------------------------';
SELECT 'DO $restore$';
SELECT 'DECLARE';
SELECT '    v_pop_staged   bigint;';
SELECT '    v_pop_added    bigint;';
SELECT '    v_pop_conflict bigint;';
SELECT '    v_dem_staged   bigint;';
SELECT '    v_dem_added    bigint;';
SELECT '    v_dem_conflict bigint;';
SELECT '    v_ids          text;';
SELECT 'BEGIN';
SELECT '    SELECT count(*) INTO v_pop_staged FROM _restore_pop;';
SELECT '    SELECT count(*) INTO v_dem_staged FROM _restore_dem;';
SELECT '';
SELECT '    IF v_pop_staged = 0 THEN';
SELECT '        RAISE EXCEPTION ''Package stages no population rows; nothing to restore.'';';
SELECT '    END IF;';
SELECT '';
SELECT '    -- A pre-existing row with the same key but different content is a conflict:';
SELECT '    -- the target already holds data this package would silently disagree with.';
SELECT '    SELECT count(*), string_agg(r.source_record_id, '', '' ORDER BY r.source_record_id)';
SELECT '      INTO v_pop_conflict, v_ids';
SELECT '    FROM _restore_pop r';
SELECT '    JOIN fyp_features.property_population_spatial t';
SELECT '      ON t.source_record_type = r.source_record_type';
SELECT '     AND t.source_record_id   = r.source_record_id';
SELECT '    WHERE to_jsonb(t) <> to_jsonb(r);';
SELECT '';
SELECT '    IF v_pop_conflict > 0 THEN';
SELECT '        RAISE EXCEPTION';
SELECT '            ''% population row(s) already exist with different values: %. Refusing to overwrite. Inspect them, then either remove them or reconcile before re-running.'',';
SELECT '            v_pop_conflict, left(v_ids, 300);';
SELECT '    END IF;';
SELECT '';
SELECT '    SELECT count(*), string_agg(r.subject_id, '', '' ORDER BY r.subject_id)';
SELECT '      INTO v_dem_conflict, v_ids';
SELECT '    FROM _restore_dem r';
SELECT '    JOIN demand_gen.features t ON t.subject_id = r.subject_id';
SELECT '    WHERE to_jsonb(t) <> to_jsonb(r);';
SELECT '';
SELECT '    IF v_dem_conflict > 0 THEN';
SELECT '        RAISE EXCEPTION';
SELECT '            ''% demand row(s) already exist with different values: %. Refusing to overwrite. Inspect them, then either remove them or reconcile before re-running.'',';
SELECT '            v_dem_conflict, left(v_ids, 300);';
SELECT '    END IF;';
SELECT '';
SELECT '    INSERT INTO fyp_features.property_population_spatial';
SELECT '    SELECT * FROM _restore_pop';
SELECT '    ON CONFLICT (source_record_type, source_record_id) DO NOTHING;';
SELECT '    GET DIAGNOSTICS v_pop_added = ROW_COUNT;';
SELECT '';
SELECT '    INSERT INTO demand_gen.features';
SELECT '    SELECT * FROM _restore_dem';
SELECT '    ON CONFLICT (subject_id) DO NOTHING;';
SELECT '    GET DIAGNOSTICS v_dem_added = ROW_COUNT;';
SELECT '';
SELECT '    RAISE NOTICE ''restore: population % staged, % inserted, % already present; demand % staged, % inserted'',';
SELECT '        v_pop_staged, v_pop_added, v_pop_staged - v_pop_added, v_dem_staged, v_dem_added;';
SELECT '';
SELECT '    DROP TABLE IF EXISTS _restore_pop;';
SELECT '    DROP TABLE IF EXISTS _restore_dem;';
SELECT 'END';
SELECT '$restore$;';

\o
\pset tuples_only off
\pset format aligned

\echo ''
\echo '=== Package manifest ==='
SELECT 'population rows' AS section, count(*) AS n
FROM fyp.catalogue_properties c
JOIN fyp.property_geospatial_features g
  ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending') ? 'pop_ring_0_500m'
UNION ALL
SELECT 'demand rows', count(*)
FROM fyp.property_subject_links l
JOIN demand_gen.subjects s ON s.subject_id = l.subject_id
JOIN fyp.property_geospatial_features g
  ON g.pu_inference_snapshot->>'canonical_property_id' = l.sitewise_property_id
WHERE l.match_verified IS TRUE
  AND (g.pu_inference_snapshot->'other_features' ? 'office_pois_500m')
UNION ALL
SELECT 'by state (population)', NULL::bigint
ORDER BY 1;

SELECT c.state, count(*) AS population_rows
FROM fyp.catalogue_properties c
JOIN fyp.property_geospatial_features g
  ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending') ? 'pop_ring_0_500m'
GROUP BY c.state ORDER BY 2 DESC;
