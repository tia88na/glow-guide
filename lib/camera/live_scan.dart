import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/look.dart';
import '../ui/data/face_scan_progress.dart';
import 'face_analyzer.dart';
import 'face_tracker.dart';
import 'skin_sample.dart';

/// The face scan on the live camera.
///
/// It reads the face and eye shapes from [framesToAverage] frames of a face
/// looking straight at the camera, and the skin type and the undertone from
/// [colourSamples] samples taken in good light off such a face. [progress]
/// shows what it has found, one trait at a time in [FaceTrait] order, with
/// [traitGap] between two, so the scan screen ticks them off one by one.
/// While the head is turned or tilted, the scan waits.
///
/// Call [start] once; [dispose] lets the camera go.
class LiveScan extends ChangeNotifier {
  /// How far the scan has got.
  FaceScanProgress get progress => _progress;
  FaceScanProgress _progress = const FaceScanProgress();

  /// The least time between two traits showing.
  static const traitGap = Duration(milliseconds: 700);

  final _tracker = FaceTracker.instance;
  final _frames = <FaceMeasures>[];
  final _samples = <SkinSample>[];

  // What the scan has read, shown yet or not.
  FaceShape? _faceShape;
  EyeShape? _eyeShape;
  SkinType? _skinType;
  Undertone? _undertone;

  /// The latest face looked straight at the camera. The skin is read at the
  /// latest face's points, so its colours count only then.
  bool _frontal = false;

  /// Runs for [traitGap] after a trait shows.
  Timer? _gap;

  bool _started = false;

  /// Opens the camera, if no one else has, and starts reading the face.
  void start() {
    if (_started) return;
    _started = true;
    _tracker
      ..acquire()
      ..face.addListener(_onFace)
      ..skin.addListener(_onSkin);
    _onFace();
  }

  @override
  void dispose() {
    _gap?.cancel();
    if (_started) {
      _tracker
        ..face.removeListener(_onFace)
        ..skin.removeListener(_onSkin)
        ..release();
    }
    super.dispose();
  }

  void _onFace() {
    final frame = _tracker.face.value;
    if ((frame != null) != _progress.faceFound) {
      _update(faceFound: frame != null);
    }
    if (frame == null) {
      _frontal = false;
      return;
    }
    final measures = measure(frame.points, frame.imageSize);
    _frontal = measures != null;
    if (measures == null || _faceShape != null) return;
    _frames.add(measures);
    if (_frames.length < framesToAverage) return;
    final averaged = FaceMeasures.average(_frames);
    _faceShape = classifyFace(averaged);
    _eyeShape = classifyEye(averaged);
    _showNext();
  }

  void _onSkin() {
    final sample = _tracker.skin.value;
    if (sample == null) return;
    final dark = isLowLight(sample);
    if (dark != _progress.lowLight) _update(lowLight: dark);
    if (dark || !_frontal || _skinType != null) return;
    _samples.add(sample);
    if (_samples.length < colourSamples) return;
    _skinType = classifySkin(_samples);
    _undertone = classifyUndertone(_samples);
    _showNext();
  }

  /// Shows the next trait in [FaceTrait] order once it is read, unless one
  /// showed less than [traitGap] ago: then the gap's end shows it.
  void _showNext() {
    if (_gap != null) return;
    final next = _progress.current;
    final read = switch (next) {
      FaceTrait.faceShape => _faceShape != null,
      FaceTrait.eyeShape => _eyeShape != null,
      FaceTrait.skinType => _skinType != null,
      FaceTrait.undertone => _undertone != null,
      null => false,
    };
    if (!read) return;
    _update(show: next);
    _gap = Timer(traitGap, () {
      _gap = null;
      _showNext();
    });
  }

  void _update({bool? faceFound, bool? lowLight, FaceTrait? show}) {
    final now = _progress;
    _progress = FaceScanProgress(
      faceFound: faceFound ?? now.faceFound,
      faceShape: show == FaceTrait.faceShape ? _faceShape : now.faceShape,
      eyeShape: show == FaceTrait.eyeShape ? _eyeShape : now.eyeShape,
      skinType: show == FaceTrait.skinType ? _skinType : now.skinType,
      undertone: show == FaceTrait.undertone ? _undertone : now.undertone,
      lowLight: lowLight ?? now.lowLight,
    );
    notifyListeners();
  }
}
