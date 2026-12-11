-- ============================================================================
-- SiteWise — verify the restored analytical records (read-only)
--
-- Run against the migrated database after 02_import_missing_analytics.sql.
-- Nothing here writes. Four result sets:
--   A. exact scoped coverage by state
--   B. record-level integrity against the persisted WorldPop extraction
--   C. conflict and orphan audit
--   D. eligibility gate + PASS/FAIL summary
--
-- Set A is the check that matters for the dropdown: a property is only eligible
-- if one population row supplies pop_ring_0_500m, pop_total_1km and
-- pop_total_3km (the WORLDPOP_EQUIVALENTS of pop_500m / pop_1000m / pop_3000m).
-- ============================================================================

\pset pager off
\encoding UTF8

\echo ''
\echo '=== A. Exact scoped coverage by state ==='

WITH expected AS (
    SELECT c.id, c.state
    FROM fyp.catalogue_properties c
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
    WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending')
          ? 'pop_ring_0_500m'
),
ranked AS (
    SELECT p.source_record_id,
           p.pop_ring_0_500m, p.pop_total_1km, p.pop_total_3km,
           row_number() OVER (
               PARTITION BY p.source_record_id
               ORDER BY (p.source_record_type <> 'SITEWISE_U_PROPERTY'), p.source_record_type
           ) AS rn
    FROM fyp_features.property_population_spatial p
    WHERE p.source_record_id IN (SELECT id FROM fyp.catalogue_properties)
),
covered AS (
    SELECT source_record_id FROM ranked
    WHERE rn = 1
      AND pop_ring_0_500m IS NOT NULL
      AND pop_total_1km  IS NOT NULL
      AND pop_total_3km  IS NOT NULL
)
SELECT e.state,
       count(*) AS expected,
       count(cov.source_record_id) AS covered,
       count(*) - count(cov.source_record_id) AS missing
FROM expected e
LEFT JOIN covered cov ON cov.source_record_id = e.id
GROUP BY e.state
ORDER BY expected DESC;

\echo ''
\echo '--- Catalogue properties with no persisted extraction (expected: the one operational listing) ---'

SELECT c.id, c.state, c.property_type
FROM fyp.catalogue_properties c
WHERE NOT EXISTS (
    SELECT 1 FROM fyp.property_geospatial_features g
    WHERE g.pu_inference_snapshot->>'canonical_property_id' = c.id
      AND (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending')
          ? 'pop_ring_0_500m'
)
ORDER BY c.id;

\echo ''
\echo '=== B. Record-level integrity against the persisted WorldPop extraction ==='
\echo '(0 mismatches expected; the stored row must equal the snapshot it was derived from)'

WITH src AS (
    SELECT c.id,
           (b->>'pop_ring_0_500m')::float8                        AS exp_r500,
           (b->>'pop_ring_500_1000m')::float8                     AS exp_r500_1k,
           (b->>'pop_3000m')::float8 - (b->>'pop_1000m')::float8  AS exp_r1k_3k,
           (b->>'pop_1000m')::float8                              AS exp_t1k,
           (b->>'pop_3000m')::float8                              AS exp_t3k,
           b->>'district_join_key'                                AS exp_district,
           b->>'worldpop_source'                                  AS exp_source
    FROM fyp.catalogue_properties c
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
    CROSS JOIN LATERAL (
        SELECT g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending' AS b
    ) blk
    WHERE (blk.b ? 'pop_ring_0_500m')
),
picked AS (
    SELECT DISTINCT ON (p.source_record_id) p.*
    FROM fyp_features.property_population_spatial p
    WHERE p.source_record_id IN (SELECT id FROM fyp.catalogue_properties)
    ORDER BY p.source_record_id,
             (p.source_record_type <> 'SITEWISE_U_PROPERTY'), p.source_record_type
)
SELECT count(*) AS properties_compared,
       count(*) FILTER (
           WHERE p.pop_ring_0_500m IS DISTINCT FROM s.exp_r500
              OR p.pop_ring_500_1km IS DISTINCT FROM s.exp_r500_1k
              OR p.pop_ring_1km_3km IS DISTINCT FROM s.exp_r1k_3k
              OR p.pop_total_1km IS DISTINCT FROM s.exp_t1k
              OR p.pop_total_3km IS DISTINCT FROM s.exp_t3k
              OR p.dosm_district_key IS DISTINCT FROM s.exp_district
              OR p.population_source IS DISTINCT FROM s.exp_source
       ) AS mismatched
FROM src s
LEFT JOIN picked p ON p.source_record_id = s.id;

\echo ''
\echo '=== C. Conflict and orphan audit ==='
\echo '(all four counts must be 0)'

SELECT
    (SELECT count(*) FROM fyp_features.property_population_spatial p
      WHERE NOT EXISTS (SELECT 1 FROM fyp.catalogue_properties c WHERE c.id = p.source_record_id))
        AS population_rows_not_in_catalogue,
    (SELECT count(*) FROM (
        SELECT source_record_id FROM fyp_features.property_population_spatial
        WHERE source_record_id IN (SELECT id FROM fyp.catalogue_properties)
        GROUP BY 1 HAVING count(*) > 1
     ) d) AS ids_with_multiple_extracts,
    (SELECT count(*) FROM demand_gen.features f
      WHERE NOT EXISTS (SELECT 1 FROM demand_gen.subjects s WHERE s.subject_id = f.subject_id))
        AS demand_rows_without_subject,
    (SELECT count(*) FROM fyp.property_subject_links l
      WHERE l.match_verified IS TRUE
        AND NOT EXISTS (SELECT 1 FROM demand_gen.features f WHERE f.subject_id = l.subject_id))
        AS linked_subjects_without_demand_row;

\echo ''
\echo '=== D. Eligibility gate and summary ==='

WITH ranked AS (
    SELECT p.source_record_id,
           p.pop_ring_0_500m, p.pop_total_1km, p.pop_total_3km,
           row_number() OVER (
               PARTITION BY p.source_record_id
               ORDER BY (p.source_record_type <> 'SITEWISE_U_PROPERTY'), p.source_record_type
           ) AS rn
    FROM fyp_features.property_population_spatial p
    WHERE p.source_record_id IN (SELECT id FROM fyp.catalogue_properties)
),
pop AS (
    SELECT source_record_id FROM ranked
    WHERE rn = 1 AND pop_ring_0_500m IS NOT NULL
      AND pop_total_1km IS NOT NULL AND pop_total_3km IS NOT NULL
),
exp AS (
    SELECT count(*) AS n
    FROM fyp.catalogue_properties c
    JOIN fyp.property_geospatial_features g
      ON g.pu_inference_snapshot->>'canonical_property_id' = c.id
    WHERE (g.pu_inference_snapshot->'other_features'->'landscan_property_2024_licence_pending')
          ? 'pop_ring_0_500m'
),
dem AS (SELECT count(*) AS n FROM demand_gen.features),
orph AS (
    SELECT count(*) AS n FROM demand_gen.features f
    WHERE NOT EXISTS (SELECT 1 FROM demand_gen.subjects s WHERE s.subject_id = f.subject_id)
),
district AS (
    SELECT count(*) AS n FROM fyp_features.property_population_spatial p
    WHERE p.source_record_type = 'SITEWISE_U_PROPERTY'
      AND p.geography_match_status = 'MATCHED'
      AND p.dosm_district_key IS NOT NULL
      AND p.source_record_id IN (SELECT id FROM fyp.catalogue_properties)
)
SELECT * FROM (
    SELECT 1 AS ord, 'population coverage is exact' AS check_name,
           exp.n::text AS expected, (SELECT count(*) FROM pop)::text AS actual,
           CASE WHEN (SELECT count(*) FROM pop) = exp.n THEN 'PASS' ELSE 'FAIL' END AS status
    FROM exp
    UNION ALL
    SELECT 2, 'demand rows present', '> 0', dem.n::text,
           CASE WHEN dem.n > 0 THEN 'PASS' ELSE 'FAIL' END FROM dem
    UNION ALL
    SELECT 3, 'demand rows resolve to a subject', '0', orph.n::text,
           CASE WHEN orph.n = 0 THEN 'PASS' ELSE 'FAIL' END FROM orph
    UNION ALL
    SELECT 4, 'district keys available for the evidence panel', '> 0', district.n::text,
           CASE WHEN district.n > 0 THEN 'PASS' ELSE 'FAIL' END FROM district
) t
ORDER BY ord;

\echo ''
\echo 'Set D proves the resolver gate can be satisfied. It does not prove the'
\echo 'resolver agrees: run 04_check_eligibility.py for the actual scores.'
\echo 'Then restart the API and confirm GET /api/v1/recommendations/facets lists'
\echo 'Selangor, W.P. Kuala Lumpur, Pulau Pinang and Johor.'
