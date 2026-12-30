// Co-located stories for [EdenAvailabilitySlots] — `component_id:
// list/availability-slots`.
//
// FIXTURE 09 IS THE SOURCE, with two stated exceptions. From eden-biz
// `origin/main` at `go/internal/agentintent/testdata/`:
//
//   populated  -> 09-find_availability-populated.json, verbatim: fourteen
//                 half-hour slots, 09:00-12:00 and 13:00-17:00, `book` granted
//   read-only  -> 09, with `intent.actions` emptied
//   narrow     -> 09 at 390, where the slots have to wrap into rows
//   selected   -> SYNTHETIC; see below
//   empty      -> SYNTHETIC; eden-biz records no empty-availability case
//
// EXCEPTION 1, `empty`. eden-biz records an empty case for appointments
// (fixture 02) and not for availability, so `slots: []` is constructed. It is
// the state where a renderer's failure mode and its success mode look
// identical — a card that draws nothing is indistinguishable from a card that
// failed to draw — so it needs a baseline even though no recording produces
// it. The day and timezone the payload echoes back stay on screen: that is
// the context the tool chose to send an empty answer with.
//
// EXCEPTION 2, `selected`. The payload cannot say which slot the user has
// picked: selection is the caller's, handed to the card as `selectedStartAt`.
// The state is a fact about the CARD, and it is the one place the neutral
// selected fill (never the gold) is drawn on this surface, so it takes a
// baseline of its own. Which slot is picked is arbitrary (10:00); what is
// pinned is how it looks.
//
// THE LUNCH GAP IS THE FIXTURE'S. Fixture 09 sends nothing between 12:00 and
// 13:00, and the `populated` baseline shows the gap as a gap: no slot is
// invented where the tool sent none.
//
// THE CALLER'S WORDS ARE THE STORY'S. The empty sentence is not in the payload
// and not in the widget (`emptyText` is required), so these stories supply it,
// the way a consumer would.
//
// INPUT MODALITY IS LEFT AT THE DEFAULT, deliberately, and the default is the
// strict one: touch, so `expectUiSane` holds every slot to 48dp.
library;

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import 'agent_intent_data.dart';
import 'eden_availability_slots.dart';

EdenAvailabilitySlot _half(int hour, int minute) => EdenAvailabilitySlot(
  startAt: DateTime.utc(2030, 1, 7, hour, minute),
  endAt: DateTime.utc(
    2030,
    1,
    7,
    hour,
    minute,
  ).add(const Duration(minutes: 30)),
);

/// FIXTURE 09's `intent.data`, verbatim: fourteen half-hour slots.
final EdenAvailabilitySlotsData kFixtureAvailabilityPopulated =
    EdenAvailabilitySlotsData(
      date: DateTime.utc(2030, 1, 7),
      timezone: 'UTC',
      slots: <EdenAvailabilitySlot>[
        for (int m = 9 * 60; m < 12 * 60; m += 30) _half(m ~/ 60, m % 60),
        for (int m = 13 * 60; m < 17 * 60; m += 30) _half(m ~/ 60, m % 60),
      ],
    );

/// SYNTHETIC — see the header. The same day with nothing bookable.
final EdenAvailabilitySlotsData kFixtureAvailabilityEmpty =
    EdenAvailabilitySlotsData(
      date: DateTime.utc(2030, 1, 7),
      timezone: 'UTC',
      slots: const <EdenAvailabilitySlot>[],
    );

/// FIXTURE 09's `intent.actions`, verbatim.
const List<EdenIntentAction> kFixtureAvailabilityActions = <EdenIntentAction>[
  EdenIntentAction(id: 'book', toolId: 'book_appointment'),
];

/// The story's own words for an empty day.
const String kFixtureAvailabilityEmptyText = 'No times are free on this day.';

final List<EdenStory> edenAvailabilitySlotsStories = <EdenStory>[
  /// FIXTURE 09. The ordinary answer: fourteen slots, `book` granted.
  EdenStory(
    id: 'list-availability-slots/populated',
    component: 'list-availability-slots',
    name: 'Populated',
    icon: Icons.event_available_outlined,
    knobs: const [],
    build: (BuildContext context, _) => EdenAvailabilitySlots(
      data: kFixtureAvailabilityPopulated,
      emptyText: kFixtureAvailabilityEmptyText,
      actions: kFixtureAvailabilityActions,
      // A callback IS supplied: a granted action with no callback renders
      // slots nobody can press.
      onAction: _noop,
    ),
  ),

  /// FIXTURE 09 WITH `intent.actions` EMPTIED — the withheld case.
  ///
  /// The same fourteen times, with no border and no press behaviour. The
  /// callback IS supplied: the slots are read-only because the payload
  /// granted nothing. The diff against `populated` is the entire visual
  /// record of "the payload decides".
  EdenStory(
    id: 'list-availability-slots/read-only',
    component: 'list-availability-slots',
    name: 'Read only',
    icon: Icons.lock_outline,
    knobs: const [],
    build: (BuildContext context, _) => EdenAvailabilitySlots(
      data: kFixtureAvailabilityPopulated,
      emptyText: kFixtureAvailabilityEmptyText,
      onAction: _noop,
    ),
  ),

  /// SYNTHETIC. The caller has picked the 10:00 slot: the neutral selected
  /// fill, never the gold.
  EdenStory(
    id: 'list-availability-slots/selected',
    component: 'list-availability-slots',
    name: 'Selected',
    icon: Icons.check_circle_outline,
    knobs: const [],
    build: (BuildContext context, _) => EdenAvailabilitySlots(
      data: kFixtureAvailabilityPopulated,
      emptyText: kFixtureAvailabilityEmptyText,
      actions: kFixtureAvailabilityActions,
      onAction: _noop,
      selectedStartAt: DateTime.utc(2030, 1, 7, 10, 0),
    ),
  ),

  /// SYNTHETIC. `slots: []` — a day with nothing bookable, stated.
  EdenStory(
    id: 'list-availability-slots/empty',
    component: 'list-availability-slots',
    name: 'Empty',
    icon: Icons.event_busy_outlined,
    knobs: const [],
    build: (BuildContext context, _) => EdenAvailabilitySlots(
      data: kFixtureAvailabilityEmpty,
      emptyText: kFixtureAvailabilityEmptyText,
      actions: kFixtureAvailabilityActions,
      onAction: _noop,
    ),
  ),

  /// FIXTURE 09 at 390 — the companion-app width.
  ///
  /// Fourteen slots wrapping into rows of two or three, which at the default
  /// 1280 sit in one or two rows and put no pressure on the wrap.
  EdenStory(
    id: 'list-availability-slots/narrow',
    component: 'list-availability-slots',
    name: 'Narrow',
    icon: Icons.smartphone_outlined,
    knobs: const [],
    viewportWidth: 390,
    build: (BuildContext context, _) => EdenAvailabilitySlots(
      data: kFixtureAvailabilityPopulated,
      emptyText: kFixtureAvailabilityEmptyText,
      actions: kFixtureAvailabilityActions,
      onAction: _noop,
    ),
  ),
];

/// A story is a render, not an interaction harness; the callback exists so
/// the granted state renders pressable slots.
void _noop(EdenIntentAction action, EdenAvailabilitySlot slot) {}
