// EdenButton under EdenUiV3Style: the approved v3 stylesheet's `.e-btn`
// (eden-ui-flutter#88, TRD 24-02).
//
// TEST LIST:
//   1. primary: accent fill, onAccent ink, 1px accentEdge, w700
//   2. secondary: surface fill, 1px border, text ink, w600, soft shadow
//   3. danger: surface fill, dangerText ink, 1px border
//   4. ghost: transparent, no border, no shadow
//   5. success / warning / dark draw as secondary; an outline primary does too
//   6. sizes: xs/sm 32 (radius 8, 13px), md 36 (radius 10, 14px),
//      lg/xl 44 (15px); pill radius 999
//   7. icons are 18px with a 6px gap, leading and trailing
//   8. null onPressed or disabled: no tap, ink at 38%, not enabled to a
//      screen reader
//   9. loading: a spinner, and no tap
//  10. fullWidth fills its parent
//  11. the label is Plus Jakarta via the package path; no baked-in text
//  12. without EdenUiV3Style the v2 button is drawn
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _box = ValueKey<String>('eden-button-v3');

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Brightness mode = Brightness.light,
  bool v3 = true,
}) async {
  final ThemeData base = mode == Brightness.dark
      ? EdenTheme.dark()
      : EdenTheme.light();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: v3 ? EdenUiV3Style.attachTo(base) : base,
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 300, child: Center(child: child)),
        ),
      ),
    ),
  );
}

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_box)).decoration as BoxDecoration;

TextStyle _label(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

EdenBrandTokens _t(Brightness mode) =>
    mode == Brightness.dark ? EdenBrandTokens.aoDark : EdenBrandTokens.aoLight;

void main() {
  for (final Brightness mode in Brightness.values) {
    testWidgets('case 1: primary ($mode)', (tester) async {
      await _pump(
        tester,
        EdenButton(label: 'Start', onPressed: () {}),
        mode: mode,
      );
      final BoxDecoration d = _deco(tester);
      expect(d.color, _t(mode).accent);
      expect((d.border! as Border).top.color, const Color(0xFFB8923E));
      expect((d.border! as Border).top.width, 1);
      final TextStyle s = _label(tester, 'Start');
      expect(s.color, _t(mode).onAccent);
      expect(s.fontWeight, FontWeight.w700);
    });
  }

  testWidgets('case 2: secondary', (tester) async {
    await _pump(
      tester,
      EdenButton(
        label: 'Later',
        variant: EdenButtonVariant.secondary,
        onPressed: () {},
      ),
    );
    final BoxDecoration d = _deco(tester);
    expect(d.color, EdenBrandTokens.aoLight.surface);
    expect((d.border! as Border).top.color, EdenBrandTokens.aoLight.border);
    expect(d.boxShadow, isNotEmpty);
    final TextStyle s = _label(tester, 'Later');
    expect(s.color, EdenBrandTokens.aoLight.text);
    expect(s.fontWeight, FontWeight.w600);
  });

  testWidgets('case 3: danger', (tester) async {
    await _pump(
      tester,
      EdenButton(
        label: 'Remove',
        variant: EdenButtonVariant.danger,
        onPressed: () {},
      ),
    );
    expect(_deco(tester).color, EdenBrandTokens.aoLight.surface);
    expect(_label(tester, 'Remove').color, EdenBrandTokens.aoLight.dangerText);
  });

  testWidgets('case 4: ghost', (tester) async {
    await _pump(
      tester,
      EdenButton(
        label: 'Skip',
        variant: EdenButtonVariant.ghost,
        onPressed: () {},
      ),
    );
    final BoxDecoration d = _deco(tester);
    expect(d.color, Colors.transparent);
    expect(d.border, isNull);
    expect(d.boxShadow, anyOf(isNull, isEmpty));
  });

  for (final EdenButtonVariant v in <EdenButtonVariant>[
    EdenButtonVariant.success,
    EdenButtonVariant.warning,
    EdenButtonVariant.dark,
  ]) {
    testWidgets('case 5: $v draws as secondary', (tester) async {
      await _pump(
        tester,
        EdenButton(label: 'Go', variant: v, onPressed: () {}),
      );
      expect(_deco(tester).color, EdenBrandTokens.aoLight.surface);
      expect(_label(tester, 'Go').color, EdenBrandTokens.aoLight.text);
    });
  }

  testWidgets('case 5b: an outline primary draws as secondary', (tester) async {
    await _pump(
      tester,
      EdenButton(label: 'Go', outline: true, onPressed: () {}),
    );
    expect(_deco(tester).color, EdenBrandTokens.aoLight.surface);
    expect(_label(tester, 'Go').color, EdenBrandTokens.aoLight.text);
  });

  for (final (EdenButtonSize size, double h, double r, double fs)
      in <(EdenButtonSize, double, double, double)>[
        (EdenButtonSize.xs, 32, 8, 13),
        (EdenButtonSize.sm, 32, 8, 13),
        (EdenButtonSize.md, 36, 10, 14),
        (EdenButtonSize.lg, 44, 10, 15),
        (EdenButtonSize.xl, 44, 10, 15),
      ]) {
    testWidgets('case 6: $size is $h tall, radius $r, $fs px', (tester) async {
      await _pump(
        tester,
        EdenButton(label: 'Go', size: size, onPressed: () {}),
      );
      expect(tester.getSize(find.byKey(_box)).height, h);
      expect(_deco(tester).borderRadius, BorderRadius.circular(r));
      expect(_label(tester, 'Go').fontSize, fs);
    });
  }

  testWidgets('case 6b: pill is fully round', (tester) async {
    await _pump(tester, EdenButton(label: 'Go', pill: true, onPressed: () {}));
    expect(_deco(tester).borderRadius, BorderRadius.circular(999));
  });

  testWidgets('case 7: 18px icons with a 6px gap', (tester) async {
    await _pump(
      tester,
      EdenButton(
        label: 'Go',
        icon: Icons.add,
        trailingIcon: Icons.chevron_right,
        onPressed: () {},
      ),
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.add)).size, 18);
    expect(tester.widget<Icon>(find.byIcon(Icons.chevron_right)).size, 18);
    final double gap =
        tester.getTopLeft(find.text('Go')).dx -
        tester.getTopRight(find.byIcon(Icons.add)).dx;
    expect(gap, 6);
  });

  testWidgets('case 8: disabled cannot be tapped and reads disabled', (
    tester,
  ) async {
    int taps = 0;
    await _pump(
      tester,
      EdenButton(label: 'Go', disabled: true, onPressed: () => taps++),
    );
    await tester.tap(find.byKey(_box), warnIfMissed: false);
    expect(taps, 0);
    expect(_label(tester, 'Go').color!.a, closeTo(0.38, 0.01));
    expect(
      tester.getSemantics(find.byKey(_box)),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    await _pump(tester, const EdenButton(label: 'Go'));
    expect(_label(tester, 'Go').color!.a, closeTo(0.38, 0.01));
  });

  testWidgets('case 8b: enabled taps once', (tester) async {
    int taps = 0;
    await _pump(tester, EdenButton(label: 'Go', onPressed: () => taps++));
    await tester.tap(find.byKey(_box));
    expect(taps, 1);
  });

  testWidgets('case 9: loading shows a spinner and does not tap', (
    tester,
  ) async {
    int taps = 0;
    await _pump(
      tester,
      EdenButton(label: 'Go', loading: true, onPressed: () => taps++),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byKey(_box), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('case 10: fullWidth fills its parent', (tester) async {
    await _pump(
      tester,
      EdenButton(label: 'Go', fullWidth: true, onPressed: () {}),
    );
    expect(tester.getSize(find.byKey(_box)).width, 300);
  });

  testWidgets('case 11: Plus Jakarta through the package path', (tester) async {
    await _pump(tester, EdenButton(label: 'Weiter', onPressed: () {}));
    final TextStyle s = _label(tester, 'Weiter');
    expect(s.fontFamily, 'packages/$kEdenFontPackage/$kEdenSansFamily');
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('case 12: without the style the v2 button is drawn', (
    tester,
  ) async {
    await _pump(tester, EdenButton(label: 'Go', onPressed: () {}), v3: false);
    expect(find.byKey(_box), findsNothing);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
