import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// The truck (or crew, or room) tag on an [EdenFieldJobCard]: the lane's own
/// colour, with words that read on it.
@immutable
class EdenFieldJobTag {
  const EdenFieldJobTag({required this.label, required this.color});

  /// The words, such as "Truck 1".
  final String label;

  /// The lane colour. The library picks white or text ink, whichever reads.
  final Color color;
}

/// The job / next-stop card from the approved Round 6 Job and My Day boards,
/// in the Eden UI v3 look (eden-ui-flutter#97).
///
/// New in v3, so always v3. From the top, every part but [title] is optional:
/// a [status] (usually an `EdenStatusLabel`) with a quiet [statusMeta], the
/// customer [title], a [detail] line (address and time window), a lane [tag]
/// with [tagMeta] (the crew), and [actions] laid out at equal widths.
///
/// Named for field work because `EdenJobCard` is the CI/CD build-job card.
/// Every word is the caller's. With [onTap] the whole card is one button.
class EdenFieldJobCard extends StatelessWidget {
  const EdenFieldJobCard({
    super.key,
    required this.title,
    this.detail,
    this.status,
    this.statusMeta,
    this.tag,
    this.tagMeta,
    this.actions = const <Widget>[],
    this.onTap,
  });

  /// The customer or site.
  final String title;

  /// The address and time window.
  final String? detail;

  /// Where the job stands, usually an `EdenStatusLabel`.
  final Widget? status;

  /// Quiet words beside the status, such as "Started 10:05".
  final String? statusMeta;

  /// The lane tag, such as the truck.
  final EdenFieldJobTag? tag;

  /// Quiet words beside the tag, such as the crew.
  final String? tagMeta;

  /// Buttons along the bottom, at equal widths.
  final List<Widget> actions;

  /// Fires on a tap anywhere on the card.
  final VoidCallback? onTap;

  static Color _inkOn(Color fill, Color text) {
    double contrast(Color a, Color b) {
      final double la = a.computeLuminance();
      final double lb = b.computeLuminance();
      return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
    }

    const Color white = Color(0xFFFFFFFF);
    const Color black = Color(0xFF000000);
    if (contrast(white, fill) >= 4.5) return white;
    if (contrast(text, fill) >= 4.5) return text;
    return contrast(white, fill) >= contrast(black, fill) ? white : black;
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final TextStyle quiet = edenPhoneText(14, FontWeight.w400, t.textSecondary);
    final Widget? st = status;
    final String? sm = statusMeta;
    final String? d = detail;
    final EdenFieldJobTag? tg = tag;
    final String? tm = tagMeta;

    final List<Widget> parts = <Widget>[
      if (st != null || sm != null)
        Wrap(
          key: const ValueKey<String>('eden-field-job-card-status'),
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[?st, if (sm != null) Text(sm, style: quiet)],
        ),
      Text(
        title,
        style: edenPhoneText(17, FontWeight.w700, t.text, height: 1.25),
      ),
      if (d != null)
        Text(d, style: edenPhoneText(15, FontWeight.w400, t.textSecondary)),
      if (tg != null || tm != null)
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (tg != null)
              DecoratedBox(
                key: const ValueKey<String>('eden-field-job-card-tag'),
                decoration: BoxDecoration(
                  color: tg.color,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  child: Text(
                    tg.label,
                    style: edenPhoneText(
                      14,
                      FontWeight.w700,
                      _inkOn(tg.color, t.text),
                      height: 1,
                    ),
                  ),
                ),
              ),
            if (tm != null) Text(tm, style: quiet),
          ],
        ),
      if (actions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < actions.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: actions[i]),
              ],
            ],
          ),
        ),
    ];

    Widget body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < parts.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            parts[i],
          ],
        ],
      ),
    );

    final BorderRadius radius = BorderRadius.circular(12);
    final VoidCallback? tap = onTap;
    if (tap != null) {
      body = Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        child: InkWell(
          onTap: tap,
          borderRadius: radius,
          overlayColor: edenNeutralOverlay(t),
          child: body,
        ),
      );
    }

    return Semantics(
      container: true,
      button: tap != null,
      child: DecoratedBox(
        key: const ValueKey<String>('eden-field-job-card'),
        decoration: BoxDecoration(
          color: t.surface,
          border: Border.all(color: t.border),
          borderRadius: radius,
          boxShadow: s.elev1,
        ),
        child: body,
      ),
    );
  }
}
