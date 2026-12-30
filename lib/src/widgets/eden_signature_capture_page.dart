// EdenSignatureCapturePage — full-screen signature capture flow.
//
// Donor: AOCyber-Trades/trades-flutter/lib/features/field_crew/presentation/
// signature_capture_page.dart (259 LOC). Donor uses a CustomPainter
// PLACEHOLDER (no real signature pad). Port REPLACES the placeholder with
// the existing [EdenSignaturePad] widget (already in the library, used by
// EdenConsentFlow per Wave A TRD 001-09).
//
// Library imports ZERO signature-capture pubspec deps. EdenSignaturePad
// is the only canvas.

import 'package:flutter/material.dart';

import '../tokens/spacing.dart';
import 'eden_field_v3/eden_field_v3_style.dart';
import 'eden_field_v3/eden_signature_v3.dart';
import 'eden_signature_pad.dart';

/// Immutable result of a successful signature capture.
class EdenSignatureCaptureResult {
  const EdenSignatureCaptureResult({
    required this.strokes,
    required this.signedAt,
    this.metadata = const {},
  });

  final List<EdenSignatureStroke> strokes;
  final DateTime signedAt;
  final Map<String, String> metadata;
}

/// The words [EdenSignatureCapturePage] draws on its own, in the app's
/// language.
///
/// THE DEFAULTS ARE THE CURRENT ENGLISH, word for word, so a page given no
/// labels draws what it always drew. [title], [instructions] and `signerName`
/// were already parameters of the page and stay there.
class EdenSignatureCaptureLabels {
  const EdenSignatureCaptureLabels({
    this.signer = 'Signer',
    this.clear = 'Clear',
    this.save = 'Save Signature',
    this.saving = 'Saving...',
    this.placeholder = 'Sign here',
    this.signedOn = _defaultSignedOn,
    this.saveFailed = _defaultSaveFailed,
  });

  /// The name under the pad when the page has no `signerName`.
  final String signer;

  /// The Clear buttons (the app bar's and the body's).
  final String clear;

  /// The Save button.
  final String save;

  /// The Save button while `onSigned` is running.
  final String saving;

  /// The words in the empty pad.
  final String placeholder;

  /// The line under the signer's name, from the date it is drawn on. The
  /// default is "Signed on M/D/YYYY".
  final String Function(DateTime date) signedOn;

  /// The message shown when `onSigned` throws, from the error. The default is
  /// `Failed to save signature: $error`. The default look shows it in a
  /// SnackBar; the opt-in v3 look shows the same text as an inline line under
  /// the pad.
  final String Function(Object error) saveFailed;

  static String _defaultSignedOn(DateTime date) =>
      'Signed on ${date.month}/${date.day}/${date.year}';

  static String _defaultSaveFailed(Object error) =>
      'Failed to save signature: $error';
}

/// Full-screen single-task signature capture flow.
///
/// **Usage:** push as a route and await the result via `Navigator.pop`:
///
/// ```dart
/// final result = await Navigator.of(context).push<EdenSignatureCaptureResult?>(
///   MaterialPageRoute(builder: (_) => EdenSignatureCapturePage(
///     title: 'Customer Signature',
///     signerName: 'Mr. Johnson',
///     metadata: const {'work_order_id': 'WO-4821'},
///   )),
/// );
/// ```
///
/// The page returns:
///   - `null` if the user backs out without saving.
///   - An [EdenSignatureCaptureResult] when the user taps Save Signature.
///
/// [onSigned] is an optional async hook fired BEFORE the pop. If [onSigned]
/// throws, the page does NOT pop and a SnackBar surfaces the error.
///
/// OPT-IN EDEN UI V3 LOOK (eden-ui-flutter#80). Under a theme carrying
/// `EdenFieldV3Style` the failure is an inline line under the pad with the
/// SAME message text, not a SnackBar; it stays until the signer clears, draws
/// or saves again. A theme without it is unchanged, SnackBar included.
class EdenSignatureCapturePage extends StatefulWidget {
  const EdenSignatureCapturePage({
    super.key,
    this.title = 'Signature',
    this.instructions = 'Please sign in the box below',
    this.signerName,
    this.metadata = const {},
    this.initialStrokes = const [],
    this.onSigned,
    this.showAppBarClear = true,
    this.labels = const EdenSignatureCaptureLabels(),
  });

  final String title;
  final String instructions;
  final String? signerName;
  final Map<String, String> metadata;
  final List<EdenSignatureStroke> initialStrokes;
  final Future<void> Function(EdenSignatureCaptureResult)? onSigned;

  /// When true (default), an AppBar "Clear" TextButton is shown in the
  /// actions area whenever the pad has strokes. Set to false to hide it
  /// (e.g. for read-only review screens).
  final bool showAppBarClear;

  /// The words the page draws on its own, in the app's language. The defaults
  /// are the current English.
  final EdenSignatureCaptureLabels labels;

  @override
  State<EdenSignatureCapturePage> createState() =>
      _EdenSignatureCapturePageState();
}

class _EdenSignatureCapturePageState extends State<EdenSignatureCapturePage> {
  late List<EdenSignatureStroke> _strokes;
  // Pad-rebuild key — bumping this clears the inner pad's strokes by
  // remounting it with the new (empty) initialStrokes list.
  int _padKey = 0;
  bool _isSaving = false;
  // The v3 look's inline error; always null in the default look, which shows
  // a SnackBar instead.
  String? _error;

  @override
  void initState() {
    super.initState();
    _strokes = List<EdenSignatureStroke>.of(widget.initialStrokes);
  }

  bool get _hasStrokes => _strokes.isNotEmpty;

  void _onStrokesChanged(List<EdenSignatureStroke> strokes) {
    setState(() {
      _strokes = List<EdenSignatureStroke>.of(strokes);
      _error = null;
    });
  }

  void _clear() {
    setState(() {
      _strokes = const [];
      _padKey++;
      _error = null;
    });
  }

  Future<void> _save() async {
    if (!_hasStrokes || _isSaving) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final result = EdenSignatureCaptureResult(
      strokes: List<EdenSignatureStroke>.of(_strokes),
      signedAt: DateTime.now(),
      metadata: Map<String, String>.from(widget.metadata),
    );
    try {
      if (widget.onSigned != null) {
        await widget.onSigned!.call(result);
      }
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      final message = widget.labels.saveFailed(e);
      if (EdenFieldV3Style.maybeOf(context) != null) {
        setState(() {
          _isSaving = false;
          _error = message;
        });
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFEF4444),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v3 = EdenFieldV3Style.maybeOf(context) != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (widget.showAppBarClear && _hasStrokes)
            TextButton(
              onPressed: _isSaving ? null : _clear,
              style: v3 ? edenSignatureAppBarClearStyle(context) : null,
              child: Text(widget.labels.clear),
            ),
        ],
      ),
      // Opt-in Eden UI v3 look (eden-ui-flutter#80); the default body below is
      // the one the page has always had.
      body: v3
          ? EdenSignatureCaptureBodyV3(
              labels: widget.labels,
              instructions: widget.instructions,
              signerName: widget.signerName,
              error: _error,
              hasStrokes: _hasStrokes,
              isSaving: _isSaving,
              padKey: ValueKey('eden_sig_pad_$_padKey'),
              initialStrokes: _padKey == 0 ? widget.initialStrokes : const [],
              onStrokesChanged: _onStrokesChanged,
              onClear: _clear,
              onSave: _save,
            )
          : Padding(
        padding: const EdgeInsets.all(EdenSpacing.space6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              widget.instructions,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: EdenSpacing.space4),
            Expanded(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  return EdenSignaturePad(
                    key: ValueKey('eden_sig_pad_$_padKey'),
                    height: constraints.maxHeight,
                    showControls: false,
                    placeholderText: widget.labels.placeholder,
                    initialStrokes:
                        _padKey == 0 ? widget.initialStrokes : const [],
                    readOnly: _isSaving,
                    onSignatureChanged: _onStrokesChanged,
                  );
                },
              ),
            ),
            const SizedBox(height: EdenSpacing.space4),
            // Signer-name divider row
            Row(
              children: [
                const Expanded(child: Divider()),
                const SizedBox(width: 8),
                Text(
                  widget.signerName ?? widget.labels.signer,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              widget.labels.signedOn(DateTime.now()),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: EdenSpacing.space4),
            // Action button row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        (_hasStrokes && !_isSaving) ? _clear : null,
                    icon: const Icon(Icons.refresh),
                    label: Text(widget.labels.clear),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: EdenSpacing.space4),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        (_hasStrokes && !_isSaving) ? _save : null,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                        _isSaving ? widget.labels.saving : widget.labels.save),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: EdenSpacing.space4),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
