// The opt-in v3 look of the scheduler's SWIMLANE view (eden-ui-flutter#80),
// under `EdenSchedulerV3Style`.
//
// WHAT THIS VIEW IS. The library's swimlane is resources as COLUMNS and dates
// as ROWS (donor `TruckAvailabilityView`): a truck is a column, a day is a row,
// and a cell holds that truck's events for that day. It has no hour axis and
// no time-of-day position, so there is no hour header or now line to restyle;
// the v3 look is the lane tint blocks with a 4px edge, the lane edge on each
// truck's header, v3 type and the neutral marking of today.
//
// OPT-IN is the same theme extension as the time grid. The existing
// scheduler_swimlane_view_test runs unchanged and is half the proof; the PNG
// shasums (base vs branch) are the other half.
//
// TEST LIST, written before the implementation (the reviewable artifact):
//
//   W1. no extension: the v2 swimlane (no v3 header, the 18px 2px-edge bar)
//   W2. a truck's header is a 48px button with a 4px lane edge in the truck's
//       colour (stone for none) and its name in v3 type (13/700 page text); a
//       tap collapses the column to its first letter and hides its events
//   W3. an event is a lane block: tint + 4px edge, the lane being the event's
//       own colour or else its truck's, by the time grid's rules (lane-1
//       hand-picked, any other derives, no lane stone on the elevated surface)
//   W4. a block is at least 24 tall (WCAG 2.5.8) with its title in v3 type
//       (12/600 page text, 4.5:1 on its tint); a tap fires onEventTap
//   W5. today's row is the neutral selected fill with a bold date, the other
//       rows have none (never the primary)
//   W6. availability: blocked is the urgent tone and maintenance the in
//       progress tone, each at 10%; available draws nothing
//   W7. a row grows to hold its busiest cell: no overflow, every block shown;
//       a quiet row stays at the 80 minimum
//   W8. the fallbacks keep their v2 words in v3 type: the width message with a
//       48px "Switch to mobile view" button, and "No resources to display."
//   W9. more trucks than fit scroll sideways: no overflow
//  W10. 2.0 text scale, no overflow
//  W11. NO NEW WORDS: Date, the dated row labels, titles and truck names
//  W12. dark: header and block text are the dark text, the tint derives over
//       the dark surface
//  W13. with room to spare the trucks share it, so the board fills its slot
//       (found on the first render: three 160px trucks left 680px of page
//       beside them); it never narrows a truck under 160
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _day = DateTime(2026, 5, 16);
DateTime _at(int day, int h, [int m = 0]) => DateTime(2026, 5, day, h, m);

const Color _lane1 = Color(0xFF4D7C0F);
const Color _blue = Color(0xFF1D4ED8);
const Color _stone = Color(0xFF78716C);

const List<EdenSchedulerResource> _trucks = <EdenSchedulerResource>[
  EdenSchedulerResource(id: 'r1', name: 'Truck 1', color: _lane1),
  EdenSchedulerResource(id: 'r2', name: 'Truck 2', color: _blue),
  EdenSchedulerResource(id: 'r3', name: 'Truck 3'),
];

EdenSchedulerEvent _event(
  String id,
  String title,
  int day,
  List<String> resources, {
  Color? color,
  int hour = 9,
}) => EdenSchedulerEvent(
  id: id,
  title: title,
  start: _at(day, hour),
  end: _at(day, hour + 1),
  color: color,
  resourceIds: resources,
);

List<EdenSchedulerEvent> _events() => <EdenSchedulerEvent>[
  _event('own', 'Replace heater', 16, <String>['r1'], color: _lane1),
  _event('inherit', 'Panel upgrade', 16, <String>['r2']),
  _event('none', 'Unassigned call', 16, <String>['r3']),
  _event('own-blue', 'Furnace service', 18, <String>['r1'], color: _blue),
];

String _iso(int day) => '2026-05-${day.toString().padLeft(2, '0')}';
Finder _k(String key) => find.byKey(ValueKey<String>(key));
Finder _header(String id) => _k('eden-scheduler-v3-swimlane-header-$id');
Finder _edge(String id) => _k('eden-scheduler-v3-swimlane-edge-$id');
Finder _block(String eventId, String resourceId) =>
    _k('eden-scheduler-v3-swimlane-block-$eventId-$resourceId');
Finder _row(int day) => _k('eden-scheduler-v3-swimlane-row-${_iso(day)}');
Finder _avail(String id) => _k('eden-scheduler-v3-swimlane-availability-$id');

BoxDecoration _decoration(WidgetTester tester, Finder f) =>
    tester.widget<DecoratedBox>(f).decoration as BoxDecoration;

EdenBrandTokens _tokens(Brightness mode) =>
    mode == Brightness.dark ? EdenBrandTokens.aoDark : EdenBrandTokens.aoLight;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required bool v3,
  Brightness mode = Brightness.light,
  double width = 1300,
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

Widget _swimlane({
  List<EdenSchedulerResource> resources = _trucks,
  List<EdenSchedulerEvent>? events,
  List<EdenSchedulerAvailabilityBlock> availability =
      const <EdenSchedulerAvailabilityBlock>[],
  ValueChanged<EdenSchedulerEvent>? onEventTap,
  VoidCallback? onSwitchToMobile,
}) {
  final EdenSchedulerController c = EdenSchedulerController(
    initialView: EdenSchedulerView.swimlane,
    initialDate: _day,
  );
  return EdenSchedulerSwimlaneView(
    controller: c,
    resources: resources,
    events: events ?? _events(),
    availabilityBlocks: availability,
    clock: () => _day,
    onEventTap: onEventTap,
    onSwitchToMobile: onSwitchToMobile,
  );
}

void main() {
  testWidgets('W1: no extension keeps the v2 swimlane', (tester) async {
    await _pump(tester, _swimlane(), v3: false);

    expect(_header('r1'), findsNothing);
    expect(_block('own', 'r1'), findsNothing);
    expect(find.text('Truck 1'), findsOneWidget);
    expect(find.text('Replace heater'), findsOneWidget);
  });

  testWidgets('W2: a 48px header with a lane edge; a tap collapses it', (
    tester,
  ) async {
    await _pump(tester, _swimlane(), v3: true);

    const EdenBrandTokens t = EdenBrandTokens.aoLight;
    for (final String id in <String>['r1', 'r2', 'r3']) {
      expect(tester.getSize(_header(id)).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(_header(id)).width, greaterThanOrEqualTo(48));
    }
    expect(_decoration(tester, _edge('r1')).color, _lane1);
    expect(_decoration(tester, _edge('r2')).color, _blue);
    expect(_decoration(tester, _edge('r3')).color, _stone);
    expect(tester.getSize(_edge('r1')).width, 4);
    final TextStyle name = tester.widget<Text>(find.text('Truck 1')).style!;
    expect(name.fontFamily, kEdenSansFamilyResolved);
    expect(name.fontSize, 13);
    expect(name.fontWeight, FontWeight.w700);
    expect(name.color, t.text);
    expect(
      tester.widget<Text>(find.text('Date')).style!.fontFamily,
      kEdenSansFamilyResolved,
    );

    expect(_block('own', 'r1'), findsOneWidget);
    await tester.tap(_header('r1'));
    await tester.pump();
    expect(_block('own', 'r1'), findsNothing);
    expect(find.text('T'), findsOneWidget);
    await tester.tap(_header('r1'));
    await tester.pump();
    expect(_block('own', 'r1'), findsOneWidget);
  });

  testWidgets('W3: a block is a lane tint with a 4px edge', (tester) async {
    await _pump(tester, _swimlane(), v3: true);

    const EdenBrandTokens t = EdenBrandTokens.aoLight;
    final BoxDecoration own = _decoration(tester, _block('own', 'r1'));
    expect(own.color, const Color(0xFFEEF4E5));
    final Border ownBorder = own.border! as Border;
    expect(ownBorder.left.width, 4);
    expect(ownBorder.left.color, _lane1);
    expect(ownBorder.right, BorderSide.none);

    // No colour of its own: the truck's lane.
    final BoxDecoration inherit = _decoration(tester, _block('inherit', 'r2'));
    expect((inherit.border! as Border).left.color, _blue);
    expect(
      inherit.color,
      Color.alphaBlend(_blue.withValues(alpha: 0.10), t.surface),
    );
    // Its own colour wins over the truck's.
    expect(
      (_decoration(tester, _block('own-blue', 'r1')).border! as Border)
          .left
          .color,
      _blue,
    );
    // No colour and no truck colour: no lane, stone on the elevated surface.
    final BoxDecoration none = _decoration(tester, _block('none', 'r3'));
    expect((none.border! as Border).left.color, _stone);
    expect(none.color, t.elevated);
    expect(
      (none.border! as Border).left.color,
      isNot(EdenTheme.light().colorScheme.primary),
    );
  });

  testWidgets('W4: a 24px block in v3 type; a tap fires onEventTap', (
    tester,
  ) async {
    final List<String> taps = <String>[];
    await _pump(
      tester,
      _swimlane(onEventTap: (EdenSchedulerEvent e) => taps.add(e.id)),
      v3: true,
    );

    expect(
      tester.getSize(_block('own', 'r1')).height,
      greaterThanOrEqualTo(24),
    );
    final TextStyle title = tester
        .widget<Text>(find.text('Replace heater'))
        .style!;
    expect(title.fontFamily, kEdenSansFamilyResolved);
    expect(title.fontSize, 12);
    expect(title.fontWeight, FontWeight.w600);
    expect(title.color, EdenBrandTokens.aoLight.text);
    expect(
      edenContrastRatio(title.color!, const Color(0xFFEEF4E5)),
      greaterThanOrEqualTo(4.5),
    );
    await tester.tap(_block('own', 'r1'));
    expect(taps, <String>['own']);
  });

  testWidgets('W5: today is the neutral selected fill, never the primary', (
    tester,
  ) async {
    await _pump(tester, _swimlane(), v3: true);

    const EdenBrandTokens t = EdenBrandTokens.aoLight;
    expect(_decoration(tester, _row(16)).color, edenNeutralSelectedFill(t));
    expect(_decoration(tester, _row(17)).color, isNull);
    final TextStyle today = tester
        .widget<Text>(find.text('Sat, May 16'))
        .style!;
    expect(today.fontWeight, FontWeight.w700);
    expect(today.color, t.text);
    expect(today.fontFamily, kEdenSansFamilyResolved);
    expect(
      tester.widget<Text>(find.text('Sun, May 17')).style!.fontWeight,
      FontWeight.w500,
    );
  });

  testWidgets('W6: availability is the urgent and in-progress tones at 10%', (
    tester,
  ) async {
    await _pump(
      tester,
      _swimlane(
        availability: <EdenSchedulerAvailabilityBlock>[
          EdenSchedulerAvailabilityBlock(
            id: 'blocked',
            resourceId: 'r1',
            start: _at(17, 0),
            end: _at(17, 23),
            kind: EdenSchedulerAvailabilityKind.blocked,
          ),
          EdenSchedulerAvailabilityBlock(
            id: 'maint',
            resourceId: 'r2',
            start: _at(17, 0),
            end: _at(17, 23),
            kind: EdenSchedulerAvailabilityKind.maintenance,
          ),
          EdenSchedulerAvailabilityBlock(
            id: 'free',
            resourceId: 'r3',
            start: _at(17, 0),
            end: _at(17, 23),
            kind: EdenSchedulerAvailabilityKind.available,
          ),
        ],
      ),
      v3: true,
    );

    expect(
      _decoration(tester, _avail('blocked')).color,
      edenFieldStatusColors(
        EdenFieldStatus.urgent,
        Brightness.light,
      ).dot.withValues(alpha: 0.10),
    );
    expect(
      _decoration(tester, _avail('maint')).color,
      edenFieldStatusColors(
        EdenFieldStatus.inProgress,
        Brightness.light,
      ).dot.withValues(alpha: 0.10),
    );
    expect(_avail('free'), findsNothing);
  });

  testWidgets(
    'W7: a row grows to hold its busiest cell, a quiet one stays 80',
    (tester) async {
      await _pump(
        tester,
        _swimlane(
          events: <EdenSchedulerEvent>[
            for (int i = 0; i < 5; i++)
              _event('busy$i', 'Job $i', 12, <String>['r1'], hour: 8 + i),
          ],
        ),
        v3: true,
        height: 900,
      );

      expect(tester.takeException(), isNull);
      for (int i = 0; i < 5; i++) {
        expect(_block('busy$i', 'r1'), findsOneWidget);
      }
      expect(tester.getSize(_row(12)).height, greaterThan(80));
      expect(tester.getSize(_row(13)).height, 80);
    },
  );

  testWidgets('W8: the fallbacks keep their words in v3 type', (tester) async {
    int switched = 0;
    await _pump(
      tester,
      _swimlane(onSwitchToMobile: () => switched++),
      v3: true,
      width: 800,
    );
    final Text msg = tester.widget<Text>(
      find.text('Swimlane view requires ≥1200pt logical width.'),
    );
    expect(msg.style!.fontFamily, kEdenSansFamilyResolved);
    final Finder button = find.text('Switch to mobile view');
    final Finder filled = find.ancestor(
      of: button,
      matching: find.byType(FilledButton),
    );
    // The button as drawn, not the padded tap target around it.
    expect(
      tester
          .getSize(
            find.descendant(of: filled, matching: find.byType(Material)).first,
          )
          .height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(button);
    expect(switched, 1);

    await _pump(
      tester,
      _swimlane(resources: const <EdenSchedulerResource>[]),
      v3: true,
    );
    expect(
      tester
          .widget<Text>(find.text('No resources to display.'))
          .style!
          .fontFamily,
      kEdenSansFamilyResolved,
    );
  });

  testWidgets('W9: more trucks than fit scroll sideways, no overflow', (
    tester,
  ) async {
    await _pump(
      tester,
      _swimlane(
        resources: <EdenSchedulerResource>[
          for (int i = 0; i < 10; i++)
            EdenSchedulerResource(id: 't$i', name: 'Truck $i', color: _blue),
        ],
        events: const <EdenSchedulerEvent>[],
      ),
      v3: true,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Truck 0'), findsOneWidget);
  });

  testWidgets('W10: 2.0 text scale, no overflow', (tester) async {
    await _pump(tester, _swimlane(), v3: true, textScale: 2.0);

    expect(tester.takeException(), isNull);
    expect(find.text('Truck 1'), findsOneWidget);
  });

  testWidgets('W11: no new words', (tester) async {
    await _pump(tester, _swimlane(), v3: true);

    final RegExp allowed = RegExp(
      r'^(Date|Truck \d|(Mon|Tue|Wed|Thu|Fri|Sat|Sun), (Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec) \d{1,2}|'
      r'Replace heater|Panel upgrade|Unassigned call|Furnace service)$',
    );
    final List<String> strings = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text w) => w.data ?? '')
        .toList();
    expect(strings, isNotEmpty);
    expect(strings.where((String s) => !allowed.hasMatch(s)), isEmpty);
  });

  testWidgets('W13: the trucks share the room, never under 160', (
    tester,
  ) async {
    await _pump(tester, _swimlane(), v3: true, width: 1300);
    double total = 0;
    for (final String id in <String>['r1', 'r2', 'r3']) {
      final double w = tester.getSize(_header(id)).width;
      expect(w, greaterThanOrEqualTo(160));
      total += w;
    }
    expect(total, closeTo(1300 - 120, 0.5));

    await _pump(
      tester,
      _swimlane(
        resources: <EdenSchedulerResource>[
          for (int i = 0; i < 10; i++)
            EdenSchedulerResource(id: 't$i', name: 'Truck $i', color: _blue),
        ],
        events: const <EdenSchedulerEvent>[],
      ),
      v3: true,
    );
    expect(tester.getSize(_header('t0')).width, 160);
  });

  testWidgets('W12: dark is the dark text over a derived tint', (tester) async {
    await _pump(tester, _swimlane(), v3: true, mode: Brightness.dark);

    final EdenBrandTokens t = _tokens(Brightness.dark);
    expect(tester.widget<Text>(find.text('Truck 1')).style!.color, t.text);
    expect(
      tester.widget<Text>(find.text('Replace heater')).style!.color,
      t.text,
    );
    expect(
      _decoration(tester, _block('inherit', 'r2')).color,
      Color.alphaBlend(_blue.withValues(alpha: 0.18), t.surface),
    );
  });
}
