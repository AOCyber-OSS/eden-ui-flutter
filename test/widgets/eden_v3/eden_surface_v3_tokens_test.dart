// `EdenSurfaceV3Tokens`: the v3 neutrals the brand tokens don't carry
// (eden-ui-flutter#88).
//
// TEST LIST:
//   1. light values equal the approved v3 stylesheet
//      (canvas ds/edenuiv3/components/bundle.css `.eden-light`), literally
//   2. dark values equal `.eden-dark`, literally
//   3. AO gold keeps its hand-picked accent edge (#B8923E) in both modes
//   4. another brand's accent edge is derived and darker than its fill
//   5. card elevation is the stylesheet's two-shadow elev-1, per mode
//   6. `context.edenSurfaceV3` reads the theme's brightness and brand accent
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('case 1: light values are the stylesheet literals', () {
    final t = EdenSurfaceV3Tokens.of(Brightness.light);
    expect(t.borderStrong, const Color(0xFFD4D0C9));
    expect(t.controlEdge, const Color(0xFF737373));
    expect(t.selectedFill, const Color(0xFFECEAE6));
    expect(t.nowFill, const Color(0xFFFBF3E0));
    expect(t.nowLine, const Color(0xFFEAD7A8));
    expect(t.lateEdge, const Color(0xFFC2410C));
    expect(t.lateBg, const Color(0xFFFFEDD5));
    expect(t.lateInk, const Color(0xFF9A3412));
    expect(t.urgentBg, const Color(0xFFFEE2E2));
    expect(t.focusRing, const Color(0xFF1A1A1A));
  });

  test('case 2: dark values are the stylesheet literals', () {
    final t = EdenSurfaceV3Tokens.of(Brightness.dark);
    expect(t.borderStrong, const Color(0xFF3A3A3A));
    expect(t.controlEdge, const Color(0xFF8A8A8A));
    expect(t.selectedFill, const Color(0xFF232323));
    expect(t.nowFill, const Color(0xFF42413D));
    expect(t.nowLine, const Color(0xFF3F3B32));
    expect(t.lateEdge, const Color(0xFFC2410C));
    expect(t.lateBg, const Color(0xFF433F3B));
    expect(t.lateInk, const Color(0xFFFDBA74));
    expect(t.urgentBg, const Color(0xFF433D3D));
    expect(t.focusRing, const Color(0xFFF5F5F5));
  });

  test('case 3: AO gold keeps its hand-picked edge', () {
    for (final mode in Brightness.values) {
      final t = EdenSurfaceV3Tokens.of(mode, accent: const Color(0xFFD4A853));
      expect(t.accentEdge, const Color(0xFFB8923E), reason: '$mode');
    }
  });

  test('case 4: another brand derives a darker edge', () {
    const blue = Color(0xFF2563EB);
    final t = EdenSurfaceV3Tokens.of(Brightness.light, accent: blue);
    expect(t.accentEdge, isNot(blue));
    expect(t.accentEdge.computeLuminance(), lessThan(blue.computeLuminance()));
  });

  test('case 5: card elevation is elev-1 per mode', () {
    final light = EdenSurfaceV3Tokens.of(Brightness.light).elev1;
    expect(light, hasLength(2));
    expect(light[0].offset, const Offset(0, 1));
    expect(light[0].blurRadius, 2);
    expect(light[0].color, const Color(0x0F1A1A1A));
    expect(light[1].blurRadius, 3);
    expect(light[1].color, const Color(0x0D1A1A1A));
    final dark = EdenSurfaceV3Tokens.of(Brightness.dark).elev1;
    expect(dark[0].color, const Color(0x26000000));
    expect(dark[1].color, const Color(0x20000000));
  });

  testWidgets('case 6: context lookup follows theme brightness and accent', (
    tester,
  ) async {
    late EdenSurfaceV3Tokens seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (context) {
            seen = context.edenSurfaceV3;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen.selectedFill, const Color(0xFF232323));
    expect(seen.accentEdge, const Color(0xFFB8923E));
  });
}
