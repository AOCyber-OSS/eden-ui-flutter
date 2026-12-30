// EdenCard under EdenUiV3Style: the approved v3 stylesheet's `.e-card`
// (eden-ui-flutter#88, TRD 24-03).
//
// TEST LIST:
//   1. surface fill, 1px border token, radius 12, elev-1 shadow (light, dark)
//   2. default padding 16; the caller's padding wins
//   3. title 16 w700 in text, subtitle 12.5 in textSecondary, Plus Jakarta;
//      a child replaces them, as in v2
//   4. onTap fires once; onLongPress fires (interactive)
//   5. keyboard focus draws the focus ring; no ring unfocused; the ring
//      takes no layout, so a tappable card is as wide as a plain one
//   6. gradient / glass / image are ignored under v3
//   7. without EdenUiV3Style the v2 card is drawn
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _box = ValueKey<String>('eden-card-v3');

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
        body: Center(child: SizedBox(width: 320, child: child)),
      ),
    ),
  );
}

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_box)).decoration as BoxDecoration;

void main() {
  for (final Brightness mode in Brightness.values) {
    testWidgets('case 1: the v3 card box ($mode)', (tester) async {
      await _pump(tester, const EdenCard(title: 'Riverside'), mode: mode);
      final EdenBrandTokens t = mode == Brightness.dark
          ? EdenBrandTokens.aoDark
          : EdenBrandTokens.aoLight;
      final BoxDecoration d = _deco(tester);
      expect(d.color, t.surface);
      expect((d.border! as Border).top.color, t.border);
      expect((d.border! as Border).top.width, 1);
      expect(d.borderRadius, BorderRadius.circular(12));
      expect(d.boxShadow, EdenSurfaceV3Tokens.of(mode).elev1);
    });
  }

  testWidgets('case 2: padding 16 by default; the caller wins', (tester) async {
    await _pump(tester, const EdenCard(title: 'A'));
    expect(
      tester.getTopLeft(find.text('A')) - tester.getTopLeft(find.byKey(_box)),
      const Offset(16, 16),
    );
    await _pump(tester, const EdenCard(title: 'A', padding: EdgeInsets.all(8)));
    expect(
      tester.getTopLeft(find.text('A')) - tester.getTopLeft(find.byKey(_box)),
      const Offset(8, 8),
    );
  });

  testWidgets('case 3: title and subtitle type; a child replaces them', (
    tester,
  ) async {
    await _pump(
      tester,
      const EdenCard(title: 'Riverside', subtitle: '2 stops left'),
    );
    final TextStyle title = tester.widget<Text>(find.text('Riverside')).style!;
    expect(title.fontSize, 16);
    expect(title.fontWeight, FontWeight.w700);
    expect(title.color, EdenBrandTokens.aoLight.text);
    expect(title.fontFamily, 'packages/$kEdenFontPackage/$kEdenSansFamily');
    final TextStyle sub = tester.widget<Text>(find.text('2 stops left')).style!;
    expect(sub.fontSize, 12.5);
    expect(sub.color, EdenBrandTokens.aoLight.textSecondary);

    await _pump(
      tester,
      const EdenCard(title: 'Riverside', child: Text('custom')),
    );
    expect(find.text('custom'), findsOneWidget);
    expect(find.text('Riverside'), findsNothing);
  });

  testWidgets('case 4: tap and long press', (tester) async {
    int taps = 0;
    int longs = 0;
    await _pump(tester, EdenCard(title: 'A', onTap: () => taps++));
    await tester.tap(find.byKey(_box));
    expect(taps, 1);
    await _pump(
      tester,
      EdenCard.interactive(
        title: 'A',
        onTap: () => taps++,
        onLongPress: () => longs++,
      ),
    );
    await tester.longPress(find.byKey(_box));
    expect(longs, 1);
  });

  testWidgets('case 5: keyboard focus draws the ring', (tester) async {
    await _pump(tester, EdenCard(title: 'A', onTap: () {}));
    BoxDecoration ring() =>
        tester
                .widget<DecoratedBox>(
                  find.byKey(const ValueKey<String>('eden-card-v3-focus')),
                )
                .decoration
            as BoxDecoration;
    expect((ring().border! as Border).top.color, Colors.transparent);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      (ring().border! as Border).top.color,
      EdenSurfaceV3Tokens.of(Brightness.light).focusRing,
    );
    expect(tester.getSize(find.byKey(_box)).width, 320);
  });

  testWidgets('case 6: gradient, glass and image are ignored', (tester) async {
    await _pump(
      tester,
      const EdenCard(title: 'A', gradient: true, glass: true),
    );
    expect(_deco(tester).gradient, isNull);
    expect(_deco(tester).color, EdenBrandTokens.aoLight.surface);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('case 7: without the style the v2 card is drawn', (tester) async {
    await _pump(tester, const EdenCard(title: 'A'), v3: false);
    expect(find.byKey(_box), findsNothing);
    expect(find.text('A'), findsOneWidget);
  });
}
