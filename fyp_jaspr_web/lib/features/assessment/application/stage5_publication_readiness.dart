/// The single publication-readiness presentation model for Stage 5.
///
/// Stage 5 had three independent re-derivations of the same verdict:
/// `_publishAvailable` decided whether the button opened, `_publishStateLabel`
/// decided what the header said, and `_publishCaption` decided what the sentence
/// beneath it said. Each read `_publication` separately, so a state one of them
/// did not consider — a retained report after a failed refresh, for instance —
/// could produce a header that contradicted the button.
///
/// This module collapses them into one gate ([stage5PublishGate]) and one
/// progress figure ([stage5ChecklistProgress]), computed from the server's own
/// PUB-V2 response. Nothing here decides whether a requirement is met: every
/// status, reason and corrective action is copied from [PublicationReport]. The
/// functions are pure, which is what lets `tool/verify_stage5_publication.dart`
/// assert the behaviour without a browser.
///
/// ## What was removed, and why
///
/// * A second checklist assembled from `ComposedQuestionnaire.questionnaireReadiness`
///   — a different engine answering a different question, which is why the page
///   could show "no blocking requirements" beside a publish that refused.
/// * A flat blocker list rendered *beside* the seven rows. The backend derives
///   both from one list (`publication_readiness_v2.decide`), so every blocker
///   sentence was a verbatim copy of a row's own `explanation`, and every
///   blocker code was a copy of that row's first reason code. The blockers are
///   now attributed to their row by `requirement` and folded into it.
library;

import 'package:sitewise_jaspr_web/features/assessment/data/assessment_api.dart';
import 'package:sitewise_jaspr_web/features/assessment/data/stage5_publication_api.dart';

/// One row of the seven-requirement checklist.
///
/// A row is the requirement plus the blockers the server attributed to it. The
/// attribution is server-side (`PublicationBlocker.requirement`), not a match on
/// wording, so a code that belongs to a different requirement can never be shown
/// under this one.
class Stage5ChecklistRow {
  const Stage5ChecklistRow({
    required this.requirement,
    this.blockers = const <PublicationBlocker>[],
  });

  final PublicationRequirement requirement;
  final List<PublicationBlocker> blockers;

  String get id => requirement.id;

  /// `01` … `07`, the compact label used when the row is not yet satisfied.
  String get ordinal => requirement.ordinal;

  String get name => requirement.name;

  bool get satisfied => requirement.isSatisfied;

  /// Infrastructure, not a document defect: the remedy is to investigate the
  /// service, not to edit the questionnaire.
  bool get unavailable => requirement.isUnavailable;

  /// Waiting on evidence an earlier requirement has not produced.
  bool get notVerified => requirement.isNotVerified;

  String get statusLabel => requirement.statusLabel;

  String get correctiveAction => requirement.correctiveAction.trim();

  /// The server's own explanation of what is wrong.
  String get reason => requirement.explanation.trim();

  /// True when the owner is the one who can clear this row.
  bool get needsOwnerAction => requirement.ownerAction == 'OWNER';

  /// The first machine reason code, which is the one the backend puts on the
  /// blocker list. Shown in the row so a refusal can be quoted exactly.
  String? get primaryReasonCode =>
      requirement.reasonCodes.isEmpty ? null : requirement.reasonCodes.first;

  /// The questions this row names, from the requirement itself.
  ///
  /// The blocker items carry the same ids; they are merged so a row lists each
  /// question once even when two codes name it.
  List<String> get affectedQuestionIds {
    final ids = <String>{...requirement.affectedQuestionIds};
    for (final blocker in blockers) {
      for (final item in blocker.items) {
        final id = item.questionId;
        if (id != null && id.isNotEmpty) ids.add(id);
      }
    }
    return ids.toList(growable: false);
  }

  /// What the owner has to do, or `null` when nothing is outstanding.
  ///
  /// The corrective action is preferred because it is a sentence the backend
  /// wrote for this exact state; the blocker's `detail` is the same field, so it
  /// is only a fallback for an older payload that sent one and not the other.
  String? get action {
    if (satisfied) return null;
    if (correctiveAction.isNotEmpty) return correctiveAction;
    for (final blocker in blockers) {
      final message = blocker.message?.trim() ?? '';
      if (message.isNotEmpty) return message;
    }
    return null;
  }

  /// The failure reason, or `null` when there is nothing to explain.
  ///
  /// A satisfied row never carries a reason: the server omits the fields, and
  /// rendering an empty line under a tick reads as an unresolved problem.
  String? get failureReason {
    if (satisfied) return null;
    if (reason.isNotEmpty) return reason;
    for (final blocker in blockers) {
      final message = blocker.message?.trim() ?? '';
      if (message.isNotEmpty && message != action) return message;
    }
    return null;
  }
}

/// The seven rows, in contract order, with blockers attributed to them.
///
/// An empty report produces an empty list rather than seven passes: "not read
/// yet" is not "nothing outstanding".
List<Stage5ChecklistRow> stage5ChecklistRows(PublicationReport? report) {
  if (report == null || report.requirements.isEmpty) {
    return const <Stage5ChecklistRow>[];
  }
  final byRequirement = <String, List<PublicationBlocker>>{};
  for (final blocker in report.publicationBlockers) {
    final id = blocker.requirement;
    if (id == null || id.isEmpty) continue;
    (byRequirement[id] ??= <PublicationBlocker>[]).add(blocker);
  }
  return [
    for (final requirement in report.requirements)
      Stage5ChecklistRow(
        requirement: requirement,
        blockers: byRequirement[requirement.id] ?? const <PublicationBlocker>[],
      ),
  ];
}

/// The count and progress shown beside the checklist heading.
class Stage5ChecklistProgress {
  const Stage5ChecklistProgress({
    required this.satisfied,
    required this.total,
    required this.verified,
    required this.complete,
  });

  /// The seven-requirement contract is fixed, so the denominator is seven even
  /// before a response arrives. A checklist that reads "0 of 0" is not a
  /// progress report.
  static const int contractTotal = 7;

  final int satisfied;
  final int total;

  /// False until a response has been read. An unverified checklist is never
  /// rendered as zero-of-seven-complete either.
  final bool verified;

  final bool complete;

  /// Whole percent, clamped. `0` when nothing has been verified, so the bar is
  /// empty rather than misleadingly part-filled.
  int get percent {
    if (!verified || total <= 0) return 0;
    final value = ((satisfied / total) * 100).round();
    return value < 0 ? 0 : (value > 100 ? 100 : value);
  }

  /// `5 of 7 completed`, or `Not verified` before a read.
  String get label =>
      verified ? '$satisfied of $total completed' : 'Not verified';
}

Stage5ChecklistProgress stage5ChecklistProgress(PublicationReport? report) {
  if (report == null) {
    return const Stage5ChecklistProgress(
      satisfied: 0,
      total: Stage5ChecklistProgress.contractTotal,
      verified: false,
      complete: false,
    );
  }
  final total = report.requirements.isEmpty
      ? Stage5ChecklistProgress.contractTotal
      : report.requirementsTotal;
  final satisfied = report.requirementsSatisfied;
  return Stage5ChecklistProgress(
    satisfied: satisfied,
    total: total,
    verified: report.requirements.isNotEmpty,
    complete: report.requirements.isNotEmpty && satisfied == total,
  );
}

/// What the one Publish control may do right now.
///
/// This is the only place the button's availability is decided, and the header
/// label and the caption are derived from the same value, so they cannot
/// disagree with it.
enum Stage5PublishGate {
  /// A publish request is in flight.
  publishing,

  /// A read is in flight and no verdict has ever been obtained.
  checking,

  /// No verification has been read for this questionnaire.
  unverified,

  /// A previous verification is retained but a refresh failed, so the verdict
  /// cannot be trusted. Deliberately not `ready`: a retained "publishable"
  /// report is not permission to write.
  stale,

  /// The release already exists. Publishing again is idempotent and writes
  /// nothing, so this is a finished state rather than a refusal.
  published,

  /// The server says this document may be written now.
  ready,

  /// The server says it may not, and named the requirements that are open.
  blocked,

  /// The publication service itself cannot answer.
  unavailable,
}

/// The single publication verdict for this screen.
///
/// [checking] and [publishing] are passed in because they are transport state,
/// not part of the server's report.
Stage5PublishGate stage5PublishGate({
  required PublicationReport? report,
  required bool stale,
  required bool checking,
  required bool publishing,
  required bool failed,
  PublicationBlock block = PublicationBlock.unknown,
}) {
  if (publishing) return Stage5PublishGate.publishing;
  // A retained report does not override a failed refresh: the verdict is the
  // thing that could not be confirmed.
  if (stale) return Stage5PublishGate.stale;
  if (failed) {
    return block == PublicationBlock.unavailable ||
            block == PublicationBlock.unauthenticated
        ? Stage5PublishGate.unavailable
        : Stage5PublishGate.unverified;
  }
  if (report == null) {
    return checking ? Stage5PublishGate.checking : Stage5PublishGate.unverified;
  }
  if (report.isAlreadyPublished || report.receiptVerified) {
    return Stage5PublishGate.published;
  }
  if (report.isPublishable) return Stage5PublishGate.ready;
  if (report.requirementVerdict == 'SERVICE_UNAVAILABLE') {
    return Stage5PublishGate.unavailable;
  }
  return Stage5PublishGate.blocked;
}

/// True only for [Stage5PublishGate.ready]. Named so the button reads as one
/// condition rather than a chain of them.
bool stage5PublishAllowed(Stage5PublishGate gate) =>
    gate == Stage5PublishGate.ready;

// ---------------------------------------------------------------------------
// Read coordination
// ---------------------------------------------------------------------------

/// The result of one publication read, including what to do when it failed.
///
/// [report] survives a failed refresh on purpose (CP04). Discarding it made a
/// transient network error look like "this questionnaire has never been
/// verified", which is a different and more alarming claim than "the last
/// verification is out of date".
class Stage5PublicationSnapshot {
  const Stage5PublicationSnapshot({
    this.report,
    this.stale = false,
    this.code,
    this.message,
    this.status,
    this.block = PublicationBlock.unknown,
    this.checked = false,
  });

  final PublicationReport? report;

  /// A report is present but the latest read failed.
  final bool stale;

  /// The refusal code, when the last request was refused.
  final String? code;

  /// The server's sentence, verbatim.
  final String? message;

  /// The HTTP status behind [code].
  final int? status;

  final PublicationBlock block;

  /// True once a request has completed, successfully or not.
  final bool checked;

  bool get failed => code != null || message != null;

  /// True when a report has been read at least once, even if it is now stale.
  bool get hasReport => report != null;

  Stage5PublicationSnapshot copyWith({
    PublicationReport? report,
    bool? stale,
    String? code,
    String? message,
    int? status,
    PublicationBlock? block,
    bool? checked,
    bool clearFailure = false,
  }) => Stage5PublicationSnapshot(
    report: report ?? this.report,
    stale: stale ?? this.stale,
    code: clearFailure ? null : (code ?? this.code),
    message: clearFailure ? null : (message ?? this.message),
    status: clearFailure ? null : (status ?? this.status),
    block: block ?? this.block,
    checked: checked ?? this.checked,
  );
}

/// Owns the publication read: one request at a time, newest response wins, and
/// a failed refresh keeps the last verified result.
///
/// The three defects this replaces:
///
/// * **Duplicate requests.** "Refresh Status", the target save, the publish and
///   the page load all called the read directly, so two triggers in one turn
///   produced two requests whose responses could land out of order. A second
///   call while one is in flight now returns the same future.
/// * **Stale responses.** The ticket was per-call, so a slower earlier request
///   could overwrite a newer one. The ticket is monotonic here and a superseded
///   response is dropped.
/// * **Lost results.** A failure nulled the report. It is retained and marked
///   [Stage5PublicationSnapshot.stale] instead.
final class Stage5PublicationReader {
  Stage5PublicationReader(this._port);

  final Stage5PublicationPort _port;

  /// The transport this reader was built for. A component that substitutes a
  /// recorded port needs a reader bound to it, not one still holding the real
  /// client.
  Stage5PublicationPort get port => _port;

  Stage5PublicationSnapshot _snapshot = const Stage5PublicationSnapshot();
  Stage5PublicationSnapshot get snapshot => _snapshot;

  int _ticket = 0;
  Future<Stage5PublicationSnapshot>? _inFlight;
  String _inFlightKey = '';

  /// How many requests this reader has actually issued. Used by the harness to
  /// prove the dedupe, and never read by the UI.
  int requestsIssued = 0;

  /// Forgets everything, including any in-flight response. Called when the
  /// screen switches to another assessment, so the previous assessment's
  /// release id cannot be painted under the new heading.
  void reset() {
    _ticket++;
    _inFlight = null;
    _inFlightKey = '';
    _snapshot = const Stage5PublicationSnapshot();
  }

  /// Records a publish refusal without touching the read verdict.
  ///
  /// A refused write is not a failed read: the report on screen is still the
  /// server's answer to "what would publishing do", and it is what the refusal
  /// refers to. Only the refusal sentence is added.
  void recordRefusal(AssessmentFailure failure) {
    _snapshot = _snapshot.copyWith(
      code: failure.code,
      message: failure.message,
      status: failure.status,
      block: publicationBlockFor(
        status: failure.status,
        code: failure.code,
      ),
      checked: true,
    );
  }

  /// Adopts a report returned by a write, which is a full verification.
  void adopt(PublicationReport report) {
    _snapshot = Stage5PublicationSnapshot(report: report, checked: true);
  }

  /// Clears a refusal once a new attempt starts, keeping the report.
  void clearRefusal() {
    _snapshot = _snapshot.copyWith(
      clearFailure: true,
      block: PublicationBlock.unknown,
    );
  }

  /// Reads the verification, coalescing concurrent calls for the same
  /// assessment.
  Future<Stage5PublicationSnapshot> read(String assessmentId) {
    if (assessmentId.isEmpty) {
      return Future<Stage5PublicationSnapshot>.value(_snapshot);
    }
    final running = _inFlight;
    if (running != null && _inFlightKey == assessmentId) return running;
    final future = _run(assessmentId);
    _inFlight = future;
    _inFlightKey = assessmentId;
    future.whenComplete(() {
      if (identical(_inFlight, future)) {
        _inFlight = null;
        _inFlightKey = '';
      }
    });
    return future;
  }

  Future<Stage5PublicationSnapshot> _run(String assessmentId) async {
    final ticket = ++_ticket;
    requestsIssued++;
    try {
      final result = await _port.preview(assessmentId: assessmentId);
      // A superseded response must not overwrite the newer one, and must not
      // mark the newer request's state as stale.
      if (ticket != _ticket) return _snapshot;
      _snapshot = result.ok
          ? Stage5PublicationSnapshot(report: result.value, checked: true)
          : _failure(result.failure, previous: _snapshot);
      return _snapshot;
    } on Object catch (error) {
      if (ticket != _ticket) return _snapshot;
      _snapshot = _failure(
        AssessmentFailure(
          code: 'publication_read_failed',
          message: 'Publication status could not be checked: $error',
        ),
        previous: _snapshot,
      );
      return _snapshot;
    }
  }

  Stage5PublicationSnapshot _failure(
    AssessmentFailure? failure, {
    required Stage5PublicationSnapshot previous,
  }) {
    final retained = previous.report;
    return Stage5PublicationSnapshot(
      report: retained,
      // Marked outdated only when there is something to be outdated.
      stale: retained != null,
      code: failure?.code,
      message: failure?.message ?? 'Publication status could not be checked.',
      status: failure?.status,
      block: publicationBlockFor(
        status: failure?.status,
        code: failure?.code,
      ),
      checked: true,
    );
  }
}
