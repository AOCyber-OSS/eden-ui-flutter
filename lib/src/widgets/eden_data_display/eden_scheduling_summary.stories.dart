// Co-located stories for [EdenSchedulingSummary] — `component_id:
// summary/scheduling`.
//
// FIXTURE 10 IS THE SOURCE, with one stated exception. From eden-biz
// `origin/main` at `go/internal/agentintent/testdata/`:
//
//   populated  -> 10-get_scheduling_summary-summary.json, verbatim: 62 total,
//                 61 upcoming, 1 completed, 0 cancelled, 5000 revenue, and
//                 `view_upcoming` granted
//   read-only  -> 10, with `intent.actions` emptied
//   narrow     -> 10 at 390, where the five tiles fall into two columns
//   empty-book -> SYNTHETIC; see below
//
// EXCEPTION, `empty-book`. eden-biz records one summary, of a book with
// sixty-two appointments in it. An EMPTY book is the same tool giving the
// other answer, and it is the aggregate a renderer is most likely to get
// wrong: five zeros that a careless card draws as nothing at all. This story
// is that answer with every figure painted (`0`, `USD 0.00`), so the empty
// answer has a baseline even though no recording produces it.
//
// THE FIGURES ARE THE FIXTURE'S. 62 = 1 + 0 + 61 happens to add up in the
// recording; nothing in the card depends on that, and the unit test covers a
// payload that does not.
//
// EVERY STORY STATES A CURRENCY AND THE CALLER'S WORDS. The widget has no
// default for either: the revenue carries no currency (eden-biz#860) and the
// card holds no string. `USD` is the fixture principal's seed company, not a
// guess the component made; the captions are this story's own, as a
// consumer's would be.
//
// INPUT MODALITY IS LEFT AT THE DEFAULT, deliberately, and the default is the
// strict one: touch, so `expectUiSane` holds the one tappable tile to 48dp.
library;

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import 'agent_intent_data.dart';
import 'eden_scheduling_summary.dart';

/// FIXTURE 10's `intent.data`, verbatim.
const EdenSchedulingSummaryData kFixtureSchedulingSummary =
    EdenSchedulingSummaryData(
      totalAppointments: 62,
      completedCount: 1,
      cancelledCount: 0,
      upcomingCount: 61,
      totalRevenueCents: 5000,
    );

/// SYNTHETIC — see the header. An empty book: every figure zero.
const EdenSchedulingSummaryData kFixtureSchedulingSummaryEmpty =
    EdenSchedulingSummaryData(
      totalAppointments: 0,
      completedCount: 0,
      cancelledCount: 0,
      upcomingCount: 0,
      totalRevenueCents: 0,
    );

/// FIXTURE 10's `intent.actions`, verbatim.
const List<EdenIntentAction> kFixtureSchedulingSummaryActions =
    <EdenIntentAction>[
      EdenIntentAction(
        id: 'view_upcoming',
        toolId: 'list_upcoming_appointments',
      ),
    ];

/// The story's own captions, as a consumer would supply theirs.
const EdenSchedulingSummaryLabels kFixtureSchedulingSummaryLabels =
    EdenSchedulingSummaryLabels(
      total: 'Total',
      upcoming: 'Upcoming',
      completed: 'Completed',
      cancelled: 'Cancelled',
      revenue: 'Revenue',
    );

final List<EdenStory> edenSchedulingSummaryStories = <EdenStory>[
  /// FIXTURE 10. The ordinary answer, `view_upcoming` granted: the upcoming
  /// tile is the one control, marked by its chevron.
  EdenStory(
    id: 'summary-scheduling/populated',
    component: 'summary-scheduling',
    name: 'Populated',
    icon: Icons.insights_outlined,
    knobs: const [],
    build: (BuildContext context, _) => const EdenSchedulingSummary(
      data: kFixtureSchedulingSummary,
      labels: kFixtureSchedulingSummaryLabels,
      currencyCode: 'USD',
      actions: kFixtureSchedulingSummaryActions,
      // A callback IS supplied: a granted action with no callback renders no
      // control.
      onAction: _noop,
    ),
  ),

  /// FIXTURE 10 WITH `intent.actions` EMPTIED — the withheld case.
  ///
  /// The same five figures with no chevron and no press behaviour. The
  /// callback IS supplied: the summary is read-only because the payload
  /// granted nothing. The diff against `populated` is the entire visual
  /// record of "the payload decides".
  EdenStory(
    id: 'summary-scheduling/read-only',
    component: 'summary-scheduling',
    name: 'Read only',
    icon: Icons.lock_outline,
    knobs: const [],
    build: (BuildContext context, _) => const EdenSchedulingSummary(
      data: kFixtureSchedulingSummary,
      labels: kFixtureSchedulingSummaryLabels,
      currencyCode: 'USD',
      onAction: _noop,
    ),
  ),

  /// SYNTHETIC. An empty book: five zeros, every one painted.
  EdenStory(
    id: 'summary-scheduling/empty-book',
    component: 'summary-scheduling',
    name: 'Empty book',
    icon: Icons.event_busy_outlined,
    knobs: const [],
    build: (BuildContext context, _) => const EdenSchedulingSummary(
      data: kFixtureSchedulingSummaryEmpty,
      labels: kFixtureSchedulingSummaryLabels,
      currencyCode: 'USD',
      actions: kFixtureSchedulingSummaryActions,
      onAction: _noop,
    ),
  ),

  /// FIXTURE 10 at 390 — the companion-app width.
  ///
  /// Five tiles in two columns, the fifth alone on the last row. At the
  /// default 1280 all five share one row, so a tile that overflowed or a
  /// wrap that broke would render identically to correct behaviour there.
  EdenStory(
    id: 'summary-scheduling/narrow',
    component: 'summary-scheduling',
    name: 'Narrow',
    icon: Icons.smartphone_outlined,
    knobs: const [],
    viewportWidth: 390,
    build: (BuildContext context, _) => const EdenSchedulingSummary(
      data: kFixtureSchedulingSummary,
      labels: kFixtureSchedulingSummaryLabels,
      currencyCode: 'USD',
      actions: kFixtureSchedulingSummaryActions,
      onAction: _noop,
    ),
  ),
];

/// A story is a render, not an interaction harness; the callback exists so
/// the granted state renders its control.
void _noop(EdenIntentAction action) {}
