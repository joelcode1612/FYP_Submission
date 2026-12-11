/// Stage 4 state for the Adaptive Routing preparation workflow.
///
/// The generation notifier owns questions. This notifier owns the separate,
/// owner-authorized chain that starts from the confirmed question pool:
/// prepare → disclose → consent → execute → review → adopt → EGD-CS policy.
/// Nothing here adopts a design silently, calls a cloud model before an explicit
/// grant, or treats a failed read as an empty result.
///
/// ## Two workflows, two state objects
///
/// Section 2 (Adaptive Design) and Section 3 (EGD-CS execution policy) are
/// separate governed workflows that share one panel. They read different
/// endpoints, record different decisions and fail for different reasons, so
/// their state is kept apart in [Stage4AdaptiveDesignState] and
/// [Stage4ExecutionPolicyState]. A refresh of one cannot blank, block or
/// overwrite the other.
///
/// ## Reads are targeted, deduplicated and stale-guarded
///
/// Three rules govern every network read here:
///
/// 1. **Targeted.** An action re-reads only the sources that action can change.
///    A single review decision is one read, not four.
/// 2. **Deduplicated.** Concurrent requests for the same source share one
///    in-flight future, so two mounts of the panel cannot each start a load.
/// 3. **Stale-guarded.** Each source carries a monotonic token captured before
///    the request; an answer is applied only while its token is still the
///    newest, so a slow response cannot overwrite a newer one.
///
/// ## Row decisions are queued, not locked
///
/// Opening one proposal for review used to take an area-wide lock: every other
/// row's control greyed out until that one request *and* its follow-up read had
/// finished, and a click made during that window was dropped. A row decision is
/// independent of every other row decision, so the lock was a UI limitation
/// rather than a server one. Rows are now queued, dispatched one at a time, and
/// each shows its own spinner; the affected sources are re-read **once** when
/// the queue drains instead of once per row.
library;

import 'dart:async';

import 'package:jaspr_riverpod/jaspr_riverpod.dart';

import 'package:sitewise_jaspr_web/core/utils/web_api_client.dart';
import 'package:sitewise_jaspr_web/features/assessment/application/stage4_development_notifier.dart';
import 'package:sitewise_jaspr_web/features/assessment/data/routing_design_api.dart';
import 'package:sitewise_jaspr_web/features/assessment/data/stage4_adaptive_routing_api.dart';

final stage4AdaptiveRoutingPortsProvider =
    Provider<Stage4AdaptiveRoutingPort>(
  (ref) => const ApiStage4AdaptiveRoutingRepository(WebApiClient()),
);

/// What the owner can do about the Adaptive Routing dispatch right now.
///
/// These are the backend's own authorization states, named once for the
/// interface. They are deliberately not collapsed: "a consent was recorded" and
/// "a call is running" were the same value before, which is why recording a
/// consent made the panel report an execution already in progress.
enum Stage4ExecutionStatus {
  /// Nothing has been granted for this pool.
  consentRequired('Consent required'),

  /// A grant exists, describes this exact pool, and has not been spent.
  consentRecorded('Consent recorded — ready to execute'),

  /// An attempt was spent and has not been accounted for, inside its timeout.
  processing('Processing'),

  /// A usable design was recorded for this pool.
  completed('Completed'),

  /// A call completed and produced nothing usable. The grant is spent.
  failed('Failed — no usable design'),

  /// An attempt was spent and no answer was recorded. Never re-dispatch blind.
  reconciliationRequired('Reconciliation required'),

  /// The grant was not spent and its window has closed. Nothing was sent.
  expired('Consent expired'),

  /// The grant no longer describes this pool, prompt or context.
  outdated('Consent outdated');

  const Stage4ExecutionStatus(this.label);

  final String label;

  /// True when a new dispatch must not start in this state.
  bool get blocksDispatch =>
      this == processing ||
      this == completed ||
      this == reconciliationRequired ||
      this == consentRecorded;

  /// True when a fresh consent is the correct next action.
  bool get acceptsNewConsent =>
      this == consentRequired || this == expired || this == outdated ||
      this == failed;
}

/// Maps the backend's `consent_state` onto the interface's vocabulary.
///
/// An unrecognised state is reported as [Stage4ExecutionStatus.consentRequired]
/// only when the backend also says a consent may be recorded. Anything else is
/// reported as reconciliation, because offering a consent the server would
/// refuse is worse than asking the owner to wait.
Stage4ExecutionStatus stage4ExecutionStatusOf(
  String? consentState, {
  required bool consentAllowed,
  required bool hasAuthorization,
}) {
  switch (consentState) {
    case 'AUTHORIZED':
      return Stage4ExecutionStatus.consentRecorded;
    case 'PROCESSING':
      return Stage4ExecutionStatus.processing;
    case 'COMPLETED':
      return Stage4ExecutionStatus.completed;
    case 'FAILED':
      return Stage4ExecutionStatus.failed;
    case 'UNKNOWN_OUTCOME':
      return Stage4ExecutionStatus.reconciliationRequired;
    case 'EXPIRED':
      return Stage4ExecutionStatus.expired;
    case 'OUTDATED':
      return Stage4ExecutionStatus.outdated;
    case 'CONSENT_REQUIRED':
      return Stage4ExecutionStatus.consentRequired;
    default:
      return consentAllowed && !hasAuthorization
          ? Stage4ExecutionStatus.consentRequired
          : Stage4ExecutionStatus.reconciliationRequired;
  }
}

/// Which half of the panel an operation belongs to.
///
/// The two areas have independent busy flags, independent read errors and
/// independent loading indicators. The point is that an owner waiting for an
/// EGD-CS read can still record a routing disposition, and a routing read that
/// fails does not blank the policy section.
enum Stage4RoutingArea { design, policy }

/// The server's requirement list, normalised to `{'reason': code}` rows.
///
/// Some routes return plain code strings, others return objects. Both areas
/// need the same shape, so the conversion lives once at library scope rather
/// than being duplicated per state object.
List<Map<String, dynamic>> _stringsOf(Object? payload) => [
  for (final raw in (payload as List?) ?? const [])
    if (raw is String) {'reason': raw},
];

/// Section 2 — Adaptive Design: the confirmed pool, its execution disclosure,
/// the recorded grant, the review queue and the design readback.
final class Stage4AdaptiveDesignState {
  const Stage4AdaptiveDesignState({
    this.poolInput,
    this.executionPreview,
    this.authorizationId,
    this.executionResult,
    this.authorizationRecovery,
    this.candidates = const [],
    this.designs = const [],
    this.consentAcknowledged = false,
    this.executeAcknowledged = false,
    this.busyCandidates = const {},
    this.busy,
    this.reading = false,
    this.errors = const {},
    this.loaded = false,
  });

  static const empty = Stage4AdaptiveDesignState();

  final Map<String, dynamic>? poolInput;
  final Map<String, dynamic>? executionPreview;

  /// The durable authorization returned by an explicit owner consent grant.
  /// It is never set by preparation, preview, page load or readback.
  final String? authorizationId;
  final Map<String, dynamic>? executionResult;

  /// The server's answer to "does this owner still hold a usable grant?".
  ///
  /// Populated by [Stage4AdaptiveRoutingNotifier.recoverAuthorization] and used
  /// only to report state when the fuller preview could not be read. It is
  /// never treated as permission: [authorizationId] stays the only handle, and
  /// the server re-verifies it on execute.
  final Map<String, dynamic>? authorizationRecovery;

  final List<Map<String, dynamic>> candidates;
  final List<AdaptiveDesign> designs;

  /// Presentation-only owner ticks. They are never sent anywhere on their own
  /// and never trigger a request: they gate a button that does.
  final bool consentAcknowledged;
  final bool executeAcknowledged;

  /// Row UUIDs whose own decision is in flight, so one row's spinner cannot
  /// disable its siblings.
  final Set<String> busyCandidates;

  /// The single running owner action in this area, when any.
  final String? busy;

  /// True while a section-scope read is running. Distinct from [busy]: a read
  /// is not an owner action and must not be described as one.
  final bool reading;

  /// Per-source read failures. The payload each source last produced is kept —
  /// a failed re-read is reported beside the content rather than replacing it.
  final Map<String, String> errors;

  /// True once the first design-scope read pass finished, successfully or not.
  final bool loaded;

  bool get confirmedPoolReady {
    final count = poolInput?['confirmed_question_count'];
    return count is int && count > 0;
  }

  bool get consentReady => executionPreview?['ready_for_consent'] == true;

  /// The server's authorization verdict, from whichever authoritative read
  /// succeeded most recently.
  ///
  /// Never derived from `authorizationId != null`: an expired or pool-mismatched
  /// grant still has an id, and reading that as "ready to execute" is exactly
  /// the confusion this state exists to remove.
  String get executionConsentState =>
      _consentStateOf(executionPreview) ??
      _consentStateOf(authorizationRecovery) ??
      'CONSENT_REQUIRED';

  static String? _consentStateOf(Map<String, dynamic>? payload) {
    final raw = payload?['consent_state'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  /// The authorization record the server says is still executable, if any.
  Map<String, dynamic>? get recoverableAuthorization {
    for (final payload in [executionPreview, authorizationRecovery]) {
      final raw = payload?['authorization'];
      if (raw is Map) return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  /// True when the previous grant cannot be reused and a fresh one is required.
  bool get renewalRequired =>
      executionPreview?['renewal_required'] == true ||
      authorizationRecovery?['renewal_required'] == true;

  /// The refusal code that retired the previous grant, if one did.
  String? get renewalReason {
    final fromPreview = executionPreview?['renewal_reason'];
    if (fromPreview is String && fromPreview.isNotEmpty) return fromPreview;
    final fromRecovery = authorizationRecovery?['renewal_reason'];
    if (fromRecovery is String && fromRecovery.isNotEmpty) return fromRecovery;
    return null;
  }

  /// When the recorded grant stops being executable.
  DateTime? get authorizationExpiresAt {
    final raw = recoverableAuthorization?['expires_at'];
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  /// Whole seconds left before the recorded grant expires.
  int? get authorizationSecondsRemaining {
    final raw = recoverableAuthorization?['seconds_remaining'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    final expiry = authorizationExpiresAt;
    if (expiry == null) return null;
    final left = expiry.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  /// What the owner can do about the dispatch, in the interface's vocabulary.
  Stage4ExecutionStatus get executionStatus => stage4ExecutionStatusOf(
    executionConsentState,
    consentAllowed: consentReady,
    hasAuthorization: authorizationId != null,
  );

  /// The server's verdict that this exact pool already has valid routing
  /// results, so another generation is not offered.
  ///
  /// `prepare()` computes it from `adaptive_execution_state()`, and
  /// `execution_preview()` turns it into `RD_ADAPTIVE_RESULTS_ALREADY_CURRENT`,
  /// which clears `ready_for_consent`. The client only reads it: re-deriving
  /// "this pool is unchanged" here would be a second answer to a question the
  /// server already answers against the exact question versions and context
  /// digest.
  bool get reuseExistingResults => poolInput?['reuse_existing_results'] == true;

  /// Results recorded for a different pool, question version or research
  /// context. They are preserved for reference and are never authority for
  /// this revision.
  int get outdatedResultCount {
    final value = poolInput?['outdated_result_count'];
    return value is int ? value : 0;
  }

  /// The exact refusal codes the execution disclosure reported.
  ///
  /// Consent cannot be granted while any of them stands, so the panel explains
  /// these rather than leaving a disabled control unexplained.
  List<String> get consentBlockers => [
    for (final raw in (executionPreview?['blockers'] as List?) ?? const [])
      if (raw is String) raw,
  ];

  /// Row UUIDs whose independence the backend already reports as applied.
  ///
  /// The design cards are the only payload that carries both an identifier and
  /// the applied verdict for an independent question, so the review queue reads
  /// them from here rather than assuming a confirmation happened.
  ///
  /// **The value is the database row UUID, not the logical candidate label.**
  /// The card composer emits `provenance['candidate_id'] = str(row['id'])`, so
  /// despite the key's name this is the `id` column. The review queue must test
  /// membership with [stage4CandidateRowId] — the row's own `id` — or every
  /// confirmed question would be offered confirmation again after a readback.
  Set<String> get confirmedIndependentCandidates => {
    for (final design in designs)
      if (design.independent && design.applied)
        if (design.provenance['candidate_id'] case final String id)
          if (id.trim().isNotEmpty) id.trim(),
  };

  List<Map<String, dynamic>> get reviewCandidates => [
    for (final row in candidates)
      if (row['status'] == 'CANDIDATE' || row['status'] == 'UNDER_REVIEW') row,
  ];

  /// Proposals still at `CANDIDATE` — exactly the set "Open all" covers.
  int get pendingProposalCount => [
    for (final row in reviewCandidates)
      if (row['status'] == 'CANDIDATE') row,
  ].length;

  /// Proposals whose only remaining act is confirming independent applicability.
  ///
  /// This is the set "Confirm all independent questions" covers. Membership is
  /// decided by the same function that decides whether a row offers the control,
  /// so the batch button and the per-row button can never disagree about which
  /// rows are eligible.
  int get pendingIndependentCount => [
    for (final row in reviewCandidates)
      if (stage4RoutingCandidateAction(
            row,
            confirmedIndependent: confirmedIndependentCandidates,
          ) ==
          'independent')
        row,
  ].length;

  Stage4AdaptiveDesignState copyWith({
    Map<String, dynamic>? poolInput,
    bool clearPoolInput = false,
    Map<String, dynamic>? executionPreview,
    bool clearExecutionPreview = false,
    String? authorizationId,
    bool clearAuthorizationId = false,
    Map<String, dynamic>? executionResult,
    bool clearExecutionResult = false,
    Map<String, dynamic>? authorizationRecovery,
    List<Map<String, dynamic>>? candidates,
    List<AdaptiveDesign>? designs,
    bool? consentAcknowledged,
    bool clearConsentAcknowledged = false,
    bool? executeAcknowledged,
    bool clearExecuteAcknowledged = false,
    Set<String>? busyCandidates,
    String? busy,
    bool clearBusy = false,
    bool? reading,
    Map<String, String>? errors,
    bool? loaded,
  }) => Stage4AdaptiveDesignState(
    poolInput: clearPoolInput ? null : (poolInput ?? this.poolInput),
    executionPreview: clearExecutionPreview
        ? null
        : (executionPreview ?? this.executionPreview),
    authorizationId: clearAuthorizationId
        ? null
        : (authorizationId ?? this.authorizationId),
    executionResult: clearExecutionResult
        ? null
        : (executionResult ?? this.executionResult),
    authorizationRecovery: authorizationRecovery ?? this.authorizationRecovery,
    candidates: candidates ?? this.candidates,
    designs: designs ?? this.designs,
    consentAcknowledged: clearConsentAcknowledged
        ? false
        : (consentAcknowledged ?? this.consentAcknowledged),
    executeAcknowledged: clearExecuteAcknowledged
        ? false
        : (executeAcknowledged ?? this.executeAcknowledged),
    busyCandidates: busyCandidates ?? this.busyCandidates,
    busy: clearBusy ? null : (busy ?? this.busy),
    reading: reading ?? this.reading,
    errors: errors ?? this.errors,
    loaded: loaded ?? this.loaded,
  );
}

/// Section 3 — EGD-CS execution policy: the whole-pool policy verdict, the
/// evidence-catalogue draft, the prepared manifest and the Stage 5 contract.
final class Stage4ExecutionPolicyState {
  const Stage4ExecutionPolicyState({
    this.poolPolicy,
    this.executionContract,
    this.policyDraft,
    this.preparedPolicy,
    this.policyAcknowledged = false,
    this.busy,
    this.reading = false,
    this.errors = const {},
    this.loaded = false,
  });

  static const empty = Stage4ExecutionPolicyState();

  final Map<String, dynamic>? poolPolicy;
  final Map<String, dynamic>? executionContract;
  final Map<String, dynamic>? policyDraft;
  final Map<String, dynamic>? preparedPolicy;

  /// The owner's review tick for the exact evidence catalogue. Presentation
  /// only; it is never the authority for an adoption.
  final bool policyAcknowledged;

  final String? busy;
  final bool reading;
  final Map<String, String> errors;
  final bool loaded;

  bool get wholePoolReady => poolPolicy?['ready'] == true;

  bool get policyAdopted =>
      executionContract?['ready_set_policy_adopted'] == true;

  /// Requirements that gate whole-pool routing adoption. This is the only
  /// preparation-scope list that decides Section 2 completion.
  List<Map<String, dynamic>> get routingBlockers => [
    for (final raw in (poolPolicy?['blockers'] as List?) ?? const [])
      if (raw is Map)
        Map<String, dynamic>.from(raw)
      else if (raw is String)
        {'reason': raw},
  ];

  /// Requirements that gate EGD-CS policy adoption. The only list that decides
  /// Section 3 completion alongside the adoption verdict itself.
  List<Map<String, dynamic>> get contractBlockers =>
      _stringsOf(executionContract?['blockers']);

  Stage4ExecutionPolicyState copyWith({
    Map<String, dynamic>? poolPolicy,
    bool clearPoolPolicy = false,
    Map<String, dynamic>? executionContract,
    bool clearExecutionContract = false,
    Map<String, dynamic>? policyDraft,
    bool clearPolicyDraft = false,
    Map<String, dynamic>? preparedPolicy,
    bool clearPreparedPolicy = false,
    bool? policyAcknowledged,
    bool clearPolicyAcknowledged = false,
    String? busy,
    bool clearBusy = false,
    bool? reading,
    Map<String, String>? errors,
    bool? loaded,
  }) => Stage4ExecutionPolicyState(
    poolPolicy: clearPoolPolicy ? null : (poolPolicy ?? this.poolPolicy),
    executionContract: clearExecutionContract
        ? null
        : (executionContract ?? this.executionContract),
    policyDraft: clearPolicyDraft ? null : (policyDraft ?? this.policyDraft),
    preparedPolicy: clearPreparedPolicy
        ? null
        : (preparedPolicy ?? this.preparedPolicy),
    policyAcknowledged: clearPolicyAcknowledged
        ? false
        : (policyAcknowledged ?? this.policyAcknowledged),
    busy: clearBusy ? null : (busy ?? this.busy),
    reading: reading ?? this.reading,
    errors: errors ?? this.errors,
    loaded: loaded ?? this.loaded,
  );
}

/// The two section states plus the page-level message, composed once.
///
/// The getters below are delegations, not copies: they exist so the panel and
/// the dashboard keep reading one stable surface while the two areas stay
/// independent underneath.
final class Stage4AdaptiveRoutingState {
  const Stage4AdaptiveRoutingState({
    this.binding,
    this.design = Stage4AdaptiveDesignState.empty,
    this.policy = Stage4ExecutionPolicyState.empty,
    this.message,
    this.messageArea,
    this.actionFailed = false,
  });

  static const initial = Stage4AdaptiveRoutingState();

  final Stage4DevelopmentArgs? binding;
  final Stage4AdaptiveDesignState design;
  final Stage4ExecutionPolicyState policy;
  final String? message;

  /// The area the current [message] belongs to.
  ///
  /// Both dashboard sections mount from this one state, so an unscoped message
  /// printed in both of them: an EGD-CS refusal appeared inside the Adaptive
  /// Design section as well. `null` means the message is not about either area
  /// and is safe to show wherever it is rendered.
  final Stage4RoutingArea? messageArea;

  final bool actionFailed;

  bool get hasBinding => binding != null;

  /// True only for the first read of a newly bound pool.
  ///
  /// Once either area has reported, the sections keep their content on screen
  /// and use the section-level [Stage4AdaptiveDesignState.reading] flag
  /// instead. That is what stops a refresh from replacing verified content with
  /// a skeleton.
  bool get loading => binding != null && !design.loaded && !policy.loaded;

  /// The single running owner action, whichever area owns it.
  String? get busy => design.busy ?? policy.busy;

  /// Every read failure, keyed by source. A key belongs to exactly one area.
  Map<String, String> get sourceErrors => {
    ...design.errors,
    ...policy.errors,
  };

  Map<String, dynamic>? get poolInput => design.poolInput;
  Map<String, dynamic>? get executionPreview => design.executionPreview;
  String? get authorizationId => design.authorizationId;
  Map<String, dynamic>? get executionResult => design.executionResult;
  Map<String, dynamic>? get authorizationRecovery =>
      design.authorizationRecovery;
  List<Map<String, dynamic>> get candidates => design.candidates;
  List<AdaptiveDesign> get designs => design.designs;
  bool get consentAcknowledged => design.consentAcknowledged;
  bool get executeAcknowledged => design.executeAcknowledged;
  Set<String> get busyCandidates => design.busyCandidates;

  Map<String, dynamic>? get poolPolicy => policy.poolPolicy;
  Map<String, dynamic>? get executionContract => policy.executionContract;
  Map<String, dynamic>? get policyDraft => policy.policyDraft;
  Map<String, dynamic>? get preparedPolicy => policy.preparedPolicy;
  bool get policyAcknowledged => policy.policyAcknowledged;

  bool get confirmedPoolReady => design.confirmedPoolReady;
  bool get consentReady => design.consentReady;
  String get executionConsentState => design.executionConsentState;
  Map<String, dynamic>? get recoverableAuthorization =>
      design.recoverableAuthorization;
  bool get renewalRequired => design.renewalRequired;
  String? get renewalReason => design.renewalReason;
  DateTime? get authorizationExpiresAt => design.authorizationExpiresAt;
  int? get authorizationSecondsRemaining =>
      design.authorizationSecondsRemaining;
  Stage4ExecutionStatus get executionStatus => design.executionStatus;
  bool get reuseExistingResults => design.reuseExistingResults;
  int get outdatedResultCount => design.outdatedResultCount;
  List<String> get consentBlockers => design.consentBlockers;
  Set<String> get confirmedIndependentCandidates =>
      design.confirmedIndependentCandidates;
  List<Map<String, dynamic>> get reviewCandidates => design.reviewCandidates;
  int get pendingProposalCount => design.pendingProposalCount;
  int get pendingIndependentCount => design.pendingIndependentCount;

  bool get wholePoolReady => policy.wholePoolReady;
  bool get policyAdopted => policy.policyAdopted;
  List<Map<String, dynamic>> get routingBlockers => policy.routingBlockers;
  List<Map<String, dynamic>> get contractBlockers => policy.contractBlockers;

  /// Requirements that gate preparing or regenerating the confirmed pool.
  ///
  /// `confirmed-pool-input` reports the execution-scope codes too, so this list
  /// filters them out. They describe the *dispatch* operation, and leaving them
  /// here is precisely what made a current, fully resolved pool look like it
  /// was blocking its own adoption.
  List<Map<String, dynamic>> get preparationBlockers => [
    for (final row in _stringsOf(poolInput?['blockers']))
      if (!isExecutionScopeCode('${row['reason']}')) row,
  ];

  /// Requirements that gate one *new* cloud execution, wherever the server
  /// reported them.
  ///
  /// `RD_FRESH_EXECUTION_CONSENT_REQUIRED` and
  /// `RD_ADAPTIVE_RESULTS_ALREADY_CURRENT` live here. When the pool already has
  /// current results there is nothing left to authorise, so these are stated as
  /// execution facts and never as completion blockers.
  List<Map<String, dynamic>> get executionBlockers => [
    for (final row in _stringsOf(poolInput?['blockers']))
      if (isExecutionScopeCode('${row['reason']}')) row,
    ..._stringsOf(executionPreview?['blockers']),
  ];

  /// Every requirement the server reported, for the technical details view
  /// only. Completion never reads this union.
  List<Map<String, dynamic>> get blockers => [
    ...preparationBlockers,
    ...executionBlockers,
    ...routingBlockers,
    ...contractBlockers,
  ];

  /// Whether a code belongs to the execution scope rather than completion.
  ///
  /// The two codes below are the ones the acceptance report saw presented as
  /// completion blockers. They are classified here once so the panel and the
  /// details view cannot disagree.
  ///
  /// The authorization-state codes are execution scope for the same reason: an
  /// expired consent, an unknown outcome or a spent grant each describe whether
  /// *another dispatch* may start. They say nothing about whether the routing
  /// already recorded is complete, and leaving them in the preparation list is
  /// what once made a finished pool look like it was blocking its own adoption.
  static bool isExecutionScopeCode(String code) =>
      code == 'RD_FRESH_EXECUTION_CONSENT_REQUIRED' ||
      code == 'RD_ADAPTIVE_RESULTS_ALREADY_CURRENT' ||
      code == 'RD_ADAPTIVE_EXECUTION_IN_PROGRESS' ||
      code == 'RD_ADAPTIVE_OUTCOME_UNKNOWN' ||
      code == 'RD_ADAPTIVE_EXECUTION_FAILED' ||
      code == 'RD_POOL_AUTHORIZATION_EXPIRED' ||
      code == 'RD_POOL_AUTHORIZATION_OUTDATED' ||
      code == 'RD_POOL_AUTHORIZATION_SUPERSEDED';

  Stage4AdaptiveRoutingState copyWith({
    Stage4DevelopmentArgs? binding,
    Stage4AdaptiveDesignState? design,
    Stage4ExecutionPolicyState? policy,
    String? message,
    Stage4RoutingArea? messageArea,
    bool clearMessage = false,
    bool? actionFailed,
  }) => Stage4AdaptiveRoutingState(
    binding: binding ?? this.binding,
    design: design ?? this.design,
    policy: policy ?? this.policy,
    message: clearMessage ? null : (message ?? this.message),
    messageArea: messageArea ?? this.messageArea,
    actionFailed: actionFailed ?? this.actionFailed,
  );
}

/// The database row UUID of a routing candidate — the only identifier the
/// lifecycle endpoints accept.
///
/// `GET …/candidates` returns two identifiers per row, and they are not
/// interchangeable:
///
/// - `id` — the `project1.routing_design_candidates` primary key, a UUID.
/// - `candidate_id` — a logical label the model assigns for traceability. It is
///   a `text` column and is frequently **not** a UUID (`cand-17`, `C03`, …).
///
/// Every review, adopt, reject, withdraw, supersede, stale and
/// confirm-independent route declares `candidate_id: UUID` and resolves the row
/// by primary key, so a logical label is rejected as malformed before any
/// handler runs. There is deliberately no fallback: falling back to
/// `candidate_id` would produce a request the server must refuse, and the two
/// identifiers must not be allowed to drift apart per call site.
///
/// Returns an empty string when the row carries no `id`; callers must then
/// offer no lifecycle control rather than address the row by label.
String stage4CandidateRowId(Map<String, dynamic> candidate) {
  final id = candidate['id'];
  return id is String ? id.trim() : '';
}

/// Why a candidate is offered a particular decision control.
///
/// [confirmedIndependent] carries the row UUIDs whose independence the backend
/// already reports as applied. Confirming independence writes an event and
/// leaves the candidate at `UNDER_REVIEW`, so the row stays in the review queue
/// for ever; without this set the queue would keep offering an act that has
/// already been performed.
///
/// Membership is tested with [stage4CandidateRowId] because the design cards
/// publish the row UUID under `provenance['candidate_id']`. Testing the row's
/// logical label here would never match, and the confirmation control would be
/// offered again after every readback.
String stage4RoutingCandidateAction(
  Map<String, dynamic> candidate, {
  Set<String> confirmedIndependent = const {},
}) {
  final status = candidate['status'];
  if (status == 'CANDIDATE') return 'review';
  if (status != 'UNDER_REVIEW') return '';
  if (candidate['decision'] == 'PROPOSE') return 'adopt';
  if (candidate['abstention_code'] == 'INDEPENDENT_QUESTION') {
    final rowId = stage4CandidateRowId(candidate);
    if (rowId.isEmpty) return '';
    if (confirmedIndependent.contains(rowId)) return '';
    return 'independent';
  }
  return '';
}

class Stage4AdaptiveRoutingNotifier
    extends Notifier<Stage4AdaptiveRoutingState> {
  Stage4AdaptiveRoutingPort get _ports =>
      ref.read(stage4AdaptiveRoutingPortsProvider);

  /// One monotonic token per read source.
  ///
  /// A read captures its token before the request and applies its payload only
  /// while the token is still the newest for that source. This is what stops a
  /// slow `refresh()` answer from overwriting the newer state an owner action
  /// just established — the defect that made a recorded consent appear to
  /// withdraw itself when a background read landed late.
  final Map<String, int> _tokens = {};

  /// One in-flight future per read source, so concurrent callers share a single
  /// request instead of issuing a second one.
  final Map<String, Future<void>> _inFlight = {};

  /// One in-flight pass per area, so two mounts of the panel cannot each start
  /// a load. This was the duplicate-request defect: both sections mount at the
  /// same time and both used to start a full six-read pass.
  Future<void>? _designPass;
  Future<void>? _policyPass;

  @override
  Stage4AdaptiveRoutingState build() => Stage4AdaptiveRoutingState.initial;

  // -- binding ---------------------------------------------------------------

  /// Binds one confirmed Stage 4 pool.
  ///
  /// A different assessment, context or confirmation is a different authority
  /// set, so all prior grants, drafts and results are discarded. The **same**
  /// pool at a new revision keeps its recorded candidates, designs and
  /// readbacks on screen and drops only the decisions that were scoped to the
  /// superseded disclosure.
  ///
  /// Re-binding the same binding is a no-op. That guard is load-bearing: both
  /// dashboard sections call this from `build()`, and without it the second
  /// call reset the state the first one had just begun loading and issued a
  /// second full set of requests.
  Future<void> bind(Stage4DevelopmentArgs args, {bool refresh = false}) async {
    final previous = state.binding;
    if (previous == args) {
      if (!refresh) return;
    } else if (previous == null) {
      state = Stage4AdaptiveRoutingState(binding: args);
    } else if (_samePoolIdentity(previous, args)) {
      state = state.copyWith(
        binding: args,
        design: state.design.copyWith(
          clearConsentAcknowledged: true,
          clearExecuteAcknowledged: true,
        ),
        policy: state.policy.copyWith(clearPolicyAcknowledged: true),
      );
    } else {
      state = Stage4AdaptiveRoutingState(binding: args);
    }
    await _loadAll();
  }

  /// Same assessment, confirmation and business context — i.e. the same pool,
  /// addressed at a different revision.
  static bool _samePoolIdentity(
    Stage4DevelopmentArgs a,
    Stage4DevelopmentArgs b,
  ) =>
      a.assessmentId == b.assessmentId &&
      a.contextId == b.contextId &&
      a.confirmationId == b.confirmationId;

  /// Re-read both areas. Each area is deduplicated independently.
  Future<void> _loadAll() async {
    await Future.wait([_loadDesign(), _loadPolicy()]);
  }

  // -- section loads ---------------------------------------------------------

  /// Section 2 scope: pool, disclosure, review queue, design cards and the
  /// whole-pool policy verdict the readiness strip reads.
  Future<void> _loadDesign() {
    final running = _designPass;
    if (running != null) return running;
    final future = _runDesignLoad();
    _designPass = future;
    future.whenComplete(() {
      if (identical(_designPass, future)) _designPass = null;
    });
    return future;
  }

  Future<void> _runDesignLoad() async {
    if (state.binding == null) return;
    _setDesign(state.design.copyWith(reading: true));
    await Future.wait([
      _readPool(),
      _readPreview(),
      _readCandidates(),
      _readDesigns(),
      _readPolicy(),
    ]);
    if (!ref.mounted) return;
    _setDesign(state.design.copyWith(reading: false, loaded: true));
  }

  /// Section 3 scope: the whole-pool policy and the Stage 5 execution contract.
  Future<void> _loadPolicy() {
    final running = _policyPass;
    if (running != null) return running;
    final future = _runPolicyLoad();
    _policyPass = future;
    future.whenComplete(() {
      if (identical(_policyPass, future)) _policyPass = null;
    });
    return future;
  }

  Future<void> _runPolicyLoad() async {
    if (state.binding == null) return;
    _setPolicy(state.policy.copyWith(reading: true));
    await Future.wait([_readPolicy(), _readContract()]);
    if (!ref.mounted) return;
    _setPolicy(state.policy.copyWith(reading: false, loaded: true));
  }

  /// Explicit owner refresh of Section 2. Never resets the section: the content
  /// stays on screen and [Stage4AdaptiveDesignState.reading] drives the
  /// indicator.
  Future<void> refreshDesign() => _loadDesign();

  /// Explicit owner refresh of Section 3.
  Future<void> refreshPolicy() => _loadPolicy();

  /// Re-read only the execution disclosure — the one source that answers
  /// "what is the state of the dispatch now?".
  Future<void> recheckExecution() async {
    if (state.binding == null) return;
    await _act(
      Stage4RoutingArea.design,
      'Re-checking the execution state',
      _readPreview,
    );
  }

  // -- reads -----------------------------------------------------------------

  /// Runs [read] once per source, sharing the in-flight future with any
  /// concurrent caller.
  Future<void> _once(String source, Future<void> Function() read) {
    final running = _inFlight[source];
    if (running != null) return running;
    final future = read();
    _inFlight[source] = future;
    future.whenComplete(() {
      if (identical(_inFlight[source], future)) _inFlight.remove(source);
    });
    return future;
  }

  int _begin(String source) => _tokens[source] = (_tokens[source] ?? 0) + 1;

  bool _current(String source, int token) => _tokens[source] == token;

  Future<void> _readPool() => _once('pool', () async {
    final args = state.binding;
    if (args == null) return;
    final token = _begin('pool');
    try {
      final value = await _ports.preparePool(
        args.assessmentId,
        expectedRevision: args.expectedRevision,
      );
      if (!_current('pool', token)) return;
      _setDesign(
        state.design.copyWith(
          poolInput: value,
          errors: _without(state.design.errors, 'pool'),
        ),
      );
    } catch (error) {
      _designError('pool', error, token);
    }
  });

  Future<void> _readPreview() => _once('preview', () async {
    final args = state.binding;
    if (args == null) return;
    final token = _begin('preview');
    try {
      final value = await _ports.executionPreview(
        args.assessmentId,
        args.expectedRevision,
      );
      if (!_current('preview', token)) return;
      final grant = _grantIdOf(value);
      _setDesign(
        state.design.copyWith(
          executionPreview: value,
          // The server is the record. A read that names a grant restores it —
          // this is what makes a consent survive a reload that dropped the
          // in-memory handle — and a read that names none clears a stale one.
          authorizationId: grant,
          clearAuthorizationId: grant == null,
          errors: _without(state.design.errors, 'consent'),
        ),
      );
    } catch (error) {
      _designError('consent', error, token);
    }
  });

  /// The executable authorization id a payload names, if any.
  ///
  /// Two payloads can answer this — the full preview nests the record under
  /// `authorization`, the recovery route also names it at the top level — so the
  /// extraction lives in one place rather than at each call site.
  static String? _grantIdOf(Map<String, dynamic> payload) {
    final nested = payload['authorization'];
    if (nested is Map) {
      final id = nested['authorization_id'];
      if (id is String && id.trim().isNotEmpty) return id.trim();
    }
    final flat = payload['authorization_id'];
    if (flat is String && flat.trim().isNotEmpty) return flat.trim();
    return null;
  }

  /// Re-read the preview after an action that already succeeded.
  ///
  /// Unlike [_readPreview], a failed read here is silent. The action's own
  /// receipt is already authoritative — the server validated the grant before
  /// returning it — so a transient read error must not make a consent the owner
  /// just recorded look absent, nor raise an alert about it.
  Future<void> _refreshPreviewAfterAction() async {
    final args = state.binding;
    if (args == null) return;
    final token = _begin('preview');
    try {
      final value = await _ports.executionPreview(
        args.assessmentId,
        args.expectedRevision,
      );
      if (!_current('preview', token)) return;
      final grant = _grantIdOf(value);
      _setDesign(
        state.design.copyWith(
          executionPreview: value,
          authorizationId: grant,
          clearAuthorizationId: grant == null,
          errors: _without(state.design.errors, 'consent'),
        ),
      );
    } catch (_) {
      // Keep what the action already established.
    }
  }

  Future<void> _readCandidates() => _once('candidates', () async {
    final args = state.binding;
    if (args == null) return;
    final token = _begin('candidates');
    try {
      final value = await _ports.candidates(args.assessmentId);
      if (!_current('candidates', token)) return;
      final rows = [
        for (final raw in (value['candidates'] as List?) ?? const [])
          if (raw is Map) Map<String, dynamic>.from(raw),
      ];
      _setDesign(
        state.design.copyWith(
          candidates: rows,
          errors: _without(state.design.errors, 'candidates'),
        ),
      );
    } catch (error) {
      _designError('candidates', error, token);
    }
  });

  Future<void> _readDesigns() => _once('designs', () async {
    final args = state.binding;
    if (args == null) return;
    final token = _begin('designs');
    try {
      final value = await _ports.designs(args.assessmentId);
      if (!_current('designs', token)) return;
      _setDesign(
        state.design.copyWith(
          designs: value,
          errors: _without(state.design.errors, 'designs'),
        ),
      );
    } catch (error) {
      _designError('designs', error, token);
    }
  });

  Future<void> _readPolicy() => _once('policy', () async {
    final args = state.binding;
    if (args == null) return;
    final token = _begin('policy');
    try {
      final value = await _ports.poolPolicy(
        args.assessmentId,
        args.expectedRevision,
      );
      if (!_current('policy', token)) return;
      _setPolicy(
        state.policy.copyWith(
          poolPolicy: value,
          errors: _without(state.policy.errors, 'policy'),
        ),
      );
    } catch (error) {
      _policyError('policy', error, token);
    }
  });

  Future<void> _readContract() => _once('contract', () async {
    final args = state.binding;
    if (args == null) return;
    final token = _begin('contract');
    try {
      final value = await _ports.executionContract(
        args.assessmentId,
        args.expectedRevision,
      );
      if (!_current('contract', token)) return;
      _setPolicy(
        state.policy.copyWith(
          executionContract: value,
          errors: _without(state.policy.errors, 'contract'),
        ),
      );
    } catch (error) {
      _policyError('contract', error, token);
    }
  });

  /// Records a failed read **beside** the content it failed to refresh.
  ///
  /// The payload is deliberately kept. A read that threw is not evidence that
  /// the previous verdict was wrong, and hiding verified content because a
  /// single re-read timed out took away exactly what the owner was reading. The
  /// risk the old behaviour was guarding against — a cached `ready: true` or
  /// `ready_set_policy_adopted: true` continuing to assert completion — is
  /// already covered downstream: [deriveRoutingDispositionReadiness] and both
  /// section indicators check the read error *before* they check the verdict,
  /// so a failed read can never render as completed.
  void _designError(String key, Object error, int token) {
    if (!_current(key, token)) return;
    _setDesign(
      state.design.copyWith(
        errors: {...state.design.errors, key: '$error'},
      ),
    );
  }

  void _policyError(String key, Object error, int token) {
    if (!_current(key, token)) return;
    _setPolicy(
      state.policy.copyWith(
        errors: {...state.policy.errors, key: '$error'},
      ),
    );
  }

  Map<String, String> _without(Map<String, String> current, String key) =>
      Map<String, String>.from(current)..remove(key);

  void _setDesign(Stage4AdaptiveDesignState next) {
    if (!ref.mounted) return;
    state = state.copyWith(design: next);
  }

  void _setPolicy(Stage4ExecutionPolicyState next) {
    if (!ref.mounted) return;
    state = state.copyWith(policy: next);
  }

  // -- local-only presentation state -----------------------------------------

  /// These three never issue a request. Ticking a checkbox is the owner reading
  /// the disclosure, not a decision — the decision is the button they then
  /// press, and that is the only control that talks to the server.
  void setConsentAcknowledged(bool value) {
    _setDesign(state.design.copyWith(consentAcknowledged: value));
  }

  void setExecuteAcknowledged(bool value) {
    _setDesign(state.design.copyWith(executeAcknowledged: value));
  }

  void setPolicyAcknowledged(bool value) {
    _setPolicy(state.policy.copyWith(policyAcknowledged: value));
  }

  // -- Section 2 actions -----------------------------------------------------

  Future<void> previewExecution() async {
    final args = state.binding;
    if (args == null) return;
    await _act(
      Stage4RoutingArea.design,
      'Reading the exact execution disclosure',
      () async {
        final value = await _ports.executionPreview(
          args.assessmentId,
          args.expectedRevision,
        );
        final grant = _grantIdOf(value);
        _setDesign(
          state.design.copyWith(
            executionPreview: value,
            clearConsentAcknowledged: true,
            clearExecuteAcknowledged: true,
            // Reading the disclosure is not a decision. It used to clear the
            // authorization id, so the owner's "Re-read disclosure" click
            // silently discarded a grant the backend still held and the panel
            // then reported a consent that had withdrawn itself. The read now
            // adopts whatever the server says, which is either the same grant
            // or a stated reason it is gone — never a client-side deletion.
            authorizationId: grant,
            clearAuthorizationId: grant == null,
            errors: _without(state.design.errors, 'consent'),
          ),
        );
        state = state.copyWith(
          message: grant != null
              ? 'The exact execution disclosure was re-read. Your recorded '
                    'consent for this manifest is still valid.'
              : 'The exact execution disclosure was read. No consent was granted.',
        );
      },
    );
  }

  /// Ask the server whether a valid grant already exists for this pool.
  ///
  /// This is the recovery path for a client that lost its in-memory handle: a
  /// page refresh, a stage change, a notifier re-initialisation or a restarted
  /// app. The answer is authoritative — ownership, assessment binding, pool
  /// compatibility, manifest identity, expiry and consumption are all re-checked
  /// server-side — so a grant is only restored when it could actually be
  /// executed. Local storage is deliberately not the record.
  Future<void> recoverAuthorization() async {
    final args = state.binding;
    if (args == null) return;
    await _act(
      Stage4RoutingArea.design,
      'Checking for a recorded execution consent',
      () async {
        final value = await _ports.executionAuthorization(
          args.assessmentId,
          expectedRevision: args.expectedRevision,
        );
        final grant = _grantIdOf(value);
        final consentState =
            Stage4AdaptiveDesignState._consentStateOf(value) ??
                'CONSENT_REQUIRED';
        _setDesign(
          state.design.copyWith(
            authorizationRecovery: value,
            authorizationId: grant,
            clearAuthorizationId: grant == null,
            errors: _without(state.design.errors, 'consent'),
          ),
        );
        state = state.copyWith(
          message: grant != null
              ? 'A recorded consent for this exact pool is still valid. It can '
                    'be executed now, and it covers one call.'
              : _recoveryMessage(consentState, value),
        );
      },
    );
  }

  String _recoveryMessage(String consentState, Map<String, dynamic> payload) {
    final reason = payload['renewal_reason'];
    if (consentState == 'PROCESSING') {
      return 'A consented call is still within its timeout. Wait for it to '
          'finish before recording another consent.';
    }
    if (consentState == 'UNKNOWN_OUTCOME') {
      return 'A consented call was spent and no answer was recorded. It must be '
          'reconciled before another dispatch is authorised.';
    }
    if (consentState == 'COMPLETED') {
      return 'A usable design is already recorded for this pool. Review and '
          'adopt it; a further generation is not offered.';
    }
    if (reason is String && reason.isNotEmpty) {
      return 'No executable consent is on file. The previous one was retired '
          '($reason), so a fresh consent is required.';
    }
    return 'No consent is on file for this pool. Re-read the disclosure to '
        'record one.';
  }

  /// Records an owner decision. It never calls the cloud provider.
  Future<void> grantConsent() async {
    final args = state.binding;
    final preview = state.executionPreview;
    if (args == null || preview == null) return;
    if (preview['ready_for_consent'] != true) {
      state = state.copyWith(
        actionFailed: true,
        message: 'The server has not marked this execution ready for consent.',
        messageArea: Stage4RoutingArea.design,
      );
      return;
    }
    if (!state.consentAcknowledged) {
      state = state.copyWith(
        actionFailed: true,
        message: 'Review and acknowledge the exact disclosure before granting consent.',
        messageArea: Stage4RoutingArea.design,
      );
      return;
    }
    final hash = preview['manifest_sha256'];
    if (hash is! String || hash.isEmpty) return;
    await _act(
      Stage4RoutingArea.design,
      'Recording your execution consent',
      () async {
        final result = await _ports.grantExecution(
          args.assessmentId,
          args.expectedRevision,
          hash,
          newAdaptiveRoutingRequestId(),
        );
        final authorization = result['authorization_id'];
        if (authorization is! String || authorization.isEmpty) {
          throw StateError('The consent response did not name an authorization.');
        }
        _setDesign(
          state.design.copyWith(
            authorizationId: authorization,
            clearConsentAcknowledged: true,
            clearExecuteAcknowledged: true,
          ),
        );
        state = state.copyWith(
          message: result['already_recorded'] == true
              ? 'The earlier consent for this exact manifest is still valid.'
              : 'Execution consent recorded for this exact manifest. No provider call has been made.',
        );
        // Adopt the server's own verdict so the panel can say "consent recorded
        // — ready to execute" rather than re-deriving it from the id alone.
        await _refreshPreviewAfterAction();
      },
    );
  }

  /// The one and only Stage 4 control that starts a genuine AR cloud call.
  Future<void> executeCloudDesign() async {
    final args = state.binding;
    final authorization = state.authorizationId;
    if (args == null || authorization == null) return;
    if (!state.executeAcknowledged) {
      state = state.copyWith(
        actionFailed: true,
        message: 'Confirm that the recorded consent is the one you want to execute.',
        messageArea: Stage4RoutingArea.design,
      );
      return;
    }
    await _act(
      Stage4RoutingArea.design,
      'Running Adaptive Routing design',
      () async {
        final execution = await _ports.execute(
          args.assessmentId,
          authorization,
        );
        Map<String, dynamic>? result;
        try {
          result = await _ports.executionResult(
            args.assessmentId,
            authorization,
          );
        } catch (_) {
          // The synchronous execute response is still authoritative; readback is
          // a recovery path, not a second execution.
          result = execution;
        }
        _setDesign(
          state.design.copyWith(
            executionResult: result,
            clearExecuteAcknowledged: true,
            // The grant is single-use. The dispatcher writes `consumed` and
            // fsyncs it *before* the socket, so this authorization can never
            // dispatch again; keeping it would re-offer an execute control
            // whose only possible outcome is RD_CALL_ALREADY_CONSUMED. A
            // further run needs a fresh disclosure and consent, which
            // "Re-read disclosure" provides.
            clearAuthorizationId: true,
          ),
        );
        state = state.copyWith(
          message:
              'Adaptive Routing execution finished. The single-use consent is '
              'spent. Review and adopt the recorded designs; a further run needs '
              'a fresh disclosure and consent.',
        );
        // A dispatch can change the disclosure verdict, the review queue, the
        // design cards and whole-pool readiness — and nothing else. The Stage 5
        // contract does not depend on a design existing, so it is not re-read
        // here.
        await Future.wait([
          _refreshPreviewAfterAction(),
          _readCandidates(),
          _readDesigns(),
          _readPolicy(),
        ]);
      },
    );
  }

  /// [rowId] is the candidate row's `id` — see [stage4CandidateRowId]. Every
  /// one of these three routes is typed `candidate_id: UUID` server-side.
  ///
  /// Each call enqueues and returns a future that completes when the queue has
  /// drained, so a caller may await the whole batch or fire and forget. It never
  /// blocks the *interface*: the row gets its own spinner and every other row
  /// stays clickable.
  Future<void> reviewCandidate(String rowId) => _enqueueRow(rowId, 'review');

  Future<void> adoptCandidate(String rowId) => _enqueueRow(rowId, 'adopt');

  Future<void> confirmIndependentCandidate(String rowId) =>
      _enqueueRow(rowId, 'independent');

  /// Opens every proposal still at `CANDIDATE` for review in one action.
  ///
  /// This is the one-click form of the same queue. Rows already under review are
  /// skipped by construction, and rows already queued are skipped by
  /// [_enqueueRow], so pressing it twice costs nothing.
  Future<void> reviewAllProposals() {
    final ids = [
      for (final row in state.design.reviewCandidates)
        if (row['status'] == 'CANDIDATE') stage4CandidateRowId(row),
    ].where((id) => id.isNotEmpty).toList();
    if (ids.isEmpty) return Future<void>.value();
    Future<void>? last;
    for (final id in ids) {
      last = _enqueueRow(id, 'review');
    }
    return last ?? Future<void>.value();
  }

  /// How many proposals a single click of "Review all" would cover.
  int get pendingProposalCount => state.design.pendingProposalCount;

  /// How many rows a single click of "Confirm all independent questions" covers.
  int get pendingIndependentCount => state.design.pendingIndependentCount;

  /// Confirms independent applicability for every eligible row in one action.
  ///
  /// "Eligible" is decided by [stage4RoutingCandidateAction] — the same function
  /// the per-row control uses — so this can never offer to confirm a row whose
  /// own button would not. Each row is still a separate governed act with its own
  /// receipt; only the waiting between them is removed.
  ///
  /// Note the cost per row: the live adapter sends `review` before
  /// `confirm-independent`, because the server refuses a confirmation on a row
  /// that is not `UNDER_REVIEW` and `begin_review` absorbs a repeat. That
  /// precondition is the server's, not the interface's, so it is left intact.
  Future<void> confirmAllIndependent() {
    final ids = [
      for (final row in state.design.reviewCandidates)
        if (stage4RoutingCandidateAction(
              row,
              confirmedIndependent: state.design.confirmedIndependentCandidates,
            ) ==
            'independent')
          stage4CandidateRowId(row),
    ].where((id) => id.isNotEmpty).toList();
    if (ids.isEmpty) return Future<void>.value();
    Future<void>? last;
    for (final id in ids) {
      last = _enqueueRow(id, 'independent');
    }
    return last ?? Future<void>.value();
  }

  // -- row queue -------------------------------------------------------------

  final List<_RowJob> _rowQueue = [];
  bool _rowWorker = false;

  /// Completed when the queue drains, so a batch caller can await the whole set.
  Completer<void>? _rowIdle;

  Future<void> _enqueueRow(String rowId, String action) {
    if (rowId.isEmpty) return Future<void>.value();
    if (state.design.busyCandidates.contains(rowId)) {
      // Already queued or in flight: the click is a no-op rather than a second
      // request for the same row.
      return _rowIdle?.future ?? Future<void>.value();
    }
    _rowQueue.add(_RowJob(rowId, action));
    _setDesign(
      state.design.copyWith(
        busyCandidates: {...state.design.busyCandidates, rowId},
      ),
    );
    final idle = _rowIdle ??= Completer<void>();
    unawaited(_pumpRows());
    return idle.future;
  }

  /// Dispatches queued row decisions one at a time, then reconciles once.
  ///
  /// Serial dispatch is deliberate: the server records a decision per row and
  /// the owner sees one receipt per row, so ordering them keeps the audit trail
  /// readable. It is the *waiting* that was removed, not the ordering.
  Future<void> _pumpRows() async {
    if (_rowWorker) return;
    _rowWorker = true;
    try {
      while (_rowQueue.isNotEmpty) {
        final touched = <String>{};
        // Rows whose control must stay in its pending state until the
        // authoritative read lands. See the `finally` below.
        final deferred = <String>{};
        var applied = 0;
        while (_rowQueue.isNotEmpty) {
          final job = _rowQueue.removeAt(0);
          final args = state.binding;
          if (args == null) {
            _rowQueue.clear();
            break;
          }
          try {
            await _runRowAction(args, job);
            applied++;
            touched.add(job.action);
            _projectRowOutcome(job);
          } catch (error) {
            if (ref.mounted) {
              state = state.copyWith(
                actionFailed: true,
                messageArea: Stage4RoutingArea.design,
                message: '${_rowActionLabel(job.action)} failed for '
                    '${_shortRowId(job.rowId)}: $error',
              );
            }
          } finally {
            if (ref.mounted) {
              if (job.action == 'review') {
                // A review is projected locally, so the row can leave its
                // pending state as soon as the server accepts it.
                _clearRowPending(job.rowId);
              } else {
                // Adoption and independence have no local projection: their
                // verdict comes from the readback. Releasing the row now would
                // re-offer a control whose act has already been performed, so
                // it stays pending until the reconcile finishes.
                deferred.add(job.rowId);
              }
            }
          }
        }
        if (!ref.mounted) return;
        if (applied > 0) {
          state = state.copyWith(
            actionFailed: false,
            messageArea: Stage4RoutingArea.design,
            message: _rowSummary(applied, touched),
          );
        }
        // One reconciliation per drained batch. Clicking five rows costs five
        // decisions and one read, not five reads.
        if (touched.isNotEmpty) await _reconcileRows(touched);
        if (ref.mounted) {
          for (final rowId in deferred) {
            _clearRowPending(rowId);
          }
        }
      }
    } finally {
      _rowWorker = false;
      final idle = _rowIdle;
      _rowIdle = null;
      if (idle != null && !idle.isCompleted) idle.complete();
    }
  }

  Future<void> _runRowAction(Stage4DevelopmentArgs args, _RowJob job) async {
    switch (job.action) {
      case 'review':
        await _ports.reviewCandidate(
          args.assessmentId,
          job.rowId,
          'Stage 4 owner reviewed routing candidate ${job.rowId}.',
        );
      case 'adopt':
        await _ports.adoptCandidate(
          args.assessmentId,
          job.rowId,
          args.expectedRevision,
          'Stage 4 owner adopted routing rule ${job.rowId}.',
        );
      default:
        await _ports.confirmIndependent(
          args.assessmentId,
          job.rowId,
          args.expectedRevision,
          'Stage 4 owner confirmed independent question ${job.rowId}.',
        );
    }
  }

  /// Applies the transition the server just accepted for this row.
  ///
  /// This is a projection of a receipt, not an optimistic write: the decision
  /// has already succeeded, and `begin_review` is exactly the
  /// `CANDIDATE → UNDER_REVIEW` transition. Updating the row locally is what
  /// keeps the list from being replaced by a fresh read after every click, which
  /// is what made the section look like it was resetting. The reconcile read at
  /// the end of the batch replaces the projection with the server's payload.
  ///
  /// Adoption and independence are *not* projected: both depend on server-side
  /// verdicts (the rule's binding fingerprint, the confirmation event) that the
  /// client must not guess, so they wait for the reconcile.
  void _projectRowOutcome(_RowJob job) {
    if (!ref.mounted || job.action != 'review') return;
    final rows = [
      for (final row in state.design.candidates)
        if (stage4CandidateRowId(row) == job.rowId)
          {...row, 'status': 'UNDER_REVIEW'}
        else
          row,
    ];
    _setDesign(state.design.copyWith(candidates: rows));
  }

  Future<void> _reconcileRows(Set<String> touched) async {
    final reads = <Future<void>>[_readCandidates()];
    if (touched.contains('adopt') || touched.contains('independent')) {
      reads.add(_readPolicy());
    }
    if (touched.contains('independent')) reads.add(_readDesigns());
    await Future.wait(reads);
  }

  void _clearRowPending(String rowId) {
    if (!ref.mounted) return;
    _setDesign(
      state.design.copyWith(
        busyCandidates: Set<String>.from(state.design.busyCandidates)
          ..remove(rowId),
      ),
    );
  }

  static String _rowActionLabel(String action) => switch (action) {
    'review' => 'Opening the routing candidate for review',
    'adopt' => 'Adopting the routing rule',
    _ => 'Confirming independent applicability',
  };

  static String _shortRowId(String rowId) =>
      rowId.length <= 8 ? rowId : rowId.substring(0, 8);

  static String _rowSummary(int applied, Set<String> touched) {
    final plural = applied == 1 ? '' : 's';
    if (touched.length == 1 && touched.first == 'review') {
      return applied == 1
          ? 'The routing candidate is now under review.'
          : '$applied routing candidates are now under review.';
    }
    if (touched.length == 1 && touched.first == 'adopt') {
      return applied == 1
          ? 'The routing rule was adopted for the current revision.'
          : '$applied routing rules were adopted for the current revision.';
    }
    if (touched.length == 1 && touched.first == 'independent') {
      return applied == 1
          ? 'Independent applicability was confirmed for this question.'
          : 'Independent applicability was confirmed for $applied questions.';
    }
    return '$applied routing decision$plural recorded.';
  }

  // -- Section 3 actions -----------------------------------------------------

  /// Opens the exact EGD-CS evidence catalogue for review.
  ///
  /// Re-reading the **same** manifest is not a new decision surface, so a
  /// prepared manifest and the owner's acknowledgement survive it. They were
  /// previously discarded on every re-read, which meant an owner who refreshed
  /// after preparing had to acknowledge the same unchanged catalogue twice.
  Future<void> previewPolicy() async {
    final args = state.binding;
    if (args == null) return;
    if (!state.wholePoolReady) {
      state = state.copyWith(
        actionFailed: true,
        message: 'Every confirmed question needs exactly one current owner routing disposition first.',
        messageArea: Stage4RoutingArea.policy,
      );
      return;
    }
    await _act(
      Stage4RoutingArea.policy,
      'Reading the exact EGD-CS evidence catalogue',
      () async {
        final draft = await _ports.policyDraft(
          args.assessmentId,
          args.expectedRevision,
        );
        final previous = state.policy;
        final sameManifest = _digestOf(previous.policyDraft) != null &&
            _digestOf(previous.policyDraft) == _digestOf(draft);
        _setPolicy(
          previous.copyWith(
            policyDraft: draft,
            clearPreparedPolicy: !sameManifest,
            policyAcknowledged: sameManifest
                ? previous.policyAcknowledged
                : false,
            errors: _without(previous.errors, 'draft'),
          ),
        );
        state = state.copyWith(
          message: sameManifest
              ? 'The exact evidence catalogue was re-read and is unchanged. '
                    'Your prepared manifest and review still apply.'
              : 'The exact evidence catalogue is open for review. Nothing has been adopted.',
        );
      },
    );
  }

  static String? _digestOf(Map<String, dynamic>? payload) {
    final raw = payload?['manifest_digest'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  Future<void> preparePolicy() async {
    final args = state.binding;
    final draft = state.policyDraft;
    if (args == null || draft == null) return;
    if (!state.policyAcknowledged) {
      state = state.copyWith(
        actionFailed: true,
        message: 'Review and acknowledge the exact evidence catalogue before preparing it.',
        messageArea: Stage4RoutingArea.policy,
      );
      return;
    }
    final policy = draft['policy'];
    final terminals = draft['terminal_policies'];
    if (policy is! Map<String, dynamic> || terminals is! List) return;
    await _act(
      Stage4RoutingArea.policy,
      'Preparing the exact EGD-CS policy',
      () async {
        final prepared = await _ports.preparePolicy(
          args.assessmentId,
          args.expectedRevision,
          policy,
          terminals,
          'Stage 4 owner prepared the exact EGD-CS policy for revision ${args.expectedRevision}.',
        );
        _setPolicy(
          state.policy.copyWith(
            preparedPolicy: prepared,
            clearPolicyAcknowledged: true,
          ),
        );
        state = state.copyWith(
          message: 'The exact policy manifest is prepared. Adoption is still a separate act.',
        );
      },
    );
  }

  Future<void> adoptPolicy() async {
    final args = state.binding;
    final prepared = state.preparedPolicy;
    if (args == null || prepared == null) return;
    if (!state.policyAcknowledged) {
      state = state.copyWith(
        actionFailed: true,
        message: 'Explicitly approve the prepared evidence catalogue and execution policy.',
        messageArea: Stage4RoutingArea.policy,
      );
      return;
    }
    final hash = prepared['manifest_sha256'];
    if (hash is! String || hash.isEmpty) return;
    await _act(
      Stage4RoutingArea.policy,
      'Adopting the EGD-CS execution policy',
      () async {
        await _ports.adoptPolicy(
          args.assessmentId,
          args.expectedRevision,
          hash,
          'Stage 4 owner explicitly approved the exact evidence catalogue and EGD-CS execution policy.',
        );
        _setPolicy(state.policy.copyWith(clearPolicyAcknowledged: true));
        state = state.copyWith(
          message: 'The EGD-CS execution policy was adopted for this confirmed pool.',
        );
        // Adoption changes the policy verdict and the contract that reports it.
        await Future.wait([_readPolicy(), _readContract()]);
      },
    );
  }

  // -- action scaffolding ----------------------------------------------------

  /// Runs one owner action under the **area's** busy flag.
  ///
  /// The flag used to be page-wide, so a policy read in Section 3 disabled every
  /// routing control in Section 2. Each area now has its own, and a row action
  /// additionally marks only its own row.
  Future<void> _act(
    Stage4RoutingArea area,
    String label,
    Future<void> Function() body, {
    String? rowId,
  }) async {
    if (_busyOf(area) != null) return;
    _setBusy(area, label, rowId: rowId);
    state = state.copyWith(
      clearMessage: true,
      messageArea: area,
      actionFailed: false,
    );
    try {
      await body();
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          actionFailed: true,
          message: '$label failed: $error',
          messageArea: area,
        );
      }
    } finally {
      _clearBusy(area, rowId: rowId);
    }
  }

  String? _busyOf(Stage4RoutingArea area) => switch (area) {
    Stage4RoutingArea.design => state.design.busy,
    Stage4RoutingArea.policy => state.policy.busy,
  };

  void _setBusy(Stage4RoutingArea area, String label, {String? rowId}) {
    if (!ref.mounted) return;
    switch (area) {
      case Stage4RoutingArea.design:
        _setDesign(
          state.design.copyWith(
            busy: label,
            busyCandidates: rowId == null
                ? state.design.busyCandidates
                : {...state.design.busyCandidates, rowId},
          ),
        );
      case Stage4RoutingArea.policy:
        _setPolicy(state.policy.copyWith(busy: label));
    }
  }

  void _clearBusy(Stage4RoutingArea area, {String? rowId}) {
    if (!ref.mounted) return;
    switch (area) {
      case Stage4RoutingArea.design:
        _setDesign(
          state.design.copyWith(
            clearBusy: true,
            busyCandidates: rowId == null
                ? state.design.busyCandidates
                : (Set<String>.from(state.design.busyCandidates)
                  ..remove(rowId)),
          ),
        );
      case Stage4RoutingArea.policy:
        _setPolicy(state.policy.copyWith(clearBusy: true));
    }
  }
}

/// One queued row decision: which row, and which of the three acts.
final class _RowJob {
  const _RowJob(this.rowId, this.action);

  final String rowId;
  final String action;
}

/// Page-scoped: one binding, one consent chain, one EGD-CS decision set.
final stage4AdaptiveRoutingProvider =
    NotifierProvider.autoDispose<
      Stage4AdaptiveRoutingNotifier,
      Stage4AdaptiveRoutingState
    >(Stage4AdaptiveRoutingNotifier.new);
