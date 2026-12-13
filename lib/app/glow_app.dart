import 'package:material_ui/material_ui.dart';

import '../models/look.dart';
import '../ui/data/face_scan_progress.dart';
import '../ui/l10n/glow_strings.dart';
import '../ui/screens/welcome/welcome_screen.dart';
import '../ui/theme/glow_theme.dart';
import '../ui/widgets/glow_nav_bar.dart';
import 'app_state.dart';
import 'face_flow.dart';
import 'main_shell.dart';

/// The app, in the language picked in the settings, or the phone's when
/// none is.
class GlowApp extends StatelessWidget {
  const GlowApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GlowLanguage?>(
      valueListenable: state.language,
      builder: (context, language, _) => MaterialApp(
        title: 'GlowGuide',
        debugShowCheckedModeBanner: false,
        theme: buildGlowTheme(),
        locale: language?.locale,
        supportedLocales: GlowLanguage.supportedLocales,
        localeListResolutionCallback: GlowLanguage.resolveLocales,
        localizationsDelegates: GlowStrings.localizationsDelegates,
        home: AppRoot(state: state),
      ),
    );
  }
}

/// The first page: Welcome until there is a face profile, then the tabs.
/// It lives *inside* the first route and listens to the profile itself,
/// so it switches when the profile changes. (Don't swap MaterialApp.home
/// instead: the navigator's first route would not rebuild.)
class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    void save(FaceProfile profile) => state.profile.value = profile;
    return ValueListenableBuilder<FaceProfile?>(
      valueListenable: state.profile,
      builder: (context, profile, _) => profile == null
          ? WelcomeScreen(
              onOpenCamera: () =>
                  Navigator.of(context).push(scanRoute(onSaved: save)),
              onContinueWithoutCamera: () => Navigator.of(context).push(
                builderRoute(const FaceScanProgress(), onSaved: save),
              ),
            )
          : MainShell(
              state: state,
              initialTab: GlowTab.home,
              say: (message) => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(message))),
            ),
    );
  }
}
