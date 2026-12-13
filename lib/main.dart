import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/main_ui.dart' show GlowGuideUiApp;

/// The app: the UI's screens, with the live camera in the step screen, the
/// brow and lip guides and the face scan.
///
/// To check the camera on its own, build lib/camera/camera_check_main.dart
/// instead:
///
///     flutter build apk --debug -t lib/camera/camera_check_main.dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The camera's picture and the face points are worked out for an upright
  // phone; the app does not turn with it.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const GlowGuideUiApp());
}
