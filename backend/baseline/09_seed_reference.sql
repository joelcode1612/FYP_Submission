-- Mandatory non-personal reference data.
-- Source: read-only export of the verified authoritative schema.
-- Tables: public.district_population (175 rows), fyp.dosm_flood_impact (90 rows).

--
-- PostgreSQL database dump
--


-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: dosm_flood_impact; Type: TABLE DATA; Schema: fyp; Owner: -
--

COPY fyp.dosm_flood_impact (report_year, geo_level, state_name, district_name, metric, loss_rm_million, damage_scope, source_url, source_note, imported_at) FROM stdin;
2024	state	Johor		overall_flood_loss	59.000000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Kedah		overall_flood_loss	193.700000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Kelantan		overall_flood_loss	263.000000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Melaka		overall_flood_loss	8.900000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Negeri Sembilan		overall_flood_loss	20.500000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Pahang		overall_flood_loss	37.300000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Pulau Pinang		overall_flood_loss	8.700000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Perak		overall_flood_loss	57.200000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Perlis		overall_flood_loss	5.100000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Selangor		overall_flood_loss	22.600000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Terengganu		overall_flood_loss	182.000000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Sabah		overall_flood_loss	36.800000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	Sarawak		overall_flood_loss	27.400000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	W.P. Kuala Lumpur		overall_flood_loss	8.100000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	W.P. Labuan		overall_flood_loss	2.400000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2024	state	W.P. Putrajaya		overall_flood_loss	0.700000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Johor		overall_flood_loss	72.100000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Kedah		overall_flood_loss	36.700000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Kelantan		overall_flood_loss	88.500000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Melaka		overall_flood_loss	14.200000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Negeri Sembilan		overall_flood_loss	16.400000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Pahang		overall_flood_loss	44.100000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Pulau Pinang		overall_flood_loss	12.300000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Perak		overall_flood_loss	36.700000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Perlis		overall_flood_loss	30.000000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Selangor		overall_flood_loss	52.900000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Terengganu		overall_flood_loss	89.200000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Sabah		overall_flood_loss	58.400000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	Sarawak		overall_flood_loss	61.200000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	W.P. Kuala Lumpur		overall_flood_loss	20.800000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	W.P. Labuan		overall_flood_loss	2.300000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2025	state	W.P. Putrajaya		overall_flood_loss	1.300000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	English summary infographic; RM million	2026-11-27 16:13:38.713477+08
2023	national			overall_flood_loss	755.400000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	National summary; RM million	2026-11-27 16:13:38.713477+08
2023	national			living_quarters_loss	168.300000	named_damage_category	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	National summary; RM million	2026-11-27 16:13:38.713477+08
2023	national			vehicle_loss	22.300000	named_damage_category	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	National summary; RM million	2026-11-27 16:13:38.713477+08
2023	national			business_premises_loss	53.200000	named_damage_category	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	National summary; RM million	2026-11-27 16:13:38.713477+08
2023	national			manufacturing_loss	10.300000	named_damage_category	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	National summary; RM million	2026-11-27 16:13:38.713477+08
2023	national			agriculture_loss	120.600000	named_damage_category	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	National summary; RM million	2026-11-27 16:13:38.713477+08
2023	national			public_assets_infrastructure_loss	380.700000	named_damage_category	https://www.dosm.gov.my/uploads/release-content/file_20250319120754.pdf	National summary; RM million	2026-11-27 16:13:38.713477+08
2024	national			overall_flood_loss	933.400000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2024	national			living_quarters_loss	372.200000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2024	national			vehicle_loss	17.300000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2024	national			business_premises_loss	54.100000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2024	national			manufacturing_loss	1.200000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2024	national			agriculture_loss	185.200000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2024	national			public_assets_infrastructure_loss	303.400000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	national			overall_flood_loss	636.900000	all_reported_damage_categories	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	national			living_quarters_loss	183.800000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	national			vehicle_loss	6.800000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	national			business_premises_loss	13.400000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	national			manufacturing_loss	0.100000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	national			agriculture_loss	52.600000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	national			public_assets_infrastructure_loss	380.200000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	National summary; RM million	2026-11-27 16:13:38.713477+08
2025	district	Johor	Johor Bahru	selected_damage_loss	15.900000	living_quarters_vehicles_business_premises_manufacturing_only	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected three highest districts; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2025	district	Pahang	Kuantan	selected_damage_loss	15.600000	living_quarters_vehicles_business_premises_manufacturing_only	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected three highest districts; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2025	district	Sarawak	Bintulu	selected_damage_loss	13.500000	living_quarters_vehicles_business_premises_manufacturing_only	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected three highest districts; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2025	state	Sarawak		business_premises_loss	2.700000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2024	state	Sarawak		business_premises_loss	0.200000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2025	state	Johor		business_premises_loss	2.100000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2024	state	Johor		business_premises_loss	3.400000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2025	state	Sabah		business_premises_loss	1.800000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2024	state	Sabah		business_premises_loss	1.200000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2025	state	Kedah		business_premises_loss	1.300000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2024	state	Kedah		business_premises_loss	4.300000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2025	state	Pahang		business_premises_loss	1.300000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2024	state	Pahang		business_premises_loss	0.400000	named_damage_category	https://www.dosm.gov.my/site/downloadrelease?admin_view=&id=special-report-on-impact-of-floods-in-malaysia2025&lang=English	Selected states in DOSM 2025 release; not comprehensive; RM million	2026-11-27 16:13:38.713477+08
2021	national			overall_flood_loss	6112.500000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/content-downloads/file_20260415121023.pdf	2025 press statement, Chart 1; RM million	2026-11-27 16:19:46.67767+08
2022	national			agriculture_loss	154.500000	named_damage_category	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-	2023 release, prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2022	national			business_premises_loss	50.300000	named_damage_category	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-	2023 release, prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2022	national			living_quarters_loss	157.400000	named_damage_category	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-	2023 release, prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2022	national			manufacturing_loss	8.700000	named_damage_category	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-	2023 release, prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2022	national			overall_flood_loss	1026.500000	all_reported_damage_categories	https://www.dosm.gov.my/uploads/content-downloads/file_20260415121023.pdf	2025 press statement, Chart 1; RM million	2026-11-27 16:19:46.67767+08
2022	national			public_assets_infrastructure_loss	636.800000	named_damage_category	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-	2023 release, prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2022	national			vehicle_loss	18.800000	named_damage_category	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-	2023 release, prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Johor		overall_flood_loss	275.000000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Kedah		overall_flood_loss	21.400000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Kelantan		overall_flood_loss	139.700000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Melaka		overall_flood_loss	5.800000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Negeri Sembilan		overall_flood_loss	11.600000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Pahang		overall_flood_loss	74.800000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Perak		overall_flood_loss	46.900000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Perlis		overall_flood_loss	4.700000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Pulau Pinang		overall_flood_loss	8.300000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Sabah		overall_flood_loss	26.100000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Sarawak		overall_flood_loss	29.800000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Selangor		overall_flood_loss	13.900000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	Terengganu		overall_flood_loss	77.700000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	W.P. Kuala Lumpur		overall_flood_loss	15.600000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	W.P. Labuan		overall_flood_loss	3.400000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
2023	state	W.P. Putrajaya		overall_flood_loss	0.800000	all_reported_damage_categories	https://www.dosm.gov.my/portal-main/release-content/special-report-on-impact-of-floods-in-malaysia-2024	2024 full report, Exhibit 2, printed p.48; prior-year comparison; RM million	2026-11-27 16:19:46.67767+08
\.


--
-- Data for Name: district_population; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.district_population (state, district, date, population_persons, male_persons, female_persons) FROM stdin;
Johor	Pontian	2024-01-01	177900	95500	82300
Johor	Pontian	2025-01-01	177800	95100	82700
Johor	Pontian	2026-01-01	177800	94700	83100
Johor	Segamat	2020-01-01	197800	103200	94600
Johor	Segamat	2021-01-01	197400	102400	95000
Johor	Segamat	2022-01-01	198200	102800	95400
Johor	Segamat	2023-01-01	201600	105400	96300
Johor	Segamat	2024-01-01	205100	108100	97000
Johor	Segamat	2025-01-01	204400	107100	97200
Johor	Segamat	2026-01-01	203800	106300	97500
Johor	Tangkak	2020-01-01	163400	85200	78200
Johor	Tangkak	2021-01-01	164000	85200	78800
Johor	Tangkak	2022-01-01	164600	85500	79100
Johor	Tangkak	2023-01-01	167100	87200	79900
Johor	Tangkak	2024-01-01	169400	88800	80700
Johor	Tangkak	2025-01-01	169200	88300	80900
Johor	Tangkak	2026-01-01	168900	87800	81000
Pulau Pinang	Barat Daya	2020-01-01	237700	120200	117500
Pulau Pinang	Barat Daya	2021-01-01	238500	120800	117800
Pulau Pinang	Barat Daya	2022-01-01	239600	121200	118400
Pulau Pinang	Barat Daya	2023-01-01	244200	122900	121300
Pulau Pinang	Barat Daya	2024-01-01	248200	124400	123900
Pulau Pinang	Barat Daya	2025-01-01	249900	125100	124800
Pulau Pinang	Barat Daya	2026-01-01	250600	125500	125100
Pulau Pinang	Seberang Perai Selatan	2020-01-01	184000	92800	91200
Pulau Pinang	Seberang Perai Selatan	2021-01-01	186500	93600	92900
Selangor	Klang	2022-01-01	1094100	590100	504000
Johor	Batu Pahat	2020-01-01	495300	261600	233700
Johor	Batu Pahat	2021-01-01	497200	262000	235200
Johor	Batu Pahat	2022-01-01	497500	261500	236000
Johor	Batu Pahat	2023-01-01	504000	266000	238000
Johor	Batu Pahat	2024-01-01	510100	270200	239900
Johor	Batu Pahat	2025-01-01	511700	270700	241000
Johor	Batu Pahat	2026-01-01	513400	271300	242100
Johor	Johor Bahru	2020-01-01	1711200	907300	803900
Johor	Johor Bahru	2021-01-01	1715400	905600	809800
Johor	Johor Bahru	2022-01-01	1723700	909600	814100
Johor	Johor Bahru	2023-01-01	1761600	934900	826700
Johor	Johor Bahru	2024-01-01	1799100	960300	838800
Johor	Johor Bahru	2025-01-01	1813400	967400	846000
Johor	Johor Bahru	2026-01-01	1827200	974600	852600
Johor	Kluang	2020-01-01	323800	179300	144400
Johor	Kluang	2021-01-01	325300	179700	145600
Johor	Kluang	2022-01-01	323500	177500	146000
Johor	Kluang	2023-01-01	328700	181400	147300
Johor	Kluang	2024-01-01	333700	185100	148600
Johor	Kluang	2025-01-01	335000	185600	149400
Johor	Kluang	2026-01-01	336400	186300	150100
Johor	Kota Tinggi	2020-01-01	222400	118400	104000
Johor	Kota Tinggi	2021-01-01	223600	118500	105100
Johor	Kota Tinggi	2022-01-01	224900	118900	106000
Johor	Kota Tinggi	2023-01-01	229300	121900	107400
Johor	Kota Tinggi	2024-01-01	233500	124800	108800
Johor	Kota Tinggi	2025-01-01	234600	125100	109500
Johor	Kota Tinggi	2026-01-01	235900	125600	110300
Johor	Kulai	2020-01-01	329500	177700	151800
Johor	Kulai	2021-01-01	328200	176200	152000
Johor	Kulai	2022-01-01	329200	176500	152700
Johor	Kulai	2023-01-01	340300	183700	156600
Johor	Kulai	2024-01-01	351300	191000	160400
Johor	Kulai	2025-01-01	352700	191500	161300
Johor	Kulai	2026-01-01	354200	192100	162100
Johor	Mersing	2020-01-01	78200	41900	36300
Johor	Mersing	2021-01-01	78800	42100	36700
Johor	Mersing	2022-01-01	79100	42100	36900
Johor	Mersing	2023-01-01	80100	42800	37300
Johor	Mersing	2024-01-01	81000	43400	37600
Johor	Mersing	2025-01-01	81300	43500	37900
Johor	Mersing	2026-01-01	81700	43500	38100
Johor	Muar	2020-01-01	314800	173300	141500
Johor	Muar	2021-01-01	315800	173500	142300
Johor	Muar	2022-01-01	314000	171200	142800
Johor	Muar	2023-01-01	318700	175000	143700
Johor	Muar	2024-01-01	323200	178600	144700
Johor	Muar	2025-01-01	323900	178500	145400
Johor	Muar	2026-01-01	325000	178800	146200
Johor	Pontian	2020-01-01	173300	93200	80100
Johor	Pontian	2021-01-01	174200	93600	80600
Johor	Pontian	2022-01-01	173600	92700	80900
Johor	Pontian	2023-01-01	175800	94200	81600
Pulau Pinang	Seberang Perai Selatan	2022-01-01	185500	93500	92000
Pulau Pinang	Seberang Perai Selatan	2023-01-01	186800	94100	92700
Pulau Pinang	Seberang Perai Selatan	2024-01-01	188100	94600	93500
Pulau Pinang	Seberang Perai Selatan	2025-01-01	189500	95200	94400
Pulau Pinang	Seberang Perai Selatan	2026-01-01	191000	95800	95200
Selangor	Klang	2023-01-01	1134000	620200	513800
Selangor	Klang	2024-01-01	1174700	651200	523500
Selangor	Klang	2025-01-01	1183200	655700	527500
Selangor	Klang	2026-01-01	1191200	659900	531300
Selangor	Kuala Langat	2020-01-01	307400	161400	146100
Selangor	Kuala Langat	2021-01-01	312200	162600	149700
Pulau Pinang	Seberang Perai Tengah	2020-01-01	423000	224700	198300
Pulau Pinang	Seberang Perai Tengah	2021-01-01	421600	223300	198200
Pulau Pinang	Seberang Perai Tengah	2022-01-01	422800	223700	199000
Pulau Pinang	Seberang Perai Tengah	2023-01-01	433500	230700	202900
Pulau Pinang	Seberang Perai Tengah	2024-01-01	443200	236900	206300
Pulau Pinang	Seberang Perai Tengah	2025-01-01	445500	238200	207400
Pulau Pinang	Seberang Perai Tengah	2026-01-01	446700	238700	208000
Pulau Pinang	Seberang Perai Utara	2020-01-01	339100	172400	166600
Pulau Pinang	Seberang Perai Utara	2021-01-01	339800	172600	167200
Pulau Pinang	Seberang Perai Utara	2022-01-01	341300	173300	168000
Pulau Pinang	Seberang Perai Utara	2023-01-01	346600	176200	170400
Pulau Pinang	Seberang Perai Utara	2024-01-01	351000	178500	172500
Pulau Pinang	Seberang Perai Utara	2025-01-01	353100	179500	173600
Pulau Pinang	Seberang Perai Utara	2026-01-01	354700	180200	174400
Pulau Pinang	Timur Laut	2020-01-01	556600	282400	274100
Pulau Pinang	Timur Laut	2021-01-01	553600	281000	272600
Pulau Pinang	Timur Laut	2022-01-01	551800	279300	272500
Pulau Pinang	Timur Laut	2023-01-01	561600	284700	276900
Pulau Pinang	Timur Laut	2024-01-01	569900	289300	280600
Pulau Pinang	Timur Laut	2025-01-01	566300	287000	279300
Pulau Pinang	Timur Laut	2026-01-01	565300	286400	279000
Selangor	Gombak	2020-01-01	942400	491800	450600
Selangor	Gombak	2021-01-01	948000	495600	452400
Selangor	Gombak	2022-01-01	950200	494300	455900
Selangor	Gombak	2023-01-01	966200	503600	462600
Selangor	Gombak	2024-01-01	979900	511700	468300
Selangor	Gombak	2025-01-01	985900	515000	470900
Selangor	Gombak	2026-01-01	991900	517900	473900
Selangor	Klang	2020-01-01	1088900	590700	498200
Selangor	Klang	2021-01-01	1078700	573400	505300
Selangor	Kuala Langat	2022-01-01	314500	164300	150200
Selangor	Kuala Langat	2023-01-01	320700	168000	152700
Selangor	Kuala Langat	2024-01-01	326400	171300	155100
Selangor	Kuala Langat	2025-01-01	329100	172400	156700
Selangor	Kuala Langat	2026-01-01	331600	173400	158200
Selangor	Kuala Selangor	2020-01-01	281700	144100	137600
Selangor	Kuala Selangor	2021-01-01	285100	145200	140000
Selangor	Kuala Selangor	2022-01-01	287600	146700	141000
Selangor	Kuala Selangor	2023-01-01	293200	150200	143000
Selangor	Kuala Selangor	2024-01-01	298400	153400	145100
Selangor	Kuala Selangor	2025-01-01	301700	155100	146600
Selangor	Kuala Selangor	2026-01-01	305000	156800	148200
Selangor	Petaling	2020-01-01	2298100	1221500	1076600
Selangor	Petaling	2021-01-01	2315700	1235700	1080000
Selangor	Petaling	2022-01-01	2304800	1219900	1084900
Selangor	Petaling	2023-01-01	2334700	1238700	1096100
Selangor	Petaling	2024-01-01	2359700	1253800	1105900
Selangor	Petaling	2025-01-01	2370700	1259100	1111500
Selangor	Petaling	2026-01-01	2382000	1265200	1116700
Selangor	Sabak Bernam	2020-01-01	107100	55800	51300
Selangor	Sabak Bernam	2021-01-01	107500	55800	51700
Selangor	Sabak Bernam	2022-01-01	107900	56100	51800
Selangor	Sabak Bernam	2023-01-01	109200	56900	52300
Selangor	Sabak Bernam	2024-01-01	110300	57600	52700
Selangor	Sabak Bernam	2025-01-01	110500	57600	52900
Selangor	Sabak Bernam	2026-01-01	110900	57600	53200
Selangor	Sepang	2020-01-01	325200	174600	150700
Selangor	Sepang	2021-01-01	330700	177400	153300
Selangor	Sepang	2022-01-01	331500	177000	154500
Selangor	Sepang	2023-01-01	339200	181600	157600
Selangor	Sepang	2024-01-01	347000	186300	160600
Selangor	Sepang	2025-01-01	350500	188000	162500
Selangor	Sepang	2026-01-01	354100	189600	164500
Selangor	Ulu Langat	2020-01-01	1400500	741600	658900
Selangor	Ulu Langat	2021-01-01	1393300	735700	657600
Selangor	Ulu Langat	2022-01-01	1413300	745300	668000
Selangor	Ulu Langat	2023-01-01	1460300	777000	683300
Selangor	Ulu Langat	2024-01-01	1508000	809600	698500
Selangor	Ulu Langat	2025-01-01	1517400	814100	703200
Selangor	Ulu Langat	2026-01-01	1526400	818300	708100
Selangor	Ulu Selangor	2020-01-01	243000	129300	113700
Selangor	Ulu Selangor	2021-01-01	243400	128700	114700
Selangor	Ulu Selangor	2022-01-01	246400	130500	115800
Selangor	Ulu Selangor	2023-01-01	252200	134500	117700
Selangor	Ulu Selangor	2024-01-01	258300	138600	119700
Selangor	Ulu Selangor	2025-01-01	259800	139100	120600
Selangor	Ulu Selangor	2026-01-01	261200	139600	121600
W.P. Kuala Lumpur	W.P. Kuala Lumpur	2020-01-01	1982100	1058900	923200
W.P. Kuala Lumpur	W.P. Kuala Lumpur	2021-01-01	1964000	1045200	918800
W.P. Kuala Lumpur	W.P. Kuala Lumpur	2022-01-01	1961200	1040800	920300
W.P. Kuala Lumpur	W.P. Kuala Lumpur	2023-01-01	2005700	1072100	933600
W.P. Kuala Lumpur	W.P. Kuala Lumpur	2024-01-01	2067500	1116900	950600
W.P. Kuala Lumpur	W.P. Kuala Lumpur	2025-01-01	2075200	1120300	954900
W.P. Kuala Lumpur	W.P. Kuala Lumpur	2026-01-01	2082300	1123500	958800
\.


--
-- PostgreSQL database dump complete
--


