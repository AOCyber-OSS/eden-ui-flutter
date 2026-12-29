// Co-located stories for the Eden UI v3 status label -- `component_id:
// status-label` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The label has no data of its own, so each story is a
// short board of work rows, each with a title and its status: the five tones
// the v3 boards use, in the order the dispatch board lists them. The words
// are this fixture's, in English, because the widget owns none.
//
//   status-label/tones-390     all five tones at 390, the iPhone 15 width
//   status-label/tones-narrow  the same board at 240, where a long status
//                              word has to yield. Each row is one title over
//                              one status, so the narrow width ellipsizes the
//                              status, not the title
//
// The narrow story is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot, so an inner width is
// clamped straight back.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The four baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them. Light and dark: the dark pairs are provisional (see
// eden_field_tokens.dart), so the dark PNGs are the first place anyone sees
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'eden_status_label.dart';

/// The `status-label` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenStatusLabelStories = <EdenStory>[
  /// All five tones at 390.
  EdenStory(
    id: 'status-label/tones-390',
    component: 'status-label',
    name: 'Five tones at 390',
    icon: Icons.circle_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _StatusBoard(long: false),
  ),

  /// The same board at 240, with a long status word that has to ellipsize.
  EdenStory(
    id: 'status-label/tones-narrow',
    component: 'status-label',
    name: 'Five tones at 240, long words',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 240,
    build: (BuildContext context, _) => const _StatusBoard(long: true),
  ),
];

/// The fixture's rows: a job title and the status it is in.
class _Row {
  const _Row(this.title, this.status, this.label, this.longLabel);

  final String title;
  final EdenFieldStatus status;
  final String label;
  final String longLabel;
}

const List<_Row> _rows = <_Row>[
  _Row(
    'Replace water heater',
    EdenFieldStatus.scheduled,
    'Scheduled',
    'Scheduled for Thursday morning, crew confirmed',
  ),
  _Row(
    'Rough-in, 14 Oak St',
    EdenFieldStatus.inProgress,
    'In progress',
    'In progress, second crew on site since 8:30',
  ),
  _Row(
    'Annual furnace service',
    EdenFieldStatus.done,
    'Done',
    'Done and signed off by the customer',
  ),
  _Row(
    'Panel upgrade',
    EdenFieldStatus.waiting,
    'Waiting',
    'Waiting on the permit and a utility shutoff',
  ),
  _Row(
    'No heat, 3 Elm Ct',
    EdenFieldStatus.urgent,
    'Urgent',
    'Urgent, customer has been without heat since Monday',
  ),
];

/// The rows on the page background, a title over its status.
class _StatusBoard extends StatelessWidget {
  const _StatusBoard({required this.long});

  /// Whether to use the long status words.
  final bool long;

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
            for (final _Row row in _rows)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: EdenSpacing.space2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      row.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: edenPhoneText(15, FontWeight.w700, t.text),
                    ),
                    const SizedBox(height: EdenSpacing.space1),
                    EdenStatusLabel(
                      status: row.status,
                      label: long ? row.longLabel : row.label,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
