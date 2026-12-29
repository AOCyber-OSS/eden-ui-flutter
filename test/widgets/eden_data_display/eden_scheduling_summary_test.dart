// `summary/scheduling` — how the book is looking: five aggregate figures, one
// of which is money, and the one control the payload may grant.
//
// TEST LIST, written before the widget (the reviewable artifact):
//
//   1. fixture 10 verbatim: total 62, upcoming 61, completed 1, cancelled 0
//      and revenue `USD 50.00`, each under the caller's caption
//   2. every figure is PAINTED, zeros included: an aggregate of nothing is
//      `0` and `USD 0.00`, never blank, a dash, or "Free"
//   3. the figures are drawn AS SENT, never recomputed: `total_appointments`
//      is not the sum of the others (other statuses exist), so a total that
//      "fixes" itself would be the renderer inventing a number
//   4. the revenue's currency is load-bearing, undefaulted and verbatim: two
//      codes over the same data give two different strings
//   5. no actions -> a READ-ONLY summary: no tap target at all, callback or not
//   6. `view_upcoming` granted + a callback -> the UPCOMING tile, and only it,
//      is a button; it hands back the action with its tool id untouched
//   7. a null callback and an unknown action id are both inert
//   8. no string lives in the widget (a German caption set)
//   9. v3 look in light and dark: brand surface, 4.5:1 ink, Plus Jakarta Sans,
//      and a neutral (never gold) press overlay on the one tappable tile
//  10. the tappable tile is at least 48 tall
//  11. layout: five across on a wide surface, two columns on a phone
//  12. 320 wide at 2.0 text scale, a very large figure, and an unbounded
//      height do not overflow
//  13. in a SHORT bounded slot the summary scrolls instead of overflowing,
//      and every tile stays reachable
//
// THE FIXTURE IS THE SOURCE. Every figure is transcribed from eden-biz
// `go/internal/agentintent/testdata/10-get_scheduling_summary-summary.json`.
// The rest (zeros, a total that does not add up, a huge figure, another
// currency) is SYNTHETIC test input and is labelled where it is built.
//
// There is no recorded refusal for `get_scheduling_summary`: it takes no id,
// so there is nothing to be wrong-tenant about, and the company comes from
// the credential. No wrong-tenant case is asserted for that reason.
//
// NO USER-FACING STRING LIVES IN THE WIDGET. The English captions below are
// this test's; case 8 passes a German set to prove it.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/ui_oracle/wrap.dart';

/// Fixture 10's `intent.data`, verbatim.
const EdenSchedulingSummaryData _kFixture10 = EdenSchedulingSummaryData(
  totalAppointments: 62,
  completedCount: 1,
  cancelledCount: 0,
  upcomingCount: 61,
  totalRevenueCents: 5000,
);

/// Fixture 10's `intent.actions`, verbatim.
const List<EdenIntentAction> _kViewUpcomingGranted = <EdenIntentAction>[
  EdenIntentAction(id: 'view_upcoming', toolId: 'list_upcoming_appointments'),
];

const EdenSchedulingSummaryLabels _kEnglish = EdenSchedulingSummaryLabels(
  total: 'Total',
  upcoming: 'Upcoming',
  completed: 'Completed',
  cancelled: 'Cancelled',
  revenue: 'Revenue',
);

const EdenSchedulingSummaryLabels _kGerman = EdenSchedulingSummaryLabels(
  total: 'Gesamt',
  upcoming: 'Bevorstehend',
  completed: 'Abgeschlossen',
  cancelled: 'Storniert',
  revenue: 'Umsatz',
);

Future<void> _pump(
  WidgetTester tester, {
  EdenSchedulingSummaryData data = _kFixture10,
  EdenSchedulingSummaryLabels labels = _kEnglish,
  String currencyCode = 'USD',
  List<EdenIntentAction> actions = const <EdenIntentAction>[],
  EdenSchedulingSummaryActionCallback? onAction,
  double width = 390,
  ThemeMode themeMode = ThemeMode.light,
}) => wrap(
  tester,
  EdenSchedulingSummary(
    data: data,
    labels: labels,
    currencyCode: currencyCode,
    actions: actions,
    onAction: onAction,
  ),
  width: width,
  themeMode: themeMode,
);

String _value(WidgetTester tester, String key) => tester
    .widget<Text>(find.byKey(ValueKey<String>('eden-scheduling-summary-$key')))
    .data!;

Finder _tile(String key) =>
    find.byKey(ValueKey<String>('eden-scheduling-summary-tile-$key'));

List<String> _texts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(EdenSchedulingSummary),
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

  visit(tester.getSemantics(find.byType(EdenSchedulingSummary)));
  handle.dispose();
  return count;
}

const ValueKey<String> _cardKey = ValueKey<String>('eden-scheduling-summary');

void main() {
  testWidgets(
    'case 1: fixture 10 draws five figures under the caller\'s words',
    (tester) async {
      await _pump(tester);

      expect(_value(tester, 'total'), '62');
      expect(_value(tester, 'upcoming'), '61');
      expect(_value(tester, 'completed'), '1');
      expect(_value(tester, 'cancelled'), '0');
      expect(_value(tester, 'revenue'), 'USD 50.00');

      for (final String caption in <String>[
        'Total',
        'Upcoming',
        'Completed',
        'Cancelled',
        'Revenue',
      ]) {
        expect(find.text(caption), findsOneWidget, reason: caption);
      }
    },
  );

  testWidgets('case 2: every figure is painted, zeros included', (
    tester,
  ) async {
    // SYNTHETIC. No recording is an empty book, and an empty book is exactly
    // the aggregate that must not render as a blank panel.
    await _pump(
      tester,
      data: const EdenSchedulingSummaryData(
        totalAppointments: 0,
        completedCount: 0,
        cancelledCount: 0,
        upcomingCount: 0,
        totalRevenueCents: 0,
      ),
    );

    for (final String key in <String>[
      'total',
      'upcoming',
      'completed',
      'cancelled',
    ]) {
      expect(_value(tester, key), '0', reason: key);
    }
    expect(_value(tester, 'revenue'), 'USD 0.00');
    expect(find.text('Free'), findsNothing);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('case 3: the figures are drawn as sent, never recomputed', (
    tester,
  ) async {
    // SYNTHETIC. 10 total, with 1 + 1 + 1 accounted for. `total_appointments`
    // counts "all appointments on record", and statuses other than completed
    // and cancelled exist, so the parts are not meant to add up to the whole.
    // Fixture 10 happens to add up (62 = 1 + 0 + 61); this is the case that
    // does not, and a renderer that summed would draw 3.
    await _pump(
      tester,
      data: const EdenSchedulingSummaryData(
        totalAppointments: 10,
        completedCount: 1,
        cancelledCount: 1,
        upcomingCount: 1,
        totalRevenueCents: 0,
      ),
    );

    expect(_value(tester, 'total'), '10');
    expect(_value(tester, 'completed'), '1');
    expect(_value(tester, 'cancelled'), '1');
    expect(_value(tester, 'upcoming'), '1');
  });

  testWidgets('case 4: the currency is load-bearing, undefaulted, verbatim', (
    tester,
  ) async {
    // `total_revenue_cents` carries no currency: it sums `appointment_types`
    // list prices, and that table has none (eden-biz#860). So the caller
    // states it, and an ignored parameter would draw a plausible price
    // either way.
    await _pump(tester, currencyCode: 'USD');
    expect(_value(tester, 'revenue'), 'USD 50.00');

    await _pump(tester, currencyCode: 'CAD');
    expect(_value(tester, 'revenue'), 'CAD 50.00');
    expect(find.textContaining('USD'), findsNothing);

    // Verbatim, not normalised: eden-biz stores `'USD'` on ten tables and
    // `'usd'` on `payment_intents`.
    await _pump(tester, currencyCode: 'usd');
    expect(_value(tester, 'revenue'), 'usd 50.00');
  });

  testWidgets('case 5: no actions renders a READ-ONLY summary', (tester) async {
    int fired = 0;
    await _pump(tester, onAction: (_) => fired++);

    expect(find.byType(InkWell), findsNothing);
    expect(_tapRoutes(tester), 0);
    await tester.tap(find.text('Upcoming'));
    await tester.pump();
    expect(
      fired,
      0,
      reason:
          'an empty intent.actions grants nothing; a renderer that made the '
          'tile pressable anyway would invent an authorization.',
    );
  });

  testWidgets('case 6: view_upcoming makes the upcoming tile, and only it, '
      'a button', (tester) async {
    final List<EdenIntentAction> got = <EdenIntentAction>[];
    await _pump(tester, actions: _kViewUpcomingGranted, onAction: got.add);

    expect(find.byType(InkWell), findsOneWidget);
    expect(_tapRoutes(tester), 1);
    expect(
      find.descendant(of: _tile('upcoming'), matching: find.byType(InkWell)),
      findsOneWidget,
    );

    await tester.tap(_tile('total'));
    await tester.tap(_tile('revenue'));
    expect(got, isEmpty, reason: 'the other four tiles are not controls.');

    await tester.tap(_tile('upcoming'));
    expect(got.length, 1);
    expect(got.single.id, 'view_upcoming');
    expect(
      got.single.toolId,
      'list_upcoming_appointments',
      reason: 'the tool id is handed BACK, never interpreted.',
    );
  });

  testWidgets('case 7: a null callback and an unknown id are both inert', (
    tester,
  ) async {
    await _pump(tester, actions: _kViewUpcomingGranted);
    expect(find.byType(InkWell), findsNothing);
    expect(_tapRoutes(tester), 0);

    await _pump(
      tester,
      actions: const <EdenIntentAction>[
        EdenIntentAction(id: 'open', toolId: 'get_customer_history'),
      ],
      onAction: (_) {},
    );
    expect(find.byType(InkWell), findsNothing);
    expect(_tapRoutes(tester), 0);
  });

  testWidgets('case 8: no string lives in the widget', (tester) async {
    await _pump(tester, labels: _kGerman);

    expect(
      _texts(tester).toSet(),
      <String>{
        'Gesamt',
        '62',
        'Bevorstehend',
        '61',
        'Abgeschlossen',
        '1',
        'Storniert',
        '0',
        'Umsatz',
        'USD 50.00',
      },
      reason:
          'every word drawn is the payload\'s or the caller\'s. A baked-in '
          'English caption would appear here.',
    );
    expect(find.text('Total'), findsNothing);
  });

  for (final Brightness mode in Brightness.values) {
    testWidgets('case 9: brand surface, 4.5:1 ink, neutral press, '
        '${mode.name}', (tester) async {
      await _pump(
        tester,
        actions: _kViewUpcomingGranted,
        onAction: (_) {},
        themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      );
      final EdenBrandTokens t = mode == Brightness.dark
          ? EdenBrandTokens.aoDark
          : EdenBrandTokens.aoLight;

      final Container card = tester.widget<Container>(find.byKey(_cardKey));
      expect((card.decoration! as BoxDecoration).color, t.surface);

      Color ink(Finder f) => tester.widget<Text>(f).style!.color!;
      final Finder total = find.byKey(
        const ValueKey<String>('eden-scheduling-summary-total'),
      );
      expect(ink(total), t.text);
      expect(edenContrastRatio(ink(total), t.surface), greaterThan(4.5));
      expect(ink(find.text('Total')), t.textSecondary);
      expect(
        edenContrastRatio(ink(find.text('Total')), t.surface),
        greaterThan(4.5),
      );

      for (final Finder f in <Finder>[total, find.text('Total')]) {
        expect(
          tester.widget<Text>(f).style!.fontFamily,
          kEdenSansFamilyResolved,
          reason: '$f',
        );
      }

      // The one tappable tile presses NEUTRAL: Material's default press
      // flash is the theme's primary, which is the gold.
      final InkWell ink0 = tester.widget<InkWell>(find.byType(InkWell));
      final Color? pressed = ink0.overlayColor!.resolve(<WidgetState>{
        WidgetState.pressed,
      });
      expect(pressed, t.text.withValues(alpha: 0.10));
      expect(pressed, isNot(t.accent));
    });
  }

  testWidgets('case 10: the tappable tile is at least 48 tall', (tester) async {
    await _pump(
      tester,
      actions: _kViewUpcomingGranted,
      onAction: (_) {},
      width: 1280,
    );
    final Size size = tester.getSize(_tile('upcoming'));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  testWidgets('case 11: five across when wide, two columns on a phone', (
    tester,
  ) async {
    await _pump(tester, width: 1280);
    final Set<double> rowTops = <double>{
      for (final String k in <String>[
        'total',
        'upcoming',
        'completed',
        'cancelled',
        'revenue',
      ])
        tester.getTopLeft(_tile(k)).dy,
    };
    expect(rowTops.length, 1, reason: 'five tiles in ONE row at 1280');

    await _pump(tester, width: 390);
    expect(
      tester.getTopLeft(_tile('total')).dy,
      tester.getTopLeft(_tile('upcoming')).dy,
      reason: 'two columns: total and upcoming share the first row',
    );
    expect(
      tester.getTopLeft(_tile('completed')).dy,
      greaterThan(tester.getTopLeft(_tile('total')).dy),
      reason: 'completed wraps to the second row at 390',
    );
    expect(
      tester.getTopLeft(_tile('revenue')).dy,
      greaterThan(tester.getTopLeft(_tile('completed')).dy),
      reason: 'revenue is the fifth tile, alone on the third row',
    );
  });

  testWidgets('case 12: 320 at 2.0 scale, a huge figure, unbounded height', (
    tester,
  ) async {
    // SYNTHETIC. Above 2^53, where a double divide has already lost the
    // cents; and a count wide enough to compete with its caption.
    const EdenSchedulingSummaryData big = EdenSchedulingSummaryData(
      totalAppointments: 123456789,
      completedCount: 123456789,
      cancelledCount: 123456789,
      upcomingCount: 123456789,
      totalRevenueCents: 9007199254740993,
    );
    Widget board() => const EdenSchedulingSummary(
      data: big,
      labels: _kEnglish,
      currencyCode: 'USD',
      actions: _kViewUpcomingGranted,
      onAction: _noop,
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
    expect(_value(tester, 'revenue'), 'USD 90071992547409.93');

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
    expect(find.text('Total'), findsOneWidget);
  });

  testWidgets('case 13: a short bounded slot scrolls, nothing is cut off', (
    tester,
  ) async {
    final List<String> fired = <String>[];
    await wrap(
      tester,
      SizedBox(
        height: 120,
        child: EdenSchedulingSummary(
          data: _kFixture10,
          labels: _kEnglish,
          currencyCode: 'USD',
          actions: _kViewUpcomingGranted,
          onAction: (EdenIntentAction a) => fired.add(a.id),
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    // The LAST tile is reachable: scrolling brings the revenue into view.
    await tester.scrollUntilVisible(
      _tile('revenue'),
      100,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('USD 50.00'), findsOneWidget);
    await tester.tap(_tile('upcoming'));
    expect(fired, <String>['view_upcoming']);
    expect(tester.takeException(), isNull);
  });
}

void _noop(EdenIntentAction action) {}
