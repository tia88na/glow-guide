import 'package:material_ui/material_ui.dart';

import '../l10n/glow_strings.dart';
import '../theme/glow_colors.dart';
import 'glow_line_icon.dart';
import 'glow_round_button.dart';

/// The heart that saves a look or takes it off the saved ones: a white
/// circle, 44 across, its heart filled while the look is saved.
class SaveHeartButton extends StatelessWidget {
  const SaveHeartButton({
    super.key,
    required this.saved,
    this.onPressed,
    this.floating = false,
  });

  final bool saved;
  final VoidCallback? onPressed;

  static const size = GlowRoundButton.size;

  /// On a picture or a card: a soft shadow, where the buttons at the top of
  /// a page have a thin outline.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);

    final button = IconButton(
      onPressed: onPressed,
      // What a tap does: "Kaydet", "Kaydettiklerimden çıkar".
      tooltip: saved ? s.saved.unsave : s.saved.save,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(size),
        minimumSize: const Size.square(size),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: GlowColors.surface,
        foregroundColor: GlowColors.ink,
        side: floating
            ? BorderSide.none
            : const BorderSide(color: GlowColors.outlineStrong),
      ),
      icon: GlowLineIcon(
        GlowIconShape.heart,
        size: 20,
        strokeWidth: saved ? 1.6 : 1.9,
        color: saved ? GlowColors.primary : GlowColors.ink,
        fillColor: saved ? GlowColors.primary : null,
      ),
    );
    if (!floating) return button;
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x1F261D1A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: button,
    );
  }
}
