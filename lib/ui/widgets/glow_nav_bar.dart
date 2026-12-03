import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/glow_strings.dart';
import '../theme/glow_colors.dart';
import 'glow_line_icon.dart';

/// The app's main sections, in the order of the bottom bar.
enum GlowTab {
  home(GlowIconShape.home),
  looks(GlowIconShape.sparkle),
  products(GlowIconShape.lipstick),
  eyeGuide(GlowIconShape.eye);

  const GlowTab(this.icon);

  final GlowIconShape icon;

  String label(GlowStrings s) => switch (this) {
        home => s.tabHome,
        looks => s.tabLooks,
        products => s.tabProducts,
        eyeGuide => s.tabEyeGuide,
      };
}

/// Dark bar floating over the bottom of the main screens, the open section
/// on a light pill. Design B ("Vitrin") on the canvas.
class GlowNavBar extends StatelessWidget {
  const GlowNavBar({super.key, required this.selected, this.onSelected});

  final GlowTab selected;

  /// Called with the tab tapped, the open one included.
  final ValueChanged<GlowTab>? onSelected;

  /// Height at normal text size. Larger text makes the bar a little taller.
  static const height = 64.0;

  static const _padding = 6.0;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;

    // Labels follow the text size up to 1.3× and are then shrunk to fit,
    // so the four tabs always share one row.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.night,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: GlowColors.night.withValues(alpha: 0.28),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: height - 2 * _padding),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, tab) in GlowTab.values.indexed) ...[
                    if (index > 0) const SizedBox(width: 4),
                    Expanded(
                      child: _NavItem(
                        tab: tab,
                        selected: tab == selected,
                        onTap: onSelected == null ? null : () => onSelected(tab),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [GlowNavBar] for a scaffold's bottom slot: 16 from the sides, floating 20
/// above the bottom edge, or just above the system's gesture or button bar
/// where that is taller.
///
/// Use it with `extendBody: true`. The page then runs on behind the bar, and
/// the scaffold gives the page a bottom padding as tall as the bar and its
/// margin, so the end of the page can scroll clear of it. Being in the
/// bottom slot rather than over the page, the bar also keeps messages (snack
/// bars) opening above it instead of covering it.
class GlowFloatingNavBar extends StatelessWidget {
  const GlowFloatingNavBar({super.key, required this.selected, this.onSelected});

  final GlowTab selected;

  /// Called with the tab tapped, the open one included.
  final ValueChanged<GlowTab>? onSelected;

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(20.0, MediaQuery.paddingOf(context).bottom + 8);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom),
      child: GlowNavBar(selected: selected, onSelected: onSelected),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.selected, this.onTap});

  final GlowTab tab;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11,
          height: 1.25,
          letterSpacing: 0,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? GlowColors.ink : GlowColors.onNightSoft,
        );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? GlowColors.blush : const Color(0x00000000),
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: selected ? null : Colors.white.withValues(alpha: 0.12),
          highlightColor: const Color(0x00000000),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GlowLineIcon(
                  tab.icon,
                  size: 22,
                  color: selected
                      ? GlowColors.accentDeep
                      : GlowColors.onNightSoft,
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tab.label(GlowStrings.of(context)),
                    maxLines: 1,
                    style: style,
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
