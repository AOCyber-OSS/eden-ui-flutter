// The signature capture page and pad: every word from the caller, and the
// opt-in Eden UI v3 look with an inline error (eden-ui-flutter#80).
//
// TEST LIST, written before the code (it is the reviewable artifact):
//
//   labels (the DEFAULT look, which must not change)
//   1. the default labels are the CURRENT English, word for word: Signer,
//      Clear, Save Signature, Saving..., Sign here, "Signed on M/D/YYYY",
//      "Failed to save signature: <error>"; the pad's Undo, Redo, Clear and
//      Pen colour
//   2. a page given no labels draws exactly those words (and the existing
//      eden_signature_capture_page_test, which this file does not touch,
//      still passes)
//   3. custom labels replace EVERY word the page draws on its own: the signer
//      fallback, both Clears, Save, Saving..., the placeholder and the signed-on
//      line; a signerName is still the caller's name over the signer fallback
//   4. custom labels reach the pad: Undo, Redo, Clear and Pen colour tooltips
//   5. the failure message comes from labels.saveFailed (default look: still
//      a SnackBar, with the custom words)
//
//   the default look keeps its SnackBar
//   6. onSigned throws -> a SnackBar with "Failed to save signature: ..." and
//      NO inline error line; the page stays and Save is enabled again
//
//   the v3 look (opt-in: a theme carrying EdenFieldV3Style)
//   7. onSigned throws -> NO SnackBar; an inline error line under the pad with
//      EXACTLY the text the SnackBar would have carried, above the signer row,
//      as a live region, in the urgent tone's ink at 4.5:1, with an urgent dot
//   8. the inline line uses labels.saveFailed too
//   9. the error goes away when the signer clears, draws again, or saves again
//  10. v3 draws no word the default look does not: the two pages' texts are the
//      same set
//  11. v3 buttons are 48 tall, the words are Plus Jakarta Sans via the package,
//      the instructions are secondary page text, and the pad is a surface with
//      a hairline whose placeholder reaches 4.5:1 on it, light and dark
//  12. v3 behaviour is unchanged: Save pops with the result, and with no
//      strokes Save is disabled
//  13. 320 wide at 2.0 text scale with a long error: no overflow
//  14. the app bar's Clear is 48 tall and 4.5:1 on the app bar in v3 (the
//      default look's is the theme primary, gold, 2.20:1, and stays so)
//  15. at 320 wide the Save label wraps between words and never inside one
//
// NO NEW USER-FACING STRING: every default is the English the page already
// drew, and the v3 error line is the same message the SnackBar carried.
library;

import 'dart:async';

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../_fixtures/eden_signature_capture_page_fixtures.dart';

const ValueKey<String> _errorKey = ValueKey<String>('eden-signature-error');
const ValueKey<String> _dotKey = ValueKey<String>('eden-status-dot');

EdenBrandTokens _tokens(Brightness mode) =>
    mode == Brightness.dark ? EdenBrandTokens.aoDark : EdenBrandTokens.aoLight;

EdenSignatureStroke _stroke() =>
    EdenSignatureCapturePageFixtures.sampleStroke();

Future<void> _open(
  WidgetTester tester,
  EdenSignatureCapturePage page, {
  bool v3 = false,
  Brightness mode = Brightness.light,
  double width = 390,
  double height = 800,
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  ThemeData themed(ThemeData base) =>
      v3 ? EdenFieldV3Style.attachTo(base) : base;
  // A second _open in one test must start from no Navigator: the old one
  // would keep the first page on top and hide the Open button.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themed(EdenTheme.light()),
      darkTheme: themed(EdenTheme.dark()),
      themeMode: mode == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      builder: (BuildContext context, Widget? app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Builder(
        builder: (BuildContext ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx)
                  .push<void>(MaterialPageRoute<void>(builder: (_) => page)),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

EdenSignatureCapturePage _signed({
  Future<void> Function(EdenSignatureCaptureResult)? onSigned,
  EdenSignatureCaptureLabels labels = const EdenSignatureCaptureLabels(),
  String? signerName,
  bool withStroke = true,
}) => EdenSignatureCapturePage(
  initialStrokes: withStroke ? <EdenSignatureStroke>[_stroke()] : const [],
  onSigned: onSigned,
  labels: labels,
  signerName: signerName,
);

Future<void> _tapSave(
  WidgetTester tester, [
  String label = 'Save Signature',
]) async {
  await tester.tap(find.widgetWithText(FilledButton, label));
  await tester.pumpAndSettle();
}

List<String> _texts(WidgetTester tester) =>
    tester
        .widgetList<Text>(find.byType(Text))
        .map((Text t) => t.data)
        .whereType<String>()
        .toList()
      ..sort();

void main() {
  group('labels', () {
    test('case 1: the defaults are the current English, word for word', () {
      const EdenSignatureCaptureLabels l = EdenSignatureCaptureLabels();
      expect(l.signer, 'Signer');
      expect(l.clear, 'Clear');
      expect(l.save, 'Save Signature');
      expect(l.saving, 'Saving...');
      expect(l.placeholder, 'Sign here');
      expect(l.signedOn(DateTime(2026, 5, 4)), 'Signed on 5/4/2026');
      expect(l.signedOn(DateTime(2026, 12, 29)), 'Signed on 12/29/2026');
      expect(l.saveFailed('boom'), 'Failed to save signature: boom');
      expect(
        l.saveFailed(Exception('boom')),
        'Failed to save signature: Exception: boom',
      );

      const EdenSignaturePadLabels p = EdenSignaturePadLabels();
      expect(p.undo, 'Undo');
      expect(p.redo, 'Redo');
      expect(p.clear, 'Clear');
      expect(p.penColour, 'Pen colour');
    });

    testWidgets('case 2: a page with no labels draws the current words', (
      tester,
    ) async {
      await _open(tester, _signed());
      expect(find.text('Signer'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Clear'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Clear'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Save Signature'),
        findsOneWidget,
      );
      final DateTime now = DateTime.now();
      expect(
        find.text('Signed on ${now.month}/${now.day}/${now.year}'),
        findsOneWidget,
      );

      await _open(tester, _signed(withStroke: false));
      expect(find.text('Sign here'), findsOneWidget);
    });

    testWidgets('case 3: custom labels replace every word the page draws', (
      tester,
    ) async {
      const EdenSignatureCaptureLabels de = EdenSignatureCaptureLabels(
        signer: 'Unterzeichner',
        clear: 'Löschen',
        save: 'Unterschrift speichern',
        saving: 'Speichert...',
        placeholder: 'Hier unterschreiben',
        signedOn: _germanDate,
        saveFailed: _germanFailure,
      );
      final Completer<void> gate = Completer<void>();
      await _open(tester, _signed(labels: de, onSigned: (_) => gate.future));

      expect(find.text('Unterzeichner'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Löschen'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Löschen'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Unterschrift speichern'),
        findsOneWidget,
      );
      final DateTime now = DateTime.now();
      expect(
        find.text('Unterschrieben am ${now.day}.${now.month}.${now.year}'),
        findsOneWidget,
      );
      for (final String english in <String>[
        'Signer',
        'Clear',
        'Save Signature',
        'Sign here',
      ]) {
        expect(find.text(english), findsNothing, reason: english);
      }

      await tester.tap(
        find.widgetWithText(FilledButton, 'Unterschrift speichern'),
      );
      await tester.pump();
      expect(find.text('Speichert...'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();

      await _open(tester, _signed(labels: de, withStroke: false));
      expect(find.text('Hier unterschreiben'), findsOneWidget);
      expect(find.text('Sign here'), findsNothing);

      // A name the caller supplies is still the caller's.
      await _open(tester, _signed(labels: de, signerName: 'Frau Becker'));
      expect(find.text('Frau Becker'), findsOneWidget);
      expect(find.text('Unterzeichner'), findsNothing);
    });

    testWidgets('case 4: custom labels reach the pad toolbar tooltips', (
      tester,
    ) async {
      Future<void> pad(EdenSignaturePadLabels? labels) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: labels == null
                ? const EdenSignaturePad()
                : EdenSignaturePad(labels: labels),
          ),
        ),
      );

      await pad(null);
      expect(find.byTooltip('Undo'), findsOneWidget);
      expect(find.byTooltip('Redo'), findsOneWidget);
      expect(find.byTooltip('Clear'), findsOneWidget);
      expect(find.byTooltip('Pen colour'), findsNWidgets(3));

      await pad(
        const EdenSignaturePadLabels(
          undo: 'Rückgängig',
          redo: 'Wiederholen',
          clear: 'Löschen',
          penColour: 'Stiftfarbe',
        ),
      );
      expect(find.byTooltip('Rückgängig'), findsOneWidget);
      expect(find.byTooltip('Wiederholen'), findsOneWidget);
      expect(find.byTooltip('Löschen'), findsOneWidget);
      expect(find.byTooltip('Stiftfarbe'), findsNWidgets(3));
      for (final String english in <String>[
        'Undo',
        'Redo',
        'Clear',
        'Pen colour',
      ]) {
        expect(find.byTooltip(english), findsNothing, reason: english);
      }
    });

    testWidgets('case 5: the failure words come from labels.saveFailed', (
      tester,
    ) async {
      await _open(
        tester,
        _signed(
          labels: const EdenSignatureCaptureLabels(saveFailed: _germanFailure),
          onSigned: EdenSignatureCapturePageFixtures.failing('boom'),
        ),
      );
      await _tapSave(tester);
      expect(
        find.text('Speichern fehlgeschlagen: Exception: boom'),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('the default look keeps its SnackBar', () {
    testWidgets(
      'case 6: a throwing onSigned is a SnackBar, not an inline line',
      (tester) async {
        await _open(
          tester,
          _signed(onSigned: EdenSignatureCapturePageFixtures.failing('boom')),
        );
        await _tapSave(tester);

        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text('Failed to save signature: Exception: boom'),
          ),
          findsOneWidget,
        );
        expect(find.byKey(_errorKey), findsNothing);
        expect(find.byType(EdenSignatureCapturePage), findsOneWidget);
        final FilledButton save = tester.widget(
          find.widgetWithText(FilledButton, 'Save Signature'),
        );
        expect(save.onPressed, isNotNull, reason: 'Save is enabled again');
      },
    );
  });

  group('the v3 look', () {
    const String failed = 'Failed to save signature: Exception: boom';

    for (final Brightness mode in Brightness.values) {
      testWidgets('case 7: an inline error, no SnackBar, in ${mode.name}', (
        tester,
      ) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        final EdenBrandTokens t = _tokens(mode);
        await _open(
          tester,
          _signed(onSigned: EdenSignatureCapturePageFixtures.failing('boom')),
          v3: true,
          mode: mode,
        );
        expect(find.byKey(_errorKey), findsNothing);
        await _tapSave(tester);

        expect(find.byType(SnackBar), findsNothing);
        expect(find.byKey(_errorKey), findsOneWidget);
        final Finder words = find.descendant(
          of: find.byKey(_errorKey),
          matching: find.text(failed),
        );
        expect(words, findsOneWidget, reason: 'the same text the SnackBar had');

        // Under the pad, above the signer row.
        final Rect error = tester.getRect(find.byKey(_errorKey));
        expect(
          error.top,
          greaterThanOrEqualTo(
            tester.getRect(find.byType(EdenSignaturePad)).bottom,
          ),
        );
        expect(
          error.bottom,
          lessThanOrEqualTo(tester.getRect(find.text('Signer')).top),
        );

        // Urgent tone: the dot, and ink at 4.5:1 on the page and the surface.
        final EdenFieldStatusColors tone = edenFieldStatusColors(
          EdenFieldStatus.urgent,
          mode,
        );
        final DecoratedBox dot = tester.widget(
          find.descendant(
            of: find.byKey(_errorKey),
            matching: find.byKey(_dotKey),
          ),
        );
        expect((dot.decoration as BoxDecoration).color, tone.dot);
        final Color ink = tester.widget<Text>(words).style!.color!;
        expect(ink, tone.ink);
        expect(edenContrastRatio(ink, t.bg), greaterThanOrEqualTo(4.5));
        expect(edenContrastRatio(ink, t.surface), greaterThanOrEqualTo(4.5));

        // A live region, so a screen reader hears the failure the way it
        // heard the SnackBar.
        final SemanticsNode live = tester.getSemantics(
          find.bySemanticsLabel(failed),
        );
        expect(live.getSemanticsData().flagsCollection.isLiveRegion, isTrue);

        expect(find.byType(EdenSignatureCapturePage), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('case 8: the inline line uses labels.saveFailed too', (
      tester,
    ) async {
      await _open(
        tester,
        _signed(
          labels: const EdenSignatureCaptureLabels(saveFailed: _germanFailure),
          onSigned: EdenSignatureCapturePageFixtures.failing('boom'),
        ),
        v3: true,
      );
      await _tapSave(tester);
      expect(
        find.descendant(
          of: find.byKey(_errorKey),
          matching: find.text('Speichern fehlgeschlagen: Exception: boom'),
        ),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets(
      'case 9: the error goes when she clears, draws or saves again',
      (tester) async {
        var attempts = 0;
        Future<void> flaky(EdenSignatureCaptureResult r) async {
          attempts++;
          if (attempts == 1) throw Exception('boom');
        }

        await _open(tester, _signed(onSigned: flaky), v3: true);
        await _tapSave(tester);
        expect(find.byKey(_errorKey), findsOneWidget);

        // Clear removes it.
        await tester.tap(find.widgetWithText(OutlinedButton, 'Clear'));
        await tester.pumpAndSettle();
        expect(find.byKey(_errorKey), findsNothing);

        // Drawing removes it: fail again, then draw a stroke on the pad.
        await _open(
          tester,
          _signed(onSigned: EdenSignatureCapturePageFixtures.failing('boom')),
          v3: true,
        );
        await _tapSave(tester);
        expect(find.byKey(_errorKey), findsOneWidget);
        await tester.dragFrom(
          tester.getCenter(find.byType(EdenSignaturePad)),
          const Offset(60, 20),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(_errorKey), findsNothing);

        // Saving again removes it, and a success pops the page.
        attempts = 0;
        await _open(tester, _signed(onSigned: flaky), v3: true);
        await _tapSave(tester);
        expect(find.byKey(_errorKey), findsOneWidget);
        await _tapSave(tester);
        expect(find.byKey(_errorKey), findsNothing);
        expect(find.byType(EdenSignatureCapturePage), findsNothing);
      },
    );

    testWidgets('case 10: v3 draws no word the default look does not', (
      tester,
    ) async {
      await _open(tester, _signed(signerName: 'Mr. Johnson'));
      final List<String> v2 = _texts(tester);
      await _open(tester, _signed(signerName: 'Mr. Johnson'), v3: true);
      expect(_texts(tester), v2);

      await _open(tester, _signed(withStroke: false));
      final List<String> v2Empty = _texts(tester);
      await _open(tester, _signed(withStroke: false), v3: true);
      expect(_texts(tester), v2Empty);
    });

    for (final Brightness mode in Brightness.values) {
      testWidgets(
        'case 11: 48 buttons, v3 type, a surface pad in ${mode.name}',
        (tester) async {
          final EdenBrandTokens t = _tokens(mode);
          await _open(tester, _signed(withStroke: false), v3: true, mode: mode);

          for (final Finder button in <Finder>[
            find.widgetWithText(OutlinedButton, 'Clear'),
            find.widgetWithText(FilledButton, 'Save Signature'),
          ]) {
            expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          }
          for (final String words in <String>[
            'Please sign in the box below',
            'Signer',
            'Sign here',
          ]) {
            expect(
              tester.widget<Text>(find.text(words)).style!.fontFamily,
              kEdenSansFamilyResolved,
              reason: words,
            );
          }
          expect(
            tester
                .widget<Text>(find.text('Please sign in the box below'))
                .style!
                .color,
            t.textSecondary,
          );

          final BoxDecoration pad =
              tester
                      .widget<Container>(
                        find
                            .descendant(
                              of: find.byType(EdenSignaturePad),
                              matching: find.byType(Container),
                            )
                            .first,
                      )
                      .decoration!
                  as BoxDecoration;
          expect(pad.color, t.surface);
          expect((pad.border! as Border).top.color, t.border);
          final Color hint = tester
              .widget<Text>(find.text('Sign here'))
              .style!
              .color!;
          expect(edenContrastRatio(hint, t.surface), greaterThanOrEqualTo(4.5));
        },
      );
    }

    testWidgets(
      'case 12: v3 saves, pops with the result, and gates on strokes',
      (tester) async {
        final (
          List<EdenSignatureCaptureResult> captured,
          Future<void> Function(EdenSignatureCaptureResult) signed,
        ) = EdenSignatureCapturePageFixtures.recorder();
        await _open(tester, _signed(onSigned: signed), v3: true);
        await _tapSave(tester);
        expect(captured, hasLength(1));
        expect(find.byType(EdenSignatureCapturePage), findsNothing);

        await _open(tester, _signed(withStroke: false), v3: true);
        final FilledButton save = tester.widget(
          find.widgetWithText(FilledButton, 'Save Signature'),
        );
        expect(save.onPressed, isNull);
      },
    );

    for (final Brightness mode in Brightness.values) {
      testWidgets('case 14: the app bar Clear is 4.5:1 and 48 in ${mode.name}', (
        tester,
      ) async {
        // Found by running the signature-v3/page-390 story through the oracle:
        // the app bar's Clear is a TextButton in the theme primary, which is
        // AO gold, 2.20:1 on a white app bar.
        await _open(tester, _signed(), v3: true, mode: mode);

        final Finder clear = find.widgetWithText(TextButton, 'Clear');
        expect(tester.getSize(clear).height, greaterThanOrEqualTo(48));
        final TextButton button = tester.widget(clear);
        final Color ink = button.style!.foregroundColor!.resolve(
          <WidgetState>{},
        )!;
        final Color bar = Theme.of(tester.element(find.byType(AppBar)))
            .colorScheme
            .surface;
        expect(edenContrastRatio(ink, bar), greaterThanOrEqualTo(4.5));
        // The words get their face from the button's textStyle: the Text
        // itself carries none.
        expect(
          button.style!.textStyle!.resolve(<WidgetState>{})!.fontFamily,
          kEdenSansFamilyResolved,
        );
      });
    }

    testWidgets(
      'case 15: at 320 the Save label wraps between words, not in one',
      (tester) async {
        // Found by looking at the signature-v3/error-narrow render: "Save
        // Signature" broke as "Save" / "Signatur" / "e", because the button kept
        // Material's 24px side padding. 14px bold is 18.2px a line: two lines
        // (Save / Signature) is under 40, three (a word broken) is not.
        await _open(tester, _signed(), v3: true, width: 320);
        final double height = tester
            .getSize(find.text('Save Signature'))
            .height;
        expect(
          height,
          lessThan(40),
          reason: 'Save / Signature, not Signatur / e',
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('case 14b: the default look keeps its gold app bar Clear', (
      tester,
    ) async {
      await _open(tester, _signed());
      final TextButton button = tester.widget(
        find.widgetWithText(TextButton, 'Clear'),
      );
      expect(button.style, isNull);
    });

    testWidgets(
      'case 13: 320 wide at 2.0 scale with a long error, no overflow',
      (tester) async {
        await _open(
          tester,
          _signed(
            onSigned: EdenSignatureCapturePageFixtures.failing(
              'the server did not answer after three tries and the signature '
              'is still on this device',
            ),
          ),
          v3: true,
          width: 320,
          height: 900,
          textScale: 2.0,
        );
        await _tapSave(tester);
        expect(find.byKey(_errorKey), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

String _germanDate(DateTime d) =>
    'Unterschrieben am ${d.day}.${d.month}.${d.year}';

String _germanFailure(Object error) => 'Speichern fehlgeschlagen: $error';
