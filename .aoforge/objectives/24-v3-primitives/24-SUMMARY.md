---
objective: 24-v3-primitives
status: complete
trds: [01, 02, 03]
issue: eden-ui-flutter#88 (PR A)
---

# 24: v3 look for the everyday primitives (PR A)

Opt-in Eden UI v3 look for EdenButton and EdenCard, plus a new EdenIconButton,
from the approved v3 stylesheet (Companion approved-mockups canvas,
`ds/edenuiv3/components/bundle.css`).

## What shipped
- **24-01:** `EdenSurfaceV3Tokens` (`lib/src/theme/brand/eden_surface_v3_tokens.dart`) holds the v3 neutrals that `EdenBrandTokens` lacks, using the stylesheet's literal values in light and dark, plus `context.edenSurfaceV3`. `EdenUiV3Style` is the opt-in ThemeExtension (`attachTo`).
- **24-02:** `EdenButton` returns `EdenButtonV3` early under the style.
  - Variants: primary, secondary, danger, ghost. success, warning, dark and outline-primary draw as secondary.
  - Sizes: 32 / 36 / 44.
  - Covers pill, fullWidth, disabled at 38%, loading, and a padded 48 tap target.
  - New `EdenIconButton`: 36 box, ghost variant, required `semanticLabel` used as the tooltip, 48 hit area on touch.
- **24-03:** `EdenCard` returns `EdenCardV3` early: surface, hairline, radius 12, elev-1, v3 title and meta type, neutral press overlay and a keyboard focus ring. The gradient, glass and image variants are not drawn.
- Stories: `v3-primitives/{buttons,icon-buttons,cards}`. Six baselines await the CI update_goldens dispatch.

## Evidence
- `test/widgets/eden_v3/`: 5 files, all passing (tokens 6, style 3, button, icon button, card).
- Defaults unchanged: one board of all 35 v2 button variant/size combinations plus icon, disabled, loading, outline and pill, and 5 v2 cards, rendered on origin/main ff442f0 and on this branch without the extension. Light and dark PNGs are shasum-identical (light 2d852249…, dark be0e3736…).
- `dart run custom_lint`: no issues. `flutter analyze`: no errors or warnings, and none in the changed files.

## Not in PR A (PR B of #88)
EdenBanner v3, EdenAvatar v3, a new v3 list row.
