// The opt-in Eden UI v3 look of the sync indicator's six widgets
// (eden-ui-flutter#80): EdenSyncStatusBar, EdenSyncProgressIndicator,
// EdenConflictCard, EdenOfflineBadge, EdenSyncQueue (and its SyncQueueItem
// rows) and EdenStaleDataWarning.
//
// TEST LIST, written before the code (it is the reviewable artifact):
//
//   the opt-in
//   1. EdenFieldV3Style honours the ThemeExtension contract: attachTo adds it
//      and keeps every other extension, a second attach replaces it, copyWith
//      and lerp return an equal style, maybeOf finds it (and null without it)
//   2. WITHOUT the extension each of the six widgets draws what it drew
//      before: the v2 icon, the v2 fill, no v3 dot, no v3 surface key
//
//   the status bar
//   3. each EdenSyncStatus draws its field tone's dot: online done, offline
//      waiting, syncing in progress, error and conflict urgent; light AND dark
//   4. the words are the caller's `message`, else exactly the v2 default for
//      that status; no other text but Retry and Dismiss, which are the v2
//      words
//   5. the fill is the elevated surface with a hairline, never a tone fill and
//      never the accent, and the message ink reaches 4.5:1 on it, light and
//      dark
//   6. Retry exists only on error with onRetry, fires once, is a 48 target
//   7. Dismiss exists only with onDismiss and not while syncing, is a 48
//      target named "Dismiss", fires onDismiss once and removes the bar
//   8. a screen reader gets a LIVE REGION with the message
//   9. syncing draws no spinner and the tree settles (no animation that never
//      ends); no SnackBar is ever shown
//  10. returning to online still auto-dismisses after autoDismissDuration
//  11. at 320 wide and 2.0 text scale the bar does not overflow and its
//      buttons keep their 48 target
//
//   the progress indicator
//  12. linear: a 6px bar, the in-progress dot colour on the border colour
//      track, the v2 label words ("3 / 8 synced") or the caller's `label`, in
//      secondary text
//  13. circular: a ring on the same colours, the whole percent inside it in
//      page text at 11 or more, and the label beside it
//  14. zero total is 0%, never NaN; one semantics node carrying the label
//
//   the conflict card
//  15. a surface card with a hairline and radius 12 (never the v2 warning
//      border), the title, the description, the v2 header words "Field",
//      "Local (...)", "Server (...)" and every field name and value
//  16. the three resolution buttons are 48 tall, fire with the right
//      resolution, and Merge is the ONE accent fill; the other two are neutral
//      outlines. Hidden without onResolveConflict
//  17. Dismiss is a 48 target named "Dismiss" and fires onDismiss
//  18. at 320 wide and 2.0 text scale the card does not overflow: the buttons
//      wrap rather than clip
//
//   the offline badge
//  19. available draws the done dot and ink, not available the waiting dot and
//      ink, on an elevated pill, and the ink reaches 4.5:1 on the pill, light
//      and dark; the label is the v2 default "Offline" or the caller's
//  20. one semantics node, the label
//
//   the sync queue
//  21. each operation draws its tone's dot: pending scheduled, syncing in
//      progress, completed done, failed urgent; the label and the error line
//      (in danger text) are the caller's
//  22. a row is 48 tall for one line and grows for two; hairlines between
//  23. Retry is on failed rows with onRetry only, a 48x48 target named
//      "Retry <label>", fires with the row's id
//  24. the empty queue draws the v2 words "No pending operations"
//
//   the stale-data warning
//  25. the waiting dot, the v2 words with and without lastSyncTime, secondary
//      to nothing: page text on the elevated surface
//  26. refresh and dismiss are 48 targets; dismiss is named "Dismiss"; refresh
//      is named by the caller's `refreshLabel` when given; both fire
//
//   type
//  27. every word in every v3 widget is Plus Jakarta Sans via the package path
//
// NO NEW USER-FACING STRING: every word below that the widget draws on its
// own is the v2 English it already drew. The only string a caller newly
// supplies is `refreshLabel`.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

const EdenBrandTokens _light = EdenBrandTokens.aoLight;
const EdenBrandTokens _dark = EdenBrandTokens.aoDark;

const ValueKey<String> _dotKey = ValueKey<String>('eden-status-dot');
const ValueKey<String> _surfaceKey = ValueKey<String>('eden-sync-v3-surface');
const ValueKey<String> _rowKey = ValueKey<String>('eden-sync-v3-row');
const ValueKey<String> _retryKey = ValueKey<String>('eden-sync-v3-retry');
const ValueKey<String> _dismissKey = ValueKey<String>('eden-sync-v3-dismiss');
const ValueKey<String> _refreshKey = ValueKey<String>('eden-sync-v3-refresh');
const ValueKey<String> _keepLocalKey = ValueKey<String>(
  'eden-sync-v3-keep-local',
);
const ValueKey<String> _keepServerKey = ValueKey<String>(
  'eden-sync-v3-keep-server',
);
const ValueKey<String> _mergeKey = ValueKey<String>('eden-sync-v3-merge');

EdenBrandTokens _tokens(Brightness mode) =>
    mode == Brightness.dark ? _dark : _light;

ThemeData _themed(ThemeData base, {required bool v3}) =>
    v3 ? EdenFieldV3Style.attachTo(base) : base;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool v3 = true,
  Brightness mode = Brightness.light,
  double width = 390,
  double height = 800,
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _themed(EdenTheme.light(), v3: v3),
      darkTheme: _themed(EdenTheme.dark(), v3: v3),
      themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      builder: (BuildContext context, Widget? app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Color _dotColor(WidgetTester tester, [int index = 0]) {
  final Finder dots = find.byKey(_dotKey);
  final DecoratedBox box = tester.widget<DecoratedBox>(dots.at(index));
  return (box.decoration as BoxDecoration).color!;
}

BoxDecoration _decorationOf(WidgetTester tester, Finder finder) =>
    tester.widget<DecoratedBox>(finder).decoration as BoxDecoration;

Color _inkOf(WidgetTester tester, Finder text) =>
    tester.widget<Text>(text).style!.color!;

void _expectNoOverflow(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  group('the opt-in', () {
    test('case 1: EdenFieldV3Style honours the ThemeExtension contract', () {
      final ThemeData base = EdenTheme.light();
      final ThemeData attached = EdenFieldV3Style.attachTo(base);
      expect(attached.extension<EdenFieldV3Style>(), isNotNull);
      expect(base.extension<EdenFieldV3Style>(), isNull);
      // Every extension the base theme had is still there.
      expect(base.extensions, isNotEmpty);
      expect(attached.extensions.length, base.extensions.length + 1);
      for (final Object key in base.extensions.keys) {
        expect(attached.extensions.containsKey(key), isTrue, reason: '$key');
      }

      // A second attach replaces: still exactly one, and every other
      // extension survives.
      final ThemeData twice = EdenFieldV3Style.attachTo(attached);
      expect(twice.extension<EdenFieldV3Style>(), isNotNull);
      expect(twice.extensions.length, attached.extensions.length);

      const EdenFieldV3Style style = EdenFieldV3Style();
      expect(style.copyWith(), style);
      expect(style.lerp(const EdenFieldV3Style(), 0.5), style);
      expect(style.lerp(null, 0.5), style);
      expect(style.hashCode, const EdenFieldV3Style().hashCode);
    });

    testWidgets('case 1b: maybeOf finds the style, and is null without it', (
      tester,
    ) async {
      EdenFieldV3Style? seen;
      Widget probe() => Builder(
        builder: (BuildContext context) {
          seen = EdenFieldV3Style.maybeOf(context);
          return const SizedBox.shrink();
        },
      );
      await _pump(tester, probe(), v3: false);
      expect(seen, isNull);
      await _pump(tester, probe());
      expect(seen, isNotNull);
    });

    testWidgets('case 2: without the extension all six draw v2', (
      tester,
    ) async {
      final List<Widget> six = <Widget>[
        const EdenSyncStatusBar(status: EdenSyncStatus.online),
        const EdenSyncProgressIndicator(itemsSynced: 3, totalItems: 8),
        const EdenConflictCard(
          conflict: EdenConflictData(
            id: 'c1',
            title: 'Work order 4821',
            fields: <EdenConflictField>[],
          ),
        ),
        const EdenOfflineBadge(),
        const EdenSyncQueue(
          operations: <EdenSyncOperation>[
            EdenSyncOperation(id: 'a', label: 'Upload photos'),
          ],
        ),
        const EdenStaleDataWarning(),
      ];
      for (final Widget w in six) {
        await _pump(tester, w, v3: false);
        expect(find.byKey(_dotKey), findsNothing, reason: '${w.runtimeType}');
        expect(
          find.byKey(_surfaceKey),
          findsNothing,
          reason: '${w.runtimeType}',
        );
        expect(find.byKey(_rowKey), findsNothing, reason: '${w.runtimeType}');
      }
      // And the v2 look itself is still there, widget by widget.
      await _pump(
        tester,
        const EdenSyncStatusBar(status: EdenSyncStatus.online),
        v3: false,
      );
      expect(find.byIcon(Icons.cloud_done_outlined), findsOneWidget);
      await _pump(tester, const EdenOfflineBadge(), v3: false);
      expect(find.byIcon(Icons.offline_pin_outlined), findsOneWidget);
      await _pump(tester, const EdenStaleDataWarning(), v3: false);
      expect(find.byIcon(Icons.access_time), findsOneWidget);
    });
  });

  group('the status bar', () {
    const Map<EdenSyncStatus, EdenFieldStatus> tones =
        <EdenSyncStatus, EdenFieldStatus>{
          EdenSyncStatus.online: EdenFieldStatus.done,
          EdenSyncStatus.offline: EdenFieldStatus.waiting,
          EdenSyncStatus.syncing: EdenFieldStatus.inProgress,
          EdenSyncStatus.error: EdenFieldStatus.urgent,
          EdenSyncStatus.conflict: EdenFieldStatus.urgent,
        };

    for (final Brightness mode in Brightness.values) {
      testWidgets('case 3: each status draws its tone dot in ${mode.name}', (
        tester,
      ) async {
        for (final MapEntry<EdenSyncStatus, EdenFieldStatus> e
            in tones.entries) {
          await _pump(tester, EdenSyncStatusBar(status: e.key), mode: mode);
          expect(
            _dotColor(tester),
            edenFieldStatusColors(e.value, mode).dot,
            reason: '${e.key} in ${mode.name}',
          );
        }
      });
    }

    testWidgets('case 4: the words are the message, else the v2 default', (
      tester,
    ) async {
      const Map<EdenSyncStatus, String> defaults = <EdenSyncStatus, String>{
        EdenSyncStatus.online: 'All changes synced',
        EdenSyncStatus.offline:
            'You are offline. Changes will sync when reconnected.',
        EdenSyncStatus.syncing: 'Syncing...',
        EdenSyncStatus.error: 'Sync failed. Please try again.',
        EdenSyncStatus.conflict: 'Sync conflict detected. Review required.',
      };
      for (final MapEntry<EdenSyncStatus, String> e in defaults.entries) {
        await _pump(tester, EdenSyncStatusBar(status: e.key));
        expect(find.text(e.value), findsOneWidget, reason: '${e.key}');
        expect(
          find.descendant(
            of: find.byType(EdenSyncStatusBar),
            matching: find.byType(Text),
          ),
          findsOneWidget,
          reason: '${e.key} draws its message and nothing else',
        );
      }
      await _pump(
        tester,
        const EdenSyncStatusBar(
          status: EdenSyncStatus.syncing,
          itemsSynced: 3,
          totalItems: 8,
        ),
      );
      expect(find.text('Syncing 3 of 8...'), findsOneWidget);
      await _pump(
        tester,
        const EdenSyncStatusBar(
          status: EdenSyncStatus.offline,
          message: 'Kein Netz',
        ),
      );
      expect(find.text('Kein Netz'), findsOneWidget);
    });

    for (final Brightness mode in Brightness.values) {
      testWidgets(
        'case 5: elevated fill, hairline, 4.5:1 ink in ${mode.name}',
        (tester) async {
          final EdenBrandTokens t = _tokens(mode);
          for (final EdenSyncStatus s in EdenSyncStatus.values) {
            await _pump(
              tester,
              EdenSyncStatusBar(status: s, message: 'Words'),
              mode: mode,
            );
            final BoxDecoration d = _decorationOf(
              tester,
              find.byKey(_surfaceKey),
            );
            expect(d.color, t.elevated, reason: '$s');
            expect(d.color, isNot(t.accent), reason: '$s');
            expect((d.border! as Border).top.color, t.border, reason: '$s');
            final Color ink = _inkOf(tester, find.text('Words'));
            expect(ink, t.text, reason: '$s');
            expect(
              edenContrastRatio(ink, t.elevated),
              greaterThanOrEqualTo(4.5),
            );
          }
        },
      );
    }

    testWidgets('case 6: Retry only on error with onRetry, a 48 target', (
      tester,
    ) async {
      var retried = 0;
      await _pump(
        tester,
        EdenSyncStatusBar(
          status: EdenSyncStatus.error,
          onRetry: () => retried++,
        ),
      );
      expect(find.text('Retry'), findsOneWidget);
      final Size size = tester.getSize(find.byKey(_retryKey));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
      await tester.tap(find.byKey(_retryKey));
      expect(retried, 1);

      await _pump(
        tester,
        const EdenSyncStatusBar(status: EdenSyncStatus.error),
      );
      expect(find.byKey(_retryKey), findsNothing);
      await _pump(
        tester,
        EdenSyncStatusBar(status: EdenSyncStatus.offline, onRetry: () {}),
      );
      expect(find.byKey(_retryKey), findsNothing);
    });

    testWidgets('case 7: Dismiss: 48 target, named, fires once, removes', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      var dismissed = 0;
      await _pump(
        tester,
        EdenSyncStatusBar(
          status: EdenSyncStatus.offline,
          onDismiss: () => dismissed++,
        ),
      );
      final Size size = tester.getSize(find.byKey(_dismissKey));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
      final SemanticsData data = tester
          .getSemantics(find.bySemanticsLabel('Dismiss'))
          .getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);

      await tester.tap(find.byKey(_dismissKey));
      await tester.pumpAndSettle();
      expect(dismissed, 1);
      expect(find.byType(Text), findsNothing);
      handle.dispose();

      // Not while syncing, and not without a callback.
      await _pump(
        tester,
        EdenSyncStatusBar(status: EdenSyncStatus.syncing, onDismiss: () {}),
      );
      expect(find.byKey(_dismissKey), findsNothing);
      await _pump(
        tester,
        const EdenSyncStatusBar(status: EdenSyncStatus.offline),
      );
      expect(find.byKey(_dismissKey), findsNothing);
    });

    testWidgets('case 8: a live region carries the message', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(
        tester,
        const EdenSyncStatusBar(
          status: EdenSyncStatus.offline,
          message: 'Offline until the truck has signal',
        ),
      );
      final SemanticsNode live = tester.getSemantics(
        find.bySemanticsLabel('Offline until the truck has signal'),
      );
      expect(live.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });

    testWidgets('case 9: syncing has no spinner and settles; no SnackBar', (
      tester,
    ) async {
      await _pump(
        tester,
        EdenSyncStatusBar(
          status: EdenSyncStatus.syncing,
          itemsSynced: 1,
          totalItems: 2,
          onRetry: () {},
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      // pumpAndSettle in _pump already proved the tree settles.

      await _pump(
        tester,
        EdenSyncStatusBar(status: EdenSyncStatus.error, onRetry: () {}),
      );
      await tester.tap(find.byKey(_retryKey));
      await tester.pump();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('case 10: online still auto-dismisses after the duration', (
      tester,
    ) async {
      var dismissed = 0;
      final ValueNotifier<EdenSyncStatus> status =
          ValueNotifier<EdenSyncStatus>(EdenSyncStatus.offline);
      addTearDown(status.dispose);
      await _pump(
        tester,
        ValueListenableBuilder<EdenSyncStatus>(
          valueListenable: status,
          builder: (BuildContext context, EdenSyncStatus s, Widget? _) =>
              EdenSyncStatusBar(
                status: s,
                autoDismissDuration: const Duration(seconds: 1),
                onDismiss: () => dismissed++,
              ),
        ),
      );
      status.value = EdenSyncStatus.online;
      await tester.pump();
      expect(find.text('All changes synced'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500));
      expect(dismissed, 1);
      expect(find.text('All changes synced'), findsNothing);
    });

    testWidgets('case 11: 320 wide at 2.0 scale, no overflow, 48 targets', (
      tester,
    ) async {
      await _pump(
        tester,
        EdenSyncStatusBar(
          status: EdenSyncStatus.error,
          message:
              'Sync failed for the second time. Check the connection in the '
              'truck and try again.',
          onRetry: () {},
          onDismiss: () {},
        ),
        width: 320,
        textScale: 2.0,
      );
      _expectNoOverflow(tester);
      expect(tester.getSize(find.byType(EdenSyncStatusBar)).width, 320);
      for (final Key k in <Key>[_retryKey, _dismissKey]) {
        final Size s = tester.getSize(find.byKey(k));
        expect(s.height, greaterThanOrEqualTo(48), reason: '$k');
        expect(s.width, greaterThanOrEqualTo(48), reason: '$k');
      }
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('the progress indicator', () {
    testWidgets('case 12: linear, 6px, in-progress dot on the border track', (
      tester,
    ) async {
      await _pump(
        tester,
        const EdenSyncProgressIndicator(
          itemsSynced: 3,
          totalItems: 8,
          linear: true,
        ),
      );
      final LinearProgressIndicator bar = tester.widget(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.minHeight, 6);
      expect(bar.value, 3 / 8);
      expect(bar.backgroundColor, _light.border);
      expect(
        (bar.valueColor! as AlwaysStoppedAnimation<Color>).value,
        edenFieldStatusColors(EdenFieldStatus.inProgress, Brightness.light).dot,
      );
      expect(find.text('3 / 8 synced'), findsOneWidget);
      expect(_inkOf(tester, find.text('3 / 8 synced')), _light.textSecondary);

      await _pump(
        tester,
        const EdenSyncProgressIndicator(
          itemsSynced: 3,
          totalItems: 8,
          linear: true,
          label: 'Drei von acht',
        ),
        mode: Brightness.dark,
      );
      expect(find.text('Drei von acht'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .backgroundColor,
        _dark.border,
      );
    });

    testWidgets('case 13: circular, the whole percent in page text', (
      tester,
    ) async {
      await _pump(
        tester,
        const EdenSyncProgressIndicator(itemsSynced: 3, totalItems: 8),
      );
      final CircularProgressIndicator ring = tester.widget(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.value, 3 / 8);
      expect(ring.backgroundColor, _light.border);
      expect(
        (ring.valueColor! as AlwaysStoppedAnimation<Color>).value,
        edenFieldStatusColors(EdenFieldStatus.inProgress, Brightness.light).dot,
      );
      final Text percent = tester.widget(find.text('38%'));
      expect(percent.style!.color, _light.text);
      expect(percent.style!.fontSize, greaterThanOrEqualTo(11));
      expect(find.text('3 / 8 synced'), findsOneWidget);
    });

    testWidgets('case 14: zero total is 0%, one node carries the label', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(
        tester,
        const EdenSyncProgressIndicator(itemsSynced: 0, totalItems: 0),
      );
      expect(find.text('0%'), findsOneWidget);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        0.0,
      );
      expect(find.bySemanticsLabel('0 / 0 synced'), findsOneWidget);
      handle.dispose();
    });
  });

  group('the conflict card', () {
    const EdenConflictData conflict = EdenConflictData(
      id: 'wo-4821',
      title: 'Work order 4821',
      description: 'Edited on two devices',
      localTimestamp: '10:02',
      serverTimestamp: '10:05',
      fields: <EdenConflictField>[
        EdenConflictField(
          fieldName: 'Status',
          localValue: 'Done',
          serverValue: 'Waiting',
        ),
        EdenConflictField(
          fieldName: 'Crew',
          localValue: 'Dana',
          serverValue: 'Reese',
        ),
      ],
    );

    testWidgets('case 15: a surface card, the v2 header words, every value', (
      tester,
    ) async {
      await _pump(tester, const EdenConflictCard(conflict: conflict));
      final BoxDecoration d = _decorationOf(tester, find.byKey(_surfaceKey));
      expect(d.color, _light.surface);
      expect((d.border! as Border).top.color, _light.border);
      expect(d.borderRadius, BorderRadius.circular(12));
      expect((d.border! as Border).top.color, isNot(EdenColors.warning));
      for (final String s in <String>[
        'Work order 4821',
        'Edited on two devices',
        'Field',
        'Local (10:02)',
        'Server (10:05)',
        'Status',
        'Done',
        'Waiting',
        'Crew',
        'Dana',
        'Reese',
      ]) {
        expect(find.text(s), findsOneWidget, reason: s);
      }
      expect(
        _dotColor(tester),
        edenFieldStatusColors(EdenFieldStatus.urgent, Brightness.light).dot,
      );
      expect(find.byKey(_keepLocalKey), findsNothing);
    });

    testWidgets('case 16: three 48 buttons, Merge the one accent fill', (
      tester,
    ) async {
      final List<(String, EdenConflictResolution)> picked =
          <(String, EdenConflictResolution)>[];
      await _pump(
        tester,
        EdenConflictCard(
          conflict: conflict,
          onResolveConflict: (String id, EdenConflictResolution r) =>
              picked.add((id, r)),
        ),
      );
      for (final Key k in <Key>[_keepLocalKey, _keepServerKey, _mergeKey]) {
        expect(
          tester.getSize(find.byKey(k)).height,
          greaterThanOrEqualTo(48),
          reason: '$k',
        );
      }
      await tester.tap(find.byKey(_keepLocalKey));
      await tester.tap(find.byKey(_keepServerKey));
      await tester.tap(find.byKey(_mergeKey));
      expect(picked, <(String, EdenConflictResolution)>[
        ('wo-4821', EdenConflictResolution.keepLocal),
        ('wo-4821', EdenConflictResolution.keepServer),
        ('wo-4821', EdenConflictResolution.merge),
      ]);

      final FilledButton merge = tester.widget(find.byKey(_mergeKey));
      expect(
        merge.style!.backgroundColor!.resolve(<WidgetState>{}),
        _light.accent,
      );
      for (final Key k in <Key>[_keepLocalKey, _keepServerKey]) {
        final OutlinedButton b = tester.widget(find.byKey(k));
        expect(b.style!.side!.resolve(<WidgetState>{})!.color, _light.border);
        expect(b.style!.foregroundColor!.resolve(<WidgetState>{}), _light.text);
      }
      for (final String s in <String>['Keep Local', 'Keep Server', 'Merge']) {
        expect(find.text(s), findsOneWidget, reason: s);
      }
    });

    testWidgets('case 17: Dismiss is a named 48 target and fires', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      var dismissed = 0;
      await _pump(
        tester,
        EdenConflictCard(conflict: conflict, onDismiss: () => dismissed++),
      );
      expect(find.bySemanticsLabel('Dismiss'), findsOneWidget);
      final Size s = tester.getSize(find.byKey(_dismissKey));
      expect(s.height, greaterThanOrEqualTo(48));
      expect(s.width, greaterThanOrEqualTo(48));
      await tester.tap(find.byKey(_dismissKey));
      expect(dismissed, 1);
      handle.dispose();
    });

    testWidgets('case 18: 320 wide at 2.0 scale, buttons wrap, no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        EdenConflictCard(
          conflict: conflict,
          onResolveConflict: (String id, EdenConflictResolution r) {},
          onDismiss: () {},
        ),
        width: 320,
        textScale: 2.0,
      );
      _expectNoOverflow(tester);
      for (final Key k in <Key>[_keepLocalKey, _keepServerKey, _mergeKey]) {
        expect(find.byKey(k), findsOneWidget, reason: '$k');
        final Rect r = tester.getRect(find.byKey(k));
        expect(r.left, greaterThanOrEqualTo(0), reason: '$k');
        expect(r.right, lessThanOrEqualTo(320), reason: '$k');
      }
    });
  });

  group('the conflict card, found by looking at the render', () {
    testWidgets('case 18b: a short field name is one line at 320, not broken', (
      tester,
    ) async {
      // The render of sync-v3/queue-narrow showed "Statu" over "s": the 1:2:2
      // columns gave the field name 52px. A name is as wide as its longest
      // word or it is wrong.
      // 16 of page padding each side, as the story has it: a 288 card.
      await _pump(
        tester,
        const Padding(
          padding: EdgeInsets.all(16),
          child: EdenConflictCard(
            conflict: EdenConflictData(
              id: 'c',
              title: 'Work order',
              fields: <EdenConflictField>[
                EdenConflictField(
                  fieldName: 'Status',
                  localValue: 'Done and signed',
                  serverValue: 'Waiting for parts',
                ),
                EdenConflictField(
                  fieldName: 'Crew',
                  localValue: 'Dana',
                  serverValue: 'Reese',
                ),
              ],
            ),
          ),
        ),
        width: 320,
      );
      final double status = tester.getSize(find.text('Status')).height;
      final double crew = tester.getSize(find.text('Crew')).height;
      expect(status, crew, reason: 'both names are one line');
    });
  });

  group('the offline badge', () {
    for (final Brightness mode in Brightness.values) {
      testWidgets(
        'case 19: tone dot and 4.5:1 ink on the pill in ${mode.name}',
        (tester) async {
          final EdenBrandTokens t = _tokens(mode);
          for (final bool available in <bool>[true, false]) {
            await _pump(
              tester,
              EdenOfflineBadge(available: available),
              mode: mode,
            );
            final EdenFieldStatusColors tone = edenFieldStatusColors(
              available ? EdenFieldStatus.done : EdenFieldStatus.waiting,
              mode,
            );
            expect(_dotColor(tester), tone.dot, reason: 'available=$available');
            final Color ink = _inkOf(tester, find.text('Offline'));
            expect(ink, tone.ink, reason: 'available=$available');
            final BoxDecoration pill = _decorationOf(
              tester,
              find.byKey(_surfaceKey),
            );
            expect(pill.color, t.elevated);
            expect(pill.borderRadius, EdenRadii.borderRadiusFull);
            expect(
              edenContrastRatio(ink, t.elevated),
              greaterThanOrEqualTo(4.5),
            );
          }
          await _pump(
            tester,
            const EdenOfflineBadge(label: 'Offline verfügbar'),
          );
          expect(find.text('Offline verfügbar'), findsOneWidget);
        },
      );
    }

    testWidgets('case 20: one semantics node, the label', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(tester, const EdenOfflineBadge());
      expect(find.bySemanticsLabel('Offline'), findsOneWidget);
      handle.dispose();
    });
  });

  group('the sync queue', () {
    const List<EdenSyncOperation> ops = <EdenSyncOperation>[
      EdenSyncOperation(
        id: 'p',
        label: 'Submit timesheet',
        status: EdenSyncOperationStatus.pending,
      ),
      EdenSyncOperation(
        id: 's',
        label: 'Update work order',
        status: EdenSyncOperationStatus.syncing,
      ),
      EdenSyncOperation(
        id: 'c',
        label: 'Upload photos',
        status: EdenSyncOperationStatus.completed,
      ),
      EdenSyncOperation(
        id: 'f',
        label: 'Sync inventory',
        status: EdenSyncOperationStatus.failed,
        errorMessage: 'Network timeout',
      ),
    ];

    for (final Brightness mode in Brightness.values) {
      testWidgets(
        'case 21: each operation draws its tone dot in ${mode.name}',
        (tester) async {
          final EdenBrandTokens t = _tokens(mode);
          await _pump(tester, const EdenSyncQueue(operations: ops), mode: mode);
          const List<EdenFieldStatus> expected = <EdenFieldStatus>[
            EdenFieldStatus.scheduled,
            EdenFieldStatus.inProgress,
            EdenFieldStatus.done,
            EdenFieldStatus.urgent,
          ];
          for (int i = 0; i < expected.length; i++) {
            expect(
              _dotColor(tester, i),
              edenFieldStatusColors(expected[i], mode).dot,
              reason: ops[i].label,
            );
            expect(find.text(ops[i].label), findsOneWidget);
          }
          expect(_inkOf(tester, find.text('Network timeout')), t.dangerText);
          expect(
            edenContrastRatio(t.dangerText, t.bg),
            greaterThanOrEqualTo(4.5),
          );
          expect(find.byType(CircularProgressIndicator), findsNothing);
        },
      );
    }

    testWidgets('case 22: a row is 48 for one line, grows for two', (
      tester,
    ) async {
      await _pump(tester, const EdenSyncQueue(operations: ops));
      final List<Size> sizes = <Size>[
        for (int i = 0; i < ops.length; i++)
          tester.getSize(find.byKey(_rowKey).at(i)),
      ];
      expect(sizes[0].height, 48);
      expect(sizes[2].height, 48);
      expect(sizes[3].height, greaterThan(48));
      expect(find.byType(Divider), findsNWidgets(ops.length - 1));
      expect(
        tester.widget<Divider>(find.byType(Divider).first).color,
        _light.border,
      );
    });

    testWidgets('case 23: Retry on failed rows only, a named 48 target', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final List<String> retried = <String>[];
      await _pump(tester, EdenSyncQueue(operations: ops, onRetry: retried.add));
      expect(find.byKey(_retryKey), findsOneWidget);
      final Size s = tester.getSize(find.byKey(_retryKey));
      expect(s.width, greaterThanOrEqualTo(48));
      expect(s.height, greaterThanOrEqualTo(48));
      expect(find.bySemanticsLabel('Retry Sync inventory'), findsOneWidget);
      await tester.tap(find.byKey(_retryKey));
      expect(retried, <String>['f']);

      await _pump(tester, const EdenSyncQueue(operations: ops));
      expect(find.byKey(_retryKey), findsNothing);
      handle.dispose();
    });

    testWidgets('case 24: the empty queue draws the v2 words', (tester) async {
      await _pump(
        tester,
        const EdenSyncQueue(operations: <EdenSyncOperation>[]),
      );
      expect(find.text('No pending operations'), findsOneWidget);
      expect(
        _inkOf(tester, find.text('No pending operations')),
        _light.textSecondary,
      );
    });
  });

  group('the stale-data warning', () {
    testWidgets('case 25: the waiting dot and the v2 words', (tester) async {
      await _pump(
        tester,
        const EdenStaleDataWarning(lastSyncTime: '15 min ago'),
      );
      expect(
        find.text('Data may be stale. Last synced 15 min ago.'),
        findsOneWidget,
      );
      expect(
        _dotColor(tester),
        edenFieldStatusColors(EdenFieldStatus.waiting, Brightness.light).dot,
      );
      final BoxDecoration d = _decorationOf(tester, find.byKey(_surfaceKey));
      expect(d.color, _light.elevated);
      expect(
        _inkOf(tester, find.text('Data may be stale. Last synced 15 min ago.')),
        _light.text,
      );

      await _pump(tester, const EdenStaleDataWarning());
      expect(find.text('Data may be stale.'), findsOneWidget);
    });

    testWidgets('case 26: refresh and dismiss are named 48 targets', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      var refreshed = 0;
      var dismissed = 0;
      await _pump(
        tester,
        EdenStaleDataWarning(
          onRefresh: () => refreshed++,
          onDismiss: () => dismissed++,
          refreshLabel: 'Aktualisieren',
        ),
      );
      for (final Key k in <Key>[_refreshKey, _dismissKey]) {
        final Size s = tester.getSize(find.byKey(k));
        expect(s.width, greaterThanOrEqualTo(48), reason: '$k');
        expect(s.height, greaterThanOrEqualTo(48), reason: '$k');
      }
      expect(find.bySemanticsLabel('Aktualisieren'), findsOneWidget);
      expect(find.bySemanticsLabel('Dismiss'), findsOneWidget);
      await tester.tap(find.byKey(_refreshKey));
      await tester.tap(find.byKey(_dismissKey));
      expect(refreshed, 1);
      expect(dismissed, 1);

      // Neither without its callback.
      await _pump(tester, const EdenStaleDataWarning());
      expect(find.byKey(_refreshKey), findsNothing);
      expect(find.byKey(_dismissKey), findsNothing);
      handle.dispose();
    });
  });

  group('type', () {
    testWidgets('case 27: every word is Plus Jakarta Sans via the package', (
      tester,
    ) async {
      final List<Widget> all = <Widget>[
        EdenSyncStatusBar(
          status: EdenSyncStatus.error,
          onRetry: () {},
          onDismiss: () {},
        ),
        const EdenSyncProgressIndicator(itemsSynced: 3, totalItems: 8),
        const EdenSyncProgressIndicator(
          itemsSynced: 3,
          totalItems: 8,
          linear: true,
        ),
        EdenConflictCard(
          conflict: const EdenConflictData(
            id: 'c',
            title: 'Work order',
            description: 'Edited twice',
            localTimestamp: '10:02',
            fields: <EdenConflictField>[
              EdenConflictField(
                fieldName: 'Status',
                localValue: 'Done',
                serverValue: 'Waiting',
              ),
            ],
          ),
          onResolveConflict: (String id, EdenConflictResolution r) {},
          onDismiss: () {},
        ),
        const EdenOfflineBadge(),
        const EdenSyncQueue(
          operations: <EdenSyncOperation>[
            EdenSyncOperation(
              id: 'f',
              label: 'Sync inventory',
              status: EdenSyncOperationStatus.failed,
              errorMessage: 'Network timeout',
            ),
          ],
        ),
        const EdenSyncQueue(operations: <EdenSyncOperation>[]),
        const EdenStaleDataWarning(lastSyncTime: '1 min ago'),
      ];
      for (final Widget w in all) {
        await _pump(tester, w);
        final Iterable<Text> texts = tester.widgetList<Text>(
          find.descendant(of: find.byWidget(w), matching: find.byType(Text)),
        );
        expect(texts, isNotEmpty, reason: '${w.runtimeType}');
        for (final Text t in texts) {
          final TextStyle? style = t.style;
          expect(
            style?.fontFamily,
            kEdenSansFamilyResolved,
            reason: '${w.runtimeType}: "${t.data}"',
          );
        }
      }
    });
  });
}
