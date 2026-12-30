// EdenBanner under EdenUiV3Style: the approved v3 stylesheet's `.e-banner`,
// inline and never a toast (eden-ui-flutter#88, TRD 24-04).
//
// TEST LIST:
//   1. info and success draw the default: nowFill, 1px nowLine, radius 10
//   2. warning draws late: lateBg, 1px lateEdge, lateInk
//   3. danger draws blocker: urgentBg, no edge, text ink
//   4. message 13px Plus Jakarta; 18px icon in the ink
//   5. the action label is a 48-tall button that fires onAction once
//   6. dismiss is a ghost EdenIconButton named by the platform close tooltip
//   7. without the style the v2 banner is drawn
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _box = ValueKey<String>('eden-banner-v3');

Future<void> _pump(WidgetTester tester, Widget child, {bool v3 = true}) async {
  final ThemeData base = EdenTheme.light();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: v3 ? EdenUiV3Style.attachTo(base) : base,
      home: Scaffold(
        body: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  );
}

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_box)).decoration as BoxDecoration;

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;
  final EdenSurfaceV3Tokens s = EdenSurfaceV3Tokens.of(Brightness.light);

  for (final EdenBannerVariant v in <EdenBannerVariant>[
    EdenBannerVariant.info,
    EdenBannerVariant.success,
  ]) {
    testWidgets('case 1: $v draws the default', (tester) async {
      await _pump(
        tester,
        EdenBanner(
          message: 'Parts arrive at 2',
          variant: v,
          dismissible: false,
        ),
      );
      final BoxDecoration d = _deco(tester);
      expect(d.color, s.nowFill);
      expect((d.border! as Border).top.color, s.nowLine);
      expect(d.borderRadius, BorderRadius.circular(10));
      expect(
        tester.widget<Text>(find.text('Parts arrive at 2')).style!.color,
        t.text,
      );
    });
  }

  testWidgets('case 2: warning draws late', (tester) async {
    await _pump(
      tester,
      const EdenBanner(
        message: 'Running 20 min late',
        variant: EdenBannerVariant.warning,
        dismissible: false,
      ),
    );
    final BoxDecoration d = _deco(tester);
    expect(d.color, s.lateBg);
    expect((d.border! as Border).top.color, s.lateEdge);
    expect(
      tester.widget<Text>(find.text('Running 20 min late')).style!.color,
      s.lateInk,
    );
  });

  testWidgets('case 3: danger draws blocker', (tester) async {
    await _pump(
      tester,
      const EdenBanner(
        message: 'Gate code missing',
        variant: EdenBannerVariant.danger,
        dismissible: false,
      ),
    );
    final BoxDecoration d = _deco(tester);
    expect(d.color, s.urgentBg);
    expect((d.border! as Border).top.color, Colors.transparent);
    expect(
      tester.widget<Text>(find.text('Gate code missing')).style!.color,
      t.text,
    );
  });

  testWidgets('case 4: 13px Plus Jakarta and an 18px icon in the ink', (
    tester,
  ) async {
    await _pump(
      tester,
      const EdenBanner(
        message: 'Running late',
        variant: EdenBannerVariant.warning,
        dismissible: false,
      ),
    );
    final TextStyle st = tester.widget<Text>(find.text('Running late')).style!;
    expect(st.fontSize, 13);
    expect(st.fontFamily, 'packages/$kEdenFontPackage/$kEdenSansFamily');
    final Icon icon = tester.widget<Icon>(find.byType(Icon).first);
    expect(icon.size, 18);
    expect(icon.color, s.lateInk);
  });

  testWidgets('case 5: the action is a 48-tall button', (tester) async {
    int taps = 0;
    await _pump(
      tester,
      EdenBanner(
        message: 'Offline',
        dismissible: false,
        actionLabel: 'View',
        onAction: () => taps++,
      ),
    );
    final Finder action = find.byKey(
      const ValueKey<String>('eden-banner-v3-action'),
    );
    expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
    await tester.tap(action);
    expect(taps, 1);
  });

  testWidgets('case 6: dismiss is a ghost icon button named by the platform', (
    tester,
  ) async {
    int dismissed = 0;
    await _pump(
      tester,
      EdenBanner(message: 'Synced', onDismiss: () => dismissed++),
    );
    final EdenIconButton b = tester.widget<EdenIconButton>(
      find.byType(EdenIconButton),
    );
    expect(b.ghost, isTrue);
    expect(
      b.semanticLabel,
      const DefaultMaterialLocalizations().closeButtonTooltip,
    );
    await tester.tap(find.byType(EdenIconButton));
    expect(dismissed, 1);
  });

  testWidgets('case 7: without the style the v2 banner is drawn', (
    tester,
  ) async {
    await _pump(tester, const EdenBanner(message: 'A'), v3: false);
    expect(find.byKey(_box), findsNothing);
    expect(find.text('A'), findsOneWidget);
  });
}
