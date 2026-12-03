import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/glow_colors.dart';
import 'svg_path.dart';

/// A drawn face that stands in for the camera picture until the camera is
/// connected.
///
/// The drawing is the one on the design canvas, in its units: 390 wide, the
/// face centred on x = 195, the chin at y = 402. [viewport] picks the part
/// to show; it is scaled to cover the widget and the longer side is
/// cropped, as a photo would be.
class MannequinFace extends StatelessWidget {
  const MannequinFace({
    super.key,
    this.showScan = false,
    this.viewport = defaultViewport,
  });

  /// Head and shoulders, as on the scan result screen.
  static const defaultViewport = Rect.fromLTWH(-25, 64, 440, 350);

  /// Draws the matched face points, the jaw line and the frame corners.
  final bool showScan;

  final Rect viewport;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: showScan ? 'Taranan yüz ve eşleşen yüz noktaları' : 'Örnek yüz',
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _MannequinPainter(showScan: showScan, viewport: viewport),
        ),
      ),
    );
  }
}

class _MannequinPainter extends CustomPainter {
  const _MannequinPainter({required this.showScan, required this.viewport});

  final bool showScan;
  final Rect viewport;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || viewport.isEmpty) return;
    final scale = math.max(
      size.width / viewport.width,
      size.height / viewport.height,
    );
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-viewport.center.dx, -viewport.center.dy);
    _paintPortrait(canvas);
    if (showScan) _paintScan(canvas);
    canvas.restore();
  }

  void _paintPortrait(Canvas canvas) {
    canvas
      ..drawRect(
        _backdrop,
        Paint()
          ..shader = _ellipticalGradient(
            center: const Offset(195, 210),
            radiusX: 385,
            radiusY: 350,
            colors: const [Color(0xFFEFE6DF), Color(0xFFD6C7BD)],
          ),
      )
      ..drawPath(_backHair, Paint()..color = _hairColor)
      ..drawPath(_garment, Paint()..color = const Color(0xFFCDB8AA))
      ..drawPath(
        _neck,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 356),
            const Offset(0, 455.5),
            const [Color(0xFFCF9F86), Color(0xFFE4BBA3)],
            const [0, 0.4],
          ),
      );

    final ear = Paint()..color = const Color(0xFFE0B49B);
    canvas
      ..drawOval(_oval(97, 258, 11, 23), ear)
      ..drawOval(_oval(293, 258, 11, 23), ear)
      ..drawPath(
        _face,
        Paint()
          ..shader = _ellipticalGradient(
            center: const Offset(195, 231.6),
            radiusX: 122.9,
            radiusY: 176.1,
            colors: const [
              Color(0xFFF4D9C7),
              Color(0xFFEBC5AE),
              Color(0xFFDDB298),
            ],
            stops: const [0, 0.68, 1],
          ),
      )
      ..drawPath(_fringe, Paint()..color = _hairColor);

    final blush = Paint()
      ..color = const Color(0xFFE59C8B).withValues(alpha: 0.22);
    final brow = _stroke(const Color(0xFF5B4038), 5, cap: StrokeCap.round);
    canvas
      ..drawOval(_oval(140, 298, 28, 15), blush)
      ..drawOval(_oval(250, 298, 28, 15), blush)
      ..drawPath(_browLeft, brow)
      ..drawPath(_browRight, brow);

    _paintEye(
      canvas,
      _eyeLeft,
      iris: const Offset(156, 239),
      lash: _lashLeft,
      crease: _creaseLeft,
    );
    _paintEye(
      canvas,
      _eyeRight,
      iris: const Offset(234, 239),
      lash: _lashRight,
      crease: _creaseRight,
    );

    canvas
      ..drawPath(
        _noseLine,
        _stroke(
          const Color(0xFFD19C86).withValues(alpha: 0.55),
          2,
          cap: StrokeCap.round,
        ),
      )
      ..drawPath(
        _nostrils,
        _stroke(const Color(0xFFB98270), 2, cap: StrokeCap.round),
      )
      ..drawOval(
        _oval(195, 306, 9, 5),
        Paint()..color = _white.withValues(alpha: 0.22),
      )
      ..drawPath(_upperLip, Paint()..color = const Color(0xFFB9705F))
      ..drawPath(_lowerLip, Paint()..color = const Color(0xFFCF8E7E))
      ..drawPath(
        _lipShine,
        _stroke(_white.withValues(alpha: 0.25), 2, cap: StrokeCap.round),
      );
  }

  void _paintEye(
    Canvas canvas,
    Path eye, {
    required Offset iris,
    required Path lash,
    required Path crease,
  }) {
    canvas
      ..drawPath(eye, Paint()..color = const Color(0xFFFBF6F2))
      ..save()
      ..clipPath(eye)
      ..drawCircle(iris, 8.6, Paint()..color = const Color(0xFF6E4B3B))
      ..drawCircle(iris, 3.8, Paint()..color = const Color(0xFF2A1D19))
      ..drawCircle(iris + const Offset(2.8, -3), 1.7, Paint()..color = _white)
      ..restore()
      ..drawPath(
        lash,
        _stroke(const Color(0xFF2C201D), 2.8, cap: StrokeCap.round),
      )
      ..drawPath(
        crease,
        _stroke(const Color(0xFFC99A85).withValues(alpha: 0.7), 1.3),
      );
  }

  void _paintScan(Canvas canvas) {
    final line = _stroke(GlowColors.scanGreen.withValues(alpha: 0.9), 1.4);
    canvas.drawPath(_jawLine, line);
    // Centre line of the face, dashed 3 on, 5 off.
    for (var y = 140.0; y < 300; y += 8) {
      canvas.drawLine(Offset(195, y), Offset(195, math.min(y + 3, 300)), line);
    }

    final dot = Paint()..color = GlowColors.scanGreen;
    final ring = _stroke(_white, 1.4);
    for (final point in _landmarks) {
      canvas
        ..drawCircle(point, 3.6, dot)
        ..drawCircle(point, 3.6, ring);
    }

    final corner = _stroke(
      _white.withValues(alpha: 0.9),
      2.5,
      cap: StrokeCap.round,
    );
    for (final path in _frameCorners) {
      canvas.drawPath(path, corner);
    }
  }

  @override
  bool shouldRepaint(_MannequinPainter oldDelegate) =>
      oldDelegate.showScan != showScan || oldDelegate.viewport != viewport;
}

Paint _stroke(Color color, double width, {StrokeCap cap = StrokeCap.butt}) {
  return Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap;
}

Rect _oval(double cx, double cy, double rx, double ry) =>
    Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);

/// A radial gradient stretched into an ellipse, as SVG draws a gradient on
/// a box that is not square.
Shader _ellipticalGradient({
  required Offset center,
  required double radiusX,
  required double radiusY,
  required List<Color> colors,
  List<double>? stops,
}) {
  final yScale = radiusY / radiusX;
  return ui.Gradient.radial(
    center,
    radiusX,
    colors,
    stops,
    TileMode.clamp,
    Float64List.fromList([
      1, 0, 0, 0, //
      0, yScale, 0, 0, //
      0, 0, 1, 0, //
      0, center.dy * (1 - yScale), 0, 1,
    ]),
  );
}

const _white = Color(0xFFFFFFFF);
const _hairColor = Color(0xFF3E2C26);
const _backdrop = Rect.fromLTWH(-80, 0, 550, 500);

final _backHair = svgPath(
  'M195 80C120 80 70 140 72 232C74 322 70 400 58 480L332 480'
  'C320 400 316 322 318 232C320 140 270 80 195 80Z',
);
final _garment = svgPath(
  'M-80 500L-80 456C10 430 110 426 160 442L230 442'
  'C280 426 380 430 470 456L470 500Z',
);
final _neck = svgPath('M164 356L226 356L238 448C214 458 176 458 152 448Z');
final _face = svgPath(
  'M195 118C262 118 296 170 294 238C292 300 268 352 232 384'
  'C215 398 205 402 195 402C185 402 175 398 158 384'
  'C122 352 98 300 96 238C94 170 128 118 195 118Z',
);
final _fringe = svgPath(
  'M195 96C146 96 106 128 98 196C116 160 152 142 186 140'
  'C214 138 256 150 292 196C284 128 244 96 195 96Z',
);
final _browLeft = svgPath('M126 213C142 201 166 198 182 205');
final _browRight = svgPath('M264 213C248 201 224 198 208 205');
final _eyeLeft = svgPath('M132 241C142 227 166 224 178 237C168 251 144 253 132 241Z');
final _eyeRight = svgPath('M258 241C248 227 224 224 212 237C222 251 246 253 258 241Z');
final _lashLeft = svgPath('M129 242C140 225 167 221 181 236');
final _lashRight = svgPath('M261 242C250 225 223 221 209 236');
final _creaseLeft = svgPath('M137 228C149 218 166 218 177 225');
final _creaseRight = svgPath('M253 228C241 218 224 218 213 225');
final _noseLine = svgPath('M187 248C185 273 181 294 176 309');
final _nostrils = svgPath('M180 317C186 322 191 322 195 320C199 322 204 322 210 317');
final _upperLip = svgPath(
  'M164 351C175 342 186 339 195 345C204 339 215 342 226 351'
  'C210 354 180 354 164 351Z',
);
final _lowerLip = svgPath('M164 351C178 370 212 370 226 351C210 355 180 355 164 351Z');
final _lipShine = svgPath('M186 360C192 362 198 362 204 360');
final _jawLine = svgPath('M104 262C108 318 140 372 195 402C250 372 282 318 286 262');
final _frameCorners = [
  svgPath('M60 118V90H88'),
  svgPath('M302 90H330V118'),
  svgPath('M60 382V410H88'),
  svgPath('M302 410H330V382'),
];

/// Face points the scan matched: hairline, brow ends, eye corners, nose
/// tip, mouth corners, chin, jaw and cheeks.
const _landmarks = [
  Offset(195, 140),
  Offset(126, 213),
  Offset(264, 213),
  Offset(132, 241),
  Offset(178, 237),
  Offset(212, 237),
  Offset(258, 241),
  Offset(195, 312),
  Offset(164, 351),
  Offset(226, 351),
  Offset(195, 402),
  Offset(104, 262),
  Offset(286, 262),
  Offset(118, 330),
  Offset(272, 330),
];
