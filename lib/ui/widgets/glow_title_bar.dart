import 'package:material_ui/material_ui.dart';

import 'glow_round_button.dart';
import 'whole_words_text.dart';

/// The top of a page that opens over another: the back button at the
/// start, the page's name in the middle of the page.
class GlowTitleBar extends StatelessWidget {
  const GlowTitleBar({super.key, required this.title});

  final String title;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const GlowBackButton(),
        const SizedBox(width: _gap),
        Expanded(
          child: Semantics(
            header: true,
            child: WholeWordsText(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                  ),
            ),
          ),
        ),
        // As wide as the button, so the name sits in the page's middle.
        const SizedBox(width: _gap + GlowRoundButton.size),
      ],
    );
  }
}
