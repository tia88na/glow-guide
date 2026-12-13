import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../camera/scan_live_view.dart';
import '../../models/look.dart';
import '../data/face_scan_progress.dart';
import '../data/mock_data.dart';
import '../screens/face_scan/face_scan_screen.dart';

/// The face scan on sample progress: no face at first, then the traits one
/// by one with a spell of low light halfway, and [onDone] once all four are
/// found. For the developer menu, to look at the scan screen with no face
/// in front of the camera; the app runs the live scan.
class SampleScan extends StatefulWidget {
  const SampleScan({
    super.key,
    required this.onDone,
    required this.onPickMyself,
  });

  final ValueChanged<FaceProfile> onDone;

  /// "Kendim seçeyim", with what the scan has found so far.
  final ValueChanged<FaceScanProgress> onPickMyself;

  @override
  State<SampleScan> createState() => _SampleScanState();
}

class _SampleScanState extends State<SampleScan> {
  static const _face = mockFaceProfile;

  /// What the scan has found at each stage, and how long the stage lasts.
  static final _stages = <(FaceScanProgress, Duration)>[
    (const FaceScanProgress(), const Duration(milliseconds: 1600)),
    (
      const FaceScanProgress(faceFound: true),
      const Duration(milliseconds: 1400),
    ),
    (
      FaceScanProgress(faceFound: true, faceShape: _face.faceShape),
      const Duration(milliseconds: 1600),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
      ),
      const Duration(milliseconds: 1400),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
        lowLight: true,
      ),
      const Duration(milliseconds: 3600),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
      ),
      const Duration(milliseconds: 1400),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
        skinType: _face.skinType,
      ),
      const Duration(milliseconds: 1600),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
        skinType: _face.skinType,
        undertone: _face.undertone,
      ),
      const Duration(milliseconds: 1000),
    ),
  ];

  var _stage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer = Timer(_stages[_stage].$2, () {
      if (!mounted) return;
      if (_stage == _stages.length - 1) {
        widget.onDone(_stages[_stage].$1.profile ?? _face);
        return;
      }
      setState(() => _stage++);
      _schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FaceScanScreen(
      progress: _stages[_stage].$1,
      cameraView: const ScanLiveView(),
      onPickMyself: () {
        _timer?.cancel();
        widget.onPickMyself(_stages[_stage].$1);
      },
    );
  }
}
