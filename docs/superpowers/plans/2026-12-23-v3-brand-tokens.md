# Eden UI v3 Brand Tokens Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add AODex's brand tokens and bundled fonts to eden_ui_flutter as an additive v3 API, so AODex can later switch by import swap with zero golden diffs.

**Architecture:** This is a port of three AODex files, not a redesign. A new `lib/src/theme/brand/` folder holds the contrast helpers, `EdenBrandColors` + `EdenBrandTokens` (a ThemeExtension) and the font constants. The 8 TTFs and their OFL licenses ship under `lib/assets/fonts/theme/`. A `loadEdenBrandFonts()` helper in `lib/testing/` registers the TTFs under their package-resolved family names. The library's story goldens prove both themes.

**Tech Stack:** Flutter >=3.47.5, Dart ^3.13.4, flutter_test, the existing story/golden pipeline (Linux-only, baselines from the CI `update_goldens` dispatch).

**Spec:** `docs/superpowers/specs/2026-12-23-v3-brand-tokens-design.md`

**Source of truth for every port:** aodex `origin/main` **0cc3c472a**. Read it with `git -C ~/Source/aodex show "origin/main:<path>"`. In zsh, write `"${ref}:path"` and never `$ref:path`, because zsh's `:l`/`:f` modifiers silently corrupt the path.
- `flutter/lib/src/common/brand/brand_contrast.dart`
- `flutter/lib/src/common/brand/brand_tokens.dart`
- `flutter/lib/src/common/brand/brand_config.dart` (only the four color fields and `defaultColorPrimary = '#d4a853'`)
- `flutter/lib/src/common/brand/bundled_fonts.dart`
- `flutter/test/brand/brand_contrast_test.dart` (19 cases) and `flutter/test/brand/brand_tokens_test.dart`
- `flutter/test/fixtures/partner_brand_fixture.dart`
- `flutter/assets/fonts/theme/*.ttf` (8 files) and `flutter/assets/licenses/{plus-jakarta-sans,outfit}-ofl.txt`

## Global Constraints

- Additive only. Do not modify `EdenTheme`, `EdenColors`, the presets, or any existing golden.
- No dark-mode status colors and no map colors.
- Field names, field order, literal values, `copyWith`, `lerp`, `==`/`hashCode`, `toString` format and the contrast algorithms are copied verbatim from AODex. The only change is the rename: `BrandTokens`→`EdenBrandTokens`, `BrandConfig`→`EdenBrandColors`, `pickOnColor`→`edenPickOnColor`, `ensureTextContrast`→`edenEnsureTextContrast`, `ensureNonTextContrast`→`edenEnsureNonTextContrast`, `contrastRatio`→`edenContrastRatio`, `brandHex`→`edenBrandHex`, `brandInk`→`kEdenBrandInk`, `brandWhite`→`kEdenBrandWhite`. Keep the `logKey` parameter and the log-once-via-`debugPrint` behavior as they are.
- TTFs are byte-identical to aodex `flutter/assets/fonts/theme/`. Verify with `cmp`.
- Family names: `PlusJakartaSansShell` (weights 400/500/600/700/800) and `OutfitBundled` (600/700/800).
- Fixtures are hand-copied from AODex with a `// from aodex 0cc3c472a <path>` comment. Never generate them.
- Every `flutter` command runs as `~/.local/bin/heavy flutter … ` with `-j 1` where it applies.
- Commits go `test:` → `feat:` (→ `refactor:`) for each task, on branch `feat/v3-brand-tokens`. Do not push, open a PR, merge or tag.

## Review Focus

1. **Package-font resolution in tests.** A widget that asks for `fontFamily: kEdenSansFamily, package: 'eden_ui_flutter'` must render real glyphs, not Ahem, once `loadEdenBrandFonts()` has run. Task 3 pins this with a width check.
2. **A consumer's asset key.** Inside the library the asset key may be `lib/assets/...`; in an app it is `packages/eden_ui_flutter/lib/assets/...`. The helper must work in both. Task 3 tries the package key first, then falls back to the bare key, and tests the fallback.
3. **Brand override with a malformed hex.** `EdenBrandTokens.from` must fall back exactly as AODex does, and log once per key. Task 2 ports AODex's partner and malformed cases.
4. **`lerp` against a different extension type, or null.** It returns `this`. Ported in Task 2.
5. **Pinned danger/warning values.** `aoLight.danger` comes from `EdenColors.error` (#EF4444) and warning from `EdenColors.warning` (#F59E0B). Both are unchanged between eden_ui v2.1.0 (AODex's pin) and main. Task 2 pins the hex values so a later EdenColors change can't silently move AODex.

---

### Task 1: Contrast helpers

**Files:**
- Create: `lib/src/theme/brand/eden_brand_contrast.dart`
- Modify: `lib/eden_ui.dart` (export it next to the other `src/theme/` exports)
- Test: `test/theme/brand/eden_brand_contrast_test.dart`

**Interfaces:**
- Produces: `double edenContrastRatio(Color a, Color b)`, `Color edenPickOnColor(Color fill)`, `Color edenEnsureTextContrast(Color c, {required Color bg, required Brightness mode, required Color fallback, String? logKey})`, `Color edenEnsureNonTextContrast(...)` (same signature), `String edenBrandHex(Color c)`, `const kEdenBrandInk = Color(0xFF0A0A0A)`, `const kEdenBrandWhite = Color(0xFFFFFFFF)`.

- [ ] **Step 1:** Port all 19 cases from aodex `brand_contrast_test.dart` with the renames applied and the assertions unchanged.
- [ ] **Step 2:** Run `~/.local/bin/heavy flutter test test/theme/brand/eden_brand_contrast_test.dart`. Expected: FAIL to compile, because the symbols don't exist yet. Commit `test: port AODex brand contrast cases`.
- [ ] **Step 3:** Port `brand_contrast.dart` into the new file with the renames. Keep the private consts (`_textAA = 4.5`, `_nonTextAA = 3.0`, `_lightnessStep = 0.04`, `_maxSteps = 12`).
- [ ] **Step 4:** Run the same command. Expected: 19 pass. Commit `feat(brand): contrast helpers ported from AODex`.

### Task 2: EdenBrandColors + EdenBrandTokens

**Files:**
- Create: `lib/src/theme/brand/eden_brand_tokens.dart` (holds `EdenBrandColors`, `EdenBrandTokens` and the `EdenBrandTokensContext` extension)
- Modify: `lib/eden_ui.dart`
- Create: `test/theme/brand/_fixtures/ao_token_table.dart` (the 18×2 hex values, hand-copied) and `test/theme/brand/_fixtures/partner_brand_fixture.dart` (ported)
- Test: `test/theme/brand/eden_brand_tokens_test.dart`

**Interfaces:**
- Consumes: Task 1's helpers.
- Produces:
  - `class EdenBrandColors { const EdenBrandColors({String colorPrimary = defaultColorPrimary, String? colorPrimaryDark, String? colorAccent, String? colorAccentDark}); static const defaultColorPrimary = '#d4a853'; }`
  - `class EdenBrandTokens extends ThemeExtension<EdenBrandTokens>` with the 18 `Color` fields in AODex order, `static EdenBrandTokens from(EdenBrandColors brand, Brightness mode)`, `static const aoLight`, `static const aoDark`, `Color mutedTextOn(Color fill, Brightness mode)`, `Color accentTextOn(Color fill, Brightness mode)` and `Color get borderOnHighlight`.
  - `extension EdenBrandTokensContext on BuildContext { EdenBrandTokens get edenBrandTokens; }`. It falls back to `EdenBrandTokens.from(const EdenBrandColors(), Theme.of(this).brightness)`.

- [ ] **Step 1:** Write the field-by-field test first: `'aoLight and aoDark equal the AODex table, field by field'`. Iterate the fixture's 18 named hex values for each mode and `expect(edenBrandHex(tokens.<field>), fixture.<field>)`. Include `danger` = `#ef4444`, `warning` = `#f59e0b`, `dangerText` = `#b91c1c` (light) / `#f87171` (dark), and `accentText` = `#8a6520` (light) / `#d4a853` (dark).
- [ ] **Step 2:** Port the remaining AODex `brand_tokens_test.dart` groups with the renames:
  - AO default, partner, AA for every brand and mode
  - the ThemeExtension contract
  - `context.edenBrandTokens`
  - `mutedTextOn` C1–C4
  - `accentTextOn` A1–A5
  
  C4 and A4 use AODex's `goldenBrandTheme`. Replace it with `ThemeData(brightness: mode, extensions: [EdenBrandTokens.from(colors, mode)])`, and keep the same assertions.
- [ ] **Step 3:** Run `~/.local/bin/heavy flutter test test/theme/brand/eden_brand_tokens_test.dart`. Expected: compile FAIL. Commit `test: port AODex brand token cases + field-by-field AO table pin`.
- [ ] **Step 4:** Port `brand_tokens.dart` and the four color fields of `BrandConfig` with the renames. `danger`/`warning` keep referencing `EdenColors.error`/`EdenColors.warning`.
- [ ] **Step 5:** Run the same command. Expected: all pass. Then run `~/.local/bin/heavy flutter analyze lib test/theme/brand`. Expected: no issues. Commit `feat(brand): EdenBrandTokens ported from AODex BrandTokens`.

### Task 3: Bundled fonts + test loader

**Files:**
- Create: `lib/assets/fonts/theme/` (8 TTFs), `lib/assets/fonts/theme/OFL-PlusJakartaSans.txt`, `lib/assets/fonts/theme/OFL-Outfit.txt`
- Create: `lib/src/theme/brand/eden_brand_fonts.dart`
- Create: `lib/testing/eden_brand_fonts.dart`. Export it from `lib/testing.dart`.
- Modify: `pubspec.yaml`. Add a `fonts:` block under `flutter:` with the two families and their weights, pointing at the asset paths above. Add the license files under `assets:`.
- Modify: `test/flutter_test_config.dart`. Call `loadEdenBrandFonts()` alongside the existing google_fonts bootstrap.
- Test: `test/theme/brand/eden_brand_fonts_test.dart`

**Interfaces:**
- Produces:
  - `const kEdenFontPackage = 'eden_ui_flutter'`
  - `const kEdenSansFamily = 'PlusJakartaSansShell'` and `const kEdenDisplayFamily = 'OutfitBundled'`
  - `const kEdenSansFamilyResolved = 'packages/eden_ui_flutter/PlusJakartaSansShell'` and `const kEdenDisplayFamilyResolved = 'packages/eden_ui_flutter/OutfitBundled'`
  - `Future<void> loadEdenBrandFonts({AssetBundle? bundle})`. It is idempotent. For each family it builds one `FontLoader(<resolved name>)`. It reads each TTF from `packages/eden_ui_flutter/lib/assets/fonts/theme/<file>` and falls back to `lib/assets/fonts/theme/<file>` when that key is missing.

- [ ] **Step 1:** Write the tests:
  - `'every bundled TTF is byte-identical to aodex 0cc3c472a'`. Compare the sha256 of each file in the asset dir with a hand-copied map of 8 hashes. Compute the hashes once from `~/Source/aodex` with `shasum -a 256` and paste them, with the SHA comment.
  - `'pubspec declares both families with the AODex weights'`. Parse pubspec.yaml.
  - `'after loadEdenBrandFonts, sans and display render real glyphs, not Ahem'`. Lay out `'iiii'` at fontSize 20 with a TextPainter. Ahem makes every glyph 20 wide, so assert the width is `< 60`, for `kEdenSansFamilyResolved` and `kEdenDisplayFamilyResolved` and for weights 400 and 800.
  - `'loadEdenBrandFonts falls back to the bare asset key'`. Use a fake `AssetBundle` that only serves the bare key.
  - `'loadEdenBrandFonts twice does not throw'`.
- [ ] **Step 2:** Run `~/.local/bin/heavy flutter test test/theme/brand/eden_brand_fonts_test.dart`. Expected: FAIL. Commit `test: pin bundled brand fonts and their test loader`.
- [ ] **Step 3:** Copy the 8 TTFs and the two OFL files from aodex `origin/main`, using `git show` redirected to the file. Then run `cmp` against the aodex blobs: all identical. Add the pubspec block, the constants and the helper.
- [ ] **Step 4:** Run the font test file, then the whole suite with `~/.local/bin/heavy flutter test -j 1`. Expected: all pass, and no existing test or golden changes. Commit `feat(brand): bundle Plus Jakarta Sans and Outfit with a test font loader`.

### Task 4: Theme story goldens

**Files:**
- Create: a story `brand-tokens` in the existing story registry. Find where stories are declared and how `test/stories/_generated/` is produced by reading `test/stories/registry_drift_test.dart` and `generated_freshness_test.dart`, then follow that pattern.
- Regenerate: `test/stories/_generated/` with the repo's generator.

**Interfaces:**
- Consumes: `EdenBrandTokens.aoLight/aoDark`, `kEdenSansFamily`/`kEdenDisplayFamily` with `package: kEdenFontPackage`.
- Produces: the story `brand-tokens` with light and dark variants. It shows:
  - the 18 swatches, each labeled with its field name and hex value
  - a heading line in `OutfitBundled` at 600/700/800
  - a body line in `PlusJakartaSansShell` at 400–800
  - an accent button on `bg`

- [ ] **Step 1:** Add the story and regenerate. `registry_drift_test` and `generated_freshness_test` pass locally. The golden is marked as awaiting its CI baseline, following the repo's `kAwaitingCIBaseline` convention.
- [ ] **Step 2:** Run `~/.local/bin/heavy flutter test -j 1 test/stories/`. Expected: pass. On macOS the goldens skip, which is expected. Commit `test(stories): brand-tokens light/dark story`.
- [ ] **Step 3 (needs the branch pushed, which the controller does after the user OKs it):** Dispatch `gh workflow run ci.yml --ref feat/v3-brand-tokens -f update_goldens=true` and download `regenerated-goldens`. Diff the WHOLE set: expected `new=2 differing=0`. Open both PNGs and confirm real glyphs in both fonts, not boxes. Land the PNGs and the `kAwaitingCIBaseline` removal in one commit.
