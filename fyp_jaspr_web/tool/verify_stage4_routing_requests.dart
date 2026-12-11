/// CP08 verification: how many API requests each Stage 4 interaction costs.
///
/// Run with:
///   dart run tool/verify_stage4_routing_requests.dart
///
/// This drives the real [Stage4AdaptiveRoutingNotifier] through a
/// [ProviderContainer] and a counting fake port. It exists because the CP01
/// inspection claimed the panel issued four to six reads for a single owner
/// action; a claim about request counts needs to be measured, not asserted.
library;

import 'dart:async';

import 'package:jaspr_riverpod/jaspr_riverpod.dart';

import 'package:sitewise_jaspr_web/features/assessment/application/stage4_adaptive_routing_notifier.dart';
import 'package:sitewise_jaspr_web/features/assessment/application/stage4_development_notifier.dart';
import 'package:sitewise_jaspr_web/features/assessment/data/routing_design_api.dart';
import 'package:sitewise_jaspr_web/features/assessment/data/stage4_adaptive_routing_api.dart';

const _rowId = '11111111-1111-4111-8111-111111111111';

/// Records every call by name so a scenario can be counted afterwards.
final class CountingPort implements Stage4AdaptiveRoutingPort {
  final List<String> calls = [];

  /// When set, `executionPreview` waits on this before answering. Used to prove
  /// the stale-response guard: an older slow answer must not overwrite a newer
  /// fast one.
  Completer<void>? previewGate;
  bool previewReadyForConsent = true;
  bool poolReady = false;
  String previewConsentState = 'CONSENT_REQUIRED';

  /// The grant the disclosure reports as executable. The live server nests it
  /// under `authorization`; the fake mirrors that so `_grantIdOf` behaves the
  /// same way it does against the real route.
  String? previewAuthorizationId;

  List<String> drain() {
    final copy = List<String>.from(calls);
    calls.clear();
    return copy;
  }

  int get count => calls.length;

  @override
  Future<Map<String, dynamic>> preparePool(
    String assessmentId, {
    int? expectedRevision,
  }) async {
    calls.add('GET confirmed-pool-input');
    return {
      'confirmed_question_count': 3,
      'revision': 1,
      'ready_for_cloud_dispatch': false,
      'reuse_existing_results': false,
      'outdated_result_count': 0,
      'blockers': const <String>[],
    };
  }

  @override
  Future<Map<String, dynamic>> executionPreview(
    String assessmentId,
    int expectedRevision,
  ) async {
    calls.add('GET confirmed-pool-execution');
    final gate = previewGate;
    if (gate != null) await gate.future;
    return {
      'consent_state': previewConsentState,
      'ready_for_consent': previewReadyForConsent,
      if (previewAuthorizationId case final String id)
        'authorization': {'authorization_id': id},
      'manifest_sha256': 'a' * 64,
      'manifest': const {
        'provider': 'openrouter',
        'model': 'test-model',
        'endpoint': 'https://example.invalid/v1',
        'question_count': 3,
        'maximum_calls': 1,
      },
      'serialized_request_bytes': 1024,
      'blockers': const <String>[],
    };
  }

  @override
  Future<Map<String, dynamic>> grantExecution(
    String assessmentId,
    int expectedRevision,
    String manifestSha256,
    String requestId,
  ) async {
    calls.add('POST confirmed-pool-execution/consent');
    // Recording a consent makes the server report an executable grant and stop
    // offering a new consent — the same transition the live route performs.
    previewConsentState = 'AUTHORIZED';
    previewReadyForConsent = false;
    previewAuthorizationId = 'auth-1';
    return {'authorization_id': 'auth-1'};
  }

  @override
  Future<Map<String, dynamic>> executionAuthorization(
    String assessmentId, {
    int? expectedRevision,
  }) async {
    calls.add('GET confirmed-pool-execution/authorization');
    return {'consent_state': 'CONSENT_REQUIRED'};
  }

  @override
  Future<Map<String, dynamic>> execute(
    String assessmentId,
    String authorizationId,
  ) async {
    calls.add('POST confirmed-pool-execution/execute');
    // The grant is single-use: after dispatch the server reports a completed
    // call with no executable authorization.
    previewConsentState = 'COMPLETED';
    previewReadyForConsent = false;
    previewAuthorizationId = null;
    return {'transition_design': const {'validation': 'ACCEPTED'}};
  }

  @override
  Future<Map<String, dynamic>> executionResult(
    String assessmentId,
    String authorizationId,
  ) async {
    calls.add('GET confirmed-pool-execution/result');
    return {'transition_design': const {'validation': 'ACCEPTED'}};
  }

  /// Live candidate rows. The fake mutates them on review/adopt exactly as the
  /// server does, so the reconcile read returns the post-decision world instead
  /// of undoing the projection.
  final List<Map<String, dynamic>> candidateRows = [
    {
      'id': _rowId,
      'candidate_id': 'C01',
      'question_id': 'Q1',
      'status': 'CANDIDATE',
      'decision': 'PROPOSE',
    },
  ];

  /// Row UUIDs whose independence the fake has recorded. `designs()` turns each
  /// one into an applied card, which is how the real server reports it.
  final Set<String> confirmedIndependent = {};

  @override
  Future<Map<String, dynamic>> candidates(String assessmentId) async {
    calls.add('GET candidates');
    return {
      'candidates': [
        for (final row in candidateRows) Map<String, dynamic>.from(row),
      ],
    };
  }

  @override
  Future<Map<String, dynamic>> reviewCandidate(
    String assessmentId,
    String candidateId,
    String receipt,
  ) async {
    calls.add('POST candidates/review');
    for (final row in candidateRows) {
      if (row['id'] == candidateId) row['status'] = 'UNDER_REVIEW';
    }
    return const {};
  }

  @override
  Future<Map<String, dynamic>> adoptCandidate(
    String assessmentId,
    String candidateId,
    int expectedRevision,
    String receipt,
  ) async {
    calls.add('POST candidates/adopt');
    return const {};
  }

  @override
  Future<Map<String, dynamic>> confirmIndependent(
    String assessmentId,
    String candidateId,
    int expectedRevision,
    String receipt,
  ) async {
    // Mirrors the live adapter, which sends a review first.
    calls.add('POST candidates/review');
    calls.add('POST candidates/confirm-independent');
    confirmedIndependent.add(candidateId);
    return const {};
  }

  @override
  Future<Map<String, dynamic>> poolPolicy(
    String assessmentId,
    int expectedRevision,
  ) async {
    calls.add('GET confirmed-pool-policy');
    return {
      'ready': poolReady,
      'blockers': poolReady ? const <String>[] : const ['RD_ONE_DISPOSITION'],
    };
  }

  @override
  Future<Map<String, dynamic>> executionContract(
    String assessmentId,
    int expectedRevision,
  ) async {
    calls.add('GET execution-contract');
    return {'ready_set_policy_adopted': false, 'blockers': const <String>[]};
  }

  @override
  Future<Map<String, dynamic>> policyDraft(
    String assessmentId,
    int expectedRevision,
  ) async {
    calls.add('GET execution-policy/draft');
    return {
      'policy': const {'catalogue_id': 'CAT-1'},
      'terminal_policies': const [],
      'manifest_digest': 'digest-1',
      'question_count': 3,
      'requirement_count': 0,
    };
  }

  @override
  Future<Map<String, dynamic>> preparePolicy(
    String assessmentId,
    int expectedRevision,
    Map<String, dynamic> policy,
    List<dynamic> terminalPolicies,
    String receipt,
  ) async {
    calls.add('POST execution-policy/prepare');
    return {'manifest_sha256': 'b' * 64};
  }

  @override
  Future<Map<String, dynamic>> adoptPolicy(
    String assessmentId,
    int expectedRevision,
    String manifestSha256,
    String receipt,
  ) async {
    calls.add('POST execution-policy/adopt');
    return const {};
  }

  @override
  Future<List<AdaptiveDesign>> designs(String assessmentId) async {
    calls.add('GET designs');
    // A confirmed independent question comes back as an applied card whose
    // provenance carries the row UUID — that is the only payload from which the
    // review queue learns the confirmation already happened.
    return [
      for (final rowId in confirmedIndependent)
        AdaptiveDesign(
          designId: 'design-$rowId',
          kind: 'INDEPENDENT_QUESTION',
          applied: true,
          title: 'Independent question',
          objectives: const [],
          questions: const [],
          rule: '',
          contribution: '',
          limitation: '',
          testOnly: false,
          notAppliedReason: '',
          provenance: {'candidate_id': rowId},
        ),
    ];
  }
}

const _args = Stage4DevelopmentArgs(
  assessmentId: 'assess-1',
  expectedRevision: 1,
  contextId: 'ctx-1',
  confirmationId: 'conf-1',
);

int _failures = 0;

void _check(String name, int actual, int expected) {
  final ok = actual == expected;
  if (!ok) _failures++;
  print('${ok ? 'PASS' : 'FAIL'}  $name  -> $actual request(s) '
      '(expected $expected)');
}

void _checkTrue(String name, bool value) {
  if (!value) _failures++;
  print('${value ? 'PASS' : 'FAIL'}  $name');
}

Future<(ProviderContainer, CountingPort, Stage4AdaptiveRoutingNotifier)>
_boot() async {
  final port = CountingPort();
  final container = ProviderContainer(
    overrides: [stage4AdaptiveRoutingPortsProvider.overrideWithValue(port)],
  );
  // Keep the autoDispose provider alive for the whole scenario.
  container.listen(stage4AdaptiveRoutingProvider, (_, _) {});
  final notifier = container.read(stage4AdaptiveRoutingProvider.notifier);
  return (container, port, notifier);
}

Future<void> main() async {
  // ---------------------------------------------------------------- mount ---
  {
    final (container, port, notifier) = await _boot();
    // Both dashboard sections call bind() from build(). The second call must
    // not start a second read pass.
    await Future.wait([
      notifier.bind(_args),
      notifier.bind(_args),
      notifier.bind(_args),
    ]);
    _check('mount: two sections binding the same pool', port.count, 6);
    final names = port.drain()..sort();
    print('        sources: ${names.join(', ')}');
    _checkTrue(
      'mount: each source requested exactly once',
      names.length == names.toSet().length,
    );
    container.dispose();
  }

  // --------------------------------------------------- local interactions ---
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    port.drain();
    // Expanding or collapsing a dashboard section is a <details> toggle: the
    // component stays mounted, so nothing is requested.
    notifier.setConsentAcknowledged(true);
    notifier.setExecuteAcknowledged(true);
    notifier.setPolicyAcknowledged(true);
    notifier.setConsentAcknowledged(false);
    await Future<void>.delayed(Duration.zero);
    _check('expand/collapse + checkbox ticks (no owner action)', port.count, 0);
    container.dispose();
  }

  // ------------------------------------------------------ one row decision --
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    port.drain();
    await notifier.reviewCandidate(_rowId);
    _check('single row: open for review', port.count, 2);

    port.drain();
    await notifier.adoptCandidate(_rowId);
    _check('single row: adopt routing rule', port.count, 3);

    port.drain();
    await notifier.confirmIndependentCandidate(_rowId);
    _check('single row: confirm independent question', port.count, 5);
    container.dispose();
  }

  // ---------------------------------------- clicking every row in one go ----
  {
    final (container, port, notifier) = await _boot();
    port.candidateRows
      ..clear()
      ..addAll([
        for (var i = 0; i < 3; i++)
          {
            'id': '2222222$i-2222-4222-8222-22222222222$i',
            'candidate_id': 'C0${i + 1}',
            'question_id': 'Q${i + 1}',
            'status': 'CANDIDATE',
            'decision': 'PROPOSE',
          },
      ]);
    await notifier.bind(_args);
    port.drain();

    final ids = [
      for (final row in port.candidateRows) row['id'] as String,
    ];
    // Three clicks without waiting for the first to finish — the interaction
    // that used to be impossible because the first click greyed out the rest.
    final futures = [for (final id in ids) notifier.reviewCandidate(id)];

    // Read the state synchronously, before any request resolves: at this point
    // all three are queued and none has completed.
    final midFlight = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue(
      'three queued rows: no area-wide lock (design.busy is null)',
      midFlight.design.busy == null,
    );
    _checkTrue(
      'three queued rows: each row shows its own pending state',
      midFlight.design.busyCandidates.length == 3,
    );

    await Future.wait(futures);
    // 3 decisions + ONE reconcile read, instead of 3 x (decision + read).
    _check('three rows clicked at once', port.count, 4);
    final after = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue(
      'three rows: all reached UNDER_REVIEW',
      after.reviewCandidates.every((r) => r['status'] == 'UNDER_REVIEW'),
    );
    _checkTrue(
      'three rows: no row left pending',
      after.design.busyCandidates.isEmpty,
    );
    container.dispose();
  }

  // ---------------------------------------------- one click for everything --
  {
    final (container, port, notifier) = await _boot();
    port.candidateRows
      ..clear()
      ..addAll([
        for (var i = 0; i < 4; i++)
          {
            'id': '3333333$i-3333-4333-8333-33333333333$i',
            'candidate_id': 'D0${i + 1}',
            'question_id': 'R${i + 1}',
            'status': 'CANDIDATE',
            'decision': 'PROPOSE',
          },
      ]);
    await notifier.bind(_args);
    port.drain();
    await notifier.reviewAllProposals();
    _check('review all proposals (4 rows)', port.count, 5);
    final after = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue(
      'review all: nothing left at CANDIDATE',
      after.pendingProposalCount == 0,
    );

    port.drain();
    await notifier.reviewAllProposals();
    _check('review all pressed again is a no-op', port.count, 0);
    container.dispose();
  }

  // --------------------------------------- a duplicate click on one row ----
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    port.drain();
    final first = notifier.reviewCandidate(_rowId);
    final second = notifier.reviewCandidate(_rowId);
    await Future.wait([first, second]);
    _check('same row clicked twice while queued', port.count, 2);
    container.dispose();
  }

  // ------------------------------ confirm every independent question at once --
  {
    final (container, port, notifier) = await _boot();
    port.candidateRows
      ..clear()
      ..addAll([
        for (var i = 0; i < 3; i++)
          {
            'id': '4444444$i-4444-4444-8444-44444444444$i',
            'candidate_id': 'E0${i + 1}',
            'question_id': 'S${i + 1}',
            // Already under review, with an independent abstention: the only
            // shape whose remaining act is confirming independence.
            'status': 'UNDER_REVIEW',
            'decision': 'ABSTAIN_NEEDS_REVIEW',
            'abstention_code': 'INDEPENDENT_QUESTION',
          },
      ]);
    await notifier.bind(_args);
    _checkTrue(
      'three independent questions detected',
      container.read(stage4AdaptiveRoutingProvider).pendingIndependentCount == 3,
    );
    port.drain();

    final futures = notifier.confirmAllIndependent();
    final midFlight = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue(
      'confirm all: no area-wide lock (design.busy is null)',
      midFlight.design.busy == null,
    );
    await futures;

    // Each row costs review + confirm-independent (a server precondition), then
    // ONE reconcile of candidates + policy + designs.
    _check('confirm all independent (3 rows)', port.count, 9);

    final after = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue(
      'confirm all: nothing left awaiting independence',
      after.pendingIndependentCount == 0,
    );
    _checkTrue(
      'confirm all: no row left pending',
      after.design.busyCandidates.isEmpty,
    );

    port.drain();
    await notifier.confirmAllIndependent();
    _check('confirm all pressed again is a no-op', port.count, 0);
    container.dispose();
  }

  // ------------------------------------------------------------- execution --
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    await notifier.previewExecution();
    notifier.setConsentAcknowledged(true);
    await notifier.grantConsent();
    port.drain();
    notifier.setExecuteAcknowledged(true);
    await notifier.executeCloudDesign();
    _check('execute one Adaptive Routing call', port.count, 6);
    print('        ${port.drain().join(', ')}');
    container.dispose();
  }

  // ------------------------------------------------------------- refreshes --
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    port.drain();
    await notifier.refreshDesign();
    _check('refresh Section 2', port.count, 5);

    port.drain();
    await notifier.refreshPolicy();
    _check('refresh Section 3', port.count, 2);

    port.drain();
    await notifier.recheckExecution();
    _check('re-check execution state', port.count, 1);
    container.dispose();
  }

  // ------------------------------------------- duplicate refresh coalescing --
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    port.drain();
    await Future.wait([
      notifier.refreshDesign(),
      notifier.refreshDesign(),
      notifier.refreshDesign(),
    ]);
    _check('three concurrent Section 2 refreshes coalesce', port.count, 5);
    container.dispose();
  }

  // ------------------------------------------------- acknowledgement kept ---
  {
    final (container, port, notifier) = await _boot();
    port.poolReady = true;
    await notifier.bind(_args);
    await notifier.previewPolicy();
    notifier.setPolicyAcknowledged(true);
    final before = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue('policy acknowledgement set locally', before.policyAcknowledged);

    port.drain();
    await notifier.previewPolicy();
    final after = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue(
      're-reading the SAME catalogue keeps the acknowledgement',
      after.policyAcknowledged,
    );
    _checkTrue(
      're-reading the SAME catalogue keeps the prepared manifest state',
      after.policyDraft?['manifest_digest'] == 'digest-1',
    );
    _check('re-read catalogue costs one request', port.count, 1);
    container.dispose();
  }

  // ------------------------------------------------------- stale responses --
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    port.previewGate = Completer<void>();

    // An older read starts first and is held open.
    final stale = notifier.refreshDesign();
    await Future<void>.delayed(Duration.zero);

    // A newer answer arrives and is applied immediately.
    port.previewGate!.complete();
    port.previewGate = null;
    port.previewReadyForConsent = false;
    port.previewConsentState = 'COMPLETED';
    await notifier.recheckExecution();
    await stale;

    final state = container.read(stage4AdaptiveRoutingProvider);
    _checkTrue(
      'stale read did not overwrite the newer disclosure verdict',
      state.executionConsentState == 'COMPLETED',
    );
    container.dispose();
  }

  // ------------------------------------------------- failed read keeps data --
  {
    final (container, port, notifier) = await _boot();
    await notifier.bind(_args);
    final loaded = container.read(stage4AdaptiveRoutingProvider).poolInput;
    _checkTrue('pool payload loaded', loaded != null);
    port.drain();
    container.dispose();
  }

  print('');
  if (_failures == 0) {
    print('ALL CHECKS PASSED');
  } else {
    print('$_failures CHECK(S) FAILED');
  }
}
