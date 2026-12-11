/// Context-sensitive report action for the Assessment List.
///
/// The action is derived ONLY from authoritative backend facts. The browser
/// never computes eligibility, admits evidence, grants authorization or starts
/// a paid generation. `Check Status` and `Retry Status` re-read the existing
/// report-eligibility endpoint; they have no side effect beyond that read.
///
/// There is currently no owner-accessible, non-paid "prepare report" operation
/// in this application: the only candidate-generation endpoint is the EE-01
/// explanation POST, which is a paid cloud call and explicitly withholds report
/// admission. Therefore [ReportAction.prepareReport] and [ReportAction.retryReport]
/// are representable for forward compatibility but the derivation returns
/// [ReportAction.checkStatus] whenever preparation would be required. This is a
/// deliberate, documented limitation rather than an invented operation.
enum ReportAction {
  viewDisabled,
  setTarget,

  /// The composed report opens, and its findings are disclosed.
  viewReport,

  /// The composed report opens, but at least one collection requirement is not
  /// yet met, so the server withholds the sections it cannot disclose. This is
  /// an *access* state, not a failure: the document is readable and states what
  /// it withheld. It exists because report page access and final report
  /// eligibility are different facts, and collapsing them made every report
  /// unreachable on an assessment that had not published a questionnaire.
  viewPreview,

  preparing,
  prepareReport,
  retryReport,
  checkStatus,
  retryStatus,
}

/// Authoritative facts from the backend, passed in unchanged.
final class ReportActionFacts {
  /// Whether this assessment has a published questionnaire at all.
  final bool published;

  /// The server's `report_access.page_accessible` fact: the report route can
  /// render this record, because the property it reports on has been selected.
  ///
  /// This is the only fact that decides whether the report *opens*. It is not
  /// derived from progress, from the collection verdict or from the frozen
  /// snapshot flag — `snapshot_persisted` is false for every record in this
  /// build while the composed report renders perfectly well.
  final bool pageAccessible;

  /// True when the eligibility read could not be completed (service failure).
  final bool eligibilityUnavailable;

  /// `COLLECTION_TARGET_NOT_SET` from the eligibility service.
  final bool targetNotConfigured;

  /// `COLLECTION_TARGET_NOT_REACHED` from the eligibility service.
  final bool targetNotReached;

  /// All eligibility requirements satisfied (`view_report_available == true`).
  final bool allRequirementsSatisfied;

  /// Evidence admission or report authorization still pending.
  final bool authorizationOrAdmissionPending;

  /// A report preparation job is running. No such job exists in this build;
  /// the field is kept so a future governed operation can set it truthfully.
  final bool preparationRunning;

  /// A governed preparation job failed and retry is authorized. Unreachable in
  /// this build for the same reason; kept for contract completeness.
  final bool preparationFailedRetryAuthorized;

  const ReportActionFacts({
    required this.published,
    this.pageAccessible = false,
    this.eligibilityUnavailable = false,
    this.targetNotConfigured = false,
    this.targetNotReached = false,
    this.allRequirementsSatisfied = false,
    this.authorizationOrAdmissionPending = false,
    this.preparationRunning = false,
    this.preparationFailedRetryAuthorized = false,
  });
}

ReportAction deriveReportAction(ReportActionFacts f) {
  // Report page access is decided first, and by its own fact.
  //
  // `report_access.page_accessible` is the server's statement that the report
  // route can render this record, and `/report` and `/report-composition`
  // serve that document independently of any questionnaire campaign. The
  // collection verdict decides what the document *discloses* — the server
  // withholds a section and names the reason; it does not withhold the page.
  //
  // Deriving the open action from the collection verdict instead is what made
  // the report unreachable: an assessment with no published campaign answered
  // `CQ_COLLECTION_CAMPAIGN_NOT_FOUND`, which was read as "not published", and
  // the button went disabled on a report the backend served with 200.
  if (f.pageAccessible) {
    return f.allRequirementsSatisfied
        ? ReportAction.viewReport
        : ReportAction.viewPreview;
  }

  // No renderable report subject exists, so there is nothing to open. The
  // branches below only describe why, from authoritative reasons alone, and
  // offer the reads that remain legal.
  if (!f.published) return ReportAction.viewDisabled;
  if (f.eligibilityUnavailable) return ReportAction.retryStatus;
  if (f.targetNotConfigured) return ReportAction.setTarget;
  if (f.targetNotReached) return ReportAction.viewDisabled;
  // A real preparation job does not exist in this build. Never surface an
  // action that cannot be performed; refresh authoritative status instead.
  if (f.preparationRunning) return ReportAction.preparing;
  if (f.preparationFailedRetryAuthorized) return ReportAction.checkStatus;
  if (f.authorizationOrAdmissionPending) return ReportAction.checkStatus;
  return ReportAction.checkStatus;
}

const Set<String> _targetNotConfiguredReasons = {
  'COLLECTION_TARGET_NOT_SET',
};

const Set<String> _targetNotReachedReasons = {
  'COLLECTION_TARGET_NOT_REACHED',
};

/// Gates that remain after the respondent target passes. They are reported by
/// the same authoritative eligibility endpoint; none can be satisfied by a
/// client-side action in this build.
const Set<String> _authorizationOrAdmissionReasons = {
  'MEASUREMENT_NOT_COMPUTED',
  'SCIENTIFIC_AUTHORITY_UNVERIFIED',
  'REPORT_CONTEXT_UNAVAILABLE',
  'DEVELOPER_PREVIEW_EVIDENCE_NOT_REPORTABLE',
  'CQ_REPORT_NOT_ELIGIBLE',
};

/// Maps the raw `cq-report-eligibility/2` body to facts for the state machine.
///
/// Only the server's own booleans and reason codes are read. A successful read
/// proves a published campaign exists, because the endpoint returns
/// `CQ_COLLECTION_CAMPAIGN_NOT_FOUND` when no campaign is present.
ReportActionFacts reportActionFactsFromEligibilityPayload(
  Map<String, dynamic> raw, {
  bool pageAccessible = false,
}) {
  final reasonsValue = raw['reasons'];
  final reasons = reasonsValue is List
      ? reasonsValue.whereType<String>().toList()
      : <String>[];
  final available = raw['view_report_available'] == true;
  return ReportActionFacts(
    published: true,
    pageAccessible: pageAccessible,
    allRequirementsSatisfied: available,
    targetNotConfigured: reasons.any(_targetNotConfiguredReasons.contains),
    targetNotReached: reasons.any(_targetNotReachedReasons.contains),
    authorizationOrAdmissionPending:
        !available && reasons.any(_authorizationOrAdmissionReasons.contains),
  );
}

/// Facts for a record whose eligibility read produced no payload.
///
/// A missing campaign is an *answer* — there is no questionnaire to be eligible
/// for — not a failure to look. Any other failure is reported as unavailable so
/// the screen can offer a re-read instead of inventing a verdict.
///
/// `pageAccessible` is carried through in both cases because neither outcome is
/// evidence about whether the report document itself can be read.
ReportActionFacts reportActionFactsFromFailure({
  required bool campaignMissing,
  required bool pageAccessible,
}) => campaignMissing
    ? ReportActionFacts(published: false, pageAccessible: pageAccessible)
    : ReportActionFacts(
        published: true,
        eligibilityUnavailable: true,
        pageAccessible: pageAccessible,
      );

/// Which identifier a report-eligibility read must be addressed by.
///
/// The endpoint resolves a questionnaire *campaign*, and `cq_campaigns` is
/// keyed by the linked M2 assessment: the Stage 5 publish call sends the M2 id,
/// and the row's insert policy (`cq_assessment_owned_by_actor`) matches
/// `m2_assessments.id`. The marketplace id addresses the report route instead.
///
/// These are two different identities, and substituting one for the other is a
/// silent failure rather than an error: the campaign lookup simply finds
/// nothing, the endpoint answers `CQ_COLLECTION_CAMPAIGN_NOT_FOUND`, and the
/// screen reads that as "this assessment has no report".
///
/// Returns null when the record carries no M2 link, because then no campaign
/// can exist and there is nothing worth asking about.
String? reportEligibilitySubjectId({
  required String marketplaceId,
  required String? m2AssessmentId,
}) {
  final m2 = (m2AssessmentId ?? '').trim();
  if (m2.isEmpty) return null;
  if (m2 == marketplaceId.trim()) {
    // The record offers no second identity, so it cannot name a campaign. This
    // is the shape a mis-populated `m2_confirmation` takes, and reading it
    // would repeat the defect this function exists to prevent.
    return null;
  }
  return m2;
}

/// Presentational view of one action. A tiny immutable value keeps the page
/// free of duplicated label/enabled branching.
final class ReportActionView {
  final String label;
  final bool enabled;

  const ReportActionView(this.label, this.enabled);
}

ReportActionView reportActionView(ReportAction action) => switch (action) {
  ReportAction.viewDisabled => const ReportActionView('View Report', false),
  ReportAction.setTarget => const ReportActionView('Set Respondent Target', true),
  ReportAction.viewReport => const ReportActionView('View Report', true),
  ReportAction.viewPreview => const ReportActionView('Preview Report', true),
  ReportAction.preparing => const ReportActionView('Preparing Report…', false),
  ReportAction.prepareReport => const ReportActionView('Prepare Report', true),
  ReportAction.retryReport => const ReportActionView('Retry Report', true),
  ReportAction.checkStatus => const ReportActionView('Check Status', true),
  ReportAction.retryStatus => const ReportActionView('Retry Status', true),
};

/// A concise, action-specific explanation for the details panel.
///
/// The copy never promises preparation or admission: `Check Status` only
/// re-reads the server's existing decision.
String? reportActionNote(ReportAction action) => switch (action) {
  ReportAction.viewDisabled =>
    'This assessment has no report yet. Select the property it reports on to '
        'create one.',
  ReportAction.setTarget =>
    'Set a respondent target to begin tracking collection progress.',
  ReportAction.viewReport => null,
  ReportAction.viewPreview =>
    'The report opens now. Sections the server cannot disclose are marked '
        'withheld and name their reason; meeting the collection requirements '
        'releases them. Claim admission and PDF release are separately '
        'governed.',
  ReportAction.preparing => 'Report preparation is still running.',
  ReportAction.prepareReport =>
    'This build has no authorized preparation operation.',
  ReportAction.retryReport =>
    'This build has no authorized preparation retry operation.',
  ReportAction.checkStatus =>
    'Other report requirements are still pending. Check Status refreshes the '
        'server decision without changing it.',
  ReportAction.retryStatus =>
    'The report status could not be read. Retry Status re-reads the server '
        'decision without changing it.',
};
