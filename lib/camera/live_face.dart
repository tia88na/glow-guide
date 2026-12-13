import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../models/look.dart';

/// Face mesh landmark indices this app draws from.
///
/// MediaPipe names sides after the person: "right" is the person's right.
/// The live view is mirrored, so the person's left shows on the left of the
/// screen, which is also the left of the drawn face in the UI. So
/// [ZoneId.cheekLeft] and the other "left" zones take the person's left
/// landmarks below.
abstract final class FaceIndex {
  static const forehead = 10;
  static const chin = 152;

  static const rightEyeOuter = 33;
  static const rightEyeInner = 133;
  static const leftEyeOuter = 263;
  static const leftEyeInner = 362;

  /// Upper lash lines, outer corner to inner corner.
  static const rightUpperLid = [33, 246, 161, 160, 159, 158, 157, 173, 133];
  static const leftUpperLid = [263, 466, 388, 387, 386, 385, 384, 398, 362];

  /// A point on the lower lid near the inner corner: the line from it to
  /// the outer corner is the lower lash line, which a wing extends.
  static const rightLowerLid = 154;
  static const leftLowerLid = 381;

  /// Brow edges, outer end to inner end.
  static const rightBrowUpper = [70, 63, 105, 66, 107];
  static const rightBrowLower = [46, 53, 52, 65, 55];
  static const leftBrowUpper = [300, 293, 334, 296, 336];
  static const leftBrowLower = [276, 283, 282, 295, 285];

  /// The lips' outer edge, right corner along the top to the left corner
  /// and back along the bottom.
  static const lips = [
    61, 185, 40, 39, 37, 0, 267, 269, 270, 409, 291, //
    375, 321, 405, 314, 17, 84, 181, 91, 146,
  ];

  /// The upper and lower lip's outer edge, right corner to left corner.
  static const upperLip = [61, 185, 40, 39, 37, 0, 267, 269, 270, 409, 291];
  static const lowerLip = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291];

  static const mouthRight = 61;
  static const mouthLeft = 291;

  /// The two peaks of the upper lip and the dip between them.
  static const bowRight = 37;
  static const bowMiddle = 0;
  static const bowLeft = 267;

  /// The middle of the lower lip's edge.
  static const lowerLipMiddle = 17;

  /// The face's outline, clockwise from the top of the forehead.
  static const faceOval = [
    10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288, 397, 365, //
    379, 378, 400, 377, 152, 148, 176, 149, 150, 136, 172, 58, 132, 93,
    234, 127, 162, 21, 54, 103, 67, 109,
  ];

  /// Iris edge points, refined model only (478 landmarks).
  static const rightIris = [469, 470, 471, 472];
  static const leftIris = [474, 475, 476, 477];

  /// Where the nose wing meets the cheek.
  static const rightNoseWing = 129;
  static const leftNoseWing = 358;

  /// The nose bridge, from between the eyes down.
  static const bridgeTop = 6;
  static const bridgeBottom = 195;

  /// The apple of the cheek and a point further out on the cheek.
  static const rightCheek = 50;
  static const rightCheekOuter = 123;
  static const leftCheek = 280;
  static const leftCheekOuter = 352;

  /// The face's edge level with the eyes, where the face is widest.
  static const rightFaceEdge = 234;
  static const leftFaceEdge = 454;

  /// The face outline at the temple, a little above the brow's tail.
  static const rightTemple = 21;
  static const leftTemple = 251;

  /// Two face outline points along the jaw.
  static const rightJawUpper = 172;
  static const rightJawLower = 150;
  static const leftJawUpper = 397;
  static const leftJawLower = 379;
}

/// A face from the camera, in the coordinates of the box it is drawn in.
///
/// Every size here is a share of [eyeWidth] and every direction follows the
/// face's own axes ([down], from forehead to chin, and [across], from the
/// right eye to the left), so the shapes grow, shrink and tilt with the face
/// as the phone moves.
class LiveFace {
  LiveFace(this._points, Size size)
      : _width = size.width,
        _height = size.height;

  final List<Offset> _points;
  final double _width;
  final double _height;

  /// Whether the iris points are there.
  bool get hasIris => _points.length >= 478;

  /// Landmark [index] in the box.
  Offset p(int index) => Offset(
        _points[index].dx * _width,
        _points[index].dy * _height,
      );

  List<Offset> ps(List<int> indices) => [for (final i in indices) p(i)];

  /// Corner to corner of one eye, averaged over both.
  late final double eyeWidth = math.max(
    1.0,
    ((p(FaceIndex.rightEyeOuter) - p(FaceIndex.rightEyeInner)).distance +
            (p(FaceIndex.leftEyeOuter) - p(FaceIndex.leftEyeInner))
                .distance) /
        2,
  );

  /// From the forehead towards the chin.
  late final Offset down =
      unit(p(FaceIndex.chin) - p(FaceIndex.forehead), const Offset(0, 1));

  /// From the person's right eye towards their left.
  late final Offset across = unit(
    p(FaceIndex.leftEyeOuter) - p(FaceIndex.rightEyeOuter),
    const Offset(1, 0),
  );

  /// Midway between forehead and chin.
  late final Offset centre =
      (p(FaceIndex.forehead) + p(FaceIndex.chin)) / 2;

  /// The face's outline, for clipping.
  late final Path outline = polygon(ps(FaceIndex.faceOval));

  // Shapes.

  static Offset unit(Offset vector, Offset fallback) {
    final length = vector.distance;
    return length == 0 ? fallback : vector / length;
  }

  static Offset lerp(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

  static Path polygon(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  static Path polyline(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path;
  }

  /// An ellipse centred on [centre], [a] along [major] and [b] across it.
  static Path ellipse(Offset centre, Offset major, double a, double b) {
    final angle = math.atan2(major.dy, major.dx);
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final oval = Path()
      ..addOval(
        Rect.fromCenter(center: Offset.zero, width: 2 * a, height: 2 * b),
      );
    return oval.transform(Float64List.fromList([
      cos, sin, 0, 0, //
      -sin, cos, 0, 0,
      0, 0, 1, 0,
      centre.dx, centre.dy, 0, 1,
    ]));
  }

  /// A band [halfWidth] either side of the line through [points].
  Path band(List<Offset> points, double halfWidth) {
    final one = <Offset>[];
    final other = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final before = points[math.max(0, i - 1)];
      final after = points[math.min(points.length - 1, i + 1)];
      final along = unit(after - before, across);
      final normal = Offset(-along.dy, along.dx);
      one.add(points[i] + normal * halfWidth);
      other.add(points[i] - normal * halfWidth);
    }
    return polygon([...one, ...other.reversed]);
  }

  // Lash lines and wings.

  /// The tip of an eyeliner wing: the lower lash line carried on past the
  /// outer corner, [length] eye widths long.
  Offset wingTip({required bool left, double length = 0.45}) {
    final outer =
        p(left ? FaceIndex.leftEyeOuter : FaceIndex.rightEyeOuter);
    final lower = p(left ? FaceIndex.leftLowerLid : FaceIndex.rightLowerLid);
    return outer + unit(outer - lower, -down) * (eyeWidth * length);
  }

  /// The upper lash line from the wing tip to the inner corner.
  List<Offset> lashLine({required bool left}) => [
        wingTip(left: left),
        ...ps(left ? FaceIndex.leftUpperLid : FaceIndex.rightUpperLid),
      ];

  /// The point of the iris furthest towards the outer corner of the eye.
  Offset irisOuterEdge({required bool left}) {
    final outer =
        p(left ? FaceIndex.leftEyeOuter : FaceIndex.rightEyeOuter);
    final inner =
        p(left ? FaceIndex.leftEyeInner : FaceIndex.rightEyeInner);
    if (!hasIris) return lerp(inner, outer, 0.62);
    final ring = ps(left ? FaceIndex.leftIris : FaceIndex.rightIris);
    ring.sort(
      (a, b) => (a - outer).distance.compareTo((b - outer).distance),
    );
    return ring.first;
  }

  // Zones.

  /// The shape of [zone] on this face, after the drawn face's zones in the
  /// UI: an ellipse where the UI draws one, the landmarks' own outline
  /// where there is one (brows, lips, lids).
  Path zone(ZoneId zone) {
    final e = eyeWidth;
    return switch (zone) {
      ZoneId.wholeFace => polygon([
          for (final point in ps(FaceIndex.faceOval))
            lerp(centre, point, 0.93),
        ]),
      ZoneId.underEyeLeft =>
        _underEye(FaceIndex.leftEyeOuter, FaceIndex.leftEyeInner),
      ZoneId.underEyeRight =>
        _underEye(FaceIndex.rightEyeOuter, FaceIndex.rightEyeInner),
      ZoneId.templeLeft =>
        _temple(FaceIndex.leftBrowUpper.first, FaceIndex.leftTemple),
      ZoneId.templeRight =>
        _temple(FaceIndex.rightBrowUpper.first, FaceIndex.rightTemple),
      ZoneId.jawLeft => _jaw(FaceIndex.leftJawUpper, FaceIndex.leftJawLower),
      ZoneId.jawRight =>
        _jaw(FaceIndex.rightJawUpper, FaceIndex.rightJawLower),
      ZoneId.noseSideLeft => _noseSide(1),
      ZoneId.noseSideRight => _noseSide(-1),
      ZoneId.noseBridge =>
        ellipse(_bridgeMiddle, down, _bridgeHalf + 0.15 * e, 0.1 * e),
      ZoneId.cheekLeft => ellipse(
          _cheek(FaceIndex.leftCheek, FaceIndex.leftCheekOuter),
          across,
          0.75 * e,
          0.45 * e,
        ),
      ZoneId.cheekRight => ellipse(
          _cheek(FaceIndex.rightCheek, FaceIndex.rightCheekOuter),
          across,
          0.75 * e,
          0.45 * e,
        ),
      ZoneId.cheekboneLeft =>
        _cheekbone(FaceIndex.leftCheek, FaceIndex.leftCheekOuter, 1),
      ZoneId.cheekboneRight =>
        _cheekbone(FaceIndex.rightCheek, FaceIndex.rightCheekOuter, -1),
      ZoneId.cupidsBow => ellipse(
          p(FaceIndex.bowMiddle) - down * (0.12 * e),
          across,
          0.3 * e,
          0.09 * e,
        ),
      ZoneId.chin => ellipse(
          lerp(p(FaceIndex.lowerLipMiddle), p(FaceIndex.chin), 0.55),
          across,
          0.38 * e,
          0.22 * e,
        ),
      ZoneId.eyelidLeft =>
        _eyelid(FaceIndex.leftUpperLid, FaceIndex.leftBrowLower),
      ZoneId.eyelidRight =>
        _eyelid(FaceIndex.rightUpperLid, FaceIndex.rightBrowLower),
      ZoneId.lashLineLeft =>
        band(lashLine(left: true), 0.06 * e).shift(-down * (0.03 * e)),
      ZoneId.lashLineRight =>
        band(lashLine(left: false), 0.06 * e).shift(-down * (0.03 * e)),
      ZoneId.browLeft => polygon([
          ...ps(FaceIndex.leftBrowLower),
          ...ps(FaceIndex.leftBrowUpper).reversed,
        ]),
      ZoneId.browRight => polygon([
          ...ps(FaceIndex.rightBrowLower),
          ...ps(FaceIndex.rightBrowUpper).reversed,
        ]),
      ZoneId.lips => polygon(ps(FaceIndex.lips)),
    };
  }

  /// The concealer triangle: along the lower lid, its tip on the cheek,
  /// a little towards the nose.
  Path _underEye(int outerIndex, int innerIndex) {
    final outer = p(outerIndex) + down * (0.22 * eyeWidth);
    final inner = p(innerIndex) + down * (0.18 * eyeWidth);
    final tip = lerp(outer, inner, 0.6) + down * eyeWidth;
    return polygon([outer, inner, tip]);
  }

  /// Between the brow's tail and the face's edge, at the brow's height, as
  /// the drawn face places it: on the temple, clear of the eye.
  Path _temple(int browTailIndex, int edgeIndex) {
    final middle = lerp(p(browTailIndex), p(edgeIndex), 0.6) -
        down * (0.1 * eyeWidth);
    return ellipse(middle, down, 0.55 * eyeWidth, 0.22 * eyeWidth);
  }

  Path _jaw(int upperIndex, int lowerIndex) {
    final upper = p(upperIndex);
    final lower = p(lowerIndex);
    final edge = lerp(upper, lower, 0.5);
    final middle = edge + unit(centre - edge, -down) * (0.18 * eyeWidth);
    return ellipse(
      middle,
      lower - upper,
      (lower - upper).distance / 2 + 0.25 * eyeWidth,
      0.2 * eyeWidth,
    );
  }

  Offset get _bridgeMiddle =>
      lerp(p(FaceIndex.bridgeTop), p(FaceIndex.bridgeBottom), 0.5);

  double get _bridgeHalf =>
      (p(FaceIndex.bridgeBottom) - p(FaceIndex.bridgeTop)).distance / 2;

  /// [side] is 1 for the person's left, -1 for their right.
  Path _noseSide(int side) => ellipse(
        _bridgeMiddle + across * (side * 0.3 * eyeWidth),
        down,
        _bridgeHalf + 0.1 * eyeWidth,
        0.1 * eyeWidth,
      );

  /// Out from the apple of the cheek towards the cheekbone, a little up:
  /// where blush sits, clear of the nose.
  Offset _cheek(int appleIndex, int outerIndex) =>
      lerp(p(appleIndex), p(outerIndex), 0.6) - down * (0.1 * eyeWidth);

  /// The highlight along the top of the cheekbone, above the blush and
  /// rising towards the temple. [side] is 1 for the person's left.
  Path _cheekbone(int appleIndex, int outerIndex, int side) {
    final middle = _cheek(appleIndex, outerIndex) -
        down * (0.55 * eyeWidth) +
        across * (side * 0.15 * eyeWidth);
    return ellipse(
      middle,
      across - down * (0.35 * side),
      0.7 * eyeWidth,
      0.2 * eyeWidth,
    );
  }

  /// The lid from the lash line up to just under the brow.
  Path _eyelid(List<int> lid, List<int> browLower) => polygon([
        ...ps(lid),
        for (final point in ps(browLower).reversed)
          point + down * (0.22 * eyeWidth),
      ]);
}
