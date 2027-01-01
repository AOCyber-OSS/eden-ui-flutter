// EdenTruckDayBoard: the v3 day-by-truck board (eden-ui-flutter#99,
// TRD 24-09). The test list is in the TRD; each case names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _board = ValueKey<String>('eden-truck-day-board');
const ValueKey<String> _grid = ValueKey<String>('eden-truck-day-board-grid');

final DateTime _day = DateTime(2026, 12, 10);
DateTime _at(int h, [int m = 0]) => DateTime(2026, 12, 10, h, m);

const List<EdenSchedulerResource> _trucks = <EdenSchedulerResource>[
  EdenSchedulerResource(id: 't2', name: 'Truck 2', color: Color(0xFF2563EB)),
  EdenSchedulerResource(id: 't3', name: 'Truck 3', color: Color(0xFF059669)),
  EdenSchedulerResource(id: 't4', name: 'Truck 4', color: Color(0xFFB45309)),
];

final List<EdenSchedulerEvent> _events = <EdenSchedulerEvent>[
  EdenSchedulerEvent(
    id: 'heat',
    title: 'Heat pump install',
    start: _at(7, 30),
    end: _at(11, 30),
    resourceIds: const <String>['t2'],
  ),
  EdenSchedulerEvent(
    id: 'svc',
    title: 'Annual service',
    start: _at(8),
    end: _at(9, 30),
    color: const Color(0xFF7C3AED),
    resourceIds: const <String>['t3'],
  ),
  EdenSchedulerEvent(
    id: 'other-truck',
    title: 'Not on the board',
    start: _at(9),
    end: _at(10),
    resourceIds: const <String>['t9'],
  ),
  EdenSchedulerEvent(
    id: 'other-day',
    title: 'Tomorrow',
    start: DateTime(2026, 12, 11, 9),
    end: DateTime(2026, 12, 11, 10),
    resourceIds: const <String>['t2'],
  ),
];

Future<void> _pump(WidgetTester tester, Widget child, {double w = 390}) =>
    tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: EdenTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(width: w, child: child),
          ),
        ),
      ),
    );

EdenTruckDayBoard _b({
  DateTime? now,
  List<EdenSchedulerResource> trucks = _trucks,
  List<EdenSchedulerEvent>? events,
  ValueChanged<EdenSchedulerEvent>? onEventTap,
  List<EdenTruckDaySlot> slots = const <EdenTruckDaySlot>[],
  String Function(int hour)? hourLabel,
}) => EdenTruckDayBoard(
  day: _day,
  trucks: trucks,
  events: events ?? _events,
  now: now,
  laneMeta: (EdenSchedulerResource r) => '${r.name} meta',
  onEventTap: onEventTap,
  openSlots: slots,
  hourLabel: hourLabel,
);

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;

  testWidgets('case 1: hour labels', (tester) async {
    await _pump(tester, _b(hourLabel: (int h) => 'h$h'));
    for (int h = 7; h < 17; h++) {
      expect(find.text('h$h'), findsOneWidget);
    }
    expect(find.text('h17'), findsNothing);
    final double gridTop = tester.getTopLeft(find.byKey(_grid)).dy;
    expect(tester.getTopLeft(find.text('h9')).dy - gridTop, 2 * 64 + 4);
    final double colRight = tester.getTopLeft(find.byKey(_grid)).dx + 56;
    expect(colRight - tester.getTopRight(find.text('h9')).dx, 8);

    await _pump(tester, _b());
    expect(find.text('7:00 AM'), findsOneWidget);
  });

  testWidgets('case 2: hour lines', (tester) async {
    await _pump(tester, _b());
    final Finder lines = find.byWidgetPredicate(
      (Widget w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith(
            'eden-truck-day-board-hourline-',
          ),
    );
    expect(lines, findsNWidgets(10));
    final double a = tester
        .getTopLeft(
          find.byKey(const ValueKey<String>('eden-truck-day-board-hourline-8')),
        )
        .dy;
    final double b = tester
        .getTopLeft(
          find.byKey(const ValueKey<String>('eden-truck-day-board-hourline-9')),
        )
        .dy;
    expect(b - a, 64);
    final ColoredBox line = tester.widget<ColoredBox>(
      find.byKey(const ValueKey<String>('eden-truck-day-board-hourline-8')),
    );
    expect(line.color, t.border);
  });

  testWidgets('case 3: lane headers', (tester) async {
    await _pump(tester, _b());
    for (final EdenSchedulerResource r in _trucks) {
      expect(find.text(r.name), findsOneWidget);
      expect(find.text('${r.name} meta'), findsOneWidget);
      final BoxDecoration sw =
          tester
                  .widget<DecoratedBox>(
                    find.byKey(
                      ValueKey<String>('eden-truck-day-board-swatch-${r.id}'),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(sw.color, r.color);
    }
    expect(
      tester.getTopLeft(find.text('Truck 2')).dx,
      lessThan(tester.getTopLeft(find.text('Truck 3')).dx),
    );
  });

  testWidgets('case 4: events placed by time and truck', (tester) async {
    await _pump(tester, _b());
    final double gridTop = tester.getTopLeft(find.byKey(_grid)).dy;
    final Rect heat = tester.getRect(
      find.byKey(EdenSchedulerV3Block.keyFor('heat')),
    );
    expect(heat.top - gridTop, closeTo(0.5 * 64, 1.5));
    expect(heat.height, closeTo(4 * 64, 3));
    final Rect svc = tester.getRect(
      find.byKey(EdenSchedulerV3Block.keyFor('svc')),
    );
    expect(svc.top - gridTop, closeTo(64, 1.5));
    expect(svc.left, greaterThan(heat.right));
    expect(find.text('Not on the board'), findsNothing);
    expect(find.text('Tomorrow'), findsNothing);
  });

  testWidgets('case 5: lane colour fallback', (tester) async {
    await _pump(tester, _b());
    final EdenSchedulerV3Block heat = tester.widget<EdenSchedulerV3Block>(
      find.ancestor(
        of: find.byKey(EdenSchedulerV3Block.keyFor('heat')),
        matching: find.byType(EdenSchedulerV3Block),
      ),
    );
    expect(heat.event.color, const Color(0xFF2563EB));
    final EdenSchedulerV3Block svc = tester.widget<EdenSchedulerV3Block>(
      find.ancestor(
        of: find.byKey(EdenSchedulerV3Block.keyFor('svc')),
        matching: find.byType(EdenSchedulerV3Block),
      ),
    );
    expect(svc.event.color, const Color(0xFF7C3AED));
  });

  testWidgets('case 6: tapping an event', (tester) async {
    final List<String> tapped = <String>[];
    await _pump(
      tester,
      _b(onEventTap: (EdenSchedulerEvent e) => tapped.add(e.id)),
    );
    await tester.tap(find.byKey(EdenSchedulerV3Block.keyFor('svc')));
    expect(tapped, <String>['svc']);
  });

  testWidgets('case 7: now line from the caller', (tester) async {
    await _pump(tester, _b(now: _at(9, 40)));
    final double gridTop = tester.getTopLeft(find.byKey(_grid)).dy;
    final Finder now = find.byKey(EdenSchedulerV3NowLine.nowKey);
    expect(now, findsOneWidget);
    expect(
      tester.getCenter(now).dy - gridTop,
      closeTo((2 + 40 / 60) * 64, 1.5),
    );

    await _pump(tester, _b());
    expect(find.byKey(EdenSchedulerV3NowLine.nowKey), findsNothing);
    await _pump(tester, _b(now: DateTime(2026, 12, 11, 9)));
    expect(find.byKey(EdenSchedulerV3NowLine.nowKey), findsNothing);
    await _pump(tester, _b(now: _at(18)));
    expect(find.byKey(EdenSchedulerV3NowLine.nowKey), findsNothing);
  });

  testWidgets('case 8: open slot', (tester) async {
    int taps = 0;
    await _pump(
      tester,
      _b(
        slots: <EdenTruckDaySlot>[
          EdenTruckDaySlot(
            truckId: 't4',
            start: _at(12),
            end: _at(13),
            label: '+ Book 12:00',
            onTap: () => taps++,
          ),
        ],
      ),
    );
    final double gridTop = tester.getTopLeft(find.byKey(_grid)).dy;
    expect(
      tester.getTopLeft(find.text('+ Book 12:00')).dy - gridTop,
      greaterThanOrEqualTo(5 * 64),
    );
    expect(
      tester.getTopLeft(find.text('+ Book 12:00')).dx,
      greaterThan(tester.getTopLeft(find.text('Truck 3')).dx),
    );
    await tester.tap(find.text('+ Book 12:00'));
    expect(taps, 1);
  });

  testWidgets('case 9: many trucks scroll sideways', (tester) async {
    final List<EdenSchedulerResource> many = <EdenSchedulerResource>[
      for (int i = 1; i <= 6; i++)
        EdenSchedulerResource(id: 'x$i', name: 'Truck $i'),
    ];
    await _pump(
      tester,
      w: 390,
      _b(trucks: many, events: const <EdenSchedulerEvent>[]),
    );
    expect(
      find.descendant(
        of: find.byKey(_board),
        matching: find.byType(Scrollable),
      ),
      findsWidgets,
    );
    final double before = tester.getTopLeft(find.text('7:00 AM')).dx;
    await tester.drag(find.text('Truck 2'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('7:00 AM')).dx, before);
    expect(tester.getTopLeft(find.text('Truck 2')).dx, lessThan(150));

    await _pump(tester, _b());
    final double w2 = tester.getSize(find.text('Truck 2')).width;
    expect(w2, greaterThan(0));
  });

  testWidgets('case 10: height and narrow layout', (tester) async {
    await _pump(tester, _b());
    expect(tester.getSize(find.byKey(_grid)).height, 10 * 64);
    await _pump(
      tester,
      w: 320,
      _b(
        trucks: <EdenSchedulerResource>[
          for (int i = 1; i <= 5; i++)
            EdenSchedulerResource(
              id: 'y$i',
              name: 'Truck $i with a long name',
            ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
