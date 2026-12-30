import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// The visible box of the check: 24, inside a row that is 48 tall.
const double kEdenChecklistBoxSize = 24;

/// The check glyph inside the box.
const double _kCheckSize = 16;

/// The outline of an unchecked box, and the border of a checked one.
const double _kBoxStroke = 2;

/// The most of the row's width the trailing meta may take. The label keeps the
/// rest, so a long meta ellipsizes and a label never does.
const double _kMetaShare = 0.4;

/// A runtime checklist row of Eden UI v3: the row a tech ticks while DOING a
/// job (eden-ui-flutter#80).
///
/// ```
/// ┌─────────────────────────────────────────────┐
/// │ ☐  Arrival photo                            │
/// │ ☑  Evaporator fan check · Required    4 min │
/// │ ☐  Box temperature after repair             │
/// └─────────────────────────────────────────────┘
/// ```
///
/// The library's `EdenChecklistBuilder` is the AUTHORING surface (build a
/// template, add items, nest them). This is the other end: one row, a
/// checkbox, a label, an optional "required" marker and an optional trailing
/// meta. OPT-IN BY BEING A NEW WIDGET: nothing existing changes.
///
/// DATA-AGNOSTIC. [label], [requiredLabel] and [meta] are the caller's, so the
/// row is the same in every language an app ships. No string lives here; the
/// middle dot between the label and the marker is punctuation, not a word.
///
/// NEUTRAL CHECK. A checked box is filled with [EdenBrandTokens.text] and the
/// check is [EdenBrandTokens.surface], never the accent: gold is for the one
/// main action on a screen, and a ticked row is not an action. An unchecked
/// box is a 2px outline at 3:1 on the surface.
///
/// TARGETS. The whole row is the target: at least [kEdenPhoneMinTarget] (48)
/// tall and as wide as it is given, so a thumb anywhere on the row ticks it,
/// not only on the 24 box.
///
/// DISABLED. A null [onChanged] is a row that cannot be changed (the job is
/// signed off, or the user cannot edit it): the words are muted, the row is
/// inert and a screen reader hears it as not enabled. A checked, disabled row
/// still shows its check.
///
/// SEMANTICS. One node: its label is the label, the marker and the meta joined
/// with commas, so a screen reader hears "Evaporator fan check, Required,
/// 4 min", plus a checked state, enabled, and a tap action.
///
/// TEXT SCALE. The label wraps (it is never ellipsized: an instruction a tech
/// cannot read is a check they tick blind), the row grows to hold it, and the
/// meta stays one line.
class EdenChecklistRow extends StatelessWidget {
  const EdenChecklistRow({
    required this.label,
    required this.checked,
    required this.onChanged,
    this.requiredLabel,
    this.meta,
    super.key,
  });

  /// The key of the row (the tap target).
  static const Key rowKey = ValueKey<String>('eden-checklist-row');

  /// The key of the checkbox.
  static const Key boxKey = ValueKey<String>('eden-checklist-box');

  /// What to check, in the app's language: "Evaporator fan check".
  final String label;

  /// Whether the row is ticked.
  final bool checked;

  /// Called with the NEW value when the row is tapped. Null disables the row.
  final ValueChanged<bool>? onChanged;

  /// The marker of a required row, in the app's language ("Required"), drawn
  /// after the label on the same line. Null for an optional row.
  final String? requiredLabel;

  /// Trailing meta at the right edge ("4 min", who ticked it, when). Null for
  /// none.
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final bool enabled = onChanged != null;
    final Color labelInk = enabled ? t.text : t.textMuted;
    final Color secondaryInk = enabled ? t.textSecondary : t.textMuted;
    final VoidCallback? toggle = enabled ? () => onChanged!(!checked) : null;
    final String spoken = <String?>[
      label,
      requiredLabel,
      meta,
    ].whereType<String>().join(', ');

    return Semantics(
      container: true,
      checked: checked,
      enabled: enabled,
      label: spoken,
      excludeSemantics: true,
      onTap: toggle,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: rowKey,
          onTap: toggle,
          overlayColor: edenNeutralOverlay(t),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) =>
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: kEdenPhoneMinTarget,
                  ),
                  child: Row(
                    children: <Widget>[
                      const SizedBox(width: EdenSpacing.space3),
                      _CheckBox(checked: checked, enabled: enabled, tokens: t),
                      const SizedBox(width: EdenSpacing.space3),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: EdenSpacing.space2,
                          ),
                          child: Text.rich(
                            TextSpan(
                              text: label,
                              style: edenPhoneText(
                                15,
                                FontWeight.w600,
                                labelInk,
                              ),
                              children: <InlineSpan>[
                                if (requiredLabel != null) ...<InlineSpan>[
                                  TextSpan(
                                    text: ' · ',
                                    style: edenPhoneText(
                                      13,
                                      FontWeight.w600,
                                      secondaryInk,
                                    ),
                                  ),
                                  TextSpan(
                                    text: requiredLabel,
                                    style: edenPhoneText(
                                      13,
                                      FontWeight.w600,
                                      secondaryInk,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (meta != null) ...<Widget>[
                        const SizedBox(width: EdenSpacing.space2),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth * _kMetaShare,
                          ),
                          child: Text(
                            meta!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: edenPhoneText(
                              13,
                              FontWeight.w500,
                              secondaryInk,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: EdenSpacing.space3),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// The 24px box: an outline when unchecked, the page text colour with the
/// surface colour's check when checked.
class _CheckBox extends StatelessWidget {
  const _CheckBox({
    required this.checked,
    required this.enabled,
    required this.tokens,
  });

  final bool checked;
  final bool enabled;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color fill = enabled ? tokens.text : tokens.textMuted;
    final Color outline = enabled ? tokens.textMuted : tokens.border;
    return SizedBox.square(
      dimension: kEdenChecklistBoxSize,
      child: DecoratedBox(
        key: EdenChecklistRow.boxKey,
        decoration: BoxDecoration(
          color: checked ? fill : null,
          borderRadius: EdenRadii.borderRadiusSm,
          border: Border.all(
            color: checked ? fill : outline,
            width: _kBoxStroke,
          ),
        ),
        child: checked
            ? Center(
                child: Icon(
                  Icons.check,
                  size: _kCheckSize,
                  color: tokens.surface,
                ),
              )
            : null,
      ),
    );
  }
}
