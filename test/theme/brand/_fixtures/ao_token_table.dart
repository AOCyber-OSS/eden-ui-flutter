// Hand-copied from aodex 0cc3c472a flutter/lib/src/common/brand/brand_tokens.dart
// (BrandTokens.aoLight / aoDark), resolving EdenColors.error = #ef4444 and
// EdenColors.warning = #f59e0b as eden_ui v2.1.0 (AODex's pin) defines them.
// Do NOT regenerate. Step 3 of Eden UI v3 swaps AODex onto EdenBrandTokens
// with zero golden diffs, so these must equal what AODex draws today.
library;

/// Field name to lower-case `#rrggbb`, in AODex's field order.
const Map<String, String> kAoLightTable = <String, String>{
  'bg': '#faf9f7',
  'surface': '#ffffff',
  'elevated': '#f2f0ec',
  'border': '#e2ded6',
  'text': '#1a1a1a',
  'textSecondary': '#4a4a4a',
  'textMuted': '#6b6b6b',
  'accent': '#d4a853',
  'onAccent': '#0a0a0a',
  'accentText': '#8a6520',
  'accent2': '#d4a853',
  'onAccent2': '#0a0a0a',
  'accent2Text': '#8a6520',
  'danger': '#ef4444',
  'onDanger': '#0a0a0a',
  'dangerText': '#b91c1c',
  'warning': '#f59e0b',
  'onWarning': '#0a0a0a',
};

const Map<String, String> kAoDarkTable = <String, String>{
  'bg': '#0a0a0a',
  'surface': '#141414',
  'elevated': '#1a1a1a',
  'border': '#2a2a2a',
  'text': '#f5f5f5',
  'textSecondary': '#a0a0a0',
  'textMuted': '#8a8a8a',
  'accent': '#d4a853',
  'onAccent': '#0a0a0a',
  'accentText': '#d4a853',
  'accent2': '#d4a853',
  'onAccent2': '#0a0a0a',
  'accent2Text': '#d4a853',
  'danger': '#ef4444',
  'onDanger': '#0a0a0a',
  'dangerText': '#f87171',
  'warning': '#f59e0b',
  'onWarning': '#0a0a0a',
};
