import 'dart:math' as math;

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

  /// Magnifier: search.
  search,

  /// Cross: close or clear.
  close,

  /// Bin: remove.
  trash,

  /// Chevron pointing down: opens a choice.
  chevronDown,

  /// Camera: apply on your own face.
  camera,

  /// Two bars: pause.
  pause,

  /// Triangle: go on after a pause.
  play,

  /// Chevron pointing right: opens a page.
  chevronRight,

  /// Gear: settings.
  settings,

  /// Globe: language.
  globe,

  /// Circled "i": about the app.
  info,

  /// Phone: what the phone itself is set to.
  phone,

  /// Cloud, struck through: nothing goes over the internet.
  cloudOff,

  /// Picture, struck through: nothing is saved.
  imageOff,

  /// Switch: a permission can be taken back.
  toggle,

  /// Pencil: pick by hand.
  pencil,

  /// Sun on the horizon: too little light.
  sunLow,

  /// Light bulb: more light needed; what the tips are.
  bulb,

  /// Bookmark: where the user left off.
  bookmark,

  /// Camera, struck through: the camera picture is not kept.
  cameraOff,

  /// Head and shoulders: an account.
  person,

  /// Eye, struck through: no tracking.
  eyeOff,

  /// Shield with a tick: privacy.
  shield,

  /// Circular arrow turning back: do it again from the start.
  restart,

  /// Open book: the guides tab.
  book,

  /// Heart: a saved look. Filled with [GlowLineIcon.fillColor] once saved.
  heart,

  /// Flame: how many times in a row.
  flame,

  /// Brow over an eye's lower line: the brow guide.
  brow,

  /// Lips: the lip guide.
  lips,

  /// Calendar: what the user has done, day by day.
  calendar,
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
    this.fillColor,
  });

  final GlowIconShape shape;
  final double size;

  /// Defaults to the surrounding [IconTheme] colour, so inside a button the
  /// icon takes the button's colour.
  final Color? color;

  /// Line width on the 24-unit grid.
  final double strokeWidth;

  /// Paints the inside of the shape too, as a saved look's heart: null
  /// keeps the line alone.
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? IconTheme.of(context).color ?? Colors.black;
    // Like [Icon], keeps its size in the middle of a bigger box that its
    // parent forces on it, such as a text field's prefix.
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _LineIconPainter(shape, color, strokeWidth, fillColor),
        ),
      ),
    );
  }
}

class _LineIconPainter extends CustomPainter {
  const _LineIconPainter(
    this.shape,
    this.color,
    this.strokeWidth,
    this.fillColor,
  );

  final GlowIconShape shape;
  final Color color;
  final double strokeWidth;
  final Color? fillColor;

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
      ..scale(scale);
    final fillColor = this.fillColor;
    if (fillColor != null) {
      canvas.drawPath(_paths[shape]!, Paint()..color = fillColor);
    }
    canvas
      ..drawPath(_paths[shape]!, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_LineIconPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.fillColor != fillColor;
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
    case GlowIconShape.search:
      return Path()
        ..addOval(Rect.fromCircle(center: const Offset(11, 11), radius: 6.5))
        ..moveTo(16, 16)
        ..lineTo(20, 20);
    case GlowIconShape.close:
      return Path()
        ..moveTo(6, 6)
        ..lineTo(18, 18)
        ..moveTo(18, 6)
        ..lineTo(6, 18);
    case GlowIconShape.trash:
      return Path()
        ..moveTo(4, 7)
        ..lineTo(20, 7)
        ..moveTo(9.5, 7)
        ..lineTo(9.5, 5)
        ..lineTo(14.5, 5)
        ..lineTo(14.5, 7)
        ..moveTo(6.5, 7)
        ..lineTo(7.3, 18.2)
        ..arcToPoint(
          const Offset(8.8, 19.6),
          radius: const Radius.circular(1.5),
          clockwise: false,
        )
        ..lineTo(15.2, 19.6)
        ..arcToPoint(
          const Offset(16.7, 18.2),
          radius: const Radius.circular(1.5),
          clockwise: false,
        )
        ..lineTo(17.5, 7)
        ..moveTo(10, 11)
        ..lineTo(10, 16)
        ..moveTo(14, 11)
        ..lineTo(14, 16);
    case GlowIconShape.chevronDown:
      return Path()
        ..moveTo(6, 9)
        ..lineTo(12, 15)
        ..lineTo(18, 9);
    case GlowIconShape.camera:
      const corner = Radius.circular(1.5);
      return Path()
        ..moveTo(4, 8.5)
        ..arcToPoint(const Offset(5.5, 7), radius: corner)
        ..lineTo(7.7, 7)
        ..lineTo(9.2, 5)
        ..lineTo(14.8, 5)
        ..lineTo(16.3, 7)
        ..lineTo(18.5, 7)
        ..arcToPoint(const Offset(20, 8.5), radius: corner)
        ..lineTo(20, 17.5)
        ..arcToPoint(const Offset(18.5, 19), radius: corner)
        ..lineTo(5.5, 19)
        ..arcToPoint(const Offset(4, 17.5), radius: corner)
        ..close()
        ..addOval(Rect.fromCircle(center: const Offset(12, 13), radius: 3.5));
    case GlowIconShape.pause:
      return Path()
        ..moveTo(9, 6.5)
        ..lineTo(9, 17.5)
        ..moveTo(15, 6.5)
        ..lineTo(15, 17.5);
    case GlowIconShape.play:
      return Path()
        ..moveTo(8, 5.5)
        ..lineTo(18.5, 12)
        ..lineTo(8, 18.5)
        ..close();
    case GlowIconShape.chevronRight:
      return Path()
        ..moveTo(9, 5.5)
        ..lineTo(15.5, 12)
        ..lineTo(9, 18.5);
    case GlowIconShape.settings:
      return _gear();
    case GlowIconShape.globe:
      return Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9))
        ..moveTo(3.2, 12)
        ..lineTo(20.8, 12)
        ..moveTo(12, 3)
        ..cubicTo(14.4, 5.5, 15.7, 8.5, 15.7, 12)
        ..cubicTo(15.7, 15.5, 14.4, 18.5, 12, 21)
        ..cubicTo(9.6, 18.5, 8.3, 15.5, 8.3, 12)
        ..cubicTo(8.3, 8.5, 9.6, 5.5, 12, 3)
        ..close();
    case GlowIconShape.info:
      return Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9))
        ..moveTo(12, 11)
        ..lineTo(12, 16.5)
        ..moveTo(12, 7.6)
        ..lineTo(12, 7.8);
    case GlowIconShape.phone:
      return Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(6.8, 2.8, 10.4, 18.4),
            const Radius.circular(2.6),
          ),
        )
        ..moveTo(10.8, 17.7)
        ..lineTo(13.2, 17.7);
    case GlowIconShape.cloudOff:
      return Path()
        ..moveTo(7, 18.5)
        ..lineTo(17, 18.5)
        ..arcToPoint(
          const Offset(17.6, 10.55),
          radius: const Radius.circular(4),
          clockwise: false,
        )
        ..arcToPoint(
          const Offset(7.1, 9.1),
          radius: const Radius.circular(5.5),
          clockwise: false,
        )
        ..arcToPoint(
          const Offset(7, 18.5),
          radius: const Radius.circular(4.75),
          clockwise: false,
        )
        ..close()
        ..addPath(_strike(), Offset.zero);
    case GlowIconShape.imageOff:
      return Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 5, 16, 14),
            const Radius.circular(2),
          ),
        )
        ..moveTo(4, 15.5)
        ..lineTo(8.5, 11)
        ..lineTo(12.5, 15)
        ..lineTo(15, 12.5)
        ..lineTo(20, 17.5)
        ..addPath(_strike(), Offset.zero);
    case GlowIconShape.toggle:
      return Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 7, 18, 10),
            const Radius.circular(5),
          ),
        )
        ..addOval(Rect.fromCircle(center: const Offset(16, 12), radius: 2.6));
    case GlowIconShape.pencil:
      return Path()
        ..moveTo(4.5, 19.5)
        ..lineTo(8.5, 19.5)
        ..lineTo(19, 9)
        ..lineTo(15, 5)
        ..lineTo(4.5, 15.5)
        ..close()
        ..moveTo(13, 7)
        ..lineTo(17, 11);
    case GlowIconShape.sunLow:
      return Path()
        ..moveTo(7.5, 16)
        ..arcToPoint(const Offset(16.5, 16), radius: const Radius.circular(4.5))
        ..moveTo(12, 6.5)
        ..lineTo(12, 8.5)
        ..moveTo(5.2, 9.7)
        ..lineTo(6.6, 11.1)
        ..moveTo(18.8, 9.7)
        ..lineTo(17.4, 11.1)
        ..moveTo(3, 16)
        ..lineTo(5, 16)
        ..moveTo(19, 16)
        ..lineTo(21, 16)
        ..moveTo(3.5, 19.5)
        ..lineTo(20.5, 19.5);
    case GlowIconShape.bulb:
      return Path()
        ..moveTo(12, 3)
        ..arcToPoint(
          const Offset(8.3, 13.7),
          radius: const Radius.circular(6),
          clockwise: false,
        )
        ..cubicTo(9, 14.3, 9.5, 15.1, 9.5, 16)
        ..lineTo(14.5, 16)
        ..cubicTo(14.5, 15.1, 15, 14.3, 15.7, 13.7)
        ..arcToPoint(
          const Offset(12, 3),
          radius: const Radius.circular(6),
          clockwise: false,
        )
        ..close()
        ..moveTo(9.5, 18.5)
        ..lineTo(14.5, 18.5)
        ..moveTo(10.5, 21)
        ..lineTo(13.5, 21);
    case GlowIconShape.bookmark:
      return Path()
        ..moveTo(7, 3.5)
        ..lineTo(17, 3.5)
        ..arcToPoint(const Offset(18, 4.5), radius: const Radius.circular(1))
        ..lineTo(18, 20.5)
        ..lineTo(12, 16.5)
        ..lineTo(6, 20.5)
        ..lineTo(6, 4.5)
        ..arcToPoint(const Offset(7, 3.5), radius: const Radius.circular(1))
        ..close();
    case GlowIconShape.cameraOff:
      return _buildPath(GlowIconShape.camera)..addPath(_strike(), Offset.zero);
    case GlowIconShape.person:
      return Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 8.5), radius: 3.8))
        ..moveTo(4.5, 20)
        ..cubicTo(5.7, 16.4, 8.5, 14.5, 12, 14.5)
        ..cubicTo(15.5, 14.5, 18.3, 16.4, 19.5, 20);
    case GlowIconShape.eyeOff:
      return _buildPath(GlowIconShape.eye)..addPath(_strike(), Offset.zero);
    case GlowIconShape.shield:
      return Path()
        ..moveTo(12, 3)
        ..lineTo(19, 6)
        ..lineTo(19, 11.5)
        ..cubicTo(19, 16, 16, 19.5, 12, 21)
        ..cubicTo(8, 19.5, 5, 16, 5, 11.5)
        ..lineTo(5, 6)
        ..close()
        ..moveTo(9, 12)
        ..lineTo(11.2, 14.2)
        ..lineTo(15.5, 10);
    case GlowIconShape.restart:
      return Path()
        ..moveTo(4, 12)
        ..arcToPoint(
          const Offset(6.6, 6.1),
          radius: const Radius.circular(8),
          largeArc: true,
          clockwise: false,
        )
        ..moveTo(4, 4)
        ..lineTo(4, 9)
        ..lineTo(9, 9);
    case GlowIconShape.book:
      return Path()
        ..moveTo(5, 4.5)
        ..lineTo(15.5, 4.5)
        ..arcToPoint(const Offset(17.5, 6.5), radius: const Radius.circular(2))
        ..lineTo(17.5, 20)
        ..lineTo(7, 20)
        ..arcToPoint(const Offset(5, 18), radius: const Radius.circular(2))
        ..close()
        ..moveTo(5, 18)
        ..arcToPoint(const Offset(7, 16), radius: const Radius.circular(2))
        ..lineTo(17.5, 16);
    case GlowIconShape.heart:
      const lobe = Radius.circular(5.2);
      return Path()
        ..moveTo(20.4, 5.2)
        ..arcToPoint(const Offset(13, 5.2), radius: lobe, clockwise: false)
        ..lineTo(12, 6.3)
        ..lineTo(11, 5.2)
        ..arcToPoint(const Offset(3.6, 12.6), radius: lobe, clockwise: false)
        ..lineTo(4.6, 13.7)
        ..lineTo(12, 21)
        ..lineTo(19.4, 13.7)
        ..lineTo(20.4, 12.6)
        ..arcToPoint(const Offset(20.4, 5.2), radius: lobe, clockwise: false)
        ..close();
    case GlowIconShape.flame:
      return Path()
        ..moveTo(12, 21)
        ..cubicTo(8.4, 21, 6, 18.5, 6, 15.2)
        ..cubicTo(6, 11.8, 8.6, 10.2, 9.6, 7)
        ..cubicTo(11.8, 8.4, 12.6, 10.4, 12.6, 12)
        ..cubicTo(13.5, 11.4, 14.2, 10.3, 14.4, 9)
        ..cubicTo(16.2, 10.6, 18, 12.9, 18, 15.4)
        ..cubicTo(18, 18.6, 15.6, 21, 12, 21)
        ..close();
    case GlowIconShape.brow:
      return Path()
        ..moveTo(3.5, 12.5)
        ..cubicTo(6.7, 8.7, 12.5, 7.5, 20.5, 10)
        ..moveTo(7.5, 17)
        ..cubicTo(10.3, 18.6, 13.7, 18.6, 16.5, 17);
    case GlowIconShape.lips:
      return Path()
        ..moveTo(2.8, 12.2)
        ..cubicTo(5, 9.3, 7.4, 7.8, 9.4, 8.2)
        ..cubicTo(10.4, 8.4, 11.2, 9, 12, 9.8)
        ..cubicTo(12.8, 9, 13.6, 8.4, 14.6, 8.2)
        ..cubicTo(16.6, 7.8, 19, 9.3, 21.2, 12.2)
        ..cubicTo(18.8, 15.8, 15.6, 17.8, 12, 17.8)
        ..cubicTo(8.4, 17.8, 5.2, 15.8, 2.8, 12.2)
        ..close()
        ..moveTo(2.8, 12.2)
        ..cubicTo(5.8, 13, 8.9, 13.4, 12, 13.4)
        ..cubicTo(15.1, 13.4, 18.2, 13, 21.2, 12.2);
    case GlowIconShape.calendar:
      return Path()
        ..addRRect(
          RRect.fromLTRBR(4, 5.5, 20, 20, const Radius.circular(2)),
        )
        ..moveTo(4, 10)
        ..lineTo(20, 10)
        ..moveTo(8.5, 3.5)
        ..lineTo(8.5, 7.5)
        ..moveTo(15.5, 3.5)
        ..lineTo(15.5, 7.5);
  }
}

/// The line across an icon that says "not": top left to bottom right.
Path _strike() => Path()
  ..moveTo(3.5, 3.5)
  ..lineTo(20.5, 20.5);

/// Eight flat-topped teeth on a ring, with a hole in the middle.
Path _gear() {
  const centre = Offset(12, 12);
  const teeth = 8;
  const outer = 10.0;
  const inner = 7.5;
  // Half the width of a tooth at its top and at its foot, as angles.
  const top = 9 * math.pi / 180;
  const foot = 13.5 * math.pi / 180;
  const pitch = 2 * math.pi / teeth;

  Offset at(double angle, double radius) =>
      centre + Offset(math.cos(angle), math.sin(angle)) * radius;

  final start = at(-math.pi / 2 - foot, inner);
  final path = Path()..moveTo(start.dx, start.dy);
  for (var i = 0; i < teeth; i++) {
    final middle = -math.pi / 2 + i * pitch;
    final rise = at(middle - top, outer);
    final fall = at(middle + foot, inner);
    path
      ..lineTo(rise.dx, rise.dy)
      ..arcToPoint(
        at(middle + top, outer),
        radius: const Radius.circular(outer),
      )
      ..lineTo(fall.dx, fall.dy)
      ..arcToPoint(
        at(middle + pitch - foot, inner),
        radius: const Radius.circular(inner),
      );
  }
  return path
    ..close()
    ..addOval(Rect.fromCircle(center: centre, radius: 3));
}

Path _faceOutline() => Path()
  ..moveTo(12, 2.8)
  ..cubicTo(16.3, 2.8, 18.8, 6.2, 18.8, 10.9)
  ..cubicTo(18.8, 15.7, 15.8, 21.2, 12, 21.2)
  ..cubicTo(8.2, 21.2, 5.2, 15.7, 5.2, 10.9)
  ..cubicTo(5.2, 6.2, 7.7, 2.8, 12, 2.8)
  ..close();
