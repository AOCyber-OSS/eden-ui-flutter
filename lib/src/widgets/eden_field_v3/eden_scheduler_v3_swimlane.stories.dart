// Co-located stories for the opt-in Eden UI v3 scheduler SWIMLANE view --
// `component_id: scheduler-v3-swimlane` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The swimlane has no data of its own, so each story is
// the fixture's trucks and days (eden_scheduler_v3_story_data.dart) under a
// theme that carries `EdenSchedulerV3Style` (the opt-in). The library's
// swimlane is resources as COLUMNS and dates as ROWS, so a story is a board of
// trucks across and days down, today's row in the neutral fill. The words are
// this fixture's, in English, because the view owns none besides "Date", the
// dated row labels and the two fallback messages.
//
//   scheduler-v3-swimlane/week      the week the fixture works: lane blocks on
//                                   three trucks (Truck 3's quote visit takes its
//                                   truck's lane), a maintenance window on Truck 3
//                                   and a blocked day on Truck 2
//   scheduler-v3-swimlane/busy      today holds five jobs on Truck 1: the row
//                                   grows to hold them, nothing overflows
//   scheduler-v3-swimlane/fallback  800 wide, under the view's 1200 minimum: the
//                                   width message and its one gold action
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot.
//
// INPUT MODALITY. The swimlane is a desk dispatcher's view (it refuses to draw
// under 1200), so all three are POINTER (WCAG 2.5.8, 24 square): the headers
// are 48 tall, a block is 28.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The six baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../scheduler/scheduler_controller.dart';
import '../scheduler/scheduler_models.dart';
import '../scheduler/scheduler_swimlane_view.dart';
import 'eden_scheduler_v3_story_data.dart';
import 'eden_scheduler_v3_style.dart';

/// The `scheduler-v3-swimlane` state fixtures. Registered by
/// tool/gen_stories.dart. Never hand-edit
/// lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenSchedulerV3SwimlaneStories = <EdenStory>[
  /// The week the fixture works.
  EdenStory(
    id: 'scheduler-v3-swimlane/week',
    component: 'scheduler-v3-swimlane',
    name: 'Swimlane, the fixture week, at 1280',
    icon: Icons.view_week_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 1280,
    build: (BuildContext context, _) => const _SwimlaneBoard(busy: false),
  ),

  /// A day too full for one row's minimum.
  EdenStory(
    id: 'scheduler-v3-swimlane/busy',
    component: 'scheduler-v3-swimlane',
    name: 'Swimlane, a busy day, at 1280',
    icon: Icons.view_agenda_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 1280,
    build: (BuildContext context, _) => const _SwimlaneBoard(busy: true),
  ),

  /// Under the view's minimum width.
  EdenStory(
    id: 'scheduler-v3-swimlane/fallback',
    component: 'scheduler-v3-swimlane',
    name: 'Swimlane under 1200, the width message',
    icon: Icons.swap_horiz,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 800,
    build: (BuildContext context, _) =>
        const _SwimlaneBoard(busy: false, height: 360),
  ),
];

/// The swimlane under the v3 theme, on the page background.
class _SwimlaneBoard extends StatefulWidget {
  const _SwimlaneBoard({required this.busy, this.height = 640});

  /// Whether today holds five jobs on Truck 1.
  final bool busy;

  /// The height the swimlane is given.
  final double height;

  @override
  State<_SwimlaneBoard> createState() => _SwimlaneBoardState();
}

class _SwimlaneBoardState extends State<_SwimlaneBoard> {
  final EdenSchedulerController _controller = EdenSchedulerController(
    initialView: EdenSchedulerView.swimlane,
    initialDate: kEdenV3StoryToday,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<EdenSchedulerEvent> _events() => <EdenSchedulerEvent>[
    ...edenV3StoryEvents(),
    if (widget.busy)
      for (int i = 0; i < 4; i++)
        EdenSchedulerEvent(
          id: 'extra$i',
          title: <String>[
            'Water softener',
            'Gas line test',
            'Sump pump swap',
            'Hose bib repair',
          ][i],
          start: edenV3StoryAt(16, 13 + i),
          end: edenV3StoryAt(16, 14 + i),
          color: kEdenFieldLanePalette[0],
          resourceIds: const <String>['truck-1'],
        ),
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EdenSchedulerV3Style.attachTo(Theme.of(context)),
      child: Builder(
        builder: (BuildContext context) => ColoredBox(
          color: context.edenBrandTokens.bg,
          child: SizedBox(
            height: widget.height,
            child: EdenSchedulerSwimlaneView(
              controller: _controller,
              resources: kEdenV3StoryTrucks,
              events: _events(),
              availabilityBlocks: <EdenSchedulerAvailabilityBlock>[
                EdenSchedulerAvailabilityBlock(
                  id: 'maintenance',
                  resourceId: 'truck-3',
                  start: edenV3StoryAt(17, 0),
                  end: edenV3StoryAt(17, 23),
                  kind: EdenSchedulerAvailabilityKind.maintenance,
                ),
                EdenSchedulerAvailabilityBlock(
                  id: 'blocked',
                  resourceId: 'truck-2',
                  start: edenV3StoryAt(15, 0),
                  end: edenV3StoryAt(15, 23),
                  kind: EdenSchedulerAvailabilityKind.blocked,
                ),
              ],
              clock: () => kEdenV3StoryToday,
              onSwitchToMobile: () {},
            ),
          ),
        ),
      ),
    );
  }
}
