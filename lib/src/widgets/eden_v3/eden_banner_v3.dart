// The v3 look of EdenBanner (eden-ui-flutter#88). INTERNAL: EdenBanner returns
// this from build when EdenUiV3Style is attached; apps never name it.

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_banner.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'eden_icon_button.dart';

/// `.e-banner` from the approved v3 stylesheet. Inline, in the page: v3 has
/// no toasts.
///
/// Three looks: the default (info, success) is the quiet now fill with its
/// line; warning is late; danger is the blocker fill. The words and the icon
/// take the look's ink.
///
/// The action is a 48-tall text button in the ink. Dismiss is a ghost
/// [EdenIconButton] named by the platform's close tooltip, so no English is
/// baked in.
class EdenBannerV3 extends StatelessWidget {
  const EdenBannerV3({super.key, required this.banner});

  final EdenBanner banner;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final (
      Color fill,
      Color edge,
      Color ink,
      IconData icon,
    ) = switch (banner.variant) {
      EdenBannerVariant.info => (
        s.nowFill,
        s.nowLine,
        t.text,
        Icons.info_outline,
      ),
      EdenBannerVariant.success => (
        s.nowFill,
        s.nowLine,
        t.text,
        Icons.check_circle_outline,
      ),
      EdenBannerVariant.warning => (
        s.lateBg,
        s.lateEdge,
        s.lateInk,
        Icons.schedule,
      ),
      EdenBannerVariant.danger => (
        s.urgentBg,
        Colors.transparent,
        t.text,
        Icons.error_outline,
      ),
    };

    return DecoratedBox(
      key: const ValueKey<String>('eden-banner-v3'),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: edge),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 18, color: ink),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    banner.message,
                    style: edenPhoneText(
                      13,
                      FontWeight.w500,
                      ink,
                      height: 18 / 13,
                    ),
                  ),
                ),
              ),
              if (banner.action != null) ...<Widget>[
                const SizedBox(width: 10),
                banner.action!,
              ] else if (banner.actionLabel != null &&
                  banner.onAction != null) ...<Widget>[
                const SizedBox(width: 4),
                Semantics(
                  button: true,
                  child: InkWell(
                    key: const ValueKey<String>('eden-banner-v3-action'),
                    onTap: banner.onAction,
                    borderRadius: BorderRadius.circular(8),
                    overlayColor: edenNeutralOverlay(t),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: kEdenPhoneMinTarget,
                        minWidth: kEdenPhoneMinTarget,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            banner.actionLabel!,
                            style: edenPhoneText(13, FontWeight.w700, ink)
                                .copyWith(
                                  decoration: TextDecoration.underline,
                                  decorationColor: ink,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (banner.dismissible) ...<Widget>[
                const SizedBox(width: 4),
                EdenIconButton(
                  icon: Icons.close,
                  semanticLabel: MaterialLocalizations.of(context)
                      .closeButtonTooltip,
                  ghost: true,
                  onPressed: banner.onDismiss,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
