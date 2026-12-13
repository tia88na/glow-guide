import 'package:material_ui/material_ui.dart';

import '../models/look.dart';
import '../ui/l10n/glow_strings.dart';
import '../ui/screens/scan_result/scan_result_screen.dart';
import '../ui/screens/settings/data_screen.dart';
import '../ui/screens/settings/language_screen.dart';
import '../ui/screens/settings/settings_screen.dart';
import 'app_state.dart';
import 'face_flow.dart';

/// pubspec.yaml's version, for the settings page. Reading it at run time
/// needs a package the app does not have yet.
const _appVersion = '1.0.0';

/// The settings page over the screen of [context], with the language page,
/// the face profile and the data page behind its rows. Each change goes to
/// [state]: the language the app shows, a face picked or scanned again, and
/// what the data page deletes. Deleting the face, or all the data, goes
/// back to the first page, which is the welcome page without a face.
void openSettings(
  BuildContext context, {
  required AppState state,
  required ValueChanged<String> say,
}) {
  final navigator = Navigator.of(context);
  void save(FaceProfile profile) => state.profile.value = profile;

  void openLanguage() => navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => ValueListenableBuilder<GlowLanguage?>(
            valueListenable: state.language,
            builder: (context, picked, _) => LanguageScreen(
              language: picked,
              onChanged: (choice) => state.language.value = choice,
            ),
          ),
        ),
      );

  // Shows the face as it is now, so a rescan from here shows on it.
  void openProfile() => navigator.push(
        MaterialPageRoute<void>(
          builder: (routeContext) => ValueListenableBuilder<FaceProfile?>(
            valueListenable: state.profile,
            builder: (context, profile, _) {
              if (profile == null) return const SizedBox.shrink();
              return ScanResultScreen(
                profile: profile,
                mode: ScanResultMode.saved,
                onRescan: () => Navigator.of(routeContext)
                    .push(scanRoute(onSaved: save)),
                onContinue: (picked) {
                  state.profile.value = picked;
                  Navigator.of(routeContext).pop();
                },
              );
            },
          ),
        ),
      );

  void openData() => navigator.push(
        MaterialPageRoute<void>(
          builder: (dataContext) => DataScreen(
            profile: state.profile.value,
            productCount: state.products.value.length,
            progress:
                state.progressIn(GlowStrings.of(dataContext).language),
            history: state.sessions.value,
            savedCount: state.saved.value.length,
            onDeleteProducts: () => state.products.value = const [],
            onDeleteProgress: () => state.progress.value = null,
            onDeleteHistory: () => state.sessions.value = const [],
            onDeleteSaved: () => state.saved.value = const [],
            onDeleteProfile: () {
              state.profile.value = null;
              navigator.popUntil((route) => route.isFirst);
            },
            onDeleteAll: () {
              state.deleteAll();
              navigator.popUntil((route) => route.isFirst);
            },
            appVersion: _appVersion,
          ),
        ),
      );

  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => ListenableBuilder(
        listenable: Listenable.merge([state.language, state.profile]),
        builder: (context, _) {
          final profile = state.profile.value;
          if (profile == null) return const SizedBox.shrink();
          return SettingsScreen(
            profile: profile,
            language: state.language.value,
            appVersion: _appVersion,
            onOpenProfile: openProfile,
            onRescan: () => navigator.push(scanRoute(onSaved: save)),
            onOpenLanguage: openLanguage,
            onOpenData: openData,
          );
        },
      ),
    ),
  );
}
