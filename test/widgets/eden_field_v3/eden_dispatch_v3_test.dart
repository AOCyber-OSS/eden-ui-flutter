// The opt-in v3 look of EdenDispatchPage (eden-ui-flutter#80).
//
// WHICH EXTENSION. `EdenFieldV3Style`, the marker the sync indicator and the
// signature capture page use. The dispatch page is a field PAGE: it composes a
// crew board, a work queue and the consumer's map and AI slots, and it has no
// data of its own for the scheduler extension to carry. It does draw scheduler
// lanes (a crew column and its scheduled chips), so it reads the lane tints
// from `EdenSchedulerV3Style.lanes` when that extension is ALSO attached, and
// from the library's own kEdenFieldLanes when it is not. A theme with only
// EdenSchedulerV3Style leaves this page v2, as the sync indicator is: "an app
// that wants every field part attaches both".
//
// OPT-IN. The existing eden_dispatch_page_test runs unchanged and is half the
// proof; the PNG shasums (base vs branch) are the other half.
//
// TEST LIST, written before the implementation (the reviewable artifact):
//
//   D1.  no extension, and only EdenSchedulerV3Style: the v2 page
//   D2.  a crew column's header is a lane tint with a 4px edge in the crew's
//        colour (lane-1 hand-picked, any other derived, no colour stone on the
//        elevated surface), the name in v3 type
//   D3.  a scheduled chip is a lane block (the event's colour, else its
//        crew's), title 12/700, a localized clock, and "No scheduled jobs"
//        keeps its v2 words
//   D4.  an EdenSchedulerV3Style attached too, with other lanes, is honoured
//   D5.  the queue is a NEUTRAL column (elevated surface) holding the
//        unassigned work: "Open Work" and a neutral count, cards on the
//        surface with a stone edge (no lane yet), title in v3 type
//   D6.  status is a dot plus words (pending, assigned, in progress,
//        completed), and so is urgency (low, medium, high, critical; a word
//        the table does not know verbatim in the stone tone)
//   D7.  at most one gold fill: none at 1300 and at 800, one (the Map / AI
//        button) at 1100
//   D8.  under 1024 the tabs are 48 tall, the selected one the neutral fill,
//        and a tap on Queue shows the queue
//   D9.  tapping a card under 1024 opens the crew sheet: rows at least 48 with
//        a lane edge, only crews that can take the job; a row fires
//        onDispatchAssignment
//   D9b. a crew with no members still has a 48px row (its content alone is
//        34; found by a mutation that dropped the minimum to 36)
//   D10. dragging a card onto a crew column assigns it, the column showing the
//        neutral fill while the card is over it
//   D11. a card is wholly a 48px button: a tap fires onItemTap
//   D12. 2.0 text scale at 1300 and at 800 (queue tab): no overflow
//   D13. NO NEW WORDS
//   D16. the Map / AI button is a v3 control, not the theme's peach fill with a
//        3px black ring (found on the first render): the surface, a hairline,
//        page text in v3 type, at least 48 tall
//   D14. dark: dark text, the queue on the dark elevated surface
//   D15. the empty states keep their v2 words
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const Color _lane1 = Color(0xFF4D7C0F);
const Color _blue = Color(0xFF1D4ED8);
const Color _amber = Color(0xFFB45309);
const Color _stone = Color(0xFF78716C);

DateTime _at(int h, [int m = 0]) => DateTime(2026, 5, 18, h, m);

const List<EdenSchedulerResource> _crews = <EdenSchedulerResource>[
  EdenSchedulerResource(
    id: 'crew-a',
    name: 'Crew A',
    color: _lane1,
    crew: <String>['hvac', 'Sue'],
  ),
  EdenSchedulerResource(
    id: 'crew-b',
    name: 'Crew B',
    color: _blue,
    crew: <String>['Mike'],
  ),
  EdenSchedulerResource(id: 'crew-c', name: 'Crew C'),
];

EdenDispatchData _data({
  List<EdenSchedulerResource> crews = _crews,
  List<EdenDispatchWorkItem>? items,
  List<EdenSchedulerEvent>? events,
  ValueChanged<String>? onItemTap,
}) => EdenDispatchData(
  scheduler: EdenDispatchSchedulerSlot(
    controller: EdenSchedulerController(
      initialView: EdenSchedulerView.swimlane,
      initialDate: DateTime(2026, 5, 18),
    ),
    events:
        events ??
        <EdenSchedulerEvent>[
          EdenSchedulerEvent(
            id: 'e1',
            title: 'AC tune-up',
            start: _at(8),
            end: _at(10),
            resourceIds: const <String>['crew-a'],
          ),
          EdenSchedulerEvent(
            id: 'e2',
            title: 'Toilet rebuild',
            start: _at(13, 30),
            end: _at(15),
            color: _amber,
            resourceIds: const <String>['crew-b'],
          ),
        ],
    crewResources: crews,
  ),
  queue: EdenDispatchWorkQueue(
    items:
        items ??
        const <EdenDispatchWorkItem>[
          EdenDispatchWorkItem(
            id: 'i1',
            title: 'AC not cooling',
            customerName: 'Patel residence',
            address: '12 Elm Ct',
            urgency: 'critical',
            estimatedDuration: Duration(hours: 1, minutes: 30),
          ),
          EdenDispatchWorkItem(
            id: 'i2',
            title: 'Leak under sink',
            customerName: 'Okafor',
            address: '4 Birch Ave',
            urgency: 'high',
            estimatedDuration: Duration(minutes: 45),
            status: EdenDispatchWorkItemStatus.assigned,
          ),
          EdenDispatchWorkItem(
            id: 'i3',
            title: 'Water heater',
            customerName: 'Lindqvist',
            address: '9 Oak St',
            urgency: 'medium',
            estimatedDuration: Duration(hours: 2),
            status: EdenDispatchWorkItemStatus.inProgress,
          ),
          EdenDispatchWorkItem(
            id: 'i4',
            title: 'Gutter clean',
            customerName: 'Ruiz',
            address: '2 Pine Rd',
            urgency: 'low',
            estimatedDuration: Duration(minutes: 30),
            status: EdenDispatchWorkItemStatus.completed,
          ),
          EdenDispatchWorkItem(
            id: 'i5',
            title: 'Furnace noise',
            customerName: 'Adler',
            address: '7 Cedar Ln',
            urgency: 'p9',
            estimatedDuration: Duration(hours: 1),
            requiredSkills: <String>['hvac'],
          ),
        ],
    onItemTap: onItemTap,
  ),
  mapSlot: EdenDispatchMapSlot(
    builder: (BuildContext context, EdenDispatchData data) =>
        const Center(child: Text('map here')),
  ),
);

Finder _k(String key) => find.byKey(ValueKey<String>(key));
Finder _crewHeader(String id) => _k('eden-dispatch-v3-crew-$id');
Finder _column(String id) => _k('eden-dispatch-v3-column-$id');
Finder _chip(String id) => _k('eden-dispatch-v3-chip-$id');
Finder _card(String id) => _k('eden-dispatch-v3-card-$id');
Finder _cardEdge(String id) => _k('eden-dispatch-v3-card-edge-$id');
Finder _queue() => _k('eden-dispatch-v3-queue');
Finder _assignRow(String id) => _k('eden-dispatch-v3-assign-$id');

BoxDecoration _decoration(WidgetTester tester, Finder f) =>
    tester.widget<DecoratedBox>(f).decoration as BoxDecoration;

EdenBrandTokens _tokens(Brightness mode) =>
    mode == Brightness.dark ? EdenBrandTokens.aoDark : EdenBrandTokens.aoLight;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool v3 = true,
  bool schedulerOnly = false,
  EdenSchedulerV3Style? lanes,
  Brightness mode = Brightness.light,
  double width = 1300,
  double height = 800,
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // A fresh tree each time: MaterialApp animates a theme change, so a second
  // pumpWidget over the first would still be drawing the first theme.
  await tester.pumpWidget(const SizedBox.shrink());
  ThemeData themed(ThemeData base) {
    ThemeData t = base;
    if (v3 && !schedulerOnly) t = EdenFieldV3Style.attachTo(t);
    if (schedulerOnly) t = EdenSchedulerV3Style.attachTo(t);
    if (lanes != null) t = EdenSchedulerV3Style.attachTo(t, style: lanes);
    return t;
  }

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themed(EdenTheme.light()),
      darkTheme: themed(EdenTheme.dark()),
      themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      builder: (BuildContext context, Widget? app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(
        body: SizedBox(width: width, height: height, child: child),
      ),
    ),
  );
  await tester.pump();
}

Widget _page({
  EdenDispatchData? data,
  ValueChanged<EdenDispatchAssignment>? onAssign,
}) => EdenDispatchPage(
  data: data ?? _data(),
  onDispatchAssignment: onAssign ?? (_) {},
);

void main() {
  group('opt-in', () {
    testWidgets('D1: no extension, and only the scheduler one, is v2', (
      tester,
    ) async {
      await _pump(tester, _page(), v3: false);
      expect(_queue(), findsNothing);
      expect(_card('i1'), findsNothing);
      expect(find.text('Open Work'), findsOneWidget);

      await _pump(tester, _page(), schedulerOnly: true);
      expect(_queue(), findsNothing);
      expect(_card('i1'), findsNothing);
    });
  });

  group('the crew board', () {
    testWidgets('D2: a crew header is a lane tint with a 4px edge', (
      tester,
    ) async {
      await _pump(tester, _page());

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      final BoxDecoration a = _decoration(tester, _crewHeader('crew-a'));
      expect(a.color, const Color(0xFFEEF4E5));
      expect((a.border! as Border).left.width, 4);
      expect((a.border! as Border).left.color, _lane1);
      final BoxDecoration b = _decoration(tester, _crewHeader('crew-b'));
      expect(
        b.color,
        Color.alphaBlend(_blue.withValues(alpha: 0.10), t.surface),
      );
      final BoxDecoration c = _decoration(tester, _crewHeader('crew-c'));
      expect(c.color, t.elevated);
      expect((c.border! as Border).left.color, _stone);
      final TextStyle name = tester.widget<Text>(find.text('Crew A')).style!;
      expect(name.fontFamily, kEdenSansFamilyResolved);
      expect(name.fontSize, 13);
      expect(name.fontWeight, FontWeight.w700);
      expect(name.color, t.text);
      expect(find.text('hvac, Sue'), findsOneWidget);
    });

    testWidgets('D3: a chip is a lane block with a localized clock', (
      tester,
    ) async {
      await _pump(tester, _page());

      final BoxDecoration e1 = _decoration(tester, _chip('e1'));
      expect(e1.color, const Color(0xFFEEF4E5));
      expect((e1.border! as Border).left.color, _lane1);
      expect((e1.border! as Border).left.width, 4);
      // Its own colour wins over the crew's.
      expect(
        (_decoration(tester, _chip('e2')).border! as Border).left.color,
        _amber,
      );
      final TextStyle title = tester
          .widget<Text>(find.text('AC tune-up'))
          .style!;
      expect(title.fontFamily, kEdenSansFamilyResolved);
      expect(title.fontSize, 12);
      expect(title.fontWeight, FontWeight.w700);
      expect(find.text('8:00 AM'), findsOneWidget);
      // Crew C has no events.
      expect(find.text('No scheduled jobs'), findsOneWidget);
    });

    testWidgets('D4: attached lanes are honoured', (tester) async {
      await _pump(
        tester,
        _page(),
        lanes: const EdenSchedulerV3Style(
          lanes: <EdenFieldLane>[
            EdenFieldLane(edge: _blue, tint: Color(0xFFE0E7FF)),
          ],
        ),
      );

      expect(
        _decoration(tester, _crewHeader('crew-b')).color,
        const Color(0xFFE0E7FF),
      );
      // lane-1 is not in this style's list, so it now derives.
      expect(
        _decoration(tester, _crewHeader('crew-a')).color,
        Color.alphaBlend(
          _lane1.withValues(alpha: 0.10),
          EdenBrandTokens.aoLight.surface,
        ),
      );
    });
  });

  group('the queue', () {
    testWidgets('D5: a neutral column of unassigned work', (tester) async {
      await _pump(tester, _page());

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      expect(_decoration(tester, _queue()).color, t.elevated);
      final TextStyle header = tester
          .widget<Text>(find.text('Open Work'))
          .style!;
      expect(header.fontFamily, kEdenSansFamilyResolved);
      expect(header.fontWeight, FontWeight.w700);
      expect(
        _decoration(tester, _k('eden-dispatch-v3-count')).color,
        edenNeutralSelectedFill(t),
      );
      expect(find.text('5'), findsOneWidget);
      final BoxDecoration card = _decoration(tester, _card('i1'));
      expect(card.color, t.surface);
      expect(_decoration(tester, _cardEdge('i1')).color, _stone);
      expect(tester.getSize(_cardEdge('i1')).width, 4);
      final TextStyle title = tester
          .widget<Text>(find.text('AC not cooling'))
          .style!;
      expect(title.fontSize, 14);
      expect(title.fontWeight, FontWeight.w700);
      expect(title.color, t.text);
      expect(find.text('1h 30m'), findsOneWidget);
    });

    testWidgets('D6: status and urgency are a dot plus words', (tester) async {
      await _pump(tester, _page(), height: 1400);

      List<EdenStatusLabel> labelsIn(String id) => tester
          .widgetList<EdenStatusLabel>(
            find.descendant(
              of: _card(id),
              matching: find.byType(EdenStatusLabel),
            ),
          )
          .toList();
      Map<String, EdenFieldStatus> byWords(String id) =>
          <String, EdenFieldStatus>{
            for (final EdenStatusLabel l in labelsIn(id)) l.label: l.status,
          };

      expect(byWords('i1'), <String, EdenFieldStatus>{
        'Critical': EdenFieldStatus.urgent,
        'Pending': EdenFieldStatus.waiting,
      });
      expect(byWords('i2'), <String, EdenFieldStatus>{
        'High': EdenFieldStatus.urgent,
        'Assigned': EdenFieldStatus.scheduled,
      });
      expect(byWords('i3'), <String, EdenFieldStatus>{
        'Medium': EdenFieldStatus.inProgress,
        'In Progress': EdenFieldStatus.inProgress,
      });
      expect(byWords('i4'), <String, EdenFieldStatus>{
        'Low': EdenFieldStatus.scheduled,
        'Completed': EdenFieldStatus.done,
      });
      expect(byWords('i5'), <String, EdenFieldStatus>{
        'p9': EdenFieldStatus.waiting,
        'Pending': EdenFieldStatus.waiting,
      });
    });

    testWidgets('D11: a card is a 48px button that fires onItemTap', (
      tester,
    ) async {
      final List<String> taps = <String>[];
      await _pump(tester, _page(data: _data(onItemTap: taps.add)));

      expect(tester.getSize(_card('i1')).height, greaterThanOrEqualTo(48));
      await tester.tap(_card('i1'));
      expect(taps, <String>['i1']);
    });
  });

  group('gold', () {
    int goldFills(WidgetTester tester, EdenBrandTokens t) {
      final Color primary = EdenTheme.light().colorScheme.primary;
      bool gold(Color? c) => c == t.accent || c == primary;
      return find
          .byWidgetPredicate((Widget w) {
            if (w is Material) return gold(w.color);
            if (w is ColoredBox) return gold(w.color);
            if (w is DecoratedBox) {
              final Decoration d = w.decoration;
              return d is BoxDecoration && gold(d.color);
            }
            return false;
          })
          .evaluate()
          .length;
    }

    testWidgets('D7: at most one gold fill', (tester) async {
      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      await _pump(tester, _page());
      expect(goldFills(tester, t), 0);

      await _pump(tester, _page(), width: 1100);
      expect(find.byKey(const Key('dispatch-floating-drawer')), findsOneWidget);
      expect(goldFills(tester, t), lessThanOrEqualTo(1));

      await _pump(tester, _page(), width: 800);
      expect(goldFills(tester, t), 0);
    });
  });

  testWidgets('D16: the Map / AI button is a neutral v3 control', (
    tester,
  ) async {
    await _pump(tester, _page(), width: 1100);

    const EdenBrandTokens t = EdenBrandTokens.aoLight;
    final Finder fab = find.byKey(const Key('dispatch-floating-drawer'));
    final FloatingActionButton w = tester.widget<FloatingActionButton>(fab);
    expect(w.backgroundColor, t.surface);
    expect(w.foregroundColor, t.text);
    // Flat, like the rest of the board: a hairline, no shadow (the elevation
    // shadow drew a 2px dark ring round the button in the render).
    expect(w.elevation, 0);
    expect(w.highlightElevation, 0);
    final RoundedRectangleBorder shape = w.shape! as RoundedRectangleBorder;
    expect(shape.side.color, t.border);
    expect(shape.side.width, lessThanOrEqualTo(1));
    final TextStyle label = tester.widget<Text>(find.text('Map / AI')).style!;
    expect(label.fontFamily, kEdenSansFamilyResolved);
    expect(label.fontWeight, FontWeight.w700);
    expect(tester.getSize(fab).height, greaterThanOrEqualTo(48));
  });

  group('under 1024', () {
    testWidgets('D8: 48px tabs, the selected one neutral', (tester) async {
      await _pump(tester, _page(), width: 800);

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      final TabBar bar = tester.widget<TabBar>(find.byType(TabBar));
      expect(
        tester.getSize(find.widgetWithText(Tab, 'Schedule')).height,
        greaterThanOrEqualTo(48),
      );
      final BoxDecoration indicator = bar.indicator! as BoxDecoration;
      expect(indicator.color, edenNeutralSelectedFill(t));
      expect(indicator.color, isNot(EdenTheme.light().colorScheme.primary));
      expect(bar.labelColor, t.text);
      expect(find.widgetWithText(Tab, 'Queue'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Map'), findsOneWidget);

      await tester.tap(find.widgetWithText(Tab, 'Queue'));
      await tester.pumpAndSettle();
      expect(find.text('Open Work'), findsOneWidget);
    });

    testWidgets('D9: a card opens the crew sheet, v3 rows, skill gated', (
      tester,
    ) async {
      final List<EdenDispatchAssignment> got = <EdenDispatchAssignment>[];
      await _pump(tester, _page(onAssign: got.add), width: 800);
      await tester.tap(find.widgetWithText(Tab, 'Queue'));
      await tester.pumpAndSettle();

      // i5 needs hvac: only Crew A can take it.
      await tester.tap(_card('i5'));
      await tester.pumpAndSettle();
      expect(_assignRow('crew-a'), findsOneWidget);
      expect(_assignRow('crew-b'), findsNothing);
      expect(_assignRow('crew-c'), findsNothing);
      expect(
        tester.getSize(_assignRow('crew-a')).height,
        greaterThanOrEqualTo(48),
      );
      final BoxDecoration row = _decoration(tester, _assignRow('crew-a'));
      expect((row.border! as Border).left.color, _lane1);
      expect((row.border! as Border).left.width, 4);

      await tester.tap(_assignRow('crew-a'));
      await tester.pumpAndSettle();
      expect(got, hasLength(1));
      expect(got.single.workItemId, 'i5');
      expect(got.single.crewResourceId, 'crew-a');
    });
  });

  group('under 1024, a crew with no members', () {
    testWidgets('D9b: still has a 48px row', (tester) async {
      await _pump(tester, _page(), width: 800);
      await tester.tap(find.widgetWithText(Tab, 'Queue'));
      await tester.pumpAndSettle();

      await tester.tap(_card('i1'));
      await tester.pumpAndSettle();
      for (final String id in <String>['crew-a', 'crew-b', 'crew-c']) {
        expect(
          tester.getSize(_assignRow(id)).height,
          greaterThanOrEqualTo(48),
          reason: id,
        );
      }
    });
  });

  group('dragging', () {
    testWidgets('D10: a card dropped on a crew column assigns it', (
      tester,
    ) async {
      final List<EdenDispatchAssignment> got = <EdenDispatchAssignment>[];
      await _pump(tester, _page(onAssign: got.add));

      final TestGesture g = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('work-item-drag-i1'))),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await g.moveTo(tester.getCenter(_column('crew-a')));
      await tester.pump();
      expect(
        _decoration(tester, _column('crew-a')).color,
        edenNeutralSelectedFill(EdenBrandTokens.aoLight),
      );
      await g.up();
      await tester.pump();

      expect(got, hasLength(1));
      expect(got.single.workItemId, 'i1');
      expect(got.single.crewResourceId, 'crew-a');
      expect(
        got.single.scheduledDuration,
        const Duration(hours: 1, minutes: 30),
      );
    });
  });

  group('environment', () {
    testWidgets('D12: 2.0 text scale at 1300 and at 800, no overflow', (
      tester,
    ) async {
      await _pump(tester, _page(), textScale: 2.0);
      expect(tester.takeException(), isNull);

      await _pump(tester, _page(), width: 800, textScale: 2.0);
      await tester.tap(find.widgetWithText(Tab, 'Queue'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('D13: no new words', (tester) async {
      await _pump(tester, _page(), height: 1400);

      final RegExp allowed = RegExp(
        r'^(Schedule|Open Work|\d|Crew [ABC]|hvac, Sue|Mike|No scheduled jobs|'
        r'AC tune-up|Toilet rebuild|\d{1,2}:\d{2} (AM|PM)|map here|'
        r'AC not cooling|Leak under sink|Water heater|Gutter clean|'
        r'Furnace noise|Patel residence|Okafor|Lindqvist|Ruiz|Adler|'
        r'12 Elm Ct|4 Birch Ave|9 Oak St|2 Pine Rd|7 Cedar Ln|'
        r'(\d+h )?\d+m|Critical|High|Medium|Low|p9|Pending|Assigned|'
        r'In Progress|Completed)$',
      );
      final List<String> strings = tester
          .widgetList<Text>(find.byType(Text))
          .map((Text w) => w.data ?? '')
          .toList();
      expect(strings, isNotEmpty);
      expect(strings.where((String s) => !allowed.hasMatch(s)), isEmpty);
    });

    testWidgets('D14: dark is the dark text on the dark elevated column', (
      tester,
    ) async {
      await _pump(tester, _page(), mode: Brightness.dark);

      final EdenBrandTokens t = _tokens(Brightness.dark);
      expect(_decoration(tester, _queue()).color, t.elevated);
      expect(
        tester.widget<Text>(find.text('AC not cooling')).style!.color,
        t.text,
      );
      expect(tester.widget<Text>(find.text('Crew A')).style!.color, t.text);
    });

    testWidgets('D15: the empty states keep their v2 words', (tester) async {
      await _pump(
        tester,
        _page(
          data: _data(
            crews: const <EdenSchedulerResource>[],
            items: const <EdenDispatchWorkItem>[],
            events: const <EdenSchedulerEvent>[],
          ),
        ),
      );

      expect(find.text('No crews configured'), findsOneWidget);
      expect(find.text('No open work'), findsOneWidget);
    });
  });
}
