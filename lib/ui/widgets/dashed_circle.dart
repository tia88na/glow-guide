import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A circle drawn as a dashed line, over an optional fill: the empty place
/// of something the user does not have yet.
class DashedCirclePainter extends CustomPainter {
  const DashedCirclePainter({
    required this.color,
    this.fill,
    this.dashes = 16,
  });

  final Color color;
  final Color? fill;
  final int dashes;

  static const _strokeWidth = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_strokeWidth / 2);
    final fill = this.fill;
    if (fill != null) canvas.drawOval(rect, Paint()..color = fill);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    final sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, line);
    }
  }

  @override
  bool shouldRepaint(DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.fill != fill ||
      oldDelegate.dashes != dashes;
}
