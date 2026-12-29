// Review fix (v3 step 2, Important #2): an app that ships the bundled brand
// fonts must be able to list their OFL licences on its licence page. Flutter
// does not register asset licences on its own, so the library offers an
// opt-in call. Opt-in, because AODex already registers the same two families
// itself and a second registration would list them twice.
import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Map<String, String>> _entriesByPackage() async {
  final out = <String, String>{};
  await for (final LicenseEntry entry in LicenseRegistry.licenses) {
    for (final package in entry.packages) {
      out[package] = entry.paragraphs.map((p) => p.text).join('\n');
    }
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(LicenseRegistry.reset);

  test('nothing is registered until the app opts in', () async {
    LicenseRegistry.reset();
    final entries = await _entriesByPackage();
    expect(entries.containsKey('Plus Jakarta Sans'), isFalse);
    expect(entries.containsKey('Outfit'), isFalse);
  });

  test('registerEdenBrandFontLicenses lists both OFL texts by family', () async {
    LicenseRegistry.reset();
    registerEdenBrandFontLicenses();
    final entries = await _entriesByPackage();
    expect(entries['Plus Jakarta Sans'], contains('Plus Jakarta Sans Project Authors'));
    expect(entries['Plus Jakarta Sans'], contains('SIL Open Font License, Version 1.1'));
    expect(entries['Outfit'], contains('Outfit Project Authors'));
    expect(entries['Outfit'], contains('SIL Open Font License, Version 1.1'));
  });
}
