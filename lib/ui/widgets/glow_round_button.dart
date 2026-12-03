import 'package:material_ui/material_ui.dart';

import '../l10n/glow_strings.dart';
import '../theme/glow_colors.dart';
import 'glow_line_icon.dart';

/// White circle with a thin outline and a line icon, 44 across: the buttons
/// at the top of a page.
class GlowRoundButton extends StatelessWidget {
  const GlowRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.iconSize = 20,
    this.strokeWidth = 2,
  });

  final GlowIconShape icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double iconSize;
  final double strokeWidth;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(size),
        minimumSize: const Size.square(size),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: GlowColors.surface,
        foregroundColor: GlowColors.ink,
        side: const BorderSide(color: GlowColors.outlineStrong),
      ),
      icon: GlowLineIcon(icon, size: iconSize, strokeWidth: strokeWidth),
    );
  }
}

/// [GlowRoundButton] with an arrow that closes the page, at the top left of
/// a page that opens over another.
class GlowBackButton extends StatelessWidget {
  const GlowBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowRoundButton(
      icon: GlowIconShape.arrowBack,
      tooltip: GlowStrings.of(context).back,
      onPressed: () => Navigator.maybePop(context),
    );
  }
}
