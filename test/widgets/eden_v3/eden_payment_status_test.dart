// EdenPaymentStatus and disabled slot choices (eden-ui-flutter#101,
// TRD 24-11). The test list is in the TRD; each case names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _card = ValueKey<String>('eden-payment-status');
const ValueKey<String> _badge = ValueKey<String>('eden-payment-status-icon');

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: EdenTheme.light(),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 390, child: child),
      ),
    ),
  ),
);

BoxDecoration _deco(WidgetTester tester, Key k) =>
    tester.widget<DecoratedBox>(find.byKey(k)).decoration as BoxDecoration;

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;
  final EdenSurfaceV3Tokens s = EdenSurfaceV3Tokens.of(Brightness.light);

  testWidgets('case 1: tap tone', (tester) async {
    int taps = 0;
    await _pump(
      tester,
      EdenPaymentStatus(
        tone: EdenPaymentTone.tap,
        title: 'Hold the card near the phone',
        amount: r'$412.00 · Kim Dyer',
        note: 'Or key in the card number.',
        actionLabel: 'Key in card',
        onAction: () => taps++,
      ),
    );
    expect(find.byIcon(Icons.contactless_outlined), findsOneWidget);
    final Text title = tester.widget<Text>(
      find.text('Hold the card near the phone'),
    );
    expect(title.style!.fontSize, 17);
    expect(title.style!.fontWeight, FontWeight.w700);
    expect(
      tester.widget<Text>(find.text(r'$412.00 · Kim Dyer')).style!.fontSize,
      17,
    );
    expect(
      tester.widget<Text>(find.text('Or key in the card number.')).style!.color,
      t.textSecondary,
    );
    await tester.tap(find.text('Key in card'));
    expect(taps, 1);
  });

  testWidgets('case 2: declined tone is a live alert', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(
      tester,
      const EdenPaymentStatus(
        tone: EdenPaymentTone.declined,
        title: 'Card declined',
        note: 'Visa ·· 4242 · declined by the bank at 2:14. Nothing was charged.',
      ),
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(_deco(tester, _badge).color, s.urgentBg);
    expect(
      tester.widget<Text>(find.text('Card declined')).style!.color,
      t.text,
    );
    expect(
      tester
          .getSemantics(find.byKey(_card))
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    h.dispose();
  });

  testWidgets('case 3: paid tone', (tester) async {
    await _pump(
      tester,
      const EdenPaymentStatus(
        tone: EdenPaymentTone.paid,
        title: 'Payment collected',
        amount: r'$412.00 · Card',
        note: 'Visa ·· 4242 · 2:16 PM',
      ),
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(_deco(tester, _badge).color, s.nowFill);
    expect(find.text('Payment collected'), findsOneWidget);
    expect(find.text(r'$412.00 · Card'), findsOneWidget);
    expect(find.text('Visa ·· 4242 · 2:16 PM'), findsOneWidget);
  });

  testWidgets('case 4: card look, no action', (tester) async {
    await _pump(
      tester,
      const EdenPaymentStatus(
        tone: EdenPaymentTone.paid,
        title: 'Payment collected',
      ),
    );
    final BoxDecoration d = _deco(tester, _card);
    expect(d.color, t.surface);
    expect((d.border! as Border).top.color, t.border);
    expect(d.borderRadius, BorderRadius.circular(12));
    expect(find.byType(EdenButton), findsNothing);
  });

  testWidgets('case 5: a disabled slot choice', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    final List<int> picked = <int>[];
    await _pump(
      tester,
      EdenSlotChoiceList(
        choices: const <EdenSlotChoice>[
          EdenSlotChoice(title: 'Card', when: 'Tap, insert or key in'),
          EdenSlotChoice(
            title: 'Tap to pay',
            when: 'Needs a card reader',
            enabled: false,
          ),
        ],
        selected: 0,
        onSelected: picked.add,
      ),
    );
    await tester.tap(find.text('Tap to pay'), warnIfMissed: false);
    expect(picked, isEmpty);
    expect(tester.widget<Text>(find.text('Tap to pay')).style!.color,
        t.textMuted);
    expect(tester.widget<Text>(find.text('Card')).style!.color, t.text);
    final SemanticsData d = tester
        .getSemantics(
          find.byKey(const ValueKey<String>('eden-slot-choice-1')),
        )
        .getSemanticsData();
    expect(d.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
    h.dispose();
  });
}
