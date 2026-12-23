/// Semantic colour tokens for Eden UI v3, and the brand colours they derive
/// from.
///
/// Ported verbatim from aodex 0cc3c472a
/// `flutter/lib/src/common/brand/brand_tokens.dart` (TRD 1002-06), with the
/// eden prefix: field names, order, the AO table, `from`, `copyWith`, `lerp`,
/// equality and the derived helpers are AODex's, so AODex can move onto this
/// class by import swap with zero golden diffs (Eden UI v3 step 3). Keep it in
/// step with AODex until then.
///
/// Read colours through `context.edenBrandTokens`. Never use
/// `colorScheme.onPrimary` for text on the accent: `EdenTheme.light()` ships
/// `onPrimary: Colors.white`, which is 2.20:1 on AO gold.
/// [EdenBrandTokens.onAccent] is ink, 8.98:1.
///
/// Additive: nothing here changes `EdenTheme`, `EdenColors` or the presets.
library;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../tokens/colors.dart';
import 'eden_brand_contrast.dart';

/// The four brand colour overrides, as `#rrggbb` strings. AODex reads them
/// from its BRAND_COLOR_* runtime config; any app can build one directly.
/// An unset or malformed value falls back to AO gold (primary) or to the
/// primary (accent), logged once, never thrown.
@immutable
class EdenBrandColors {
  const EdenBrandColors({
    this.colorPrimary = defaultColorPrimary,
    this.colorPrimaryDark,
    this.colorAccent,
    this.colorAccentDark,
  });

  /// AO gold, the default primary.
  static const String defaultColorPrimary = '#d4a853';

  final String colorPrimary;
  final String? colorPrimaryDark;
  final String? colorAccent;
  final String? colorAccentDark;

  @override
  bool operator ==(Object other) =>
      other is EdenBrandColors &&
      other.colorPrimary == colorPrimary &&
      other.colorPrimaryDark == colorPrimaryDark &&
      other.colorAccent == colorAccent &&
      other.colorAccentDark == colorAccentDark;

  @override
  int get hashCode =>
      Object.hash(colorPrimary, colorPrimaryDark, colorAccent, colorAccentDark);
}
/// Strict 6-digit hex validator -- character-identical in meaning to
/// `go/internal/email/brand.go`'s `hexColorPattern` (`^#[0-9a-fA-F]{6}$`).
/// The two runtimes must never disagree about what counts as a usable
/// partner color: one white-labelling while the other silently doesn't is
/// worse than either failing soft together. `RegExp.hasMatch` never throws,
/// and Dart's `^`/`$` anchor to the whole (non-multiline) string by default,
/// so an embedded newline fails the match rather than smuggling a partial
/// hex through.
final RegExp edenBrandHexPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

/// [value] as an opaque colour, or null when it is unset or malformed. A
/// malformed value logs with its config key, and NEVER throws: the
/// tokens sit on the first-paint path (aodex#461).
Color? _parseBrandHex(String? value, String key) {
  if (value == null) return null;
  if (edenBrandHexPattern.hasMatch(value)) {
    return Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
  }
  debugPrint(
    '[Brand] rejected malformed brand value; using default '
    "($key='$value')",
  );
  return null;
}

/// An accent fill, the colour drawn on it, and its text form on `bg`.
typedef _Family = ({Color fill, Color on, Color text});

/// `context.edenBrandTokens`: how a redesigned widget reads its colours.
extension EdenBrandTokensContext on BuildContext {
  /// The [EdenBrandTokens] attached to the ambient theme. A theme without them
  /// (a test that pumps a bare MaterialApp) gets the AO tokens for its
  /// brightness, so a widget never has to null-check.
  EdenBrandTokens get edenBrandTokens =>
      Theme.of(this).extension<EdenBrandTokens>() ??
      EdenBrandTokens.from(const EdenBrandColors(), Theme.of(this).brightness);
}

@immutable
class EdenBrandTokens extends ThemeExtension<EdenBrandTokens> {
  const EdenBrandTokens({
    required this.bg,
    required this.surface,
    required this.elevated,
    required this.border,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.accent2,
    required this.onAccent2,
    required this.accent2Text,
    required this.danger,
    required this.onDanger,
    required this.dangerText,
    required this.warning,
    required this.onWarning,
  });

  /// The tokens for [brand] in [mode]. Pure: no binding, no GoogleFonts.
  ///
  /// With no colour configured (light primary at the AO default, no dark
  /// primary, no accent) this is the AO table exactly, [aoLight] or [aoDark].
  static EdenBrandTokens from(EdenBrandColors brand, Brightness mode) {
    final ao = mode == Brightness.dark ? aoDark : aoLight;
    if (brand.colorPrimary == EdenBrandColors.defaultColorPrimary &&
        brand.colorPrimaryDark == null &&
        brand.colorAccent == null &&
        brand.colorAccentDark == null) {
      return ao;
    }

    // Dark mode prefers the _DARK value; an unset or malformed one falls back
    // to the light value, which is that key's documented default. Lazy, so a
    // value that is never consulted is never logged.
    final dark = mode == Brightness.dark;
    final primary =
        (dark
            ? _parseBrandHex(brand.colorPrimaryDark, 'BRAND_COLOR_PRIMARY_DARK')
            : null) ??
        _parseBrandHex(brand.colorPrimary, 'BRAND_COLOR_PRIMARY') ??
        _aoGold;
    final secondary =
        (dark
            ? _parseBrandHex(brand.colorAccentDark, 'BRAND_COLOR_ACCENT_DARK')
            : null) ??
        _parseBrandHex(brand.colorAccent, 'BRAND_COLOR_ACCENT');

    final family = _family(primary, ao, mode, 'accent');
    final family2 = secondary == null
        ? family
        : _family(secondary, ao, mode, 'accent2');
    return ao.copyWith(
      accent: family.fill,
      onAccent: family.on,
      accentText: family.text,
      accent2: family2.fill,
      onAccent2: family2.on,
      accent2Text: family2.text,
    );
  }

  /// One accent family for [fill] over [ao]'s neutrals. A gold fill gets the
  /// AO literal family (hand-picked gold-text), anything else is derived:
  /// the on-colour by [edenPickOnColor], the text form by [edenEnsureTextContrast]
  /// with the `text` token as its fallback.
  static _Family _family(
    Color fill,
    EdenBrandTokens ao,
    Brightness mode,
    String slot,
  ) {
    if (fill == _aoGold) {
      return (fill: ao.accent, on: ao.onAccent, text: ao.accentText);
    }
    return (
      fill: fill,
      on: edenPickOnColor(fill),
      text: edenEnsureTextContrast(
        fill,
        bg: ao.bg,
        mode: mode,
        fallback: ao.text,
        logKey: '$slot:${mode.name}:${edenBrandHex(fill)}',
      ),
    );
  }

  // ── Neutrals ───────────────────────────────────────────────────────────
  /// Page background.
  final Color bg;

  /// Cards, panels and the composer.
  final Color surface;

  /// Raised surfaces: menus, popovers, hovered rows.
  final Color elevated;

  /// Hairlines and dividers.
  final Color border;

  /// Body text on [bg], [surface] and [elevated].
  final Color text;

  /// Secondary text.
  final Color textSecondary;

  /// Muted text: hints, timestamps, placeholders.
  final Color textMuted;

  // ── Accent family (the brand primary) ──────────────────────────────────
  /// Accent FILL: buttons, chips, the send button.
  final Color accent;

  /// Text and icons ON [accent]. At least 4.5:1.
  final Color onAccent;

  /// The accent used AS TEXT on [bg] (links, active labels). At least 4.5:1.
  final Color accentText;

  // ── Second accent family (the brand accent; the primary family if unset)
  /// Second accent fill.
  final Color accent2;

  /// Text and icons ON [accent2]. At least 4.5:1.
  final Color onAccent2;

  /// The second accent as text on [bg]. At least 4.5:1.
  final Color accent2Text;

  // ── Status (the same for every brand) ──────────────────────────────────
  /// Destructive and error fills.
  final Color danger;

  /// Text and icons ON [danger]. At least 4.5:1.
  final Color onDanger;

  /// Error and destructive TEXT on the page (bg, surface, elevated): at least
  /// 4.5:1 on each, and 5.9:1 on white in light mode (ux2 N6). [danger]
  /// (#EF4444) is a fill and dot colour only; as text it is 3.76:1 on white.
  final Color dangerText;

  /// Warning fills.
  final Color warning;

  /// Text and icons ON [warning]. At least 4.5:1.
  final Color onWarning;

  // ── Derived on demand ──────────────────────────────────────────────────
  /// Muted text drawn ON a tinted [fill] instead of on the page: a timestamp
  /// or a small label inside a bubble or card whose fill is not [bg],
  /// [surface] or [elevated] (TRD 1002-11; the assistant bubble).
  ///
  /// [textSecondary] is rated for the page, not for an arbitrary fill. This
  /// returns [textSecondary] itself when it already reaches 4.5:1 on [fill];
  /// otherwise [textSecondary] stepped in HSL lightness (lighter in
  /// [Brightness.dark], darker in light; hue and saturation kept) until it
  /// does. The guarantee: at least 4.5:1 on [fill], opaque. Only a fill no
  /// stepping can reach (none that the app's themes produce, pinned by
  /// eden_brand_tokens_test.dart C4) falls back to [text], logged once.
  ///
  /// Pass the fill the text is really painted on, and use the result as is:
  /// a translucent copy of it is no longer rated.
  Color mutedTextOn(Color fill, Brightness mode) => edenEnsureTextContrast(
    textSecondary,
    bg: fill,
    mode: mode,
    fallback: text,
    logKey: 'muted:${mode.name}:${edenBrandHex(fill)}',
  );

  /// The accent AS TEXT drawn ON a tinted [fill] instead of on the page: the
  /// web-source count and the citation titles inside the assistant bubble
  /// (TRD 1002-12).
  ///
  /// [accentText] is rated on [bg] only. This returns [accentText] itself
  /// when it already reaches 4.5:1 on [fill]; otherwise [accentText] stepped
  /// in HSL lightness (lighter in [Brightness.dark], darker in light; hue and
  /// saturation kept) until it does. The guarantee: at least 4.5:1 on
  /// [fill], opaque. Only a fill no stepping can reach falls back to [text],
  /// logged once.
  ///
  /// Pass the fill the text is really painted on, and use the result as is:
  /// a translucent copy of it is no longer rated.
  Color accentTextOn(Color fill, Brightness mode) => edenEnsureTextContrast(
    accentText,
    bg: fill,
    mode: mode,
    fallback: text,
    logKey: 'accent-on:${mode.name}:${edenBrandHex(fill)}',
  );

  /// A hairline that still reads ON a highlighted row: [text] at 7% over
  /// [border] (TRD 1203). [border] on the shell's highlight (`hoverFill`,
  /// [text] at 7% over [elevated]) is 1.01:1 dark and 1.03:1 light, so a
  /// line in [border] disappears into it; this is 1.24:1 and 1.18:1, and
  /// within a few levels of the boards' `--line2` (#383838 for #3a3a40,
  /// #d4d0c9 for #d3cdc2). The neutrals are every brand's, so a partner
  /// gets the same. Search's quote bar on its selected row is the one use.
  Color get borderOnHighlight =>
      Color.alphaBlend(text.withValues(alpha: 0.07), border);

  // ── The AO table (AOCyber design tokens, ds/aocyber/tokens.json) ───────
  // Literal values, never computed: gold-text #8a6520 is hand-picked (5.04:1
  // on #faf9f7); stepping gold would land on #8a6723 instead. onDanger and
  // onWarning are written as ink because a const cannot call edenPickOnColor;
  // eden_brand_tokens_test.dart pins that they equal edenPickOnColor(danger/warning).
  static const Color _aoGold = Color(0xFFD4A853);
  static const Color _aoInk = Color(0xFF0A0A0A);

  /// AO default, light mode.
  static const EdenBrandTokens aoLight = EdenBrandTokens(
    bg: Color(0xFFFAF9F7),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFF2F0EC),
    border: Color(0xFFE2DED6),
    text: Color(0xFF1A1A1A),
    textSecondary: Color(0xFF4A4A4A),
    textMuted: Color(0xFF6B6B6B),
    accent: _aoGold,
    onAccent: _aoInk,
    accentText: Color(0xFF8A6520),
    accent2: _aoGold,
    onAccent2: _aoInk,
    accent2Text: Color(0xFF8A6520),
    danger: EdenColors.error,
    onDanger: _aoInk,
    dangerText: Color(0xFFB91C1C),
    warning: EdenColors.warning,
    onWarning: _aoInk,
  );

  /// AO default, dark mode.
  static const EdenBrandTokens aoDark = EdenBrandTokens(
    bg: Color(0xFF0A0A0A),
    surface: Color(0xFF141414),
    elevated: Color(0xFF1A1A1A),
    border: Color(0xFF2A2A2A),
    text: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA0A0A0),
    textMuted: Color(0xFF8A8A8A),
    accent: _aoGold,
    onAccent: _aoInk,
    accentText: _aoGold,
    accent2: _aoGold,
    onAccent2: _aoInk,
    accent2Text: _aoGold,
    danger: EdenColors.error,
    onDanger: _aoInk,
    dangerText: Color(0xFFF87171),
    warning: EdenColors.warning,
    onWarning: _aoInk,
  );

  @override
  EdenBrandTokens copyWith({
    Color? bg,
    Color? surface,
    Color? elevated,
    Color? border,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? onAccent,
    Color? accentText,
    Color? accent2,
    Color? onAccent2,
    Color? accent2Text,
    Color? danger,
    Color? onDanger,
    Color? dangerText,
    Color? warning,
    Color? onWarning,
  }) {
    return EdenBrandTokens(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      border: border ?? this.border,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentText: accentText ?? this.accentText,
      accent2: accent2 ?? this.accent2,
      onAccent2: onAccent2 ?? this.onAccent2,
      accent2Text: accent2Text ?? this.accent2Text,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerText: dangerText ?? this.dangerText,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
    );
  }

  @override
  EdenBrandTokens lerp(ThemeExtension<EdenBrandTokens>? other, double t) {
    if (other is! EdenBrandTokens) return this;
    return EdenBrandTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      onAccent2: Color.lerp(onAccent2, other.onAccent2, t)!,
      accent2Text: Color.lerp(accent2Text, other.accent2Text, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
    );
  }

  List<Color> get _fields => [
    bg,
    surface,
    elevated,
    border,
    text,
    textSecondary,
    textMuted,
    accent,
    onAccent,
    accentText,
    accent2,
    onAccent2,
    accent2Text,
    danger,
    onDanger,
    dangerText,
    warning,
    onWarning,
  ];

  // Value equality over all 18 fields, so a theme that holds the same tokens
  // compares equal (and a test can compare against EdenBrandTokens.from).
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EdenBrandTokens) return false;
    return listEquals(_fields, other._fields);
  }

  @override
  int get hashCode => Object.hashAll(_fields);

  @override
  String toString() =>
      'EdenBrandTokens(bg: ${edenBrandHex(bg)}, '
      'surface: ${edenBrandHex(surface)}, elevated: ${edenBrandHex(elevated)}, '
      'border: ${edenBrandHex(border)}, text: ${edenBrandHex(text)}, '
      'textSecondary: ${edenBrandHex(textSecondary)}, '
      'textMuted: ${edenBrandHex(textMuted)}, accent: ${edenBrandHex(accent)}, '
      'onAccent: ${edenBrandHex(onAccent)}, accentText: ${edenBrandHex(accentText)}, '
      'accent2: ${edenBrandHex(accent2)}, onAccent2: ${edenBrandHex(onAccent2)}, '
      'accent2Text: ${edenBrandHex(accent2Text)}, danger: ${edenBrandHex(danger)}, '
      'onDanger: ${edenBrandHex(onDanger)}, dangerText: ${edenBrandHex(dangerText)}, '
      'warning: ${edenBrandHex(warning)}, '
      'onWarning: ${edenBrandHex(onWarning)})';
}
