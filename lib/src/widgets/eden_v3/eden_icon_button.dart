import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// An icon-only button in the Eden UI v3 look: `.e-iconbtn` from the approved
/// v3 stylesheet (eden-ui-flutter#88).
///
/// New in v3, so always v3: no opt-in is needed. A 36 box with a 10 radius, a
/// hairline and the surface fill; [ghost] drops the fill and the hairline.
/// The 18px glyph is drawn in the text colour.
///
/// [semanticLabel] is required: an icon alone names nothing. It is the
/// tooltip and what a screen reader says, in the caller's language.
///
/// On a touch platform the hit area is at least 48 square around the 36 box.
class EdenIconButton extends StatelessWidget {
  const EdenIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.ghost = false,
  });

  /// The glyph.
  final IconData icon;

  /// The button's name: tooltip and screen-reader label.
  final String semanticLabel;

  /// Fires on tap. Null disables the button.
  final VoidCallback? onPressed;

  /// No fill and no hairline: for headers and toolbars.
  final bool ghost;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final bool enabled = onPressed != null;
    final BorderRadius shape = BorderRadius.circular(10);
    final bool padded =
        Theme.of(context).materialTapTargetSize == MaterialTapTargetSize.padded;

    final Widget box = DecoratedBox(
      key: const ValueKey<String>('eden-icon-button'),
      decoration: BoxDecoration(
        color: ghost ? Colors.transparent : t.surface,
        border: ghost ? null : Border.all(color: t.border),
        borderRadius: shape,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: shape,
          overlayColor: edenNeutralOverlay(t),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Center(
              child: Icon(
                icon,
                size: 18,
                color: enabled ? t.text : t.text.withValues(alpha: 0.38),
              ),
            ),
          ),
        ),
      ),
    );

    return Tooltip(
      message: semanticLabel,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        enabled: enabled,
        label: semanticLabel,
        child: SizedBox(
          key: const ValueKey<String>('eden-icon-button-target'),
          width: padded ? kEdenPhoneMinTarget : 36,
          height: padded ? kEdenPhoneMinTarget : 36,
          child: Center(child: box),
        ),
      ),
    );
  }
}
