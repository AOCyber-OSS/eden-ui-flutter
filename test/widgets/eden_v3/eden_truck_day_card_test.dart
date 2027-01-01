// EdenTruckDayCard (TRD 24-14). The test list is in the TRD; each case names
// its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _card = ValueKey<String>('eden-truck-day-card');
const ValueKey<String> _swatch = ValueKey<String>('eden-truck-day-card-swatch');
const ValueKey<String> _track = ValueKey<String>('eden-truck-day-card-track');
const ValueKey<String> _fill = ValueKey<String>('eden-truck-day-card-fill');

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double w = 390,
  double textScale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: EdenTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(w, 844),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(width: w, child: child),
        ),
      ),
    ),
  ),
);

EdenTruckDayCard _c({Widget? banner, Widget? footer, Widget? action}) =>
    EdenTruckDayCard(
      laneColor: const Color(0xFF2563EB),
      title: 'Truck 2 · Karen Thibodeau',
      action: action,
      meta: 'Heat pump install · day 2 of 3 · Checklist 24 of 48',
      progress: 0.5,
      progressLabel: '50% done',
      banner: banner,
      crew: <EdenTruckDayMember>[
        const EdenTruckDayMember(
          name: 'Dana Ruiz · 2.6 h',
          status: Text('On site'),
        ),
        EdenTruckDayMember(
          name: 'Cody Lavoie · 2.6 h',
          status: const Text('On site'),
          action: OutlinedButton(onPressed: () {}, child: const Text('Reassign')),
        ),
      ],
      footer: footer,
    );

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;
  final EdenSurfaceV3Tokens s = EdenSurfaceV3Tokens.of(Brightness.light);

  testWidgets('case 1: header', (tester) async {
    await _pump(
      tester,
      _c(action: OutlinedButton(onPressed: () {}, child: const Text('Open'))),
    );
    final BoxDecoration sw =
        tester.widget<DecoratedBox>(find.byKey(_swatch)).decoration
            as BoxDecoration;
    expect(sw.color, const Color(0xFF2563EB));
    final Text title = tester.widget<Text>(
      find.text('Truck 2 · Karen Thibodeau'),
    );
    expect(title.style!.fontSize, 15);
    expect(title.style!.fontWeight, FontWeight.w700);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('case 2: meta and progress', (tester) async {
    await _pump(tester, _c());
    final Text meta = tester.widget<Text>(
      find.text('Heat pump install · day 2 of 3 · Checklist 24 of 48'),
    );
    expect(meta.style!.fontSize, 13);
    expect(meta.style!.color, t.textSecondary);
    expect(
      tester.getSize(find.byKey(_fill)).width,
      closeTo(tester.getSize(find.byKey(_track)).width * 0.5, 0.5),
    );
    final BoxDecoration fill =
        tester.widget<DecoratedBox>(find.byKey(_fill)).decoration
            as BoxDecoration;
    expect(
      fill.color,
      edenFieldStatusColors(EdenFieldStatus.done, Brightness.light).dot,
    );
    final SemanticsHandle h = tester.ensureSemantics();
    await tester.pump();
    expect(find.bySemanticsLabel('50% done'), findsOneWidget);
    h.dispose();
  });

  testWidgets('case 3: banner under the progress', (tester) async {
    await _pump(
      tester,
      _c(banner: const SizedBox(key: ValueKey<String>('banner'), height: 20)),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('banner'))).dy,
      greaterThan(tester.getBottomLeft(find.byKey(_track)).dy),
    );
  });

  testWidgets('case 4: crew rows', (tester) async {
    await _pump(tester, _c());
    final Text name = tester.widget<Text>(find.text('Dana Ruiz · 2.6 h'));
    expect(name.style!.fontSize, 15);
    expect(name.style!.fontWeight, FontWeight.w600);
    expect(find.text('On site'), findsNWidgets(2));
    expect(find.text('Reassign'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(_card), matching: find.byType(Divider)),
      findsNWidgets(2),
    );
  });

  testWidgets('case 5: footer last', (tester) async {
    await _pump(
      tester,
      _c(footer: const SizedBox(key: ValueKey<String>('foot'), height: 20)),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('foot'))).dy,
      greaterThan(tester.getTopLeft(find.text('Cody Lavoie · 2.6 h')).dy),
    );
  });

  testWidgets('case 6: card look and narrow layout', (tester) async {
    await _pump(tester, _c());
    final BoxDecoration d =
        tester.widget<DecoratedBox>(find.byKey(_card)).decoration
            as BoxDecoration;
    expect(d.color, t.surface);
    expect((d.border! as Border).top.color, t.border);
    expect(d.borderRadius, BorderRadius.circular(12));
    expect(d.boxShadow, s.elev1);
    await _pump(
      tester,
      w: 320,
      textScale: 2,
      _c(action: OutlinedButton(onPressed: () {}, child: const Text('Open'))),
    );
    expect(tester.takeException(), isNull);
  });
}
