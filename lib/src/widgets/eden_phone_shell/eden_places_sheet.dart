import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_selection.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';
import 'eden_phone_shell_style.dart';

/// A corner radius for controls (the mode segments' track), per the Eden UI
/// v3 radii: 8 rows, 10 controls, 12 sheet.
const double _kControlRadius = 10;

/// The inset of the selected segment inside its track.
const double _kTrackInset = 2;

/// The drag handle: a band 19 high (AODex `PlacesSheetHandle`) holding a
/// 40 x 4 bar.
const double _kHandleBand = 19;
const double _kHandleWidth = 40;
const double _kHandleHeight = 4;

/// One row of an [EdenPlacesSheet]: a place the phone can be taken to.
///
/// [onTap] is REQUIRED but nullable on purpose. Null means "this place is
/// unavailable": the row is drawn muted, fires nothing, is not an enabled
/// button to a screen reader, and shows [reason] under its label. A caller
/// that forgets to decide cannot get an enabled row by default.
@immutable
class EdenPlace {
  const EdenPlace({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.reason,
  });

  /// The place's name. The caller's string, in the caller's language.
  final String label;

  /// Drawn at the row's leading edge.
  final IconData icon;

  /// Opens the place. Null makes the place unavailable (see the class doc).
  final VoidCallback? onTap;

  /// Whether this is where the phone is now. Drawn with a NEUTRAL fill
  /// ([edenNeutralSelectedFill]), never gold, and announced as selected.
  final bool selected;

  /// Why the place is unavailable ("Ask an admin for access"). Shown under
  /// [label], and read with it, ONLY when [onTap] is null: a place a user can
  /// open has nothing to explain.
  final String? reason;
}

/// One mode segment above the places ("Chats" / "Projects"): a label, whether
/// it is the current mode, and what tapping it does. The caller owns the
/// state; the sheet only draws it and reports taps.
@immutable
class EdenPlacesSegment {
  const EdenPlacesSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// The Eden UI v3 Places sheet: the data-agnostic frame of the phone's
/// "where am I and where can I go" surface (eden-ui-flutter#79).
///
/// ```
/// ┌─────────────────────────────────────────┐
/// │               ───                       │  drag handle
/// │  [company switcher]                [✕]  │  slot, close
/// │  ( Chats | Projects | Files )           │  optional mode segments
/// │  [icon]  Your work            (selected)│
/// │  [icon]  Shared with me                 │  places
/// │  [icon]  Team settings                  │
/// │          Ask an admin for access        │  reason, when unavailable
/// │  <child: the app's drill-down level>    │
/// ├─────────────────────────────────────────┤
/// │  <footer: a sync line>                  │  pinned
/// └─────────────────────────────────────────┘
/// ```
///
/// WHAT IT IS NOT. AODex's phone shell is about 7,300 lines wired to chat,
/// projects, teams and support. None of that is here: no provider, no
/// fetching, no Riverpod, no string. The app passes every label, every
/// callback and every slot. Its own Places levels (a project, a folder and
/// its subfolders) are drawn by the app and handed in as [child], below the
/// [places], so a drill-down level is the app's widget inside this frame.
///
/// LOOK. v3 brand tokens through `context.edenBrandTokens` (light and dark
/// follow the ambient theme), Plus Jakarta Sans through the opt-in package
/// font path, radii 8 rows, 10 controls, 12 sheet. The selected place and the
/// selected segment use a neutral fill, never gold.
///
/// SIZE. The sheet takes the height of its content, up to the height it is
/// given, and scrolls the places and [child] under the pinned handle, header,
/// segments and [footer]. Show it in `showModalBottomSheet` (with
/// `isScrollControlled` and `backgroundColor: Colors.transparent`) or any
/// bottom-anchored slot.
///
/// ABSENT SLOTS TAKE NO SPACE. A null [companySwitcher], empty [modes] and a
/// null [footer] are not in the tree; the sheet is exactly as tall as what it
/// holds.
class EdenPlacesSheet extends StatelessWidget {
  const EdenPlacesSheet({
    required this.closeLabel,
    required this.onClose,
    required this.places,
    this.companySwitcher,
    this.modes = const <EdenPlacesSegment>[],
    this.child,
    this.footer,
    super.key,
  });

  /// The close button's accessible name. Required, like every label here.
  final String closeLabel;

  /// Closes the sheet.
  final VoidCallback onClose;

  /// The places, in order. May be empty when the sheet shows only [child].
  final List<EdenPlace> places;

  /// A company switcher, to the left of the close button. The caller's
  /// widget; it owes its own tap target the 44px floor.
  final Widget? companySwitcher;

  /// Mode segments above the places. Empty draws none.
  final List<EdenPlacesSegment> modes;

  /// The app's own content below the [places]: a drill-down level, a list of
  /// folders. It scrolls with them.
  final Widget? child;

  /// A pinned line at the foot of the sheet, under a hairline: a sync status.
  /// Null draws nothing and leaves no gap.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    final company = companySwitcher;
    final foot = footer;
    final body = child;
    return Material(
      color: t.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(EdenRadii.lg)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Handle(color: t.border),
            Row(
              children: <Widget>[
                if (company != null)
                  Expanded(
                    child: Padding(
                      key: const ValueKey<String>('eden-places-company'),
                      padding: const EdgeInsets.only(left: EdenSpacing.space4),
                      child: DefaultTextStyle.merge(
                        style: edenPhoneText(15, FontWeight.w700, t.text),
                        child: company,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                Semantics(
                  button: true,
                  label: closeLabel,
                  excludeSemantics: true,
                  onTap: onClose,
                  child: InkWell(
                    onTap: onClose,
                    customBorder: const CircleBorder(),
                    overlayColor: edenNeutralOverlay(t),
                    child: SizedBox.square(
                      key: const ValueKey<String>('eden-places-close'),
                      dimension: kEdenPhoneMinTarget,
                      child: Icon(
                        Icons.close,
                        size: 24,
                        color: t.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (modes.isNotEmpty) _Modes(segments: modes, tokens: t),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (places.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          EdenSpacing.space2,
                          EdenSpacing.space1,
                          EdenSpacing.space2,
                          EdenSpacing.space2,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (var i = 0; i < places.length; i++) ...<Widget>[
                              if (i > 0)
                                const SizedBox(height: kEdenPlacesRowGap),
                              _PlaceRow(index: i, place: places[i], tokens: t),
                            ],
                          ],
                        ),
                      ),
                    ?body,
                  ],
                ),
              ),
            ),
            if (foot != null)
              DecoratedBox(
                key: const ValueKey<String>('eden-places-footer'),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.border)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: EdenSpacing.space4,
                    vertical: EdenSpacing.space3,
                  ),
                  child: DefaultTextStyle.merge(
                    style: edenPhoneText(13, FontWeight.w500, t.textMuted),
                    child: foot,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The grab handle at the top of the sheet (AODex `PlacesSheetHandle`):
/// decorative, so it carries no semantics.
class _Handle extends StatelessWidget {
  const _Handle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: _kHandleBand,
      child: Center(
        child: SizedBox(
          key: const ValueKey<String>('eden-places-handle'),
          width: _kHandleWidth,
          height: _kHandleHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The mode segments: a track in `elevated` with the current segment
/// raised in the neutral selected fill.
class _Modes extends StatelessWidget {
  const _Modes({required this.segments, required this.tokens});

  final List<EdenPlacesSegment> segments;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) => Padding(
    key: const ValueKey<String>('eden-places-modes'),
    padding: const EdgeInsets.fromLTRB(
      EdenSpacing.space4,
      EdenSpacing.space1,
      EdenSpacing.space4,
      EdenSpacing.space2,
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.elevated,
        borderRadius: BorderRadius.circular(_kControlRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_kTrackInset),
        // Equal-height segments: one that wraps to two lines at a large text
        // scale stretches its neighbours instead of leaving a ragged track.
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final segment in segments)
                Expanded(
                  child: _Segment(segment: segment, tokens: tokens),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({required this.segment, required this.tokens});

  final EdenPlacesSegment segment;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final selected = segment.selected;
    final radius = BorderRadius.circular(EdenRadii.md);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: segment.label,
      excludeSemantics: true,
      onTap: segment.onTap,
      child: Material(
        color: selected ? edenNeutralSelectedFill(tokens) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected ? BorderSide(color: tokens.border) : BorderSide.none,
        ),
        child: InkWell(
          onTap: segment.onTap,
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
                  segment.label,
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

/// One place row (AODex `_OptionRow`, `PlacesFolderTile`): an icon, a label
/// and, when the place is unavailable, the reason under it.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.index,
    required this.place,
    required this.tokens,
  });

  final int index;
  final EdenPlace place;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final enabled = place.onTap != null;
    final selected = place.selected;
    // A reason explains an unavailable place. On one the user can open it
    // would be noise, so it is neither drawn nor read.
    final why = enabled ? null : place.reason;
    final ink = !enabled
        ? tokens.textMuted
        : selected
        ? tokens.text
        : tokens.textSecondary;
    final radius = BorderRadius.circular(EdenRadii.md);
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: selected,
      label: <String>[place.label, ?why].join('. '),
      excludeSemantics: true,
      onTap: place.onTap,
      child: Material(
        key: ValueKey<String>('eden-places-row-$index'),
        color: selected ? edenNeutralSelectedFill(tokens) : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: place.onTap,
          borderRadius: radius,
          overlayColor: edenNeutralOverlay(tokens),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kEdenPlacesRowHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: EdenSpacing.space3,
                vertical: EdenSpacing.space2,
              ),
              child: Row(
                children: <Widget>[
                  Icon(place.icon, size: 20, color: ink),
                  const SizedBox(width: EdenSpacing.space3),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          place.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: edenPhoneText(
                            16.5,
                            selected ? FontWeight.w600 : FontWeight.w500,
                            ink,
                          ),
                        ),
                        if (why != null)
                          Text(
                            why,
                            style: edenPhoneText(
                              13.5,
                              FontWeight.w400,
                              tokens.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
