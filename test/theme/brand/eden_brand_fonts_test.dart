// Eden UI v3 step 2: the two brand families ship IN the library, byte for
// byte the files AODex ships, and a test can load them under the names a
// package font resolves to (`packages/eden_ui_flutter/<family>`).
//
// Why the resolved name matters: `TextStyle(fontFamily: f, package: p)`
// asks the engine for `packages/p/f`. flutter_test does not register pubspec
// fonts on its own, so a consumer whose harness loads only the bare family
// would render that style in Ahem, where every glyph is a square one em wide.
// The width probe below is how these tests tell real glyphs from Ahem.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Hand-copied: `shasum -a 256` of aodex 0cc3c472a flutter/assets/fonts/theme/.
// Do NOT regenerate from the library's own copies; that would prove nothing.
const Map<String, String> _kAodexFontSha256 = <String, String>{
  'Outfit-Bold.ttf':
      '8d3a851bbdbcef9f4e7bbee2ffdb74271a80d745c40dbb68888e5759d5976477',
  'Outfit-ExtraBold.ttf':
      '95f91a67031e82a8ddcdbac44fcf4fff74e58f1e017f1759f90087390922f14a',
  'Outfit-SemiBold.ttf':
      '3b9c6753e282f674c8acfa64c24eba2057c1c123830595cba4e3adbf8c5e9f24',
  'PlusJakartaSans-Bold.ttf':
      'dbf8d18a2d1c11f9b68005f52aaefe3974273175b1048047d662a13858c1e9e6',
  'PlusJakartaSans-ExtraBold.ttf':
      '16b18d8f75d223acf2959d157e76addcbf64e153a7262b05aefc2f4c6f47ebca',
  'PlusJakartaSans-Medium.ttf':
      'd69a8aa421db9df3e7d624119c9ee103d342e1dacff8bb29e36eebd379fdb7de',
  'PlusJakartaSans-Regular.ttf':
      '80501e2c94323d8b8d48b29bc73aa042539f0a6e62c3afe318980de7b7b19267',
  'PlusJakartaSans-SemiBold.ttf':
      'ba0432c50b99a58d041dc19291e1ff0a3c0e17fa254fe58510a96248426718d6',
};

const String _kFontDir = 'lib/assets/fonts/theme';

/// Width of 'iiii' at 20px. Ahem draws each glyph 20 wide (80 total); a real
/// face draws a narrow 'i' far under that.
double _probeWidth(String family, FontWeight weight) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'iiii',
      style: TextStyle(fontFamily: family, fontSize: 20, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Serves only the keys it was given; everything else is missing.
class _MapBundle extends CachingAssetBundle {
  _MapBundle(this._assets);
  final Map<String, ByteData> _assets;
  final List<String> requested = <String>[];

  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    final data = _assets[key];
    if (data == null) throw FlutterError('Unable to load asset: "$key".');
    return data;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bundled TTF is byte-identical to aodex 0cc3c472a', () {
    final files = Directory(_kFontDir)
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.ttf'))
        .map((f) => f.uri.pathSegments.last)
        .toSet();
    expect(files, _kAodexFontSha256.keys.toSet());
    for (final MapEntry(key: name, value: hash) in _kAodexFontSha256.entries) {
      final bytes = File('$_kFontDir/$name').readAsBytesSync();
      expect(sha256.convert(bytes).toString(), hash, reason: name);
    }
  });

  test('both OFL licenses ship next to the fonts', () {
    for (final name in ['OFL-PlusJakartaSans.txt', 'OFL-Outfit.txt']) {
      final text = File('$_kFontDir/$name').readAsStringSync();
      expect(
        text,
        contains('SIL Open Font License, Version 1.1'),
        reason: name,
      );
    }
  });

  // Opt-in (Mark 12-24): a `fonts:` block would make every web consumer
  // download ~460 KB of TTFs before its first frame, v3 or not. As plain
  // assets they cost nothing until an app calls loadEdenBrandFonts().
  test('the font manifest does not declare the brand families', () async {
    final manifest =
        json.decode(await rootBundle.loadString('FontManifest.json'))
            as List<Object?>;
    final families = manifest
        .cast<Map<String, Object?>>()
        .map((e) => e['family'])
        .toSet();
    expect(families, isNot(contains(kEdenSansFamily)));
    expect(families, isNot(contains(kEdenDisplayFamily)));
    expect(families, isNot(contains(kEdenSansFamilyResolved)));
    expect(families, isNot(contains(kEdenDisplayFamilyResolved)));
  });

  test('every brand TTF is a plain asset the loader can read', () async {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle))
        .listAssets()
        .toSet();
    for (final files in kEdenBrandFontFiles.values) {
      for (final file in files) {
        expect(assets, contains('$_kFontDir/$file'));
      }
    }
  });

  test('the resolved family names are the package-qualified ones', () {
    expect(kEdenFontPackage, 'eden_ui_flutter');
    expect(kEdenSansFamily, 'PlusJakartaSansShell');
    expect(kEdenDisplayFamily, 'OutfitBundled');
    expect(
      kEdenSansFamilyResolved,
      'packages/eden_ui_flutter/PlusJakartaSansShell',
    );
    expect(
      kEdenDisplayFamilyResolved,
      'packages/eden_ui_flutter/OutfitBundled',
    );
    // What a style naming the package actually asks the engine for.
    expect(
      const TextStyle(
        fontFamily: kEdenSansFamily,
        package: kEdenFontPackage,
      ).fontFamily,
      kEdenSansFamilyResolved,
    );
  });

  test('after loadEdenBrandFonts, both families render real glyphs, not Ahem', () async {
    await loadEdenBrandFonts();
    for (final family in [kEdenSansFamilyResolved, kEdenDisplayFamilyResolved]) {
      for (final weight in [FontWeight.w600, FontWeight.w800]) {
        expect(
          _probeWidth(family, weight),
          lessThan(60),
          reason: '$family $weight drew Ahem-wide glyphs',
        );
      }
    }
    expect(_probeWidth(kEdenSansFamilyResolved, FontWeight.w400), lessThan(60));
  });

  test('loadEdenBrandFonts falls back to the bare asset key', () async {
    final assets = <String, ByteData>{
      for (final name in _kAodexFontSha256.keys)
        '$_kFontDir/$name': ByteData.sublistView(
          Uint8List.fromList(File('$_kFontDir/$name').readAsBytesSync()),
        ),
    };
    final bundle = _MapBundle(assets);
    await loadEdenBrandFonts(bundle: bundle);
    expect(
      bundle.requested,
      contains('packages/eden_ui_flutter/$_kFontDir/PlusJakartaSans-Regular.ttf'),
    );
    expect(bundle.requested, contains('$_kFontDir/PlusJakartaSans-Regular.ttf'));
    expect(bundle.requested, contains('$_kFontDir/Outfit-ExtraBold.ttf'));
  });

  test('loadEdenBrandFonts names the missing file when neither key exists', () async {
    await expectLater(
      loadEdenBrandFonts(bundle: _MapBundle(const {})),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('PlusJakartaSans-Regular.ttf'),
        ),
      ),
    );
  });

  test('loadEdenBrandFonts twice does not throw', () async {
    await loadEdenBrandFonts();
    await loadEdenBrandFonts();
  });
}
