import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:mediapipe_face_mesh/mediapipe_face_mesh.dart';
import 'package:permission_handler/permission_handler.dart';

import 'guide_painter.dart';

/// Phase 1 screen: live camera preview with the makeup guide painted on top.
///
/// The camera feed, the rotation and the mirroring are handled here so the
/// overlay and the preview always agree. That agreement is the whole point:
/// if they disagree, the guide drifts off the face.
class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  FaceMeshInferencePipeline? _pipeline;

  List<Offset>? _landmarks;
  Size _frameSize = Size.zero;

  bool _busy = false;
  bool _showBlush = false;
  bool _showMesh = false;
  String _status = 'Starting...';

  bool get _isFront =>
      _controller?.description.lensDirection == CameraLensDirection.front;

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

    try {
      final detector = await FaceDetectorProcessor.create();
      final mesh = await FaceMeshProcessor.create();
      _pipeline = FaceMeshInferencePipeline(detector: detector, mesh: mesh);

      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);

      await controller.startImageStream(_onFrame);
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Failed to start: $e');
    }
  }

  void _onFrame(CameraImage image) {
    // Drop frames while the previous one is still being processed, otherwise
    // the queue grows and the overlay lags behind the face.
    if (_busy) return;
    final pipeline = _pipeline;
    final controller = _controller;
    if (pipeline == null || controller == null) return;

    _busy = true;
    try {
      final landmarks = _detectLandmarks(image, pipeline, controller);
      if (!mounted) return;
      setState(() {
        _landmarks = landmarks;
        _status = landmarks == null ? 'No face' : 'Face locked';
      });
    } catch (e) {
      if (mounted) setState(() => _status = 'Frame error: $e');
    } finally {
      _busy = false;
    }
  }

  /// Runs the face mesh on one camera frame.
  ///
  /// Returns the landmarks in pixels of the rotated, mirrored frame, which is
  /// the space [GuidePainter] expects.
  List<Offset>? _detectLandmarks(
    CameraImage image,
    FaceMeshInferencePipeline pipeline,
    CameraController controller,
  ) {
    if (image.planes.length < 3) return null;

    final frame = FaceMeshNv21Image.tryFromYuv420Planes(
      width: image.width,
      height: image.height,
      yPlane: _plane(image.planes[0]),
      uPlane: _plane(image.planes[1]),
      vPlane: _plane(image.planes[2]),
    );
    if (frame == null) return null;

    final rotation = controller.description.sensorOrientation;

    final result = pipeline.process(
      frame,
      rotationDegrees: rotation,
      mirrorHorizontal: _isFront,
    );

    final mesh = result.meshResult;
    if (mesh == null) return null;

    // After a 90 or 270 degree rotation the frame's width and height swap.
    final rotated = rotation % 180 == 0;
    _frameSize = rotated
        ? Size(image.width.toDouble(), image.height.toDouble())
        : Size(image.height.toDouble(), image.width.toDouble());

    return mesh.landmarksAsOffsets(
      rotationDegrees: rotation,
      mirrorHorizontal: _isFront,
    );
  }

  FaceMeshImagePlane _plane(Plane plane) => FaceMeshImagePlane(
        bytes: plane.bytes,
        bytesPerRow: plane.bytesPerRow,
        bytesPerPixel: plane.bytesPerPixel,
      );

  @override
  void dispose() {
    _controller?.dispose();
    _pipeline?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return Scaffold(
        backgroundColor: const Color(0xFF17141A),
        body: Center(
          child: Text(
            _status,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
      );
    }

    // previewSize comes in sensor orientation, so width and height are swapped
    // for a portrait preview. The overlay uses the same swapped size, which is
    // what keeps the two aligned.
    final preview = controller.value.previewSize!;
    final previewSize = Size(preview.height, preview.width);

    return Scaffold(
      backgroundColor: const Color(0xFF17141A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewSize.width,
                height: previewSize.height,
                child: CameraPreview(controller),
              ),
            ),
          ),
          CustomPaint(
            painter: GuidePainter(
              landmarks: _landmarks,
              imageSize: _frameSize == Size.zero ? previewSize : _frameSize,
              showBlush: _showBlush,
              showMesh: _showMesh,
            ),
          ),
          Positioned(
            left: 16,
            top: 48,
            child: _pill(_status),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 28,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton(
                  onPressed: () => setState(() => _showBlush = !_showBlush),
                  child: Text(_showBlush ? 'Blush off' : 'Blush on'),
                ),
                const SizedBox(width: 10),
                FilledButton.tonal(
                  onPressed: () => setState(() => _showMesh = !_showMesh),
                  child: Text(_showMesh ? 'Mesh off' : 'Mesh on'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.64),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      );
}
