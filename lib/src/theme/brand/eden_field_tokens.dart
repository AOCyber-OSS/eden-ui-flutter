/// The Eden UI v3 FIELD tokens: the status tones of the schedule, dispatch and
/// crew boards (eden-ui-flutter#80).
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
