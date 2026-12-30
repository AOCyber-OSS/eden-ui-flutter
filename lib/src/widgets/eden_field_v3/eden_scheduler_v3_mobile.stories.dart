// Co-located stories for the opt-in Eden UI v3 scheduler MOBILE composite --
// `component_id: scheduler-v3-mobile` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The composite has no data of its own, so each story is
// the fixture's days (eden_scheduler_v3_story_data.dart) and three trucks
// under a theme that carries `EdenSchedulerV3Style` (the opt-in): the Day /
// Week / Month strip, the truck chips (Truck 2 selected, to show the neutral
// fill and its check) and the body the controller's view picks. The words are
// this fixture's, in English, because the composite owns none besides the
// strip's Day, Week and Month.
//
//   scheduler-v3-mobile/day    the day mode at 390: the time grid's v3 blocks
//   scheduler-v3-mobile/month  the month mode at 390: 55px cells with lane dots
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot.
//
// INPUT MODALITY. Both are TOUCH, held to the 48dp and 44pt floors: that is
// what the strip's segments and the chips are measured against. The day story
// holds no 30 minute block (a block at 60px an hour is 30 tall, and the grid's
// blocks are not controls here).
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The four baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../scheduler/scheduler_controller.dart';
import '../scheduler/scheduler_mobile_view.dart';
import '../scheduler/scheduler_models.dart';
import 'eden_scheduler_v3_story_data.dart';
import 'eden_scheduler_v3_style.dart';

/// The `scheduler-v3-mobile` state fixtures. Registered by
/// tool/gen_stories.dart. Never hand-edit
/// lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenSchedulerV3MobileStories = <EdenStory>[
  /// The day mode.
  EdenStory(
    id: 'scheduler-v3-mobile/day',
    component: 'scheduler-v3-mobile',
    name: 'Mobile composite, day, at 390',
    icon: Icons.calendar_view_day_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) =>
        const _MobileBoard(view: EdenSchedulerView.day),
  ),

  /// The month mode.
  EdenStory(
    id: 'scheduler-v3-mobile/month',
    component: 'scheduler-v3-mobile',
    name: 'Mobile composite, month, at 390',
    icon: Icons.calendar_month_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) =>
        const _MobileBoard(view: EdenSchedulerView.month),
  ),
];

/// The height the composite is given.
const double _kBoardHeight = 720;

/// The composite under the v3 theme, on the page background.
class _MobileBoard extends StatefulWidget {
  const _MobileBoard({required this.view});

  /// The mode the controller starts in.
  final EdenSchedulerView view;

  @override
  State<_MobileBoard> createState() => _MobileBoardState();
}

class _MobileBoardState extends State<_MobileBoard> {
  late final EdenSchedulerController _controller = EdenSchedulerController(
    initialView: widget.view,
    initialDate: kEdenV3StoryToday,
  )..toggleResourceFilter('truck-2');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EdenSchedulerV3Style.attachTo(Theme.of(context)),
      child: Builder(
        builder: (BuildContext context) => ColoredBox(
          color: context.edenBrandTokens.bg,
          child: SizedBox(
            height: _kBoardHeight,
            child: EdenSchedulerMobileView(
              controller: _controller,
              events: edenV3StoryEvents()
                  .where((EdenSchedulerEvent e) => e.id != 'unassigned')
                  .toList(),
              resources: kEdenV3StoryTrucks,
              clock: () => edenV3StoryAt(16, 8, 20),
            ),
          ),
        ),
      ),
    );
  }
}
