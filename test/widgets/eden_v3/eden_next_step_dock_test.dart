// EdenNextStepDock: the Round 6 phone dock in v3 (eden-ui-flutter#92,
// TRD 24-05). The test list is in the TRD; each case below names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _dock = ValueKey<String>('eden-next-step-dock');
const ValueKey<String> _primary = ValueKey<String>(
  'eden-next-step-dock-primary',
);
const ValueKey<String> _secondary = ValueKey<String>(
  'eden-next-step-dock-secondary',
);
const ValueKey<String> _side = ValueKey<String>('eden-next-step-dock-side');
const ValueKey<String> _note = ValueKey<String>('eden-next-step-dock-note');

ValueKey<String> _seg(int i) =>
    ValueKey<String>('eden-next-step-dock-step-$i');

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
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: w, child: child),
        ),
      ),
    ),
  ),
);

BoxDecoration _deco(WidgetTester tester, Key key) =>
    tester.widget<DecoratedBox>(find.byKey(key)).decoration as BoxDecoration;

const List<EdenDockStep> _steps = <EdenDockStep>[
  EdenDockStep(EdenDockStepState.done, semanticLabel: 'Arrive, done'),
  EdenDockStep(EdenDockStepState.done, semanticLabel: 'Look, done'),
  EdenDockStep(EdenDockStepState.waiting, semanticLabel: 'Photos, waiting'),
  EdenDockStep(EdenDockStepState.current, semanticLabel: 'Sign, now'),
  EdenDockStep(EdenDockStepState.todo, semanticLabel: 'Pay, to do'),
];

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;
  final EdenSurfaceV3Tokens s = EdenSurfaceV3Tokens.of(Brightness.light);

  testWidgets('case 1: the primary alone', (tester) async {
    int taps = 0;
    await _pump(
      tester,
      EdenNextStepDock(
        primary: EdenDockAction(label: 'Start job', onPressed: () => taps++),
      ),
    );
    expect(find.text('Start job'), findsOneWidget);
    expect(tester.getSize(find.byKey(_primary)).height, greaterThanOrEqualTo(56));
    final BoxDecoration d = _deco(tester, _primary);
    expect(d.color, t.accent);
    expect((d.border! as Border).top.color, s.accentEdge);
    expect(d.borderRadius, BorderRadius.circular(12));
    await tester.tap(find.text('Start job'));
    expect(taps, 1);
  });

  testWidgets('case 2: a disabled primary', (tester) async {
    await _pump(
      tester,
      const EdenNextStepDock(primary: EdenDockAction(label: 'Take payment')),
    );
    final Text label = tester.widget<Text>(find.text('Take payment'));
    expect(label.style!.color!.a, closeTo(0.38, 0.01));
    final SemanticsData node = tester
        .getSemantics(find.byKey(_primary))
        .getSemanticsData();
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.flagsCollection.isEnabled.toBoolOrNull(), isNot(true));
    await tester.tap(find.text('Take payment'), warnIfMissed: false);
  });

  testWidgets('case 3: a secondary shares the row', (tester) async {
    int taps = 0;
    await _pump(
      tester,
      EdenNextStepDock(
        primary: EdenDockAction(label: 'Navigate', onPressed: () {}),
        secondary: EdenDockAction(label: 'Call', onPressed: () => taps++),
      ),
    );
    final BoxDecoration d = _deco(tester, _secondary);
    expect(d.color, t.surface);
    expect((d.border! as Border).top.color, t.border);
    expect(
      tester.getSize(find.byKey(_secondary)).width,
      tester.getSize(find.byKey(_primary)).width,
    );
    await tester.tap(find.text('Call'));
    expect(taps, 1);
  });

  testWidgets('case 4: the side button', (tester) async {
    int taps = 0;
    await _pump(
      tester,
      EdenNextStepDock(
        side: EdenDockSideAction(
          icon: Icons.grid_view_outlined,
          semanticLabel: 'Places',
          onPressed: () => taps++,
        ),
        primary: EdenDockAction(label: 'Start job', onPressed: () {}),
      ),
    );
    expect(tester.getSize(find.byKey(_side)), const Size(56, 56));
    expect(find.byTooltip('Places'), findsOneWidget);
    await tester.tap(find.byKey(_side));
    expect(taps, 1);
  });

  testWidgets('case 5: one segment per step, coloured by state', (
    tester,
  ) async {
    await _pump(
      tester,
      EdenNextStepDock(
        progress: const EdenDockProgress(steps: _steps, label: 'Checklist'),
        primary: EdenDockAction(label: 'Sign', onPressed: () {}),
      ),
    );
    final Color done = edenFieldStatusColors(
      EdenFieldStatus.done,
      Brightness.light,
    ).dot;
    expect(_deco(tester, _seg(0)).color, done);
    expect(_deco(tester, _seg(1)).color, done);
    expect(_deco(tester, _seg(3)).color, t.text);
    expect(_deco(tester, _seg(4)).color, t.border);
    // Waiting is dashed: no flat fill.
    expect(_deco(tester, _seg(2)).color, isNull);
    expect(tester.getSize(find.byKey(_seg(3))).height, 8);
    for (final int i in <int>[0, 1, 2, 4]) {
      expect(tester.getSize(find.byKey(_seg(i))).height, 6);
    }
    expect(find.byKey(_seg(5)), findsNothing);
  });

  testWidgets('case 6: each segment reaches a screen reader', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(
      tester,
      EdenNextStepDock(
        progress: const EdenDockProgress(steps: _steps, label: 'Checklist'),
        primary: EdenDockAction(label: 'Sign', onPressed: () {}),
      ),
    );
    for (final EdenDockStep step in _steps) {
      expect(find.bySemanticsLabel(step.semanticLabel), findsOneWidget);
    }
    h.dispose();
  });

  testWidgets('case 7: the label line, ellipsized at 320', (tester) async {
    await _pump(
      tester,
      w: 320,
      EdenNextStepDock(
        progress: const EdenDockProgress(
          steps: _steps,
          label: 'Checklist',
          count: '3 of 5',
          next: 'Now: get the customer signature on the work order',
        ),
        primary: EdenDockAction(label: 'Sign', onPressed: () {}),
      ),
    );
    expect(find.text('Checklist'), findsOneWidget);
    expect(find.text('3 of 5'), findsOneWidget);
    final Text next = tester.widget<Text>(
      find.text('Now: get the customer signature on the work order'),
    );
    expect(next.maxLines, 1);
    expect(next.overflow, TextOverflow.ellipsis);
    final Text label = tester.widget<Text>(find.text('Checklist'));
    expect(label.style!.fontWeight, FontWeight.w700);
    expect(label.style!.color, t.text);
    expect(tester.takeException(), isNull);
  });

  testWidgets('case 8: note tones and icons', (tester) async {
    Future<void> note(EdenDockNote n) => _pump(
      tester,
      EdenNextStepDock(
        note: n,
        primary: EdenDockAction(label: 'Go', onPressed: () {}),
      ),
    );

    await note(
      const EdenDockNote('Needs a signature first', tone: EdenDockNoteTone.blocked),
    );
    expect(_deco(tester, _note).color, s.lateBg);
    expect(
      tester.widget<Text>(find.text('Needs a signature first')).style!.color,
      s.lateInk,
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await note(const EdenDockNote('Ready to pay', tone: EdenDockNoteTone.ready));
    expect(_deco(tester, _note).color, s.nowFill);
    expect(
      tester.widget<Text>(find.text('Ready to pay')).style!.color,
      edenFieldStatusColors(EdenFieldStatus.done, Brightness.light).ink,
    );
    expect(find.byIcon(Icons.check), findsOneWidget);

    await note(const EdenDockNote('2 stops left today'));
    expect(_deco(tester, _note).color, s.selectedFill);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);

    await note(const EdenDockNote('Offline', icon: Icons.cloud_off_outlined));
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);
  });

  testWidgets('case 9: only the action row', (tester) async {
    await _pump(
      tester,
      EdenNextStepDock(
        primary: EdenDockAction(label: 'Go', onPressed: () {}),
      ),
    );
    expect(find.byKey(_note), findsNothing);
    expect(find.byKey(_seg(0)), findsNothing);
  });

  testWidgets('case 10: the container, light and dark', (tester) async {
    await _pump(
      tester,
      EdenNextStepDock(
        primary: EdenDockAction(label: 'Go', onPressed: () {}),
      ),
    );
    BoxDecoration d = _deco(tester, _dock);
    expect(d.color, t.surface);
    expect((d.border! as Border).top.color, t.border);
    expect(d.boxShadow, isNotEmpty);

    await _pump(
      tester,
      mode: Brightness.dark,
      EdenNextStepDock(
        primary: EdenDockAction(label: 'Go', onPressed: () {}),
      ),
    );
    await tester.pumpAndSettle();
    d = _deco(tester, _dock);
    expect(d.color, EdenBrandTokens.aoDark.surface);
    expect((d.border! as Border).top.color, EdenBrandTokens.aoDark.border);
  });

  testWidgets('case 11: text scale 2.0 at 320 lays out', (tester) async {
    await _pump(
      tester,
      w: 320,
      textScale: 2,
      EdenNextStepDock(
        progress: const EdenDockProgress(
          steps: _steps,
          label: 'Checklist',
          count: '3 of 5',
          next: 'Now: signature',
        ),
        note: const EdenDockNote(
          'Needs a signature before payment',
          tone: EdenDockNoteTone.blocked,
        ),
        side: EdenDockSideAction(
          icon: Icons.grid_view_outlined,
          semanticLabel: 'Places',
          onPressed: () {},
        ),
        primary: EdenDockAction(label: 'Get signature', onPressed: () {}),
        secondary: EdenDockAction(label: 'Call customer', onPressed: () {}),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('case 12: every target is at least 48', (tester) async {
    await _pump(
      tester,
      EdenNextStepDock(
        side: EdenDockSideAction(
          icon: Icons.grid_view_outlined,
          semanticLabel: 'Places',
          onPressed: () {},
        ),
        primary: EdenDockAction(label: 'Go', onPressed: () {}),
        secondary: EdenDockAction(label: 'Call', onPressed: () {}),
      ),
    );
    for (final Key k in <Key>[_side, _primary, _secondary]) {
      expect(tester.getSize(find.byKey(k)).height, greaterThanOrEqualTo(48));
    }
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
