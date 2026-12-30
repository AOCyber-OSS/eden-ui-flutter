// `EdenChecklistRow` -- the runtime checklist row of Eden UI v3
// (eden-ui-flutter#80).
//
// The library had only the AUTHORING `EdenChecklistBuilder`. This is the row a
// tech uses while DOING a job: a checkbox, a label, an optional "required"
// marker and an optional trailing meta, every word the caller's.
//
// TEST LIST, written before the widget (it is the reviewable artifact):
//
//   words
//   1. draws the label it was given, and no other text when there is no
//      marker and no meta
//   2. the required marker follows the label on the SAME line after a
//      middle dot ("Evaporator fan check · Required"); no dot without a marker
//   3. the trailing meta is drawn at the right edge when given, on one line,
//      and absent otherwise
//   4. nothing is baked in: a German label, marker and meta draw as given
//
//   behaviour
//   5. a tap anywhere on the row (label, box, empty space) calls
//      onChanged(!checked) exactly once, for both checked and unchecked
//   6. a null onChanged is the DISABLED state: a tap does nothing, the label
//      is muted, a checked box still shows its check
//
//   look
//   7. the row is exactly 48 tall for one line and fills the width it is given
//   8. NEUTRAL check: a checked box is filled with the page text colour and
//      the check is the surface colour, never the accent (gold) fill; an
//      unchecked box is a 2px outline reaching 3:1 on the surface; in light
//      and dark
//   9. the marker and the meta reach 4.5:1 on the surface, light and dark
//  10. the words are Plus Jakarta Sans through the package path
//
//   semantics
//  11. ONE node: its label is the label, the marker and the meta joined; it
//      has a checked state, is enabled and has a tap action; disabled is not
//      enabled and has no tap action
//
//   environment
//  12. 320 wide at 2.0 text scale with a long label, marker and meta: no
//      overflow, the label wraps, the meta stays one line, the box stays 24
//
// NO USER-FACING STRING LIVES IN THE WIDGET: the words below are the test's.
library;

import 'dart:ui' show CheckedState, Tristate;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/ui_oracle/wrap.dart';

const ValueKey<String> _rowKey = ValueKey<String>('eden-checklist-row');
const ValueKey<String> _boxKey = ValueKey<String>('eden-checklist-box');

EdenBrandTokens _tokens(Brightness mode) =>
    mode == Brightness.dark ? EdenBrandTokens.aoDark : EdenBrandTokens.aoLight;

Widget _row({
  String label = 'Evaporator fan check',
  bool checked = false,
  ValueChanged<bool>? onChanged,
  bool enabled = true,
  String? requiredLabel,
  String? meta,
}) => EdenChecklistRow(
  label: label,
  checked: checked,
  onChanged: enabled ? (onChanged ?? (bool _) {}) : null,
  requiredLabel: requiredLabel,
  meta: meta,
);

BoxDecoration _boxDecoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_boxKey)).decoration
        as BoxDecoration;

/// The plain text of the label line: a `Text.rich` is one widget.
Finder _line(String plain) => find.text(plain, findRichText: true);

/// The TextSpan the row built for the label line. `Text.rich` wraps it in a
/// span of the ambient default style, which is not the row's to assert on.
TextSpan _labelSpan(WidgetTester tester, String plain) {
  final RichText rich = tester.widget<RichText>(_line(plain));
  return (rich.text as TextSpan).children!.single as TextSpan;
}

void main() {
  testWidgets('case 1: draws the label, and no other text without extras', (
    tester,
  ) async {
    await wrap(tester, _row(), width: 390);

    expect(_line('Evaporator fan check'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EdenChecklistRow),
        matching: find.byType(Text),
      ),
      findsOneWidget,
    );
  });

  testWidgets('case 2: the marker follows the label on one line, after a dot', (
    tester,
  ) async {
    await wrap(tester, _row(requiredLabel: 'Required'), width: 390);
    expect(_line('Evaporator fan check · Required'), findsOneWidget);

    await wrap(tester, _row(), width: 390);
    expect(find.textContaining('·', findRichText: true), findsNothing);
  });

  testWidgets('case 3: the meta is at the right edge when given, else absent', (
    tester,
  ) async {
    await wrap(tester, _row(meta: '4 min'), width: 390);
    expect(find.text('4 min'), findsOneWidget);
    final Rect row = tester.getRect(find.byKey(_rowKey));
    final Rect meta = tester.getRect(find.text('4 min'));
    expect(meta.right, lessThanOrEqualTo(row.right));
    expect(row.right - meta.right, lessThanOrEqualTo(16));
    expect(tester.widget<Text>(find.text('4 min')).maxLines, 1);

    await wrap(tester, _row(), width: 390);
    expect(find.text('4 min'), findsNothing);
  });

  testWidgets('case 4: nothing is baked in, a German row draws as given', (
    tester,
  ) async {
    await wrap(
      tester,
      _row(
        label: 'Verdampferlüfter prüfen',
        requiredLabel: 'Pflicht',
        meta: '4 Min.',
      ),
      width: 390,
    );
    expect(_line('Verdampferlüfter prüfen · Pflicht'), findsOneWidget);
    expect(find.text('4 Min.'), findsOneWidget);
  });

  for (final bool checked in <bool>[false, true]) {
    testWidgets('case 5: a tap anywhere calls onChanged(${!checked}) once', (
      tester,
    ) async {
      final List<bool> calls = <bool>[];
      await wrap(
        tester,
        _row(checked: checked, onChanged: calls.add, meta: '4 min'),
        width: 390,
      );

      await tester.tap(_line('Evaporator fan check'));
      expect(calls, <bool>[!checked]);
      await tester.tap(find.byKey(_boxKey));
      expect(calls, <bool>[!checked, !checked]);
      // The empty space between the label and the meta.
      final Rect row = tester.getRect(find.byKey(_rowKey));
      await tester.tapAt(Offset(row.center.dx, row.center.dy));
      expect(calls.length, 3);
    });
  }

  testWidgets('case 6: a null onChanged is disabled: inert and muted', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await wrap(tester, _row(enabled: false, checked: true), width: 390);

    await tester.tap(_line('Evaporator fan check'), warnIfMissed: false);
    expect(tester.widget<InkWell>(find.byKey(_rowKey)).onTap, isNull);

    final EdenBrandTokens t = _tokens(Brightness.light);
    expect(
      _labelSpan(tester, 'Evaporator fan check').style!.color,
      t.textMuted,
    );
    // A checked box still shows its check.
    expect(find.byIcon(Icons.check), findsOneWidget);

    final SemanticsData data = tester
        .getSemantics(find.bySemanticsLabel('Evaporator fan check'))
        .getSemanticsData();
    expect(data.flagsCollection.isEnabled, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('case 7: exactly 48 tall for one line, and fills the width', (
    tester,
  ) async {
    await wrap(
      tester,
      _row(requiredLabel: 'Required', meta: '4 min'),
      width: 390,
    );

    final Size size = tester.getSize(find.byKey(_rowKey));
    expect(size.height, kEdenPhoneMinTarget);
    expect(size.width, 390);
  });

  for (final Brightness mode in Brightness.values) {
    testWidgets('case 8: neutral check, never gold, in ${mode.name}', (
      tester,
    ) async {
      final EdenBrandTokens t = _tokens(mode);
      final ThemeMode themeMode = mode == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light;

      await wrap(tester, _row(checked: true), width: 390, themeMode: themeMode);
      final BoxDecoration on = _boxDecoration(tester);
      expect(on.color, t.text);
      expect(on.color, isNot(t.accent));
      expect(on.color, isNot(t.accent2));
      expect(tester.getSize(find.byKey(_boxKey)), const Size(24, 24));
      final Icon check = tester.widget<Icon>(find.byIcon(Icons.check));
      expect(check.color, t.surface);
      expect(
        edenContrastRatio(check.color!, on.color!),
        greaterThanOrEqualTo(4.5),
      );

      await wrap(tester, _row(), width: 390, themeMode: themeMode);
      final BoxDecoration off = _boxDecoration(tester);
      expect(off.color, isNull);
      final BorderSide side = (off.border! as Border).top;
      expect(side.width, 2);
      expect(
        edenContrastRatio(side.color, t.surface),
        greaterThanOrEqualTo(3),
        reason: 'an outline is a graphic, SC 1.4.11',
      );
      expect(side.color, isNot(t.accent));
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('case 9: marker and meta reach 4.5:1 in ${mode.name}', (
      tester,
    ) async {
      final EdenBrandTokens t = _tokens(mode);
      await wrap(
        tester,
        _row(requiredLabel: 'Required', meta: '4 min'),
        width: 390,
        themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      );
      final Color meta = tester.widget<Text>(find.text('4 min')).style!.color!;
      expect(edenContrastRatio(meta, t.surface), greaterThanOrEqualTo(4.5));

      final TextSpan root = _labelSpan(
        tester,
        'Evaporator fan check · Required',
      );
      final TextSpan marker = root.children!.last as TextSpan;
      expect(marker.text, 'Required');
      final Color ink = marker.style!.color!;
      expect(edenContrastRatio(ink, t.surface), greaterThanOrEqualTo(4.5));
      expect(root.style!.color, t.text);
    });
  }

  testWidgets('case 10: every word is Plus Jakarta Sans via the package', (
    tester,
  ) async {
    await wrap(
      tester,
      _row(requiredLabel: 'Required', meta: '4 min'),
      width: 390,
    );

    final TextSpan root = _labelSpan(tester, 'Evaporator fan check · Required');
    expect(root.style!.fontFamily, kEdenSansFamilyResolved);
    for (final InlineSpan s in root.children!) {
      final TextStyle? style = (s as TextSpan).style;
      // A span with no style of its own inherits the root's family.
      expect(
        style?.fontFamily ?? root.style!.fontFamily,
        kEdenSansFamilyResolved,
      );
    }
    expect(
      tester.widget<Text>(find.text('4 min')).style!.fontFamily,
      kEdenSansFamilyResolved,
    );
  });

  testWidgets('case 11: one node: joined label, checked, enabled, tap', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await wrap(
      tester,
      _row(checked: true, requiredLabel: 'Required', meta: '4 min'),
      width: 390,
    );

    final SemanticsNode node = tester.getSemantics(
      find.bySemanticsLabel('Evaporator fan check, Required, 4 min'),
    );
    final SemanticsData data = node.getSemanticsData();
    expect(data.flagsCollection.isChecked, CheckedState.isTrue);
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);

    await wrap(tester, _row(), width: 390);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Evaporator fan check'))
          .getSemanticsData()
          .flagsCollection
          .isChecked,
      CheckedState.isFalse,
    );
    handle.dispose();
  });

  testWidgets('case 12: 320 wide at 2.0 scale, long words, no overflow', (
    tester,
  ) async {
    await wrap(
      tester,
      Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: _row(
            label: 'Record the box temperature after the repair is finished',
            requiredLabel: 'Required before sign-off',
            meta: 'Dana, 14:30 on the second visit',
          ),
        ),
      ),
      width: 320,
    );

    expect(tester.takeException(), isNull);
    // The label wraps and is never truncated: no maxLines on it.
    expect(
      tester
          .widget<RichText>(
            _line(
              'Record the box temperature after the repair is finished · '
              'Required before sign-off',
            ),
          )
          .maxLines,
      isNull,
    );
    expect(tester.getSize(find.byKey(_rowKey)).width, 320);
    expect(tester.getSize(find.byKey(_boxKey)), const Size(24, 24));
    expect(
      tester
          .widget<Text>(find.text('Dana, 14:30 on the second visit'))
          .maxLines,
      1,
    );
    expect(
      tester.getSize(find.byKey(_rowKey)).height,
      greaterThan(kEdenPhoneMinTarget),
    );
    expect(
      _line(
        'Record the box temperature after the repair is finished · '
        'Required before sign-off',
      ),
      findsOneWidget,
    );
  });
}
