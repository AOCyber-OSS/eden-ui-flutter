// The `list/availability-slots` data-display component.
//
// SHAPE: `lib/src/widgets/eden_data_display/agent_intent_data.dart`, which
// names the eden-biz recording every field was transcribed from (09).

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_selection.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'agent_intent_data.dart';
import 'eden_appointment_list.dart';
import 'eden_scroll_when_bounded.dart';

/// Called when the user fires an [EdenIntentAction] against one slot.
///
/// BOTH HALVES ARE NEEDED AND THE PAYLOAD ONLY CARRIES ONE. `intent.actions`
/// is COMPONENT-level — one `book` for the whole day, with no per-slot
/// binding — so the slot the user pressed is the other half of the invocation
/// and it comes from here. The caller invokes `action.toolId` with
/// `slot.startAt`.
typedef EdenAvailabilitySlotActionCallback = void Function(
  EdenIntentAction action,
  EdenAvailabilitySlot slot,
);

/// Renders a `list/availability-slots` intent: the bookable times of one day.
///
/// ```
/// ┌─────────────────────────────────────────┐
/// │ Mon 7 Jan · UTC                         │
/// │ [09:00 – 09:30] [09:30 – 10:00] [10:00 …│
/// │ [13:00 – 13:30] …                       │  a lunch gap stays a gap
/// └─────────────────────────────────────────┘
/// ```
///
/// AFFORDANCES ARE GRANTED BY THE PAYLOAD. A slot is a button only when
/// [actions] carries `book` AND [onAction] is set. An empty [actions] list
/// renders slots nobody can press, which is the correct rendering of an
/// intent that granted nothing and not a degraded one. An id this component
/// has no meaning for is inert. Pressing a slot reports it; it does not book
/// anything. What `book` does, and whether it first asks, is the caller's.
///
/// THE RENDERER NEVER FETCHES, and DUAL USE holds: typed Dart data, not the
/// envelope.
///
/// EMPTY IS A REAL ANSWER, AND MUST BE STATED. "Returns an empty list when
/// the company has no availability that day": `slots: []` is the tool saying
/// nothing is bookable, and a card that drew nothing would be
/// indistinguishable from one that failed to draw. [emptyText] is the
/// caller's words for it, REQUIRED, so there is no path to a blank panel. The
/// day and timezone the payload echoes back are drawn either way: they are
/// what makes an empty list a statement about a day.
///
/// SELECTION IS THE CALLER'S, not this widget's. [selectedStartAt] draws the
/// neutral selected fill (`edenNeutralSelectedFill`, never the gold) on the
/// slot starting then, and announces it as selected. The widget holds no
/// state: a caller that wants "pick one, then confirm" keeps the pick and
/// passes it back, so the card never decides on its own that anything was
/// chosen.
///
/// NO STRING LIVES HERE. The words are the payload's (the timezone), the
/// formatters' (the day and the clock times, shared with `list/appointments`)
/// and the caller's ([emptyText]).
class EdenAvailabilitySlots extends StatelessWidget {
  const EdenAvailabilitySlots({
    super.key,
    required this.data,
    required this.emptyText,
    this.actions = const <EdenIntentAction>[],
    this.onAction,
    this.selectedStartAt,
  });

  /// The `component_id` this widget renders.
  static const String componentId = 'list/availability-slots';

  /// The payload's `intent.data`.
  final EdenAvailabilitySlotsData data;

  /// What an empty day says, in the caller's words. REQUIRED: see the class
  /// doc.
  final String emptyText;

  /// The payload's `intent.actions`, verbatim. A GRANT list.
  final List<EdenIntentAction> actions;

  /// Fired with the action AND the slot pressed. Null renders slots nobody
  /// can press: an enabled control that calls nothing is a lie the user only
  /// discovers by pressing it.
  final EdenAvailabilitySlotActionCallback? onAction;

  /// The start of the slot the caller has picked, or null for none. A time
  /// matching no slot selects nothing.
  final DateTime? selectedStartAt;

  EdenIntentAction? get _book {
    if (onAction == null) return null;
    for (final EdenIntentAction action in actions) {
      if (action.id == kEdenAvailabilityBookActionId) return action;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenIntentAction? book = _book;

    return Container(
      key: const ValueKey<String>('eden-availability-slots'),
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
            // The timezone is the PAYLOAD'S string, drawn as sent: the slots'
            // clock times are in it, and it is what a reader needs to know
            // whether 09:00 is theirs.
            Text(
              '${edenFormatDay(data.date)} · ${data.timezone}',
              style: edenPhoneText(16, FontWeight.w700, t.text),
            ),
            const SizedBox(height: EdenSpacing.space3),
            if (data.slots.isEmpty)
              Text(
                emptyText,
                key: const ValueKey<String>('eden-availability-slots-empty'),
                style: edenPhoneText(14, FontWeight.w400, t.textSecondary),
              )
            else
              Wrap(
                spacing: EdenSpacing.space2,
                runSpacing: EdenSpacing.space2,
                children: <Widget>[
                  for (int i = 0; i < data.slots.length; i++)
                    _SlotChip(
                      index: i,
                      slot: data.slots[i],
                      tokens: t,
                      selected:
                          selectedStartAt != null &&
                          data.slots[i].startAt == selectedStartAt,
                      onTap: book == null
                          ? null
                          : () => onAction!(book, data.slots[i]),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One slot: `09:00 – 09:30`.
///
/// A read-only slot and a tappable one are the SAME SIZE and sit in the same
/// place, so granting `book` does not move the board; only a border and the
/// press behaviour differ. A selected slot is never heavier, for the same
/// reason: bold text is wider, and a selection that reflowed the row would
/// move the thing the user is aiming at.
class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.index,
    required this.slot,
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final EdenAvailabilitySlot slot;
  final EdenBrandTokens tokens;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String text =
        '${edenFormatClock(slot.startAt)} – ${edenFormatClock(slot.endAt)}';
    final bool tappable = onTap != null;
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(EdenRadii.md),
      side: selected
          ? BorderSide(color: tokens.textSecondary)
          : tappable
          ? BorderSide(color: tokens.border)
          : BorderSide.none,
    );
    final Widget content = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: kEdenPhoneMinTarget,
        minHeight: kEdenPhoneMinTarget,
      ),
      child: Center(
        // Sized to the child: a bare Center fills a bounded parent, so the
        // chip would be as tall as the screen and pass "at least 48".
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: EdenSpacing.space3),
          child: Text(
            text,
            maxLines: 1,
            style: edenPhoneText(14, FontWeight.w600, tokens.text),
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      button: tappable,
      // A bool on a tappable slot (so "not selected" is announced), nothing
      // on a read-only one that is not selected.
      selected: tappable ? selected : (selected ? true : null),
      label: text,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        key: ValueKey<String>('eden-slot-$index'),
        color: selected
            ? edenNeutralSelectedFill(tokens)
            : tappable
            ? Colors.transparent
            : tokens.elevated,
        shape: shape,
        child: tappable
            ? InkWell(
                onTap: onTap,
                customBorder: shape,
                overlayColor: edenNeutralOverlay(tokens),
                child: content,
              )
            : content,
      ),
    );
  }
}
