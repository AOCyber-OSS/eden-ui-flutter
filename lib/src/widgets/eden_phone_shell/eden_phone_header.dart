import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/spacing.dart';
import 'eden_phone_shell_style.dart';

/// The Eden UI v3 phone header: a leading Places button, a title with an
/// optional subtitle under it, and a trailing actions slot (eden-ui-flutter#79).
///
/// ```
/// ┌─────────────────────────────────────────┐
/// │ [☰]  Title                   [action] … │
/// │      Subtitle                           │
/// └─────────────────────────────────────────┘
/// ```
///
/// DATA-AGNOSTIC. Everything the header says or does comes from the caller:
/// [title], [subtitle], the Places button's [placesLabel] and [onPlaces], and
/// the [actions]. No string lives here, so the header is the same in every
/// language an app ships, and nothing is read from a provider.
///
/// LOOK. Eden UI v3 brand tokens, read through `context.edenBrandTokens`:
/// [EdenBrandTokens.surface] with a [EdenBrandTokens.border] hairline under
/// it, [EdenBrandTokens.text] and [EdenBrandTokens.textMuted] type in Plus
/// Jakarta Sans. Light and dark follow the ambient theme. The font is the
/// opt-in v3 brand font: an app that awaited `loadEdenBrandFonts()` draws it,
/// one that did not draws its default face.
///
/// TARGETS. The Places button is [kEdenPhoneMinTarget] (48) square, which is
/// above the 44 floor on both Material and iOS. The [actions] are the
/// caller's widgets, so the caller owes them the same floor; 48 square also
/// fits the header's one-line height of [kEdenPhoneHeaderHeight].
///
/// TEXT SCALE. The title and the subtitle are one line each and ellipsize, so
/// a large text scale grows the header's height and never overflows its width.
class EdenPhoneHeader extends StatelessWidget {
  const EdenPhoneHeader({
    required this.title,
    required this.placesLabel,
    required this.onPlaces,
    this.placesIcon = Icons.menu,
    this.subtitle,
    this.actions = const <Widget>[],
    super.key,
  });

  /// The header's title: the place or screen the phone is on.
  final String title;

  /// A second line under [title] (a place label, a count). None is drawn when
  /// null, and the header keeps its one-line height.
  final String? subtitle;

  /// The Places button's accessible name. Required: an icon button with no
  /// name is a control a screen reader announces as "button".
  final String placesLabel;

  /// Opens Places.
  final VoidCallback onPlaces;

  /// The Places button's icon. Defaults to the three-bar menu.
  final IconData placesIcon;

  /// Trailing widgets, in order, after the title: a search button, an
  /// avatar. Each is the caller's, and each owes the 44px target floor.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    final sub = subtitle;
    return Material(
      color: t.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.border)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kEdenPhoneHeaderHeight),
          child: Row(
            children: <Widget>[
              Semantics(
                button: true,
                label: placesLabel,
                excludeSemantics: true,
                onTap: onPlaces,
                child: InkWell(
                  onTap: onPlaces,
                  customBorder: const CircleBorder(),
                  overlayColor: edenNeutralOverlay(t),
                  child: SizedBox.square(
                    key: const ValueKey<String>('eden-phone-header-places'),
                    dimension: kEdenPhoneMinTarget,
                    child: Icon(placesIcon, size: 24, color: t.text),
                  ),
                ),
              ),
              const SizedBox(width: EdenSpacing.space1),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: EdenSpacing.space2,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: edenPhoneText(17, FontWeight.w700, t.text),
                        ),
                      ),
                      if (sub != null)
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: edenPhoneText(
                            13,
                            FontWeight.w500,
                            t.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              ...actions,
              const SizedBox(width: EdenSpacing.space2),
            ],
          ),
        ),
      ),
    );
  }
}
