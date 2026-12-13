import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../ui/screens/guide/mirror_guide_view.dart';
import '../ui/theme/glow_colors.dart';
import '../ui/widgets/dashed_path.dart';
import 'face_camera_view.dart';
import 'face_tracker.dart';
import 'live_face.dart';

/// The brow and lip guides' mirror on the user's own face: the live picture
/// with the step's guide lines placed on the face it finds.
///
/// The guides' `guideCameraView` returns this in place of the drawn
/// stand-in.
class GuideLiveView extends StatelessWidget {
  const GuideLiveView({super.key, required this.step});

  final MirrorGuideStep step;

  @override
  Widget build(BuildContext context) {
    final numberStyle = Theme.of(context).textTheme.labelMedium!.copyWith(
          height: 1,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        );
    return FaceCameraView(
      overlay: (face) => LiveGuidePainter(
        face: face,
        step: step,
        numberStyle: numberStyle,
      ),
    );
  }
}

/// The brow or lip guide lines on the live face, as the drawn stand-in
/// draws them: white lines on a faint dark one so they read on any skin,
/// numbered in the order they are drawn. Sizes follow the drawn face's,
/// scaled from its eye to the live eye.
class LiveGuidePainter extends LiveFacePainter {
  LiveGuidePainter({
    required ValueListenable<FaceFrame?> face,
    required this.step,
    required this.numberStyle,
  }) : super(face);

  final MirrorGuideStep step;
  final TextStyle numberStyle;

  /// One unit of the drawn face, whose eye is 46 units wide.
  late double _unit;

  static const _shade = Color(0x4D2C201D);

  @override
  void paintFace(Canvas canvas, LiveFace face) {
    _unit = face.eyeWidth / 46;
    switch (step) {
      case MirrorGuideStep.leftBrow:
        _paintBrow(canvas, face, left: true);
      case MirrorGuideStep.rightBrow:
        _paintBrow(canvas, face, left: false);
      case MirrorGuideStep.lipBow:
      case MirrorGuideStep.lipCorners:
      case MirrorGuideStep.lowerLip:
        _paintLips(canvas, face);
    }
  }

  /// Three dashed lines from the nose wing: up past the inner corner of the
  /// eye (1, where the brow starts), through the iris's outer edge (2, where
  /// it arches) and through the eye's outer corner (3, where it ends), each
  /// stopping just above the brow.
  void _paintBrow(Canvas canvas, LiveFace face, {required bool left}) {
    final wing =
        face.p(left ? FaceIndex.leftNoseWing : FaceIndex.rightNoseWing);
    final through = [
      face.p(left ? FaceIndex.leftEyeInner : FaceIndex.rightEyeInner),
      face.irisOuterEdge(left: left),
      face.p(left ? FaceIndex.leftEyeOuter : FaceIndex.rightEyeOuter),
    ];

    // How far down the face the line ends: a little above the brow's top.
    final brow =
        face.ps(left ? FaceIndex.leftBrowUpper : FaceIndex.rightBrowUpper);
    double depth(Offset point) =>
        point.dx * face.down.dx + point.dy * face.down.dy;
    final top = brow.map(depth).reduce(math.min) - 0.18 * face.eyeWidth;

    final ends = <Offset>[];
    for (final point in through) {
      final rise = depth(wing) - depth(point);
      final t = rise <= 0 ? 2.0 : (depth(wing) - top) / rise;
      ends.add(wing + (point - wing) * t);
    }

    for (final end in ends) {
      final line = Path()
        ..moveTo(wing.dx, wing.dy)
        ..lineTo(end.dx, end.dy);
      canvas
        ..drawPath(line, _line(_shade, 4))
        ..drawPath(
          dashedPath(line, dash: 6 * _unit, gap: 5 * _unit),
          _line(Colors.white, 2),
        );
    }

    final dot = Paint()..color = Colors.white;
    for (final point in [wing, through[1], through[2]]) {
      canvas.drawCircle(point, 3.5 * _unit, dot);
    }
    for (final (index, end) in ends.indexed) {
      _paintBadge(canvas, end - face.down * (7 * _unit), index + 1);
    }
  }

  /// The lip line a part at a time: the bow (1), then the upper lip from
  /// the corners to it (2), then the lower lip (3). The part to draw is
  /// bold, the parts to come faint, the ones done thin.
  void _paintLips(Canvas canvas, LiveFace face) {
    final upper = LiveFace.polyline(face.ps(FaceIndex.upperLip));
    final lower = LiveFace.polyline(face.ps(FaceIndex.lowerLip));
    final bow = LiveFace.polyline(face.ps(const [
      FaceIndex.bowRight,
      FaceIndex.bowMiddle,
      FaceIndex.bowLeft,
    ]));
    final faint = _line(const Color(0x73FFFFFF), 2);
    final dash = 5 * _unit;

    void bold(Path path) => canvas
      ..drawPath(path, _line(_shade, 5.5))
      ..drawPath(path, _line(Colors.white, 3.5));

    void mark(int index) {
      final point = face.p(index);
      canvas
        ..drawCircle(point, 5 * _unit, Paint()..color = Colors.white)
        ..drawCircle(
          point,
          5 * _unit,
          Paint()
            ..color = GlowColors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5 * _unit,
        );
    }

    final down = face.down;
    final e = face.eyeWidth;

    switch (step) {
      case MirrorGuideStep.lipBow:
        canvas
          ..drawPath(dashedPath(upper, dash: dash, gap: dash), faint)
          ..drawPath(dashedPath(lower, dash: dash, gap: dash), faint);
        bold(bow);
        mark(FaceIndex.bowRight);
        mark(FaceIndex.bowLeft);
        _paintBadge(
          canvas,
          face.p(FaceIndex.bowMiddle) - down * (0.36 * e),
          1,
        );
      case MirrorGuideStep.lipCorners:
        canvas.drawPath(dashedPath(lower, dash: dash, gap: dash), faint);
        bold(upper);
        mark(FaceIndex.mouthRight);
        mark(FaceIndex.mouthLeft);
        _paintBadge(
          canvas,
          LiveFace.lerp(
                face.p(FaceIndex.mouthLeft),
                face.p(FaceIndex.bowLeft),
                0.5,
              ) -
              down * (0.3 * e),
          2,
        );
      case MirrorGuideStep.leftBrow:
      case MirrorGuideStep.rightBrow:
      case MirrorGuideStep.lowerLip:
        canvas.drawPath(upper, _line(const Color(0xB3FFFFFF), 2));
        bold(lower);
        mark(FaceIndex.mouthRight);
        mark(FaceIndex.lowerLipMiddle);
        mark(FaceIndex.mouthLeft);
        _paintBadge(
          canvas,
          face.p(FaceIndex.lowerLipMiddle) + down * (0.3 * e),
          3,
        );
    }
  }

  Paint _line(Color colour, double width) => Paint()
    ..color = colour
    ..style = PaintingStyle.stroke
    ..strokeWidth = width * _unit
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// A numbered disc in the accent colour, ringed in white.
  void _paintBadge(Canvas canvas, Offset centre, int number) {
    final radius = 12 * _unit;
    canvas
      ..drawCircle(centre, radius, Paint()..color = GlowColors.accentDeep)
      ..drawCircle(centre, radius, _line(Colors.white, 2));
    final digit = TextPainter(
      text: TextSpan(
        text: '$number',
        style: numberStyle.copyWith(fontSize: 13 * _unit),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    digit.paint(canvas, centre - Offset(digit.width / 2, digit.height / 2));
    digit.dispose();
  }

  @override
  bool shouldRepaint(LiveGuidePainter oldDelegate) =>
      oldDelegate.face != face ||
      oldDelegate.step != step ||
      oldDelegate.numberStyle != numberStyle;
}
