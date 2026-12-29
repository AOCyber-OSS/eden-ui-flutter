// `EdenStatusLabel` -- the v3 status as a dot plus words (eden-ui-flutter#80).
//
// TEST LIST, written before the widget (it is the reviewable artifact):
//
//   1. draws the label it was given, and no other text
//   2. the dot is a 10px circle in the tone's dot colour
//   3. the words are in the tone's ink colour
//   4. each of the five tones draws its own dot
//   5. the dark theme draws the dark pair
//   6. a screen reader gets ONE node, the label: the dot is not announced
//   7. a long label ellipsizes in 160 wide at 2.0 text scale, no overflow
//   8. the words are Plus Jakarta Sans via the package font path
//   9. the existing EdenStatusBadge is untouched: it still draws its chip
//      and its own capitalized words
//
// NO USER-FACING STRING LIVES IN THE WIDGET. Every label below is the
// caller's, so the label is the same in every language an app ships, and
// "Scheduled" is a word the APP says. (The old EdenStatusBadge capitalizes
// its own; that is why it stays as it is.)
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/ui_oracle/wrap.dart';

const ValueKey<String> _dotKey = ValueKey<String>('eden-status-dot');

Widget _label(EdenFieldStatus status, String label) =>
    EdenStatusLabel(status: status, label: label);

Color _dotColor(WidgetTester tester) {
  final DecoratedBox box = tester.widget<DecoratedBox>(find.byKey(_dotKey));
  return (box.decoration as BoxDecoration).color!;
}

void main() {
  testWidgets('case 1: draws the label it was given and no other text', (
    tester,
  ) async {
    await wrap(
      tester,
      _label(EdenFieldStatus.scheduled, 'Terminplan'),
      width: 390,
    );

    expect(find.text('Terminplan'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EdenStatusLabel),
        matching: find.byType(Text),
      ),
      findsOneWidget,
    );
  });

  testWidgets('case 2: the dot is a 10px circle in the tone dot colour', (
    tester,
  ) async {
    await wrap(
      tester,
      _label(EdenFieldStatus.inProgress, 'In progress'),
      width: 390,
    );

    expect(tester.getSize(find.byKey(_dotKey)), const Size(10, 10));
    final BoxDecoration d =
        tester.widget<DecoratedBox>(find.byKey(_dotKey)).decoration
            as BoxDecoration;
    expect(d.shape, BoxShape.circle);
    expect(d.color, const Color(0xFFD97706));
  });

  testWidgets('case 3: the words are in the tone ink colour', (tester) async {
    await wrap(tester, _label(EdenFieldStatus.done, 'Done'), width: 390);

    expect(
      tester.widget<Text>(find.text('Done')).style!.color,
      const Color(0xFF166534),
    );
  });

  testWidgets('case 4: each tone draws its own dot', (tester) async {
    final Map<EdenFieldStatus, Color> seen = <EdenFieldStatus, Color>{};
    for (final EdenFieldStatus s in EdenFieldStatus.values) {
      await wrap(tester, _label(s, s.name), width: 390);
      seen[s] = _dotColor(tester);
    }

    expect(seen.values.toSet().length, EdenFieldStatus.values.length);
    expect(seen[EdenFieldStatus.scheduled], const Color(0xFF3B82F6));
    expect(seen[EdenFieldStatus.waiting], const Color(0xFF78716C));
    expect(seen[EdenFieldStatus.urgent], const Color(0xFFDC2626));
  });

  testWidgets('case 5: the dark theme draws the dark pair', (tester) async {
    await wrap(
      tester,
      _label(EdenFieldStatus.urgent, 'Urgent'),
      width: 390,
      themeMode: ThemeMode.dark,
    );

    final EdenFieldStatusColors dark = edenFieldStatusColors(
      EdenFieldStatus.urgent,
      Brightness.dark,
    );
    expect(_dotColor(tester), dark.dot);
    expect(tester.widget<Text>(find.text('Urgent')).style!.color, dark.ink);
    expect(
      dark.ink,
      isNot(
        edenFieldStatusColors(EdenFieldStatus.urgent, Brightness.light).ink,
      ),
    );
  });

  testWidgets('case 6: a screen reader gets one node, the label', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await wrap(tester, _label(EdenFieldStatus.waiting, 'Waiting'), width: 390);

    expect(find.bySemanticsLabel('Waiting'), findsOneWidget);
    // The dot is a picture of the word. It carries no semantics of its own.
    expect(
      tester.getSemantics(find.byType(EdenStatusLabel)),
      matchesSemantics(label: 'Waiting', isReadOnly: false),
    );
    handle.dispose();
  });

  testWidgets('case 7: 2.0 text scale in 160 wide does not overflow', (
    tester,
  ) async {
    await wrap(
      tester,
      Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: _label(
            EdenFieldStatus.inProgress,
            'In progress, waiting on the second crew to finish',
          ),
        ),
      ),
      width: 160,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(EdenStatusLabel)).width,
      lessThanOrEqualTo(160),
    );
    // Non-vacuous: the words are there, ellipsized to one line.
    expect(find.textContaining('In progress, waiting'), findsOneWidget);
    expect(tester.widget<Text>(find.textContaining('In progress')).maxLines, 1);
  });

  testWidgets('case 8: the words are Plus Jakarta Sans via the package path', (
    tester,
  ) async {
    await wrap(tester, _label(EdenFieldStatus.scheduled, 'Booked'), width: 390);

    final TextStyle style = tester.widget<Text>(find.text('Booked')).style!;
    expect(style.fontFamily, kEdenSansFamilyResolved);
  });

  testWidgets('case 9: the existing EdenStatusBadge is untouched', (
    tester,
  ) async {
    await wrap(
      tester,
      const EdenStatusBadge(status: 'in_progress'),
      width: 390,
    );

    // Its own capitalized words, its chip, and none of the v3 dot.
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.byType(EdenBadge), findsOneWidget);
    expect(find.byKey(_dotKey), findsNothing);
  });
}
