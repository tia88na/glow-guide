import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:material_ui/material_ui.dart';

import '../models/look.dart';
import '../ui/theme/glow_colors.dart';
import '../ui/widgets/dashed_path.dart';
import 'face_camera_view.dart';
import 'face_tracker.dart';
import 'live_face.dart';

/// The step screen's mirror on the user's own face: the live picture with
/// the step's zones on it, as the drawn face marks them in the guide style.
///
/// The step screen's `stepCameraView` returns this in place of the drawn
/// stand-in.
class StepLiveView extends StatefulWidget {
  const StepLiveView({super.key, required this.step});

  final LookStep step;

  @override
  State<StepLiveView> createState() => _StepLiveViewState();
}

class _StepLiveViewState extends State<StepLiveView>
    with SingleTickerProviderStateMixin {
  /// One way of the breath, as the drawn face's zones breathe.
  static const _breath = Duration(milliseconds: 1300);

  late final _pulse = AnimationController(vsync: this, duration: _breath);
  late final _eased = CurvedAnimation(parent: _pulse, curve: Curves.easeInOut);
  bool _still = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FaceCameraView(
      overlay: (face) => LiveZonePainter(
        face: face,
        zones: widget.step.zones,
        pulse: _still ? null : _eased,
      ),
    );
  }
}

/// A step's zones on the live face: a terracotta tint that breathes, a
/// white halo and a dashed edge, kept inside the face, as the drawn face
/// marks zones in the guide style. Sizes are shares of the eye's width, so
/// the marks keep their weight as the face nears or moves away.
class LiveZonePainter extends LiveFacePainter {
  LiveZonePainter({
    required ValueListenable<FaceFrame?> face,
    required this.zones,
    this.pulse,
  }) : super(
          face,
          repaint: pulse == null ? face : Listenable.merge([face, pulse]),
        );

  final List<ZoneId> zones;

  /// 0 to 1 and back; null keeps the tint still.
  final Animation<double>? pulse;

  /// The drawn face's eye is 46 units wide; its guide strokes are given in
  /// those units, so 1 unit is this share of an eye width here.
  static const _unit = 1 / 46;

  @override
  void paintFace(Canvas canvas, LiveFace face) {
    if (zones.isEmpty) return;
    final unit = face.eyeWidth * _unit;
    final pulse = this.pulse;
    final opacity = pulse == null ? 0.34 : 0.26 + 0.18 * pulse.value;
    final paths = [for (final zone in zones.toSet()) face.zone(zone)];

    canvas
      ..save()
      ..clipPath(face.outline);

    final tint = Paint()..color = GlowColors.primary.withValues(alpha: opacity);
    for (final path in paths) {
      canvas.drawPath(path, tint);
    }

    final halo = _stroke(Colors.white.withValues(alpha: 0.8), 4 * unit);
    final edge = _stroke(GlowColors.primary, 1.8 * unit);
    for (final path in paths) {
      canvas
        ..drawPath(path, halo)
        ..drawPath(dashedPath(path, dash: 4 * unit, gap: 3 * unit), edge);
    }

    canvas.restore();
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(LiveZonePainter oldDelegate) =>
      oldDelegate.face != face ||
      oldDelegate.pulse != pulse ||
      !listEquals(oldDelegate.zones, zones);
}
