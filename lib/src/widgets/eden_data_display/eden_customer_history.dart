// The `detail/customer-history` data-display component.
//
// SHAPE: `lib/src/widgets/eden_data_display/agent_intent_data.dart`, which
// names the eden-biz recording (13) and the tool source every field was
// transcribed from.

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'agent_intent_data.dart';
import 'eden_appointment_list.dart';
import 'eden_intent_button.dart';
import 'eden_scroll_when_bounded.dart';
import 'eden_service_list.dart';

/// The caller's words for everything `detail/customer-history` says.
///
/// NO STRING LIVES IN THE WIDGET, the rule the v3 parts keep: the same card
/// ships in every language an app does, and this package never decides what
/// "last seen" is called. Required even for a read-only card.
@immutable
class EdenCustomerHistoryLabels {
  const EdenCustomerHistoryLabels({
    required this.purchases,
    required this.lifetimeValue,
    required this.openDeals,
    required this.openDealValue,
    required this.lastSeen,
    required this.recent,
    required this.recentEmpty,
    required this.recentTruncated,
    required this.addNote,
  });

  /// Caption of `purchase_count`.
  final String purchases;

  /// Caption of `lifetime_value_cents`.
  final String lifetimeValue;

  /// Caption of `open_deal_count`.
  final String openDeals;

  /// Caption of `open_deal_value_cents`.
  final String openDealValue;

  /// Caption of `last_seen_at`. Drawn only when the payload carries one.
  final String lastSeen;

  /// Heading of the `recent` rows.
  final String recent;

  /// What an empty `recent` says. PAINTED TEXT: a history that renders
  /// nothing is indistinguishable from one that failed to render.
  final String recentEmpty;

  /// What `recent_truncated` says. Drawn only when the payload says older
  /// activity was left out.
  final String recentTruncated;

  /// The `add_note` control's words.
  final String addNote;
}

/// Called when the user fires an [EdenIntentAction] on this card.
///
/// ONLY THE ACTION IS HANDED BACK, and that is the payload's own limit: the
/// `get_customer_history` output carries no customer id (the caller supplied
/// it, and eden-biz cuts echoing it back), so the other half of the call,
/// which customer, is the caller's to know. The caller invokes
/// `action.toolId` with the id it asked about.
typedef EdenCustomerHistoryActionCallback = void Function(
  EdenIntentAction action,
);

/// Renders a `detail/customer-history` intent: what one customer has bought,
/// when they were last in, what is open on them, and their newest activity.
///
/// ```
/// ┌─────────────────────────────────────────┐
/// │ Purchases   Lifetime value              │
/// │ 3           USD 1245.00                 │
/// │ Open deals  Open deal value   Last seen │
/// │ 2           USD 50.00         Fri 11 Jan│
/// │ ───────────────────────────────────────  │
/// │ Recent activity                         │
/// │ ☎ call  Fri 11 Jan · 22:00              │
/// │   the summary, in full                  │
/// │ [Add note]                              │  only if the payload granted it
/// └─────────────────────────────────────────┘
/// ```
///
/// AFFORDANCES ARE GRANTED BY THE PAYLOAD. The control exists only when
/// [actions] carries `add_note` AND [onAction] is set. An empty [actions]
/// list is a read-only card, correct and not degraded; an id this component
/// has no meaning for is inert.
///
/// THE RENDERER NEVER FETCHES, and DUAL USE holds: typed Dart data, not the
/// envelope.
///
/// EMPTY IS A REAL ANSWER, AND REFUSAL IS A DIFFERENT ONE. Fixture 13 is a
/// customer with nothing on record: every figure `0`, `recent: []`. That is
/// painted as numbers and the caller's [EdenCustomerHistoryLabels.recentEmpty].
/// A customer who is not the caller's (fixture 14) is not this card at all:
/// the tool answers with a refusal, deliberately an error and not an empty
/// answer, because "no history" and "not yours" must never look alike. That
/// payload is [EdenRefusal]'s. This widget has no refusal state and takes no
/// `isError`.
///
/// ## Why [currencyCode] is required and undefaulted
///
/// `lifetime_value_cents` and `open_deal_value_cents` carry no currency, for
/// the reason `list/services`' price does not (eden-biz#860). The caller
/// states it; there is no path that silently assumes USD. Rendered verbatim
/// as a code and never a bare symbol, exactly as [EdenServiceList] does.
///
/// ## What the payload does not carry
///
/// No customer id and no name: `name` was cut at measurement to hold the
/// tool's byte budget. The card therefore cannot say whose history it is, and
/// invents no title.
///
/// UNTRUSTED TEXT. Every `summary` is tenant-authored, the product's
/// highest-risk prompt-injection carrier. It is drawn WHOLE as plain text:
/// no spans, no link, no recogniser. `kind` is server-authored and drawn as
/// sent.
class EdenCustomerHistory extends StatelessWidget {
  const EdenCustomerHistory({
    super.key,
    required this.data,
    required this.labels,
    required this.currencyCode,
    this.actions = const <EdenIntentAction>[],
    this.onAction,
  });

  /// The `component_id` this widget renders.
  static const String componentId = 'detail/customer-history';

  /// The payload's `intent.data`.
  final EdenCustomerHistoryData data;

  /// The caller's words. See [EdenCustomerHistoryLabels].
  final EdenCustomerHistoryLabels labels;

  /// The ISO 4217 code both money figures are denominated in.
  ///
  /// REQUIRED AND UNDEFAULTED, rendered verbatim, not normalised: eden-biz
  /// stores `'USD'` on ten tables and `'usd'` on `payment_intents`, and
  /// upper-casing here would hide that split behind a renderer that always
  /// looks right.
  final String currencyCode;

  /// The payload's `intent.actions`, verbatim. A GRANT list.
  final List<EdenIntentAction> actions;

  /// Fired when a granted control is pressed. Null renders no control.
  final EdenCustomerHistoryActionCallback? onAction;

  EdenIntentAction? get _addNote {
    if (onAction == null) return null;
    for (final EdenIntentAction action in actions) {
      if (action.id == kEdenCustomerHistoryAddNoteActionId) return action;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenIntentAction? addNote = _addNote;
    final DateTime? lastSeen = data.lastSeenAt;

    return Container(
      key: const ValueKey<String>('eden-customer-history'),
      padding: const EdgeInsets.all(EdenSpacing.space4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(EdenRadii.lg),
        border: Border.all(color: t.border),
      ),
      child: EdenScrollWhenBounded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                // Two columns on a phone, four on a wide surface. Each stat is
                // handed its width, so a long figure wraps inside its own
                // column instead of shoving a neighbour off the row.
                final int columns =
                    constraints.maxWidth >= _kWideStatsBreakpoint ? 4 : 2;
                final double width =
                    (constraints.maxWidth -
                        (columns - 1) * EdenSpacing.space4) /
                    columns;
                return Wrap(
                  spacing: EdenSpacing.space4,
                  runSpacing: EdenSpacing.space3,
                  children: <Widget>[
                    _Stat(
                      width: width,
                      tokens: t,
                      valueKey: 'purchases',
                      caption: labels.purchases,
                      value: '${data.purchaseCount}',
                    ),
                    _Stat(
                      width: width,
                      tokens: t,
                      valueKey: 'lifetime-value',
                      caption: labels.lifetimeValue,
                      value: _money(data.lifetimeValueCents),
                    ),
                    _Stat(
                      width: width,
                      tokens: t,
                      valueKey: 'open-deals',
                      caption: labels.openDeals,
                      value: '${data.openDealCount}',
                    ),
                    _Stat(
                      width: width,
                      tokens: t,
                      valueKey: 'open-deal-value',
                      caption: labels.openDealValue,
                      value: _money(data.openDealValueCents),
                    ),
                    // OMITTED, not zeroed, when the customer has no timeline:
                    // an absent field is honest, a zero time renders as 1970.
                    if (lastSeen != null)
                      _Stat(
                        width: width,
                        tokens: t,
                        valueKey: 'last-seen',
                        caption: labels.lastSeen,
                        value: edenFormatDay(lastSeen),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: EdenSpacing.space4),
            Divider(height: 1, thickness: 1, color: t.border),
            const SizedBox(height: EdenSpacing.space3),
            Text(
              labels.recent,
              style: edenPhoneText(13, FontWeight.w700, t.textSecondary),
            ),
            const SizedBox(height: EdenSpacing.space2),
            if (data.recent.isEmpty)
              Text(
                labels.recentEmpty,
                key: const ValueKey<String>('eden-customer-history-empty'),
                style: edenPhoneText(14, FontWeight.w400, t.textSecondary),
              )
            else
              for (int i = 0; i < data.recent.length; i++) ...<Widget>[
                if (i > 0) Divider(height: 1, thickness: 1, color: t.border),
                _RecentRow(index: i, item: data.recent[i], tokens: t),
              ],
            if (data.recentTruncated) ...<Widget>[
              const SizedBox(height: EdenSpacing.space2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.filter_list_outlined,
                    size: 16,
                    color: t.textSecondary,
                  ),
                  const SizedBox(width: EdenSpacing.space2),
                  Expanded(
                    child: Text(
                      labels.recentTruncated,
                      style: edenPhoneText(
                        13,
                        FontWeight.w400,
                        t.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (addNote != null) ...<Widget>[
              const SizedBox(height: EdenSpacing.space4),
              EdenIntentButton(
                key: const ValueKey<String>(
                  'eden-customer-history-action-add_note',
                ),
                words: labels.addNote,
                tokens: t,
                onPressed: () => onAction!(addNote),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _money(int cents) => '$currencyCode ${edenFormatMinorUnits(cents)}';
}

/// The width at which the four figures sit in one row instead of two.
const double _kWideStatsBreakpoint = 560;

/// One figure: the value over its caption.
class _Stat extends StatelessWidget {
  const _Stat({
    required this.width,
    required this.tokens,
    required this.valueKey,
    required this.caption,
    required this.value,
  });

  final double width;
  final EdenBrandTokens tokens;
  final String valueKey;
  final String caption;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            value,
            key: ValueKey<String>('eden-customer-history-$valueKey'),
            style: edenPhoneText(20, FontWeight.w700, tokens.text),
          ),
          const SizedBox(height: EdenSpacing.space1),
          Text(
            caption,
            style: edenPhoneText(13, FontWeight.w500, tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// One `recent` row: a glyph, the kind and when, then the summary in full.
class _RecentRow extends StatelessWidget {
  const _RecentRow({
    required this.index,
    required this.item,
    required this.tokens,
  });

  final int index;
  final EdenCustomerHistoryItem item;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final String? summary = item.summary;
    final bool hasSummary = summary != null && summary.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: EdenSpacing.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(_glyphFor(item.kind), size: 20, color: tokens.textSecondary),
          const SizedBox(width: EdenSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Wrap(
                  spacing: EdenSpacing.space2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    // SERVER-AUTHORED, drawn as sent: the tool's own word,
                    // never a mapped label.
                    Text(
                      item.kind,
                      style: edenPhoneText(13, FontWeight.w700, tokens.text),
                    ),
                    Text(
                      '${edenFormatDay(item.occurredAt)} · '
                      '${edenFormatClock(item.occurredAt)}',
                      style: edenPhoneText(
                        13,
                        FontWeight.w400,
                        tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (hasSummary) ...<Widget>[
                  const SizedBox(height: EdenSpacing.space1),
                  Text(
                    // WHOLE and plain: no maxLines, no spans. A summary the
                    // TOOL cut at its cap ends in an ellipsis rather than
                    // passing as complete.
                    item.summaryTruncated ? '$summary…' : summary,
                    key: ValueKey<String>(
                      'eden-customer-history-summary-$index',
                    ),
                    style: edenPhoneText(
                      14,
                      FontWeight.w400,
                      tokens.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The glyph for a `kind`. The five the tool can emit each get their own; a
/// sixth the package has never seen gets the generic one and still renders as
/// its own word.
IconData _glyphFor(String kind) => switch (kind) {
  'call' => Icons.call_outlined,
  'email' => Icons.mail_outline,
  'sms' => Icons.sms_outlined,
  'task' => Icons.task_alt_outlined,
  'activity' => Icons.event_note_outlined,
  _ => Icons.history,
};
