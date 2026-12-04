import 'package:material_ui/material_ui.dart';

import 'glow_line_icon.dart';

/// A button's words with a line icon beside them, together in the middle of
/// the button. The words wrap rather than push the icon out of a narrow
/// button; the icon takes the button's colour.
class GlowButtonLabel extends StatelessWidget {
  const GlowButtonLabel(
    this.text, {
    super.key,
    required this.icon,
    this.iconFirst = true,
  });

  final String text;
  final GlowIconShape icon;

  /// The icon before the words ("Kamerayı aç"); false puts it after them,
  /// as an arrow that leads on ("Başlayalım").
  final bool iconFirst;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(width: 9);
    final glyph = GlowLineIcon(icon, size: 20, strokeWidth: 2);
    final words = Flexible(child: Text(text, textAlign: TextAlign.center));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: iconFirst ? [glyph, gap, words] : [words, gap, glyph],
    );
  }
}
