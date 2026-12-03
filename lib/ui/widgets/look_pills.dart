import 'package:material_ui/material_ui.dart';

import '../l10n/glow_strings.dart';
import '../theme/glow_colors.dart';
import 'glow_line_icon.dart';
import 'whole_words_text.dart';

/// "Hazır" with a tick, or how many products are missing: the badge in the
/// corner of a look's picture.
class ReadinessPill extends StatelessWidget {
  const ReadinessPill({super.key, required this.missing});

  /// Number of product categories the user owns nothing in.
  final int missing;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final ready = missing == 0;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 11.5,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 9, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ready)
              const GlowLineIcon(
                GlowIconShape.check,
                size: 13,
                strokeWidth: 3,
                color: GlowColors.success,
              )
            else
              const SizedBox.square(
                dimension: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: GlowColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            Flexible(
              child: WholeWordsText(
                ready ? s.ready : s.productsMissing(missing),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "2/8 adım" on a dark pill: how far the user got in a look.
class ProgressPill extends StatelessWidget {
  const ProgressPill({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 11.5,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        );

    return Semantics(
      label: s.stepsProgressSpoken(done, total),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.night.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 5, 9, 5),
          child: Text(s.stepsProgress(done, total), style: style),
        ),
      ),
    );
  }
}
