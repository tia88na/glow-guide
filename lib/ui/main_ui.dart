import 'package:material_ui/material_ui.dart';

import 'dev/screen_catalog_page.dart';
import 'theme/glow_theme.dart';

/// Runs the UI screens on their own, with mock data and without the camera:
///
///     flutter run -t lib/ui/main_ui.dart
///
/// The app's real entry point, lib/main.dart, still opens the camera page.
void main() => runApp(const GlowGuideUiApp());

class GlowGuideUiApp extends StatelessWidget {
  const GlowGuideUiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlowGuide',
      debugShowCheckedModeBanner: false,
      theme: buildGlowTheme(),
      home: const ScreenCatalogPage(),
    );
  }
}
