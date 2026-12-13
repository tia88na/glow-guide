import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/look.dart';
import '../ui/theme/glow_theme.dart';
import 'face_camera_view.dart';
import 'face_tracker.dart';
import 'live_face.dart';
import 'scan_live_view.dart';
import 'step_live_view.dart';

/// The live camera on its own, full screen: the face points, the eyeliner
/// and a blush zone, to check that they sit on the face before looking at
/// them inside the app's screens.
///
///     flutter build apk --debug -t lib/camera/camera_check_main.dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    MaterialApp(
      title: 'GlowGuide camera check',
      debugShowCheckedModeBanner: false,
      theme: buildGlowTheme(),
      home: const CameraCheckPage(),
    ),
  );
}

class CameraCheckPage extends StatefulWidget {
  const CameraCheckPage({super.key});

  @override
  State<CameraCheckPage> createState() => _CameraCheckPageState();
}

class _CameraCheckPageState extends State<CameraCheckPage> {
  bool _points = true;
  bool _zones = true;

  static const _zoneList = [
    ZoneId.lashLineLeft,
    ZoneId.lashLineRight,
    ZoneId.cheekLeft,
    ZoneId.cheekRight,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FaceCameraView(
            statusAlignment: const Alignment(0, -0.82),
            overlay: (face) => _CheckPainter(
              face: face,
              points: _points,
              zones: _zones ? _zoneList : const [],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 28,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => setState(() => _points = !_points),
                      child: Text(_points ? 'Points off' : 'Points on'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => setState(() => _zones = !_zones),
                      child: Text(_zones ? 'Zones off' : 'Zones on'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The face points under a step's zones.
class _CheckPainter extends LiveFacePainter {
  _CheckPainter({
    required ValueListenable<FaceFrame?> face,
    required this.points,
    required this.zones,
  })  : _points = FacePointsPainter(face: face),
        _zones = LiveZonePainter(face: face, zones: zones),
        super(face);

  final bool points;
  final List<ZoneId> zones;
  final FacePointsPainter _points;
  final LiveZonePainter _zones;

  @override
  void paintFace(Canvas canvas, LiveFace face) {
    if (points) _points.paintFace(canvas, face);
    _zones.paintFace(canvas, face);
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      oldDelegate.face != face ||
      oldDelegate.points != points ||
      oldDelegate.zones != zones;
}
