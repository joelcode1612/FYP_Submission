-- Generated from verified PostgreSQL 18.4 schema of Final_Location_Analysis.
-- Fresh-install baseline only. No credentials or owner information included.

-- Name: guarded_relations; Type: TABLE; Schema: cp12; Owner: -
--

CREATE TABLE cp12.guarded_relations (
    relation_oid oid NOT NULL
);


--
-- Name: handoff_key; Type: TABLE; Schema: cp12; Owner: -
--

CREATE TABLE cp12.handoff_key (
    singleton boolean DEFAULT true NOT NULL,
    secret bytea NOT NULL,
    CONSTRAINT handoff_key_secret_check CHECK ((octet_length(secret) = 32)),
    CONSTRAINT handoff_key_singleton_check CHECK (singleton)
);


--
-- Name: operations; Type: TABLE; Schema: cp12; Owner: -
--

CREATE TABLE cp12.operations (
    operation_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_id uuid NOT NULL,
    m2_id uuid,
    phase text NOT NULL,
    policy_receipt text NOT NULL,
    created_at timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
    completed_at timestamp with time zone,
    cleanup_xid xid8,
    CONSTRAINT operations_phase_check CHECK ((phase = ANY (ARRAY['PREPARED'::text, 'DSS_REMOVED'::text, 'COMPLETE'::text])))
);


--
-- Name: original_definition; Type: TABLE; Schema: cp12; Owner: -
--

CREATE TABLE cp12.original_definition (
    body text NOT NULL
);


--
-- Name: policy; Type: TABLE; Schema: cp12; Owner: -
--

CREATE TABLE cp12.policy (
    singleton boolean DEFAULT true NOT NULL,
    approved boolean DEFAULT false NOT NULL,
    receipt text,
    external_references_verified boolean DEFAULT false NOT NULL,
    CONSTRAINT policy_singleton_check CHECK (singleton)
);


--
-- Name: target_reviews; Type: TABLE; Schema: cp12; Owner: -
--

CREATE TABLE cp12.target_reviews (
    assessment_id uuid NOT NULL,
    owner_id uuid NOT NULL,
    retention_receipt text NOT NULL,
    external_inventory_receipt text NOT NULL,
    CONSTRAINT target_reviews_external_inventory_receipt_check CHECK ((length(btrim(external_inventory_receipt)) > 0)),
    CONSTRAINT target_reviews_retention_receipt_check CHECK ((length(btrim(retention_receipt)) > 0))
);


--
-- Name: dedup_audit; Type: TABLE; Schema: demand_gen; Owner: -
--

CREATE TABLE demand_gen.dedup_audit (
    canonical_pk text,
    merged_pk text,
    poi_category text,
    rule text,
    distance_m double precision,
    name_canonical text,
    name_merged text
);


--
-- Name: features; Type: TABLE; Schema: demand_gen; Owner: -
--

CREATE TABLE demand_gen.features (
    subject_id text NOT NULL,
    sample_class text,
    state_dosm text,
    latitude double precision,
    longitude double precision,
    coordinate_quality text,
    operating_status_subject text,
    subject_category text,
    subject_name text,
    office_pois_500m integer,
    schools_count_500m integer,
    universities_colleges_count_500m integer,
    retail_pois_500m integer,
    malls_count_500m integer,
    hospitals_count_500m integer,
    supermarkets_count_500m integer,
    office_pois_1000m integer,
    schools_count_1000m integer,
    universities_colleges_count_1000m integer,
    retail_pois_1000m integer,
    malls_count_1000m integer,
    hospitals_count_1000m integer,
    supermarkets_count_1000m integer,
    office_buildings_500m_qa integer,
    office_buildings_1000m_qa integer,
    nearest_office_m numeric(10,1),
    nearest_school_m numeric(10,1),
    nearest_university_college_m numeric(10,1),
    nearest_retail_m numeric(10,1),
    nearest_mall_m numeric(10,1),
    nearest_hospital_m numeric(10,1),
    nearest_supermarket_m numeric(10,1),
    has_null_coordinates boolean,
    source_coverage_status text,
    analysis_status text,
    feature_calculated_at text,
    feature_version text
);


--
-- Name: subject_poi_pairs; Type: TABLE; Schema: demand_gen; Owner: -
--

CREATE TABLE demand_gen.subject_poi_pairs (
    subject_id text,
    sample_class text,
    poi_id text,
    poi_name text,
    poi_category text,
    poi_source text,
    poi_verification_status text,
    poi_state text,
    subject_state text,
    distance_m double precision,
    within_500m boolean,
    within_1000m boolean
);


--
-- Name: candidate_group; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.candidate_group (
    candidate_id bigint NOT NULL,
    group_root bigint NOT NULL
);


--
-- Name: coord_check; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.coord_check (
    outlet_key bigint,
    longitude double precision,
    latitude double precision,
    coordinate_validation_status text,
    address_coordinate_agreement text,
    spatial_district character varying(22),
    spatial_state character varying(15),
    spatial_district_code character varying(11)
);


--
-- Name: district_income; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.district_income (
    state_key text,
    district_key text,
    income_mean numeric(12,2),
    income_median numeric(12,2),
    date date
);


--
-- Name: district_population; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.district_population (
    district_code character varying(11),
    population double precision
);


--
-- Name: district_stats; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.district_stats (
    district_code text NOT NULL,
    district_name text,
    state_name text,
    district_key text,
    state_key text,
    area_km2 numeric,
    district_population double precision,
    population_density_district double precision
);


--
-- Name: dup_pairs; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.dup_pairs (
    a_id bigint,
    b_id bigint,
    dist_m double precision,
    a_name text,
    b_name text,
    pair_class text
);


--
-- Name: duplicate_review; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.duplicate_review (
    review_id bigint NOT NULL,
    incoming_source_name text NOT NULL,
    incoming_record_id text NOT NULL,
    candidate_record_id text,
    decision text NOT NULL,
    evidence text,
    score double precision,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    resolution text,
    resolved_at timestamp with time zone
);


--
-- Name: evidence; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.evidence (
    evidence_id bigint NOT NULL,
    outlet_key bigint NOT NULL,
    source_record_id text,
    provider text NOT NULL,
    provider_class text NOT NULL,
    identity_match_status text DEFAULT 'NOT_CHECKED'::text NOT NULL,
    operating_signal text NOT NULL,
    evidence_reference text NOT NULL,
    evidence_timestamp timestamp with time zone,
    retrieved_at timestamp with time zone DEFAULT now() NOT NULL,
    method text NOT NULL,
    detail jsonb,
    source_licence text,
    usage_class text,
    provenance_version text,
    permitted_for_ml_dataset boolean
);


--
-- Name: extraction_batches; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.extraction_batches (
    batch_id bigint NOT NULL,
    stage text NOT NULL,
    source text NOT NULL,
    region text,
    category text,
    records_in integer,
    records_out integer,
    params jsonb,
    dataset_version text NOT NULL,
    pipeline_version text NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    status text DEFAULT 'open'::text NOT NULL
);


--
-- Name: f_competition_counts; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_competition_counts (
    outlet_key bigint,
    competitor_feature_status text,
    fnb_outlet_count_500m integer,
    fnb_outlet_count_1km integer,
    restaurant_count_500m integer,
    restaurant_count_1km integer,
    cafe_count_500m integer,
    cafe_count_1km integer,
    fast_food_count_500m integer,
    fast_food_count_1km integer,
    nearest_fnb_outlet_distance_m double precision,
    nearest_same_category_distance_m double precision
);


--
-- Name: f_competition_scoped; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_competition_scoped (
    outlet_key bigint,
    competitor_feature_status text,
    all_fnb_count_500m integer,
    all_fnb_count_1km integer,
    direct_competitor_count_500m integer,
    direct_competitor_count_1km integer,
    bakery_pastry_500m integer,
    bakery_pastry_1km integer,
    beverage_tea_coffee_500m integer,
    beverage_tea_coffee_1km integer,
    cafe_500m integer,
    cafe_1km integer,
    fast_food_500m integer,
    fast_food_1km integer,
    food_court_500m integer,
    food_court_1km integer,
    ice_cream_dessert_500m integer,
    ice_cream_dessert_1km integer,
    restaurant_500m integer,
    restaurant_1km integer,
    nearest_fnb_distance_m double precision,
    nearest_same_category_distance_m double precision,
    nearest_direct_competitor_distance_m double precision,
    competitor_category_mix text
);


--
-- Name: f_demand; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_demand (
    outlet_key bigint,
    demand_generator_feature_status text,
    mall_count_1km integer,
    education_facility_count_1km integer,
    healthcare_facility_count_1km integer,
    office_count_1km integer,
    tourist_attraction_count_1km integer
);


--
-- Name: f_demand_extra; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_demand_extra (
    outlet_key bigint,
    mall_count_500m bigint,
    education_facility_count_500m bigint,
    healthcare_facility_count_500m bigint,
    office_count_500m bigint,
    tourist_attraction_count_500m bigint,
    demand_generator_count_500m bigint,
    nearest_demand_generator_distance_m double precision
);


--
-- Name: f_population; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_population (
    outlet_key bigint NOT NULL,
    population_500m double precision,
    population_1km double precision,
    population_reachable_5min double precision,
    population_reachable_10min double precision,
    population_reachable_15min double precision,
    population_feature_status text
);


--
-- Name: f_road_class; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_road_class (
    outlet_key bigint,
    nearest_road_class text,
    nearest_road_m double precision
);


--
-- Name: f_roads; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_roads (
    outlet_key bigint,
    road_accessibility_feature_status text,
    road_length_500m_m double precision,
    road_density_500m_km_per_km2 double precision,
    intersection_count_500m integer,
    distance_to_nearest_major_road_m double precision
);


--
-- Name: f_socioeconomic; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_socioeconomic (
    outlet_key bigint,
    socioeconomic_feature_status text,
    matched_district_code character varying(11),
    population_density_district double precision,
    household_income_district numeric(12,2),
    socioeconomic_reference_year integer,
    income_match_method text
);


--
-- Name: f_transit; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.f_transit (
    outlet_key bigint,
    transit_feature_status text,
    bus_stop_count_500m integer,
    bus_stop_count_1km integer,
    rail_station_count_1km integer,
    nearest_bus_stop_m double precision,
    nearest_rail_station_m double precision,
    distance_to_nearest_bus_stop_walk_m double precision,
    travel_time_to_nearest_bus_stop_walk_min double precision,
    distance_to_nearest_rail_station_walk_m double precision,
    travel_time_to_nearest_rail_station_walk_min double precision,
    walk_route_status text
);


--
-- Name: fnb_outlet_stage; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.fnb_outlet_stage (
    source_name text NOT NULL,
    source_record_id text NOT NULL,
    name text NOT NULL,
    category text NOT NULL,
    category_raw text,
    latitude double precision NOT NULL,
    longitude double precision NOT NULL,
    operating_status text,
    address text,
    postcode text,
    city text,
    phone text,
    website text,
    source_release text NOT NULL,
    source_snapshot_at timestamp with time zone NOT NULL,
    source_updated_at text,
    source_licence text,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL
);


--
-- Name: label_decision_log; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.label_decision_log (
    log_id bigint NOT NULL,
    outlet_key bigint NOT NULL,
    operating_status text,
    pu_label text,
    label_rule_version text NOT NULL,
    reason text,
    evidence_reference text,
    logged_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: net_ends; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.net_ends (
    edge_id bigint,
    pos integer,
    node_id bigint
);


--
-- Name: osm_edit_times; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.osm_edit_times (
    source_record_id text NOT NULL,
    osm_element_type text NOT NULL,
    osm_id bigint NOT NULL,
    osm_last_edit_timestamp timestamp with time zone,
    osm_version integer,
    osm_user text,
    element_present boolean NOT NULL,
    fetched_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: outlet_canonical; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_canonical (
    group_root bigint,
    canonical_candidate_id bigint
);


--
-- Name: outlet_labels; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_labels (
    outlet_key bigint,
    outlet_name text,
    outlet_category text,
    coordinate_validation_status text,
    duplicate_resolution_status text,
    qualifying_n bigint,
    op_recent_n bigint,
    op_match_recent_n bigint,
    closed_provider_n bigint,
    closure_tag_n bigint,
    osm_last_edit_timestamp timestamp with time zone,
    element_present boolean,
    best_provider text,
    best_provider_class text,
    best_identity_match text,
    best_signal text,
    evidence_reference text,
    evidence_timestamp timestamp with time zone,
    best_method text,
    operating_status text,
    source_freshness_status text,
    pu_label text,
    label_reason text,
    label_source text,
    label_verified boolean,
    label_rule_version text,
    review_status text,
    review_reason text,
    exclusion_reason text,
    verification_source text,
    verification_method text,
    verified_at timestamp with time zone,
    data_quality_status text,
    missing_critical_fields text
);


--
-- Name: outlet_labels_v2; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_labels_v2 (
    outlet_key bigint,
    outlet_name text,
    outlet_category text,
    source_primary_tag text,
    duplicate_resolution_status text,
    duplicate_group_size integer,
    latitude double precision,
    longitude double precision,
    coordinate_validation_status text,
    coordinate_precision text,
    spatial_district character varying(22),
    spatial_state character varying(15),
    indep_open_n bigint,
    indep_closed_n bigint,
    indep_temp_n bigint,
    indep_any_n bigint,
    closure_tag_n bigint,
    ov_match_n bigint,
    ov_status text,
    ov_id text,
    ov_dist double precision,
    element_present boolean,
    osm_last_edit timestamp with time zone,
    fnb_classification_label text,
    fnb_classification_evidence text,
    operating_status text,
    operating_status_evidence text,
    pu_label text,
    pu_label_reason text,
    pu_label_confidence text,
    pu_label_source text,
    pu_label_checked_at timestamp with time zone,
    verification_status text,
    verification_reason text,
    label_rule_version text
);


--
-- Name: outlet_members; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_members (
    outlet_key bigint,
    candidate_id bigint,
    source_record_id text,
    src_table text,
    source_name_raw text
);


--
-- Name: outlet_node; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_node (
    outlet_key bigint,
    node_id bigint,
    snap_m double precision
);


--
-- Name: outlet_positive_label; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_positive_label (
    outlet_id text NOT NULL,
    outlet_key bigint,
    label_outcome text NOT NULL,
    label_reason text NOT NULL,
    is_positive boolean NOT NULL,
    reception_provider text,
    reception_provider_class text,
    reception_reference text,
    reception_evidence_timestamp timestamp with time zone,
    brand_provider text,
    brand_provider_class text,
    brand_reference text,
    brand_evidence_timestamp timestamp with time zone,
    as_of timestamp with time zone NOT NULL,
    criteria_version text NOT NULL,
    rule_id text NOT NULL,
    built_at timestamp with time zone NOT NULL,
    CONSTRAINT outlet_positive_label_evidence_check CHECK (((label_outcome <> 'P_CONFIRMED'::text) OR ((reception_evidence_timestamp IS NOT NULL) AND (brand_evidence_timestamp IS NOT NULL)))),
    CONSTRAINT outlet_positive_label_flag_check CHECK ((is_positive = (label_outcome = 'P_CONFIRMED'::text))),
    CONSTRAINT outlet_positive_label_outcome_check CHECK ((label_outcome = ANY (ARRAY['P_CONFIRMED'::text, 'OPERATING_ONLY'::text, 'REQUIRES_REVIEW'::text, 'U'::text, 'CLOSED'::text, 'EXCLUDED'::text])))
);


--
-- Name: outlet_scope; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_scope (
    outlet_key bigint,
    outlet_category text,
    spatial_state character varying(15),
    coordinate_validation_status text,
    operating_status text,
    closed_provider_n bigint,
    closure_tag_n bigint,
    pu_label text,
    main_category text,
    main_category_review_reason text,
    in_main_scope boolean,
    study_region text,
    in_target_region boolean,
    verification_status text,
    scope_version text,
    scoped_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: outlet_source_ids; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_source_ids (
    source_provider text NOT NULL,
    source_object_type text NOT NULL,
    source_record_id text NOT NULL,
    outlet_id text NOT NULL,
    confirmed_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_sw_outlet_source_type CHECK ((((source_provider = 'OSM'::text) AND (source_object_type = ANY (ARRAY['node'::text, 'way'::text, 'relation'::text]))) OR ((source_provider = 'OVERTURE'::text) AND (source_object_type = 'place'::text))))
);


--
-- Name: outlet_verification; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_verification (
    outlet_id text NOT NULL,
    outlet_key bigint,
    verification_status text NOT NULL,
    verification_reason text NOT NULL,
    supporting_provider text,
    supporting_provider_class text,
    supporting_reference text,
    supporting_evidence_timestamp timestamp with time zone,
    as_of timestamp with time zone NOT NULL,
    criteria_version text NOT NULL,
    rule_id text NOT NULL,
    built_at timestamp with time zone NOT NULL,
    CONSTRAINT outlet_verification_status_check CHECK ((verification_status = ANY (ARRAY['OPERATING_VERIFIED'::text, 'CLOSED_VERIFIED'::text, 'OPERATION_STATUS_UNKNOWN'::text, 'LOCATION_REQUIRES_REVIEW'::text, 'CATEGORY_REQUIRES_REVIEW'::text]))),
    CONSTRAINT outlet_verification_support_check CHECK (((verification_status <> ALL (ARRAY['OPERATING_VERIFIED'::text, 'CLOSED_VERIFIED'::text])) OR (supporting_evidence_timestamp IS NOT NULL)))
);


--
-- Name: overture_match; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.overture_match (
    outlet_key bigint NOT NULL,
    overture_id text NOT NULL,
    dist_m double precision NOT NULL,
    name_sim double precision,
    decision text NOT NULL,
    rule text NOT NULL,
    outlet_name text,
    outlet_category text,
    overture_name text,
    overture_brand text,
    overture_category text,
    overture_operating_status text,
    overture_confidence double precision,
    overture_source_dataset text
);


--
-- Name: overture_places; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.overture_places (
    overture_id text NOT NULL,
    name_primary text,
    taxonomy_primary text,
    basic_category text,
    confidence double precision,
    operating_status text,
    longitude double precision,
    latitude double precision,
    fnb_category_normalized text,
    independent_of_osm boolean,
    retrieved_at timestamp with time zone,
    overture_release text,
    overture_licence text,
    in_study_area boolean
);


--
-- Name: prohibited_source_quarantine; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.prohibited_source_quarantine (
    quarantine_id bigint NOT NULL,
    source text NOT NULL,
    artefact text,
    reason text NOT NULL,
    registered_at timestamp with time zone DEFAULT now() NOT NULL,
    dataset_version text NOT NULL
);


--
-- Name: property_geospatial_feature; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.property_geospatial_feature (
    property_id text NOT NULL,
    property_key bigint NOT NULL,
    sample_key text NOT NULL,
    kind text NOT NULL,
    outlet_key bigint,
    study_region character varying(255) NOT NULL,
    main_category text,
    verification_status text,
    competitor_feature_status text NOT NULL,
    fnb_competitor_count_500m integer,
    fnb_competitor_count_1km integer,
    cafe_count_500m integer,
    restaurant_count_500m integer,
    fast_food_count_500m integer,
    bakery_dessert_beverage_count_500m integer,
    nearest_fnb_competitor_distance_m double precision,
    population_500m double precision,
    population_1km double precision,
    population_feature_status text NOT NULL,
    demand_generator_count_500m integer,
    demand_generator_count_1km integer,
    demand_feature_status text NOT NULL,
    bus_stop_count_500m integer,
    rail_station_count_1km integer,
    transit_feature_status text NOT NULL,
    road_length_500m_m double precision,
    road_density_500m_km_per_km2 numeric,
    intersection_count_500m integer,
    nearest_major_road_m double precision,
    road_feature_status text NOT NULL,
    contract_version text NOT NULL,
    computed_at timestamp with time zone NOT NULL,
    CONSTRAINT property_geospatial_feature_id_format CHECK ((property_id = ('PROP-'::text || lpad((property_key)::text, 6, '0'::text)))),
    CONSTRAINT property_geospatial_feature_u_check CHECK (((kind = 'U'::text) AND (outlet_key IS NULL)))
);


--
-- Name: pu_features; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.pu_features (
    sample_key text,
    kind text,
    outlet_key bigint,
    study_region text,
    main_category text,
    verification_status text,
    competitor_feature_status text,
    fnb_competitor_count_500m integer,
    fnb_competitor_count_1km integer,
    cafe_count_500m integer,
    restaurant_count_500m integer,
    fast_food_count_500m integer,
    bakery_dessert_beverage_count_500m integer,
    nearest_fnb_competitor_distance_m double precision,
    population_500m double precision,
    population_1km double precision,
    population_feature_status text,
    demand_generator_count_500m integer,
    demand_generator_count_1km integer,
    demand_feature_status text,
    bus_stop_count_500m integer,
    rail_station_count_1km integer,
    transit_feature_status text,
    road_length_500m_m double precision,
    road_density_500m_km_per_km2 numeric,
    intersection_count_500m integer,
    nearest_major_road_m double precision,
    road_feature_status text,
    contract_version text,
    computed_at timestamp with time zone
);


--
-- Name: refresh_run; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.refresh_run (
    run_id uuid NOT NULL,
    kind text NOT NULL,
    status text NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    metrics jsonb DEFAULT '{}'::jsonb NOT NULL,
    last_error text,
    CONSTRAINT ck_refresh_run_status CHECK ((status = ANY (ARRAY['running'::text, 'success'::text, 'partial'::text, 'failed'::text, 'skipped'::text])))
);


--
-- Name: source_absence; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.source_absence (
    source_name text NOT NULL,
    source_record_id text NOT NULL,
    source_release text NOT NULL,
    observed_at timestamp with time zone DEFAULT now() NOT NULL,
    evidence text DEFAULT 'absent_from_full_snapshot'::text NOT NULL,
    closure_confirmed boolean DEFAULT false NOT NULL
);


--
-- Name: source_snapshot; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.source_snapshot (
    snapshot_id bigint NOT NULL,
    source_name text NOT NULL,
    source_release text NOT NULL,
    source_snapshot_at timestamp with time zone NOT NULL,
    source_licence text,
    checksum text,
    status text DEFAULT 'current'::text NOT NULL,
    records_downloaded integer DEFAULT 0 NOT NULL,
    records_accepted integer DEFAULT 0 NOT NULL,
    records_rejected integer DEFAULT 0 NOT NULL,
    duplicates_detected integer DEFAULT 0 NOT NULL,
    records_inserted integer DEFAULT 0 NOT NULL,
    records_updated integer DEFAULT 0 NOT NULL,
    records_unchanged integer DEFAULT 0 NOT NULL,
    last_error text,
    duration_seconds double precision,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_source_snapshot_status CHECK ((status = ANY (ARRAY['current'::text, 'pending'::text, 'failed'::text, 'superseded'::text])))
);


--
-- Name: stage_runs; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.stage_runs (
    stage text NOT NULL,
    status text NOT NULL,
    detail text,
    counts jsonb,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone
);


--
-- Name: transit_poi_node; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.transit_poi_node (
    poi_id bigint,
    transit_type text,
    node_id bigint,
    snap_m double precision
);


--
-- Name: union_edges; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.union_edges (
    a_id bigint,
    b_id bigint
);


--
-- Name: addresses; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.addresses (
    id bigint NOT NULL,
    address_uuid uuid,
    source_property_id bigint,
    address_line1 character varying(255),
    address_line2 character varying(255),
    district character varying(120),
    city character varying(120),
    state character varying(120),
    postcode character varying(12),
    country_code character varying(4),
    latitude double precision,
    longitude double precision,
    formatted_address text,
    coordinate_status character varying(40),
    review_required boolean DEFAULT false NOT NULL,
    source_url text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    locality character varying(150)
);


--
-- Name: agent_listing_assignment; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.agent_listing_assignment (
    listing_id bigint NOT NULL,
    agent_id integer NOT NULL,
    assigned_by_user_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    workflow_status text DEFAULT 'requested'::text,
    requested_at timestamp with time zone DEFAULT now(),
    responded_at timestamp with time zone,
    inspection_data jsonb DEFAULT '{}'::jsonb,
    inspection_updated_at timestamp with time zone,
    panorama_id uuid,
    panorama_tour_id uuid,
    panorama_job_id text,
    panorama_uploaded_at timestamp with time zone,
    submitted_at timestamp with time zone,
    decline_reason text
);


--
-- Name: ai_explanation; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.ai_explanation (
    explanation_id uuid NOT NULL,
    property_id integer,
    user_id uuid,
    content character varying NOT NULL,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: assessment; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.assessment (
    assessment_id uuid NOT NULL,
    user_id uuid NOT NULL,
    property_id character varying(64) NOT NULL,
    status character varying(20) NOT NULL,
    property_selected_at timestamp without time zone,
    requirements_saved_at timestamp without time zone,
    evidence_reviewed_at timestamp without time zone,
    explanation_reviewed_at timestamp without time zone,
    report_generated_at timestamp without time zone,
    requirements text,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


--
-- Name: capture_frame_images; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.capture_frame_images (
    frame_id uuid NOT NULL,
    image_data bytea NOT NULL,
    checksum_sha256 character varying(64) NOT NULL,
    content_type character varying(80) DEFAULT 'image/jpeg'::character varying NOT NULL,
    size_bytes bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: capture_frame_matches; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.capture_frame_matches (
    session_id uuid NOT NULL,
    target_a integer NOT NULL,
    target_b integer NOT NULL,
    state text NOT NULL,
    inliers integer DEFAULT 0 NOT NULL,
    candidates integer DEFAULT 0 NOT NULL,
    inlier_ratio double precision DEFAULT 0 NOT NULL,
    median_error_px double precision DEFAULT 0 NOT NULL,
    p95_error_px double precision DEFAULT 0 NOT NULL,
    spread_cells integer DEFAULT 0 NOT NULL,
    azimuth_sectors integer DEFAULT 0 NOT NULL,
    confidence double precision DEFAULT 0 NOT NULL,
    reason text,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    relative_rotation jsonb,
    detector character varying(8),
    rotation_disagreement_deg double precision,
    a_checksum_sha256 character varying(64),
    b_checksum_sha256 character varying(64),
    a_geometry_sha256 character varying(64),
    b_geometry_sha256 character varying(64),
    match_config_sha256 character varying(64),
    plan_geometry_sha256 character varying(64),
    CONSTRAINT capture_frame_matches_ordered CHECK ((target_a < target_b))
);


--
-- Name: capture_frames; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.capture_frames (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    target_index integer NOT NULL,
    storage_path text NOT NULL,
    checksum_sha256 text,
    uploaded_at timestamp with time zone DEFAULT now() NOT NULL,
    image_width integer,
    image_height integer,
    capture_pose jsonb,
    captured_at timestamp with time zone,
    upload_status text DEFAULT 'confirmed'::text NOT NULL,
    matching_status text,
    matching_confidence double precision,
    coverage_contribution double precision,
    cloud_sync_status character varying(20),
    cloud_synced_at timestamp with time zone,
    cloud_sync_error character varying(500),
    replaced_at timestamp with time zone,
    cloud_sync_retry_count integer DEFAULT 0 NOT NULL,
    CONSTRAINT capture_frames_image_height_check CHECK (((image_height IS NULL) OR (image_height > 0))),
    CONSTRAINT capture_frames_image_width_check CHECK (((image_width IS NULL) OR (image_width > 0))),
    CONSTRAINT capture_frames_target_index_check CHECK ((target_index >= 0))
);


--
-- Name: capture_retention_runs; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.capture_retention_runs (
    id uuid NOT NULL,
    executed_at timestamp with time zone DEFAULT now() NOT NULL,
    policy jsonb NOT NULL,
    frames_examined integer DEFAULT 0 NOT NULL,
    images_purged integer DEFAULT 0 NOT NULL,
    bytes_freed bigint DEFAULT 0 NOT NULL,
    details jsonb
);


--
-- Name: capture_sessions; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.capture_sessions (
    id uuid NOT NULL,
    property_id text NOT NULL,
    owner_id uuid NOT NULL,
    status text DEFAULT 'capturing'::text NOT NULL,
    expected_frames integer DEFAULT 38 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    capture_mode text DEFAULT 'device_38'::text NOT NULL,
    capture_plan_version text DEFAULT '1'::text NOT NULL,
    plan_geometry jsonb,
    plan_intrinsics jsonb,
    alignment_summary jsonb,
    manifest jsonb,
    selection_state jsonb,
    CONSTRAINT capture_sessions_expected_frames_check CHECK ((expected_frames > 0)),
    CONSTRAINT capture_sessions_status_check CHECK ((status = ANY (ARRAY['capturing'::text, 'pending_upload'::text, 'uploading'::text, 'uploaded'::text, 'processing'::text, 'completed'::text, 'failed'::text, 'cancelled'::text])))
);


--
-- Name: property_photos; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_photos (
    id bigint NOT NULL,
    property_id bigint NOT NULL,
    url text NOT NULL,
    caption character varying(255),
    is_primary boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    local_source_photo_id bigint
);


--
-- Name: district_demographic; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.district_demographic (
    district_id character varying(50) NOT NULL,
    district_name character varying(255) NOT NULL,
    population integer,
    avg_income double precision,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: dosm_flood_impact; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.dosm_flood_impact (
    report_year integer NOT NULL,
    geo_level text NOT NULL,
    state_name text DEFAULT ''::text NOT NULL,
    district_name text DEFAULT ''::text NOT NULL,
    metric text NOT NULL,
    loss_rm_million numeric(16,6) NOT NULL,
    damage_scope text NOT NULL,
    source_url text NOT NULL,
    source_note text NOT NULL,
    imported_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT dosm_flood_impact_check CHECK ((((geo_level = 'national'::text) AND (state_name = ''::text) AND (district_name = ''::text)) OR ((geo_level = 'state'::text) AND (state_name <> ''::text) AND (district_name = ''::text)) OR ((geo_level = 'district'::text) AND (state_name <> ''::text) AND (district_name <> ''::text)))),
    CONSTRAINT dosm_flood_impact_geo_level_check CHECK ((geo_level = ANY (ARRAY['national'::text, 'state'::text, 'district'::text]))),
    CONSTRAINT dosm_flood_impact_loss_rm_million_check CHECK ((loss_rm_million >= (0)::numeric)),
    CONSTRAINT dosm_flood_impact_report_year_check CHECK (((report_year >= 1900) AND (report_year <= 2100)))
);


--
-- Name: entrepreneur_preferences; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.entrepreneur_preferences (
    preference_id uuid NOT NULL,
    user_id uuid NOT NULL,
    preferences character varying,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: favorite_property; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.favorite_property (
    favorite_id uuid NOT NULL,
    user_id uuid NOT NULL,
    property_id text NOT NULL,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: listing_change_audit; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.listing_change_audit (
    audit_id uuid NOT NULL,
    change_request_id uuid,
    listing_id integer NOT NULL,
    action character varying(40) NOT NULL,
    actor_user_id uuid NOT NULL,
    note character varying(2000),
    created_at timestamp with time zone NOT NULL
);


--
-- Name: listing_change_request; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.listing_change_request (
    change_request_id uuid NOT NULL,
    listing_id integer NOT NULL,
    proposed_by uuid NOT NULL,
    changes jsonb NOT NULL,
    status character varying(24) NOT NULL,
    reason character varying(2000),
    reviewed_by uuid,
    review_note character varying(2000),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    CONSTRAINT ck_listing_change_request_status CHECK (((status)::text = ANY ((ARRAY['draft'::character varying, 'pending'::character varying, 'approved'::character varying, 'rejected'::character varying, 'changes_requested'::character varying])::text[])))
);


--
-- Name: ml_explanation_cache; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.ml_explanation_cache (
    cache_key character varying(64) NOT NULL,
    property_id character varying(40) NOT NULL,
    model_name character varying(120) NOT NULL,
    model_version character varying(160),
    artifact_sha256 character varying(64),
    background_sha256 character varying(64),
    method character varying(40) NOT NULL,
    status character varying(16) NOT NULL,
    payload character varying,
    reason character varying,
    attempt_count integer NOT NULL,
    claimed_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: nearby_competitor; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.nearby_competitor (
    competitor_id uuid NOT NULL,
    property_id integer NOT NULL,
    name character varying(255) NOT NULL,
    address character varying,
    distance numeric,
    price_range character varying(50),
    rating numeric,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: notifications; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.notifications (
    id uuid NOT NULL,
    recipient_user_id uuid NOT NULL,
    property_id integer,
    assignment_id integer,
    event_type character varying(80) NOT NULL,
    event_reference uuid NOT NULL,
    title character varying(180) NOT NULL,
    message character varying(2000) NOT NULL,
    rejected_component character varying(40),
    action_type character varying(60) NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    read_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: panorama_jobs; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.panorama_jobs (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    status text DEFAULT 'queued'::text NOT NULL,
    output_storage_path text,
    error_message text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    progress smallint DEFAULT 0 NOT NULL,
    processing_stage text,
    retry_count integer DEFAULT 0 NOT NULL,
    started_at timestamp with time zone,
    completed_at timestamp with time zone,
    claimed_at timestamp with time zone,
    claimed_by text,
    CONSTRAINT panorama_jobs_progress_check CHECK (((progress >= 0) AND (progress <= 100))),
    CONSTRAINT panorama_jobs_status_check CHECK ((status = ANY (ARRAY['queued'::text, 'processing'::text, 'done'::text, 'error'::text])))
);


--
-- Name: panoramas; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.panoramas (
    panorama_id uuid DEFAULT gen_random_uuid() NOT NULL,
    session_id uuid NOT NULL,
    property_id text NOT NULL,
    storage_path text NOT NULL,
    format text DEFAULT 'equirectangular_2_1'::text NOT NULL,
    width integer NOT NULL,
    height integer NOT NULL,
    verification_status text DEFAULT 'pending'::text NOT NULL,
    published_at timestamp with time zone,
    coverage_report jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    reviewed_by uuid,
    reviewed_at timestamp with time zone,
    review_reason text,
    CONSTRAINT panoramas_height_check CHECK ((height > 0)),
    CONSTRAINT panoramas_verification_status_check CHECK ((verification_status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text]))),
    CONSTRAINT panoramas_width_check CHECK ((width > 0))
);


--
-- Name: property_enquiry; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_enquiry (
    enquiry_id bigint NOT NULL,
    property_id bigint NOT NULL,
    enquirer_user_id uuid,
    enquirer_name text NOT NULL,
    enquirer_email text NOT NULL,
    message text NOT NULL,
    status text DEFAULT 'new'::text NOT NULL,
    provider_reply text,
    replied_by uuid,
    replied_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_property_enquiry_status CHECK ((status = ANY (ARRAY['new'::text, 'read'::text, 'replied'::text, 'closed'::text])))
);


--
-- Name: property_enrichment_category; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_enrichment_category (
    property_id bigint NOT NULL,
    category text NOT NULL,
    phase text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    measurement jsonb,
    provenance jsonb,
    coordinate_hash text,
    calculation_version text,
    attempt_count integer DEFAULT 0 NOT NULL,
    started_at timestamp with time zone,
    completed_at timestamp with time zone,
    last_error text,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_pec_category CHECK ((category = ANY (ARRAY['fnb_competitors'::text, 'demand_generators'::text, 'roads_transport'::text, 'parking'::text, 'population'::text, 'age_population'::text, 'expanded64_population'::text, 'expanded64_age'::text, 'expanded64_residential'::text, 'expanded64_demand'::text, 'expanded64_competition'::text, 'expanded64_transit'::text, 'expanded64_network'::text, 'expanded64_parking'::text, 'operational25'::text]))),
    CONSTRAINT ck_pec_phase CHECK ((phase = ANY (ARRAY['postgis'::text, 'population'::text]))),
    CONSTRAINT ck_pec_status CHECK ((status = ANY (ARRAY['pending'::text, 'running'::text, 'current'::text, 'unavailable'::text, 'failed'::text, 'stale'::text])))
);


--
-- Name: property_feature_freshness; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_feature_freshness (
    property_id bigint NOT NULL,
    refresh_status text DEFAULT 'pending'::text NOT NULL,
    calculation_version text,
    features_calculated_at timestamp with time zone,
    last_refresh_attempt_at timestamp with time zone,
    last_successful_refresh_at timestamp with time zone,
    source_release text,
    competitor_source text DEFAULT 'osm'::text NOT NULL,
    last_error text,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_property_freshness_status CHECK ((refresh_status = ANY (ARRAY['current'::text, 'stale'::text, 'pending'::text, 'failed'::text, 'unavailable'::text])))
);


--
-- Name: property_features; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_features (
    id bigint NOT NULL,
    property_id bigint NOT NULL,
    suitable_for text,
    nearby_landmarks text,
    amenities jsonb,
    remarks text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: property_foot_traffic; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_foot_traffic (
    traffic_id uuid NOT NULL,
    property_id integer NOT NULL,
    traffic_level character varying(50),
    estimated_daily_visitors integer,
    peak_traffic_hours character varying(100),
    weekday_vs_weekend character varying(100),
    last_updated timestamp with time zone NOT NULL
);


--
-- Name: property_geospatial_features; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_geospatial_features (
    id bigint NOT NULL,
    property_id bigint NOT NULL,
    population_500m double precision,
    population_1km double precision,
    population_level character varying(20),
    competitor_count_500m integer,
    competitor_count_1km integer,
    demand_generator_count_500m integer,
    demand_generator_count_1km integer,
    accessibility_road_km_1km double precision,
    accessibility_score double precision,
    nearest_major_road_m double precision,
    district_name character varying(120),
    state_name character varying(120),
    income_median numeric(12,2),
    income_mean numeric(12,2),
    market_segment character varying(40),
    overall_location_score double precision,
    last_calculated_at timestamp with time zone DEFAULT now() NOT NULL,
    parking_facilities_500m integer,
    parking_facilities_1km integer,
    nearest_parking_m double precision,
    transit_stops_500m integer,
    transit_stops_1km integer,
    coordinate_hash text,
    enrichment_status text,
    enrichment_provenance jsonb,
    pop_age_0_14_500m double precision,
    pop_age_15_24_500m double precision,
    pop_age_25_34_500m double precision,
    pop_age_35_49_500m double precision,
    pop_age_50_64_500m double precision,
    pop_age_65_plus_500m double precision,
    pop_age_0_14_1km double precision,
    pop_age_15_24_1km double precision,
    pop_age_25_34_1km double precision,
    pop_age_35_49_1km double precision,
    pop_age_50_64_1km double precision,
    pop_age_65_plus_1km double precision,
    share_age_15_34_500m double precision,
    share_age_15_34_1km double precision,
    age_coverage_500m double precision,
    age_coverage_1km double precision,
    age_data_source text,
    age_data_year integer,
    age_data_status text,
    research_snapshot jsonb,
    research_source_subject_id text,
    research_source_imported_at timestamp with time zone,
    research_snapshot_at timestamp with time zone,
    office_pois_500m integer,
    office_pois_1000m integer,
    schools_count_500m integer,
    schools_count_1000m integer,
    universities_colleges_count_500m integer,
    universities_colleges_count_1000m integer,
    retail_pois_500m integer,
    retail_pois_1000m integer,
    malls_count_500m integer,
    malls_count_1000m integer,
    hospitals_count_500m integer,
    hospitals_count_1000m integer,
    supermarkets_count_500m integer,
    supermarkets_count_1000m integer,
    pu_inference_snapshot jsonb,
    expanded64_measurements jsonb
);


--
-- Name: property_listing_sources; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_listing_sources (
    id bigint NOT NULL,
    property_id bigint NOT NULL,
    source_platform text NOT NULL,
    source_listing_id text,
    source_url text,
    source_availability text,
    source_observed_at timestamp with time zone,
    source_checked_at timestamp with time zone,
    usage_rights_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: property_listing_verification; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_listing_verification (
    property_id bigint NOT NULL,
    reviewer_user_id uuid,
    verification_method text,
    evidence_reference text,
    review_notes text,
    reviewed_at timestamp with time zone,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: property_subject_links; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_subject_links (
    property_id bigint NOT NULL,
    subject_id text,
    sitewise_property_id text,
    match_method text,
    match_evidence text,
    match_verified boolean DEFAULT false NOT NULL,
    linked_at timestamp with time zone DEFAULT now() NOT NULL,
    verified_at timestamp with time zone,
    CONSTRAINT verified_link_has_identifier CHECK (((NOT match_verified) OR (subject_id IS NOT NULL) OR (sitewise_property_id IS NOT NULL)))
);


--
-- Name: property_verification; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.property_verification (
    verification_id uuid NOT NULL,
    property_id bigint NOT NULL,
    listing_status character varying(32) NOT NULL,
    ownership_status character varying(32) NOT NULL,
    submitted_by uuid NOT NULL,
    reviewed_by uuid,
    publication_eligible boolean NOT NULL,
    latest_note character varying(2000),
    version integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_property_verification_listing_status CHECK (((listing_status)::text = ANY ((ARRAY['not_submitted'::character varying, 'pending'::character varying, 'under_review'::character varying, 'verified'::character varying, 'rejected'::character varying, 'information_requested'::character varying])::text[]))),
    CONSTRAINT ck_property_verification_ownership_status CHECK (((ownership_status)::text = ANY ((ARRAY['not_submitted'::character varying, 'pending'::character varying, 'under_review'::character varying, 'verified'::character varying, 'rejected'::character varying, 'information_requested'::character varying])::text[])))
);


--
-- Name: provider_verification; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.provider_verification (
    user_id uuid NOT NULL,
    provider_role text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    business_name text NOT NULL,
    contact_phone text NOT NULL,
    registration_no text,
    submission_note text,
    decision_note text,
    submitted_at timestamp with time zone,
    reviewed_at timestamp with time zone,
    reviewed_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_provider_verification_role CHECK ((provider_role = ANY (ARRAY['owner'::text, 'agent'::text]))),
    CONSTRAINT ck_provider_verification_status CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])))
);


--
-- Name: recommendation_result; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.recommendation_result (
    result_id uuid NOT NULL,
    user_id uuid NOT NULL,
    property_id text NOT NULL,
    score numeric(8,5) NOT NULL,
    ranking integer,
    created_at timestamp with time zone NOT NULL,
    batch_id uuid,
    pu_association_score numeric(8,6),
    preference_match_score numeric(8,6),
    scoring_version character varying(64),
    model_name character varying(64),
    payload jsonb,
    shap jsonb
);


--
-- Name: verification_audit; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.verification_audit (
    audit_id uuid NOT NULL,
    property_id bigint NOT NULL,
    verification_id uuid,
    verification_type character varying(16),
    previous_status character varying(32),
    new_status character varying(32),
    action character varying(60) NOT NULL,
    admin_user_id uuid,
    reason character varying(2000),
    created_at timestamp with time zone NOT NULL,
    actor_user_id uuid
);


--
-- Name: verification_document; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.verification_document (
    document_id uuid NOT NULL,
    verification_id uuid NOT NULL,
    property_id bigint NOT NULL,
    verification_type character varying(16) NOT NULL,
    document_type character varying(60) NOT NULL,
    original_filename character varying(255) NOT NULL,
    storage_key text NOT NULL,
    mime_type character varying(100) NOT NULL,
    file_size integer NOT NULL,
    uploaded_by uuid NOT NULL,
    uploaded_at timestamp without time zone NOT NULL,
    status character varying(20) NOT NULL,
    CONSTRAINT ck_verification_document_type CHECK (((verification_type)::text = ANY ((ARRAY['listing'::character varying, 'ownership'::character varying])::text[])))
);


--
-- Name: virtual_tour; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.virtual_tour (
    tour_id uuid NOT NULL,
    property_id integer NOT NULL,
    url character varying NOT NULL,
    status character varying(50) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: a_family; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.a_family (
    source_record_id text,
    nearest_bus_stop_walk_m numeric,
    nearest_bus_stop_walk_min numeric,
    nearest_rail_station_walk_m numeric,
    nearest_rail_station_walk_min numeric,
    nearest_transit_walk_m numeric,
    nearest_transit_walk_min numeric,
    bus_stops_500m_walk integer,
    bus_stops_1km_walk integer,
    rail_stations_1km_walk integer,
    transit_stops_500m_walk integer,
    transit_stops_1km_walk integer,
    nearest_transit_mode text,
    nearest_transit_name text
);


--
-- Name: a_family2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.a_family2 (
    source_record_id text,
    state text,
    snap_m double precision,
    comp_nodes integer,
    nearest_bus_stop_walk_m numeric,
    nearest_bus_stop_walk_min numeric,
    nearest_rail_station_walk_m numeric,
    nearest_rail_station_walk_min numeric,
    nearest_transit_walk_m numeric,
    nearest_transit_walk_min numeric,
    bus_stops_500m_walk integer,
    bus_stops_1km_walk integer,
    rail_stations_1km_walk integer,
    transit_stops_500m_walk integer,
    transit_stops_1km_walk integer,
    nearest_transit_mode text,
    nearest_transit_name text
);


--
-- Name: a_family_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.a_family_v2 (
    source_record_id text,
    state text,
    snap_m double precision,
    comp_nodes bigint,
    nearest_bus_stop_walk_m numeric,
    nearest_bus_stop_walk_min numeric,
    nearest_rail_station_walk_m numeric,
    nearest_rail_station_walk_min numeric,
    nearest_transit_walk_m numeric,
    nearest_transit_walk_min numeric,
    bus_stops_500m_walk integer,
    bus_stops_1km_walk integer,
    rail_stations_1km_walk integer,
    transit_stops_500m_walk integer,
    transit_stops_1km_walk integer,
    nearest_transit_mode text,
    nearest_transit_name text
);


--
-- Name: b_family; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.b_family (
    source_record_id text,
    weekday_transit_routes_500m_walk integer,
    weekday_transit_routes_1km_walk integer,
    weekday_departures_500m_walk_am integer,
    weekday_departures_500m_walk_pm integer,
    weekend_departures_500m_walk_am integer,
    nearest_stop_weekday_departures_am integer,
    nearest_stop_weekday_departures_pm integer,
    nearest_stop_median_headway_am_min numeric,
    transit_service_span_weekday_h numeric,
    transit_modes_reachable_500m integer
);


--
-- Name: b_family_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.b_family_v2 (
    source_record_id text,
    weekday_transit_routes_500m_walk integer,
    weekday_transit_routes_1km_walk integer,
    weekday_departures_500m_walk_am integer,
    weekday_departures_500m_walk_pm integer,
    weekend_departures_500m_walk_am integer,
    nearest_stop_weekday_departures_am integer,
    nearest_stop_weekday_departures_pm integer,
    nearest_stop_median_headway_am_min numeric,
    transit_service_span_weekday_h numeric,
    transit_modes_reachable_500m integer
);


--
-- Name: building_support; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.building_support (
    source_record_type text NOT NULL,
    source_record_id text NOT NULL,
    open_buildings_count_500m bigint,
    open_buildings_count_1km bigint,
    building_footprint_area_500m_m2 double precision,
    building_footprint_area_1km_m2 double precision,
    open_buildings_mean_confidence_500m double precision,
    open_buildings_mean_confidence_1km double precision
);


--
-- Name: c_intersections; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.c_intersections (
    source_record_id text,
    road_intersection_count_500m integer
);


--
-- Name: c_intersections_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.c_intersections_v2 (
    source_record_id text,
    road_intersection_count_500m integer
);


--
-- Name: comp_size; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.comp_size (
    component bigint,
    n_nodes integer
);


--
-- Name: e_ped_junctions; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.e_ped_junctions (
    source_record_id text,
    ped_junctions_500 integer
);


--
-- Name: e_ped_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.e_ped_v2 (
    source_record_id text,
    ped_junctions_500 integer
);


--
-- Name: gtfs_active_services; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_active_services (
    feed text,
    service_id text,
    daytype text,
    ref_date date
);


--
-- Name: gtfs_active_trips; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_active_trips (
    trip_uid text,
    route_uid text,
    feed text,
    daytype text
);


--
-- Name: gtfs_calendar; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_calendar (
    feed text,
    service_id text,
    mon text,
    tue text,
    wed text,
    thu text,
    fri text,
    sat text,
    sun text,
    start text,
    "end" text
);


--
-- Name: gtfs_calendar_dates; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_calendar_dates (
    feed text,
    service_id text,
    date text,
    ex text
);


--
-- Name: gtfs_dep; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_dep (
    stop_uid text,
    trip_uid text,
    daytype text,
    route_uid text,
    dep_s integer
);


--
-- Name: gtfs_routes; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_routes (
    feed text,
    route_uid text NOT NULL,
    route_id text,
    short text,
    long text,
    type text
);


--
-- Name: gtfs_stop_routes; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_stop_routes (
    stop_uid text,
    route_uid text,
    feed text
);


--
-- Name: gtfs_stop_times; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_stop_times (
    feed text,
    trip_uid text,
    stop_uid text,
    dep text,
    seq integer
);


--
-- Name: gtfs_trips; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_trips (
    feed text,
    trip_uid text NOT NULL,
    trip_id text,
    route_uid text,
    service_id text
);


--
-- Name: iso_pop; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.iso_pop (
    source_record_id text,
    wp10 double precision,
    wp15 double precision,
    ls10 double precision
);


--
-- Name: iso_pop_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.iso_pop_v2 (
    source_record_id text,
    wp10 double precision,
    wp15 double precision,
    ls10 double precision
);


--
-- Name: landscan_fix_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.landscan_fix_v2 (
    source_record_id text,
    ls10 double precision
);


--
-- Name: nearest_ext_routes_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.nearest_ext_routes_v2 (
    source_record_id text,
    mode text,
    name text,
    agg_cost double precision
);


--
-- Name: node_cost; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.node_cost (
    source_record_id text,
    node bigint,
    cost double precision
);


--
-- Name: osm_transit_density_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.osm_transit_density_v2 (
    source_record_id text,
    stops_500 integer,
    stops_1000 integer
);


--
-- Name: ped_deg; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.ped_deg (
    node bigint,
    deg integer
);


--
-- Name: pilot3_reach; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pilot3_reach (
    seq bigint,
    depth bigint,
    start_vid bigint,
    pred bigint,
    node bigint,
    edge bigint,
    cost double precision,
    agg_cost double precision
);


--
-- Name: pilot4_reach; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pilot4_reach (
    seq bigint,
    depth bigint,
    start_vid bigint,
    pred bigint,
    node bigint,
    edge bigint,
    cost double precision,
    agg_cost double precision
);


--
-- Name: pilot_reach; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pilot_reach (
    seq bigint,
    depth bigint,
    start_vid bigint,
    pred bigint,
    node bigint,
    edge bigint,
    cost double precision,
    agg_cost double precision
);


--
-- Name: pos_building; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pos_building (
    record_id text,
    area_in_meters double precision,
    confidence double precision
);


--
-- Name: prop_comp; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_comp (
    source_record_id text,
    component bigint,
    n integer
);


--
-- Name: prop_reach; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_reach (
    seq bigint,
    depth bigint,
    start_vid bigint,
    pred bigint,
    node bigint,
    edge bigint,
    cost double precision,
    agg_cost double precision
);


--
-- Name: prop_reach2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_reach2 (
    seq bigint,
    depth bigint,
    start_vid bigint,
    pred bigint,
    node bigint,
    edge bigint,
    cost double precision,
    agg_cost double precision
);


--
-- Name: prop_stop; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_stop (
    source_record_id text,
    stop_uid text,
    walk_m double precision
);


--
-- Name: property_population_spatial; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.property_population_spatial (
    source_record_type text NOT NULL,
    source_record_id text NOT NULL,
    original_identifier text,
    latitude double precision,
    longitude double precision,
    state text,
    gadm_state_code text,
    gadm_state_name text,
    gadm_admin2_code text,
    gadm_admin2_name text,
    dosm_district_key text,
    geography_match_status text,
    pop_ring_0_500m double precision,
    pop_ring_500_1km double precision,
    pop_ring_1km_3km double precision,
    pop_total_200m double precision,
    pop_total_1km double precision,
    pop_total_3km double precision,
    pop_density_km2 double precision,
    pop_density_500m_km2 double precision,
    pop_density_3km_km2 double precision,
    pop_core_share_500m_1km double precision,
    pop_growth_5yr double precision,
    ambient_population_1km double precision,
    ambient_to_resident_ratio_1km double precision,
    pop_age_0_14_1km double precision,
    pop_age_15_24_1km double precision,
    pop_age_25_34_1km double precision,
    pop_age_35_54_1km double precision,
    pop_age_55_64_1km double precision,
    pop_age_65plus_1km double precision,
    pct_age_20_34_1km double precision,
    pct_age_15_64_1km double precision,
    pct_age_18_35 double precision,
    residential_building_count_500m integer,
    residential_building_count_1km integer,
    residential_building_density_500m double precision,
    residential_floor_area_500m_m2 double precision,
    residential_landuse_share_500m_pct double precision,
    estimated_households_1km double precision,
    office_floor_area_500m_m2 double precision,
    schools_count_1km integer,
    malls_count_1km integer,
    dist_nearest_mall_m double precision,
    universities_count_1km integer,
    hospitals_count_1km integer,
    office_poi_count_500m integer,
    workplace_poi_density_1km double precision,
    population_source text,
    population_source_year integer,
    landscan_source_year integer,
    population_raster_coverage_pct double precision,
    population_quality_flag text,
    local_age_raster_status text,
    building_use_quality_flag text,
    source_snapshot_id text
);


--
-- Name: road_deg; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.road_deg (
    node bigint,
    deg integer
);


--
-- Name: road_metrics; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.road_metrics (
    source_record_id text,
    road_m_500 double precision,
    road_m_1000 double precision,
    major_m_1000 double precision,
    walk_m_500 double precision,
    walk_m_1000 double precision,
    nearest_major_m double precision
);


--
-- Name: road_metrics_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.road_metrics_v2 (
    source_record_id text,
    road_m_500 numeric,
    road_m_1000 numeric,
    major_m_1000 numeric,
    walk_m_500 numeric,
    walk_m_1000 numeric,
    nearest_major_m numeric
);


--
-- Name: stop_facility; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.stop_facility (
    source_record_id text,
    f_lat numeric,
    f_lon numeric,
    cat text,
    walk_m double precision,
    walk_min double precision,
    mode text,
    name text
);


--
-- Name: stop_facility2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.stop_facility2 (
    source_record_id text,
    f_lat numeric,
    f_lon numeric,
    cat text,
    walk_m double precision,
    walk_min double precision,
    mode text,
    name text
);


--
-- Name: transit_density; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.transit_density (
    source_record_id text,
    stops_500 bigint,
    stops_1000 bigint,
    rail_500 bigint,
    rail_1000 bigint
);


--
-- Name: transit_density_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.transit_density_v2 (
    source_record_id text,
    stops_500 bigint,
    stops_1000 bigint,
    rail_500 bigint,
    rail_1000 bigint
);


--
-- Name: walk_deg; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.walk_deg (
    node_id bigint,
    deg integer
);


--
-- Name: walk_stop_pairs; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.walk_stop_pairs (
    source_record_id text,
    stop_uid text,
    mode text,
    name text,
    f_lat numeric,
    f_lon numeric,
    walk_m double precision,
    walk_min double precision
);


--
-- Name: walk_stop_pairs2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.walk_stop_pairs2 (
    source_record_id text,
    stop_uid text,
    mode text,
    name text,
    f_lat numeric,
    f_lon numeric,
    walk_m double precision,
    walk_min double precision
);


--
-- Name: walk_stop_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.walk_stop_v2 (
    source_record_id text,
    stop_uid text,
    mode text,
    name text,
    f_lat double precision,
    f_lon double precision,
    walk_m double precision,
    walk_s double precision
);


--
-- Name: we_components; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.we_components (
    seq bigint,
    component bigint,
    node bigint
);


--
-- Name: worldpop_fix_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.worldpop_fix_v2 (
    source_record_id text,
    wp10 double precision,
    wp15 double precision
);


--
-- Name: building_density; Type: TABLE; Schema: mrf_2026_11_06; Owner: -
--

CREATE TABLE mrf_2026_11_06.building_density (
    subject_id text NOT NULL,
    sample_class text,
    state_dosm text,
    latitude double precision,
    longitude double precision,
    density_500m numeric,
    density_1000m numeric,
    building_count_500m integer,
    building_count_1000m integer,
    building_footprint_area_500m_m2 numeric,
    building_footprint_area_1000m_m2 numeric,
    buffer_area_500m_m2 numeric,
    buffer_area_1000m_m2 numeric,
    osm_footprints_1000m integer,
    open_buildings_footprints_1000m integer,
    naive_sum_area_1000m_m2 numeric,
    double_count_correction_1000m numeric,
    open_buildings_mean_confidence_1000m numeric,
    building_source text,
    building_coverage_status text,
    probe_footprints_2km integer,
    geometry_repaired boolean,
    computed_at_utc text,
    method text
);


--
-- Name: building_density_prior_comparison; Type: TABLE; Schema: mrf_2026_11_06; Owner: -
--

CREATE TABLE mrf_2026_11_06.building_density_prior_comparison (
    subject_id text NOT NULL,
    prior_count_500m integer,
    prior_count_1km integer,
    prior_area_500m_m2 numeric,
    prior_area_1km_m2 numeric,
    prior_mean_confidence_500m numeric,
    prior_density_500m numeric,
    prior_density_1km numeric,
    new_density_500m numeric,
    new_density_1km numeric,
    prior_area_1km_were_sum_or_union text
);


--
-- Name: gtfs_service_check; Type: TABLE; Schema: mrf_2026_11_06; Owner: -
--

CREATE TABLE mrf_2026_11_06.gtfs_service_check (
    feed text NOT NULL,
    services_active_reference_week integer,
    calendar_rows integer,
    calendar_dates_rows integer,
    cached_sha256 text,
    fresh_sha256 text,
    changed_since_cache boolean,
    cached_bytes bigint,
    fresh_bytes bigint,
    fetched_at_utc text,
    files_present text[]
);


--
-- Name: transportation_recovery; Type: TABLE; Schema: mrf_2026_11_06; Owner: -
--

CREATE TABLE mrf_2026_11_06.transportation_recovery (
    subject_id text NOT NULL,
    sample_class text NOT NULL,
    column_name text NOT NULL,
    csv_original text,
    recovered_value text,
    source_table text,
    status text NOT NULL,
    notes text
);


--
-- Name: walk_reverification; Type: TABLE; Schema: mrf_2026_11_06; Owner: -
--

CREATE TABLE mrf_2026_11_06.walk_reverification (
    subject_id text NOT NULL,
    sample_class text,
    reason text NOT NULL,
    snap_source text,
    start_node bigint,
    snap_m double precision,
    comp_nodes bigint,
    reach_nodes bigint,
    prod_bus500 integer,
    prod_bus1k integer,
    prod_rail1k integer,
    prod_tr500 integer,
    prod_tr1k integer,
    new_bus500 integer,
    new_bus1k integer,
    new_rail1k integer,
    new_tr500 integer,
    new_tr1k integer,
    new_nearest_bus_m double precision,
    new_nearest_rail_m double precision,
    new_nearest_transit_m double precision,
    gtfs_stops_within_1km_straight integer,
    gtfs_bus_stops_within_1km_straight integer,
    verdict text NOT NULL,
    notes text
);


--
-- Name: agg; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.agg (
    id text NOT NULL,
    cls text NOT NULL,
    radius integer NOT NULL,
    n_int integer,
    n_ctd integer,
    n_poly integer,
    n_node integer,
    n_levels integer,
    floor_int double precision,
    floor_ctd double precision,
    floor_wt double precision,
    fp_int double precision
);


--
-- Name: district; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.district (
    id text NOT NULL,
    district_code character varying(11),
    district_name character varying(22),
    state_name character varying(15)
);


--
-- Name: pop_disc; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.pop_disc (
    id text NOT NULL,
    r integer NOT NULL,
    pop_exact double precision,
    pop_core double precision,
    pop_touch double precision,
    n_px integer
);


--
-- Name: in_study; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.in_study (
    osm_id bigint
);


--
-- Name: node_dupes; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.node_dupes (
    osm_id bigint
);


--
-- Name: pairs; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.pairs (
    id text,
    osm_id bigint,
    src text,
    in_res boolean,
    in_off boolean,
    in_com boolean,
    in_sch boolean,
    in_uni boolean,
    fp_m2 double precision,
    floor_m2 double precision,
    levels_known integer,
    floor_ok double precision,
    fp_ok double precision,
    a300 double precision,
    a500 double precision,
    a1000 double precision,
    a3000 double precision,
    c300 boolean,
    c500 boolean,
    c1000 boolean,
    c3000 boolean
);


--
-- Name: recheck_1000; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE UNLOGGED TABLE popfeat.recheck_1000 (
    id text,
    indep double precision
);


--
-- Name: recheck_3000; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE UNLOGGED TABLE popfeat.recheck_3000 (
    id text,
    indep double precision
);


--
-- Name: recheck_500; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE UNLOGGED TABLE popfeat.recheck_500 (
    id text,
    indep double precision
);


--
-- Name: rd_schema_migrations; Type: TABLE; Schema: project1; Owner: -
--

CREATE TABLE project1.rd_schema_migrations (
    version text NOT NULL,
    migration_sha256 character varying(64) NOT NULL,
    receipt text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: routing_design_candidates; Type: TABLE; Schema: project1; Owner: -
--

CREATE TABLE project1.routing_design_candidates (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    call_id text NOT NULL,
    configuration_id text NOT NULL,
    candidate_id text NOT NULL,
    contract_version text NOT NULL,
    prompt_version text NOT NULL,
    prompt_fingerprint text NOT NULL,
    context_digest text NOT NULL,
    request_sha256 text NOT NULL,
    source text DEFAULT 'CLOUD_PROVIDER'::text NOT NULL,
    answer_origin text DEFAULT 'CLOUD_PROVIDER'::text NOT NULL,
    assessment_id uuid,
    assessment_revision integer,
    business_context_id text,
    objective_id text,
    question_id text,
    question_version text,
    decision text NOT NULL,
    payload jsonb NOT NULL,
    conditions jsonb DEFAULT '[]'::jsonb NOT NULL,
    logical_operator text DEFAULT 'ALL'::text NOT NULL,
    routing_effects jsonb DEFAULT '[]'::jsonb NOT NULL,
    presentation jsonb DEFAULT '{}'::jsonb NOT NULL,
    rule_fingerprint character varying(64) NOT NULL,
    validation_findings jsonb DEFAULT '[]'::jsonb NOT NULL,
    semantic_state text DEFAULT 'UNRESOLVED'::text NOT NULL,
    reference_rule_id text,
    reference_outcome text,
    reference_match boolean,
    status text DEFAULT 'CANDIDATE'::text NOT NULL,
    owner_review_required boolean DEFAULT true NOT NULL,
    scientifically_reviewed boolean DEFAULT false NOT NULL,
    reviewed_by text,
    reviewed_at timestamp with time zone,
    review_receipt text,
    adopted_by text,
    adopted_at timestamp with time zone,
    adoption_receipt text,
    publication_state text DEFAULT 'DISABLED'::text NOT NULL,
    fielding_state text DEFAULT 'DISABLED'::text NOT NULL,
    pretest_evidence jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT rd_candidates_abstain_not_adoptable_chk CHECK (((decision <> 'ABSTAIN_NEEDS_REVIEW'::text) OR (status <> 'ADOPTED'::text))),
    CONSTRAINT rd_candidates_adoption_binding_chk CHECK (((status <> 'ADOPTED'::text) OR ((assessment_id IS NOT NULL) AND (assessment_revision IS NOT NULL) AND (business_context_id IS NOT NULL) AND (objective_id IS NOT NULL) AND (question_id IS NOT NULL) AND (question_version IS NOT NULL)))),
    CONSTRAINT rd_candidates_adoption_evidence_chk CHECK ((((status <> 'ADOPTED'::text) AND (adopted_by IS NULL) AND (adopted_at IS NULL) AND (adoption_receipt IS NULL)) OR ((status = ANY (ARRAY['ADOPTED'::text, 'SUPERSEDED'::text, 'WITHDRAWN'::text, 'STALE'::text])) AND (adopted_by IS NOT NULL) AND (adopted_at IS NOT NULL) AND (adoption_receipt IS NOT NULL) AND (length(btrim(adoption_receipt)) >= 8)))),
    CONSTRAINT rd_candidates_decision_chk CHECK ((decision = ANY (ARRAY['PROPOSE'::text, 'ABSTAIN_NEEDS_REVIEW'::text]))),
    CONSTRAINT rd_candidates_fielding_disabled_chk CHECK ((fielding_state = 'DISABLED'::text)),
    CONSTRAINT rd_candidates_fingerprint_chk CHECK (((rule_fingerprint)::text ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT rd_candidates_publication_disabled_chk CHECK ((publication_state = 'DISABLED'::text)),
    CONSTRAINT rd_candidates_review_evidence_chk CHECK (((status <> ALL (ARRAY['UNDER_REVIEW'::text, 'ADOPTED'::text, 'REJECTED'::text])) OR ((reviewed_by IS NOT NULL) AND (reviewed_at IS NOT NULL) AND (review_receipt IS NOT NULL)))),
    CONSTRAINT rd_candidates_semantic_state_chk CHECK ((semantic_state = ANY (ARRAY['VALID'::text, 'UNRESOLVED'::text, 'INVALID'::text]))),
    CONSTRAINT rd_candidates_semantics_resolved_to_adopt_chk CHECK (((status <> 'ADOPTED'::text) OR (semantic_state = 'VALID'::text))),
    CONSTRAINT rd_candidates_status_chk CHECK ((status = ANY (ARRAY['CANDIDATE'::text, 'UNDER_REVIEW'::text, 'ADOPTED'::text, 'REJECTED'::text, 'WITHDRAWN'::text, 'SUPERSEDED'::text, 'STALE'::text])))
);


--
-- Name: routing_design_events; Type: TABLE; Schema: project1; Owner: -
--

CREATE TABLE project1.routing_design_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    candidate_id uuid NOT NULL,
    from_status text,
    to_status text NOT NULL,
    actor text NOT NULL,
    receipt text NOT NULL,
    detail jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT rd_events_from_status_chk CHECK (((from_status IS NULL) OR (from_status = ANY (ARRAY['CANDIDATE'::text, 'UNDER_REVIEW'::text, 'ADOPTED'::text, 'REJECTED'::text, 'WITHDRAWN'::text, 'SUPERSEDED'::text, 'STALE'::text])))),
    CONSTRAINT rd_events_to_status_chk CHECK ((to_status = ANY (ARRAY['CANDIDATE'::text, 'UNDER_REVIEW'::text, 'ADOPTED'::text, 'REJECTED'::text, 'WITHDRAWN'::text, 'SUPERSEDED'::text, 'STALE'::text])))
);


--
-- Name: routing_design_rules; Type: TABLE; Schema: project1; Owner: -
--

CREATE TABLE project1.routing_design_rules (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    candidate_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    business_context_id text NOT NULL,
    objective_id text NOT NULL,
    question_id text NOT NULL,
    question_version text NOT NULL,
    stimulus_versions jsonb DEFAULT '{}'::jsonb NOT NULL,
    conditions jsonb NOT NULL,
    logical_operator text NOT NULL,
    effect text NOT NULL,
    measurement_implications text DEFAULT ''::text NOT NULL,
    binding_fingerprint character varying(64) NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    adopted_by text NOT NULL,
    adopted_at timestamp with time zone DEFAULT now() NOT NULL,
    adoption_receipt text NOT NULL,
    is_test_only boolean DEFAULT false NOT NULL,
    superseded_by uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT rd_rules_effect_chk CHECK ((effect = ANY (ARRAY['ADMIT'::text, 'WITHHOLD'::text]))),
    CONSTRAINT rd_rules_fingerprint_chk CHECK (((binding_fingerprint)::text ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT rd_rules_receipt_chk CHECK ((length(btrim(adoption_receipt)) >= 8)),
    CONSTRAINT rd_rules_status_chk CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'SUPERSEDED'::text, 'WITHDRAWN'::text, 'STALE'::text]))),
    CONSTRAINT rd_rules_superseded_chk CHECK (((status = 'SUPERSEDED'::text) = (superseded_by IS NOT NULL))),
    CONSTRAINT rd_rules_test_only_marker_chk CHECK ((is_test_only = (adoption_receipt ~~ 'TESTONLY-%'::text)))
);


--
-- Name: attempt_receipts; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.attempt_receipts (
    run_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    attempt_no integer NOT NULL,
    outcome text NOT NULL,
    output_digest text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    model_returned text,
    provider_response_status integer,
    CONSTRAINT attempt_receipts_outcome_check CHECK ((outcome = ANY (ARRAY['returned'::text, 'rejected'::text, 'unknown_outcome'::text]))),
    CONSTRAINT attempt_receipts_output_digest_check CHECK ((output_digest ~ '^[a-f0-9]{64}$'::text))
);

ALTER TABLE ONLY project1_ai.attempt_receipts FORCE ROW LEVEL SECURITY;


--
-- Name: attempts; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.attempts (
    run_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    attempt_no integer NOT NULL,
    stage text NOT NULL,
    prompt_version text NOT NULL,
    prompt_hash text NOT NULL,
    request_hash text NOT NULL,
    reserved_at timestamp with time zone DEFAULT now() NOT NULL,
    attempt_slot integer DEFAULT 1 NOT NULL,
    CONSTRAINT attempts_attempt_no_check CHECK (((attempt_no >= 1) AND (attempt_no <= 6))),
    CONSTRAINT attempts_attempt_slot_check CHECK (((attempt_slot >= 1) AND (attempt_slot <= 3))),
    CONSTRAINT attempts_prompt_hash_check CHECK ((prompt_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT attempts_request_hash_check CHECK ((request_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT attempts_stage_check CHECK ((stage = ANY (ARRAY['BDJ'::text, 'QJ'::text, 'QG'::text, 'EXPLANATION'::text, 'QG_EXPLANATION'::text])))
);

ALTER TABLE ONLY project1_ai.attempts FORCE ROW LEVEL SECURITY;


--
-- Name: bdj_authorization_consumptions; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_authorization_consumptions (
    authorization_id uuid NOT NULL,
    run_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    attempt_no integer NOT NULL,
    consumed_at timestamp with time zone DEFAULT now() NOT NULL,
    receipt text NOT NULL,
    CONSTRAINT bdj_authorization_consumptions_attempt_no_check CHECK ((attempt_no >= 1)),
    CONSTRAINT bdj_authorization_consumptions_receipt_check CHECK ((length(btrim(receipt)) > 0))
);

ALTER TABLE ONLY project1_ai.bdj_authorization_consumptions FORCE ROW LEVEL SECURITY;


--
-- Name: bdj_objective_dispositions; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_objective_dispositions (
    run_id uuid NOT NULL,
    attempt_no integer NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    disposition text NOT NULL,
    proposal_count integer DEFAULT 0 NOT NULL,
    withheld_count integer,
    duplicate_basis text,
    validation_detail text,
    detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bdj_objective_dispositions_attempt_no_check CHECK (((attempt_no >= 1) AND (attempt_no <= 6))),
    CONSTRAINT bdj_objective_dispositions_basis_check CHECK (((duplicate_basis IS NULL) OR ((disposition = 'DUPLICATE_WITHHELD'::text) AND (duplicate_basis = ANY (ARRAY['TEXT'::text, 'CONSTRUCT'::text]))))),
    CONSTRAINT bdj_objective_dispositions_count_check CHECK (((disposition <> 'PERSISTED'::text) OR (proposal_count > 0))),
    CONSTRAINT bdj_objective_dispositions_disposition_check CHECK ((disposition = ANY (ARRAY['PERSISTED'::text, 'ZERO_RECOMMENDATION'::text, 'DUPLICATE_WITHHELD'::text, 'VALIDATION_REFUSED'::text, 'PERSISTENCE_FAILED'::text, 'PRE_DISPATCH_ABORT'::text]))),
    CONSTRAINT bdj_objective_dispositions_proposal_count_check CHECK ((proposal_count >= 0)),
    CONSTRAINT bdj_objective_dispositions_withheld_count_check CHECK (((withheld_count IS NULL) OR (withheld_count > 0)))
);


--
-- Name: bdj_raw_responses; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_raw_responses (
    result_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    encryption_alg text NOT NULL,
    key_id text NOT NULL,
    ciphertext bytea NOT NULL,
    plaintext_digest text NOT NULL,
    plaintext_bytes integer NOT NULL,
    retention_until timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bdj_raw_responses_ciphertext_check CHECK ((octet_length(ciphertext) > 0)),
    CONSTRAINT bdj_raw_responses_encryption_alg_check CHECK ((encryption_alg = 'FERNET-AES128-CBC-HMAC-SHA256'::text)),
    CONSTRAINT bdj_raw_responses_key_id_check CHECK (((length(key_id) >= 1) AND (length(key_id) <= 64))),
    CONSTRAINT bdj_raw_responses_plaintext_bytes_check CHECK ((plaintext_bytes > 0)),
    CONSTRAINT bdj_raw_responses_plaintext_digest_check CHECK ((plaintext_digest ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT bdj_raw_responses_retention_forward CHECK ((retention_until > created_at))
);

ALTER TABLE ONLY project1_ai.bdj_raw_responses FORCE ROW LEVEL SECURITY;


--
-- Name: bdj_real_data_authorizations; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_real_data_authorizations (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    source_fingerprint text NOT NULL,
    ruleset_version text NOT NULL,
    rules_sha256 text NOT NULL,
    prompt_sha256 text NOT NULL,
    authorized_by uuid NOT NULL,
    authorized_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone,
    consumed_run_id uuid,
    receipt text NOT NULL,
    CONSTRAINT bdj_real_data_authorizations_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT bdj_real_data_authorizations_prompt_sha256_check CHECK ((prompt_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT bdj_real_data_authorizations_receipt_check CHECK ((length(btrim(receipt)) > 0)),
    CONSTRAINT bdj_real_data_authorizations_rules_sha256_check CHECK ((rules_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT bdj_real_data_authorizations_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT ck_bdj_real_auth_window CHECK ((expires_at > authorized_at))
);


--
-- Name: bdj_result_findings; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_result_findings (
    result_id uuid NOT NULL,
    finding_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    authority text NOT NULL,
    CONSTRAINT bdj_result_findings_authority_check CHECK ((authority = 'candidate'::text))
);

ALTER TABLE ONLY project1_ai.bdj_result_findings FORCE ROW LEVEL SECURITY;


--
-- Name: bdj_result_sources; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_result_sources (
    result_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    source_rank integer NOT NULL,
    source_id text NOT NULL,
    source_version text NOT NULL,
    source_fingerprint text,
    locator text,
    CONSTRAINT bdj_result_sources_locator_check CHECK (((locator IS NULL) OR ((length(locator) >= 1) AND (length(locator) <= 512)))),
    CONSTRAINT bdj_result_sources_locator_pointer_check CHECK (((locator IS NULL) OR (locator ~ '^(?:M2-(?:[0-9]{2}|O-0[12])|M2V1-(?:0[1-9]|1[01])|M2V2-(?:0[1-9]|1[0-9]))(@[^[:space:]]{1,128})?$'::text))),
    CONSTRAINT bdj_result_sources_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT bdj_result_sources_source_id_check CHECK (((length(source_id) >= 1) AND (length(source_id) <= 256))),
    CONSTRAINT bdj_result_sources_source_rank_check CHECK ((source_rank >= 1)),
    CONSTRAINT bdj_result_sources_source_version_check CHECK (((length(source_version) >= 1) AND (length(source_version) <= 128)))
);

ALTER TABLE ONLY project1_ai.bdj_result_sources FORCE ROW LEVEL SECURITY;


--
-- Name: bdj_result_validations; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_result_validations (
    result_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    check_no integer NOT NULL,
    check_code text NOT NULL,
    severity text NOT NULL,
    passed boolean NOT NULL,
    detail text,
    CONSTRAINT bdj_result_validations_check_code_check CHECK (((length(check_code) >= 1) AND (length(check_code) <= 64))),
    CONSTRAINT bdj_result_validations_check_no_check CHECK ((check_no >= 1)),
    CONSTRAINT bdj_result_validations_detail_check CHECK (((detail IS NULL) OR ((length(detail) >= 1) AND (length(detail) <= 1024)))),
    CONSTRAINT bdj_result_validations_severity_check CHECK ((severity = ANY (ARRAY['ERROR'::text, 'WARNING'::text, 'INFO'::text])))
);

ALTER TABLE ONLY project1_ai.bdj_result_validations FORCE ROW LEVEL SECURITY;


--
-- Name: bdj_results; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_results (
    result_id uuid DEFAULT gen_random_uuid() NOT NULL,
    run_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    attempt_no integer NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    source_fingerprint text NOT NULL,
    ruleset_version text NOT NULL,
    prompt_version text NOT NULL,
    model_requested text NOT NULL,
    model_returned text,
    execution_outcome text NOT NULL,
    output_digest text,
    result_schema_version text NOT NULL,
    result_payload jsonb,
    review_outcome text,
    validation_status text GENERATED ALWAYS AS (
CASE
    WHEN (review_outcome IS NULL) THEN 'not_validated'::text
    WHEN (review_outcome = 'rejected'::text) THEN 'invalid'::text
    ELSE 'valid'::text
END) STORED,
    finding_authority text NOT NULL,
    finding_count integer NOT NULL,
    review_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    execution_mode text NOT NULL,
    provider_dispatched boolean DEFAULT false NOT NULL,
    provider_response_status integer,
    CONSTRAINT bdj_results_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT bdj_results_attempt_no_check CHECK (((attempt_no >= 1) AND (attempt_no <= 6))),
    CONSTRAINT bdj_results_digest_matches_outcome CHECK (((execution_outcome = 'returned'::text) = (output_digest IS NOT NULL))),
    CONSTRAINT bdj_results_execution_outcome_check CHECK ((execution_outcome = ANY (ARRAY['returned'::text, 'rejected'::text, 'unknown_outcome'::text]))),
    CONSTRAINT bdj_results_finding_authority_check CHECK ((finding_authority = 'candidate_only'::text)),
    CONSTRAINT bdj_results_finding_count_check CHECK ((finding_count >= 0)),
    CONSTRAINT bdj_results_findings_require_review_check CHECK (((finding_count = 0) OR (review_outcome = ANY (ARRAY['reviewed'::text, 'stale'::text])))),
    CONSTRAINT bdj_results_model_requested_check CHECK (((length(model_requested) >= 1) AND (length(model_requested) <= 128))),
    CONSTRAINT bdj_results_model_returned_check CHECK (((model_returned IS NULL) OR ((length(model_returned) >= 1) AND (length(model_returned) <= 128)))),
    CONSTRAINT bdj_results_output_digest_check CHECK ((output_digest ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT bdj_results_payload_requires_valid CHECK (((validation_status = 'valid'::text) = (result_payload IS NOT NULL))),
    CONSTRAINT bdj_results_prompt_version_check CHECK (((length(prompt_version) >= 1) AND (length(prompt_version) <= 64))),
    CONSTRAINT bdj_results_result_schema_version_check CHECK (((length(result_schema_version) >= 1) AND (length(result_schema_version) <= 64))),
    CONSTRAINT bdj_results_returned_requires_review CHECK (((execution_outcome <> 'returned'::text) OR (review_outcome IS NOT NULL))),
    CONSTRAINT bdj_results_review_outcome_check CHECK (((review_outcome IS NULL) OR (review_outcome = ANY (ARRAY['reviewed'::text, 'rejected'::text, 'stale'::text])))),
    CONSTRAINT bdj_results_review_reason_check CHECK (((review_reason IS NULL) OR ((length(review_reason) >= 1) AND (length(review_reason) <= 512)))),
    CONSTRAINT bdj_results_review_requires_validation CHECK (((review_outcome <> 'reviewed'::text) OR (validation_status = 'valid'::text))),
    CONSTRAINT bdj_results_ruleset_version_check CHECK (((length(ruleset_version) >= 1) AND (length(ruleset_version) <= 64))),
    CONSTRAINT bdj_results_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT bdj_results_unreviewed_has_no_payload CHECK (((review_outcome IS NOT NULL) OR (result_payload IS NULL))),
    CONSTRAINT ck_bdj_execution_dispatch CHECK (((execution_mode = 'LIVE_PROVIDER_EXECUTION'::text) = provider_dispatched)),
    CONSTRAINT ck_bdj_execution_mode CHECK ((execution_mode = ANY (ARRAY['DETERMINISTIC_RULE_EVALUATION'::text, 'MOCKED_PROVIDER_TEST'::text, 'LIVE_PROVIDER_EXECUTION'::text]))),
    CONSTRAINT ck_bdj_execution_status CHECK (((provider_response_status IS NULL) OR ((provider_response_status >= 100) AND (provider_response_status <= 599))))
);

ALTER TABLE ONLY project1_ai.bdj_results FORCE ROW LEVEL SECURITY;


--
-- Name: bdj_validation_diagnostics; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.bdj_validation_diagnostics (
    result_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    check_no integer NOT NULL,
    ordinal integer NOT NULL,
    stage text NOT NULL,
    error_type text NOT NULL,
    field_path text,
    detail_code text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bdj_validation_diagnostics_check_no_check CHECK (((check_no >= 1) AND (check_no <= 99))),
    CONSTRAINT bdj_validation_diagnostics_detail_code_check CHECK (((detail_code IS NULL) OR (detail_code ~ '^[A-Z][A-Z0-9_]{0,63}$'::text))),
    CONSTRAINT bdj_validation_diagnostics_error_type_check CHECK ((error_type ~ '^[A-Za-z][A-Za-z0-9_.:-]{0,63}$'::text)),
    CONSTRAINT bdj_validation_diagnostics_field_path_check CHECK (((field_path IS NULL) OR (field_path ~ '^[A-Za-z0-9_.\[\]-]{0,200}$'::text))),
    CONSTRAINT bdj_validation_diagnostics_ordinal_check CHECK (((ordinal >= 0) AND (ordinal < 200))),
    CONSTRAINT bdj_validation_diagnostics_stage_check CHECK ((stage = ANY (ARRAY['MODEL_OUTPUT'::text, 'GROUNDING'::text])))
);


--
-- Name: explanation_result_validations; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.explanation_result_validations (
    result_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    rule_id text NOT NULL,
    passed boolean NOT NULL,
    code text,
    detail text,
    CONSTRAINT explanation_result_validations_code_check CHECK (((code IS NULL) OR ((length(code) >= 1) AND (length(code) <= 64)))),
    CONSTRAINT explanation_result_validations_detail_check CHECK (((detail IS NULL) OR ((length(detail) >= 1) AND (length(detail) <= 512)))),
    CONSTRAINT explanation_result_validations_rule_id_check CHECK ((rule_id = ANY (ARRAY['V01'::text, 'V02'::text, 'V03'::text, 'V04'::text, 'V05'::text, 'V06'::text, 'V07'::text, 'V08'::text, 'V09'::text, 'V10'::text])))
);

ALTER TABLE ONLY project1_ai.explanation_result_validations FORCE ROW LEVEL SECURITY;


--
-- Name: explanation_results; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.explanation_results (
    result_id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    campaign_id uuid NOT NULL,
    snapshot_id uuid NOT NULL,
    question_id text,
    source_fingerprint text NOT NULL,
    context_id text NOT NULL,
    registry_version text NOT NULL,
    registry_sha256 text NOT NULL,
    ruleset_version text NOT NULL,
    task_mode text NOT NULL,
    execution_kind text NOT NULL,
    outcome text NOT NULL,
    run_id uuid,
    attempt_no integer,
    prompt_version text,
    prompt_sha256 text,
    request_sha256 text,
    model_requested text,
    model_returned text,
    validation_status text NOT NULL,
    rejection_code text,
    fallback_reason text,
    retry_authorized boolean DEFAULT false NOT NULL,
    headline text NOT NULL,
    observation_interpretation text NOT NULL,
    research_interpretation text NOT NULL,
    planning_implication text NOT NULL,
    limitations text NOT NULL,
    summary text NOT NULL,
    insufficient_evidence boolean NOT NULL,
    missing_evidence_references text[] DEFAULT '{}'::text[] NOT NULL,
    report_sections text[] DEFAULT '{}'::text[] NOT NULL,
    authority text NOT NULL,
    admitted boolean NOT NULL,
    stale_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT explanation_results_admitted_check CHECK ((admitted = false)),
    CONSTRAINT explanation_results_ai_names_its_run CHECK (((execution_kind <> 'AI_ATTEMPTED'::text) OR ((run_id IS NOT NULL) AND (attempt_no IS NOT NULL) AND (prompt_version IS NOT NULL)))),
    CONSTRAINT explanation_results_attempt_no_check CHECK (((attempt_no IS NULL) OR ((attempt_no >= 1) AND (attempt_no <= 6)))),
    CONSTRAINT explanation_results_authority_check CHECK ((authority = 'CANDIDATE_UNVERIFIED'::text)),
    CONSTRAINT explanation_results_context_id_check CHECK ((context_id ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT explanation_results_deterministic_has_no_run CHECK (((execution_kind <> 'DETERMINISTIC_ONLY'::text) OR ((run_id IS NULL) AND (attempt_no IS NULL) AND (prompt_version IS NULL)))),
    CONSTRAINT explanation_results_execution_kind_check CHECK ((execution_kind = ANY (ARRAY['DETERMINISTIC_ONLY'::text, 'AI_ATTEMPTED'::text]))),
    CONSTRAINT explanation_results_fallback_reason_check CHECK (((fallback_reason IS NULL) OR ((length(fallback_reason) >= 1) AND (length(fallback_reason) <= 256)))),
    CONSTRAINT explanation_results_headline_check CHECK (((length(headline) >= 1) AND (length(headline) <= 300))),
    CONSTRAINT explanation_results_invalid_names_a_reason CHECK (((validation_status <> 'invalid'::text) OR (rejection_code IS NOT NULL))),
    CONSTRAINT explanation_results_limitations_check CHECK (((length(limitations) >= 1) AND (length(limitations) <= 2000))),
    CONSTRAINT explanation_results_model_requested_check CHECK (((model_requested IS NULL) OR ((length(model_requested) >= 1) AND (length(model_requested) <= 128)))),
    CONSTRAINT explanation_results_model_returned_check CHECK (((model_returned IS NULL) OR ((length(model_returned) >= 1) AND (length(model_returned) <= 128)))),
    CONSTRAINT explanation_results_observation_interpretation_check CHECK (((length(observation_interpretation) >= 1) AND (length(observation_interpretation) <= 2000))),
    CONSTRAINT explanation_results_outcome_check CHECK ((outcome = ANY (ARRAY['DETERMINISTIC_ONLY'::text, 'AI_VALIDATED'::text, 'AI_REJECTED_FELL_BACK'::text, 'AI_UNAVAILABLE_FELL_BACK'::text, 'AI_OUTCOME_UNKNOWN'::text, 'HELD_INVALID_EVIDENCE'::text, 'HELD_UNSUPPORTED_RULE'::text, 'WITHHELD_ADMISSION'::text]))),
    CONSTRAINT explanation_results_planning_implication_check CHECK (((length(planning_implication) >= 1) AND (length(planning_implication) <= 2000))),
    CONSTRAINT explanation_results_prompt_sha256_check CHECK (((prompt_sha256 IS NULL) OR (prompt_sha256 ~ '^[a-f0-9]{64}$'::text))),
    CONSTRAINT explanation_results_prompt_version_check CHECK (((prompt_version IS NULL) OR ((length(prompt_version) >= 1) AND (length(prompt_version) <= 64)))),
    CONSTRAINT explanation_results_question_id_check CHECK (((question_id IS NULL) OR ((length(question_id) >= 1) AND (length(question_id) <= 16) AND (lower(question_id) !~~ 'v7:%'::text)) OR (question_id ~ '^v7:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text))),
    CONSTRAINT explanation_results_registry_sha256_check CHECK ((registry_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT explanation_results_registry_version_check CHECK (((length(registry_version) >= 1) AND (length(registry_version) <= 64))),
    CONSTRAINT explanation_results_rejection_code_check CHECK (((rejection_code IS NULL) OR ((length(rejection_code) >= 1) AND (length(rejection_code) <= 64)))),
    CONSTRAINT explanation_results_request_sha256_check CHECK (((request_sha256 IS NULL) OR (request_sha256 ~ '^[a-f0-9]{64}$'::text))),
    CONSTRAINT explanation_results_research_interpretation_check CHECK (((length(research_interpretation) >= 1) AND (length(research_interpretation) <= 2000))),
    CONSTRAINT explanation_results_ruleset_version_check CHECK (((length(ruleset_version) >= 1) AND (length(ruleset_version) <= 128))),
    CONSTRAINT explanation_results_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT explanation_results_stale_reason_check CHECK (((stale_reason IS NULL) OR ((length(stale_reason) >= 1) AND (length(stale_reason) <= 128)))),
    CONSTRAINT explanation_results_summary_check CHECK (((length(summary) >= 1) AND (length(summary) <= 2000))),
    CONSTRAINT explanation_results_task_mode_check CHECK ((task_mode = ANY (ARRAY['CLAIM_EXPLANATION'::text, 'REPORT_SYNTHESIS'::text]))),
    CONSTRAINT explanation_results_unknown_outcome_not_retryable CHECK (((outcome <> 'AI_OUTCOME_UNKNOWN'::text) OR (retry_authorized = false))),
    CONSTRAINT explanation_results_validation_status_check CHECK ((validation_status = ANY (ARRAY['not_validated'::text, 'valid'::text, 'invalid'::text])))
);

ALTER TABLE ONLY project1_ai.explanation_results FORCE ROW LEVEL SECURITY;


--
-- Name: finding_provenance; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.finding_provenance (
    finding_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    execution_mode text NOT NULL,
    run_id uuid,
    attempt_no integer,
    output_digest text,
    ruleset_version text NOT NULL,
    prompt_version text,
    model_requested text,
    model_returned text,
    authority text NOT NULL,
    source_fingerprint text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT finding_provenance_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT finding_provenance_attempt_no_check CHECK (((attempt_no >= 1) AND (attempt_no <= 6))),
    CONSTRAINT finding_provenance_authority_check CHECK ((authority = 'candidate'::text)),
    CONSTRAINT finding_provenance_check CHECK (((execution_mode = 'CLOUD'::text) = (run_id IS NOT NULL))),
    CONSTRAINT finding_provenance_execution_mode_check CHECK ((execution_mode = ANY (ARRAY['DETERMINISTIC'::text, 'CLOUD'::text]))),
    CONSTRAINT finding_provenance_output_digest_check CHECK ((output_digest ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT finding_provenance_ruleset_version_check CHECK (((length(ruleset_version) >= 1) AND (length(ruleset_version) <= 32))),
    CONSTRAINT finding_provenance_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text))
);

ALTER TABLE ONLY project1_ai.finding_provenance FORCE ROW LEVEL SECURITY;


--
-- Name: m2_objective_autogeneration; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.m2_objective_autogeneration (
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    source_fingerprint character varying NOT NULL,
    outcome text NOT NULL,
    withhold_reason text,
    proposal_count integer,
    claimed_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_objective_autogeneration_outcome_ck CHECK ((outcome = ANY (ARRAY['CLAIMED'::text, 'DISPATCHED'::text, 'FAILED'::text])))
);


--
-- Name: qg_dispatch_outcomes; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.qg_dispatch_outcomes (
    outcome_id uuid DEFAULT gen_random_uuid() NOT NULL,
    run_id uuid NOT NULL,
    attempt_no integer NOT NULL,
    outcome text NOT NULL,
    refusal_code text,
    refusal_recoverable boolean,
    dispatch_no integer DEFAULT 1 NOT NULL,
    prompt_version text,
    prompt_fingerprint text,
    model_identity text,
    owner_user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT qg_dispatch_outcomes_dispatch_no_check CHECK ((dispatch_no >= 1)),
    CONSTRAINT qg_dispatch_outcomes_outcome_check CHECK ((outcome = ANY (ARRAY['VALIDATED'::text, 'ABSTENTION'::text, 'REFUSED'::text, 'PERSIST_FAILED'::text])))
);

ALTER TABLE ONLY project1_ai.qg_dispatch_outcomes FORCE ROW LEVEL SECURITY;


--
-- Name: qg_explanation_audit; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.qg_explanation_audit (
    audit_id uuid DEFAULT gen_random_uuid() NOT NULL,
    explanation_id text NOT NULL,
    idempotency_key character(64) NOT NULL,
    assessment_id uuid NOT NULL,
    candidate_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    candidate_revision integer,
    source_fingerprint character(64) NOT NULL,
    context_hash character(64),
    candidate_digest character(64),
    renderer_version text NOT NULL,
    prompt_version text,
    prompt_sha256 character(64),
    model_requested text,
    model_returned text,
    origin text NOT NULL,
    execution_kind text NOT NULL,
    validation_status text NOT NULL,
    validation_findings jsonb DEFAULT '[]'::jsonb NOT NULL,
    outcome text NOT NULL,
    refusal_code text,
    authority text DEFAULT 'NONE'::text NOT NULL,
    admitted boolean DEFAULT false NOT NULL,
    served boolean DEFAULT false NOT NULL,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT qg_explanation_audit_ai_needs_prompt CHECK (((origin <> 'AI_MODEL'::text) OR ((prompt_version IS NOT NULL) AND (prompt_sha256 IS NOT NULL)))),
    CONSTRAINT qg_explanation_audit_execution_kind CHECK ((execution_kind = ANY (ARRAY['DETERMINISTIC_ONLY'::text, 'AI_ATTEMPTED'::text]))),
    CONSTRAINT qg_explanation_audit_model_paired CHECK (((origin = 'AI_MODEL'::text) = (model_returned IS NOT NULL))),
    CONSTRAINT qg_explanation_audit_never_authoritative CHECK (((authority = 'NONE'::text) AND (admitted = false))),
    CONSTRAINT qg_explanation_audit_origin CHECK ((origin = ANY (ARRAY['DETERMINISTIC_TEMPLATE'::text, 'AI_MODEL'::text]))),
    CONSTRAINT qg_explanation_audit_outcome CHECK ((outcome = ANY (ARRAY['RENDERED'::text, 'WITHHELD'::text]))),
    CONSTRAINT qg_explanation_audit_refusal_paired CHECK (((outcome = 'WITHHELD'::text) = (refusal_code IS NOT NULL))),
    CONSTRAINT qg_explanation_audit_served_needs_rendered CHECK (((served = false) OR (outcome = 'RENDERED'::text))),
    CONSTRAINT qg_explanation_audit_validation_status CHECK ((validation_status = ANY (ARRAY['valid'::text, 'invalid'::text, 'not_validated'::text])))
);

ALTER TABLE ONLY project1_ai.qg_explanation_audit FORCE ROW LEVEL SECURITY;


--
-- Name: qg_explanation_audit_events; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.qg_explanation_audit_events (
    event_id uuid DEFAULT gen_random_uuid() NOT NULL,
    audit_id uuid NOT NULL,
    event_kind text NOT NULL,
    actor_user_id uuid NOT NULL,
    detail jsonb DEFAULT '{}'::jsonb NOT NULL,
    occurred_at timestamp with time zone DEFAULT now() NOT NULL,
    owner_user_id uuid NOT NULL,
    CONSTRAINT qg_explanation_event_actor_is_owner CHECK ((actor_user_id = owner_user_id)),
    CONSTRAINT qg_explanation_event_kind CHECK ((event_kind = ANY (ARRAY['DISPLAYED'::text, 'OWNER_REVIEWED'::text])))
);

ALTER TABLE ONLY project1_ai.qg_explanation_audit_events FORCE ROW LEVEL SECURITY;


--
-- Name: runs; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.runs (
    id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    source_fingerprint text NOT NULL,
    policy_fingerprint text NOT NULL,
    work_identity text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT runs_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT runs_policy_fingerprint_check CHECK ((policy_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT runs_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT runs_work_identity_check CHECK ((work_identity ~ '^[a-f0-9]{64}$'::text))
);

ALTER TABLE ONLY project1_ai.runs FORCE ROW LEVEL SECURITY;


--
-- Name: schema_versions; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.schema_versions (
    version text NOT NULL,
    receipt text NOT NULL,
    applied_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: synthetic_trial_authority; Type: TABLE; Schema: project1_ai; Owner: -
--

CREATE TABLE project1_ai.synthetic_trial_authority (
    run_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    authorization_json jsonb NOT NULL
);


--
-- Name: address; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.address (
    address_id uuid NOT NULL,
    street character varying(255),
    city character varying(100),
    state character varying(100),
    zip character varying(20),
    country character varying(100),
    latitude double precision,
    longitude double precision
);


--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


--
-- Name: assessment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assessment (
    assessment_id uuid NOT NULL,
    user_id uuid NOT NULL,
    property_id character varying(64) NOT NULL,
    status character varying(20) NOT NULL,
    property_selected_at timestamp with time zone,
    requirements_saved_at timestamp with time zone,
    evidence_reviewed_at timestamp with time zone,
    explanation_reviewed_at timestamp with time zone,
    report_generated_at timestamp with time zone,
    requirements character varying,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: assessment_workflow_projection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assessment_workflow_projection (
    projection_id uuid DEFAULT gen_random_uuid() NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    projection_sequence bigint NOT NULL,
    schema_version text DEFAULT 'workflow-overview/1'::text NOT NULL,
    source_fingerprint text NOT NULL,
    projection_data jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
    CONSTRAINT assessment_workflow_projection_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT assessment_workflow_projection_projection_sequence_check CHECK ((projection_sequence > 0)),
    CONSTRAINT assessment_workflow_projection_source_fingerprint_check CHECK ((length(source_fingerprint) = 64))
);


--
-- Name: cq_answer_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_answer_revisions (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    slot_id character varying(100) NOT NULL,
    revision integer NOT NULL,
    request_id uuid NOT NULL,
    request_hash character varying(64) NOT NULL,
    display_id uuid NOT NULL,
    state character varying(32) NOT NULL,
    value_json jsonb,
    context_digest character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_answer_revisions_check CHECK ((((state)::text <> 'SKIPPED'::text) OR (value_json IS NULL) OR (value_json = 'null'::jsonb) OR (value_json = '[]'::jsonb))),
    CONSTRAINT cq_answer_revisions_state_check CHECK (((state)::text = ANY (ARRAY[('SKIPPED'::character varying)::text, ('REFUSED'::character varying)::text, ('ANSWERED_SUBSTANTIVE'::character varying)::text, ('ANSWERED_NON_SUBSTANTIVE'::character varying)::text])))
);


--
-- Name: cq_bank_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_bank_versions (
    version character varying(100) NOT NULL,
    content_hash character varying(64) NOT NULL,
    questions_json jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_bank_versions_content_hash_check CHECK (((content_hash)::text ~ '^[0-9a-f]{64}$'::text))
);


--
-- Name: cq_campaigns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_campaigns (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    release_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_collection_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_collection_state (
    campaign_id uuid NOT NULL,
    respondent_target integer,
    lifecycle_state character varying(16) DEFAULT 'OPEN'::character varying NOT NULL,
    ended_at timestamp with time zone,
    end_reason character varying(200),
    ended_by_user_id uuid,
    state_revision integer DEFAULT 1 NOT NULL,
    last_request_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    evidence_cutoff timestamp with time zone,
    completion_policy character varying(32),
    in_progress_disposition character varying(32),
    target_at_closure integer,
    reached_at_closure integer,
    CONSTRAINT cq_collection_state_closure_record CHECK (((((lifecycle_state)::text = 'OPEN'::text) AND (evidence_cutoff IS NULL) AND (completion_policy IS NULL) AND (in_progress_disposition IS NULL) AND (target_at_closure IS NULL) AND (reached_at_closure IS NULL)) OR (((lifecycle_state)::text = 'ENDED'::text) AND (evidence_cutoff IS NOT NULL) AND (completion_policy IS NOT NULL) AND (in_progress_disposition IS NOT NULL) AND (reached_at_closure IS NOT NULL)))),
    CONSTRAINT cq_collection_state_disposition_check CHECK (((in_progress_disposition IS NULL) OR ((in_progress_disposition)::text = 'LEAVE_OPEN'::text))),
    CONSTRAINT cq_collection_state_end_shape CHECK (((((lifecycle_state)::text = 'OPEN'::text) AND (ended_at IS NULL) AND (end_reason IS NULL) AND (ended_by_user_id IS NULL)) OR (((lifecycle_state)::text = 'ENDED'::text) AND (ended_at IS NOT NULL)))),
    CONSTRAINT cq_collection_state_lifecycle_state_check CHECK (((lifecycle_state)::text = ANY (ARRAY[('OPEN'::character varying)::text, ('ENDED'::character varying)::text]))),
    CONSTRAINT cq_collection_state_owner_reason_chk CHECK ((((completion_policy)::text IS DISTINCT FROM 'OWNER_DISCRETION'::text) OR ((end_reason IS NOT NULL) AND (btrim((end_reason)::text) <> ''::text)))),
    CONSTRAINT cq_collection_state_policy_check CHECK (((completion_policy IS NULL) OR ((completion_policy)::text = ANY (ARRAY[('TARGET_REACHED_ONLY'::character varying)::text, ('OWNER_DISCRETION'::character varying)::text])))),
    CONSTRAINT cq_collection_state_respondent_target_check CHECK (((respondent_target IS NULL) OR ((respondent_target >= 1) AND (respondent_target <= 9999)))),
    CONSTRAINT cq_collection_state_state_revision_check CHECK ((state_revision >= 1))
);


--
-- Name: cq_consent_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_consent_events (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    revision integer NOT NULL,
    request_id uuid NOT NULL,
    request_hash character varying(64) NOT NULL,
    consented boolean NOT NULL,
    version character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_effective_answers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_effective_answers (
    session_id uuid NOT NULL,
    slot_id character varying(100) NOT NULL,
    answer_event_id uuid,
    state character varying(32) NOT NULL,
    context_digest character varying(64) NOT NULL,
    revision integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_effective_answers_check CHECK ((((state)::text = ANY (ARRAY[('NOT_SHOWN'::character varying)::text, ('PENDING'::character varying)::text])) = (answer_event_id IS NULL))),
    CONSTRAINT cq_effective_answers_state_check CHECK (((state)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('NOT_SHOWN'::character varying)::text, ('SKIPPED'::character varying)::text, ('REFUSED'::character varying)::text, ('ANSWERED_SUBSTANTIVE'::character varying)::text, ('ANSWERED_NON_SUBSTANTIVE'::character varying)::text])))
);


--
-- Name: cq_lifecycle_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_lifecycle_events (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    revision integer NOT NULL,
    request_id uuid NOT NULL,
    request_hash character varying(64) NOT NULL,
    action character varying(8) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_lifecycle_events_action_check CHECK (((action)::text = ANY (ARRAY[('PAUSE'::character varying)::text, ('RESUME'::character varying)::text])))
);


--
-- Name: cq_manifest_releases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_manifest_releases (
    id uuid NOT NULL,
    manifest_hash character varying(64) NOT NULL,
    policy_hash character varying(64) NOT NULL,
    manifest_json jsonb NOT NULL,
    policy_json jsonb NOT NULL,
    source_class character varying(32) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_manifest_releases_check CHECK ((((manifest_hash)::text ~ '^[0-9a-f]{64}$'::text) AND ((policy_hash)::text ~ '^[0-9a-f]{64}$'::text))),
    CONSTRAINT cq_manifest_releases_source_class_check CHECK (((source_class)::text = ANY (ARRAY[('ADOPTED'::character varying)::text, ('CANDIDATE'::character varying)::text, ('SYNTHETIC_FIXTURE'::character varying)::text])))
);


--
-- Name: cq_participants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_participants (
    campaign_id uuid NOT NULL,
    respondent_user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_presentations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_presentations (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    revision integer NOT NULL,
    slot_id character varying(100) NOT NULL,
    context_digest character varying(64) NOT NULL,
    decision_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_question_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_question_assignments (
    release_id uuid NOT NULL,
    slot_id character varying(100) NOT NULL,
    question_id character varying(64) NOT NULL,
    question_version character varying(100) NOT NULL,
    bank_version character varying(100) NOT NULL,
    content_hash character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_question_assignments_question_id_check CHECK ((((question_id)::text ~ '^Q(0[1-9]|1[0-3])$'::text) OR ((question_id)::text ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) OR ((question_id)::text ~ '^v7:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text)))
);


--
-- Name: cq_rejected_answer_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_rejected_answer_events (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    display_id uuid NOT NULL,
    revision integer NOT NULL,
    request_id uuid NOT NULL,
    request_hash character varying(64) NOT NULL,
    slot_id character varying(100) NOT NULL,
    raw_value jsonb,
    reason character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_release_authority_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_release_authority_events (
    event_no bigint NOT NULL,
    event_id uuid NOT NULL,
    campaign_id uuid NOT NULL,
    release_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    manifest_hash text NOT NULL,
    scope text NOT NULL,
    action text NOT NULL,
    policy_json jsonb NOT NULL,
    policy_hash text NOT NULL,
    receipt text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_release_authority_events_action_check CHECK ((action = ANY (ARRAY['AUTHORIZE'::text, 'REVOKE'::text]))),
    CONSTRAINT cq_release_authority_events_manifest_hash_check CHECK ((manifest_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT cq_release_authority_events_policy_hash_check CHECK ((policy_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT cq_release_authority_events_policy_json_check CHECK ((jsonb_typeof(policy_json) = 'object'::text)),
    CONSTRAINT cq_release_authority_events_receipt_check CHECK (((length(TRIM(BOTH FROM receipt)) >= 8) AND (length(TRIM(BOTH FROM receipt)) <= 1000))),
    CONSTRAINT cq_release_authority_events_scope_check CHECK ((scope = ANY (ARRAY['FIELDING'::text, 'MEASUREMENT'::text, 'REPORT_MAPPING'::text])))
);

ALTER TABLE ONLY public.cq_release_authority_events FORCE ROW LEVEL SECURITY;


--
-- Name: cq_render_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_render_events (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    display_id uuid NOT NULL,
    slot_id character varying(100) NOT NULL,
    revision integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_routing_decisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_routing_decisions (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    revision integer NOT NULL,
    decision_json jsonb NOT NULL,
    decision_hash character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_schema_migrations (
    version text NOT NULL,
    migration_sha256 character varying(64) NOT NULL,
    receipt text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_session_controls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_session_controls (
    session_id uuid NOT NULL,
    research_mode character varying(32) NOT NULL,
    eligibility character varying(24) NOT NULL,
    qualification_version text NOT NULL,
    source_json jsonb NOT NULL,
    source_hash character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_session_controls_eligibility_check CHECK (((eligibility)::text = ANY (ARRAY[('UNRESOLVED'::character varying)::text, ('ELIGIBLE'::character varying)::text, ('INELIGIBLE'::character varying)::text]))),
    CONSTRAINT cq_session_controls_research_mode_check CHECK (((research_mode)::text = ANY (ARRAY[('COGNITIVE_PRETEST'::character varying)::text, ('CUSTOMER_DEMAND_SURVEY'::character varying)::text, ('DEVELOPER_PREVIEW'::character varying)::text]))),
    CONSTRAINT cq_session_controls_source_hash_check CHECK (((source_hash)::text ~ '^[0-9a-f]{64}$'::text))
);


--
-- Name: cq_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_sessions (
    id uuid NOT NULL,
    campaign_id uuid NOT NULL,
    release_id uuid NOT NULL,
    respondent_user_id uuid NOT NULL,
    locale character varying(2) NOT NULL,
    revision integer NOT NULL,
    state character varying(24) NOT NULL,
    consented boolean DEFAULT false NOT NULL,
    consent_version character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_sessions_check CHECK (((NOT consented) OR (consent_version IS NOT NULL))),
    CONSTRAINT cq_sessions_check1 CHECK ((((state)::text <> 'WITHDRAWN'::text) OR (NOT consented))),
    CONSTRAINT cq_sessions_revision_check CHECK ((revision >= 0)),
    CONSTRAINT cq_sessions_state_check CHECK (((state)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('SUBMITTED'::character varying)::text, ('WITHDRAWN'::character varying)::text])))
);


--
-- Name: cq_stimulus_deliveries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_stimulus_deliveries (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    revision integer NOT NULL,
    kind character varying(20) NOT NULL,
    stimulus_hash character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cq_submission_receipts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_submission_receipts (
    id uuid NOT NULL,
    session_id uuid NOT NULL,
    request_id uuid NOT NULL,
    request_hash character varying(64) NOT NULL,
    revision integer NOT NULL,
    receipt_hash character varying(64) NOT NULL,
    payload_json jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_submission_receipts_check CHECK (((((payload_json ->> 'session_id'::text) = (session_id)::text) AND ((payload_json ->> 'receipt_id'::text) = (id)::text) AND ((payload_json ->> 'receipt_hash'::text) = (receipt_hash)::text)) IS TRUE))
);


--
-- Name: cq_synthetic_cases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_synthetic_cases (
    session_id uuid NOT NULL,
    run_id uuid NOT NULL,
    case_key text NOT NULL,
    scenario text NOT NULL,
    source_json jsonb NOT NULL,
    source_sha256 character varying(64) NOT NULL,
    origin text DEFAULT 'SYNTHETIC_TEST'::text NOT NULL,
    real_reportable boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_synthetic_cases_origin_check CHECK ((origin = 'SYNTHETIC_TEST'::text)),
    CONSTRAINT cq_synthetic_cases_real_reportable_check CHECK ((NOT real_reportable)),
    CONSTRAINT cq_synthetic_cases_scenario_check CHECK ((scenario = ANY (ARRAY['NORMAL'::text, 'HYPOTHETICAL_SCREENOUT'::text, 'UNRESOLVED'::text])))
);

ALTER TABLE ONLY public.cq_synthetic_cases FORCE ROW LEVEL SECURITY;


--
-- Name: cq_synthetic_execution_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_synthetic_execution_events (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    session_id uuid NOT NULL,
    developer_user_id uuid NOT NULL,
    operation text NOT NULL,
    request_hash character varying(64) NOT NULL,
    revision integer NOT NULL,
    lifecycle_status text NOT NULL,
    snapshot_json jsonb NOT NULL,
    snapshot_sha256 character varying(64) NOT NULL,
    origin text DEFAULT 'SYNTHETIC_TEST'::text NOT NULL,
    real_reportable boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_synthetic_execution_events_lifecycle_status_check CHECK ((lifecycle_status = ANY (ARRAY['IN_PROGRESS'::text, 'PAUSED'::text, 'COMPLETED'::text, 'SCREENED_OUT'::text, 'WITHDRAWN'::text, 'UNRESOLVED'::text]))),
    CONSTRAINT cq_synthetic_execution_events_origin_check CHECK ((origin = 'SYNTHETIC_TEST'::text)),
    CONSTRAINT cq_synthetic_execution_events_real_reportable_check CHECK ((NOT real_reportable))
);

ALTER TABLE ONLY public.cq_synthetic_execution_events FORCE ROW LEVEL SECURITY;


--
-- Name: cq_synthetic_execution_grants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_synthetic_execution_grants (
    run_id uuid NOT NULL,
    developer_user_id uuid NOT NULL,
    operator_receipt text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE ONLY public.cq_synthetic_execution_grants FORCE ROW LEVEL SECURITY;


--
-- Name: cq_synthetic_import_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_synthetic_import_records (
    run_id uuid NOT NULL,
    table_name text NOT NULL,
    source_key jsonb NOT NULL,
    source_key_hash character varying(64) NOT NULL,
    record_key jsonb NOT NULL,
    record_key_hash character varying(64) NOT NULL,
    source_sha256 character varying(64) NOT NULL,
    imported_sha256 character varying(64) NOT NULL,
    record_kind text DEFAULT 'PACKAGE'::text NOT NULL,
    origin text DEFAULT 'SYNTHETIC_TEST'::text NOT NULL,
    real_reportable boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_synthetic_import_records_origin_check CHECK ((origin = 'SYNTHETIC_TEST'::text)),
    CONSTRAINT cq_synthetic_import_records_real_reportable_check CHECK ((NOT real_reportable)),
    CONSTRAINT cq_synthetic_import_records_record_kind_check CHECK ((record_kind = ANY (ARRAY['PACKAGE'::text, 'DEVELOPER_ACTION'::text]))),
    CONSTRAINT cq_synthetic_import_records_table_name_check CHECK ((table_name = ANY (ARRAY['users'::text, 'm2_instrument_versions'::text, 'm2_assessments'::text, 'cq_bank_versions'::text, 'cq_manifest_releases'::text, 'cq_question_assignments'::text, 'cq_campaigns'::text, 'cq_participants'::text, 'cq_sessions'::text, 'cq_consent_events'::text, 'cq_stimulus_deliveries'::text, 'cq_routing_decisions'::text, 'cq_presentations'::text, 'cq_answer_revisions'::text, 'cq_effective_answers'::text, 'cq_submission_receipts'::text, 'cq_lifecycle_events'::text, 'cq_render_events'::text, 'cq_rejected_answer_events'::text, 'cq_session_controls'::text, 'ee01_measurement_snapshots'::text, 'ee01_source_units'::text, 'ee01_category_cells'::text, 'ee01_report_readbacks'::text])))
);

ALTER TABLE ONLY public.cq_synthetic_import_records FORCE ROW LEVEL SECURITY;


--
-- Name: cq_synthetic_import_retirements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_synthetic_import_retirements (
    run_id uuid NOT NULL,
    reason text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_synthetic_import_retirements_reason_check CHECK ((length(reason) > 0))
);

ALTER TABLE ONLY public.cq_synthetic_import_retirements FORCE ROW LEVEL SECURITY;


--
-- Name: cq_synthetic_import_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_synthetic_import_runs (
    run_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    package_sha256 character varying(64) NOT NULL,
    plan_sha256 character varying(64) NOT NULL,
    origin text DEFAULT 'SYNTHETIC_TEST'::text NOT NULL,
    effective_mode text DEFAULT 'DEVELOPER_PREVIEW'::text NOT NULL,
    consent_semantics text DEFAULT 'SIMULATED_NONHUMAN_NOT_INFORMED_CONSENT'::text NOT NULL,
    real_reportable boolean DEFAULT false NOT NULL,
    operator_receipt text NOT NULL,
    manifest_json jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_synthetic_import_runs_consent_semantics_check CHECK ((consent_semantics = 'SIMULATED_NONHUMAN_NOT_INFORMED_CONSENT'::text)),
    CONSTRAINT cq_synthetic_import_runs_effective_mode_check CHECK ((effective_mode = 'DEVELOPER_PREVIEW'::text)),
    CONSTRAINT cq_synthetic_import_runs_operator_receipt_check CHECK ((length(operator_receipt) > 0)),
    CONSTRAINT cq_synthetic_import_runs_origin_check CHECK ((origin = 'SYNTHETIC_TEST'::text)),
    CONSTRAINT cq_synthetic_import_runs_real_reportable_check CHECK ((NOT real_reportable))
);

ALTER TABLE ONLY public.cq_synthetic_import_runs FORCE ROW LEVEL SECURITY;


--
-- Name: cq_synthetic_preview_grants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cq_synthetic_preview_grants (
    run_id uuid NOT NULL,
    developer_user_id uuid NOT NULL,
    principal_source text NOT NULL,
    profile_anchor_sha256 character varying(64) NOT NULL,
    may_pause_resume boolean DEFAULT false NOT NULL,
    operator_receipt text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_synthetic_preview_grants_principal_source_check CHECK ((principal_source = 'EXISTING_VERIFIED_APP_PROFILE'::text))
);

ALTER TABLE ONLY public.cq_synthetic_preview_grants FORCE ROW LEVEL SECURITY;


--
-- Name: dbg_comp; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dbg_comp (
    seq bigint,
    component bigint,
    node bigint
);


--
-- Name: district_age_population; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.district_age_population (
    state character varying(100) NOT NULL,
    district character varying(150) NOT NULL,
    date date NOT NULL,
    age character varying(30) NOT NULL,
    population_persons bigint NOT NULL,
    CONSTRAINT district_age_population_pop_check CHECK ((population_persons >= 0))
);


--
-- Name: district_population; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.district_population (
    state character varying(100) NOT NULL,
    district character varying(150) NOT NULL,
    date date NOT NULL,
    population_persons bigint NOT NULL,
    male_persons bigint,
    female_persons bigint,
    CONSTRAINT ck_district_population_sex CHECK ((((male_persons IS NULL) OR (male_persons >= 0)) AND ((female_persons IS NULL) OR (female_persons >= 0)))),
    CONSTRAINT district_population_pop_check CHECK ((population_persons >= 0))
);


--
-- Name: district_road_metrics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.district_road_metrics (
    district_code character varying(11),
    district_name character varying(22),
    state_code character varying(10),
    area_km2 numeric,
    total_road_km numeric,
    highway_km numeric,
    primary_road_km numeric,
    secondary_road_km numeric,
    local_road_km numeric,
    road_density_km_per_km2 numeric,
    total_road_segments bigint
);


--
-- Name: dun_income; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dun_income (
    date date NOT NULL,
    state character varying(100) NOT NULL,
    parlimen character varying(150) NOT NULL,
    dun character varying(150) NOT NULL,
    income_median numeric(12,2),
    income_mean numeric(12,2),
    CONSTRAINT dun_income_mean_check CHECK (((income_mean IS NULL) OR (income_mean >= (0)::numeric))),
    CONSTRAINT dun_income_median_check CHECK (((income_median IS NULL) OR (income_median >= (0)::numeric)))
);


--
-- Name: ee01_category_cells; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ee01_category_cells (
    snapshot_id uuid NOT NULL,
    code text NOT NULL,
    x integer NOT NULL,
    v integer NOT NULL,
    percentage numeric(12,6),
    diagnostic_percentage numeric(12,6),
    status text NOT NULL,
    CONSTRAINT ee01_category_cells_check CHECK (((0 <= x) AND (x <= v))),
    CONSTRAINT ee01_category_cells_diagnostic_percentage_check CHECK (((diagnostic_percentage IS NULL) OR ((diagnostic_percentage >= (0)::numeric) AND (diagnostic_percentage <= (100)::numeric)))),
    CONSTRAINT ee01_category_cells_percentage_check CHECK ((percentage IS NULL)),
    CONSTRAINT ee01_category_cells_status_check CHECK ((status = ANY (ARRAY['WITHHELD_NOT_AUTHORIZED'::text, 'NOT_ESTIMABLE'::text, 'NOT_SHOWN'::text])))
);

ALTER TABLE ONLY public.ee01_category_cells FORCE ROW LEVEL SECURITY;


--
-- Name: ee01_measurement_snapshots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ee01_measurement_snapshots (
    id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    campaign_id uuid NOT NULL,
    release_id uuid NOT NULL,
    slot_id character varying(100) NOT NULL,
    question_version character varying(100) NOT NULL,
    cutoff timestamp with time zone NOT NULL,
    fingerprint character varying(64) NOT NULL,
    rules_hash character varying(64) NOT NULL,
    source_hash character varying(64) NOT NULL,
    scope text NOT NULL,
    status text NOT NULL,
    q integer NOT NULL,
    s integer NOT NULL,
    a integer NOT NULL,
    v integer NOT NULL,
    metadata_json jsonb NOT NULL,
    counts_json jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ee01_measurement_snapshots_check CHECK (((0 <= v) AND (v <= a) AND (a <= s) AND (s <= q))),
    CONSTRAINT ee01_measurement_snapshots_scope_check CHECK ((scope = ANY (ARRAY['ISOLATED_TEST'::text, 'PRODUCTION'::text]))),
    CONSTRAINT ee01_measurement_snapshots_status_check CHECK ((status = ANY (ARRAY['WITHHELD_NOT_AUTHORIZED'::text, 'NOT_ESTIMABLE'::text, 'NOT_SHOWN'::text])))
);

ALTER TABLE ONLY public.ee01_measurement_snapshots FORCE ROW LEVEL SECURITY;


--
-- Name: ee01_report_readbacks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ee01_report_readbacks (
    id uuid NOT NULL,
    snapshot_id uuid NOT NULL,
    context_hash character varying(64) NOT NULL,
    context_json jsonb NOT NULL,
    status text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ee01_report_readbacks_status_check CHECK ((status = 'REPORT_FINDINGS_WITHHELD_NO_AUTHORIZED_SOURCE'::text))
);

ALTER TABLE ONLY public.ee01_report_readbacks FORCE ROW LEVEL SECURITY;


--
-- Name: ee01_source_units; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ee01_source_units (
    snapshot_id uuid NOT NULL,
    session_id uuid NOT NULL,
    render_id uuid,
    answer_id uuid,
    rejected_id uuid,
    source_json jsonb NOT NULL,
    source_hash character varying(64) NOT NULL
);

ALTER TABLE ONLY public.ee01_source_units FORCE ROW LEVEL SECURITY;


--
-- Name: hh_income_district; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hh_income_district (
    state character varying(100),
    district character varying(150),
    date date,
    income_mean numeric(12,2),
    income_median numeric(12,2),
    expenditure_mean numeric(12,2),
    gini numeric(6,4),
    poverty numeric(6,3),
    CONSTRAINT hh_income_district_expenditure_check CHECK (((expenditure_mean IS NULL) OR (expenditure_mean >= (0)::numeric))),
    CONSTRAINT hh_income_district_gini_check CHECK (((gini IS NULL) OR ((gini >= (0)::numeric) AND (gini <= (1)::numeric)))),
    CONSTRAINT hh_income_district_income_mean_check CHECK (((income_mean IS NULL) OR (income_mean >= (0)::numeric))),
    CONSTRAINT hh_income_district_income_median_check CHECK (((income_median IS NULL) OR (income_median >= (0)::numeric))),
    CONSTRAINT hh_income_district_poverty_check CHECK (((poverty IS NULL) OR ((poverty >= (0)::numeric) AND (poverty <= (100)::numeric))))
);


--
-- Name: hh_income_parlimen; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hh_income_parlimen (
    date date,
    state character varying(100),
    parlimen character varying(150),
    income_median numeric(12,2),
    income_mean numeric(12,2)
);


--
-- Name: hies_malaysia_percentile; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hies_malaysia_percentile (
    date date,
    percentile character varying(20),
    variable character varying(100),
    income numeric(12,2)
);


--
-- Name: labor_force_statistics_district; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.labor_force_statistics_district (
    state text,
    district text,
    date date,
    lf double precision,
    lf_employed double precision,
    lf_unemployed double precision,
    lf_outside double precision,
    p_rate double precision,
    u_rate double precision,
    ep_ratio double precision,
    CONSTRAINT labor_force_statistics_district_counts_check CHECK ((((lf IS NULL) OR (lf >= (0)::double precision)) AND ((lf_employed IS NULL) OR (lf_employed >= (0)::double precision)) AND ((lf_unemployed IS NULL) OR (lf_unemployed >= (0)::double precision)) AND ((lf_outside IS NULL) OR (lf_outside >= (0)::double precision))))
);


--
-- Name: landscan_2024; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.landscan_2024 (
    rid integer NOT NULL,
    rast public.raster,
    filename text,
    CONSTRAINT enforce_height_rast CHECK ((public.st_height(rast) = ANY (ARRAY[256, 96]))),
    CONSTRAINT enforce_nodata_values_rast CHECK ((public._raster_constraint_nodata_values(rast) = '{-2147483647.0000000000}'::numeric[])),
    CONSTRAINT enforce_num_bands_rast CHECK ((public.st_numbands(rast) = 1)),
    CONSTRAINT enforce_out_db_rast CHECK ((public._raster_constraint_out_db(rast) = '{f}'::boolean[])),
    CONSTRAINT enforce_pixel_types_rast CHECK ((public._raster_constraint_pixel_types(rast) = '{32BSI}'::text[])),
    CONSTRAINT enforce_same_alignment_rast CHECK (public.st_samealignment(rast, '010000000077220E111111813F77220E11111181BFACCF9488888842C0931DEFEEEE6E554000000000000000000000000000000000E610000001000100'::public.raster)),
    CONSTRAINT enforce_scalex_rast CHECK ((round((public.st_scalex(rast))::numeric, 10) = round(0.008333333333, 10))),
    CONSTRAINT enforce_scaley_rast CHECK ((round((public.st_scaley(rast))::numeric, 10) = round((- 0.008333333333), 10))),
    CONSTRAINT enforce_srid_rast CHECK ((public.st_srid(rast) = 4326)),
    CONSTRAINT enforce_width_rast CHECK ((public.st_width(rast) = ANY (ARRAY[256, 192])))
);


--
-- Name: m2_answer_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_answer_revisions (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    item_version_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    answer_state character varying(32) NOT NULL,
    value_json json,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_m2_answer_revision CHECK ((assessment_revision > 0))
);


--
-- Name: m2_assessment_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_assessment_links (
    link_id uuid DEFAULT gen_random_uuid() NOT NULL,
    m2_assessment_id uuid NOT NULL,
    marketplace_assessment_id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by uuid NOT NULL,
    revoked_at timestamp with time zone,
    revoked_by uuid,
    revoke_reason text,
    CONSTRAINT ck_m2_link_distinct_ids CHECK ((m2_assessment_id <> marketplace_assessment_id)),
    CONSTRAINT ck_m2_link_revocation_state CHECK ((((revoked_at IS NULL) AND (revoked_by IS NULL) AND (revoke_reason IS NULL)) OR ((revoked_at IS NOT NULL) AND (revoked_by IS NOT NULL) AND (revoke_reason IS NOT NULL) AND (length(btrim(revoke_reason)) > 0))))
);

ALTER TABLE ONLY public.m2_assessment_links FORCE ROW LEVEL SECURITY;


--
-- Name: m2_assessments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_assessments (
    id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    instrument_id uuid NOT NULL,
    revision integer NOT NULL,
    confirmed_revision integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_m2_assessment_revision CHECK (((revision >= 0) AND ((confirmed_revision IS NULL) OR ((confirmed_revision >= 0) AND (confirmed_revision <= revision)))))
);


--
-- Name: m2_bdj_evaluations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_bdj_evaluations (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    evaluator_version character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_m2_bdj_evaluation_revision CHECK ((assessment_revision >= 0))
);


--
-- Name: m2_bdj_findings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_bdj_findings (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    rule_id character varying(64) NOT NULL,
    rule_version character varying(32) NOT NULL,
    source_answer_ids json NOT NULL,
    issue_type character varying(48) NOT NULL,
    explanation text NOT NULL,
    not_proven text NOT NULL,
    next_action text NOT NULL,
    review_state character varying(24) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_m2_bdj_finding_revision CHECK ((assessment_revision >= 0))
);


--
-- Name: m2_bdj_objective_admissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_bdj_objective_admissions (
    admission_id uuid NOT NULL,
    proposal_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    confirmation_revision integer NOT NULL,
    source_fingerprint character(64) NOT NULL,
    context_packet_hash character(64) NOT NULL,
    actor_user_id uuid NOT NULL,
    decision character varying(24) NOT NULL,
    proposal_hash character(64) NOT NULL,
    request_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    objective_id character varying(8),
    policy_version character varying(64),
    policy_classification character varying(48),
    policy_disposition character varying(48),
    policy_resolution character varying(48),
    CONSTRAINT m2_bdj_objective_admissions_confirmation_revision_check CHECK ((confirmation_revision >= 0)),
    CONSTRAINT m2_bdj_objective_admissions_decision_check CHECK (((decision)::text = 'WORTH_RESEARCHING'::text)),
    CONSTRAINT m2_bdj_objective_admissions_objective_id_check CHECK (((objective_id IS NULL) OR ((objective_id)::text = ANY (ARRAY[('O1'::character varying)::text, ('O2'::character varying)::text, ('O3'::character varying)::text, ('O4'::character varying)::text, ('O5'::character varying)::text, ('O6'::character varying)::text])))),
    CONSTRAINT m2_bdj_objective_admissions_proposal_hash_check CHECK ((proposal_hash ~ '^[a-f0-9]{64}$'::text))
);


--
-- Name: m2_bdj_objective_decisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_bdj_objective_decisions (
    decision_id uuid NOT NULL,
    proposal_id uuid NOT NULL,
    decision character varying(16) NOT NULL,
    decided_by uuid NOT NULL,
    decided_at timestamp with time zone DEFAULT now() NOT NULL,
    source_fingerprint character(64) NOT NULL,
    confirmation_id uuid NOT NULL,
    context_packet_hash character(64) NOT NULL,
    note character varying(500),
    CONSTRAINT m2_bdj_objective_decisions_decision_check CHECK (((decision)::text = ANY (ARRAY[('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text])))
);


--
-- Name: m2_bdj_objective_proposals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_bdj_objective_proposals (
    proposal_id uuid NOT NULL,
    evaluation_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    confirmation_revision integer NOT NULL,
    source_fingerprint character(64) NOT NULL,
    context_id character varying(64) NOT NULL,
    context_packet_hash character(64) NOT NULL,
    recommendation_status character varying(24) NOT NULL,
    problem_type character varying(48) NOT NULL,
    problem text,
    research_objective character varying(500) NOT NULL,
    reason character varying(1000) NOT NULL,
    evidence_limitation character varying(1000),
    source_refs jsonb DEFAULT '[]'::jsonb NOT NULL,
    contract_version character varying(64) NOT NULL,
    prompt_version character varying(64) NOT NULL,
    execution_mode character varying(16) NOT NULL,
    model_provider character varying(64),
    model_requested character varying(128),
    model_returned character varying(128),
    validation_status character varying(24) NOT NULL,
    review_state character varying(24) DEFAULT 'CANDIDATE'::character varying NOT NULL,
    owner_user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    run_id uuid,
    attempt_no integer,
    attempt_stage text GENERATED ALWAYS AS ('BDJ'::text) STORED,
    CONSTRAINT ck_proposal_most_has_source CHECK ((((recommendation_status)::text <> 'MOST_SUGGESTED'::text) OR (jsonb_array_length(source_refs) >= 1))),
    CONSTRAINT ck_proposal_refs_array CHECK ((jsonb_typeof(source_refs) = 'array'::text)),
    CONSTRAINT ck_proposal_review_state CHECK (((review_state)::text = ANY (ARRAY[('CANDIDATE'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text, ('REVIEWED'::character varying)::text, ('WITHDRAWN'::character varying)::text]))),
    CONSTRAINT ck_proposal_suggested_has_no_problem CHECK ((((recommendation_status)::text <> 'SUGGESTED'::text) OR (problem IS NULL))),
    CONSTRAINT m2_bdj_objective_proposals_attempt_pair_chk CHECK (((run_id IS NULL) = (attempt_no IS NULL))),
    CONSTRAINT m2_bdj_objective_proposals_execution_mode_check CHECK (((execution_mode)::text = ANY (ARRAY[('LIVE'::character varying)::text, ('SIMULATED'::character varying)::text, ('DETERMINISTIC'::character varying)::text]))),
    CONSTRAINT m2_bdj_objective_proposals_problem_type_check CHECK (((problem_type)::text = ANY (ARRAY[('SOURCE_CONFIRMED_INFORMATION_GAP'::character varying)::text, ('EXPLORATORY_RESEARCH_NEED'::character varying)::text]))),
    CONSTRAINT m2_bdj_objective_proposals_recommendation_status_check CHECK (((recommendation_status)::text = ANY (ARRAY[('MOST_SUGGESTED'::character varying)::text, ('SUGGESTED'::character varying)::text]))),
    CONSTRAINT m2_bdj_objective_proposals_validation_status_check CHECK (((validation_status)::text = ANY (ARRAY[('VALID'::character varying)::text, ('REJECTED'::character varying)::text, ('NOT_VALIDATED'::character varying)::text])))
);


--
-- Name: m2_business_context_builds; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_business_context_builds (
    confirmation_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    status character varying(24) NOT NULL,
    last_code character varying(100),
    context_id uuid,
    attempt_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_business_context_builds_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_business_context_builds_attempt_count_check CHECK ((attempt_count >= 0)),
    CONSTRAINT m2_business_context_builds_check CHECK ((((status)::text = 'PERSISTED'::text) = (context_id IS NOT NULL))),
    CONSTRAINT m2_business_context_builds_status_check CHECK (((status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('HELD'::character varying)::text, ('PERSISTED'::character varying)::text, ('FAILED'::character varying)::text])))
);


--
-- Name: m2_business_contexts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_business_contexts (
    context_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    schema_version character varying(100) NOT NULL,
    builder_version character varying(100) NOT NULL,
    purpose character varying(64) NOT NULL,
    tenant_id character varying(200) NOT NULL,
    concept_version character varying(200) NOT NULL,
    snapshot_digest character varying(64) NOT NULL,
    packet_hash character varying(64) NOT NULL,
    canonical_body text NOT NULL,
    packet_json jsonb NOT NULL,
    lifecycle_status character varying(24) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_bcb_canonical_packet CHECK (((jsonb_typeof(packet_json) = 'object'::text) AND ((canonical_body)::jsonb = (packet_json - 'packet_hash'::text)))),
    CONSTRAINT ck_bcb_no_downstream_authority CHECK ((((packet_json -> 'permissions'::text) = '{"qg_execution": false, "qj_execution": false, "report_release": false, "report_admission": false}'::jsonb) IS TRUE)),
    CONSTRAINT ck_bcb_packet_digest CHECK ((((encode(sha256(convert_to(canonical_body, 'UTF8'::name)), 'hex'::text) = (packet_hash)::text) AND ((packet_json ->> 'packet_hash'::text) = (packet_hash)::text)) IS TRUE)),
    CONSTRAINT ck_bcb_source_binding CHECK (((((packet_json #>> '{identity,assessment_id}'::text[]) = (assessment_id)::text) AND ((packet_json #>> '{identity,owner_id}'::text[]) = (owner_user_id)::text) AND ((packet_json #>> '{confirmation,id}'::text[]) = (confirmation_id)::text) AND (((packet_json #>> '{confirmation,revision}'::text[]))::integer = assessment_revision) AND ((packet_json #>> '{confirmation,digest}'::text[]) = (snapshot_digest)::text) AND ((packet_json ->> 'schema_version'::text) = (schema_version)::text) AND ((packet_json ->> 'context_version'::text) = (builder_version)::text) AND ((packet_json #>> '{identity,tenant_id}'::text[]) = (tenant_id)::text) AND ((packet_json #>> '{concept,version}'::text[]) = (concept_version)::text) AND ((packet_json #>> '{access,scope,purpose}'::text[]) = (purpose)::text)) IS TRUE)),
    CONSTRAINT m2_business_contexts_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_business_contexts_lifecycle_status_check CHECK (((lifecycle_status)::text = 'PERSISTED'::text)),
    CONSTRAINT m2_business_contexts_packet_hash_check CHECK (((packet_hash)::text ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT m2_business_contexts_snapshot_digest_check CHECK (((snapshot_digest)::text ~ '^[0-9a-f]{64}$'::text))
);


--
-- Name: m2_candidate_owner_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_candidate_owner_reviews (
    candidate_id uuid NOT NULL,
    reviewer_id uuid NOT NULL,
    decision text NOT NULL,
    rationale text NOT NULL,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_candidate_owner_reviews_decision_check CHECK ((decision = ANY (ARRAY['APPROVE_FOR_REVIEW'::text, 'REJECT'::text]))),
    CONSTRAINT m2_candidate_owner_reviews_rationale_check CHECK (((length(TRIM(BOTH FROM rationale)) >= 1) AND (length(TRIM(BOTH FROM rationale)) <= 1000)))
);


--
-- Name: m2_candidate_review_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_candidate_review_assignments (
    candidate_id uuid NOT NULL,
    reviewer_id uuid NOT NULL,
    authority_reference text NOT NULL,
    CONSTRAINT m2_candidate_review_assignments_authority_reference_check CHECK ((length(TRIM(BOTH FROM authority_reference)) > 0))
);


--
-- Name: m2_clarification_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_clarification_events (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    finding_id uuid NOT NULL,
    actor_user_id uuid NOT NULL,
    decision character varying(24) NOT NULL,
    event_sequence integer NOT NULL,
    request_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_clarification_events_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_clarification_events_decision_check CHECK (((decision)::text = ANY (ARRAY[('KEEP_ORIGINAL'::character varying)::text, ('REVIEW_LATER'::character varying)::text]))),
    CONSTRAINT m2_clarification_events_event_sequence_check CHECK ((event_sequence > 0))
);


--
-- Name: m2_confirmation_snapshots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_confirmation_snapshots (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    actor_user_id uuid NOT NULL,
    snapshot_json json NOT NULL,
    snapshot_digest character varying(64) NOT NULL,
    acknowledged_issue_ids json NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_m2_confirmation_revision CHECK ((assessment_revision >= 0))
);


--
-- Name: m2_confirmed_uncertainties; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_confirmed_uncertainties (
    id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    actor_user_id uuid NOT NULL,
    exact_text text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_m2_uncertainty_nonblank CHECK ((length(btrim(exact_text)) > 0))
);


--
-- Name: m2_desired_options; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_desired_options (
    question_version uuid NOT NULL,
    actor_id uuid NOT NULL,
    option_code text NOT NULL
);


--
-- Name: m2_instrument_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_instrument_versions (
    id uuid NOT NULL,
    code character varying(32) NOT NULL,
    version_tag character varying(100) NOT NULL,
    approval_state character varying(24) NOT NULL,
    schema_digest character varying(64) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: m2_item_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_item_versions (
    id uuid NOT NULL,
    instrument_id uuid NOT NULL,
    item_key character varying(32) NOT NULL,
    question_text text NOT NULL,
    requiredness character varying(24) NOT NULL,
    answer_kind character varying(20) NOT NULL,
    option_values json NOT NULL,
    allowed_states json NOT NULL,
    lifecycle character varying(24) NOT NULL,
    sort_order integer NOT NULL
);


--
-- Name: m2_measurement_decisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_measurement_decisions (
    decision_id uuid NOT NULL,
    measurement_id character varying(64) NOT NULL,
    measurement_version character varying(32) NOT NULL,
    decision character varying(16) NOT NULL,
    authority character varying(24) NOT NULL,
    actor_user_id uuid NOT NULL,
    scope character varying(16) NOT NULL,
    content_digest character(64) NOT NULL,
    rationale character varying(1000) NOT NULL,
    decided_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_measurement_decisions_authority_check CHECK (((authority)::text = ANY (ARRAY[('SCIENTIFIC_REVIEWER'::character varying)::text, ('OWNER_APPROVER'::character varying)::text]))),
    CONSTRAINT m2_measurement_decisions_content_digest_check CHECK ((content_digest ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_measurement_decisions_decision_check CHECK (((decision)::text = ANY (ARRAY[('APPROVE'::character varying)::text, ('REJECT'::character varying)::text, ('RETIRE'::character varying)::text]))),
    CONSTRAINT m2_measurement_decisions_rationale_check CHECK ((length(btrim((rationale)::text)) > 0)),
    CONSTRAINT m2_measurement_decisions_scope_check CHECK (((scope)::text = ANY (ARRAY[('SYNTHETIC_TEST'::character varying)::text, ('PRODUCTION'::character varying)::text])))
);


--
-- Name: m2_measurement_specs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_measurement_specs (
    measurement_id character varying(64) NOT NULL,
    measurement_version character varying(32) NOT NULL,
    objective_id character varying(8) NOT NULL,
    construct character varying(500) NOT NULL,
    population character varying(500) NOT NULL,
    status character varying(24) NOT NULL,
    response_format character varying(32) NOT NULL,
    allowed_parameter_names text[] DEFAULT '{}'::text[] NOT NULL,
    spec_json jsonb NOT NULL,
    content_digest character(64) NOT NULL,
    owner_user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_measurement_specs_construct_check CHECK ((length(btrim((construct)::text)) > 0)),
    CONSTRAINT m2_measurement_specs_content_digest_check CHECK ((content_digest ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_measurement_specs_objective_id_check CHECK (((objective_id)::text = ANY (ARRAY[('O1'::character varying)::text, ('O2'::character varying)::text, ('O3'::character varying)::text, ('O4'::character varying)::text, ('O5'::character varying)::text, ('O6'::character varying)::text]))),
    CONSTRAINT m2_measurement_specs_population_check CHECK ((length(btrim((population)::text)) > 0)),
    CONSTRAINT m2_measurement_specs_response_format_check CHECK (((response_format)::text = ANY (ARRAY[('SINGLE_CHOICE'::character varying)::text, ('BINARY_CHOICE'::character varying)::text, ('MULTIPLE_CHOICE'::character varying)::text, ('ORDERED_SCALE'::character varying)::text, ('NUMERIC_RANGE_OPTIONS'::character varying)::text]))),
    CONSTRAINT m2_measurement_specs_status_check CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('CANDIDATE_REVIEW'::character varying)::text, ('APPROVED'::character varying)::text, ('RETIRED'::character varying)::text, ('SUPERSEDED'::character varying)::text])))
);


--
-- Name: m2_qg_active_question; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_active_question (
    selection_id uuid DEFAULT gen_random_uuid() NOT NULL,
    assessment_id uuid NOT NULL,
    objective_id character varying(128) NOT NULL,
    objective_kind character varying(64) NOT NULL,
    objective_decision_id uuid,
    candidate_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    context_id uuid NOT NULL,
    context_packet_hash character(64) NOT NULL,
    source_fingerprint character(64) NOT NULL,
    selected_by uuid NOT NULL,
    rationale character varying(1000) NOT NULL,
    supersedes uuid,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_qg_active_question_additional_identity CHECK (((objective_id)::text ~ '^proposal:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text)),
    CONSTRAINT m2_qg_active_question_context_hash_format CHECK ((context_packet_hash ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT m2_qg_active_question_fingerprint_format CHECK ((source_fingerprint ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT m2_qg_active_question_kind_check CHECK (((objective_kind)::text = 'ADDITIONAL_ASSESSMENT_OBJECTIVE'::text)),
    CONSTRAINT m2_qg_active_question_not_self_superseding CHECK (((supersedes IS NULL) OR (supersedes <> selection_id))),
    CONSTRAINT m2_qg_active_question_rationale_len CHECK (((char_length(btrim((rationale)::text)) >= 1) AND (char_length(btrim((rationale)::text)) <= 1000))),
    CONSTRAINT m2_qg_active_question_revision_check CHECK ((assessment_revision >= 0))
);


--
-- Name: m2_qg_authorizations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_authorizations (
    authorization_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    source_fingerprint character(64) NOT NULL,
    context_id uuid NOT NULL,
    context_packet_hash character(64) NOT NULL,
    objective_id character varying(64) NOT NULL,
    objective_admission_id uuid,
    measurement_id character varying(64),
    measurement_version character varying(32),
    prompt_version character varying(64) NOT NULL,
    prompt_sha256 character(64) NOT NULL,
    issued_by uuid NOT NULL,
    issued_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone,
    consumed_candidate_id uuid,
    request_id uuid NOT NULL,
    purpose character varying(64) DEFAULT 'SYNTHETIC_QG_RESEARCH_EVALUATION'::character varying NOT NULL,
    scope character varying(64) DEFAULT 'QG_FIXED_OPTION_CANDIDATE'::character varying NOT NULL,
    consent_version character varying(64),
    consent_digest character(64),
    objective_decision_id uuid,
    objective_kind character varying(40),
    measurement_basis character varying(32),
    v7_consent_id uuid,
    restored_decision_id uuid,
    CONSTRAINT ck_qg_auth_expiry CHECK ((expires_at > issued_at)),
    CONSTRAINT m2_qg_authorizations_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_qg_authorizations_authority_declared CHECK (((objective_decision_id IS NULL) OR ((objective_kind IS NOT NULL) AND (measurement_basis IS NOT NULL)))),
    CONSTRAINT m2_qg_authorizations_authority_present CHECK (((((restored_decision_id IS NULL) AND (((v7_consent_id IS NULL) AND ((objective_admission_id IS NOT NULL) OR (objective_decision_id IS NOT NULL))) OR ((v7_consent_id IS NOT NULL) AND (objective_admission_id IS NULL) AND (objective_decision_id IS NULL) AND (objective_kind IS NOT NULL) AND ((objective_kind)::text = 'MANDATORY_REGISTRY_OBJECTIVE'::text) AND (measurement_basis IS NOT NULL) AND ((measurement_basis)::text = ANY (ARRAY[('PROPOSED_NOT_CONFIRMED'::character varying)::text, ('APPROVED_SPECIFICATION'::character varying)::text])) AND ((objective_id)::text = ANY (ARRAY[('O01'::character varying)::text, ('O02'::character varying)::text, ('O03'::character varying)::text, ('O04'::character varying)::text, ('O05'::character varying)::text, ('O06'::character varying)::text])) AND (consent_version IS NOT NULL) AND (consent_digest IS NOT NULL)))) OR ((restored_decision_id IS NOT NULL) AND (v7_consent_id IS NOT NULL) AND (objective_admission_id IS NULL) AND (objective_decision_id IS NULL) AND ((objective_kind)::text = 'ADDITIONAL_ASSESSMENT_OBJECTIVE'::text) AND ((objective_id)::text ~ '^AO0[1-7]$'::text) AND ((measurement_basis)::text = ANY ((ARRAY['PROPOSED_NOT_CONFIRMED'::character varying, 'APPROVED_SPECIFICATION'::character varying])::text[])) AND ((consent_version)::text = ANY ((ARRAY['qg-v7-execution-consent/1'::character varying, 'qg-v7-execution-consent/2'::character varying])::text[])) AND (consent_digest IS NOT NULL))) IS TRUE)),
    CONSTRAINT m2_qg_authorizations_consent_digest_check CHECK (((consent_digest IS NULL) OR (consent_digest ~ '^[0-9a-f]{64}$'::text))),
    CONSTRAINT m2_qg_authorizations_consent_pair_check CHECK (((consent_version IS NULL) = (consent_digest IS NULL))),
    CONSTRAINT m2_qg_authorizations_context_packet_hash_check CHECK ((context_packet_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_authorizations_measurement_basis_check CHECK (((measurement_basis IS NULL) OR ((measurement_id IS NOT NULL) = ((measurement_basis)::text = 'APPROVED_SPECIFICATION'::text)))),
    CONSTRAINT m2_qg_authorizations_objective_id_check CHECK ((length(btrim((objective_id)::text)) > 0)),
    CONSTRAINT m2_qg_authorizations_objective_kind_check CHECK (((objective_kind IS NULL) OR ((objective_kind)::text = ANY (ARRAY[('MANDATORY_REGISTRY_OBJECTIVE'::character varying)::text, ('ADDITIONAL_ASSESSMENT_OBJECTIVE'::character varying)::text])))),
    CONSTRAINT m2_qg_authorizations_prompt_sha256_check CHECK ((prompt_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_authorizations_purpose_check CHECK (((purpose)::text = 'SYNTHETIC_QG_RESEARCH_EVALUATION'::text)),
    CONSTRAINT m2_qg_authorizations_scope_check CHECK (((scope)::text = 'QG_FIXED_OPTION_CANDIDATE'::text)),
    CONSTRAINT m2_qg_authorizations_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text))
);


--
-- Name: m2_qg_candidate_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_candidate_reviews (
    candidate_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    reviewer_id uuid NOT NULL,
    decision text,
    rationale text DEFAULT ''::text NOT NULL,
    expected_option_code text,
    context_hash character varying(64),
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    expected_option_codes text[],
    CONSTRAINT m2_qg_candidate_reviews_context_hash_format CHECK (((context_hash IS NULL) OR ((context_hash)::text ~ '^[0-9a-f]{64}$'::text))),
    CONSTRAINT m2_qg_candidate_reviews_decision_check CHECK (((decision IS NULL) OR (decision = ANY (ARRAY['APPROVE_FOR_REVIEW'::text, 'REJECT'::text, 'REQUEST_REVISION'::text])))),
    CONSTRAINT m2_qg_candidate_reviews_expected_code_len CHECK (((expected_option_code IS NULL) OR ((char_length(expected_option_code) >= 1) AND (char_length(expected_option_code) <= 100)))),
    CONSTRAINT m2_qg_candidate_reviews_expected_codes_distinct CHECK (((expected_option_codes IS NULL) OR (cardinality(expected_option_codes) = public.m2_qg_distinct_count(expected_option_codes)))),
    CONSTRAINT m2_qg_candidate_reviews_expected_codes_no_blank CHECK (((expected_option_codes IS NULL) OR (NOT (''::text = ANY (expected_option_codes))))),
    CONSTRAINT m2_qg_candidate_reviews_expected_codes_shape CHECK (((expected_option_codes IS NULL) OR (cardinality(expected_option_codes) >= 1))),
    CONSTRAINT m2_qg_candidate_reviews_expected_codes_single CHECK (((expected_option_code IS NULL) OR (expected_option_codes IS NULL) OR (expected_option_code = expected_option_codes[1]))),
    CONSTRAINT m2_qg_candidate_reviews_rationale_len CHECK ((char_length(rationale) <= 1000))
);


--
-- Name: m2_qg_candidates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_candidates (
    candidate_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    source_fingerprint character(64) NOT NULL,
    context_id uuid NOT NULL,
    context_packet_hash character(64) NOT NULL,
    objective_id character varying(64) NOT NULL,
    objective_admission_id uuid,
    measurement_id character varying(64),
    measurement_version character varying(32),
    qg_authorization_id uuid NOT NULL,
    run_id uuid,
    attempt_no integer,
    prompt_version character varying(64) NOT NULL,
    prompt_sha256 character(64) NOT NULL,
    request_sha256 character(64) NOT NULL,
    output_sha256 character(64) NOT NULL,
    execution_mode character varying(16) NOT NULL,
    model_provider character varying(64),
    model_requested character varying(64),
    model_returned character varying(64),
    response_format character varying(32) NOT NULL,
    candidate_state character varying(24) NOT NULL,
    structural_status character varying(24) NOT NULL,
    semantic_status character varying(24) NOT NULL,
    provenance_status character varying(24) NOT NULL,
    contract_version character varying(64) NOT NULL,
    adapter_version character varying(64) NOT NULL,
    candidate_json jsonb NOT NULL,
    owner_user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    objective_decision_id uuid,
    objective_kind character varying(40),
    measurement_basis character varying(32),
    CONSTRAINT m2_qg_candidates_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_qg_candidates_authority_declared CHECK (((objective_decision_id IS NULL) OR ((objective_kind IS NOT NULL) AND (measurement_basis IS NOT NULL)))),
    CONSTRAINT m2_qg_candidates_authority_present CHECK (((objective_admission_id IS NOT NULL) OR (objective_decision_id IS NOT NULL))),
    CONSTRAINT m2_qg_candidates_candidate_state_check CHECK (((candidate_state)::text = ANY (ARRAY[('GENERATED'::character varying)::text, ('STRUCTURALLY_VALID'::character varying)::text, ('VALIDATED'::character varying)::text, ('INVALID'::character varying)::text, ('ABSTAINED'::character varying)::text, ('UNDER_REVIEW'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text, ('SUPERSEDED'::character varying)::text]))),
    CONSTRAINT m2_qg_candidates_context_packet_hash_check CHECK ((context_packet_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_candidates_execution_mode_check CHECK (((execution_mode)::text = ANY (ARRAY[('LIVE'::character varying)::text, ('SIMULATED'::character varying)::text, ('DETERMINISTIC'::character varying)::text]))),
    CONSTRAINT m2_qg_candidates_measurement_basis_check CHECK (((measurement_basis IS NULL) OR ((measurement_id IS NOT NULL) = ((measurement_basis)::text = 'APPROVED_SPECIFICATION'::text)))),
    CONSTRAINT m2_qg_candidates_objective_kind_check CHECK (((objective_kind IS NULL) OR ((objective_kind)::text = ANY (ARRAY[('MANDATORY_REGISTRY_OBJECTIVE'::character varying)::text, ('ADDITIONAL_ASSESSMENT_OBJECTIVE'::character varying)::text])))),
    CONSTRAINT m2_qg_candidates_output_sha256_check CHECK ((output_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_candidates_prompt_sha256_check CHECK ((prompt_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_candidates_request_sha256_check CHECK ((request_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_candidates_response_format_check CHECK (((response_format)::text = ANY (ARRAY[('SINGLE_CHOICE'::character varying)::text, ('BINARY_CHOICE'::character varying)::text, ('MULTIPLE_CHOICE'::character varying)::text, ('ORDERED_SCALE'::character varying)::text, ('NUMERIC_RANGE_OPTIONS'::character varying)::text]))),
    CONSTRAINT m2_qg_candidates_source_fingerprint_check CHECK ((source_fingerprint ~ '^[a-f0-9]{64}$'::text))
);


--
-- Name: m2_qg_consent_consumptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_consent_consumptions (
    consent_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    authorization_id uuid NOT NULL,
    candidate_id uuid,
    consumed_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: m2_qg_consent_grants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_consent_grants (
    consent_id uuid DEFAULT gen_random_uuid() NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    confirmation_id uuid NOT NULL,
    bcb_digest character varying(120) NOT NULL,
    objective_decision_id uuid NOT NULL,
    objective_kind character varying(40) NOT NULL,
    objective_id character varying(64) NOT NULL,
    owner_user_id uuid NOT NULL,
    purpose character varying(64) NOT NULL,
    scope character varying(64) NOT NULL,
    disclosure_purpose text NOT NULL,
    disclosure_scope jsonb NOT NULL,
    entire_context_packet boolean DEFAULT false NOT NULL,
    contract_version character varying(64) NOT NULL,
    provider character varying(32) NOT NULL,
    model character varying(120) NOT NULL,
    endpoint character varying(120) NOT NULL,
    prompt_version character varying(64) NOT NULL,
    prompt_sha256 character(64) NOT NULL,
    max_attempts smallint DEFAULT 1 NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL,
    request_id character varying(120) NOT NULL,
    consent_digest character(64) NOT NULL,
    consent_block jsonb NOT NULL,
    revoked_at timestamp with time zone,
    revoked_reason character varying(200),
    CONSTRAINT m2_qg_consent_grants_attempts_check CHECK ((max_attempts = 1)),
    CONSTRAINT m2_qg_consent_grants_digest_check CHECK ((consent_digest ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT m2_qg_consent_grants_expiry_check CHECK ((expires_at > granted_at)),
    CONSTRAINT m2_qg_consent_grants_objective_kind_check CHECK (((objective_kind)::text = ANY (ARRAY[('MANDATORY_REGISTRY_OBJECTIVE'::character varying)::text, ('ADDITIONAL_ASSESSMENT_OBJECTIVE'::character varying)::text]))),
    CONSTRAINT m2_qg_consent_grants_prompt_sha_check CHECK ((prompt_sha256 ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT m2_qg_consent_grants_purpose_check CHECK (((purpose)::text = 'SYNTHETIC_QG_RESEARCH_EVALUATION'::text)),
    CONSTRAINT m2_qg_consent_grants_revocation_pair_check CHECK (((revoked_at IS NULL) = (revoked_reason IS NULL))),
    CONSTRAINT m2_qg_consent_grants_scope_check CHECK (((scope)::text = 'QG_FIXED_OPTION_CANDIDATE'::text)),
    CONSTRAINT m2_qg_consent_grants_scope_shape_check CHECK ((jsonb_typeof(disclosure_scope) = 'array'::text))
);


--
-- Name: m2_qg_live_question_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_live_question_revisions (
    revision_id uuid NOT NULL,
    parent_question_id uuid,
    child_question_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    parent_sha256 text NOT NULL,
    child_sha256 text NOT NULL,
    correction_kind text NOT NULL,
    rationale text NOT NULL,
    validation_json jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_qg_live_question_revisions_check CHECK ((parent_question_id <> child_question_id)),
    CONSTRAINT m2_qg_live_question_revisions_child_sha256_check CHECK ((child_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_live_question_revisions_correction_kind_check CHECK ((correction_kind = ANY (ARRAY['MEASUREMENT_INTERPRETATION'::text, 'DERIVED_DENOMINATOR'::text, 'CAPTURED_REVALIDATION'::text, 'DERIVED_ORDERING'::text]))),
    CONSTRAINT m2_qg_live_question_revisions_parent_sha256_check CHECK ((parent_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_live_question_revisions_rationale_check CHECK (((length(TRIM(BOTH FROM rationale)) >= 8) AND (length(TRIM(BOTH FROM rationale)) <= 1000)))
);

ALTER TABLE ONLY public.m2_qg_live_question_revisions FORCE ROW LEVEL SECURITY;


--
-- Name: m2_qg_recovery_exceptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_recovery_exceptions (
    exception_id uuid DEFAULT gen_random_uuid() NOT NULL,
    assessment_id uuid NOT NULL,
    objective_id character varying(64) NOT NULL,
    objective_decision_id uuid NOT NULL,
    prior_authorization_id uuid NOT NULL,
    authorized_by uuid NOT NULL,
    authorized_at timestamp with time zone DEFAULT now() NOT NULL,
    reason text NOT NULL,
    max_additional_attempts integer DEFAULT 1 NOT NULL,
    revoked_at timestamp with time zone,
    revoked_reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_qg_recovery_exception_revocation CHECK (((revoked_at IS NULL) = (revoked_reason IS NULL))),
    CONSTRAINT m2_qg_recovery_exceptions_max_additional_attempts_check CHECK ((max_additional_attempts = 1)),
    CONSTRAINT m2_qg_recovery_exceptions_objective_id_check CHECK ((length(btrim((objective_id)::text)) > 0)),
    CONSTRAINT m2_qg_recovery_exceptions_reason_check CHECK ((length(btrim(reason)) > 0))
);


--
-- Name: m2_qg_v7_execution_consents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_v7_execution_consents (
    consent_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    context_id uuid NOT NULL,
    context_packet_hash text NOT NULL,
    objective_id text NOT NULL,
    registry_authority_id text,
    input_sha256 text NOT NULL,
    prompt_version text NOT NULL,
    prompt_sha256 text NOT NULL,
    model text NOT NULL,
    endpoint text NOT NULL,
    quantity integer NOT NULL,
    manifest_sha256 text NOT NULL,
    consent_digest text NOT NULL,
    consent_block jsonb NOT NULL,
    request_id uuid NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone,
    revoked_at timestamp with time zone,
    restored_decision_id uuid,
    CONSTRAINT cp13b_consent_authority CHECK (((((objective_id ~ '^O0[1-6]$'::text) AND (registry_authority_id IS NOT NULL) AND (restored_decision_id IS NULL)) OR ((objective_id ~ '^AO0[1-7]$'::text) AND (registry_authority_id IS NULL) AND (restored_decision_id IS NOT NULL) AND (((consent_block -> 'call'::text) ->> 'measurement_intent_id'::text) ~
CASE
    WHEN (objective_id = ANY (ARRAY['AO01'::text, 'AO03'::text])) THEN (('^'::text || objective_id) || '-I0[1-4]$'::text)
    ELSE (('^'::text || objective_id) || '-I01$'::text)
END))) IS TRUE)),
    CONSTRAINT cp13b_consent_slot_binding CHECK (((((consent_block ->> 'contract_version'::text) = 'qg-v7-execution-consent/1'::text) OR (((consent_block ->> 'contract_version'::text) = 'qg-v7-execution-consent/2'::text) AND (jsonb_typeof(((consent_block -> 'call'::text) -> 'round'::text)) = 'number'::text) AND (((consent_block -> 'call'::text) ->> 'round'::text) ~ '^[0-2]$'::text) AND (jsonb_typeof(((consent_block -> 'call'::text) -> 'ordinal'::text)) = 'number'::text) AND (((consent_block -> 'call'::text) ->> 'ordinal'::text) ~ '^(0|[1-9][0-9]*)$'::text) AND (((consent_block -> 'call'::text) ->> 'purpose'::text) = ANY (ARRAY['VALIDATION'::text, 'EXPLORATION'::text])) AND ((consent_block -> 'round'::text) = ((consent_block -> 'call'::text) -> 'round'::text)) AND ((consent_block -> 'recovery_round'::text) = to_jsonb((((consent_block -> 'call'::text) -> 'round'::text) <> '0'::jsonb))) AND ((consent_block -> 'maximum_recovery_rounds'::text) = '2'::jsonb))) IS TRUE)),
    CONSTRAINT m2_qg_v7_execution_consents_assessment_revision_check CHECK ((assessment_revision >= 1)),
    CONSTRAINT m2_qg_v7_execution_consents_check CHECK ((expires_at > granted_at)),
    CONSTRAINT m2_qg_v7_execution_consents_check1 CHECK ((((consent_block ->> 'granted_by'::text) = (owner_user_id)::text) IS TRUE)),
    CONSTRAINT m2_qg_v7_execution_consents_check2 CHECK ((((consent_block ->> 'consent_digest'::text) = consent_digest) IS TRUE)),
    CONSTRAINT m2_qg_v7_execution_consents_check3 CHECK ((((consent_block ->> 'manifest_sha256'::text) = manifest_sha256) IS TRUE)),
    CONSTRAINT m2_qg_v7_execution_consents_check4 CHECK ((((consent_block -> 'call'::text) = ((jsonb_build_object('assessment_id', (assessment_id)::text, 'confirmation_id', (confirmation_id)::text, 'revision', assessment_revision, 'context_id', (context_id)::text, 'bcb_fingerprint', context_packet_hash, 'objective_id', objective_id, 'registry_authority_id', registry_authority_id, 'input_sha256', input_sha256, 'prompt_version', prompt_version, 'prompt_sha256', prompt_sha256, 'model', model, 'endpoint', endpoint, 'quantity', quantity) ||
CASE
    WHEN (restored_decision_id IS NULL) THEN '{}'::jsonb
    ELSE jsonb_build_object('restored_decision_id', (restored_decision_id)::text, 'measurement_intent_id', ((consent_block -> 'call'::text) ->> 'measurement_intent_id'::text))
END) ||
CASE
    WHEN ((consent_block ->> 'contract_version'::text) = 'qg-v7-execution-consent/2'::text) THEN jsonb_build_object('round', ((consent_block -> 'call'::text) -> 'round'::text), 'purpose', ((consent_block -> 'call'::text) -> 'purpose'::text), 'ordinal', ((consent_block -> 'call'::text) -> 'ordinal'::text))
    ELSE '{}'::jsonb
END)) IS TRUE)),
    CONSTRAINT m2_qg_v7_execution_consents_consent_block_check CHECK ((jsonb_typeof(consent_block) = 'object'::text)),
    CONSTRAINT m2_qg_v7_execution_consents_consent_block_check1 CHECK ((((consent_block @> '{"granted": true, "max_attempts": 1, "automatic_retries": false}'::jsonb) AND ((consent_block ->> 'contract_version'::text) = ANY (ARRAY['qg-v7-execution-consent/1'::text, 'qg-v7-execution-consent/2'::text]))) IS TRUE)),
    CONSTRAINT m2_qg_v7_execution_consents_consent_digest_check CHECK ((consent_digest ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_execution_consents_context_packet_hash_check CHECK ((context_packet_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_execution_consents_input_sha256_check CHECK ((input_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_execution_consents_manifest_sha256_check CHECK ((manifest_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_execution_consents_objective_id_check CHECK ((objective_id ~ '^(O0[1-6]|AO0[1-7])$'::text)),
    CONSTRAINT m2_qg_v7_execution_consents_prompt_sha256_check CHECK ((prompt_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_execution_consents_quantity_check CHECK (((quantity >= 1) AND (quantity <= 20))),
    CONSTRAINT m2_qg_v7_execution_consents_registry_authority_id_check CHECK ((registry_authority_id ~ '^[a-f0-9]{64}$'::text))
);

ALTER TABLE ONLY public.m2_qg_v7_execution_consents FORCE ROW LEVEL SECURITY;


--
-- Name: m2_qg_v7_pool_decisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_v7_pool_decisions (
    event_no bigint NOT NULL,
    event_id uuid NOT NULL,
    question_row_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    context_packet_hash text NOT NULL,
    question_sha256 text NOT NULL,
    action text NOT NULL,
    expected_option_codes jsonb NOT NULL,
    rationale text NOT NULL,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_qg_v7_pool_decisions_action_check CHECK ((action = ANY (ARRAY['SELECT'::text, 'CONFIRM'::text, 'DESELECT'::text]))),
    CONSTRAINT m2_qg_v7_pool_decisions_expected_option_codes_check CHECK ((jsonb_typeof(expected_option_codes) = 'array'::text)),
    CONSTRAINT m2_qg_v7_pool_decisions_rationale_check CHECK ((length(TRIM(BOTH FROM rationale)) > 0))
);

ALTER TABLE ONLY public.m2_qg_v7_pool_decisions FORCE ROW LEVEL SECURITY;


--
-- Name: m2_qg_v7_questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_v7_questions (
    question_row_id uuid NOT NULL,
    run_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    objective_id text NOT NULL,
    temp_key text NOT NULL,
    question_sha256 character(64) NOT NULL,
    question_json jsonb NOT NULL,
    state text DEFAULT 'UNDER_REVIEW'::text NOT NULL,
    decided_by uuid,
    decided_at timestamp with time zone,
    decision_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_qg_v7_questions_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_qg_v7_questions_decision_complete CHECK ((((state = 'UNDER_REVIEW'::text) AND (decided_by IS NULL) AND (decided_at IS NULL)) OR ((state <> 'UNDER_REVIEW'::text) AND (decided_by IS NOT NULL) AND (decided_at IS NOT NULL)))),
    CONSTRAINT m2_qg_v7_questions_objective_id_check CHECK ((objective_id ~ '^(O0[1-6]|AO0[1-7])$'::text)),
    CONSTRAINT m2_qg_v7_questions_question_sha256_check CHECK ((question_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_questions_state_check CHECK ((state = ANY (ARRAY['UNDER_REVIEW'::text, 'APPROVED'::text, 'REJECTED'::text]))),
    CONSTRAINT m2_qg_v7_questions_temp_key_check CHECK ((temp_key ~ '^TMP_[A-Z0-9_]{1,48}$'::text))
);

ALTER TABLE ONLY public.m2_qg_v7_questions FORCE ROW LEVEL SECURITY;


--
-- Name: m2_qg_v7_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_qg_v7_runs (
    run_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    context_id uuid NOT NULL,
    context_packet_hash character(64) NOT NULL,
    bcb_fingerprint character(64) NOT NULL,
    instrument_id uuid NOT NULL,
    instrument_version text NOT NULL,
    bank_fingerprint character(64) NOT NULL,
    input_sha256 character(64) NOT NULL,
    output_sha256 character(64) NOT NULL,
    prompt_version text NOT NULL,
    prompt_sha256 character(64) NOT NULL,
    qg_authorization_id uuid NOT NULL,
    execution_mode text NOT NULL,
    model_provider text NOT NULL,
    model_requested text NOT NULL,
    model_returned text,
    contract_version text NOT NULL,
    input_adapter_version text NOT NULL,
    receipt_json jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_qg_v7_runs_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_qg_v7_runs_bank_fingerprint_check CHECK ((bank_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_runs_bcb_fingerprint_check CHECK ((bcb_fingerprint ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_runs_context_packet_hash_check CHECK ((context_packet_hash ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_runs_execution_mode_check CHECK ((execution_mode = ANY (ARRAY['LIVE'::text, 'SIMULATED'::text, 'DETERMINISTIC'::text]))),
    CONSTRAINT m2_qg_v7_runs_input_sha256_check CHECK ((input_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_runs_output_sha256_check CHECK ((output_sha256 ~ '^[a-f0-9]{64}$'::text)),
    CONSTRAINT m2_qg_v7_runs_prompt_sha256_check CHECK ((prompt_sha256 ~ '^[a-f0-9]{64}$'::text))
);

ALTER TABLE ONLY public.m2_qg_v7_runs FORCE ROW LEVEL SECURITY;


--
-- Name: m2_research_clarifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_research_clarifications (
    objective_id uuid NOT NULL,
    limitation text NOT NULL,
    broader_objective text,
    CONSTRAINT m2_research_clarifications_broader_objective_check CHECK (((length(TRIM(BOTH FROM broader_objective)) >= 1) AND (length(TRIM(BOTH FROM broader_objective)) <= 1000))),
    CONSTRAINT m2_research_clarifications_limitation_check CHECK ((length(TRIM(BOTH FROM limitation)) > 0))
);


--
-- Name: m2_research_objective_sources; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_research_objective_sources (
    objective_id uuid NOT NULL,
    provenance jsonb NOT NULL,
    CONSTRAINT m2_research_objective_sources_provenance_check CHECK ((jsonb_typeof(provenance) = 'object'::text))
);


--
-- Name: m2_research_revisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_research_revisions (
    parent_id uuid NOT NULL,
    child_id uuid NOT NULL,
    action text NOT NULL,
    CONSTRAINT m2_research_revisions_action_check CHECK ((action = ANY (ARRAY['CLARIFY'::text, 'EXPLORE'::text])))
);


--
-- Name: m2_restored_v3_justification_decisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_restored_v3_justification_decisions (
    decision_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    assessment_revision integer CONSTRAINT m2_restored_v3_justification_decis_assessment_revision_not_null NOT NULL,
    finding_key character varying(16) NOT NULL,
    objective_id character varying(4) NOT NULL,
    objective_catalogue_version character varying(100) CONSTRAINT m2_restored_v3_justificatio_objective_catalogue_versio_not_null NOT NULL,
    context_id uuid NOT NULL,
    rules_source_sha256 character(64) CONSTRAINT m2_restored_v3_justification_decis_rules_source_sha256_not_null NOT NULL,
    justification_sha256 character(64) CONSTRAINT m2_restored_v3_justification_deci_justification_sha256_not_null NOT NULL,
    context_packet_hash character(64) CONSTRAINT m2_restored_v3_justification_decis_context_packet_hash_not_null NOT NULL,
    decision character varying(8) NOT NULL,
    decided_by uuid NOT NULL,
    decided_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT m2_restored_v3_justification_decision_assessment_revision_check CHECK ((assessment_revision >= 0)),
    CONSTRAINT m2_restored_v3_justification_decisions_check CHECK (((((finding_key)::text = 'BP03'::text) AND ((objective_id)::text = 'AO01'::text)) OR (((finding_key)::text = 'BP05'::text) AND ((objective_id)::text = 'AO03'::text)) OR (((finding_key)::text = 'BP07'::text) AND ((objective_id)::text = 'AO02'::text)) OR (((objective_id)::text ~ '^AO0[4-7]$'::text) AND (length((finding_key)::text) > 0)))),
    CONSTRAINT m2_restored_v3_justification_decisions_check1 CHECK (((rules_source_sha256 ~ '^[0-9a-f]{64}$'::text) AND (justification_sha256 ~ '^[0-9a-f]{64}$'::text) AND (context_packet_hash ~ '^[0-9a-f]{64}$'::text))),
    CONSTRAINT m2_restored_v3_justification_decisions_decision_check CHECK (((decision)::text = ANY (ARRAY[('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text])))
);

ALTER TABLE ONLY public.m2_restored_v3_justification_decisions FORCE ROW LEVEL SECURITY;


--
-- Name: m2_review_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_review_events (
    id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    actor_user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_m2_review_revision CHECK ((assessment_revision >= 0))
);


--
-- Name: m2_review_question_versions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.m2_review_question_versions (
    id uuid NOT NULL,
    objective_id uuid NOT NULL,
    source_receipt text NOT NULL,
    question text NOT NULL,
    options jsonb NOT NULL,
    supersedes uuid
);


--
-- Name: ml_explanation_cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ml_explanation_cache (
    cache_key character varying(64) NOT NULL,
    property_id character varying(40) NOT NULL,
    model_name character varying(120) NOT NULL,
    model_version character varying(160),
    artifact_sha256 character varying(64),
    background_sha256 character varying(64),
    method character varying(40) DEFAULT 'permutation'::character varying NOT NULL,
    status character varying(16) DEFAULT 'pending'::character varying NOT NULL,
    payload text,
    reason text,
    attempt_count integer DEFAULT 0 NOT NULL,
    claimed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: osm2pgsql_properties; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.osm2pgsql_properties (
    property text NOT NULL,
    value text NOT NULL
);


--
-- Name: pf_gtfs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pf_gtfs (
    rid integer,
    subject_id text,
    state text,
    weekday_transit_routes_500m_walk integer,
    weekday_transit_routes_1km_walk integer,
    weekday_departures_500m_walk_am numeric,
    weekday_departures_500m_walk_pm numeric,
    weekend_departures_500m_walk_am numeric,
    nearest_stop_weekday_departures_am bigint,
    nearest_stop_weekday_departures_pm bigint,
    nearest_stop_median_headway_am_min double precision,
    transit_service_span_weekday_h double precision,
    transit_modes_reachable_500m integer,
    transit_modes_reachable_500m_detail text,
    nearest_stop_walk_m double precision,
    nearest_stop_dk text,
    facilities_500m bigint,
    facilities_500m_with_timetable bigint
);


--
-- Name: pf_road; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pf_road (
    rid integer,
    subject_id text,
    state text,
    nearest_major_road_m double precision,
    road_intersection_count_500m integer,
    road_intersection_density_500m_km2 integer,
    road_length_density_500m_km_km2 numeric,
    road_length_density_1km_km_km2 numeric,
    ors_city_baseline_drive_min double precision,
    ors_city_baseline_drive_km double precision,
    ors_city_detour_ratio double precision,
    road_access_quality_flag boolean,
    road_status text,
    buf5_km2 double precision,
    buf10_km2 double precision
);


--
-- Name: pf_transit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pf_transit (
    rid integer,
    subject_id text,
    state text,
    nearest_bus_stop_walk_m numeric,
    nearest_bus_stop_walk_min numeric,
    nearest_rail_station_walk_m numeric,
    nearest_rail_station_walk_min numeric,
    nearest_transit_walk_m numeric,
    nearest_transit_walk_min numeric,
    bus_stops_500m_walk integer,
    bus_stops_1km_walk integer,
    rail_stations_1km_walk integer,
    transit_stops_500m_walk integer,
    transit_stops_1km_walk integer,
    nearest_transit_mode text,
    nearest_transit_name text,
    nearest_transit_feeds text,
    nearest_transit_mode_detail text,
    nearest_bus_from_extended_search boolean,
    nearest_rail_from_extended_search boolean,
    nearest_transit_from_extended_search boolean,
    search_complete boolean
);


--
-- Name: planet_osm_nodes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planet_osm_nodes (
    id bigint NOT NULL,
    lat integer NOT NULL,
    lon integer NOT NULL,
    tags jsonb
);


--
-- Name: planet_osm_rels; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planet_osm_rels (
    id bigint NOT NULL,
    members jsonb NOT NULL,
    tags jsonb
);


--
-- Name: planet_osm_ways; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planet_osm_ways (
    id bigint NOT NULL,
    nodes bigint[] NOT NULL,
    tags jsonb
);


--
-- Name: population_malaysia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.population_malaysia (
    date date,
    sex text,
    age text,
    ethnicity text,
    population double precision
);


--
-- Name: pp_ls_drive10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pp_ls_drive10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: pp_ls_walk10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pp_ls_walk10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: pp_wp_drive10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pp_wp_drive10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: pp_wp_drive15; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pp_wp_drive15 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: pp_wp_walk10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pp_wp_walk10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: pp_wp_walk15; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pp_wp_walk15 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: pr_done; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_done (
    rid integer NOT NULL,
    secs double precision,
    status text
);


--
-- Name: pr_hit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_hit (
    rid integer,
    dk text,
    walk_m double precision,
    walk_net_m double precision,
    access_stub_m double precision,
    walk_s double precision,
    walk_min double precision,
    beyond_1km_tree boolean,
    modes text,
    has_bus boolean,
    has_rail boolean,
    feeds text,
    name text,
    details text
);


--
-- Name: pr_walk_iso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_walk_iso (
    rid integer NOT NULL,
    w_vid integer,
    w_comp bigint,
    w_snap_m double precision,
    n_nodes integer,
    max_sec double precision,
    far_m double precision,
    deg_window double precision,
    hit_stops integer,
    status text,
    computed_at text
);


--
-- Name: pr_wd_hit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_wd_hit (
    rid integer NOT NULL,
    canon_uid text NOT NULL,
    dist_m double precision,
    stub_m double precision
);


--
-- Name: pr_wd_hit_x; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_wd_hit_x (
    rid integer NOT NULL,
    canon_uid text NOT NULL,
    dist_m double precision,
    stub_m double precision,
    sec double precision
);


--
-- Name: pr_wt_reach; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_wt_reach (
    rid integer NOT NULL,
    vid integer NOT NULL,
    sec double precision
);


--
-- Name: pr_xdone; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_xdone (
    rid integer NOT NULL,
    secs double precision,
    stops integer
);


--
-- Name: psense_assign; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_assign (
    id integer,
    target integer,
    sec integer,
    wsec integer,
    fwd integer,
    back integer
);


--
-- Name: psense_comp_strong; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_comp_strong (
    seq bigint,
    component bigint,
    node bigint
);


--
-- Name: psense_comp_und; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_comp_und (
    seq bigint,
    component bigint,
    node bigint
);


--
-- Name: psense_comp_walk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_comp_walk (
    seq bigint,
    component bigint,
    node bigint
);


--
-- Name: psense_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_links (
    subject_id text,
    facility_id text,
    rid integer,
    distance_m double precision,
    distance_method text,
    distance_band text,
    facility_type text,
    access_class text,
    capacity_bays_known integer,
    park_and_ride boolean,
    source_kind text,
    eligible_for_count boolean,
    exclusion_reason text,
    provenance text
);


--
-- Name: psense_links_pair; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_links_pair (
    subject_id text,
    facility_id text,
    rid integer,
    distance_m double precision,
    distance_method text,
    distance_band text,
    facility_type text,
    access_class text,
    capacity_bays_known integer,
    park_and_ride boolean,
    source_kind text,
    eligible_for_count boolean,
    exclusion_reason text
);


--
-- Name: psense_nearest_station; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_nearest_station (
    subject_id text,
    sid integer,
    station_name text,
    station_type text,
    straight_m double precision,
    transit_selection text
);


--
-- Name: psense_oneway_rev; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_oneway_rev (
    osm_id bigint
);


--
-- Name: psense_parking_features; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_parking_features (
    subject_id text,
    row_no integer,
    f_200 integer,
    f_500 integer,
    f_1km integer,
    f_2km integer,
    f_3km integer,
    pub_500 integer,
    pub_1km integer,
    cust_500 integer,
    nearest_m double precision,
    nearest_pub_m double precision,
    bays_200 bigint,
    bays_500 bigint,
    bays_1km bigint,
    cap_known_500 integer,
    pnr_1km integer,
    n_type text,
    n_access text
);


--
-- Name: psense_routes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_routes (
    subject_id text NOT NULL,
    kind text NOT NULL,
    status text,
    distance_m double precision,
    duration_s double precision,
    nedges integer,
    origin_snap_m double precision,
    dest_snap_m double precision,
    straight_m double precision,
    computed_at text,
    profile text,
    attempts integer
);


--
-- Name: psense_snap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_snap (
    grp text NOT NULL,
    vid integer NOT NULL,
    snap_m double precision,
    profile text NOT NULL,
    role text,
    comp bigint
);


--
-- Name: psense_vkey; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_vkey (
    x numeric,
    y numeric,
    vid integer
);


--
-- Name: pz_geo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pz_geo (
    subject_id text NOT NULL,
    state_dosm text,
    latitude double precision,
    longitude double precision,
    gadm_state_name text,
    gadm_admin2_names text,
    gadm_admin2_hasc text,
    n_containing_gadm_admin2 integer,
    n_gadm_admin2_within_1km integer,
    osm_state_name text,
    osm_admin6_names text,
    osm_admin8_municipality text,
    osm_admin8_place text,
    n_containing_osm_admin6 integer,
    dosm_district_key_gadm text,
    dosm_district_key_osm text,
    dosm_district_canonical text,
    dosm_state_canonical text,
    crosswalk_status_gadm text,
    crosswalk_method_gadm text,
    crosswalk_status_osm text,
    crosswalk_method_osm text,
    state_label_agrees text,
    boundary_agreement text,
    geo_match_status text,
    geo_match_method text,
    missing_reason text,
    boundary_source text,
    km_to_nearest_gadm_admin2 double precision
);


--
-- Name: pz_landscan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pz_landscan (
    k text NOT NULL,
    px500 bigint,
    v500 bigint,
    s500 double precision,
    g500 double precision,
    px1000 bigint,
    v1000 bigint,
    s1000 double precision,
    g1000 double precision,
    px2000 bigint,
    v2000 bigint,
    s2000 double precision,
    g2000 double precision,
    px3000 bigint,
    v3000 bigint,
    s3000 double precision,
    g3000 double precision,
    dup_pixels integer
);


--
-- Name: pz_pop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pz_pop (
    subject_id text,
    subject_name text,
    state_dosm text,
    latitude double precision,
    longitude double precision,
    coord_key text,
    dup_count integer,
    coord_shared_by bigint,
    px500 bigint,
    v500 bigint,
    s500 double precision,
    g500 double precision,
    px1000 bigint,
    v1000 bigint,
    s1000 double precision,
    g1000 double precision,
    px2000 bigint,
    v2000 bigint,
    s2000 double precision,
    g2000 double precision,
    px3000 bigint,
    v3000 bigint,
    s3000 double precision,
    g3000 double precision,
    wp_dup_pixels integer,
    l_px500 bigint,
    l_v500 bigint,
    l_s500 double precision,
    l_px1000 bigint,
    l_v1000 bigint,
    l_s1000 double precision,
    l_px2000 bigint,
    l_v2000 bigint,
    l_s2000 double precision,
    l_px3000 bigint,
    l_v3000 bigint,
    l_s3000 double precision,
    ls_dup_pixels integer
);


--
-- Name: pz_worldpop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pz_worldpop (
    k text NOT NULL,
    px500 bigint,
    v500 bigint,
    s500 double precision,
    g500 double precision,
    px1000 bigint,
    v1000 bigint,
    s1000 double precision,
    g1000 double precision,
    px2000 bigint,
    v2000 bigint,
    s2000 double precision,
    g2000 double precision,
    px3000 bigint,
    v3000 bigint,
    s3000 double precision,
    g3000 double precision,
    dup_pixels integer
);


--
-- Name: pzu_landscan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pzu_landscan (
    k text NOT NULL,
    px500 bigint,
    v500 bigint,
    s500 double precision,
    g500 double precision,
    px1000 bigint,
    v1000 bigint,
    s1000 double precision,
    g1000 double precision,
    px2000 bigint,
    v2000 bigint,
    s2000 double precision,
    g2000 double precision,
    px3000 bigint,
    v3000 bigint,
    s3000 double precision,
    g3000 double precision,
    dup_pixels integer
);


--
-- Name: pzu_worldpop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pzu_worldpop (
    k text NOT NULL,
    px500 bigint,
    v500 bigint,
    s500 double precision,
    g500 double precision,
    px1000 bigint,
    v1000 bigint,
    s1000 double precision,
    g1000 double precision,
    px2000 bigint,
    v2000 bigint,
    s2000 double precision,
    g2000 double precision,
    px3000 bigint,
    v3000 bigint,
    s3000 double precision,
    g3000 double precision,
    dup_pixels integer
);


--
-- Name: state_hies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.state_hies (
    date date NOT NULL,
    state character varying(100) NOT NULL,
    income_mean numeric(12,2),
    income_median numeric(12,2),
    expenditure_mean numeric(12,2),
    gini numeric(6,4),
    poverty numeric(6,3),
    CONSTRAINT state_hies_expenditure_check CHECK (((expenditure_mean IS NULL) OR (expenditure_mean >= (0)::numeric))),
    CONSTRAINT state_hies_gini_check CHECK (((gini IS NULL) OR ((gini >= (0)::numeric) AND (gini <= (1)::numeric)))),
    CONSTRAINT state_hies_income_mean_check CHECK (((income_mean IS NULL) OR (income_mean >= (0)::numeric))),
    CONSTRAINT state_hies_income_median_check CHECK (((income_median IS NULL) OR (income_median >= (0)::numeric))),
    CONSTRAINT state_hies_poverty_check CHECK (((poverty IS NULL) OR ((poverty >= (0)::numeric) AND (poverty <= (100)::numeric))))
);


--
-- Name: state_population; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.state_population (
    state character varying(100) NOT NULL,
    date date NOT NULL,
    population_persons bigint NOT NULL,
    CONSTRAINT state_population_pop_check CHECK ((population_persons >= 0))
);


--
-- Name: sw_positive_fnb_population_features; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sw_positive_fnb_population_features (
    subject_id text NOT NULL,
    sample_class text,
    subject_name text,
    state_dosm text,
    district text,
    latitude text,
    longitude text,
    coordinate_source text,
    coordinate_quality text,
    pop_500m double precision,
    pop_1000m double precision,
    pop_2000m double precision,
    pop_3000m double precision,
    pop_density_1km_km2 double precision,
    worldpop_coverage_500m_pct double precision,
    worldpop_coverage_1000m_pct double precision,
    worldpop_coverage_2000m_pct double precision,
    worldpop_coverage_3000m_pct double precision,
    landscan_ambient_pop_500m double precision,
    landscan_ambient_pop_1000m double precision,
    landscan_ambient_pop_2000m double precision,
    landscan_ambient_pop_3000m double precision,
    landscan_coverage_500m_pct double precision,
    landscan_coverage_1000m_pct double precision,
    landscan_coverage_2000m_pct double precision,
    landscan_coverage_3000m_pct double precision,
    worldpop_processing_status text,
    landscan_processing_status text,
    landscan_quality_flag text,
    landscan_ml_training_eligible text,
    population_coordinate_evidence_status text,
    population_district_key text,
    population_analysis_status text,
    worldpop_source text,
    landscan_source text,
    worldpop_raster_version text,
    landscan_raster_table text,
    landscan_licence_status text,
    worldpop_calculated_at timestamp with time zone,
    landscan_calculated_at timestamp with time zone,
    calculation_method text,
    worldpop_valid_pixels_3000m integer,
    worldpop_window_pixels_3000m integer,
    worldpop_nodata_pixels_3000m integer,
    worldpop_calculation_method text,
    worldpop_pixel_inclusion_rule text,
    landscan_all_nodata_radii text,
    landscan_valid_pixels_3000m integer,
    landscan_window_pixels_3000m integer,
    landscan_buffer_metric text,
    landscan_pixel_inclusion_rule text,
    landscan_calculation_method text,
    landscan_zero_500m_reason text,
    district_match_method text,
    district_source text,
    district_quality_status text
);


--
-- Name: u955_landscan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.u955_landscan (
    k text NOT NULL,
    px500 bigint,
    v500 bigint,
    s500 double precision,
    g500 double precision,
    px1000 bigint,
    v1000 bigint,
    s1000 double precision,
    g1000 double precision,
    px2000 bigint,
    v2000 bigint,
    s2000 double precision,
    g2000 double precision,
    px3000 bigint,
    v3000 bigint,
    s3000 double precision,
    g3000 double precision,
    dup_pixels integer
);


--
-- Name: uf_gtfs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uf_gtfs (
    rid integer,
    subject_id text,
    state text,
    weekday_transit_routes_500m_walk integer,
    weekday_transit_routes_1km_walk integer,
    weekday_departures_500m_walk_am numeric,
    weekday_departures_500m_walk_pm numeric,
    weekend_departures_500m_walk_am numeric,
    nearest_stop_weekday_departures_am bigint,
    nearest_stop_weekday_departures_pm bigint,
    nearest_stop_median_headway_am_min double precision,
    transit_service_span_weekday_h double precision,
    transit_modes_reachable_500m integer,
    transit_modes_reachable_500m_detail text,
    nearest_stop_walk_m double precision,
    nearest_stop_dk text,
    facilities_500m bigint,
    facilities_500m_with_timetable bigint
);


--
-- Name: uf_road; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uf_road (
    rid integer,
    subject_id text,
    state text,
    nearest_major_road_m double precision,
    road_intersection_count_500m integer,
    road_intersection_density_500m_km2 integer,
    road_length_density_500m_km_km2 numeric,
    road_length_density_1km_km_km2 numeric,
    ors_city_baseline_drive_min double precision,
    ors_city_baseline_drive_km double precision,
    ors_city_detour_ratio double precision,
    road_access_quality_flag boolean,
    road_status text,
    buf5_km2 double precision,
    buf10_km2 double precision
);


--
-- Name: uf_transit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uf_transit (
    rid integer,
    subject_id text,
    state text,
    nearest_bus_stop_walk_m numeric,
    nearest_bus_stop_walk_min numeric,
    nearest_rail_station_walk_m numeric,
    nearest_rail_station_walk_min numeric,
    nearest_transit_walk_m numeric,
    nearest_transit_walk_min numeric,
    bus_stops_500m_walk integer,
    bus_stops_1km_walk integer,
    rail_stations_1km_walk integer,
    transit_stops_500m_walk integer,
    transit_stops_1km_walk integer,
    nearest_transit_mode text,
    nearest_transit_name text,
    nearest_transit_feeds text,
    nearest_transit_mode_detail text,
    nearest_bus_from_extended_search boolean,
    nearest_rail_from_extended_search boolean,
    nearest_transit_from_extended_search boolean,
    search_complete boolean
);


--
-- Name: ug_calendar; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_calendar (
    feed text,
    service_id text,
    start_date text,
    end_date text,
    mon integer,
    tue integer,
    wed integer,
    thu integer,
    fri integer,
    sat integer,
    sun integer
);


--
-- Name: ug_calendar_date; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_calendar_date (
    feed text,
    service_id text,
    ymd text,
    exc integer
);


--
-- Name: ug_feed; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_feed (
    feed text NOT NULL,
    agency text,
    zip_path text,
    sha256 text,
    bytes bigint,
    files integer,
    stops integer,
    routes integer,
    trips integer,
    stop_times integer,
    calendar_rows integer,
    calendar_dates integer,
    frequencies_present boolean,
    service_start text,
    service_end text,
    route_types text,
    retrieved_at text,
    validation text
);


--
-- Name: ug_route; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_route (
    feed text NOT NULL,
    route_id text NOT NULL,
    route_type integer,
    mode text,
    mode_detail text,
    short_name text,
    long_name text,
    agency text
);


--
-- Name: ug_service_date; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_service_date (
    feed text,
    service_id text,
    ymd text
);


--
-- Name: ug_stop_snap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_stop_snap (
    canon_uid text,
    canon_name text,
    vid integer,
    snap_m double precision
);


--
-- Name: ug_stop_time; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_stop_time (
    feed text,
    trip_id text,
    stop_uid text,
    arrival_s integer,
    departure_s integer,
    seq text,
    pickup text,
    dropoff text
);


--
-- Name: ug_trip; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_trip (
    feed text,
    trip_id text,
    route_id text,
    service_id text
);


--
-- Name: up_ls_drive10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.up_ls_drive10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: up_ls_walk10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.up_ls_walk10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: up_wp_drive10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.up_wp_drive10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: up_wp_drive15; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.up_wp_drive15 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: up_wp_walk10; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.up_wp_walk10 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: up_wp_walk15; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.up_wp_walk15 (
    rid integer,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text
);


--
-- Name: ur_comp; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_comp (
    grp text,
    component bigint,
    n bigint
);


--
-- Name: ur_done; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_done (
    rid integer NOT NULL,
    secs double precision,
    status text
);


--
-- Name: ur_fac_route; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_fac_route (
    dk text,
    ymd text,
    route_uid text,
    mode text
);


--
-- Name: ur_fac_service; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_fac_service (
    dk text,
    modes text,
    details text,
    routes_wd bigint,
    routes_we bigint,
    dep_am bigint,
    dep_pm bigint,
    dep_am_we bigint,
    dep_all bigint,
    med_headway_am double precision,
    span_wd_h double precision,
    first_dep_hm text,
    last_dep_hm text
);


--
-- Name: ur_hit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_hit (
    rid integer,
    dk text,
    walk_m double precision,
    walk_net_m double precision,
    access_stub_m double precision,
    walk_s double precision,
    walk_min double precision,
    beyond_1km_tree boolean,
    modes text,
    has_bus boolean,
    has_rail boolean,
    feeds text,
    name text,
    details text
);


--
-- Name: ur_routes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_routes (
    dk text,
    ymd text,
    routes bigint
);


--
-- Name: ur_walk_iso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_walk_iso (
    rid integer NOT NULL,
    w_vid integer,
    w_comp bigint,
    w_snap_m double precision,
    n_nodes integer,
    max_sec double precision,
    far_m double precision,
    deg_window double precision,
    hit_stops integer,
    status text,
    computed_at text
);


--
-- Name: ur_wd_hit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_wd_hit (
    rid integer NOT NULL,
    canon_uid text NOT NULL,
    dist_m double precision,
    stub_m double precision
);


--
-- Name: ur_wd_hit_x; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_wd_hit_x (
    rid integer NOT NULL,
    canon_uid text NOT NULL,
    dist_m double precision,
    stub_m double precision,
    sec double precision
);


--
-- Name: ur_wt_reach; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_wt_reach (
    rid integer NOT NULL,
    vid integer NOT NULL,
    sec double precision
);


--
-- Name: ur_xdone; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_xdone (
    rid integer NOT NULL,
    secs double precision,
    stops integer
);


--
-- Name: user_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_tokens (
    token_id character varying(12) NOT NULL,
    user_id uuid NOT NULL,
    token_type character varying(30) NOT NULL,
    token_hash character varying(255) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    last_activity timestamp with time zone,
    ip_address character varying(45),
    user_agent character varying,
    is_revoked boolean NOT NULL,
    revoked_at timestamp with time zone,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id uuid NOT NULL,
    full_name character varying,
    email character varying(255) NOT NULL,
    phone_number character varying(20),
    role character varying(20) NOT NULL,
    profile_picture_url character varying,
    account_status character varying(20) NOT NULL,
    email_verified boolean NOT NULL,
    last_login timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: worldpop_2025_constrained; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.worldpop_2025_constrained (
    rid integer NOT NULL,
    rast public.raster,
    filename text,
    CONSTRAINT enforce_height_rast CHECK ((public.st_height(rast) = 128)),
    CONSTRAINT enforce_nodata_values_rast CHECK ((public._raster_constraint_nodata_values(rast) = '{-99999.0000000000}'::numeric[])),
    CONSTRAINT enforce_num_bands_rast CHECK ((public.st_numbands(rast) = 1)),
    CONSTRAINT enforce_out_db_rast CHECK ((public._raster_constraint_out_db(rast) = '{f}'::boolean[])),
    CONSTRAINT enforce_pixel_types_rast CHECK ((public._raster_constraint_pixel_types(rast) = '{32BF}'::text[])),
    CONSTRAINT enforce_same_alignment_rast CHECK (public.st_samealignment(rast, '010000000051FB12B3814E4B3F51FB12B3814E4BBF06ABF3E9EE3A5D40C234E3CC1E851D4000000000000000000000000000000000E610000001000100'::public.raster)),
    CONSTRAINT enforce_scalex_rast CHECK ((round((public.st_scalex(rast))::numeric, 10) = round(0.00083333333, 10))),
    CONSTRAINT enforce_scaley_rast CHECK ((round((public.st_scaley(rast))::numeric, 10) = round((- 0.00083333333), 10))),
    CONSTRAINT enforce_srid_rast CHECK ((public.st_srid(rast) = 4326)),
    CONSTRAINT enforce_width_rast CHECK ((public.st_width(rast) = 128))
);


--
-- Name: recovery_values; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.recovery_values (
    subject_id text NOT NULL,
    sample_class text,
    column_name text NOT NULL,
    matrix_value text,
    production_value text,
    recovered_value text,
    final_value text,
    method text,
    status text,
    notes text
);


--
-- Name: rx_availability_1849; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_availability_1849 (
    subject_id text NOT NULL,
    track text,
    property_id text,
    source_platform text,
    source_listing_id text,
    source_url text,
    availability_status text,
    status_source text,
    checked_at text,
    decided_at timestamp with time zone,
    notes text
);


--
-- Name: rx_characteristics_955; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_characteristics_955 (
    subject_id text NOT NULL,
    property_id text,
    source_listing_id text,
    floor_level text,
    floor_evidence text,
    unit_position text,
    position_evidence text,
    frontage_ft numeric,
    frontage_evidence text,
    depth_ft numeric,
    depth_evidence text,
    land_area_sqft numeric,
    land_evidence text,
    tenure text,
    tenure_evidence text,
    facing_direction text,
    facing_evidence text
);


--
-- Name: rx_competitor_category_map; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_competitor_category_map (
    source_column text NOT NULL,
    raw_value text NOT NULL,
    normalized_class text NOT NULL,
    rule text NOT NULL,
    n_records bigint
);


--
-- Name: rx_competitor_dedupe; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_competitor_dedupe (
    candidate_id bigint NOT NULL,
    source_name_raw text,
    brand text,
    outlet_category text,
    decision text,
    canonical_candidate_id bigint,
    canonical_name text,
    tier text,
    nearest_twin_m double precision,
    match_basis text,
    category_conflict boolean,
    notes text,
    decided_at timestamp with time zone DEFAULT now()
);


--
-- Name: rx_competitor_features_1849; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_competitor_features_1849 (
    subject_id text NOT NULL,
    track text,
    fnb_competitors_500m numeric,
    fnb_competitors_1000m numeric,
    fnb_competitors_2000m numeric,
    fnb_competitors_3000m numeric,
    competitor_density_500m numeric,
    competitor_density_1000m numeric,
    restaurant_count_500m numeric,
    restaurant_count_1000m numeric,
    restaurant_count_2000m numeric,
    restaurant_count_3000m numeric,
    cafe_count_500m numeric,
    cafe_count_1000m numeric,
    cafe_count_2000m numeric,
    cafe_count_3000m numeric,
    fast_food_count_500m numeric,
    fast_food_count_1000m numeric,
    fast_food_count_2000m numeric,
    fast_food_count_3000m numeric,
    bakery_pastry_count_500m numeric,
    bakery_pastry_count_1000m numeric,
    bakery_pastry_count_2000m numeric,
    bakery_pastry_count_3000m numeric,
    beverage_tea_coffee_count_500m numeric,
    beverage_tea_coffee_count_1000m numeric,
    beverage_tea_coffee_count_2000m numeric,
    beverage_tea_coffee_count_3000m numeric,
    ice_cream_dessert_count_500m numeric,
    ice_cream_dessert_count_1000m numeric,
    ice_cream_dessert_count_2000m numeric,
    ice_cream_dessert_count_3000m numeric,
    bar_pub_count_500m numeric,
    bar_pub_count_1000m numeric,
    bar_pub_count_2000m numeric,
    bar_pub_count_3000m numeric,
    food_court_count_500m numeric,
    food_court_count_1000m numeric,
    food_court_count_2000m numeric,
    food_court_count_3000m numeric,
    kiosk_count_500m numeric,
    kiosk_count_1000m numeric,
    kiosk_count_2000m numeric,
    kiosk_count_3000m numeric,
    canteen_count_500m numeric,
    canteen_count_1000m numeric,
    canteen_count_2000m numeric,
    canteen_count_3000m numeric,
    non_fnb_count_500m numeric,
    non_fnb_count_1000m numeric,
    non_fnb_count_2000m numeric,
    non_fnb_count_3000m numeric,
    unclassified_fnb_count_500m numeric,
    unclassified_fnb_count_1000m numeric,
    unclassified_fnb_count_2000m numeric,
    unclassified_fnb_count_3000m numeric,
    bakery_dessert_beverage_count_500m numeric,
    bakery_dessert_beverage_count_1000m numeric,
    bakery_dessert_beverage_count_2000m numeric,
    bakery_dessert_beverage_count_3000m numeric,
    nearest_competitor_id text,
    nearest_competitor_name text,
    nearest_competitor_category text,
    nearest_competitor_distance_m numeric,
    nearest_cafe_m numeric,
    nearest_bakery_dessert_beverage_m numeric,
    nearest_beverage_tea_coffee_m numeric,
    nearest_restaurant_m numeric,
    fnb_category_verified text,
    fnb_operating_verified text
);


--
-- Name: rx_competitor_outlets; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_competitor_outlets (
    candidate_id bigint NOT NULL,
    source_name_raw text,
    brand text,
    outlet_category text,
    source_primary_tag text,
    fnb_class text,
    rule text,
    evidence text,
    is_beverage boolean,
    is_kiosk boolean,
    fnb_classification_label text,
    operating_status text,
    pu_label text,
    duplicate_resolution_status text,
    dedupe_decision text,
    permitted_for_ml_dataset boolean
);


--
-- Name: rx_density_955; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_density_955 (
    subject_id text NOT NULL,
    property_id text,
    nearby_properties_500m integer,
    nearby_properties_1km integer,
    nearby_properties_2km integer,
    nearby_properties_3km integer,
    sample_listing_density_per_km2_500m numeric,
    sample_listing_density_per_km2_1km numeric,
    sample_listing_density_per_km2_2km numeric,
    sample_listing_density_per_km2_3km numeric,
    density_basis text,
    market_wide_density_per_km2 text,
    market_denominator_available boolean
);


--
-- Name: rx_feature; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_feature (
    track text NOT NULL,
    rid integer NOT NULL,
    subject_id text,
    column_name text NOT NULL,
    value text
);


--
-- Name: rx_hit; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_hit (
    track text,
    rid integer,
    dk text,
    walk_m double precision,
    walk_net_m double precision,
    access_stub_m double precision,
    walk_s double precision,
    walk_min double precision,
    beyond_1km_tree boolean,
    modes text,
    has_bus boolean,
    has_rail boolean,
    feeds text,
    name text,
    details text
);


--
-- Name: rx_matrix_1849_recovered; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_matrix_1849_recovered (
    subject_id text NOT NULL,
    payload jsonb
);


--
-- Name: rx_parking_audit; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_parking_audit (
    topic text NOT NULL,
    value text NOT NULL,
    n_records bigint,
    meaning text,
    licence_note text
);


--
-- Name: rx_parking_recovery_1849; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_parking_recovery_1849 (
    subject_id text NOT NULL,
    track text,
    f_3km integer,
    nearest_m numeric,
    recovery_status text,
    nearest_facility_id text,
    nearest_facility_name text,
    nearest_parking_kind text,
    nearest_access_class text,
    notes text
);


--
-- Name: rx_q1_q5_scores_955; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_q1_q5_scores_955 (
    subject_id text NOT NULL,
    track text,
    size_class text,
    built_up_sqft double precision,
    availability_status text,
    availability_gate_state text,
    coordinate_quality text,
    q1_cafe_pressure_score double precision,
    q1_cafe_size_fit text,
    q1_beverage_pressure_score double precision,
    q2_dine_in_score double precision,
    q2_takeaway_score double precision,
    q2_delivery_state text,
    q3_nearby_residents_score double precision,
    q3_office_workers_score double precision,
    q3_students_score double precision,
    q3_shoppers_score double precision,
    q3_hospital_visitors_score double precision,
    q4_affordable_rental_score double precision,
    q4_low_competition_score double precision,
    q4_high_population_score double precision,
    q4_transit_accessibility_score double precision,
    q5_state text,
    default_profile_match_score double precision,
    pu_proxy_score_research_only double precision,
    computed_at timestamp with time zone
);


--
-- Name: rx_walk_iso; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_walk_iso (
    track text NOT NULL,
    rid integer NOT NULL,
    w_vid integer,
    w_comp bigint,
    w_snap_m double precision,
    n_nodes integer,
    max_sec double precision,
    far_m double precision,
    deg_window double precision,
    hit_stops integer,
    status text,
    computed_at text
);


--
-- Name: rx_wd_hit; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_wd_hit (
    track text NOT NULL,
    rid integer NOT NULL,
    canon_uid text NOT NULL,
    dist_m double precision,
    stub_m double precision
);


--
-- Name: rx_wd_hit_x; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_wd_hit_x (
    track text NOT NULL,
    rid integer NOT NULL,
    canon_uid text NOT NULL,
    dist_m double precision,
    stub_m double precision,
    sec double precision
);


--
-- Name: rx_worldpop_status; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_worldpop_status (
    track text NOT NULL,
    subject_id text NOT NULL,
    colname text NOT NULL,
    recovered_value text,
    status text,
    iso_source text,
    method text
);


--
-- Name: rx_wp_overlay; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_wp_overlay (
    track text NOT NULL,
    rid integer NOT NULL,
    subject_id text,
    colname text NOT NULL,
    pop double precision,
    cells_window integer,
    cells_valued integer,
    area_cover_frac double precision,
    method text,
    iso_source text,
    computed_at timestamp with time zone DEFAULT now()
);


--
-- Name: rx_wt_reach; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_wt_reach (
    track text NOT NULL,
    rid integer NOT NULL,
    vid integer NOT NULL,
    sec double precision
);


--
-- Name: status_1849; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.status_1849 (
    subject_id text NOT NULL,
    sample_class text,
    column_name text NOT NULL,
    matrix_value text,
    final_value text,
    status text,
    method text,
    notes text
);


--
-- Name: subject_features; Type: TABLE; Schema: sitewise_analytics; Owner: -
--

CREATE TABLE sitewise_analytics.subject_features (
    subject_id text NOT NULL,
    sample_class character(1) NOT NULL,
    canonical_property_id text,
    competitor_count_500m integer,
    competitor_count_1000m integer,
    cafe_count_500m integer,
    restaurant_count_500m integer,
    fast_food_count_500m integer,
    nearest_competitor_distance_m numeric,
    bus_stops_500m_walk integer,
    rail_stations_1km_walk integer,
    nearest_transit_walk_m numeric,
    nearest_major_road_m numeric,
    road_length_density_500m_km_km2 numeric,
    building_footprint_density_500m numeric,
    building_count_500m integer,
    parking_facilities_500m integer,
    nearest_parking_distance_m numeric,
    district_income_median_myr numeric,
    analysis_status text,
    parking_status text,
    reference_coverage text,
    self_exclusion_status text,
    feature_snapshot_at date,
    inventory_snapshot_at timestamp with time zone,
    source_file text NOT NULL,
    other_features jsonb DEFAULT '{}'::jsonb NOT NULL,
    imported_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT subject_features_sample_class_check CHECK ((sample_class = ANY (ARRAY['P'::bpchar, 'U'::bpchar])))
);


--
