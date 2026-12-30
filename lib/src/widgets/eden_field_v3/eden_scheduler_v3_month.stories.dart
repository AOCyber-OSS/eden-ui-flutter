// Co-located stories for the opt-in Eden UI v3 scheduler MONTH view --
// `component_id: scheduler-v3-month` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The month has no data of its own, so each story is
// May 2026 under a theme that carries `EdenSchedulerV3Style` (the opt-in), with
// a few jobs on lanes the library has no hand-picked tint for, one on lane-1
// (green #4D7C0F on #EEF4E5), one on no lane (a stone edge), today marked
// neutrally on the 16th and the 20th selected. The words are this fixture's,
// in English, because the view owns none.
//
//   scheduler-v3-month/wide   at 1024, a desk dispatcher's width: titled lane
//                             chips, and "+1 more" on the 16th, which holds
//                             four jobs and shows three
//   scheduler-v3-month/phone  at 390, a phone: the cells are 55 wide, so each
//                             draws lane dots, and every cell is 48 tall at
//                             least
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot.
//
// INPUT MODALITY. The wide story is POINTER (WCAG 2.5.8, 24 square: a chip and
// the "+N more" row are 24 tall). The phone story is TOUCH, held to the 48dp
// and 44pt floors, and so it holds no "+N more" row (that row is the one
// control in a phone cell that is not 48: the day view is the phone's other
// way to every event). No story wires `onEventTap`, because a story is a
// state, not a script; the tap paths are eden_scheduler_v3_month_test.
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
import '../scheduler/scheduler_models.dart';
import '../scheduler/scheduler_month_view.dart';
import 'eden_scheduler_v3_style.dart';

/// The `scheduler-v3-month` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenSchedulerV3MonthStories = <EdenStory>[
  /// The month at a desk dispatcher's width.
  EdenStory(
    id: 'scheduler-v3-month/wide',
    component: 'scheduler-v3-month',
    name: 'Month view at 1024',
    icon: Icons.calendar_month_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 1024,
    build: (BuildContext context, _) =>
        const _MonthBoard(phone: false, height: 800),
  ),

  /// The same month on a phone.
  EdenStory(
    id: 'scheduler-v3-month/phone',
    component: 'scheduler-v3-month',
    name: 'Month view at 390',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) =>
        const _MonthBoard(phone: true, height: 560),
  ),
];

DateTime _at(int day, int hour) => DateTime(2026, 5, day, hour);

EdenSchedulerEvent _job(
  String id,
  String title,
  int day,
  int hour, {
  Color? lane,
}) => EdenSchedulerEvent(
  id: id,
  title: title,
  start: _at(day, hour),
  end: _at(day, hour + 1),
  color: lane,
);

/// The fixture's May. Lane colours are the caller's, as they are in the field
/// apps: lane-1 green, then four the library has no hand-picked tint for.
/// The phone drops one job from the 16th so that no phone cell overflows.
List<EdenSchedulerEvent> _events({required bool phone}) => <EdenSchedulerEvent>[
  _job('heater', 'Replace water heater', 12, 9, lane: kEdenFieldLanePalette[0]),
  _job('furnace', 'Furnace service', 12, 13, lane: kEdenFieldLanePalette[2]),
  _job('panel', 'Panel upgrade', 14, 8, lane: kEdenFieldLanePalette[1]),
  _job('quote', 'Quote visit', 14, 11),
  _job('drain', 'Drain clearing', 16, 8, lane: kEdenFieldLanePalette[0]),
  _job('boiler', 'Boiler check', 16, 10, lane: kEdenFieldLanePalette[2]),
  _job('thermo', 'Thermostat swap', 16, 13, lane: kEdenFieldLanePalette[1]),
  if (!phone) _job('estimate', 'Estimate', 16, 15),
  _job('rough', 'Rough-in', 20, 9, lane: kEdenFieldLanePalette[3]),
  _job('inspect', 'Inspection', 22, 9, lane: kEdenFieldLanePalette[4]),
  _job('walk', 'Walk-through', 27, 14, lane: kEdenFieldLanePalette[0]),
];

/// The month under the v3 theme, on the page background.
class _MonthBoard extends StatelessWidget {
  const _MonthBoard({required this.phone, required this.height});

  /// The phone fixture: no "+N more".
  final bool phone;

  /// The height the month is given.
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
            child: EdenSchedulerMonthView(
              focusedDate: DateTime(2026, 5, 20),
              today: DateTime(2026, 5, 16),
              events: _events(phone: phone),
              isDark: Theme.of(context).brightness == Brightness.dark,
              theme: Theme.of(context),
              onDateSelected: (_) {},
            ),
          ),
        ),
      ),
    );
  }
}
