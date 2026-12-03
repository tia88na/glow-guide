import 'dart:math' as math;
import 'dart:ui';

/// [source] cut into dashes [dash] long with [gap] between them, along each
/// of its contours: stroke the result for a dashed outline.
Path dashedPath(Path source, {required double dash, required double gap}) {
  final dashed = Path();
  for (final contour in source.computeMetrics()) {
    for (var start = 0.0; start < contour.length; start += dash + gap) {
      dashed.addPath(
        contour.extractPath(start, math.min(start + dash, contour.length)),
        Offset.zero,
      );
    }
  }
  return dashed;
}
