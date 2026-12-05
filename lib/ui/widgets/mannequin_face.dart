import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../data/face_guide.dart';
import '../l10n/glow_strings.dart';
import '../theme/glow_colors.dart';
import 'dashed_path.dart';
import 'eye_close_up.dart';
import 'face_outline.dart';
import 'svg_path.dart';

/// A drawn face that stands in for the camera picture until the camera is
/// connected.
///
/// The drawing is the one on the design canvas, in its units: 390 wide, the
/// face centred on x = 195, the chin at y = 402. [viewport] picks the part
/// to show; it is scaled to cover the widget and the longer side is
/// cropped, as a photo would be.
///
/// Given a face's traits, the drawing takes them on: the outline of
/// [faceShape], eyes of [eyeShape], the shine or dryness of [skinType], and
/// skin a little warmer or cooler for [undertone]. Without them it is the
/// drawing of the canvas.
class MannequinFace extends StatelessWidget {
  const MannequinFace({
    super.key,
    this.showScan = false,
    this.showScanFrame = true,
    this.viewport = defaultViewport,
    this.makeup = MannequinMakeup.bare,
    this.backdropColor,
    this.zones = const [],
    this.zoneStyle = FaceZoneStyle.chart,
    this.zonePulse,
    this.faceShape,
    this.eyeShape,
    this.skinType,
    this.undertone,
    this.earrings = false,
    this.faceGuide = false,
    this.semanticLabel,
  });

  /// Head and shoulders, as on the scan result screen.
  static const defaultViewport = Rect.fromLTWH(-25, 64, 440, 350);

  /// The bottom of the left hoop on a face of [faceShape], in the drawing's
  /// units: where a note about the earrings points.
  static Offset leftHoopBottom(FaceShape? faceShape) =>
      Offset(195 - _earOffsetFor(faceShape), 299);

  /// Draws the matched face points, the jaw line and the frame corners.
  final bool showScan;

  /// With [showScan], draws the frame corners too. The scan screen leaves
  /// them out: its oval is the frame.
  final bool showScanFrame;

  final Rect viewport;

  /// Makeup on the face; the scan result screen shows it bare.
  final MannequinMakeup makeup;

  /// Flat colour behind the head in place of the soft grey-beige gradient,
  /// e.g. a look's accent colour.
  final Color? backdropColor;

  /// Zones a step paints, marked on the face: a tint under the brows, eyes
  /// and lips, and a dashed outline over them.
  final List<ZoneId> zones;

  final FaceZoneStyle zoneStyle;

  /// Runs between 0 and 1 to make the zones' tint breathe; null keeps it
  /// still.
  final Animation<double>? zonePulse;

  /// The outline of the face; null keeps the drawing's own, close to oval.
  final FaceShape? faceShape;

  /// The shape of the eyes; null keeps the drawing's own.
  final EyeShape? eyeShape;

  /// Shine on the T-zone of a combination skin and also on the cheeks of
  /// an oily one, a few fine flakes on a dry one; null or normal, neither.
  final SkinType? skinType;

  /// Skin a little warmer or cooler; null or neutral keeps the drawing's.
  final Undertone? undertone;

  /// Hoops in the ears in the metal that suits [undertone]: gold for warm,
  /// silver for cool, one of each for neutral. Needs an undertone.
  final bool earrings;

  /// Contour, blush and highlighter where they balance the face's shape
  /// ([faceShape], the oval's without one), soft as finished makeup: the
  /// made-up side of the face guide.
  final bool faceGuide;

  /// What a screen reader says in place of the default description.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    return Semantics(
      image: true,
      label: semanticLabel ?? (showScan ? s.scannedFace : s.sampleFace),
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _MannequinPainter(
            showScan: showScan,
            showScanFrame: showScanFrame,
            viewport: viewport,
            makeup: makeup,
            backdropColor: backdropColor,
            zones: zones,
            zoneStyle: zoneStyle,
            zonePulse: zonePulse,
            faceShape: faceShape,
            eyeShape: eyeShape,
            skinType: skinType,
            undertone: undertone,
            earrings: earrings,
            faceGuide: faceGuide,
          ),
        ),
      ),
    );
  }
}

/// How [MannequinFace] marks a step's zones.
enum FaceZoneStyle {
  /// A light tint with a thin dashed edge: the face chart.
  chart,

  /// A stronger tint with a white edge under the dashes, and the face
  /// points the guides follow: guides over a camera picture.
  guide,
}

/// Makeup drawn on [MannequinFace], so a look card can show what the look
/// gives. Opacities run from 0 to 1; a layer with a null colour or a zero
/// opacity is left out. Widths are in the drawing's units.
@immutable
class MannequinMakeup {
  const MannequinMakeup({
    this.blush = 0.22,
    this.highlight = 0,
    this.bronzer = 0,
    this.lidWash,
    this.smokeOuter,
    this.smokeInner,
    this.lowerSmudge,
    this.browWidth = 5,
    this.lashWidth = 2.8,
    this.wing = EyelinerWing.none,
    this.crease = true,
    this.upperLip = const Color(0xFFB9705F),
    this.lowerLip = const Color(0xFFCF8E7E),
    this.lipShine = 0.25,
  });

  /// A touch of colour on the cheeks and natural lips: the face of the scan
  /// result screen.
  static const bare = MannequinMakeup();

  /// Opacity of the blush on the apples of the cheeks.
  final double blush;

  /// Opacity of the white highlight on the cheekbones.
  final double highlight;

  /// Opacity of the bronzer under the cheekbones.
  final double bronzer;

  /// Soft colour over the whole lid.
  final Color? lidWash;

  /// Wide, light shadow around the eye: the outer layer of a smoky eye.
  final Color? smokeOuter;

  /// Darker shadow close to the eye: the inner layer of a smoky eye.
  final Color? smokeInner;

  /// Smudged colour under the lower lashes.
  final Color? lowerSmudge;

  final double browWidth;

  /// Width of the upper lash line.
  final double lashWidth;

  final EyelinerWing wing;

  /// Draws the line of the lid crease; a smoky eye covers it.
  final bool crease;

  final Color upperLip;
  final Color lowerLip;

  /// Opacity of the shine line on the lower lip.
  final double lipShine;

  @override
  bool operator ==(Object other) =>
      other is MannequinMakeup &&
      other.blush == blush &&
      other.highlight == highlight &&
      other.bronzer == bronzer &&
      other.lidWash == lidWash &&
      other.smokeOuter == smokeOuter &&
      other.smokeInner == smokeInner &&
      other.lowerSmudge == lowerSmudge &&
      other.browWidth == browWidth &&
      other.lashWidth == lashWidth &&
      other.wing == wing &&
      other.crease == crease &&
      other.upperLip == upperLip &&
      other.lowerLip == lowerLip &&
      other.lipShine == lipShine;

  @override
  int get hashCode => Object.hash(
        blush,
        highlight,
        bronzer,
        lidWash,
        smokeOuter,
        smokeInner,
        lowerSmudge,
        browWidth,
        lashWidth,
        wing,
        crease,
        upperLip,
        lowerLip,
        lipShine,
      );
}

/// The flick of eyeliner at the outer corner of the eye.
enum EyelinerWing {
  none,

  /// Short and low.
  kitten,

  /// Thick and level, blended into the shadow.
  smudged,

  /// Long and lifted.
  cat,
}

class _MannequinPainter extends CustomPainter {
  const _MannequinPainter({
    required this.showScan,
    required this.showScanFrame,
    required this.viewport,
    required this.makeup,
    required this.backdropColor,
    required this.zones,
    required this.zoneStyle,
    required this.zonePulse,
    required this.faceShape,
    required this.eyeShape,
    required this.skinType,
    required this.undertone,
    required this.earrings,
    required this.faceGuide,
  }) : super(repaint: zonePulse);

  final bool showScan;
  final bool showScanFrame;
  final Rect viewport;
  final MannequinMakeup makeup;
  final Color? backdropColor;
  final List<ZoneId> zones;
  final FaceZoneStyle zoneStyle;
  final Animation<double>? zonePulse;
  final FaceShape? faceShape;
  final EyeShape? eyeShape;
  final SkinType? skinType;
  final Undertone? undertone;
  final bool earrings;
  final bool faceGuide;

  Path get _facePath {
    final shape = faceShape;
    return shape == null ? _face : FaceOutline.of(shape);
  }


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
    _paintPortrait(
      canvas,
      Rect.fromCenter(
        center: viewport.center,
        width: size.width / scale,
        height: size.height / scale,
      ),
    );
    if (showScan) _paintScan(canvas);
    canvas.restore();
  }

  /// [shown] is the part of the drawing in view. Where it runs past the
  /// drawing's edges, as when the face is drawn small on a large picture,
  /// the room runs on and the clothes run out of view.
  void _paintPortrait(Canvas canvas, Rect shown) {
    final backdropColor = this.backdropColor;
    final skin = _skinOf(undertone);
    final garment = Paint()..color = const Color(0xFFCDB8AA);
    canvas
      ..drawRect(
        _backdrop.expandToInclude(shown),
        backdropColor != null
            ? (Paint()..color = backdropColor)
            : (Paint()
              ..shader = _ellipticalGradient(
                center: const Offset(195, 210),
                radiusX: 385,
                radiusY: 350,
                colors: const [Color(0xFFEFE6DF), Color(0xFFD6C7BD)],
              )),
      )
      ..drawPath(_backHair, Paint()..color = _hairColor)
      ..drawPath(_garment, garment)
      ..drawPath(_garmentRunOn(shown), garment)
      ..drawPath(
        _neck,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 356),
            const Offset(0, 455.5),
            skin.neck,
            const [0, 0.4],
          ),
      );

    final face = _facePath;
    final earOffset = _earOffsetFor(faceShape);
    final skinPaint = Paint()
      ..shader = _ellipticalGradient(
        center: const Offset(195, 231.6),
        radiusX: 122.9,
        radiusY: 176.1,
        colors: skin.face,
        stops: const [0, 0.68, 1],
      );
    // The hoops hang from the lobes, behind the ears; the studs that hold
    // them are on the lobes, in front.
    final metals = _earringMetals;
    if (metals != null) _paintHoops(canvas, metals, earOffset);
    final ear = Paint()..color = skin.ear;
    canvas
      ..drawOval(_oval(195 - earOffset, 258, 11, 23), ear)
      ..drawOval(_oval(195 + earOffset, 258, 11, 23), ear);
    if (metals != null) _paintStuds(canvas, metals, earOffset);
    canvas.drawPath(face, skinPaint);
    // Under the hair, so the shade at a hairline runs under the fringe.
    if (faceGuide) _paintFaceGuide(canvas, face);
    final shape = faceShape;
    final hair = Paint()..color = _hairColor;
    if (shape == null) {
      canvas.drawPath(_fringe, hair);
    } else {
      // The fringe widens with a wider face. A wide forehead would still
      // show at its top corners, past the fringe's edge: there the hair
      // runs over the face, its edge included.
      final widen = _scaleXAbout(
        195,
        math.max(
          1,
          FaceOutline.halfWidth(shape, 180) /
              FaceOutline.halfWidth(FaceShape.oval, 180),
        ),
      );
      // The hair over the face reaches a little under the fringe, so no
      // seam shows where the two meet.
      canvas
        ..save()
        ..clipPath(_aboveFringe.transform(widen).shift(const Offset(0, 3)))
        ..drawPath(face, hair)
        ..drawPath(face, _stroke(_hairColor, 2))
        ..restore()
        ..drawPath(_fringe.transform(widen), hair);
    }

    // Cheeks and lids, each layer on both sides of the face, before the
    // brows and eyes so those stay crisp on top. Kept inside the face, so
    // bronzer on the outer cheek does not spill onto the ears and hair.
    canvas
      ..save()
      ..clipPath(face);
    _paintPair(canvas, const Color(0xFFB07A5F), makeup.bronzer, 122, 280, 22, 30);
    _paintPair(canvas, const Color(0xFFE59C8B), makeup.blush, 140, 298, 28, 15);
    _paintPair(canvas, _white, makeup.highlight, 150, 276, 15, 6);
    _paintSkinType(canvas);
    _paintPair(canvas, makeup.smokeOuter, 1, 150, 230, 34, 20);
    _paintPair(canvas, makeup.smokeInner, 1, 155, 234, 30, 16);
    _paintPair(canvas, makeup.lidWash, 1, 155, 232, 25, 11);
    _paintPair(canvas, makeup.lowerSmudge, 1, 156, 251, 22, 4.5);
    _paintZoneTints(canvas);
    canvas.restore();

    final brow = _stroke(
      const Color(0xFF5B4038),
      makeup.browWidth,
      cap: StrokeCap.round,
    );
    canvas
      ..drawPath(_browLeft, brow)
      ..drawPath(_browRight, brow);

    final eyeShape = this.eyeShape;
    if (eyeShape == null) {
      _paintEye(
        canvas,
        _eyeLeft,
        iris: const Offset(156, 239),
        lash: _lashLeft,
        crease: _creaseLeft,
        mirrored: false,
      );
      _paintEye(
        canvas,
        _eyeRight,
        iris: const Offset(234, 239),
        lash: _lashRight,
        crease: _creaseRight,
        mirrored: true,
      );
    } else {
      for (final left in const [true, false]) {
        _paintShapedEye(canvas, _ShapedEye(eyeShape, left: left), skinPaint);
      }
    }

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
      ..drawPath(_upperLip, Paint()..color = makeup.upperLip)
      ..drawPath(_lowerLip, Paint()..color = makeup.lowerLip);
    if (makeup.lipShine > 0) {
      canvas.drawPath(
        _lipShine,
        _stroke(
          _white.withValues(alpha: makeup.lipShine),
          2,
          cap: StrokeCap.round,
        ),
      );
    }
    _paintZoneEdges(canvas, face);
  }

  /// The face guide's three layers, each blurred as if blended, kept inside
  /// the face.
  void _paintFaceGuide(Canvas canvas, Path face) {
    final shape = faceShape ?? FaceShape.oval;
    canvas
      ..save()
      ..clipPath(face);
    for (final (layer, color, blur) in _faceGuideLayers) {
      canvas.drawPath(
        shape.layerArea(layer),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }
    canvas.restore();
  }

  /// The gold and silver of the left and right hoops; null without
  /// earrings.
  (List<Color>, List<Color>)? get _earringMetals {
    if (!earrings) return null;
    return switch (undertone) {
      null => null,
      Undertone.warm => (_gold, _gold),
      Undertone.cool => (_silver, _silver),
      Undertone.neutral => (_gold, _silver),
    };
  }

  void _paintHoops(
    Canvas canvas,
    (List<Color>, List<Color>) metals,
    double earOffset,
  ) {
    final (left, right) = metals;
    for (final (x, metal) in [
      (195 - earOffset, left),
      (195 + earOffset, right),
    ]) {
      final centre = Offset(x, 290);
      final box = Rect.fromCircle(center: centre, radius: 10.6);
      canvas.drawCircle(
        centre,
        9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..shader = ui.Gradient.linear(
            box.topLeft,
            box.bottomRight,
            metal,
            const [0, 0.5, 1],
          ),
      );
    }
  }

  void _paintStuds(
    Canvas canvas,
    (List<Color>, List<Color>) metals,
    double earOffset,
  ) {
    final (left, right) = metals;
    for (final (x, metal) in [
      (195 - earOffset, left),
      (195 + earOffset, right),
    ]) {
      final centre = Offset(x, 279.5);
      final box = Rect.fromCircle(center: centre, radius: 2.4);
      canvas.drawCircle(
        centre,
        2.4,
        Paint()
          ..shader = ui.Gradient.linear(
            box.topLeft,
            box.bottomRight,
            metal,
            const [0, 0.5, 1],
          ),
      );
    }
  }

  /// The shine of an oily or combination skin, soft white over the T-zone
  /// (and the cheeks), or the fine flakes of a dry one. Drawn inside the
  /// face.
  void _paintSkinType(Canvas canvas) {
    switch (skinType) {
      case null || SkinType.normal:
        return;
      case SkinType.dry:
        final flake = _stroke(
          const Color(0xFFA8735F).withValues(alpha: 0.38),
          1.2,
          cap: StrokeCap.round,
        );
        for (final (from, to) in _flakes) {
          canvas.drawLine(from, to, flake);
        }
      case SkinType.oily || SkinType.combination:
        final shine = Paint()
          ..color = _white.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
        canvas
          ..drawOval(_oval(195, 172, 24, 8), shine)
          ..drawOval(_oval(195, 288, 5, 19), shine)
          ..drawOval(_oval(196, 307, 7, 4.5), shine)
          ..drawOval(_oval(195, 385, 11, 5), shine);
        if (skinType == SkinType.oily) {
          canvas
            ..drawPath(_ellipse(141, 286, 17, 9, degrees: -14), shine)
            ..drawPath(_ellipse(249, 286, 17, 9, degrees: 14), shine);
        }
    }
  }

  /// An eye of [eyeShape], as the eye close-up draws it, made small: the
  /// white, the iris, the lash line, and the crease or the fold of skin
  /// over a hooded lid. [skin] paints the fold, so it matches the face.
  void _paintShapedEye(Canvas canvas, _ShapedEye eye, Paint skin) {
    const liner = Color(0xFF2C201D);
    final outline = eye.outline;
    final iris = eye.iris;
    final r = eye.irisRadius;
    canvas
      ..drawPath(outline, Paint()..color = const Color(0xFFFBF6F2))
      ..save()
      ..clipPath(outline)
      ..drawCircle(iris, r, Paint()..color = const Color(0xFF6E4B3B))
      ..drawCircle(iris, r * 0.44, Paint()..color = const Color(0xFF2A1D19))
      // The light catches both eyes on the same side.
      ..drawCircle(
        iris + Offset(r * 0.33, -r * 0.35),
        r * 0.2,
        Paint()..color = _white,
      )
      ..restore()
      ..drawPath(
        eye.lashLine,
        _stroke(liner, makeup.lashWidth, cap: StrokeCap.round),
      );

    // A wing starts at the outer corner, as on the drawing's own eyes;
    // given for the left eye.
    final wing = switch (makeup.wing) {
      EyelinerWing.none => null,
      EyelinerWing.kitten => (const Offset(-1, -1), const Offset(-10, -6), 2.4),
      EyelinerWing.smudged =>
        (const Offset(-1, -1), const Offset(-11, -5), 3.0),
      EyelinerWing.cat => (const Offset(1, -1), const Offset(-11, -8), 2.6),
    };
    if (wing != null) {
      final (start, end, width) = wing;
      final corner = eye.outerCorner;
      Offset side(Offset offset) =>
          corner + (eye.left ? offset : Offset(-offset.dx, offset.dy));
      canvas.drawLine(
        side(start),
        side(end),
        _stroke(liner, width, cap: StrokeCap.round),
      );
    }

    final fold = eye.fold;
    if (fold != null) {
      canvas
        ..drawPath(eye.hood, skin)
        ..drawPath(
          fold,
          _stroke(const Color(0xFFB9846F).withValues(alpha: 0.85), 1.4),
        );
    } else if (makeup.crease) {
      final crease = eye.crease;
      if (crease != null) {
        canvas.drawPath(
          crease,
          _stroke(const Color(0xFFC99A85).withValues(alpha: 0.7), 1.3),
        );
      }
    }
  }

  /// The tint of each zone; drawn inside the face, before the brows, eyes
  /// and lips, so those stay crisp on top.
  void _paintZoneTints(Canvas canvas) {
    if (zones.isEmpty) return;
    final (still, low, high) = switch (zoneStyle) {
      FaceZoneStyle.chart => (0.22, 0.18, 0.34),
      FaceZoneStyle.guide => (0.34, 0.26, 0.44),
    };
    final pulse = zonePulse;
    final opacity = pulse == null ? still : low + (high - low) * pulse.value;
    final tint = Paint()
      ..color = GlowColors.primary.withValues(alpha: opacity);
    for (final zone in zones.toSet()) {
      canvas.drawPath(_zonePaths[zone]!, tint);
    }
  }

  /// The dashed edge of each zone, over everything, kept inside the face;
  /// as guides, also the jaw line and face points they follow.
  void _paintZoneEdges(Canvas canvas, Path face) {
    if (zones.isEmpty) return;
    final guide = zoneStyle == FaceZoneStyle.guide;
    canvas
      ..save()
      ..clipPath(face);
    if (guide) {
      final halo = _stroke(_white.withValues(alpha: 0.8), 4);
      for (final zone in zones.toSet()) {
        canvas.drawPath(_zonePaths[zone]!, halo);
      }
    }
    final edges = guide ? _guideEdges : _chartEdges;
    final dash = _stroke(GlowColors.primary, guide ? 1.8 : 1.4);
    for (final zone in zones.toSet()) {
      canvas.drawPath(edges[zone]!, dash);
    }
    canvas.restore();

    if (!guide) return;
    canvas.drawPath(_jawLine, _stroke(_white.withValues(alpha: 0.42), 1.1));
    final point = Paint()..color = _white;
    for (final landmark in _landmarks) {
      canvas.drawCircle(landmark, 2.2, point);
    }
  }

  /// An ellipse centred on ([cx], [cy]) on the left of the face and its
  /// mirror image on the right.
  void _paintPair(
    Canvas canvas,
    Color? color,
    double opacity,
    double cx,
    double cy,
    double rx,
    double ry,
  ) {
    if (color == null || opacity <= 0) return;
    final paint = Paint()..color = color.withValues(alpha: color.a * opacity);
    canvas
      ..drawOval(_oval(cx, cy, rx, ry), paint)
      ..drawOval(_oval(_mirrorX - cx, cy, rx, ry), paint);
  }

  void _paintEye(
    Canvas canvas,
    Path eye, {
    required Offset iris,
    required Path lash,
    required Path crease,
    required bool mirrored,
  }) {
    const liner = Color(0xFF2C201D);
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
        _stroke(liner, makeup.lashWidth, cap: StrokeCap.round),
      );

    // Wings are given for the left eye; the right one is its mirror image.
    final wing = switch (makeup.wing) {
      EyelinerWing.none => null,
      EyelinerWing.kitten => (const Offset(131, 240), const Offset(122, 235), 2.4),
      EyelinerWing.smudged => (const Offset(131, 240), const Offset(121, 236), 3.0),
      EyelinerWing.cat => (const Offset(133, 240), const Offset(121, 233), 2.6),
    };
    if (wing != null) {
      final (start, end, width) = wing;
      Offset side(Offset point) =>
          mirrored ? Offset(_mirrorX - point.dx, point.dy) : point;
      canvas.drawLine(
        side(start),
        side(end),
        _stroke(liner, width, cap: StrokeCap.round),
      );
    }

    if (makeup.crease) {
      canvas.drawPath(
        crease,
        _stroke(const Color(0xFFC99A85).withValues(alpha: 0.7), 1.3),
      );
    }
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

    if (!showScanFrame) return;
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
      oldDelegate.showScan != showScan ||
      oldDelegate.showScanFrame != showScanFrame ||
      oldDelegate.viewport != viewport ||
      oldDelegate.makeup != makeup ||
      oldDelegate.backdropColor != backdropColor ||
      !listEquals(oldDelegate.zones, zones) ||
      oldDelegate.zoneStyle != zoneStyle ||
      oldDelegate.zonePulse != zonePulse ||
      oldDelegate.faceShape != faceShape ||
      oldDelegate.eyeShape != eyeShape ||
      oldDelegate.skinType != skinType ||
      oldDelegate.undertone != undertone ||
      oldDelegate.earrings != earrings ||
      oldDelegate.faceGuide != faceGuide;
}

/// How far each ear is from the middle of a face of [shape]: just inside
/// its edge.
double _earOffsetFor(FaceShape? shape) =>
    shape == null ? 98 : FaceOutline.halfWidth(shape, 258) - 1;

/// An eye of a shape from the eye close-up ([EyeShapeLines]) placed on the
/// drawing: its inner corner by the drawing's own, its size matched to
/// theirs. The close-up draws the right eye of the picture, inner corner on
/// the left; the left eye is its mirror image.
class _ShapedEye {
  _ShapedEye(EyeShape shape, {required this.left})
      : _lines = EyeShapeLines.of(shape);

  final EyeShapeLines _lines;

  /// The eye on the left of the drawing.
  final bool left;

  // The close-up's eye is about 144 wide and 42 high; the drawing's own is
  // 46 by 20.
  static const _scaleX = 46 / 144;
  static const _scaleY = 0.46;

  Offset _place(Offset point) {
    final x = 212 + (point.dx - 48) * _scaleX;
    final y = 241 + (point.dy - 86) * _scaleY;
    return Offset(left ? _mirrorX - x : x, y);
  }

  (Offset, Offset, Offset, Offset) _placeCubic(
    (Offset, Offset, Offset, Offset) cubic,
  ) {
    final (a, b, c, d) = cubic;
    return (_place(a), _place(b), _place(c), _place(d));
  }

  Path get outline => _lines.outline.transform(_matrix);

  Float64List get _matrix {
    final origin = _place(Offset.zero);
    final sx = left ? -_scaleX : _scaleX;
    return Float64List.fromList([
      sx, 0, 0, 0, //
      0, _scaleY, 0, 0, //
      0, 0, 1, 0, //
      origin.dx, origin.dy, 0, 1,
    ]);
  }

  Offset get iris => _place(_lines.iris);

  /// The close-up's iris is 24 across where the drawing's is 8.6.
  double get irisRadius => _lines.irisRadius * 8.6 / 24;

  Offset get outerCorner => _place(_lines.upperLid.$4);

  /// The upper lid drawn a little past both corners and a little higher,
  /// as the drawing's own lash line runs: 3 past each corner and 2.5
  /// higher in the middle, in the drawing's units.
  Path get lashLine {
    final (a, b, c, d) = _lines.upperLid;
    const lift = Offset(0, -5.4);
    return _cubic(
      _placeCubic((
        a + const Offset(-9.4, -2.2),
        b + lift,
        c + lift,
        d + const Offset(9.4, 2.2),
      )),
    );
  }

  Path? get crease {
    final crease = _lines.crease;
    return crease == null ? null : _cubic(_placeCubic(crease));
  }

  Path? get fold {
    final fold = _lines.fold;
    return fold == null ? null : _cubic(_placeCubic(fold));
  }

  /// The skin above a hooded lid's fold.
  Path get hood {
    final (a, b, c, d) = _placeCubic(_lines.fold!);
    const up = Offset(0, -7);
    const upMore = Offset(0, -9);
    return Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(b.dx, b.dy, c.dx, c.dy, d.dx, d.dy)
      ..lineTo((d + up).dx, (d + up).dy)
      ..cubicTo(
        (c + upMore).dx,
        (c + upMore).dy,
        (b + upMore).dx,
        (b + upMore).dy,
        (a + up).dx,
        (a + up).dy,
      )
      ..close();
  }

  static Path _cubic((Offset, Offset, Offset, Offset) cubic) {
    final (a, b, c, d) = cubic;
    return Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(b.dx, b.dy, c.dx, c.dy, d.dx, d.dy);
  }
}

/// The colours of the skin: the face from its middle to its edge, the neck
/// from under the chin down, and the ears.
typedef _Skin = ({List<Color> face, List<Color> neck, Color ear});

_Skin _skinOf(Undertone? undertone) => switch (undertone) {
      Undertone.warm => _warmSkin,
      Undertone.cool => _coolSkin,
      null || Undertone.neutral => _baseSkin,
    };

const _baseSkin = (
  face: [Color(0xFFF4D9C7), Color(0xFFEBC5AE), Color(0xFFDDB298)],
  neck: [Color(0xFFCF9F86), Color(0xFFE4BBA3)],
  ear: Color(0xFFE0B49B),
);
const _warmSkin = (
  face: [Color(0xFFF6D9BC), Color(0xFFEDC39E), Color(0xFFDEAD84)],
  neck: [Color(0xFFCD9A76), Color(0xFFE2B693)],
  ear: Color(0xFFE2B08C),
);
const _coolSkin = (
  face: [Color(0xFFF5D8D1), Color(0xFFEAC2BB), Color(0xFFD9AAA4)],
  neck: [Color(0xFFCA9992), Color(0xFFDFB5AF)],
  ear: Color(0xFFDEB0A9),
);

const _gold = [Color(0xFFF0D98E), Color(0xFFC99A36), Color(0xFF9E7425)];
const _silver = [Color(0xFFF4F6F8), Color(0xFFAEB6C0), Color(0xFF7E8894)];

/// The flakes on a dry skin: on both cheeks and the forehead.
const _flakes = [
  (Offset(126, 284), Offset(138, 290)),
  (Offset(138, 304), Offset(152, 300)),
  (Offset(244, 282), Offset(232, 288)),
  (Offset(250, 302), Offset(236, 298)),
  (Offset(176, 170), Offset(190, 174)),
  (Offset(200, 160), Offset(214, 156)),
];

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

/// The face guide's layers as the canvas draws them: colour, opacity, and
/// how far each is blended, in the drawing's units.
const _faceGuideLayers = [
  (FaceLayer.contour, Color(0x668E5B43), 5.0),
  (FaceLayer.blush, Color(0x8CE07A65), 6.0),
  (FaceLayer.highlight, Color(0xD9FFF8EA), 3.0),
];
const _hairColor = Color(0xFF3E2C26);

/// The face is symmetric about x = 195, so the mirror image of a point at x
/// is at 390 - x.
const _mirrorX = 390.0;
const _backdrop = Rect.fromLTWH(-80, 0, 550, 500);

final _backHair = svgPath(
  'M195 80C120 80 70 140 72 232C74 322 70 400 58 480L332 480'
  'C320 400 316 322 318 232C320 140 270 80 195 80Z',
);
final _garment = svgPath(
  'M-80 500L-80 456C10 430 110 426 160 442L230 442'
  'C280 426 380 430 470 456L470 500Z',
);
/// The clothes past the drawing's edges, for a view [shown] that runs past
/// them: the shoulders fall on as they leave the drawing and the body runs
/// down out of view. It overlaps [_garment] a little, so no seam shows
/// where the two meet.
Path _garmentRunOn(Rect shown) {
  final left = math.min(shown.left, _backdrop.left);
  final right = math.max(shown.right, _backdrop.right);
  final bottom = math.max(shown.bottom, _backdrop.bottom);
  if (left == _backdrop.left &&
      right == _backdrop.right &&
      bottom == _backdrop.bottom) {
    return Path();
  }
  // Each shoulder leaves the drawing 456 down, falling 26 for every 90 out.
  double shoulder(double out) => math.min(bottom, 456 + out * 26 / 90);
  return Path()
    ..addPolygon([
      Offset(_backdrop.left + 10, shoulder(-10)),
      Offset(left, shoulder(_backdrop.left - left)),
      Offset(left, bottom),
      Offset(right, bottom),
      Offset(right, shoulder(right - _backdrop.right)),
      Offset(_backdrop.right - 10, shoulder(-10)),
      Offset(_backdrop.right - 10, 480),
      Offset(_backdrop.left + 10, 480),
    ], true);
}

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
/// Everything above the fringe's top edge and above its two ends.
final _aboveFringe = svgPath(
  'M-200 -200L-200 196L98 196C106 128 146 96 195 96'
  'C244 96 284 128 292 196L590 196L590 -200Z',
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

/// The outline of each face zone, in the drawing's units, as the design
/// canvas marks them.
final _zonePaths = {for (final zone in ZoneId.values) zone: _zonePath(zone)};

/// [_zonePaths] cut into dashes for the face chart.
final _chartEdges = {
  for (final MapEntry(:key, :value) in _zonePaths.entries)
    key: dashedPath(value, dash: 3.5, gap: 3),
};

/// [_zonePaths] cut into dashes for the camera guides.
final _guideEdges = {
  for (final MapEntry(:key, :value) in _zonePaths.entries)
    key: dashedPath(value, dash: 4, gap: 3),
};

/// Left and right are the drawing's; a zone on the right is the mirror
/// image of the one on the left.
Path _zonePath(ZoneId zone) => switch (zone) {
      ZoneId.wholeFace => _face.transform(_scaleAbout(195, 262, 0.93)),
      ZoneId.underEyeLeft => _underEye,
      ZoneId.underEyeRight => _mirrored(_underEye),
      ZoneId.templeLeft => _ellipse(110, 214, 11, 22),
      ZoneId.templeRight => _mirrored(_ellipse(110, 214, 11, 22)),
      ZoneId.jawLeft => _ellipse(136, 352, 24, 8, degrees: 55),
      ZoneId.jawRight => _mirrored(_ellipse(136, 352, 24, 8, degrees: 55)),
      ZoneId.noseSideLeft => _ellipse(182, 276, 4.5, 20),
      ZoneId.noseSideRight => _mirrored(_ellipse(182, 276, 4.5, 20)),
      ZoneId.noseBridge => _ellipse(195, 272, 4.5, 26),
      ZoneId.cheekLeft => _ellipse(140, 298, 28, 15),
      ZoneId.cheekRight => _mirrored(_ellipse(140, 298, 28, 15)),
      ZoneId.cheekboneLeft => _ellipse(128, 278, 22, 6.5, degrees: 20),
      ZoneId.cheekboneRight =>
        _mirrored(_ellipse(128, 278, 22, 6.5, degrees: 20)),
      ZoneId.cupidsBow => _ellipse(195, 336, 12, 4),
      ZoneId.chin => _ellipse(195, 388, 16, 9),
      ZoneId.eyelidLeft => _ellipse(155, 229, 21, 8),
      ZoneId.eyelidRight => _mirrored(_ellipse(155, 229, 21, 8)),
      ZoneId.lashLineLeft => _lashLineZone,
      ZoneId.lashLineRight => _mirrored(_lashLineZone),
      ZoneId.browLeft => _browZone,
      ZoneId.browRight => _mirrored(_browZone),
      ZoneId.lips => _lipsZone,
    };

/// The concealer triangle under the eye, its tip on the cheek.
final _underEye = Path()
  ..moveTo(137, 251)
  ..lineTo(177, 246)
  ..lineTo(160, 288)
  ..close();

/// A band along the upper lashes, with the flick of a wing.
final _lashLineZone = svgPath(
  'M118 233L128 238C139 219 168 214 184 232'
  'L180 239C166 227 142 230 131 245Z',
);

final _browZone = svgPath(
  'M121 215C139 195 168 191 186 201L185 209C166 203 143 206 128 219Z',
);

final _lipsZone = svgPath(
  'M158 351C171 337 186 333 195 339C204 333 219 337 232 351'
  'C215 377 175 377 158 351Z',
);

/// An ellipse centred on ([cx], [cy]), turned clockwise by [degrees].
Path _ellipse(double cx, double cy, double rx, double ry, {double degrees = 0}) {
  final path = Path()..addOval(_oval(cx, cy, rx, ry));
  if (degrees == 0) return path;
  final angle = degrees * math.pi / 180;
  final cos = math.cos(angle);
  final sin = math.sin(angle);
  return path.transform(Float64List.fromList([
    cos, sin, 0, 0, //
    -sin, cos, 0, 0, //
    0, 0, 1, 0, //
    cx - cos * cx + sin * cy, cy - sin * cx - cos * cy, 0, 1,
  ]));
}

/// [path] reflected across the middle of the face.
Path _mirrored(Path path) => path.transform(Float64List.fromList([
      -1, 0, 0, 0, //
      0, 1, 0, 0, //
      0, 0, 1, 0, //
      _mirrorX, 0, 0, 1,
    ]));

/// Scales the width by [factor] about the line x = [cx].
Float64List _scaleXAbout(double cx, double factor) => Float64List.fromList([
      factor, 0, 0, 0, //
      0, 1, 0, 0, //
      0, 0, 1, 0, //
      cx * (1 - factor), 0, 0, 1,
    ]);

/// Scales by [factor] about ([cx], [cy]).
Float64List _scaleAbout(double cx, double cy, double factor) =>
    Float64List.fromList([
      factor, 0, 0, 0, //
      0, factor, 0, 0, //
      0, 0, 1, 0, //
      cx * (1 - factor), cy * (1 - factor), 0, 1,
    ]);
