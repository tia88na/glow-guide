import 'package:material_ui/material_ui.dart';

import '../theme/glow_colors.dart';
import 'glow_line_icon.dart';

/// A choice in a row of chips: dark when chosen, white with a hairline
/// otherwise. Filters above a list, or one option out of a few.
class GlowFilterChip extends StatelessWidget {
  const GlowFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.dot = false,
    this.count,
    this.exclusive = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// A green mark before the label, such as the tick of "Hazır".
  final GlowIconShape? icon;

  /// A terracotta dot before the label: the chip is about what is missing.
  final bool dot;

  /// A number after the label, in a lighter weight: "Eksik 4".
  final int? count;

  /// Whether choosing this chip unchooses the others of its row, so a
  /// screen reader can say it is one choice out of several.
  final bool exclusive;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final count = this.count;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 13.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : GlowColors.ink,
        );
    final hasLead = icon != null || dot;

    final pill = DecoratedBox(
      decoration: ShapeDecoration(
        color: selected ? GlowColors.night : GlowColors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? GlowColors.night : GlowColors.outlineStrong,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(hasLead ? 12 : 15, 8, 15, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              GlowLineIcon(
                icon,
                size: 14,
                strokeWidth: 3,
                color: selected
                    ? GlowColors.scanGreenBright
                    : GlowColors.success,
              ),
              const SizedBox(width: 6),
            ] else if (dot) ...[
              SizedBox.square(
                dimension: 7,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected
                        ? GlowColors.progressOnNight
                        : GlowColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 7),
            ],
            Text(label, style: style),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text(
                '$count',
                style: style?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: selected
                      ? GlowColors.onNightSoft
                      : GlowColors.inkFaint,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    // The pill's words stay out of the screen reader's way; the label says
    // it all, and the ink well adds the tap and focus actions.
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: exclusive ? true : null,
      label: count == null ? label : '$label, $count',
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        // The tap area is taller than the pill. The chip turns dark when
        // chosen; a ripple spilling past the pill would only look off.
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            widthFactor: 1,
            child: ExcludeSemantics(child: pill),
          ),
        ),
      ),
    );
  }
}
