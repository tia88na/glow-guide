import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'text_measure.dart';

/// A [Text] that comes out smaller than the screen's text size asks,
/// rather than cut a word in two, when its widest word is wider than the
/// room it gets: "Merhaba" beside the gear, or "Champagne" in half a row,
/// with the largest text on a narrow phone. It shrinks only as far as that
/// word needs and never below the normal size, and its lines still break
/// between words.
class WholeWordsText extends StatelessWidget {
  const WholeWordsText(
    String this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.width,
  }) : span = null;

  /// Text in more than one style. Its words are measured in [style], so
  /// the spans should not be larger than it.
  const WholeWordsText.rich(
    InlineSpan this.span, {
    super.key,
    this.style,
    this.textAlign,
    this.width,
  }) : data = null;

  final String? data;
  final InlineSpan? span;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// The room the text gets, when its parent knows it. Without it the text
  /// finds its room with a [LayoutBuilder], which cannot go where a parent
  /// asks for its intrinsic size: a card in a row of cards of one height
  /// ([IntrinsicHeight]) passes its width here instead.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final width = this.width;
    if (width != null) return _text(_scalerFor(context, width));
    return LayoutBuilder(
      builder: (context, constraints) =>
          _text(_scalerFor(context, constraints.maxWidth)),
    );
  }

  Widget _text(TextScaler textScaler) {
    final span = this.span;
    return span == null
        ? Text(
            data!,
            style: style,
            textAlign: textAlign,
            textScaler: textScaler,
          )
        : Text.rich(
            span,
            style: style,
            textAlign: textAlign,
            textScaler: textScaler,
          );
  }

  /// The screen's text scaler, or a smaller one under which the widest word
  /// takes no more than [width].
  TextScaler _scalerFor(BuildContext context, double width) {
    final screen = MediaQuery.textScalerOf(context);
    if (!width.isFinite) return screen;
    final style = DefaultTextStyle.of(context).style.merge(this.style);
    final text = data ??
        span!.toPlainText(
          includeSemanticsLabels: false,
          includePlaceholders: false,
        );
    double widest(TextScaler scaler) =>
        widestWord(context, text, style, textScaler: scaler);

    final asked = widest(screen);
    if (asked <= width) return screen;
    final size = style.fontSize ?? 14;
    final screenFactor = screen.scale(size) / size;
    final normal = math.min(1.0, screenFactor);
    // Down in proportion first; glyphs do not shrink exactly so, so step
    // down from there until the word fits.
    var factor = math.max(normal, screenFactor * width / asked);
    while (factor > normal && widest(TextScaler.linear(factor)) > width) {
      factor = math.max(normal, factor * 0.97);
    }
    return TextScaler.linear(factor);
  }
}
