import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_selection.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_models.dart';
import 'eden_field_v3_style.dart';
import 'eden_scheduler_v3_lane.dart';
import 'eden_scheduler_v3_style.dart';

/// The gap under the day number.
const double _kNumberGap = 2;

/// The gap under a chip.
const double _kChipGap = 2;

/// The space round a dot: it is 8 wide, its box 12.
const double _kDotInset = 2;

/// The scheduler's month view in the Eden UI v3 look (eden-ui-flutter#80).
///
/// ```
///   Mon  Tue  Wed  Thu  Fri  Sat  Sun
///  ┌────┬────┬────┬────┬────┬────┬────┐
///  │ 11 │ 12 │ 13 │ 14 │ 15 │(16)│ 17 │   (16) today: an ink circle
///  │    │    │    │    │┃Job│    │    │   ┃ a lane chip
///  └────┴────┴────┴────┴────┴────┴────┘
/// ```
///
/// `EdenSchedulerMonthView` builds this itself when the ambient theme carries
/// an [EdenSchedulerV3Style]; an app never places one by hand. It takes the
/// same data and callbacks as the v2 view and calls them the same way.
///
/// LOOK. Warm neutrals (the brand tokens' page, hairline and text colours),
/// Plus Jakarta Sans through the package path.
///
///  * TODAY is marked NEUTRALLY: the number in a circle filled with the page
///    text colour, the number in the page colour. Never the theme primary,
///    which is AO gold.
///  * The SELECTED day ([focusedDate]) is the neutral selected fill the shell
///    draws for a selected row ([edenNeutralSelectedFill]).
///  * An EVENT CHIP is a lane tint with a 4px edge in the lane colour on its
///    left, by the same rules as the time grid's block
///    ([edenSchedulerV3LaneColors]); a cell too narrow for titles draws lane
///    dots instead.
///  * "+N more" is accent text, never a gold fill, and opens a sheet whose
///    rows are the same lane blocks.
///
/// TARGETS. A day cell is a button and is at least [kEdenPhoneMinTarget] (48)
/// tall: a slot too short for six 48px rows scrolls instead of squeezing them
/// below the floor. At 390 wide a cell is 55 wide. A chip and the "+N more"
/// row are 24 tall (WCAG 2.5.8, the pointer floor) and shortcuts to the event.
/// A DOT is an indicator, not a target: it has no tap of its own, so a tap on
/// it selects the day, and a phone cell never holds a control under 48. (Its
/// "Event: title" label still reaches a screen reader, merged into the day.)
/// The "+N more" row of a phone cell is the one exception: it is a full-width
/// 24px row, the sheet's only door, and the day view is the phone's other way
/// to every event of a day.
///
/// NO STRING LIVES HERE that the v2 view did not already draw: the weekday
/// names, "Select m/d/yyyy", "Event: title", "N more events", "+N more" and
/// the sheet's "Events on m/d/yyyy" are the v2 words, unchanged.
class EdenSchedulerV3Month extends StatelessWidget {
  const EdenSchedulerV3Month({
    required this.focusedDate,
    required this.today,
    required this.events,
    required this.onDateSelected,
    this.onEventTap,
    this.maxEventsPerCell = 3,
    this.style = const EdenSchedulerV3Style(),
    super.key,
  });

  /// The key of [date]'s cell (the box that carries the selected fill), for
  /// tests and flows that measure or tap it.
  static Key cellKey(DateTime date) =>
      ValueKey<String>('eden-scheduler-v3-month-cell-${_iso(date)}');

  /// The key of [eventId]'s chip (the decorated box).
  static Key chipKey(String eventId) =>
      ValueKey<String>('eden-scheduler-v3-month-chip-$eventId');

  /// The key of [eventId]'s dot (the decorated circle).
  static Key dotKey(String eventId) =>
      ValueKey<String>('eden-scheduler-v3-month-dot-$eventId');

  /// The key of the "+N more" row of [date]'s cell.
  static Key moreKey(DateTime date) =>
      ValueKey<String>('eden-scheduler-v3-month-more-${_iso(date)}');

  /// The key of today's circle.
  static const Key todayKey = ValueKey<String>('eden-scheduler-v3-month-today');

  /// The key of [eventId]'s row in the overflow sheet (the decorated box).
  static Key sheetRowKey(String eventId) =>
      ValueKey<String>('eden-scheduler-v3-month-sheet-row-$eventId');

  /// The month shown: any date in it.
  final DateTime focusedDate;

  /// The date the view calls today.
  final DateTime today;

  /// Every event; the view places each on its start date.
  final List<EdenSchedulerEvent> events;

  /// Fires with the date of the cell tapped.
  final ValueChanged<DateTime> onDateSelected;

  /// Fires with the event of the chip, dot or sheet row tapped. Null makes
  /// them inert (a tap falls through to the day).
  final ValueChanged<EdenSchedulerEvent>? onEventTap;

  /// The most chips a cell shows before "+N more".
  final int maxEventsPerCell;

  /// Which lanes carry a hand-picked tint.
  final EdenSchedulerV3Style style;

  static const List<String> _dayLabels = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static int _dateKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final DateTime firstOfMonth = DateTime(
      focusedDate.year,
      focusedDate.month,
      1,
    );
    final int daysInMonth = DateTime(
      focusedDate.year,
      focusedDate.month + 1,
      0,
    ).day;
    final int leadingBlanks = firstOfMonth.weekday - 1;
    final int rowCount = ((leadingBlanks + daysInMonth) / 7).ceil();

    final Map<int, List<EdenSchedulerEvent>> eventsByDate =
        <int, List<EdenSchedulerEvent>>{};
    for (final EdenSchedulerEvent e in events) {
      (eventsByDate[_dateKey(e.start)] ??= <EdenSchedulerEvent>[]).add(e);
    }

    return Column(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.border)),
          ),
          child: Row(
            children: <Widget>[
              for (final String d in _dayLabels)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: EdenSpacing.space2,
                    ),
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: edenPhoneText(12, FontWeight.w600, t.textMuted),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              // Rows share the slot, but never go under the 48 target: a slot
              // too short for them scrolls.
              final double rowHeight = c.hasBoundedHeight
                  ? math.max(kEdenPhoneMinTarget, c.maxHeight / rowCount)
                  : 96;
              final bool scrolls =
                  c.hasBoundedHeight &&
                  rowHeight * rowCount > c.maxHeight + 0.01;
              return SingleChildScrollView(
                physics: scrolls ? null : const NeverScrollableScrollPhysics(),
                child: Column(
                  children: <Widget>[
                    for (int row = 0; row < rowCount; row++)
                      SizedBox(
                        height: rowHeight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: row < rowCount - 1
                                ? Border(bottom: BorderSide(color: t.border))
                                : null,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (int col = 0; col < 7; col++)
                                Expanded(
                                  child: _cellFor(
                                    row * 7 + col - leadingBlanks + 1,
                                    daysInMonth,
                                    col,
                                    eventsByDate,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cellFor(
    int dayNum,
    int daysInMonth,
    int col,
    Map<int, List<EdenSchedulerEvent>> eventsByDate,
  ) {
    final bool showRightBorder = col < 6;
    if (dayNum < 1 || dayNum > daysInMonth) {
      // The neighbouring month's day: a number, no target.
      final DateTime d = DateTime(focusedDate.year, focusedDate.month, dayNum);
      return _OutsideCell(day: d.day, showRightBorder: showRightBorder);
    }
    final DateTime date = DateTime(focusedDate.year, focusedDate.month, dayNum);
    return _DayCell(
      date: date,
      // By date: the mobile composite passes `clock()` with its time of day.
      isToday: date == DateTime(today.year, today.month, today.day),
      isSelected: date == focusedDate,
      events: eventsByDate[_dateKey(date)] ?? const <EdenSchedulerEvent>[],
      maxEventsPerCell: maxEventsPerCell,
      showRightBorder: showRightBorder,
      style: style,
      onTap: () => onDateSelected(date),
      onEventTap: onEventTap,
    );
  }
}

/// A day of the neighbouring month: its number in muted page text.
class _OutsideCell extends StatelessWidget {
  const _OutsideCell({required this.day, required this.showRightBorder});

  final int day;
  final bool showRightBorder;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: showRightBorder
            ? Border(right: BorderSide(color: t.border))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(EdenSpacing.space1),
        child: Align(
          alignment: Alignment.topCenter,
          child: _DayNumber(
            day: day,
            color: t.textMuted,
            weight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// A day number: at least 24 square, and it grows with the text scale.
class _DayNumber extends StatelessWidget {
  const _DayNumber({
    required this.day,
    required this.color,
    required this.weight,
  });

  final int day;
  final Color color;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: EdenSpacing.space1),
          child: Text('$day', style: edenPhoneText(13, weight, color)),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.events,
    required this.maxEventsPerCell,
    required this.showRightBorder,
    required this.style,
    required this.onTap,
    required this.onEventTap,
  });

  final DateTime date;
  final bool isToday;
  final bool isSelected;
  final List<EdenSchedulerEvent> events;
  final int maxEventsPerCell;
  final bool showRightBorder;
  final EdenSchedulerV3Style style;
  final VoidCallback onTap;
  final ValueChanged<EdenSchedulerEvent>? onEventTap;

  // The cell's stack: the day number (24 + 2), the cell's padding (4 + 4),
  // each chip (24 + 2 below it), and the "+N more" row (24).
  static const double _numberArea = 26;
  static const double _verticalPadding = 8;
  static const double _perChip = 26;
  static const double _chipHeight = 24;
  static const double _overflowHeight = 24;
  static const double _dotBox = 12;
  static const int _maxDots = 6;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final Color? fill = isSelected ? edenNeutralSelectedFill(t) : null;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool narrow = c.maxWidth < 80;
        final bool shortCount = c.maxWidth < 60;
        final double available = c.hasBoundedHeight
            ? c.maxHeight - _numberArea - _verticalPadding
            : double.infinity;

        // The chips that fit, with room kept for "+N more" when they do not
        // all fit; a cell with no room for even one chip falls to dots.
        final bool fitsAll = events.length * _perChip <= available;
        final double forChips = fitsAll
            ? available
            : available - _overflowHeight;
        final int chipCap = forChips.isFinite
            ? (forChips ~/ _perChip).clamp(0, maxEventsPerCell)
            : maxEventsPerCell;
        final bool dots = narrow || (chipCap == 0 && events.isNotEmpty);
        final int cap = dots
            ? _dotCap(
                perRow: math.max(1, (c.maxWidth - 8) ~/ _dotBox),
                available: available,
              )
            : chipCap;
        final List<EdenSchedulerEvent> visible = events.take(cap).toList();
        final int overflow = events.length - visible.length;

        final Widget day = isToday
            ? DecoratedBox(
                key: EdenSchedulerV3Month.todayKey,
                decoration: BoxDecoration(
                  color: t.text,
                  borderRadius: BorderRadius.circular(EdenRadii.full),
                ),
                child: _DayNumber(
                  day: date.day,
                  color: t.bg,
                  weight: FontWeight.w700,
                ),
              )
            : _DayNumber(
                day: date.day,
                color: t.text,
                weight: isSelected ? FontWeight.w700 : FontWeight.w500,
              );

        return Semantics(
          button: true,
          label: 'Select ${date.month}/${date.day}/${date.year}',
          child: DecoratedBox(
            key: EdenSchedulerV3Month.cellKey(date),
            decoration: BoxDecoration(
              color: fill,
              border: showRightBorder
                  ? Border(right: BorderSide(color: t.border))
                  : null,
            ),
            // The ink lives on its own transparent Material, inside the
            // fill, so the press shows on the selected cell too.
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                overlayColor: edenNeutralOverlay(t),
                child: Padding(
                  padding: const EdgeInsets.all(EdenSpacing.space1),
                  // A cell's content is clipped to the cell, never painted
                  // over its neighbour: a larger text scale shows fewer
                  // chips, it does not paint an overflow stripe.
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Align(alignment: Alignment.topCenter, child: day),
                          const SizedBox(height: _kNumberGap),
                          if (visible.isNotEmpty)
                            dots
                                ? Wrap(
                                    alignment: WrapAlignment.center,
                                    children: <Widget>[
                                      for (final EdenSchedulerEvent e
                                          in visible)
                                        _Dot(event: e, style: style),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      for (final EdenSchedulerEvent e
                                          in visible)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: _kChipGap,
                                          ),
                                          child: _Chip(
                                            event: e,
                                            height: _chipHeight,
                                            style: style,
                                            onEventTap: onEventTap,
                                          ),
                                        ),
                                    ],
                                  ),
                          if (overflow > 0)
                            Semantics(
                              button: true,
                              label: '$overflow more events',
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _openSheet(context, t, mode),
                                child: SizedBox(
                                  key: EdenSchedulerV3Month.moreKey(date),
                                  height: _overflowHeight,
                                  child: Center(
                                    child: Text(
                                      shortCount
                                          ? '+$overflow'
                                          : '+$overflow more',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      style: edenPhoneText(
                                        12,
                                        FontWeight.w600,
                                        t.accentTextOn(fill ?? t.bg, mode),
                                      ),
                                    ),
                                  ),
                                ),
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
      },
    );
  }

  /// How many dots to draw: the most (up to [_maxDots]) whose rows, with the
  /// "+N more" row when some are left out, fit [available]. A cell with no
  /// room for any draws one row of dots and lets the clip take the rest.
  int _dotCap({required int perRow, required double available}) {
    final int most = math.min(events.length, _maxDots);
    if (!available.isFinite) return most;
    for (int n = most; n >= 1; n--) {
      final double rows = (n / perRow).ceil() * _dotBox;
      final double more = n < events.length ? _overflowHeight : 0;
      if (rows + more <= available) return n;
    }
    return math.min(events.length, perRow);
  }

  void _openSheet(BuildContext context, EdenBrandTokens t, Brightness mode) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(EdenRadii.lg)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(EdenSpacing.space4),
                child: Text(
                  'Events on ${date.month}/${date.day}/${date.year}',
                  style: edenPhoneText(16, FontWeight.w700, t.text),
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(
                    EdenSpacing.space4,
                    0,
                    EdenSpacing.space4,
                    EdenSpacing.space4,
                  ),
                  itemCount: events.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: EdenSpacing.space2),
                  itemBuilder: (BuildContext context, int i) => _SheetRow(
                    event: events[i],
                    style: style,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onEventTap?.call(events[i]);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One event in a cell with room for words: a lane tint with a 4px edge.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.event,
    required this.height,
    required this.style,
    required this.onEventTap,
  });

  final EdenSchedulerEvent event;
  final double height;
  final EdenSchedulerV3Style style;
  final ValueChanged<EdenSchedulerEvent>? onEventTap;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      event.color,
      tokens: t,
      mode: Theme.of(context).brightness,
      lanes: style.lanes,
    );
    return GestureDetector(
      onTap: onEventTap == null ? null : () => onEventTap!(event),
      child: DecoratedBox(
        key: EdenSchedulerV3Month.chipKey(event.id),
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
            // The 4px edge is drawn inside the box, not around the child: the
            // words start one gap clear of it.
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
                style: edenPhoneText(12, FontWeight.w600, t.text, height: 1.1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One event in a cell too narrow for words: a dot in the lane colour.
///
/// An indicator, not a target: no tap of its own (the day cell is the 48px
/// target), and its label is announced as part of the day.
class _Dot extends StatelessWidget {
  const _Dot({required this.event, required this.style});

  final EdenSchedulerEvent event;
  final EdenSchedulerV3Style style;

  @override
  Widget build(BuildContext context) {
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      event.color,
      tokens: context.edenBrandTokens,
      mode: Theme.of(context).brightness,
      lanes: style.lanes,
    );
    return Semantics(
      label: 'Event: ${event.title}',
      child: Padding(
        padding: const EdgeInsets.all(_kDotInset),
        child: DecoratedBox(
          key: EdenSchedulerV3Month.dotKey(event.id),
          decoration: BoxDecoration(color: lane.edge, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
      ),
    );
  }
}

/// One event in the overflow sheet: a lane block at least 48 tall.
class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.event,
    required this.style,
    required this.onTap,
  });

  final EdenSchedulerEvent event;
  final EdenSchedulerV3Style style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      event.color,
      tokens: t,
      mode: mode,
      lanes: style.lanes,
    );
    final Color muted = t.mutedTextOn(lane.tint, mode);
    return DecoratedBox(
      key: EdenSchedulerV3Month.sheetRowKey(event.id),
      decoration: BoxDecoration(
        color: lane.tint,
        borderRadius: BorderRadius.circular(EdenRadii.md),
        border: Border(
          left: BorderSide(color: lane.edge, width: kEdenLaneEdgeWidth),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(EdenRadii.md),
          overlayColor: edenNeutralOverlay(t),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                EdenSpacing.space3 + kEdenLaneEdgeWidth,
                EdenSpacing.space2,
                EdenSpacing.space3,
                EdenSpacing.space2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    event.title,
                    style: edenPhoneText(14, FontWeight.w700, t.text),
                  ),
                  if (event.description != null)
                    Text(
                      event.description!,
                      style: edenPhoneText(12, FontWeight.w500, muted),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
