// Ported from aodex 0cc3c472a flutter/test/brand/brand_contrast_test.dart
// (TRD 1002-06): the WCAG contrast helpers behind EdenBrandTokens.
// The AODex-only incognito-marker group is not ported (app-specific).
//
// Plain `test`, no binding: brand_contrast.dart is pure (dart:ui Color and
// math, HSLColor for the lightness steps, debugPrint for the one log).
//
// Every reference ratio below was computed independently with the WCAG 2.x
// relative-luminance formula (sRGB linearisation, 0.2126/0.7152/0.0722
// weights, (L1 + 0.05) / (L2 + 0.05)), not read back from this code.
import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart' show DebugPrintCallback, debugPrint;
import 'package:flutter/painting.dart' show HSLColor;
import 'package:flutter_test/flutter_test.dart';

import 'package:eden_ui_flutter/eden_ui.dart';

const _ink = Color(0xFF0A0A0A);
const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _gold = Color(0xFFD4A853);
const _goldText = Color(0xFF8A6520);
const _lightBg = Color(0xFFFAF9F7);
const _darkBg = Color(0xFF0A0A0A);
const _partnerBlue = Color(0xFF1E6FD9);
const _nearWhite = Color(0xFFF2F2F2);
const _lightText = Color(0xFF1A1A1A);

/// Collects every debugPrint line for the duration of [body].
List<String> _capturePrints(void Function() body) {
  final lines = <String>[];
  final DebugPrintCallback saved = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null) lines.add(message);
  };
  try {
    body();
  } finally {
    debugPrint = saved;
  }
  return lines;
}

void main() {
  group('edenContrastRatio (WCAG 2.x relative luminance)', () {
    // (a, b, expected ratio, tolerance)
    final references = <(String, Color, Color, double, double)>[
      ('black on white is the maximum', _black, _white, 21.0, 0.001),
      ('a colour against itself is the minimum', _gold, _gold, 1.0, 0.001),
      ('ink on AO gold (on-gold)', _gold, _ink, 8.98, 0.01),
      (
        'white on AO gold (why onPrimary is unusable)',
        _white,
        _gold,
        2.20,
        0.01,
      ),
      ('AO gold-text on the light bg', _goldText, _lightBg, 5.04, 0.02),
      ('AO gold as text on the light bg fails', _gold, _lightBg, 2.10, 0.01),
      ('white on the partner blue', _white, _partnerBlue, 4.85, 0.01),
      (
        'partner blue as text on the dark bg fails',
        _partnerBlue,
        _darkBg,
        4.08,
        0.01,
      ),
      // WebAIM's well-known boundary: #767676 is the lightest grey that
      // passes 4.5:1 on white.
      (
        '#767676 on white (WebAIM boundary)',
        const Color(0xFF767676),
        _white,
        4.54,
        0.01,
      ),
    ];

    for (final (name, a, b, expected, tolerance) in references) {
      test(name, () {
        expect(edenContrastRatio(a, b), closeTo(expected, tolerance));
      });
    }

    test('is symmetric', () {
      expect(edenContrastRatio(_ink, _gold), edenContrastRatio(_gold, _ink));
      expect(
        edenContrastRatio(_partnerBlue, _lightBg),
        edenContrastRatio(_lightBg, _partnerBlue),
      );
    });
  });

  group('edenPickOnColor', () {
    final cases = <(String, Color, Color)>[
      ('AO gold takes ink', _gold, _ink),
      ('the partner blue takes white', _partnerBlue, _white),
      ('a near-white fill takes ink', _nearWhite, _ink),
      ('a near-black fill takes white', const Color(0xFF111111), _white),
    ];
    for (final (name, fill, on) in cases) {
      test(name, () {
        expect(edenPickOnColor(fill), on);
      });
    }

    test('nine hand-picked fills across hue and lightness reach 4.5:1', () {
      const fills = <Color>[
        _gold,
        _partnerBlue,
        Color(0xFF0F8A6A), // partner green
        Color(0xFFEF4444), // red
        Color(0xFFF59E0B), // amber
        Color(0xFF7C3AED), // violet
        Color(0xFFE11D48), // rose
        _nearWhite,
        Color(0xFF111111),
      ];
      for (final fill in fills) {
        final best = [
          edenContrastRatio(_ink, fill),
          edenContrastRatio(_white, fill),
        ].reduce((a, b) => a > b ? a : b);
        expect(best, greaterThanOrEqualTo(4.5), reason: '$fill');
        expect(
          edenContrastRatio(edenPickOnColor(fill), fill),
          greaterThanOrEqualTo(4.5),
          reason: '$fill',
        );
      }
    });

    // The TRD stated "for ANY fill, max(ratio vs #0a0a0a, ratio vs #ffffff)
    // >= 4.5". That is false: the two curves cross at luminance ~0.186,
    // where the best of the two is 4.4495. Fills with luminance in
    // (0.1833, 0.1887), such as #777777 and #787878, reach 4.5 with
    // neither. Pure black does reach it there (>= 4.67), so edenPickOnColor
    // takes black in that band and the guarantee holds for every fill.
    test('mid-tone band: neither ink nor white reaches 4.5, black does', () {
      const fill = Color(0xFF777777);
      expect(edenContrastRatio(_ink, fill), lessThan(4.5));
      expect(edenContrastRatio(_white, fill), lessThan(4.5));
      expect(edenPickOnColor(fill), _black);
      expect(edenContrastRatio(edenPickOnColor(fill), fill), greaterThanOrEqualTo(4.5));
    });

    test(
      'every fill gets an on-colour of at least 4.5:1 (exhaustive sweep)',
      () {
        final fills = <Color>[
          for (var v = 0; v < 256; v++) Color.fromARGB(255, v, v, v),
          for (var h = 0; h < 360; h += 10)
            for (final s in const [0.25, 0.5, 0.75, 1.0])
              for (var l = 0; l <= 50; l++)
                HSLColor.fromAHSL(1, h.toDouble(), s, l / 50).toColor(),
        ];
        for (final fill in fills) {
          expect(
            edenContrastRatio(edenPickOnColor(fill), fill),
            greaterThanOrEqualTo(4.5),
            reason: '$fill',
          );
        }
      },
    );
  });

  group('edenEnsureTextContrast', () {
    test('a colour that already reaches 4.5:1 is returned unchanged', () {
      final out = edenEnsureTextContrast(
        _partnerBlue,
        bg: _lightBg,
        mode: Brightness.light,
        fallback: _lightText,
        logKey: 'test:unchanged',
      );
      expect(out, _partnerBlue);
    });

    test(
      'the partner blue on the dark bg steps to a lighter blue at 4.5:1',
      () {
        final out = edenEnsureTextContrast(
          _partnerBlue,
          bg: _darkBg,
          mode: Brightness.dark,
          fallback: const Color(0xFFF5F5F5),
          logKey: 'test:blue-dark',
        );
        expect(edenContrastRatio(out, _darkBg), greaterThanOrEqualTo(4.5));
        final before = HSLColor.fromColor(_partnerBlue);
        final after = HSLColor.fromColor(out);
        expect(after.lightness, greaterThan(before.lightness));
        // Still the partner's blue: only the lightness moved.
        expect(after.hue, closeTo(before.hue, 1.0));
      },
    );

    // 12 steps of 0.04 take #f2f2f2 (lightness 0.95) only down to ~#787878,
    // 4.2:1 on #faf9f7, so this input belongs to the fallback case (TRD
    // recovery: assert the fallback, never raise the step cap).
    test('a near-white on the light bg falls back to text and logs once', () {
      Color? first;
      Color? second;
      final lines = _capturePrints(() {
        first = edenEnsureTextContrast(
          _nearWhite,
          bg: _lightBg,
          mode: Brightness.light,
          fallback: _lightText,
          logKey: 'test:near-white-light',
        );
        second = edenEnsureTextContrast(
          _nearWhite,
          bg: _lightBg,
          mode: Brightness.light,
          fallback: _lightText,
          logKey: 'test:near-white-light',
        );
      });
      expect(first, _lightText);
      expect(second, _lightText);
      expect(lines, ['[Brand] accent text contrast fallback (light, #f2f2f2)']);
    });

    test('a different key logs its own fallback once', () {
      final lines = _capturePrints(() {
        for (var i = 0; i < 3; i++) {
          edenEnsureTextContrast(
            _nearWhite,
            bg: _lightBg,
            mode: Brightness.light,
            fallback: _lightText,
            logKey: 'test:near-white-light-other-slot',
          );
        }
      });
      expect(lines, hasLength(1));
    });

    test('a passing colour never logs', () {
      final lines = _capturePrints(() {
        edenEnsureTextContrast(
          _goldText,
          bg: _lightBg,
          mode: Brightness.light,
          fallback: _lightText,
          logKey: 'test:passing',
        );
      });
      expect(lines, isEmpty);
    });
  });

  // Rings, borders and focus indicators: WCAG 1.4.11 asks 3:1, not 4.5:1.
  group('edenEnsureNonTextContrast', () {
    test('AO gold as a ring on the light bg (2.10:1) steps darker to 3:1', () {
      final out = edenEnsureNonTextContrast(
        _gold,
        bg: _lightBg,
        mode: Brightness.light,
        fallback: _lightText,
        logKey: 'test:ring-gold-light',
      );
      expect(edenContrastRatio(out, _lightBg), greaterThanOrEqualTo(3.0));
      expect(
        HSLColor.fromColor(out).lightness,
        lessThan(HSLColor.fromColor(_gold).lightness),
      );
    });

    test('the partner blue on the dark bg (4.08:1) already passes 3:1', () {
      final out = edenEnsureNonTextContrast(
        _partnerBlue,
        bg: _darkBg,
        mode: Brightness.dark,
        fallback: const Color(0xFFF5F5F5),
        logKey: 'test:ring-blue-dark',
      );
      expect(out, _partnerBlue);
    });

    // A saturated near-white yellow: 12 steps down only reach #fafa00,
    // which is still ~1.1:1 on #faf9f7.
    test('an ivory ring on the light bg falls back and logs once', () {
      const ivory = Color(0xFFFFFFF0);
      final outs = <Color>[];
      final lines = _capturePrints(() {
        for (var i = 0; i < 2; i++) {
          outs.add(
            edenEnsureNonTextContrast(
              ivory,
              bg: _lightBg,
              mode: Brightness.light,
              fallback: _lightText,
              logKey: 'test:ring-ivory-light',
            ),
          );
        }
      });
      expect(outs, [_lightText, _lightText]);
      expect(lines, [
        '[Brand] accent non-text contrast fallback (light, #fffff0)',
      ]);
    });
  });
}
