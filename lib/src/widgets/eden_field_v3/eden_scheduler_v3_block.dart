import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_models.dart';
import 'eden_field_v3_style.dart';
import 'eden_scheduler_v3_style.dart';

/// One scheduler event drawn in the Eden UI v3 look: a lane-tint card with a
/// 4px edge in the lane colour on its left (eden-ui-flutter#80).
///
/// ```
/// ┃ Replace water heater
/// ┃ 9:00 AM – 10:30 AM
/// ```
///
/// The scheduler builds this itself when the ambient theme carries an
/// [EdenSchedulerV3Style]; an app never places one by hand. Sizing and
/// position come from the parent (`Positioned` in the time grid).
///
/// LANE. The event's own `color` is the lane. Its tint is the hand-picked one
/// in [EdenSchedulerV3Style.lanes] or, for any other colour, derived over the
/// surface ([edenFieldLaneTint]). An event with no colour is on no lane: a
/// stone edge on the elevated surface, never the theme primary.
///
/// TYPE. Plus Jakarta Sans through the package path, the page text colour on
/// the tint and `mutedTextOn(tint)` for the secondary lines, so every line
/// reads at 4.5:1 on its own fill in light and dark.
///
/// NO STRING LIVES HERE. The title, description and assignee are the event's,
/// and the clock comes from [MaterialLocalizations], so a 24 hour locale draws
/// "09:00" with no AM or PM the widget would have to own.
///
/// LINES. As in the v2 block, the time shows from 36px of height, the
/// description from 56 and the assignee from 72, and none at all when
/// [compact]. A null [height] shows every line. The content is clipped to its
/// box, never overflowed: a larger text scale shows fewer lines, it does not
/// paint an overflow stripe.
///
/// READINESS. The v2 grid block ignores `readiness`, and so does this one.
class EdenSchedulerV3Block extends StatelessWidget {
  const EdenSchedulerV3Block({
    required this.event,
    this.height,
    this.compact = false,
    this.onTap,
    this.isButton,
    this.style = const EdenSchedulerV3Style(),
    super.key,
  });

  /// The key of [eventId]'s card (the decorated box), for tests and flows
  /// that measure or tap it.
  static Key keyFor(String eventId) =>
      ValueKey<String>('eden-scheduler-v3-block-$eventId');

  /// The event to draw. Its `color` is the lane.
  final EdenSchedulerEvent event;

  /// The height the parent gives the block. Decides which lines show. Null
  /// shows every line.
  final double? height;

  /// Narrow columns: the title alone.
  final bool compact;

  /// Fires on a tap. Null makes the block inert.
  final VoidCallback? onTap;

  /// Whether a screen reader hears a button. Null follows [onTap]. The
  /// standalone `EdenSchedulerEventBlock` wraps its own tap handling around
  /// this block, so it passes its own answer here and no [onTap].
  final bool? isButton;

  /// Which lanes carry a hand-picked tint.
  final EdenSchedulerV3Style style;

  /// The least height that shows the time line.
  static const double _timeFits = 36;

  /// The least height that shows the description.
  static const double _descriptionFits = 56;

  /// The least height that shows the assignee.
  static const double _assigneeFits = 72;

  String _clock(BuildContext context, DateTime t) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(t),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final Color? lane = event.color;
    final Color edge = lane ?? edenFieldNoLaneEdge(mode);
    final Color tint = lane == null
        ? t.elevated
        : edenFieldLaneTint(
            lane,
            surface: t.surface,
            mode: mode,
            lanes: style.lanes,
          );
    final Color muted = t.mutedTextOn(tint, mode);
    final double? h = height;

    final bool showTime = !compact && (h == null || h > _timeFits);
    final bool showDescription =
        !compact &&
        event.description != null &&
        (h == null || h > _descriptionFits);
    final bool showAssignee =
        !compact && event.assignee != null && (h == null || h > _assigneeFits);

    final Widget card = DecoratedBox(
      key: keyFor(event.id),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(EdenRadii.md),
        border: Border(
          left: BorderSide(color: edge, width: kEdenLaneEdgeWidth),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: EdenSpacing.space2,
          vertical: EdenSpacing.space1,
        ),
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: edenPhoneText(
                    compact ? 12 : 13,
                    FontWeight.w700,
                    t.text,
                    height: 1.2,
                  ),
                ),
                if (showTime)
                  Text(
                    '${_clock(context, event.start)} – ${_clock(context, event.end)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: edenPhoneText(12, FontWeight.w500, muted),
                  ),
                if (showDescription)
                  Text(
                    event.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: edenPhoneText(12, FontWeight.w500, muted),
                  ),
                if (showAssignee)
                  Row(
                    children: <Widget>[
                      Icon(Icons.person_outline, size: 12, color: muted),
                      const SizedBox(width: EdenSpacing.space1),
                      Expanded(
                        child: Text(
                          event.assignee!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: edenPhoneText(12, FontWeight.w500, muted),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    // A block with its own tap is its own node; one inside another widget's
    // tap handling merges into that node instead of announcing twice.
    return Semantics(
      button: isButton ?? onTap != null,
      container: onTap != null,
      child: onTap == null
          ? card
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: card,
            ),
    );
  }
}

/// The v3 now line: a 10px dot and a 2px line in the board's red
/// (eden-ui-flutter#80).
///
/// The scheduler places it where the time is, on today's column, when the
/// ambient theme carries an [EdenSchedulerV3Style]. Same geometry as the v2
/// line, so the grid does not move: the colour is the difference.
class EdenSchedulerV3NowLine extends StatelessWidget {
  const EdenSchedulerV3NowLine({super.key});

  /// The key of the whole line (dot and rule).
  static const Key nowKey = ValueKey<String>('eden-scheduler-v3-now-line');

  /// The key of the dot.
  static const Key dotKey = ValueKey<String>('eden-scheduler-v3-now-dot');

  /// The key of the 2px rule.
  static const Key lineKey = ValueKey<String>('eden-scheduler-v3-now-rule');

  @override
  Widget build(BuildContext context) {
    final Color color = edenFieldNowLine(Theme.of(context).brightness);
    return Row(
      key: nowKey,
      children: <Widget>[
        SizedBox.square(
          dimension: kEdenNowDotSize,
          child: DecoratedBox(
            key: dotKey,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: kEdenNowRuleHeight,
            child: ColoredBox(key: lineKey, color: color),
          ),
        ),
      ],
    );
  }
}
