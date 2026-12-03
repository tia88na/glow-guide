import 'package:material_ui/material_ui.dart';

import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../widgets/glow_line_icon.dart';

// The parts both settings pages are made of: a heading, white cards of rows
// with a small tile in front, a chevron or a mark at the end.

/// Heading over a card: "Yüzün", "Uygulama".
class SettingsSectionLabel extends StatelessWidget {
  const SettingsSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

/// White card of rows with a thin line between them, the line starting
/// where the rows' text does.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: glowCardShadow,
      ),
      child: Material(
        color: GlowColors.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0)
                const Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: SettingsRow.textStart,
                  ),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: GlowColors.divider,
                  ),
                ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// A row of a [SettingsCard]: [leading] tile, a title with an optional line
/// under it, and [trailing] at the end.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.leading,
    required this.title,
    this.titleLocale,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  /// [SettingsTile.size] across; a bigger one keeps the text where the other
  /// rows have it.
  final Widget leading;

  final String title;

  /// The language [title] is in, where that is not the app's, so a screen
  /// reader says it right: "English" in the Turkish list.
  final Locale? titleLocale;

  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  static const _padding = 14.0;

  /// Where the text starts, from the card's edge.
  static const textStart = _padding + SettingsTile.size + 14;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    final trailing = this.trailing;

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 66),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _padding, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: textStart - _padding,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: leading,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(text: title, locale: titleLocale),
                    style: text.titleMedium,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: text.bodyMedium?.copyWith(
                        fontSize: 13,
                        height: 1.35,
                        color: GlowColors.inkFaint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing,
            ],
          ],
        ),
      ),
    );

    final onTap = this.onTap;
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// Small blush square with a line icon or a language code, in front of a
/// [SettingsRow].
class SettingsTile extends StatelessWidget {
  const SettingsTile.icon(GlowIconShape this.icon, {super.key}) : code = null;

  const SettingsTile.code(String this.code, {super.key}) : icon = null;

  final GlowIconShape? icon;

  /// "TR", "EN".
  final String? code;

  static const size = 38.0;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final code = this.code;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: GlowColors.blushSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: icon != null
                ? GlowLineIcon(
                    icon,
                    size: 20,
                    strokeWidth: 1.7,
                    color: GlowColors.accentDeep,
                  )
                // The code is a picture of the language, not a word to
                // read: it keeps its size, so it stays inside the square.
                : MediaQuery.withNoTextScaling(
                    child: Text(
                      code!,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 13,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: GlowColors.accentDeep,
                          ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Chevron at the end of a row that opens a page.
class SettingsChevron extends StatelessWidget {
  const SettingsChevron({super.key});

  @override
  Widget build(BuildContext context) {
    return const GlowLineIcon(
      GlowIconShape.chevronRight,
      size: 18,
      strokeWidth: 2,
      color: GlowColors.inkMuted,
    );
  }
}
