import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_models.dart';
import '../scheduler/scheduler_time_math.dart';
import 'eden_field_v3_style.dart';
import 'eden_scheduler_v3_lane.dart';
import 'eden_scheduler_v3_status.dart';
import 'eden_scheduler_v3_style.dart';
import 'eden_status_label.dart';

/// The scheduler's list view in the Eden UI v3 look (eden-ui-flutter#80).
///
/// ```
///  Today
///  ┃ Replace water heater            ● In Progress
///  ┃ 9:00 AM – 10:30 AM
///  ┃ Oak St                                    Dana
/// ```
///
/// `EdenSchedulerListView` builds this itself when the ambient theme carries
/// an [EdenSchedulerV3Style], after its own date range, search and resource
/// filters have run, so the v3 rows list exactly what the v2 rows would. An
/// app never places one by hand.
///
///  * A ROW is at least [kEdenPhoneMinTarget] (48) tall and, when the list has
///    an `onEventTap`, wholly a button. It has a 4px lane edge in the event's
///    colour (stone for none, never the theme primary), the title, a localized
///    time line, the location and the assignee.
///  * STATUS: where the event has a `status`, an [EdenStatusLabel], a dot plus
///    the words `EdenStatusBadge` makes of the status string, in one of the
///    five tones ([edenSchedulerV3StatusTone]). An event with none has none.
///  * The DATE HEADERS keep the v2 words (Today, Tomorrow, Yesterday and the
///    dated form), on the elevated surface, and are headers to a screen
///    reader.
///
/// NO STRING LIVES HERE that the v2 view did not already draw ("No events in
/// this range.", "All day", the header words); the clock comes from
/// [MaterialLocalizations].
class EdenSchedulerV3List extends StatelessWidget {
  const EdenSchedulerV3List({
    required this.events,
    required this.today,
    this.onEventTap,
    this.style = const EdenSchedulerV3Style(),
    super.key,
  });

  /// The key of [eventId]'s row (its 48px minimum box).
  static Key rowKey(String eventId) =>
      ValueKey<String>('eden-scheduler-v3-list-row-$eventId');

  /// The key of [eventId]'s lane edge (the decorated 4px bar).
  static Key edgeKey(String eventId) =>
      ValueKey<String>('eden-scheduler-v3-list-edge-$eventId');

  /// The key of [date]'s header band (the decorated box).
  static Key headerKey(DateTime date) => ValueKey<String>(
    'eden-scheduler-v3-list-header-${date.year}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}',
  );

  /// The events to list, already filtered and sorted by start.
  final List<EdenSchedulerEvent> events;

  /// The date the list calls today.
  final DateTime today;

  /// Fires with the event of the row tapped. Null makes rows inert.
  final ValueChanged<EdenSchedulerEvent>? onEventTap;

  /// Which lanes carry a hand-picked tint (the list draws edges, which are
  /// the lane colour itself, so it only matters to a derived tint elsewhere).
  final EdenSchedulerV3Style style;

  static const List<String> _shortDays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _label(DateTime date) {
    final int diff = date.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return '${_shortDays[date.weekday - 1]}, '
        '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.event_busy, size: 40, color: t.textMuted),
            const SizedBox(height: EdenSpacing.space2),
            Text(
              'No events in this range.',
              style: edenPhoneText(14, FontWeight.w500, t.textSecondary),
            ),
          ],
        ),
      );
    }

    // A flat list of what to draw: a header, then that day's rows.
    final List<Object> entries = <Object>[];
    DateTime? current;
    for (final EdenSchedulerEvent e in events) {
      final DateTime day = EdenSchedulerTimeMath.stripTime(e.start);
      if (current != day) {
        current = day;
        entries.add(day);
      }
      entries.add(e);
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: entries.length,
      itemBuilder: (BuildContext context, int i) {
        final Object entry = entries[i];
        if (entry is DateTime) {
          return Semantics(
            header: true,
            child: DecoratedBox(
              key: headerKey(entry),
              decoration: BoxDecoration(color: t.elevated),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: EdenSpacing.space4,
                    vertical: EdenSpacing.space2,
                  ),
                  child: Text(
                    _label(entry),
                    style: edenPhoneText(13, FontWeight.w700, t.text),
                  ),
                ),
              ),
            ),
          );
        }
        return _Row(
          event: entry as EdenSchedulerEvent,
          style: style,
          onTap: onEventTap,
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.event, required this.style, required this.onTap});

  final EdenSchedulerEvent event;
  final EdenSchedulerV3Style style;
  final ValueChanged<EdenSchedulerEvent>? onTap;

  String _clock(BuildContext context, DateTime t) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(t),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      event.color,
      tokens: t,
      mode: Theme.of(context).brightness,
      lanes: style.lanes,
    );
    final String time = event.allDay
        ? 'All day'
        : '${_clock(context, event.start)} – ${_clock(context, event.end)}';
    final String? status = event.status;
    final bool hasPlace = event.location != null;
    final bool hasPerson = event.assignee != null;

    return Semantics(
      button: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.border)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap == null ? null : () => onTap!(event),
            overlayColor: edenNeutralOverlay(t),
            child: ConstrainedBox(
              key: EdenSchedulerV3List.rowKey(event.id),
              constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: EdenSpacing.space4,
                  vertical: EdenSpacing.space2,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      DecoratedBox(
                        key: EdenSchedulerV3List.edgeKey(event.id),
                        decoration: BoxDecoration(
                          color: lane.edge,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: const SizedBox(width: kEdenLaneEdgeWidth),
                      ),
                      const SizedBox(width: EdenSpacing.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    event.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: edenPhoneText(
                                      14,
                                      FontWeight.w700,
                                      t.text,
                                    ),
                                  ),
                                ),
                                if (status != null) ...<Widget>[
                                  const SizedBox(width: EdenSpacing.space2),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 140,
                                    ),
                                    child: EdenStatusLabel(
                                      status: edenSchedulerV3StatusTone(status),
                                      label: edenSchedulerV3StatusWords(status),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              time,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: edenPhoneText(
                                12,
                                FontWeight.w600,
                                t.textSecondary,
                              ),
                            ),
                            if (hasPlace || hasPerson)
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: hasPlace
                                        ? Text(
                                            event.location!.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: edenPhoneText(
                                              12,
                                              FontWeight.w500,
                                              t.textMuted,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  if (hasPerson) ...<Widget>[
                                    const SizedBox(width: EdenSpacing.space2),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 120,
                                      ),
                                      child: Text(
                                        event.assignee!,
                                        textAlign: TextAlign.right,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: edenPhoneText(
                                          12,
                                          FontWeight.w500,
                                          t.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
