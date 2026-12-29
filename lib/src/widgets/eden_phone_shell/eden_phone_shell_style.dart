/// The measurements, the neutral overlay and the type the Eden UI v3 phone
/// shell shares (eden-ui-flutter#79).
///
/// Exported on purpose: the shell is a data-agnostic frame, and the app draws
/// its own drill-down levels INSIDE `EdenPlacesSheet.child`. Those rows have
/// to match the frame's rows to the pixel, so the numbers and the fill live
/// here where the app can read them, not behind an underscore. The neutral
/// selection fill, `edenNeutralSelectedFill`, sits with the brand tokens
/// (`theme/brand/eden_brand_selection.dart`).
///
/// Sources: AODex `features/shell/presentation/simplified/phone/` at the
/// 2031 worktree (`kPhoneHeaderHeight`, `kPlacesMinRowHeight`,
/// `kPlacesChatRowHeight`, `hoverFill`) and the Eden UI v3 design doc
/// (radii: 8 rows, 10 controls, 12 sheet).
library;

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_fonts.dart';
import '../../theme/brand/eden_brand_tokens.dart';

/// The smallest a phone control may be, on both sides.
///
/// Eden UI v3 asks for 44 on a phone; AODex's own shell draws 48 (its
/// RULES PHONE), and 48 satisfies Material's floor and Apple's 44pt at
/// once, so the frame's buttons and segments are 48. Nothing here is below
/// 44.
const double kEdenPhoneMinTarget = 48;

/// The phone header's one-line height (AODex `kPhoneHeaderHeight`).
const double kEdenPhoneHeaderHeight = 56;

/// A Places row's minimum height (AODex `kPlacesChatRowHeight`). It grows
/// with the text, so a larger text scale never clips a label.
const double kEdenPlacesRowHeight = 52;

/// The space between two Places rows, so two adjacent fills never touch.
const double kEdenPlacesRowGap = 2;

/// The ink a pressed, hovered or focused phone control draws: [tokens]'s text
/// colour at a low alpha, so it reads on light and dark and is never gold.
///
/// Material 3's default would take the theme's primary, which is AO gold: a
/// gold flash on every tap of a row whose selected state is deliberately
/// neutral.
WidgetStateProperty<Color?> edenNeutralOverlay(EdenBrandTokens tokens) =>
    WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
      if (states.contains(WidgetState.pressed)) {
        return tokens.text.withValues(alpha: 0.10);
      }
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused)) {
        return tokens.text.withValues(alpha: 0.06);
      }
      return null;
    });

/// A shell text style in Plus Jakarta Sans, through the package path.
///
/// The families are the opt-in v3 brand fonts: an app that awaited
/// `loadEdenBrandFonts()` draws them, an app that did not draws its default
/// face and nothing breaks. Ligatures are off because the font's `fi` and
/// `fl` glyphs are dotless (aodex#1355), and letter spacing is zero because
/// Material 3's text theme would otherwise add some.
TextStyle edenPhoneText(
  double size,
  FontWeight weight,
  Color color, {
  double height = 1.3,
}) => TextStyle(
  fontFamily: kEdenSansFamily,
  package: kEdenFontPackage,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: 0,
  fontFeatures: const <FontFeature>[FontFeature.disable('liga')],
);
