import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Measuring text before laying it out, so a layout can make room for a word
// instead of breaking it in two.

/// The width [text] takes on one line in [style], with the screen's text
/// scaling or else [textScaler]. [style] is used as given: for a Text
/// widget's style, merge it into DefaultTextStyle.of(context).style first,
/// as Text does.
double lineWidth(
  BuildContext context,
  String text,
  TextStyle? style, {
  TextScaler? textScaler,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: textScaler ?? MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// The width of the widest word of [text], measured as [lineWidth] does:
/// the narrowest a line can be without cutting a word in two. Spaces part
/// the words; a no-break space keeps its two words together, as it does on
/// screen.
double widestWord(
  BuildContext context,
  String text,
  TextStyle? style, {
  TextScaler? textScaler,
}) =>
    text.split(RegExp(r'[ \n]')).fold(
          0.0,
          (widest, word) => math.max(
            widest,
            lineWidth(context, word, style, textScaler: textScaler),
          ),
        );
