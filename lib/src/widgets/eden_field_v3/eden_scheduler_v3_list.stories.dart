// Co-located stories for the opt-in Eden UI v3 scheduler LIST view --
// `component_id: scheduler-v3-list` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The list has no data of its own, so each story is the
// fixture's three days (eden_scheduler_v3_story_data.dart) under a theme that
// carries `EdenSchedulerV3Style` (the opt-in): yesterday's quote, today's four
// jobs and an unassigned call, tomorrow's blocked boiler install and an
// all-day inspection. Every status tone the fixture uses is on the page
// (completed, in progress, scheduled, pending, blocked) and one event has none.
// The words are this fixture's, in English, because the view owns none.
//
//   scheduler-v3-list/phone  at 390, a phone: rows are 48 tall at least
//   scheduler-v3-list/wide   at 1024, a desk dispatcher's width
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot.
//
// INPUT MODALITY. The phone is TOUCH (48dp and 44pt floors) and the wide story
// POINTER (WCAG 2.5.8, 24 square). Each wires a no-op `onEventTap` so that a
// row is the button it is in an app, and the oracle holds it to the floor; the
// tap path itself is eden_scheduler_v3_list_mobile_test.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The four baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../scheduler/scheduler_list_view.dart';
import 'eden_scheduler_v3_story_data.dart';
import 'eden_scheduler_v3_style.dart';

/// The `scheduler-v3-list` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenSchedulerV3ListStories = <EdenStory>[
  /// The list on a phone.
  EdenStory(
    id: 'scheduler-v3-list/phone',
    component: 'scheduler-v3-list',
    name: 'List view at 390',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _ListBoard(height: 760),
  ),

  /// The list at a desk dispatcher's width.
  EdenStory(
    id: 'scheduler-v3-list/wide',
    component: 'scheduler-v3-list',
    name: 'List view at 1024',
    icon: Icons.view_list_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 1024,
    build: (BuildContext context, _) => const _ListBoard(height: 640),
  ),
];

/// The list under the v3 theme, on the page background.
class _ListBoard extends StatelessWidget {
  const _ListBoard({required this.height});

  /// The height the list is given.
  final double height;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EdenSchedulerV3Style.attachTo(Theme.of(context)),
      child: Builder(
        builder: (BuildContext context) => ColoredBox(
          color: context.edenBrandTokens.bg,
          child: SizedBox(
            height: height,
            child: EdenSchedulerListView(
              focusedDate: kEdenV3StoryToday,
              events: edenV3StoryEvents(allDay: true),
              clock: () => kEdenV3StoryToday,
              onEventTap: (_) {},
            ),
          ),
        ),
      ),
    );
  }
}
