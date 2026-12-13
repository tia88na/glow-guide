import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../camera/face_guide_live_view.dart';
import '../camera/live_scan.dart';
import '../camera/scan_live_view.dart';
import '../models/look.dart';
import '../ui/data/face_scan_progress.dart';
import '../ui/l10n/glow_strings.dart';
import '../ui/screens/face_builder/face_builder_screen.dart';
import '../ui/screens/face_scan/face_scan_screen.dart';
import '../ui/screens/scan_result/scan_result_screen.dart';

// The way to a face profile: the scan or "Yüzünü kur", then the result.
// Each page takes the place of the one before it, so closing the result
// lands where the way started: the welcome page on the first run, or the
// page a rescan was opened from. "Devam et" on the result hands the
// profile to `onSaved`.

/// The face scan on the live camera; then the result in its place.
/// "Kendim seçeyim" opens the builder with what the scan found so far.
Route<void> scanRoute({required ValueChanged<FaceProfile> onSaved}) {
  return MaterialPageRoute<void>(
    builder: (routeContext) => LiveScanView(
      onDone: (profile) => Navigator.of(routeContext)
          .pushReplacement(resultRoute(profile, onSaved: onSaved)),
      onPickMyself: (found) => Navigator.of(routeContext)
          .pushReplacement(builderRoute(found, onSaved: onSaved)),
    ),
  );
}

/// The scan screen on the live camera: [LiveScan] reads the face, and
/// [FaceScanScreen] shows how far it has got. [onDone] gets the face once
/// all four traits are found.
class LiveScanView extends StatefulWidget {
  const LiveScanView({
    super.key,
    required this.onDone,
    required this.onPickMyself,
  });

  final ValueChanged<FaceProfile> onDone;

  /// "Kendim seçeyim", with what the scan has found so far.
  final ValueChanged<FaceScanProgress> onPickMyself;

  @override
  State<LiveScanView> createState() => _LiveScanViewState();
}

class _LiveScanViewState extends State<LiveScanView> {
  final _scan = LiveScan();

  /// [LiveScanView.onDone] is called, or about to be: never twice.
  bool _done = false;

  /// The full ring and the last tick stay this long before the result.
  static const _hold = Duration(milliseconds: 1000);
  Timer? _finish;

  @override
  void initState() {
    super.initState();
    _scan
      ..addListener(_changed)
      ..start();
  }

  @override
  void dispose() {
    _finish?.cancel();
    _scan
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final profile = _scan.progress.profile;
    if (profile == null || _done) return;
    _done = true;
    _finish = Timer(_hold, () {
      if (mounted) widget.onDone(profile);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FaceScanScreen(
      progress: _scan.progress,
      cameraView: const ScanLiveView(),
      onPickMyself: () {
        _finish?.cancel();
        widget.onPickMyself(_scan.progress);
      },
    );
  }
}

/// "Yüzünü kur" with the traits in [found] picked; then the result in its
/// place.
Route<void> builderRoute(
  FaceScanProgress found, {
  required ValueChanged<FaceProfile> onSaved,
}) {
  return MaterialPageRoute<void>(
    builder: (routeContext) => FaceBuilderScreen(
      found: found,
      onDone: (profile) => Navigator.of(routeContext).pushReplacement(
        resultRoute(
          profile,
          mode: ScanResultMode.pickedByHand,
          onSaved: onSaved,
        ),
      ),
    ),
  );
}

/// The result for [profile]: "Tekrar tara" scans again in its place;
/// "Devam et" closes it and hands the profile to [onSaved].
Route<void> resultRoute(
  FaceProfile profile, {
  ScanResultMode mode = ScanResultMode.scanned,
  required ValueChanged<FaceProfile> onSaved,
}) {
  return MaterialPageRoute<void>(
    builder: (routeContext) => ScanResultScreen(
      profile: profile,
      mode: mode,
      onRescan: () => Navigator.of(routeContext)
          .pushReplacement(scanRoute(onSaved: onSaved)),
      onContinue: (confirmed) {
        Navigator.of(routeContext).pop();
        onSaved(confirmed);
      },
    ),
  );
}

/// "Yüzümde dene" in the face guide: the live camera with the guide's
/// contour, blush and highlight for [shape] on the user's own face.
Route<void> tryOnRoute(FaceShape shape) {
  return MaterialPageRoute<void>(
    builder: (routeContext) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(GlowStrings.of(routeContext).guide.tryOnFace),
      ),
      body: FaceGuideLiveView(shape: shape),
    ),
  );
}
