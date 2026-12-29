import 'package:flutter/material.dart';

import '../../theme/brand/eden_field_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'eden_field_v3_style.dart';

/// A v3 status as a dot plus words: scheduled, in progress, done, waiting,
/// urgent (eden-ui-flutter#80).
///
/// ```
///  ● In progress
/// ```
///
/// What the v3 boards use where the library's `EdenStatusBadge` draws a chip.
/// OPT-IN BY BEING A NEW WIDGET: `EdenStatusBadge` is unchanged, so an app on
/// v2 looks the same until it swaps the widget.
///
/// DATA-AGNOSTIC. The words are the caller's [label]; no string lives here, so
/// the label is the same in every language an app ships. [status] picks the
/// tone only.
///
/// LOOK. The dot and the ink are [edenFieldStatusColors] for the ambient
/// brightness, so light and dark follow the theme. The words are Plus Jakarta
/// Sans through the package path, the v3 brand face: an app that awaited
/// `loadEdenBrandFonts()` draws it, one that did not draws its default face.
///
/// SEMANTICS. A screen reader gets one node, [label]. The dot is a picture of
/// the word and is not announced.
///
/// TEXT SCALE. One line, ellipsized: a larger text scale grows the label's
/// height and never its width past the space it is given.
class EdenStatusLabel extends StatelessWidget {
  const EdenStatusLabel({required this.status, required this.label, super.key});

  /// The key of the dot, for tests and flows that measure it.
  static const Key dotKey = ValueKey<String>('eden-status-dot');

  /// Which tone to draw.
  final EdenFieldStatus status;

  /// The words, in the app's language.
  final String label;

  @override
  Widget build(BuildContext context) {
    final EdenFieldStatusColors colors = edenFieldStatusColors(
      status,
      Theme.of(context).brightness,
    );
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox.square(
            dimension: kEdenStatusDotSize,
            child: DecoratedBox(
              key: dotKey,
              decoration: BoxDecoration(
                color: colors.dot,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: kEdenStatusDotGap),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: edenPhoneText(
                kEdenStatusTextSize,
                FontWeight.w600,
                colors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
