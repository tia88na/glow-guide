import 'package:material_ui/material_ui.dart';

import '../theme/glow_colors.dart';
import 'glow_line_icon.dart';
import 'whole_words_text.dart';

/// Opens a [ChoiceSheet] made by [builder] and returns what the button the
/// user pressed closed it with; null when the sheet is closed without one.
Future<T?> showChoiceSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    // Lets long text take more than the default 9/16 of the screen; the
    // text scrolls when even that is not enough, the buttons stay.
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: GlowColors.surface,
    builder: builder,
  );
}

/// White bottom sheet that puts one question to the user: a tile with an
/// icon, a title, what the choice means, and the buttons under it, the main
/// one first. The camera permission and every delete confirmation are one.
/// The title comes out smaller rather than cut a long word in two.
class ChoiceSheet extends StatelessWidget {
  const ChoiceSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    required this.actions,
    this.tileColor = GlowColors.blushSoft,
    this.iconColor = GlowColors.accentDeep,
  });

  final GlowIconShape icon;
  final String title;

  /// What the sheet says under the title.
  final List<Widget> children;

  /// The buttons, the main one first.
  final List<Widget> actions;

  final Color tileColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 52,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: GlowLineIcon(
                          icon,
                          size: 26,
                          strokeWidth: 1.8,
                          color: iconColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    header: true,
                    child: WholeWordsText(
                      title,
                      style: text.titleLarge?.copyWith(
                        fontSize: 26,
                        height: 1.15,
                        letterSpacing: -0.26,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...children,
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          for (final (index, action) in actions.indexed) ...[
            if (index > 0) const SizedBox(height: 8),
            action,
          ],
        ],
      ),
    );
  }
}

/// The paragraph under a [ChoiceSheet]'s title.
class ChoiceSheetText extends StatelessWidget {
  const ChoiceSheetText(this.text, {super.key, this.secondary = false});

  final String text;

  /// A smaller, fainter line after the first paragraph.
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: EdgeInsets.only(top: secondary ? 8 : 0),
      child: Text(
        text,
        style: secondary
            ? style?.copyWith(
                fontSize: 14,
                height: 1.5,
                color: GlowColors.inkFaint,
              )
            : style?.copyWith(fontSize: 15.5, height: 1.5),
      ),
    );
  }
}

/// The way out of a [ChoiceSheet] when the main button leads on: plain
/// words in the middle, "Kamerasız devam et".
class ChoiceSheetTextButton extends StatelessWidget {
  const ChoiceSheetTextButton(this.text, {super.key, this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: GlowColors.inkSoft,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}
