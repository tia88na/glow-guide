import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../ui/theme/glow_colors.dart';
import 'face_camera_view.dart';
import 'face_tracker.dart';
import 'live_face.dart';

/// The face scan's picture: the live camera, filling the screen behind the
/// scan's oval, with the face points it finds.
///
/// Give it to `FaceScanScreen` as its `cameraView`; the scan screen draws
/// its own oval, mask and status over it.
class ScanLiveView extends StatelessWidget {
  const ScanLiveView({super.key, this.showPoints = true});

  /// Draws the face points the camera finds.
  final bool showPoints;

  @override
  Widget build(BuildContext context) {
    return FaceCameraView(
      showStatus: false,
      overlay: (face) => FacePointsPainter(face: face, visible: showPoints),
    );
  }
}

/// Every face mesh point as a small dot, sized to the face.
class FacePointsPainter extends LiveFacePainter {
  FacePointsPainter({
    required ValueListenable<FaceFrame?> face,
    this.visible = true,
    this.color = GlowColors.scanGreen,
  }) : super(face);

  final bool visible;
  final Color color;

  @override
  void paintFace(Canvas canvas, LiveFace face) {
    if (!visible) return;
    final radius = face.eyeWidth * 0.028;
    final dot = Paint()..color = color.withValues(alpha: 0.9);
    // The mesh's 468 face points; the iris points crowd the eyes.
    for (var i = 0; i < 468; i++) {
      canvas.drawCircle(face.p(i), radius, dot);
    }
  }

  @override
  bool shouldRepaint(FacePointsPainter oldDelegate) =>
      oldDelegate.face != face ||
      oldDelegate.visible != visible ||
      oldDelegate.color != color;
}
