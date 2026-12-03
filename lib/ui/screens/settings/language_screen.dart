import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/whole_words_text.dart';
import 'settings_list.dart';

/// The language page of the settings: the phone's language, or Turkish or
/// English whatever the phone says. The pick applies at once. Design A on
/// the canvas.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({
    super.key,
    required this.language,
    required this.onChanged,
  });

  /// The language the user picked; null while the app follows the phone.
  final GlowLanguage? language;

  /// Called with the row tapped: null for the phone's language.
  final ValueChanged<GlowLanguage?> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final phone = GlowLanguage.fromLocales(
      View.of(context).platformDispatcher.locales,
    );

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
                    s.settings.language,
                    style: text.headlineMedium,
                  ),
                ),
                const SizedBox(height: 6),
                Text(s.settings.languageHint, style: text.bodyLarge),
                const SizedBox(height: 20),
                SettingsCard(
                  children: [
                    _LanguageOption(
                      leading: const SettingsTile.icon(GlowIconShape.phone),
                      title: s.settings.phoneLanguage,
                      subtitle: s.settings.phoneLanguageNow(
                        s.languageName(phone),
                      ),
                      selected: language == null,
                      onTap: () => onChanged(null),
                    ),
                    for (final option in GlowLanguage.values)
                      _LanguageOption(
                        leading: SettingsTile.code(
                          option.locale.languageCode.toUpperCase(),
                        ),
                        // Each language by its own name, and by the app's
                        // name for it where that differs: "English" with
                        // "İngilizce" under it.
                        title: option.nativeName,
                        titleLocale: option.locale,
                        subtitle: option == s.language
                            ? null
                            : s.languageName(option),
                        selected: language == option,
                        onTap: () => onChanged(option),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    s.settings.phoneLanguageNote,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.45,
                      color: GlowColors.inkFaint,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of the language list with a round mark at its end, filled with a
/// tick when it is the one picked.
class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.leading,
    required this.title,
    this.titleLocale,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final Locale? titleLocale;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: SettingsRow(
          leading: leading,
          title: title,
          titleLocale: titleLocale,
          subtitle: subtitle,
          trailing: _RadioMark(selected: selected),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: selected
            ? const BoxDecoration(
                color: GlowColors.primary,
                shape: BoxShape.circle,
              )
            : BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: GlowColors.inkMuted, width: 2),
              ),
        child: selected
            ? const GlowLineIcon(
                GlowIconShape.check,
                size: 15,
                strokeWidth: 2.6,
                color: Colors.white,
              )
            : null,
      ),
    );
  }
}
