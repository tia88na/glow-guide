import 'dart:async';
import 'dart:io' show Platform;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mediapipe_face_mesh/mediapipe_face_mesh.dart';
import 'package:permission_handler/permission_handler.dart';

import 'skin_sample.dart';

/// Where the front camera and the face mesh are.
enum FaceTrackerStatus {
  /// Nothing is open: no screen needs the camera, or the app is in the
  /// background.
  idle,

  /// Asking for the camera, opening it, loading the model.
  starting,

  /// Frames are flowing and every one goes through the face mesh.
  running,

  /// The user said no to the camera.
  permissionDenied,

  /// The phone has no camera the app can use.
  noCamera,

  /// Opening the camera or the model failed; [FaceTracker.error] says why.
  failed,
}

/// One frame's face, ready to draw over the preview.
///
/// [points] are the face mesh landmarks (478 with the default model, the
/// last ten on the irises), normalised to 0..1 in the frame as the preview
/// shows it: upright and, on the front camera, mirrored like a mirror. A
/// painter laid over the preview in the same box multiplies them by its
/// size and they land on the face. Nothing else needs to be rotated,
/// flipped or scaled.
@immutable
class FaceFrame {
  const FaceFrame(this.points, this.imageSize);

  final List<Offset> points;

  /// The upright picture's size in pixels; multiply points by it before
  /// measuring.
  final Size imageSize;
}

/// The front camera and the face mesh, shared by every live view.
///
/// Screens call [acquire] when a live view appears and [release] when it
/// goes; the camera opens on the first and closes a moment after the last,
/// so moving from one step to the next does not close and reopen it. The
/// camera also closes while the app is in the background and reopens when
/// it comes back.
///
/// The orientation rules follow the face mesh package's own example app:
/// the frame goes to the pipeline with the rotation that makes the face
/// upright, the results come back in that upright frame, and on Android's
/// front camera they are mirrored once more to match the mirrored preview.
/// The rotation is not applied a second time when reading the points: that
/// was what turned the mesh a quarter on its side.
class FaceTracker extends ChangeNotifier with WidgetsBindingObserver {
  FaceTracker._();

  /// The one tracker of the app.
  static final instance = FaceTracker._();

  FaceTrackerStatus _status = FaceTrackerStatus.idle;
  FaceTrackerStatus get status => _status;

  /// Why [status] is [FaceTrackerStatus.failed].
  Object? get error => _error;
  Object? _error;

  /// The open camera, while [status] is [FaceTrackerStatus.running].
  CameraController? get controller => _controller;
  CameraController? _controller;

  /// The face in the latest frame, or null when there is none. Painters
  /// repaint from this alone, so the widgets around them do not rebuild at
  /// the camera's frame rate.
  final ValueNotifier<FaceFrame?> face = ValueNotifier<FaceFrame?>(null);

  /// Average colours of the cheeks and forehead, about once a second while
  /// a face is found; null until the first, and again once the camera
  /// closes.
  final ValueNotifier<SkinSample?> skin = ValueNotifier<SkinSample?>(null);

  DateTime _lastSample = DateTime.fromMillisecondsSinceEpoch(0);

  FaceMeshIsolatePipeline? _pipeline;
  Future<void>? _starting;
  Timer? _closeTimer;
  int _users = 0;
  bool _observing = false;
  bool _backgrounded = false;
  bool _busy = false;
  bool _mirrorResults = false;

  /// How long the camera stays open after the last live view goes, so a
  /// live view that replaces another finds it still running.
  static const _closeDelay = Duration(seconds: 2);

  bool get _wanted => _users > 0 && !_backgrounded;

  /// A live view needs the camera.
  void acquire() {
    _users++;
    _closeTimer?.cancel();
    _closeTimer = null;
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    if (_controller == null) unawaited(_start());
  }

  /// A live view no longer needs the camera.
  void release() {
    if (_users > 0) _users--;
    if (_users == 0) {
      _closeTimer?.cancel();
      _closeTimer = Timer(_closeDelay, () => unawaited(_close()));
    }
  }

  /// Tries again after [FaceTrackerStatus.failed] or
  /// [FaceTrackerStatus.permissionDenied], for a "Try again" button.
  void retry() {
    if (_controller != null) return;
    _setStatus(FaceTrackerStatus.idle);
    if (_wanted) unawaited(_start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _backgrounded = false;
        if (_wanted && _controller == null) unawaited(_start());
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        // Android takes the camera away from apps in the background.
        _backgrounded = true;
        unawaited(_close());
      case AppLifecycleState.inactive:
        // Also fired by the permission dialog: keep going.
        break;
    }
  }

  Future<void> _start() async {
    final running = _starting;
    if (running != null) return running;
    final starting = _open();
    _starting = starting;
    try {
      await starting;
    } finally {
      _starting = null;
    }
    // Something changed while the camera was opening (the app went to the
    // background and came back): open it now.
    if (_wanted &&
        _controller == null &&
        _status == FaceTrackerStatus.idle) {
      unawaited(_start());
    }
  }

  Future<void> _open() async {
    if (_controller != null) return;
    _error = null;
    _setStatus(FaceTrackerStatus.starting);

    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      _setStatus(FaceTrackerStatus.permissionDenied);
      return;
    }
    if (!_wanted) {
      _setStatus(FaceTrackerStatus.idle);
      return;
    }

    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _setStatus(FaceTrackerStatus.noCamera);
        return;
      }
      final camera = cameras
              .where((c) => c.lensDirection == CameraLensDirection.front)
              .firstOrNull ??
          cameras.first;

      _pipeline ??= await FaceMeshIsolatePipeline.spawn<Object?>(
        _createFaceMeshPipeline,
        null,
      );

      controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isIOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.nv21,
      );
      await controller.initialize();

      if (!_wanted) {
        await controller.dispose();
        _setStatus(FaceTrackerStatus.idle);
        return;
      }

      _mirrorResults = !Platform.isIOS &&
          camera.lensDirection == CameraLensDirection.front;
      _controller = controller;
      await controller.startImageStream(_onImage);
      _setStatus(FaceTrackerStatus.running);
    } catch (error) {
      _error = error;
      if (_controller == controller) _controller = null;
      try {
        await controller?.dispose();
      } catch (_) {
        // Already gone.
      }
      _setStatus(FaceTrackerStatus.failed);
    }
  }

  Future<void> _close() async {
    _closeTimer?.cancel();
    _closeTimer = null;
    final controller = _controller;
    _controller = null;
    face.value = null;
    skin.value = null;
    if (_status == FaceTrackerStatus.running ||
        _status == FaceTrackerStatus.starting) {
      _setStatus(FaceTrackerStatus.idle);
    }
    if (controller == null) return;
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (_) {
      // The stream may already have stopped with the camera.
    }
    await controller.dispose();
  }

  void _onImage(CameraImage image) {
    final pipeline = _pipeline;
    final controller = _controller;
    if (pipeline == null || controller == null) return;
    final rotation = _rotation(controller);

    // The buffer is only valid in here, and this frame's landmarks come
    // later: the skin is read at the last frame's, which the face has
    // barely moved from.
    final last = face.value;
    final now = DateTime.now();
    if (last != null && now.difference(_lastSample).inMilliseconds >= 1000) {
      _lastSample = now;
      try {
        skin.value = _sampleSkin(image, last, rotation, _mirrorResults);
      } catch (_) {
        // A buffer we can't read: try again next second.
      }
    }

    // One frame at a time: a frame waiting behind another makes the guide
    // lag behind the face.
    if (_busy || pipeline.isBusy) return;

    final FaceMeshFrame? frame;
    try {
      frame = _toFrame(image);
    } catch (_) {
      // A buffer of the wrong size: skip it.
      return;
    }
    if (frame == null) return;

    final upright = rotation % 180 == 0
        ? Size(image.width.toDouble(), image.height.toDouble())
        : Size(image.height.toDouble(), image.width.toDouble());

    _busy = true;
    pipeline
        .process(frame, rotationDegrees: rotation)
        .then((result) {
          if (_controller != controller) return;
          final mesh = result.meshResult;
          face.value = mesh == null || mesh.landmarks.length < 468
              ? null
              : FaceFrame([
                  for (final landmark in mesh.landmarks)
                    Offset(
                      _mirrorResults ? 1 - landmark.x : landmark.x,
                      landmark.y,
                    ),
                ], upright);
        })
        .catchError((Object _) {
          // A frame the model could not read: wait for the next one.
        })
        .whenComplete(() => _busy = false);
  }

  /// The quarter turns that make the camera's frame upright, as the face
  /// mesh package's example works them out.
  static int _rotation(CameraController controller) {
    final device = _deviceDegrees[controller.value.deviceOrientation] ?? 0;
    if (Platform.isIOS) return device;
    final sensor = controller.description.sensorOrientation;
    if (controller.description.lensDirection == CameraLensDirection.front) {
      return (sensor + device) % 360;
    }
    return (sensor - device + 360) % 360;
  }

  static const _deviceDegrees = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  /// The camera frame in the form the face mesh reads, after the package's
  /// example adapter.
  static FaceMeshFrame? _toFrame(CameraImage image) {
    final planes = image.planes;
    if (planes.isEmpty) return null;

    if (Platform.isIOS) {
      final plane = planes.first;
      return FaceMeshImage(
        pixels: plane.bytes,
        width: image.width,
        height: image.height,
        bytesPerRow: plane.bytesPerRow,
        pixelFormat: FaceMeshPixelFormat.bgra,
      );
    }

    if (image.width.isOdd || image.height.isOdd) return null;
    if (planes.length == 1) {
      final plane = planes.first;
      return FaceMeshNv21Image.tryFromSinglePlane(
        bytes: plane.bytes,
        width: image.width,
        height: image.height,
        bytesPerRow: plane.bytesPerRow,
      );
    }
    if (planes.length == 2) {
      return FaceMeshNv21Image.tryFromYAndInterleavedVuPlanes(
        width: image.width,
        height: image.height,
        yPlane: _plane(planes[0]),
        vuPlane: _plane(planes[1]),
      );
    }
    return FaceMeshNv21Image.tryFromYuv420Planes(
      width: image.width,
      height: image.height,
      yPlane: _plane(planes[0]),
      uPlane: _plane(planes[1]),
      vPlane: _plane(planes[2]),
    );
  }

  static FaceMeshImagePlane _plane(Plane plane) => FaceMeshImagePlane(
        bytes: plane.bytes,
        bytesPerRow: plane.bytesPerRow,
        bytesPerPixel: plane.bytesPerPixel,
      );

  /// The landmarks the cheeks are read round, two on each side.
  static const _cheekPoints = [50, 280, 123, 352];

  /// The landmark the forehead is read round.
  static const _foreheadPoint = 151;

  /// How far a patch reaches past its landmark on each side: 5 by 5
  /// pixels.
  static const _patchReach = 2;

  /// The skin's colours in [image] under [face], a face found in an earlier
  /// frame: a 5 by 5 pixel patch round each cheek landmark and the forehead
  /// one. [rotation] and [mirrored] are how the face's points were turned
  /// upright and mirrored from the buffer.
  static SkinSample _sampleSkin(
    CameraImage image,
    FaceFrame face,
    int rotation,
    bool mirrored,
  ) {
    final cheeks = _Patch();
    final forehead = _Patch();
    void read(_Patch patch, int landmark) {
      final centre = _toBuffer(
        face.points[landmark],
        image.width,
        image.height,
        rotation,
        mirrored,
      );
      for (var dy = -_patchReach; dy <= _patchReach; dy++) {
        for (var dx = -_patchReach; dx <= _patchReach; dx++) {
          patch.add(
            _rgbAt(
              image,
              (centre.x + dx).clamp(0, image.width - 1),
              (centre.y + dy).clamp(0, image.height - 1),
            ),
          );
        }
      }
    }

    for (final landmark in _cheekPoints) {
      read(cheeks, landmark);
    }
    read(forehead, _foreheadPoint);

    final pixels = cheeks.pixels + forehead.pixels;
    return SkinSample(
      cheek: cheeks.colour,
      forehead: forehead.colour,
      brightness: (cheeks.luma + forehead.luma) / pixels,
      shine: (cheeks.shiny + forehead.shiny) / pixels,
      cheekShine: cheeks.shine,
      foreheadShine: forehead.shine,
    );
  }

  /// [p]: an upright, display-mirrored, normalised landmark. Returns the
  /// pixel in the camera buffer of [width] × [height] (sensor orientation).
  ///
  /// [rotation] is the clockwise turn that makes the buffer upright. The
  /// cases are the face mesh's own way from its upright picture back to the
  /// buffer: `MapRotatedToRaw` in the package's native code.
  static ({int x, int y}) _toBuffer(
    Offset p,
    int width,
    int height,
    int rotation,
    bool mirrored,
  ) {
    final u = mirrored ? 1 - p.dx : p.dx;
    final v = p.dy;
    final quarter = rotation % 180 != 0;
    final uprightW = quarter ? height : width;
    final uprightH = quarter ? width : height;
    final ux = (u * uprightW).floor().clamp(0, uprightW - 1);
    final uy = (v * uprightH).floor().clamp(0, uprightH - 1);
    return switch (rotation) {
      90 => (x: uy, y: height - 1 - ux),
      180 => (x: width - 1 - ux, y: height - 1 - uy),
      270 => (x: width - 1 - uy, y: ux),
      _ => (x: ux, y: uy),
    };
  }

  /// RGB of the pixel at ([px], [py]) in the camera buffer.
  static (int, int, int) _rgbAt(CameraImage image, int px, int py) {
    final planes = image.planes;
    if (Platform.isIOS) {
      final p = planes[0]; // BGRA
      final i = py * p.bytesPerRow + px * 4;
      return (p.bytes[i + 2], p.bytes[i + 1], p.bytes[i]);
    }
    final yPlane = planes[0];
    final luma = yPlane.bytes[py * yPlane.bytesPerRow + px];
    int u, v;
    if (planes.length == 1) {
      // NV21 in one buffer: the Y rows, then rows of interleaved V,U at
      // half size.
      final row = yPlane.bytesPerRow;
      final i = row * image.height + (py ~/ 2) * row + (px ~/ 2) * 2;
      v = yPlane.bytes[i];
      u = yPlane.bytes[i + 1];
    } else if (planes.length == 2) {
      final vu = planes[1]; // interleaved V,U
      final i = (py ~/ 2) * vu.bytesPerRow + (px ~/ 2) * 2;
      v = vu.bytes[i];
      u = vu.bytes[i + 1];
    } else {
      final up = planes[1];
      final vp = planes[2];
      u = up.bytes[
          (py ~/ 2) * up.bytesPerRow + (px ~/ 2) * (up.bytesPerPixel ?? 1)];
      v = vp.bytes[
          (py ~/ 2) * vp.bytesPerRow + (px ~/ 2) * (vp.bytesPerPixel ?? 1)];
    }
    // BT.601, full range (Android camera frames).
    int c(double x) => x.round().clamp(0, 255);
    return (
      c(luma + 1.402 * (v - 128)),
      c(luma - 0.344136 * (u - 128) - 0.714136 * (v - 128)),
      c(luma + 1.772 * (u - 128)),
    );
  }

  void _setStatus(FaceTrackerStatus status) {
    if (_status == status) return;
    _status = status;
    notifyListeners();
  }
}

/// What one part of the face adds up to, pixel by pixel.
class _Patch {
  int pixels = 0;
  int shiny = 0;
  double luma = 0;
  int _red = 0;
  int _green = 0;
  int _blue = 0;

  /// A luma over this counts as shine.
  static const _shineLuma = 235;

  void add((int, int, int) rgb) {
    final (red, green, blue) = rgb;
    final value = 0.299 * red + 0.587 * green + 0.114 * blue;
    pixels++;
    luma += value;
    if (value > _shineLuma) shiny++;
    _red += red;
    _green += green;
    _blue += blue;
  }

  /// The average colour.
  Color get colour => Color.fromARGB(
        255,
        (_red / pixels).round(),
        (_green / pixels).round(),
        (_blue / pixels).round(),
      );

  /// The share of the pixels that shine.
  double get shine => shiny / pixels;
}

/// Builds the pipeline inside the worker isolate. Top level, as
/// [FaceMeshIsolatePipeline.spawn] needs.
Future<FaceMeshInferencePipeline> _createFaceMeshPipeline(Object? _) async =>
    FaceMeshInferencePipeline(
      detector: await FaceDetectorProcessor.create(),
      mesh: await FaceMeshProcessor.create(),
    );
