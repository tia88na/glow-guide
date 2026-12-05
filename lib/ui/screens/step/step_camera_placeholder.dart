import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/look_text.dart';
import '../../l10n/glow_strings.dart';
import '../../widgets/face_zone_chart.dart';
import '../../widgets/mannequin_face.dart';

/// What the step screen's mirror shows while the user applies a step, until
/// the camera is connected: the drawn face in a dim room with the step's
/// zones as guides, and a note that it stands in for the camera.
class StepCameraPlaceholder extends StatelessWidget {
  const StepCameraPlaceholder({super.key, required this.step});

  final LookStep step;

  /// The face chart's framing, a touch higher, as a phone held at eye level
  /// frames a face.
  static const viewport = Rect.fromLTWH(15, 66, 360, 360);

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        FaceZoneChart(
          zones: step.zones,
          style: FaceZoneStyle.guide,
          viewport: viewport,
          backdropColor: const Color(0xFF3A2D2B),
          // "Kamera yerine örnek görüntü. Sürülecek yer: Şakaklar"
          semanticLabel: [
            s.step.cameraNoteSpoken,
            s.step.whereToApply(stepZoneText(s, step)),
          ].join('. '),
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
        const Align(alignment: Alignment(0, 0.8), child: CameraStandInNote()),
      ],
    );
  }
}

/// "Kamera yerine örnek", in a dark glass pill: put near the bottom of a
/// drawn stand-in for the camera, here and in the brow and lip guides.
class CameraStandInNote extends StatelessWidget {
  const CameraStandInNote({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FractionallySizedBox(
        widthFactor: 0.62,
        child: Center(
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x9E140F10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x33FFFFFF)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                GlowStrings.of(context).step.cameraNote,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
