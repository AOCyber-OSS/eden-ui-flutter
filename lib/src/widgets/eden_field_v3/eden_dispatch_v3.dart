import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_selection.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_dispatch_page.dart';
import '../eden_empty_state.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_models.dart';
import 'eden_field_v3_style.dart';
import 'eden_scheduler_v3_lane.dart';
import 'eden_scheduler_v3_status.dart';
import 'eden_status_label.dart';

/// The height of the Map / AI sheet the two-zone layout opens, as in v2.
const double _kDrawerHeight = 500;

/// The inset of the selected tab inside its track (the shell's segments).
const double _kTrackInset = 2;

/// The vertical padding of the count pill beside "Open Work".
const double _kPillInset = 2;

/// The width of the card that follows a finger while it is dragged, as in v2.
const double _kFeedbackWidth = 320;

/// The dispatch page in the Eden UI v3 look (eden-ui-flutter#80): a crew board
/// by lane, and beside it a NEUTRAL column of unassigned work.
///
/// ```
///  Schedule                          │ Open Work  (5)
///  ┃ Crew A   ┃ Crew B   ┃ Crew C    │ ┃ AC not cooling      ● Critical
///  ┃ AC tune… ┃ Toilet…  │           │ ┃ Patel residence
///  └──────────┴──────────┴───────    │ ┃ 12 Elm Ct
///                                    │ ┃ ⏱ 1h 30m              ● Pending
/// ```
///
/// `EdenDispatchPage` builds this itself when the ambient theme carries an
/// [EdenFieldV3Style] (the marker the sync indicator and the signature page
/// use: the page is a field page with no data of its own for the scheduler
/// extension to carry). An app never places one by hand. The page's data,
/// callbacks and breakpoints (1280, 1024) are the v2 page's, and so are its
/// words.
///
///  * A CREW COLUMN's header is a lane tint with a 4px edge in the crew's
///    colour, and a scheduled chip is a lane block (the event's colour, else
///    its crew's): the scheduler's rules ([edenSchedulerV3LaneColors]). The
///    hand-picked tints come from [lanes], which the page reads from an
///    `EdenSchedulerV3Style` when that is attached too.
///  * UNASSIGNED WORK is a column on the elevated surface, a count beside its
///    title. A card is on the surface with a stone edge (no lane yet), at least
///    48 tall and wholly a button. STATUS and URGENCY are each a dot plus
///    words ([EdenStatusLabel]).
///  * NO GOLD: the page has no main action to give the one gold fill to. The
///    Map / AI button under 1280 is a utility, drawn on the surface with a
///    hairline; selection and the drop highlight are the neutral fill.
///  * Under 1024 the tabs are the shell's mode segments (a track in elevated,
///    48 tall, the current one neutral).
///
/// Dragging a card onto a crew column, the crew sheet under 1024 and the skill
/// gate (`EdenDispatchPage.defaultCrewCanHandle`) work as in v2.
class EdenDispatchPageV3 extends StatelessWidget {
  const EdenDispatchPageV3({
    required this.page,
    this.lanes = kEdenFieldLanes,
    super.key,
  });

  /// The key of [crewId]'s column header (the lane tint with its 4px edge).
  static Key crewKey(String crewId) =>
      ValueKey<String>('eden-dispatch-v3-crew-$crewId');

  /// The key of [crewId]'s drop target (the decorated column).
  static Key columnKey(String crewId) =>
      ValueKey<String>('eden-dispatch-v3-column-$crewId');

  /// The key of [eventId]'s chip.
  static Key chipKey(String eventId) =>
      ValueKey<String>('eden-dispatch-v3-chip-$eventId');

  /// The key of [itemId]'s card.
  static Key cardKey(String itemId) =>
      ValueKey<String>('eden-dispatch-v3-card-$itemId');

  /// The key of [itemId]'s card edge.
  static Key cardEdgeKey(String itemId) =>
      ValueKey<String>('eden-dispatch-v3-card-edge-$itemId');

  /// The key of the unassigned-work column.
  static const Key queueKey = ValueKey<String>('eden-dispatch-v3-queue');

  /// The key of the count beside "Open Work".
  static const Key countKey = ValueKey<String>('eden-dispatch-v3-count');

  /// The key of [crewId]'s row in the crew sheet.
  static Key assignKey(String crewId) =>
      ValueKey<String>('eden-dispatch-v3-assign-$crewId');

  /// The v2 page this draws, for its data and callbacks.
  final EdenDispatchPage page;

  /// The lanes with a hand-picked tint.
  final List<EdenFieldLane> lanes;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final VerticalDivider divider = VerticalDivider(
          width: 1,
          thickness: 1,
          color: t.border,
        );
        if (c.maxWidth >= 1280) {
          // breakpoint: 1280 — dispatch full-desktop tier
          return Row(
            children: <Widget>[
              Expanded(
                flex: 5,
                child: _CrewBoard(page: page, lanes: lanes),
              ),
              divider,
              Expanded(
                flex: 3,
                child: _Queue(page: page, lanes: lanes),
              ),
              divider,
              Expanded(flex: 4, child: _SideZones(page: page)),
            ],
          );
        }
        if (c.maxWidth >= 1024) {
          // breakpoint: 1024 — dispatch tablet-landscape tier
          return Stack(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: _CrewBoard(page: page, lanes: lanes),
                  ),
                  divider,
                  Expanded(
                    flex: 3,
                    child: _Queue(page: page, lanes: lanes),
                  ),
                ],
              ),
              if (page.showMapZone || page.showAiZone)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.extended(
                    key: const Key('dispatch-floating-drawer'),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => SizedBox(
                        height: _kDrawerHeight,
                        child: _SideZones(page: page),
                      ),
                    ),
                    // A utility, not the main action: the surface and a
                    // hairline, page text. Not gold, and not the theme's fill.
                    backgroundColor: t.surface,
                    foregroundColor: t.text,
                    elevation: 0,
                    focusElevation: 0,
                    hoverElevation: 0,
                    highlightElevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(kEdenControlRadius),
                      side: BorderSide(color: t.border),
                    ),
                    icon: const Icon(Icons.map),
                    label: Text(
                      'Map / AI',
                      style: edenPhoneText(14, FontWeight.w700, t.text),
                    ),
                  ),
                ),
            ],
          );
        }
        return _Tabbed(page: page, lanes: lanes);
      },
    );
  }
}

/// The Map and AI zones, one over the other, as in v2.
class _SideZones extends StatelessWidget {
  const _SideZones({required this.page});

  final EdenDispatchPage page;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return Column(
      children: <Widget>[
        if (page.showMapZone) Expanded(child: _MapZone(page: page)),
        if (page.showMapZone && page.showAiZone)
          Divider(height: 1, thickness: 1, color: t.border),
        if (page.showAiZone) Expanded(child: _AiZone(page: page)),
      ],
    );
  }
}

class _MapZone extends StatelessWidget {
  const _MapZone({required this.page});

  final EdenDispatchPage page;

  @override
  Widget build(BuildContext context) {
    final EdenDispatchMapSlot? slot = page.data.mapSlot;
    if (slot == null) {
      return const EdenEmptyState(
        title: 'Map provider not configured',
        description: 'Wire EdenDispatchMapSlot.builder to enable the map.',
      );
    }
    return slot.builder(context, page.data);
  }
}

class _AiZone extends StatelessWidget {
  const _AiZone({required this.page});

  final EdenDispatchPage page;

  @override
  Widget build(BuildContext context) {
    final EdenDispatchAiSlot? slot = page.data.aiSlot;
    if (slot == null) {
      return const EdenEmptyState(title: 'AI assistant not configured');
    }
    return slot.builder(context, page.data);
  }
}

/// Under 1024: the shell's mode segments over the zones, one at a time.
class _Tabbed extends StatelessWidget {
  const _Tabbed({required this.page, required this.lanes});

  final EdenDispatchPage page;
  final List<EdenFieldLane> lanes;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final List<Tab> tabs = <Tab>[
      const Tab(height: kEdenPhoneMinTarget, text: 'Schedule'),
      const Tab(height: kEdenPhoneMinTarget, text: 'Queue'),
      if (page.showMapZone) const Tab(height: kEdenPhoneMinTarget, text: 'Map'),
      if (page.showAiZone) const Tab(height: kEdenPhoneMinTarget, text: 'AI'),
    ];
    final List<Widget> views = <Widget>[
      _CrewBoard(page: page, lanes: lanes),
      _Queue(page: page, lanes: lanes, isTabbed: true),
      if (page.showMapZone) _MapZone(page: page),
      if (page.showAiZone) _AiZone(page: page),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              EdenSpacing.space4,
              EdenSpacing.space1,
              EdenSpacing.space4,
              EdenSpacing.space2,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.elevated,
                borderRadius: BorderRadius.circular(kEdenControlRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_kTrackInset),
                child: TabBar(
                  tabs: tabs,
                  indicator: BoxDecoration(
                    color: edenNeutralSelectedFill(t),
                    borderRadius: BorderRadius.circular(EdenRadii.md),
                    border: Border.all(color: t.border),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: t.text,
                  unselectedLabelColor: t.textSecondary,
                  labelStyle: edenPhoneText(14, FontWeight.w700, t.text),
                  unselectedLabelStyle: edenPhoneText(
                    14,
                    FontWeight.w500,
                    t.textSecondary,
                  ),
                  overlayColor: edenNeutralOverlay(t),
                  splashBorderRadius: BorderRadius.circular(EdenRadii.md),
                ),
              ),
            ),
          ),
          Expanded(child: TabBarView(children: views)),
        ],
      ),
    );
  }
}

/// The crew board: a column per crew, as lanes.
class _CrewBoard extends StatelessWidget {
  const _CrewBoard({required this.page, required this.lanes});

  final EdenDispatchPage page;
  final List<EdenFieldLane> lanes;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final List<EdenSchedulerResource> crews = page.data.scheduler.crewResources;
    if (crews.isEmpty) {
      return const EdenEmptyState(
        title: 'No crews configured',
        description: 'Add crews to start dispatching work.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(EdenSpacing.space3),
          child: Text(
            'Schedule',
            style: edenPhoneText(16, FontWeight.w700, t.text),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final EdenSchedulerResource crew in crews)
                    _CrewColumn(crew: crew, page: page, lanes: lanes),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CrewColumn extends StatelessWidget {
  const _CrewColumn({
    required this.crew,
    required this.page,
    required this.lanes,
  });

  final EdenSchedulerResource crew;
  final EdenDispatchPage page;
  final List<EdenFieldLane> lanes;

  static const double _columnWidth = 220;
  static const int _dayStartHour = 7;

  DateTime _slotTimeFromDropPosition(double dropY) {
    final DateTime base = page.data.scheduler.controller.focusedDate;
    final TimeOfDay start =
        page.data.scheduler.dayStart ??
        const TimeOfDay(hour: _dayStartHour, minute: 0);
    // 1pt = 1 minute by convention, as in v2.
    final int minutes = dropY.clamp(0, 720).toInt();
    return DateTime(
      base.year,
      base.month,
      base.day,
      start.hour,
      start.minute,
    ).add(Duration(minutes: minutes));
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      crew.color,
      tokens: t,
      mode: mode,
      lanes: lanes,
    );
    final List<EdenSchedulerEvent> events = page.data.scheduler.events
        .where(
          (EdenSchedulerEvent e) => e.resourceIds?.contains(crew.id) ?? false,
        )
        .toList();
    final Color muted = t.mutedTextOn(lane.tint, mode);

    return SizedBox(
      width: _columnWidth,
      child: DragTarget<EdenDispatchWorkItem>(
        onWillAcceptWithDetails: (DragTargetDetails<EdenDispatchWorkItem> d) =>
            EdenDispatchPage.defaultCrewCanHandle(crew, d.data),
        onAcceptWithDetails: (DragTargetDetails<EdenDispatchWorkItem> d) {
          final RenderBox box = context.findRenderObject()! as RenderBox;
          final Offset local = box.globalToLocal(d.offset);
          page.onDispatchAssignment(
            EdenDispatchAssignment(
              workItemId: d.data.id,
              crewResourceId: crew.id,
              scheduledStart: _slotTimeFromDropPosition(local.dy),
              scheduledDuration: d.data.estimatedDuration,
            ),
          );
        },
        builder:
            (
              BuildContext context,
              List<EdenDispatchWorkItem?> candidate,
              List<dynamic> rejected,
            ) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: EdenSpacing.space1,
                ),
                child: DecoratedBox(
                  key: EdenDispatchPageV3.columnKey(crew.id),
                  decoration: BoxDecoration(
                    // The drop highlight is the neutral fill, never gold.
                    color: candidate.isNotEmpty
                        ? edenNeutralSelectedFill(t)
                        : null,
                    border: Border.all(color: t.border),
                    borderRadius: BorderRadius.circular(EdenRadii.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      DecoratedBox(
                        key: EdenDispatchPageV3.crewKey(crew.id),
                        decoration: BoxDecoration(
                          color: lane.tint,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(EdenRadii.md - 1),
                          ),
                          border: Border(
                            left: BorderSide(
                              color: lane.edge,
                              width: kEdenLaneEdgeWidth,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            kEdenLaneEdgeWidth + EdenSpacing.space2,
                            EdenSpacing.space2,
                            EdenSpacing.space2,
                            EdenSpacing.space2,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                crew.name,
                                style: edenPhoneText(
                                  13,
                                  FontWeight.w700,
                                  t.text,
                                ),
                              ),
                              if (crew.crew != null && crew.crew!.isNotEmpty)
                                Text(
                                  crew.crew!.join(', '),
                                  style: edenPhoneText(
                                    12,
                                    FontWeight.w500,
                                    muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(EdenSpacing.space2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            if (events.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: EdenSpacing.space2,
                                ),
                                child: Text(
                                  'No scheduled jobs',
                                  style: edenPhoneText(
                                    12,
                                    FontWeight.w500,
                                    t.textMuted,
                                  ),
                                ),
                              )
                            else
                              for (final EdenSchedulerEvent e in events)
                                _Chip(event: e, crew: crew, lanes: lanes),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
      ),
    );
  }
}

/// One scheduled job in a crew column: a lane block with its start time.
class _Chip extends StatelessWidget {
  const _Chip({required this.event, required this.crew, required this.lanes});

  final EdenSchedulerEvent event;
  final EdenSchedulerResource crew;
  final List<EdenFieldLane> lanes;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      event.color ?? crew.color,
      tokens: t,
      mode: mode,
      lanes: lanes,
    );
    final String clock = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(event.start),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: EdenSpacing.space1),
      child: DecoratedBox(
        key: EdenDispatchPageV3.chipKey(event.id),
        decoration: BoxDecoration(
          color: lane.tint,
          borderRadius: BorderRadius.circular(EdenRadii.sm),
          border: Border(
            left: BorderSide(color: lane.edge, width: kEdenLaneEdgeWidth),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            kEdenLaneEdgeWidth + EdenSpacing.space2,
            EdenSpacing.space2,
            EdenSpacing.space2,
            EdenSpacing.space2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: edenPhoneText(12, FontWeight.w700, t.text),
              ),
              Text(
                clock,
                style: edenPhoneText(
                  12,
                  FontWeight.w500,
                  t.mutedTextOn(lane.tint, mode),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The unassigned work: a neutral column.
class _Queue extends StatelessWidget {
  const _Queue({
    required this.page,
    required this.lanes,
    this.isTabbed = false,
  });

  final EdenDispatchPage page;
  final List<EdenFieldLane> lanes;
  final bool isTabbed;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenDispatchWorkQueue queue = page.data.queue;
    return DecoratedBox(
      key: EdenDispatchPageV3.queueKey,
      decoration: BoxDecoration(color: t.elevated),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(EdenSpacing.space3),
            child: Row(
              children: <Widget>[
                Text(
                  'Open Work',
                  style: edenPhoneText(16, FontWeight.w700, t.text),
                ),
                const SizedBox(width: EdenSpacing.space2),
                DecoratedBox(
                  key: EdenDispatchPageV3.countKey,
                  decoration: BoxDecoration(
                    color: edenNeutralSelectedFill(t),
                    borderRadius: BorderRadius.circular(EdenRadii.full),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: EdenSpacing.space2,
                      vertical: _kPillInset,
                    ),
                    child: Text(
                      '${queue.items.length}',
                      style: edenPhoneText(12, FontWeight.w700, t.text),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (queue.headerSlot != null) queue.headerSlot!,
          Expanded(
            child: queue.items.isEmpty
                ? const EdenEmptyState(title: 'No open work')
                : ListView.builder(
                    itemCount: queue.items.length,
                    itemBuilder: (BuildContext context, int i) {
                      final EdenDispatchWorkItem item = queue.items[i];
                      final _Card card = _Card(
                        item: item,
                        onTap: () {
                          if (isTabbed) {
                            _showAssignMenu(context, item);
                          } else {
                            queue.onItemTap?.call(item.id);
                          }
                        },
                      );
                      if (isTabbed) return card;
                      return LongPressDraggable<EdenDispatchWorkItem>(
                        key: Key('work-item-drag-${item.id}'),
                        data: item,
                        feedback: Material(
                          type: MaterialType.transparency,
                          child: SizedBox(
                            width: _kFeedbackWidth,
                            child: _Card(item: item, onTap: () {}),
                          ),
                        ),
                        childWhenDragging: Opacity(opacity: 0.3, child: card),
                        child: card,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAssignMenu(
    BuildContext context,
    EdenDispatchWorkItem item,
  ) async {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final List<EdenSchedulerResource> crews = page.data.scheduler.crewResources;
    final EdenSchedulerResource? selected =
        await showModalBottomSheet<EdenSchedulerResource>(
          context: context,
          backgroundColor: t.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(EdenRadii.lg),
            ),
          ),
          builder: (BuildContext sheetContext) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(EdenSpacing.space4),
              children: <Widget>[
                for (final EdenSchedulerResource crew in crews)
                  if (EdenDispatchPage.defaultCrewCanHandle(crew, item))
                    _AssignRow(
                      crew: crew,
                      tokens: t,
                      mode: mode,
                      lanes: lanes,
                      onTap: () => Navigator.of(sheetContext).pop(crew),
                    ),
              ],
            ),
          ),
        );
    if (selected != null) {
      page.onDispatchAssignment(
        EdenDispatchAssignment(
          workItemId: item.id,
          crewResourceId: selected.id,
          scheduledStart: page.data.scheduler.controller.focusedDate,
          scheduledDuration: item.estimatedDuration,
        ),
      );
    }
  }
}

/// One crew in the sheet that assigns a card: a lane block at least 48 tall.
class _AssignRow extends StatelessWidget {
  const _AssignRow({
    required this.crew,
    required this.tokens,
    required this.mode,
    required this.lanes,
    required this.onTap,
  });

  final EdenSchedulerResource crew;
  final EdenBrandTokens tokens;
  final Brightness mode;
  final List<EdenFieldLane> lanes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ({Color edge, Color tint}) lane = edenSchedulerV3LaneColors(
      crew.color,
      tokens: tokens,
      mode: mode,
      lanes: lanes,
    );
    final Color muted = tokens.mutedTextOn(lane.tint, mode);
    return Padding(
      padding: const EdgeInsets.only(bottom: EdenSpacing.space2),
      child: DecoratedBox(
        key: EdenDispatchPageV3.assignKey(crew.id),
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
            overlayColor: edenNeutralOverlay(tokens),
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
                      crew.name,
                      style: edenPhoneText(14, FontWeight.w700, tokens.text),
                    ),
                    if (crew.crew != null && crew.crew!.isNotEmpty)
                      Text(
                        crew.crew!.join(', '),
                        style: edenPhoneText(12, FontWeight.w500, muted),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One piece of unassigned work: a card on the surface with a stone edge (it
/// has no lane yet), at least 48 tall, wholly a button.
class _Card extends StatelessWidget {
  const _Card({required this.item, required this.onTap});

  final EdenDispatchWorkItem item;
  final VoidCallback onTap;

  static EdenFieldStatus _statusTone(EdenDispatchWorkItemStatus s) {
    switch (s) {
      case EdenDispatchWorkItemStatus.pending:
        return EdenFieldStatus.waiting;
      case EdenDispatchWorkItemStatus.assigned:
        return EdenFieldStatus.scheduled;
      case EdenDispatchWorkItemStatus.inProgress:
        return EdenFieldStatus.inProgress;
      case EdenDispatchWorkItemStatus.completed:
        return EdenFieldStatus.done;
    }
  }

  /// `inProgress` is read as the words `in_progress` is, `In Progress`.
  static String _statusWords(EdenDispatchWorkItemStatus s) =>
      edenSchedulerV3StatusWords(
        s.name.replaceAllMapped(
          RegExp('[A-Z]'),
          (Match m) => '_${m[0]!.toLowerCase()}',
        ),
      );

  static EdenFieldStatus _urgencyTone(String urgency) {
    switch (urgency) {
      case 'low':
        return EdenFieldStatus.scheduled;
      case 'medium':
        return EdenFieldStatus.inProgress;
      case 'high':
      case 'critical':
        return EdenFieldStatus.urgent;
      default:
        return EdenFieldStatus.waiting;
    }
  }

  /// The words `EdenUrgencyBadge` draws: Low, Medium, High, Critical, and any
  /// other string verbatim.
  static String _urgencyWords(String urgency) {
    switch (urgency) {
      case 'low':
        return 'Low';
      case 'medium':
        return 'Medium';
      case 'high':
        return 'High';
      case 'critical':
        return 'Critical';
      default:
        return urgency;
    }
  }

  static String _duration(Duration d) {
    final int h = d.inHours;
    final int m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final BorderRadius radius = BorderRadius.circular(EdenRadii.md);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: EdenSpacing.space3,
        vertical: EdenSpacing.space1,
      ),
      child: DecoratedBox(
        key: EdenDispatchPageV3.cardKey(item.id),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: radius,
          border: Border.all(color: t.border),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              overlayColor: edenNeutralOverlay(t),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kEdenPhoneMinTarget,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      DecoratedBox(
                        key: EdenDispatchPageV3.cardEdgeKey(item.id),
                        decoration: BoxDecoration(
                          color: edenFieldNoLaneEdge(
                            Theme.of(context).brightness,
                          ),
                        ),
                        child: const SizedBox(width: kEdenLaneEdgeWidth),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(EdenSpacing.space3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: edenPhoneText(
                                        14,
                                        FontWeight.w700,
                                        t.text,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: EdenSpacing.space2),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 110,
                                    ),
                                    child: EdenStatusLabel(
                                      status: _urgencyTone(item.urgency),
                                      label: _urgencyWords(item.urgency),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: EdenSpacing.space1),
                              Text(
                                item.customerName,
                                style: edenPhoneText(
                                  12,
                                  FontWeight.w500,
                                  t.textSecondary,
                                ),
                              ),
                              Text(
                                item.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: edenPhoneText(
                                  12,
                                  FontWeight.w500,
                                  t.textMuted,
                                ),
                              ),
                              const SizedBox(height: EdenSpacing.space1),
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.schedule,
                                    size: 12,
                                    color: t.textMuted,
                                  ),
                                  const SizedBox(width: EdenSpacing.space1),
                                  Text(
                                    _duration(item.estimatedDuration),
                                    style: edenPhoneText(
                                      12,
                                      FontWeight.w500,
                                      t.textMuted,
                                    ),
                                  ),
                                  const Spacer(),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 120,
                                    ),
                                    child: EdenStatusLabel(
                                      status: _statusTone(item.status),
                                      label: _statusWords(item.status),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
  }
}
