// EdenAvatar under EdenUiV3Style: the approved v3 stylesheet's `.e-avatar`
// (eden-ui-flutter#88, TRD 24-04).
//
// TEST LIST:
//   8. initials: text-colour fill, bg-colour ink, w700; md 32 / 12px,
//      sm and xs 24 / 10px
//   9. at most two initials; missing initials draw an empty circle, no "?"
//  10. an image avatar keeps its image
//  11. the status dot is ringed in the surface colour
//  12. without the style the v2 avatar is drawn
library;

import 'dart:typed_data';

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _box = ValueKey<String>('eden-avatar-v3');

Future<void> _pump(WidgetTester tester, Widget child, {bool v3 = true}) async {
  final ThemeData base = EdenTheme.light();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: v3 ? EdenUiV3Style.attachTo(base) : base,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<DecoratedBox>(find.byKey(_box)).decoration as BoxDecoration;

// A 1x1 transparent PNG.
final Uint8List _png = Uint8List.fromList(<int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

void main() {
  const EdenBrandTokens t = EdenBrandTokens.aoLight;

  for (final (EdenAvatarSize size, double d, double fs)
      in <(EdenAvatarSize, double, double)>[
        (EdenAvatarSize.xs, 24, 10),
        (EdenAvatarSize.sm, 24, 10),
        (EdenAvatarSize.md, 32, 12),
      ]) {
    testWidgets('case 8: $size initials avatar is $d / ${fs}px', (
      tester,
    ) async {
      await _pump(tester, EdenAvatar(initials: 'MR', size: size));
      expect(tester.getSize(find.byKey(_box)), Size(d, d));
      expect(_deco(tester).color, t.text);
      expect(_deco(tester).shape, BoxShape.circle);
      final TextStyle st = tester.widget<Text>(find.text('MR')).style!;
      expect(st.color, t.bg);
      expect(st.fontWeight, FontWeight.w700);
      expect(st.fontSize, fs);
    });
  }

  testWidgets('case 9: two initials at most; none draws an empty circle', (
    tester,
  ) async {
    await _pump(tester, const EdenAvatar(initials: 'ABC'));
    expect(find.text('AB'), findsOneWidget);
    await _pump(tester, const EdenAvatar());
    expect(find.byKey(_box), findsOneWidget);
    expect(find.text('?'), findsNothing);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('case 10: an image avatar keeps its image', (tester) async {
    await _pump(tester, EdenAvatar(image: MemoryImage(_png)));
    expect(_deco(tester).image, isNotNull);
  });

  testWidgets('case 11: the status dot is ringed in the surface', (
    tester,
  ) async {
    await _pump(
      tester,
      const EdenAvatar(initials: 'MR', status: EdenAvatarStatus.online),
    );
    final BoxDecoration dot =
        tester
                .widget<DecoratedBox>(
                  find.byKey(const ValueKey<String>('eden-avatar-v3-status')),
                )
                .decoration
            as BoxDecoration;
    expect((dot.border! as Border).top.color, t.surface);
  });

  testWidgets('case 12: without the style the v2 avatar is drawn', (
    tester,
  ) async {
    await _pump(tester, const EdenAvatar(initials: 'MR'), v3: false);
    expect(find.byKey(_box), findsNothing);
    expect(find.byType(CircleAvatar), findsOneWidget);
  });
}
