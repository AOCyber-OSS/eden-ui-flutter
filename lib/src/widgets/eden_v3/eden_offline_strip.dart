import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// The offline strip from the approved Round 6 phone boards, in the Eden UI
/// v3 look (eden-ui-flutter#95): "Working offline · 3 changes waiting" under
/// the phone header, with "View" at the right.
///
/// New in v3, so always v3. Every word is the caller's: [title] in bold,
/// [detail] after a middle dot, and [actionLabel] underlined at the right.
/// With [onTap] the whole strip is one button (at least 48 tall) and a screen
/// reader hears its words as one label; without, it is a plain line at least
/// 44 tall. The app decides when it shows: the library does not watch the
/// network.
class EdenOfflineStrip extends StatelessWidget {
  const EdenOfflineStrip({
    super.key,
    required this.title,
    this.detail,
    this.actionLabel,
    this.icon,
    this.onTap,
  });

  /// The bold words, such as "Working offline".
  final String title;

  /// What follows the middle dot, such as "3 changes waiting".
  final String? detail;

  /// The underlined words at the right, such as "View".
  final String? actionLabel;

  /// Replaces the default cloud-off icon.
  final IconData? icon;

  /// Fires on a tap anywhere on the strip.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final String? d = detail;
    final String? a = actionLabel;

    Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: <Widget>[
          Icon(icon ?? Icons.cloud_off_outlined, size: 18, color: t.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              key: const ValueKey<String>('eden-offline-strip-line'),
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: title,
                    style: edenPhoneText(15, FontWeight.w600, t.text),
                  ),
                  if (d != null)
                    TextSpan(
                      text: ' · $d',
                      style: edenPhoneText(15, FontWeight.w400, t.text),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (a != null) ...<Widget>[
            const SizedBox(width: 8),
            Text(
              a,
              style: edenPhoneText(15, FontWeight.w600, t.text).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: t.text,
              ),
            ),
          ],
        ],
      ),
    );

    final VoidCallback? tap = onTap;
    if (tap != null) {
      row = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: tap,
          overlayColor: edenNeutralOverlay(t),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
            child: row,
          ),
        ),
      );
    } else {
      row = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: row,
      );
    }

    return Semantics(
      container: true,
      button: tap != null,
      label: <String>[title, ?d, ?a].join(', '),
      excludeSemantics: true,
      child: DecoratedBox(
        key: const ValueKey<String>('eden-offline-strip'),
        decoration: BoxDecoration(
          color: s.selectedFill,
          border: Border(bottom: BorderSide(color: t.border)),
        ),
        child: row,
      ),
    );
  }
}
