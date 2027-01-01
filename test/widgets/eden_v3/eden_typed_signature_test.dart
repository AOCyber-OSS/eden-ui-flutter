// EdenTypedSignature (TRD 24-12). The test list is in the TRD; each case
// names its number.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _preview = ValueKey<String>(
  'eden-typed-signature-preview',
);
const ValueKey<String> _agree = ValueKey<String>('eden-typed-signature-agree');
const ValueKey<String> _box = ValueKey<String>('eden-typed-signature-box');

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

EdenTypedSignature _sig({
  String name = 'Kim Dyer',
  bool agreed = false,
  ValueChanged<String>? onName,
  ValueChanged<bool>? onAgree,
}) => EdenTypedSignature(
  nameLabel: 'Full name',
  name: name,
  onNameChanged: onName ?? (_) {},
  agreeLabel: 'I agree that typing my name is my signature.',
  agreed: agreed,
  onAgreedChanged: onAgree ?? (_) {},
);

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;

  testWidgets('case 1: the field', (tester) async {
    final List<String> typed = <String>[];
    await _pump(tester, _sig(onName: typed.add));
    expect(find.text('Full name'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(TextField), matching: find.text('Kim Dyer')),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Kim A. Dyer');
    expect(typed.last, 'Kim A. Dyer');
    // A person's name field: autofill offers the name, with the name keyboard.
    final TextField field = tester.widget<TextField>(find.byType(TextField));
    expect(
      field.autofillHints,
      EdenFieldPurpose.personName.semantics.autofillHints,
    );
    expect(
      field.keyboardType,
      EdenFieldPurpose.personName.semantics.keyboardType,
    );
  });

  testWidgets('case 2: the preview', (tester) async {
    await _pump(tester, _sig());
    final Text shown = tester.widget<Text>(
      find.descendant(of: find.byKey(_preview), matching: find.byType(Text)),
    );
    expect(shown.data, 'Kim Dyer');
    expect(shown.style!.fontSize, 28);
    expect(shown.style!.fontStyle, FontStyle.italic);
    expect(shown.style!.color, t.text);
    expect(tester.getSize(find.byKey(_preview)).height, greaterThanOrEqualTo(88));
    final BoxDecoration d =
        tester.widget<DecoratedBox>(find.byKey(_preview)).decoration
            as BoxDecoration;
    expect((d.border! as Border).top.color, t.border);
    expect(d.borderRadius, BorderRadius.circular(10));

    await _pump(tester, _sig(name: ''));
    expect(
      find.descendant(of: find.byKey(_preview), matching: find.byType(Text)),
      findsNothing,
    );
  });

  testWidgets('case 3: the agreement', (tester) async {
    final List<bool> asked = <bool>[];
    await _pump(tester, _sig(onAgree: asked.add));
    expect(
      find.text('I agree that typing my name is my signature.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(_agree));
    expect(asked, <bool>[true]);
    BoxDecoration box =
        tester.widget<DecoratedBox>(find.byKey(_box)).decoration
            as BoxDecoration;
    expect(box.color, isNot(t.text));

    await _pump(tester, _sig(agreed: true));
    box =
        tester.widget<DecoratedBox>(find.byKey(_box)).decoration
            as BoxDecoration;
    expect(box.color, t.text);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('case 4: the agreement reads as a checkbox', (tester) async {
    final SemanticsHandle h = tester.ensureSemantics();
    await _pump(tester, _sig(agreed: true));
    expect(tester.getSize(find.byKey(_agree)).height, greaterThanOrEqualTo(48));
    final SemanticsData d = tester
        .getSemantics(find.byKey(_agree))
        .getSemanticsData();
    expect(d.flagsCollection.isChecked.name, 'isTrue');
    expect(d.label, 'I agree that typing my name is my signature.');
    h.dispose();
  });
}
