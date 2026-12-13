import 'dart:math' as math;
import 'dart:ui' show Color, Offset, Size;

import '../models/look.dart';
import 'skin_sample.dart';

// What the face scan reads from the face mesh and the skin's colours. Pure
// Dart, with no camera or widget in it, so it can be tested on its own.
//
// The thresholds are starting values: tune them with real faces, and the
// undertone's in daylight, as a phone's white balance moves the colours.

// Frontal frames.

/// How far the nose may sit from the middle between the face's sides, as a
/// share of the face's width, before the head counts as turned.
const maxNoseOffCentre = 0.06;

/// How far the line between the eyes may tilt from level, in degrees,
/// before the head counts as tilted.
const maxHeadTilt = 8.0;

/// Frontal frames averaged before the face and eye shapes are read.
const framesToAverage = 30;

// Face shape, checked in this order.

/// [FaceShape.longOval] when the face is longer than this many times its
/// width at the cheekbones.
const longFaceRatio = 1.55;

/// [FaceShape.diamond] needs cheekbones wider than this many times both the
/// forehead and the jaw, and a narrow chin.
const diamondCheekboneRatio = 1.08;

/// A chin narrower than this share of the cheekbones is narrow, for
/// [FaceShape.diamond] and [FaceShape.heart].
const narrowChinRatio = 0.55;

/// [FaceShape.heart] needs a forehead wider than this many times the jaw,
/// and a narrow chin.
const heartForeheadRatio = 1.10;

/// A face shorter than this many times its width at the cheekbones is
/// [FaceShape.square] or [FaceShape.round].
const shortFaceRatio = 1.25;

/// A short face is [FaceShape.square] when its jaw is wider than this share
/// of the cheekbones, and [FaceShape.round] otherwise.
const squareJawRatio = 0.90;

// Eye shape, checked in this order.

/// [EyeShape.upturned] when the outer corners sit more than this many
/// degrees above the inner ones.
const upturnedTilt = 5.0;

/// [EyeShape.downturned] when the tilt is under this many degrees: the
/// outer corners sit below the inner ones.
const downturnedTilt = -4.0;

/// [EyeShape.round] when the lids are open wider than this share of the
/// eye's width.
const roundEyeOpening = 0.38;

/// [EyeShape.hooded] when the room between the upper lid and the brow is
/// under this share of the eye's width.
const hoodedLidSpace = 0.32;

// Colours.

/// Under this mean luma, 0 to 255, the picture is too dark to read the
/// skin's colours by.
const lowLightBrightness = 60.0;

/// Samples taken in good light before the skin type and the undertone are
/// read.
const colourSamples = 5;

/// [Undertone.warm] when the cheeks' CIELAB hue angle is over this, in
/// degrees.
const warmHue = 60.0;

/// [Undertone.cool] when the hue angle is under this; [Undertone.neutral]
/// between the two.
const coolHue = 45.0;

/// A part of the face shines when more than this share of its pixels does.
const oilyShine = 0.04;

// The face mesh landmarks measured. "Right" and "left" are the person's.

const _noseTip = 1;
const _foreheadTop = 10;
const _chinBottom = 152;
const _rightCheekbone = 234;
const _leftCheekbone = 454;
const _rightForehead = 54;
const _leftForehead = 284;
const _rightJaw = 172;
const _leftJaw = 397;
const _rightChin = 149;
const _leftChin = 378;

const _rightEye = (
  outer: 33,
  inner: 133,
  upperLid: 159,
  lowerLid: 145,
  brow: 52,
);
const _leftEye = (
  outer: 263,
  inner: 362,
  upperLid: 386,
  lowerLid: 374,
  brow: 282,
);

/// One frame's measurements, in pixels, or the average of several.
class FaceMeasures {
  const FaceMeasures({
    required this.length,
    required this.cheekbones,
    required this.forehead,
    required this.jaw,
    required this.chin,
    required this.eyeOpening,
    required this.lidSpace,
    required this.eyeTilt,
  });

  /// From the top of the forehead to the bottom of the chin.
  final double length;

  /// Across the cheekbones.
  final double cheekbones;

  /// Across the forehead.
  final double forehead;

  /// Across the jaw.
  final double jaw;

  /// Across the chin.
  final double chin;

  /// The gap between the lids over the eye's width, both eyes averaged.
  final double eyeOpening;

  /// The room between the upper lid and the brow over the eye's width, both
  /// eyes averaged.
  final double lidSpace;

  /// How far the outer corners sit above the inner ones, in degrees against
  /// the line between the eyes; under 0 when they sit below. Both eyes
  /// averaged.
  final double eyeTilt;

  /// Each measure averaged over [frames], which must not be empty.
  static FaceMeasures average(List<FaceMeasures> frames) {
    double mean(double Function(FaceMeasures frame) of) =>
        _mean([for (final frame in frames) of(frame)]);
    return FaceMeasures(
      length: mean((frame) => frame.length),
      cheekbones: mean((frame) => frame.cheekbones),
      forehead: mean((frame) => frame.forehead),
      jaw: mean((frame) => frame.jaw),
      chin: mean((frame) => frame.chin),
      eyeOpening: mean((frame) => frame.eyeOpening),
      lidSpace: mean((frame) => frame.lidSpace),
      eyeTilt: mean((frame) => frame.eyeTilt),
    );
  }
}

/// [points] measured: the face mesh's landmarks, normalised to an upright
/// picture of [imageSize] pixels.
///
/// Null when the face is not looking straight at the camera: when the nose
/// is off the middle between the face's sides (the head is turned) or the
/// line between the eyes is off level (the head is tilted). Such a frame
/// says nothing true about the face's shape.
///
/// The measures are the same whether the points are mirrored or not.
FaceMeasures? measure(List<Offset> points, Size imageSize) {
  if (points.length < 468 || imageSize.isEmpty) return null;
  Offset px(int i) => Offset(
        points[i].dx * imageSize.width,
        points[i].dy * imageSize.height,
      );
  double span(int a, int b) => (px(a) - px(b)).distance;

  // The view is mirrored, so the face's right side shows on the right and
  // `across` is under 0; the share comes out near half all the same.
  final across = px(_leftCheekbone).dx - px(_rightCheekbone).dx;
  if (across == 0) return null;
  final nose = (px(_noseTip).dx - px(_rightCheekbone).dx) / across;
  if ((nose - 0.5).abs() > maxNoseOffCentre) return null;

  final eyeLine = px(_leftEye.outer) - px(_rightEye.outer);
  if (eyeLine.distance == 0) return null;
  final roll =
      math.atan2(eyeLine.dy.abs(), eyeLine.dx.abs()) * 180 / math.pi;
  if (roll > maxHeadTilt) return null;

  final right = _measureEye(px, _rightEye, outward: -eyeLine);
  final left = _measureEye(px, _leftEye, outward: eyeLine);
  if (right == null || left == null) return null;

  return FaceMeasures(
    length: span(_foreheadTop, _chinBottom),
    cheekbones: span(_rightCheekbone, _leftCheekbone),
    forehead: span(_rightForehead, _leftForehead),
    jaw: span(_rightJaw, _leftJaw),
    chin: span(_rightChin, _leftChin),
    eyeOpening: (right.opening + left.opening) / 2,
    lidSpace: (right.lidSpace + left.lidSpace) / 2,
    eyeTilt: (right.tilt + left.tilt) / 2,
  );
}

/// One eye's opening, lid space and tilt, or null for an eye with no
/// width. [outward] points along the line between the eyes, out past this
/// eye.
({double opening, double lidSpace, double tilt})? _measureEye(
  Offset Function(int landmark) px,
  ({int outer, int inner, int upperLid, int lowerLid, int brow}) eye, {
  required Offset outward,
}) {
  final corners = px(eye.outer) - px(eye.inner);
  final width = corners.distance;
  if (width == 0) return null;

  // Along the line between the eyes, out past this eye, and up the face
  // from it: screen y grows downward, so up is the side under 0.
  final out = outward / outward.distance;
  var up = Offset(out.dy, -out.dx);
  if (up.dy > 0) up = -up;
  final tilt = math.atan2(
        corners.dx * up.dx + corners.dy * up.dy,
        corners.dx * out.dx + corners.dy * out.dy,
      ) *
      180 /
      math.pi;

  return (
    opening: (px(eye.upperLid) - px(eye.lowerLid)).distance / width,
    lidSpace: (px(eye.upperLid) - px(eye.brow)).distance / width,
    tilt: tilt,
  );
}

/// The face shape of [averaged], the rules in order: long, diamond, heart,
/// then square or round for a short face, and oval for the rest.
FaceShape classifyFace(FaceMeasures averaged) {
  final m = averaged;
  final ratio = m.length / m.cheekbones;
  final narrowChin = m.chin < narrowChinRatio * m.cheekbones;
  if (ratio > longFaceRatio) return FaceShape.longOval;
  if (m.cheekbones > diamondCheekboneRatio * m.forehead &&
      m.cheekbones > diamondCheekboneRatio * m.jaw &&
      narrowChin) {
    return FaceShape.diamond;
  }
  if (m.forehead > heartForeheadRatio * m.jaw && narrowChin) {
    return FaceShape.heart;
  }
  if (ratio < shortFaceRatio) {
    return m.jaw / m.cheekbones > squareJawRatio
        ? FaceShape.square
        : FaceShape.round;
  }
  return FaceShape.oval;
}

/// The eye shape of [averaged], the rules in order: upturned, downturned,
/// round, hooded, and almond for the rest.
///
/// Never [EyeShape.monolid]: that needs the lid's crease, which the mesh
/// cannot see, so it is left to the builder.
EyeShape classifyEye(FaceMeasures averaged) {
  final m = averaged;
  if (m.eyeTilt > upturnedTilt) return EyeShape.upturned;
  if (m.eyeTilt < downturnedTilt) return EyeShape.downturned;
  if (m.eyeOpening > roundEyeOpening) return EyeShape.round;
  if (m.lidSpace < hoodedLidSpace) return EyeShape.hooded;
  return EyeShape.almond;
}

/// Whether [sample] is too dark to read the skin's colours by.
bool isLowLight(SkinSample sample) => sample.brightness < lowLightBrightness;

/// sRGB (0..255) → CIELAB (D65).
(double l, double a, double b) toLab(int r8, int g8, int b8) {
  double lin(int c) {
    final x = c / 255;
    return x <= 0.04045
        ? x / 12.92
        : math.pow((x + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = lin(r8), g = lin(g8), b = lin(b8);
  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
  return (116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z)));
}

/// The CIELAB hue angle of [colour], in degrees: for skin, higher the more
/// yellow it is and lower the more pink.
double labHue(Color colour) {
  int channel(double value) => (value * 255).round().clamp(0, 255);
  final (_, a, b) = toLab(
    channel(colour.r),
    channel(colour.g),
    channel(colour.b),
  );
  return math.atan2(b, a) * 180 / math.pi;
}

/// The undertone of the cheeks in [samples], which must not be empty:
/// their hue angle, averaged, against [warmHue] and [coolHue].
Undertone classifyUndertone(List<SkinSample> samples) {
  final hue = _mean([for (final sample in samples) labHue(sample.cheek)]);
  if (hue > warmHue) return Undertone.warm;
  if (hue < coolHue) return Undertone.cool;
  return Undertone.neutral;
}

/// A rough guess at the skin type from how much [samples] shine, which
/// must not be empty: oily when the forehead and the cheeks shine,
/// combination when only the forehead does, normal otherwise. The user can
/// correct it in the builder.
///
/// Never [SkinType.dry]: the camera cannot see it, so that is left to the
/// builder.
SkinType classifySkin(List<SkinSample> samples) {
  final forehead = _mean([for (final sample in samples) sample.foreheadShine]);
  final cheeks = _mean([for (final sample in samples) sample.cheekShine]);
  if (forehead > oilyShine && cheeks > oilyShine) return SkinType.oily;
  if (forehead > oilyShine) return SkinType.combination;
  return SkinType.normal;
}

double _mean(List<double> values) =>
    values.reduce((a, b) => a + b) / values.length;
