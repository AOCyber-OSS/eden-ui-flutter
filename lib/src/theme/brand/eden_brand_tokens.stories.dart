// Co-located story for [EdenBrandTokens]: `component_id: brand-tokens`.
//
// One story, two goldens. The story harness pumps it once per theme mode,
// and the board picks [EdenBrandTokens.aoLight] or [EdenBrandTokens.aoDark]
// from the ambient brightness. The light and dark goldens are therefore the
// AO table in each mode, drawn in the bundled brand fonts.
//
// WHAT THE GOLDENS PIN:
//   * all 18 token colours, each labelled with its field name and hex value;
//   * Outfit (OutfitBundled) at 600/700/800 and Plus Jakarta Sans
//     (PlusJakartaSansShell) at 400-800, both read through
//     `package: kEdenFontPackage`. Tofu or Ahem squares here mean the font
//     path broke;
//   * the accent with its on-colour, the pairing every v3 button uses.
//
// Goldens are generated and compared by the CI `stories` job on Linux only
// (eden-ui-flutter#32); locally they skip. `expectUiSane` runs everywhere.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import 'eden_brand_contrast.dart';
import 'eden_brand_fonts.dart';
import 'eden_brand_tokens.dart';

/// The `brand-tokens` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenBrandTokensStories = <EdenStory>[
  EdenStory(
    id: 'brand-tokens/ao',
    component: 'brand-tokens',
    name: 'AO',
    icon: Icons.palette_outlined,
    knobs: const [],
    inputModality: EdenInputModality.pointer,
    build: (BuildContext context, _) => const _BrandTokensBoard(),
  ),
];

TextStyle _sans(double size, FontWeight weight, Color color) => TextStyle(
  fontFamily: kEdenSansFamily,
  package: kEdenFontPackage,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.3,
);

TextStyle _display(double size, FontWeight weight, Color color) => TextStyle(
  fontFamily: kEdenDisplayFamily,
  package: kEdenFontPackage,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.2,
);

class _BrandTokensBoard extends StatelessWidget {
  const _BrandTokensBoard();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).brightness == Brightness.dark
        ? EdenBrandTokens.aoDark
        : EdenBrandTokens.aoLight;
    final swatches = <(String, Color)>[
      ('bg', t.bg),
      ('surface', t.surface),
      ('elevated', t.elevated),
      ('border', t.border),
      ('text', t.text),
      ('textSecondary', t.textSecondary),
      ('textMuted', t.textMuted),
      ('accent', t.accent),
      ('onAccent', t.onAccent),
      ('accentText', t.accentText),
      ('accent2', t.accent2),
      ('onAccent2', t.onAccent2),
      ('accent2Text', t.accent2Text),
      ('danger', t.danger),
      ('onDanger', t.onDanger),
      ('dangerText', t.dangerText),
      ('warning', t.warning),
      ('onWarning', t.onWarning),
    ];
    return ColoredBox(
      color: t.bg,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final w in const [
              FontWeight.w600,
              FontWeight.w700,
              FontWeight.w800,
            ])
              Text('Outfit ${w.value}', style: _display(22, w, t.text)),
            const SizedBox(height: 8),
            for (final w in const [
              FontWeight.w400,
              FontWeight.w500,
              FontWeight.w600,
              FontWeight.w700,
              FontWeight.w800,
            ])
              Text(
                'Plus Jakarta Sans ${w.value}',
                style: _sans(14, w, t.textSecondary),
              ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Text(
                  'Accent',
                  style: _sans(14, FontWeight.w600, t.onAccent),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (name, color) in swatches)
                  _Swatch(name: name, color: color, border: t.border),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color, required this.border});

  final String name;
  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final ink = edenPickOnColor(color);
    return Container(
      width: 132,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: _sans(12, FontWeight.w600, ink)),
          Text(edenBrandHex(color), style: _sans(12, FontWeight.w400, ink)),
        ],
      ),
    );
  }
}
