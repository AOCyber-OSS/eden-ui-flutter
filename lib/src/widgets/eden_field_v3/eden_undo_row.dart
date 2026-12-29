import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// The inline Undo row of Eden UI v3: what changed, and a button to take it
/// back, on the row that changed (eden-ui-flutter#80).
///
/// ```
/// ┌─────────────────────────────────────────────┐
/// │ Moved to Thursday 2:00               [Undo] │
/// └─────────────────────────────────────────────┘
/// ```
///
/// NO TOASTS. The v3 boards undo in place: the row that changed shows this in
/// its own spot until the caller removes it, so the Undo is next to the thing
/// it undoes and does not vanish on a timer a slow thumb cannot beat. The
/// caller owns when the row appears and when it goes (a timer, the next
/// action, a refresh); this widget owns no clock.
///
/// DATA-AGNOSTIC. [label] and [undoLabel] are the caller's, so the row is the
/// same in every language an app ships. No string lives here.
///
/// LOOK. The elevated surface with an 8px radius, [EdenBrandTokens.text] for
/// the label, and the accent AS TEXT for Undo ([EdenBrandTokens.accentTextOn]
/// the row's own fill, so it is 4.5:1 on it in light and dark). Never a gold
/// fill: Undo is not the screen's main action. Plus Jakarta Sans through the
/// package path: an app that awaited `loadEdenBrandFonts()` draws it.
///
/// TARGETS. The Undo button and the row are at least [kEdenPhoneMinTarget]
/// (48), above the 44 floor of both Material and iOS.
///
/// SEMANTICS. The row is a live region, so a screen reader announces the
/// change when it appears, which is what a toast's announcement did. Undo is
/// its own button node. A null [onUndo] (the undo is running) disables it, and
/// it is then not an enabled button.
///
/// TEXT SCALE. The label wraps to two lines and then ellipsizes; the row grows
/// to hold it and Undo keeps its whole label and its 48 target.
class EdenUndoRow extends StatelessWidget {
  const EdenUndoRow({
    required this.label,
    required this.undoLabel,
    required this.onUndo,
    this.icon,
    super.key,
  });

  /// The key of the Undo button.
  static const Key undoKey = ValueKey<String>('eden-undo-row-undo');

  /// The key of the row.
  static const Key rowKey = ValueKey<String>('eden-undo-row');

  /// What changed, in the app's language: "Moved to Thursday 2:00".
  final String label;

  /// The Undo button's words, in the app's language.
  final String undoLabel;

  /// Takes the change back. Null disables the button (the undo is running).
  final VoidCallback? onUndo;

  /// A leading icon, drawn when given.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    final Color fill = t.elevated;
    final Color ink = t.accentTextOn(fill, mode);
    final bool enabled = onUndo != null;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        key: rowKey,
        color: fill,
        borderRadius: BorderRadius.circular(EdenRadii.md),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
          child: Row(
            children: <Widget>[
              const SizedBox(width: EdenSpacing.space3),
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20, color: t.textSecondary),
                const SizedBox(width: EdenSpacing.space2),
              ],
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: EdenSpacing.space2,
                  ),
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: edenPhoneText(14, FontWeight.w600, t.text),
                  ),
                ),
              ),
              Semantics(
                container: true,
                button: true,
                enabled: enabled,
                label: undoLabel,
                excludeSemantics: true,
                onTap: onUndo,
                child: InkWell(
                  key: undoKey,
                  onTap: onUndo,
                  overlayColor: edenNeutralOverlay(t),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: kEdenPhoneMinTarget,
                      minHeight: kEdenPhoneMinTarget,
                    ),
                    // widthFactor and heightFactor 1 size the Center to its
                    // child, so the 48 minimum above is the button's size. A
                    // bare Center fills a bounded parent (the row would be
                    // as tall as the screen) and passes an "at least 48" test.
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: EdenSpacing.space3,
                        ),
                        child: Text(
                          undoLabel,
                          maxLines: 1,
                          style: edenPhoneText(
                            14,
                            FontWeight.w700,
                            enabled ? ink : t.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
