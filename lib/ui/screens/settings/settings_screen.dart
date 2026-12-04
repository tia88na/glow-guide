import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/look_portrait.dart';
import '../../widgets/mannequin_face.dart';
import '../../widgets/whole_words_text.dart';
import 'settings_list.dart';

/// The settings page, opened from the gear on the home screen: the user's
/// face, the app's language and its version. Design A on the canvas.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.profile,
    required this.language,
    this.onOpenProfile,
    this.onRescan,
    this.onOpenLanguage,
    this.onOpenData,
    this.appVersion,
  });

  final FaceProfile profile;

  /// The language the user picked; null while the app follows the phone.
  final GlowLanguage? language;

  /// The face row: the face shape and the traits under it.
  final VoidCallback? onOpenProfile;

  /// "Yüzünü yeniden tara".
  final VoidCallback? onRescan;

  /// The language row.
  final VoidCallback? onOpenLanguage;

  /// The "Verilerin" row under "Hakkında"; without it there is no such
  /// row.
  final VoidCallback? onOpenData;

  /// The version under "Hakkında"; without one there is no such section.
  final String? appVersion;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final appVersion = this.appVersion;
    final onOpenData = this.onOpenData;

    // The app is in the picked language, or in the phone's when none is
    // picked: either way the one these strings are in.
    final shown = s.languageName(s.language);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GlowBackButton(),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: WholeWordsText(
                    s.settings.title,
                    style: text.headlineMedium,
                  ),
                ),
                SettingsSectionLabel(s.settings.yourFace),
                SettingsCard(
                  children: [
                    SettingsRow(
                      leading: const _FaceAvatar(),
                      title: profile.faceShape.phrase(s),
                      subtitle: s.settings.faceTraits(
                        profile.eyeShape.phrase(s),
                        profile.skinType.phrase(s),
                        profile.undertone.phrase(s),
                      ),
                      trailing: const SettingsChevron(),
                      onTap: onOpenProfile,
                    ),
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.refresh),
                      title: s.settings.rescan,
                      trailing: const SettingsChevron(),
                      onTap: onRescan,
                    ),
                  ],
                ),
                SettingsSectionLabel(s.settings.app),
                SettingsCard(
                  children: [
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.globe),
                      title: s.settings.language,
                      subtitle: language == null
                          ? s.settings.followingPhone(shown)
                          : shown,
                      trailing: const SettingsChevron(),
                      onTap: onOpenLanguage,
                    ),
                  ],
                ),
                if (onOpenData != null || appVersion != null) ...[
                  SettingsSectionLabel(s.settings.about),
                  SettingsCard(
                    children: [
                      if (onOpenData != null)
                        SettingsRow(
                          leading:
                              const SettingsTile.icon(GlowIconShape.shield),
                          title: s.privacy.dataRow,
                          subtitle: s.privacy.dataRowHint,
                          trailing: const SettingsChevron(),
                          onTap: onOpenData,
                        ),
                      if (appVersion != null)
                        SettingsRow(
                          leading: const SettingsTile.icon(GlowIconShape.info),
                          title: s.settings.version,
                          trailing: Text(
                            appVersion,
                            style: text.bodyLarge?.copyWith(
                              height: 1.3,
                              color: GlowColors.inkFaint,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The bare drawn face in a circle, in front of the face row.
class _FaceAvatar extends StatelessWidget {
  const _FaceAvatar();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox.square(
        dimension: 44,
        child: ClipOval(
          child: MannequinFace(viewport: LookPortrait.faceViewport),
        ),
      ),
    );
  }
}
