// The neutral outlined control the data-display components draw for a granted
// action. INTERNAL: not exported from `eden_data_display_exports.dart`.

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// One granted control: outlined and neutral, in the caller's [words].
///
/// Shared by `detail/appointment` and `detail/customer-history`, which both
/// draw a control only when the payload granted it and neither of which has a
/// main action to give the gold to.
///
/// The foreground is the brand text colour, set explicitly. A default
/// `OutlinedButton` takes the theme's primary, which is the gold, and gold
/// text on a light surface is 2:1; the neutral overlay replaces Material's
/// gold press flash for the same reason. Exactly [kEdenPhoneMinTarget] tall:
/// above the 44 floor of both Material and iOS.
class EdenIntentButton extends StatelessWidget {
  const EdenIntentButton({
    super.key,
    required this.words,
    required this.tokens,
    required this.onPressed,
  });

  /// The control's words. The caller's, in the caller's language.
  final String words;

  /// The brand tokens the control is drawn in.
  final EdenBrandTokens tokens;

  /// Fires the granted action.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.text,
        minimumSize: const Size(kEdenPhoneMinTarget, kEdenPhoneMinTarget),
        padding: const EdgeInsets.symmetric(horizontal: EdenSpacing.space4),
        side: BorderSide(color: tokens.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EdenRadii.md),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ).copyWith(overlayColor: edenNeutralOverlay(tokens)),
      child: Text(
        words,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: edenPhoneText(14, FontWeight.w600, tokens.text),
      ),
    );
  }
}
