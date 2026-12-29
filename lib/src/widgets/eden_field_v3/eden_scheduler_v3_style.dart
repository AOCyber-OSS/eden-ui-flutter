import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../theme/brand/eden_field_tokens.dart';

/// The opt-in Eden UI v3 look of [EdenScheduler]'s time grid
/// (eden-ui-flutter#80): lane-tint event blocks with a 4px left edge, v3 type
/// and the v3 now line.
///
/// OPT-IN IS THIS EXTENSION. Attach it to the app's theme and every scheduler
/// under that theme (day, week, work week, and the standalone
/// `EdenSchedulerEventBlock`) draws v3. A theme without it draws exactly what
/// the scheduler drew before this extension existed, pixel for pixel:
///
/// ```dart
/// MaterialApp(
///   theme: EdenSchedulerV3Style.attachTo(EdenTheme.light()),
///   darkTheme: EdenSchedulerV3Style.attachTo(EdenTheme.dark()),
/// )
/// ```
///
/// To opt a single scheduler in without touching the app theme, wrap it in a
/// `Theme(data: EdenSchedulerV3Style.attachTo(Theme.of(context)), child: ...)`.
///
/// The extension carries the LANES that have a hand-picked tint ([lanes]).
/// Colours, type and spacing are not options: they are the v3 tokens, read
/// from `context.edenBrandTokens` and `eden_field_tokens.dart`, so the look
/// cannot drift per app. An event's lane is its own `color`.
@immutable
class EdenSchedulerV3Style extends ThemeExtension<EdenSchedulerV3Style> {
  const EdenSchedulerV3Style({this.lanes = kEdenFieldLanes});

  /// The lanes that carry a hand-picked tint. A lane colour not listed here
  /// derives its tint ([edenFieldLaneTint]).
  final List<EdenFieldLane> lanes;

  /// [theme] with this style attached, replacing any style it already had and
  /// keeping every other extension.
  static ThemeData attachTo(
    ThemeData theme, {
    EdenSchedulerV3Style style = const EdenSchedulerV3Style(),
  }) {
    // Built through a Map, as EdenTheme does: a spread of
    // `theme.extensions.values` trips a Dart inference quirk on
    // `ThemeExtension<dynamic>`.
    final Map<Object, ThemeExtension<dynamic>> merged =
        Map<Object, ThemeExtension<dynamic>>.from(theme.extensions);
    merged[EdenSchedulerV3Style] = style;
    return theme.copyWith(extensions: merged.values);
  }

  @override
  EdenSchedulerV3Style copyWith({List<EdenFieldLane>? lanes}) =>
      EdenSchedulerV3Style(lanes: lanes ?? this.lanes);

  /// A style is a set of lanes, which does not blend: the nearer end wins.
  @override
  EdenSchedulerV3Style lerp(
    ThemeExtension<EdenSchedulerV3Style>? other,
    double t,
  ) => other is! EdenSchedulerV3Style || t < 0.5 ? this : other;

  @override
  bool operator ==(Object other) =>
      other is EdenSchedulerV3Style && listEquals(other.lanes, lanes);

  @override
  int get hashCode => Object.hashAll(lanes);
}
