/// The measurements the Eden UI v3 field parts share (eden-ui-flutter#80).
///
/// Type and the neutral overlay come from the phone shell's style file
/// (`edenPhoneText`, `edenNeutralOverlay`, `kEdenPhoneMinTarget`): the field
/// parts are the same family and must match the shell to the pixel. This file
/// holds only what the field parts add.
library;

import 'package:flutter/material.dart';

/// The status dot's diameter. A graphic beside words, not a control, so it is
/// not held to the target floor.
const double kEdenStatusDotSize = 10;

/// The gap between the status dot and its words.
const double kEdenStatusDotGap = 6;

/// The status words' size.
const double kEdenStatusTextSize = 13;

/// The width of a scheduler block's lane edge.
const double kEdenLaneEdgeWidth = 4;

/// The now line's dot diameter, the same as the v2 line's so the grid does
/// not move.
const double kEdenNowDotSize = 10;

/// The now line's rule height, the same as the v2 line's.
const double kEdenNowRuleHeight = 2;

/// The radius of a v3 control: a button, a segment. The same 10 the phone
/// shell's Places sheet draws (rows are 8, sheets 12).
const double kEdenControlRadius = 10;

/// The opt-in Eden UI v3 look of the field parts that have no data of their
/// own to carry: the sync indicator (status bar, progress, conflict card,
/// offline badge, queue, stale-data warning) and the signature capture page
/// (eden-ui-flutter#80).
///
/// OPT-IN IS THIS EXTENSION. Attach it to the app's theme and every one of
/// those parts under that theme draws v3. A theme without it draws exactly
/// what they drew before this extension existed, pixel for pixel:
///
/// ```dart
/// MaterialApp(
///   theme: EdenFieldV3Style.attachTo(EdenTheme.light()),
///   darkTheme: EdenFieldV3Style.attachTo(EdenTheme.dark()),
/// )
/// ```
///
/// To opt one part in without touching the app theme, wrap it in a
/// `Theme(data: EdenFieldV3Style.attachTo(Theme.of(context)), child: ...)`.
///
/// This is the marker, and it carries nothing: colours, type and spacing are
/// the v3 tokens (`context.edenBrandTokens`, `eden_field_tokens.dart`), so the
/// look cannot drift per app. The scheduler keeps its own
/// [EdenSchedulerV3Style] because that one carries data (the lane tints); an
/// app that wants every field part attaches both.
@immutable
class EdenFieldV3Style extends ThemeExtension<EdenFieldV3Style> {
  const EdenFieldV3Style();

  /// [theme] with this style attached, replacing any style it already had and
  /// keeping every other extension.
  static ThemeData attachTo(ThemeData theme) {
    // Built through a Map, as EdenTheme does: a spread of
    // `theme.extensions.values` trips a Dart inference quirk on
    // `ThemeExtension<dynamic>`.
    final Map<Object, ThemeExtension<dynamic>> merged =
        Map<Object, ThemeExtension<dynamic>>.from(theme.extensions);
    merged[EdenFieldV3Style] = const EdenFieldV3Style();
    return theme.copyWith(extensions: merged.values);
  }

  /// The style attached to the ambient theme, or null: the part draws v2.
  static EdenFieldV3Style? maybeOf(BuildContext context) =>
      Theme.of(context).extension<EdenFieldV3Style>();

  @override
  EdenFieldV3Style copyWith() => this;

  /// There is nothing to blend.
  @override
  EdenFieldV3Style lerp(ThemeExtension<EdenFieldV3Style>? other, double t) =>
      this;

  @override
  bool operator ==(Object other) => other is EdenFieldV3Style;

  @override
  int get hashCode => (EdenFieldV3Style).hashCode;
}
