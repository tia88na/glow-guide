import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../theme/glow_colors.dart';

/// The outline of each face shape, in the units of the mannequin drawing
/// (390 wide, the face centred on x = 195), as on the design canvas's
/// "Kendim seçeyim" page. An outline is a closed smooth curve through
/// points on the right half of the face and their mirror images on the
/// left. The oval one is close to the mannequin's own face.
abstract final class FaceOutline {
  /// The middle of the face.
  static const centreX = 195.0;

  /// The outline of [shape] as a closed path.
  static Path of(FaceShape shape) => _paths[shape]!;

  /// Half the face's width at height [y]; 0 above its top and below its
  /// chin.
  static double halfWidth(FaceShape shape, double y) {
    final points = _rightSide[shape]!;
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      if (a.dy <= y && y <= b.dy && b.dy > a.dy) {
        return a.dx + (b.dx - a.dx) * (y - a.dy) / (b.dy - a.dy) - centreX;
      }
    }
    return 0;
  }

  /// The tip of the chin.
  static Offset chin(FaceShape shape) =>
      Offset(centreX, _halves[shape]!.last.y);

  /// The top of the face, under the hair.
  static double top(FaceShape shape) => _halves[shape]!.first.y;
}

/// A point on the right half of an outline: how far right of the middle,
/// how far down, and how tightly the curve turns there (1 is smooth, less
/// is sharper, as at a pointed chin or a square jaw).
typedef _HalfPoint = ({double x, double y, double tension});

_HalfPoint _p(double x, double y, [double tension = 1]) =>
    (x: x, y: y, tension: tension);

/// From the top of the face down the right side to the chin.
final _halves = <FaceShape, List<_HalfPoint>>{
  FaceShape.oval: [
    _p(0, 118), _p(44, 127), _p(75, 152.5), _p(94, 190.6), _p(99, 238), //
    _p(93.5, 282.5), _p(81, 322), _p(62, 356), _p(37, 384), _p(16, 398),
    _p(0, 402),
  ],
  FaceShape.longOval: [
    _p(0, 104), _p(40, 113), _p(69, 138), _p(86, 176), _p(91, 224), //
    _p(89, 270), _p(80, 312), _p(66, 350), _p(46, 384), _p(22, 408),
    _p(0, 416),
  ],
  FaceShape.round: [
    _p(0, 124), _p(50, 130), _p(83, 154), _p(101, 190), _p(107, 234), //
    _p(105, 278), _p(96, 318), _p(80, 352), _p(56, 378), _p(28, 393),
    _p(0, 397),
  ],
  FaceShape.square: [
    _p(0, 120), _p(56, 123), _p(88, 138), _p(100, 170), _p(102, 214), //
    _p(102, 262), _p(100, 306), _p(96, 340), _p(88, 366, 0.45),
    _p(64, 386), _p(34, 395), _p(0, 398),
  ],
  FaceShape.heart: [
    _p(0, 116), _p(58, 119), _p(91, 136), _p(104, 170), _p(105, 208), //
    _p(100, 248), _p(90, 288), _p(74, 326), _p(54, 360), _p(30, 388),
    _p(0, 406, 0.35),
  ],
  FaceShape.diamond: [
    _p(0, 122), _p(38, 128), _p(64, 148), _p(82, 180), _p(98, 218), //
    _p(104, 250, 0.8), _p(96, 286), _p(80, 322), _p(58, 356), _p(32, 386),
    _p(0, 406, 0.35),
  ],
};

/// The outline's points all the way round: down the right side, then up
/// the left, each with its tension.
List<(Offset, double)> _loop(FaceShape shape) {
  final half = _halves[shape]!;
  return [
    for (final p in half) (Offset(FaceOutline.centreX + p.x, p.y), p.tension),
    for (final p in half.sublist(1, half.length - 1).reversed)
      (Offset(FaceOutline.centreX - p.x, p.y), p.tension),
  ];
}

/// The closed curve through the outline's points as cubic segments: a
/// Catmull-Rom spline, each point's tension scaling its tangents.
List<(Offset, Offset, Offset, Offset)> _segments(FaceShape shape) {
  final points = _loop(shape);
  final count = points.length;
  final segments = <(Offset, Offset, Offset, Offset)>[];
  for (var i = 0; i < count; i++) {
    final (p0, _) = points[(i - 1 + count) % count];
    final (p1, k1) = points[i];
    final (p2, k2) = points[(i + 1) % count];
    final (p3, _) = points[(i + 2) % count];
    final c1 = p1 + (p2 - p0) * (k1 / 6);
    final c2 = p2 - (p3 - p1) * (k2 / 6);
    segments.add((p1, c1, c2, p2));
  }
  return segments;
}

final _paths = {
  for (final shape in FaceShape.values) shape: _outlinePath(shape),
};

Path _outlinePath(FaceShape shape) {
  final segments = _segments(shape);
  final start = segments.first.$1;
  final path = Path()..moveTo(start.dx, start.dy);
  for (final (_, c1, c2, end) in segments) {
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
  }
  return path..close();
}

/// The right side of each outline, from its top to its chin, as a line of
/// close points for [FaceOutline.halfWidth].
final _rightSide = {
  for (final shape in FaceShape.values)
    shape: [
      for (final (a, b, c, d)
          in _segments(shape).take(_halves[shape]!.length - 1))
        for (var i = 0; i <= 40; i++) _cubicAt(a, b, c, d, i / 40),
    ],
};

Offset _cubicAt(Offset a, Offset b, Offset c, Offset d, double t) {
  final u = 1 - t;
  return a * (u * u * u) +
      b * (3 * u * u * t) +
      c * (3 * u * t * t) +
      d * (t * t * t);
}

/// A face shape drawn small, for the shape picker: the outline with a hint
/// of eyes and a mouth.
class FaceShapeIcon extends StatelessWidget {
  const FaceShapeIcon({
    super.key,
    required this.shape,
    this.selected = false,
    this.size = const Size(36, 52),
  });

  final FaceShape shape;

  /// Drawn in the accent colour, as the chosen one.
  final bool selected;

  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: CustomPaint(
        painter: _FaceShapeIconPainter(shape: shape, selected: selected),
      ),
    );
  }
}

class _FaceShapeIconPainter extends CustomPainter {
  const _FaceShapeIconPainter({required this.shape, required this.selected});

  final FaceShape shape;
  final bool selected;

  static const _fill = Color(0xFFF4ECE6);
  static const _selectedFill = Color(0xFFF7E3D9);

  /// The part of the drawing the icon shows: every outline fits in it.
  static const _box = Rect.fromLTWH(82, 98, 226, 324);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / _box.width, size.height / _box.height);
    final line = selected ? GlowColors.primary : GlowColors.inkSoft;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_box.center.dx, -_box.center.dy);
    final outline = FaceOutline.of(shape);
    canvas
      ..drawPath(
        outline,
        Paint()..color = selected ? _selectedFill : _fill,
      )
      ..drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = (selected ? 1.8 : 1.5) / scale
          ..color = line,
      );
    final features = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.2 / scale
      ..color = line.withValues(alpha: 0.55);
    canvas
      ..drawPath(_arc(142, 244, 14, -9), features)
      ..drawPath(_arc(220, 244, 14, -9), features)
      ..drawPath(_arc(180, 356, 15, 8), features)
      ..restore();
  }

  /// A curve from ([x], [y]) to ([x] + 2 [half], [y]) that bows by [bow]
  /// in the middle.
  static Path _arc(double x, double y, double half, double bow) => Path()
    ..moveTo(x, y)
    ..quadraticBezierTo(x + half, y + bow, x + 2 * half, y);

  @override
  bool shouldRepaint(_FaceShapeIconPainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.selected != selected;
}
