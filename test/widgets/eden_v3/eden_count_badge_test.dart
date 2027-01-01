// EdenCountBadge (TRD 24-13). The test list is in the TRD; each case names
// its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _badge = ValueKey<String>('eden-count-badge');
const ValueKey<String> _child = ValueKey<String>('child');

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: EdenTheme.light(),
    home: Scaffold(body: Center(child: child)),
  ),
);

Widget _b(int count) => EdenCountBadge(
  count: count,
  semanticLabel: '$count new notifications',
  child: const SizedBox(key: _child, width: 40, height: 40),
);

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;

  testWidgets('case 1: look', (tester) async {
    await _pump(tester, _b(3));
    expect(find.text('3'), findsOneWidget);
    final BoxDecoration d =
        tester.widget<DecoratedBox>(find.byKey(_badge)).decoration
            as BoxDecoration;
    expect(d.color, t.danger);
    expect((d.border! as Border).top.color, t.surface);
    expect(tester.widget<Text>(find.text('3')).style!.color, t.onDanger);
    expect(tester.getSize(find.byKey(_badge)).height, greaterThanOrEqualTo(18));
  });

  testWidgets('case 2: top-right corner', (tester) async {
    await _pump(tester, _b(3));
    final Rect c = tester.getRect(find.byKey(_child));
    final Rect b = tester.getRect(find.byKey(_badge));
    expect((b.right - c.right).abs(), lessThanOrEqualTo(8));
    expect((b.top - c.top).abs(), lessThanOrEqualTo(8));
  });

  testWidgets('case 3: caps and zero', (tester) async {
    await _pump(tester, _b(100));
    expect(find.text('99+'), findsOneWidget);
    await _pump(tester, _b(0));
    expect(find.byKey(_badge), findsNothing);
    expect(find.byKey(_child), findsOneWidget);
  });

  testWidgets('case 4: the label reaches a screen reader', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(
      tester,
      EdenCountBadge(
        count: 1,
        semanticLabel: '1 new notification',
        child: Semantics(
          label: 'Account',
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('1 new notification')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Account')), findsOneWidget);
    h.dispose();
  });
}
