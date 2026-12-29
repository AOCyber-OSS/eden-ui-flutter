// The `detail/appointment` data-display component.
//
// SHAPE: `lib/src/widgets/eden_data_display/agent_intent_data.dart`, which
// names the eden-biz recording every field was transcribed from (07).

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_field_v3/eden_status_label.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import 'agent_intent_data.dart';
import 'eden_appointment_list.dart';

/// The caller's words for the two controls a `detail/appointment` payload can
/// grant.
///
/// NO STRING LIVES IN THE WIDGET, the rule the v3 parts keep: the same card
/// ships in every language an app does, and this package never decides what
/// "cancel" is called. Required even for a read-only card, so a caller cannot
/// forget them on the day an action is first granted.
@immutable
class EdenAppointmentDetailLabels {
  const EdenAppointmentDetailLabels({
    required this.reschedule,
    required this.cancel,
  });

  /// The `reschedule` control's words.
  final String reschedule;

  /// The `cancel` control's words.
  final String cancel;
}

/// Called when the user fires an [EdenIntentAction] against the appointment.
///
/// BOTH HALVES OF THE INVOCATION ARE HANDED BACK. The action is the payload's
/// (`action.toolId` is what the agent calls, untouched), and the appointment
/// is the row the call is made against (`appointment.id`).
typedef EdenAppointmentDetailActionCallback = void Function(
  EdenIntentAction action,
  EdenAppointmentDetailData appointment,
);

/// Renders a `detail/appointment` intent: one appointment, whole.
///
/// ```
/// ┌─────────────────────────────────────────┐
/// │ Fri 11 Jan                    ● confirmed │
/// │ 22:00 – 22:30                           │
/// │ ▤ notes, in full                        │
/// │ [Reschedule] [Cancel]                   │  only what the payload granted
/// └─────────────────────────────────────────┘
/// ```
///
/// AFFORDANCES ARE GRANTED BY THE PAYLOAD. A control exists only when
/// [actions] carries its id (`reschedule`, `cancel`) AND [onAction] is set.
/// An empty [actions] list renders a read-only card, which is the correct
/// rendering of an intent that granted nothing and not a degraded one. An id
/// this component has no meaning for is inert.
///
/// THE RENDERER NEVER FETCHES. Everything drawn comes from [data] and
/// [labels]. No repository, no provider, no future.
///
/// DUAL USE. Typed Dart data, not the intent envelope: a purpose-built
/// companion experience composes it directly, and the agent path differs only
/// in who builds [EdenAppointmentDetailData].
///
/// THE PAYLOAD SAYS LESS THAN A LIST ROW DOES. No client, service or staff
/// name — see [EdenAppointmentDetailData]. The card therefore leads with the
/// day, which is the first thing the payload can say, and does not invent a
/// title.
///
/// NO STRING LIVES HERE. The words are the payload's (the status, the notes),
/// the formatters' (the day and clock, shared with `list/appointments`) and
/// the caller's ([labels]).
///
/// LOOK. v3 brand tokens through `context.edenBrandTokens`: the surface card,
/// the brand ink, a neutral outlined control. Never a gold fill — neither
/// reschedule nor cancel is the screen's main action. The status is
/// [EdenStatusLabel], a dot plus the payload's word.
///
/// THE NOTES ARE UNTRUSTED TEXT, drawn whole as plain text: no spans, no
/// recogniser, no link. See [EdenAppointmentDetailData.notes].
class EdenAppointmentDetail extends StatelessWidget {
  const EdenAppointmentDetail({
    super.key,
    required this.data,
    required this.labels,
    this.actions = const <EdenIntentAction>[],
    this.onAction,
  });

  /// The `component_id` this widget renders.
  static const String componentId = 'detail/appointment';

  /// The payload's `intent.data`.
  final EdenAppointmentDetailData data;

  /// The caller's words for the controls. See
  /// [EdenAppointmentDetailLabels].
  final EdenAppointmentDetailLabels labels;

  /// The payload's `intent.actions`, verbatim. A GRANT list: empty means
  /// read-only.
  final List<EdenIntentAction> actions;

  /// Fired when a granted control is pressed. Null renders no control at all:
  /// an enabled control that calls nothing is a lie the user only discovers
  /// by pressing it.
  final EdenAppointmentDetailActionCallback? onAction;

  /// The granted controls this component knows, in payload order, each id
  /// once, paired with the caller's words for it.
  List<(EdenIntentAction, String)> _controls() {
    if (onAction == null) return const <(EdenIntentAction, String)>[];
    final Set<String> seen = <String>{};
    final List<(EdenIntentAction, String)> out = <(EdenIntentAction, String)>[];
    for (final EdenIntentAction action in actions) {
      final String? words = switch (action.id) {
        kEdenAppointmentRescheduleActionId => labels.reschedule,
        kEdenAppointmentCancelActionId => labels.cancel,
        _ => null,
      };
      if (words == null || !seen.add(action.id)) continue;
      out.add((action, words));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final String? notes = data.notes;
    final bool hasNotes = notes != null && notes.isNotEmpty;
    final List<(EdenIntentAction, String)> controls = _controls();

    // The status is a TONE and the words are the payload's. Only the one
    // recorded value is mapped, exactly as `list/appointments` does; every
    // other status is the neutral `waiting` tone, which claims neither
    // success nor urgency the payload did not state.
    final EdenFieldStatus tone =
        EdenAppointmentStatusTone.of(data.status) ==
            EdenAppointmentStatusTone.confirmed
        ? EdenFieldStatus.scheduled
        : EdenFieldStatus.waiting;

    return Container(
      key: const ValueKey<String>('eden-appointment-detail'),
      padding: const EdgeInsets.all(EdenSpacing.space4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(EdenRadii.lg),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // A Wrap, not a Row: at a narrow width and a large text scale the
          // status drops under the clock instead of fighting it for width.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: EdenSpacing.space3,
            runSpacing: EdenSpacing.space2,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    edenFormatDay(data.startsAt),
                    style: edenPhoneText(18, FontWeight.w700, t.text),
                  ),
                  const SizedBox(height: EdenSpacing.space1),
                  Text(
                    '${edenFormatClock(data.startsAt)} – '
                    '${edenFormatClock(data.endsAt)}',
                    style: edenPhoneText(14, FontWeight.w500, t.textSecondary),
                  ),
                ],
              ),
              EdenStatusLabel(status: tone, label: data.status),
            ],
          ),
          if (hasNotes) ...<Widget>[
            const SizedBox(height: EdenSpacing.space3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 18,
                  color: t.textSecondary,
                ),
                const SizedBox(width: EdenSpacing.space2),
                Expanded(
                  child: Text(
                    // WHOLE, and a plain string: this is where a note is
                    // read, so it is never cut to a line, and a note the
                    // TOOL cut at its cap ends in an ellipsis rather than
                    // passing as complete.
                    data.notesTruncated ? '$notes…' : notes,
                    style: edenPhoneText(
                      14,
                      FontWeight.w400,
                      t.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (controls.isNotEmpty) ...<Widget>[
            const SizedBox(height: EdenSpacing.space4),
            Wrap(
              spacing: EdenSpacing.space2,
              runSpacing: EdenSpacing.space2,
              children: <Widget>[
                for (final (EdenIntentAction action, String words) in controls)
                  _ActionButton(
                    key: ValueKey<String>(
                      'eden-appointment-detail-action-${action.id}',
                    ),
                    words: words,
                    tokens: t,
                    onPressed: () => onAction!(action, data),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One granted control: outlined and neutral.
///
/// The foreground is the brand text colour, set explicitly. A default
/// `OutlinedButton` takes the theme's primary, which is the gold, and gold
/// text on a light surface is 2:1; the neutral overlay replaces Material's
/// gold press flash for the same reason.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.words,
    required this.tokens,
    required this.onPressed,
  });

  final String words;
  final EdenBrandTokens tokens;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.text,
        minimumSize: const Size(kEdenPhoneMinTarget, kEdenPhoneMinTarget),
        padding: const EdgeInsets.symmetric(horizontal: EdenSpacing.space4),
        side: BorderSide(color: tokens.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EdenRadii.md),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ).copyWith(overlayColor: edenNeutralOverlay(tokens)),
      child: Text(
        words,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: edenPhoneText(14, FontWeight.w600, tokens.text),
      ),
    );
  }
}
