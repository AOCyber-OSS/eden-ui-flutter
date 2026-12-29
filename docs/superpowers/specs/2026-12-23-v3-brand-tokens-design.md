# Eden UI v3 step 2: brand tokens and bundled fonts

Approved by Mark on 2026-12-23. Plan: Eden UI v3 plan doc (FzfzD2zW24kaa2NG96Ch3h), step 2.

## Intent

v3 gives Biz/Trades, salon, AODex and Eden Family one component library, so the apps stop drifting apart. AODex leads on look and feel, so its color tokens and fonts become the library's v3 tokens. This step adds them. Moving AODex's shell (step 3) and the schedule/dispatch components (step 4, owned by the Trades session) build on top of it.

## Goals

- Add an `EdenBrandTokens` ThemeExtension that ports AODex's `BrandTokens` exactly: field names, values, `from()` fallback and contrast logic, `copyWith`, `lerp`, equality, and the derived helpers.
- Ship AODex's light and dark token sets (`aoLight`/`aoDark`), built around AOCore gold #D4A853.
- Bundle the same Plus Jakarta Sans (400–800) and Outfit (600–800) TTFs that AODex bundles, byte-identical, with the same family names.
- Add one golden per theme in the library, and a field-by-field test pinning the token values to AODex's current ones.

## Non-goals

- No change to `EdenTheme`, `EdenColors` or presets. The v2 look is unchanged for every current app.
- No dark-mode status colors and no map colors. Both are held until Mark finishes the mockup review.
- No AODex migration (that is step 3), no release tag (step 5) and no app moves (step 6).

## Anti-goals

- Any pixel change in AODex's 3,064 goldens once AODex swaps imports.
- Any visual change in Biz or Eden Family when they bump the library.

## Approaches considered

- **A (chosen): additive new extension.** Apps opt in one at a time and nothing changes on a bump.
- B: remap the existing EdenColors/EdenTheme to the AO values. Rejected because every app would change color at once.
- C: keep the tokens in AODex and have the library read them through an interface. Rejected because it gives no single source.

## Decided

- Outfit stays for headings and Plus Jakarta Sans is the body font, matching AODex (Mark, 12-23).
- API as sent to the Trades session on 12-23:
  - `EdenBrandTokens` has the same 18 fields.
  - `EdenBrandColors` holds the four brand overrides.
  - The contrast helpers are `edenPickOnColor`, `edenEnsureTextContrast` and `edenBrandHex`, with an optional log callback.
  - `context.edenBrandTokens` reads the tokens from a widget.
  - The font constants are `kEdenSansFamily` / `kEdenDisplayFamily` / `kEdenFontPackage`.
- Source of truth: aodex `flutter/lib/src/common/brand/{brand_tokens,brand_contrast,bundled_fonts}.dart` at aodex origin/main 0cc3c472a.
- The work lands as a draft PR to eden-ui-flutter main, reviewed by the Trades session. Merge and tag go through a5's slot.

## Test font loading (Trades session review, 12-23)

AODex's goldens do not load fonts from the pubspec. In AODex, `test/ui_eval/golden_harness.dart` `loadRealTypeface()` registers the TTFs with `FontLoader` under 'Plus Jakarta Sans' and 'PlusJakartaSansShell'. A package font resolves as `packages/eden_ui_flutter/PlusJakartaSansShell`, which has no loaded font in tests, so it would render as Ahem. Therefore:

- Export the resolved family strings: `kEdenSansFamilyResolved` and `kEdenDisplayFamilyResolved`.
- Ship `loadEdenBrandFonts()` from the main `eden_ui.dart` export. It registers the 8 TTFs under the resolved names, for the library's own tests, for consumer tests, and for a v3 app before `runApp`.
- **Fonts are opt-in (Mark, 12-24).** The TTFs are plain package assets, not a pubspec `fonts:` block. A `fonts:` block puts them in every consumer's FontManifest, and Flutter web fetches those before the first frame (about 460 KB), v3 or not. As assets, web fetches them only when an app calls the loader. Native installs still carry the files (about 451 KiB), because a package's assets are always bundled.
- **AODex must NOT call it in step 3.** Its goldens are drawn with different Plus Jakarta Sans bytes (`test/ui_eval/fonts/`, which differ from `assets/fonts/theme/`), and it never registers Outfit. For zero diffs, AODex keeps `loadRealTypeface()` and adds `kEdenSansFamilyResolved` to its family list. Moving to the shipped bytes, or registering Outfit, is a separate re-baseline for Mark to see. (Corrected after the branch review on 12-23.)
- The library's `brand-tokens/ao` golden pins the library's own rendering with the shipped bytes. It does not prove equality with AODex's goldens.
- The library's own goldens load fonts through that helper, not through the pubspec.
- Ship the OFL licenses next to the TTFs. `registerEdenBrandFontLicenses()` adds them to the licence page, opt-in, because AODex already lists both families itself.
- On their first bump, check AODex's `license_coverage_guard_test.dart`. It needed the two `packages/eden_ui_flutter/*` families only while they were in the FontManifest. With the opt-in fonts they are not, so the guard may need nothing.
- Step 3 will need to update two AODex tests that pin the old asset paths: `shell_theme_test.dart` and `license_coverage_guard_test.dart`.

## Left to the builder

- Exact asset path and pubspec wiring. Flutter resolves package fonts as `packages/eden_ui_flutter/<family>`. Prove glyph-identical rendering with a golden.
- How the field-by-field test sources AODex's values: a hand-copied fixture with a comment naming the aodex SHA, not generated data.
