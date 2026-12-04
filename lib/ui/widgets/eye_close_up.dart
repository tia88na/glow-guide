import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../data/eye_guide.dart';
import '../theme/glow_colors.dart';
import 'dashed_path.dart';

/// A close-up of one eye with eyeliner, drawn as on the design canvas for
/// the eye guide: skin, lid, iris, lashes and brow, the liner on top.
///
/// The drawing has its own units: one eye in a 240 x 150 box, the inner
/// corner on the left. [viewport] picks the part to show; it is scaled to
/// cover the widget and the longer side is cropped, as a photo would be.
class EyeCloseUp extends StatelessWidget {
  const EyeCloseUp({
    super.key,
    required this.shape,
    this.style,
    this.proportion = const FaceProportion(),
    this.showPins = false,
    this.viewport = heroViewport,
    this.semanticLabel,
  });

  /// The eye, its brow and the skin around them: 1.4 px per unit on a
  /// 390 x 300 picture.
  static const heroViewport = Rect.fromLTWH(-19.3, -79.1, 278.6, 214.3);

  final EyeShape shape;

  /// Eyeliner on the eye; null leaves it bare.
  final EyelinerStyle? style;

  /// Turns and lengthens the wing (see [FaceProportion.wingAngle]).
  final FaceProportion proportion;

  /// Numbered pins where the guide's two tips apply: 1 at the wing's tip
  /// (at the outer corner for a style without one), 2 where the line
  /// starts.
  final bool showPins;

  final Rect viewport;

  /// What a screen reader says; without it the drawing has no semantics.
  final String? semanticLabel;

  /// Whether the drawing also shows the wing as it was, dashed: for a style
  /// with a wing, once [proportion] has moved.
  static bool showsFormerWing(EyelinerStyle? style, FaceProportion proportion) =>
      (style?.hasWing ?? false) && !proportion.isNeutral;

  /// The top of [shape]'s brow, in the drawing's units: where a caption on
  /// the picture has to end.
  static double browTop(EyeShape shape) =>
      _browPath(_Eye.of(shape).brow).getBounds().top;

  @override
  Widget build(BuildContext context) {
    final picture = SizedBox.expand(
      child: CustomPaint(
        painter: _EyePainter(
          shape: shape,
          style: style,
          proportion: proportion,
          showPins: showPins,
          viewport: viewport,
          pinText: Theme.of(context).textTheme.labelSmall!.copyWith(
                fontSize: _pinRadius,
                height: 1,
                letterSpacing: 0,
                fontWeight: FontWeight.w700,
                color: _white,
              ),
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return picture;
    return Semantics(image: true, label: label, child: picture);
  }
}

/// A line drawing of an eye shape, for the shape picker: the outline, the
/// crease or fold, and the iris.
class EyeShapeGlyph extends StatelessWidget {
  const EyeShapeGlyph({
    super.key,
    required this.shape,
    required this.color,
    this.size = const Size(28, 15),
  });

  final EyeShape shape;
  final Color color;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: CustomPaint(painter: _GlyphPainter(shape: shape, color: color)),
    );
  }
}

/// The lines of an eye shape, so it can be drawn elsewhere at another size,
/// as on the mannequin. In the units of [EyeCloseUp]'s drawing: the eye
/// about 150 wide, its inner corner on the left. Each curve is a cubic
/// Bézier: its start, two control points and end.
@immutable
class EyeShapeLines {
  EyeShapeLines.of(EyeShape shape) : _eye = _Eye.of(shape);

  final _Eye _eye;

  /// The opening of the eye, between the lids.
  Path get outline => _eye.outline;

  /// The upper lid, from the inner corner to the outer one: the lash line.
  (Offset, Offset, Offset, Offset) get upperLid => _eye.upper;

  /// The lid crease; null on a lid without one.
  (Offset, Offset, Offset, Offset)? get crease => _eye.crease;

  /// The edge of the skin that covers a hooded lid; null on other lids.
  (Offset, Offset, Offset, Offset)? get fold => _eye.fold;

  Offset get iris => _eye.iris;
  double get irisRadius => _eye.irisRadius;
}

const _white = Color(0xFFFFFFFF);

/// Ink of the eyeliner.
const _ink = Color(0xFF1D1514);

/// Lash line and lashes.
const _lash = Color(0xFF2A1F1C);

/// Radius of the numbered pins, in the drawing's units (11 px on the
/// 390 px wide picture).
const _pinRadius = 7.9;

/// Blur of the soft shading and of smudged liner, in the drawing's units.
const _softBlur = MaskFilter.blur(BlurStyle.normal, 2.4);

class _EyePainter extends CustomPainter {
  const _EyePainter({
    required this.shape,
    required this.style,
    required this.proportion,
    required this.showPins,
    required this.viewport,
    required this.pinText,
  });

  final EyeShape shape;
  final EyelinerStyle? style;
  final FaceProportion proportion;
  final bool showPins;
  final Rect viewport;
  final TextStyle pinText;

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
    _paintEye(canvas, scale);
    canvas.restore();
  }

  void _paintEye(Canvas canvas, double scale) {
    final eye = _Eye.of(shape);
    final style = this.style;
    final liner =
        style == null ? const _Liner() : _Liner.of(eye, shape, style, proportion);
    final skin = Paint()
      ..shader = ui.Gradient.radial(
        const Offset(120, 64),
        170,
        const [Color(0xFFF6E1D2), Color(0xFFEECDB8), Color(0xFFE1B79F)],
        const [0, 0.6, 1],
      );
    canvas.drawRect(const Rect.fromLTWH(-400, -400, 1200, 1200), skin);
    _paintLid(canvas, eye);

    final outline = eye.outline;
    canvas.drawPath(outline, Paint()..color = const Color(0xFFFBF6F2));
    _paintIris(canvas, eye, outline);
    canvas
      ..drawPath(
        _cubicPath(eye.lower),
        _stroke(const Color(0xFFDDA693), 2.2),
      )
      ..drawPath(
        _lowerLashes(eye.lower),
        _stroke(const Color(0xFF5A4038), 1),
      )
      ..drawPath(_cubicPath(eye.upper), _stroke(_lash, 2.6));

    // Liner under a hooded lid's fold is partly hidden by it; a wing is
    // drawn over it, on the fold.
    _paintInk(canvas, liner.under);
    final fold = eye.fold;
    if (fold != null) _paintHood(canvas, fold, skin);
    canvas.drawPath(
      _browPath(eye.brow),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(30, 0),
          const Offset(210, 0),
          const [Color(0xF08A6A5C), Color(0xF05E4238), Color(0xF04A332C)],
          const [0, 0.3, 1],
        ),
    );
    _paintInk(canvas, liner.over);
    canvas.drawPath(_upperLashes(eye.upper), _stroke(_lash, 1.5));

    if (style != null && EyeCloseUp.showsFormerWing(style, proportion)) {
      final former =
          _Liner.of(eye, shape, style, const FaceProportion()).wing;
      if (former != null) _paintFormerWing(canvas, former, scale);
    }
    if (showPins) _paintPins(canvas, eye, liner.tip);
  }

  /// The shading of the lid: under the crease, or a soft band along the
  /// lashes on a lid without one. A hooded lid gets its fold later.
  void _paintLid(Canvas canvas, _Eye eye) {
    final middle = _bz(eye.upper, 0.5);
    final crease = eye.crease;
    if (crease != null) {
      final (a, b, c, _) = eye.upper;
      final lid = _cubicPath(crease)
        ..lineTo(eye.upper.$4.dx, eye.upper.$4.dy)
        ..cubicTo(c.dx, c.dy, b.dx, b.dy, a.dx, a.dy)
        ..close();
      canvas
        ..drawPath(lid, _soft(const Color(0xFFD59F88), 0.2))
        ..drawOval(
          Rect.fromCenter(
            center: middle.translate(0, -9),
            width: 48,
            height: 11,
          ),
          Paint()..color = _white.withValues(alpha: 0.2),
        )
        ..drawPath(
          _cubicPath(crease),
          _stroke(const Color(0xFFD8A994).withValues(alpha: 0.35), 5),
        )
        ..drawPath(_cubicPath(crease), _stroke(const Color(0xFFBC8A76), 1.5));
    } else if (shape == EyeShape.monolid) {
      final band = [
        ..._along(eye.upper, 0, 1),
        ..._along(
          eye.upper,
          0,
          1,
          offset: (t) => 16 * math.sin(math.pi * t),
        ).reversed,
      ];
      canvas
        ..drawPath(
          Path()..addPolygon(band, true),
          _soft(const Color(0xFFD59F88), 0.18),
        )
        ..drawOval(
          Rect.fromCenter(
            center: middle.translate(0, -14),
            width: 60,
            height: 12,
          ),
          Paint()..color = _white.withValues(alpha: 0.2),
        );
    }
  }

  void _paintIris(Canvas canvas, _Eye eye, Path outline) {
    final center = eye.iris;
    final r = eye.irisRadius;
    canvas
      ..save()
      ..clipPath(outline)
      ..drawCircle(
        center,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            r,
            const [Color(0xFFA27C63), Color(0xFF7A5544), Color(0xFF4A3027)],
            const [0, 0.55, 1],
          ),
      )
      ..drawCircle(
        center,
        r - 0.8,
        _stroke(const Color(0xFF3A2620).withValues(alpha: 0.75), 1.6),
      )
      ..drawCircle(center, r * 0.42, Paint()..color = const Color(0xFF1C1411))
      ..drawCircle(
        center.translate(r * 0.32, -r * 0.36),
        r * 0.2,
        Paint()..color = _white.withValues(alpha: 0.92),
      )
      ..drawCircle(
        center.translate(-r * 0.28, r * 0.3),
        r * 0.08,
        Paint()..color = _white.withValues(alpha: 0.55),
      )
      // The shadow of the upper lid on the eyeball.
      ..drawPath(
        _cubicPath(eye.upper),
        _stroke(
          const Color(0xFFB4968A).withValues(alpha: 0.38),
          8,
          cap: StrokeCap.butt,
        ),
      )
      ..restore();
  }

  /// The skin of a hooded lid, over the upper lid down to its fold.
  void _paintHood(Canvas canvas, _Cubic fold, Paint skin) {
    final (a, b, c, d) = fold;
    final hood = Path()
      ..moveTo(a.dx - 60, a.dy + 10)
      ..lineTo(a.dx, a.dy)
      ..cubicTo(b.dx, b.dy, c.dx, c.dy, d.dx, d.dy)
      ..lineTo(d.dx + 60, d.dy + 8)
      ..lineTo(d.dx + 60, -300)
      ..lineTo(a.dx - 60, -300)
      ..close();
    canvas
      ..drawPath(hood, skin)
      ..drawOval(
        Rect.fromCenter(
          center: _bz(fold, 0.5).translate(0, -10),
          width: 68,
          height: 12,
        ),
        Paint()..color = _white.withValues(alpha: 0.16),
      )
      ..drawPath(_cubicPath(fold), _stroke(const Color(0xFFB9846F), 1.8));
  }

  void _paintInk(Canvas canvas, List<_Ink> inks) {
    for (final ink in inks) {
      final paint = Paint()..color = _ink.withValues(alpha: ink.opacity);
      if (ink.blurred) paint.maskFilter = _softBlur;
      canvas.drawPath(Path()..addPolygon(ink.points, true), paint);
    }
  }

  /// The wing before the proportion changed it, as a dashed outline 1.6 px
  /// wide whatever the scale.
  void _paintFormerWing(Canvas canvas, List<Offset> wing, double scale) {
    canvas.drawPath(
      dashedPath(
        Path()..addPolygon(wing, false),
        dash: 4 / scale,
        gap: 3 / scale,
      ),
      _stroke(GlowColors.primary, 1.6 / scale),
    );
  }

  void _paintPins(Canvas canvas, _Eye eye, Offset? tip) {
    final upper = eye.upper;
    // Up and to the right of the wing's tip; when that leaves the picture,
    // further up instead, so the pin does not cover the tip.
    var first = tip != null
        ? tip.translate(10, -6)
        : upper.$4.translate(10, -12);
    final maxX = viewport.right - _pinRadius - 3;
    if (first.dx > maxX) {
      first = Offset(maxX, first.dy - (first.dx - maxX));
    }
    final second = _bz(upper, 0.12) + _nrm(upper, 0.12) * 16;
    final fill = Paint()..color = GlowColors.primary;
    final ring = _stroke(_white, _pinRadius * 0.22);
    for (final (index, center) in [first, second].indexed) {
      canvas
        ..drawCircle(center, _pinRadius, fill)
        ..drawCircle(center, _pinRadius, ring);
      final number = TextPainter(
        text: TextSpan(text: '${index + 1}', style: pinText),
        textDirection: TextDirection.ltr,
      )..layout();
      // The baseline a little below the centre, as on the canvas, so the
      // digit sits in the middle of the pin.
      final baseline =
          number.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      number
        ..paint(
          canvas,
          Offset(
            center.dx - number.width / 2,
            center.dy + _pinRadius * 0.36 - baseline,
          ),
        )
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_EyePainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.style != style ||
      oldDelegate.proportion != proportion ||
      oldDelegate.showPins != showPins ||
      oldDelegate.viewport != viewport ||
      oldDelegate.pinText != pinText;
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({required this.shape, required this.color});

  final EyeShape shape;
  final Color color;

  /// The part of the eye drawing the glyph shows.
  static const _box = Rect.fromLTWH(30, 22, 180, 96);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Fitted inside the widget; line widths stay the same at any size.
    final scale = math.min(size.width / _box.width, size.height / _box.height);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_box.center.dx, -_box.center.dy);
    final eye = _Eye.of(shape);
    canvas.drawPath(eye.outline, _stroke(color, 1.6 / scale));
    final crease = eye.crease;
    final fold = eye.fold;
    if (fold != null) {
      canvas.drawPath(_cubicPath(fold), _stroke(color, 1.3 / scale));
    } else if (crease != null) {
      canvas.drawPath(
        _cubicPath(crease),
        _stroke(color.withValues(alpha: color.a * 0.8), 1.1 / scale),
      );
    }
    canvas
      ..drawCircle(eye.iris, eye.irisRadius * 0.55, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.color != color;
}

Paint _stroke(Color color, double width, {StrokeCap cap = StrokeCap.round}) {
  return Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap
    ..strokeJoin = StrokeJoin.round
    ..color = color;
}

/// A blurred fill, for shading.
Paint _soft(Color color, double opacity) {
  return Paint()
    ..color = color.withValues(alpha: opacity)
    ..maskFilter = _softBlur;
}

// ------------------------------------------------------------ the eyes

/// A cubic Bézier curve: its start, two control points and end.
typedef _Cubic = (Offset, Offset, Offset, Offset);

/// One eye of a shape, in the drawing's units, as on the design canvas.
class _Eye {
  const _Eye({
    required this.upper,
    required this.lower,
    required this.brow,
    required this.iris,
    required this.irisRadius,
    this.crease,
    this.fold,
  });

  /// The upper lid, from the inner corner to the outer one.
  final _Cubic upper;

  /// The lower lid, from the outer corner back to the inner one.
  final _Cubic lower;

  final _Cubic brow;
  final Offset iris;
  final double irisRadius;

  /// The line of the lid crease; null on a lid without one.
  final _Cubic? crease;

  /// The edge of the skin that covers a hooded lid.
  final _Cubic? fold;

  Path get outline {
    final (_, b, c, d) = lower;
    return _cubicPath(upper)
      ..cubicTo(b.dx, b.dy, c.dx, c.dy, d.dx, d.dy)
      ..close();
  }

  static _Eye of(EyeShape shape) => switch (shape) {
        EyeShape.almond => const _Eye(
            upper: (Offset(48, 86), Offset(78, 54), Offset(148, 44), Offset(192, 76)),
            lower: (Offset(192, 76), Offset(162, 102), Offset(86, 108), Offset(48, 86)),
            crease: (Offset(48, 70), Offset(84, 34), Offset(152, 26), Offset(198, 62)),
            brow: (Offset(38, 44), Offset(80, 18), Offset(148, 8), Offset(208, 30)),
            iris: Offset(118, 79),
            irisRadius: 24,
          ),
        EyeShape.monolid => const _Eye(
            upper: (Offset(48, 84), Offset(80, 64), Offset(150, 58), Offset(192, 78)),
            lower: (Offset(192, 78), Offset(160, 98), Offset(86, 104), Offset(48, 84)),
            brow: (Offset(38, 46), Offset(80, 30), Offset(150, 24), Offset(208, 36)),
            iris: Offset(118, 80),
            irisRadius: 23,
          ),
        EyeShape.hooded => const _Eye(
            upper: (Offset(48, 86), Offset(78, 58), Offset(148, 52), Offset(192, 80)),
            lower: (Offset(192, 80), Offset(160, 104), Offset(86, 108), Offset(48, 86)),
            fold: (Offset(40, 82), Offset(76, 54), Offset(150, 46), Offset(200, 81)),
            brow: (Offset(38, 50), Offset(80, 30), Offset(148, 22), Offset(208, 40)),
            iris: Offset(118, 82),
            irisRadius: 24,
          ),
        EyeShape.round => const _Eye(
            upper: (Offset(52, 84), Offset(70, 42), Offset(168, 38), Offset(188, 82)),
            lower: (Offset(188, 82), Offset(172, 116), Offset(70, 118), Offset(52, 84)),
            crease: (Offset(46, 64), Offset(68, 18), Offset(172, 14), Offset(194, 62)),
            brow: (Offset(38, 40), Offset(76, 10), Offset(150, 2), Offset(206, 26)),
            iris: Offset(120, 80),
            irisRadius: 23,
          ),
        EyeShape.upturned => const _Eye(
            upper: (Offset(50, 92), Offset(76, 60), Offset(150, 42), Offset(192, 66)),
            lower: (Offset(192, 66), Offset(170, 92), Offset(92, 112), Offset(50, 92)),
            crease: (Offset(50, 78), Offset(80, 40), Offset(154, 26), Offset(200, 54)),
            brow: (Offset(40, 54), Offset(80, 28), Offset(150, 10), Offset(208, 24)),
            iris: Offset(118, 80),
            irisRadius: 24,
          ),
        EyeShape.downturned => const _Eye(
            upper: (Offset(48, 72), Offset(76, 46), Offset(152, 46), Offset(190, 92)),
            lower: (Offset(190, 92), Offset(158, 104), Offset(82, 96), Offset(48, 72)),
            crease: (Offset(42, 56), Offset(76, 22), Offset(166, 26), Offset(200, 78)),
            brow: (Offset(36, 40), Offset(80, 18), Offset(150, 14), Offset(206, 44)),
            iris: Offset(114, 78),
            irisRadius: 24,
          ),
      };
}

// ------------------------------------------------------------ the liner

/// One filled shape of eyeliner.
class _Ink {
  const _Ink(this.points, {this.opacity = 1, this.blurred = false});

  final List<Offset> points;
  final double opacity;
  final bool blurred;
}

/// The eyeliner of one style on one eye.
class _Liner {
  const _Liner({
    this.under = const [],
    this.over = const [],
    this.tip,
    this.wing,
  });

  /// [style] on [eye], its wing changed for [proportion].
  factory _Liner.of(
    _Eye eye,
    EyeShape shape,
    EyelinerStyle style,
    FaceProportion proportion,
  ) {
    final upper = eye.upper;
    final lower = eye.lower;
    final fold = eye.fold;
    return switch (style) {
      EyelinerStyle.batwing when fold != null =>
        _batwing(upper, fold, proportion),
      EyelinerStyle.catEye ||
      EyelinerStyle.shortWing ||
      EyelinerStyle.foxEye ||
      EyelinerStyle.thickWing ||
      EyelinerStyle.straightWing ||
      EyelinerStyle.puppyWing ||
      EyelinerStyle.batwing =>
        _winged(eye, shape, style, proportion),
      EyelinerStyle.tightline => _Liner(under: [_Ink(_tightline(upper))]),
      EyelinerStyle.thinLine =>
        _Liner(under: [_Ink(_line(upper, 0.06, 0.9, 2.6))]),
      EyelinerStyle.thickLine =>
        _Liner(under: [_Ink(_line(upper, 0.04, 2.6, 9))]),
      EyelinerStyle.fullRim => _Liner(under: [
          _Ink(_line(upper, 0, 2.4, 3, ease: 1)),
          _Ink(_lowerLine(lower, 0, 1, 2.4, 2.4)),
        ]),
      EyelinerStyle.smudged => _Liner(under: [
          _Ink(_line(upper, 0.05, 1.8, 6), opacity: 0.72, blurred: true),
          _Ink(_lowerLine(lower, 0, 0.45, 3.4, 0.4), opacity: 0.5, blurred: true),
          _Ink(_line(upper, 0.06, 0.6, 1.6)),
        ]),
    };
  }

  /// Drawn before a hooded lid's fold, which hides part of it.
  final List<_Ink> under;

  /// Drawn after the fold and the brow.
  final List<_Ink> over;

  /// The tip of the wing; null for a style without one.
  final Offset? tip;

  /// The outline of the wing alone, from the outer corner to the tip and
  /// back to the line, for the dashed "former wing".
  final List<Offset>? wing;
}

/// Where and how a wing is drawn, after the design canvas.
class _Wing {
  const _Wing({
    required this.start,
    required this.startWidth,
    required this.endWidth,
    required this.length,
    required this.angle,
    required this.join,
    this.base = 1,
  });

  /// Where the line starts on the upper lid, from 0 (inner corner) to 1.
  final double start;

  final double startWidth;

  /// Width of the line where it meets the wing.
  final double endWidth;

  final double length;

  /// Degrees above level.
  final double angle;

  /// Where the wing's upper edge meets the line.
  final double join;

  /// Where the wing leaves the lid.
  final double base;

  _Wing copyWith({
    double? start,
    double? endWidth,
    double? length,
    double? angle,
    double? base,
  }) {
    return _Wing(
      start: start ?? this.start,
      startWidth: startWidth,
      endWidth: endWidth ?? this.endWidth,
      length: length ?? this.length,
      angle: angle ?? this.angle,
      join: join,
      base: base ?? this.base,
    );
  }

  /// The wing of [style] on [shape]. A batwing needs a fold; on an eye
  /// without one it is drawn as a cat eye.
  static _Wing of(EyeShape shape, EyelinerStyle style) {
    final wing = switch (style) {
      EyelinerStyle.shortWing => const _Wing(
          start: 0.12,
          startWidth: 0.6,
          endWidth: 4.2,
          length: 16,
          angle: 22,
          join: 0.84,
        ),
      EyelinerStyle.foxEye => const _Wing(
          start: 0.34,
          startWidth: 0.5,
          endWidth: 6,
          length: 44,
          angle: 30,
          join: 0.7,
        ),
      EyelinerStyle.thickWing => const _Wing(
          start: 0.04,
          startWidth: 1.6,
          endWidth: 9.5,
          length: 30,
          angle: 16,
          join: 0.7,
        ),
      EyelinerStyle.straightWing => const _Wing(
          start: 0.08,
          startWidth: 0.7,
          endWidth: 5,
          length: 30,
          angle: 3,
          join: 0.8,
        ),
      EyelinerStyle.puppyWing => const _Wing(
          start: 0.1,
          startWidth: 0.6,
          endWidth: 4.6,
          length: 22,
          angle: -14,
          join: 0.84,
        ),
      _ => const _Wing(
          start: 0.06,
          startWidth: 0.7,
          endWidth: 6.4,
          length: 32,
          angle: 22,
          join: 0.76,
        ),
    };
    // A round eye is lengthened from its outer third; a downturned one is
    // lifted early and higher.
    return switch ((shape, style)) {
      (EyeShape.round, EyelinerStyle.catEye) =>
        wing.copyWith(start: 0.32, length: 36, angle: 16),
      (EyeShape.round, EyelinerStyle.shortWing) => wing.copyWith(start: 0.5),
      (EyeShape.hooded, EyelinerStyle.shortWing) =>
        wing.copyWith(angle: 28, endWidth: 3.6),
      (EyeShape.downturned, EyelinerStyle.catEye) =>
        wing.copyWith(start: 0.12, base: 0.9, angle: 30, length: 30),
      (EyeShape.downturned, EyelinerStyle.foxEye) =>
        wing.copyWith(base: 0.86, angle: 34),
      _ => wing,
    };
  }
}

/// The tip of a wing that leaves the lid at [base], [degrees] above level
/// and [length] long, as [proportion] changes them.
Offset _wingTip(
  Offset base,
  double degrees,
  double length,
  FaceProportion proportion,
) {
  final angle = proportion.wingAngle(degrees) * math.pi / 180;
  final reach = proportion.wingLength(length);
  return base + Offset(reach * math.cos(angle), -reach * math.sin(angle));
}

/// A line along the upper lid that thickens into a wing.
_Liner _winged(
  _Eye eye,
  EyeShape shape,
  EyelinerStyle style,
  FaceProportion proportion,
) {
  final upper = eye.upper;
  final wing = _Wing.of(shape, style);
  final tip =
      _wingTip(_bz(upper, wing.base), wing.angle, wing.length, proportion);
  final bottom = _along(upper, wing.start, wing.base);
  final top = _along(
    upper,
    wing.start,
    wing.join,
    offset: _widening(wing.start, wing.startWidth, wing.endWidth),
  );
  final join = top.last;
  final edge = _quad(tip, _sag(tip, join, 0.12), join);
  final over = [
    _Ink([...bottom, tip, ...edge, ...top.reversed]),
  ];
  if (style == EyelinerStyle.foxEye) {
    // The small point in the inner corner, down towards the tear duct.
    final inner = upper.$1;
    over.add(_Ink([
      _bz(upper, 0.07) + _nrm(upper, 0.07) * 0.9,
      inner.translate(-11, 4.5),
      _bz(eye.lower, 0.95),
      inner,
    ]));
  }
  if (style == EyelinerStyle.puppyWing) {
    // The lower line that meets the wing at the outer corner.
    over.add(_Ink(_lowerLine(eye.lower, 0, 0.38, 2.6, 0.3)));
  }
  return _Liner(
    over: over,
    tip: tip,
    wing: [bottom.last, tip, ...edge, join],
  );
}

/// Batwing for a hooded lid: a thin line under the fold, and the wing drawn
/// on the fold with the eye open, its base along the fold's edge.
_Liner _batwing(_Cubic upper, _Cubic fold, FaceProportion proportion) {
  final corner = upper.$4;
  final tip = _wingTip(corner, 24, 34, proportion);
  final edge = _along(
    fold,
    _tAtX(fold, corner.dx - 30),
    _tAtX(fold, corner.dx - 1),
    steps: 12,
  );
  final start = edge.first;
  final curve = _quad(tip, _sag(tip, start, 0.1), start);
  return _Liner(
    under: [_Ink(_line(upper, 0.05, 0.5, 2.2))],
    over: [
      _Ink([corner, tip, ...curve, ...edge]),
    ],
    tip: tip,
    wing: [corner, tip, ...curve, start],
  );
}

/// A line along [c] from [start] to its end, widening from [from] to [to],
/// with a rounded end.
List<Offset> _line(
  _Cubic c,
  double start,
  double from,
  double to, {
  double ease = 1.2,
}) {
  final width = _widening(start, from, to, ease: ease);
  final end = width(1);
  final cap = c.$4 + _tang(c, 1) * (end * 0.5) + _nrm(c, 1) * (end * 0.5);
  return [
    ..._along(c, start, 1),
    cap,
    ..._along(c, start, 1, offset: width).reversed,
  ];
}

/// Tightline: the upper waterline darkened, a band just under the lash line
/// that is deepest over the middle of the eye. (A thin line sits above the
/// lash line instead, so the two read differently.)
List<Offset> _tightline(_Cubic upper) {
  return [
    ..._along(upper, 0.02, 0.99, offset: (_) => 0.9),
    ..._along(
      upper,
      0.02,
      0.99,
      offset: (t) =>
          -(1.3 + 2.4 * math.pow(math.sin(math.pi * t), 0.7).toDouble()),
    ).reversed,
  ];
}

/// A line under the lower lashes from [from] to [to] along the lower lid,
/// its width running from [startWidth] to [endWidth].
List<Offset> _lowerLine(
  _Cubic lower,
  double from,
  double to,
  double startWidth,
  double endWidth,
) {
  double width(double s) =>
      startWidth + (endWidth - startWidth) * (s - from) / (to - from);
  return [
    ..._along(lower, from, to, offset: (_) => -0.4),
    ..._along(lower, from, to, offset: width).reversed,
  ];
}

/// A width that stays [from] up to [start] and then grows to [to] at the
/// end of the curve.
double Function(double t) _widening(
  double start,
  double from,
  double to, {
  double ease = 1.25,
}) {
  return (t) {
    final u = t <= start ? 0.0 : (t - start) / (1 - start);
    return from + (to - from) * math.pow(u, ease).toDouble();
  };
}

// ------------------------------------------------------------ the rest

Path _browPath(_Cubic brow) {
  final top = <Offset>[];
  final bottom = <Offset>[];
  for (var i = 0; i <= 24; i++) {
    final t = i / 24;
    final point = _bz(brow, t);
    final normal = _nrm(brow, t);
    // Full at the inner end, thinning towards the tail.
    final half = 1 + 4.4 * math.pow(1 - t, 0.55).toDouble();
    top.add(point + normal * (half * 0.9));
    bottom.add(point - normal * (half * 1.1));
  }
  return Path()..addPolygon([...top, ...bottom.reversed], true);
}

Path _upperLashes(_Cubic upper) {
  final lashes = Path();
  for (var i = 0; i < 13; i++) {
    final t = 0.1 + 0.86 * i / 12;
    final root = _bz(upper, t);
    final normal = _nrm(upper, t);
    // Lashes lean outwards, more towards the outer corner, and grow longer.
    final direction = _unit(normal + _tang(upper, t) * (0.15 + 0.95 * t));
    final length = 7 + 7 * t;
    final control = root + normal * (length * 0.65);
    final end = root + direction * length;
    lashes
      ..moveTo(root.dx, root.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
  }
  return lashes;
}

Path _lowerLashes(_Cubic lower) {
  final lashes = Path();
  for (var i = 0; i < 6; i++) {
    final s = 0.07 + 0.5 * i / 5;
    final root = _bz(lower, s);
    final direction = _unit(_nrm(lower, s) - _tang(lower, s) * 0.45);
    final end = root + direction * (4.6 - 1.6 * s);
    lashes
      ..moveTo(root.dx, root.dy)
      ..lineTo(end.dx, end.dy);
  }
  return lashes;
}

// ------------------------------------------------------------ geometry

Path _cubicPath(_Cubic c) {
  final (a, b, d, e) = c;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..cubicTo(b.dx, b.dy, d.dx, d.dy, e.dx, e.dy);
}

Offset _bz(_Cubic c, double t) {
  final (p0, p1, p2, p3) = c;
  final u = 1 - t;
  return p0 * (u * u * u) +
      p1 * (3 * u * u * t) +
      p2 * (3 * u * t * t) +
      p3 * (t * t * t);
}

/// The unit tangent of [c] at [t], in the direction of travel.
Offset _tang(_Cubic c, double t) {
  final (p0, p1, p2, p3) = c;
  final u = 1 - t;
  return _unit(
    (p1 - p0) * (3 * u * u) + (p2 - p1) * (6 * u * t) + (p3 - p2) * (3 * t * t),
  );
}

/// The unit normal on the left of travel: up for a curve running left to
/// right, down (out of the eye) for the lower lid running right to left.
Offset _nrm(_Cubic c, double t) {
  final tangent = _tang(c, t);
  return Offset(tangent.dy, -tangent.dx);
}

Offset _unit(Offset v) {
  final length = v.distance;
  return length == 0 ? v : v / length;
}

/// Points along [c] from [t0] to [t1], each moved [offset] along the
/// normal.
List<Offset> _along(
  _Cubic c,
  double t0,
  double t1, {
  double Function(double t)? offset,
  int steps = 24,
}) {
  final points = <Offset>[];
  for (var i = 0; i <= steps; i++) {
    final t = t0 + (t1 - t0) * i / steps;
    points.add(_bz(c, t) + _nrm(c, t) * (offset?.call(t) ?? 0));
  }
  return points;
}

/// Points strictly between [a] and [b] on a quadratic curve through
/// [control].
List<Offset> _quad(Offset a, Offset control, Offset b, {int steps = 8}) {
  return [
    for (var i = 1; i < steps; i++)
      a * ((1 - i / steps) * (1 - i / steps)) +
          control * (2 * (1 - i / steps) * (i / steps)) +
          b * ((i / steps) * (i / steps)),
  ];
}

/// The control point that bends the edge from [a] to [b] towards the eye
/// (downwards) by [amount] of its length.
Offset _sag(Offset a, Offset b, double amount) {
  final v = b - a;
  final length = v.distance == 0 ? 1.0 : v.distance;
  var perpendicular = Offset(-v.dy / length, v.dx / length);
  if (perpendicular.dy < 0) perpendicular = -perpendicular;
  return (a + b) / 2 + perpendicular * (length * amount);
}

/// Where [c] reaches [x], for a curve that keeps moving one way along x.
double _tAtX(_Cubic c, double x) {
  var lo = 0.0;
  var hi = 1.0;
  final rising = c.$4.dx > c.$1.dx;
  for (var i = 0; i < 40; i++) {
    final mid = (lo + hi) / 2;
    if ((_bz(c, mid).dx < x) == rising) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return (lo + hi) / 2;
}
