"""The owner's decision about dispatches whose provider outcome never arrived.

Why this is not part of the consent flow
---------------------------------------
A dispatch that timed out may or may not have been billed. Its output cannot be
claimed and its consumed authority cannot be refunded, so the assessment is held
until the owner decides what happens to those attempts. That decision is *not* a
permission: it authorizes no call, discloses no payload and spends no budget.

It used to be recorded inside an execution-consent block, which meant the only
way to release the hold was to prepare and grant a replacement dispatch. The
owner who simply wanted the hold gone had to authorize a paid call to say so —
and the acknowledgement could not be separated from the generation it was
bundled with. This module records the decision on its own, in its own table, and
returns without dispatching anything.

What it deliberately does not do
--------------------------------
It does not dispatch, does not create consent, does not touch a receipt and does
not delete anything. The authorization, the run, the receipt and the consumed
budget stay exactly where they were; only the hold is released. The replacement
question is a separate, ordinary generation the owner may run afterwards, under
the same rules as any other: covered by an unused granted slot when the original
envelope still has one, otherwise after a fresh disclosure.
"""
from __future__ import annotations

from datetime import datetime, timezone
from uuid import uuid4

from sqlalchemy import text

from sitewise.project1.contracts import WorkflowHeld, digest

TABLE = 'public.m2_qg_recovery_acknowledgements'

#: The one decision this surface records. A different word would be a different
#: meaning, and the database CHECK constraint refuses it too.
DECISION = 'ABANDON_UNAVAILABLE_OUTPUTS_KEEP_CONSUMED_AUTHORITY'


def _bind(conn, actor_id):
    from sitewise.services.qg_v7_generation import _bind as bind
    bind(conn, actor_id)


def adopted(conn):
    return bool(conn.execute(
        text('SELECT to_regclass(:t) IS NOT NULL'), {'t': TABLE}).scalar())


def acknowledged_ids(conn, *, actor_id, assessment_id,
                     confirmation_id=None, context_id=None) -> set[str]:
    """Every dispatch this owner has already decided about, for one workflow.

    Read by the status endpoint, so the hold and the owner's decision are the
    same fact seen twice rather than two states that can drift apart. A database
    that has not adopted the table reports an empty set: the legacy consent-block
    acknowledgements still release their holds, so an older deployment keeps
    working instead of failing every status read.
    """
    if not adopted(conn):
        return set()
    clause = ''
    params = {'u': str(actor_id), 'a': str(assessment_id)}
    if confirmation_id is not None:
        clause += ' AND confirmation_id=:c'
        params['c'] = str(confirmation_id)
    if context_id is not None:
        clause += ' AND context_id=:ctx'
        params['ctx'] = str(context_id)
    rows = conn.execute(text(f'''SELECT authorization_id FROM {TABLE}
        WHERE owner_user_id=:u AND assessment_id=:a{clause}'''), params).scalars()
    return {str(value) for value in rows}


def record(engine, *, actor_id, assessment_id, authorization_ids, note=None):
    """Record the decision for exactly the dispatches still blocking the workflow.

    The caller owns one field: which attempts it is deciding about. The workflow
    the decision binds to (owner, assessment, confirmation, context, revision) is
    re-derived from the current source, never accepted from the caller — a
    decision aimed at another workflow is refused rather than silently
    re-pointed.

    Idempotent: deciding twice about the same attempt records one row and reports
    the second call as already acknowledged, because it is the same decision.
    """
    from sitewise.project1.qg_v7_input import build_input
    from sitewise.services.qg_generation_status import read as status_read

    source, provenance = build_input(
        engine, actor_id=actor_id, assessment_id=assessment_id, bank='customer')
    confirmation_id = provenance['confirmation_id']
    context_id = provenance['context_id']
    revision = int(provenance['revision'])
    current = status_read(
        engine, actor_id=actor_id, assessment_id=assessment_id,
        confirmation_id=confirmation_id, context_id=context_id)

    blocking = sorted(str(value) for value
                      in (current.get('blocking_unknown_authorization_ids') or []))
    in_flight = [str(value) for value
                 in (current.get('pending_authorization_ids') or [])]
    # An attempt that may still be on the wire cannot be decided about: its
    # outcome is not yet unknown, it is merely not yet known. Deciding now would
    # claim the authority was wasted while it may still produce a question.
    if in_flight:
        raise WorkflowHeld('QG_RECOVERY_ACK_DISPATCH_IN_FLIGHT',
                           detail={'pending_authorization_ids': in_flight,
                                   'provider_call_may_still_land': True})
    if not blocking:
        # Nothing terminal and unknown is outstanding. Refusing keeps the
        # decision a description of a real condition instead of a reusable token.
        raise WorkflowHeld('QG_RECOVERY_ACKNOWLEDGEMENT_NOT_APPLICABLE',
                           detail={'blocking_unknown_authorization_ids': []})

    supplied = sorted({str(value).strip() for value in (authorization_ids or [])
                       if str(value).strip()})
    if supplied != blocking:
        # A scope mismatch has a different remedy from a binding mismatch: the
        # caller was aiming at the right workflow but a stale set of dispatches.
        raise WorkflowHeld('QG_RECOVERY_ACK_SCOPE_MISMATCH', detail={
            'expected_count': len(blocking),
            'supplied_count': len(supplied),
            'missing': [value for value in blocking if value not in supplied],
            'unexpected': [value for value in supplied if value not in blocking]})

    acknowledged, already = [], []
    with engine.begin() as conn:
        _bind(conn, actor_id)
        if not adopted(conn):
            raise WorkflowHeld('QG_RECOVERY_ACKNOWLEDGEMENT_SCHEMA_NOT_ADOPTED',
                               detail={'table': TABLE})
        reasons = {str(row['authorization_id']): row['reason']
                   for row in conn.execute(text('''
                       SELECT r.qg_authorization_id AS authorization_id,
                              r.receipt_json->>'reason' AS reason
                       FROM public.m2_qg_v7_runs r
                       WHERE r.qg_authorization_id = ANY(CAST(:ids AS uuid[]))'''),
                       {'ids': blocking}).mappings()}
        now = datetime.now(timezone.utc)
        for authorization_id in blocking:
            decision_digest = digest({
                'decision': DECISION,
                'authorization_ids': [authorization_id],
                'owner_user_id': str(actor_id),
                'assessment_id': str(assessment_id),
                'confirmation_id': str(confirmation_id),
                'context_id': str(context_id),
                'revision': revision,
            })
            inserted = conn.execute(text(f'''INSERT INTO {TABLE}
                (acknowledgement_id,authorization_id,owner_user_id,assessment_id,
                 confirmation_id,context_id,assessment_revision,decision,
                 provider_outcome_reason,blocking_count,decision_digest,acknowledged_at)
                VALUES (:id,:auth,:u,:a,:c,:ctx,:rev,:decision,:reason,:count,:digest,:at)
                ON CONFLICT (authorization_id) DO NOTHING
                RETURNING acknowledgement_id'''),
                {'id': str(uuid4()), 'auth': authorization_id, 'u': str(actor_id),
                 'a': str(assessment_id), 'c': str(confirmation_id),
                 'ctx': str(context_id), 'rev': revision, 'decision': DECISION,
                 'reason': reasons.get(authorization_id), 'count': len(blocking),
                 'digest': decision_digest, 'at': now}).scalar()
            (acknowledged if inserted else already).append(authorization_id)

    # Read the released state *after* the decision is committed. The status read
    # opens its own connection, so inside the transaction it would still see the
    # pre-decision world and report the hold as standing — the answer would then
    # contradict the row that was just written.
    remaining = status_read(
        engine, actor_id=actor_id, assessment_id=assessment_id,
        confirmation_id=confirmation_id, context_id=context_id)
    blocking_remaining = [str(value) for value
                          in (remaining.get('blocking_unknown_authorization_ids') or [])]
    accounting = remaining.get('dispatch_accounting') or {}

    return {
        'decision': DECISION,
        'acknowledged_authorization_ids': acknowledged,
        'already_acknowledged_authorization_ids': already,
        'acknowledged_count': len(acknowledged),
        'blocking_remaining': blocking_remaining,
        'hold_released': not blocking_remaining,
        # Stated explicitly because the whole point of the split is that this
        # act authorizes nothing: no provider call, no consent row, no budget.
        'dispatch_authorized': False,
        'provider_calls': 0,
        'consent_rows_created': 0,
        'budget_spent': 0,
        # Nothing was deleted, and the numbers that prove it travel with the
        # answer so the surface can say so without a second read.
        'receipts_preserved': True,
        'questions_preserved': remaining.get('active_question_count', 0),
        'persisted_questions': remaining.get('persisted_questions', 0),
        'consumed_dispatches': accounting.get('reserved_dispatches', 0),
        'authorization_scope_unchanged': True,
        'note': note,
    }
