// EdenFieldJobCard: the Round 6 job card in v3 (eden-ui-flutter#97, TRD 24-08).
// The test list is in the TRD; each case names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _card = ValueKey<String>('eden-field-job-card');
const ValueKey<String> _tag = ValueKey<String>('eden-field-job-card-tag');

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
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: w, child: child),
        ),
      ),
    ),
  ),
);

double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;
  final EdenSurfaceV3Tokens s = EdenSurfaceV3Tokens.of(Brightness.light);

  testWidgets('case 1: customer, detail and card look', (tester) async {
    await _pump(
      tester,
      const EdenFieldJobCard(
        title: 'Riverside Dental',
        detail: '14 Elm St · 10:00–12:00',
      ),
    );
    final Text title = tester.widget<Text>(find.text('Riverside Dental'));
    expect(title.style!.fontSize, 17);
    expect(title.style!.fontWeight, FontWeight.w700);
    expect(title.style!.color, t.text);
    final Text detail = tester.widget<Text>(
      find.text('14 Elm St · 10:00–12:00'),
    );
    expect(detail.style!.fontSize, 15);
    expect(detail.style!.color, t.textSecondary);
    final BoxDecoration d =
        tester.widget<DecoratedBox>(find.byKey(_card)).decoration
            as BoxDecoration;
    expect(d.color, t.surface);
    expect((d.border! as Border).top.color, t.border);
    expect(d.borderRadius, BorderRadius.circular(12));
    expect(d.boxShadow, s.elev1);
  });

  testWidgets('case 2: status row', (tester) async {
    await _pump(
      tester,
      const EdenFieldJobCard(
        status: EdenStatusLabel(
          status: EdenFieldStatus.inProgress,
          label: 'On site',
        ),
        statusMeta: 'Started 10:05',
        title: 'Riverside Dental',
      ),
    );
    expect(find.text('On site'), findsOneWidget);
    final Text meta = tester.widget<Text>(find.text('Started 10:05'));
    expect(meta.style!.fontSize, 14);
    expect(meta.style!.color, t.textSecondary);
    expect(
      tester.getCenter(find.text('On site')).dy,
      closeTo(tester.getCenter(find.text('Started 10:05')).dy, 2),
    );

    await _pump(tester, const EdenFieldJobCard(title: 'Riverside Dental'));
    expect(
      find.byKey(const ValueKey<String>('eden-field-job-card-status')),
      findsNothing,
    );
  });

  testWidgets('case 3: tag ink reads on the lane colour', (tester) async {
    for (final Color lane in <Color>[
      const Color(0xFFB45309),
      const Color(0xFFFDE68A),
      const Color(0xFF1E40AF),
      const Color(0xFFA7F3D0),
    ]) {
      await _pump(
        tester,
        EdenFieldJobCard(
          title: 'Riverside Dental',
          tag: EdenFieldJobTag(label: 'Truck 1', color: lane),
        ),
      );
      final BoxDecoration d =
          tester.widget<DecoratedBox>(find.byKey(_tag)).decoration
              as BoxDecoration;
      expect(d.color, lane);
      expect(d.borderRadius, BorderRadius.circular(4));
      final Text label = tester.widget<Text>(find.text('Truck 1'));
      expect(label.style!.fontWeight, FontWeight.w700);
      expect(label.style!.fontSize, 14);
      expect(_contrast(label.style!.color!, lane), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('case 4: crew beside the tag', (tester) async {
    await _pump(
      tester,
      const EdenFieldJobCard(
        title: 'Riverside Dental',
        tag: EdenFieldJobTag(label: 'Truck 1', color: Color(0xFFB45309)),
        tagMeta: 'Hannah, Marcus',
      ),
    );
    expect(
      tester.getTopLeft(find.text('Hannah, Marcus')).dx,
      greaterThan(tester.getTopRight(find.byKey(_tag)).dx),
    );
    expect(
      tester.getCenter(find.text('Hannah, Marcus')).dy,
      closeTo(tester.getCenter(find.byKey(_tag)).dy, 2),
    );
  });

  testWidgets('case 5: equal-width actions', (tester) async {
    await _pump(
      tester,
      EdenFieldJobCard(
        title: 'Riverside Dental',
        actions: <Widget>[
          OutlinedButton(
            key: const ValueKey<String>('a'),
            onPressed: () {},
            child: const Text('Navigate'),
          ),
          OutlinedButton(
            key: const ValueKey<String>('b'),
            onPressed: () {},
            child: const Text('Message'),
          ),
        ],
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('a'))).width,
      tester.getSize(find.byKey(const ValueKey<String>('b'))).width,
    );
  });

  testWidgets('case 6: tappable card', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    int taps = 0;
    await _pump(
      tester,
      EdenFieldJobCard(
        title: 'Riverside Dental',
        detail: '14 Elm St',
        onTap: () => taps++,
      ),
    );
    await tester.tap(find.text('14 Elm St'));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byKey(_card)).getSemanticsData()
          .flagsCollection.isButton,
      isTrue,
    );

    await _pump(tester, const EdenFieldJobCard(title: 'Riverside Dental'));
    expect(
      tester.getSemantics(find.byKey(_card)).getSemanticsData()
          .flagsCollection.isButton,
      isFalse,
    );
    h.dispose();
  });

  testWidgets('case 7: 320 at text scale 2.0', (tester) async {
    await _pump(
      tester,
      w: 320,
      textScale: 2,
      EdenFieldJobCard(
        status: const EdenStatusLabel(
          status: EdenFieldStatus.scheduled,
          label: 'Scheduled',
        ),
        statusMeta: 'Next stop, 11:30',
        title: 'Riverside Dental Associates of Greater Portland',
        detail: '1400 Congress Street, second floor · 11:30–1:00',
        tag: const EdenFieldJobTag(label: 'Truck 12', color: Color(0xFF1E40AF)),
        tagMeta: 'Hannah, Marcus, Jordan',
        actions: <Widget>[
          OutlinedButton(onPressed: () {}, child: const Text('Navigate')),
          OutlinedButton(onPressed: () {}, child: const Text('Message')),
        ],
        onTap: () {},
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
