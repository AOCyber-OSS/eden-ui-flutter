// Ported from aodex 0cc3c472a flutter/test/brand/brand_tokens_test.dart
// (TRD 1002-06): EdenBrandTokens, the semantic colour tokens every v3 widget
// reads. AODex's EdenTheme and EdenAdaptiveTheme (brandLightTheme /
// goldenBrandTheme) are app code; C4 and A4 sweep the library's own EdenTheme
// and EdenAdaptiveTheme with the tokens attached instead.
//
// AO values are a literal table (the AOCyber design tokens); only partner
// values are derived. The expected AO hexes below are typed from that table,
// not read back from brand_tokens.dart.
import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/foundation.dart' show DebugPrintCallback, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';


import '_fixtures/partner_brand_fixture.dart';

const _ink = Color(0xFF0A0A0A);
const _white = Color(0xFFFFFFFF);
const _gold = Color(0xFFD4A853);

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
  group('AO default tokens are the AOCyber table', () {
    test('dark', () {
      final t = EdenBrandTokens.from(const EdenBrandColors(), Brightness.dark);
      expect(t.bg, const Color(0xFF0A0A0A));
      expect(t.surface, const Color(0xFF141414));
      expect(t.elevated, const Color(0xFF1A1A1A));
      expect(t.border, const Color(0xFF2A2A2A));
      expect(t.text, const Color(0xFFF5F5F5));
      expect(t.textSecondary, const Color(0xFFA0A0A0));
      expect(t.textMuted, const Color(0xFF8A8A8A));
      expect(t.accent, _gold);
      expect(t.accentText, _gold);
      expect(t.onAccent, _ink);
      // AO has one accent family.
      expect(t.accent2, t.accent);
      expect(t.onAccent2, t.onAccent);
      expect(t.accent2Text, t.accentText);
      // Status colours: EdenColors, with AA on-colours.
      expect(t.danger, EdenColors.error);
      expect(t.onDanger, _ink);
      expect(t.warning, EdenColors.warning);
      expect(t.onWarning, _ink);
      expect(t.onDanger, edenPickOnColor(t.danger));
      expect(t.onWarning, edenPickOnColor(t.warning));
    });

    test('light', () {
      final t = EdenBrandTokens.from(const EdenBrandColors(), Brightness.light);
      expect(t.bg, const Color(0xFFFAF9F7));
      expect(t.surface, const Color(0xFFFFFFFF));
      expect(t.elevated, const Color(0xFFF2F0EC));
      expect(t.border, const Color(0xFFE2DED6));
      expect(t.text, const Color(0xFF1A1A1A));
      expect(t.textSecondary, const Color(0xFF4A4A4A));
      expect(t.textMuted, const Color(0xFF6B6B6B));
      expect(t.accent, _gold);
      // Hand-picked gold-text, NOT derived (stepping gold would give #8a6723).
      expect(t.accentText, const Color(0xFF8A6520));
      expect(t.onAccent, _ink);
      expect(t.accent2, t.accent);
      expect(t.onAccent2, t.onAccent);
      expect(t.accent2Text, t.accentText);
      expect(t.danger, EdenColors.error);
      expect(t.onDanger, _ink);
      expect(t.warning, EdenColors.warning);
      expect(t.onWarning, _ink);
      expect(t.onDanger, edenPickOnColor(t.danger));
      expect(t.onWarning, edenPickOnColor(t.warning));
    });
  });

  group('partner tokens (the TEST PARTNER fixture)', () {
    const partner = kPartnerBrandColors;

    test('light: the blue primary drives the accent, green the accent2', () {
      final t = EdenBrandTokens.from(partner, Brightness.light);
      expect(t.accent, const Color(0xFF1E6FD9));
      // White on the blue is 4.85:1, ink only 4.08:1.
      expect(t.onAccent, _white);
      expect(edenContrastRatio(t.accentText, t.bg), greaterThanOrEqualTo(4.5));
      expect(t.accent2, const Color(0xFF0F8A6A));
      expect(edenContrastRatio(t.onAccent2, t.accent2), greaterThanOrEqualTo(4.5));
      // The green is only 4.10:1 on #faf9f7, so its text form is stepped.
      expect(edenContrastRatio(t.accent2Text, t.bg), greaterThanOrEqualTo(4.5));
      expect(t.accent2Text, isNot(t.accent2));
    });

    test('dark: the _DARK values drive both families', () {
      final t = EdenBrandTokens.from(partner, Brightness.dark);
      expect(t.accent, const Color(0xFF6AA7FF));
      expect(t.accent2, const Color(0xFF3FD1A8));
      expect(
        edenContrastRatio(t.accentText, const Color(0xFF0A0A0A)),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        edenContrastRatio(t.accent2Text, const Color(0xFF0A0A0A)),
        greaterThanOrEqualTo(4.5),
      );
      expect(edenContrastRatio(t.onAccent, t.accent), greaterThanOrEqualTo(4.5));
      expect(edenContrastRatio(t.onAccent2, t.accent2), greaterThanOrEqualTo(4.5));
    });

    test(
      'without _DARK values the dark accent derives from the light primary',
      () {
        const brand = EdenBrandColors(colorPrimary: '#1e6fd9');
        final t = EdenBrandTokens.from(brand, Brightness.dark);
        expect(t.accent, const Color(0xFF1E6FD9));
        // #1e6fd9 is only 4.08:1 as text on #0a0a0a; its text form is a
        // lighter step that clears 4.5:1.
        expect(t.accentText, isNot(t.accent));
        expect(edenContrastRatio(t.accentText, t.bg), greaterThanOrEqualTo(4.5));
        // No accent set: the second family is the primary family.
        expect(t.accent2, t.accent);
        expect(t.accent2Text, t.accentText);
      },
    );

    test(
      "malformed BRAND_COLOR_ACCENT 'blue': accent2 falls back to accent",
      () {
        const brand = EdenBrandColors(colorPrimary: '#1e6fd9', colorAccent: 'blue');
        late EdenBrandTokens t;
        final lines = _capturePrints(() {
          expect(
            () => t = EdenBrandTokens.from(brand, Brightness.light),
            returnsNormally,
          );
        });
        expect(t.accent2, t.accent);
        expect(t.onAccent2, t.onAccent);
        expect(t.accent2Text, t.accentText);
        expect(lines, [
          '[Brand] rejected malformed brand value; using default '
              "(BRAND_COLOR_ACCENT='blue')",
        ]);
      },
    );

    test(
      'malformed BRAND_COLOR_PRIMARY falls back to the AO accent family',
      () {
        const brand = EdenBrandColors(colorPrimary: '#1e6fd9;{<\nDROP TABLE');
        late EdenBrandTokens light;
        late EdenBrandTokens dark;
        _capturePrints(() {
          light = EdenBrandTokens.from(brand, Brightness.light);
          dark = EdenBrandTokens.from(brand, Brightness.dark);
        });
        expect(light, EdenBrandTokens.aoLight);
        expect(dark, EdenBrandTokens.aoDark);
      },
    );

    test('neutrals and status colours stay AO in both modes', () {
      for (final mode in Brightness.values) {
        final t = EdenBrandTokens.from(partner, mode);
        final ao = EdenBrandTokens.from(const EdenBrandColors(), mode);
        expect(t.bg, ao.bg, reason: '$mode bg');
        expect(t.surface, ao.surface, reason: '$mode surface');
        expect(t.elevated, ao.elevated, reason: '$mode elevated');
        expect(t.border, ao.border, reason: '$mode border');
        expect(t.text, ao.text, reason: '$mode text');
        expect(t.textSecondary, ao.textSecondary, reason: '$mode secondary');
        expect(t.textMuted, ao.textMuted, reason: '$mode muted');
        expect(t.danger, ao.danger, reason: '$mode danger');
        expect(t.onDanger, ao.onDanger, reason: '$mode onDanger');
        expect(t.warning, ao.warning, reason: '$mode warning');
        expect(t.onWarning, ao.onWarning, reason: '$mode onWarning');
      }
    });

    test('a partner visibly differs from AO in both modes', () {
      for (final mode in Brightness.values) {
        final t = EdenBrandTokens.from(partner, mode);
        final ao = EdenBrandTokens.from(const EdenBrandColors(), mode);
        expect(t.accent, isNot(ao.accent), reason: '$mode');
        expect(t.accent2, isNot(ao.accent2), reason: '$mode');
      }
    });
  });

  group('AA holds for every brand and mode', () {
    final brands = <String, EdenBrandColors>{
      'AO': const EdenBrandColors(),
      'partner': kPartnerBrandColors,
      'partner without _DARK': const EdenBrandColors(
        colorPrimary: '#1e6fd9',
        colorAccent: '#0f8a6a',
      ),
      // A mid-tone fill in the band where neither ink nor white reaches 4.5.
      'mid-tone grey': const EdenBrandColors(colorPrimary: '#777777'),
    };
    for (final MapEntry(key: name, value: brand) in brands.entries) {
      for (final mode in Brightness.values) {
        test('$name ${mode.name}', () {
          final t = EdenBrandTokens.from(brand, mode);
          final pairs = <String, (Color, Color)>{
            'onAccent': (t.onAccent, t.accent),
            'onAccent2': (t.onAccent2, t.accent2),
            'onDanger': (t.onDanger, t.danger),
            'onWarning': (t.onWarning, t.warning),
            'accentText': (t.accentText, t.bg),
            'accent2Text': (t.accent2Text, t.bg),
            'text': (t.text, t.bg),
            'textSecondary': (t.textSecondary, t.bg),
            'textMuted': (t.textMuted, t.bg),
          };
          for (final MapEntry(key: slot, value: (fg, bg)) in pairs.entries) {
            expect(
              edenContrastRatio(fg, bg),
              greaterThanOrEqualTo(4.5),
              reason: slot,
            );
          }
        });
      }
    }
  });

  group('ThemeExtension contract', () {
    final a = EdenBrandTokens.from(const EdenBrandColors(), Brightness.light);
    final b = EdenBrandTokens.from(
      kPartnerBrandColors,
      Brightness.dark,
    );

    test('copyWith() with no arguments is an equal copy', () {
      expect(a.copyWith(), a);
      expect(b.copyWith(), b);
    });

    test('copyWith replaces only the named field', () {
      final c = a.copyWith(accent: const Color(0xFF123456));
      expect(c.accent, const Color(0xFF123456));
      expect(c.copyWith(accent: a.accent), a);
    });

    test('lerp ends at each side and mixes per field in between', () {
      expect(a.lerp(b, 0), a);
      expect(a.lerp(b, 1), b);
      final mid = a.lerp(b, 0.5);
      expect(mid.accent, Color.lerp(a.accent, b.accent, 0.5));
      expect(mid.bg, Color.lerp(a.bg, b.bg, 0.5));
      expect(mid.onWarning, Color.lerp(a.onWarning, b.onWarning, 0.5));
    });

    test('lerp with a null other keeps this', () {
      expect(a.lerp(null, 0.5), a);
    });

    test('equal tokens are == and share a hashCode', () {
      final again = EdenBrandTokens.from(const EdenBrandColors(), Brightness.light);
      expect(again, a);
      expect(again.hashCode, a.hashCode);
      expect(a, isNot(b));
    });
  });

  group('context.edenBrandTokens', () {
    testWidgets('reads the theme extension when one is attached', (
      tester,
    ) async {
      final tokens = EdenBrandTokens.from(
        kPartnerBrandColors,
        Brightness.light,
      );
      late EdenBrandTokens seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: [tokens]),
          home: Builder(
            builder: (context) {
              seen = context.edenBrandTokens;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen, tokens);
    });

    // One pump per test: re-pumping MaterialApp with a new theme animates
    // (AnimatedTheme), so the first frame would still see the old one.
    testWidgets('falls back to the AO light tokens for a bare MaterialApp', (
      tester,
    ) async {
      late EdenBrandTokens seen;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              seen = context.edenBrandTokens;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen, EdenBrandTokens.aoLight);
    });

    testWidgets(
      'falls back to the AO dark tokens for a bare dark MaterialApp',
      (tester) async {
        late EdenBrandTokens seen;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: Brightness.dark),
            home: Builder(
              builder: (context) {
                seen = context.edenBrandTokens;
                return const SizedBox();
              },
            ),
          ),
        );
        expect(seen, EdenBrandTokens.aoDark);
      },
    );
  });

  // TRD 1002-11: muted text drawn ON a tinted fill (the assistant bubble's
  // timestamp and 'Used' label). textSecondary is rated for the page, not for
  // a fill, so the bubble asks for a colour rated against its own fill.
  group('mutedTextOn (TRD 1002-11)', () {
    test('C1 returns textSecondary unchanged when it is already AA on the '
        'fill', () {
      const t = EdenBrandTokens.aoLight;
      final fill = t.bg;
      expect(edenContrastRatio(t.textSecondary, fill), greaterThanOrEqualTo(4.5));

      expect(t.mutedTextOn(fill, Brightness.light), t.textSecondary);
    });

    test('C2 steps textSecondary to AA on a fill where it falls short, '
        'opaque, hue kept', () {
      // A slate-blue secondary on a pale blue-grey fill: 3.1:1.
      final t = EdenBrandTokens.aoLight.copyWith(
        textSecondary: const Color(0xFF6B7A99),
      );
      const fill = Color(0xFFD6DCE8);
      expect(edenContrastRatio(t.textSecondary, fill), lessThan(4.5));

      final muted = t.mutedTextOn(fill, Brightness.light);
      expect(muted, isNot(t.textSecondary));
      expect(edenContrastRatio(muted, fill), greaterThanOrEqualTo(4.5));
      expect(muted.a, 1.0);
      expect(
        HSLColor.fromColor(muted).hue,
        moreOrLessEquals(HSLColor.fromColor(t.textSecondary).hue, epsilon: 2),
      );
      expect(
        HSLColor.fromColor(muted).lightness,
        lessThan(HSLColor.fromColor(t.textSecondary).lightness),
        reason: 'light mode steps darker',
      );
    });

    test('C3 returns the text token when stepping cannot reach AA', () {
      // Dark mode steps LIGHTER; on a white fill that never reaches 4.5:1.
      const t = EdenBrandTokens.aoDark;
      const fill = Color(0xFFFFFFFF);
      late Color muted;
      final lines = _capturePrints(
        () => muted = t.mutedTextOn(fill, Brightness.dark),
      );

      expect(muted, t.text);
      expect(lines, hasLength(1));
      expect(lines.single, contains('contrast fallback (dark, #a0a0a0)'));
    });

    // testWidgets: the production themes go through EdenTheme, whose
    // GoogleFonts type scale needs a binding (see brand_theme_test.dart).
    testWidgets('C4 AA on the assistant bubble fill: AO and partner, light '
        'and dark, EdenTheme and EdenAdaptiveTheme', (tester) async {
      for (final (name, read) in [
        ('ao', const EdenBrandColors()),
        ('partner', kPartnerBrandColors),
      ]) {
        final brand = read;
        for (final mode in Brightness.values) {
          final themes = {
            'eden': _edenTheme(brand, mode),
            'adaptive': _adaptiveTheme(brand, mode),
          };
          for (final MapEntry(key: kind, value: theme) in themes.entries) {
            final tokens = theme.extension<EdenBrandTokens>()!;
            final fill = theme.colorScheme.surfaceContainerHighest;
            final muted = tokens.mutedTextOn(fill, mode);
            final where = '$name ${mode.name} $kind on ${edenBrandHex(fill)}';
            expect(
              edenContrastRatio(muted, fill),
              greaterThanOrEqualTo(4.5),
              reason: where,
            );
            expect(muted.a, 1.0, reason: where);
          }
        }
      }
    });
  });

  // TRD 1002-12: the accent drawn AS TEXT on a tinted fill (the web-source
  // count and the citation titles in the assistant bubble). accentText is
  // rated on bg only; on the AO light bubble it is 4.11:1.
  //
  // TEST LIST
  //   A1. accentText unchanged when it is already AA on the fill.
  //   A2. below 4.5:1 it steps: AA, opaque, hue kept, darker in light mode.
  //   A3. a fill no stepping reaches: the text token, logged once.
  //   A4. sweep: AO and partner x light, dark x EdenTheme, EdenAdaptiveTheme, on the
  //       assistant bubble fill: AA and opaque; accentText itself where it
  //       already passes.
  //   A5. on the page (bg) it is accentText, every brand and mode.
  group('accentTextOn (TRD 1002-12)', () {
    test('A1 returns accentText unchanged when it is already AA on the '
        'fill', () {
      const light = EdenBrandTokens.aoLight;
      expect(
        edenContrastRatio(light.accentText, light.bg),
        greaterThanOrEqualTo(4.5),
      );
      expect(light.accentTextOn(light.bg, Brightness.light), light.accentText);

      const dark = EdenBrandTokens.aoDark;
      const darkFill = Color(0xFF3A342B);
      expect(
        edenContrastRatio(dark.accentText, darkFill),
        greaterThanOrEqualTo(4.5),
      );
      expect(dark.accentTextOn(darkFill, Brightness.dark), dark.accentText);
    });

    test('A2 steps accentText to AA on a fill where it falls short, opaque, '
        'hue kept', () {
      // Gold-text on the AO light assistant bubble: 4.11:1.
      const t = EdenBrandTokens.aoLight;
      const fill = Color(0xFFECE1D4);
      expect(edenContrastRatio(t.accentText, fill), lessThan(4.5));

      final accent = t.accentTextOn(fill, Brightness.light);
      expect(accent, isNot(t.accentText));
      expect(edenContrastRatio(accent, fill), greaterThanOrEqualTo(4.5));
      expect(accent.a, 1.0);
      expect(
        HSLColor.fromColor(accent).hue,
        moreOrLessEquals(HSLColor.fromColor(t.accentText).hue, epsilon: 2),
      );
      expect(
        HSLColor.fromColor(accent).lightness,
        lessThan(HSLColor.fromColor(t.accentText).lightness),
        reason: 'light mode steps darker',
      );
    });

    test('A3 returns the text token when stepping cannot reach AA', () {
      // Dark mode steps LIGHTER; gold on a white fill never reaches 4.5:1.
      const t = EdenBrandTokens.aoDark;
      const fill = Color(0xFFFFFFFF);
      late Color accent;
      final lines = _capturePrints(
        () => accent = t.accentTextOn(fill, Brightness.dark),
      );

      expect(accent, t.text);
      expect(lines, hasLength(1));
      expect(lines.single, contains('contrast fallback (dark, #d4a853)'));
    });

    // testWidgets for the same reason as C4: EdenTheme needs a binding.
    testWidgets('A4 AA on the assistant bubble fill: AO and partner, light '
        'and dark, EdenTheme and EdenAdaptiveTheme', (tester) async {
      for (final (name, read) in [
        ('ao', const EdenBrandColors()),
        ('partner', kPartnerBrandColors),
      ]) {
        final brand = read;
        for (final mode in Brightness.values) {
          final themes = {
            'eden': _edenTheme(brand, mode),
            'adaptive': _adaptiveTheme(brand, mode),
          };
          for (final MapEntry(key: kind, value: theme) in themes.entries) {
            final tokens = theme.extension<EdenBrandTokens>()!;
            final fill = theme.colorScheme.surfaceContainerHighest;
            final accent = tokens.accentTextOn(fill, mode);
            final where = '$name ${mode.name} $kind on ${edenBrandHex(fill)}';
            expect(
              edenContrastRatio(accent, fill),
              greaterThanOrEqualTo(4.5),
              reason: where,
            );
            expect(accent.a, 1.0, reason: where);
            if (edenContrastRatio(tokens.accentText, fill) >= 4.5) {
              expect(accent, tokens.accentText, reason: '$where: already AA');
            }
          }
        }
      }
    });

    test('A5 on the page it is accentText: AO and partner, light and dark', () {
      for (final (name, brand) in [
        ('ao', const EdenBrandColors()),
        ('partner', kPartnerBrandColors),
      ]) {
        for (final mode in Brightness.values) {
          final t = EdenBrandTokens.from(brand, mode);
          expect(
            t.accentTextOn(t.bg, mode),
            t.accentText,
            reason: '$name ${mode.name}',
          );
        }
      }
    });
  });
}

/// [theme] with the tokens for [brand] in [mode] appended, the way AODex's
/// `_withTokens` attaches them to its production theme.
ThemeData _withTokens(ThemeData theme, EdenBrandColors brand, Brightness mode) =>
    theme.copyWith(
      extensions: [
        ...theme.extensions.values,
        EdenBrandTokens.from(brand, mode),
      ],
    );

/// The library's default theme, as AODex uses it for the AO brand.
ThemeData _edenTheme(EdenBrandColors brand, Brightness mode) => _withTokens(
  mode == Brightness.light ? EdenTheme.light() : EdenTheme.dark(),
  brand,
  mode,
);

/// The library's adaptive theme seeded with the brand primary, as AODex uses
/// it for a partner brand.
ThemeData _adaptiveTheme(EdenBrandColors brand, Brightness mode) {
  final hex = mode == Brightness.dark
      ? (brand.colorPrimaryDark ?? brand.colorPrimary)
      : brand.colorPrimary;
  return _withTokens(
    mode == Brightness.light
        ? EdenAdaptiveTheme.lightFromConfig(brandHex: hex)
        : EdenAdaptiveTheme.darkFromConfig(brandHex: hex),
    brand,
    mode,
  );
}
