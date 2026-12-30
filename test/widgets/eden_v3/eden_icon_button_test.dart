// EdenIconButton: the v3 `.e-iconbtn` (eden-ui-flutter#88, TRD 24-02).
//
// TEST LIST:
//  13. 36x36 box, radius 10, 1px border, surface fill, 18px icon in text colour
//  14. ghost: transparent, no border
//  15. semanticLabel is the tooltip and the screen-reader label
//  16. tap fires once; null onPressed disables
//  17. a touch platform's hit area is 48
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _box = ValueKey<String>('eden-icon-button');

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: EdenTheme.light(),
    home: Scaffold(body: Center(child: child)),
  ),
);

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_box)).decoration as BoxDecoration;

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;

  testWidgets('case 13: the bordered 36 box', (tester) async {
    await _pump(
      tester,
      EdenIconButton(
        icon: Icons.more_horiz,
        semanticLabel: 'More',
        onPressed: () {},
      ),
    );
    expect(tester.getSize(find.byKey(_box)), const Size(36, 36));
    final BoxDecoration d = _deco(tester);
    expect(d.color, t.surface);
    expect((d.border! as Border).top.color, t.border);
    expect(d.borderRadius, BorderRadius.circular(10));
    final Icon icon = tester.widget<Icon>(find.byIcon(Icons.more_horiz));
    expect(icon.size, 18);
    expect(icon.color, t.text);
  });

  testWidgets('case 14: ghost is bare', (tester) async {
    await _pump(
      tester,
      EdenIconButton(
        icon: Icons.close,
        semanticLabel: 'Close',
        ghost: true,
        onPressed: () {},
      ),
    );
    final BoxDecoration d = _deco(tester);
    expect(d.color, Colors.transparent);
    expect(d.border, isNull);
  });

  testWidgets('case 15: the label is the tooltip and the spoken name', (
    tester,
  ) async {
    await _pump(
      tester,
      EdenIconButton(
        icon: Icons.search,
        semanticLabel: 'Suchen',
        onPressed: () {},
      ),
    );
    expect(tester.widget<Tooltip>(find.byType(Tooltip)).message, 'Suchen');
    expect(find.bySemanticsLabel('Suchen'), findsOneWidget);
  });

  testWidgets('case 16: taps once; null disables', (tester) async {
    int taps = 0;
    await _pump(
      tester,
      EdenIconButton(
        icon: Icons.add,
        semanticLabel: 'Add',
        onPressed: () => taps++,
      ),
    );
    await tester.tap(find.byKey(_box));
    expect(taps, 1);
    await _pump(
      tester,
      const EdenIconButton(icon: Icons.add, semanticLabel: 'Add'),
    );
    expect(
      tester.getSemantics(find.byKey(_box)),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
  });

  testWidgets('case 17: 48 hit area on touch', (tester) async {
    await _pump(
      tester,
      EdenIconButton(icon: Icons.add, semanticLabel: 'Add', onPressed: () {}),
    );
    final Size hit = tester.getSize(
      find.byKey(const ValueKey<String>('eden-icon-button-target')),
    );
    expect(hit.width, greaterThanOrEqualTo(48));
    expect(hit.height, greaterThanOrEqualTo(48));
  });
}
