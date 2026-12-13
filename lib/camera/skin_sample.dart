import 'dart:ui' show Color;

/// What the camera reads off the skin in one picture: the colours of the
/// cheeks and the forehead, how bright they are, and how much they shine.
///
/// The face tracker takes one about once a second while it finds a face;
/// the face scan reads the light, the skin type and the undertone from
/// them.
class SkinSample {
  const SkinSample({
    required this.cheek,
    required this.forehead,
    required this.brightness,
    required this.shine,
    required this.cheekShine,
    required this.foreheadShine,
  });

  /// The average colour of both cheeks.
  final Color cheek;

  /// The average colour of the forehead.
  final Color forehead;

  /// The mean luma of every pixel read, 0 to 255.
  final double brightness;

  /// The share of every pixel read with a luma over 235, 0 to 1: skin that
  /// throws the light back.
  final double shine;

  /// [shine] on the cheeks alone.
  final double cheekShine;

  /// [shine] on the forehead alone.
  final double foreheadShine;
}
