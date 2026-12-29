// The v3 step-3 gate in miniature: EdenBrandTokens.aoLight / aoDark equal
// AODex's BrandTokens table field by field, every field fully opaque, so
// swapping AODex onto the library changes no pixel.
import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_fixtures/ao_token_table.dart';

Map<String, Color> _fields(EdenBrandTokens t) => <String, Color>{
  'bg': t.bg,
  'surface': t.surface,
  'elevated': t.elevated,
  'border': t.border,
  'text': t.text,
  'textSecondary': t.textSecondary,
  'textMuted': t.textMuted,
  'accent': t.accent,
  'onAccent': t.onAccent,
  'accentText': t.accentText,
  'accent2': t.accent2,
  'onAccent2': t.onAccent2,
  'accent2Text': t.accent2Text,
  'danger': t.danger,
  'onDanger': t.onDanger,
  'dangerText': t.dangerText,
  'warning': t.warning,
  'onWarning': t.onWarning,
};

void main() {
  for (final (name, tokens, table) in [
    ('aoLight', EdenBrandTokens.aoLight, kAoLightTable),
    ('aoDark', EdenBrandTokens.aoDark, kAoDarkTable),
  ]) {
    test('$name equals the AODex table, field by field, in AODex order', () {
      final fields = _fields(tokens);
      expect(fields.keys.toList(), table.keys.toList());
      for (final MapEntry(key: field, value: hex) in table.entries) {
        expect(edenBrandHex(fields[field]!), hex, reason: '$name.$field');
        expect(fields[field]!.a, 1.0, reason: '$name.$field is opaque');
      }
    });
  }

  test('the default brand resolves to the AO table in both modes', () {
    expect(
      EdenBrandTokens.from(const EdenBrandColors(), Brightness.light),
      EdenBrandTokens.aoLight,
    );
    expect(
      EdenBrandTokens.from(const EdenBrandColors(), Brightness.dark),
      EdenBrandTokens.aoDark,
    );
  });

  test('the default primary is AO gold', () {
    expect(EdenBrandColors.defaultColorPrimary, '#d4a853');
  });
}
