import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// A count on a child's top-right corner, in the Eden UI v3 look: the number
/// on the account avatar in the approved Round 6 Places sheet.
///
/// New in v3, so always v3. The danger fill with its own ink and a surface
/// ring so it reads on any avatar; over 99 shows "99+"; 0 draws only the
/// child. [semanticLabel] is the caller's ("1 new notification") and joins
/// the child's own label.
class EdenCountBadge extends StatelessWidget {
  const EdenCountBadge({
    super.key,
    required this.count,
    required this.semanticLabel,
    required this.child,
  });

  /// The number.
  final int count;

  /// What a screen reader hears, such as "1 new notification".
  final String semanticLabel;

  /// What the badge sits on.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;
    final EdenBrandTokens t = context.edenBrandTokens;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        Positioned(
          top: -4,
          right: -4,
          child: Semantics(
            label: semanticLabel,
            excludeSemantics: true,
            child: DecoratedBox(
              key: const ValueKey<String>('eden-count-badge'),
              decoration: BoxDecoration(
                color: t.danger,
                border: Border.all(color: t.surface, width: 2),
                borderRadius: BorderRadius.circular(999),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: edenPhoneText(
                        11,
                        FontWeight.w700,
                        t.onDanger,
                        height: 14 / 11,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
