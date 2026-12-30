// The opt-in v3 look of the scheduler's MONTH view (eden-ui-flutter#80).
//
// OPT-IN IS THE SAME THEME EXTENSION as the time grid: `EdenSchedulerV3Style`.
// A month view under a theme without it draws exactly what it drew before; the
// existing scheduler_month_view_test.dart runs unchanged and is half the
// proof, the PNG shasums (base vs branch) are the other half.
//
// TEST LIST, written before the implementation (it is the reviewable artifact):
//
//   opt-in
//   1. no extension: the v2 month (primary-coloured today circle, 16px chips
//      with a 2px edge, no v3 cell)
//
//   the look
//   2. v3 type: the weekday header and the day numbers are Plus Jakarta Sans,
//      the header in muted page text at 4.5:1 on the page (light and dark)
//   3. today is marked NEUTRALLY: the number sits in a circle filled with the
//      page text colour (never the theme primary, which is AO gold) and is
//      drawn in the page colour at 4.5:1; no other day has the circle
//   4. the selected day (focusedDate) is the neutral selected fill, never
//      primary at low alpha; the others have no fill
//   5. an event chip is a lane tint with a 4px left edge, same lane rules as
//      the time grid: lane-1 EEF4E5 on 4D7C0F, an unknown lane derives its
//      tint over the surface, no lane is a stone edge on the elevated
//      surface (never primary), and dark derives over the dark surface
//   6. a chip's words are the page text colour in v3 type, 4.5:1 on its tint
//   7. narrow cells (under 80 wide) draw lane dots, stone for no lane
//
//   targets
//   8. every day cell is at least 48 x 48 at 390 wide
//   9. in a short slot the rows are held at 48 and the grid scrolls: no
//      overflow, no cell under 48
//  10. a tap on a day fires onDateSelected with that date, and a screen reader
//      hears the same "Select m/d/yyyy" button the v2 cell announces
//  11. a tap on a chip fires onEventTap with the event and not the day; a dot
//      is an INDICATOR, not a target: a tap on it selects the day
//
//   overflow sheet
//  12. "+N more" is drawn in accent text (never a gold fill) and opens a sheet
//      whose rows are lane-tint blocks with a 4px edge, at least 48 tall; a
//      row pops the sheet and fires onEventTap
//
//   environment
//  13. 2.0 text scale at 1000 and at 390: no overflow stripe
//  14. NO NEW WORDS: every string the v3 month draws is a weekday, a day
//      number, an event title, a "+N" count or the sheet title v2 already had
//  15. dark mode: the day numbers are the dark text colour and the header
//      holds 4.5:1 on the dark page
//  16. a chip and the "+N more" row are at least 24 tall (WCAG 2.5.8)
//  17. at 390 no tappable node is under 48 (the dots carry no tap of their
//      own), with an onEventTap wired
//  18. a chip's words start clear of its 4px edge (found on the first render:
//      the edge is painted inside the box, so a 4px inset touched it)
//  19. today is matched by DATE, not by instant: the mobile composite hands the
//      month `clock()` with its time of day, which never equalled a midnight
//      cell (found on the mobile story's render: no day was marked)
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _focused = DateTime(2026, 5, 20);
final DateTime _today = DateTime(2026, 5, 16);

const Color _lane1 = Color(0xFF4D7C0F);
const Color _blue = Color(0xFF1D4ED8);

EdenSchedulerEvent _event(
  String id,
  String title,
  int day, {
  int hour = 9,
  Color? color,
  String? description,
}) => EdenSchedulerEvent(
  id: id,
  title: title,
  start: DateTime(2026, 5, day, hour),
  end: DateTime(2026, 5, day, hour + 1),
  color: color,
  description: description,
);

String _dayKey(int day) =>
    'eden-scheduler-v3-month-cell-2026-05-${day.toString().padLeft(2, '0')}';

Finder _cell(int day) => find.byKey(ValueKey<String>(_dayKey(day)));
Finder _chip(String id) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-month-chip-$id'));
Finder _dot(String id) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-month-dot-$id'));
Finder _sheetRow(String id) =>
    find.byKey(ValueKey<String>('eden-scheduler-v3-month-sheet-row-$id'));
Finder _more(int day) => find.byKey(
  ValueKey<String>(
    'eden-scheduler-v3-month-more-2026-05-${day.toString().padLeft(2, '0')}',
  ),
);
Finder _todayMark() =>
    find.byKey(const ValueKey<String>('eden-scheduler-v3-month-today'));

EdenBrandTokens _tokens(Brightness mode) =>
    mode == Brightness.dark ? EdenBrandTokens.aoDark : EdenBrandTokens.aoLight;

BoxDecoration _decoration(WidgetTester tester, Finder f) =>
    tester.widget<DecoratedBox>(f).decoration as BoxDecoration;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required bool v3,
  Brightness mode = Brightness.light,
  double width = 1000,
  double height = 700,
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

Widget _month({
  List<EdenSchedulerEvent> events = const <EdenSchedulerEvent>[],
  ValueChanged<DateTime>? onDateSelected,
  ValueChanged<EdenSchedulerEvent>? onEventTap,
  int maxEventsPerCell = 3,
}) => Builder(
  builder: (BuildContext context) => EdenSchedulerMonthView(
    focusedDate: _focused,
    today: _today,
    events: events,
    isDark: Theme.of(context).brightness == Brightness.dark,
    theme: Theme.of(context),
    onDateSelected: onDateSelected ?? (_) {},
    onEventTap: onEventTap,
    maxEventsPerCell: maxEventsPerCell,
  ),
);

void main() {
  group('opt-in', () {
    testWidgets('case 1: no extension keeps the v2 month', (tester) async {
      await _pump(
        tester,
        _month(events: <EdenSchedulerEvent>[_event('a', 'Heater', 15)]),
        v3: false,
      );

      expect(_cell(16), findsNothing);
      expect(_todayMark(), findsNothing);
      // The v2 today circle: the theme primary.
      final Finder v2Today = find.byWidgetPredicate((Widget w) {
        if (w is! Container) return false;
        final Decoration? d = w.decoration;
        return d is BoxDecoration &&
            d.shape == BoxShape.circle &&
            d.color == EdenTheme.light().colorScheme.primary;
      });
      expect(v2Today, findsOneWidget);
      // The v2 chip: 16px high, a 2px edge.
      final Finder v2Chip = find.byWidgetPredicate((Widget w) {
        if (w is! Container) return false;
        final Decoration? d = w.decoration;
        if (d is! BoxDecoration) return false;
        final BoxBorder? b = d.border;
        return b is Border &&
            b.left.width == 2 &&
            w.constraints?.maxHeight == 16;
      });
      expect(v2Chip, findsOneWidget);
    });
  });

  group('the look', () {
    for (final Brightness mode in Brightness.values) {
      testWidgets('case 2: v3 type and a 4.5:1 header in ${mode.name}', (
        tester,
      ) async {
        await _pump(tester, _month(), v3: true, mode: mode);

        final EdenBrandTokens t = _tokens(mode);
        final TextStyle header = tester.widget<Text>(find.text('Mon')).style!;
        expect(header.fontFamily, kEdenSansFamilyResolved);
        expect(header.color, t.textMuted);
        expect(
          edenContrastRatio(header.color!, t.bg),
          greaterThanOrEqualTo(4.5),
        );
        final TextStyle number = tester
            .widget<Text>(
              find.descendant(of: _cell(21), matching: find.text('21')),
            )
            .style!;
        expect(number.fontFamily, kEdenSansFamilyResolved);
        expect(number.color, t.text);
      });
    }

    testWidgets('case 3: today is a neutral circle, never the primary', (
      tester,
    ) async {
      await _pump(tester, _month(), v3: true);

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      expect(_todayMark(), findsOneWidget);
      final BoxDecoration d = _decoration(tester, _todayMark());
      expect(d.color, t.text);
      expect(d.color, isNot(EdenTheme.light().colorScheme.primary));
      final Text number = tester.widget<Text>(
        find.descendant(of: _todayMark(), matching: find.text('16')),
      );
      expect(number.style!.color, t.bg);
      expect(
        edenContrastRatio(number.style!.color!, d.color!),
        greaterThanOrEqualTo(4.5),
      );
      // Only today carries the circle.
      expect(
        find.descendant(of: _cell(17), matching: _todayMark()),
        findsNothing,
      );
    });

    testWidgets('case 4: the selected day is the neutral selected fill', (
      tester,
    ) async {
      await _pump(tester, _month(), v3: true);

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      expect(_decoration(tester, _cell(20)).color, edenNeutralSelectedFill(t));
      expect(_decoration(tester, _cell(19)).color, isNull);
      expect(_decoration(tester, _cell(21)).color, isNull);
    });

    testWidgets('case 5: a chip is a lane tint with a 4px edge', (
      tester,
    ) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('one', 'Replace heater', 15, color: _lane1),
            _event('blue', 'Panel upgrade', 18, color: _blue),
            _event('none', 'Unassigned call', 19),
          ],
        ),
        v3: true,
      );

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      final BoxDecoration one = _decoration(tester, _chip('one'));
      expect(one.color, const Color(0xFFEEF4E5));
      final Border oneBorder = one.border! as Border;
      expect(oneBorder.left.width, 4);
      expect(oneBorder.left.color, _lane1);
      expect(oneBorder.top, BorderSide.none);
      expect(oneBorder.right, BorderSide.none);

      final BoxDecoration blue = _decoration(tester, _chip('blue'));
      expect(
        blue.color,
        Color.alphaBlend(_blue.withValues(alpha: 0.10), t.surface),
      );
      expect((blue.border! as Border).left.color, _blue);

      final BoxDecoration none = _decoration(tester, _chip('none'));
      expect(none.color, t.elevated);
      expect((none.border! as Border).left.color, const Color(0xFF78716C));
      expect(
        (none.border! as Border).left.color,
        isNot(EdenTheme.light().colorScheme.primary),
      );
    });

    testWidgets('case 5: dark derives the tint over the dark surface', (
      tester,
    ) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('one', 'Replace heater', 15, color: _lane1),
          ],
        ),
        v3: true,
        mode: Brightness.dark,
      );

      expect(
        _decoration(tester, _chip('one')).color,
        Color.alphaBlend(
          _lane1.withValues(alpha: 0.18),
          EdenBrandTokens.aoDark.surface,
        ),
      );
    });

    testWidgets('case 6: chip words are page text in v3 type at 4.5:1', (
      tester,
    ) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('one', 'Replace heater', 15, color: _lane1),
          ],
        ),
        v3: true,
      );

      final TextStyle style = tester
          .widget<Text>(find.text('Replace heater'))
          .style!;
      expect(style.fontFamily, kEdenSansFamilyResolved);
      expect(style.color, EdenBrandTokens.aoLight.text);
      expect(style.fontSize, greaterThanOrEqualTo(11));
      expect(
        edenContrastRatio(style.color!, const Color(0xFFEEF4E5)),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('case 7: narrow cells draw lane dots, stone for no lane', (
      tester,
    ) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('one', 'Replace heater', 15, color: _lane1),
            _event('none', 'Unassigned call', 15, hour: 11),
          ],
        ),
        v3: true,
        width: 390,
        height: 640,
      );

      expect(_chip('one'), findsNothing);
      expect(_decoration(tester, _dot('one')).color, _lane1);
      expect(_decoration(tester, _dot('none')).color, const Color(0xFF78716C));
      expect(_decoration(tester, _dot('one')).shape, BoxShape.circle);
    });
  });

  group('targets', () {
    testWidgets('case 8: every day cell is at least 48 x 48 at 390', (
      tester,
    ) async {
      await _pump(tester, _month(), v3: true, width: 390, height: 640);

      for (int day = 1; day <= 31; day++) {
        final Size size = tester.getSize(_cell(day));
        expect(size.width, greaterThanOrEqualTo(48), reason: 'day $day wide');
        expect(size.height, greaterThanOrEqualTo(48), reason: 'day $day high');
      }
    });

    testWidgets('case 9: a short slot holds the rows at 48 and scrolls', (
      tester,
    ) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('one', 'Replace heater', 15, color: _lane1),
          ],
        ),
        v3: true,
        width: 390,
        height: 200,
      );

      expect(tester.takeException(), isNull);
      for (final int day in <int>[1, 15, 31]) {
        expect(
          tester.getSize(_cell(day)).height,
          greaterThanOrEqualTo(48),
          reason: 'day $day',
        );
      }
      // The last row is below the slot until the grid scrolls.
      expect(tester.getTopLeft(_cell(31)).dy, greaterThan(200));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pump();
      expect(tester.getTopLeft(_cell(31)).dy, lessThan(200));
    });

    testWidgets('case 10: a day tap fires onDateSelected, read as a button', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final List<DateTime> taps = <DateTime>[];
      await _pump(tester, _month(onDateSelected: taps.add), v3: true);

      await tester.tap(_cell(12));
      expect(taps, <DateTime>[DateTime(2026, 5, 12)]);
      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r'^Select 5/12/2026')),
      );
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('case 11: a chip tap and a dot tap fire onEventTap only', (
      tester,
    ) async {
      final List<DateTime> days = <DateTime>[];
      final List<String> events = <String>[];
      final EdenSchedulerEvent a = _event('a', 'Heater', 15, color: _lane1);
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[a],
          onDateSelected: days.add,
          onEventTap: (EdenSchedulerEvent e) => events.add(e.id),
        ),
        v3: true,
      );
      await tester.tap(_chip('a'));
      expect(events, <String>['a']);
      expect(days, isEmpty);

      events.clear();
      days.clear();
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[a],
          onDateSelected: days.add,
          onEventTap: (EdenSchedulerEvent e) => events.add(e.id),
        ),
        v3: true,
        width: 390,
        height: 640,
      );
      await tester.tap(_dot('a'));
      // A dot is an indicator, not a target: the tap is the day's.
      expect(events, isEmpty);
      expect(days, <DateTime>[DateTime(2026, 5, 15)]);
    });
  });

  group('overflow sheet', () {
    List<EdenSchedulerEvent> five() => <EdenSchedulerEvent>[
      for (int i = 0; i < 5; i++)
        _event(
          'm$i',
          'Job $i',
          21,
          hour: 8 + i,
          color: i == 0 ? _lane1 : _blue,
          description: i == 0 ? 'Oak St' : null,
        ),
    ];

    testWidgets('case 12: +N more is accent text and opens v3 rows', (
      tester,
    ) async {
      final List<String> taps = <String>[];
      await _pump(
        tester,
        _month(events: five(), onEventTap: (e) => taps.add(e.id)),
        v3: true,
        height: 800,
      );

      const EdenBrandTokens t = EdenBrandTokens.aoLight;
      final Text more = tester.widget<Text>(find.text('+2 more'));
      expect(more.style!.color, t.accentText);
      expect(more.style!.fontFamily, kEdenSansFamilyResolved);

      await tester.tap(find.text('+2 more'));
      await tester.pumpAndSettle();

      expect(find.text('Events on 5/21/2026'), findsOneWidget);
      for (int i = 0; i < 5; i++) {
        expect(
          tester.getSize(_sheetRow('m$i')).height,
          greaterThanOrEqualTo(48),
          reason: 'row m$i',
        );
      }
      final BoxDecoration row0 = _decoration(tester, _sheetRow('m0'));
      expect(row0.color, const Color(0xFFEEF4E5));
      expect((row0.border! as Border).left.width, 4);
      expect((row0.border! as Border).left.color, _lane1);
      expect(find.text('Oak St'), findsOneWidget);

      await tester.tap(_sheetRow('m3'));
      await tester.pumpAndSettle();
      expect(taps, <String>['m3']);
      expect(find.text('Events on 5/21/2026'), findsNothing);
    });
  });

  group('environment', () {
    for (final double width in <double>[1000, 390]) {
      testWidgets('case 13: 2.0 text scale at $width, no overflow', (
        tester,
      ) async {
        await _pump(
          tester,
          _month(
            events: <EdenSchedulerEvent>[
              _event('one', 'Replace heater', 15, color: _lane1),
              _event('two', 'Furnace', 15, hour: 11, color: _blue),
              _event('three', 'Panel', 15, hour: 13),
              _event('four', 'Quote', 15, hour: 15),
            ],
          ),
          v3: true,
          width: width,
          height: width == 390 ? 640 : 700,
          textScale: 2.0,
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('case 14: no new words', (tester) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('one', 'Replace heater', 15, color: _lane1),
            for (int i = 0; i < 5; i++)
              _event('m$i', 'Job $i', 21, hour: 8 + i),
          ],
        ),
        v3: true,
      );

      final RegExp allowed = RegExp(
        r'^(Mon|Tue|Wed|Thu|Fri|Sat|Sun|\d{1,2}|Replace heater|Job \d|\+\d+( more)?)$',
      );
      final List<String> strings = tester
          .widgetList<Text>(find.byType(Text))
          .map((Text w) => w.data ?? '')
          .toList();
      expect(strings, isNotEmpty);
      expect(strings.where((String s) => !allowed.hasMatch(s)), isEmpty);
    });

    testWidgets('case 16: a chip and the +N more row are at least 24 tall', (
      tester,
    ) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            for (int i = 0; i < 5; i++)
              _event('m$i', 'Job $i', 21, hour: 8 + i, color: _lane1),
          ],
        ),
        v3: true,
        height: 800,
      );

      expect(tester.getSize(_chip('m0')).height, greaterThanOrEqualTo(24));
      expect(tester.getSize(_more(21)).height, greaterThanOrEqualTo(24));
      expect(tester.getSize(_more(21)).width, greaterThanOrEqualTo(24));
    });

    testWidgets('case 17: at 390 no tappable node is under 48', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('a', 'Heater', 15, color: _lane1),
            _event('b', 'Furnace', 15, hour: 11, color: _blue),
            _event('c', 'Panel', 20),
          ],
          onEventTap: (_) {},
        ),
        v3: true,
        width: 390,
        height: 640,
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('case 18: a chip\'s words start clear of its edge', (
      tester,
    ) async {
      await _pump(
        tester,
        _month(
          events: <EdenSchedulerEvent>[
            _event('one', 'Replace heater', 15, color: _lane1),
          ],
        ),
        v3: true,
      );

      final double gap =
          tester.getTopLeft(find.text('Replace heater')).dx -
          tester.getTopLeft(_chip('one')).dx -
          4;
      expect(gap, greaterThanOrEqualTo(4));
    });

    testWidgets('case 19: today is matched by date, not by instant', (
      tester,
    ) async {
      await _pump(
        tester,
        Builder(
          builder: (BuildContext context) => EdenSchedulerMonthView(
            focusedDate: _focused,
            today: DateTime(2026, 5, 16, 8, 20),
            events: const <EdenSchedulerEvent>[],
            isDark: false,
            theme: Theme.of(context),
            onDateSelected: (_) {},
          ),
        ),
        v3: true,
      );

      expect(_todayMark(), findsOneWidget);
      expect(
        find.descendant(of: _todayMark(), matching: find.text('16')),
        findsOneWidget,
      );
    });

    testWidgets('case 15: dark mode is the dark text on the dark page', (
      tester,
    ) async {
      await _pump(tester, _month(), v3: true, mode: Brightness.dark);

      const EdenBrandTokens t = EdenBrandTokens.aoDark;
      expect(
        tester
            .widget<Text>(
              find.descendant(of: _cell(21), matching: find.text('21')),
            )
            .style!
            .color,
        t.text,
      );
      expect(
        edenContrastRatio(
          tester.widget<Text>(find.text('Tue')).style!.color!,
          t.bg,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}
