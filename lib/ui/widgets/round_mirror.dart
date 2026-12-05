import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/glow_colors.dart';

// The round mirror of the step screen and of the brow and lip guides: a
// ring round a circle, chips sitting on the ring, and the share of
// something done drawn along it.

/// Where the ring and the mirror sit in their square, as on the canvas: the
/// ring's centre line at 168 of 350 from the middle, the mirror 312 across.
const mirrorRingRadius = 168 / 350;
const mirrorShare = 312 / 350;

/// Centres [child] on the ring's line at height [top].
class OnMirrorRing extends StatelessWidget {
  const OnMirrorRing({super.key, required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: top,
      child: FractionalTranslation(
        translation: const Offset(0, -0.5),
        child: Center(child: child),
      ),
    );
  }
}

/// The track round the mirror, and the share of the step's time gone,
/// clockwise from the top with a knob at its end.
class MirrorRingPainter extends CustomPainter {
  MirrorRingPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width * mirrorRingRadius;
    final width = math.max(4.0, size.width * 6 / 350);
    Paint line(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(centre, radius, line(GlowColors.outlineStrong));
    final value = progress.value;
    if (value <= 0) return;

    final sweep = 2 * math.pi * value;
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      line(GlowColors.primary),
    );
    final angle = sweep - math.pi / 2;
    final knob = centre + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas
      ..drawCircle(knob, 7, Paint()..color = Colors.white)
      ..drawCircle(
        knob,
        7,
        Paint()
          ..color = GlowColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(MirrorRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// A pill sitting on the ring: white with a hairline, or dark.
class MirrorRingChip extends StatelessWidget {
  const MirrorRingChip({
    super.key,
    required this.children,
    this.semanticLabel,
    this.leading,
    this.dark = false,
  });

  final List<InlineSpan> children;

  /// What a screen reader says; null keeps the chip out of its way.
  final String? semanticLabel;

  final Widget? leading;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: dark ? Colors.white : GlowColors.ink,
          fontFeatures: const [ui.FontFeature.tabularFigures()],
        );

    final chip = DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? GlowColors.night : GlowColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: dark ? null : Border.all(color: GlowColors.outlineStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 30),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            leading == null ? 13 : 10,
            5,
            13,
            5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading, const SizedBox(width: 6)],
              Flexible(
                child: Text.rich(
                  TextSpan(children: children),
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final semanticLabel = this.semanticLabel;
    if (semanticLabel == null) return ExcludeSemantics(child: chip);
    return Semantics(label: semanticLabel, excludeSemantics: true, child: chip);
  }
}
