/// The neutral selection fill of Eden UI v3.
///
/// Its own file, outside `eden_brand_tokens.dart`, because that file is a
/// verbatim port of AODex's `BrandTokens` and is kept in step with it. This
/// is AODex's `hoverFill` (`path_crumbs.dart`), which AODex also draws for a
/// selected row, written against [EdenBrandTokens].
library;

import 'package:flutter/material.dart';

import 'eden_brand_tokens.dart';

/// The fill of the SELECTED row, segment or nav entry: neutral, never gold.
///
/// [EdenBrandTokens.text] at 7% over [EdenBrandTokens.elevated], AODex's
/// `hoverFill` exactly, so a surface that adopts the Eden frame draws the same
/// pixels it drew before. Gold is for the one main action; a current place is
/// not an action. (The v3 canvas names a flat `selected-fill` of #ECEAE6
/// light and #232323 dark; AODex has no such token and draws this derived
/// fill, which is #E3E1DD in light, and the frame follows what ships.)
Color edenNeutralSelectedFill(EdenBrandTokens tokens) =>
    Color.alphaBlend(tokens.text.withValues(alpha: 0.07), tokens.elevated);
