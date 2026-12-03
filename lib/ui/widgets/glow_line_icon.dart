import 'package:material_ui/material_ui.dart';

/// Shapes of [GlowLineIcon], drawn as on the design canvas.
enum GlowIconShape {
  /// Face outline: face shape.
  faceOval,

  /// Face outline with a cheek line: contouring.
  contour,

  /// Eye: eye shape.
  eye,

  /// Drop: skin type.
  droplet,

  /// Sun: undertone.
  sun,

  /// Circular arrow: scan again.
  refresh,

  /// Arrow to the right: continue.
  arrowForward,

  /// Arrow to the left: back.
  arrowBack,

  /// Clock: how long something takes.
  clock,

  /// Bulleted list: number of steps.
  steps,

  /// Three rising bars: difficulty.
  difficulty,

  /// Tick: the chosen option.
  check,

  /// Face in a viewfinder: scan the face.
  scanFace,

  /// Plus: add.
  plus,

  /// House: the home tab.
  home,

  /// Two sparkles: the looks tab.
  sparkle,

  /// Lipstick: the products tab.
  lipstick,
}

/// Thin line icon on a 24-unit grid with rounded ends, like the icons on
/// the design canvas. Material's icon font has no face, contour or drop in
/// this style.
class GlowLineIcon extends StatelessWidget {
  const GlowLineIcon(
    this.shape, {
    super.key,
    this.size = 20,
    this.color,
    this.strokeWidth = 1.7,
  });

  final GlowIconShape shape;
  final double size;

  /// Defaults to the surrounding [IconTheme] colour, so inside a button the
  /// icon takes the button's colour.
  final Color? color;

  /// Line width on the 24-unit grid.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? IconTheme.of(context).color ?? Colors.black;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _LineIconPainter(shape, color, strokeWidth),
      ),
    );
  }
}

class _LineIconPainter extends CustomPainter {
  const _LineIconPainter(this.shape, this.color, this.strokeWidth);

  final GlowIconShape shape;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..translate(
        (size.width - 24 * scale) / 2,
        (size.height - 24 * scale) / 2,
      )
      ..scale(scale)
      ..drawPath(_paths[shape]!, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_LineIconPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

final _paths = {
  for (final shape in GlowIconShape.values) shape: _buildPath(shape),
};

Path _buildPath(GlowIconShape shape) {
  switch (shape) {
    case GlowIconShape.faceOval:
      return _faceOutline();
    case GlowIconShape.contour:
      return _faceOutline()
        ..moveTo(7.6, 13.5)
        ..cubicTo(8.8, 15.9, 10.3, 17.4, 12, 18);
    case GlowIconShape.eye:
      return Path()
        ..moveTo(2.5, 12)
        ..cubicTo(5.1, 8, 8.3, 6, 12, 6)
        ..cubicTo(15.7, 6, 18.9, 8, 21.5, 12)
        ..cubicTo(18.9, 16, 15.7, 18, 12, 18)
        ..cubicTo(8.3, 18, 5.1, 16, 2.5, 12)
        ..close()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 2.8));
    case GlowIconShape.droplet:
      return Path()
        ..moveTo(12, 3.2)
        ..cubicTo(12, 3.2, 18.2, 9.9, 18.2, 14)
        ..arcToPoint(const Offset(5.8, 14), radius: const Radius.circular(6.2))
        ..cubicTo(5.8, 9.9, 12, 3.2, 12, 3.2)
        ..close();
    case GlowIconShape.sun:
      final path = Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 4));
      const rays = [
        (12.0, 2.5, 12.0, 4.7),
        (12.0, 19.3, 12.0, 21.5),
        (2.5, 12.0, 4.7, 12.0),
        (19.3, 12.0, 21.5, 12.0),
        (5.3, 5.3, 6.9, 6.9),
        (17.1, 17.1, 18.7, 18.7),
        (5.3, 18.7, 6.9, 17.1),
        (17.1, 6.9, 18.7, 5.3),
      ];
      for (final (x1, y1, x2, y2) in rays) {
        path
          ..moveTo(x1, y1)
          ..lineTo(x2, y2);
      }
      return path;
    case GlowIconShape.refresh:
      return Path()
        ..moveTo(20, 12)
        ..arcToPoint(
          const Offset(17.4, 6.1),
          radius: const Radius.circular(8),
          largeArc: true,
        )
        ..moveTo(20, 4)
        ..lineTo(20, 9)
        ..lineTo(15, 9);
    case GlowIconShape.arrowForward:
      return Path()
        ..moveTo(5, 12)
        ..lineTo(19, 12)
        ..moveTo(13, 6)
        ..lineTo(19, 12)
        ..lineTo(13, 18);
    case GlowIconShape.arrowBack:
      return Path()
        ..moveTo(19, 12)
        ..lineTo(5, 12)
        ..moveTo(11, 18)
        ..lineTo(5, 12)
        ..lineTo(11, 6);
    case GlowIconShape.clock:
      return Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 8.5))
        ..moveTo(12, 7.5)
        ..lineTo(12, 12)
        ..lineTo(15, 14);
    case GlowIconShape.steps:
      // Three lines with a dot before each; a near-zero line with round
      // ends draws the dot.
      final path = Path();
      for (final y in [6.0, 12.0, 18.0]) {
        path
          ..moveTo(9, y)
          ..lineTo(20, y)
          ..moveTo(4.5, y)
          ..lineTo(4.51, y);
      }
      return path;
    case GlowIconShape.difficulty:
      return Path()
        ..moveTo(5, 19)
        ..lineTo(5, 15)
        ..moveTo(12, 19)
        ..lineTo(12, 10)
        ..moveTo(19, 19)
        ..lineTo(19, 5);
    case GlowIconShape.check:
      return Path()
        ..moveTo(5, 12.5)
        ..lineTo(9.5, 17)
        ..lineTo(19, 7.5);
    case GlowIconShape.scanFace:
      // Four viewfinder corners around a small face.
      return Path()
        ..moveTo(4, 8)
        ..lineTo(4, 6)
        ..cubicTo(4, 4.9, 4.9, 4, 6, 4)
        ..lineTo(8, 4)
        ..moveTo(16, 4)
        ..lineTo(18, 4)
        ..cubicTo(19.1, 4, 20, 4.9, 20, 6)
        ..lineTo(20, 8)
        ..moveTo(20, 16)
        ..lineTo(20, 18)
        ..cubicTo(20, 19.1, 19.1, 20, 18, 20)
        ..lineTo(16, 20)
        ..moveTo(8, 20)
        ..lineTo(6, 20)
        ..cubicTo(4.9, 20, 4, 19.1, 4, 18)
        ..lineTo(4, 16)
        ..moveTo(12, 7.5)
        ..cubicTo(14.3, 7.5, 15.6, 9.3, 15.6, 11.7)
        ..cubicTo(15.6, 14.3, 14, 16.5, 12, 16.5)
        ..cubicTo(10, 16.5, 8.4, 14.3, 8.4, 11.7)
        ..cubicTo(8.4, 9.3, 9.7, 7.5, 12, 7.5)
        ..close();
    case GlowIconShape.plus:
      return Path()
        ..moveTo(12, 5)
        ..lineTo(12, 19)
        ..moveTo(5, 12)
        ..lineTo(19, 12);
    case GlowIconShape.home:
      return Path()
        ..moveTo(4, 10.5)
        ..lineTo(12, 4)
        ..lineTo(20, 10.5)
        ..lineTo(20, 19)
        ..cubicTo(20, 19.55, 19.55, 20, 19, 20)
        ..lineTo(14.5, 20)
        ..lineTo(14.5, 14.5)
        ..lineTo(9.5, 14.5)
        ..lineTo(9.5, 20)
        ..lineTo(5, 20)
        ..cubicTo(4.45, 20, 4, 19.55, 4, 19)
        ..close();
    case GlowIconShape.sparkle:
      return Path()
        ..moveTo(12, 3.5)
        ..cubicTo(12.6, 7.4, 14.6, 9.4, 18.5, 10)
        ..cubicTo(14.6, 10.6, 12.6, 12.6, 12, 16.5)
        ..cubicTo(11.4, 12.6, 9.4, 10.6, 5.5, 10)
        ..cubicTo(9.4, 9.4, 11.4, 7.4, 12, 3.5)
        ..close()
        ..moveTo(18, 15.5)
        ..cubicTo(18.3, 17, 19, 17.7, 20.5, 18)
        ..cubicTo(19, 18.3, 18.3, 19, 18, 20.5)
        ..cubicTo(17.7, 19, 17, 18.3, 15.5, 18)
        ..cubicTo(17, 17.7, 17.7, 17, 18, 15.5)
        ..close();
    case GlowIconShape.lipstick:
      return Path()
        ..addRect(const Rect.fromLTRB(8.5, 12.5, 15.5, 21))
        ..moveTo(10, 12.5)
        ..lineTo(10, 7.8)
        ..cubicTo(10, 7.3, 10.3, 6.8, 10.8, 6.5)
        ..lineTo(14, 4.5)
        ..lineTo(14, 12.5);
  }
}

Path _faceOutline() => Path()
  ..moveTo(12, 2.8)
  ..cubicTo(16.3, 2.8, 18.8, 6.2, 18.8, 10.9)
  ..cubicTo(18.8, 15.7, 15.8, 21.2, 12, 21.2)
  ..cubicTo(8.2, 21.2, 5.2, 15.7, 5.2, 10.9)
  ..cubicTo(5.2, 6.2, 7.7, 2.8, 12, 2.8)
  ..close();
