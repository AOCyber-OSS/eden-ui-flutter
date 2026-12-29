// The Eden UI v3 FIELD tokens: status tones and the scheduler lane
// (eden-ui-flutter#80).
//
// TEST LIST, written before the tokens (it is the reviewable artifact):
//
//   status
//   1. the five tones carry the v3 board's LIGHT dot and ink, value for
//      value (scheduled, in progress, done, waiting, urgent)
//   2. every light ink reaches 4.5:1 on the light surface AND the page, and
//      every light dot 3:1 on the surface (a dot is a graphic, SC 1.4.11)
//   3. every dark ink reaches 4.5:1 on the dark surface AND the page, and
//      every dark dot 3:1 on the surface
//   4. no two tones share a dot, in either mode
//   5. dark differs from light for every tone (a tone that did not move
//      would be the light colour on a dark page)
//
// The DARK values are PROVISIONAL: the v3 brand-tokens design holds dark
// status colours until Mark's mockup review is done, so cases 3 and 5 pin
// the contrast and the difference, never the hex.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const EdenBrandTokens _light = EdenBrandTokens.aoLight;
const EdenBrandTokens _dark = EdenBrandTokens.aoDark;

void main() {
  group('status tones', () {
    test('case 1: the five tones carry the board light dot and ink', () {
      const Map<EdenFieldStatus, List<int>>
      board = <EdenFieldStatus, List<int>>{
        // status: [dot, ink], the issue's pinned light pairs.
        EdenFieldStatus.scheduled: <int>[0xFF3B82F6, 0xFF1E40AF],
        EdenFieldStatus.inProgress: <int>[0xFFD97706, 0xFF854D0E],
        EdenFieldStatus.done: <int>[0xFF059669, 0xFF166534],
        // waiting is stone and urgent is red, the Biz Level 2 boards' tones.
        EdenFieldStatus.waiting: <int>[0xFF78716C, 0xFF44403C],
        EdenFieldStatus.urgent: <int>[0xFFDC2626, 0xFF991B1B],
      };
      expect(board.keys, unorderedEquals(EdenFieldStatus.values));
      for (final MapEntry<EdenFieldStatus, List<int>> e in board.entries) {
        final EdenFieldStatusColors c = edenFieldStatusColors(
          e.key,
          Brightness.light,
        );
        expect(c.dot, Color(e.value[0]), reason: '${e.key.name} dot');
        expect(c.ink, Color(e.value[1]), reason: '${e.key.name} ink');
      }
    });

    test('case 2: light ink reaches 4.5:1 and the dot 3:1', () {
      for (final EdenFieldStatus s in EdenFieldStatus.values) {
        final EdenFieldStatusColors c = edenFieldStatusColors(
          s,
          Brightness.light,
        );
        for (final Color ground in <Color>[_light.surface, _light.bg]) {
          expect(
            edenContrastRatio(c.ink, ground),
            greaterThanOrEqualTo(4.5),
            reason: '${s.name} ink on ${edenBrandHex(ground)}',
          );
        }
        expect(
          edenContrastRatio(c.dot, _light.surface),
          greaterThanOrEqualTo(3.0),
          reason: '${s.name} dot on the surface',
        );
      }
    });

    test('case 3: dark ink reaches 4.5:1 and the dot 3:1', () {
      for (final EdenFieldStatus s in EdenFieldStatus.values) {
        final EdenFieldStatusColors c = edenFieldStatusColors(
          s,
          Brightness.dark,
        );
        for (final Color ground in <Color>[_dark.surface, _dark.bg]) {
          expect(
            edenContrastRatio(c.ink, ground),
            greaterThanOrEqualTo(4.5),
            reason: '${s.name} ink on ${edenBrandHex(ground)}',
          );
        }
        expect(
          edenContrastRatio(c.dot, _dark.surface),
          greaterThanOrEqualTo(3.0),
          reason: '${s.name} dot on the surface',
        );
      }
    });

    test('case 4: no two tones share a dot, in either mode', () {
      for (final Brightness mode in Brightness.values) {
        final Set<Color> dots = <Color>{
          for (final EdenFieldStatus s in EdenFieldStatus.values)
            edenFieldStatusColors(s, mode).dot,
        };
        expect(
          dots.length,
          EdenFieldStatus.values.length,
          reason: '${mode.name}: five tones need five dots',
        );
      }
    });

    test('case 5: every tone moves between light and dark', () {
      for (final EdenFieldStatus s in EdenFieldStatus.values) {
        final EdenFieldStatusColors l = edenFieldStatusColors(
          s,
          Brightness.light,
        );
        final EdenFieldStatusColors d = edenFieldStatusColors(
          s,
          Brightness.dark,
        );
        expect(d.ink, isNot(l.ink), reason: '${s.name} ink');
        expect(d.dot, isNot(l.dot), reason: '${s.name} dot');
      }
    });
  });
}
