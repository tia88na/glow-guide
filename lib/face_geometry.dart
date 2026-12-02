import 'dart:math' as math;
import 'dart:ui';

/// Canonical MediaPipe Face Mesh landmark indices (468/478-point model).
/// These indices are fixed by the model, so they are safe to hard-code.
class FaceLandmarks {
  // "Right eye" in MediaPipe naming = the eye on the LEFT side of the image.
  static const int rightEyeOuterCorner = 33;
  static const int rightEyeInnerCorner = 133;
  static const int rightEyeLowerOuter = 154;

  /// Upper lash line, outer corner -> inner corner.
  static const List<int> rightEyeUpperLash = [
    33, 246, 161, 160, 159, 158, 157, 173, 133,
  ];

  // "Left eye" = the eye on the RIGHT side of the image.
  static const int leftEyeOuterCorner = 263;
  static const int leftEyeInnerCorner = 362;
  static const int leftEyeLowerOuter = 381;

  static const List<int> leftEyeUpperLash = [
    263, 466, 388, 387, 386, 385, 384, 398, 362,
  ];

  /// Rough cheek polygon used as the starting blush zone.
  /// Tune these in the zone editor (phase 2) instead of editing code.
  static const List<int> rightCheekZone = [116, 117, 118, 101, 36, 205, 187, 123];
  static const List<int> leftCheekZone = [345, 346, 347, 330, 266, 425, 411, 352];
}

/// Maps landmarks from the camera frame onto the painted canvas.
///
/// Input landmarks are expected in PIXELS of the already-rotated and
/// already-mirrored frame, which is what
/// `FaceMeshResult.landmarksAsOffsets(rotationDegrees:, mirrorHorizontal:)`
/// returns. [imageSize] must be that same rotated frame size.
///
/// The canvas shows the preview with BoxFit.cover, so the same cover transform
/// is applied here. This is what keeps the guide locked to the face: every
/// shape is derived from live landmarks, so scale and rotation come for free.
class FaceProjection {
  FaceProjection({
    required this.landmarks,
    required this.imageSize,
    required this.canvasSize,
  });

  final List<Offset> landmarks;
  final Size imageSize;
  final Size canvasSize;

  late final double _scale = math.max(
    canvasSize.width / imageSize.width,
    canvasSize.height / imageSize.height,
  );

  late final double _dx = (canvasSize.width - imageSize.width * _scale) / 2;
  late final double _dy = (canvasSize.height - imageSize.height * _scale) / 2;

  Offset point(int index) {
    final p = landmarks[index];
    return Offset(p.dx * _scale + _dx, p.dy * _scale + _dy);
  }

  List<Offset> points(List<int> indices) =>
      indices.map(point).toList(growable: false);

  /// Distance between the eye corners, in canvas pixels.
  ///
  /// Every stroke width and offset is expressed as a fraction of this, so the
  /// drawing keeps its proportions when the user moves closer to the camera.
  double get eyeWidth =>
      (point(FaceLandmarks.rightEyeOuterCorner) -
              point(FaceLandmarks.rightEyeInnerCorner))
          .distance;

  /// Wing tip for an eyeliner flick.
  ///
  /// Follows the real makeup rule: extend the lower lash line outwards past the
  /// outer corner. [lengthFactor] is a fraction of the eye width.
  Offset wingTip({
    required int outerCorner,
    required int innerCorner,
    required int lowerOuter,
    double lengthFactor = 0.45,
  }) {
    final outer = point(outerCorner);
    final lower = point(lowerOuter);
    final direction = outer - lower;
    final length = direction.distance;
    if (length == 0) return outer;
    final unit = Offset(direction.dx / length, direction.dy / length);
    final eye = (outer - point(innerCorner)).distance;
    return outer + unit * (eye * lengthFactor);
  }
}
