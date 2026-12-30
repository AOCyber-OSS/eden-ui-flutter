import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// A list row in the Eden UI v3 look: `.e-listrow` from the approved v3
/// stylesheet (eden-ui-flutter#88).
///
/// New in v3, so always v3: no opt-in is needed. Leading (an avatar or an
/// icon), a title over an optional subtitle, and a trailing slot (an
/// `EdenStatusLabel`, a count, a chevron). 12 above and below, 16 at the
/// sides, 12 between the parts, and a hairline below unless [divider] is
/// false. [selected] draws the selected fill.
///
/// Every word is the caller's. A tappable row is at least 48 tall.
class EdenListRow extends StatelessWidget {
  const EdenListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.selected = false,
    this.divider = true,
    this.onTap,
  });

  /// The row's main words.
  final String title;

  /// A second, quieter line.
  final String? subtitle;

  /// Drawn before the words: an avatar or an icon.
  final Widget? leading;

  /// Drawn after the words: a status label, a count or a chevron.
  final Widget? trailing;

  /// Draws the selected fill and tells a screen reader.
  final bool selected;

  /// A hairline below the row.
  final bool divider;

  /// Fires on tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;

    Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (leading != null) ...<Widget>[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: edenPhoneText(
                    14,
                    FontWeight.w600,
                    t.text,
                    height: 20 / 14,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: edenPhoneText(
                      12.5,
                      FontWeight.w400,
                      t.textSecondary,
                      height: 17 / 12.5,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );

    if (onTap != null) {
      row = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          overlayColor: edenNeutralOverlay(t),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
            child: row,
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected,
      child: DecoratedBox(
        key: const ValueKey<String>('eden-list-row'),
        decoration: BoxDecoration(
          color: selected ? s.selectedFill : null,
          border: divider ? Border(bottom: BorderSide(color: t.border)) : null,
        ),
        child: row,
      ),
    );
  }
}
