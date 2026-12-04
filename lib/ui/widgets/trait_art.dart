import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import 'face_outline.dart';

// Small drawings of the traits that are not shapes, for the choices on
// "Yüzünü kur": a face with the shine or flakes of a skin type, a skin
// swatch ringed in the metal that suits an undertone, and the veins of a
// wrist. Their colours are the design canvas's.

/// A face that shows a skin type: shine on the T-zone of a combination
/// skin, also on the cheeks of an oily one, fine flakes on a dry one.
class SkinTypeIcon extends StatelessWidget {
  const SkinTypeIcon({
    super.key,
    required this.type,
    this.size = const Size(30, 42),
  });

  final SkinType type;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: CustomPaint(painter: _SkinTypePainter(type)),
    );
  }
}

class _SkinTypePainter extends CustomPainter {
  const _SkinTypePainter(this.type);

  final SkinType type;

  /// The part of the face drawing the icon shows.
  static const _box = Rect.fromLTWH(88, 110, 214, 300);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / _box.width, size.height / _box.height);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width / scale
      ..color = color;

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_box.center.dx, -_box.center.dy);
    final face = FaceOutline.of(FaceShape.oval);
    canvas
      ..drawPath(face, Paint()..color = const Color(0xFFF2D5C2))
      ..drawPath(face, line(const Color(0xFFB98270), 1.3));
    final features = line(const Color(0xFF8A6455), 1.3);
    canvas
      ..drawPath(_arc(140, 246, 16, -10), features)
      ..drawPath(_arc(218, 246, 16, -10), features)
      ..drawPath(_arc(178, 352, 17, 9), features);

    switch (type) {
      case SkinType.normal:
        break;
      case SkinType.dry:
        final flake = line(const Color(0xFFA8735F), 1.2);
        for (final (from, to) in _flakes) {
          canvas.drawLine(from, to, flake);
        }
      case SkinType.oily || SkinType.combination:
        final shine = Paint()..color = const Color(0xFFFFFFFF);
        canvas
          ..drawOval(_oval(195, 170, 30, 11), shine)
          ..drawOval(_oval(195, 286, 6, 21), shine)
          ..drawOval(_oval(196, 306, 8, 5), shine)
          ..drawOval(_oval(195, 384, 13, 6), shine);
        if (type == SkinType.oily) {
          for (final (cx, degrees) in const [(141.0, -14.0), (249.0, 14.0)]) {
            canvas
              ..save()
              ..translate(cx, 286)
              ..rotate(degrees * math.pi / 180)
              ..drawOval(_oval(0, 0, 17, 9), shine)
              ..restore();
          }
        }
    }
    canvas.restore();
  }

  static Rect _oval(double cx, double cy, double rx, double ry) =>
      Rect.fromCenter(center: Offset(cx, cy), width: 2 * rx, height: 2 * ry);

  /// A curve from ([x], [y]) to ([x] + 2 [half], [y]) that bows by [bow]
  /// in the middle.
  static Path _arc(double x, double y, double half, double bow) => Path()
    ..moveTo(x, y)
    ..quadraticBezierTo(x + half, y + bow, x + 2 * half, y);

  static const _flakes = [
    (Offset(126, 284), Offset(138, 290)),
    (Offset(138, 304), Offset(152, 300)),
    (Offset(244, 282), Offset(232, 288)),
    (Offset(250, 302), Offset(236, 298)),
    (Offset(176, 170), Offset(190, 174)),
    (Offset(200, 160), Offset(214, 156)),
  ];

  @override
  bool shouldRepaint(_SkinTypePainter oldDelegate) => oldDelegate.type != type;
}

/// Gold, for warm undertones.
const traitGold = Color(0xFFC69A3C);

/// Silver, for cool undertones.
const traitSilver = Color(0xFF98A1AC);

/// A round swatch of skin of an undertone in a ring of the metal that
/// suits it: gold for warm, silver for cool, half and half for neutral.
class UndertoneSwatch extends StatelessWidget {
  const UndertoneSwatch({super.key, required this.undertone, this.size = 42});

  final Undertone undertone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _SwatchPainter(undertone)),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.undertone);

  final Undertone undertone;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final c = size.shortestSide / 2;
    final skin = Rect.fromCircle(center: centre, radius: c - 6.5);
    final (light, deep) = switch (undertone) {
      Undertone.warm => (const Color(0xFFF5D3B2), const Color(0xFFDDA678)),
      Undertone.cool => (const Color(0xFFF3D3CE), const Color(0xFFD8A4A0)),
      Undertone.neutral => (const Color(0xFFF1D4C0), const Color(0xFFD8AF94)),
    };
    canvas.drawOval(
      skin,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.24, -0.32),
          radius: 0.7,
          colors: [light, deep],
        ).createShader(skin),
    );

    final ring = Rect.fromCircle(center: centre, radius: c - 2);
    Paint metal(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color;
    switch (undertone) {
      case Undertone.warm:
        canvas.drawOval(ring, metal(traitGold));
      case Undertone.cool:
        canvas.drawOval(ring, metal(traitSilver));
      case Undertone.neutral:
        // Gold on the left half, silver on the right.
        canvas
          ..drawArc(ring, math.pi / 2, math.pi, false, metal(traitGold))
          ..drawArc(ring, -math.pi / 2, math.pi, false, metal(traitSilver));
    }
  }

  @override
  bool shouldRepaint(_SwatchPainter oldDelegate) =>
      oldDelegate.undertone != undertone;
}

/// The inside of a wrist with two veins, greenish for a warm undertone,
/// blue-purple for a cool one, one of each for neutral.
class WristVeins extends StatelessWidget {
  const WristVeins({
    super.key,
    required this.undertone,
    this.size = const Size(46, 30),
  });

  final Undertone undertone;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: CustomPaint(painter: _WristPainter(undertone)),
    );
  }
}

class _WristPainter extends CustomPainter {
  const _WristPainter(this.undertone);

  final Undertone undertone;

  static const _box = Rect.fromLTWH(0, 0, 64, 42);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / _box.width, size.height / _box.height);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_box.center.dx, -_box.center.dy);

    final band = Path()
      ..moveTo(0, 9)
      ..cubicTo(18, 4, 44, 4, 64, 8)
      ..lineTo(64, 35)
      ..cubicTo(44, 39, 18, 39, 0, 34)
      ..close();
    canvas.drawPath(
      band,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4DAC8), Color(0xFFE6BFA6)],
        ).createShader(const Rect.fromLTWH(0, 4, 64, 35)),
    );

    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    final creases = Path()
      ..moveTo(51, 9.5)
      ..cubicTo(52.6, 16.5, 52.6, 26.5, 51, 34)
      ..moveTo(56, 9)
      ..cubicTo(57.4, 16, 57.4, 26.5, 56, 34);
    canvas.drawPath(creases, line(const Color(0xFFD3A48C), 1));

    final (upper, lower) = switch (undertone) {
      Undertone.warm => (const Color(0xFF5C8752), const Color(0xFF6E9461)),
      Undertone.cool => (const Color(0xFF5A5FAE), const Color(0xFF7863AC)),
      Undertone.neutral => (const Color(0xFF5C8752), const Color(0xFF6762AE)),
    };
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 18.5)
          ..cubicTo(12, 15.5, 22, 22, 33, 18.5)
          ..cubicTo(44, 15, 47, 14.5, 50, 17),
        line(upper, 2),
      )
      ..drawPath(
        Path()
          ..moveTo(0, 26.5)
          ..cubicTo(12, 25, 24, 30.5, 36, 26.5)
          ..cubicTo(48, 22.5, 46, 24, 50, 25.5),
        line(lower, 1.7),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_WristPainter oldDelegate) =>
      oldDelegate.undertone != undertone;
}
