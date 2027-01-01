import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// One ranked option in an [EdenSlotChoiceList]: who, when, and why.
@immutable
class EdenSlotChoice {
  const EdenSlotChoice({
    required this.title,
    required this.when,
    this.tag,
    this.reason,
    this.enabled = true,
  });

  /// Who, such as "Priya Shah · Truck 4", or "No truck yet".
  final String title;

  /// When, such as "Fri, Dec 11 · 9:30–11:00 AM".
  final String when;

  /// A short tag after the when line, such as "Suggested".
  final String? tag;

  /// Why it ranks where it does, such as "Same tech as her last visit".
  final String? reason;

  /// False for an option that can't be picked here: muted and inert.
  final bool enabled;
}

/// The ranked technician-and-time list from the approved v3 SlotPicker phone
/// board (eden-ui-flutter#100): best first, one chosen.
///
/// New in v3, so always v3. Every word is the caller's, and so is the order.
/// The choice is neutral (the selected fill and a text-ink edge), never gold:
/// gold belongs to the screen's Book button. Each option is at least 56 tall
/// and a radio to a screen reader.
class EdenSlotChoiceList extends StatelessWidget {
  const EdenSlotChoiceList({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelected,
  });

  /// The options, best first.
  final List<EdenSlotChoice> choices;

  /// The index of the chosen option, or null for none.
  final int? selected;

  /// Called with the index of a tapped option.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < choices.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 8),
          _Choice(
            index: i,
            choice: choices[i],
            on: selected == i,
            onTap: () => onSelected(i),
            tokens: t,
            surface: s,
          ),
        ],
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.index,
    required this.choice,
    required this.on,
    required this.onTap,
    required this.tokens,
    required this.surface,
  });

  final int index;
  final EdenSlotChoice choice;
  final bool on;
  final VoidCallback onTap;
  final EdenBrandTokens tokens;
  final EdenSurfaceV3Tokens surface;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = tokens;
    final bool live = choice.enabled;
    final Color ink = live ? t.text : t.textMuted;
    final Color quiet = live ? t.textSecondary : t.textMuted;
    final String? tag = choice.tag;
    final String? reason = choice.reason;
    final BorderRadius radius = BorderRadius.circular(10);
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      enabled: live,
      label: <String>[choice.title, choice.when, ?tag, ?reason].join(', '),
      excludeSemantics: true,
      child: DecoratedBox(
        key: ValueKey<String>('eden-slot-choice-$index'),
        decoration: BoxDecoration(
          color: on ? surface.selectedFill : t.surface,
          border: Border.all(color: on ? t.text : t.border, width: on ? 1.5 : 1),
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          child: InkWell(
            onTap: live ? onTap : null,
            borderRadius: radius,
            overlayColor: edenNeutralOverlay(t),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _Radio(
                        boxKey: ValueKey<String>('eden-slot-choice-radio-$index'),
                        on: on,
                        tokens: t,
                        surface: surface,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            choice.title,
                            style: edenPhoneText(15, FontWeight.w700, ink),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                choice.when,
                                style: edenPhoneText(13, FontWeight.w500, ink),
                              ),
                              if (tag != null)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: surface.nowFill,
                                    border: Border.all(color: surface.nowLine),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 1,
                                    ),
                                    child: Text(
                                      tag,
                                      style: edenPhoneText(
                                        11.5,
                                        FontWeight.w700,
                                        t.text,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (reason != null) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              reason,
                              style: edenPhoneText(13, FontWeight.w400, quiet),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({
    required this.boxKey,
    required this.on,
    required this.tokens,
    required this.surface,
  });

  final Key boxKey;
  final bool on;
  final EdenBrandTokens tokens;
  final EdenSurfaceV3Tokens surface;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 18,
    child: DecoratedBox(
      key: boxKey,
      decoration: BoxDecoration(
        color: on ? tokens.text : tokens.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: on ? tokens.text : surface.controlEdge,
          width: 2,
        ),
      ),
      child: on
          ? Center(
              child: SizedBox.square(
                dimension: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            )
          : null,
    ),
  );
}

/// One start time in an [EdenStartTimeGrid].
@immutable
class EdenStartTime {
  const EdenStartTime({
    required this.label,
    this.sub,
    this.available = true,
  });

  /// The time, such as "9:30".
  final String label;

  /// The small line under it, such as "Open" or who holds it.
  final String? sub;

  /// False for a taken time: muted and inert.
  final bool available;
}

/// The start-time chips from the approved v3 SlotPicker phone board
/// (eden-ui-flutter#100). They wrap; a taken time is muted and cannot be
/// chosen; the chosen one is the neutral selected look. Each chip is at least
/// 48 tall and a radio to a screen reader. Every word is the caller's.
class EdenStartTimeGrid extends StatelessWidget {
  const EdenStartTimeGrid({
    super.key,
    required this.times,
    required this.selected,
    required this.onSelected,
  });

  /// The times, in order.
  final List<EdenStartTime> times;

  /// The index of the chosen time, or null.
  final int? selected;

  /// Called with the index of a tapped, open time.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final BorderRadius radius = BorderRadius.circular(10);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (int i = 0; i < times.length; i++)
          Builder(
            builder: (BuildContext context) {
              final EdenStartTime time = times[i];
              final bool on = selected == i;
              final bool open = time.available;
              final Color ink = open ? t.text : t.textMuted;
              final String? sub = time.sub;
              return Semantics(
                container: true,
                inMutuallyExclusiveGroup: true,
                checked: on,
                button: true,
                enabled: open,
                label: <String>[time.label, ?sub].join(', '),
                excludeSemantics: true,
                child: DecoratedBox(
                  key: ValueKey<String>('eden-start-time-$i'),
                  decoration: BoxDecoration(
                    color: on
                        ? s.selectedFill
                        : open
                        ? t.surface
                        : t.bg,
                    border: Border.all(
                      color: on ? t.text : t.border,
                      width: on ? 1.5 : 1,
                    ),
                    borderRadius: radius,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    borderRadius: radius,
                    child: InkWell(
                      onTap: open ? () => onSelected(i) : null,
                      borderRadius: radius,
                      overlayColor: edenNeutralOverlay(t),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kEdenPhoneMinTarget,
                          minWidth: 76,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                time.label,
                                style: edenPhoneText(15, FontWeight.w700, ink),
                              ),
                              if (sub != null)
                                Text(
                                  sub,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: edenPhoneText(
                                    12,
                                    FontWeight.w400,
                                    open ? t.textSecondary : t.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
