// EdenListRow: the v3 `.e-listrow` (eden-ui-flutter#88, TRD 24-04).
//
// TEST LIST:
//  13. padding 12/16, gap 12; leading, title, subtitle, trailing in order
//  14. title 14 w600 text, subtitle 12.5 textSecondary, Plus Jakarta
//  15. hairline below in the border colour; none when divider is false
//  16. selected draws selectedFill and reads selected to a screen reader
//  17. onTap fires once; a tappable row is at least 48 tall
//  18. a long title ellipsizes at 320 without overflow
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _box = ValueKey<String>('eden-list-row');

Future<void> _pump(WidgetTester tester, Widget child, {double w = 360}) =>
    tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: EdenTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(width: w, child: child),
          ),
        ),
      ),
    );

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_box)).decoration as BoxDecoration;

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;

  testWidgets('case 13: padding, gap and order', (tester) async {
    await _pump(
      tester,
      const EdenListRow(
        leading: SizedBox(key: ValueKey<String>('lead'), width: 32, height: 32),
        title: 'Riverside Dental',
        subtitle: 'Furnace tune-up',
        trailing: SizedBox(
          key: ValueKey<String>('trail'),
          width: 20,
          height: 20,
        ),
      ),
    );
    final Offset row = tester.getTopLeft(find.byKey(_box));
    final Offset lead = tester.getTopLeft(
      find.byKey(const ValueKey<String>('lead')),
    );
    expect(lead - row, const Offset(16, 12));
    final double gap =
        tester.getTopLeft(find.text('Riverside Dental')).dx -
        tester.getTopRight(find.byKey(const ValueKey<String>('lead'))).dx;
    expect(gap, 12);
    expect(
      tester.getTopLeft(find.text('Furnace tune-up')).dy,
      greaterThan(tester.getTopLeft(find.text('Riverside Dental')).dy),
    );
    expect(
      tester.getTopRight(find.byKey(const ValueKey<String>('trail'))).dx,
      tester.getTopRight(find.byKey(_box)).dx - 16,
    );
  });

  testWidgets('case 14: title and subtitle type', (tester) async {
    await _pump(
      tester,
      const EdenListRow(title: 'Riverside', subtitle: '2 stops'),
    );
    final TextStyle title = tester.widget<Text>(find.text('Riverside')).style!;
    expect(title.fontSize, 14);
    expect(title.fontWeight, FontWeight.w600);
    expect(title.color, t.text);
    expect(title.fontFamily, 'packages/$kEdenFontPackage/$kEdenSansFamily');
    final TextStyle sub = tester.widget<Text>(find.text('2 stops')).style!;
    expect(sub.fontSize, 12.5);
    expect(sub.color, t.textSecondary);
  });

  testWidgets('case 15: hairline below, unless divider is false', (
    tester,
  ) async {
    await _pump(tester, const EdenListRow(title: 'A'));
    final Border b = _deco(tester).border! as Border;
    expect(b.bottom.color, t.border);
    expect(b.bottom.width, 1);
    expect(b.top, BorderSide.none);
    await _pump(tester, const EdenListRow(title: 'A', divider: false));
    expect(_deco(tester).border, isNull);
  });

  testWidgets('case 16: selected fill and semantics', (tester) async {
    await _pump(tester, EdenListRow(title: 'A', selected: true, onTap: () {}));
    expect(
      _deco(tester).color,
      EdenSurfaceV3Tokens.of(Brightness.light).selectedFill,
    );
    expect(
      tester.getSemantics(find.byKey(_box)),
      isSemantics(isButton: true, hasSelectedState: true, isSelected: true),
    );
    await _pump(tester, const EdenListRow(title: 'A'));
    expect(_deco(tester).color, isNull);
  });

  testWidgets('case 17: tap once; at least 48 tall', (tester) async {
    int taps = 0;
    await _pump(tester, EdenListRow(title: 'A', onTap: () => taps++));
    await tester.tap(find.byKey(_box));
    expect(taps, 1);
    expect(tester.getSize(find.byKey(_box)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('case 18: a long title ellipsizes at 320', (tester) async {
    await _pump(
      tester,
      const EdenListRow(
        title:
            'Riverside Dental Associates of Greater Portland, second floor '
            'suite, rear entrance',
        trailing: Icon(Icons.chevron_right),
      ),
      w: 320,
    );
    expect(tester.takeException(), isNull);
    final Text title = tester.widget<Text>(find.textContaining('Riverside'));
    expect(title.overflow, TextOverflow.ellipsis);
  });
}
