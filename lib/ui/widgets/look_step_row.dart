import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../data/look_text.dart';
import '../l10n/glow_strings.dart';
import '../theme/glow_colors.dart';
import '../theme/glow_theme.dart';
import 'dashed_circle.dart';
import 'glow_line_icon.dart';

/// Where a step stands, as a list of a look's steps shows it.
enum LookStepState {
  /// Finished.
  done,

  /// To do next, while the look is underway.
  next,

  /// Open on the step screen.
  current,

  /// Still to come.
  upcoming,

  /// The user owns nothing for it, so it is skipped.
  noProduct,
}

/// One step in a list of a look's steps: its number, title and time, and
/// where it stands. The look page lists them; the step screen's list opens
/// one on a tap.
class LookStepRow extends StatelessWidget {
  const LookStepRow({
    super.key,
    required this.number,
    required this.step,
    required this.state,
    this.onTap,
  });

  final int number;
  final LookStep step;
  final LookStepState state;

  /// Opens the step; null leaves the row still.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final seconds = step.estimatedSeconds;
    final highlighted =
        state == LookStepState.next || state == LookStepState.current;
    final faded =
        state == LookStepState.done || state == LookStepState.noProduct;

    final titleStyle = text.bodyMedium?.copyWith(
      fontSize: highlighted ? 14.5 : 14,
      height: 1.3,
      fontWeight:
          state == LookStepState.done ? FontWeight.w500 : FontWeight.w600,
      color: faded ? GlowColors.inkFaint : GlowColors.ink,
    );
    final timeStyle = text.labelMedium?.copyWith(
      fontWeight: highlighted ? FontWeight.w600 : null,
      color: highlighted ? GlowColors.ink : GlowColors.inkFaint,
    );
    final spoken = [
      s.step.stepNumber(number),
      step.title,
      if (seconds != null) stepDurationSpoken(s, seconds),
      switch (state) {
        LookStepState.done => s.step.rowDone,
        LookStepState.next => s.step.rowNext,
        LookStepState.current => s.step.rowCurrent,
        LookStepState.upcoming => null,
        LookStepState.noProduct => s.step.rowNoProduct,
      },
    ].nonNulls.join(', ');

    // With large text the time joins the title's lines instead of keeping a
    // column of its own, so a long word gets the row's width and stays whole.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final time = seconds == null
        ? null
        : Text(stepDuration(s, seconds), style: timeStyle);

    Widget row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: highlighted ? 48 : 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            _StepBadge(number: number, state: state),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(step.title, style: titleStyle),
                  if (state == LookStepState.next)
                    _Tag(
                      s.step.tagNext,
                      background: GlowColors.blushSoft,
                      foreground: GlowColors.accentDeep,
                    ),
                  if (state == LookStepState.current)
                    _Tag(
                      s.step.tagCurrent,
                      background: GlowColors.blushSoft,
                      foreground: GlowColors.accentDeep,
                    ),
                  if (state == LookStepState.noProduct)
                    _Tag(
                      s.step.tagNoProduct,
                      background: GlowColors.divider,
                      foreground: GlowColors.inkSoft,
                    ),
                  if (stacked && time != null) time,
                ],
              ),
            ),
            if (!stacked && time != null) ...[
              const SizedBox(width: 10),
              time,
            ],
          ],
        ),
      ),
    );

    final card = highlighted
        ? BoxDecoration(
            color: GlowColors.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: glowCardShadow,
          )
        : null;
    final onTap = this.onTap;
    if (onTap != null) {
      // A clear layer over the card for the splash, so the card's shadow is
      // painted whole rather than cut to the row's rectangle.
      row = Material(
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: row),
      );
    }
    if (card != null) row = DecoratedBox(decoration: card, child: row);

    return Semantics(
      label: spoken,
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: row,
    );
  }
}

/// The step's number in a circle: a tick once done, terracotta when next or
/// open, dashed when the user owns nothing for it.
class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.number, required this.state});

  final int number;
  final LookStepState state;

  @override
  Widget build(BuildContext context) {
    // Grows with the text size, so a large number still fits.
    final size = MediaQuery.textScalerOf(context).scale(26).clamp(26.0, 40.0);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 12.5,
          height: 1,
          fontWeight: FontWeight.w700,
        );
    Text numberText(Color color) =>
        Text('$number', style: style?.copyWith(color: color));

    final Widget badge = switch (state) {
      LookStepState.done => const DecoratedBox(
          decoration: BoxDecoration(
            color: GlowColors.success,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: GlowLineIcon(
              GlowIconShape.check,
              size: 13,
              strokeWidth: 3,
              color: Colors.white,
            ),
          ),
        ),
      LookStepState.next || LookStepState.current => DecoratedBox(
          decoration: const BoxDecoration(
            color: GlowColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(child: numberText(Colors.white)),
        ),
      LookStepState.upcoming => DecoratedBox(
          decoration: BoxDecoration(
            color: GlowColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: GlowColors.outlineStrong),
          ),
          child: Center(child: numberText(GlowColors.ink)),
        ),
      LookStepState.noProduct => CustomPaint(
          painter: const DashedCirclePainter(
            color: GlowColors.inkMuted,
            dashes: 12,
          ),
          child: Center(child: numberText(GlowColors.inkFaint)),
        ),
    };

    return SizedBox.square(dimension: size, child: badge);
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.background, required this.foreground});

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontSize: 11,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
        ),
      ),
    );
  }
}
