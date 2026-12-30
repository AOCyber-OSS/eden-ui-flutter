// Co-located stories for the opt-in Eden UI v3 DISPATCH page -- `component_id:
// dispatch-v3` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The page has no data of its own, so each story is a
// morning of dispatching under a theme that carries both `EdenFieldV3Style`
// (the opt-in, the marker the field pages use) and `EdenSchedulerV3Style` (the
// lane tints): three crews with a lane colour each (lane-1 green, blue, amber),
// four jobs already on the board (one inherits its crew's lane, one carries its
// own colour) and six pieces of unassigned work whose status and urgency cover
// every tone: pending, assigned, in progress, completed, and low, medium, high,
// critical. The map is the caller's slot, a labelled box here. The words are
// this fixture's, in English, because the page owns only the v2 ones (Schedule,
// Open Work, No scheduled jobs, Queue, Map).
//
//   dispatch-v3/board-1300     the three zones at 1300, a desk dispatcher's width
//   dispatch-v3/two-zone-1100  the two zones and the Map / AI button, the page's
//                              one gold action
//   dispatch-v3/tabbed-390     under 1024 the zones are tabs: the shell's
//                              segments, 48 tall; the Schedule tab shows
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot.
//
// INPUT MODALITY. The two wide stories are POINTER (WCAG 2.5.8, 24 square); the
// phone is TOUCH (48dp and 44pt floors). No story drags or taps: a story is a
// state, not a script, and the drag, tap and sheet paths are
// eden_dispatch_v3_test.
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
import '../eden_dispatch_page.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_controller.dart';
import '../scheduler/scheduler_models.dart';
import 'eden_field_v3_style.dart';
import 'eden_scheduler_v3_style.dart';

/// The `dispatch-v3` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenDispatchV3Stories = <EdenStory>[
  /// The three zones at a desk dispatcher's width.
  EdenStory(
    id: 'dispatch-v3/board-1300',
    component: 'dispatch-v3',
    name: 'Dispatch, three zones, at 1300',
    icon: Icons.dashboard_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 1300,
    build: (BuildContext context, _) => const _DispatchBoard(),
  ),

  /// The two zones and the Map / AI button.
  EdenStory(
    id: 'dispatch-v3/two-zone-1100',
    component: 'dispatch-v3',
    name: 'Dispatch, two zones, at 1100',
    icon: Icons.view_column_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    viewportWidth: 1100,
    build: (BuildContext context, _) => const _DispatchBoard(),
  ),

  /// The zones as tabs, on a phone.
  EdenStory(
    id: 'dispatch-v3/tabbed-390',
    component: 'dispatch-v3',
    name: 'Dispatch, tabs, at 390',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _DispatchBoard(),
  ),
];

/// The height the page is given.
const double _kBoardHeight = 760;

DateTime _at(int h, [int m = 0]) => DateTime(2026, 5, 18, h, m);

final List<EdenSchedulerResource> _crews = <EdenSchedulerResource>[
  EdenSchedulerResource(
    id: 'crew-a',
    name: 'Crew A',
    color: kEdenFieldLanePalette[0],
    crew: const <String>['Bob T.', 'Sue M.'],
  ),
  EdenSchedulerResource(
    id: 'crew-b',
    name: 'Crew B',
    color: kEdenFieldLanePalette[1],
    crew: const <String>['Mike K.'],
  ),
  EdenSchedulerResource(
    id: 'crew-c',
    name: 'Crew C',
    color: kEdenFieldLanePalette[2],
    crew: const <String>['Sarah W.', 'Tom L.'],
  ),
];

/// The fixture's morning: two jobs inherit their crew's lane, one carries a
/// colour of its own, and Crew C has nothing yet.
List<EdenSchedulerEvent> _events() => <EdenSchedulerEvent>[
  EdenSchedulerEvent(
    id: 'tune',
    title: 'AC tune-up, 245 Oak',
    start: _at(8),
    end: _at(10),
    resourceIds: const <String>['crew-a'],
  ),
  EdenSchedulerEvent(
    id: 'toilet',
    title: 'Toilet rebuild, 12 Pine',
    start: _at(9),
    end: _at(11),
    resourceIds: const <String>['crew-b'],
  ),
  EdenSchedulerEvent(
    id: 'drain',
    title: 'Drain clearing, 8 Birch',
    start: _at(13, 30),
    end: _at(15),
    color: kEdenFieldLanePalette[4],
    resourceIds: const <String>['crew-b'],
  ),
];

const List<EdenDispatchWorkItem> _items = <EdenDispatchWorkItem>[
  EdenDispatchWorkItem(
    id: 'job-1',
    title: 'AC not cooling',
    customerName: 'Patel residence',
    address: '12 Elm Ct',
    urgency: 'critical',
    estimatedDuration: Duration(hours: 1, minutes: 30),
  ),
  EdenDispatchWorkItem(
    id: 'job-2',
    title: 'Leak under kitchen sink',
    customerName: 'Okafor',
    address: '4 Birch Ave',
    urgency: 'high',
    estimatedDuration: Duration(minutes: 45),
    status: EdenDispatchWorkItemStatus.assigned,
  ),
  EdenDispatchWorkItem(
    id: 'job-3',
    title: 'Water heater replacement',
    customerName: 'Lindqvist',
    address: '9 Oak St, unit 4',
    urgency: 'medium',
    estimatedDuration: Duration(hours: 3),
    status: EdenDispatchWorkItemStatus.inProgress,
  ),
  EdenDispatchWorkItem(
    id: 'job-4',
    title: 'Gutter clean',
    customerName: 'Ruiz',
    address: '2 Pine Rd',
    urgency: 'low',
    estimatedDuration: Duration(minutes: 30),
    status: EdenDispatchWorkItemStatus.completed,
  ),
  EdenDispatchWorkItem(
    id: 'job-5',
    title: 'Furnace makes a banging noise at startup',
    customerName: 'Adler',
    address: '7 Cedar Ln',
    urgency: 'high',
    estimatedDuration: Duration(hours: 1),
  ),
  EdenDispatchWorkItem(
    id: 'job-6',
    title: 'Outdoor tap',
    customerName: 'Fontaine',
    address: '31 Maple Dr',
    urgency: 'low',
    estimatedDuration: Duration(minutes: 20),
  ),
];

/// The page under the v3 theme, on the page background.
class _DispatchBoard extends StatefulWidget {
  const _DispatchBoard();

  @override
  State<_DispatchBoard> createState() => _DispatchBoardState();
}

class _DispatchBoardState extends State<_DispatchBoard> {
  final EdenSchedulerController _controller = EdenSchedulerController(
    initialView: EdenSchedulerView.swimlane,
    initialDate: DateTime(2026, 5, 18),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EdenSchedulerV3Style.attachTo(
        EdenFieldV3Style.attachTo(Theme.of(context)),
      ),
      child: Builder(
        builder: (BuildContext context) {
          final EdenBrandTokens t = context.edenBrandTokens;
          return ColoredBox(
            color: t.bg,
            child: SizedBox(
              height: _kBoardHeight,
              child: EdenDispatchPage(
                data: EdenDispatchData(
                  scheduler: EdenDispatchSchedulerSlot(
                    controller: _controller,
                    events: _events(),
                    crewResources: _crews,
                  ),
                  queue: const EdenDispatchWorkQueue(items: _items),
                  mapSlot: EdenDispatchMapSlot(
                    builder: (BuildContext context, EdenDispatchData data) =>
                        ColoredBox(
                          color: t.surface,
                          child: Center(
                            child: Text(
                              'Map',
                              style: edenPhoneText(
                                14,
                                FontWeight.w600,
                                t.textSecondary,
                              ),
                            ),
                          ),
                        ),
                  ),
                ),
                onDispatchAssignment: (_) {},
              ),
            ),
          );
        },
      ),
    );
  }
}
