import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_selection.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';
import '../scheduler/scheduler_controller.dart';
import '../scheduler/scheduler_models.dart';
import 'eden_field_v3_style.dart';

/// The inset of the selected segment inside its track (the shell's value).
const double _kTrackInset = 2;

/// The Day / Week / Month strip of the scheduler's mobile composite in the
/// Eden UI v3 look (eden-ui-flutter#80): the phone shell's mode segments.
///
/// ```
///  ┌──────────────────────────────┐
///  │ [ Day ]   Week     Month     │   a track in `elevated`; the current
///  └──────────────────────────────┘   segment in the neutral selected fill
/// ```
///
/// `EdenSchedulerMobileView` builds this itself when the ambient theme carries
/// an [EdenSchedulerV3Style]. The words are the v2 strip's (Day, Week, Month).
/// Each segment is at least [kEdenPhoneMinTarget] (48) tall, the current one
/// is bold page text on the neutral fill (never the theme primary), and a
/// screen reader hears a button that is selected, one of a group.
class EdenSchedulerV3ModeStrip extends StatelessWidget {
  const EdenSchedulerV3ModeStrip({required this.controller, super.key});

  /// The key of [view]'s segment (its Material).
  static Key segmentKey(EdenSchedulerView view) =>
      ValueKey<String>('eden-scheduler-v3-mode-${view.name}');

  /// The controller whose `view` the strip shows and sets.
  final EdenSchedulerController controller;

  static const List<EdenSchedulerView> _modes = <EdenSchedulerView>[
    EdenSchedulerView.day,
    EdenSchedulerView.week,
    EdenSchedulerView.month,
  ];

  static const Map<EdenSchedulerView, String> _labels =
      <EdenSchedulerView, String>{
        EdenSchedulerView.day: 'Day',
        EdenSchedulerView.week: 'Week',
        EdenSchedulerView.month: 'Month',
      };

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        EdenSpacing.space4,
        EdenSpacing.space1,
        EdenSpacing.space4,
        EdenSpacing.space2,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.elevated,
          borderRadius: BorderRadius.circular(kEdenControlRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_kTrackInset),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final EdenSchedulerView m in _modes)
                  Expanded(
                    child: _Segment(
                      view: m,
                      label: _labels[m]!,
                      selected: controller.view == m,
                      onTap: () => controller.setView(m),
                      tokens: t,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.view,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tokens,
  });

  final EdenSchedulerView view;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(EdenRadii.md);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        key: EdenSchedulerV3ModeStrip.segmentKey(view),
        color: selected ? edenNeutralSelectedFill(tokens) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected ? BorderSide(color: tokens.border) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(borderRadius: radius),
          overlayColor: edenNeutralOverlay(tokens),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: EdenSpacing.space2,
                  vertical: EdenSpacing.space2,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: edenPhoneText(
                    14,
                    selected ? FontWeight.w700 : FontWeight.w500,
                    selected ? tokens.text : tokens.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The resource chip strip of the scheduler's mobile composite in the Eden UI
/// v3 look (eden-ui-flutter#80): one chip per resource, 48 tall, with a 4px
/// lane edge in the resource's colour (stone for none, never the theme
/// primary).
///
/// ```
///  ┌────────────┐ ┌──────────────────┐
///  │┃ Truck 1   │ │┃ ✓ Truck 2        │   the second is selected: the neutral
///  └────────────┘ └──────────────────┘   fill and a check, never gold
/// ```
///
/// `EdenSchedulerResourceChipStrip` builds this itself under an
/// [EdenSchedulerV3Style]. A tap toggles the controller's resource filter,
/// as in v2. The names are the resources'; no string lives here.
class EdenSchedulerV3ResourceStrip extends StatelessWidget {
  const EdenSchedulerV3ResourceStrip({
    required this.controller,
    required this.resources,
    super.key,
  });

  /// The key of [resourceId]'s chip (its Material).
  static Key chipKey(String resourceId) =>
      ValueKey<String>('eden-scheduler-v3-resource-$resourceId');

  /// The key of [resourceId]'s lane edge (the decorated 4px bar).
  static Key edgeKey(String resourceId) =>
      ValueKey<String>('eden-scheduler-v3-resource-edge-$resourceId');

  /// The controller whose resource filter the chips show and toggle.
  final EdenSchedulerController controller;

  /// The resources, one chip each.
  final List<EdenSchedulerResource> resources;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final Brightness mode = Theme.of(context).brightness;
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, _) {
        return SizedBox(
          height: kEdenPhoneMinTarget + 2 * EdenSpacing.space1,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: EdenSpacing.space4,
              vertical: EdenSpacing.space1,
            ),
            itemCount: resources.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: EdenSpacing.space2),
            itemBuilder: (BuildContext context, int i) {
              final EdenSchedulerResource r = resources[i];
              final bool selected = controller.selectedResources.contains(r.id);
              final Color edge = r.color ?? edenFieldNoLaneEdge(mode);
              final BorderRadius radius = BorderRadius.circular(EdenRadii.md);
              void toggle() => controller.toggleResourceFilter(r.id);
              return Semantics(
                button: true,
                selected: selected,
                label: r.name,
                excludeSemantics: true,
                onTap: toggle,
                child: Material(
                  key: chipKey(r.id),
                  color: selected ? edenNeutralSelectedFill(t) : t.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: radius,
                    side: BorderSide(color: t.border),
                  ),
                  child: InkWell(
                    onTap: toggle,
                    overlayColor: edenNeutralOverlay(t),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: kEdenPhoneMinTarget,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            DecoratedBox(
                              key: edgeKey(r.id),
                              decoration: BoxDecoration(color: edge),
                              child: const SizedBox(width: kEdenLaneEdgeWidth),
                            ),
                            const SizedBox(width: EdenSpacing.space3),
                            if (selected) ...<Widget>[
                              Center(
                                child: Icon(
                                  Icons.check,
                                  size: 16,
                                  color: t.text,
                                ),
                              ),
                              const SizedBox(width: EdenSpacing.space1),
                            ],
                            Center(
                              child: Text(
                                r.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: edenPhoneText(
                                  14,
                                  selected ? FontWeight.w700 : FontWeight.w600,
                                  t.text,
                                ),
                              ),
                            ),
                            const SizedBox(width: EdenSpacing.space3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
