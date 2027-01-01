import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// One person on an [EdenTruckDayCard].
@immutable
class EdenTruckDayMember {
  const EdenTruckDayMember({
    required this.name,
    required this.status,
    this.action,
  });

  /// The name and hours, such as "Dana Ruiz · 2.6 h".
  final String name;

  /// Where they stand, usually an `EdenStatusLabel`.
  final Widget status;

  /// A small button, such as "Reassign".
  final Widget? action;
}

/// One truck's day from the approved v3 CrewDay phone board ("Crews today"),
/// in the Eden UI v3 look.
///
/// New in v3, so always v3. A header (the lane swatch, [title], an optional
/// [action]), a [meta] line, a progress bar, an optional [banner] (a blocker,
/// usually a v3 `EdenBanner`), the [crew], and an optional [footer] (a
/// suggestion). Every word is the caller's, including [progressLabel], which
/// is what a screen reader hears for the bar.
class EdenTruckDayCard extends StatelessWidget {
  const EdenTruckDayCard({
    super.key,
    required this.title,
    this.laneColor,
    this.action,
    this.meta,
    this.progress,
    this.progressLabel,
    this.banner,
    this.crew = const <EdenTruckDayMember>[],
    this.footer,
  }) : assert(progress == null || (progress >= 0 && progress <= 1));

  /// The truck and lead, such as "Truck 2 · Karen Thibodeau".
  final String title;

  /// The truck's lane colour. Null draws a muted swatch.
  final Color? laneColor;

  /// A small button in the header, such as "Open".
  final Widget? action;

  /// The job and checklist line.
  final String? meta;

  /// How much of the day is done, 0 to 1. Null draws no bar.
  final double? progress;

  /// What a screen reader hears for the bar, such as "50% done".
  final String? progressLabel;

  /// A blocker under the bar.
  final Widget? banner;

  /// The people on the truck.
  final List<EdenTruckDayMember> crew;

  /// A suggestion at the foot.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final Brightness mode = Theme.of(context).brightness;
    final Widget? a = action;
    final String? m = meta;
    final double? p = progress;
    final Widget? b = banner;
    final Widget? f = footer;

    final Widget head = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox.square(
                dimension: 12,
                child: DecoratedBox(
                  key: const ValueKey<String>('eden-truck-day-card-swatch'),
                  decoration: BoxDecoration(
                    color: laneColor ?? t.textMuted,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: edenPhoneText(15, FontWeight.w700, t.text),
                ),
              ),
              if (a != null) ...<Widget>[const SizedBox(width: 8), a],
            ],
          ),
          if (m != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(m, style: edenPhoneText(13, FontWeight.w400, t.textSecondary)),
          ],
          if (p != null) ...<Widget>[
            const SizedBox(height: 8),
            Semantics(
              label: progressLabel,
              excludeSemantics: true,
              child: SizedBox(
                height: 6,
                child: DecoratedBox(
                  key: const ValueKey<String>('eden-truck-day-card-track'),
                  decoration: BoxDecoration(
                    color: t.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: p,
                      heightFactor: 1,
                      child: DecoratedBox(
                        key: const ValueKey<String>('eden-truck-day-card-fill'),
                        decoration: BoxDecoration(
                          color: edenFieldStatusColors(
                            EdenFieldStatus.done,
                            mode,
                          ).dot,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    final List<Widget> rows = <Widget>[
      for (final EdenTruckDayMember c in crew)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      c.name,
                      style: edenPhoneText(15, FontWeight.w600, t.text),
                    ),
                    const SizedBox(height: 2),
                    c.status,
                  ],
                ),
              ),
              if (c.action != null) ...<Widget>[
                const SizedBox(width: 8),
                c.action!,
              ],
            ],
          ),
        ),
      if (f != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: f,
        ),
    ];

    final BorderRadius radius = BorderRadius.circular(12);
    return DecoratedBox(
      key: const ValueKey<String>('eden-truck-day-card'),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.border),
        borderRadius: radius,
        boxShadow: s.elev1,
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              head,
              ?b,
              for (final Widget r in rows) ...<Widget>[
                Divider(height: 1, thickness: 1, color: t.border),
                r,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
