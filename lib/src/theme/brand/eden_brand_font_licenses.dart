/// The OFL licences of the bundled brand fonts, for an app's licence page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'eden_brand_fonts.dart';

/// Licence page entry name and licence file for each bundled family, named
/// the way AODex's `third_party_notices.dart` names them.
const Map<String, String> _kLicenceFiles = <String, String>{
  'Plus Jakarta Sans': 'OFL-PlusJakartaSans.txt',
  'Outfit': 'OFL-Outfit.txt',
};

/// Adds the Plus Jakarta Sans and Outfit OFL licences to [LicenseRegistry].
///
/// Flutter does not register asset licences itself, so an app that ships the
/// bundled brand fonts calls this once at startup. It is opt-in: an app that
/// already lists these families (AODex does, in `third_party_notices.dart`)
/// must not call it, or the licence page shows them twice. Each text is read
/// from [bundle] (default [rootBundle]) at the consumer key
/// `packages/eden_ui_flutter/...`, falling back to the in-package key.
void registerEdenBrandFontLicenses({AssetBundle? bundle}) {
  final source = bundle ?? rootBundle;
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: family, value: file) in _kLicenceFiles.entries) {
      yield LicenseEntryWithLineBreaks(<String>[family], await _text(source, file));
    }
  });
}

Future<String> _text(AssetBundle bundle, String file) async {
  final bare = '$kEdenBrandFontDir/$file';
  try {
    return await bundle.loadString('packages/$kEdenFontPackage/$bare');
  } on FlutterError {
    return bundle.loadString(bare);
  }
}
