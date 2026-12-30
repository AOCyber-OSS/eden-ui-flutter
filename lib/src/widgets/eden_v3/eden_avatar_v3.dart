// The v3 look of EdenAvatar (eden-ui-flutter#88). INTERNAL: EdenAvatar returns
// this from build when EdenUiV3Style is attached; apps never name it.

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../eden_avatar.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// `.e-avatar` from the approved v3 stylesheet: a circle in the text colour
/// with the initials in the page colour, bold. 32 at md and 24 at sm and xs,
/// as the stylesheet draws them; lg and xl keep their v2 diameters.
///
/// No initials draws an empty circle rather than a "?": the caller decides
/// what an unknown person looks like. A status dot is ringed in the surface
/// colour so it reads on any fill.
class EdenAvatarV3 extends StatelessWidget {
  const EdenAvatarV3({super.key, required this.avatar});

  final EdenAvatar avatar;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final (double d, double fs, double dot) = switch (avatar.size) {
      EdenAvatarSize.xs || EdenAvatarSize.sm => (24.0, 10.0, 8.0),
      EdenAvatarSize.md => (32.0, 12.0, 10.0),
      EdenAvatarSize.lg => (48.0, 16.0, 12.0),
      EdenAvatarSize.xl => (64.0, 20.0, 14.0),
    };
    final String? initials = avatar.initials;
    final String shown = initials == null
        ? ''
        : initials.substring(0, initials.length < 2 ? initials.length : 2);

    final Widget circle = DecoratedBox(
      key: const ValueKey<String>('eden-avatar-v3'),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: avatar.image == null ? (avatar.backgroundColor ?? t.text) : null,
        image: avatar.image == null
            ? null
            : DecorationImage(image: avatar.image!, fit: BoxFit.cover),
      ),
      child: SizedBox(
        width: d,
        height: d,
        child: avatar.image != null || shown.isEmpty
            ? null
            : Center(
                child: Text(
                  shown,
                  maxLines: 1,
                  style: edenPhoneText(fs, FontWeight.w700, t.bg, height: 1),
                ),
              ),
      ),
    );

    if (avatar.status == null) return circle;

    final Color dotColor = switch (avatar.status!) {
      EdenAvatarStatus.online => edenFieldStatusColors(
        EdenFieldStatus.done,
        mode,
      ).dot,
      EdenAvatarStatus.offline => edenFieldStatusColors(
        EdenFieldStatus.waiting,
        mode,
      ).dot,
      EdenAvatarStatus.busy => t.danger,
      EdenAvatarStatus.away => t.warning,
    };
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        circle,
        Positioned(
          right: -1,
          bottom: -1,
          child: DecoratedBox(
            key: const ValueKey<String>('eden-avatar-v3-status'),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
              border: Border.all(color: t.surface, width: 2),
            ),
            child: SizedBox(width: dot, height: dot),
          ),
        ),
      ],
    );
  }
}
