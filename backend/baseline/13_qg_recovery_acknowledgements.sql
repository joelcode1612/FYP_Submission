-- Owner decision about provider dispatches whose outcome was never confirmed.
--
-- Why this is its own table and not a consent row
-- ----------------------------------------------
-- An acknowledgement is not a permission. It authorizes no dispatch, discloses
-- no payload and spends no budget: it records that the owner has decided what
-- happens to an attempt whose outcome is unknowable. The execution-consent table
-- cannot hold that fact — its CHECK constraints require a complete slot
-- descriptor (round, purpose, ordinal, prompt hash, model, endpoint) for every
-- row, because every row there is a licence to call a provider.
--
-- Keeping the two apart is what lets an unresolved attempt be acknowledged
-- without a provider call, and it keeps the consent table's invariant intact:
-- one row there still means exactly one authorized dispatch.
--
-- Nothing is deleted by acknowledging. The authorization, the run, its receipt
-- and its consumed budget all stay on the record; this table only adds the
-- decision that releases the hold.
CREATE TABLE IF NOT EXISTS public.m2_qg_recovery_acknowledgements (
    acknowledgement_id uuid NOT NULL,
    -- One decision per dispatch, ever. A second acknowledgement of the same
    -- attempt is the same decision, so it is ignored rather than duplicated.
    authorization_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    assessment_id uuid NOT NULL,
    confirmation_id uuid NOT NULL,
    context_id uuid NOT NULL,
    assessment_revision integer NOT NULL,
    -- The exact decision vocabulary the recovery policy already uses. A new
    -- word here would be a new meaning, so the vocabulary is closed.
    decision text NOT NULL,
    -- The provider outcome that made the attempt unknowable, copied from the
    -- run receipt at decision time. The receipt remains the authority; this is
    -- the reason as it stood when the owner decided.
    provider_outcome_reason text,
    -- Number of dispatches the owner was shown as blocking when they decided.
    blocking_count integer NOT NULL,
    -- Digest of (decision, authorization_ids, owner, assessment, confirmation,
    -- context, revision). It makes the row tamper-evident and lets a reader
    -- prove the decision was not re-pointed at another workflow.
    decision_digest text NOT NULL,
    acknowledged_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT m2_qg_recovery_acknowledgements_pkey PRIMARY KEY (acknowledgement_id),
    CONSTRAINT m2_qg_recovery_acknowledgements_authorization_key UNIQUE (authorization_id),
    CONSTRAINT m2_qg_recovery_acknowledgements_assessment_fkey
        FOREIGN KEY (assessment_id) REFERENCES public.m2_assessments(id),
    CONSTRAINT m2_qg_recovery_acknowledgements_revision_check
        CHECK (assessment_revision >= 1),
    CONSTRAINT m2_qg_recovery_acknowledgements_decision_check
        CHECK (decision = 'ABANDON_UNAVAILABLE_OUTPUTS_KEEP_CONSUMED_AUTHORITY'),
    CONSTRAINT m2_qg_recovery_acknowledgements_count_check
        CHECK (blocking_count >= 1),
    CONSTRAINT m2_qg_recovery_acknowledgements_digest_check
        CHECK (decision_digest ~ '^[a-f0-9]{64}$')
);

CREATE INDEX IF NOT EXISTS m2_qg_recovery_acknowledgements_scope_idx
    ON public.m2_qg_recovery_acknowledgements
    (owner_user_id, assessment_id, confirmation_id, context_id);

ALTER TABLE public.m2_qg_recovery_acknowledgements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.m2_qg_recovery_acknowledgements FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS owner_scope ON public.m2_qg_recovery_acknowledgements;
CREATE POLICY owner_scope ON public.m2_qg_recovery_acknowledgements
    USING (owner_user_id = project1_actor()
           AND EXISTS (SELECT 1 FROM public.m2_assessments a
                       WHERE a.id = m2_qg_recovery_acknowledgements.assessment_id
                         AND a.owner_user_id = project1_actor()))
    WITH CHECK (owner_user_id = project1_actor()
                AND EXISTS (SELECT 1 FROM public.m2_assessments a
                            WHERE a.id = m2_qg_recovery_acknowledgements.assessment_id
                              AND a.owner_user_id = project1_actor()));

COMMENT ON TABLE public.m2_qg_recovery_acknowledgements IS
    'Owner acknowledgement of dispatches whose provider outcome was never confirmed. Records the decision only: it authorizes no dispatch, spends no budget and deletes no receipt.';
COMMENT ON COLUMN public.m2_qg_recovery_acknowledgements.decision IS
    'ABANDON_UNAVAILABLE_OUTPUTS_KEEP_CONSUMED_AUTHORITY: the output cannot be claimed and the consumed authority is not refunded.';
COMMENT ON COLUMN public.m2_qg_recovery_acknowledgements.decision_digest IS
    'sha256 over the decision and the exact workflow it binds to, so the row cannot be re-pointed at another assessment.';

-- The runtime principal records the decision; it is not given UPDATE or DELETE,
-- so a decision cannot be rewritten or removed once it is on the record. This
-- mirrors the grant the execution-consent table already carries, and it is why
-- the acknowledgement is append-only for the application role.
GRANT SELECT, INSERT ON public.m2_qg_recovery_acknowledgements TO p1_m2_runtime;
