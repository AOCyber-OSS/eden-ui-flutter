// Co-located stories for the opt-in Eden UI v3 sync indicator -- `component_id:
// sync-v3` (eden-ui-flutter#80).
//
// WHAT A STORY IS HERE. The sync indicator has no data of its own, so each
// story is a screen of a tech's sync state, drawn under a theme that carries
// `EdenFieldV3Style` (the opt-in), on the page background:
//
//   sync-v3/bars-390       the five status bars (online, offline, syncing,
//                          error with Retry, conflict) with the stale-data
//                          warning and both offline badges, at 390
//   sync-v3/conflict-390   a conflict card with its three buttons, and the
//                          circular and linear progress, at 390
//   sync-v3/queue-narrow   the queue (all four operation states, a long label
//                          and a long error) and the conflict card at 320,
//                          where the three buttons wrap
//
// The words are this fixture's, in English, except the ones the widgets draw
// on their own ("Retry", "Dismiss", "Keep Local", the default status
// messages...), which are the v2 words the sync indicator always had.
//
// Each width is DECLARED as `viewportWidth`, not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot. All three are TOUCH,
// so the oracle holds every Retry, Dismiss, refresh and resolution button to
// the 48dp and 44pt floors.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The six baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_sync_indicator.dart';
import 'eden_field_v3_style.dart';

/// The `sync-v3` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenSyncV3Stories = <EdenStory>[
  /// Every status, the stale warning and the badges.
  EdenStory(
    id: 'sync-v3/bars-390',
    component: 'sync-v3',
    name: 'Status bars at 390',
    icon: Icons.sync_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _SyncBoard(child: _Bars()),
  ),

  /// The conflict card and the two progress indicators.
  EdenStory(
    id: 'sync-v3/conflict-390',
    component: 'sync-v3',
    name: 'Conflict card at 390',
    icon: Icons.merge_type_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _SyncBoard(child: _Conflict()),
  ),

  /// The queue and the conflict card on the narrowest phone.
  EdenStory(
    id: 'sync-v3/queue-narrow',
    component: 'sync-v3',
    name: 'Queue and conflict card at 320',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 320,
    build: (BuildContext context, _) => const _SyncBoard(child: _Queue()),
  ),
];

void _noop() {}

void _noopResolve(String id, EdenConflictResolution resolution) {}

const EdenConflictData _conflict = EdenConflictData(
  id: 'wo-4821',
  title: 'Work order 4821',
  description: 'Edited on two devices',
  localTimestamp: '10:02',
  serverTimestamp: '10:05',
  fields: <EdenConflictField>[
    EdenConflictField(
      fieldName: 'Status',
      localValue: 'Done',
      serverValue: 'Waiting',
    ),
    EdenConflictField(
      fieldName: 'Crew',
      localValue: 'Dana',
      serverValue: 'Reese',
    ),
  ],
);

/// The v3 theme over the page background, padded the way a screen pads it.
class _SyncBoard extends StatelessWidget {
  const _SyncBoard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EdenFieldV3Style.attachTo(Theme.of(context)),
      child: Builder(
        builder: (BuildContext context) => ColoredBox(
          color: context.edenBrandTokens.bg,
          child: Padding(
            padding: const EdgeInsets.all(EdenSpacing.space4),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        EdenSyncStatusBar(
          status: EdenSyncStatus.online,
          onDismiss: _noop,
          autoDismissOnOnline: false,
        ),
        SizedBox(height: EdenSpacing.space2),
        EdenSyncStatusBar(status: EdenSyncStatus.offline, onDismiss: _noop),
        SizedBox(height: EdenSpacing.space2),
        EdenSyncStatusBar(
          status: EdenSyncStatus.syncing,
          itemsSynced: 3,
          totalItems: 8,
        ),
        SizedBox(height: EdenSpacing.space2),
        EdenSyncStatusBar(
          status: EdenSyncStatus.error,
          onRetry: _noop,
          onDismiss: _noop,
        ),
        SizedBox(height: EdenSpacing.space2),
        EdenSyncStatusBar(status: EdenSyncStatus.conflict, onDismiss: _noop),
        SizedBox(height: EdenSpacing.space4),
        EdenStaleDataWarning(
          lastSyncTime: '15 min ago',
          onRefresh: _noop,
          onDismiss: _noop,
          refreshLabel: 'Refresh',
        ),
        SizedBox(height: EdenSpacing.space4),
        Wrap(
          spacing: EdenSpacing.space2,
          runSpacing: EdenSpacing.space2,
          children: <Widget>[
            EdenOfflineBadge(),
            EdenOfflineBadge(available: false, label: 'Not saved offline'),
          ],
        ),
      ],
    );
  }
}

class _Conflict extends StatelessWidget {
  const _Conflict();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        EdenConflictCard(
          conflict: _conflict,
          onResolveConflict: _noopResolve,
          onDismiss: _noop,
        ),
        SizedBox(height: EdenSpacing.space4),
        EdenSyncProgressIndicator(itemsSynced: 3, totalItems: 8),
        SizedBox(height: EdenSpacing.space4),
        EdenSyncProgressIndicator(itemsSynced: 6, totalItems: 8, linear: true),
      ],
    );
  }
}

class _Queue extends StatelessWidget {
  const _Queue();

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            border: Border.all(color: t.border),
            borderRadius: EdenRadii.borderRadiusMd,
          ),
          child: EdenSyncQueue(
            onRetry: (String id) {},
            operations: const <EdenSyncOperation>[
              EdenSyncOperation(id: 'a', label: 'Submit timesheet entry'),
              EdenSyncOperation(
                id: 'b',
                label: 'Update work order status',
                status: EdenSyncOperationStatus.syncing,
              ),
              EdenSyncOperation(
                id: 'c',
                label: 'Upload photos (WO #4821)',
                status: EdenSyncOperationStatus.completed,
              ),
              EdenSyncOperation(
                id: 'd',
                label:
                    'Sync the inventory count for the second truck and the '
                    'parts room',
                status: EdenSyncOperationStatus.failed,
                errorMessage:
                    'Network timeout while sending the count, the server did '
                    'not answer',
              ),
            ],
          ),
        ),
        const SizedBox(height: EdenSpacing.space4),
        const EdenConflictCard(
          conflict: _conflict,
          onResolveConflict: _noopResolve,
        ),
      ],
    );
  }
}
