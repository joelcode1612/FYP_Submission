/// Stage 4 — the missing Adaptive Routing preparation surface.
///
/// Every control here calls a governed backend act. Preparation and reads do
/// not call a model; consent only records a decision; the cloud provider is
/// called by one explicitly labelled control after that decision exists.
/// Design adoption, independent-question confirmation and EGD-CS policy
/// adoption remain separate owner acts with their own receipts.
library;

import 'dart:convert';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_riverpod/jaspr_riverpod.dart';

import 'package:sitewise_jaspr_web/features/assessment/application/adaptive_pattern_status.dart';
import 'package:sitewise_jaspr_web/features/assessment/application/adaptive_recovery_status.dart';
import 'package:sitewise_jaspr_web/features/assessment/application/readiness_blocker_copy.dart';
import 'package:sitewise_jaspr_web/features/assessment/application/stage4_adaptive_routing_notifier.dart';
import 'package:sitewise_jaspr_web/features/assessment/application/stage4_development_notifier.dart';
import 'package:sitewise_jaspr_web/features/assessment/application/stage4_section_status.dart';
import 'package:sitewise_jaspr_web/features/assessment/presentation/components/adaptive_design_cards.dart';
import 'package:sitewise_jaspr_web/features/assessment/presentation/components/adaptive_pattern_rows.dart';
import 'package:sitewise_jaspr_web/features/assessment/presentation/components/adaptive_recovery_disclosure.dart';
import 'package:sitewise_jaspr_web/shared/presentation/components/ui.dart';

/// Which half of the routing panel a dashboard section renders. The provider
/// state is shared; only the presentation split differs.
enum Stage4RoutingSection { design, policy }

class Stage4AdaptiveRoutingPanel extends StatelessComponent {
  const Stage4AdaptiveRoutingPanel({
    super.key,
    required this.args,
    required this.questionsConfirmed,
    this.waiting = false,
    required this.routingSection,
    this.indicator,
  });

  final Stage4DevelopmentArgs args;

  /// The server's confirmed-pool verdict from the question notifier.
  ///
  /// The routing panel must never start from a selection that has not been
  /// recorded as confirmed. This is a display gate only: every execution route
  /// independently re-reads the authoritative pool.
  final bool questionsConfirmed;

  /// CP16: true while question preparation above is still incomplete. The
  /// sections stay visible and state their exact waiting prerequisites; every
  /// execution action inside remains disabled by its own backend gate.
  final bool waiting;

  /// Which dashboard section this mount renders.
  final Stage4RoutingSection routingSection;

  /// The section status the collapsed summary shows.
  ///
  /// Passed in rather than re-derived here so the header inside the panel and
  /// the summary above it read one value. When omitted (direct mounts in tests)
  /// the panel states nothing about completion rather than guessing.
  final Stage4SectionIndicator? indicator;

  @override
  Component build(BuildContext context) {
    final state = context.watch(stage4AdaptiveRoutingProvider);
    final notifier = context.read(stage4AdaptiveRoutingProvider.notifier);
    // Binding is idempotent on the notifier, so both dashboard sections can
    // call it from `build()` without starting a second read pass. The call is
    // still deferred to a microtask because it writes provider state.
    if (state.binding != args) {
      Future.microtask(() => notifier.bind(args));
    }

    // Section 2 owns the pool, disclosure, review queue and designs; Section 3
    // owns the whole-pool policy, the EGD-CS draft and the Stage 5 contract.
    // The split below is the single place that decides which error keys, busy
    // flag and reading indicator each mount reports.
    final isDesign = routingSection == Stage4RoutingSection.design;
    final areaErrors = isDesign ? state.design.errors : state.policy.errors;
    final areaBusy = isDesign ? state.design.busy : state.policy.busy;
    final areaReading = isDesign ? state.design.reading : state.policy.reading;

    return section(
      classes: 'panel s4d-ar',
      attributes: const {'id': 'stage4-adaptive-routing'},
      [
      // CP11: this panel is Section 2 of Stage 4 — Adaptive Design generation
      // and review over the confirmed pool — followed by the EGD-CS execution
      // policy as Section 3 inside the same panel. Section 1 (question
      // generation and review) lives above in the development surface.
      div(classes: 'section-heading s4d-ar__head', [
        div([
          p(classes: 'eyebrow', [
            Component.text(
              routingSection == Stage4RoutingSection.design
                  ? 'Section 2 — Adaptive design generation and review'
                  : 'Section 3 — EGD-CS execution policy',
            ),
          ]),
          h3([
            Component.text(
              routingSection == Stage4RoutingSection.design
                  ? 'Adaptive Routing design'
                  : 'Execution policy and Stage 5 readiness',
            ),
          ]),
        ]),
        if (indicator case final Stage4SectionIndicator status)
          _badge(status.label, _indicatorTone(status), icon: status.icon),
      ]),
      // CP16: the waiting banner names the exact missing prerequisites so the
      // visible-but-blocked sections are understandable. It is a status, not
      // an error, and it disables nothing on its own — each action below is
      // disabled by its own backend gate.
      if (waiting)
        div(classes: 's4d-ar__gate', [
          strong([Component.text('Waiting on question preparation')]),
          p([
            Component.text(
              !questionsConfirmed
                  ? 'These sections show their current preparation state, but '
                      'their actions stay unavailable until a question '
                      'selection is confirmed in Section 1.'
                  : 'These sections are visible for review; their actions '
                      'unlock when the preparation above finishes.',
            ),
          ]),
        ]),
      if (!questionsConfirmed)
        div(classes: 's4d-ar__gate', [
          strong([Component.text('Confirm the question pool first')]),
          p([
            Component.text(
              'Adaptive Routing starts from the confirmed pool. Tick the questions '
              'and intended answers you want, then use Confirm selection above. '
              'Nothing here infers a pool from saved candidates.',
            ),
          ]),
        ]),
      if (state.loading)
        loadingState(
          'Reading the Adaptive Routing preparation state…',
          mode: LoadingMode.inline,
          classes: 's4d-loading',
        ),
      // **One always-present status region.**
      //
      // This used to be three independent `if (...)` siblings. Every owner
      // action adds and removes one of them, which changes the length of this
      // section's children list — and because the siblings are unkeyed, every
      // element after the insertion point is treated as a different element and
      // rebuilt. The practical effect was that pressing "Open for review"
      // rebuilt the whole design section: the disclosure collapsed, the scroll
      // position jumped and the rows lost focus, which is what looked like the
      // screen resetting.
      //
      // Wrapping them in a single container keeps this section's child indices
      // constant, so only the contents of this one small region ever change.
      div(classes: 's4d-ar__live', [
        // Only this section's own read failures. The other section reports its
        // own, in its own mount, so one failed policy read no longer prints a
        // red alert inside Section 2.
        if (areaErrors.isNotEmpty)
          div(
            classes: 's4d-ar__errors',
            attributes: const {'role': 'alert'},
            [
              for (final entry in areaErrors.entries)
                p([
                  strong([Component.text('${_sourceLabel(entry.key)}: ')]),
                  Component.text(entry.value),
                ]),
            ],
          ),
        // A status message belongs to the section that produced it. Rendering it
        // in both mounts printed an EGD-CS refusal inside the Adaptive Design
        // section as well, which read as a failure of work it did not concern.
        if (state.message != null &&
            (state.messageArea == null ||
                state.messageArea ==
                    (isDesign
                        ? Stage4RoutingArea.design
                        : Stage4RoutingArea.policy)))
          p(
            classes: state.actionFailed
                ? 'status-text error'
                : 'status-text success',
            attributes: {'role': state.actionFailed ? 'alert' : 'status'},
            [Component.text(state.message!)],
          ),
        if (areaBusy != null)
          loadingState(
            areaBusy,
            mode: LoadingMode.inline,
            classes: 's4d-loading',
          )
        // A section-scope re-read is not an owner action. It keeps the content
        // on screen and states that a refresh is in flight, rather than
        // replacing verified content with a skeleton.
        else if (areaReading && !state.loading)
          loadingState(
            'Refreshing this section…',
            mode: LoadingMode.inline,
            classes: 's4d-loading s4d-loading--quiet',
          ),
      ]),
      // Dashboard sections: the same provider state feeds both mounts, so the
      // split is presentation-only. The design section carries the preparation,
      // consent and review acts; the policy section carries the pattern
      // statuses, the EGD-CS policy acts and the Stage 5 contract read.
      if (routingSection == Stage4RoutingSection.design) ...[
        // Each stage block carries its own key on its root element (see the
        // `s4d-ar-*` keys in the builders below). They are siblings in one
        // children list, so without keys any change in the length of a block
        // above — a notice appearing, the review queue emptying — shifts every
        // later block and recreates it, which resets every `<details>` inside it
        // and made the cards appear to hide after an unrelated action.
        _preparation(state, notifier, questionsConfirmed),
        _execution(state, notifier),
        // The recovery the evaluator already recorded is part of the result
        // readback, so it sits with the execution section rather than with the
        // policy acts.
        _recovery(state),
        _review(state, notifier),
      ],
      // `routingSection`, not `section`: the latter is the DOM builder function,
      // so the comparison was always false and Section 3 — the EGD-CS policy the
      // whole-pool readiness exists to unlock — never rendered.
      if (routingSection == Stage4RoutingSection.policy) ...[
        _egdPolicy(state, notifier),
        _contract(state),
      ],
    ]);
  }

  Component _preparation(
    Stage4AdaptiveRoutingState state,
    Stage4AdaptiveRoutingNotifier notifier,
    bool questionsConfirmed,
  ) {
    final input = state.poolInput;
    // Preparation scope only. Execution-scope codes and whole-pool routing
    // requirements belong to their own operations and are not listed here.
    final blockers = state.preparationBlockers;
    return div(key: const ValueKey('s4d-ar-preparation'), classes: 's4d-ar__stage', [
      h4([Component.text('1. Prepare the confirmed pool')]),
      if (input == null)
        p(classes: 'muted', [
          Component.text(
            'The confirmed-pool preparation has not been read for this revision.',
          ),
        ])
      else ...[
        div(classes: 's4d-ar__facts', [
          _fact('Confirmed questions', '${input['confirmed_question_count'] ?? 0}'),
          _fact('Revision', '${input['revision'] ?? args.expectedRevision}'),
          _fact(
            'Routing prompt',
            '${(input['prompt_registration'] as Map?)?['version'] ?? 'Not registered'}',
          ),
          _fact(
            'Cloud dispatch',
            input['ready_for_cloud_dispatch'] == true
                ? 'Ready'
                : 'Not ready — consent required',
          ),
        ]),
        if (input['context'] is Map)
          details([
            summary([Component.text('Prepared context and prompt')]),
            pre(classes: 's4d-ar__code', [
              Component.text(
                const JsonEncoder.withIndent('  ').convert({
                  'context': input['context'],
                  'prompt': {
                    'prompt_version': (input['prompt'] as Map?)?['prompt_version'],
                    'prompt_sha256': (input['prompt'] as Map?)?['prompt_sha256'],
                  },
                }),
              ),
            ]),
          ]),
      ],
      if (blockers.isNotEmpty) _blockers(blockers),
      // The server's own verdicts about previous runs, stated as status. They
      // are read from `reuse_existing_results` and `outdated_result_count`,
      // never inferred from the presence of a design card.
      if (state.reuseExistingResults)
        div(classes: 'flow-block s4d-ar__reuse', [
          // Reference `.info-copy`: the verdict is a sentence in the accent
          // colour, not a bold banner, because it is a statement of fact about
          // the current pool rather than an alert.
          p(classes: 'info-copy', [
            Component.text('Existing routing results are current'),
          ]),
          p(classes: 'hint', [
            Component.text(
              state.wholePoolReady
                  ? 'All current routing dispositions are resolved. No further '
                        'generation or execution consent is required.'
                  : 'Use the existing review and adoption controls. No additional '
                        'generation is required.',
            ),
          ]),
          ..._reuseCounts(state),
        ]),
      if (state.outdatedResultCount > 0)
        div(classes: 's4d-ar__gate', [
          strong([Component.text('Earlier routing results are outdated')]),
          p([
            Component.text(
              '${state.outdatedResultCount} recorded '
              '${state.outdatedResultCount == 1 ? 'result belongs' : 'results belong'} '
              'to a different pool, question version or research context. '
              '${state.outdatedResultCount == 1 ? 'It is' : 'They are'} kept for '
              'reference and ${state.outdatedResultCount == 1 ? 'is' : 'are'} not '
              'authority for this revision.',
            ),
          ]),
        ]),
      div(classes: 's4d-ar__actions', [
        button(
          classes: 'primary',
          attributes: _attrs(
            // Refresh of Section 2 only. It re-reads the five sources this
            // section displays and leaves Section 3 untouched. It stays enabled
            // during a read because a second click joins the running pass
            // rather than starting another one — disabling it would take focus
            // away from the control the owner just used.
            disabled: !questionsConfirmed || state.design.busy != null,
          ),
          events: events(onClick: notifier.refreshDesign),
          [Component.text('Refresh preparation')],
        ),
      ]),
    ]);
  }

  Component _execution(
    Stage4AdaptiveRoutingState state,
    Stage4AdaptiveRoutingNotifier notifier,
  ) {
    final preview = state.executionPreview;
    final manifest = (preview?['manifest'] as Map?) ?? const {};
    final authorization = state.authorizationId;
    // The server's own authorization state. Every control below is chosen from
    // this, not from "is there an id?" — an expired or pool-mismatched grant
    // still has an id, and treating that as executable was the defect.
    final status = state.executionStatus;
    final grant = state.recoverableAuthorization;
    // CP-F03: when this exact pool already has current results, a consent
    // control would be asking the owner to authorise a second cloud execution
    // for work that is already done. The whole consent block is therefore not
    // rendered — not merely disabled. The operations themselves are unchanged
    // and return the moment the server stops reporting current results.
    if (state.reuseExistingResults) {
      return div(key: const ValueKey('s4d-ar-execution-gate'), classes: 's4d-ar__stage', [
        h4([Component.text('2. Consent and execute')]),
        div(classes: 's4d-ar__reuse', [
          strong([Component.text('No execution consent is required')]),
          p([
            Component.text(
              'These results were produced from this exact pool, question '
              'versions and business context. Recording consent here would '
              'authorise a duplicate execution of unchanged work, so the '
              'control is not offered.',
            ),
          ]),
          if (authorization != null)
            p(classes: 'muted', [
              Component.text(
                'A recorded consent from an earlier attempt is still on file. '
                'It is not used while these results remain current.',
              ),
            ]),
        ]),
        // CP-F02: the codes are not deleted, they are re-scoped. An owner
        // auditing the payload still sees exactly what the server said, and
        // what it applies to.
        if (state.executionBlockers.isNotEmpty)
          details(classes: 's4d-ar__technical', [
            summary([
              Component.text(
                'More details — execution-scope requirements',
              ),
            ]),
            div(classes: 's4d-ar__blockers', [
              strong([Component.text('Reported for a new dispatch only')]),
              for (final row in state.executionBlockers)
                p([
                  Component.text('${row['reason'] ?? 'Unnamed requirement'}'),
                ]),
            ]),
            p(classes: 'muted', [
              Component.text(
                'These codes describe the execution operation. They do not '
                'describe whether routing adoption or questionnaire completion '
                'is finished, so they are not counted as completion blockers.',
              ),
            ]),
          ]),
      ]);
    }
    return div(key: const ValueKey('s4d-ar-execution'), classes: 's4d-ar__stage', [
      h4([Component.text('2. Consent and execute')]),
      // The state is always stated. A disabled control with no explanation is
      // what made a recorded consent look like it had withdrawn itself.
      _executionStatusBanner(state, notifier, status),
      if (preview == null)
        p(classes: 'muted', [
          Component.text(
            'No exact execution disclosure has been read. Refresh preparation to '
            'inspect what a genuine Adaptive Routing call would send.',
          ),
        ])
      else ...[
        // Four facts the owner actually needs to decide, not a technical dump.
        // The provider, endpoint, call ceiling and serialized size stay in the
        // exact disclosure below, where they belong: they are what an auditor
        // checks, not what a decision turns on.
        div(classes: 's4d-ar__facts', [
          _fact('Model', '${manifest['model'] ?? 'Not read'}'),
          _fact(
            'Questions in scope',
            '${manifest['question_count'] ?? 0}',
          ),
          _fact(
            'Maximum calls',
            '${manifest['maximum_calls'] ?? 0}',
          ),
          _fact(
            'Provider',
            '${manifest['provider'] ?? 'Not read'}',
          ),
        ]),
        details(
          // Same reason as the EGD-CS disclosure: an open `<details>` keeps its
          // state in the DOM, so it must not be re-created by a positional
          // rebuild of its siblings.
          key: const ValueKey('s4d-ar-execution-disclosure'),
          [
            summary([Component.text('Exact disclosure and manifest')]),
            pre(classes: 's4d-ar__code', [
              Component.text(
                const JsonEncoder.withIndent('  ').convert(preview),
              ),
            ]),
          ],
        ),
        p(classes: 'muted', [
          Component.text(
            'Manifest SHA-256: ${preview['manifest_sha256'] ?? 'not read'}',
          ),
        ]),
        // The consent form exists only when a *new* consent is the right next
        // action. A recorded grant is not "not ready for consent" — it is ready
        // to execute, and that control is rendered separately below.
        if (status.acceptsNewConsent) ...[
          if (state.renewalRequired) _renewalNotice(state),
        label(classes: 's4d-ar__check', [
          input(
            checked: state.consentAcknowledged,
            attributes: _attrs(
              type: 'checkbox',
              disabled: state.design.busy != null ||
                  preview['ready_for_consent'] != true ||
                  authorization != null,
              ariaLabel:
                  'I have reviewed the exact Adaptive Routing execution disclosure',
            ),
            events: events(
              onChange: (_) => notifier.setConsentAcknowledged(
                !state.consentAcknowledged,
              ),
            ),
          ),
          Component.text(
            'I have reviewed this exact disclosure and grant one owner execution '
            'consent for it.',
          ),
        ]),
        div(classes: 's4d-ar__actions', [
          button(
            attributes: _attrs(
              disabled: state.design.busy != null || preview['ready_for_consent'] != true,
            ),
            events: events(onClick: notifier.previewExecution),
            [Component.text('Re-read disclosure')],
          ),
          button(
            classes: 'primary',
            attributes: _attrs(
              disabled: state.design.busy != null ||
                  !state.consentAcknowledged ||
                  preview['ready_for_consent'] != true ||
                  authorization != null,
            ),
            events: events(onClick: notifier.grantConsent),
            [Component.text('Record execution consent')],
          ),
        ]),
        // A disabled consent control with no stated reason is a dead end. The
        // server already named why in the disclosure's own `blockers`; this
        // only explains those codes.
        if (preview['ready_for_consent'] != true)
          _consentBlocked(state.consentBlockers),
        ],
      ],
      // Executable only while the server still calls this grant AUTHORIZED. The
      // id alone is not the test: an expired or pool-mismatched grant keeps its
      // id, and offering Execute for one produces a refusal the owner cannot act
      // on.
      if (status == Stage4ExecutionStatus.consentRecorded) ...[
        div(classes: 's4d-ar__grant', [
          strong([Component.text('Owner consent recorded')]),
          if (authorization != null)
            p([Component.text('Authorization: $authorization')])
          else ...[
            // The backend holds a valid grant but this client has no handle for
            // it — the ordinary result of a reload that happened before recovery
            // ran. The permission is not withdrawn; it is simply not addressable
            // from here, and the server can hand it back.
            p(classes: 'muted', [
              Component.text(
                'This browser does not hold the handle for the recorded consent. '
                'The permission is still on file and has not been withdrawn.',
              ),
            ]),
            div(classes: 's4d-ar__actions', [
              button(
                attributes: _attrs(disabled: state.design.busy != null),
                events: events(onClick: notifier.recoverAuthorization),
                [Component.text('Recover recorded consent')],
              ),
            ]),
          ],
          if (grant?['expires_at'] case final String expiry)
            p(classes: 's4d-ar__expiry', [
              Component.text(
                'Executable until $expiry'
                '${state.authorizationSecondsRemaining == null ? '' : ' — ${_remainingLabel(state.authorizationSecondsRemaining!)} left'}'
                '. This grant is single-use: it covers one call.',
              ),
            ]),
          p(classes: 'muted', [
            Component.text(
              'No cloud call has been made by recording consent. The next control '
              'is the only one that sends the request to the provider.',
            ),
          ]),
          label(classes: 's4d-ar__check', [
            input(
              checked: state.executeAcknowledged,
              attributes: _attrs(
                type: 'checkbox',
                disabled: state.design.busy != null || authorization == null,
                ariaLabel:
                    'I approve executing the recorded Adaptive Routing consent',
              ),
              events: events(
                onChange: (_) => notifier.setExecuteAcknowledged(
                  !state.executeAcknowledged,
                ),
              ),
            ),
            Component.text(
              'I approve using this recorded consent for one genuine Adaptive '
              'Routing cloud call now.',
            ),
          ]),
          div(classes: 's4d-ar__actions', [
            button(
              classes: 'primary',
              attributes: _attrs(
                disabled: state.design.busy != null ||
                    !state.executeAcknowledged ||
                    authorization == null,
              ),
              events: events(onClick: notifier.executeCloudDesign),
              [Component.text('Execute Adaptive Routing design')],
            ),
          ]),
        ]),
      ],
      if (state.executionResult != null)
        _executionResult(state.executionResult!),
    ]);
  }

  Component _executionResult(Map<String, dynamic> result) {
    final transition = (result['transition_design'] as Map?) ?? const {};
    return div(classes: 's4d-ar__result', [
      strong([Component.text('Execution readback')]),
      _fact('Validation', '${transition['validation'] ?? 'Not recorded'}'),
      _fact(
        'Design digest',
        '${transition['design_digest'] ?? 'Not recorded'}',
      ),
      _fact(
        'Persisted candidates',
        '${(result['persisted_candidate_ids'] as List?)?.length ?? 0}',
      ),
      details([
        summary([Component.text('Full execution readback')]),
        pre(classes: 's4d-ar__code', [
          Component.text(const JsonEncoder.withIndent('  ').convert(result)),
        ]),
      ]),
    ]);
  }

  /// The authorization state, stated in the owner's words.
  ///
  /// Every branch names what the state means, what it affects and the one act
  /// available. Nothing is inferred from a disabled control: the tone and the
  /// copy both come from the server's own `consent_state`, so "a consent was
  /// recorded" and "a call is running" can never render identically again.
  Component _executionStatusBanner(
    Stage4AdaptiveRoutingState state,
    Stage4AdaptiveRoutingNotifier notifier,
    Stage4ExecutionStatus status,
  ) {
    final (tone, detail) = switch (status) {
      Stage4ExecutionStatus.consentRequired => (
        'held',
        'No consent has been recorded for this exact pool. Nothing is running, '
            'and nothing has been sent to the provider.',
      ),
      Stage4ExecutionStatus.consentRecorded => (
        'ready',
        'A consent for this exact manifest is recorded and has not been used. '
            'Recording it sent nothing; the execute control is the only one that '
            'does.',
      ),
      Stage4ExecutionStatus.processing => (
        'running',
        'A consented call is within its own timeout. Wait for it to finish — a '
            'second dispatch is refused while this one may be on the wire.',
      ),
      Stage4ExecutionStatus.completed => (
        'done',
        'A usable design is recorded for this pool. Review and adopt it below; '
            'generating again would repeat unchanged work.',
      ),
      Stage4ExecutionStatus.failed => (
        'held',
        'The last call completed and produced nothing usable, so no design was '
            'recorded. The consent that authorised it is spent, and a retry '
            'needs its own permission.',
      ),
      Stage4ExecutionStatus.reconciliationRequired => (
        'held',
        'The last call was spent and no answer was recorded before its timeout. '
            'It must be reconciled before another dispatch is authorised — '
            're-dispatching could pay twice for work that already happened.',
      ),
      Stage4ExecutionStatus.expired => (
        'held',
        'The recorded consent was not used within its one-hour window. Nothing '
            'was sent, so nothing was lost, and recorded designs are unaffected.',
      ),
      Stage4ExecutionStatus.outdated => (
        'held',
        'The recorded consent no longer describes this pool, prompt or research '
            'context, so it cannot authorise this call.',
      ),
    };
    return div(classes: 's4d-ar__status s4d-ar__status--$tone', [
      strong([Component.text(status.label)]),
      p([Component.text(detail)]),
      if (state.renewalReason case final String reason)
        p(classes: 'muted', [Component.text('Server reason: $reason')]),
      if (status == Stage4ExecutionStatus.reconciliationRequired)
        div(classes: 's4d-ar__actions', [
          button(
            attributes: _attrs(disabled: state.design.busy != null),
            // Re-reads the execution disclosure only — the one source that
            // answers "what is the state of this dispatch now?". The whole
            // section used to be reloaded for it, which also discarded the
            // review queue the owner was working through.
            events: events(onClick: notifier.recheckExecution),
            [Component.text('Re-check execution state')],
          ),
        ]),
    ]);
  }

  /// Why the previous grant cannot be reused, in the shared refusal catalogue's
  /// own words. The code comes from the server; only the sentence is local.
  Component _renewalNotice(Stage4AdaptiveRoutingState state) {
    final reason = state.renewalReason;
    final copy = reason == null ? null : explainReadinessBlocker(reason);
    return div(classes: 's4d-ar__blockers', [
      strong([Component.text('A fresh consent is required')]),
      p([
        Component.text(
          copy?.title ??
              'The previous consent cannot be reused for this call, so a new '
                  'decision is required.',
        ),
      ]),
      if (copy != null) p([Component.text(copy.nextStep)]),
    ]);
  }

  /// A coarse, honest remainder. It is not a countdown: the panel does not poll,
  /// so a second-precision number would be stale the moment it rendered.
  static String _remainingLabel(int seconds) {
    if (seconds <= 0) return 'less than a minute';
    final minutes = seconds ~/ 60;
    if (minutes <= 0) return 'under a minute';
    if (minutes == 1) return 'about 1 minute';
    return 'about $minutes minutes';
  }

  /// Why consent is not available, in the owner's words.
  ///
  /// The codes are the execution disclosure's own `blockers`; the sentences come
  /// from the shared refusal catalogue, so a code this build cannot explain is
  /// shown verbatim and marked as unexplained instead of being given a cause it
  /// does not have. When the server refuses without naming a code, the notice
  /// says only what the server said — it does not guess a reason.
  Component _consentBlocked(List<String> codes) => div(
    classes: 's4d-ar__blockers',
    attributes: const {'role': 'status'},
    [
      strong([Component.text('Consent is not available yet')]),
      if (codes.isEmpty)
        p([
          Component.text(
            'The server has not marked this execution ready for consent and '
            'named no reason. Re-read the disclosure; if it stays refused, the '
            'refusal must be resolved before consent can be recorded.',
          ),
        ])
      else
        for (final copy in [for (final code in codes) explainReadinessBlocker(code)])
          p([
            Component.text(copy.title),
            Component.text(' — '),
            Component.text(copy.nextStep),
          ]),
    ],
  );

  Component _review(
    Stage4AdaptiveRoutingState state,
    Stage4AdaptiveRoutingNotifier notifier,
  ) {
    final rows = state.reviewCandidates;
    return div(key: const ValueKey('s4d-ar-review'), classes: 's4d-ar__stage', [
      h4([Component.text('3. Review routing dispositions')]),
      p(classes: 'muted', [
        Component.text(
          'One current owner disposition is required for every confirmed question: '
          'an adopted conditional rule or a confirmed independent applicability. '
          'No disposition is inferred from a model proposal.',
        ),
      ]),
      if (rows.isEmpty)
        p(classes: 'muted', [
          Component.text(
            state.sourceErrors.containsKey('candidates')
                ? 'The review queue could not be read.'
                : 'No candidate is awaiting a decision.',
          ),
        ])
      else ...[
        // One click per batch act. Each row is still an individual owner
        // decision with its own receipt — this only removes the need to click,
        // wait, click, wait. Both controls are always present so the list shape
        // never changes as rows are consumed; each disables itself once there is
        // nothing left for it to do.
        //
        // They are separate buttons rather than one "do everything" control
        // because reviewing a proposal and confirming an independent question
        // are different owner acts with different consequences: the first opens
        // a conditional rule for adoption, the second records that a question
        // stands alone and is not routed.
        div(classes: 's4d-ar__actions', [
          button(
            attributes: _attrs(
              disabled:
                  state.design.busy != null || state.pendingProposalCount < 2,
            ),
            events: events(onClick: notifier.reviewAllProposals),
            [
              Component.text(
                state.pendingProposalCount > 1
                    ? 'Open all ${state.pendingProposalCount} proposals for review'
                    : 'Open all proposals for review',
              ),
            ],
          ),
          button(
            attributes: _attrs(
              disabled:
                  state.design.busy != null ||
                  state.pendingIndependentCount < 2,
            ),
            events: events(onClick: notifier.confirmAllIndependent),
            [
              Component.text(
                state.pendingIndependentCount > 1
                    ? 'Confirm all ${state.pendingIndependentCount} independent questions'
                    : 'Confirm all independent questions',
              ),
            ],
          ),
        ]),
        div(classes: 's4d-ar__candidates', [
          for (final row in rows) _candidate(row, state, notifier),
        ]),
      ],
      h4([Component.text('Recorded adaptive designs')]),
      // CP-F04: a supporting-details failure is not a completion failure. The
      // cards are the supporting evidence; the whole-pool policy is the
      // authority. Losing the former says so and stops there, because the
      // completion verdict above was derived from a read that did succeed.
      if (state.sourceErrors['designs'] != null)
        div(classes: 's4d-ar__notice', [
          strong([
            Component.text('Adaptive design details temporarily unavailable.'),
          ]),
          span([
            Component.text(
              'The current routing policy remains independently verified.',
            ),
          ]),
        ]),
      AdaptiveDesignCards(
        // Keyed so the whole card list survives a shift in the siblings above
        // it. The groups inside are keyed too; this is the outer guard.
        key: const ValueKey('s4d-ar-design-cards'),
        designs: state.designs,
        note: null,
        onConfirmIndependent: (design) {
          // The composer stores the candidate row UUID under this key, which is
          // the identifier `confirm-independent` is typed for.
          final id = design.provenance['candidate_id'];
          if (id is String && id.trim().isNotEmpty) {
            notifier.confirmIndependentCandidate(id.trim());
          }
        },
      ),
    ]);
  }

  Component _candidate(
    Map<String, dynamic> row,
    Stage4AdaptiveRoutingState state,
    Stage4AdaptiveRoutingNotifier notifier,
  ) {
    // Two identifiers, two jobs. The row UUID addresses the record in every
    // lifecycle call; the logical candidate label is what the owner reads and
    // is not addressable.
    final rowId = stage4CandidateRowId(row);
    final label = '${row['candidate_id'] ?? ''}'.trim();
    final action = stage4RoutingCandidateAction(
      row,
      confirmedIndependent: state.confirmedIndependentCandidates,
    );
    final busy = state.busyCandidates.contains(rowId);
    // Keyed by the row UUID. Without a key the rows are matched by position, so
    // a row leaving the queue re-labels and rebuilds every row below it — which
    // is the churn that made the list appear to reset. A stable key lets the
    // renderer move the surviving rows instead of recreating them.
    return div(key: ValueKey('s4d-ar-row-$rowId'), classes: 's4d-ar__candidate', [
      div(classes: 's4d-ar__candidate-head', [
        strong([Component.text('${row['question_id'] ?? 'Unknown question'}')]),
        _badge('${row['status'] ?? 'UNKNOWN'}', _statusTone('${row['status']}')),
      ]),
      div(classes: 's4d-ar__facts', [
        _fact('Candidate', label.isNotEmpty ? label : rowId),
        _fact('Decision', '${row['decision'] ?? 'Not recorded'}'),
        _fact('Semantic state', '${row['semantic_state'] ?? 'Not recorded'}'),
        if (row['abstention_code'] != null)
          _fact('Abstention', '${row['abstention_code']}'),
      ]),
      // A row with no `id` cannot be addressed by any lifecycle route, so no
      // control is offered. This is the only case in which an action is
      // withheld for a reason other than the row's own status.
      if (action.isNotEmpty && rowId.isNotEmpty)
        div(classes: 's4d-ar__actions', [
          button(
            // Keyed by the row UUID so the control is addressable in tests and
            // cannot be confused with a sibling row's control.
            key: ValueKey('s4d-ar-action-$rowId'),
            classes: action == 'review' ? '' : 'primary',
            // Only *this* row's own decision disables its control. The previous
            // condition also included the area-wide busy flag, so starting one
            // row greyed out every other row and a second click was impossible
            // until the first request and its read had both finished. Rows are
            // independent owner decisions; the queue serialises them in the
            // notifier, so the interface does not have to.
            attributes: _attrs(disabled: busy),
            events: events(
              onClick: switch (action) {
                'review' => () => notifier.reviewCandidate(rowId),
                'adopt' => () => notifier.adoptCandidate(rowId),
                _ => () => notifier.confirmIndependentCandidate(rowId),
              },
            ),
            [
              Component.text(
                busy
                    ? 'Saving…'
                    : switch (action) {
                        'review' => 'Open for review',
                        'adopt' => 'Adopt routing rule',
                        _ => 'Confirm independent question',
                      },
              ),
            ],
          ),
        ]),
    ]);
  }

  /// CP11/CP12: the five adaptive patterns, stated from backend evidence only.
  ///
  /// Two different facts are kept apart on purpose:
  /// - **Supported capability** — the routing engine accepts this pattern kind
  ///   for any questionnaire (SCREEN_OUT / EARLY_COMPLETE / NORMAL_COMPLETE
  ///   terminals, conditional transitions). That is a property of the runtime,
  ///   not of this assessment.
  /// - **This questionnaire's evidence** — applied conditional dispositions
  ///   come from the design cards the backend rendered; terminal patterns
  ///   (screen-out, early completion) exist here only when an adopted
  ///   execution policy names them. Nothing is inferred from question wording
  ///   and no pattern is presented as required.
  /// Approved pattern presentation (2026-12-09 review). Two rules govern it:
  ///
  /// 1. **Prepared is never adopted.** A terminal kind present in the prepared
  ///    manifest is shown as "Prepared — not adopted" until the authoritative
  ///    adoption verdict (`adopted_terminal_policy_kinds` from the execution
  ///    contract's adoption ledger) names it adopted.
  /// 2. **Branching and skip are derived, not inferred.** The authoritative
  ///    pattern contract (`adaptive_pattern_status.dart`, functional track)
  ///    now exposes structured transition evidence on the design cards:
  ///    P02 counts branch points — a prerequisite question whose *distinct*
  ///    conditions reach different downstream questions, whether those
  ///    conditions are direct answer options or governed derived
  ///    applicability facts — P03 counts applied exclusion gates, and the two
  ///    are reported separately.
  ///
  /// Every status string comes from `deriveAdaptivePatternStatus`; this panel
  /// composes nothing.
  Component _patternStatus(
    Stage4AdaptiveRoutingState state,
    Map<String, dynamic>? prepared,
  ) {
    final status = deriveAdaptivePatternStatus(
      designs: state.designs,
      executionContract: state.executionContract,
      preparedPolicy: prepared,
      wholePoolReady: state.wholePoolReady,
      contractReadFailed: state.sourceErrors.containsKey('contract'),
    );
    // Row composition lives in AdaptivePatternStatusRows so that a render test
    // drives the same path the UI uses. The tone is chosen from the derived
    // semantic state, never from the description text.
    return AdaptivePatternStatusRows(status: status);
  }

  /// Read-only disclosure of the Adaptive Routing recovery the backend already
  /// recorded. It never dispatches, never retries and never claims completion:
  /// the payload is classified by `deriveAdaptiveRecovery`, which reads only the
  /// `confirmed-pool-input` fields the client already holds.
  Component _recovery(Stage4AdaptiveRoutingState state) {
    final view = deriveAdaptiveRecovery(
      state.poolInput,
      loading: state.loading,
    );
    if (!view.isDisclosure) {
      // "Not required" and "not evaluated" are ordinary states. Rendering them
      // as a section would imply a problem where the backend reports none.
      return div(key: const ValueKey('s4d-ar-recovery-gate'), classes: 's4d-ar__stage', [
        p(classes: 'muted', [
          Component.text(
            view.state == AdaptiveRecoveryState.notRequired
                ? 'Adaptive Routing recovery: not required — ${view.description}'
                : view.state == AdaptiveRecoveryState.loading
                ? view.description
                : 'Adaptive Routing recovery: ${view.description}',
          ),
        ]),
      ]);
    }
    // Disclosure composition lives in AdaptiveRecoveryDisclosure so that a
    // render test drives the same path the UI uses.
    return AdaptiveRecoveryDisclosure(view: view);
  }

  /// Section 3 — the EGD-CS execution policy.
  ///
  /// Simplified to one ordered chain with one control per step:
  /// review the exact catalogue → prepare the exact manifest → adopt it. The
  /// pattern rows above state the evidence; they are not a fourth act.
  ///
  /// Every control here reads **this section's** busy flag, so a routing
  /// decision in Section 2 cannot disable the policy chain and vice versa.
  Component _egdPolicy(
    Stage4AdaptiveRoutingState state,
    Stage4AdaptiveRoutingNotifier notifier,
  ) {
    final draft = state.policyDraft;
    final prepared = state.preparedPolicy;
    final policy = (draft?['policy'] as Map?) ?? const {};
    // An owner action in this section, not a read. A read of the policy and
    // contract cannot change the draft, so it must not disable a decision the
    // owner is making about that draft.
    final busy = state.policy.busy != null;
    return div(key: const ValueKey('s4d-ar-policy'), classes: 's4d-ar__stage', [
      // The reference states the adopted verdict as a single blue line and lets
      // the pattern rows carry the detail. The heading that used to sit here
      // repeated the section eyebrow directly above it.
      if (state.policyAdopted)
        p(classes: 'info-copy', [
          Component.text('Execution policy adopted'),
        ]),
      _patternStatus(state, prepared),
      p(classes: 'muted', [
        Component.text(
          state.wholePoolReady
              ? 'This scientific review is separate from routing adoption. '
                    'Review the exact catalogue, prepare the exact manifest, '
                    'then adopt it — three separate owner acts.'
              : 'This scientific review is separate from routing adoption. It is '
                    'shown only when the whole confirmed pool has one current '
                    'disposition per question.',
        ),
      ]),
      div(classes: 's4d-ar__actions', [
        button(
          classes: draft == null ? 'primary' : '',
          attributes: _attrs(disabled: !state.wholePoolReady || busy),
          events: events(onClick: notifier.previewPolicy),
          [
            Component.text(
              draft == null
                  ? 'Review exact evidence catalogue'
                  : 'Re-read exact evidence catalogue',
            ),
          ],
        ),
        // Reading the policy and the contract is a plain refresh. It used to be
        // possible only by leaving the stage, which discarded the prepared
        // manifest with it.
        button(
          attributes: _attrs(disabled: busy),
          events: events(onClick: notifier.refreshPolicy),
          [Component.text('Refresh policy state')],
        ),
      ]),
      if (draft != null) ...[
        div(classes: 's4d-ar__facts', [
          _fact('Questions', '${draft['question_count'] ?? 0}'),
          _fact('Requirements', '${draft['requirement_count'] ?? 0}'),
          _fact('Catalogue', '${policy['catalogue_id'] ?? 'Not recorded'}'),
          _fact('Manifest digest', '${draft['manifest_digest'] ?? 'Not recorded'}'),
        ]),
        details(
          // Keyed: `open` is browser-held DOM state, not a value this build
          // writes. A re-created `<details>` therefore comes back collapsed, so
          // this element must survive every rebuild. Without the key it is
          // matched by position, and the blocks above it (the adopted notice,
          // the pattern rows) change length as the workflow advances.
          key: const ValueKey('s4d-ar-policy-disclosure'),
          [
            summary([Component.text('Exact EGD-CS policy')]),
            pre(classes: 's4d-ar__code', [
              Component.text(const JsonEncoder.withIndent('  ').convert(draft)),
            ]),
          ],
        ),
        label(classes: 's4d-ar__check', [
          input(
            checked: state.policyAcknowledged,
            attributes: _attrs(
              type: 'checkbox',
              disabled: busy,
              ariaLabel:
                  'I have reviewed the exact EGD-CS evidence catalogue',
            ),
            events: events(
              onChange: (_) => notifier.setPolicyAcknowledged(
                !state.policyAcknowledged,
              ),
            ),
          ),
          Component.text(
            'I have reviewed the exact mappings and item obligations for this policy.',
          ),
        ]),
        if (prepared == null)
          div(classes: 's4d-ar__actions', [
            button(
              classes: 'primary',
              attributes: _attrs(
                disabled: !state.policyAcknowledged || busy,
              ),
              events: events(onClick: notifier.preparePolicy),
              [Component.text('Prepare execution policy')],
            ),
          ]),
      ],
      if (prepared != null) ...[
        div(classes: 's4d-ar__grant', [
          strong([Component.text('Prepared policy manifest')]),
          p([
            Component.text('SHA-256: ${prepared['manifest_sha256'] ?? 'not recorded'}'),
          ]),
          p(classes: 'muted', [
            Component.text(
              'Adoption is a separate explicit scientific approval. It does not '
              'authorize fielding and does not change a published release.',
            ),
          ]),
          button(
            classes: 'primary',
            attributes: _attrs(
              disabled: !state.policyAcknowledged || busy,
            ),
            events: events(onClick: notifier.adoptPolicy),
            [Component.text('Adopt execution policy')],
          ),
        ]),
      ],
    ]);
  }

  Component _contract(Stage4AdaptiveRoutingState state) {
    final contract = state.executionContract;
    // Contract scope only: the EGD-CS adoption requirements decide Section 3
    // completion, and preparation or execution requirements do not.
    final blockers = state.contractBlockers;
    final contractError = state.sourceErrors['contract'];
    final adoptedPolicyStale =
        contractError != null &&
        contractError.contains('AR_EGD_ADOPTED_POLICY_BINDING_INVALID');
    return div(key: const ValueKey('s4d-ar-contract'), classes: 's4d-ar__stage', [
      h4([Component.text('5. Stage 5 execution contract')]),
      // A stale adopted manifest is the one contract refusal the owner can act
      // on themselves: the draft derivation does not depend on the adopted
      // event, so "Prepare execution policy" re-derives for the current pool
      // and adoption rebinds it. Without this notice the refusal reads as a
      // dead end and every rerun click appears to do nothing.
      if (adoptedPolicyStale)
        div(classes: 's4d-ar__gate', [
          strong([Component.text('Re-adoption required')]),
          p([
            Component.text(
              'The adopted execution policy is bound to an older confirmed-pool '
              'context, so the server refuses every rerun until it is re-adopted. '
              'Use "Prepare execution policy" in the EGD policy section to derive '
              'the policy for the current pool, review it, then use "Adopt '
              'execution policy". Nothing is downgraded or bypassed by this.',
            ),
          ]),
        ]),
      if (contract == null)
        p(classes: 'muted', [
          Component.text(
            adoptedPolicyStale
                ? 'The execution contract read was refused by the server (see the notice above).'
                : 'The execution contract has not been read.',
          ),
        ])
      else ...[
        div(classes: 'facts', [
          _fact(
            'Execution mode',
            '${contract['future_compilation_mode'] ?? 'Not recorded'}',
          ),
          _fact(
            'Policy adopted',
            contract['ready_set_policy_adopted'] == true ? 'Yes' : 'No',
          ),
          _fact(
            'Confirmed questions',
            '${contract['confirmed_question_count'] ?? 0}',
          ),
          // The contract reports this itself, so it is a read value rather
          // than the constant the reference fixture printed.
          _fact(
            'Cloud execution required',
            contract['cloud_execution_required'] == null
                ? 'Not recorded'
                : contract['cloud_execution_required'] == true
                ? 'Yes'
                : 'No',
          ),
        ]),
        if (blockers.isEmpty)
          p(classes: 'hint', [
            Component.text(
              'No execution-contract blocker is reported by the server. '
              'Publication and respondent authorization remain separate '
              'operations.',
            ),
          ])
        else
          _blockers(blockers),
      ],
    ]);
  }

  Component _blockers(List<Map<String, dynamic>> blockers) => div(
    classes: 's4d-ar__blockers',
    attributes: const {'role': 'status'},
    [
      strong([Component.text('Server-reported requirements')]),
      for (final row in blockers)
        p([
          Component.text(
            row['reason'] is String
                ? '${row['reason']}'
                : '${row['reason'] ?? 'Unnamed requirement'}',
          ),
          if (row['question_id'] != null)
            Component.text(' — question ${row['question_id']}'),
          if (row['available'] != null)
            Component.text(' (available: ${row['available']})'),
        ]),
    ],
  );

  Component _fact(String label, String value) => div(classes: 's4d-ar__fact', [
    span([Component.text(label)]),
    strong([Component.text(value.isEmpty ? 'Not recorded' : value)]),
  ]);

  /// How the current results are composed, from the design cards only.
  ///
  /// The two counts are properties of what the backend recorded: an
  /// independent applicability verdict, or a conditional rule. Nothing is
  /// inferred, and an empty card list renders nothing rather than zeroes that
  /// would read as a measured result.
  List<Component> _reuseCounts(Stage4AdaptiveRoutingState state) {
    if (state.designs.isEmpty) return const [];
    final independent = state.designs.where((d) => d.independent).length;
    final conditional = state.designs.length - independent;
    return [
      div(classes: 'metrics two s4d-ar__metrics', [
        _metric('Independent questions', '$independent'),
        _metric('Conditional follow-ups', '$conditional'),
      ]),
    ];
  }

  Component _metric(String label, String value) => div(
    classes: 'metric s4d-ar__metric',
    [
      span([Component.text(label)]),
      strong([Component.text(value)]),
    ],
  );

  /// The badge tone for a section status.
  ///
  /// Completed is blue (`--done`) because that is the SiteWise completion
  /// colour; Failed is red; everything else uses the existing amber "held"
  /// tone, so the vocabulary keeps one visual hierarchy rather than one colour
  /// per state.
  String _indicatorTone(Stage4SectionIndicator indicator) =>
      switch (indicator.status) {
        Stage4SectionStatus.completed => 'done',
        Stage4SectionStatus.failed => 'fail',
        _ => 'held',
      };

  Component _badge(String label, String tone, {String? icon}) => span(
    classes: 's4d-ar__badge s4d-ar__badge--$tone',
    [
      if (icon != null) Icon(icon, size: 'sm', filled: tone == 'done'),
      Component.text(label),
    ],
  );

  String _statusTone(String status) => switch (status) {
    'ADOPTED' => 'ok',
    'UNDER_REVIEW' => 'info',
    _ => 'held',
  };

  String _sourceLabel(String key) => switch (key) {
    'pool' => 'Confirmed pool',
    'consent' => 'Execution disclosure',
    'candidates' => 'Review queue',
    'designs' => 'Adaptive designs',
    'policy' => 'Whole-pool policy',
    'contract' => 'Execution contract',
    'draft' => 'EGD-CS draft',
    _ => key,
  };

  Map<String, String> _attrs({
    String type = 'button',
    bool disabled = false,
    String? ariaLabel,
  }) => {
    'type': type,
    if (disabled) 'disabled': 'true',
    ...?ariaLabel == null ? null : {'aria-label': ariaLabel},
  };
}
