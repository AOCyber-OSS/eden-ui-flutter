/// Opt-in loader for the Eden UI v3 brand fonts.
///
/// The TTFs ship as plain package assets, not a pubspec `fonts:` block, so an
/// app that has not moved to v3 never downloads them (on web, a `fonts:`
/// block is fetched before the first frame). An app on v3 awaits
/// [loadEdenBrandFonts] before `runApp`; a test calls it in `setUpAll` or a
/// `flutter_test_config.dart`. Either way every TTF is registered under its
/// package-resolved family name, the one
/// `TextStyle(fontFamily: kEdenSansFamily, package: kEdenFontPackage)` asks
/// for.
///
/// Cost: Flutter bundles every package asset, so the 8 TTFs (~470 KB) are in
/// every native app's binary whether or not the app calls this loader. Only
/// web skips the download until the call.
///
/// A v3 app other than AODex also calls `registerEdenBrandFontLicenses()`
/// once at startup, so both OFL texts appear on its licence page. AODex
/// lists the families itself and does not call it.
///
/// A consumer whose goldens were drawn with other font bytes (AODex's
/// `test/ui_eval/fonts/`) should keep its own loader and register the
/// resolved names with those bytes instead: swapping the bytes is a golden
/// re-baseline, not a refactor.
library;

import 'package:flutter/services.dart';

import 'eden_brand_fonts.dart';

/// Registers every brand TTF under [kEdenSansFamilyResolved] and
/// [kEdenDisplayFamilyResolved]. Reads each file from [bundle] (default
/// [rootBundle]) at `packages/eden_ui_flutter/<dir>/<file>`, the key a
/// consuming app's bundle uses, and falls back to the bare `<dir>/<file>`,
/// the key inside this package's own tests. Throws a [StateError] naming the
/// file when neither key exists. Safe to call more than once.
Future<void> loadEdenBrandFonts({AssetBundle? bundle}) async {
  final source = bundle ?? rootBundle;
  for (final MapEntry(key: family, value: files) in kEdenBrandFontFiles.entries) {
    // Read every file first, one at a time: handing FontLoader a future per
    // file would leave all but the first failure unobserved.
    final bytes = <ByteData>[for (final file in files) await _load(source, file)];
    final loader = FontLoader(family);
    for (final data in bytes) {
      loader.addFont(Future<ByteData>.value(data));
    }
    await loader.load();
  }
}

Future<ByteData> _load(AssetBundle bundle, String file) async {
  final bare = '$kEdenBrandFontDir/$file';
  for (final key in ['packages/$kEdenFontPackage/$bare', bare]) {
    try {
      return await bundle.load(key);
    } on Object {
      // Try the next key.
    }
  }
  throw StateError(
    'Eden brand font "$file" is not in the asset bundle under '
    '"packages/$kEdenFontPackage/$bare" or "$bare".',
  );
}
