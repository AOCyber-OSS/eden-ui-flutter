// `EdenPlacesSheet` -- the phone shell's Places frame (eden-ui-flutter#79).
//
// TEST LIST, written before the widget (it is the reviewable artifact):
//
//   places
//   1. renders every place in the order given, each with its icon
//   2. an available place fires its onTap
//   3. the selected place has selected semantics and a NEUTRAL fill: not
//      gold, not the second accent, and not the fill an unselected row has
//   4. an unavailable place (onTap null) shows its reason, does not fire,
//      and is not an enabled button to a screen reader
//   5. a reason on a place that IS available is not shown
//
//   frame
//   6. the close button fires and carries the label it was given
//   7. the drag handle is drawn
//   8. mode segments switch: tapping one moves the selected semantics
//   9. a company slot renders where given and is absent when not
//  10. a footer renders pinned below the list and is absent when not
//  11. absent optional slots leave no gap: adding a footer or segments grows
//      the sheet by exactly the height of what was added
//  12. the app-side child renders below the places
//  13. a list taller than the sheet scrolls and keeps the footer pinned
//
//   environment
//  14. 2.0 text scale at 360 wide does not overflow, with every slot used
//  15. the dark theme draws with the dark tokens, selected fill included
//  16. the row text is Plus Jakarta Sans via the package font path
//
// NO USER-FACING STRING LIVES IN THE WIDGET: every label below is the
// caller's.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/ui_oracle/wrap.dart';

const ValueKey<String> _footerKey = ValueKey<String>('eden-places-footer');
const ValueKey<String> _modesKey = ValueKey<String>('eden-places-modes');
const ValueKey<String> _companyKey = ValueKey<String>('eden-places-company');
const ValueKey<String> _handleKey = ValueKey<String>('eden-places-handle');
const ValueKey<String> _closeKey = ValueKey<String>('eden-places-close');

ValueKey<String> _rowKey(int index) =>
    ValueKey<String>('eden-places-row-$index');

List<EdenPlace> _places({
  VoidCallback? onWork,
  VoidCallback? onShared,
  bool sharedSelected = false,
}) => <EdenPlace>[
  EdenPlace(
    label: 'Your work',
    icon: Icons.work_outline,
    selected: !sharedSelected,
    onTap: onWork ?? () {},
  ),
  EdenPlace(
    label: 'Shared with me',
    icon: Icons.group_outlined,
    selected: sharedSelected,
    onTap: onShared ?? () {},
  ),
  const EdenPlace(
    label: 'Team settings',
    icon: Icons.settings_outlined,
    onTap: null,
    reason: 'Ask an admin for access',
  ),
];

Widget _sheet({
  List<EdenPlace>? places,
  VoidCallback? onClose,
  String closeLabel = 'Close places',
  Widget? companySwitcher,
  List<EdenPlacesSegment> modes = const <EdenPlacesSegment>[],
  Widget? child,
  Widget? footer,
}) => EdenPlacesSheet(
  closeLabel: closeLabel,
  onClose: onClose ?? () {},
  places: places ?? _places(),
  companySwitcher: companySwitcher,
  modes: modes,
  footer: footer,
  child: child,
);

Widget _company() => const SizedBox(
  height: 40,
  child: Align(alignment: Alignment.centerLeft, child: Text('Acme Plumbing')),
);

Widget _scaled(Widget child, double scale) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child,
  ),
);

Material _rowMaterial(WidgetTester tester, int index) =>
    tester.widget<Material>(find.byKey(_rowKey(index)));

void main() {
  group('places', () {
    testWidgets('case 1: renders every place in order, each with its icon', (
      tester,
    ) async {
      await wrap(tester, _sheet(), width: 390);

      for (final label in <String>[
        'Your work',
        'Shared with me',
        'Team settings',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      for (final icon in <IconData>[
        Icons.work_outline,
        Icons.group_outlined,
        Icons.settings_outlined,
      ]) {
        expect(find.byIcon(icon), findsOneWidget);
      }
      final work = tester.getTopLeft(find.text('Your work')).dy;
      final shared = tester.getTopLeft(find.text('Shared with me')).dy;
      final team = tester.getTopLeft(find.text('Team settings')).dy;
      expect(work, lessThan(shared));
      expect(shared, lessThan(team));
    });

    testWidgets('case 2: an available place fires its onTap', (tester) async {
      var shared = 0;
      await wrap(
        tester,
        _sheet(places: _places(onShared: () => shared++)),
        width: 390,
      );

      await tester.tap(find.text('Shared with me'));
      expect(shared, 1);
    });

    testWidgets('case 3: the selected place has selected semantics and a '
        'neutral fill', (tester) async {
      final handle = tester.ensureSemantics();
      await wrap(tester, _sheet(), width: 390);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Your work')),
        isSemantics(isSelected: true, isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Shared with me')),
        isNot(isSemantics(isSelected: true)),
      );

      const tokens = EdenBrandTokens.aoLight;
      final selectedFill = _rowMaterial(tester, 0).color;
      // The fill is the neutral one the library exports, so an app drawing
      // its own drill-down rows can match it.
      expect(selectedFill, edenNeutralSelectedFill(tokens));
      // NOT gold: neither the accent fill nor the second accent.
      expect(selectedFill, isNot(tokens.accent));
      expect(selectedFill, isNot(tokens.accent2));
      // And it is a fill an unselected row does not have.
      expect(_rowMaterial(tester, 1).color, Colors.transparent);
      handle.dispose();
    });

    testWidgets('case 4: an unavailable place shows its reason, does not '
        'fire, and is not an enabled button', (tester) async {
      final handle = tester.ensureSemantics();
      var fired = 0;
      final places = <EdenPlace>[
        EdenPlace(
          label: 'Your work',
          icon: Icons.work_outline,
          onTap: () => fired++,
        ),
        const EdenPlace(
          label: 'Team settings',
          icon: Icons.settings_outlined,
          onTap: null,
          reason: 'Ask an admin for access',
        ),
      ];
      await wrap(tester, _sheet(places: places), width: 390);

      // The reason is painted, under the label.
      expect(find.text('Ask an admin for access'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Ask an admin for access')).dy,
        greaterThan(tester.getTopLeft(find.text('Team settings')).dy),
      );

      // Tapping it does nothing, and not the neighbour either.
      await tester.tap(find.text('Team settings'));
      await tester.tap(find.text('Ask an admin for access'));
      expect(fired, 0);

      // A screen reader hears the label and the reason, as a button that is
      // not enabled and has no tap action.
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Team settings')),
      );
      expect(node.label, contains('Ask an admin for access'));
      expect(node, isSemantics(isButton: true, hasEnabledState: true));
      expect(node, isNot(isSemantics(isEnabled: true)));
      expect(node, isNot(isSemantics(hasTapAction: true)));
      handle.dispose();
    });

    testWidgets('case 5: a reason on an available place is not shown', (
      tester,
    ) async {
      await wrap(
        tester,
        _sheet(
          places: <EdenPlace>[
            EdenPlace(
              label: 'Your work',
              icon: Icons.work_outline,
              onTap: () {},
              reason: 'Should stay hidden',
            ),
          ],
        ),
        width: 390,
      );

      expect(find.text('Your work'), findsOneWidget);
      expect(find.text('Should stay hidden'), findsNothing);
    });
  });

  group('frame', () {
    testWidgets('case 6: the close button fires and carries its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var closed = 0;
      await wrap(
        tester,
        _sheet(closeLabel: 'Close places', onClose: () => closed++),
        width: 390,
      );

      final close = find.bySemanticsLabel('Close places');
      expect(close, findsOneWidget);
      expect(
        tester.getSemantics(close),
        isSemantics(isButton: true, hasTapAction: true),
      );
      final size = tester.getSize(find.byKey(_closeKey));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tester.tap(close);
      expect(closed, 1);
      handle.dispose();
    });

    testWidgets('case 7: the drag handle is drawn', (tester) async {
      await wrap(tester, _sheet(), width: 390);

      expect(find.byKey(_handleKey), findsOneWidget);
      // Centred on the sheet, above everything else.
      final handle = tester.getRect(find.byKey(_handleKey));
      expect(handle.center.dx, closeTo(195, 0.5));
      expect(
        handle.bottom,
        lessThan(tester.getTopLeft(find.byKey(_closeKey)).dy + 1),
      );
    });

    testWidgets('case 8: mode segments switch', (tester) async {
      final handle = tester.ensureSemantics();
      var mode = 0;
      await wrap(
        tester,
        StatefulBuilder(
          builder: (context, setState) => _sheet(
            modes: <EdenPlacesSegment>[
              EdenPlacesSegment(
                label: 'Chats',
                selected: mode == 0,
                onTap: () => setState(() => mode = 0),
              ),
              EdenPlacesSegment(
                label: 'Projects',
                selected: mode == 1,
                onTap: () => setState(() => mode = 1),
              ),
            ],
          ),
        ),
        width: 390,
      );

      Matcher selected(bool on) => on
          ? isSemantics(isSelected: true, isButton: true)
          : isNot(isSemantics(isSelected: true));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Chats')),
        selected(true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Projects')),
        selected(false),
      );

      await tester.tap(find.text('Projects'));
      await tester.pump();

      expect(mode, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Chats')),
        selected(false),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Projects')),
        selected(true),
      );
      handle.dispose();
    });

    testWidgets('case 9: the company slot renders where given and is absent '
        'when not', (tester) async {
      await wrap(tester, _sheet(), width: 390);
      expect(find.byKey(_companyKey), findsNothing);
      final without = tester.getSize(find.byType(EdenPlacesSheet)).height;

      await wrap(tester, _sheet(companySwitcher: _company()), width: 390);
      expect(find.byKey(_companyKey), findsOneWidget);
      expect(find.text('Acme Plumbing'), findsOneWidget);
      // It shares the close button's row, so it costs the sheet no height.
      expect(tester.getSize(find.byType(EdenPlacesSheet)).height, without);
      // Left of the close button.
      expect(
        tester.getTopLeft(find.text('Acme Plumbing')).dx,
        lessThan(tester.getTopLeft(find.byKey(_closeKey)).dx),
      );
    });

    testWidgets('case 10: the footer is pinned below the list and absent '
        'when not given', (tester) async {
      await wrap(tester, _sheet(), width: 390);
      expect(find.byKey(_footerKey), findsNothing);

      await wrap(
        tester,
        _sheet(footer: const Text('Synced 2 minutes ago')),
        width: 390,
      );
      expect(find.byKey(_footerKey), findsOneWidget);
      expect(find.text('Synced 2 minutes ago'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Synced 2 minutes ago')).dy,
        greaterThan(tester.getBottomLeft(find.text('Team settings')).dy),
      );
      // Pinned: the footer sits at the sheet's foot.
      expect(
        tester.getBottomLeft(find.byKey(_footerKey)).dy,
        tester.getBottomLeft(find.byType(EdenPlacesSheet)).dy,
      );
    });

    testWidgets('case 11: absent slots leave no gap; present ones add exactly '
        'their own height', (tester) async {
      await wrap(tester, _sheet(), width: 390);
      final bare = tester.getSize(find.byType(EdenPlacesSheet)).height;

      await wrap(
        tester,
        _sheet(footer: const Text('Synced 2 minutes ago')),
        width: 390,
      );
      final footerHeight = tester.getSize(find.byKey(_footerKey)).height;
      expect(
        tester.getSize(find.byType(EdenPlacesSheet)).height,
        bare + footerHeight,
      );

      await wrap(
        tester,
        _sheet(
          modes: <EdenPlacesSegment>[
            EdenPlacesSegment(label: 'Chats', selected: true, onTap: () {}),
            EdenPlacesSegment(label: 'Projects', selected: false, onTap: () {}),
          ],
        ),
        width: 390,
      );
      final modesHeight = tester.getSize(find.byKey(_modesKey)).height;
      expect(
        tester.getSize(find.byType(EdenPlacesSheet)).height,
        bare + modesHeight,
      );

      // And with neither, the keyed slots are not in the tree at all.
      await wrap(tester, _sheet(), width: 390);
      expect(find.byKey(_footerKey), findsNothing);
      expect(find.byKey(_modesKey), findsNothing);
      expect(find.byKey(_companyKey), findsNothing);
    });

    testWidgets('case 12: the app-side child renders below the places', (
      tester,
    ) async {
      await wrap(tester, _sheet(child: const Text('Folder level')), width: 390);

      expect(find.text('Folder level'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Folder level')).dy,
        greaterThan(tester.getBottomLeft(find.text('Team settings')).dy),
      );
    });

    testWidgets('case 13: a list taller than the sheet scrolls and keeps the '
        'footer pinned', (tester) async {
      final many = <EdenPlace>[
        for (var i = 0; i < 20; i++)
          EdenPlace(
            label: 'Place $i',
            icon: Icons.folder_outlined,
            onTap: () {},
          ),
      ];
      await wrap(
        tester,
        _sheet(places: many, footer: const Text('Synced 2 minutes ago')),
        width: 390,
      );

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text('Place 19')).bottom, greaterThan(800));
      final footerBottom = tester.getBottomLeft(find.byKey(_footerKey)).dy;
      expect(footerBottom, lessThanOrEqualTo(800));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pump();
      expect(
        tester.getRect(find.text('Place 19')).bottom,
        lessThanOrEqualTo(800),
      );
      expect(tester.getBottomLeft(find.byKey(_footerKey)).dy, footerBottom);
    });
  });

  group('environment', () {
    testWidgets('case 14: 2.0 text scale at 360 wide does not overflow with '
        'every slot used', (tester) async {
      await wrap(
        tester,
        _scaled(
          _sheet(
            companySwitcher: _company(),
            modes: <EdenPlacesSegment>[
              EdenPlacesSegment(label: 'Chats', selected: true, onTap: () {}),
              EdenPlacesSegment(
                label: 'Projects',
                selected: false,
                onTap: () {},
              ),
              EdenPlacesSegment(
                label: 'Team files',
                selected: false,
                onTap: () {},
              ),
            ],
            places: <EdenPlace>[
              EdenPlace(
                label: 'Everything that was ever shared with me in Acme',
                icon: Icons.group_outlined,
                selected: true,
                onTap: () {},
              ),
              const EdenPlace(
                label: 'Team settings and billing for the whole company',
                icon: Icons.settings_outlined,
                onTap: null,
                reason:
                    'Ask an admin for access to this place before you '
                    'try to open it',
              ),
            ],
            child: const Text('A drill-down level the app draws itself'),
            footer: const Text('Synced a long time ago, retrying shortly'),
          ),
          2.0,
        ),
        width: 360,
      );

      // A RenderFlex overflow is a FlutterError the binding holds.
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(EdenPlacesSheet)).width, 360);
      // Non-vacuous: an empty widget also "does not overflow". Every slot is
      // really drawn, and the long labels wrapped rather than clipped.
      for (final text in <String>[
        'Acme Plumbing',
        'Chats',
        'Team files',
        'Everything that was ever shared with me in Acme',
        'Team settings and billing for the whole company',
        'A drill-down level the app draws itself',
        'Synced a long time ago, retrying shortly',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(
        tester
            .getSize(
              find.text('Everything that was ever shared with me in Acme'),
            )
            .height,
        greaterThan(16.5 * 2.0 * 1.3),
        reason: 'two lines at 2.0 scale are taller than one',
      );
    });

    testWidgets('case 15: the dark theme draws with the dark tokens', (
      tester,
    ) async {
      await wrap(tester, _sheet(), width: 390, themeMode: ThemeMode.dark);

      const dark = EdenBrandTokens.aoDark;
      final sheet = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(EdenPlacesSheet),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(sheet.color, dark.surface);
      expect(_rowMaterial(tester, 0).color, edenNeutralSelectedFill(dark));
      expect(
        edenNeutralSelectedFill(dark),
        isNot(edenNeutralSelectedFill(EdenBrandTokens.aoLight)),
      );
      expect(
        tester.widget<Text>(find.text('Your work')).style!.color,
        dark.text,
      );
      expect(
        tester.widget<Text>(find.text('Shared with me')).style!.color,
        dark.textSecondary,
      );
      expect(
        tester.widget<Text>(find.text('Team settings')).style!.color,
        dark.textMuted,
      );
    });

    testWidgets('case 16: the row text is Plus Jakarta Sans via the package '
        'path', (tester) async {
      await wrap(tester, _sheet(footer: const Text('Synced')), width: 390);

      for (final text in <String>[
        'Your work',
        'Team settings',
        'Ask an admin for access',
      ]) {
        expect(
          tester.widget<Text>(find.text(text)).style!.fontFamily,
          kEdenSansFamilyResolved,
          reason: '"$text" must name the brand family',
        );
      }
    });
  });
}
