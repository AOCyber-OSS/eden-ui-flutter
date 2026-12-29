// The opt-in v3 scheduler style (eden-ui-flutter#80): lane-tint event blocks
// with a 4px edge, v3 type, and the now line.
//
// OPT-IN MEANS A THEME EXTENSION. `EdenSchedulerV3Style` attaches to
// `ThemeData.extensions`; a scheduler that finds none draws exactly what it
// drew before, and the existing scheduler tests (day, week, event block, back
// compat) are the proof of that and are run unchanged. Cases 1 and 11 here
// are the differential: the SAME fixtures with and without the extension,
// asserting the v2 look is intact when it is absent and v3 only when present.
//
// TEST LIST, written before the style (it is the reviewable artifact):
//
//   opt-in
//   1. no extension: the block keeps its v2 look (3px edge, no v3 block) and
//      the now line keeps its v2 colour (EdenColors.error, 2px)
//   2. the extension's copyWith and lerp honour the ThemeExtension contract
//
//   the block
//   3. lane-1: tint EEF4E5, a 4px edge in 4D7C0F on the LEFT only, radius 8
//   4. v3 type: the title is Plus Jakarta Sans 13/700 in the page text
//      colour, and the time is a localized clock (24h format when the
//      platform asks), not a string the widget owns
//   5. an event with no lane colour draws the stone edge on the elevated
//      tint, never the theme primary
//   6. an unknown lane colour derives its tint over the surface
//   7. dark: the tint is derived over the DARK surface and the title is the
//      dark text
//   8. a tap fires with the event, and a screen reader hears the title as a
//      button
//
//   the now line
//   9. the now line is a 2px DC2626 line with a 10px dot
//
//   environment
//  10. 2.0 text scale on a 30 minute block does not overflow
//  11. the week view picks the style up too (TimeColumn is shared)
//  12. at 360 and at 1024 wide the day view lays out with no overflow
//  13. the standalone EdenSchedulerEventBlock takes a `style` of its own,
//      and without one it is unchanged
//  14. the hour gutter is v3 too: muted page text in v3 type, 4.5:1 on the
//      page (the v2 gutter is neutral-400 at 2.44:1, which the story oracle
//      caught), and unchanged without the extension
//
// NO USER-FACING STRING LIVES IN THE v3 BLOCK: titles are the event's, the
// clock comes from MaterialLocalizations.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _day = DateTime(2026, 5, 16);

DateTime Function() _clockAt(int h, int m) =>
    () => DateTime(_day.year, _day.month, _day.day, h, m);

final EdenSchedulerEvent _lane1 = EdenSchedulerEvent(
  id: 'lane1',
  title: 'Replace water heater',
  start: DateTime(2026, 5, 16, 9),
  end: DateTime(2026, 5, 16, 10, 30),
  color: const Color(0xFF4D7C0F),
);

final EdenSchedulerEvent _noLane = EdenSchedulerEvent(
  id: 'nolane',
  title: 'Unassigned call',
  start: DateTime(2026, 5, 16, 13),
  end: DateTime(2026, 5, 16, 14, 30),
);

final EdenSchedulerEvent _blue = EdenSchedulerEvent(
  id: 'blue',
  title: 'Panel upgrade',
  start: DateTime(2026, 5, 16, 15),
  end: DateTime(2026, 5, 16, 16, 30),
  color: const Color(0xFF1D4ED8),
);

final EdenSchedulerEvent _short = EdenSchedulerEvent(
  id: 'short',
  title: 'Quick check',
  start: DateTime(2026, 5, 16, 11),
  end: DateTime(2026, 5, 16, 11, 30),
  color: const Color(0xFF4D7C0F),
);

ThemeData _themed(ThemeData base, {required bool v3}) =>
    v3 ? EdenSchedulerV3Style.attachTo(base) : base;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required bool v3,
  Brightness mode = Brightness.light,
  double width = 800,
  double height = 700,
  bool use24Hour = false,
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _themed(EdenTheme.light(), v3: v3),
      darkTheme: _themed(EdenTheme.dark(), v3: v3),
      themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      builder: (BuildContext context, Widget? app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          alwaysUse24HourFormat: use24Hour,
          textScaler: TextScaler.linear(textScale),
        ),
        child: app!,
      ),
      home: Scaffold(
        body: SizedBox(width: width, height: height, child: child),
      ),
    ),
  );
  await tester.pump();
}

Widget _dayView(
  List<EdenSchedulerEvent> events, {
  DateTime Function()? clock,
}) => EdenSchedulerDayView(
  focusedDate: _day,
  events: events,
  clock: clock ?? _clockAt(12, 0),
);

BoxDecoration _decorationOf(WidgetTester tester, Finder finder) =>
    tester.widget<DecoratedBox>(finder).decoration as BoxDecoration;

Finder _v3Block(String id) => find.byKey(EdenSchedulerV3Block.keyFor(id));

/// The v2 block's decorated box: the one DecoratedBox above the title whose
/// border is a 3px left edge.
Finder _v2Block() => find.byWidgetPredicate((Widget w) {
  if (w is! DecoratedBox) return false;
  final Decoration d = w.decoration;
  if (d is! BoxDecoration) return false;
  final BoxBorder? b = d.border;
  return b is Border && b.left.width == 3;
});

void main() {
  group('opt-in', () {
    testWidgets('case 1: no extension keeps the v2 block and now line', (
      tester,
    ) async {
      await _pump(tester, _dayView(<EdenSchedulerEvent>[_lane1]), v3: false);

      expect(_v3Block('lane1'), findsNothing);
      expect(find.byKey(EdenSchedulerV3NowLine.nowKey), findsNothing);
      // The v2 edge: 3px, in the event colour, left only.
      expect(_v2Block(), findsOneWidget);
      final Border border = _decorationOf(tester, _v2Block()).border! as Border;
      expect(border.left.color, const Color(0xFF4D7C0F));
      expect(border.right, BorderSide.none);
      // The v2 now line: EdenColors.error, 2px.
      // Two widgets paint it: the 10px dot and the 2px line.
      final Finder v2Now = find.byWidgetPredicate((Widget w) {
        if (w is! Container) return false;
        if (w.color == EdenColors.error) return true;
        final Decoration? d = w.decoration;
        return d is BoxDecoration && d.color == EdenColors.error;
      });
      expect(v2Now, findsNWidgets(2));
    });

    test('case 2: copyWith and lerp honour the ThemeExtension contract', () {
      const EdenSchedulerV3Style a = EdenSchedulerV3Style();
      expect(a.copyWith(), a);
      const EdenSchedulerV3Style b = EdenSchedulerV3Style(
        lanes: <EdenFieldLane>[],
      );
      expect(a.copyWith(lanes: const <EdenFieldLane>[]), b);
      expect(a.lerp(b, 0), a);
      expect(a.lerp(b, 1), b);
      expect(a.lerp(null, 0.5), a);
    });
  });

  group('the block', () {
    testWidgets('case 3: lane-1 is tint EEF4E5 with a 4px 4D7C0F left edge', (
      tester,
    ) async {
      await _pump(tester, _dayView(<EdenSchedulerEvent>[_lane1]), v3: true);

      final BoxDecoration d = _decorationOf(tester, _v3Block('lane1'));
      expect(d.color, const Color(0xFFEEF4E5));
      final Border border = d.border! as Border;
      expect(border.left.width, 4);
      expect(border.left.color, const Color(0xFF4D7C0F));
      expect(border.top, BorderSide.none);
      expect(border.right, BorderSide.none);
      expect(border.bottom, BorderSide.none);
      expect(d.borderRadius, BorderRadius.circular(8));
    });

    testWidgets('case 4: v3 type, and a localized 24h clock', (tester) async {
      await _pump(
        tester,
        _dayView(<EdenSchedulerEvent>[_lane1]),
        v3: true,
        use24Hour: true,
      );

      final TextStyle title = tester
          .widget<Text>(find.text('Replace water heater'))
          .style!;
      expect(title.fontFamily, kEdenSansFamilyResolved);
      expect(title.fontSize, 13);
      expect(title.fontWeight, FontWeight.w700);
      expect(title.color, EdenBrandTokens.aoLight.text);
      // 9:00 to 10:30, in the platform's 24 hour form: the widget owns no
      // AM or PM.
      expect(find.text('09:00 – 10:30'), findsOneWidget);
    });

    testWidgets('case 5: no lane colour draws the stone edge, not primary', (
      tester,
    ) async {
      await _pump(tester, _dayView(<EdenSchedulerEvent>[_noLane]), v3: true);

      final BoxDecoration d = _decorationOf(tester, _v3Block('nolane'));
      expect((d.border! as Border).left.color, const Color(0xFF78716C));
      expect(d.color, EdenBrandTokens.aoLight.elevated);
    });

    testWidgets('case 6: an unknown lane colour derives its tint', (
      tester,
    ) async {
      await _pump(tester, _dayView(<EdenSchedulerEvent>[_blue]), v3: true);

      final BoxDecoration d = _decorationOf(tester, _v3Block('blue'));
      expect(
        d.color,
        Color.alphaBlend(
          const Color(0xFF1D4ED8).withValues(alpha: 0.10),
          EdenBrandTokens.aoLight.surface,
        ),
      );
      expect((d.border! as Border).left.color, const Color(0xFF1D4ED8));
    });

    testWidgets('case 7: dark derives over the dark surface, dark text', (
      tester,
    ) async {
      await _pump(
        tester,
        _dayView(<EdenSchedulerEvent>[_lane1]),
        v3: true,
        mode: Brightness.dark,
      );

      final BoxDecoration d = _decorationOf(tester, _v3Block('lane1'));
      expect(
        d.color,
        Color.alphaBlend(
          const Color(0xFF4D7C0F).withValues(alpha: 0.18),
          EdenBrandTokens.aoDark.surface,
        ),
      );
      expect(
        tester.widget<Text>(find.text('Replace water heater')).style!.color,
        EdenBrandTokens.aoDark.text,
      );
    });

    testWidgets('case 8: a tap fires with the event, read as a button', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final List<EdenSchedulerEvent> taps = <EdenSchedulerEvent>[];
      await _pump(
        tester,
        EdenSchedulerDayView(
          focusedDate: _day,
          events: <EdenSchedulerEvent>[_lane1],
          clock: _clockAt(12, 0),
          onEventTap: taps.add,
        ),
        v3: true,
      );

      await tester.tap(find.text('Replace water heater'));
      expect(taps, <EdenSchedulerEvent>[_lane1]);
      // The node reads the title first, then the time it is booked for.
      final SemanticsNode node = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r'^Replace water heater')),
      );
      expect(node.label, startsWith('Replace water heater'));
      final SemanticsData data = node.getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });
  });

  group('the now line', () {
    testWidgets('case 9: a 2px DC2626 line with a 10px dot', (tester) async {
      await _pump(
        tester,
        _dayView(<EdenSchedulerEvent>[], clock: _clockAt(11, 0)),
        v3: true,
      );

      expect(find.byKey(EdenSchedulerV3NowLine.nowKey), findsOneWidget);
      expect(
        tester.getSize(find.byKey(EdenSchedulerV3NowLine.dotKey)),
        const Size(10, 10),
      );
      expect(
        tester.getSize(find.byKey(EdenSchedulerV3NowLine.lineKey)).height,
        2,
      );
      expect(
        tester
            .widget<ColoredBox>(find.byKey(EdenSchedulerV3NowLine.lineKey))
            .color,
        const Color(0xFFDC2626),
      );
    });
  });

  group('environment', () {
    testWidgets('case 10: 2.0 text scale on a 30 minute block, no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        _dayView(<EdenSchedulerEvent>[_short]),
        v3: true,
        textScale: 2.0,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Quick check'), findsOneWidget);
    });

    // Two fresh trees, not one re-pumped: MaterialApp animates a theme change,
    // so a second pumpWidget would still be holding the first theme.
    Widget week() => EdenSchedulerWeekView(
      focusedDate: _day,
      mode: EdenSchedulerWeekMode.week,
      events: <EdenSchedulerEvent>[
        EdenSchedulerEvent(
          id: 'wk',
          title: 'Rough-in',
          start: DateTime(2026, 5, 16, 9),
          end: DateTime(2026, 5, 16, 11),
          color: const Color(0xFF4D7C0F),
        ),
      ],
      clock: _clockAt(12, 0),
    );

    testWidgets('case 11: the week view without the style is v2', (
      tester,
    ) async {
      await _pump(tester, week(), v3: false, width: 900);

      expect(_v3Block('wk'), findsNothing);
      expect(find.text('Rough-in'), findsOneWidget);
    });

    testWidgets('case 11: the week view picks the style up', (tester) async {
      await _pump(tester, week(), v3: true, width: 900);

      expect(_v3Block('wk'), findsOneWidget);
      expect(
        _decorationOf(tester, _v3Block('wk')).color,
        const Color(0xFFEEF4E5),
      );
    });

    for (final double width in <double>[360, 1024]) {
      testWidgets('case 12: the day view lays out at $width wide', (
        tester,
      ) async {
        await _pump(
          tester,
          _dayView(<EdenSchedulerEvent>[_lane1, _noLane]),
          v3: true,
          width: width,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Replace water heater'), findsOneWidget);
        expect(
          tester.getSize(_v3Block('lane1')).width,
          lessThanOrEqualTo(width),
        );
      });
    }

    testWidgets('case 13: the standalone block takes its own style', (
      tester,
    ) async {
      Widget block({EdenSchedulerV3Style? style}) => Center(
        child: SizedBox(
          width: 220,
          height: 80,
          child: EdenSchedulerEventBlock(
            event: _lane1,
            height: 80,
            style: style,
          ),
        ),
      );

      await _pump(tester, block(), v3: false);
      expect(_v3Block('lane1'), findsNothing);

      await _pump(
        tester,
        block(style: const EdenSchedulerV3Style()),
        v3: false,
      );
      expect(_v3Block('lane1'), findsOneWidget);
      expect(
        _decorationOf(tester, _v3Block('lane1')).color,
        const Color(0xFFEEF4E5),
      );
    });

    testWidgets('case 14: the hour gutter without the style is v2', (
      tester,
    ) async {
      await _pump(tester, _dayView(<EdenSchedulerEvent>[]), v3: false);

      final TextStyle label = tester.widget<Text>(find.text('8 AM')).style!;
      expect(label.color, EdenColors.neutral[400]);
      expect(label.fontSize, 11);
      expect(label.fontFamily, isNot(kEdenSansFamilyResolved));
    });

    for (final Brightness mode in Brightness.values) {
      testWidgets('case 14: the hour gutter is v3 in ${mode.name}', (
        tester,
      ) async {
        await _pump(
          tester,
          _dayView(<EdenSchedulerEvent>[]),
          v3: true,
          mode: mode,
        );

        final EdenBrandTokens t = mode == Brightness.dark
            ? EdenBrandTokens.aoDark
            : EdenBrandTokens.aoLight;
        final TextStyle label = tester.widget<Text>(find.text('8 AM')).style!;
        expect(label.color, t.textMuted);
        expect(label.fontFamily, kEdenSansFamilyResolved);
        expect(
          edenContrastRatio(label.color!, t.bg),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });
}
