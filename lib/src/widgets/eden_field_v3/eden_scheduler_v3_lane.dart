import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';

/// The edge and the tint of a v3 scheduler block on [lane]
/// (eden-ui-flutter#80). One rule for every v3 scheduler part, so the month
/// chip, the list row, the swimlane block and the dispatch chip all read as
/// the same lane the time grid's block does:
///
///  * a lane colour: that colour is the edge, and the tint is the hand-picked
///    one in [lanes] or, for any other colour, derived over the surface
///    ([edenFieldLaneTint]);
///  * no lane (null): a stone edge ([edenFieldNoLaneEdge]) on the elevated
///    surface. Never the theme primary, which is AO gold and would read as a
///    lane.
({Color edge, Color tint}) edenSchedulerV3LaneColors(
  Color? lane, {
  required EdenBrandTokens tokens,
  required Brightness mode,
  List<EdenFieldLane> lanes = kEdenFieldLanes,
}) {
  if (lane == null) {
    return (edge: edenFieldNoLaneEdge(mode), tint: tokens.elevated);
  }
  return (
    edge: lane,
    tint: edenFieldLaneTint(
      lane,
      surface: tokens.surface,
      mode: mode,
      lanes: lanes,
    ),
  );
}
