// The `summary/scheduling` data-display component.
//
// SHAPE: `lib/src/widgets/eden_data_display/agent_intent_data.dart`, which
// names the eden-biz recording every field was transcribed from (10).

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'agent_intent_data.dart';
import 'eden_scroll_when_bounded.dart';
import 'eden_service_list.dart';

/// The caller's words for the five figures of a `summary/scheduling` payload.
///
/// NO STRING LIVES IN THE WIDGET, the rule the v3 parts keep: the same
/// summary ships in every language an app does, and this package never
/// decides what "upcoming" is called. Required even for a read-only summary.
@immutable
class EdenSchedulingSummaryLabels {
  const EdenSchedulingSummaryLabels({
    required this.total,
    required this.upcoming,
    required this.completed,
    required this.cancelled,
    required this.revenue,
  });

  /// Caption of `total_appointments`.
  final String total;

  /// Caption of `upcoming_count`. The tile that is a control when
  /// `view_upcoming` is granted.
  final String upcoming;

  /// Caption of `completed_count`.
  final String completed;

  /// Caption of `cancelled_count`.
  final String cancelled;

  /// Caption of `total_revenue_cents`.
  final String revenue;
}

/// Called when the user fires an [EdenIntentAction] on the summary.
///
/// ONLY THE ACTION IS HANDED BACK, because it is the whole invocation:
/// `view_upcoming` binds to `list_upcoming_appointments`, which the tool
/// takes no identity for. The caller invokes `action.toolId`.
typedef EdenSchedulingSummaryActionCallback = void Function(
  EdenIntentAction action,
);

/// The width at which the five tiles share ONE row instead of two columns.
const double kEdenSchedulingSummaryWideBreakpoint = 640;

/// Renders a `summary/scheduling` intent: how the book is looking, as five
/// aggregate figures.
///
/// ```
/// ┌─────────────────────────────────────────┐
/// │ 62          61 ›        1       0       USD 50.00 │
/// │ Total       Upcoming   Completed Cancelled Revenue│
/// └─────────────────────────────────────────┘
/// ```
///
/// AFFORDANCES ARE GRANTED BY THE PAYLOAD. The upcoming tile is a button only
/// when [actions] carries `view_upcoming` AND [onAction] is set; the other
/// four tiles are never controls. An empty [actions] list is a read-only
/// summary, correct and not degraded; an id this component has no meaning for
/// is inert.
///
/// THE RENDERER NEVER FETCHES, and DUAL USE holds: typed Dart data, not the
/// envelope.
///
/// THE FIGURES ARE DRAWN AS SENT. `total_appointments` is "all appointments on
/// record", and the other counts are by status, so they are not parts of it:
/// fixture 10 happens to add up (62 = 1 + 0 + 61) and a payload with another
/// status in the book will not. A tile that recomputed any of them would be
/// the renderer inventing a number. Zero is a figure and is painted: an empty
/// book is `0` and `USD 0.00`, never a blank panel.
///
/// ## Why [currencyCode] is required and undefaulted
///
/// `total_revenue_cents` is "the sum of the list price of completed
/// appointments" and carries no currency, because the list price comes from
/// `appointment_types`, which has none (eden-biz#860). The caller states it;
/// there is no path that silently assumes USD. Rendered verbatim as a code and
/// never a bare symbol, exactly as [EdenServiceList] does.
///
/// NO STRING LIVES HERE. The words are the payload's (the figures) and the
/// caller's ([labels]).
class EdenSchedulingSummary extends StatelessWidget {
  const EdenSchedulingSummary({
    super.key,
    required this.data,
    required this.labels,
    required this.currencyCode,
    this.actions = const <EdenIntentAction>[],
    this.onAction,
  });

  /// The `component_id` this widget renders.
  static const String componentId = 'summary/scheduling';

  /// The payload's `intent.data`.
  final EdenSchedulingSummaryData data;

  /// The caller's captions. See [EdenSchedulingSummaryLabels].
  final EdenSchedulingSummaryLabels labels;

  /// The ISO 4217 code the revenue is denominated in.
  ///
  /// REQUIRED AND UNDEFAULTED, rendered verbatim, not normalised: eden-biz
  /// stores `'USD'` on ten tables and `'usd'` on `payment_intents`, and
  /// upper-casing here would hide that split behind a renderer that always
  /// looks right.
  final String currencyCode;

  /// The payload's `intent.actions`, verbatim. A GRANT list.
  final List<EdenIntentAction> actions;

  /// Fired when the granted control is pressed. Null renders no control: an
  /// enabled control that calls nothing is a lie the user only discovers by
  /// pressing it.
  final EdenSchedulingSummaryActionCallback? onAction;

  EdenIntentAction? get _viewUpcoming {
    if (onAction == null) return null;
    for (final EdenIntentAction action in actions) {
      if (action.id == kEdenSchedulingViewUpcomingActionId) return action;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenIntentAction? viewUpcoming = _viewUpcoming;

    return Container(
      key: const ValueKey<String>('eden-scheduling-summary'),
      padding: const EdgeInsets.all(EdenSpacing.space4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(EdenRadii.lg),
        border: Border.all(color: t.border),
      ),
      child: EdenScrollWhenBounded(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // Five across on a wide surface, two columns on a phone. Each tile
            // is handed its width, so a long figure wraps inside its own tile
            // instead of shoving a neighbour off the row. Floored, so two
            // tiles and their gap can never sum a hair past the row.
            final int columns =
                constraints.maxWidth >= kEdenSchedulingSummaryWideBreakpoint
                ? 5
                : 2;
            final double width =
                ((constraints.maxWidth - (columns - 1) * EdenSpacing.space3) /
                        columns)
                    .floorToDouble();
            return Wrap(
              spacing: EdenSpacing.space3,
              runSpacing: EdenSpacing.space3,
              children: <Widget>[
                _Tile(
                  width: width,
                  tokens: t,
                  id: 'total',
                  caption: labels.total,
                  value: '${data.totalAppointments}',
                ),
                _Tile(
                  width: width,
                  tokens: t,
                  id: 'upcoming',
                  caption: labels.upcoming,
                  value: '${data.upcomingCount}',
                  onTap: viewUpcoming == null
                      ? null
                      : () => onAction!(viewUpcoming),
                ),
                _Tile(
                  width: width,
                  tokens: t,
                  id: 'completed',
                  caption: labels.completed,
                  value: '${data.completedCount}',
                ),
                _Tile(
                  width: width,
                  tokens: t,
                  id: 'cancelled',
                  caption: labels.cancelled,
                  value: '${data.cancelledCount}',
                ),
                _Tile(
                  width: width,
                  tokens: t,
                  id: 'revenue',
                  caption: labels.revenue,
                  value:
                      '$currencyCode '
                      '${edenFormatMinorUnits(data.totalRevenueCents)}',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One figure: the value over its caption. A control only when [onTap] is
/// set.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.width,
    required this.tokens,
    required this.id,
    required this.caption,
    required this.value,
    this.onTap,
  });

  final double width;
  final EdenBrandTokens tokens;
  final String id;
  final String caption;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(EdenRadii.md),
    );
    final Widget content = Padding(
      padding: const EdgeInsets.all(EdenSpacing.space3),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  value,
                  key: ValueKey<String>('eden-scheduling-summary-$id'),
                  style: edenPhoneText(22, FontWeight.w700, tokens.text),
                ),
                const SizedBox(height: EdenSpacing.space1),
                Text(
                  caption,
                  style: edenPhoneText(
                    13,
                    FontWeight.w500,
                    tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // A direction cue, the same one `list/services` draws on a
          // pressable row. Not a word, and not the gold.
          if (onTap != null)
            Icon(Icons.chevron_right, size: 20, color: tokens.textSecondary),
        ],
      ),
    );

    final Widget tile = Material(
      key: ValueKey<String>('eden-scheduling-summary-tile-$id'),
      color: tokens.elevated,
      shape: shape,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              customBorder: shape,
              overlayColor: edenNeutralOverlay(tokens),
              child: content,
            ),
    );

    return SizedBox(
      width: width,
      child: onTap == null
          ? tile
          : Semantics(
              container: true,
              button: true,
              label: '$caption $value',
              excludeSemantics: true,
              onTap: onTap,
              child: tile,
            ),
    );
  }
}
