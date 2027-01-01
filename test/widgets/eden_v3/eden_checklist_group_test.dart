// EdenChecklistGroup: the Round 6 phase card in v3 (eden-ui-flutter#96,
// TRD 24-07). The test list is in the TRD; each case names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _card = ValueKey<String>('eden-checklist-group');
const ValueKey<String> _head = ValueKey<String>('eden-checklist-group-header');

Future<void> _pump(WidgetTester tester, Widget child, {double w = 390}) =>
    tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: EdenTheme.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: w, child: child),
          ),
        ),
      ),
    );

const List<Widget> _rows = <Widget>[
  SizedBox(key: ValueKey<String>('r0'), height: 48),
  SizedBox(key: ValueKey<String>('r1'), height: 48),
  SizedBox(key: ValueKey<String>('r2'), height: 48),
];

BoxDecoration _deco(WidgetTester tester, Key k) =>
    tester.widget<DecoratedBox>(find.byKey(k)).decoration as BoxDecoration;

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;

  testWidgets('case 1: title and summary', (tester) async {
    await _pump(
      tester,
      const EdenChecklistGroup(title: 'On Site', summary: '2 of 4', children: _rows),
    );
    final Text title = tester.widget<Text>(find.text('On Site'));
    expect(title.style!.fontSize, 16);
    expect(title.style!.fontWeight, FontWeight.w700);
    expect(title.style!.color, t.text);
    final Text sum = tester.widget<Text>(find.text('2 of 4'));
    expect(sum.style!.fontSize, 14);
    expect(sum.style!.color, t.textSecondary);
    expect(
      tester.getTopLeft(find.text('2 of 4')).dx,
      greaterThan(tester.getTopRight(find.text('On Site')).dx),
    );
  });

  testWidgets('case 2: card and header look', (tester) async {
    await _pump(
      tester,
      const EdenChecklistGroup(title: 'On Site', children: _rows),
    );
    final BoxDecoration c = _deco(tester, _card);
    expect(c.color, t.surface);
    expect((c.border! as Border).top.color, t.border);
    expect(c.borderRadius, BorderRadius.circular(12));
    final BoxDecoration h = _deco(tester, _head);
    expect(h.color, t.bg);
    expect((h.border! as Border).bottom.color, t.border);
    // The header sits inside the outline, so its fill never covers it.
    final Rect card = tester.getRect(find.byKey(_card));
    final Rect head = tester.getRect(find.byKey(_head));
    expect(head.left - card.left, 1);
    expect(card.right - head.right, 1);
    expect(head.top - card.top, 1);
  });

  testWidgets('case 3: rows with hairlines between', (tester) async {
    await _pump(
      tester,
      const EdenChecklistGroup(title: 'On Site', children: _rows),
    );
    for (final String k in <String>['r0', 'r1', 'r2']) {
      expect(find.byKey(ValueKey<String>(k)), findsOneWidget);
    }
    expect(
      find.descendant(of: find.byKey(_card), matching: find.byType(Divider)),
      findsNWidgets(2),
    );
  });

  testWidgets('case 4: uncontrolled fold', (tester) async {
    await _pump(
      tester,
      const EdenChecklistGroup(
        title: 'Wrap-up',
        initiallyExpanded: false,
        children: _rows,
      ),
    );
    expect(find.byKey(const ValueKey<String>('r0')), findsNothing);
    await tester.tap(find.byKey(_head));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('r0')), findsOneWidget);
    await tester.tap(find.byKey(_head));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('r0')), findsNothing);
  });

  testWidgets('case 5: controlled', (tester) async {
    final List<bool> asked = <bool>[];
    await _pump(
      tester,
      EdenChecklistGroup(
        title: 'On Site',
        expanded: true,
        onExpandedChanged: asked.add,
        children: _rows,
      ),
    );
    await tester.tap(find.byKey(_head));
    await tester.pumpAndSettle();
    expect(asked, <bool>[false]);
    expect(find.byKey(const ValueKey<String>('r0')), findsOneWidget);
  });

  testWidgets('case 6: header is one expandable button', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(
      tester,
      const EdenChecklistGroup(title: 'On Site', summary: '2 of 4', children: _rows),
    );
    expect(tester.getSize(find.byKey(_head)).height, greaterThanOrEqualTo(48));
    SemanticsData d = tester.getSemantics(find.byKey(_head)).getSemanticsData();
    expect(d.flagsCollection.isButton, isTrue);
    expect(d.flagsCollection.isExpanded.toBoolOrNull(), isTrue);
    expect(d.label, 'On Site, 2 of 4');
    await tester.tap(find.byKey(_head));
    await tester.pumpAndSettle();
    d = tester.getSemantics(find.byKey(_head)).getSemanticsData();
    expect(d.flagsCollection.isExpanded.toBoolOrNull(), isFalse);
    h.dispose();
  });

  testWidgets('case 7: chevron turns', (tester) async {
    await _pump(
      tester,
      const EdenChecklistGroup(
        title: 'On Site',
        initiallyExpanded: false,
        children: _rows,
      ),
    );
    RotationTransition r() => tester.widget<RotationTransition>(
      find.byKey(const ValueKey<String>('eden-checklist-group-chevron')),
    );
    expect(r().turns.value, 0);
    await tester.tap(find.byKey(_head));
    await tester.pumpAndSettle();
    expect(r().turns.value, 0.25);
  });

  testWidgets('case 8: long title at 320', (tester) async {
    await _pump(
      tester,
      w: 320,
      const EdenChecklistGroup(
        title: 'On Site: diagnose and replace the evaporator fan motor',
        summary: '12 of 14',
        children: _rows,
      ),
    );
    final Text title = tester.widget<Text>(
      find.text('On Site: diagnose and replace the evaporator fan motor'),
    );
    expect(title.overflow, TextOverflow.ellipsis);
    expect(title.maxLines, 1);
    expect(find.text('12 of 14'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
