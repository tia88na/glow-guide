import 'package:material_ui/material_ui.dart';

import 'dev/screen_catalog_page.dart';
import 'l10n/glow_strings.dart';
import 'theme/glow_theme.dart';

/// Runs the UI screens on their own, with mock data and without the camera:
///
///     flutter run -t lib/ui/main_ui.dart
///
/// The app's real entry point, lib/main.dart, still opens the camera page.
void main() => runApp(const GlowGuideUiApp());

/// The UI package's app. It holds the language picked in the settings: none
/// at first, so the app follows the phone.
class GlowGuideUiApp extends StatefulWidget {
  const GlowGuideUiApp({super.key});

  @override
  State<GlowGuideUiApp> createState() => _GlowGuideUiAppState();
}

class _GlowGuideUiAppState extends State<GlowGuideUiApp> {
  /// Kept while the app runs; storing it needs a package the app does not
  /// have yet.
  final _language = ValueNotifier<GlowLanguage?>(null);

  @override
  void dispose() {
    _language.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GlowLanguage?>(
      valueListenable: _language,
      builder: (context, language, home) => MaterialApp(
        title: 'GlowGuide',
        debugShowCheckedModeBanner: false,
        theme: buildGlowTheme(),
        locale: language?.locale,
        supportedLocales: GlowLanguage.supportedLocales,
        localeListResolutionCallback: GlowLanguage.resolveLocales,
        localizationsDelegates: GlowStrings.localizationsDelegates,
        home: home,
      ),
      child: ScreenCatalogPage(language: _language),
    );
  }
}
