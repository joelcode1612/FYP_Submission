-- Targeted schema compatibility migration for the longer adaptive QG prompt version.
-- Preserve full identifiers, constraints, records and existing security policies.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL lock_timeout = '10s';
ALTER TABLE public.m2_qg_authorizations ALTER COLUMN prompt_version TYPE text;
ALTER TABLE public.m2_qg_candidates ALTER COLUMN prompt_version TYPE text;
ALTER TABLE public.m2_qg_consent_grants ALTER COLUMN prompt_version TYPE text;
COMMIT;
