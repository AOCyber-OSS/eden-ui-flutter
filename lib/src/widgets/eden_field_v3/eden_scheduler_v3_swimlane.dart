import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_selection.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_models.dart';
import '../scheduler/scheduler_time_math.dart';
import 'eden_field_v3_style.dart';
import 'eden_scheduler_v3_lane.dart';
import 'eden_scheduler_v3_style.dart';

/// The gap under a block.
const double _kBlockGap = 2;

/// The scheduler's swimlane view in the Eden UI v3 look (eden-ui-flutter#80).
///
/// ```
///  Date          ┃ Truck 1        ┃ Truck 2        ┃ Truck 3
///  Sat, May 16   │┃ Replace heater│┃ Panel upgrade  │┃ Unassigned call
///  (today: a neutral fill)
/// ```
///
/// RESOURCES ARE COLUMNS AND DATES ARE ROWS, as in the v2 view (donor
/// `TruckAvailabilityView`): a cell holds one truck's events for one day. The
/// view has no hour axis and no time-of-day position, so there is no hour
/// header or now line to draw; what v3 restyles is what is there.
///
/// `EdenSchedulerSwimlaneView` builds this itself when the ambient theme
/// carries an [EdenSchedulerV3Style], with the resources already sorted and
/// the days already chosen by the v2 view. An app never places one by hand.
///
///  * A TRUCK'S HEADER is a 48px button with a 4px lane edge in the truck's
///    colour (stone for none) and its name in v3 type; a tap collapses the
///    column to its first letter, as in v2.
///  * An EVENT is a lane block: a tint with a 4px edge, by the time grid's
///    rules ([edenSchedulerV3LaneColors]). The lane is the event's own colour,
///    else its truck's. At least 24 tall (WCAG 2.5.8), title only, as in v2.
///  * TODAY's row is the neutral selected fill with a bold date, never the
///    theme primary.
///  * AVAILABILITY: blocked is the urgent tone and maintenance the in-progress
///    tone, each at 10% behind the cell; available draws nothing.
///  * A ROW grows to hold its busiest cell (80 at least), so no cell overflows
///    and no block is hidden; more trucks than fit scroll sideways.
///
/// NO STRING LIVES HERE that the v2 view did not already draw: "Date", the
/// dated row labels, the width message, "Switch to mobile view" and "No
/// resources to display.".
class EdenSchedulerV3Swimlane extends StatefulWidget {
  const EdenSchedulerV3Swimlane({
    required this.resources,
    required this.days,
    required this.today,
    required this.events,
    this.availabilityBlocks = const <EdenSchedulerAvailabilityBlock>[],
    this.minWidth = 1200,
    this.onEventTap,
    this.onSwitchToMobile,
    this.style = const EdenSchedulerV3Style(),
    super.key,
  });

  /// The key of [resourceId]'s header (the 48px box).
  static Key headerKey(String resourceId) =>
      ValueKey<String>('eden-scheduler-v3-swimlane-header-$resourceId');

  /// The key of [resourceId]'s lane edge (the decorated 4px bar).
  static Key edgeKey(String resourceId) =>
      ValueKey<String>('eden-scheduler-v3-swimlane-edge-$resourceId');

  /// The key of [eventId]'s block in [resourceId]'s column.
  static Key blockKey(String eventId, String resourceId) =>
      ValueKey<String>('eden-scheduler-v3-swimlane-block-$eventId-$resourceId');

  /// The key of [date]'s row (the decorated box that carries today's fill).
  static Key rowKey(DateTime date) =>
      ValueKey<String>('eden-scheduler-v3-swimlane-row-${_iso(date)}');

  /// The key of availability block [id]'s tint.
  static Key availabilityKey(String id) =>
      ValueKey<String>('eden-scheduler-v3-swimlane-availability-$id');

  /// The columns, in order.
  final List<EdenSchedulerResource> resources;

  /// The rows, in order.
  final List<DateTime> days;

  /// The date the view calls today.
  final DateTime today;

  /// Every event; a cell shows those that start on its day and name its
  /// resource.
  final List<EdenSchedulerEvent> events;

  /// Availability windows, drawn behind the cell they fall in.
  final List<EdenSchedulerAvailabilityBlock> availabilityBlocks;

  /// The narrowest the view draws; under it the width message shows.
  final double minWidth;

  /// Fires with the event of the block tapped. Null makes blocks inert.
  final ValueChanged<EdenSchedulerEvent>? onEventTap;

  /// Fires from the width message's button. Null hides the button.
  final VoidCallback? onSwitchToMobile;

  /// Which lanes carry a hand-picked tint.
  final EdenSchedulerV3Style style;

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  State<EdenSchedulerV3Swimlane> createState() =>
      _EdenSchedulerV3SwimlaneState();
}

class _EdenSchedulerV3SwimlaneState extends State<EdenSchedulerV3Swimlane> {
  final Set<String> _collapsed = <String>{};

  static const double _dateColWidth = 120;
  static const double _resourceColWidth = 160;
  static const double _collapsedColWidth = 40;
  static const double _minRowHeight = 80;
  static const double _blockGap = 2;
  static const double _cellPad = EdenSpacing.space1;

  static const List<String> _shortDays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _shortMonths = <String>[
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

  String _dateLabel(DateTime d) =>
      '${_shortDays[d.weekday - 1]}, '
      '${_shortMonths[d.month - 1]} ${d.day}';

  /// The width each open truck takes beyond its 160: the room left over,
  /// shared, so the board fills its slot. Set by [build] before it asks.
  double _extra = 0;

  double _widthOf(EdenSchedulerResource r) => _collapsed.contains(r.id)
      ? _collapsedColWidth
      : _resourceColWidth + _extra;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        if (c.maxWidth.isFinite && c.maxWidth < widget.minWidth) {
          return _Message(
            icon: Icons.swap_horiz,
            text:
                'Swimlane view requires ≥${widget.minWidth.toInt()}pt '
                'logical width.',
            action: widget.onSwitchToMobile == null
                ? null
                : FilledButton(
                    onPressed: widget.onSwitchToMobile,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, kEdenPhoneMinTarget),
                      backgroundColor: t.accent,
                      foregroundColor: t.onAccent,
                      textStyle: edenPhoneText(14, FontWeight.w700, t.onAccent),
                    ),
                    child: const Text('Switch to mobile view'),
                  ),
          );
        }
        if (widget.resources.isEmpty) {
          return const _Message(text: 'No resources to display.');
        }

        // Each cell's events by (day, resource): one pass, not one per cell.
        final Map<String, List<EdenSchedulerEvent>> byCell =
            <String, List<EdenSchedulerEvent>>{};
        for (final EdenSchedulerEvent e in widget.events) {
          final DateTime day = EdenSchedulerTimeMath.stripTime(e.start);
          for (final String id in e.resourceIds ?? const <String>[]) {
            (byCell['${day.millisecondsSinceEpoch}|$id'] ??=
                    <EdenSchedulerEvent>[])
                .add(e);
          }
        }
        // A block is 28 tall, and taller when the text scale needs it.
        final double blockHeight = math.max(
          28,
          MediaQuery.textScalerOf(context).scale(12) * 1.2 + 10,
        );
        double rowHeightFor(DateTime day) {
          int most = 0;
          for (final EdenSchedulerResource r in widget.resources) {
            if (_collapsed.contains(r.id)) continue;
            most = math.max(
              most,
              byCell['${day.millisecondsSinceEpoch}|${r.id}']?.length ?? 0,
            );
          }
          return math.max(
            _minRowHeight,
            most * (blockHeight + _blockGap) + 2 * _cellPad,
          );
        }

        _extra = 0;
        final double base =
            _dateColWidth +
            widget.resources.fold<double>(
              0,
              (double sum, EdenSchedulerResource r) => sum + _widthOf(r),
            );
        final int open = widget.resources
            .where((EdenSchedulerResource r) => !_collapsed.contains(r.id))
            .length;
        if (open > 0 && c.maxWidth.isFinite && c.maxWidth > base) {
          _extra = (c.maxWidth - base) / open;
        }
        final double contentWidth = base + _extra * open;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: contentWidth,
            child: Column(
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: t.border)),
                  ),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: _dateColWidth,
                        height: kEdenPhoneMinTarget,
                        child: Center(
                          child: Text(
                            'Date',
                            style: edenPhoneText(
                              12,
                              FontWeight.w600,
                              t.textMuted,
                            ),
                          ),
                        ),
                      ),
                      for (final EdenSchedulerResource r in widget.resources)
                        _Header(
                          resource: r,
                          collapsed: _collapsed.contains(r.id),
                          width: _widthOf(r),
                          onToggle: () => setState(() {
                            if (!_collapsed.remove(r.id)) _collapsed.add(r.id);
                          }),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        for (final DateTime d in widget.days)
                          _buildRow(context, t, d, rowHeightFor(d), byCell),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(
    BuildContext context,
    EdenBrandTokens t,
    DateTime d,
    double height,
    Map<String, List<EdenSchedulerEvent>> byCell,
  ) {
    final bool isToday = d == widget.today;
    return DecoratedBox(
      key: EdenSchedulerV3Swimlane.rowKey(d),
      decoration: BoxDecoration(
        color: isToday ? edenNeutralSelectedFill(t) : null,
        border: Border(bottom: BorderSide(color: t.border)),
      ),
      child: SizedBox(
        height: height,
        child: Row(
          children: <Widget>[
            SizedBox(
              width: _dateColWidth,
              child: Padding(
                padding: const EdgeInsets.all(EdenSpacing.space2),
                child: Text(
                  _dateLabel(d),
                  style: edenPhoneText(
                    12,
                    isToday ? FontWeight.w700 : FontWeight.w500,
                    isToday ? t.text : t.textSecondary,
                  ),
                ),
              ),
            ),
            for (final EdenSchedulerResource r in widget.resources)
              _Cell(
                resource: r,
                width: _widthOf(r),
                collapsed: _collapsed.contains(r.id),
                events:
                    byCell['${d.millisecondsSinceEpoch}|${r.id}'] ??
                    const <EdenSchedulerEvent>[],
                availability: widget.availabilityBlocks
                    .where(
                      (EdenSchedulerAvailabilityBlock b) =>
                          b.resourceId == r.id &&
                          EdenSchedulerTimeMath.stripTime(b.start) == d,
                    )
                    .toList(),
                style: widget.style,
                onEventTap: widget.onEventTap,
              ),
          ],
        ),
      ),
    );
  }
}

/// A fallback message: an icon, the words and, when given, the one action.
class _Message extends StatelessWidget {
  const _Message({required this.text, this.icon, this.action});

  final String text;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(EdenSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 40, color: t.textMuted),
              const SizedBox(height: EdenSpacing.space2),
            ],
            Text(
              text,
              textAlign: TextAlign.center,
              style: edenPhoneText(14, FontWeight.w500, t.text),
            ),
            if (action != null) ...<Widget>[
              const SizedBox(height: EdenSpacing.space2),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// One truck's column header: a 48px button with its lane edge.
class _Header extends StatelessWidget {
  const _Header({
    required this.resource,
    required this.collapsed,
    required this.width,
    required this.onToggle,
  });

  final EdenSchedulerResource resource;
  final bool collapsed;
  final double width;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Color edge =
        resource.color ?? edenFieldNoLaneEdge(Theme.of(context).brightness);
    return Semantics(
      button: true,
      expanded: !collapsed,
      label: resource.name,
      excludeSemantics: true,
      onTap: onToggle,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onToggle,
          overlayColor: edenNeutralOverlay(t),
          child: SizedBox(
            key: EdenSchedulerV3Swimlane.headerKey(resource.id),
            width: width,
            height: kEdenPhoneMinTarget,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                DecoratedBox(
                  key: EdenSchedulerV3Swimlane.edgeKey(resource.id),
                  decoration: BoxDecoration(color: edge),
                  child: const SizedBox(width: kEdenLaneEdgeWidth),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: EdenSpacing.space2,
                      ),
                      child: Text(
                        collapsed
                            ? (resource.name.isNotEmpty
                                  ? resource.name.substring(0, 1)
                                  : '?')
                            : resource.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: edenPhoneText(13, FontWeight.w700, t.text),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One cell: a truck's events for a day, over its availability.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.resource,
    required this.width,
    required this.collapsed,
    required this.events,
    required this.availability,
    required this.style,
    required this.onEventTap,
  });

  final EdenSchedulerResource resource;
  final double width;
  final bool collapsed;
  final List<EdenSchedulerEvent> events;
  final List<EdenSchedulerAvailabilityBlock> availability;
  final EdenSchedulerV3Style style;
  final ValueChanged<EdenSchedulerEvent>? onEventTap;

  Color? _tint(EdenSchedulerAvailabilityKind kind, Brightness mode) {
    switch (kind) {
      case EdenSchedulerAvailabilityKind.available:
        return null;
      case EdenSchedulerAvailabilityKind.blocked:
        return edenFieldStatusColors(
          EdenFieldStatus.urgent,
          mode,
        ).dot.withValues(alpha: 0.10);
      case EdenSchedulerAvailabilityKind.maintenance:
        return edenFieldStatusColors(
          EdenFieldStatus.inProgress,
          mode,
        ).dot.withValues(alpha: 0.10);
    }
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final double blockHeight = math.max(
      28,
      MediaQuery.textScalerOf(context).scale(12) * 1.2 + 10,
    );
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: t.border)),
        ),
        child: Stack(
          children: <Widget>[
            for (final EdenSchedulerAvailabilityBlock b in availability)
              if (_tint(b.kind, mode) case final Color tint)
                Positioned.fill(
                  child: DecoratedBox(
                    key: EdenSchedulerV3Swimlane.availabilityKey(b.id),
                    decoration: BoxDecoration(color: tint),
                  ),
                ),
            if (!collapsed)
              Padding(
                padding: const EdgeInsets.all(EdenSpacing.space1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final EdenSchedulerEvent e in events)
                      Padding(
                        padding: const EdgeInsets.only(bottom: _kBlockGap),
                        child: _Block(
                          event: e,
                          resource: resource,
                          height: blockHeight,
                          style: style,
                          onTap: onEventTap,
                        ),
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

/// One event in a cell: a lane tint with a 4px edge, the title only.
class _Block extends StatelessWidget {
  const _Block({
    required this.event,
    required this.resource,
    required this.height,
    required this.style,
    required this.onTap,
  });

  final EdenSchedulerEvent event;
  final EdenSchedulerResource resource;
  final double height;
  final EdenSchedulerV3Style style;
  final ValueChanged<EdenSchedulerEvent>? onTap;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      event.color ?? resource.color,
      tokens: t,
      mode: Theme.of(context).brightness,
      lanes: style.lanes,
    );
    return GestureDetector(
      onTap: onTap == null ? null : () => onTap!(event),
      child: DecoratedBox(
        key: EdenSchedulerV3Swimlane.blockKey(event.id, resource.id),
        decoration: BoxDecoration(
          color: lane.tint,
          borderRadius: BorderRadius.circular(EdenRadii.sm),
          border: Border(
            left: BorderSide(color: lane.edge, width: kEdenLaneEdgeWidth),
          ),
        ),
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(
              left: kEdenLaneEdgeWidth + EdenSpacing.space1,
              right: EdenSpacing.space1,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: edenPhoneText(12, FontWeight.w600, t.text, height: 1.2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
