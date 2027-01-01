// EdenSlotChoiceList and EdenStartTimeGrid (eden-ui-flutter#100, TRD 24-10).
// The test list is in the TRD; each case names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

ValueKey<String> _choice(int i) => ValueKey<String>('eden-slot-choice-$i');
ValueKey<String> _radio(int i) => ValueKey<String>('eden-slot-choice-radio-$i');
ValueKey<String> _chip(int i) => ValueKey<String>('eden-start-time-$i');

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

const List<EdenSlotChoice> _choices = <EdenSlotChoice>[
  EdenSlotChoice(
    title: 'Priya Shah · Truck 4',
    when: 'Fri, Dec 11 · 9:30–11:00 AM',
    tag: 'Suggested',
    reason: 'Open morning, 12 min from the last stop',
  ),
  EdenSlotChoice(
    title: 'Tom Okafor · Truck 3',
    when: 'Fri, Dec 11 · 12:00–1:30 PM',
    reason: 'Same tech as her last visit',
  ),
  EdenSlotChoice(
    title: 'No truck yet',
    when: 'Pick a time window, assign later',
  ),
];

const List<EdenStartTime> _times = <EdenStartTime>[
  EdenStartTime(label: '8:00', sub: 'Robert Gagnon', available: false),
  EdenStartTime(label: '9:30', sub: 'Open'),
  EdenStartTime(label: '10:00', sub: 'Open'),
  EdenStartTime(label: '10:30', sub: 'Open'),
  EdenStartTime(label: '11:00', sub: 'Open'),
];

BoxDecoration _deco(WidgetTester tester, Key k) =>
    tester.widget<DecoratedBox>(find.byKey(k)).decoration as BoxDecoration;

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;
  final EdenSurfaceV3Tokens s = EdenSurfaceV3Tokens.of(Brightness.light);

  testWidgets('case 1: a choice reads in order', (tester) async {
    await _pump(
      tester,
      EdenSlotChoiceList(choices: _choices, selected: 0, onSelected: (_) {}),
    );
    final Text title = tester.widget<Text>(find.text('Priya Shah · Truck 4'));
    expect(title.style!.fontSize, 15);
    expect(title.style!.fontWeight, FontWeight.w700);
    expect(find.text('Suggested'), findsOneWidget);
    final Text reason = tester.widget<Text>(
      find.text('Open morning, 12 min from the last stop'),
    );
    expect(reason.style!.color, t.textSecondary);
    final double yTitle = tester.getTopLeft(find.text('Priya Shah · Truck 4')).dy;
    final double yWhen = tester
        .getTopLeft(find.text('Fri, Dec 11 · 9:30–11:00 AM'))
        .dy;
    final double yReason = tester
        .getTopLeft(find.text('Open morning, 12 min from the last stop'))
        .dy;
    expect(yTitle < yWhen && yWhen < yReason, isTrue);
  });

  testWidgets('case 2: selected look', (tester) async {
    await _pump(
      tester,
      EdenSlotChoiceList(choices: _choices, selected: 1, onSelected: (_) {}),
    );
    final BoxDecoration on = _deco(tester, _choice(1));
    expect(on.color, s.selectedFill);
    expect((on.border! as Border).top.color, t.text);
    final BoxDecoration off = _deco(tester, _choice(0));
    expect(off.color, t.surface);
    expect((off.border! as Border).top.color, t.border);
    expect(_deco(tester, _radio(1)).color, t.text);
    expect(_deco(tester, _radio(0)).color, isNot(t.text));
  });

  testWidgets('case 3: tap selects', (tester) async {
    final List<int> picked = <int>[];
    await _pump(
      tester,
      EdenSlotChoiceList(choices: _choices, selected: 0, onSelected: picked.add),
    );
    await tester.tap(find.text('No truck yet'));
    expect(picked, <int>[2]);
  });

  testWidgets('case 4: radios, 56 tall', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(
      tester,
      EdenSlotChoiceList(choices: _choices, selected: 0, onSelected: (_) {}),
    );
    for (int i = 0; i < _choices.length; i++) {
      expect(tester.getSize(find.byKey(_choice(i))).height,
          greaterThanOrEqualTo(56));
      final SemanticsData d = tester
          .getSemantics(find.byKey(_choice(i)))
          .getSemanticsData();
      expect(d.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(d.flagsCollection.isChecked.name, i == 0 ? 'isTrue' : 'isFalse');
    }
    expect(
      tester.getSemantics(find.byKey(_choice(0))).getSemanticsData().label,
      'Priya Shah · Truck 4, Fri, Dec 11 · 9:30–11:00 AM, Suggested, '
      'Open morning, 12 min from the last stop',
    );
    h.dispose();
  });

  testWidgets('case 5: chips show time and sub, and wrap', (tester) async {
    await _pump(
      tester,
      w: 320,
      EdenStartTimeGrid(times: _times, selected: 1, onSelected: (_) {}),
    );
    final Text time = tester.widget<Text>(find.text('9:30'));
    expect(time.style!.fontSize, 15);
    expect(time.style!.fontWeight, FontWeight.w700);
    expect(tester.widget<Text>(find.text('Robert Gagnon')).style!.fontSize, 12);
    expect(
      tester.getTopLeft(find.byKey(_chip(4))).dy,
      greaterThan(tester.getTopLeft(find.byKey(_chip(0))).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('case 6: taken chips are inert', (tester) async {
    final List<int> picked = <int>[];
    await _pump(
      tester,
      EdenStartTimeGrid(times: _times, selected: 1, onSelected: picked.add),
    );
    await tester.tap(find.text('8:00'), warnIfMissed: false);
    expect(picked, isEmpty);
    final Text taken = tester.widget<Text>(find.text('8:00'));
    expect(taken.style!.color, t.textMuted);
    await tester.tap(find.text('10:00'));
    expect(picked, <int>[2]);
  });

  testWidgets('case 7: selected chip, radios, 48 tall', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(
      tester,
      EdenStartTimeGrid(times: _times, selected: 1, onSelected: (_) {}),
    );
    final BoxDecoration on = _deco(tester, _chip(1));
    expect(on.color, s.selectedFill);
    expect((on.border! as Border).top.color, t.text);
    for (int i = 0; i < _times.length; i++) {
      expect(tester.getSize(find.byKey(_chip(i))).height,
          greaterThanOrEqualTo(48));
      final SemanticsData d = tester
          .getSemantics(find.byKey(_chip(i)))
          .getSemanticsData();
      expect(d.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(d.flagsCollection.isChecked.name, i == 1 ? 'isTrue' : 'isFalse');
    }
    h.dispose();
  });
}
