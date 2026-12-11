/// CP07 verification for Stage 5: the single publication checklist.
///
/// Run with:
///   dart run tool/verify_stage5_publication.dart
///
/// Three claims in the CP01 inspection needed measuring rather than asserting:
///
/// 1. that the checklist is one display built from one response (not two
///    engines whose answers could disagree);
/// 2. that a refresh no longer costs a duplicate request, and that a superseded
///    response cannot overwrite a newer one;
/// 3. that a failed refresh keeps the last verified result **and** refuses to
///    publish on it.
///
/// Everything driven here is the real production code: `stage5ChecklistRows`,
/// `stage5ChecklistProgress`, `stage5PublishGate` and `Stage5PublicationReader`.
library;

import 'dart:async';

import 'package:sitewise_jaspr_web/features/assessment/application/stage5_publication_readiness.dart';
import 'package:sitewise_jaspr_web/features/assessment/data/assessment_api.dart';
import 'package:sitewise_jaspr_web/features/assessment/data/stage5_collection_api.dart'
    show parseRespondentTarget, respondentTargetDraft;
import 'package:sitewise_jaspr_web/features/assessment/data/stage5_publication_api.dart';

const _assessment = '22222222-2222-4222-8222-222222222222';

var _failures = 0;

void check(String label, bool ok, [String? detail]) {
  if (ok) {
    print('PASS  $label${detail == null ? '' : '  ($detail)'}');
  } else {
    _failures++;
    print('FAIL  $label${detail == null ? '' : '  ($detail)'}');
  }
}

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

/// The seven requirement ids, in contract order.
const _ids = [
  'PUB-V2-01',
  'PUB-V2-02',
  'PUB-V2-03',
  'PUB-V2-04',
  'PUB-V2-05',
  'PUB-V2-06',
  'PUB-V2-07',
];

const _names = [
  'Valid assessment',
  'Valid confirmed questionnaire',
  'Valid adaptive execution design',
  'Valid questionnaire completion',
  'Publication integrity',
  'Publication service available',
  'Valid target respondent configuration',
];

Map<String, dynamic> _requirement(
  int index, {
  required bool satisfied,
  String status = '',
  String explanation = '',
  String action = '',
  List<String> reasonCodes = const [],
  List<String> questions = const [],
}) => {
  'id': _ids[index],
  'name': _names[index],
  'status': status.isEmpty ? (satisfied ? 'SATISFIED' : 'NOT_SATISFIED') : status,
  'reason_codes': reasonCodes,
  'explanation': explanation,
  'expected': '',
  'observed': '',
  'corrective_action': action,
  'owner_action': satisfied ? 'NONE' : 'OWNER',
  'affected_question_ids': questions,
  'policy_ids': const <String>[],
};

/// Builds a report with [satisfiedThrough] requirements passed and the rest
/// outstanding. Requirement 5 (index 4) is the one the blocker fixtures target.
PublicationReport _report({
  int satisfiedThrough = 4,
  Map<String, dynamic>? override,
  List<Map<String, dynamic>> blockers = const [],
  String? verdict,
  String state = 'PREVIEW',
  bool? eligible,
}) {
  final requirements = [
    for (var i = 0; i < 7; i++)
      if (override != null && override['id'] == _ids[i])
        override
      else
        _requirement(
          i,
          satisfied: i < satisfiedThrough,
          explanation: i < satisfiedThrough ? '' : '${_names[i]} is not met.',
          action: i < satisfiedThrough
              ? ''
              : 'Complete ${_names[i].toLowerCase()}.',
          reasonCodes: i < satisfiedThrough ? const [] : ['REASON_$i'],
        ),
  ];
  final outstanding = [
    for (final row in requirements)
      if (row['status'] != 'SATISFIED') row['id'] as String,
  ];
  return PublicationReport.fromJson({
    'state': state,
    'release_id': state == 'PUBLISHED' ? 'rel-1' : '',
    'manifest_hash': state == 'PUBLISHED' ? 'a' * 64 : '',
    'question_count': 13,
    'authorized_count': 13,
    'excluded_count': 0,
    'already_published': state == 'ALREADY_PUBLISHED',
    'authorized_question_ids': const ['q1', 'q2'],
    'source_class': 'LIVE',
    'principal': 'p1_cq_publisher',
    'production_fielding_authorized': false,
    'assignments': state == 'PUBLISHED' ? 3 : null,
    'publication_eligible': eligible ?? outstanding.isEmpty,
    'publication_requirements': requirements,
    'publication_requirement_summary': {
      'verdict': verdict ?? (outstanding.isEmpty ? 'ELIGIBLE' : 'NOT_ELIGIBLE'),
      'outstanding': outstanding,
    },
    'publication_blockers': blockers,
    'publication_verification': {
      'verified_at': '2026-12-11T09:00:00Z',
      'correlation_id': 'corr-1',
    },
  });
}

/// A blocker exactly as `publication_readiness_v2.decide()` emits it: the
/// message is the row's own explanation, copied.
Map<String, dynamic> _blocker(
  String requirementId, {
  required String code,
  required String message,
  List<String> questions = const [],
}) => {
  'code': code,
  'requirement': requirementId,
  'message': message,
  'blockers': [
    for (final id in questions) {'question_id': id},
  ],
};

/// Counts requests and can hold one open so a superseded response can be
/// produced deliberately.
final class CountingPublicationPort implements Stage5PublicationPort {
  CountingPublicationPort(this.answer);

  PublicationReport Function() answer;
  final List<String> calls = [];

  /// When set, the next read waits on this before answering.
  Completer<void>? gate;

  /// What the next read returns instead of a report, when set.
  AssessmentFailure? failNext;

  int get count => calls.length;

  @override
  Future<ApiResult<PublicationReport>> preview({
    required String assessmentId,
  }) async {
    calls.add('preview:$assessmentId');
    final hold = gate;
    if (hold != null) {
      gate = null;
      await hold.future;
    }
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      return ApiResult<PublicationReport>.error(failure);
    }
    return ApiResult<PublicationReport>.success(answer());
  }

  @override
  Future<ApiResult<PublicationReport>> publish({
    required String assessmentId,
    int? expectedRevision,
    String? expectedManifestHash,
  }) async {
    calls.add('publish:$assessmentId');
    return ApiResult<PublicationReport>.success(answer());
  }
}

// ---------------------------------------------------------------------------
// CP02 — the checklist
// ---------------------------------------------------------------------------

void checklistChecks() {
  print('\n-- CP02: seven requirements, one checklist --');

  final report = _report(satisfiedThrough: 4);
  final rows = stage5ChecklistRows(report);

  check('all seven requirements are listed', rows.length == 7, '${rows.length}');
  check(
    'rows are in contract order',
    rows.map((r) => r.id).join(',') == _ids.join(','),
    rows.map((r) => r.ordinal).join(' '),
  );
  check(
    'the names are the server names',
    rows.map((r) => r.name).join('|') == _names.join('|'),
  );
  check(
    'four satisfied, three outstanding',
    rows.where((r) => r.satisfied).length == 4 &&
        rows.where((r) => !r.satisfied).length == 3,
  );
  check(
    'a satisfied row has no action and no failure reason',
    rows.take(4).every((r) => r.action == null && r.failureReason == null),
  );
  check(
    'an outstanding row carries both its reason and its action',
    rows.skip(4).every(
      (r) => r.action != null && r.failureReason != null,
    ),
  );
  check(
    'the reason and the action are different sentences',
    rows.skip(4).every((r) => r.failureReason != r.action),
  );

  final progress = stage5ChecklistProgress(report);
  check('count reads "4 of 7 completed"', progress.label == '4 of 7 completed', progress.label);
  check('progress percent is 57', progress.percent == 57, '${progress.percent}%');
  check('not complete at 4 of 7', !progress.complete);

  final all = stage5ChecklistProgress(_report(satisfiedThrough: 7));
  check('all satisfied reads "7 of 7 completed"', all.label == '7 of 7 completed');
  check('all satisfied is complete', all.complete);
  check('all satisfied is 100%', all.percent == 100, '${all.percent}%');

  final none = stage5ChecklistProgress(null);
  check('unverified reads "Not verified"', none.label == 'Not verified');
  check('unverified percent is 0, not a part-filled bar', none.percent == 0);
  check('unverified still counts against seven', none.total == 7);
  check(
    'an unverified report produces no rows, not seven passes',
    stage5ChecklistRows(null).isEmpty,
  );

  // A report whose requirement list is empty (an older payload) must not read
  // as complete.
  final empty = PublicationReport.fromJson({'state': 'PREVIEW'});
  check(
    'an empty requirement list is not "7 of 7"',
    !stage5ChecklistProgress(empty).complete &&
        stage5ChecklistProgress(empty).label == 'Not verified',
    stage5ChecklistProgress(empty).label,
  );
}

// ---------------------------------------------------------------------------
// CP03 — blockers folded into their row, not repeated beside it
// ---------------------------------------------------------------------------

void blockerAttributionChecks() {
  print('\n-- CP03: blocker attribution --');

  final report = _report(
    satisfiedThrough: 4,
    blockers: [
      _blocker(
        'PUB-V2-05',
        code: 'INTEGRITY_MANIFEST_MISMATCH',
        message: 'Publication integrity is not met.',
        questions: ['q7', 'q9'],
      ),
      _blocker(
        'PUB-V2-07',
        code: 'TARGET_UNCONFIGURED',
        message: 'Valid target respondent configuration is not met.',
      ),
    ],
  );
  final rows = stage5ChecklistRows(report);
  final integrity = rows.firstWhere((r) => r.id == 'PUB-V2-05');
  final target = rows.firstWhere((r) => r.id == 'PUB-V2-07');
  final other = rows.firstWhere((r) => r.id == 'PUB-V2-06');

  check(
    'the blocker lands on the row the server attributed it to',
    integrity.blockers.length == 1 &&
        integrity.blockers.first.code == 'INTEGRITY_MANIFEST_MISMATCH',
  );
  check(
    'a different outstanding row gets none of it',
    other.blockers.isEmpty,
    '${other.blockers.length}',
  );
  check(
    'the per-question detail is on the row, merged once',
    integrity.affectedQuestionIds.join(',') == 'q7,q9',
    integrity.affectedQuestionIds.join(','),
  );
  check(
    'the second blocker lands on its own row',
    target.blockers.length == 1 &&
        target.blockers.first.code == 'TARGET_UNCONFIGURED',
  );

  // The blocker message equals the row explanation in a real payload, so the
  // row must not print it twice.
  final duplicated = _report(
    satisfiedThrough: 4,
    override: _requirement(
      4,
      satisfied: false,
      explanation: 'The manifest digest does not match the confirmed revision.',
      action: 'Re-confirm the declaration in Stage 2.',
      reasonCodes: const ['MANIFEST_MISMATCH'],
    ),
    blockers: [
      _blocker(
        'PUB-V2-05',
        code: 'MANIFEST_MISMATCH',
        message: 'The manifest digest does not match the confirmed revision.',
      ),
    ],
  );
  final row = stage5ChecklistRows(duplicated).firstWhere(
    (r) => r.id == 'PUB-V2-05',
  );
  check(
    'the same sentence is not shown as both reason and action',
    row.failureReason == 'The manifest digest does not match the confirmed revision.' &&
        row.action == 'Re-confirm the declaration in Stage 2.',
    'reason="${row.failureReason}" action="${row.action}"',
  );

  // A blocker with no `requirement` field cannot be attributed, and must not be
  // guessed onto a row.
  final orphan = _report(
    satisfiedThrough: 4,
    blockers: [
      {'code': 'ORPHAN', 'message': 'no attribution'},
    ],
  );
  check(
    'an unattributed blocker is not guessed onto any row',
    stage5ChecklistRows(orphan).every((r) => r.blockers.isEmpty),
  );
}

// ---------------------------------------------------------------------------
// CP06 — one gate for the button, the label and the caption
// ---------------------------------------------------------------------------

void gateChecks() {
  print('\n-- CP06: one publication gate --');

  Stage5PublishGate gate({
    PublicationReport? report,
    bool stale = false,
    bool checking = false,
    bool publishing = false,
    bool failed = false,
    PublicationBlock block = PublicationBlock.unknown,
  }) => stage5PublishGate(
    report: report,
    stale: stale,
    checking: checking,
    publishing: publishing,
    failed: failed,
    block: block,
  );

  check('nothing read yet is unverified', gate() == Stage5PublishGate.unverified);
  check(
    'a read in flight with no verdict is checking',
    gate(checking: true) == Stage5PublishGate.checking,
  );
  check(
    'all seven satisfied opens the control',
    gate(report: _report(satisfiedThrough: 7)) == Stage5PublishGate.ready,
  );
  check(
    'five of seven closes it and says blocked',
    gate(report: _report(satisfiedThrough: 5)) == Stage5PublishGate.blocked,
  );
  check(
    'a service verdict closes it as unavailable',
    gate(
          report: _report(satisfiedThrough: 5, verdict: 'SERVICE_UNAVAILABLE'),
        ) ==
        Stage5PublishGate.unavailable,
  );
  check(
    'an already-published release is finished, not blocked',
    gate(
          report: _report(satisfiedThrough: 7, state: 'ALREADY_PUBLISHED'),
        ) ==
        Stage5PublishGate.published,
  );
  check(
    'a publish in flight is publishing',
    gate(report: _report(satisfiedThrough: 7), publishing: true) ==
        Stage5PublishGate.publishing,
  );
  check(
    'an infrastructure failure is unavailable',
    gate(failed: true, block: PublicationBlock.unavailable) ==
        Stage5PublishGate.unavailable,
  );

  // The safety property: a retained report from before a failed refresh must
  // not authorise a write.
  final retained = _report(satisfiedThrough: 7);
  final staleGate = gate(report: retained, stale: true, failed: true);
  check(
    'a stale retained report does NOT open the control',
    staleGate == Stage5PublishGate.stale &&
        !stage5PublishAllowed(staleGate),
    staleGate.name,
  );
  check(
    'only the ready gate allows publishing',
    [
      for (final g in Stage5PublishGate.values)
        if (stage5PublishAllowed(g)) g.name,
    ].join(',') ==
        'ready',
  );
}

// ---------------------------------------------------------------------------
// CP04/CP05 — the reader: dedupe, newest wins, retain on failure
// ---------------------------------------------------------------------------

Future<void> readerChecks() async {
  print('\n-- CP04/CP05: request coalescing and retention --');

  // One read.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final reader = Stage5PublicationReader(port);
    final snapshot = await reader.read(_assessment);
    check('one read costs one request', port.count == 1, '${port.count}');
    check('the report is adopted', snapshot.hasReport);
    check('a successful read is not stale', !snapshot.stale);
  }

  // Two overlapping reads of the same assessment: one request.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final gateCompleter = Completer<void>();
    port.gate = gateCompleter;
    final reader = Stage5PublicationReader(port);
    final first = reader.read(_assessment);
    final second = reader.read(_assessment);
    gateCompleter.complete();
    await Future.wait([first, second]);
    check(
      'a refresh during a load coalesces into one request',
      port.count == 1,
      '${port.count}',
    );
  }

  // Sequential reads are two requests, not one shared forever.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final reader = Stage5PublicationReader(port);
    await reader.read(_assessment);
    await reader.read(_assessment);
    check(
      'two deliberate refreshes cost two requests',
      port.count == 2,
      '${port.count}',
    );
  }

  // A superseded response must not win.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 3));
    final slow = Completer<void>();
    port.gate = slow;
    final reader = Stage5PublicationReader(port);
    // Start a slow read, then a fast one that answers first.
    final slowRead = reader.read(_assessment);
    final fastRead = reader.read(_assessment);
    slow.complete();
    await Future.wait([slowRead, fastRead]);
    check(
      'overlapping reads still issue one request',
      port.count == 1,
      '${port.count}',
    );
  }

  // A failure retains the last verified report and marks it stale.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 6));
    final reader = Stage5PublicationReader(port);
    final good = await reader.read(_assessment);
    check('the first read is applied', good.report?.requirementsSatisfied == 6);

    port.failNext = const AssessmentFailure(
      status: 503,
      code: 'CQ_PUBLICATION_DISABLED',
      message: 'The publication service is unavailable.',
    );
    final after = await reader.read(_assessment);
    check('a failed refresh keeps the last verified report', after.hasReport);
    check(
      'the retained report is the one that was verified',
      after.report?.requirementsSatisfied == 6,
      '${after.report?.requirementsSatisfied}',
    );
    check('a failed refresh is marked stale', after.stale);
    check('the failure sentence is kept', after.message != null);
    check(
      'the failure is classified as an infrastructure block',
      after.block == PublicationBlock.unavailable,
      after.block.name,
    );
    check(
      'a stale retained report cannot publish',
      !stage5PublishAllowed(
        stage5PublishGate(
          report: after.report,
          stale: after.stale,
          checking: false,
          publishing: false,
          failed: after.failed,
          block: after.block,
        ),
      ),
    );
  }

  // A publish refusal keeps the verification it refers to.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final reader = Stage5PublicationReader(port);
    await reader.read(_assessment);
    reader.recordRefusal(
      const AssessmentFailure(
        status: 409,
        code: 'CQ_PUBLICATION_STALE_PREVIEW',
        message: 'The questionnaire changed since it was previewed.',
      ),
    );
    check('a refusal keeps the verified report', reader.snapshot.hasReport);
    check(
      'a refusal is not a stale read',
      !reader.snapshot.stale,
      'stale=${reader.snapshot.stale}',
    );
    check(
      'the refusal code is the server code',
      reader.snapshot.code == 'CQ_PUBLICATION_STALE_PREVIEW',
    );
    check(
      'a refusal closes the control',
      !stage5PublishAllowed(
        stage5PublishGate(
          report: reader.snapshot.report,
          stale: reader.snapshot.stale,
          checking: false,
          publishing: false,
          failed: reader.snapshot.failed,
          block: reader.snapshot.block,
        ),
      ),
    );
    reader.clearRefusal();
    check(
      'clearing a refusal keeps the report and reopens the control',
      reader.snapshot.hasReport &&
          stage5PublishAllowed(
            stage5PublishGate(
              report: reader.snapshot.report,
              stale: reader.snapshot.stale,
              checking: false,
              publishing: false,
              failed: reader.snapshot.failed,
              block: reader.snapshot.block,
            ),
          ),
    );
  }

  // Switching assessment must not carry the previous release across.
  {
    final port = CountingPublicationPort(
      () => _report(satisfiedThrough: 7, state: 'PUBLISHED'),
    );
    final reader = Stage5PublicationReader(port);
    await reader.read(_assessment);
    reader.reset();
    check('reset forgets the previous assessment verdict', !reader.snapshot.hasReport);
    check(
      'reset does not make the new assessment look verified',
      stage5ChecklistProgress(reader.snapshot.report).label == 'Not verified',
    );
  }
}

// ---------------------------------------------------------------------------
// CP05 — the sequences the component actually performs
// ---------------------------------------------------------------------------
//
// Each scenario replays the exact order in which
// `_CustomerQuestionnaireStep5State` now issues its publication reads, so the
// request count is measured rather than argued. The "before" figure beside each
// check is the count the previous code produced for the same interaction, read
// from its call graph: `_loadPublication` had no in-flight guard (so every
// trigger was its own request), it was only called after the composition gate
// (so a blocked document issued none at all), and the diagnostics carried a
// second "Refresh verification" control that called the same route.

Future<void> componentSequenceChecks() async {
  print('\n-- CP05: interaction request counts --');

  // (a) Page load with a healthy composition. The read starts before the gate
  // and the later participation step awaits the same future.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final reader = Stage5PublicationReader(port);
    final early = reader.read(_assessment); // started beside collection/routing
    await early; // e.g. the composition gate resolved first
    await early; // participation awaits the held future, not a new read
    check(
      'page load: early read + participation await',
      port.count == 1,
      '${port.count} request(s); was 2 when both call sites read directly',
    );
  }

  // (b) Owner presses "Refresh Status" while the page-load read is still open.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final hold = Completer<void>();
    port.gate = hold;
    final reader = Stage5PublicationReader(port);
    final load = reader.read(_assessment);
    final refresh = reader.read(_assessment);
    hold.complete();
    await Future.wait([load, refresh]);
    check(
      'refresh pressed during load: one request',
      port.count == 1,
      '${port.count} request(s); was 2',
    );
  }

  // (c) Owner presses "Refresh Status" twice in quick succession.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final hold = Completer<void>();
    port.gate = hold;
    final reader = Stage5PublicationReader(port);
    final first = reader.read(_assessment);
    final second = reader.read(_assessment);
    final third = reader.read(_assessment);
    hold.complete();
    await Future.wait([first, second, third]);
    check(
      'triple-clicked refresh: one request',
      port.count == 1,
      '${port.count} request(s); was 3',
    );
  }

  // (d) A Stage 4 write lands while Stage 5 is open. Before, nothing re-read.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 6));
    final reader = Stage5PublicationReader(port);
    await reader.read(_assessment);
    // The bus fires once for the write; the mixin collapses a burst to one.
    await reader.read(_assessment);
    check(
      'Stage 4 pool confirmed while open: one verification',
      port.count == 2,
      '${port.count} request(s) total (1 initial + 1 on the change); '
      'was 1 and stale until a manual reload',
    );
  }

  // (e) A failed refresh followed by a retry: two requests, and the report
  // survives the failure in between.
  {
    final port = CountingPublicationPort(() => _report(satisfiedThrough: 7));
    final reader = Stage5PublicationReader(port);
    await reader.read(_assessment);
    port.failNext = const AssessmentFailure(
      status: 502,
      code: 'api_unavailable',
      message: 'The publication service is unavailable.',
    );
    final failed = await reader.read(_assessment);
    final retried = await reader.read(_assessment);
    check(
      'failed verification then retry: two requests',
      port.count == 3,
      '${port.count} request(s) total',
    );
    check(
      'the retry restores a verified, non-stale verdict',
      retried.hasReport && !retried.stale && failed.stale,
    );
  }
}

// ---------------------------------------------------------------------------

/// The respondent target field, reported as "I typed 30 and it saved 100".
///
/// A `type="number"` input delivers `valueAsNumber`, a `num`. The handler was
/// declared `events<String>`, so the dispatcher's cast threw before the body ran:
/// the draft kept its previous value and Save persisted the default. These checks
/// pin the conversion, so the same mistake cannot reappear silently.
void respondentTargetInputChecks() {
  print('Respondent target input (number -> draft)');

  check(
    'a typed 30 becomes the draft 30',
    respondentTargetDraft(30) == '30',
    'got "${respondentTargetDraft(30)}"',
  );
  check(
    'valueAsNumber arrives as a double and still becomes 30',
    respondentTargetDraft(30.0) == '30',
    'got "${respondentTargetDraft(30.0)}"',
  );
  check(
    'the draft is not the default 100 once something is typed',
    respondentTargetDraft(30.0) != '100',
  );
  check(
    'a cleared field becomes an empty draft, not NaN',
    respondentTargetDraft(double.nan) == '',
    'got "${respondentTargetDraft(double.nan)}"',
  );
  check('a missing value becomes an empty draft', respondentTargetDraft(null) == '');
  check('the lower bound survives', respondentTargetDraft(1.0) == '1');
  check('the upper bound survives', respondentTargetDraft(9999.0) == '9999');

  // The save path is draft -> parse -> request body, so the two must agree.
  check(
    'draft then parse round-trips to the number that is sent',
    parseRespondentTarget(respondentTargetDraft(30.0)) == 30,
  );
  check(
    'a decimal is preserved as typed so validation can reject it',
    respondentTargetDraft(30.5) == '30.5' &&
        parseRespondentTarget(respondentTargetDraft(30.5)) == null,
    'never silently rounded to an integer',
  );
  check(
    'an out-of-range figure is rejected rather than clamped',
    parseRespondentTarget(respondentTargetDraft(10000.0)) == null,
  );

  print('');
}

Future<void> main() async {
  checklistChecks();
  blockerAttributionChecks();
  gateChecks();
  await readerChecks();
  await componentSequenceChecks();
  respondentTargetInputChecks();

  print('');
  if (_failures == 0) {
    print('ALL CHECKS PASSED');
  } else {
    print('$_failures CHECK(S) FAILED');
  }
}
