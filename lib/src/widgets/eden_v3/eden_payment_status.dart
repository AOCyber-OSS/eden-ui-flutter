import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_button.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'eden_ui_v3_style.dart';

/// Where a payment stands, for an [EdenPaymentStatus].
enum EdenPaymentTone {
  /// Waiting for the card: a contactless icon.
  tap,

  /// The bank said no: an alert on the urgent fill, announced as it appears.
  declined,

  /// Collected: a check on the quiet "now" fill.
  paid,
}

/// The payment card from the approved Round 6 Pay board, in the Eden UI v3
/// look (eden-ui-flutter#101): "Hold the card near the phone", "Card
/// declined", or "Payment collected".
///
/// New in v3, so always v3. An icon badge, the [title], an [amount] line, a
/// quiet [note], and an optional action. Every word is the caller's. A
/// declined card is a live region, so a screen reader hears it appear; the
/// page keeps the total and offers another way to collect, never a toast.
class EdenPaymentStatus extends StatelessWidget {
  const EdenPaymentStatus({
    super.key,
    required this.tone,
    required this.title,
    this.amount,
    this.note,
    this.actionLabel,
    this.onAction,
  });

  /// Where the payment stands.
  final EdenPaymentTone tone;

  /// The main words, such as "Card declined".
  final String title;

  /// The total and who or how, such as "$412.00 · Kim Dyer".
  final String? amount;

  /// A quieter line under it.
  final String? note;

  /// An optional button, such as "Key in card".
  final String? actionLabel;

  /// Fires on the button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final (IconData icon, Color fill) = switch (tone) {
      EdenPaymentTone.tap => (Icons.contactless_outlined, s.selectedFill),
      EdenPaymentTone.declined => (Icons.error_outline, s.urgentBg),
      EdenPaymentTone.paid => (Icons.check, s.nowFill),
    };
    final String? a = amount;
    final String? n = note;
    final String? label = actionLabel;

    return Semantics(
      container: true,
      liveRegion: tone == EdenPaymentTone.declined,
      child: DecoratedBox(
        key: const ValueKey<String>('eden-payment-status'),
        decoration: BoxDecoration(
          color: t.surface,
          border: Border.all(color: t.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: 48,
                child: DecoratedBox(
                  key: const ValueKey<String>('eden-payment-status-icon'),
                  decoration: BoxDecoration(
                    color: fill,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 26, color: t.text),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: edenPhoneText(17, FontWeight.w700, t.text),
              ),
              if (a != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  a,
                  textAlign: TextAlign.center,
                  style: edenPhoneText(17, FontWeight.w700, t.text),
                ),
              ],
              if (n != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  n,
                  textAlign: TextAlign.center,
                  style: edenPhoneText(14, FontWeight.w400, t.textSecondary),
                ),
              ],
              if (label != null) ...<Widget>[
                const SizedBox(height: 14),
                Theme(
                  data: EdenUiV3Style.attachTo(Theme.of(context)),
                  child: EdenButton(
                    label: label,
                    variant: EdenButtonVariant.secondary,
                    onPressed: onAction,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
