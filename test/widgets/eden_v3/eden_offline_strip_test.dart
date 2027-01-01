// EdenOfflineStrip: the Round 6 offline strip in v3 (eden-ui-flutter#95,
// TRD 24-06). The test list is in the TRD; each case names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _strip = ValueKey<String>('eden-offline-strip');

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double w = 390,
  Brightness mode = Brightness.light,
  double textScale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: mode == Brightness.dark ? EdenTheme.dark() : EdenTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(w, 844),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: w, child: child),
        ),
      ),
    ),
  ),
);

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_strip)).decoration
        as BoxDecoration;

TextSpan _span(WidgetTester tester) {
  final RichText rt = tester.widget<RichText>(
    find.descendant(
      of: find.byKey(const ValueKey<String>('eden-offline-strip-line')),
      matching: find.byType(RichText),
    ),
  );
  return rt.text as TextSpan;
}

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;
  final EdenSurfaceV3Tokens s = EdenSurfaceV3Tokens.of(Brightness.light);

  testWidgets('case 1: title bold, default icon', (tester) async {
    await _pump(tester, const EdenOfflineStrip(title: 'Working offline'));
    TextSpan? title;
    _span(tester).visitChildren((InlineSpan span) {
      if (span is TextSpan && span.text == 'Working offline') title = span;
      return title == null;
    });
    expect(title, isNotNull);
    expect(title!.style!.fontWeight, FontWeight.w600);
    expect(title!.style!.color, t.text);
    final Icon icon = tester.widget<Icon>(find.byIcon(Icons.cloud_off_outlined));
    expect(icon.size, 18);
    expect(icon.color, t.textSecondary);
  });

  testWidgets('case 2: title · detail, ellipsized at 320', (tester) async {
    await _pump(
      tester,
      w: 320,
      const EdenOfflineStrip(
        title: 'Working offline',
        detail: '12 changes waiting to send from this phone when it has signal',
        actionLabel: 'View',
      ),
    );
    expect(
      _span(tester).toPlainText(),
      'Working offline · 12 changes waiting to send from this phone when it '
      'has signal',
    );
    final RichText rt = tester.widget<RichText>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('eden-offline-strip-line')),
        matching: find.byType(RichText),
      ),
    );
    expect(rt.maxLines, 1);
    expect(rt.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('case 3: action underlined at the right', (tester) async {
    await _pump(
      tester,
      const EdenOfflineStrip(title: 'Working offline', actionLabel: 'View'),
    );
    final Text view = tester.widget<Text>(find.text('View'));
    expect(view.style!.decoration, TextDecoration.underline);
    expect(view.style!.fontWeight, FontWeight.w600);
    expect(
      tester.getTopRight(find.byKey(_strip)).dx -
          tester.getTopRight(find.text('View')).dx,
      16,
    );
  });

  testWidgets('case 4: fill and border, light and dark', (tester) async {
    await _pump(tester, const EdenOfflineStrip(title: 'Working offline'));
    BoxDecoration d = _deco(tester);
    expect(d.color, s.selectedFill);
    expect((d.border! as Border).bottom.color, t.border);

    await _pump(
      tester,
      mode: Brightness.dark,
      const EdenOfflineStrip(title: 'Working offline'),
    );
    await tester.pumpAndSettle();
    d = _deco(tester);
    expect(d.color, EdenSurfaceV3Tokens.of(Brightness.dark).selectedFill);
    expect((d.border! as Border).bottom.color, EdenBrandTokens.aoDark.border);
  });

  testWidgets('case 5: tappable is one 48 button', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    int taps = 0;
    await _pump(
      tester,
      EdenOfflineStrip(
        title: 'Working offline',
        detail: '3 changes waiting',
        actionLabel: 'View',
        onTap: () => taps++,
      ),
    );
    expect(tester.getSize(find.byKey(_strip)).height, greaterThanOrEqualTo(48));
    await tester.tap(find.byKey(_strip));
    expect(taps, 1);
    final SemanticsData data = tester
        .getSemantics(find.byKey(_strip))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.label, 'Working offline, 3 changes waiting, View');
    h.dispose();
  });

  testWidgets('case 6: without onTap, not a button', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(tester, const EdenOfflineStrip(title: 'Working offline'));
    expect(tester.getSize(find.byKey(_strip)).height, greaterThanOrEqualTo(44));
    final SemanticsData data = tester
        .getSemantics(find.byKey(_strip))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isFalse);
    h.dispose();
  });

  testWidgets('case 7: a given icon replaces the default', (tester) async {
    await _pump(
      tester,
      const EdenOfflineStrip(title: 'Sending', icon: Icons.sync),
    );
    expect(find.byIcon(Icons.sync), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_outlined), findsNothing);
  });

  testWidgets('case 8: text scale 2.0 at 320', (tester) async {
    await _pump(
      tester,
      w: 320,
      textScale: 2,
      EdenOfflineStrip(
        title: 'Working offline',
        detail: '3 changes waiting',
        actionLabel: 'View',
        onTap: () {},
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
