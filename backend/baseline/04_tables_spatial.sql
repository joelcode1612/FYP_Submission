-- Generated from verified PostgreSQL 18.4 schema of Final_Location_Analysis.
-- Fresh-install baseline only. No credentials or owner information included.

-- Name: pois_master; Type: TABLE; Schema: demand_gen; Owner: -
--

CREATE TABLE demand_gen.pois_master (
    poi_pk text,
    source_platform text,
    element_type text,
    src_id text,
    name text,
    poi_category text,
    poi_subcategory text,
    original_category text,
    brand text,
    operator text,
    tags public.hstore,
    operating_status text,
    geometry_type text,
    longitude double precision,
    latitude double precision,
    rep_geom public.geometry(Point,4326),
    orig_geom public.geometry,
    orig_area_m2 double precision,
    addr_street text,
    addr_num text,
    state_canon text,
    district text,
    full_address text,
    license text,
    source_version text,
    source_observed_at text,
    collected_at text,
    poi_id text,
    dedup_status text,
    merged_source_ids text,
    verification_status text,
    active_for_analysis boolean,
    coordinate_precision text
);


--
-- Name: pois_raw; Type: TABLE; Schema: demand_gen; Owner: -
--

CREATE TABLE demand_gen.pois_raw (
    poi_pk text NOT NULL,
    source_platform text,
    element_type text,
    src_id text,
    name text,
    poi_category text,
    poi_subcategory text,
    original_category text,
    brand text,
    operator text,
    tags public.hstore,
    operating_status text,
    geometry_type text,
    longitude double precision,
    latitude double precision,
    rep_geom public.geometry(Point,4326),
    orig_geom public.geometry,
    orig_area_m2 double precision,
    addr_street text,
    addr_num text,
    state_canon text,
    district text,
    full_address text,
    license text,
    source_version text,
    source_observed_at text,
    collected_at text
);


--
-- Name: states; Type: TABLE; Schema: demand_gen; Owner: -
--

CREATE TABLE demand_gen.states (
    name text,
    way public.geometry(Geometry,4326),
    geom public.geometry(MultiPolygon,4326)
);


--
-- Name: subjects; Type: TABLE; Schema: demand_gen; Owner: -
--

CREATE TABLE demand_gen.subjects (
    subject_id text NOT NULL,
    sample_class text,
    subject_name text,
    state_dosm text,
    latitude double precision,
    longitude double precision,
    coordinate_source text,
    coordinate_quality text,
    operating_status_subject text,
    subject_category text,
    geom public.geometry(Point,4326),
    in_study_state boolean
);


--
-- Name: candidates; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.candidates (
    src_table text,
    src_osm_id bigint,
    source_record_id text,
    source_name_raw text,
    name_norm text,
    outlet_category text,
    source_category_raw text,
    source_cuisine_raw text,
    brand text,
    operator text,
    phone text,
    website text,
    opening_hours text,
    check_date text,
    disused_tag text,
    was_amenity_tag text,
    addr_street text,
    addr_number text,
    addr_city text,
    addr_postcode text,
    tags_hstore public.hstore,
    source_tags_raw public.hstore,
    source_primary_tag text,
    geom public.geometry(Point,4326),
    candidate_id bigint NOT NULL,
    collection_timestamp text
);


--
-- Name: candidates_candidate_id_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.candidates_candidate_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: candidates_candidate_id_seq; Type: SEQUENCE OWNED BY; Schema: fnb_a; Owner: -
--

ALTER SEQUENCE fnb_a.candidates_candidate_id_seq OWNED BY fnb_a.candidates.candidate_id;


--
-- Name: demand_pois; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.demand_pois (
    poi_id bigint,
    generator_type text,
    src_id text,
    geom public.geometry
);


--
-- Name: duplicate_review_review_id_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.duplicate_review_review_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: duplicate_review_review_id_seq; Type: SEQUENCE OWNED BY; Schema: fnb_a; Owner: -
--

ALTER SEQUENCE fnb_a.duplicate_review_review_id_seq OWNED BY fnb_a.duplicate_review.review_id;


--
-- Name: evidence_evidence_id_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.evidence_evidence_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evidence_evidence_id_seq; Type: SEQUENCE OWNED BY; Schema: fnb_a; Owner: -
--

ALTER SEQUENCE fnb_a.evidence_evidence_id_seq OWNED BY fnb_a.evidence.evidence_id;


--
-- Name: extraction_batches_batch_id_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.extraction_batches_batch_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: extraction_batches_batch_id_seq; Type: SEQUENCE OWNED BY; Schema: fnb_a; Owner: -
--

ALTER SEQUENCE fnb_a.extraction_batches_batch_id_seq OWNED BY fnb_a.extraction_batches.batch_id;


--
-- Name: fnb_outlet; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.fnb_outlet (
    outlet_id text NOT NULL,
    outlet_key bigint NOT NULL,
    source_provider text NOT NULL,
    source_licence text NOT NULL,
    usage_class text NOT NULL,
    permitted_for_ml_dataset boolean NOT NULL,
    source_table text,
    source_osm_id bigint,
    source_record_id text,
    outlet_name text NOT NULL,
    outlet_category text NOT NULL,
    source_category_raw text,
    source_cuisine_raw text,
    brand text,
    operator text,
    phone text,
    website text,
    opening_hours text,
    check_date text,
    addr_street text,
    addr_number text,
    addr_city text,
    addr_postcode text,
    latitude double precision,
    longitude double precision,
    geom public.geometry(Point,4326),
    coordinate_validation_status text NOT NULL,
    coordinate_precision text,
    source_geometry_type text,
    spatial_state character varying(15),
    spatial_district character varying(22),
    duplicate_resolution_status text,
    duplicate_group_size integer,
    study_region text,
    in_target_region boolean NOT NULL,
    main_category text,
    main_category_review_reason text,
    in_main_scope boolean,
    scope_version text,
    source_tags jsonb,
    source_collection_timestamp text,
    source_snapshot_at timestamp with time zone NOT NULL,
    source_provenance_version text,
    criteria_version text NOT NULL,
    built_at timestamp with time zone NOT NULL,
    CONSTRAINT fnb_outlet_id_format CHECK ((outlet_id = ('FNB-'::text || lpad((outlet_key)::text, 8, '0'::text)))),
    CONSTRAINT fnb_outlet_srid CHECK ((public.st_srid(geom) = 4326))
);


--
-- Name: fnb_outlet_refresh_key_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.fnb_outlet_refresh_key_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: graph; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.graph (
    id bigint,
    osm_id bigint,
    source bigint,
    target bigint,
    length_m double precision,
    speed_mps numeric,
    cost_s double precision,
    geom public.geometry(LineString,4326)
);


--
-- Name: graph_nodes; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.graph_nodes (
    node_id bigint,
    geom public.geometry
);


--
-- Name: label_decision_log_log_id_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.label_decision_log_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: label_decision_log_log_id_seq; Type: SEQUENCE OWNED BY; Schema: fnb_a; Owner: -
--

ALTER SEQUENCE fnb_a.label_decision_log_log_id_seq OWNED BY fnb_a.label_decision_log.log_id;


--
-- Name: major_roads; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.major_roads (
    geom public.geometry
);


--
-- Name: net_edges; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.net_edges (
    id bigint,
    highway text,
    layer text,
    bridge text,
    tunnel text,
    no_access integer,
    geom public.geometry(LineString,4326)
);


--
-- Name: net_endpoints; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.net_endpoints (
    edge_id bigint,
    layer text,
    bridge text,
    tunnel text,
    geom public.geometry(Point,4326),
    pos integer,
    np integer
);


--
-- Name: net_nodes; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.net_nodes (
    id bigint,
    cid text,
    geom public.geometry(Point,4326)
);


--
-- Name: outlet_geo; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_geo (
    outlet_key bigint,
    geom public.geometry(Point,4326),
    latitude double precision,
    longitude double precision,
    coordinate_validation_status text,
    address_coordinate_agreement text,
    spatial_district character varying(22),
    spatial_state character varying(15),
    spatial_district_code character varying(11),
    coordinate_precision text,
    source_geometry_type text
);


--
-- Name: outlet_names; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlet_names (
    candidate_id bigint,
    source_record_id text,
    geom public.geometry(Point,4326),
    name_key text,
    brand_key text,
    phone_key text,
    website_key text,
    outlet_category text
);


--
-- Name: outlets; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.outlets (
    group_root bigint,
    candidate_id bigint,
    src_table text,
    src_osm_id bigint,
    source_record_id text,
    source_name_raw text,
    outlet_category text,
    source_category_raw text,
    source_cuisine_raw text,
    brand text,
    operator text,
    phone text,
    website text,
    opening_hours text,
    check_date text,
    disused_tag text,
    was_amenity_tag text,
    addr_street text,
    addr_number text,
    addr_city text,
    addr_postcode text,
    tags_hstore public.hstore,
    source_tags_raw public.hstore,
    source_primary_tag text,
    geom public.geometry(Point,4326),
    collection_timestamp text,
    source_provider text,
    source_geometry_type text,
    coordinate_precision text,
    duplicate_resolution_status text,
    duplicate_group_size integer,
    duplicate_group_reference text,
    duplicate_resolution_reason text,
    source_licence text,
    usage_class text,
    provenance_version text,
    permitted_for_ml_dataset boolean
);


--
-- Name: prohibited_source_quarantine_quarantine_id_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.prohibited_source_quarantine_quarantine_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: prohibited_source_quarantine_quarantine_id_seq; Type: SEQUENCE OWNED BY; Schema: fnb_a; Owner: -
--

ALTER SEQUENCE fnb_a.prohibited_source_quarantine_quarantine_id_seq OWNED BY fnb_a.prohibited_source_quarantine.quarantine_id;


--
-- Name: pu_competitors; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.pu_competitors (
    outlet_key bigint,
    outlet_category text,
    main_category text,
    geom public.geometry(Point,4326),
    usage_class text,
    permitted_for_ml_dataset boolean
);


--
-- Name: pu_points; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.pu_points (
    sample_key text,
    kind text,
    outlet_key bigint,
    geom public.geometry(Point,4326),
    study_region text,
    main_category text,
    verification_status text
);


--
-- Name: road_junctions; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.road_junctions (
    geom public.geometry
);


--
-- Name: source_snapshot_snapshot_id_seq; Type: SEQUENCE; Schema: fnb_a; Owner: -
--

CREATE SEQUENCE fnb_a.source_snapshot_snapshot_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: source_snapshot_snapshot_id_seq; Type: SEQUENCE OWNED BY; Schema: fnb_a; Owner: -
--

ALTER SEQUENCE fnb_a.source_snapshot_snapshot_id_seq OWNED BY fnb_a.source_snapshot.snapshot_id;


--
-- Name: study_area; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.study_area (
    geom public.geometry(MultiPolygon,4326)
);


--
-- Name: study_area_states; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.study_area_states (
    gid_1 character varying(10),
    name_1 character varying(15),
    geom public.geometry(MultiPolygon,4326)
);


--
-- Name: transit_pois; Type: TABLE; Schema: fnb_a; Owner: -
--

CREATE TABLE fnb_a.transit_pois (
    poi_id bigint,
    osm_id bigint,
    way public.geometry(Point,4326),
    transit_type text
);


--
-- Name: addresses_id_seq; Type: SEQUENCE; Schema: fyp; Owner: -
--

ALTER TABLE fyp.addresses ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME fyp.addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: rental_properties; Type: TABLE; Schema: fyp; Owner: -
--

CREATE TABLE fyp.rental_properties (
    id bigint NOT NULL,
    owner_id bigint,
    listing_id character varying(120),
    name character varying(255) NOT NULL,
    property_type character varying(255) DEFAULT 'Shop'::character varying NOT NULL,
    description text,
    address text,
    city character varying(120),
    state character varying(255),
    latitude double precision,
    longitude double precision,
    geom public.geometry(Point,4326) GENERATED ALWAYS AS (
CASE
    WHEN ((latitude IS NOT NULL) AND (longitude IS NOT NULL)) THEN public.st_setsrid(public.st_makepoint(longitude, latitude), 4326)
    ELSE NULL::public.geometry
END) STORED,
    rental_price numeric(12,2),
    size_sqft numeric(10,2),
    psf numeric(8,2),
    bathrooms numeric(4,1),
    floor_level numeric(5,1),
    frontage_ft numeric(8,2),
    depth_ft numeric(8,2),
    land_area_sqft numeric(12,2),
    built_up_sqft numeric(12,2),
    tenure character varying(255),
    furnishing character varying(255),
    availability character varying(255),
    is_corner_lot smallint DEFAULT 0 NOT NULL,
    has_parking smallint DEFAULT 0,
    is_freehold smallint DEFAULT 0 NOT NULL,
    is_fnb_suitable smallint DEFAULT 0 NOT NULL,
    verification_status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    rejection_reason text,
    is_published boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    floor_description text,
    unit_position text,
    facing_direction text,
    availability_verified_at timestamp with time zone,
    published_at timestamp with time zone,
    owner_user_id uuid,
    postcode character varying(5),
    address_validation_status character varying(24),
    address_formatted text,
    address_validated_at timestamp with time zone,
    catalogue_id text,
    catalogue_image_url text,
    catalogue_source_url text,
    catalogue_suitability_score double precision,
    catalogue_dataset_validation text,
    catalogue_source_workbook text,
    catalogue_source_sheet text,
    catalogue_source_row integer,
    catalogue_source_data jsonb,
    catalogue_imported_at timestamp with time zone,
    address_id uuid,
    district_id character varying(64),
    company_name character varying(255),
    parking_spaces integer,
    bedrooms smallint,
    year_built smallint,
    status character varying(40),
    lease_duration_months smallint,
    lease_duration_negotiable boolean,
    available_from date,
    rental_deposit_myr numeric(12,2),
    title_type text,
    landlord_fnb_permission text,
    parking_owner_declared boolean,
    draft_request_key uuid,
    reference_image bytea,
    reference_image_mime_type character varying(50),
    CONSTRAINT rental_properties_address_validation_status_check CHECK (((address_validation_status IS NULL) OR ((address_validation_status)::text = ANY ((ARRAY['validated'::character varying, 'partially_validated'::character varying, 'unconfirmed'::character varying])::text[])))),
    CONSTRAINT rental_properties_lease_duration_positive CHECK (((lease_duration_months IS NULL) OR (lease_duration_months > 0))),
    CONSTRAINT rental_properties_rental_deposit_nonnegative CHECK (((rental_deposit_myr IS NULL) OR (rental_deposit_myr >= (0)::numeric))),
    CONSTRAINT rental_properties_verification_status_check CHECK (((verification_status)::text = ANY (ARRAY[('draft'::character varying)::text, ('pending'::character varying)::text, ('approved'::character varying)::text, ('rejected'::character varying)::text])))
);


--
-- Name: property_enquiry_enquiry_id_seq; Type: SEQUENCE; Schema: fyp; Owner: -
--

CREATE SEQUENCE fyp.property_enquiry_enquiry_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: property_enquiry_enquiry_id_seq; Type: SEQUENCE OWNED BY; Schema: fyp; Owner: -
--

ALTER SEQUENCE fyp.property_enquiry_enquiry_id_seq OWNED BY fyp.property_enquiry.enquiry_id;


--
-- Name: property_features_id_seq; Type: SEQUENCE; Schema: fyp; Owner: -
--

CREATE SEQUENCE fyp.property_features_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: property_features_id_seq; Type: SEQUENCE OWNED BY; Schema: fyp; Owner: -
--

ALTER SEQUENCE fyp.property_features_id_seq OWNED BY fyp.property_features.id;


--
-- Name: property_geospatial_features_id_seq; Type: SEQUENCE; Schema: fyp; Owner: -
--

CREATE SEQUENCE fyp.property_geospatial_features_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: property_geospatial_features_id_seq; Type: SEQUENCE OWNED BY; Schema: fyp; Owner: -
--

ALTER SEQUENCE fyp.property_geospatial_features_id_seq OWNED BY fyp.property_geospatial_features.id;


--
-- Name: property_listing_sources_id_seq; Type: SEQUENCE; Schema: fyp; Owner: -
--

ALTER TABLE fyp.property_listing_sources ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME fyp.property_listing_sources_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: property_photos_id_seq; Type: SEQUENCE; Schema: fyp; Owner: -
--

CREATE SEQUENCE fyp.property_photos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: property_photos_id_seq; Type: SEQUENCE OWNED BY; Schema: fyp; Owner: -
--

ALTER SEQUENCE fyp.property_photos_id_seq OWNED BY fyp.property_photos.id;


--
-- Name: rental_properties_id_seq; Type: SEQUENCE; Schema: fyp; Owner: -
--

CREATE SEQUENCE fyp.rental_properties_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rental_properties_id_seq; Type: SEQUENCE OWNED BY; Schema: fyp; Owner: -
--

ALTER SEQUENCE fyp.rental_properties_id_seq OWNED BY fyp.rental_properties.id;


--
-- Name: _b50; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features._b50 (
    source_record_type text,
    source_record_id text,
    g200 public.geometry,
    g500 public.geometry,
    g1000 public.geometry,
    g3000 public.geometry
);


--
-- Name: all_points; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.all_points (
    source_record_type text,
    source_record_id text,
    original_identifier text,
    latitude double precision,
    longitude double precision,
    state text,
    geom public.geometry(Point,4326)
);


--
-- Name: bufs; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.bufs (
    source_record_type text,
    source_record_id text,
    g200 public.geometry,
    g500 public.geometry,
    g1000 public.geometry,
    g3000 public.geometry
);


--
-- Name: buildings_study; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.buildings_study (
    latitude double precision,
    longitude double precision,
    area_in_meters double precision,
    confidence double precision,
    geom public.geometry
);


--
-- Name: gtfs_stop_modes; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_stop_modes (
    stop_uid text,
    feed text,
    name text,
    lat double precision,
    lon double precision,
    geom public.geometry(Point,4326),
    mode text,
    n_routes bigint
);


--
-- Name: gtfs_stops; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.gtfs_stops (
    feed text,
    stop_uid text NOT NULL,
    stop_id text,
    name text,
    lat double precision,
    lon double precision,
    location_type text,
    parent text,
    geom public.geometry(Point,4326)
);


--
-- Name: iso_edges; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.iso_edges (
    source_record_id text,
    id bigint,
    cost double precision,
    way public.geometry
);


--
-- Name: iso_poly; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.iso_poly (
    source_record_id text,
    g300 public.geometry,
    g600 public.geometry,
    g900 public.geometry
);


--
-- Name: iso_poly_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.iso_poly_v2 (
    source_record_id text,
    g300 public.geometry,
    g600 public.geometry,
    g900 public.geometry
);


--
-- Name: osm_transit_pts_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.osm_transit_pts_v2 (
    geom public.geometry(Point,4326),
    cat text
);


--
-- Name: ped_junctions_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.ped_junctions_v2 (
    node bigint,
    geom public.geometry
);


--
-- Name: pilot; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pilot (
    source_record_id text,
    lat double precision,
    lon double precision,
    state text,
    coord_status text,
    "precision" text,
    geom public.geometry(Point,4326),
    graph_node bigint,
    snap_m double precision
);


--
-- Name: pilot2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pilot2 (
    source_record_id text,
    state text,
    geom public.geometry(Point,4326),
    wnode bigint,
    snap_m double precision,
    deg bigint
);


--
-- Name: pilot3; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pilot3 (
    source_record_id text,
    state text,
    geom public.geometry(Point,4326),
    edge_id bigint,
    src_node bigint,
    tgt_node bigint,
    edge_snap_m double precision,
    d_start double precision,
    d_end double precision
);


--
-- Name: pilot4; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.pilot4 (
    source_record_id text,
    state text,
    geom public.geometry(Point,4326),
    snap_m double precision,
    start_node bigint,
    deg integer
);


--
-- Name: points; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.points (
    source_record_type text,
    source_record_id text,
    original_identifier text,
    latitude double precision,
    longitude double precision,
    state text,
    geom public.geometry(Point,4326)
);


--
-- Name: positives; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.positives (
    record_id text,
    business_name text,
    sample_class text,
    state text,
    lat double precision,
    lon double precision,
    geom public.geometry(Point,4326)
);


--
-- Name: prop_input; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_input (
    source_record_id text NOT NULL,
    lat double precision,
    lon double precision,
    state text,
    coord_status text,
    "precision" text,
    subtype text,
    geom public.geometry(Point,4326)
);


--
-- Name: prop_input_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_input_v2 (
    source_record_id text NOT NULL,
    excel_row integer,
    lat double precision,
    lon double precision,
    record_id text,
    state text,
    coord_status text,
    "precision" text,
    subtype text,
    geom public.geometry(Point,4326)
);


--
-- Name: prop_reach_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_reach_v2 (
    source_record_id text,
    node bigint,
    agg_cost double precision,
    geom public.geometry
);


--
-- Name: prop_snap; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_snap (
    source_record_id text,
    state text,
    geom public.geometry(Point,4326),
    start_node bigint,
    node_geom public.geometry,
    snap_m double precision
);


--
-- Name: prop_snap2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_snap2 (
    source_record_id text,
    state text,
    geom public.geometry(Point,4326),
    start_node bigint,
    node_geom public.geometry,
    snap_m double precision,
    component bigint,
    comp_nodes integer
);


--
-- Name: prop_snap_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.prop_snap_v2 (
    source_record_id text,
    state text,
    geom public.geometry(Point,4326),
    start_node bigint,
    node_geom public.geometry,
    snap_m double precision,
    component bigint,
    comp_nodes bigint
);


--
-- Name: road_junctions_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.road_junctions_v2 (
    node bigint,
    geom public.geometry
);


--
-- Name: roads_v2; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.roads_v2 (
    osm_id bigint,
    highway text,
    way public.geometry(LineString,4326)
);


--
-- Name: stop_snap; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.stop_snap (
    stop_uid text,
    mode text,
    name text,
    geom public.geometry(Point,4326),
    n_routes bigint,
    node_id bigint,
    snap_m double precision
);


--
-- Name: study_area; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.study_area (
    geom public.geometry
);


--
-- Name: walk_edges; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.walk_edges (
    osm_id bigint,
    source bigint,
    target bigint,
    highway text,
    layer text,
    bridge text,
    tunnel text,
    length_m double precision,
    speed_mps numeric,
    cost_s double precision,
    way public.geometry(LineString,4326),
    id bigint NOT NULL
);


--
-- Name: walk_edges_id_seq; Type: SEQUENCE; Schema: fyp_features; Owner: -
--

CREATE SEQUENCE fyp_features.walk_edges_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: walk_edges_id_seq; Type: SEQUENCE OWNED BY; Schema: fyp_features; Owner: -
--

ALTER SEQUENCE fyp_features.walk_edges_id_seq OWNED BY fyp_features.walk_edges.id;


--
-- Name: walk_nodes; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.walk_nodes (
    node_id bigint,
    x double precision,
    y double precision,
    layer text,
    bridge text,
    tunnel text,
    geom public.geometry
);


--
-- Name: walk_vertices; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.walk_vertices (
    node_id bigint,
    x double precision,
    y double precision,
    layer text,
    bridge text,
    tunnel text,
    geom public.geometry
);


--
-- Name: we_edges; Type: TABLE; Schema: fyp_features; Owner: -
--

CREATE TABLE fyp_features.we_edges (
    id bigint NOT NULL,
    osm_id bigint,
    source bigint,
    target bigint,
    highway text,
    layer text,
    bridge text,
    tunnel text,
    oneway text,
    foot text,
    access text,
    length_m double precision,
    speed_mps double precision,
    cost_s double precision,
    way public.geometry(LineString,4326)
);


--
-- Name: we_edges_id_seq; Type: SEQUENCE; Schema: fyp_features; Owner: -
--

CREATE SEQUENCE fyp_features.we_edges_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: we_edges_id_seq; Type: SEQUENCE OWNED BY; Schema: fyp_features; Owner: -
--

ALTER SEQUENCE fyp_features.we_edges_id_seq OWNED BY fyp_features.we_edges.id;


--
-- Name: gtfs_osm_reconciliation; Type: TABLE; Schema: mrf_2026_11_06; Owner: -
--

CREATE TABLE mrf_2026_11_06.gtfs_osm_reconciliation (
    feed text NOT NULL,
    gtfs_stop_id text NOT NULL,
    gtfs_name text,
    gtfs_geom public.geometry(Point,4326),
    osm_stop_uid text,
    osm_mode text,
    osm_name text,
    match_distance_m double precision,
    match_class text NOT NULL,
    canonical_identity text
);


--
-- Name: gtfs_stops_current; Type: TABLE; Schema: mrf_2026_11_06; Owner: -
--

CREATE TABLE mrf_2026_11_06.gtfs_stops_current (
    feed text NOT NULL,
    stop_id text NOT NULL,
    stop_name text,
    stop_lat double precision,
    stop_lon double precision,
    location_type text,
    parent_station text,
    wheelchair_boarding text,
    geom public.geometry(Point,4326),
    fetched_at_utc text,
    source_sha256 text
);


--
-- Name: buf; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.buf (
    id text NOT NULL,
    geom public.geometry(Point,4326),
    b300 public.geometry,
    b500 public.geometry,
    b1000 public.geometry,
    b3000 public.geometry
);


--
-- Name: feat; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.feat (
    osm_id bigint,
    src text,
    cls_flags text,
    name text,
    fp_m2 double precision,
    floor_m2 double precision,
    levels numeric,
    levels_known integer,
    in_res boolean,
    in_off boolean,
    in_com boolean,
    in_sch boolean,
    in_uni boolean,
    way public.geometry,
    area_deg double precision,
    ctr public.geometry
);


--
-- Name: property_pass_locations; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.property_pass_locations (
    canonical_property_id text NOT NULL,
    latitude double precision,
    longitude double precision,
    state text,
    postcode text,
    geom public.geometry(Point,4326)
);


--
-- Name: node_cands; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.node_cands (
    osm_id bigint,
    in_res boolean,
    in_off boolean,
    in_com boolean,
    in_sch boolean,
    in_uni boolean,
    way public.geometry
);


--
-- Name: node_src; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.node_src (
    osm_id bigint,
    building text,
    amenity text,
    shop text,
    office text,
    name text,
    fp_m2 double precision,
    way public.geometry(Point,4326)
);


--
-- Name: poly_cands; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.poly_cands (
    osm_id bigint,
    in_res boolean,
    in_off boolean,
    in_com boolean,
    in_sch boolean,
    in_uni boolean,
    way public.geometry
);


--
-- Name: poly_src; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.poly_src (
    osm_id bigint,
    building text,
    amenity text,
    shop text,
    office text,
    name text,
    fp_m2 double precision,
    way public.geometry(Geometry,4326)
);


--
-- Name: study_rings; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.study_rings (
    g public.geometry(MultiPolygon,4326)
);


--
-- Name: tiles; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.tiles (
    env public.geometry,
    rast public.raster
);
ALTER TABLE ONLY popfeat.tiles ALTER COLUMN rast SET STORAGE EXTERNAL;


--
-- Name: tiles2; Type: TABLE; Schema: popfeat; Owner: -
--

CREATE TABLE popfeat.tiles2 (
    env public.geometry,
    rast public.raster
);
ALTER TABLE ONLY popfeat.tiles2 ALTER COLUMN rast SET STORAGE EXTERNAL;


--
-- Name: _fnb_pts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._fnb_pts (
    id bigint,
    geom public.geometry(Point,4326)
);


--
-- Name: _poi_bus; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._poi_bus (
    osm_id bigint,
    way public.geometry(Point,4326)
);


--
-- Name: _wp_tiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._wp_tiles (
    rid integer,
    rast public.raster,
    geom public.geometry
);


--
-- Name: combined_roads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.combined_roads (
    data_source text,
    original_id bigint,
    road_class_raw character varying,
    road_category text,
    length_m numeric,
    geom public.geometry
);


--
-- Name: cq_release_authority_events_event_no_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.cq_release_authority_events ALTER COLUMN event_no ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.cq_release_authority_events_event_no_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: diva_roads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.diva_roads (
    gid integer NOT NULL,
    med_descri character varying(254),
    rtt_descri character varying(254),
    f_code_des character varying(10),
    iso character varying(7),
    isocountry character varying(54),
    geom public.geometry(MultiLineString,4326)
);


--
-- Name: diva_roads_gid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.diva_roads_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: diva_roads_gid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diva_roads_gid_seq OWNED BY public.diva_roads.gid;


--
-- Name: gadm_country; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gadm_country (
    gid integer NOT NULL,
    gid_0 character varying(10),
    country character varying(10),
    geom public.geometry(MultiPolygon,4326)
);


--
-- Name: gadm_country_gid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.gadm_country_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: gadm_country_gid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.gadm_country_gid_seq OWNED BY public.gadm_country.gid;


--
-- Name: gadm_districts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gadm_districts (
    gid integer NOT NULL,
    gid_2 character varying(11),
    gid_0 character varying(10),
    country character varying(10),
    gid_1 character varying(10),
    name_1 character varying(15),
    nl_name_1 character varying(10),
    name_2 character varying(22),
    varname_2 character varying(16),
    nl_name_2 character varying(10),
    type_2 character varying(19),
    engtype_2 character varying(17),
    cc_2 character varying(10),
    hasc_2 character varying(10),
    geom public.geometry(MultiPolygon,4326)
);


--
-- Name: gadm_districts_gid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.gadm_districts_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: gadm_districts_gid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.gadm_districts_gid_seq OWNED BY public.gadm_districts.gid;


--
-- Name: gadm_states; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gadm_states (
    gid integer NOT NULL,
    gid_1 character varying(10),
    gid_0 character varying(10),
    country character varying(10),
    name_1 character varying(15),
    varname_1 character varying(32),
    nl_name_1 character varying(10),
    type_1 character varying(19),
    engtype_1 character varying(17),
    cc_1 character varying(10),
    hasc_1 character varying(10),
    iso_1 character varying(10),
    geom public.geometry(MultiPolygon,4326)
);


--
-- Name: gadm_states_gid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.gadm_states_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: gadm_states_gid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.gadm_states_gid_seq OWNED BY public.gadm_states.gid;


--
-- Name: landscan_2024_rid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.landscan_2024_rid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: landscan_2024_rid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.landscan_2024_rid_seq OWNED BY public.landscan_2024.rid;


--
-- Name: m2_qg_v7_pool_decisions_event_no_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.m2_qg_v7_pool_decisions ALTER COLUMN event_no ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.m2_qg_v7_pool_decisions_event_no_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: malaysia_admin_hierarchy; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.malaysia_admin_hierarchy (
    district_code character varying(11),
    district_name character varying(22),
    state_code character varying(10),
    state_name character varying(15),
    area_km2 numeric,
    geom public.geometry(MultiPolygon,4326)
);


--
-- Name: open_buildings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.open_buildings (
    latitude double precision,
    longitude double precision,
    area_in_meters double precision,
    confidence double precision,
    geometry text,
    full_plus_code text,
    geom public.geometry
);


--
-- Name: pf_pop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pf_pop (
    rid integer,
    subject_id text,
    state text,
    walk_isochrone_area_5min_km2 double precision,
    walk_isochrone_area_10min_km2 double precision,
    walk_isochrone_area_15min_km2 double precision,
    drive_isochrone_area_10min_km2 double precision,
    drive_isochrone_area_15min_km2 double precision,
    worldpop_walk_reachable_10min double precision,
    worldpop_walk_reachable_15min double precision,
    worldpop_drive_reachable_10min double precision,
    worldpop_drive_reachable_15min double precision,
    landscan_walk_reachable_10min double precision,
    landscan_drive_reachable_10min double precision,
    walk10_to_drive10_worldpop_ratio double precision,
    walk_isochrone_10min_geom public.geometry,
    drive_isochrone_10min_geom public.geometry
);


--
-- Name: planet_osm_line; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planet_osm_line (
    osm_id bigint,
    access text,
    "addr:housename" text,
    "addr:housenumber" text,
    "addr:interpolation" text,
    admin_level text,
    aerialway text,
    aeroway text,
    amenity text,
    area text,
    barrier text,
    bicycle text,
    brand text,
    bridge text,
    boundary text,
    building text,
    construction text,
    covered text,
    culvert text,
    cutting text,
    denomination text,
    disused text,
    embankment text,
    foot text,
    "generator:source" text,
    harbour text,
    highway text,
    historic text,
    horse text,
    intermittent text,
    junction text,
    landuse text,
    layer text,
    leisure text,
    lock text,
    man_made text,
    military text,
    motorcar text,
    name text,
    "natural" text,
    office text,
    oneway text,
    operator text,
    place text,
    population text,
    power text,
    power_source text,
    public_transport text,
    railway text,
    ref text,
    religion text,
    route text,
    service text,
    shop text,
    sport text,
    surface text,
    toll text,
    tourism text,
    "tower:type" text,
    tracktype text,
    tunnel text,
    water text,
    waterway text,
    wetland text,
    width text,
    wood text,
    z_order integer,
    way_area real,
    tags public.hstore,
    way public.geometry(LineString,4326)
);


--
-- Name: planet_osm_point; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planet_osm_point (
    osm_id bigint,
    access text,
    "addr:housename" text,
    "addr:housenumber" text,
    "addr:interpolation" text,
    admin_level text,
    aerialway text,
    aeroway text,
    amenity text,
    area text,
    barrier text,
    bicycle text,
    brand text,
    bridge text,
    boundary text,
    building text,
    capital text,
    construction text,
    covered text,
    culvert text,
    cutting text,
    denomination text,
    disused text,
    ele text,
    embankment text,
    foot text,
    "generator:source" text,
    harbour text,
    highway text,
    historic text,
    horse text,
    intermittent text,
    junction text,
    landuse text,
    layer text,
    leisure text,
    lock text,
    man_made text,
    military text,
    motorcar text,
    name text,
    "natural" text,
    office text,
    oneway text,
    operator text,
    place text,
    population text,
    power text,
    power_source text,
    public_transport text,
    railway text,
    ref text,
    religion text,
    route text,
    service text,
    shop text,
    sport text,
    surface text,
    toll text,
    tourism text,
    "tower:type" text,
    tunnel text,
    water text,
    waterway text,
    wetland text,
    width text,
    wood text,
    z_order integer,
    tags public.hstore,
    way public.geometry(Point,4326)
);


--
-- Name: planet_osm_polygon; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planet_osm_polygon (
    osm_id bigint,
    access text,
    "addr:housename" text,
    "addr:housenumber" text,
    "addr:interpolation" text,
    admin_level text,
    aerialway text,
    aeroway text,
    amenity text,
    area text,
    barrier text,
    bicycle text,
    brand text,
    bridge text,
    boundary text,
    building text,
    construction text,
    covered text,
    culvert text,
    cutting text,
    denomination text,
    disused text,
    embankment text,
    foot text,
    "generator:source" text,
    harbour text,
    highway text,
    historic text,
    horse text,
    intermittent text,
    junction text,
    landuse text,
    layer text,
    leisure text,
    lock text,
    man_made text,
    military text,
    motorcar text,
    name text,
    "natural" text,
    office text,
    oneway text,
    operator text,
    place text,
    population text,
    power text,
    power_source text,
    public_transport text,
    railway text,
    ref text,
    religion text,
    route text,
    service text,
    shop text,
    sport text,
    surface text,
    toll text,
    tourism text,
    "tower:type" text,
    tracktype text,
    tunnel text,
    water text,
    waterway text,
    wetland text,
    width text,
    wood text,
    z_order integer,
    way_area real,
    tags public.hstore,
    way public.geometry(Geometry,4326)
);


--
-- Name: planet_osm_roads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planet_osm_roads (
    osm_id bigint,
    access text,
    "addr:housename" text,
    "addr:housenumber" text,
    "addr:interpolation" text,
    admin_level text,
    aerialway text,
    aeroway text,
    amenity text,
    area text,
    barrier text,
    bicycle text,
    brand text,
    bridge text,
    boundary text,
    building text,
    construction text,
    covered text,
    culvert text,
    cutting text,
    denomination text,
    disused text,
    embankment text,
    foot text,
    "generator:source" text,
    harbour text,
    highway text,
    historic text,
    horse text,
    intermittent text,
    junction text,
    landuse text,
    layer text,
    leisure text,
    lock text,
    man_made text,
    military text,
    motorcar text,
    name text,
    "natural" text,
    office text,
    oneway text,
    operator text,
    place text,
    population text,
    power text,
    power_source text,
    public_transport text,
    railway text,
    ref text,
    religion text,
    route text,
    service text,
    shop text,
    sport text,
    surface text,
    toll text,
    tourism text,
    "tower:type" text,
    tracktype text,
    tunnel text,
    water text,
    waterway text,
    wetland text,
    width text,
    wood text,
    z_order integer,
    way_area real,
    tags public.hstore,
    way public.geometry(LineString,4326)
);


--
-- Name: pr_car_iso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_car_iso (
    rid integer NOT NULL,
    origin public.geometry(Point,4326),
    g600 public.geometry(Geometry,4326),
    g900 public.geometry(Geometry,4326),
    n600 integer,
    n900 integer,
    n_nodes integer,
    max_sec double precision,
    far_m double precision,
    deg_window double precision,
    status text,
    computed_at text
);


--
-- Name: pr_props; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_props (
    rid integer NOT NULL,
    subject_id text NOT NULL,
    record_id text,
    property_name text,
    business_name text,
    sample_class text,
    state_raw text,
    state_dosm text,
    state text,
    latitude double precision,
    longitude double precision,
    coordinate_source text,
    coordinate_quality text,
    address text,
    analysis_status text,
    self_exclusion_status text,
    label_verification_status text,
    label_signals_confirmed integer,
    label_second_source_url text,
    label_evidence_urls text,
    label_verification_notes text,
    coord_valid boolean NOT NULL,
    validation_note text,
    dup_coord_group_size integer,
    geom public.geometry(Point,4326),
    subject_name text
);


--
-- Name: pr_props_rid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pr_props_rid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pr_props_rid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pr_props_rid_seq OWNED BY public.pr_props.rid;


--
-- Name: pr_snap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_snap (
    rid integer,
    subject_id text,
    state text,
    origin public.geometry(Point,4326),
    w_vid integer,
    w_snap_m double precision,
    w_comp bigint,
    c_vid integer,
    c_snap_m double precision,
    c_comp bigint
);


--
-- Name: pr_walk_poly; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pr_walk_poly (
    rid integer,
    g300 public.geometry,
    g600 public.geometry,
    g900 public.geometry
);


--
-- Name: psense_edges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_edges (
    id integer,
    osm_id bigint,
    cls text,
    name text,
    ref text,
    toll text,
    len_m double precision,
    kmh integer,
    seconds integer,
    dir_flag integer,
    sx double precision,
    sy double precision,
    ex double precision,
    ey double precision,
    geom public.geometry(LineString,4326),
    source integer,
    target integer,
    cost double precision,
    reverse_cost double precision,
    walk_seconds integer,
    walk_cost double precision,
    walk_reverse_cost double precision,
    scomp_strong bigint,
    scomp_walk bigint
);


--
-- Name: psense_edges_undir; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_edges_undir (
    id integer,
    source integer,
    target integer,
    cost integer,
    reverse_cost integer,
    walk_cost integer,
    walk_reverse_cost integer,
    sx double precision,
    sy double precision,
    ex double precision,
    ey double precision,
    cls text,
    len_m double precision,
    geom public.geometry(LineString,4326),
    scomp_und bigint
);


--
-- Name: psense_outlets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_outlets (
    row_no integer NOT NULL,
    subject_id text NOT NULL,
    subject_name text,
    state_dosm text,
    state_norm text,
    lat double precision,
    lon double precision,
    coordinate_source text,
    coordinate_quality text,
    anchor_lat double precision,
    anchor_lon double precision,
    anchor_name text,
    geom public.geometry(Point,4326) NOT NULL
);


--
-- Name: psense_parking; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_parking (
    rid integer,
    facility_id text,
    osm_type text,
    osm_id bigint,
    name text,
    amenity text,
    ftype text,
    access_class text,
    bays integer,
    moto_bays integer,
    disabled_bays integer,
    park_and_ride boolean,
    operator text,
    fee_status text,
    maxstay text,
    tag_source text,
    area_m2 integer,
    lat double precision,
    lon double precision,
    geom_wkt text,
    npts integer,
    capacity_raw text,
    parking_kind text,
    geom public.geometry,
    supersedes integer,
    kept boolean DEFAULT true,
    dedup_notes text,
    source_kind text
);


--
-- Name: psense_stations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_stations (
    sid integer,
    osm_id bigint,
    name text,
    stype text,
    railway text,
    public_transport text,
    amenity text,
    lat double precision,
    lon double precision,
    geom public.geometry(Point,4326)
);


--
-- Name: psense_street_parking; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_street_parking (
    rid integer,
    asset_id text,
    osm_id bigint,
    name text,
    lane_kind text,
    region_kind text,
    highway text,
    length_m integer,
    lat double precision,
    lon double precision,
    geom public.geometry(LineString,4326)
);


--
-- Name: psense_verts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_verts (
    vid integer,
    geom public.geometry(Point,4326)
);


--
-- Name: psense_vin; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_vin (
    vid integer,
    geom public.geometry(Point,4326)
);


--
-- Name: psense_vnet_car_dst; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_vnet_car_dst (
    vid integer,
    geom public.geometry(Point,4326)
);


--
-- Name: psense_vnet_car_out; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_vnet_car_out (
    vid integer,
    geom public.geometry(Point,4326)
);


--
-- Name: psense_vnet_undir; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_vnet_undir (
    vid integer,
    geom public.geometry(Point,4326)
);


--
-- Name: psense_vnet_walk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_vnet_walk (
    vid integer,
    geom public.geometry(Point,4326)
);


--
-- Name: psense_vout; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.psense_vout (
    vid integer,
    geom public.geometry(Point,4326)
);


--
-- Name: pz_coords; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pz_coords (
    k text NOT NULL,
    geom public.geometry,
    n_subjects bigint
);


--
-- Name: pz_props; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pz_props (
    subject_id text NOT NULL,
    subject_name text,
    state_dosm text,
    latitude double precision,
    longitude double precision,
    geom public.geometry(Point,4326),
    coord_key text,
    dup_count integer,
    dup_group integer,
    coordinate_source text,
    coordinate_quality text,
    sample_class text
);


--
-- Name: pzu_points; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pzu_points (
    k text NOT NULL,
    geom public.geometry(Point,4326),
    d500 double precision,
    d1000 double precision,
    d2000 double precision,
    d3000 double precision,
    state text
);


--
-- Name: uf_pop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uf_pop (
    rid integer,
    subject_id text,
    state text,
    walk_isochrone_area_5min_km2 double precision,
    walk_isochrone_area_10min_km2 double precision,
    walk_isochrone_area_15min_km2 double precision,
    drive_isochrone_area_10min_km2 double precision,
    drive_isochrone_area_15min_km2 double precision,
    worldpop_walk_reachable_10min double precision,
    worldpop_walk_reachable_15min double precision,
    worldpop_drive_reachable_10min double precision,
    worldpop_drive_reachable_15min double precision,
    landscan_walk_reachable_10min double precision,
    landscan_drive_reachable_10min double precision,
    walk10_to_drive10_worldpop_ratio double precision,
    walk_isochrone_10min_geom public.geometry,
    drive_isochrone_10min_geom public.geometry
);


--
-- Name: ug_stop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_stop (
    stop_uid text NOT NULL,
    feed text,
    stop_id text,
    name text,
    lat double precision,
    lon double precision,
    location_type integer,
    parent_station text,
    geom public.geometry(Point,4326)
);


--
-- Name: ug_stop_ref; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ug_stop_ref (
    stop_uid text,
    feed text,
    stop_id text,
    canon_uid text,
    canon_name text,
    canon_geom public.geometry(Point,4326),
    location_type integer
);


--
-- Name: ur_car_iso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_car_iso (
    rid integer NOT NULL,
    origin public.geometry(Point,4326),
    g600 public.geometry(Geometry,4326),
    g900 public.geometry(Geometry,4326),
    n600 integer,
    n900 integer,
    n_nodes integer,
    max_sec double precision,
    far_m double precision,
    deg_window double precision,
    status text,
    computed_at text
);


--
-- Name: ur_carnode; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_carnode (
    vid integer,
    comp bigint,
    geom public.geometry(Point,4326)
);


--
-- Name: ur_facility; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_facility (
    dk text,
    geom public.geometry,
    feeds text,
    name text,
    n_stops bigint,
    details text,
    modes text,
    n_modes bigint,
    has_bus boolean,
    has_rail boolean,
    has_ferry boolean,
    has_tram boolean,
    has_brt boolean
);


--
-- Name: ur_road; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_road (
    osm_id bigint,
    road_category text,
    length_m numeric,
    is_major boolean,
    geom public.geometry
);


--
-- Name: ur_snap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_snap (
    rid integer,
    subject_id text,
    state text,
    origin public.geometry(Point,4326),
    w_vid integer,
    w_snap_m double precision,
    w_comp bigint,
    c_vid integer,
    c_snap_m double precision,
    c_comp bigint
);


--
-- Name: ur_stop_dk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_stop_dk (
    stop_uid text,
    canon_uid text,
    feed text,
    name text,
    dk text,
    geom public.geometry(Point,4326)
);


--
-- Name: ur_vdeg; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_vdeg (
    vid integer,
    deg integer,
    n_ways integer,
    deg_car integer,
    geom public.geometry(Point,4326)
);


--
-- Name: ur_walk_poly; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_walk_poly (
    rid integer,
    g300 public.geometry,
    g600 public.geometry,
    g900 public.geometry
);


--
-- Name: ur_walknode; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ur_walknode (
    vid integer,
    comp bigint,
    geom public.geometry(Point,4326)
);


--
-- Name: usense_props; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usense_props (
    rid integer NOT NULL,
    subject_id text NOT NULL,
    property_name text,
    sample_class text,
    state_raw text,
    state text,
    latitude double precision,
    longitude double precision,
    coordinate_source text,
    coordinate_quality text,
    address text,
    coord_valid boolean NOT NULL,
    validation_note text,
    dup_coord_group_size integer,
    geom public.geometry(Point,4326)
);


--
-- Name: usense_props_rid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usense_props_rid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usense_props_rid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usense_props_rid_seq OWNED BY public.usense_props.rid;


--
-- Name: worldpop_2025_constrained_rid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.worldpop_2025_constrained_rid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: worldpop_2025_constrained_rid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.worldpop_2025_constrained_rid_seq OWNED BY public.worldpop_2025_constrained.rid;


--
-- Name: rx_car_iso; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_car_iso (
    track text NOT NULL,
    rid integer NOT NULL,
    origin public.geometry(Point,4326),
    g600 public.geometry(Geometry,4326),
    g900 public.geometry(Geometry,4326),
    n600 integer,
    n900 integer,
    n_nodes integer,
    max_sec double precision,
    far_m double precision,
    deg_window double precision,
    status text,
    computed_at text
);


--
-- Name: rx_walk_poly; Type: TABLE; Schema: rcv_2026_11_09; Owner: -
--

CREATE TABLE rcv_2026_11_09.rx_walk_poly (
    track text NOT NULL,
    rid integer NOT NULL,
    g300 public.geometry,
    g600 public.geometry,
    g900 public.geometry
);


--
-- Name: transit_stop_reconciliation; Type: TABLE; Schema: sitewise_analytics; Owner: -
--

CREATE TABLE sitewise_analytics.transit_stop_reconciliation (
    canonical_identity text NOT NULL,
    feed text,
    gtfs_stop_id text,
    gtfs_name text,
    gtfs_lon double precision,
    gtfs_lat double precision,
    osm_stop_uid text,
    osm_mode text,
    osm_name text,
    match_distance_m numeric,
    match_class text,
    geom public.geometry(Point,4326) GENERATED ALWAYS AS (
CASE
    WHEN (((gtfs_lon >= ('-180'::integer)::double precision) AND (gtfs_lon <= (180)::double precision)) AND ((gtfs_lat >= ('-90'::integer)::double precision) AND (gtfs_lat <= (90)::double precision))) THEN public.st_setsrid(public.st_makepoint(gtfs_lon, gtfs_lat), 4326)
    ELSE NULL::public.geometry
END) STORED,
    source_file text NOT NULL,
    imported_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: candidates candidate_id; Type: DEFAULT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.candidates ALTER COLUMN candidate_id SET DEFAULT nextval('fnb_a.candidates_candidate_id_seq'::regclass);


--
-- Name: duplicate_review review_id; Type: DEFAULT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.duplicate_review ALTER COLUMN review_id SET DEFAULT nextval('fnb_a.duplicate_review_review_id_seq'::regclass);


--
-- Name: evidence evidence_id; Type: DEFAULT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.evidence ALTER COLUMN evidence_id SET DEFAULT nextval('fnb_a.evidence_evidence_id_seq'::regclass);


--
-- Name: extraction_batches batch_id; Type: DEFAULT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.extraction_batches ALTER COLUMN batch_id SET DEFAULT nextval('fnb_a.extraction_batches_batch_id_seq'::regclass);


--
-- Name: label_decision_log log_id; Type: DEFAULT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.label_decision_log ALTER COLUMN log_id SET DEFAULT nextval('fnb_a.label_decision_log_log_id_seq'::regclass);


--
-- Name: prohibited_source_quarantine quarantine_id; Type: DEFAULT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.prohibited_source_quarantine ALTER COLUMN quarantine_id SET DEFAULT nextval('fnb_a.prohibited_source_quarantine_quarantine_id_seq'::regclass);


--
-- Name: source_snapshot snapshot_id; Type: DEFAULT; Schema: fnb_a; Owner: -
--

ALTER TABLE ONLY fnb_a.source_snapshot ALTER COLUMN snapshot_id SET DEFAULT nextval('fnb_a.source_snapshot_snapshot_id_seq'::regclass);


--
-- Name: property_enquiry enquiry_id; Type: DEFAULT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_enquiry ALTER COLUMN enquiry_id SET DEFAULT nextval('fyp.property_enquiry_enquiry_id_seq'::regclass);


--
-- Name: property_features id; Type: DEFAULT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_features ALTER COLUMN id SET DEFAULT nextval('fyp.property_features_id_seq'::regclass);


--
-- Name: property_geospatial_features id; Type: DEFAULT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_geospatial_features ALTER COLUMN id SET DEFAULT nextval('fyp.property_geospatial_features_id_seq'::regclass);


--
-- Name: property_photos id; Type: DEFAULT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.property_photos ALTER COLUMN id SET DEFAULT nextval('fyp.property_photos_id_seq'::regclass);


--
-- Name: rental_properties id; Type: DEFAULT; Schema: fyp; Owner: -
--

ALTER TABLE ONLY fyp.rental_properties ALTER COLUMN id SET DEFAULT nextval('fyp.rental_properties_id_seq'::regclass);


--
-- Name: walk_edges id; Type: DEFAULT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.walk_edges ALTER COLUMN id SET DEFAULT nextval('fyp_features.walk_edges_id_seq'::regclass);


--
-- Name: we_edges id; Type: DEFAULT; Schema: fyp_features; Owner: -
--

ALTER TABLE ONLY fyp_features.we_edges ALTER COLUMN id SET DEFAULT nextval('fyp_features.we_edges_id_seq'::regclass);


--
-- Name: diva_roads gid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diva_roads ALTER COLUMN gid SET DEFAULT nextval('public.diva_roads_gid_seq'::regclass);


--
-- Name: gadm_country gid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gadm_country ALTER COLUMN gid SET DEFAULT nextval('public.gadm_country_gid_seq'::regclass);


--
-- Name: gadm_districts gid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gadm_districts ALTER COLUMN gid SET DEFAULT nextval('public.gadm_districts_gid_seq'::regclass);


--
-- Name: gadm_states gid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gadm_states ALTER COLUMN gid SET DEFAULT nextval('public.gadm_states_gid_seq'::regclass);


--
-- Name: landscan_2024 rid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.landscan_2024 ALTER COLUMN rid SET DEFAULT nextval('public.landscan_2024_rid_seq'::regclass);


--
-- Name: pr_props rid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pr_props ALTER COLUMN rid SET DEFAULT nextval('public.pr_props_rid_seq'::regclass);


--
-- Name: usense_props rid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usense_props ALTER COLUMN rid SET DEFAULT nextval('public.usense_props_rid_seq'::regclass);


--
-- Name: worldpop_2025_constrained rid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worldpop_2025_constrained ALTER COLUMN rid SET DEFAULT nextval('public.worldpop_2025_constrained_rid_seq'::regclass);


--
