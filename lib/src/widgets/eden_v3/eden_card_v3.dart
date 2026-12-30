// The v3 look of EdenCard (eden-ui-flutter#88). INTERNAL: EdenCard returns
// this from build when EdenUiV3Style is attached; apps never name it.

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_card.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// `.e-card` from the approved v3 stylesheet: the surface, a hairline, a 12
/// radius and the resting elevation. Title and subtitle use the v3 card and
/// meta type; a child replaces them, as in v2.
///
/// v3 has one card. The v2 gradient, glass and image variants are not drawn:
/// a screen that needs a picture puts it in [EdenCard.child].
///
/// A tappable card gets the neutral press overlay and, on keyboard focus, the
/// v3 focus ring (3px, 2px outside the card).
class EdenCardV3 extends StatefulWidget {
  const EdenCardV3({super.key, required this.card});

  final EdenCard card;

  @override
  State<EdenCardV3> createState() => _EdenCardV3State();
}

class _EdenCardV3State extends State<EdenCardV3> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final EdenCard card = widget.card;
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final BorderRadius shape = BorderRadius.circular(12);
    final bool tappable = card.onTap != null || card.onLongPress != null;

    final Widget content = Padding(
      padding: card.padding ?? const EdgeInsets.all(16),
      child:
          card.child ??
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (card.title != null)
                Text(
                  card.title!,
                  style: edenPhoneText(
                    16,
                    FontWeight.w700,
                    t.text,
                    height: 22 / 16,
                  ),
                ),
              if (card.subtitle != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  card.subtitle!,
                  style: edenPhoneText(
                    12.5,
                    FontWeight.w400,
                    t.textSecondary,
                    height: 17 / 12.5,
                  ),
                ),
              ],
            ],
          ),
    );

    final Widget box = DecoratedBox(
      key: const ValueKey<String>('eden-card-v3'),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.border),
        borderRadius: shape,
        boxShadow: s.elev1,
      ),
      child: tappable
          ? Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: card.onTap,
                onLongPress: card.onLongPress,
                borderRadius: shape,
                overlayColor: edenNeutralOverlay(t),
                onFocusChange: (bool f) => setState(() => _focused = f),
                child: content,
              ),
            )
          : content,
    );

    if (!tappable) return box;

    // The ring paints 2px outside the card without taking part in layout,
    // so a tappable card lines up with the cards around it.
    return Semantics(
      button: true,
      label: card.title,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: <Widget>[
          box,
          Positioned(
            left: -5,
            top: -5,
            right: -5,
            bottom: -5,
            child: IgnorePointer(
              child: DecoratedBox(
                key: const ValueKey<String>('eden-card-v3-focus'),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _focused ? s.focusRing : Colors.transparent,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(12 + 5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
