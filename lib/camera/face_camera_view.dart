import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../ui/theme/glow_colors.dart';
import 'camera_strings.dart';
import 'face_tracker.dart';
import 'live_face.dart';

/// Builds what is drawn over the live picture from the face notifier.
typedef FaceOverlayBuilder = CustomPainter Function(
  ValueListenable<FaceFrame?> face,
);

/// The front camera's live picture, filling its box, with [overlay] drawn
/// over it on the face.
///
/// The picture and the overlay are laid out in one box the camera's shape
/// and scaled together to cover this widget, so whatever crops or scales
/// the picture crops and scales the overlay the same way and they cannot
/// drift apart. That is the face mesh package's own way of drawing on the
/// camera.
class FaceCameraView extends StatefulWidget {
  const FaceCameraView({
    super.key,
    required this.overlay,
    this.showStatus = true,
    this.statusAlignment = const Alignment(0, 0.8),
  });

  final FaceOverlayBuilder overlay;

  /// Shows "Yüzüne kilitlendi" or "Yüzünü arıyorum" over the picture.
  final bool showStatus;
  final Alignment statusAlignment;

  @override
  State<FaceCameraView> createState() => _FaceCameraViewState();
}

class _FaceCameraViewState extends State<FaceCameraView> {
  final _tracker = FaceTracker.instance;

  @override
  void initState() {
    super.initState();
    _tracker
      ..addListener(_changed)
      ..acquire();
  }

  @override
  void dispose() {
    _tracker
      ..removeListener(_changed)
      ..release();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final strings = CameraStrings.of(context);
    final controller = _tracker.controller;
    final previewSize = controller?.value.previewSize;

    if (_tracker.status != FaceTrackerStatus.running ||
        controller == null ||
        !controller.value.isInitialized ||
        previewSize == null) {
      return _CameraMessage(status: _tracker.status, strings: strings);
    }

    // The preview size comes in the sensor's landscape; the picture shows
    // upright, so its box is the other way round.
    final box = previewSize.width > previewSize.height
        ? Size(previewSize.height, previewSize.width)
        : previewSize;

    return Semantics(
      label: strings.liveSpoken,
      image: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: const Color(0xFF3A2D2B),
            child: ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: box.width,
                  height: box.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CameraPreview(controller),
                      IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: widget.overlay(_tracker.face),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (widget.showStatus)
            Align(
              alignment: widget.statusAlignment,
              child: _FaceStatusChip(face: _tracker.face, strings: strings),
            ),
        ],
      ),
    );
  }
}

/// A painter that draws on the face of the latest frame, and nothing when
/// there is none.
abstract class LiveFacePainter extends CustomPainter {
  LiveFacePainter(this.face, {Listenable? repaint})
      : super(repaint: repaint ?? face);

  final ValueListenable<FaceFrame?> face;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = face.value;
    if (frame == null || size.isEmpty) return;
    paintFace(canvas, LiveFace(frame.points, size));
  }

  void paintFace(Canvas canvas, LiveFace face);
}

/// "Yüzüne kilitlendi" with a green dot, or "Yüzünü arıyorum", in the dark
/// glass pill the UI puts over pictures.
class _FaceStatusChip extends StatelessWidget {
  const _FaceStatusChip({required this.face, required this.strings});

  final ValueListenable<FaceFrame?> face;
  final CameraStrings strings;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FaceFrame?>(
      valueListenable: face,
      builder: (context, frame, _) {
        final locked = frame != null;
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: DecoratedBox(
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
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: locked
                          ? GlowColors.scanGreenBright
                          : const Color(0xFFE9A28C),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    locked ? strings.faceLocked : strings.lookingForFace,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// What the live view shows while there is no picture: starting, no
/// permission, no camera, or a failure, on the dim backdrop the UI's
/// stand-ins use.
class _CameraMessage extends StatelessWidget {
  const _CameraMessage({required this.status, required this.strings});

  final FaceTrackerStatus status;
  final CameraStrings strings;

  @override
  Widget build(BuildContext context) {
    final text = switch (status) {
      FaceTrackerStatus.permissionDenied => strings.permissionDenied,
      FaceTrackerStatus.noCamera => strings.noCamera,
      FaceTrackerStatus.failed => strings.failed,
      FaceTrackerStatus.idle ||
      FaceTrackerStatus.starting ||
      FaceTrackerStatus.running =>
        strings.starting,
    };
    final busy = status == FaceTrackerStatus.idle ||
        status == FaceTrackerStatus.starting ||
        status == FaceTrackerStatus.running;
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        );

    return ColoredBox(
      color: const Color(0xFF3A2D2B),
      child: Center(
        child: FractionallySizedBox(
          widthFactor: 0.72,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy)
                const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              else
                const Icon(
                  Icons.no_photography_outlined,
                  color: Colors.white,
                  size: 26,
                ),
              const SizedBox(height: 10),
              Text(text, textAlign: TextAlign.center, style: textStyle),
              if (status == FaceTrackerStatus.permissionDenied) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: openAppSettings,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text(strings.openSettings),
                ),
              ],
              if (status == FaceTrackerStatus.failed) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: FaceTracker.instance.retry,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text(strings.tryAgain),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
