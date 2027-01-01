import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../eden_field_v3/eden_scheduler_v3_block.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_models.dart';

/// The width of the hour column.
const double _kHourCol = 56;

/// The narrowest a truck's lane gets before the lanes scroll sideways.
const double _kMinLane = 104;

/// The gap around a block inside its lane.
const double _kInset = 3;

/// An open gap in one truck's day that the board offers for booking, drawn
/// ghosted ("+ Book 12:00" on the board).
@immutable
class EdenTruckDaySlot {
  const EdenTruckDaySlot({
    required this.truckId,
    required this.start,
    required this.end,
    required this.label,
    this.onTap,
  });

  /// The truck it belongs to, an `EdenSchedulerResource.id`.
  final String truckId;

  /// Where it starts.
  final DateTime start;

  /// Where it ends.
  final DateTime end;

  /// The caller's words, such as "+ Book 12:00".
  final String label;

  /// Fires on tap.
  final VoidCallback? onTap;
}

/// The "Day by truck" board from the approved v3 Schedule phone board
/// (eden-ui-flutter#99): one lane per truck against an hour axis.
///
/// ```
///         ┃ Truck 2      ┃ Truck 3        ┃ Truck 4
///         ┃ Dana · 8 of 8 h ┃ Tom · 20 min late ┃ Priya · 6.5 of 8 h
///   7 AM  ┃┃ Heat pump    ┃┃ Annual service ┃
///   8 AM  ┃┃ install      ┃                 ┃┃ Mini-split clean
///   9 AM ●━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// ```
///
/// New in v3, so always v3. It takes the scheduler's own data: [trucks] are
/// `EdenSchedulerResource`s, and an event sits in the lane of the first of
/// its `resourceIds` that is on the board. Events are the time grid's
/// `EdenSchedulerV3Block`, and an event with no colour takes its truck's.
///
/// THE CLOCK IS THE CALLER'S. The now line is drawn at [now] when it falls on
/// [day] inside the hours; the board never reads the clock, so a golden of it
/// never changes with the date.
///
/// Lanes share the width down to 104 each; past that they scroll sideways
/// under a fixed hour column. Every word is the caller's: [laneMeta], the
/// slots' labels, and [hourLabel] (by default the locale's time of day).
class EdenTruckDayBoard extends StatelessWidget {
  const EdenTruckDayBoard({
    super.key,
    required this.day,
    required this.trucks,
    required this.events,
    this.now,
    this.startHour = 7,
    this.endHour = 17,
    this.hourHeight = 64,
    this.laneMeta,
    this.hourLabel,
    this.onEventTap,
    this.openSlots = const <EdenTruckDaySlot>[],
  }) : assert(endHour > startHour);

  /// The day the board shows.
  final DateTime day;

  /// The lanes, in order.
  final List<EdenSchedulerResource> trucks;

  /// The events to place. Those on other days or other trucks are skipped.
  final List<EdenSchedulerEvent> events;

  /// The current time, from the app. Null draws no now line.
  final DateTime? now;

  /// The first hour on the axis.
  final int startHour;

  /// The hour the axis ends at (exclusive).
  final int endHour;

  /// The height of one hour.
  final double hourHeight;

  /// The quiet line under a truck's name, such as "Dana · 8 of 8 h".
  final String? Function(EdenSchedulerResource truck)? laneMeta;

  /// The label of an hour. Defaults to the locale's time of day.
  final String Function(int hour)? hourLabel;

  /// Fires when an event is tapped.
  final ValueChanged<EdenSchedulerEvent>? onEventTap;

  /// Gaps offered for booking.
  final List<EdenTruckDaySlot> openSlots;

  bool _onDay(DateTime d) =>
      d.year == day.year && d.month == day.month && d.day == day.day;

  double _y(DateTime d) =>
      ((d.hour - startHour) + d.minute / 60) * hourHeight;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double gridH = (endHour - startHour) * hourHeight;
    final double headH = 8 + scaler.scale(20) + 2 + scaler.scale(16) + 8;
    final MaterialLocalizations l10n = MaterialLocalizations.of(context);
    final Map<String, int> laneOf = <String, int>{
      for (int i = 0; i < trucks.length; i++) trucks[i].id: i,
    };

    final Widget hours = SizedBox(
      key: const ValueKey<String>('eden-truck-day-board-grid'),
      width: _kHourCol,
      height: gridH,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int h = startHour; h < endHour; h++)
            Positioned(
              right: 8,
              top: (h - startHour) * hourHeight + 4,
              child: Text(
                hourLabel?.call(h) ??
                    l10n.formatTimeOfDay(TimeOfDay(hour: h, minute: 0)),
                style: edenPhoneText(11, FontWeight.w500, t.textSecondary),
              ),
            ),
        ],
      ),
    );

    return LayoutBuilder(
      key: const ValueKey<String>('eden-truck-day-board'),
      builder: (BuildContext context, BoxConstraints c) {
        final double avail = math.max(0, c.maxWidth - _kHourCol);
        final int n = math.max(1, trucks.length);
        final double laneW = math.max(_kMinLane, avail / n);
        final double lanesW = laneW * n;

        final Widget header = SizedBox(
          height: headH,
          child: Row(
            children: <Widget>[
              for (final EdenSchedulerResource r in trucks)
                SizedBox(
                  width: laneW,
                  child: _LaneHead(
                    truck: r,
                    meta: laneMeta?.call(r),
                    tokens: t,
                  ),
                ),
            ],
          ),
        );

        final List<Widget> layer = <Widget>[
          for (int h = startHour; h < endHour; h++)
            Positioned(
              left: 0,
              right: 0,
              top: (h - startHour) * hourHeight,
              height: 1,
              child: ColoredBox(
                key: ValueKey<String>('eden-truck-day-board-hourline-$h'),
                color: t.border,
              ),
            ),
          for (int i = 1; i < trucks.length; i++)
            Positioned(
              left: i * laneW,
              top: 0,
              bottom: 0,
              width: 1,
              child: ColoredBox(color: t.border),
            ),
        ];

        for (final EdenSchedulerEvent e in events) {
          if (!_onDay(e.start)) continue;
          final int? lane = <int?>[
            for (final String id in e.resourceIds ?? const <String>[])
              laneOf[id],
          ].firstWhere((int? i) => i != null, orElse: () => null);
          if (lane == null) continue;
          final double top = _y(e.start).clamp(0, gridH);
          final double bottom = _y(e.end).clamp(0, gridH);
          if (bottom <= top) continue;
          final EdenSchedulerEvent shown = e.color != null
              ? e
              : _withColor(e, trucks[lane].color);
          final ValueChanged<EdenSchedulerEvent>? tap = onEventTap;
          layer.add(
            Positioned(
              left: lane * laneW + _kInset,
              width: laneW - 2 * _kInset,
              top: top + 1,
              height: math.max(24, bottom - top - 2),
              child: EdenSchedulerV3Block(
                event: shown,
                height: bottom - top - 2,
                onTap: tap == null ? null : () => tap(e),
              ),
            ),
          );
        }

        for (final EdenTruckDaySlot s in openSlots) {
          final int? lane = laneOf[s.truckId];
          if (lane == null || !_onDay(s.start)) continue;
          final double top = _y(s.start).clamp(0, gridH);
          final double bottom = _y(s.end).clamp(0, gridH);
          if (bottom <= top) continue;
          layer.add(
            Positioned(
              left: lane * laneW + _kInset,
              width: laneW - 2 * _kInset,
              top: top + 1,
              height: math.max(kEdenPhoneMinTarget, bottom - top - 2),
              child: _Slot(slot: s, tokens: t),
            ),
          );
        }

        final DateTime? nw = now;
        if (nw != null && _onDay(nw)) {
          final double y = _y(nw);
          if (y >= 0 && y <= gridH) {
            layer.add(
              Positioned(
                left: 0,
                right: 0,
                top: y - 5,
                height: 10,
                child: const IgnorePointer(child: EdenSchedulerV3NowLine()),
              ),
            );
          }
        }

        final Widget lanes = SizedBox(
          width: lanesW,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              header,
              SizedBox(
                height: gridH,
                child: Stack(clipBehavior: Clip.hardEdge, children: layer),
              ),
            ],
          ),
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Column(
              children: <Widget>[
                SizedBox(width: _kHourCol, height: headH),
                hours,
              ],
            ),
            Expanded(
              child: lanesW > avail + 0.5
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: lanes,
                    )
                  : lanes,
            ),
          ],
        );
      },
    );
  }
}

EdenSchedulerEvent _withColor(EdenSchedulerEvent e, Color? color) =>
    EdenSchedulerEvent(
      id: e.id,
      title: e.title,
      start: e.start,
      end: e.end,
      color: color,
      description: e.description,
      assignee: e.assignee,
      status: e.status,
      type: e.type,
      resourceIds: e.resourceIds,
      location: e.location,
      dispatchIssue: e.dispatchIssue,
      allDay: e.allDay,
      recurrence: e.recurrence,
      readiness: e.readiness,
    );

class _LaneHead extends StatelessWidget {
  const _LaneHead({required this.truck, required this.meta, required this.tokens});

  final EdenSchedulerResource truck;
  final String? meta;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final String? m = meta;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 6, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox.square(
                dimension: 10,
                child: DecoratedBox(
                  key: ValueKey<String>('eden-truck-day-board-swatch-${truck.id}'),
                  decoration: BoxDecoration(
                    color: truck.color ?? tokens.textMuted,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  truck.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: edenPhoneText(
                    14,
                    FontWeight.w700,
                    tokens.text,
                    height: 20 / 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          if (m != null)
            Text(
              m,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: edenPhoneText(
                12,
                FontWeight.w400,
                tokens.textSecondary,
                height: 16 / 12,
              ),
            ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.slot, required this.tokens});

  final EdenTruckDaySlot slot;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(8);
    return Semantics(
      button: slot.onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: tokens.border),
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          child: InkWell(
            onTap: slot.onTap,
            borderRadius: radius,
            overlayColor: edenNeutralOverlay(tokens),
            child: Center(
              child: Text(
                slot.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: edenPhoneText(13, FontWeight.w600, tokens.textSecondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
