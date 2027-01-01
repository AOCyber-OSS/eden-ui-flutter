// Co-located stories for the opt-in Eden UI v3 signature capture page --
// `component_id: signature-v3` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The page has no data of its own, so each story is the
// capture screen under a theme that carries `EdenFieldV3Style` (the opt-in),
// with a signature already on the pad:
//
//   signature-v3/page-390     the real EdenSignatureCapturePage at 390, signed,
//                             with a signer name: Save and Clear enabled
//   signature-v3/error-390    the page's v3 BODY with the inline error showing
//                             under the pad, at 390
//   signature-v3/error-narrow the same at 320 with a long error that wraps
//
// WHY THE ERROR STORIES COMPOSE THE BODY. The error appears only after
// `onSigned` throws on a tap, and a story is a state, not a script. They draw
// the very widget the page builds (`EdenSignatureCaptureBodyV3`) with its
// `error` set, under the same app bar. The tap-to-error path on the real page
// is eden_signature_v3_test.dart cases 7 to 9.
//
// The words are this fixture's, in English, except the ones the page draws on
// its own ("Signer", "Clear", "Save Signature"...), which are the page's
// default labels: the English it always had.
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot. All three are TOUCH,
// so the oracle holds Clear and Save to the 48dp and 44pt floors.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The six baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../eden_signature_capture_page.dart';
import '../eden_signature_pad.dart';
import 'eden_field_v3_style.dart';
import 'eden_signature_v3.dart';

/// The `signature-v3` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenSignatureV3Stories = <EdenStory>[
  /// The page, signed.
  EdenStory(
    id: 'signature-v3/page-390',
    component: 'signature-v3',
    name: 'Capture page at 390',
    icon: Icons.draw_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _SignatureBoard(error: null),
  ),

  /// The inline error under the pad.
  EdenStory(
    id: 'signature-v3/error-390',
    component: 'signature-v3',
    name: 'Inline error at 390',
    icon: Icons.error_outline,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _SignatureBoard(
      error: 'Failed to save signature: Exception: the server did not answer',
    ),
  ),

  /// A long error on the narrowest phone.
  EdenStory(
    id: 'signature-v3/error-narrow',
    component: 'signature-v3',
    name: 'Inline error at 320, long message',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 320,
    build: (BuildContext context, _) => const _SignatureBoard(
      error:
          'Failed to save signature: Exception: the server did not answer '
          'after three tries and the signature is still on this device',
    ),
  ),
];

/// The height the screen is given: a phone's, so the pad has room to be a pad.
const double _kScreenHeight = 640;

/// A short wave, drawn in [color] so it reads on the light and the dark surface
/// (the stroke default is near-black, which vanishes on the dark one).
List<EdenSignatureStroke> _signature(Color color) => <EdenSignatureStroke>[
  EdenSignatureStroke(
    color: color,
    points: const <EdenSignaturePoint>[
      EdenSignaturePoint(24, 60),
      EdenSignaturePoint(50, 110),
      EdenSignaturePoint(80, 50),
      EdenSignaturePoint(110, 115),
      EdenSignaturePoint(140, 55),
      EdenSignaturePoint(190, 100),
    ],
  ),
];

/// The v3 theme over a fixed-height screen. [error] null is the real page;
/// non-null is the page's v3 body with that error showing.
class _SignatureBoard extends StatelessWidget {
  const _SignatureBoard({required this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EdenFieldV3Style.attachTo(Theme.of(context)),
      child: Builder(
        builder: (BuildContext context) {
          final List<EdenSignatureStroke> strokes = _signature(
            context.edenBrandTokens.text,
          );
          return SizedBox(
            height: _kScreenHeight,
            child: error == null
                ? EdenSignatureCapturePage(
                    title: 'Customer Signature',
                    signerName: 'Mr. Johnson',
                    labels: _kStoryLabels,
                    initialStrokes: strokes,
                  )
                : Scaffold(
                    appBar: AppBar(title: const Text('Customer Signature')),
                    body: EdenSignatureCaptureBodyV3(
                      labels: _kStoryLabels,
                      instructions: 'Please sign in the box below',
                      signerName: 'Mr. Johnson',
                      error: error,
                      hasStrokes: true,
                      isSaving: false,
                      padKey: const ValueKey<String>('eden_sig_pad_story'),
                      initialStrokes: strokes,
                      onStrokesChanged: _ignoreStrokes,
                      onClear: _noop,
                      onSave: _noop,
                    ),
                  ),
          );
        },
      ),
    );
  }
}

/// The page's own labels, with the signed-on line pinned to the day the
/// baselines were recorded. The page dates a signature with the real clock,
/// so without this every golden changed at midnight (eden-ui-flutter, 2027-01-01).
const EdenSignatureCaptureLabels _kStoryLabels = EdenSignatureCaptureLabels(
  signedOn: _storySignedOn,
);

String _storySignedOn(DateTime _) =>
    const EdenSignatureCaptureLabels().signedOn(DateTime(2026, 12, 30));

void _noop() {}

void _ignoreStrokes(List<EdenSignatureStroke> strokes) {}
