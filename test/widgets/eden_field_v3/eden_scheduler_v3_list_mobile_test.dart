// The opt-in v3 look of the scheduler's LIST view and MOBILE composite
// (eden-ui-flutter#80), under `EdenSchedulerV3Style`.
//
// OPT-IN is the same theme extension as the time grid. The existing
// scheduler_list_view_test and scheduler_mobile_view_test run unchanged and are
// half the proof; the PNG shasums (base vs branch) are the other half.
//
// TEST LIST, written before the implementation (the reviewable artifact):
//
//   list view
//   L1. no extension: the v2 list (no v3 row, the v2 4x32 lane bar)
//   L2. a row is at least 48 tall, v3 type (Plus Jakarta Sans 14/700 page
//       text for the title), a localized time line, the location and the
//       assignee from the event
//   L3. the lane edge is 4px in the event's colour; no colour is stone, never
//       the theme primary
//   L4. where the event has a status the row draws an EdenStatusLabel: the
//       status string's words (the words EdenStatusBadge makes of it) and a
//       tone (in_progress, completed, scheduled, pending, an unknown word);
//       no status, no label
//   L5. date headers keep the v2 words (Today, Tomorrow, Yesterday), on the
//       elevated surface in v3 type, and are headers to a screen reader
//   L6. the empty state keeps its v2 words in v3 type
//   L7. a tap fires onEventTap, read as a button; with no callback the row is
//       not a button
//   L8. the controller's search still filters under v3 (the v2 preparation
//       runs before the v3 rows)
//   L9. 2.0 text scale at 360 and at 1024: no overflow, rows still >= 48
//   L10. NO NEW WORDS: only the v2 headers, titles, the clock, locations,
//       assignees and the status words
//   L11. dark: title is the dark text, the muted lines hold 4.5:1 on the page
//   L12. at a 0.8 text scale the content alone is under 48 and the row still
//        is not (the minimum binds; found by a mutation that dropped it to 36)
//
//   mobile composite
//   M1. no extension: the v2 tab strip (primary tint) and FilterChips
//   M2. the mode strip is a track of three 48px segments, the selected one the
//       neutral selected fill with bold page text; a tap changes the view
//   M3. the resource strip is 48px chips with a lane edge in the resource's
//       colour (stone for none), the selected chip neutral with a check; a tap
//       toggles the filter; the names are the resources'
//   M4. the body picks the v3 look up from the same theme: the time grid's v3
//       block in the day mode and the v3 month in the month mode
//   M5. 2.0 text scale at 360: no overflow
//   M6. NO NEW WORDS: Day, Week, Month, the resource names, weekdays, numbers
//   M7. dark mode
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _day = DateTime(2026, 5, 16);
DateTime _at(int day, int h, [int m = 0]) => DateTime(2026, 5, day, h, m);

const Color _lane1 = Color(0xFF4D7C0F);
const Color _blue = Color(0xFF1D4ED8);
const Color _stone = Color(0xFF78716C);

EdenBrandTokens _tokens(Brightness mode) =>
    mode == Brightness.dark ? EdenBrandTokens.aoDark : EdenBrandTokens.aoLight;

List<EdenSchedulerEvent> _events() => <EdenSchedulerEvent>[
  EdenSchedulerEvent(
    id: 'a',
    title: 'Replace water heater',
    start: _at(16, 9),
    end: _at(16, 10, 30),
    color: _lane1,
    status: 'in_progress',
    assignee: 'Dana',
    location: const EdenSchedulerLocation(name: 'Oak St'),
  ),
  EdenSchedulerEvent(
    id: 'b',
    title: 'Furnace service',
    start: _at(16, 11),
    end: _at(16, 12),
    color: _blue,
    status: 'completed',
  ),
  EdenSchedulerEvent(
    id: 'c',
    title: 'Unassigned call',
    start: _at(16, 13),
    end: _at(16, 14),
    status: 'pending',
  ),
  EdenSchedulerEvent(
    id: 'd',
    title: 'Panel upgrade',
    start: _at(17, 8),
    end: _at(17, 10),
    color: _lane1,
    status: 'weird_state',
  ),
  EdenSchedulerEvent(
    id: 'e',
    title: 'Quote visit',
    start: _at(15, 8),
    end: _at(15, 9),
    status: 'scheduled',
  ),
  EdenSchedulerEvent(
    id: 'f',
    title: 'Site walk',
    start: _at(16, 15),
    end: _at(16, 16),
    color: _blue,
  ),
];

Finder _row(String id) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-list-row-$id'));
Finder _edge(String id) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-list-edge-$id'));
Finder _header(int day) => find.byKey(
  ValueKey<String>(
    'eden-scheduler-v3-list-header-2026-05-${day.toString().padLeft(2, '0')}',
  ),
);
Finder _segment(String mode) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-mode-$mode'));
Finder _chip(String id) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-resource-$id'));
Finder _chipEdge(String id) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-resource-edge-$id'));

BoxDecoration _decoration(WidgetTester tester, Finder f) =>
    tester.widget<DecoratedBox>(f).decoration as BoxDecoration;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required bool v3,
  Brightness mode = Brightness.light,
  double width = 390,
  double height = 760,
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  ThemeData themed(ThemeData base) =>
      v3 ? EdenSchedulerV3Style.attachTo(base) : base;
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

Widget _list({
  List<EdenSchedulerEvent>? events,
  ValueChanged<EdenSchedulerEvent>? onEventTap,
  EdenSchedulerController? controller,
}) => EdenSchedulerListView(
  focusedDate: controller == null ? _day : null,
  controller: controller,
  events: events ?? _events(),
  clock: () => _day,
  onEventTap: onEventTap,
);

Widget _mobile(
  EdenSchedulerController c, {
  List<EdenSchedulerResource>? resources,
}) => EdenSchedulerMobileView(
  controller: c,
  events: _events(),
  resources:
      resources ??
      const <EdenSchedulerResource>[
        EdenSchedulerResource(id: 'r1', name: 'Truck 1', color: _lane1),
        EdenSchedulerResource(id: 'r2', name: 'Truck 2', color: _blue),
        EdenSchedulerResource(id: 'r3', name: 'Truck 3'),
      ],
  clock: () => _at(16, 11, 20),
);

EdenSchedulerController _controller(EdenSchedulerView v) {
  final EdenSchedulerController c = EdenSchedulerController(
    initialView: v,
    initialDate: _day,
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('list view', () {
    testWidgets('L1: no extension keeps the v2 list', (tester) async {
      await _pump(tester, _list(), v3: false);

      expect(_row('a'), findsNothing);
      expect(find.text('Replace water heater'), findsOneWidget);
      expect(find.byType(EdenStatusLabel), findsNothing);
    });

    testWidgets('L2: a 48px row in v3 type with time, place and person', (
      tester,
    ) async {
      await _pump(tester, _list(), v3: true);

      expect(tester.getSize(_row('a')).height, greaterThanOrEqualTo(48));
      final TextStyle title = tester
          .widget<Text>(find.text('Replace water heater'))
          .style!;
      expect(title.fontFamily, kEdenSansFamilyResolved);
      expect(title.fontSize, 14);
      expect(title.fontWeight, FontWeight.w700);
      expect(title.color, EdenBrandTokens.aoLight.text);
      expect(find.text('9:00 AM – 10:30 AM'), findsOneWidget);
      expect(find.text('Oak St'), findsOneWidget);
      expect(find.text('Dana'), findsOneWidget);
      for (final String id in <String>['b', 'c', 'd', 'e', 'f']) {
        expect(tester.getSize(_row(id)).height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('L3: a 4px lane edge; no lane is stone, never primary', (
      tester,
    ) async {
      await _pump(tester, _list(), v3: true);

      final BoxDecoration a = _decoration(tester, _edge('a'));
      expect(a.color, _lane1);
      expect(tester.getSize(_edge('a')).width, 4);
      final BoxDecoration c = _decoration(tester, _edge('c'));
      expect(c.color, _stone);
      expect(c.color, isNot(EdenTheme.light().colorScheme.primary));
    });

    testWidgets('L4: a status is a dot plus the status words', (tester) async {
      await _pump(tester, _list(), v3: true);

      EdenStatusLabel label(String id) => tester.widget<EdenStatusLabel>(
        find.descendant(of: _row(id), matching: find.byType(EdenStatusLabel)),
      );
      expect(label('a').label, 'In Progress');
      expect(label('a').status, EdenFieldStatus.inProgress);
      expect(label('b').label, 'Completed');
      expect(label('b').status, EdenFieldStatus.done);
      expect(label('c').label, 'Pending');
      expect(label('c').status, EdenFieldStatus.waiting);
      expect(label('e').label, 'Scheduled');
      expect(label('e').status, EdenFieldStatus.scheduled);
      // A word the table does not know keeps its words, in the stone tone.
      expect(label('d').label, 'Weird State');
      expect(label('d').status, EdenFieldStatus.waiting);
      // No status, no label.
      expect(
        find.descendant(of: _row('f'), matching: find.byType(EdenStatusLabel)),
        findsNothing,
      );
    });

    testWidgets('L5: the v2 header words in v3 type, as headers', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(tester, _list(), v3: true);

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Tomorrow'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(
        _decoration(tester, _header(16)).color,
        EdenBrandTokens.aoLight.elevated,
      );
      final TextStyle s = tester.widget<Text>(find.text('Today')).style!;
      expect(s.fontFamily, kEdenSansFamilyResolved);
      expect(s.color, EdenBrandTokens.aoLight.text);
      final SemanticsNode node = tester.getSemantics(find.text('Today'));
      expect(node.getSemanticsData().flagsCollection.isHeader, isTrue);
      handle.dispose();
    });

    testWidgets('L6: the empty state keeps its v2 words in v3 type', (
      tester,
    ) async {
      await _pump(tester, _list(events: <EdenSchedulerEvent>[]), v3: true);

      final Text t = tester.widget<Text>(find.text('No events in this range.'));
      expect(t.style!.fontFamily, kEdenSansFamilyResolved);
    });

    testWidgets('L7: a tap fires onEventTap, read as a button', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final List<String> taps = <String>[];
      await _pump(
        tester,
        _list(onEventTap: (EdenSchedulerEvent e) => taps.add(e.id)),
        v3: true,
      );

      await tester.tap(_row('b'));
      expect(taps, <String>['b']);
      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r'^Furnace service')),
      );
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);

      await _pump(tester, _list(), v3: true);
      final SemanticsNode inert = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r'^Furnace service')),
      );
      expect(inert.getSemanticsData().flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('L8: the controller search still filters under v3', (
      tester,
    ) async {
      final EdenSchedulerController c = _controller(EdenSchedulerView.list);
      await _pump(tester, _list(controller: c), v3: true);
      expect(_row('a'), findsOneWidget);

      c.setSearch('Furnace');
      await tester.pump();
      expect(_row('b'), findsOneWidget);
      expect(_row('a'), findsNothing);
    });

    for (final double width in <double>[360, 1024]) {
      testWidgets('L9: 2.0 text scale at $width, no overflow', (tester) async {
        await _pump(tester, _list(), v3: true, width: width, textScale: 2.0);

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_row('a')).height, greaterThanOrEqualTo(48));
      });
    }

    testWidgets('L10: no new words', (tester) async {
      await _pump(tester, _list(), v3: true, height: 1400);

      final RegExp allowed = RegExp(
        r'^(Today|Tomorrow|Yesterday|Replace water heater|Furnace service|'
        r'Unassigned call|Panel upgrade|Quote visit|Site walk|Oak St|Dana|'
        r'\d{1,2}:\d{2} (AM|PM) – \d{1,2}:\d{2} (AM|PM)|In Progress|'
        r'Completed|Pending|Scheduled|Weird State)$',
      );
      final List<String> strings = tester
          .widgetList<Text>(find.byType(Text))
          .map((Text w) => w.data ?? '')
          .toList();
      expect(strings, isNotEmpty);
      expect(strings.where((String s) => !allowed.hasMatch(s)), isEmpty);
    });

    testWidgets('L11: dark is the dark text, muted lines at 4.5:1', (
      tester,
    ) async {
      await _pump(tester, _list(), v3: true, mode: Brightness.dark);

      final EdenBrandTokens t = _tokens(Brightness.dark);
      expect(
        tester.widget<Text>(find.text('Replace water heater')).style!.color,
        t.text,
      );
      for (final String s in <String>['9:00 AM – 10:30 AM', 'Oak St', 'Dana']) {
        expect(
          edenContrastRatio(
            tester.widget<Text>(find.text(s)).style!.color!,
            t.bg,
          ),
          greaterThanOrEqualTo(4.5),
          reason: s,
        );
      }
    });
  });

  testWidgets('L12: at 0.8 text scale a row is still 48 tall', (tester) async {
    await _pump(tester, _list(), v3: true, textScale: 0.8);

    for (final String id in <String>['b', 'c', 'f']) {
      expect(tester.getSize(_row(id)).height, 48, reason: id);
    }
  });

  group('mobile composite', () {
    testWidgets('M1: no extension keeps the v2 strip and FilterChips', (
      tester,
    ) async {
      await _pump(
        tester,
        _mobile(_controller(EdenSchedulerView.day)),
        v3: false,
      );

      expect(_segment('day'), findsNothing);
      expect(find.byType(FilterChip), findsNWidgets(3));
    });

    testWidgets('M2: three 48px segments, the selected one neutral', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final EdenSchedulerController c = _controller(EdenSchedulerView.day);
      await _pump(tester, _mobile(c), v3: true);

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      for (final String m in <String>['day', 'week', 'month']) {
        expect(tester.getSize(_segment(m)).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(_segment(m)).width, greaterThanOrEqualTo(48));
      }
      expect(
        tester.widget<Material>(_segment('day')).color,
        edenNeutralSelectedFill(t),
      );
      expect(
        tester.widget<Material>(_segment('day')).color,
        isNot(EdenTheme.light().colorScheme.primary.withValues(alpha: 0.12)),
      );
      expect(
        tester.widget<Material>(_segment('week')).color,
        Colors.transparent,
      );
      final TextStyle on = tester.widget<Text>(find.text('Day')).style!;
      expect(on.fontFamily, kEdenSansFamilyResolved);
      expect(on.fontWeight, FontWeight.w700);
      expect(on.color, t.text);
      expect(
        tester.widget<Text>(find.text('Week')).style!.fontWeight,
        FontWeight.w500,
      );

      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r'^Day')),
      );
      expect(node.getSemanticsData().flagsCollection.isSelected.name, 'isTrue');

      await tester.tap(find.text('Week'));
      await tester.pump();
      expect(c.view, EdenSchedulerView.week);
      expect(
        tester.widget<Material>(_segment('week')).color,
        edenNeutralSelectedFill(t),
      );
      handle.dispose();
    });

    testWidgets('M3: 48px resource chips with a lane edge and a check', (
      tester,
    ) async {
      final EdenSchedulerController c = _controller(EdenSchedulerView.day);
      await _pump(tester, _mobile(c), v3: true);

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      for (final String id in <String>['r1', 'r2', 'r3']) {
        expect(tester.getSize(_chip(id)).height, greaterThanOrEqualTo(48));
      }
      expect(_decoration(tester, _chipEdge('r1')).color, _lane1);
      expect(_decoration(tester, _chipEdge('r2')).color, _blue);
      expect(_decoration(tester, _chipEdge('r3')).color, _stone);
      expect(find.text('Truck 1'), findsOneWidget);
      expect(
        find.descendant(of: _chip('r1'), matching: find.byIcon(Icons.check)),
        findsNothing,
      );

      await tester.tap(_chip('r2'));
      await tester.pump();
      expect(c.selectedResources, <String>{'r2'});
      expect(
        tester.widget<Material>(_chip('r2')).color,
        edenNeutralSelectedFill(t),
      );
      expect(
        find.descendant(of: _chip('r2'), matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      await tester.tap(_chip('r2'));
      await tester.pump();
      expect(c.selectedResources, isEmpty);
    });

    testWidgets('M4: the body is v3 too: the block and the month', (
      tester,
    ) async {
      await _pump(
        tester,
        _mobile(_controller(EdenSchedulerView.day)),
        v3: true,
      );
      expect(find.byKey(EdenSchedulerV3Block.keyFor('a')), findsOneWidget);

      await _pump(
        tester,
        _mobile(_controller(EdenSchedulerView.month)),
        v3: true,
      );
      expect(
        find.byKey(
          const ValueKey<String>('eden-scheduler-v3-month-cell-2026-05-16'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('M5: 2.0 text scale at 360, no overflow', (tester) async {
      await _pump(
        tester,
        _mobile(_controller(EdenSchedulerView.month)),
        v3: true,
        width: 360,
        textScale: 2.0,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_segment('month')).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('M6: no new words', (tester) async {
      await _pump(
        tester,
        _mobile(_controller(EdenSchedulerView.month)),
        v3: true,
      );

      final RegExp allowed = RegExp(
        r'^(Day|Week|Month|Truck \d|Mon|Tue|Wed|Thu|Fri|Sat|Sun|\d{1,2}|'
        r'Replace water heater|Furnace service|Unassigned call|Panel upgrade|'
        r'Quote visit|Site walk|\+\d+( more)?)$',
      );
      final List<String> strings = tester
          .widgetList<Text>(find.byType(Text))
          .map((Text w) => w.data ?? '')
          .toList();
      expect(strings, isNotEmpty);
      expect(strings.where((String s) => !allowed.hasMatch(s)), isEmpty);
    });

    testWidgets('M7: dark mode', (tester) async {
      await _pump(
        tester,
        _mobile(_controller(EdenSchedulerView.day)),
        v3: true,
        mode: Brightness.dark,
      );

      final EdenBrandTokens t = _tokens(Brightness.dark);
      expect(
        tester.widget<Material>(_segment('day')).color,
        edenNeutralSelectedFill(t),
      );
      expect(tester.widget<Text>(find.text('Day')).style!.color, t.text);
      expect(
        edenContrastRatio(
          tester.widget<Text>(find.text('Week')).style!.color!,
          t.elevated,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}
