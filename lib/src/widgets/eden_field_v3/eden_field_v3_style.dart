/// The measurements the Eden UI v3 field parts share (eden-ui-flutter#80).
///
/// Type and the neutral overlay come from the phone shell's style file
/// (`edenPhoneText`, `edenNeutralOverlay`, `kEdenPhoneMinTarget`): the field
/// parts are the same family and must match the shell to the pixel. This file
/// holds only what the field parts add.
library;

/// The status dot's diameter. A graphic beside words, not a control, so it is
/// not held to the target floor.
const double kEdenStatusDotSize = 10;

/// The gap between the status dot and its words.
const double kEdenStatusDotGap = 6;

/// The status words' size.
const double kEdenStatusTextSize = 13;
