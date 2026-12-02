import 'package:face_overlay/face_overlay.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Phase 1 risk test.
///
/// Shows the raw MediaPipe face mesh on the live camera. The only question
/// this screen answers: do the 478 landmarks stay glued to the face when the
/// user moves closer, further away, or turns their head?
///
/// If they do, the guide drawing in `guide_painter.dart` will hold too, because
/// every shape there is derived from these same points.
class LandmarkTestPage extends StatefulWidget {
  const LandmarkTestPage({super.key});

  @override
  State<LandmarkTestPage> createState() => _LandmarkTestPageState();
}

class _LandmarkTestPageState extends State<LandmarkTestPage> {
  FaceOverlayController? _controller;
  String _status = 'Requesting camera permission...';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final granted = await Permission.camera.request();
    if (!granted.isGranted) {
      setState(() => _status = 'Camera permission denied');
      return;
    }

    setState(() => _status = 'Starting camera...');

    try {
      final controller = FaceOverlayController(
        config: const FaceOverlayConfig(
          maxFaces: 1,
          minFaceDetectionConfidence: 0.5,
          minTrackingConfidence: 0.5,
        ),
        overlays: const [],
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);
    } catch (e) {
      setState(() => _status = 'Failed to start: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: const Color(0xFF17141A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (controller == null)
            Center(
              child: Text(
                _status,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            )
          else
            FaceOverlayView(
              controller: controller,
              isFrontCamera: true,
              debugLandmarks: true,
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 36,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.66),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Move closer, further away, tilt your head. '
                  'The dots must stay on the face.',
                  style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
