// `list/availability-slots` — the bookable slots of one day, and the one thing
// the payload decides: whether pressing one is allowed.
//
// TEST LIST, written before the widget (the reviewable artifact):
//
//   1. fixture 09 verbatim: the day and the payload's timezone, fourteen
//      slots as `HH:MM – HH:MM` in the order sent, and the gap at lunch left
//      as a gap (no slot is invented where the tool sent none)
//   2. an empty `slots` is STATED with the caller's words, and the day and
//      timezone the payload echoes back are still drawn (they are what makes
//      an empty list mean something)
//   3. no actions -> a READ-ONLY list: no tap target at all, callback or not
//   4. `book` granted -> every slot is a button; a press hands back the
//      action (tool id untouched) AND the slot it was pressed on, not the
//      first one
//   5. a null callback and an unknown action id are both inert
//   6. selection is the CALLER's: `selectedStartAt` draws the neutral
//      selected fill (never gold) on that slot only, announced as selected,
//      in light and dark; a time matching no slot selects nothing
//   7. read-only and tappable slots are the same size (granting a control
//      must not move the board)
//   8. no string lives in the widget (a German empty text)
//   9. v3 look in light and dark: brand surface, 4.5:1 ink, Plus Jakarta Sans
//  10. each slot is exactly 48 tall, and 48 wide at the least
//  11. 320 wide at 2.0 text scale and an unbounded height do not overflow
//
// THE FIXTURE IS THE SOURCE. The fourteen slots are transcribed from eden-biz
// `go/internal/agentintent/testdata/09-find_availability-populated.json`,
// recorded from `find_availability(date: 2030-01-07)`. Everything else (the
// empty list, a selection, a non-UTC zone label) is SYNTHETIC test input and
// is labelled where it is built: the recording has one populated day.
//
// There is no recorded refusal for `find_availability` (fixtures 03 and 14
// are the appointment and customer refusals), so no wrong-tenant case is
// asserted here: the tool takes no customer or appointment id to be wrong
// about, and the company comes from the credential, never an argument.
//
// NO USER-FACING STRING LIVES IN THE WIDGET. The empty text below is this
// test's; case 8 passes a German one to prove it.
library;

import 'dart:ui' show Tristate;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/ui_oracle/wrap.dart';

EdenAvailabilitySlot _slot(int hour, int minute, int minutes) =>
    EdenAvailabilitySlot(
      startAt: DateTime.utc(2030, 1, 7, hour, minute),
      endAt: DateTime.utc(
        2030,
        1,
        7,
        hour,
        minute,
      ).add(Duration(minutes: minutes)),
    );

/// Fixture 09's `intent.data`, verbatim: fourteen half-hour slots, 09:00 to
/// 12:00 and 13:00 to 17:00, with nothing between 12:00 and 13:00.
final EdenAvailabilitySlotsData _kFixture09 = EdenAvailabilitySlotsData(
  date: DateTime.utc(2030, 1, 7),
  timezone: 'UTC',
  slots: <EdenAvailabilitySlot>[
    for (int m = 9 * 60; m < 12 * 60; m += 30) _slot(m ~/ 60, m % 60, 30),
    for (int m = 13 * 60; m < 17 * 60; m += 30) _slot(m ~/ 60, m % 60, 30),
  ],
);

/// Fixture 09's `intent.actions`, verbatim.
const List<EdenIntentAction> _kBookGranted = <EdenIntentAction>[
  EdenIntentAction(id: 'book', toolId: 'book_appointment'),
];

const String _kEmpty = 'No times are free on this day.';

Future<void> _pump(
  WidgetTester tester, {
  EdenAvailabilitySlotsData? data,
  String emptyText = _kEmpty,
  List<EdenIntentAction> actions = const <EdenIntentAction>[],
  EdenAvailabilitySlotActionCallback? onAction,
  DateTime? selectedStartAt,
  double width = 390,
  ThemeMode themeMode = ThemeMode.light,
}) => wrap(
  tester,
  EdenAvailabilitySlots(
    data: data ?? _kFixture09,
    emptyText: emptyText,
    actions: actions,
    onAction: onAction,
    selectedStartAt: selectedStartAt,
  ),
  width: width,
  themeMode: themeMode,
);

/// SYNTHETIC. The same day with no slots.
final EdenAvailabilitySlotsData _kEmptyDay = EdenAvailabilitySlotsData(
  date: DateTime.utc(2030, 1, 7),
  timezone: 'UTC',
  slots: const <EdenAvailabilitySlot>[],
);

Finder _slotKey(int index) => find.byKey(ValueKey<String>('eden-slot-$index'));

List<String> _texts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(EdenAvailabilitySlots),
        matching: find.byType(Text),
      ),
    )
    .map((Text t) => t.data ?? t.textSpan!.toPlainText())
    .toList();

int _tapRoutes(WidgetTester tester) {
  final SemanticsHandle handle = tester.ensureSemantics();
  int count = 0;
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().hasAction(SemanticsAction.tap)) count++;
    node.visitChildren((SemanticsNode child) {
      visit(child);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(EdenAvailabilitySlots)));
  handle.dispose();
  return count;
}

const ValueKey<String> _cardKey = ValueKey<String>('eden-availability-slots');

void main() {
  testWidgets('case 1: fixture 09 draws the day, the zone and fourteen slots', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Mon 7 Jan · UTC'), findsOneWidget);

    final List<String> chips = _texts(tester)
        .where((String s) => s.contains(' – '))
        .toList();
    expect(chips.length, 14);
    expect(chips.first, '09:00 – 09:30');
    expect(chips[5], '11:30 – 12:00');
    // The gap is the tool's statement that nothing is bookable at lunch.
    expect(chips[6], '13:00 – 13:30');
    expect(chips.last, '16:30 – 17:00');
    expect(find.textContaining('12:00 – 12:30'), findsNothing);
    expect(find.textContaining('12:30 – 13:00'), findsNothing);
    expect(find.text(_kEmpty), findsNothing);
  });

  testWidgets('case 2: an empty day is stated, and still says which day', (
    tester,
  ) async {
    await _pump(tester, data: _kEmptyDay);

    expect(find.text(_kEmpty), findsOneWidget);
    // The payload echoes `date` and `timezone` back precisely so that an
    // empty list is not an unanchored nothing.
    expect(find.text('Mon 7 Jan · UTC'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('eden-slot-0')),
      findsNothing,
      reason: 'no slot may be drawn that the tool did not send.',
    );
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('case 3: no actions renders a READ-ONLY list', (tester) async {
    int fired = 0;
    await _pump(tester, onAction: (_, __) => fired++);

    expect(find.byType(InkWell), findsNothing);
    expect(_tapRoutes(tester), 0);
    await tester.tap(find.text('09:00 – 09:30'));
    await tester.pump();
    expect(
      fired,
      0,
      reason:
          'an empty intent.actions must render slots nobody can press; a '
          'renderer that offered `book` anyway would invent an '
          'authorization the observation never granted.',
    );
    expect(find.text('09:00 – 09:30'), findsOneWidget);
  });

  testWidgets('case 4: a granted book fires with the action AND the slot', (
    tester,
  ) async {
    EdenIntentAction? gotAction;
    EdenAvailabilitySlot? gotSlot;
    await _pump(
      tester,
      actions: _kBookGranted,
      onAction: (EdenIntentAction a, EdenAvailabilitySlot s) {
        gotAction = a;
        gotSlot = s;
      },
    );

    expect(_tapRoutes(tester), 14);

    // THE THIRD SLOT, deliberately. `intent.actions` is component-level with
    // no per-slot binding, so which slot is the other half of the call comes
    // from the press; the first slot would pass by accident.
    await tester.tap(_slotKey(2));
    await tester.pump();

    expect(gotAction?.id, 'book');
    expect(
      gotAction?.toolId,
      'book_appointment',
      reason: 'the tool id is handed BACK, never interpreted.',
    );
    expect(gotSlot?.startAt, DateTime.utc(2030, 1, 7, 10, 0));
    expect(gotSlot?.endAt, DateTime.utc(2030, 1, 7, 10, 30));
  });

  testWidgets('case 5: a null callback and an unknown id are both inert', (
    tester,
  ) async {
    await _pump(tester, actions: _kBookGranted);
    expect(find.byType(InkWell), findsNothing);
    expect(_tapRoutes(tester), 0);

    await _pump(
      tester,
      // Real ids from other components' payloads (`open`, `cancel`).
      actions: const <EdenIntentAction>[
        EdenIntentAction(id: 'open', toolId: 'get_appointment'),
        EdenIntentAction(id: 'cancel', toolId: 'cancel_appointment'),
      ],
      onAction: (_, __) {},
    );
    expect(find.byType(InkWell), findsNothing);
    expect(_tapRoutes(tester), 0);
  });

  for (final Brightness mode in Brightness.values) {
    testWidgets('case 6: selection is the neutral fill, never gold, '
        '${mode.name}', (tester) async {
      await _pump(
        tester,
        actions: _kBookGranted,
        onAction: (_, __) {},
        selectedStartAt: DateTime.utc(2030, 1, 7, 10, 0),
        themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      );
      final EdenBrandTokens t = mode == Brightness.dark
          ? EdenBrandTokens.aoDark
          : EdenBrandTokens.aoLight;

      Color? fill(int index) => tester.widget<Material>(_slotKey(index)).color;

      expect(fill(2), edenNeutralSelectedFill(t));
      expect(fill(2), isNot(t.accent));
      expect(fill(2), isNot(t.accent2));
      expect(fill(3), isNot(edenNeutralSelectedFill(t)));
      expect(fill(1), isNot(edenNeutralSelectedFill(t)));

      final SemanticsHandle handle = tester.ensureSemantics();
      expect(
        tester
            .getSemantics(_slotKey(2))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      expect(
        tester
            .getSemantics(_slotKey(3))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        Tristate.isFalse,
      );
      handle.dispose();
    });
  }

  testWidgets('case 6b: a selection that matches no slot selects nothing', (
    tester,
  ) async {
    // 12:00 is the lunch gap: no slot starts there.
    await _pump(
      tester,
      actions: _kBookGranted,
      onAction: (_, __) {},
      selectedStartAt: DateTime.utc(2030, 1, 7, 12, 0),
    );
    const EdenBrandTokens t = EdenBrandTokens.aoLight;
    for (int i = 0; i < 14; i++) {
      expect(
        tester.widget<Material>(_slotKey(i)).color,
        isNot(edenNeutralSelectedFill(t)),
        reason: 'slot $i',
      );
    }
  });

  testWidgets('case 7: granting a control does not move the board', (
    tester,
  ) async {
    await _pump(tester);
    final List<Size> readOnly = <Size>[
      for (int i = 0; i < 14; i++) tester.getSize(_slotKey(i)),
    ];
    final List<Offset> readOnlyAt = <Offset>[
      for (int i = 0; i < 14; i++) tester.getTopLeft(_slotKey(i)),
    ];

    await _pump(tester, actions: _kBookGranted, onAction: (_, __) {});
    for (int i = 0; i < 14; i++) {
      expect(tester.getSize(_slotKey(i)), readOnly[i], reason: 'slot $i size');
      expect(
        tester.getTopLeft(_slotKey(i)),
        readOnlyAt[i],
        reason: 'slot $i position',
      );
    }
  });

  testWidgets('case 8: no string lives in the widget', (tester) async {
    await _pump(
      tester,
      data: _kEmptyDay,
      emptyText: 'Keine freien Zeiten an diesem Tag.',
    );
    expect(_texts(tester).toSet(), <String>{
      'Mon 7 Jan · UTC',
      'Keine freien Zeiten an diesem Tag.',
    }, reason: 'every word drawn is the payload\'s or the caller\'s.');
    expect(find.text(_kEmpty), findsNothing);

    // SYNTHETIC: a zone the recording does not have. The label is the
    // payload's own string, drawn as sent.
    await _pump(
      tester,
      data: EdenAvailabilitySlotsData(
        date: DateTime.utc(2030, 1, 7),
        timezone: 'America/New_York',
        slots: <EdenAvailabilitySlot>[_slot(9, 0, 30)],
      ),
    );
    expect(find.text('Mon 7 Jan · America/New_York'), findsOneWidget);
  });

  for (final Brightness mode in Brightness.values) {
    testWidgets('case 9: brand surface, 4.5:1 ink, brand face, '
        '${mode.name}', (tester) async {
      await _pump(
        tester,
        actions: _kBookGranted,
        onAction: (_, __) {},
        themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      );
      final EdenBrandTokens t = mode == Brightness.dark
          ? EdenBrandTokens.aoDark
          : EdenBrandTokens.aoLight;

      final Container card = tester.widget<Container>(find.byKey(_cardKey));
      expect((card.decoration! as BoxDecoration).color, t.surface);

      Color ink(String s) => tester.widget<Text>(find.text(s)).style!.color!;
      expect(ink('Mon 7 Jan · UTC'), t.text);
      expect(
        edenContrastRatio(ink('Mon 7 Jan · UTC'), t.surface),
        greaterThan(4.5),
      );
      expect(ink('09:00 – 09:30'), t.text);
      expect(
        edenContrastRatio(ink('09:00 – 09:30'), t.surface),
        greaterThan(4.5),
      );

      for (final String s in <String>['Mon 7 Jan · UTC', '09:00 – 09:30']) {
        expect(
          tester.widget<Text>(find.text(s)).style!.fontFamily,
          kEdenSansFamilyResolved,
          reason: s,
        );
      }
    });
  }

  testWidgets('case 10: each slot is exactly 48 tall and 48 wide at least', (
    tester,
  ) async {
    await _pump(tester, actions: _kBookGranted, onAction: (_, __) {});
    for (int i = 0; i < 14; i++) {
      final Size size = tester.getSize(_slotKey(i));
      expect(size.height, 48, reason: 'slot $i');
      expect(size.width, greaterThanOrEqualTo(48), reason: 'slot $i');
    }
  });

  testWidgets('case 11: 320 wide at 2.0 scale and unbounded height hold', (
    tester,
  ) async {
    Widget board() => EdenAvailabilitySlots(
      data: _kFixture09,
      emptyText: _kEmpty,
      actions: _kBookGranted,
      onAction: (_, __) {},
    );

    await wrap(
      tester,
      Builder(
        builder: (BuildContext context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: board(),
        ),
      ),
      width: 320,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('09:00 – 09:30'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: EdenTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[board()],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Mon 7 Jan · UTC'), findsOneWidget);
  });
}
