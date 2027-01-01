// test/tool/emit_flutter_manifest_test.dart
//
// Unit test for the flutter-stories.json emitter (38-06).
//
// The emit tool factors the entry-building into `buildFlutterManifestEntries()`
// so this test can import and exercise it WITHOUT running `main()` (which writes
// to stdout). The test pins the eden-docs ManifestEntry contract that the Go
// portal merges in: explorer=='flutter', non-empty id/component/name/path,
// path == '/flutter/#/story/<id>', NO 'status' key, sorted by (component, name),
// and one entry per registered story (45 from 38-05, plus the 4 autofill /
// selection stories Objective 040 adds -> 49).

import 'dart:convert';

import 'package:eden_ui_flutter/dev_app/registry/story_registry.dart';
import 'package:flutter_test/flutter_test.dart';

// The tool under test lives at ../../tool/emit_flutter_manifest.dart relative to
// this file; import it directly (it is plain library code outside lib/).
import '../../tool/emit_flutter_manifest.dart';

void main() {
  setUp(() {
    StoryRegistry.instance.clear();
  });

  test('buildFlutterManifestEntries registers all stories and emits one per story', () {
    final entries = buildFlutterManifestEntries();
    expect(
      entries.length,
      StoryRegistry.instance.all().length,
      reason: 'one manifest entry per registered story',
    );
    expect(entries.length, 139,
        reason: '38-05 registers 45 stories; Objective 40 adds 4 '
            'autofill/selection stories; Objective 23 (TRD 23-05) adds the 11 '
            'co-located nav/layout stories; eden-ui-flutter#50 adds the 6 '
            'co-located data-display stories (4 list/appointments states, '
            '2 error/refusal states); eden-ui-flutter#58 adds 1 '
            'collapsed-rail story with a badged selection — the state no '
            'story rendered, which is why a 1.00:1 badge shipped green; '
            'eden-ui-flutter#50 adds the 5 `list/services` stories '
            '(populated, read-only, empty, a 3-row synthetic catalogue the '
            '1-row fixture cannot stand in for, and that catalogue again at '
            '390 where the long name actually has to yield); '
            'eden-ui-flutter#50 adds the 4 `card/proposal` stories '
            '(pending, read-only, applied, narrow); '
            'Eden UI v3 step 2 adds brand-tokens/ao -> 81; '
            'eden-ui-flutter#79 adds the 3 `phone-shell` stories '
            '(places-390, places-360, places-bare) -> 84; '
            'eden-ui-flutter#80 adds the 2 `status-label` stories '
            '(tones-390, tones-narrow) -> 86; '
            'eden-ui-flutter#80 adds the 2 `scheduler-v3` stories '
            '(day-wide, day-narrow) -> 88; '
            'eden-ui-flutter#80 adds the 2 `undo-row` stories '
            '(inline-390, inline-narrow) -> 90; '
            'eden-ui-flutter#50 adds the 4 `detail/appointment` stories '
            '(populated, read-only, sparse, narrow) -> 94; '
            'eden-ui-flutter#50 adds the 4 `detail/customer-history` stories '
            '(empty, read-only, populated, narrow) -> 98; '
            'eden-ui-flutter#50 adds the 5 `list/availability-slots` stories '
            '(populated, read-only, selected, empty, narrow) -> 103; '
            'eden-ui-flutter#50 adds the 4 `summary/scheduling` stories '
            '(populated, read-only, empty-book, narrow) -> 107; '
            'eden-ui-flutter#80 adds the 3 `sync-v3` stories '
            '(bars-390, conflict-390, queue-narrow) -> 110; '
            'eden-ui-flutter#80 adds the 2 `checklist-row` stories '
            '(card-390, card-narrow) -> 112; '
            'eden-ui-flutter#80 adds the 3 `signature-v3` stories '
            '(page-390, error-390, error-narrow) -> 115; '
            'eden-ui-flutter#80 adds the 2 `scheduler-v3-month` stories (wide, phone) -> 117; '
            'eden-ui-flutter#80 adds the 2 `scheduler-v3-list` stories (phone, wide) and the 2 `scheduler-v3-mobile` stories (day, month) -> 121; '
            'eden-ui-flutter#80 adds the 3 `scheduler-v3-swimlane` stories (week, busy, fallback) -> 124; '
            'eden-ui-flutter#80 adds the 3 `dispatch-v3` stories (board-1300, two-zone-1100, tabbed-390) -> 127; '
            'eden-ui-flutter#88 adds the 3 `v3-primitives` stories (buttons, icon-buttons, cards) -> 130; '
            'eden-ui-flutter#88 part B adds 2 more `v3-primitives` stories (banners, list-rows) -> 132; '
            'eden-ui-flutter#92 adds the `v3-primitives/next-step-dock` story -> 133; '
            'eden-ui-flutter#95-#97 add the `v3-primitives/field-cards` story -> 134; '
            'eden-ui-flutter#99-#104 add 5 `v3-primitives` stories (truck-day-board, booking, pay, sign, crew-day) -> 139');
  });

  test('every entry matches the eden-docs flutter ManifestEntry contract', () {
    final entries = buildFlutterManifestEntries();
    for (final e in entries) {
      expect(e['explorer'], 'flutter');
      expect(e.containsKey('status'), isFalse, reason: 'status must be OMITTED');
      expect((e['id'] as String), isNotEmpty);
      expect((e['component'] as String), isNotEmpty);
      expect((e['name'] as String), isNotEmpty);
      expect(e['path'], '/flutter/#/story/${e['id']}');
    }
  });

  test('entries are sorted by (component, name) matching StoryRegistry.all()', () {
    final entries = buildFlutterManifestEntries();
    final sorted = [...entries]..sort((a, b) {
        final cmp = (a['component'] as String).compareTo(b['component'] as String);
        if (cmp != 0) return cmp;
        return (a['name'] as String).compareTo(b['name'] as String);
      });
    expect(entries, sorted, reason: 'emit order == registry sort order');

    // And the order matches the canonical registry order (id-for-id).
    final ids = entries.map((e) => e['id']).toList();
    final registryIds = StoryRegistry.instance.all().map((s) => s.id).toList();
    expect(ids, registryIds);
  });

  test('encoded output parses back to the same JSON list', () {
    final entries = buildFlutterManifestEntries();
    final json = const JsonEncoder.withIndent('  ').convert(entries);
    final decoded = jsonDecode(json);
    expect(decoded, isA<List<dynamic>>());
    expect((decoded as List).length, entries.length);
  });
}
