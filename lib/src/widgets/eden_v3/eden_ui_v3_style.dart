import 'package:flutter/material.dart';

/// The opt-in Eden UI v3 look of the everyday primitives: [EdenCard],
/// [EdenButton] and friends (eden-ui-flutter#88).
///
/// OPT-IN IS THIS EXTENSION. Attach it to the app's theme and every primitive
/// under that theme draws v3, from the approved v3 stylesheet. A theme without
/// it draws exactly what the primitives drew before, pixel for pixel:
///
/// ```dart
/// MaterialApp(
///   theme: EdenUiV3Style.attachTo(EdenTheme.light()),
///   darkTheme: EdenUiV3Style.attachTo(EdenTheme.dark()),
/// )
/// ```
///
/// To opt one subtree in, wrap it in
/// `Theme(data: EdenUiV3Style.attachTo(Theme.of(context)), child: ...)`.
///
/// It carries no options. Colours, type and spacing are the v3 tokens
/// (`context.edenBrandTokens`, `context.edenSurfaceV3`), so the look cannot
/// drift per app.
@immutable
class EdenUiV3Style extends ThemeExtension<EdenUiV3Style> {
  const EdenUiV3Style();

  /// Whether the ambient theme has opted in.
  static bool isOn(BuildContext context) =>
      Theme.of(context).extension<EdenUiV3Style>() != null;

  /// [theme] with this style attached, keeping every other extension.
  static ThemeData attachTo(ThemeData theme) {
    // Built through a Map, as EdenTheme does: a spread of
    // `theme.extensions.values` trips a Dart inference quirk on
    // `ThemeExtension<dynamic>`.
    final Map<Object, ThemeExtension<dynamic>> merged =
        Map<Object, ThemeExtension<dynamic>>.from(theme.extensions);
    merged[EdenUiV3Style] = const EdenUiV3Style();
    return theme.copyWith(extensions: merged.values);
  }

  @override
  EdenUiV3Style copyWith() => this;

  /// A switch does not blend: the nearer end wins.
  @override
  EdenUiV3Style lerp(ThemeExtension<EdenUiV3Style>? other, double t) =>
      other is! EdenUiV3Style || t < 0.5 ? this : other;

  @override
  bool operator ==(Object other) => other is EdenUiV3Style;

  @override
  int get hashCode => (EdenUiV3Style).hashCode;
}
