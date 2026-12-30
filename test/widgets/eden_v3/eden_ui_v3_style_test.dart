// `EdenUiV3Style`: the one opt-in switch for the v3 primitives
// (eden-ui-flutter#88).
//
// TEST LIST:
//   7. isOn is false under a bare theme, true after attachTo
//   8. attachTo keeps every other extension (EdenBrandTokens survives)
//   9. attachTo twice leaves exactly one EdenUiV3Style
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<bool> _isOn(WidgetTester tester, ThemeData theme) async {
  late bool on;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          on = EdenUiV3Style.isOn(context);
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return on;
}

void main() {
  testWidgets('case 7: off under a bare theme, on after attachTo', (
    tester,
  ) async {
    expect(await _isOn(tester, ThemeData()), isFalse);
    expect(await _isOn(tester, EdenUiV3Style.attachTo(ThemeData())), isTrue);
  });

  test('case 8: attachTo keeps the other extensions', () {
    final ThemeData base = ThemeData(
      extensions: <ThemeExtension<dynamic>>[EdenBrandTokens.aoLight],
    );
    final ThemeData on = EdenUiV3Style.attachTo(base);
    expect(on.extension<EdenBrandTokens>(), EdenBrandTokens.aoLight);
    expect(on.extension<EdenUiV3Style>(), isNotNull);
  });

  test('case 9: attaching twice leaves one style', () {
    final ThemeData twice = EdenUiV3Style.attachTo(
      EdenUiV3Style.attachTo(ThemeData()),
    );
    expect(twice.extensions.values.whereType<EdenUiV3Style>(), hasLength(1));
  });
}
