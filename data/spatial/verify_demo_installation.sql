-- Read-only verification of the self-contained SiteWise demonstration database.
\set ON_ERROR_STOP on

-- Required schemas and extensions
SELECT s.schema_name, EXISTS(SELECT 1 FROM pg_namespace n WHERE n.nspname=s.schema_name) AS schema_exists
FROM (VALUES ('cp12'),('demand_gen'),('fnb_a'),('fyp'),('fyp_features'),('project1'),('project1_ai'),('public'),('sitewise_analytics')) s(schema_name)
ORDER BY 1;

SELECT extname, extversion FROM pg_extension
WHERE extname IN ('postgis','postgis_raster','postgis_topology','pgrouting') ORDER BY 1;

-- Required application roles
SELECT r.rolname, EXISTS(SELECT 1 FROM pg_roles p WHERE p.rolname=r.rolname) AS role_exists
FROM (VALUES ('p1_cq_publisher'),('p1_ee01_runtime'),('p1_m2_runtime'),('p1ai_audit'),('p1ai_engine'),
             ('p1ai_owner'),('sitewise_e2e'),('anon'),('authenticated'),('service_role'),
             ('p1_schema_reader'),('p1ai_runtime'),('sitewise_ee01_reader'),
             ('sitewise_explanation_reader'),('sitewise_routing_connector')) r(rolname)
ORDER BY 1;

-- Expected demonstration record counts
WITH expected(schema_name, table_name, expected_rows) AS (VALUES
  ('public','users',4),
  ('fyp','rental_properties',8),
  ('fyp','addresses',8),
  ('fyp','property_listing_sources',8),
  ('fyp','property_subject_links',8),
  ('fyp','property_photos',24),
  ('fyp','property_enrichment_category',8),
  ('fyp','property_geospatial_features',8),
  ('demand_gen','subjects',8),
  ('demand_gen','features',8),
  ('sitewise_analytics','subject_features',8),
  ('fyp_features','property_population_spatial',16),
  ('demand_gen','states',33),
  ('public','m2_instrument_versions',2),
  ('public','m2_item_versions',33)
)
SELECT e.schema_name, e.table_name, e.expected_rows,
       CASE WHEN to_regclass(format('%I.%I', e.schema_name, e.table_name)) IS NULL
            THEN NULL
            ELSE (xpath('/row/c/text()', query_to_xml(
                   format('SELECT count(*)::text AS c FROM %I.%I', e.schema_name, e.table_name),
                   false, true, '')))[1]::text::bigint
       END AS actual_rows
FROM expected e
ORDER BY 1,2;

-- Identity mapping safety: only demonstration email domains should be present.
SELECT count(*) AS unexpected_email_domains
FROM public.users
WHERE lower(email) NOT LIKE '%@sitewise.example';

-- Required feature coverage for every demonstration property.
WITH demos AS (
  SELECT catalogue_id FROM fyp.rental_properties
  WHERE catalogue_id IN ('EP-02087','EP-02638','EP-03453','MD-01160',
                         'MD-02123','MD-02817','MD-03758','MD-04816')
)
SELECT d.catalogue_id,
       EXISTS(SELECT 1 FROM fyp_features.property_population_spatial p WHERE p.source_record_id=d.catalogue_id) AS population,
       EXISTS(SELECT 1 FROM demand_gen.features f JOIN fyp.property_subject_links l ON l.subject_id=f.subject_id
              JOIN fyp.rental_properties r ON r.id=l.property_id WHERE r.catalogue_id=d.catalogue_id) AS demand,
       EXISTS(SELECT 1 FROM sitewise_analytics.subject_features f JOIN fyp.property_subject_links l ON l.subject_id=f.subject_id
              JOIN fyp.rental_properties r ON r.id=l.property_id WHERE r.catalogue_id=d.catalogue_id) AS subject_features
FROM demos d ORDER BY 1;

