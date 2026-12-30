// Co-located stories for the Eden UI v3 runtime checklist row -- `component_id:
// checklist-row` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The row has no data of its own, so each story is a
// checklist CARD on the page background: a title over rows separated by
// hairlines, the way a tech sees it on a repair visit.
//
//   checklist-row/card-390     at 390: an unchecked row, a required row that is
//                              ticked, a row with a trailing meta, a required
//                              row not yet ticked, and a ticked row that can no
//                              longer be changed (disabled)
//   checklist-row/card-narrow  at 320 with long words: a label that wraps to
//                              three lines with its marker on the same line,
//                              and a long meta that ellipsizes on one
//
// The words are this fixture's, in English, because the row owns none.
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot. Both are TOUCH, so
// the oracle holds every row to the 48dp and 44pt floors.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The four baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'eden_checklist_row.dart';

/// The `checklist-row` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenChecklistRowStories = <EdenStory>[
  /// The reference card at 390.
  EdenStory(
    id: 'checklist-row/card-390',
    component: 'checklist-row',
    name: 'Checklist card at 390',
    icon: Icons.checklist_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _ChecklistBoard(
      title: 'Repair checklist',
      rows: <_Row>[
        _Row('Arrival photo', checked: false),
        _Row('Evaporator fan check', checked: true, requiredLabel: 'Required'),
        _Row('Box temperature after repair', checked: true, meta: '38 °F'),
        _Row('Compressor amp draw', checked: false, requiredLabel: 'Required'),
        _Row('Customer walkthrough', checked: true, locked: true),
      ],
    ),
  ),

  /// Long words at 320.
  EdenStory(
    id: 'checklist-row/card-narrow',
    component: 'checklist-row',
    name: 'Checklist card at 320, long words',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 320,
    build: (BuildContext context, _) => const _ChecklistBoard(
      title: 'Repair checklist',
      rows: <_Row>[
        _Row(
          'Photograph the condenser coil and the data plate before any work '
          'starts',
          checked: false,
          requiredLabel: 'Required before sign-off',
        ),
        _Row(
          'Record the box temperature after the repair',
          checked: true,
          meta: 'Dana, 14:30 on the second visit',
        ),
      ],
    ),
  ),
];

void _noop(bool _) {}

/// One fixture row. [locked] is a row that can no longer be changed.
class _Row {
  const _Row(
    this.label, {
    required this.checked,
    this.requiredLabel,
    this.meta,
    this.locked = false,
  });

  final String label;
  final bool checked;
  final String? requiredLabel;
  final String? meta;
  final bool locked;
}

/// A title over the rows, each pair separated by a hairline, on a surface card
/// on the page background.
class _ChecklistBoard extends StatelessWidget {
  const _ChecklistBoard({required this.title, required this.rows});

  final String title;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return ColoredBox(
      color: t.bg,
      child: Padding(
        padding: const EdgeInsets.all(EdenSpacing.space4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(EdenRadii.lg),
            border: Border.all(color: t.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(EdenSpacing.space3),
                child: Text(
                  title,
                  style: edenPhoneText(16, FontWeight.w700, t.text),
                ),
              ),
              for (final _Row row in rows) ...<Widget>[
                Divider(height: 1, thickness: 1, color: t.border),
                EdenChecklistRow(
                  label: row.label,
                  checked: row.checked,
                  onChanged: row.locked ? null : _noop,
                  requiredLabel: row.requiredLabel,
                  meta: row.meta,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
