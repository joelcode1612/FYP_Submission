/// Recovery-surface policy for the Stage 4 question-generation panel.
///
/// CP-B08B/CP-B08C: the panel must expose exactly one recovery operation. Those
/// decisions used to be ad-hoc fields and branches inside the widget, which made
/// them impossible to exercise without a browser and let a second surface drift
/// in unnoticed (the legacy `_generationPanel` card). They now live here as pure
/// functions, so every recovery scenario is directly testable.
///
/// What changed and why
/// --------------------
/// The recovery surface used to be a modal that opened itself, and the decision
/// about an attempt whose provider outcome never arrived could only be recorded
/// by granting a replacement dispatch. That coupling meant "the hold is gone"
/// and "another paid call is authorized" were the same act, so an owner who
/// merely wanted to clear the hold had to consent to a provider call to say so.
///
/// The acknowledgement is now its own operation with its own endpoint, and the
/// surface that offers it is inline: one status line and one contextual action,
/// inside the panel that owns the counts. Nothing opens itself, nothing blocks
/// the page, and a reload cannot re-present a decision the owner already made —
/// because the decision is server state, not a dialog that was dismissed.
library;

import '../data/qg_generation_api.dart';

/// How many outstanding measurement slots the server will allow a retry to ask
/// for.
///
/// A slot is objective + purpose + ordinal. The cumulative generation scope is
/// the authority; the campaign-verdict calculation is only a fallback for older
/// servers that do not publish a scope. A slot the server marks unrecoverable
/// must never be counted, because asking for it spends budget on work the
/// backend will refuse or duplicate.
int qgRecoveryEligibleQuantity({
  QgGenerationScope? scope,
  QgRecoveryReport? report,
}) {
  if (scope != null) return scope.eligible;
  if (report == null) return 0;
  final ids = <String>[];
  for (final round in report.rounds.reversed) {
    for (final verdict in round.verdicts) {
      final id = verdict.objectiveId.trim();
      if (verdict.recoverable && id.isNotEmpty && !ids.contains(id)) {
        ids.add(id);
      }
    }
  }
  if (ids.isEmpty) return 0;
  // A verdict list longer than the reported shortfall would over-ask.
  return report.remaining < ids.length ? report.remaining : ids.length;
}

/// The retry control's label, or `null` when no retry can honestly be offered.
///
/// "Retry 0" is not an action. When nothing is eligible the surface must explain
/// why instead of rendering a button that cannot dispatch.
///
/// [scopeBacked] distinguishes a quantity the server's cumulative scope named
/// from one inferred from per-objective verdicts; the former is exact, so the
/// label says so.
String? qgRetryActionLabel(int eligible, {bool scopeBacked = true}) =>
    eligible > 0
    ? 'Retry $eligible ${scopeBacked ? 'eligible ' : ''}missing '
          'question${eligible == 1 ? '' : 's'}'
    : null;

/// What the single recovery control does.
///
/// Two acts are deliberately distinct: acknowledging an attempt whose outcome
/// can never be known, and asking for another question. They are different
/// decisions with different consequences — one costs nothing and releases a
/// hold, the other spends budget — so they are never merged into one button
/// again.
enum QgRecoveryAction {
  /// Record the owner's decision about unresolved attempts. No dispatch.
  acknowledge,

  /// Retry the eligible missing slots.
  retry,

  /// Nothing can be dispatched from here; re-read the server state.
  recheck,
}

/// The inline recovery status and its one action.
final class QgRecoverySurface {
  const QgRecoverySurface({
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.action,
    required this.blocking,
    this.eligible = 0,
  });

  final String title;
  final String detail;
  final String actionLabel;
  final QgRecoveryAction action;

  /// Whether the surface is about an unresolved provider outcome rather than a
  /// shortfall. It changes the wording, never the layout.
  final bool blocking;

  final int eligible;
}

/// Decides whether the inline recovery status is shown, and what its one action
/// is.
///
/// Returns `null` when another surface owns the interaction — a running
/// dispatch, a busy consent grant, or a disclosure the owner is reading. Drawing
/// a recovery action underneath a modal disclosure would offer a second decision
/// about the same campaign.
///
/// The order is the order the owner can act in: an unresolved outcome holds the
/// whole workflow, so it is stated before any shortfall, and it is released
/// before anything is dispatched again.
QgRecoverySurface? qgRecoverySurface({
  required bool hasBlockingUnknownDispatches,
  required int blockingCount,
  required int requested,
  required int persisted,
  required int remaining,
  required int eligible,
  required bool scopeBacked,
  required bool busy,
  required bool consentOpen,
}) {
  if (busy || consentOpen) return null;
  if (hasBlockingUnknownDispatches && blockingCount > 0) {
    final attempts = blockingCount == 1
        ? '1 attempt'
        : '$blockingCount attempts';
    return QgRecoverySurface(
      title: 'An earlier request was not confirmed',
      detail:
          '$attempts ended without a confirmed outcome. The provider may have '
          'produced — and charged for — a response that never reached us, so '
          'the output cannot be claimed and the budget it used is not '
          'refunded. Acknowledging records that decision: nothing is sent, '
          'every receipt stays on the record, and your $persisted saved '
          'question${persisted == 1 ? '' : 's'} are untouched.',
      actionLabel: 'Acknowledge $attempts',
      action: QgRecoveryAction.acknowledge,
      blocking: true,
      eligible: eligible,
    );
  }
  if (remaining <= 0) return null;
  final retryLabel = qgRetryActionLabel(eligible, scopeBacked: scopeBacked);
  if (retryLabel == null) {
    return QgRecoverySurface(
      title: 'Question generation is incomplete',
      detail:
          '$persisted of $requested questions saved; $remaining remain '
          'unresolved and none of them is currently eligible for retry.',
      actionLabel: 'Re-check generation state',
      action: QgRecoveryAction.recheck,
      blocking: false,
    );
  }
  return QgRecoverySurface(
    title: 'Question generation is incomplete',
    detail:
        '$persisted of $requested questions saved; $remaining remain '
        'unresolved. Retrying targets only the eligible missing scope and '
        'preserves what is already saved.',
    actionLabel: retryLabel,
    action: QgRecoveryAction.retry,
    blocking: false,
    eligible: eligible,
  );
}
