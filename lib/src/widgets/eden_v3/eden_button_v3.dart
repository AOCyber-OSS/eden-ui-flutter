// The v3 look of EdenButton (eden-ui-flutter#88). INTERNAL: EdenButton
// returns this from build when EdenUiV3Style is attached; apps never name it.

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_button.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// The key on the button's painted box, for tests and probes.
const ValueKey<String> kEdenButtonV3Key = ValueKey<String>('eden-button-v3');

/// `.e-btn` from the approved v3 stylesheet.
///
/// Variants: primary is the accent fill with its edge; secondary is the
/// surface with a hairline; danger is the surface with danger words; ghost is
/// bare. success, warning and dark have no v3 counterpart and draw as
/// secondary, and so does an outline primary: v3 keeps one accent fill per
/// screen, and colour carries status, not buttons.
///
/// Heights are the stylesheet's visual box (32 / 36 / 44). On a touch
/// platform the theme's padded tap target still gives a 48 hit area around it.
class EdenButtonV3 extends StatelessWidget {
  const EdenButtonV3({super.key, required this.button});

  final EdenButton button;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final ThemeData theme = Theme.of(context);
    final bool enabled =
        button.onPressed != null && !button.disabled && !button.loading;

    final _Look look = _look(t, s);
    final _Size size = _size();
    final double radius = button.pill ? 999 : size.radius;
    final Color ink = (button.onPressed == null || button.disabled)
        ? look.ink.withValues(alpha: 0.38)
        : look.ink;
    final TextStyle text = edenPhoneText(
      size.fontSize,
      look.weight,
      ink,
      height: 20 / 14,
    );

    final Widget row = Row(
      mainAxisSize: button.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (button.loading) ...<Widget>[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: ink),
          ),
          const SizedBox(width: 6),
        ] else if (button.icon != null) ...<Widget>[
          Icon(button.icon, size: 18, color: ink),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            button.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text,
          ),
        ),
        if (button.trailingIcon != null) ...<Widget>[
          const SizedBox(width: 6),
          Icon(button.trailingIcon, size: 18, color: ink),
        ],
      ],
    );

    final BorderRadius shape = BorderRadius.circular(radius);
    Widget painted = DecoratedBox(
      key: kEdenButtonV3Key,
      decoration: BoxDecoration(
        color: look.fill,
        border: look.edge == null ? null : Border.all(color: look.edge!),
        borderRadius: shape,
        boxShadow: look.shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? button.onPressed : null,
          borderRadius: shape,
          overlayColor: edenNeutralOverlay(t),
          child: SizedBox(
            height: size.height,
            width: button.fullWidth ? double.infinity : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size.padding),
              child: row,
            ),
          ),
        ),
      ),
    );

    // A padded tap target on touch platforms: the hit area grows to 48, the
    // painted box keeps the stylesheet's height.
    if (theme.materialTapTargetSize == MaterialTapTargetSize.padded &&
        size.height < kEdenPhoneMinTarget) {
      painted = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
        child: Center(widthFactor: 1, heightFactor: 1, child: painted),
      );
    }

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      child: painted,
    );
  }

  _Look _look(EdenBrandTokens t, EdenSurfaceV3Tokens s) {
    // `0 1px 2px rgba(26,26,26,.06)` on .e-btn; not on ghost or primary-dark.
    const List<BoxShadow> soft = <BoxShadow>[
      BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 1), blurRadius: 2),
    ];
    switch (button.variant) {
      case EdenButtonVariant.primary:
        // v2's outline primary is the bordered, unfilled button: v3's
        // secondary. Only one accent fill per screen.
        if (button.outline) {
          return _Look(t.surface, t.border, t.text, FontWeight.w600, soft);
        }
        return _Look(t.accent, s.accentEdge, t.onAccent, FontWeight.w700, soft);
      case EdenButtonVariant.danger:
        return _Look(t.surface, t.border, t.dangerText, FontWeight.w600, soft);
      case EdenButtonVariant.ghost:
        return _Look(Colors.transparent, null, t.text, FontWeight.w600, null);
      case EdenButtonVariant.secondary:
      case EdenButtonVariant.success:
      case EdenButtonVariant.warning:
      case EdenButtonVariant.dark:
        return _Look(t.surface, t.border, t.text, FontWeight.w600, soft);
    }
  }

  _Size _size() {
    switch (button.size) {
      case EdenButtonSize.xs:
      case EdenButtonSize.sm:
        return const _Size(height: 32, radius: 8, fontSize: 13, padding: 10);
      case EdenButtonSize.md:
        return const _Size(height: 36, radius: 10, fontSize: 14, padding: 14);
      case EdenButtonSize.lg:
      case EdenButtonSize.xl:
        return const _Size(height: 44, radius: 10, fontSize: 15, padding: 18);
    }
  }
}

class _Look {
  const _Look(this.fill, this.edge, this.ink, this.weight, this.shadow);
  final Color fill;
  final Color? edge;
  final Color ink;
  final FontWeight weight;
  final List<BoxShadow>? shadow;
}

class _Size {
  const _Size({
    required this.height,
    required this.radius,
    required this.fontSize,
    required this.padding,
  });
  final double height;
  final double radius;
  final double fontSize;
  final double padding;
}
