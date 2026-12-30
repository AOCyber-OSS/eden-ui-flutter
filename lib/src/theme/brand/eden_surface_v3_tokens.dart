/// The Eden UI v3 SURFACE tokens: the neutrals the v3 primitives need that
/// [EdenBrandTokens] does not carry (eden-ui-flutter#88).
///
/// Values are the approved v3 stylesheet's, literally
/// (`ds/edenuiv3/components/bundle.css`, `.eden-light` / `.eden-dark`, on the
/// approved Companion mockups canvas). Its own file beside
/// `eden_brand_tokens.dart` for the same reason as `eden_field_tokens.dart`:
/// that file is a verbatim port of AODex's `BrandTokens` and stays in step
/// with it.
///
/// Raw colour literals are allowed here; the v3 primitives read these through
/// `context.edenSurfaceV3`, so a recolour is one edit, in this file.
///
/// Additive. No existing widget reads it unless the app attached
/// `EdenUiV3Style`.
library;

import 'package:flutter/material.dart';

import 'eden_brand_tokens.dart';

/// AO gold, whose edge is hand-picked rather than derived.
const Color _kAoGold = Color(0xFFD4A853);

/// The edge drawn around a gold fill (`--accent-edge`).
const Color _kAoGoldEdge = Color(0xFFB8923E);

/// How far another brand's edge is pulled toward black. Gold's hand-picked
/// edge sits about this far from its fill.
const double _kEdgeDarken = 0.13;

@immutable
class EdenSurfaceV3Tokens {
  const EdenSurfaceV3Tokens({
    required this.borderStrong,
    required this.controlEdge,
    required this.selectedFill,
    required this.nowFill,
    required this.nowLine,
    required this.accentEdge,
    required this.lateEdge,
    required this.lateBg,
    required this.lateInk,
    required this.urgentBg,
    required this.focusRing,
    required this.elev1,
  });

  /// The tokens for [mode], with the edge for [accent] (AO gold when omitted).
  factory EdenSurfaceV3Tokens.of(Brightness mode, {Color accent = _kAoGold}) {
    final EdenSurfaceV3Tokens base = mode == Brightness.dark ? _dark : _light;
    final Color edge = accent.toARGB32() == _kAoGold.toARGB32()
        ? _kAoGoldEdge
        : Color.lerp(accent, const Color(0xFF000000), _kEdgeDarken)!;
    return EdenSurfaceV3Tokens(
      borderStrong: base.borderStrong,
      controlEdge: base.controlEdge,
      selectedFill: base.selectedFill,
      nowFill: base.nowFill,
      nowLine: base.nowLine,
      accentEdge: edge,
      lateEdge: base.lateEdge,
      lateBg: base.lateBg,
      lateInk: base.lateInk,
      urgentBg: base.urgentBg,
      focusRing: base.focusRing,
      elev1: base.elev1,
    );
  }

  /// A stronger hairline: chips, dashed drive blocks (`--border-strong`).
  final Color borderStrong;

  /// The outline of an input field (`--control-edge`).
  final Color controlEdge;

  /// A selected row, segment or nav item (`--selected-fill`).
  final Color selectedFill;

  /// The quiet attention fill: default banner, chosen slot (`--now-fill`).
  final Color nowFill;

  /// The edge drawn with [nowFill] (`--now-line`).
  final Color nowLine;

  /// The edge around an accent fill: the primary button (`--accent-edge`).
  final Color accentEdge;

  /// Late: edge (`--status-late-edge`).
  final Color lateEdge;

  /// Late: fill (`--status-late-bg`).
  final Color lateBg;

  /// Late: words (`--status-late-ink`).
  final Color lateInk;

  /// Urgent or blocked: fill (`--status-urgent-bg`).
  final Color urgentBg;

  /// The keyboard focus ring (`--focus-ring`).
  final Color focusRing;

  /// A card's resting elevation (`--elev-1`): two soft shadows.
  final List<BoxShadow> elev1;

  static const EdenSurfaceV3Tokens _light = EdenSurfaceV3Tokens(
    borderStrong: Color(0xFFD4D0C9),
    controlEdge: Color(0xFF737373),
    selectedFill: Color(0xFFECEAE6),
    nowFill: Color(0xFFFBF3E0),
    nowLine: Color(0xFFEAD7A8),
    accentEdge: _kAoGoldEdge,
    lateEdge: Color(0xFFC2410C),
    lateBg: Color(0xFFFFEDD5),
    lateInk: Color(0xFF9A3412),
    urgentBg: Color(0xFFFEE2E2),
    focusRing: Color(0xFF1A1A1A),
    // 0 1px 2px rgba(26,26,26,.06), 0 1px 3px rgba(26,26,26,.05)
    elev1: <BoxShadow>[
      BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x0D1A1A1A), offset: Offset(0, 1), blurRadius: 3),
    ],
  );

  static const EdenSurfaceV3Tokens _dark = EdenSurfaceV3Tokens(
    borderStrong: Color(0xFF3A3A3A),
    controlEdge: Color(0xFF8A8A8A),
    selectedFill: Color(0xFF232323),
    nowFill: Color(0xFF42413D),
    nowLine: Color(0xFF3F3B32),
    accentEdge: _kAoGoldEdge,
    lateEdge: Color(0xFFC2410C),
    lateBg: Color(0xFF433F3B),
    lateInk: Color(0xFFFDBA74),
    urgentBg: Color(0xFF433D3D),
    focusRing: Color(0xFFF5F5F5),
    // 0 1px 2px rgba(0,0,0,.15), 0 1px 3px rgba(0,0,0,.125)
    elev1: <BoxShadow>[
      BoxShadow(color: Color(0x26000000), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x20000000), offset: Offset(0, 1), blurRadius: 3),
    ],
  );
}

/// `context.edenSurfaceV3`: the surface tokens for the ambient theme's
/// brightness and brand accent.
extension EdenSurfaceV3Context on BuildContext {
  EdenSurfaceV3Tokens get edenSurfaceV3 => EdenSurfaceV3Tokens.of(
    Theme.of(this).brightness,
    accent: edenBrandTokens.accent,
  );
}
