/// The two Eden UI v3 brand families, bundled in this package.
///
/// Byte-identical to aodex 0cc3c472a `flutter/assets/fonts/theme/`, under
/// AODex's family names (`bundled_fonts.dart`), so nothing comes from a font
/// CDN. They are opt-in plain assets: await `loadEdenBrandFonts()` before
/// `runApp`, then read them as
/// `TextStyle(fontFamily: kEdenSansFamily, package: kEdenFontPackage)`; the
/// engine asks for [kEdenSansFamilyResolved].
library;

/// The package the brand fonts are declared in.
const String kEdenFontPackage = 'eden_ui_flutter';

/// Plus Jakarta Sans, weights 400 to 800: body, labels and UI text.
const String kEdenSansFamily = 'PlusJakartaSansShell';

/// Outfit, weights 600, 700 and 800: display and headline styles.
const String kEdenDisplayFamily = 'OutfitBundled';

/// [kEdenSansFamily] as a style naming [kEdenFontPackage] resolves it.
const String kEdenSansFamilyResolved =
    'packages/$kEdenFontPackage/$kEdenSansFamily';

/// [kEdenDisplayFamily] as a style naming [kEdenFontPackage] resolves it.
const String kEdenDisplayFamilyResolved =
    'packages/$kEdenFontPackage/$kEdenDisplayFamily';

/// Where the TTFs and their OFL licenses live inside the package.
const String kEdenBrandFontDir = 'lib/assets/fonts/theme';

/// Every bundled TTF by resolved family, in weight order.
const Map<String, List<String>> kEdenBrandFontFiles = <String, List<String>>{
  kEdenSansFamilyResolved: <String>[
    'PlusJakartaSans-Regular.ttf',
    'PlusJakartaSans-Medium.ttf',
    'PlusJakartaSans-SemiBold.ttf',
    'PlusJakartaSans-Bold.ttf',
    'PlusJakartaSans-ExtraBold.ttf',
  ],
  kEdenDisplayFamilyResolved: <String>[
    'Outfit-SemiBold.ttf',
    'Outfit-Bold.ttf',
    'Outfit-ExtraBold.ttf',
  ],
};
