// The opt-in Eden UI v3 look of the signature capture page (eden-ui-flutter#80).
//
// NOT EXPORTED, on purpose. `EdenSignatureCapturePage` keeps its v2 body and
// builds this one only under a theme that carries `EdenFieldV3Style`. A theme
// without it never reaches this file, so its pixels, its SnackBar and its
// behaviour are the v2 ones.
//
// WHAT CHANGES. The failure of `onSigned` is an INLINE line under the pad, not
// a SnackBar: it carries the same message, it stays until the signer clears,
// draws or saves again (a SnackBar leaves on a timer a slow hand cannot beat),
// and it is a live region so a screen reader hears it appear. Around it, the
// page's own words are v3 type on warm neutrals, the buttons are 48 tall, and
// the pad is a surface with a hairline whose placeholder is legible.
//
// NO NEW WORDS. Every string is the page's `labels` (whose defaults are the
// English the page has always drawn), `instructions` or `signerName`.
library;

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../eden_signature_capture_page.dart';
import '../eden_signature_pad.dart';
import 'eden_field_v3_style.dart';
import 'eden_status_label.dart';

/// The key of the inline error line.
const Key kEdenSignatureErrorKey = ValueKey<String>('eden-signature-error');

const double _kButtonIconSize = 18;

/// The v3 style of the page's app bar Clear.
///
/// The default look's Clear is a TextButton in the theme primary, which is AO
/// gold: 2.20:1 on a white app bar. v3 draws the accent AS TEXT
/// ([EdenBrandTokens.accentTextOn] the app bar's own fill, so 4.5:1 in light
/// and dark), in v3 type, as a 48 target, with the neutral overlay.
ButtonStyle edenSignatureAppBarClearStyle(BuildContext context) {
  final ThemeData theme = Theme.of(context);
  final EdenBrandTokens t = context.edenBrandTokens;
  final Color bar =
      theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface;
  final Color ink = t.accentTextOn(bar, theme.brightness);
  return TextButton.styleFrom(
    foregroundColor: ink,
    minimumSize: const Size(0, kEdenPhoneMinTarget),
    textStyle: edenPhoneText(14, FontWeight.w700, ink),
  ).copyWith(overlayColor: edenNeutralOverlay(t));
}

/// The v3 body of [EdenSignatureCapturePage]: everything under the app bar.
///
/// The page's state (strokes, saving, the error) stays in the page's State;
/// this only draws, and calls back.
class EdenSignatureCaptureBodyV3 extends StatelessWidget {
  const EdenSignatureCaptureBodyV3({
    required this.labels,
    required this.instructions,
    required this.signerName,
    required this.error,
    required this.hasStrokes,
    required this.isSaving,
    required this.padKey,
    required this.initialStrokes,
    required this.onStrokesChanged,
    required this.onClear,
    required this.onSave,
    super.key,
  });

  final EdenSignatureCaptureLabels labels;
  final String instructions;
  final String? signerName;

  /// The failure message to show under the pad, or null.
  final String? error;
  final bool hasStrokes;
  final bool isSaving;
  final Key padKey;
  final List<EdenSignatureStroke> initialStrokes;
  final ValueChanged<List<EdenSignatureStroke>> onStrokesChanged;
  final VoidCallback onClear;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final bool actionable = hasStrokes && !isSaving;
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kEdenControlRadius),
    );
    return Padding(
      padding: const EdgeInsets.all(EdenSpacing.space6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Text(
            instructions,
            style: edenPhoneText(15, FontWeight.w500, t.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: EdenSpacing.space4),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext ctx, BoxConstraints constraints) =>
                  EdenSignaturePad(
                    key: padKey,
                    height: constraints.maxHeight,
                    showControls: false,
                    placeholderText: labels.placeholder,
                    initialStrokes: initialStrokes,
                    readOnly: isSaving,
                    onSignatureChanged: onStrokesChanged,
                  ),
            ),
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: EdenSpacing.space2),
            _InlineError(message: error!),
          ],
          const SizedBox(height: EdenSpacing.space4),
          Row(
            children: <Widget>[
              Expanded(child: Divider(color: t.border)),
              const SizedBox(width: EdenSpacing.space2),
              Text(
                signerName ?? labels.signer,
                style: edenPhoneText(14, FontWeight.w700, t.text),
              ),
              const SizedBox(width: EdenSpacing.space2),
              Expanded(child: Divider(color: t.border)),
            ],
          ),
          const SizedBox(height: EdenSpacing.space1),
          Text(
            labels.signedOn(DateTime.now()),
            style: edenPhoneText(
              kEdenStatusTextSize,
              FontWeight.w500,
              t.textSecondary,
            ),
          ),
          const SizedBox(height: EdenSpacing.space4),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: actionable ? onClear : null,
                  icon: const Icon(Icons.refresh, size: _kButtonIconSize),
                  label: Text(
                    labels.clear,
                    style: edenPhoneText(
                      14,
                      FontWeight.w600,
                      actionable ? t.text : t.textMuted,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, kEdenPhoneMinTarget),
                    padding: const EdgeInsets.symmetric(
                      horizontal: EdenSpacing.space3,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: t.text,
                    side: BorderSide(color: t.border),
                    shape: shape,
                  ).copyWith(overlayColor: edenNeutralOverlay(t)),
                ),
              ),
              const SizedBox(width: EdenSpacing.space3),
              Expanded(
                child: FilledButton.icon(
                  onPressed: actionable ? onSave : null,
                  // A still glyph while saving: the words say "Saving...", and
                  // a v3 surface has no spinner that never ends.
                  icon: Icon(
                    isSaving ? Icons.hourglass_top : Icons.check,
                    size: _kButtonIconSize,
                  ),
                  label: Text(
                    isSaving ? labels.saving : labels.save,
                    style: edenPhoneText(
                      14,
                      FontWeight.w700,
                      actionable ? t.onAccent : t.textMuted,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, kEdenPhoneMinTarget),
                    padding: const EdgeInsets.symmetric(
                      horizontal: EdenSpacing.space3,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: t.accent,
                    foregroundColor: t.onAccent,
                    shape: shape,
                  ).copyWith(overlayColor: edenNeutralOverlay(t)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The failure line: an urgent dot beside the message, in the urgent tone's ink
/// (4.5:1 on the page and the surface). A live region, so a screen reader hears
/// the failure appear the way it heard the SnackBar.
class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final EdenFieldStatusColors tone = edenFieldStatusColors(
      EdenFieldStatus.urgent,
      Theme.of(context).brightness,
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        key: kEdenSignatureErrorKey,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // The dot's centre on the first line's.
          Padding(
            padding: const EdgeInsets.only(top: EdenSpacing.space1),
            child: SizedBox.square(
              dimension: kEdenStatusDotSize,
              child: DecoratedBox(
                key: EdenStatusLabel.dotKey,
                decoration: BoxDecoration(
                  color: tone.dot,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: EdenSpacing.space2),
          Expanded(
            child: Text(
              message,
              style: edenPhoneText(
                kEdenStatusTextSize,
                FontWeight.w600,
                tone.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
