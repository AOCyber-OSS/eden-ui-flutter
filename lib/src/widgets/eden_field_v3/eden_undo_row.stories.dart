// Co-located stories for the Eden UI v3 inline Undo row -- `component_id:
// undo-row` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The row has no data of its own, so each story is the
// moment right after a change on a short board of work: the row that was
// moved shows the Undo row in its own spot, between two untouched rows, each a
// title over its v3 status label. That is the UndoPhone board's shape: the
// undo sits on the row it undoes, where a toast would have floated.
//
//   undo-row/inline-390     at 390, one line of label, with a leading icon
//   undo-row/inline-narrow  at 320 with a long label that wraps to two lines,
//                           the narrowest phone and the case a toast could
//                           never hold
//
// The words are this fixture's, in English, because the row owns none.
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot. Both are TOUCH, so
// the oracle holds the Undo button to the 48dp and 44pt floors.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The four baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'eden_status_label.dart';
import 'eden_undo_row.dart';

/// The `undo-row` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenUndoRowStories = <EdenStory>[
  /// The row at 390.
  EdenStory(
    id: 'undo-row/inline-390',
    component: 'undo-row',
    name: 'Inline Undo at 390',
    icon: Icons.undo,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _UndoBoard(
      label: 'Moved to Thursday 2:00',
      icon: Icons.event_available_outlined,
    ),
  ),

  /// A long label at 320, wrapping to two lines.
  EdenStory(
    id: 'undo-row/inline-narrow',
    component: 'undo-row',
    name: 'Inline Undo at 320, long label',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 320,
    build: (BuildContext context, _) => const _UndoBoard(
      label:
          'Moved to Thursday at 2:00 with the second crew, parts delivered '
          'the day before',
      icon: null,
    ),
  ),
];

void _noop() {}

/// Three rows on the page background: an untouched row, the row that just
/// changed (now the Undo row), and another untouched row.
class _UndoBoard extends StatelessWidget {
  const _UndoBoard({required this.label, required this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    return ColoredBox(
      color: t.bg,
      child: Padding(
        padding: const EdgeInsets.all(EdenSpacing.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _WorkRow(
              title: 'Replace water heater',
              status: EdenFieldStatus.scheduled,
              statusLabel: 'Scheduled',
            ),
            const SizedBox(height: EdenSpacing.space2),
            EdenUndoRow(
              label: label,
              undoLabel: 'Undo',
              onUndo: _noop,
              icon: icon,
            ),
            const SizedBox(height: EdenSpacing.space2),
            const _WorkRow(
              title: 'Annual furnace service',
              status: EdenFieldStatus.done,
              statusLabel: 'Done',
            ),
          ],
        ),
      ),
    );
  }
}

/// An untouched row: a title over its status, on the surface.
class _WorkRow extends StatelessWidget {
  const _WorkRow({
    required this.title,
    required this.status,
    required this.statusLabel,
  });

  final String title;
  final EdenFieldStatus status;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(EdenRadii.md),
        border: Border.all(color: t.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(EdenSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: edenPhoneText(15, FontWeight.w700, t.text),
            ),
            const SizedBox(height: EdenSpacing.space1),
            EdenStatusLabel(status: status, label: statusLabel),
          ],
        ),
      ),
    );
  }
}
