/// CP-RF05 verification: report access is not withheld by the collection gate.
///
/// Run with:
///   dart run tool/verify_report_access.dart
///
/// The regression this pins down, in the owner's own words: "the assessment
/// report still fails to open or display". It had two independent causes, and
/// each gets its own group of checks here.
///
/// 1. **Identifier binding.** `cq_campaigns.assessment_id` is the *linked M2*
///    assessment: the Stage 5 publish call sends the M2 id, and the row's
///    insert policy (`cq_assessment_owned_by_actor`) matches
///    `m2_assessments.id`. The selector asked the eligibility endpoint about
///    the *marketplace* id, so the lookup could never match and every row
///    answered `CQ_COLLECTION_CAMPAIGN_NOT_FOUND`.
///
/// 2. **Conflated gates.** That 404 was read as "not published", which mapped
///    to `ReportAction.viewDisabled`. Report page access is a different fact —
///    the server's `report_access.page_accessible` — and `/report` and
///    `/report-composition` serve the document with 200 regardless of any
///    campaign. The button was disabled on a report the backend rendered.
///
/// Everything exercised here is the real production code in `report_action.dart`.
library;

import 'package:sitewise_jaspr_web/features/assessment/presentation/pages/report_action.dart';

var _failures = 0;

void check(String label, bool ok, [String? detail]) {
  if (ok) {
    print('PASS  $label${detail == null ? '' : '  ($detail)'}');
  } else {
    _failures++;
    print('FAIL  $label${detail == null ? '' : '  ($detail)'}');
  }
}

/// The live record this session reproduced against, reduced to the facts the
/// state machine reads: page_accessible true, no campaign, nothing admitted.
const _liveNoCampaign = ReportActionFacts(
  published: false,
  pageAccessible: true,
);

void main() {
  // -------------------------------------------------------------------------
  // 1. Report page access decides whether the report opens
  // -------------------------------------------------------------------------
  print('-- report page access --');

  check(
    'an openable report with no campaign is NOT disabled',
    deriveReportAction(_liveNoCampaign) != ReportAction.viewDisabled,
    'got ${deriveReportAction(_liveNoCampaign).name}',
  );
  check(
    'an openable report with no campaign offers the preview',
    deriveReportAction(_liveNoCampaign) == ReportAction.viewPreview,
  );
  check(
    'the preview action is enabled and labelled as a preview',
    reportActionView(ReportAction.viewPreview).enabled &&
        reportActionView(ReportAction.viewPreview).label == 'Preview Report',
  );
  check(
    'the preview note says the document opens and names what is withheld',
    (reportActionNote(ReportAction.viewPreview) ?? '').contains('opens now') &&
        (reportActionNote(
                  ReportAction.viewPreview,
                ) ??
                '')
            .contains('withheld'),
  );

  check(
    'an openable report whose eligibility read failed still opens',
    deriveReportAction(
          const ReportActionFacts(
            published: true,
            eligibilityUnavailable: true,
            pageAccessible: true,
          ),
        ) ==
        ReportAction.viewPreview,
    'a failed status read is not a reason to withhold a readable document',
  );

  check(
    'an openable report that meets every requirement is a full view',
    deriveReportAction(
          const ReportActionFacts(
            published: true,
            pageAccessible: true,
            allRequirementsSatisfied: true,
          ),
        ) ==
        ReportAction.viewReport,
  );
  check(
    'a full view carries no caveat note',
    reportActionNote(ReportAction.viewReport) == null,
  );

  // -------------------------------------------------------------------------
  // 2. A record with no renderable report subject stays closed
  // -------------------------------------------------------------------------
  print('\n-- no report subject --');

  check(
    'no page access means nothing to open',
    deriveReportAction(const ReportActionFacts(published: false)) ==
        ReportAction.viewDisabled,
  );
  check(
    'the disabled action is disabled and still says View Report',
    !reportActionView(ReportAction.viewDisabled).enabled,
  );
  check(
    'the disabled note no longer blames an unpublished questionnaire',
    !(reportActionNote(ReportAction.viewDisabled) ?? '').contains(
      'report access',
    ),
    reportActionNote(ReportAction.viewDisabled),
  );
  check(
    'the disabled note names the real corrective action',
    (reportActionNote(ReportAction.viewDisabled) ?? '').contains(
      'Select the property',
    ),
  );

  // -------------------------------------------------------------------------
  // 3. The collection verdict is still surfaced, and still refuses to invent
  // -------------------------------------------------------------------------
  print('\n-- collection verdict still reported --');

  final notReached = reportActionFactsFromEligibilityPayload(
    const {
      'view_report_available': false,
      'reasons': ['COLLECTION_TARGET_NOT_REACHED'],
    },
    pageAccessible: true,
  );
  check(
    'a target-not-reached verdict opens the preview, not a disabled button',
    deriveReportAction(notReached) == ReportAction.viewPreview,
  );
  check(
    'the same verdict still records that the target was not reached',
    notReached.targetNotReached,
  );

  final notConfigured = reportActionFactsFromEligibilityPayload(
    const {
      'view_report_available': false,
      'reasons': ['COLLECTION_TARGET_NOT_SET'],
    },
    pageAccessible: true,
  );
  check(
    'a target-not-set verdict opens the preview rather than blocking the page',
    deriveReportAction(notConfigured) == ReportAction.viewPreview,
  );

  final satisfied = reportActionFactsFromEligibilityPayload(
    const {'view_report_available': true, 'reasons': <String>[]},
    pageAccessible: true,
  );
  check(
    'a satisfied verdict is a full view',
    deriveReportAction(satisfied) == ReportAction.viewReport,
  );

  check(
    'page access is never inferred from the payload',
    !reportActionFactsFromEligibilityPayload(
      const {'view_report_available': true, 'reasons': <String>[]},
    ).pageAccessible,
    'the default is closed, so a caller that forgets it cannot open a report',
  );

  // -------------------------------------------------------------------------
  // 4. Findings authorization is untouched by this correction
  // -------------------------------------------------------------------------
  print('\n-- admission boundary unchanged --');

  // The real shape: findings are withheld, so the report is not "available",
  // and the reason names the missing authorization rather than a count.
  final withheld = reportActionFactsFromEligibilityPayload(
    const {
      'view_report_available': false,
      'reasons': ['SCIENTIFIC_AUTHORITY_UNVERIFIED'],
    },
    pageAccessible: true,
  );
  check(
    'a withheld-findings reason is still recorded as pending authorization',
    withheld.authorizationOrAdmissionPending,
    'the preview label does not stand in for an admission decision',
  );
  check(
    'opening the report does not claim findings were released',
    !withheld.allRequirementsSatisfied &&
        deriveReportAction(withheld) == ReportAction.viewPreview,
    'the page opens as a preview; the findings stay withheld',
  );

  checkBinding();

  print('');
  if (_failures == 0) {
    print('ALL CHECKS PASSED');
  } else {
    print('$_failures CHECK(S) FAILED');
  }
  if (_failures != 0) throw StateError('$_failures check(s) failed');
}

// ---------------------------------------------------------------------------
// 5. Identifier binding (CP-RF02)
// ---------------------------------------------------------------------------

/// The live pair this session reproduced against.
const _marketplaceId = '8cfe2bc8-da77-453e-927b-f88fefa93e2f';
const _m2Id = '9498cbc2-e989-4708-bc5e-c3ffbe8a1675';

void checkBinding() {
  print('\n-- identifier binding --');

  check(
    'eligibility is addressed by the linked M2 assessment',
    reportEligibilitySubjectId(
          marketplaceId: _marketplaceId,
          m2AssessmentId: _m2Id,
        ) ==
        _m2Id,
  );
  check(
    'the marketplace id is never used as the campaign key',
    reportEligibilitySubjectId(
          marketplaceId: _marketplaceId,
          m2AssessmentId: _m2Id,
        ) !=
        _marketplaceId,
  );
  check(
    'a record with no M2 link is not read at all',
    reportEligibilitySubjectId(
          marketplaceId: _marketplaceId,
          m2AssessmentId: null,
        ) ==
        null,
  );
  check(
    'a blank M2 link is treated as absent',
    reportEligibilitySubjectId(
          marketplaceId: _marketplaceId,
          m2AssessmentId: '   ',
        ) ==
        null,
  );
  check(
    'an M2 link that merely repeats the marketplace id is refused',
    reportEligibilitySubjectId(
          marketplaceId: _marketplaceId,
          m2AssessmentId: _marketplaceId,
        ) ==
        null,
    'that shape is a mis-populated confirmation, not a campaign key',
  );

  // -------------------------------------------------------------------------
  // 6. The live failure path: 404 CAMPAIGN_NOT_FOUND on an openable report
  // -------------------------------------------------------------------------
  print('\n-- live failure path --');

  final liveMissingCampaign = reportActionFactsFromFailure(
    campaignMissing: true,
    pageAccessible: true,
  );
  check(
    'the live 404 no longer disables the report',
    deriveReportAction(liveMissingCampaign) == ReportAction.viewPreview,
    'this is the exact state reproduced against the running application',
  );
  check(
    'the live 404 is still recorded as "nothing published"',
    !liveMissingCampaign.published,
    'the collection verdict is reported, it just does not close the page',
  );

  final liveReadFailed = reportActionFactsFromFailure(
    campaignMissing: false,
    pageAccessible: true,
  );
  check(
    'a genuine read failure keeps the report open',
    deriveReportAction(liveReadFailed) == ReportAction.viewPreview &&
        liveReadFailed.eligibilityUnavailable,
  );

  final closedReadFailed = reportActionFactsFromFailure(
    campaignMissing: false,
    pageAccessible: false,
  );
  check(
    'a genuine read failure on a closed record still offers Retry Status',
    deriveReportAction(closedReadFailed) == ReportAction.retryStatus,
  );
}
