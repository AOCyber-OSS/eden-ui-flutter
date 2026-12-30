// The opt-in Eden UI v3 look of the sync indicator (eden-ui-flutter#80).
//
// NOT EXPORTED, on purpose. `eden_sync_indicator.dart` keeps its six public
// widgets and their v2 code path untouched; each one's build starts with
// `if (EdenFieldV3Style.maybeOf(context) != null) return <the v3 view>`, and
// the views live here. A theme without `EdenFieldV3Style` never reaches this
// file, so its pixels are the v2 pixels.
//
// NO NEW WORDS. Every word these views draw is the v2 English the same widget
// already drew ("Retry", "Dismiss", "Keep Local", "No pending operations"...)
// or the caller's. The one caller-supplied addition is
// `EdenStaleDataWarning.refreshLabel`: the v2 refresh icon has no accessible
// name, and a target a screen reader cannot name is not a v3 target.
//
// LOOK. Warm neutrals from `context.edenBrandTokens`, status tones from
// `eden_field_tokens.dart` (a dot beside words, not a coloured chip), Plus
// Jakarta Sans through `edenPhoneText`, every control a 48 target, and NO
// motion that never ends: v2's spinning indicators are a dot and a determinate
// bar here, so a surface that settles still settles and a reduced-motion
// setting has nothing to ignore.
library;

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../eden_sync_indicator.dart';
import 'eden_field_v3_style.dart';
import 'eden_status_label.dart';

// The keys the v3 views carry, for tests and flows that measure them.
const Key kEdenSyncSurfaceKey = ValueKey<String>('eden-sync-v3-surface');
const Key kEdenSyncRowKey = ValueKey<String>('eden-sync-v3-row');
const Key kEdenSyncRetryKey = ValueKey<String>('eden-sync-v3-retry');
const Key kEdenSyncDismissKey = ValueKey<String>('eden-sync-v3-dismiss');
const Key kEdenSyncRefreshKey = ValueKey<String>('eden-sync-v3-refresh');
const Key kEdenSyncKeepLocalKey = ValueKey<String>('eden-sync-v3-keep-local');
const Key kEdenSyncKeepServerKey = ValueKey<String>('eden-sync-v3-keep-server');
const Key kEdenSyncMergeKey = ValueKey<String>('eden-sync-v3-merge');

// The words v2 already draws.
const String _kRetry = 'Retry';
const String _kDismiss = 'Dismiss';

/// The ring of the circular progress indicator.
const double _kRingSize = 40;
const double _kRingStroke = 4;
const double _kBarHeight = 6;
const double _kIconSize = 20;
const double _kButtonIconSize = 18;

/// The field tone of a sync status. Offline is WAITING (held for something
/// outside the crew's hands: signal), an error and a conflict are URGENT
/// (the one tone that asks for attention); the words and the action say which.
EdenFieldStatus edenSyncStatusTone(EdenSyncStatus status) => switch (status) {
  EdenSyncStatus.online => EdenFieldStatus.done,
  EdenSyncStatus.offline => EdenFieldStatus.waiting,
  EdenSyncStatus.syncing => EdenFieldStatus.inProgress,
  EdenSyncStatus.error => EdenFieldStatus.urgent,
  EdenSyncStatus.conflict => EdenFieldStatus.urgent,
};

/// The field tone of a queued operation: pending is booked and not started.
EdenFieldStatus edenSyncOperationTone(EdenSyncOperationStatus status) =>
    switch (status) {
      EdenSyncOperationStatus.pending => EdenFieldStatus.scheduled,
      EdenSyncOperationStatus.syncing => EdenFieldStatus.inProgress,
      EdenSyncOperationStatus.completed => EdenFieldStatus.done,
      EdenSyncOperationStatus.failed => EdenFieldStatus.urgent,
    };

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

/// The status dot, the same 10px circle as [EdenStatusLabel]'s, carrying that
/// widget's key so one finder measures every dot in the family.
class _SyncDot extends StatelessWidget {
  const _SyncDot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: kEdenStatusDotSize,
    child: DecoratedBox(
      key: EdenStatusLabel.dotKey,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// A bordered surface with a transparent Material inside it, so a row's ink
/// paints above the fill and is clipped to the radius.
class _Surface extends StatelessWidget {
  const _Surface({
    required this.fill,
    required this.border,
    required this.radius,
    required this.child,
  });

  final Color fill;
  final Color border;
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: kEdenSyncSurfaceKey,
    decoration: BoxDecoration(
      color: fill,
      borderRadius: radius,
      border: Border.all(color: border),
    ),
    child: ClipRRect(
      borderRadius: radius,
      child: Material(type: MaterialType.transparency, child: child),
    ),
  );
}

/// A words-only action, 48 tall: the accent AS TEXT, never a gold fill (it is
/// not the screen's main action). Mirrors `EdenUndoRow`'s Undo.
class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.actionKey,
    required this.label,
    required this.onTap,
    required this.tokens,
    required this.fill,
  });

  final Key actionKey;
  final String label;
  final VoidCallback onTap;
  final EdenBrandTokens tokens;

  /// The fill the words sit on, so the ink is rated on it.
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final Color ink = tokens.accentTextOn(fill, Theme.of(context).brightness);
    return Semantics(
      container: true,
      button: true,
      enabled: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: actionKey,
        onTap: onTap,
        overlayColor: edenNeutralOverlay(tokens),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: kEdenPhoneMinTarget,
            minHeight: kEdenPhoneMinTarget,
          ),
          // widthFactor and heightFactor 1 size the Center to its child, so
          // the 48 minimum above is the button's size (see EdenUndoRow).
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: EdenSpacing.space3,
              ),
              child: Text(
                label,
                maxLines: 1,
                style: edenPhoneText(14, FontWeight.w700, ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon-only action, 48 by 48. A null [label] is a button with no
/// accessible name (v2's refresh icon had none either); callers give one.
class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.actionKey,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.tokens,
  });

  final Key actionKey;
  final IconData icon;
  final String? label;
  final VoidCallback onTap;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      key: actionKey,
      onTap: onTap,
      overlayColor: edenNeutralOverlay(tokens),
      child: SizedBox.square(
        dimension: kEdenPhoneMinTarget,
        child: Center(
          child: Icon(icon, size: _kIconSize, color: tokens.textSecondary),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// EdenSyncStatusBar
// ---------------------------------------------------------------------------

/// The v3 body of [EdenSyncStatusBar]: a dot in the status tone and the
/// message, on the elevated surface with a hairline.
///
/// The bar's state (fade, auto-dismiss) stays in `EdenSyncStatusBar`'s State;
/// this only draws. A LIVE REGION, so a change of status is announced the way
/// the v2 banner's colour change was seen.
class EdenSyncStatusBarV3 extends StatelessWidget {
  const EdenSyncStatusBarV3({
    required this.status,
    required this.message,
    this.onRetry,
    this.onDismiss,
    super.key,
  });

  final EdenSyncStatus status;
  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final EdenFieldStatusColors tone = edenFieldStatusColors(
      edenSyncStatusTone(status),
      mode,
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: _Surface(
        fill: t.elevated,
        border: t.border,
        radius: BorderRadius.circular(EdenRadii.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
          child: Row(
            children: <Widget>[
              const SizedBox(width: EdenSpacing.space3),
              _SyncDot(tone.dot),
              const SizedBox(width: EdenSpacing.space3),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: EdenSpacing.space2,
                  ),
                  child: Text(
                    message,
                    style: edenPhoneText(14, FontWeight.w600, t.text),
                  ),
                ),
              ),
              if (onRetry != null)
                _TextAction(
                  actionKey: kEdenSyncRetryKey,
                  label: _kRetry,
                  onTap: onRetry!,
                  tokens: t,
                  fill: t.elevated,
                ),
              if (onDismiss != null)
                _IconAction(
                  actionKey: kEdenSyncDismissKey,
                  icon: Icons.close,
                  label: _kDismiss,
                  onTap: onDismiss!,
                  tokens: t,
                )
              else
                const SizedBox(width: EdenSpacing.space3),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// EdenSyncProgressIndicator
// ---------------------------------------------------------------------------

/// The v3 body of [EdenSyncProgressIndicator]: the in-progress tone on the
/// border colour track, the label in secondary text. One semantics node, the
/// label.
class EdenSyncProgressIndicatorV3 extends StatelessWidget {
  const EdenSyncProgressIndicatorV3({
    required this.progress,
    required this.label,
    required this.linear,
    super.key,
  });

  final double progress;
  final String label;
  final bool linear;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Color bar = edenFieldStatusColors(
      EdenFieldStatus.inProgress,
      Theme.of(context).brightness,
    ).dot;
    final Text words = Text(
      label,
      style: edenPhoneText(
        kEdenStatusTextSize,
        FontWeight.w500,
        t.textSecondary,
      ),
    );
    final Widget body = linear
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: EdenRadii.borderRadiusFull,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: _kBarHeight,
                  backgroundColor: t.border,
                  valueColor: AlwaysStoppedAnimation<Color>(bar),
                ),
              ),
              const SizedBox(height: EdenSpacing.space1),
              words,
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: _kRingSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: _kRingStroke,
                        backgroundColor: t.border,
                        valueColor: AlwaysStoppedAnimation<Color>(bar),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: edenPhoneText(11, FontWeight.w700, t.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: EdenSpacing.space2),
              Flexible(child: words),
            ],
          );
    return Semantics(label: label, excludeSemantics: true, child: body);
  }
}

// ---------------------------------------------------------------------------
// EdenConflictCard
// ---------------------------------------------------------------------------

// The v2 header words of the field comparison.
const String _kField = 'Field';
const String _kLocal = 'Local';
const String _kServer = 'Server';
const String _kKeepLocal = 'Keep Local';
const String _kKeepServer = 'Keep Server';
const String _kMerge = 'Merge';

/// The v3 body of [EdenConflictCard]: a surface card with a hairline (never
/// v2's warning-tinted border and header), an urgent dot beside the title, a
/// ruled comparison, and three 48 buttons. Merge is the card's one main
/// action, so it is the one accent fill; the other two are neutral outlines.
/// The buttons wrap, so 320 wide at 2.0 text scale clips nothing.
class EdenConflictCardV3 extends StatelessWidget {
  const EdenConflictCardV3({
    required this.conflict,
    this.onResolveConflict,
    this.onDismiss,
    super.key,
  });

  final EdenConflictData conflict;
  final void Function(String conflictId, EdenConflictResolution resolution)?
  onResolveConflict;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenFieldStatusColors tone = edenFieldStatusColors(
      EdenFieldStatus.urgent,
      Theme.of(context).brightness,
    );
    final BorderSide hairline = BorderSide(color: t.border);
    return _Surface(
      fill: t.surface,
      border: t.border,
      radius: BorderRadius.circular(EdenRadii.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
            child: Row(
              children: <Widget>[
                const SizedBox(width: EdenSpacing.space3),
                _SyncDot(tone.dot),
                const SizedBox(width: EdenSpacing.space3),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: EdenSpacing.space2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          conflict.title,
                          style: edenPhoneText(15, FontWeight.w700, t.text),
                        ),
                        if (conflict.description != null)
                          Text(
                            conflict.description!,
                            style: edenPhoneText(
                              kEdenStatusTextSize,
                              FontWeight.w500,
                              t.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (onDismiss != null)
                  _IconAction(
                    actionKey: kEdenSyncDismissKey,
                    icon: Icons.close,
                    label: _kDismiss,
                    onTap: onDismiss!,
                    tokens: t,
                  )
                else
                  const SizedBox(width: EdenSpacing.space3),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: t.border),
          Padding(
            padding: const EdgeInsets.all(EdenSpacing.space3),
            child: Table(
              // The field name is as wide as its longest word (so "Status" is
              // never broken to "Statu" over "s") up to a third of the card;
              // the two values share the rest.
              columnWidths: const <int, TableColumnWidth>{
                0: MinColumnWidth(
                  IntrinsicColumnWidth(),
                  FractionColumnWidth(0.34),
                ),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
              },
              border: TableBorder(
                top: hairline,
                bottom: hairline,
                horizontalInside: hairline,
              ),
              children: <TableRow>[
                TableRow(
                  decoration: BoxDecoration(color: t.elevated),
                  children: <Widget>[
                    _headerCell(_kField, t),
                    _headerCell(
                      '$_kLocal${conflict.localTimestamp != null ? ' (${conflict.localTimestamp})' : ''}',
                      t,
                    ),
                    _headerCell(
                      '$_kServer${conflict.serverTimestamp != null ? ' (${conflict.serverTimestamp})' : ''}',
                      t,
                    ),
                  ],
                ),
                for (final EdenConflictField field in conflict.fields)
                  TableRow(
                    children: <Widget>[
                      _cell(field.fieldName, t, FontWeight.w700),
                      _cell(field.localValue, t, FontWeight.w500),
                      _cell(field.serverValue, t, FontWeight.w500),
                    ],
                  ),
              ],
            ),
          ),
          if (onResolveConflict != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                EdenSpacing.space3,
                0,
                EdenSpacing.space3,
                EdenSpacing.space3,
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: EdenSpacing.space2,
                runSpacing: EdenSpacing.space2,
                children: <Widget>[
                  _outlined(
                    t,
                    kEdenSyncKeepLocalKey,
                    _kKeepLocal,
                    Icons.phone_android,
                    EdenConflictResolution.keepLocal,
                  ),
                  _outlined(
                    t,
                    kEdenSyncKeepServerKey,
                    _kKeepServer,
                    Icons.cloud_outlined,
                    EdenConflictResolution.keepServer,
                  ),
                  _merge(t),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _headerCell(String text, EdenBrandTokens t) => Padding(
    padding: const EdgeInsets.all(EdenSpacing.space2),
    child: Text(
      text,
      style: edenPhoneText(12, FontWeight.w700, t.textSecondary),
    ),
  );

  Widget _cell(String text, EdenBrandTokens t, FontWeight weight) => Padding(
    padding: const EdgeInsets.all(EdenSpacing.space2),
    child: Text(
      text,
      style: edenPhoneText(kEdenStatusTextSize, weight, t.text),
    ),
  );

  RoundedRectangleBorder get _shape => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(kEdenControlRadius),
  );

  Widget _outlined(
    EdenBrandTokens t,
    Key key,
    String label,
    IconData icon,
    EdenConflictResolution resolution,
  ) => OutlinedButton.icon(
    key: key,
    onPressed: () => onResolveConflict?.call(conflict.id, resolution),
    icon: Icon(icon, size: _kButtonIconSize),
    label: Text(label, style: edenPhoneText(14, FontWeight.w600, t.text)),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, kEdenPhoneMinTarget),
      padding: const EdgeInsets.symmetric(horizontal: EdenSpacing.space3),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: t.text,
      side: BorderSide(color: t.border),
      shape: _shape,
    ).copyWith(overlayColor: edenNeutralOverlay(t)),
  );

  Widget _merge(EdenBrandTokens t) => FilledButton.icon(
    key: kEdenSyncMergeKey,
    onPressed: () =>
        onResolveConflict?.call(conflict.id, EdenConflictResolution.merge),
    icon: const Icon(Icons.merge_type, size: _kButtonIconSize),
    label: Text(_kMerge, style: edenPhoneText(14, FontWeight.w700, t.onAccent)),
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, kEdenPhoneMinTarget),
      padding: const EdgeInsets.symmetric(horizontal: EdenSpacing.space3),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: t.accent,
      foregroundColor: t.onAccent,
      shape: _shape,
    ).copyWith(overlayColor: edenNeutralOverlay(t)),
  );
}

// ---------------------------------------------------------------------------
// EdenOfflineBadge
// ---------------------------------------------------------------------------

/// The v3 body of [EdenOfflineBadge]: an [EdenStatusLabel] (done when the item
/// is available offline, waiting when it is not) on an elevated pill. Not a
/// control, so it is not held to the target floor.
class EdenOfflineBadgeV3 extends StatelessWidget {
  const EdenOfflineBadgeV3({
    required this.label,
    required this.available,
    super.key,
  });

  final String label;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return DecoratedBox(
      key: kEdenSyncSurfaceKey,
      decoration: BoxDecoration(
        color: t.elevated,
        borderRadius: EdenRadii.borderRadiusFull,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: EdenSpacing.space3,
          vertical: EdenSpacing.space1,
        ),
        child: EdenStatusLabel(
          status: available ? EdenFieldStatus.done : EdenFieldStatus.waiting,
          label: label,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// EdenSyncQueue
// ---------------------------------------------------------------------------

/// The v3 body of [EdenSyncQueue]: a dot per operation in its tone, hairlines
/// between rows, each row at least 48 tall.
class EdenSyncQueueV3 extends StatelessWidget {
  const EdenSyncQueueV3({required this.operations, this.onRetry, super.key});

  final List<EdenSyncOperation> operations;
  final ValueChanged<String>? onRetry;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    if (operations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(EdenSpacing.space4),
        child: Center(
          child: Text(
            'No pending operations',
            style: edenPhoneText(
              kEdenStatusTextSize,
              FontWeight.w500,
              t.textSecondary,
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < operations.length; i++) ...<Widget>[
          _QueueRow(
            operation: operations[i],
            onRetry: onRetry == null ? null : () => onRetry!(operations[i].id),
          ),
          if (i < operations.length - 1)
            Divider(height: 1, thickness: 1, color: t.border),
        ],
      ],
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.operation, required this.onRetry});

  final EdenSyncOperation operation;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenFieldStatusColors tone = edenFieldStatusColors(
      edenSyncOperationTone(operation.status),
      Theme.of(context).brightness,
    );
    return Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        key: kEdenSyncRowKey,
        constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
        child: Row(
          children: <Widget>[
            const SizedBox(width: EdenSpacing.space3),
            _SyncDot(tone.dot),
            const SizedBox(width: EdenSpacing.space3),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: EdenSpacing.space2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      operation.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: edenPhoneText(14, FontWeight.w600, t.text),
                    ),
                    if (operation.errorMessage != null)
                      Text(
                        operation.errorMessage!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: edenPhoneText(
                          kEdenStatusTextSize,
                          FontWeight.w500,
                          t.dangerText,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (operation.status == EdenSyncOperationStatus.failed &&
                onRetry != null)
              _IconAction(
                actionKey: kEdenSyncRetryKey,
                icon: Icons.refresh,
                label: '$_kRetry ${operation.label}',
                onTap: onRetry!,
                tokens: t,
              )
            else
              const SizedBox(width: EdenSpacing.space3),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// EdenStaleDataWarning
// ---------------------------------------------------------------------------

/// The v3 body of [EdenStaleDataWarning]: the waiting dot (the data is old, not
/// broken) and the v2 words on the elevated surface; refresh and dismiss are
/// 48 targets.
class EdenStaleDataWarningV3 extends StatelessWidget {
  const EdenStaleDataWarningV3({
    this.lastSyncTime,
    this.onRefresh,
    this.onDismiss,
    this.refreshLabel,
    super.key,
  });

  final String? lastSyncTime;
  final VoidCallback? onRefresh;
  final VoidCallback? onDismiss;
  final String? refreshLabel;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenFieldStatusColors tone = edenFieldStatusColors(
      EdenFieldStatus.waiting,
      Theme.of(context).brightness,
    );
    return _Surface(
      fill: t.elevated,
      border: t.border,
      radius: BorderRadius.circular(EdenRadii.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
        child: Row(
          children: <Widget>[
            const SizedBox(width: EdenSpacing.space3),
            _SyncDot(tone.dot),
            const SizedBox(width: EdenSpacing.space3),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: EdenSpacing.space2,
                ),
                child: Text(
                  lastSyncTime != null
                      ? 'Data may be stale. Last synced $lastSyncTime.'
                      : 'Data may be stale.',
                  style: edenPhoneText(14, FontWeight.w600, t.text),
                ),
              ),
            ),
            if (onRefresh != null)
              _IconAction(
                actionKey: kEdenSyncRefreshKey,
                icon: Icons.refresh,
                label: refreshLabel,
                onTap: onRefresh!,
                tokens: t,
              ),
            if (onDismiss != null)
              _IconAction(
                actionKey: kEdenSyncDismissKey,
                icon: Icons.close,
                label: _kDismiss,
                onTap: onDismiss!,
                tokens: t,
              )
            else
              const SizedBox(width: EdenSpacing.space3),
          ],
        ),
      ),
    );
  }
}
