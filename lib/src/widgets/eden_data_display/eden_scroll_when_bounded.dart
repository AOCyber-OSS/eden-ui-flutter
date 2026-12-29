// The height rule the data-display CARDS share. INTERNAL: not exported from
// `eden_data_display_exports.dart`.

import 'package:flutter/widgets.dart';

/// Lets a card's content scroll when its parent hands it a FINITE height, and
/// lays it out at full height when the height is unbounded.
///
/// WHY A CARD NEEDS THIS. A card is a `Column` of untrusted-length content
/// (notes, summaries, a day of slots) and a user-chosen text scale. In a
/// bounded slot (a panel, a route body, a phone at 2.0 text scale) a column
/// taller than the slot is a `RenderFlex overflowed` in debug and a silent
/// clip in release, which is exactly "the part the reader cannot see" that
/// drawing the content whole was meant to prevent. `EdenRefusal` and
/// `EdenAppointmentList` solve the same thing the same way.
///
/// WHY NOT ALWAYS SCROLL. Under an UNBOUNDED height (a conversational
/// transcript, which is itself a scrollable) a viewport has nothing to scroll
/// within and would throw, so the content simply lays out at its full height
/// and the transcript scrolls for it.
///
/// A `SingleChildScrollView` sizes to its child when the child fits, so when
/// the content fits this changes no pixel and the card is exactly as tall as
/// it was.
class EdenScrollWhenBounded extends StatelessWidget {
  const EdenScrollWhenBounded({super.key, required this.child});

  /// The card's content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) =>
          constraints.maxHeight.isFinite
          ? SingleChildScrollView(child: child)
          : child,
    );
  }
}
