// Co-located stories for the Eden UI v3 primitives: EdenButton, EdenIconButton
// and EdenCard under EdenUiV3Style (eden-ui-flutter#88).
//
//   v3-primitives/buttons     every variant at md, the three sizes, icons
//                             and disabled, at 390. Loading is not drawn:
//                             its spinner never settles, so the harness
//                             cannot snapshot it; unit case 9 covers it
//   v3-primitives/icon-buttons  bordered and ghost, enabled and disabled
//   v3-primitives/cards       a title card, a title + subtitle card and a
//                             card with its own child, at 390
//   v3-primitives/banners     default, late and blocker banners, one with an
//                             action and one dismissible, at 390
//   v3-primitives/list-rows   rows with v3 avatars, status labels, a selected
//                             row and a long name, at 390
//
// Each story opts its own subtree in with `EdenUiV3Style.attachTo`, which is
// how an app opts a screen in. The words are this fixture's: the widgets own
// none.
//
// GOLDENS are generated and compared in CI on Linux only; new baselines
// are awaited in `kAwaitingCIBaseline` until the update_goldens dispatch
// lands them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../eden_button.dart';
import '../eden_avatar.dart';
import '../eden_banner.dart';
import '../eden_card.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../eden_field_v3/eden_status_label.dart';
import '../eden_field_v3/eden_checklist_row.dart';
import '../scheduler/scheduler_models.dart';
import 'eden_checklist_group.dart';
import 'eden_count_badge.dart';
import 'eden_field_job_card.dart';
import 'eden_list_row.dart';
import 'eden_next_step_dock.dart';
import 'eden_icon_button.dart';
import 'eden_offline_strip.dart';
import 'eden_payment_status.dart';
import 'eden_slot_choice.dart';
import 'eden_truck_day_board.dart';
import 'eden_truck_day_card.dart';
import 'eden_typed_signature.dart';
import 'eden_ui_v3_style.dart';

/// The `v3-primitives` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenV3PrimitivesStories = <EdenStory>[
  EdenStory(
    id: 'v3-primitives/buttons',
    component: 'v3-primitives',
    name: 'v3 buttons: variants, sizes, states',
    icon: Icons.smart_button_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Buttons()),
  ),
  EdenStory(
    id: 'v3-primitives/icon-buttons',
    component: 'v3-primitives',
    name: 'v3 icon buttons',
    icon: Icons.more_horiz,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _IconButtons()),
  ),
  EdenStory(
    id: 'v3-primitives/cards',
    component: 'v3-primitives',
    name: 'v3 cards',
    icon: Icons.crop_square,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Cards()),
  ),
  EdenStory(
    id: 'v3-primitives/banners',
    component: 'v3-primitives',
    name: 'v3 banners',
    icon: Icons.info_outline,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Banners()),
  ),
  EdenStory(
    id: 'v3-primitives/list-rows',
    component: 'v3-primitives',
    name: 'v3 list rows with avatars',
    icon: Icons.list,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Rows()),
  ),
  EdenStory(
    id: 'v3-primitives/next-step-dock',
    component: 'v3-primitives',
    name: 'v3 next-step dock (Round 6 phone boards)',
    icon: Icons.dock,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Docks()),
  ),
  EdenStory(
    id: 'v3-primitives/field-cards',
    component: 'v3-primitives',
    name: 'v3 offline strip, job card and checklist groups (Round 6 Job board)',
    icon: Icons.assignment_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _FieldCards()),
  ),
  EdenStory(
    id: 'v3-primitives/truck-day-board',
    component: 'v3-primitives',
    name: 'v3 day by truck (v3 Schedule phone board)',
    icon: Icons.view_week_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _TruckDay()),
  ),
  EdenStory(
    id: 'v3-primitives/booking',
    component: 'v3-primitives',
    name: 'v3 ranked slot picker and start times (v3 SlotPicker board)',
    icon: Icons.event_available_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Booking()),
  ),
  EdenStory(
    id: 'v3-primitives/pay',
    component: 'v3-primitives',
    name: 'v3 payment states and a disabled method (Round 6 Pay board)',
    icon: Icons.payments_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Pay()),
  ),
  EdenStory(
    id: 'v3-primitives/sign',
    component: 'v3-primitives',
    name: 'v3 typed signature (Round 6 Sign board)',
    icon: Icons.draw_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _Sign()),
  ),
  EdenStory(
    id: 'v3-primitives/crew-day',
    component: 'v3-primitives',
    name: 'v3 truck-day card and Places count badge (v3 CrewDay board)',
    icon: Icons.groups_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _V3(child: _CrewDay()),
  ),
];

void _noop() {}

/// Opts the story's subtree into v3, as an app would for one screen.
class _V3 extends StatelessWidget {
  const _V3({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: EdenUiV3Style.attachTo(Theme.of(context)),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: <Widget>[
      EdenButton(label: 'Start job', onPressed: _noop),
      EdenButton(
        label: 'Later',
        variant: EdenButtonVariant.secondary,
        onPressed: _noop,
      ),
      EdenButton(
        label: 'Remove',
        variant: EdenButtonVariant.danger,
        onPressed: _noop,
      ),
      EdenButton(
        label: 'Skip',
        variant: EdenButtonVariant.ghost,
        onPressed: _noop,
      ),
      EdenButton(label: 'Small', size: EdenButtonSize.sm, onPressed: _noop),
      EdenButton(label: 'Large', size: EdenButtonSize.lg, onPressed: _noop),
      EdenButton(
        label: 'Add part',
        icon: Icons.add,
        variant: EdenButtonVariant.secondary,
        onPressed: _noop,
      ),
      EdenButton(
        label: 'Next stop',
        trailingIcon: Icons.chevron_right,
        pill: true,
        onPressed: _noop,
      ),
      EdenButton(label: 'Not yet', disabled: true, onPressed: _noop),
      EdenButton(
        label: 'Finish job',
        size: EdenButtonSize.lg,
        fullWidth: true,
        onPressed: _noop,
      ),
    ],
  );
}

class _IconButtons extends StatelessWidget {
  const _IconButtons();

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 8,
    children: <Widget>[
      EdenIconButton(
        icon: Icons.more_horiz,
        semanticLabel: 'More',
        onPressed: _noop,
      ),
      EdenIconButton(
        icon: Icons.search,
        semanticLabel: 'Search',
        onPressed: _noop,
      ),
      EdenIconButton(
        icon: Icons.close,
        semanticLabel: 'Close',
        ghost: true,
        onPressed: _noop,
      ),
      EdenIconButton(icon: Icons.delete_outline, semanticLabel: 'Delete'),
    ],
  );
}

class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      EdenCard(title: 'Riverside Dental'),
      SizedBox(height: 12),
      EdenCard(
        title: 'Furnace tune-up',
        subtitle: '14 Elm St, 9:00 to 10:30',
        onTap: _noop,
      ),
      SizedBox(height: 12),
      EdenCard(
        child: Row(
          children: <Widget>[
            Expanded(child: Text('3 parts on the truck')),
            EdenButton(
              label: 'Check',
              size: EdenButtonSize.sm,
              variant: EdenButtonVariant.secondary,
              onPressed: _noop,
            ),
          ],
        ),
      ),
    ],
  );
}

class _Banners extends StatelessWidget {
  const _Banners();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      EdenBanner(
        message: 'Working offline. 3 changes waiting.',
        dismissible: false,
        actionLabel: 'View',
        onAction: _noop,
      ),
      SizedBox(height: 12),
      EdenBanner(
        message: 'Running 20 minutes late to Riverside Dental',
        variant: EdenBannerVariant.warning,
        dismissible: false,
      ),
      SizedBox(height: 12),
      EdenBanner(
        message: 'Gate code missing for 14 Elm St',
        variant: EdenBannerVariant.danger,
        dismissible: false,
      ),
      SizedBox(height: 12),
      EdenBanner(
        message: 'All changes synced',
        variant: EdenBannerVariant.success,
        onDismiss: _noop,
      ),
    ],
  );
}

class _Rows extends StatelessWidget {
  const _Rows();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      EdenListRow(
        leading: EdenAvatar(initials: 'MR'),
        title: 'Maria Ruiz',
        subtitle: 'Furnace tune-up, 9:00',
        trailing: EdenStatusLabel(
          status: EdenFieldStatus.inProgress,
          label: 'On site',
        ),
        onTap: _noop,
      ),
      EdenListRow(
        leading: EdenAvatar(initials: 'JT', status: EdenAvatarStatus.online),
        title: 'Jordan Tate',
        subtitle: 'Water heater install, 11:30',
        trailing: EdenStatusLabel(
          status: EdenFieldStatus.scheduled,
          label: 'Scheduled',
        ),
        selected: true,
        onTap: _noop,
      ),
      EdenListRow(
        leading: EdenAvatar(initials: 'AK', size: EdenAvatarSize.sm),
        title: 'Riverside Dental Associates of Greater Portland, second floor',
        subtitle: 'Annual inspection',
        trailing: Icon(Icons.chevron_right),
        onTap: _noop,
      ),
      EdenListRow(
        title: 'No crew assigned',
        subtitle: 'Drain cleaning, 2:00',
        trailing: EdenStatusLabel(
          status: EdenFieldStatus.urgent,
          label: 'Needs crew',
        ),
        divider: false,
      ),
    ],
  );
}

/// The dock as the Job, My Day and Pay boards draw it.
class _Docks extends StatelessWidget {
  const _Docks();

  static const EdenDockSideAction _places = EdenDockSideAction(
    icon: Icons.grid_view_outlined,
    semanticLabel: 'Places',
    onPressed: _noop,
  );

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      EdenNextStepDock(
        progress: EdenDockProgress(
          steps: <EdenDockStep>[
            EdenDockStep(EdenDockStepState.done, semanticLabel: 'Arrive, done'),
            EdenDockStep(EdenDockStepState.done, semanticLabel: 'Look, done'),
            EdenDockStep(
              EdenDockStepState.waiting,
              semanticLabel: 'Photos, waiting to sync',
            ),
            EdenDockStep(EdenDockStepState.current, semanticLabel: 'Sign, now'),
            EdenDockStep(EdenDockStepState.todo, semanticLabel: 'Pay, to do'),
            EdenDockStep(EdenDockStepState.todo, semanticLabel: 'Finish, to do'),
          ],
          label: 'Checklist',
          count: '3 of 6',
          next: 'Now: signature',
        ),
        note: EdenDockNote(
          'Needs the customer signature before payment',
          tone: EdenDockNoteTone.blocked,
        ),
        side: _places,
        primary: EdenDockAction(label: 'Get signature', onPressed: _noop),
      ),
      SizedBox(height: 16),
      EdenNextStepDock(
        note: EdenDockNote(
          'Next stop: Riverside Dental, 11:30',
          tone: EdenDockNoteTone.ready,
        ),
        side: _places,
        primary: EdenDockAction(label: 'Navigate', onPressed: _noop),
        secondary: EdenDockAction(label: 'Call', onPressed: _noop),
      ),
      SizedBox(height: 16),
      EdenNextStepDock(
        note: EdenDockNote('Waiting for the card reader'),
        side: _places,
        primary: EdenDockAction(label: 'Take payment'),
      ),
    ],
  );
}

/// The top of the Round 6 Job board: the offline strip, the job card, and
/// two phase cards, one open and one folded.
class _FieldCards extends StatelessWidget {
  const _FieldCards();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      EdenOfflineStrip(
        title: 'Working offline',
        detail: '3 changes waiting',
        actionLabel: 'View',
        onTap: _noop,
      ),
      Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            EdenFieldJobCard(
              status: EdenStatusLabel(
                status: EdenFieldStatus.inProgress,
                label: 'On site',
              ),
              statusMeta: 'Started 10:05',
              title: 'Riverside Dental',
              detail: '14 Elm St · 10:00–12:00',
              tag: EdenFieldJobTag(
                label: 'Truck 1',
                color: Color(0xFFB45309),
              ),
              tagMeta: 'Hannah, Marcus',
              actions: <Widget>[
                EdenButton(
                  label: 'Navigate',
                  variant: EdenButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: _noop,
                ),
                EdenButton(
                  label: 'Message',
                  variant: EdenButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: _noop,
                ),
              ],
            ),
            SizedBox(height: 16),
            EdenChecklistGroup(
              title: 'On Site',
              summary: '2 of 4',
              children: <Widget>[
                EdenChecklistRow(
                  label: 'Arrival photo',
                  checked: true,
                  onChanged: _noopBool,
                ),
                EdenChecklistRow(
                  label: 'Evaporator fan check',
                  checked: true,
                  onChanged: _noopBool,
                  requiredLabel: 'Required',
                ),
                EdenChecklistRow(
                  label: 'Replace evaporator fan motor',
                  checked: false,
                  onChanged: _noopBool,
                  requiredLabel: 'Required',
                  meta: 'Photo',
                ),
                EdenChecklistRow(
                  label: 'Box temperature after repair',
                  checked: false,
                  onChanged: _noopBool,
                ),
              ],
            ),
            SizedBox(height: 16),
            EdenChecklistGroup(
              title: 'Wrap-up',
              summary: '0 of 3',
              initiallyExpanded: false,
              children: <Widget>[SizedBox.shrink()],
            ),
          ],
        ),
      ),
    ],
  );
}

void _noopBool(bool _) {}

final DateTime _kDay = DateTime(2026, 12, 10);
DateTime _at(int h, [int m = 0]) => DateTime(2026, 12, 10, h, m);

/// The v3 Schedule phone board: three trucks, 7 AM to 5 PM, now at 9:40 (a
/// fixed time: the board never reads the clock), and an open slot.
class _TruckDay extends StatelessWidget {
  const _TruckDay();

  @override
  Widget build(BuildContext context) => EdenTruckDayBoard(
    day: _kDay,
    now: _at(9, 40),
    trucks: const <EdenSchedulerResource>[
      EdenSchedulerResource(id: 't2', name: 'Truck 2', color: Color(0xFF2563EB)),
      EdenSchedulerResource(id: 't3', name: 'Truck 3', color: Color(0xFF059669)),
      EdenSchedulerResource(id: 't4', name: 'Truck 4', color: Color(0xFFB45309)),
    ],
    laneMeta: (EdenSchedulerResource r) => switch (r.id) {
      't2' => 'Dana · 8 of 8 h',
      't3' => 'Tom · 20 min late',
      _ => 'Priya · 6.5 of 8 h',
    },
    events: <EdenSchedulerEvent>[
      EdenSchedulerEvent(
        id: 'heat',
        title: 'Heat pump install · day 2 of 3',
        assignee: 'Karen Thibodeau',
        start: _at(7, 30),
        end: _at(11, 30),
        resourceIds: const <String>['t2'],
      ),
      EdenSchedulerEvent(
        id: 'boiler',
        title: 'Boiler no-heat',
        start: _at(12, 15),
        end: _at(13, 15),
        resourceIds: const <String>['t2'],
      ),
      EdenSchedulerEvent(
        id: 'svc',
        title: 'Annual service',
        assignee: 'Mark Bouchard',
        start: _at(7, 30),
        end: _at(9),
        resourceIds: const <String>['t3'],
      ),
      EdenSchedulerEvent(
        id: 'filter',
        title: 'Furnace filter check',
        start: _at(10),
        end: _at(11, 15),
        resourceIds: const <String>['t3'],
      ),
      EdenSchedulerEvent(
        id: 'drain',
        title: 'Drain cleaning',
        assignee: 'Old Port Café',
        start: _at(13),
        end: _at(14, 30),
        resourceIds: const <String>['t3'],
      ),
      EdenSchedulerEvent(
        id: 'split',
        title: 'Mini-split clean',
        assignee: 'Robert Gagnon',
        start: _at(8),
        end: _at(9, 30),
        resourceIds: const <String>['t4'],
      ),
      EdenSchedulerEvent(
        id: 'noheat',
        title: 'No-heat call',
        assignee: 'Paul Nadeau',
        start: _at(10),
        end: _at(11, 30),
        resourceIds: const <String>['t4'],
      ),
    ],
    openSlots: <EdenTruckDaySlot>[
      EdenTruckDaySlot(
        truckId: 't4',
        start: _at(12),
        end: _at(13),
        label: '+ Book 12:00',
        onTap: _noop,
      ),
    ],
    onEventTap: (_) {},
  );
}

/// The v3 SlotPicker board: ranked choices, then start times.
class _Booking extends StatelessWidget {
  const _Booking();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      EdenSlotChoiceList(
        choices: const <EdenSlotChoice>[
          EdenSlotChoice(
            title: 'Priya Shah · Truck 4',
            when: 'Fri, Dec 11 · 9:30–11:00 AM',
            tag: 'Suggested',
            reason: 'Open morning, 12 min from the last stop',
          ),
          EdenSlotChoice(
            title: 'Tom Okafor · Truck 3',
            when: 'Fri, Dec 11 · 12:00–1:30 PM',
            reason: 'Same tech as her last visit',
          ),
          EdenSlotChoice(
            title: 'Dana Ruiz · Truck 2',
            when: 'Mon, Dec 14 · 8:00–9:30 AM',
            reason: 'First stop of the day',
          ),
          EdenSlotChoice(
            title: 'No truck yet',
            when: 'Pick a time window, assign later',
          ),
        ],
        selected: 0,
        onSelected: (_) {},
      ),
      const SizedBox(height: 16),
      EdenStartTimeGrid(
        times: const <EdenStartTime>[
          EdenStartTime(label: '8:00', sub: 'Robert Gagnon', available: false),
          EdenStartTime(label: '9:30', sub: 'Open'),
          EdenStartTime(label: '10:00', sub: 'Open'),
          EdenStartTime(label: '10:30', sub: 'Open'),
        ],
        selected: 1,
        onSelected: (_) {},
      ),
    ],
  );
}

/// The Round 6 Pay board: the three payment states and a method that can't
/// be used here.
class _Pay extends StatelessWidget {
  const _Pay();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const EdenPaymentStatus(
        tone: EdenPaymentTone.tap,
        title: 'Hold the card near the phone',
        amount: r'$412.00 · Kim Dyer',
        actionLabel: 'Key in card',
        onAction: _noop,
      ),
      const SizedBox(height: 12),
      const EdenPaymentStatus(
        tone: EdenPaymentTone.declined,
        title: 'Card declined',
        note: 'Visa ·· 4242 · declined by the bank at 2:14. Nothing was charged.',
      ),
      const SizedBox(height: 12),
      const EdenPaymentStatus(
        tone: EdenPaymentTone.paid,
        title: 'Payment collected',
        amount: r'$412.00 · Card',
      ),
      const SizedBox(height: 12),
      EdenSlotChoiceList(
        choices: const <EdenSlotChoice>[
          EdenSlotChoice(title: 'Card', when: 'Tap, insert or key in'),
          EdenSlotChoice(
            title: 'Tap to pay',
            when: 'Needs a card reader',
            enabled: false,
          ),
        ],
        selected: 0,
        onSelected: (_) {},
      ),
    ],
  );
}

/// The Round 6 Sign board's "Type name" mode.
class _Sign extends StatelessWidget {
  const _Sign();

  @override
  Widget build(BuildContext context) => EdenTypedSignature(
    nameLabel: 'Full name',
    name: 'Kim Dyer',
    onNameChanged: (_) {},
    agreeLabel: 'I agree that typing my name is my signature.',
    agreed: true,
    onAgreedChanged: (_) {},
  );
}

/// The v3 CrewDay board: one truck's day with a blocker, and the Places
/// account avatar with its count.
class _CrewDay extends StatelessWidget {
  const _CrewDay();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: EdenCountBadge(
          count: 1,
          semanticLabel: '1 new notification',
          child: EdenAvatar(initials: 'KT'),
        ),
      ),
      SizedBox(height: 16),
      EdenTruckDayCard(
        laneColor: Color(0xFF2563EB),
        title: 'Truck 2 · Karen Thibodeau',
        action: EdenButton(
          label: 'Open',
          size: EdenButtonSize.sm,
          variant: EdenButtonVariant.secondary,
          onPressed: _noop,
        ),
        meta: 'Heat pump install · day 2 of 3 · Checklist 24 of 48',
        progress: 0.5,
        progressLabel: '50% done',
        crew: <EdenTruckDayMember>[
          EdenTruckDayMember(
            name: 'Dana Ruiz · 2.6 h',
            status: EdenStatusLabel(
              status: EdenFieldStatus.inProgress,
              label: 'On site',
            ),
          ),
          EdenTruckDayMember(
            name: 'Cody Lavoie · 2.6 h',
            status: EdenStatusLabel(
              status: EdenFieldStatus.inProgress,
              label: 'On site',
            ),
            action: EdenButton(
              label: 'Reassign',
              size: EdenButtonSize.sm,
              variant: EdenButtonVariant.secondary,
              onPressed: _noop,
            ),
          ),
        ],
      ),
      SizedBox(height: 12),
      EdenTruckDayCard(
        laneColor: Color(0xFF7C3AED),
        title: 'Truck 1 · Zindle residence',
        meta: 'Gorham · 2nd floor runs 3 of 7 · Sam Pelletier lead',
        progress: 0.43,
        progressLabel: '43% done',
        banner: EdenBanner(
          message: 'Blocker 9:15 AM · waiting on the electrician',
          variant: EdenBannerVariant.danger,
          dismissible: false,
        ),
        crew: <EdenTruckDayMember>[
          EdenTruckDayMember(
            name: 'Sam Pelletier · 2.7 h',
            status: EdenStatusLabel(
              status: EdenFieldStatus.urgent,
              label: 'Blocked',
            ),
          ),
        ],
      ),
    ],
  );
}
