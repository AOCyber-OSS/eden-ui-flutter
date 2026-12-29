// Co-located stories for the opt-in Eden UI v3 scheduler style -- `component_id:
// scheduler-v3` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The scheduler has no data of its own, so each story is
// a morning of work on the day view, drawn under a theme that carries
// `EdenSchedulerV3Style` (the opt-in). The fixture is one tech's day with:
//
//   - lane-1 (green #4D7C0F on its hand-picked #EEF4E5), the board's own pair
//   - two lanes the library has no hand-picked tint for (blue, amber), which
//     derive theirs. The colours are kEdenFieldLanePalette's: a real app passes
//     the colour it serves for the lane
//   - two blocks that overlap, so the conflict columns show side by side
//   - a block on no lane, in stone on the elevated surface
//   - a 30 minute block, which shows its title and nothing else
//   - the now line
//
// The words are this fixture's, in English, because the block owns none.
//
//   scheduler-v3/day-wide     the full day at 1024, a desk dispatcher's width
//   scheduler-v3/day-narrow   the same day at 360, without the 30 minute block
//                             (a touch target on a phone is 48 tall at least,
//                             and a 30 minute block is 30 at 60px an hour)
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot.
//
// INPUT MODALITY. The wide story is the dispatcher's desk, so it is POINTER
// (WCAG 2.5.8, 24 square). The narrow story is a phone, so it is TOUCH and
// is held to the 48dp and 44pt floors: that is why it leaves the 30 minute
// block out.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The four baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../eden_scheduler.dart';
import '../scheduler/scheduler_day_view.dart';
import 'eden_scheduler_v3_style.dart';

/// The `scheduler-v3` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenSchedulerV3Stories = <EdenStory>[
  /// The day at a desk dispatcher's width.
  EdenStory(
    id: 'scheduler-v3/day-wide',
    component: 'scheduler-v3',
    name: 'Day view at 1024',
    icon: Icons.calendar_view_day_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 1024,
    build: (BuildContext context, _) => const _DayBoard(withShortBlock: true),
  ),

  /// The same day on a phone.
  EdenStory(
    id: 'scheduler-v3/day-narrow',
    component: 'scheduler-v3',
    name: 'Day view at 360',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 360,
    build: (BuildContext context, _) => const _DayBoard(withShortBlock: false),
  ),
];

/// The height the day view is given: seven hours at 60px, plus air.
const double _kBoardHeight = 480;

final DateTime _day = DateTime(2026, 5, 16);

DateTime _at(int hour, [int minute = 0]) =>
    DateTime(_day.year, _day.month, _day.day, hour, minute);

/// The fixture's morning. Lane colours are the caller's, as they are in the
/// field apps: lane-1 green, then two the library has no hand-picked tint for.
List<EdenSchedulerEvent> _events({required bool withShortBlock}) =>
    <EdenSchedulerEvent>[
      EdenSchedulerEvent(
        id: 'heater',
        title: 'Replace water heater',
        start: _at(7, 30),
        end: _at(9),
        color: kEdenFieldLanePalette[0],
        description: 'Oak St, unit 4',
        assignee: 'Dana',
      ),
      EdenSchedulerEvent(
        id: 'furnace',
        title: 'Furnace service',
        start: _at(8),
        end: _at(9, 30),
        color: kEdenFieldLanePalette[2],
        description: 'Elm Ct, annual',
        assignee: 'Marcus',
      ),
      EdenSchedulerEvent(
        id: 'panel',
        title: 'Panel upgrade',
        start: _at(10),
        end: _at(11, 30),
        color: kEdenFieldLanePalette[1],
        description: 'Birch Ave, 200 amp',
        assignee: 'Priya',
      ),
      EdenSchedulerEvent(
        id: 'unassigned',
        title: 'Unassigned call',
        start: _at(12),
        end: _at(13),
      ),
      if (withShortBlock)
        EdenSchedulerEvent(
          id: 'check',
          title: 'Quick check',
          start: _at(13, 30),
          end: _at(14),
          color: kEdenFieldLanePalette[0],
        ),
    ];

/// The day view under the v3 theme, on the page background.
class _DayBoard extends StatelessWidget {
  const _DayBoard({required this.withShortBlock});

  /// Whether to include the 30 minute block.
  final bool withShortBlock;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EdenSchedulerV3Style.attachTo(Theme.of(context)),
      child: Builder(
        builder: (BuildContext context) => ColoredBox(
          color: context.edenBrandTokens.bg,
          child: SizedBox(
            height: _kBoardHeight,
            child: EdenSchedulerDayView(
              focusedDate: _day,
              events: _events(withShortBlock: withShortBlock),
              config: const EdenSchedulerConfig(startHour: 7, endHour: 14),
              clock: () => _at(11, 20),
            ),
          ),
        ),
      ),
    );
  }
}
