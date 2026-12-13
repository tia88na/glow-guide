import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:glow_guide/camera/face_analyzer.dart';
import 'package:glow_guide/camera/skin_sample.dart';
import 'package:glow_guide/models/look.dart';

/// The upright picture the points are normalised to, in pixels.
const _picture = Size(480, 640);

/// A face mesh of 478 points as the tracker gives one: every point in the
/// middle of the picture but the landmarks the measures use.
///
/// The face is laid out in pixels round the middle of the picture, mirrored
/// like the preview (the person's right on the right) unless [mirrored] is
/// false. [roll] then turns the whole head that many degrees.
List<Offset> _mesh({
  double length = 300,
  double cheekbones = 220,
  double forehead = 200,
  double jaw = 180,
  double chin = 130,
  double eyeWidth = 50,
  double lidGap = 15,
  double lidToBrow = 25,
  double eyeTilt = 0,
  double noseShift = 0,
  double roll = 0,
  bool mirrored = true,
}) {
  final at = <int, Offset>{
    10: Offset(0, -length / 2),
    152: Offset(0, length / 2),
    1: Offset(noseShift, 0),
  };
  void pair(int right, int left, double width, double y) {
    at[right] = Offset(width / 2, y);
    at[left] = Offset(-width / 2, y);
  }

  pair(234, 454, cheekbones, -10);
  pair(54, 284, forehead, -length * 0.35);
  pair(172, 397, jaw, length * 0.25);
  pair(149, 378, chin, length * 0.4);

  // The inner corners 30 px off the middle, the outer corners [eyeTilt]
  // degrees up from them: screen y grows downward.
  final tilt = eyeTilt * math.pi / 180;
  for (final (side, outer, inner, upperLid, lowerLid, brow) in [
    (1.0, 33, 133, 159, 145, 52),
    (-1.0, 263, 362, 386, 374, 282),
  ]) {
    final innerCorner = Offset(side * 30, -40);
    final outerCorner = innerCorner +
        Offset(side * eyeWidth * math.cos(tilt), -eyeWidth * math.sin(tilt));
    final middle = Offset.lerp(innerCorner, outerCorner, 0.5)!;
    at[inner] = innerCorner;
    at[outer] = outerCorner;
    at[upperLid] = middle.translate(0, -lidGap / 2);
    at[lowerLid] = middle.translate(0, lidGap / 2);
    at[brow] = middle.translate(0, -lidGap / 2 - lidToBrow);
  }

  final turn = roll * math.pi / 180;
  final points = List.filled(478, const Offset(0.5, 0.5));
  at.forEach((landmark, offset) {
    final x = mirrored ? offset.dx : -offset.dx;
    final pixel = _picture.center(Offset.zero) +
        Offset(
          x * math.cos(turn) - offset.dy * math.sin(turn),
          x * math.sin(turn) + offset.dy * math.cos(turn),
        );
    points[landmark] = Offset(
      pixel.dx / _picture.width,
      pixel.dy / _picture.height,
    );
  });
  return points;
}

SkinSample _sample({
  Color cheek = const Color(0xFFE2B89C),
  double brightness = 150,
  double cheekShine = 0,
  double foreheadShine = 0,
}) {
  return SkinSample(
    cheek: cheek,
    forehead: cheek,
    brightness: brightness,
    shine: (4 * cheekShine + foreheadShine) / 5,
    cheekShine: cheekShine,
    foreheadShine: foreheadShine,
  );
}

/// Hue angles 69.7°, 34.5° and 52.8°: well clear of [warmHue] and
/// [coolHue].
const _warmSkin = Color.fromARGB(255, 232, 190, 150);
const _coolSkin = Color.fromARGB(255, 222, 178, 170);
const _neutralSkin = Color.fromARGB(255, 140, 100, 80);

void main() {
  group('measure', () {
    test('measures the face and the eyes in pixels', () {
      final m = measure(_mesh(), _picture)!;
      expect(m.length, closeTo(300, 0.01));
      expect(m.cheekbones, closeTo(220, 0.01));
      expect(m.forehead, closeTo(200, 0.01));
      expect(m.jaw, closeTo(180, 0.01));
      expect(m.chin, closeTo(130, 0.01));
      expect(m.eyeOpening, closeTo(0.3, 0.001));
      expect(m.lidSpace, closeTo(0.5, 0.001));
      expect(m.eyeTilt, closeTo(0, 0.01));
    });

    test('gives the same measures when the picture is not mirrored', () {
      final mirrored = measure(_mesh(eyeTilt: 6), _picture)!;
      final plain = measure(_mesh(eyeTilt: 6, mirrored: false), _picture)!;
      expect(plain.cheekbones, closeTo(mirrored.cheekbones, 0.01));
      expect(plain.eyeTilt, closeTo(mirrored.eyeTilt, 0.01));
      expect(plain.eyeTilt, closeTo(6, 0.01));
    });

    test('gives null for a turned face', () {
      // The nose 20 px off the middle of a face 220 px wide: 9 % off.
      expect(measure(_mesh(noseShift: 20), _picture), isNull);
      expect(measure(_mesh(noseShift: -20), _picture), isNull);
      // 10 px is 4.5 % off: near enough to straight.
      expect(measure(_mesh(noseShift: 10), _picture), isNotNull);
    });

    test('gives null for a tilted head', () {
      expect(measure(_mesh(roll: 10), _picture), isNull);
      expect(measure(_mesh(roll: -10), _picture), isNull);
      expect(measure(_mesh(roll: 5), _picture), isNotNull);
    });

    test('measures the eye tilt against the line between the eyes', () {
      final m = measure(_mesh(eyeTilt: 8, roll: 6), _picture)!;
      expect(m.eyeTilt, closeTo(8, 0.01));
    });

    test('gives null without a whole face mesh', () {
      expect(measure(_mesh().sublist(0, 400), _picture), isNull);
    });
  });

  group('classifyFace', () {
    FaceShape shape({
      double length = 300,
      double cheekbones = 220,
      double forehead = 200,
      double jaw = 180,
      double chin = 130,
    }) {
      final mesh = _mesh(
        length: length,
        cheekbones: cheekbones,
        forehead: forehead,
        jaw: jaw,
        chin: chin,
      );
      return classifyFace(measure(mesh, _picture)!);
    }

    test('a long narrow face is long oval', () {
      expect(shape(length: 360), FaceShape.longOval);
    });

    test('a wide face with a jaw as wide as it is square', () {
      expect(
        shape(length: 250, forehead: 205, jaw: 210, chin: 150),
        FaceShape.square,
      );
    });

    test('a wide face with a soft jaw is round', () {
      expect(shape(length: 250, jaw: 170), FaceShape.round);
    });

    test('wide cheekbones over a narrow forehead, jaw and chin are diamond',
        () {
      expect(
        shape(cheekbones: 230, forehead: 190, jaw: 180, chin: 100),
        FaceShape.diamond,
      );
    });

    test('a wide forehead over a narrow jaw and chin is heart', () {
      expect(shape(forehead: 215, chin: 100), FaceShape.heart);
    });

    test('anything else is oval', () {
      expect(shape(), FaceShape.oval);
    });

    test('the rules are checked in order', () {
      // Both diamond and heart: diamond comes first.
      final both = (cheekbones: 240.0, forehead: 220.0, jaw: 180.0);
      expect(
        shape(
          cheekbones: both.cheekbones,
          forehead: both.forehead,
          jaw: both.jaw,
          chin: 100,
        ),
        FaceShape.diamond,
      );
      // Long, and diamond and heart too: long comes first.
      expect(
        shape(
          length: 400,
          cheekbones: both.cheekbones,
          forehead: both.forehead,
          jaw: both.jaw,
          chin: 100,
        ),
        FaceShape.longOval,
      );
      // Short, but heart: heart comes before square and round.
      expect(
        shape(length: 250, forehead: 215, jaw: 190, chin: 100),
        FaceShape.heart,
      );
    });
  });

  group('classifyEye', () {
    EyeShape shape({
      double lidGap = 15,
      double lidToBrow = 25,
      double eyeTilt = 0,
      double roll = 0,
    }) {
      final mesh = _mesh(
        lidGap: lidGap,
        lidToBrow: lidToBrow,
        eyeTilt: eyeTilt,
        roll: roll,
      );
      return classifyEye(measure(mesh, _picture)!);
    }

    test('an eye with the outer corner 8° up is upturned', () {
      expect(shape(eyeTilt: 8), EyeShape.upturned);
    });

    test('an eye with the outer corner 6° down is downturned', () {
      expect(shape(eyeTilt: -6), EyeShape.downturned);
    });

    test('a wide-open eye is round', () {
      expect(shape(lidGap: 21), EyeShape.round);
    });

    test('an eye with little room under the brow is hooded', () {
      expect(shape(lidToBrow: 14), EyeShape.hooded);
    });

    test('anything else is almond', () {
      expect(shape(), EyeShape.almond);
    });

    test('the rules are checked in order', () {
      // Upturned and round: upturned comes first.
      expect(shape(eyeTilt: 8, lidGap: 21), EyeShape.upturned);
      // Downturned and hooded: downturned comes first.
      expect(shape(eyeTilt: -6, lidToBrow: 14), EyeShape.downturned);
      // Round and hooded: round comes first.
      expect(shape(lidGap: 21, lidToBrow: 10), EyeShape.round);
    });

    test('a tilted head does not tilt the eyes', () {
      expect(shape(roll: 7), EyeShape.almond);
      expect(shape(roll: -7), EyeShape.almond);
    });
  });

  test('FaceMeasures.average averages each measure', () {
    final averaged = FaceMeasures.average([
      measure(_mesh(length: 300, eyeTilt: 2), _picture)!,
      measure(_mesh(length: 320, eyeTilt: 6), _picture)!,
    ]);
    expect(averaged.length, closeTo(310, 0.01));
    expect(averaged.cheekbones, closeTo(220, 0.01));
    expect(averaged.eyeTilt, closeTo(4, 0.01));
  });

  group('colours', () {
    test('toLab puts white at 100 and black at 0, both without colour', () {
      final (l, a, b) = toLab(255, 255, 255);
      expect(l, closeTo(100, 0.05));
      expect(a, closeTo(0, 0.05));
      expect(b, closeTo(0, 0.05));
      expect(toLab(0, 0, 0), (0.0, 0.0, 0.0));
    });

    test('classifyUndertone reads the hue of the cheeks', () {
      List<SkinSample> five(Color cheek) =>
          List.filled(5, _sample(cheek: cheek));
      expect(classifyUndertone(five(_warmSkin)), Undertone.warm);
      expect(classifyUndertone(five(_coolSkin)), Undertone.cool);
      expect(classifyUndertone(five(_neutralSkin)), Undertone.neutral);
    });

    test('classifyUndertone averages the hue over the samples', () {
      // (2 × 69.7° + 3 × 34.5°) / 5 = 48.6°.
      final samples = [
        for (var i = 0; i < 2; i++) _sample(cheek: _warmSkin),
        for (var i = 0; i < 3; i++) _sample(cheek: _coolSkin),
      ];
      expect(classifyUndertone(samples), Undertone.neutral);
    });

    test('classifySkin reads where the skin shines', () {
      SkinType type({double cheeks = 0, double forehead = 0}) => classifySkin([
            _sample(cheekShine: cheeks, foreheadShine: forehead),
          ]);
      expect(type(cheeks: 0.1, forehead: 0.1), SkinType.oily);
      expect(type(forehead: 0.1), SkinType.combination);
      expect(type(cheeks: 0.1), SkinType.normal);
      expect(type(), SkinType.normal);
    });

    test('classifySkin averages the shine over the samples', () {
      // The forehead shines in one sample of five: 0.1 / 5 = 0.02.
      final samples = [
        _sample(foreheadShine: 0.1),
        for (var i = 0; i < 4; i++) _sample(),
      ];
      expect(classifySkin(samples), SkinType.normal);
    });

    test('isLowLight is under a brightness of 60', () {
      expect(isLowLight(_sample(brightness: 59.9)), isTrue);
      expect(isLowLight(_sample(brightness: 60)), isFalse);
    });
  });
}
