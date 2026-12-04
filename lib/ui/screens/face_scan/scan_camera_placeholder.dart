import 'package:material_ui/material_ui.dart';

import '../../l10n/glow_strings.dart';
import '../../widgets/mannequin_face.dart';

/// What the face scan shows behind its oval until the camera is connected:
/// the drawn face in a dim room, its face points found, and a note under
/// the oval that it stands in for the camera.
class ScanCameraPlaceholder extends StatelessWidget {
  const ScanCameraPlaceholder({
    super.key,
    required this.oval,
    this.showPoints = true,
    this.dark = false,
  });

  /// Where the scan's oval is, in this widget: the face is sized and placed
  /// to fill it, as a face held at the right distance would.
  final Rect oval;

  /// Draws the face points the scan has found.
  final bool showPoints;

  /// The room is too dark: the face sinks into shadow.
  final bool dark;

  // On the canvas the oval is 352 tall and the face is drawn 1.1607 times
  // its size, its middle (195, 260) 8 below the oval's.
  static const _ovalHeight = 352.0;
  static const _scale = 1.1607;
  static const _faceMiddle = Offset(195, 260);
  static const _drop = 8.0;

  /// The part of the face drawing that puts the face in [oval] once it
  /// covers a box of [size].
  static Rect viewportFor(Size size, Rect oval) {
    final ratio = oval.height / _ovalHeight;
    final scale = _scale * ratio;
    final faceMiddle = oval.center + Offset(0, _drop * ratio);
    final middle = _faceMiddle +
        (size.center(Offset.zero) - faceMiddle) / scale;
    return Rect.fromCenter(
      center: middle,
      width: size.width / scale,
      height: size.height / scale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Stack(
          fit: StackFit.expand,
          children: [
            MannequinFace(
              showScan: showPoints,
              showScanFrame: false,
              viewport: viewportFor(size, oval),
              backdropColor: const Color(0xFF3A2D2B),
              semanticLabel: s.step.cameraNoteSpoken,
            ),
            // The edges fall off into shadow, as in a dim room; darker
            // still when the light is too low to read the face.
            IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: dark
                        ? const [Color(0x80140F10), Color(0xCC140F10)]
                        : const [Color(0x00140F10), Color(0x99140F10)],
                    stops: const [0.6, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: oval.bottom + 8,
              child: const Center(child: _Note()),
            ),
          ],
        );
      },
    );
  }
}

/// "Kamera yerine örnek", in a dark glass pill.
class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      // The note sits in the narrow band between the oval and the sheet.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x9E140F10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x33FFFFFF)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
    );
  }
}
