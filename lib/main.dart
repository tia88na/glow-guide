import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_state.dart';
import 'app/glow_app.dart';
import 'data/app_store.dart';
import 'ui/data/look_repository.dart';
import 'ui/theme/glow_colors.dart';
import 'ui/theme/glow_theme.dart';

/// The app: Welcome and the face scan on the first run, then the tabs, on
/// what the user keeps on the phone. The developer menu, on mock data, runs
/// from lib/ui/main_ui.dart.
///
/// To check the camera on its own, build lib/camera/camera_check_main.dart
/// instead:
///
///     flutter build apk --debug -t lib/camera/camera_check_main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The camera's picture and the face points are worked out for an upright
  // phone; the app does not turn with it.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const _Splash());
  final store = await AppStore.open();
  final bundled = await LookRepository().loadAll();
  runApp(GlowApp(state: AppState.load(store, bundled)));
}

/// The app's background with a spinner, while the store and looks load.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        // For the spinner's colour.
        theme: buildGlowTheme(),
        home: const Scaffold(
          backgroundColor: GlowColors.background,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
}
