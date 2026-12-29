/// WCAG contrast helpers for [EdenBrandTokens].
///
/// Ported verbatim from aodex 0cc3c472a
/// `flutter/lib/src/common/brand/brand_contrast.dart` (TRD 1002-06), with the
/// eden prefix. Keep the algorithms in step with AODex until it imports these.
///
/// Pure: dart:ui [Color] and arithmetic, [HSLColor] for the lightness steps
/// and one debugPrint. Nothing here needs a Flutter binding, so
/// `eden_brand_contrast_test.dart` runs it with plain `test`.
library;

import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/painting.dart' show HSLColor;

/// The WCAG 2.x contrast ratio of [a] and [b], from 1.0 (identical) to 21.0
/// (black on white). Symmetric.
///
/// [Color.computeLuminance] is the WCAG relative luminance: sRGB
/// linearisation with the 0.03928 threshold, then the 0.2126/0.7152/0.0722
/// weights. (WCAG 2.1 quotes 0.04045; no 8-bit channel value lies between the
/// two, so the result is the same for every `#rrggbb` colour.)
double edenContrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// AO ink, the on-colour for light fills (AOCyber `on-gold`).
const Color kEdenBrandInk = Color(0xFF0A0A0A);

/// The on-colour for dark fills.
const Color kEdenBrandWhite = Color(0xFFFFFFFF);

/// Pure black: the on-colour for the narrow mid-tone band where neither
/// [kEdenBrandInk] nor [kEdenBrandWhite] reaches 4.5:1 (see [edenPickOnColor]).
const Color _black = Color(0xFF000000);

/// WCAG AA for normal text (SC 1.4.3).
const double _textAA = 4.5;

/// The colour for text and icons drawn ON [fill]: whichever of [kEdenBrandInk] and
/// [kEdenBrandWhite] contrasts more with it. Always at least 4.5:1.
///
/// Ink and white alone do NOT cover every fill. Their two ratios cross at
/// luminance ~0.186, where the better one is only 4.45:1, so a fill with
/// luminance between 0.1833 and 0.1887 (e.g. #777777) reaches 4.5:1 with
/// neither. Pure black reaches at least 4.67:1 across that band, so it is
/// the on-colour there. No fallback or log is ever needed.
Color edenPickOnColor(Color fill) {
  final onInk = edenContrastRatio(kEdenBrandInk, fill);
  final onWhite = edenContrastRatio(kEdenBrandWhite, fill);
  if (onInk >= _textAA || onWhite >= _textAA) {
    return onInk >= onWhite ? kEdenBrandInk : kEdenBrandWhite;
  }
  return _black;
}

/// How far one step moves the HSL lightness.
const double _lightnessStep = 0.04;

/// How many steps are tried before giving up.
const int _maxSteps = 12;

/// [c] as TEXT on [bg] (links, active labels, accent-coloured words): [c]
/// itself when it reaches 4.5:1, else [c] stepped in HSL lightness by 0.04
/// (lighter in [Brightness.dark], darker in light) for up to 12 steps, until
/// it does. Hue and saturation are kept, so the brand colour stays
/// recognisable. When 12 steps are not enough, returns [fallback] (the
/// `text` token) and logs
/// `[Brand] accent text contrast fallback (<mode>, <hex>)` once per
/// [logKey] (EdenBrandTokens passes slot, mode and hex; null keys on mode and
/// hex), so a theme rebuilt on every frame does not flood the console.
Color edenEnsureTextContrast(
  Color c, {
  required Color bg,
  required Brightness mode,
  required Color fallback,
  String? logKey,
}) {
  final out = _ensureContrast(c, bg: bg, mode: mode, target: _textAA);
  if (out != null) return out;
  _logOnce(
    logKey ?? 'text:${mode.name}:${edenBrandHex(c)}',
    '[Brand] accent text contrast fallback (${mode.name}, ${edenBrandHex(c)})',
  );
  return fallback;
}

/// WCAG AA for user-interface components and graphics (SC 1.4.11).
const double _nonTextAA = 3.0;

/// [c] as a NON-TEXT mark on [bg] (rings, borders, focus indicators): the
/// same stepping as [edenEnsureTextContrast], to 3:1 instead of 4.5:1. Logs
/// `[Brand] accent non-text contrast fallback (<mode>, <hex>)` once per
/// [logKey] when it returns [fallback].
Color edenEnsureNonTextContrast(
  Color c, {
  required Color bg,
  required Brightness mode,
  required Color fallback,
  String? logKey,
}) {
  final out = _ensureContrast(c, bg: bg, mode: mode, target: _nonTextAA);
  if (out != null) return out;
  _logOnce(
    logKey ?? 'non-text:${mode.name}:${edenBrandHex(c)}',
    '[Brand] accent non-text contrast fallback '
    '(${mode.name}, ${edenBrandHex(c)})',
  );
  return fallback;
}

/// `#rrggbb`, lower case, alpha dropped: the form brand hexes are written in.
String edenBrandHex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// Keys that have already logged a contrast fallback.
final Set<String> _loggedFallbacks = <String>{};

void _logOnce(String key, String message) {
  if (_loggedFallbacks.add(key)) debugPrint(message);
}

/// Steps [c] until it reaches [target] against [bg], or returns null.
Color? _ensureContrast(
  Color c, {
  required Color bg,
  required Brightness mode,
  required double target,
}) {
  if (edenContrastRatio(c, bg) >= target) return c;
  final hsl = HSLColor.fromColor(c);
  final direction = mode == Brightness.dark ? 1 : -1;
  for (var step = 1; step <= _maxSteps; step++) {
    final lightness = (hsl.lightness + direction * _lightnessStep * step).clamp(
      0.0,
      1.0,
    );
    final candidate = hsl.withLightness(lightness).toColor();
    if (edenContrastRatio(candidate, bg) >= target) return candidate;
  }
  return null;
}
