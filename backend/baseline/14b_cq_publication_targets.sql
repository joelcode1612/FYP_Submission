-- 14b_cq_publication_targets.sql
--
-- Creates public.cq_publication_targets, the respondent target an owner
-- configures BEFORE a questionnaire campaign exists.
--
-- Why this file exists
-- -------------------
-- The table was present in the verified development database and in the
-- read-only schema dump (data/spatial/schema.sql), but no baseline script
-- created it. A fresh installation therefore produced a database in which
-- PUB-V2-07 ("Valid target respondent configuration") could not read its
-- evidence at all, and Stage 5 reported the requirement as UNAVAILABLE with
-- "relation cq_publication_targets does not exist". Saving a respondent target
-- failed for the same reason. This script closes that gap in the installation
-- sequence itself, so the defect cannot recur on a fresh install.
--
-- Dependency note
-- ---------------
-- PUB-V2-07 must be verifiable before publication, because the publication
-- transaction is what creates a campaign. cq_collection_state cannot serve that
-- purpose: it is keyed by campaign. The target is therefore persisted here
-- first, and carried into cq_collection_state at publication
-- (see services/cq_publication_target_service.py::carry_into_campaign).
--
-- Ordering
-- --------
-- Runs after 03_tables_core.sql (m2_assessments, users) and after
-- 01_roles.sql (p1_ee01_runtime, p1_cq_publisher). Applied by
-- install-database.ps1 before 15_verify_reduced_installation.sql.
--
-- Safety
-- ------
-- Transactional and idempotent: safe on an empty database and safe to re-run on
-- an existing one. It creates a table and its policies; it never alters, moves
-- or deletes an existing row, and never drops an existing object.

BEGIN;

CREATE TABLE IF NOT EXISTS public.cq_publication_targets (
    assessment_id     uuid                     NOT NULL,
    owner_user_id     uuid                     NOT NULL,
    respondent_target integer                  NOT NULL,
    last_request_id   uuid,
    created_at        timestamp with time zone DEFAULT now() NOT NULL,
    updated_at        timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cq_publication_targets_respondent_target_check
        CHECK (((respondent_target >= 1) AND (respondent_target <= 9999)))
);

-- Primary key: one planning figure per assessment. The service's
-- INSERT ... ON CONFLICT (assessment_id) depends on this constraint.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'cq_publication_targets_pkey'
          AND conrelid = 'public.cq_publication_targets'::regclass
    ) THEN
        ALTER TABLE ONLY public.cq_publication_targets
            ADD CONSTRAINT cq_publication_targets_pkey PRIMARY KEY (assessment_id);
    END IF;
END
$$;

-- The target belongs to an M2 assessment; deleting that assessment is refused
-- while a target exists, so a planning figure can never outlive its study.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'cq_publication_targets_assessment_id_fkey'
          AND conrelid = 'public.cq_publication_targets'::regclass
    ) THEN
        ALTER TABLE ONLY public.cq_publication_targets
            ADD CONSTRAINT cq_publication_targets_assessment_id_fkey
            FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id)
            ON DELETE RESTRICT;
    END IF;
END
$$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'cq_publication_targets_owner_user_id_fkey'
          AND conrelid = 'public.cq_publication_targets'::regclass
    ) THEN
        ALTER TABLE ONLY public.cq_publication_targets
            ADD CONSTRAINT cq_publication_targets_owner_user_id_fkey
            FOREIGN KEY (owner_user_id) REFERENCES public.users(user_id);
    END IF;
END
$$;

COMMENT ON TABLE public.cq_publication_targets IS 'The respondent target configured before a campaign exists. Carried into cq_collection_state at publication, which then becomes authoritative.';
COMMENT ON COLUMN public.cq_publication_targets.respondent_target IS 'Planning figure the entrepreneur chose. Never a count of responses received.';

-- Row level security: an owner sees and writes only their own target; the
-- publisher may read it to carry it into the campaign it is creating.
ALTER TABLE public.cq_publication_targets ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'cq_publication_targets'
          AND policyname = 'cq_publication_targets_owner_insert'
    ) THEN
        CREATE POLICY cq_publication_targets_owner_insert
            ON public.cq_publication_targets
            FOR INSERT TO p1_ee01_runtime
            WITH CHECK (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'cq_publication_targets'
          AND policyname = 'cq_publication_targets_owner_read'
    ) THEN
        CREATE POLICY cq_publication_targets_owner_read
            ON public.cq_publication_targets
            FOR SELECT TO p1_ee01_runtime
            USING (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'cq_publication_targets'
          AND policyname = 'cq_publication_targets_owner_update'
    ) THEN
        CREATE POLICY cq_publication_targets_owner_update
            ON public.cq_publication_targets
            FOR UPDATE TO p1_ee01_runtime
            USING (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)))
            WITH CHECK (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'cq_publication_targets'
          AND policyname = 'cq_publication_targets_publisher_read'
    ) THEN
        CREATE POLICY cq_publication_targets_publisher_read
            ON public.cq_publication_targets
            FOR SELECT TO p1_cq_publisher
            USING (((owner_user_id)::text = current_setting('project1.actor_id'::text, true)));
    END IF;
END
$$;

-- Table privileges, matching the live verified database and the policies above:
-- the owner runtime writes, the publisher reads.
GRANT SELECT,INSERT,UPDATE ON TABLE public.cq_publication_targets TO p1_ee01_runtime;
GRANT SELECT ON TABLE public.cq_publication_targets TO p1_cq_publisher;

COMMIT;
