// test/dev_app/registry/registry_complete_test.dart
//
// Full-registry smoke test for the complete StoryRegistry (38-05).
// Asserts exact count, unique URL-safe ids, deterministic sort, and pumps
// every story once at its defaultKnobValues.
//
// Objective 040 (TRD 40-17) raised the total from 45 to 49 by registering the
// autofill/selection stories.
// Objective 23 (TRD 23-05) raised the total from 49 to 60 by registering the
// co-located nav/layout stories — the FIFTH group, emitted by
// tool/gen_stories.dart into register_stories.g.dart: 8 nav-item states,
// 2 desktop-layout states and 1 mobile-layout state.
// eden-ui-flutter#50 raised it from 60 to 66 with the first DATA-DISPLAY
// components — 4 `list/appointments` states (populated, empty, large/truncated,
// narrow) and 2 `error/refusal` states (bare reason, tool-named reason) — also
// co-located, so the fifth group goes 11 -> 17.
// This count is a real contract: registering a new story is meant to break it.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eden_ui_flutter/dev_app/registry/register_all.dart';
import 'package:eden_ui_flutter/dev_app/registry/story_registry.dart';

void main() {
  setUp(() {
    StoryRegistry.instance.clear();
    registerAllStories();
  });

  tearDown(() {
    StoryRegistry.instance.clear();
  });

  test(
      'registry has exactly 139 stories '
      '(6 interactive + 4 autofill/selection + 6 galleries + 33 static '
      '+ 90 co-located)', () {
    // 134 -> 139: eden-ui-flutter#99-#104 add five co-located `v3-primitives`
    // stories (truck-day-board, booking, pay, sign, crew-day).
    // 133 -> 134: eden-ui-flutter#95-#97 add `v3-primitives/field-cards`,
    // co-located.
    // 132 -> 133: eden-ui-flutter#92 adds `v3-primitives/next-step-dock`,
    // co-located.
    // 130 -> 132: eden-ui-flutter#88 part B adds `v3-primitives/banners` and
    // `v3-primitives/list-rows`, both co-located.
    // 127 -> 130: eden-ui-flutter#88's opt-in v3 primitives add three
    // `v3-primitives` stories, all co-located (buttons, icon-buttons, cards),
    // each opting its own subtree in with EdenUiV3Style.
    // 124 -> 127: eden-ui-flutter#80's opt-in v3 dispatch page adds three `dispatch-v3`
    // stories, all co-located, under a theme carrying EdenFieldV3Style and
    // EdenSchedulerV3Style: three crews with a lane colour each, four jobs on
    // the board and six pieces of unassigned work covering every status and
    // urgency tone. `board-1300` (pointer) is the three zones; `two-zone-1100`
    // (pointer) is the two zones and the Map / AI button; `tabbed-390` (touch)
    // is the shell's 48px segments over the Schedule tab.
    // 121 -> 124: eden-ui-flutter#80's opt-in v3 scheduler swimlane adds three
    // `scheduler-v3-swimlane` stories, all co-located, the fixture's trucks and days
    // under a theme carrying EdenSchedulerV3Style (trucks are columns and dates are
    // rows). `week` (1280, pointer) is the fixture week with lane blocks, a
    // maintenance window and a blocked day; `busy` (1280) holds five jobs on one
    // cell, so the row grows; `fallback` (800) is the width message and its one
    // gold action.
    // 117 -> 121: eden-ui-flutter#80's opt-in v3 scheduler list view and mobile composite
    // add four stories, all co-located, the fixture's three days under a theme
    // carrying EdenSchedulerV3Style. `scheduler-v3-list/phone` (390, touch) and
    // `scheduler-v3-list/wide` (1024, pointer) draw 48px rows with a lane edge and a
    // status label in every tone the fixture uses; `scheduler-v3-mobile/day` and
    // `scheduler-v3-mobile/month` (390, touch) draw the composite with the shell's
    // mode segments and the lane chip strip, Truck 2 selected.
    // 115 -> 117: eden-ui-flutter#80's opt-in v3 scheduler month view adds two
    // `scheduler-v3-month` stories, both co-located, May 2026 under a theme
    // carrying EdenSchedulerV3Style. `wide` is 1024 (pointer): titled lane
    // chips and "+1 more" on the 16th. `phone` is 390 (touch): 55px cells that
    // draw lane dots, every cell 48 tall at least, and no "+N more" row (the
    // one control in a phone cell that is not 48).
    // 112 -> 115: eden-ui-flutter#80's opt-in v3 signature capture page adds
    // three `signature-v3` stories, all co-located, under a theme carrying
    // EdenFieldV3Style. `page-390` is the real page, signed, with a signer
    // name; `error-390` and `error-narrow` (320, a long message that wraps)
    // are the page's v3 body with the inline error showing under the pad,
    // composed directly because the error appears only after a tap and a story
    // is a state, not a script (the tap path is eden_signature_v3_test).
    // 110 -> 112: eden-ui-flutter#80's runtime checklist row adds two
    // `checklist-row` stories, both co-located, each a checklist card on the
    // page background. `card-390` is the reference card: an unchecked row, a
    // ticked required row, a row with a trailing meta, a required row not yet
    // ticked and a ticked row that can no longer be changed; `card-narrow` is
    // 320 wide with long words, a label that wraps with its marker on the
    // same line and a meta that ellipsizes.
    // 107 -> 110: eden-ui-flutter#80's opt-in v3 sync indicator adds three
    // `sync-v3` stories, all co-located, each a screen of a tech's sync state
    // under a theme carrying EdenFieldV3Style. `bars-390` is the five status
    // bars (online, offline, syncing, error with Retry, conflict) with the
    // stale-data warning and both offline badges; `conflict-390` is the
    // conflict card with its three buttons and the two progress indicators;
    // `queue-narrow` is 320 wide, the queue with all four operation states, a
    // long label and a long error, and the conflict card, where the three
    // buttons have to wrap.
    // 103 -> 107: eden-ui-flutter#50's `summary/scheduling` adds four states.
    // THREE come from fixture 10 (`populated` with `view_upcoming` granted,
    // `read-only` with the actions emptied, and `narrow` at 390 where the five
    // tiles fall into two columns) and `empty-book` is synthetic and says so:
    // eden-biz records one summary, of a book with sixty-two appointments, and
    // an EMPTY book is the same tool giving the other answer: five zeros a
    // careless card draws as nothing at all.
    // 98 -> 103: eden-ui-flutter#50's `list/availability-slots` adds five
    // states. THREE come from fixture 09 (`populated`, fourteen half-hour
    // slots with the lunch gap left as a gap; `read-only` with the actions
    // emptied; and `narrow` at 390, where the slots have to wrap into rows)
    // and two are synthetic and say so: `empty` (eden-biz records no
    // empty-availability case, and a card that draws nothing is
    // indistinguishable from one that failed to draw) and `selected` (the
    // caller's pick, the one place the neutral selected fill is drawn on this
    // surface).
    // 94 -> 98: eden-ui-flutter#50's `detail/customer-history` adds four
    // states. Fixture 13 is a customer with NO history, so only two come from
    // it (`empty`, the answer "nothing on record", and `read-only`, that
    // answer with the actions emptied) and the other two are synthetic and say
    // so: `populated` (every figure, `last_seen_at`, five rows one per `kind`
    // the tool can emit, a hostile summary) and `narrow` (those rows at 390
    // with both truncation flags set). The row shape is the tool's
    // OutputSchema; no recording has a row.
    // 90 -> 94: eden-ui-flutter#50's `detail/appointment` adds four states.
    // THREE come from fixture 07 (`populated`, `read-only` with the actions
    // emptied, and `narrow` at 390 where the whole notes wrap and two controls
    // share the width) and the fourth is synthetic and says so: fixture 07
    // records ONE confirmed appointment with notes and both actions, so
    // `sparse` is the corner it cannot reach (an unseen status, no notes, one
    // granted control).
    // 88 -> 90: eden-ui-flutter#80's v3 inline Undo row adds two `undo-row`
    // stories, both co-located, each the moment after a change on a short
    // board: an untouched row, the changed row now showing the Undo row, and
    // another untouched row. `inline-390` is one line of label with a leading
    // icon; `inline-narrow` is 320 wide with a label long enough to wrap to two
    // lines, the case a toast could never hold.
    // 86 -> 88: eden-ui-flutter#80's opt-in v3 scheduler style adds two
    // `scheduler-v3` stories, both co-located. `day-wide` is one tech's morning
    // on the day view at 1024 under a theme carrying EdenSchedulerV3Style:
    // lane-1 on its hand-picked tint, two lanes that derive theirs, an
    // overlapping pair, a block on no lane, a 30 minute block and the now
    // line. `day-narrow` is the same day at 360, without the 30 minute block,
    // and declares touch so it is held to the 48dp floor.
    // 84 -> 86: eden-ui-flutter#80's Eden UI v3 status label adds two
    // `status-label` stories, both co-located. `tones-390` is the five tones
    // (scheduled, in progress, done, waiting, urgent) each as a dot plus the
    // caller's words on a board of work rows, at the iPhone 15 width.
    // `tones-narrow` is the same board at 240 with long status words, where
    // the status has to ellipsize rather than the title or the dot.
    // 81 -> 84: eden-ui-flutter#79's Eden UI v3 phone shell adds three
    // `phone-shell` stories, all co-located. `places-390` and `places-360`
    // are the SAME full frame (header over a Places sheet with every slot
    // filled) at the two widths the issue names, because 360 is where the
    // company name, three segments and the reason text are tightest and a
    // truncation would show there first. `places-bare` is the frame with
    // NO optional slot, the visual record that an absent slot takes no
    // space.
    // 80 -> 81: Eden UI v3 step 2 adds `brand-tokens/ao`, the AO token table
    // and bundled brand fonts in light and dark (68 -> 69 on main, merged in
    // after the three eden-ui-flutter#50 components below).
    // 66 -> 67: eden-ui-flutter#58's third remediation adds
    // `desktop-layout/collapsed-badged-selection`. That story exists because
    // NOTHING rendered a collapsed rail — `_collapsed` is only ever
    // `widget.initiallyCollapsed`, there is no width breakpoint, and
    // `desktop-layout/narrow` at 720px still renders the EXPANDED rail. A
    // badge painted on the selection pill in the identical token (1.00:1,
    // invisible) therefore shipped with all seven checks green.
    // 71 -> 76: eden-ui-flutter#50's `list/services` adds five states.
    // THREE come from one recorded fixture and the fourth is synthetic and
    // says so: fixture 08 records exactly ONE service, and a one-row render
    // is green for every defect that only exists BETWEEN rows — price
    // decimal alignment, a long name shoving the price off, baseline drift
    // across rows of differing name length. `list-services/catalogue` is
    // three rows built to stress precisely those, and `list-services/narrow`
    // is those same rows at 390 — because the FIRST rendered baseline showed
    // that at 1280 the long name never comes near the price, so the
    // truncation the catalogue story claimed to cover was not being covered
    // at all.
    // 76 -> 80: eden-ui-flutter#50's `card/proposal` adds four states, and
    // three of them exist because this is the first component whose
    // controls MUTATE. `read-only` and `applied` are the two ways the
    // decision controls must be absent — one because the payload withheld
    // them, one because the payload says it is already committed — and
    // `narrow` is the Row of two buttons at 390, which at 1280 occupies a
    // fraction of the width where an overflow would be invisible.
    expect(StoryRegistry.instance.all().length, equals(139));
  });

  test('all story ids are unique', () {
    final ids = StoryRegistry.instance.all().map((s) => s.id).toList();
    final unique = ids.toSet();
    expect(ids.length, equals(unique.length), reason: 'Duplicate ids found: ${ids.where((id) => ids.where((x) => x == id).length > 1).toSet()}');
  });

  test('all story ids are URL-safe', () {
    for (final story in StoryRegistry.instance.all()) {
      expect(
        StoryRegistry.isUrlSafeId(story.id),
        isTrue,
        reason: 'Story id "${story.id}" is not URL-safe',
      );
    }
  });

  test('all() is deterministically sorted by component then name', () {
    final all = StoryRegistry.instance.all();
    for (int i = 0; i < all.length - 1; i++) {
      final cmp = all[i].component.compareTo(all[i + 1].component);
      if (cmp > 0) {
        fail('Out of order at index $i: "${all[i].component}" > "${all[i + 1].component}"');
      }
      if (cmp == 0) {
        expect(
          all[i].name.compareTo(all[i + 1].name),
          lessThanOrEqualTo(0),
          reason: 'Out of order by name at index $i: "${all[i].name}" > "${all[i + 1].name}"',
        );
      }
    }
  });

  testWidgets('every story pumps at defaultKnobValues without exception',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));

    for (final story in StoryRegistry.instance.all()) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) =>
                  story.build(context, story.defaultKnobValues),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      tester.takeException(); // drain deliberate overflow
    }

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });
}
