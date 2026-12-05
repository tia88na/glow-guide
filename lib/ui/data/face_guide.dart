import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../models/look.dart';
import '../l10n/glow_strings.dart';
import '../widgets/svg_path.dart';

// Where contour, blush and highlighter go on each face shape, so the face
// reads closer to a balanced oval: shade where the face runs past the oval,
// colour and light where it falls short of it. The usual face-shape
// contouring of makeup guides; the long oval and the round face are the
// ones of the design canvas, the other four follow the same rule. The words
// are in l10n/guide_strings.dart.
//
// Not part of the shared model (lib/models/look.dart): until the content
// gets a home there, it lives with the UI's other stand-in data.

/// The three products that shape a face, in the order they go on.
enum FaceLayer {
  contour,
  blush,
  highlight;

  /// "Kontür", "Allık", "Aydınlatıcı".
  String label(GlowStrings s) => s.guide.layerName(this);
}

extension FaceShapeGuide on FaceShape {
  /// Where [layer] goes on a face of this shape, on both sides, in the
  /// units of the mannequin drawing (390 wide, the face centred on
  /// x = 195). Drawn soft and kept inside the face, it is the made-up side
  /// of the face guide.
  Path layerArea(FaceLayer layer) => _areas[(this, layer)]!;
}

/// An ellipse on the face's left side, as on the canvas: centre, radii, and
/// how far it is turned, in degrees clockwise. Mirrored onto the right
/// side, unless it sits on the middle line.
typedef _Blot = (double x, double y, double rx, double ry, double turn);

const _middle = 195.0;

final _blots = <FaceShape, Map<FaceLayer, List<_Blot>>>{
  // Little to correct: shade under the cheekbones, colour on the apples
  // blended up, light on the cheekbones, the nose and the forehead.
  FaceShape.oval: {
    FaceLayer.contour: [(122, 290, 26, 7, 28)],
    FaceLayer.blush: [(140, 290, 28, 11.5, 14)],
    FaceLayer.highlight: [
      (148, 266, 19, 5.5, 10),
      (_middle, 272, 3.8, 17, 0),
      (_middle, 165, 12, 14, 0),
    ],
  },
  // Shorter: shade at the hairline (see [_longHairline]) and the chin,
  // colour and light across the cheeks.
  FaceShape.longOval: {
    FaceLayer.contour: [(_middle, 404, 27, 8.5, 0)],
    FaceLayer.blush: [(138, 293, 33, 12, -3)],
    FaceLayer.highlight: [(147, 266, 21, 5.5, -4), (_middle, 337, 7, 2.6, 0)],
  },
  // Longer and narrower: shade the temples, under the cheekbones and the
  // jaw; colour slanting up; light down the middle.
  FaceShape.round: {
    FaceLayer.contour: [
      (104, 214, 10, 22, 0),
      (119, 283, 33, 8.5, 35),
      (120, 338, 24, 7, 58),
    ],
    FaceLayer.blush: [(138, 281, 30, 11, 37)],
    FaceLayer.highlight: [
      (_middle, 170, 13, 20, 0),
      (_middle, 272, 4.5, 21, 0),
      (_middle, 383, 12, 5.5, 0),
    ],
  },
  // Softer corners: shade the temples and the corners of the jaw, round
  // colour on the apples, light in the middle and on the cheekbones.
  FaceShape.square: {
    FaceLayer.contour: [(100, 205, 9, 20, 0), (110, 356, 21, 9, 50)],
    FaceLayer.blush: [(141, 290, 25, 13, 18)],
    FaceLayer.highlight: [
      (150, 264, 17, 5, 10),
      (_middle, 168, 12, 15, 0),
      (_middle, 272, 4, 19, 0),
      (_middle, 384, 13, 5.5, 0),
    ],
  },
  // A narrower forehead and a fuller chin: shade the temples, colour across
  // the apples, light on the cheekbones and the chin.
  FaceShape.heart: {
    FaceLayer.contour: [(100, 205, 10, 26, -8)],
    FaceLayer.blush: [(140, 296, 27, 11, 4)],
    FaceLayer.highlight: [(149, 267, 18, 5, 6), (_middle, 390, 12, 6, 0)],
  },
  // Softer cheekbones, a wider forehead and chin: shade the cheekbones'
  // outer edge, colour near the middle, light on the forehead, the nose and
  // the chin.
  FaceShape.diamond: {
    FaceLayer.contour: [(96, 252, 9, 24, 0)],
    FaceLayer.blush: [(147, 292, 24, 11, 0)],
    FaceLayer.highlight: [
      (_middle, 166, 16, 14, 0),
      (_middle, 272, 4, 18, 0),
      (_middle, 388, 14, 6, 0),
    ],
  },
};

/// The long face's shade along the hairline, under the fringe's edge.
final _longHairline = svgPath(
  'M126 178C150 150 172 144 195 144C218 144 240 150 264 178'
  'C242 162 220 157 195 157C170 157 148 162 126 178Z',
);

final _areas = {
  for (final shape in FaceShape.values)
    for (final layer in FaceLayer.values)
      (shape, layer): _area(shape, layer),
};

Path _area(FaceShape shape, FaceLayer layer) {
  final path = Path();
  if (shape == FaceShape.longOval && layer == FaceLayer.contour) {
    path.addPath(_longHairline, Offset.zero);
  }
  for (final blot in _blots[shape]![layer]!) {
    path.addPath(_ellipse(blot), Offset.zero);
    final (x, y, rx, ry, turn) = blot;
    if (x != _middle) {
      path.addPath(_ellipse((2 * _middle - x, y, rx, ry, -turn)), Offset.zero);
    }
  }
  return path;
}

Path _ellipse(_Blot blot) {
  final (x, y, rx, ry, turn) = blot;
  final path = Path()
    ..addOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
    );
  if (turn == 0) return path;
  final angle = turn * math.pi / 180;
  final cos = math.cos(angle);
  final sin = math.sin(angle);
  // Turned about its own centre.
  return path.transform(Float64List.fromList([
    cos, sin, 0, 0, //
    -sin, cos, 0, 0,
    0, 0, 1, 0,
    x - cos * x + sin * y, y - sin * x - cos * y, 0, 1,
  ]));
}
