// The fixture shared by the opt-in v3 scheduler stories (eden-ui-flutter#80):
// the list, the mobile composite and the swimlane draw the same few days of
// work, so the stories differ in the view and not in the data.
//
// The words are this fixture's, in English, because the v3 views own none:
// titles, places, people, truck names and status strings are the caller's, as
// they are in the field apps. The lane colours are the caller's too:
// kEdenFieldLanePalette stands in for the colour each truck is served with.
library;

import 'package:flutter/material.dart';

import '../../theme/brand/eden_field_tokens.dart';
import '../scheduler/scheduler_models.dart';

/// The day the stories call today: Saturday 16 May 2026.
final DateTime kEdenV3StoryToday = DateTime(2026, 5, 16);

/// A moment of May 2026.
DateTime edenV3StoryAt(int day, int hour, [int minute = 0]) =>
    DateTime(2026, 5, day, hour, minute);

/// The trucks: lane-1 green, then two lanes the library has no hand-picked
/// tint for.
const List<EdenSchedulerResource> kEdenV3StoryTrucks = <EdenSchedulerResource>[
  EdenSchedulerResource(
    id: 'truck-1',
    name: 'Truck 1',
    color: Color(0xFF4D7C0F),
  ),
  EdenSchedulerResource(
    id: 'truck-2',
    name: 'Truck 2',
    color: Color(0xFF1D4ED8),
  ),
  EdenSchedulerResource(
    id: 'truck-3',
    name: 'Truck 3',
    color: Color(0xFFB45309),
  ),
];

/// Yesterday, today and tomorrow. [allDay] adds the one all-day event, which
/// only the list draws as such; the time grid keeps it in its own row.
List<EdenSchedulerEvent> edenV3StoryEvents({bool allDay = false}) =>
    <EdenSchedulerEvent>[
      EdenSchedulerEvent(
        id: 'quote',
        title: 'Quote visit',
        start: edenV3StoryAt(15, 8),
        end: edenV3StoryAt(15, 9),
        status: 'completed',
        location: const EdenSchedulerLocation(name: 'Cedar Ln'),
        resourceIds: const <String>['truck-3'],
      ),
      EdenSchedulerEvent(
        id: 'heater',
        title: 'Replace water heater',
        start: edenV3StoryAt(16, 7, 30),
        end: edenV3StoryAt(16, 9),
        color: kEdenFieldLanePalette[0],
        status: 'in_progress',
        location: const EdenSchedulerLocation(name: 'Oak St, unit 4'),
        assignee: 'Dana',
        description: 'Oak St, unit 4',
        resourceIds: const <String>['truck-1'],
      ),
      EdenSchedulerEvent(
        id: 'panel',
        title: 'Panel upgrade',
        start: edenV3StoryAt(16, 10),
        end: edenV3StoryAt(16, 11, 30),
        color: kEdenFieldLanePalette[1],
        status: 'scheduled',
        location: const EdenSchedulerLocation(name: 'Birch Ave'),
        assignee: 'Priya',
        description: 'Birch Ave, 200 amp',
        resourceIds: const <String>['truck-2'],
      ),
      EdenSchedulerEvent(
        id: 'furnace',
        title: 'Furnace service',
        start: edenV3StoryAt(16, 12),
        end: edenV3StoryAt(16, 13, 30),
        color: kEdenFieldLanePalette[2],
        status: 'pending',
        location: const EdenSchedulerLocation(name: 'Elm Ct'),
        assignee: 'Marcus',
        description: 'Elm Ct, annual',
        resourceIds: const <String>['truck-3'],
      ),
      EdenSchedulerEvent(
        id: 'unassigned',
        title: 'Unassigned call',
        start: edenV3StoryAt(16, 14),
        end: edenV3StoryAt(16, 15, 30),
      ),
      EdenSchedulerEvent(
        id: 'boiler',
        title: 'Boiler install',
        start: edenV3StoryAt(17, 9),
        end: edenV3StoryAt(17, 12),
        color: kEdenFieldLanePalette[1],
        status: 'blocked',
        location: const EdenSchedulerLocation(name: 'Pine Rd'),
        assignee: 'Priya',
        resourceIds: const <String>['truck-1', 'truck-2'],
      ),
      if (allDay)
        EdenSchedulerEvent(
          id: 'inspection',
          title: 'Inspection day',
          start: edenV3StoryAt(17, 0),
          end: edenV3StoryAt(17, 23, 59),
          allDay: true,
          color: kEdenFieldLanePalette[0],
          status: 'scheduled',
        ),
    ];
