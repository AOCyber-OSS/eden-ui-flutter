// `EdenUndoRow` -- the inline Undo row that replaces a toast
// (eden-ui-flutter#80).
//
// TEST LIST, written before the widget (it is the reviewable artifact):
//
//   1. draws the label and the undo label it was given, and no other text
//   2. the Undo button fires onUndo once; the label area does not
//   3. the Undo target and the row are exactly 48 tall for one line (the
//      floor, above the 44 of both platforms, and no more: a button that
//      expands to fill a loose parent is not a 48 target, it is the screen)
//   4. a screen reader hears a LIVE REGION with the label (what a toast's
//      announcement did) and a separate button with the undo label
//   5. neutral: the row fill is the elevated surface, never an accent, and
//      the Undo ink reaches 4.5:1 on it, in light AND dark
//   6. a null onUndo disables the button: no tap, and not an enabled button
//      to a screen reader (the caller passes null while the undo is running)
//   7. a long label wraps to two lines and ellipsizes at 320 wide and 2.0 text
//      scale without overflowing, and Undo stays whole and 48 tall
//   8. the words are Plus Jakarta Sans via the package font path
//   9. an optional leading icon is drawn when given and absent when not
//
// NO USER-FACING STRING LIVES IN THE WIDGET. The "Undo" below is the test's;
// case 1 also passes a German pair to show that nothing is baked in.
library;

import 'dart:ui' show Tristate;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/ui_oracle/wrap.dart';

const ValueKey<String> _undoKey = ValueKey<String>('eden-undo-row-undo');
const ValueKey<String> _rowKey = ValueKey<String>('eden-undo-row');

Widget _row({
  String label = 'Moved to Thursday 2:00',
  String undoLabel = 'Undo',
  VoidCallback? onUndo,
  bool enabled = true,
  IconData? icon,
}) => EdenUndoRow(
  label: label,
  undoLabel: undoLabel,
  onUndo: enabled ? (onUndo ?? () {}) : null,
  icon: icon,
);

void main() {
  testWidgets('case 1: draws the label and the undo label, and no other text', (
    tester,
  ) async {
    await wrap(
      tester,
      _row(label: 'Auf Donnerstag verschoben', undoLabel: 'Rückgängig'),
      width: 390,
    );

    expect(find.text('Auf Donnerstag verschoben'), findsOneWidget);
    expect(find.text('Rückgängig'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EdenUndoRow),
        matching: find.byType(Text),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('case 2: Undo fires once; the label area does not', (
    tester,
  ) async {
    var undone = 0;
    await wrap(tester, _row(onUndo: () => undone++), width: 390);

    await tester.tap(find.text('Moved to Thursday 2:00'));
    expect(undone, 0);

    await tester.tap(find.byKey(_undoKey));
    expect(undone, 1);
  });

  testWidgets('case 3: the Undo target and the row are exactly 48 tall', (
    tester,
  ) async {
    await wrap(tester, _row(), width: 390);

    // EXACTLY 48, not "at least": the test slot is loose and 800 tall, and a
    // button that expands to fill it (a bare Center does) would pass
    // "at least 48" at 800. One line of label fits inside 48, so the row and
    // the button are the floor and no more.
    final Size undo = tester.getSize(find.byKey(_undoKey));
    expect(undo.width, greaterThanOrEqualTo(48));
    expect(undo.height, kEdenPhoneMinTarget);
    expect(tester.getSize(find.byKey(_rowKey)).height, kEdenPhoneMinTarget);
  });

  testWidgets('case 4: a live region with the label, and an Undo button', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await wrap(tester, _row(), width: 390);

    final SemanticsNode live = tester.getSemantics(
      find.bySemanticsLabel('Moved to Thursday 2:00'),
    );
    expect(live.getSemanticsData().flagsCollection.isLiveRegion, isTrue);

    final SemanticsNode undo = tester.getSemantics(
      find.bySemanticsLabel('Undo'),
    );
    final SemanticsData data = undo.getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  for (final Brightness mode in Brightness.values) {
    testWidgets('case 5: neutral fill, Undo ink 4.5:1 in ${mode.name}', (
      tester,
    ) async {
      await wrap(
        tester,
        _row(),
        width: 390,
        themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      );

      final EdenBrandTokens t = mode == Brightness.dark
          ? EdenBrandTokens.aoDark
          : EdenBrandTokens.aoLight;
      // The row IS the Material: the key sits on it.
      final Material fill = tester.widget<Material>(find.byKey(_rowKey));
      expect(fill.color, t.elevated);
      expect(fill.color, isNot(t.accent));
      expect(fill.color, isNot(t.accent2));

      final Color ink = tester.widget<Text>(find.text('Undo')).style!.color!;
      expect(ink, t.accentTextOn(t.elevated, mode));
      expect(edenContrastRatio(ink, t.elevated), greaterThanOrEqualTo(4.5));
      expect(
        tester.widget<Text>(find.text('Moved to Thursday 2:00')).style!.color,
        t.text,
      );
    });
  }

  testWidgets('case 6: a null onUndo disables the button', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await wrap(tester, _row(enabled: false), width: 390);

    await tester.tap(find.byKey(_undoKey), warnIfMissed: false);
    final SemanticsData data = tester
        .getSemantics(find.bySemanticsLabel('Undo'))
        .getSemanticsData();
    expect(data.flagsCollection.isEnabled, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('case 7: a long label at 320 wide and 2.0 scale, no overflow', (
    tester,
  ) async {
    await wrap(
      tester,
      Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: _row(
            label:
                'Moved to Thursday at 2:00 with the second crew and the '
                'parts delivered to the site the day before',
          ),
        ),
      ),
      width: 320,
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(EdenUndoRow)).width, 320);
    expect(find.textContaining('Moved to Thursday at 2:00'), findsOneWidget);
    expect(
      tester.widget<Text>(find.textContaining('Moved to Thursday')).maxLines,
      2,
    );
    expect(find.text('Undo'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(_undoKey)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('case 8: the words are Plus Jakarta Sans via the package path', (
    tester,
  ) async {
    await wrap(tester, _row(), width: 390);

    for (final String text in <String>['Moved to Thursday 2:00', 'Undo']) {
      expect(
        tester.widget<Text>(find.text(text)).style!.fontFamily,
        kEdenSansFamilyResolved,
        reason: text,
      );
    }
  });

  testWidgets('case 9: a leading icon is drawn when given, absent when not', (
    tester,
  ) async {
    await wrap(tester, _row(), width: 390);
    expect(
      find.descendant(
        of: find.byType(EdenUndoRow),
        matching: find.byType(Icon),
      ),
      findsNothing,
    );

    await wrap(tester, _row(icon: Icons.event_available_outlined), width: 390);
    expect(find.byIcon(Icons.event_available_outlined), findsOneWidget);
  });
}
