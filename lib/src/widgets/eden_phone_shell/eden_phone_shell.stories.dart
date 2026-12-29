// Co-located stories for the Eden UI v3 phone shell -- `component_id:
// phone-shell` (eden-ui-flutter#79).
//
// WHAT A STORY IS HERE. The frame has no data of its own, so each story is
// the frame filled with a plausible set of caller-supplied strings: a header
// ("Vendors", under "12 chats in Acme Plumbing") over a Places sheet that uses
// EVERY slot -- company switcher, mode segments, one selected place, one
// unavailable place with its reason, an app-side drill-down level, and a
// sync line. The strings are this fixture's, in English, because the frame
// owns none.
//
//   phone-shell/places-390    the full frame at 390, the iPhone 15 width
//   phone-shell/places-360    the same frame at 360, the narrow Android width
//   phone-shell/places-bare   at 390 with NO optional slot: no company, no
//                             segments, no child, no footer. The visual
//                             record of "an absent slot takes no space"
//
// The pairing is deliberate. 390 and 360 are the two widths the issue's
// goldens name; 360 is where a long company name, three segments and the
// reason text are tightest, so it is the width a truncation would first show
// at. The fixture's company name is long enough to ellipsize at both widths,
// so the slot's overflow behaviour is pinned as pixels too. `bare` is the other half: a frame whose slots are all absent must not
// look like a frame with the slots hidden.
//
// Each width is DECLARED as `viewportWidth` and not imposed with an inner
// SizedBox: the harness lays a story out in a TIGHT slot, so an inner width
// is clamped straight back (that is how two earlier "narrow" goldens came to
// be byte-identical to the desktop ones).
//
// INPUT MODALITY. The shell is touch, so every story declares
// `EdenInputModality.touch` and is held to the 48dp and 44pt floors, the
// strict ones. The frame's own buttons, segments and rows are built to 48 and
// above; the fixture's company switcher and header action are 48 too.
//
// GOLDENS are generated and compared in CI on Linux only (eden-ui-flutter#32);
// locally they skip and `expectUiSane` still runs. The six baselines are
// awaited in `kAwaitingCIBaseline` until the update_goldens dispatch lands
// them.

import 'package:flutter/material.dart';

import '../../../dev_app/registry/eden_story.dart';
import '../../a11y/eden_input_modality.dart';
import '../../theme/brand/eden_brand_tokens.dart';
import '../../tokens/spacing.dart';
import 'eden_phone_header.dart';
import 'eden_phone_shell_style.dart';
import 'eden_places_sheet.dart';

/// The `phone-shell` state fixtures. Registered by tool/gen_stories.dart.
/// Never hand-edit lib/dev_app/registry/register_stories.g.dart.
final List<EdenStory> edenPhoneShellStories = <EdenStory>[
  /// The full frame at 390.
  EdenStory(
    id: 'phone-shell/places-390',
    component: 'phone-shell',
    name: 'Places at 390',
    icon: Icons.smartphone_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _PhoneBoard(full: true),
  ),

  /// The full frame at 360, where the long company name, three segments and
  /// the reason text are tightest.
  EdenStory(
    id: 'phone-shell/places-360',
    component: 'phone-shell',
    name: 'Places at 360',
    icon: Icons.phone_android_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 360,
    build: (BuildContext context, _) => const _PhoneBoard(full: true),
  ),

  /// Every optional slot absent, at 390.
  EdenStory(
    id: 'phone-shell/places-bare',
    component: 'phone-shell',
    name: 'Places, no optional slots',
    icon: Icons.crop_portrait_outlined,
    knobs: const [],
    inputModality: EdenInputModality.touch,
    viewportWidth: 390,
    build: (BuildContext context, _) => const _PhoneBoard(full: false),
  ),
];

void _noop() {}

/// The header over the sheet, on the page background, like the phone with
/// Places open.
class _PhoneBoard extends StatelessWidget {
  const _PhoneBoard({required this.full});

  /// Whether to fill every optional slot of the sheet.
  final bool full;

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    return ColoredBox(
      color: t.bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const EdenPhoneHeader(
            title: 'Vendors',
            subtitle: '12 chats in Acme Plumbing',
            placesLabel: 'Open places',
            onPlaces: _noop,
            actions: <Widget>[_SearchAction()],
          ),
          const SizedBox(height: EdenSpacing.space10),
          EdenPlacesSheet(
            closeLabel: 'Close places',
            onClose: _noop,
            companySwitcher: full ? const _CompanySwitcher() : null,
            modes: full
                ? <EdenPlacesSegment>[
                    const EdenPlacesSegment(
                      label: 'Chats',
                      selected: true,
                      onTap: _noop,
                    ),
                    const EdenPlacesSegment(
                      label: 'Projects',
                      selected: false,
                      onTap: _noop,
                    ),
                    const EdenPlacesSegment(
                      label: 'Team files',
                      selected: false,
                      onTap: _noop,
                    ),
                  ]
                : const <EdenPlacesSegment>[],
            places: <EdenPlace>[
              const EdenPlace(
                label: 'Your work',
                icon: Icons.work_outline,
                selected: true,
                onTap: _noop,
              ),
              const EdenPlace(
                label: 'Shared with me',
                icon: Icons.group_outlined,
                onTap: _noop,
              ),
              const EdenPlace(
                label: 'All projects',
                icon: Icons.folder_outlined,
                onTap: _noop,
              ),
              const EdenPlace(
                label: 'Team settings',
                icon: Icons.settings_outlined,
                onTap: null,
                reason: 'Ask an admin for access',
              ),
            ],
            footer: full ? const _SyncLine() : null,
            child: full ? const _DrillDownLevel() : null,
          ),
        ],
      ),
    );
  }
}

/// A header action: a 48 square search button, as a caller would draw it.
class _SearchAction extends StatelessWidget {
  const _SearchAction();

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    return Semantics(
      button: true,
      label: 'Search',
      excludeSemantics: true,
      onTap: _noop,
      child: InkWell(
        onTap: _noop,
        customBorder: const CircleBorder(),
        overlayColor: edenNeutralOverlay(t),
        child: SizedBox.square(
          dimension: kEdenPhoneMinTarget,
          child: Icon(Icons.search, size: 24, color: t.text),
        ),
      ),
    );
  }
}

/// A company switcher as an app would pass it: a gold monogram tile, the
/// company's name and a chevron, 48 high.
class _CompanySwitcher extends StatelessWidget {
  const _CompanySwitcher();

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    return Semantics(
      button: true,
      label: 'Acme Plumbing, Heating and Air Conditioning, switch company',
      excludeSemantics: true,
      onTap: _noop,
      child: InkWell(
        onTap: _noop,
        borderRadius: BorderRadius.circular(8),
        overlayColor: edenNeutralOverlay(t),
        child: SizedBox(
          height: kEdenPhoneMinTarget,
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SizedBox.square(
                  dimension: 32,
                  child: Center(
                    child: Text(
                      'A',
                      style: edenPhoneText(15, FontWeight.w700, t.onAccent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: EdenSpacing.space3),
              const Flexible(
                child: Text(
                  'Acme Plumbing, Heating and Air Conditioning',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: EdenSpacing.space1),
              Icon(Icons.unfold_more, size: 18, color: t.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// An app-side drill-down level, drawn by the app inside the frame: a folder
/// row in the SAME row measurements the frame exports, so it lines up.
class _DrillDownLevel extends StatelessWidget {
  const _DrillDownLevel();

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        EdenSpacing.space2,
        0,
        EdenSpacing.space2,
        EdenSpacing.space2,
      ),
      child: Semantics(
        button: true,
        label: 'Open Vendors folder, 86 chats',
        excludeSemantics: true,
        onTap: _noop,
        child: InkWell(
          onTap: _noop,
          borderRadius: BorderRadius.circular(8),
          overlayColor: edenNeutralOverlay(t),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kEdenPlacesRowHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: EdenSpacing.space3,
                vertical: EdenSpacing.space2,
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.folder_outlined, size: 20, color: t.textSecondary),
                  const SizedBox(width: EdenSpacing.space3),
                  Expanded(
                    child: Text(
                      'Vendors',
                      style: edenPhoneText(
                        16.5,
                        FontWeight.w500,
                        t.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    '86',
                    style: edenPhoneText(14, FontWeight.w500, t.textMuted),
                  ),
                  const SizedBox(width: EdenSpacing.space2),
                  Icon(Icons.chevron_right, size: 20, color: t.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sync line as an app would pass it as the footer.
class _SyncLine extends StatelessWidget {
  const _SyncLine();

  @override
  Widget build(BuildContext context) {
    final t = context.edenBrandTokens;
    return Row(
      children: <Widget>[
        Icon(Icons.sync, size: 16, color: t.textMuted),
        const SizedBox(width: EdenSpacing.space2),
        const Expanded(child: Text('Synced 2 minutes ago')),
      ],
    );
  }
}
