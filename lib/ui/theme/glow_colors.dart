import 'package:flutter/widgets.dart';

/// Colours of the UI, after the design canvas and the chosen scan screen.
///
/// The canvas values were picked from screenshots; where a canvas colour
/// failed the 4.5:1 text contrast check it was darkened, as noted below.
/// Every screen reads its colours from here.
abstract final class GlowColors {
  /// Screen background, warm off-white.
  static const background = Color(0xFFF7F2EE);

  /// Cards, tiles and input fields.
  static const surface = Color(0xFFFFFFFF);

  /// Titles and main text.
  static const ink = Color(0xFF261D1A);

  /// Body text.
  static const inkSoft = Color(0xFF5A4D48);

  /// Body text on the drawn skin: a shade darker than [inkSoft], which
  /// fails 4.5:1 where the skin is darkest (5.2:1 there).
  static const inkOnSkin = Color(0xFF4F433E);

  /// Small labels. Darker than the canvas grey, which fails 4.5:1 on white.
  static const inkFaint = Color(0xFF75675F);

  /// Chevrons and other marks that are not text.
  static const inkMuted = Color(0xFF9E9088);

  /// Terracotta of the main buttons. A shade darker than the canvas
  /// (#C26A52), where white button text fails 4.5:1.
  static const primary = Color(0xFFB0573F);

  /// Tinted advice cards.
  static const blush = Color(0xFFF0E3DB);

  /// Background of the small icon squares.
  static const blushSoft = Color(0xFFF4E9E3);

  /// Icons on blush, and error text.
  static const accentDeep = Color(0xFF9C4632);

  /// Tick marks and "done" badges.
  static const success = Color(0xFF2E8A59);

  /// Green words on white, such as "Sende var" (6:1). [success] is too light
  /// for small text (4.3:1).
  static const successText = Color(0xFF23704A);

  /// Pale green behind a [successText] tick in a circle: a step done, or
  /// something the app never keeps.
  static const successTint = Color(0xFFE3F1E8);

  /// Buttons and words that delete (6.8:1 on white, and for white text on
  /// it).
  static const danger = Color(0xFFA3352B);

  /// Behind the bin on a delete sheet.
  static const dangerTint = Color(0xFFF7E1DC);

  /// Face landmarks drawn on a light picture.
  static const scanGreen = Color(0xFF4FBF86);

  /// The "scan complete" dot on a dark chip.
  static const scanGreenBright = Color(0xFF6CD39B);

  /// Dark chips and bands.
  static const night = Color(0xFF261D1A);

  /// Secondary text and icons on [night] (9.2:1).
  static const onNightSoft = Color(0xFFCDBFB7);

  /// Progress fill on a [night] card.
  static const progressOnNight = Color(0xFFE9A28C);

  /// Hairline borders of cards and tiles.
  static const outline = Color(0xFFEEE5DF);

  /// Border of secondary buttons.
  static const outlineStrong = Color(0xFFE2D6CE);

  /// Lines between rows inside a card.
  static const divider = Color(0xFFF1EAE5);

  /// Drag handle of bottom sheets.
  static const handle = Color(0xFFD9CDC5);
}
