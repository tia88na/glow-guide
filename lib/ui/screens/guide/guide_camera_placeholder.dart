import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../widgets/dashed_path.dart';
import '../../widgets/mannequin_face.dart';
import '../../widgets/svg_path.dart';
import '../step/step_camera_placeholder.dart';
import 'mirror_guide_view.dart';

/// What the mirror of the brow and lip guides shows until the camera is
/// connected: the drawn face in a dim room, close in on a brow or on the
/// lips, the step's guide lines on it, and a note that it stands in for
/// the camera.
class GuideCameraPlaceholder extends StatelessWidget {
  const GuideCameraPlaceholder({super.key, required this.step});

  final MirrorGuideStep step;

  /// The part of the drawing in the mirror on [step]: a brow and the eye
  /// under it, down to the nose wing, or the lips.
  static Rect viewportFor(MirrorGuideStep step) => switch (step) {
        MirrorGuideStep.leftBrow => const Rect.fromLTWH(40, 146, 240, 240),
        MirrorGuideStep.rightBrow => const Rect.fromLTWH(110, 146, 240, 240),
        _ => const Rect.fromLTWH(130, 286, 130, 130),
      };

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final viewport = viewportFor(step);

    return Stack(
      fit: StackFit.expand,
      children: [
        MannequinFace(
          viewport: viewport,
          backdropColor: const Color(0xFF3A2D2B),
          // "Kamera yerine örnek görüntü. Örnek yüzde sol kaş için üç
          // kılavuz çizgi: …"
          semanticLabel: [s.step.cameraNoteSpoken, step.picture(s)].join('. '),
        ),
        // The edges fall off into shadow, as in a dim room.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [Color(0x00140F10), Color(0x99140F10)],
                stops: [0.6, 1],
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: CustomPaint(
            painter: _GuideLinesPainter(
              step,
              viewport,
              // The app's own font for the numbers, at a fixed size: they
              // are part of the picture.
              Theme.of(context).textTheme.labelMedium!.copyWith(
                    fontSize: 13,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
            ),
          ),
        ),
        // A caption on a picture: it grows with the text size only so far,
        // so it does not cover the lines.
        Align(
          alignment: const Alignment(0, 0.8),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.5,
            child: const CameraStandInNote(),
          ),
        ),
      ],
    );
  }
}

/// The step's guide lines over the drawn face, at the size of the screen:
/// white, on a faint dark line so they read on any skin, numbered in the
/// order they are drawn.
class _GuideLinesPainter extends CustomPainter {
  const _GuideLinesPainter(this.step, this.viewport, this.numberStyle);

  final MirrorGuideStep step;

  /// The part of the drawing in view, as the face under the lines shows it.
  final Rect viewport;

  /// The numbers on the badges.
  final TextStyle numberStyle;

  // Points on the drawn face's left side, in its units.

  static const _noseWing = Offset(179, 316);

  /// The iris's outer edge.
  static const _irisEdge = Offset(147.4, 239);

  /// The eye's outer corner.
  static const _eyeCorner = Offset(132, 241);

  static const _mouthLeft = Offset(164, 351);
  static const _mouthRight = Offset(226, 351);
  static const _peaks = [Offset(186.5, 341.2), Offset(203.5, 341.2)];

  /// The middle of the lower lip's edge.
  static const _lowerMiddle = Offset(195, 365.3);

  static final _upperLip =
      svgPath('M164 351C175 342 186 339 195 345C204 339 215 342 226 351');
  static final _lowerLip = svgPath('M164 351C178 370 212 370 226 351');
  static final _bow = svgPath(
    'M186.5 341.2C189.5 341.6 192.6 343.2 195 345'
    'C197.4 343.2 200.5 341.6 203.5 341.2',
  );

  static const _shade = Color(0x4D2C201D);

  /// The point at height [y] on the line from the nose wing through
  /// [through]: where a brow line ends.
  static Offset _toward(Offset through, double y) {
    final t = (_noseWing.dy - y) / (_noseWing.dy - through.dy);
    return Offset(_noseWing.dx + (through.dx - _noseWing.dx) * t, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // As the face under the lines: the viewport scaled to cover.
    final scale = math.max(
      size.width / viewport.width,
      size.height / viewport.height,
    );
    final dx = size.width / 2 - viewport.center.dx * scale;
    final dy = size.height / 2 - viewport.center.dy * scale;
    Offset at(Offset point) =>
        Offset(dx + point.dx * scale, dy + point.dy * scale);
    final toScreen = Float64List.fromList([
      scale, 0, 0, 0, //
      0, scale, 0, 0,
      0, 0, 1, 0,
      dx, dy, 0, 1,
    ]);

    switch (step) {
      case MirrorGuideStep.leftBrow:
        _paintBrow(canvas, at, left: true);
      case MirrorGuideStep.rightBrow:
        _paintBrow(canvas, at, left: false);
      case MirrorGuideStep.lipBow:
      case MirrorGuideStep.lipCorners:
      case MirrorGuideStep.lowerLip:
        _paintLips(canvas, at, toScreen);
    }
  }

  /// Three dashed lines from the nose wing: up past the inner corner of
  /// the eye (1, where the brow starts), through the iris's outer edge (2,
  /// where it arches) and through the eye's outer corner (3, where it ends).
  void _paintBrow(
    Canvas canvas,
    Offset Function(Offset) at, {
    required bool left,
  }) {
    // The drawing's right brow is the left one mirrored.
    Offset side(Offset point) =>
        left ? point : Offset(390 - point.dx, point.dy);
    final ends = [
      Offset(_noseWing.dx, 192),
      _toward(_irisEdge, 190),
      _toward(_eyeCorner, 200),
    ];
    final wing = at(side(_noseWing));
    for (final end in ends) {
      final line = Path()
        ..moveTo(wing.dx, wing.dy)
        ..lineTo(at(side(end)).dx, at(side(end)).dy);
      canvas
        ..drawPath(line, _line(_shade, 4))
        ..drawPath(
          dashedPath(line, dash: 6, gap: 5),
          _line(Colors.white, 2),
        );
    }
    final dot = Paint()..color = Colors.white;
    for (final point in [_noseWing, _irisEdge, _eyeCorner]) {
      canvas.drawCircle(at(side(point)), 3.5, dot);
    }
    final badges = [
      ends[0].translate(0, -7),
      ends[1].translate(0, -7),
      ends[2].translate(-5, -6),
    ];
    for (final (index, badge) in badges.indexed) {
      _paintBadge(canvas, at(side(badge)), index + 1);
    }
  }

  /// The lip line a part at a time: the bow (1), then the upper lip from
  /// the corners to it (2), then the lower lip (3). The part to draw is
  /// bold, the parts to come faint, the ones done thin.
  void _paintLips(
    Canvas canvas,
    Offset Function(Offset) at,
    Float64List toScreen,
  ) {
    final upper = _upperLip.transform(toScreen);
    final lower = _lowerLip.transform(toScreen);
    final faint = _line(const Color(0x73FFFFFF), 2);

    void bold(Path path) => canvas
      ..drawPath(path, _line(_shade, 5.5))
      ..drawPath(path, _line(Colors.white, 3.5));

    void mark(Offset point) => canvas
      ..drawCircle(at(point), 5, Paint()..color = Colors.white)
      ..drawCircle(
        at(point),
        5,
        Paint()
          ..color = GlowColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );

    switch (step) {
      case MirrorGuideStep.lipBow:
        canvas
          ..drawPath(dashedPath(upper, dash: 5, gap: 5), faint)
          ..drawPath(dashedPath(lower, dash: 5, gap: 5), faint);
        bold(_bow.transform(toScreen));
        _peaks.forEach(mark);
        _paintBadge(canvas, at(const Offset(195, 328)), 1);
      case MirrorGuideStep.lipCorners:
        canvas.drawPath(dashedPath(lower, dash: 5, gap: 5), faint);
        bold(upper);
        mark(_mouthLeft);
        mark(_mouthRight);
        _paintBadge(canvas, at(const Offset(174, 331)), 2);
      default:
        canvas.drawPath(upper, _line(const Color(0xB3FFFFFF), 2));
        bold(lower);
        mark(_mouthLeft);
        mark(_lowerMiddle);
        mark(_mouthRight);
        _paintBadge(canvas, at(const Offset(195, 379)), 3);
    }
  }

  static Paint _line(Color colour, double width) => Paint()
    ..color = colour
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// A numbered disc in the accent colour, ringed in white.
  void _paintBadge(Canvas canvas, Offset centre, int number) {
    canvas
      ..drawCircle(centre, 12, Paint()..color = GlowColors.accentDeep)
      ..drawCircle(centre, 12, _line(Colors.white, 2));
    final digit = TextPainter(
      text: TextSpan(text: '$number', style: numberStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    digit.paint(
      canvas,
      centre - Offset(digit.width / 2, digit.height / 2),
    );
    digit.dispose();
  }

  @override
  bool shouldRepaint(_GuideLinesPainter oldDelegate) =>
      oldDelegate.step != step ||
      oldDelegate.viewport != viewport ||
      oldDelegate.numberStyle != numberStyle;
}
