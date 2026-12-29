// `EdenPhoneHeader` -- the phone shell's top row (eden-ui-flutter#79).
//
// TEST LIST, written before the widget (it is the reviewable artifact):
//
//   1. renders the title and the subtitle
//   2. a header with no subtitle draws none and keeps the one-line height
//   3. the Places button fires and carries the semantic label it was given
//   4. the Places button is at least 44 x 44
//   5. the trailing actions render after the title, in the order given
//   6. a long title and subtitle ellipsize at 360 wide and 2.0 text scale
//      without overflowing
//   7. the dark theme draws with the dark tokens
//   8. the text is Plus Jakarta Sans, read through the package font path
//
// NO USER-FACING STRING LIVES IN THE WIDGET: every label below is the
// caller's, so the widget is the same in every language an app ships.
library;

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_support/ui_oracle/wrap.dart';

const ValueKey<String> _placesKey = ValueKey<String>(
  'eden-phone-header-places',
);

Widget _header({
  String title = 'Vendors',
  String? subtitle,
  String placesLabel = 'Open places',
  VoidCallback? onPlaces,
  List<Widget> actions = const <Widget>[],
}) => EdenPhoneHeader(
  title: title,
  subtitle: subtitle,
  placesLabel: placesLabel,
  placesIcon: Icons.menu,
  onPlaces: onPlaces ?? () {},
  actions: actions,
);

void main() {
  testWidgets('case 1: renders the title and the subtitle', (tester) async {
    await wrap(
      tester,
      _header(title: 'Vendors', subtitle: '12 chats in Acme'),
      width: 390,
    );

    expect(find.text('Vendors'), findsOneWidget);
    expect(find.text('12 chats in Acme'), findsOneWidget);
  });

  testWidgets('case 2: no subtitle draws none and keeps the one-line height', (
    tester,
  ) async {
    await wrap(tester, _header(title: 'Vendors'), width: 390);

    expect(find.text('Vendors'), findsOneWidget);
    // One Text in the header body: the title. A reserved, empty subtitle
    // line would be a gap the caller never asked for.
    expect(
      find.descendant(
        of: find.byType(EdenPhoneHeader),
        matching: find.byType(Text),
      ),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byType(EdenPhoneHeader)).height,
      kEdenPhoneHeaderHeight,
    );
  });

  testWidgets(
    'case 3: the Places button fires and carries its semantic label',
    (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await wrap(
        tester,
        _header(placesLabel: 'Open places', onPlaces: () => taps++),
        width: 390,
      );

      final button = find.bySemanticsLabel('Open places');
      expect(button, findsOneWidget);
      expect(
        tester.getSemantics(button),
        isSemantics(
          label: 'Open places',
          isButton: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(button);
      expect(taps, 1);
      handle.dispose();
    },
  );

  testWidgets('case 4: the Places button is at least 44 x 44', (tester) async {
    await wrap(tester, _header(), width: 390);

    final size = tester.getSize(find.byKey(_placesKey));
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });

  testWidgets('case 5: trailing actions render after the title, in order', (
    tester,
  ) async {
    await wrap(
      tester,
      _header(
        actions: const <Widget>[
          Icon(Icons.search, key: ValueKey<String>('action-a')),
          Icon(Icons.more_horiz, key: ValueKey<String>('action-b')),
        ],
      ),
      width: 390,
    );

    final title = tester.getTopLeft(find.text('Vendors')).dx;
    final a = tester.getTopLeft(find.byKey(const ValueKey<String>('action-a')));
    final b = tester.getTopLeft(find.byKey(const ValueKey<String>('action-b')));
    expect(a.dx, greaterThan(title));
    expect(b.dx, greaterThan(a.dx));
    // The Places button leads: it is to the left of the title.
    expect(tester.getTopLeft(find.byKey(_placesKey)).dx, lessThan(title));
  });

  testWidgets('case 6: 2.0 text scale at 360 wide does not overflow', (
    tester,
  ) async {
    await wrap(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: _header(
            title: 'A very long project name that cannot fit on one line',
            subtitle: 'An equally long place label under the title',
            actions: const <Widget>[Icon(Icons.search), Icon(Icons.more_horiz)],
          ),
        ),
      ),
      width: 360,
    );

    // A RenderFlex overflow is reported as a FlutterError, which the test
    // binding holds until it is taken.
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(EdenPhoneHeader)).width, 360);
    // Non-vacuous: an empty widget would also "not overflow". The text is
    // really there, ellipsized to one line each, and the header grew to hold
    // the larger type rather than clipping it.
    expect(find.textContaining('A very long project name'), findsOneWidget);
    expect(
      tester.getSize(find.byType(EdenPhoneHeader)).height,
      greaterThan(kEdenPhoneHeaderHeight),
    );
  });

  testWidgets('case 7: the dark theme draws with the dark tokens', (
    tester,
  ) async {
    await wrap(
      tester,
      _header(subtitle: '12 chats'),
      width: 390,
      themeMode: ThemeMode.dark,
    );

    const dark = EdenBrandTokens.aoDark;
    final surface = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(EdenPhoneHeader),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(surface.color, dark.surface);
    expect(tester.widget<Text>(find.text('Vendors')).style!.color, dark.text);
    expect(
      tester.widget<Text>(find.text('12 chats')).style!.color,
      dark.textMuted,
    );
  });

  testWidgets('case 8: the text is Plus Jakarta Sans via the package path', (
    tester,
  ) async {
    await wrap(tester, _header(subtitle: '12 chats'), width: 390);

    for (final text in <String>['Vendors', '12 chats']) {
      expect(
        tester.widget<Text>(find.text(text)).style!.fontFamily,
        kEdenSansFamilyResolved,
        reason:
            '"$text" must name the brand family so a v3 app that '
            'loaded the fonts draws it',
      );
    }
  });
}
