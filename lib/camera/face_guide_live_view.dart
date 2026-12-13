import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../models/look.dart';
import '../ui/data/face_guide.dart';
import '../ui/l10n/glow_strings.dart';
import 'face_camera_view.dart';
import 'face_tracker.dart';
import 'live_face.dart';

/// "Yüzümde dene" in the face guide: the live picture with the face guide's
/// contour, blush and highlight for [shape] laid on the user's own face, in
/// the colours the drawn face uses, and a key naming the three.
class FaceGuideLiveView extends StatelessWidget {
  const FaceGuideLiveView({super.key, required this.shape});

  final FaceShape shape;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        FaceCameraView(
          statusAlignment: const Alignment(0, -0.92),
          overlay: (face) => FaceGuideLivePainter(face: face, shape: shape),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (layer, colour, _) in faceGuideLiveLayers)
                  _LayerKey(name: layer.label(s), colour: colour),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The layers as the drawn face paints them: colour, and how far each is
/// blended, in the drawing's units.
const faceGuideLiveLayers = [
  (FaceLayer.contour, Color(0x998E5B43), 5.0),
  (FaceLayer.blush, Color(0xA6E07A65), 6.0),
  (FaceLayer.highlight, Color(0xE6FFF8EA), 3.0),
];

/// The face guide's areas, drawn in the mannequin's units, carried onto the
/// live face.
///
/// The drawing and the live face are matched at three places: the middle
/// between the outer eye corners (195, 241 in the drawing), the face's
/// width level with the eyes (91 either side), and the chin (161 below the
/// eyes). One linear map through them carries every area across, so it
/// turns, tilts and scales with the face.
class FaceGuideLivePainter extends LiveFacePainter {
  FaceGuideLivePainter({
    required ValueListenable<FaceFrame?> face,
    required this.shape,
  }) : super(face);

  final FaceShape shape;

  static const _eyesX = 195.0;
  static const _eyesY = 241.0;
  static const _halfWidth = 91.0;
  static const _eyesToChin = 161.0;

  @override
  void paintFace(Canvas canvas, LiveFace face) {
    final eyes = (face.p(FaceIndex.leftEyeOuter) +
            face.p(FaceIndex.rightEyeOuter)) /
        2;
    // On screen the person's left is on the left, as in the drawing.
    final across = (face.p(FaceIndex.rightFaceEdge) -
            face.p(FaceIndex.leftFaceEdge)) /
        2;
    final down = face.p(FaceIndex.chin) - eyes;

    final a = across.dx / _halfWidth;
    final b = across.dy / _halfWidth;
    final c = down.dx / _eyesToChin;
    final d = down.dy / _eyesToChin;
    final matrix = Float64List.fromList([
      a, b, 0, 0, //
      c, d, 0, 0,
      0, 0, 1, 0,
      eyes.dx - a * _eyesX - c * _eyesY,
      eyes.dy - b * _eyesX - d * _eyesY,
      0,
      1,
    ]);
    final scale = across.distance / _halfWidth;

    canvas
      ..save()
      ..clipPath(face.outline);
    for (final (layer, colour, blur) in faceGuideLiveLayers) {
      canvas.drawPath(
        shape.layerArea(layer).transform(matrix),
        Paint()
          ..color = colour
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur * scale),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FaceGuideLivePainter oldDelegate) =>
      oldDelegate.face != face || oldDelegate.shape != shape;
}

/// A layer's colour and name in the dark glass pill the UI puts over
/// pictures.
class _LayerKey extends StatelessWidget {
  const _LayerKey({required this.name, required this.colour});

  final String name;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x9E140F10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colour.withValues(alpha: 1),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              name,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
