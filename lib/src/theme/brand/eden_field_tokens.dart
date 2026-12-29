/// The Eden UI v3 FIELD tokens: the status tones, the scheduler lane tints and
/// the now line of the schedule, dispatch and crew boards
/// (eden-ui-flutter#80).
///
/// Its own file beside `eden_brand_tokens.dart`, not a field on it: that file
/// is a verbatim port of AODex's `BrandTokens` and is kept in step with it,
/// and AODex has no status tones. These are the Trades and Salon field
/// boards' (Schedule, SchedulePhone, CrewDayPhone), which the library now
/// owns so the apps stop drawing their own copies.
///
/// Raw colour literals are allowed here and nowhere under
/// `lib/src/widgets/eden_field_v3/`: the widgets read these through
/// [edenFieldStatusColors], so a recolour is one edit, in this file.
///
/// Additive. Nothing here changes `EdenTheme`, `EdenColors`, `EdenBrandTokens`
/// or `EdenStatusPalette`, and no existing widget reads it.
library;

import 'package:flutter/material.dart';

/// The five statuses of a piece of field work, as the v3 boards name them.
///
/// The words are NOT here: a status is a tone, and what the app calls it
/// ("Scheduled", "Terminplan", "Booked") is the caller's string.
enum EdenFieldStatus {
  /// Booked, not started.
  scheduled,

  /// On site, being worked.
  inProgress,

  /// Finished.
  done,

  /// Held for something outside the crew's hands.
  waiting,

  /// Late or blocked: the one tone that asks for attention.
  urgent,
}

/// A status tone's two colours.
@immutable
class EdenFieldStatusColors {
  const EdenFieldStatusColors({required this.dot, required this.ink});

  /// The dot. A graphic, so it is held to 3:1 on the surface (WCAG 1.4.11),
  /// and the words beside it are what carry the meaning.
  final Color dot;

  /// The words. At least 4.5:1 on the surface and on the page.
  final Color ink;

  @override
  bool operator ==(Object other) =>
      other is EdenFieldStatusColors && other.dot == dot && other.ink == ink;

  @override
  int get hashCode => Object.hash(dot, ink);
}

// LIGHT: the v3 board's pairs. Scheduled, in progress and done are the issue's
// own (dot, ink): blue 500/800, amber 600/#854D0E, emerald 600/green 800.
// Waiting is stone and urgent is red, the Biz Level 2 boards' tones
// (`truckToneColors`), because the issue names no value for them.
const Map<EdenFieldStatus, EdenFieldStatusColors> _light =
    <EdenFieldStatus, EdenFieldStatusColors>{
      EdenFieldStatus.scheduled: EdenFieldStatusColors(
        dot: Color(0xFF3B82F6),
        ink: Color(0xFF1E40AF),
      ),
      EdenFieldStatus.inProgress: EdenFieldStatusColors(
        dot: Color(0xFFD97706),
        ink: Color(0xFF854D0E),
      ),
      EdenFieldStatus.done: EdenFieldStatusColors(
        dot: Color(0xFF059669),
        ink: Color(0xFF166534),
      ),
      EdenFieldStatus.waiting: EdenFieldStatusColors(
        dot: Color(0xFF78716C),
        ink: Color(0xFF44403C),
      ),
      EdenFieldStatus.urgent: EdenFieldStatusColors(
        dot: Color(0xFFDC2626),
        ink: Color(0xFF991B1B),
      ),
    };

// DARK: PROVISIONAL. The v3 brand-tokens design holds dark status colours
// until the mockup review is done, so these are the light tones stepped up
// the same families (the 400 dot, the 300 ink) until the review decides.
// `eden_field_tokens_test.dart` pins their CONTRAST (ink 4.5:1, dot 3:1 on
// the dark surface and page) and that each one moved, not their hex: replace
// the values here when the board's dark pairs land and nothing else changes.
const Map<EdenFieldStatus, EdenFieldStatusColors> _dark =
    <EdenFieldStatus, EdenFieldStatusColors>{
      EdenFieldStatus.scheduled: EdenFieldStatusColors(
        dot: Color(0xFF60A5FA),
        ink: Color(0xFF93C5FD),
      ),
      EdenFieldStatus.inProgress: EdenFieldStatusColors(
        dot: Color(0xFFF59E0B),
        ink: Color(0xFFFCD34D),
      ),
      EdenFieldStatus.done: EdenFieldStatusColors(
        dot: Color(0xFF34D399),
        ink: Color(0xFF86EFAC),
      ),
      EdenFieldStatus.waiting: EdenFieldStatusColors(
        dot: Color(0xFFA8A29E),
        ink: Color(0xFFD6D3D1),
      ),
      EdenFieldStatus.urgent: EdenFieldStatusColors(
        dot: Color(0xFFF87171),
        ink: Color(0xFFFCA5A5),
      ),
    };

/// The dot and ink of [status] in [mode].
EdenFieldStatusColors edenFieldStatusColors(
  EdenFieldStatus status,
  Brightness mode,
) => (mode == Brightness.dark ? _dark : _light)[status]!;

/// A scheduler lane: the colour of its left edge and the tint behind its
/// blocks.
///
/// A block is a tinted card with a 4px edge in the lane colour, the v3
/// schedule board's look. The lane colour is the CALLER's: in the field apps
/// a lane (a truck, a stylist, a room) is served with its own colour, so the
/// library never owns the lane set. A lane listed here carries a hand-picked
/// tint; any other colour derives one ([edenFieldLaneTint]).
@immutable
class EdenFieldLane {
  const EdenFieldLane({required this.edge, required this.tint, this.tintDark});

  /// The lane colour: the block's left edge.
  final Color edge;

  /// The block's fill in light mode.
  final Color tint;

  /// The block's fill in dark mode. Null derives it over the dark surface,
  /// because the boards have no dark pair for a lane yet.
  final Color? tintDark;

  @override
  bool operator ==(Object other) =>
      other is EdenFieldLane &&
      other.edge == edge &&
      other.tint == tint &&
      other.tintDark == tintDark;

  @override
  int get hashCode => Object.hash(edge, tint, tintDark);
}

/// Lane-1 of the v3 schedule board: green #4D7C0F on #EEF4E5. The one lane
/// whose pair the issue names; no board value for a dark tint exists yet, so
/// dark derives.
const EdenFieldLane kEdenFieldLaneOne = EdenFieldLane(
  edge: Color(0xFF4D7C0F),
  tint: Color(0xFFEEF4E5),
);

/// The lanes with a hand-picked tint. Every other colour derives its tint.
const List<EdenFieldLane> kEdenFieldLanes = <EdenFieldLane>[kEdenFieldLaneOne];

/// Eight lane colours for an app that is served none: lane-1 first, then the
/// AA-safe truck set of the Biz boards (`inv-calendar-style.md`), each 4.9 to
/// 6.7:1 with white words on it. An app that has a colour per lane (a truck, a
/// stylist, a room) passes THAT as the event colour; this is only for the app
/// that has an index, `kEdenFieldLanePalette[i % kEdenFieldLanePalette.length]`.
/// The order past lane-1 is this library's, not a board's.
const List<Color> kEdenFieldLanePalette = <Color>[
  Color(0xFF4D7C0F),
  Color(0xFF1D4ED8),
  Color(0xFFB45309),
  Color(0xFF047857),
  Color(0xFF7C3AED),
  Color(0xFFBE123C),
  Color(0xFF0F766E),
  Color(0xFFA16207),
];

/// The share of the lane colour in a DERIVED tint: close to lane-1's
/// hand-picked #EEF4E5 (about 9.5% of #4D7C0F over white) in light, and
/// stronger in dark, where the same share vanishes into the page.
const double _kLaneTintLight = 0.10;
const double _kLaneTintDark = 0.18;

/// The fill behind a block on the lane coloured [edge].
///
/// A lane in [lanes] with a tint for [mode] returns that tint, as is. Any
/// other colour is [edge] at 10% (light) or 18% (dark) over [surface], so a
/// lane the board never named still reads as a tint of itself and the page
/// text stays above 4.5:1 on it (`eden_field_tokens_test.dart` case 8 pins
/// that for the Biz AA-safe truck set).
Color edenFieldLaneTint(
  Color edge, {
  required Color surface,
  required Brightness mode,
  List<EdenFieldLane> lanes = kEdenFieldLanes,
}) {
  final bool dark = mode == Brightness.dark;
  for (final EdenFieldLane lane in lanes) {
    if (lane.edge != edge) continue;
    final Color? picked = dark ? lane.tintDark : lane.tint;
    if (picked != null) return picked;
    break;
  }
  return Color.alphaBlend(
    edge.withValues(alpha: dark ? _kLaneTintDark : _kLaneTintLight),
    surface,
  );
}

/// The now line: #DC2626, the v3 board's red, in light; the dark red the
/// brand tokens use for error text in dark. At least 3:1 on the surface.
Color edenFieldNowLine(Brightness mode) =>
    mode == Brightness.dark ? const Color(0xFFF87171) : const Color(0xFFDC2626);

/// The edge of a block that is on no lane: stone, the unassigned lane's
/// colour on the Biz boards. Never the theme primary, which is AO gold and
/// would read as a lane.
Color edenFieldNoLaneEdge(Brightness mode) =>
    mode == Brightness.dark ? const Color(0xFFA8A29E) : const Color(0xFF78716C);
