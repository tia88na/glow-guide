import 'package:flutter/material.dart';

import 'face_geometry.dart';

/// Draws the "ghost" makeup guide on top of the camera preview.
///
/// Phase 1 draws the eyeliner lash line, the wing, and an optional blush zone.
/// Phase 3 replaces the hand-picked polygons here with zone definitions loaded
/// from JSON.
class GuidePainter extends CustomPainter {
  GuidePainter({
    required this.landmarks,
    required this.imageSize,
    this.showBlush = false,
    this.showMesh = false,
  });

  /// Landmarks in rotated-frame pixels, or null when no face is tracked.
  final List<Offset>? landmarks;

  /// Size of the rotated camera frame the landmarks belong to.
  final Size imageSize;

  final bool showBlush;

  /// Debug: draw every landmark, to check tracking.
  final bool showMesh;

  @override
  void paint(Canvas canvas, Size size) {
    final points = landmarks;
    if (points == null || points.length < 468) return;

    final face = FaceProjection(
      landmarks: points,
      imageSize: imageSize,
      canvasSize: size,
    );

    // Stroke width is a fraction of the eye width, not a fixed pixel value.
    // This is what keeps the guide looking right at any zoom level.
    final strokeWidth = face.eyeWidth * 0.07;

    if (showMesh) {
      final dot = Paint()..color = const Color(0xFF5FD08C);
      for (var i = 0; i < points.length; i++) {
        canvas.drawCircle(face.point(i), 1.6, dot);
      }
    }

    if (showBlush) {
      _fillZone(canvas, face.points(FaceLandmarks.rightCheekZone));
      _fillZone(canvas, face.points(FaceLandmarks.leftCheekZone));
    }

    _drawLiner(
      canvas: canvas,
      face: face,
      lashLine: FaceLandmarks.rightEyeUpperLash,
      outerCorner: FaceLandmarks.rightEyeOuterCorner,
      innerCorner: FaceLandmarks.rightEyeInnerCorner,
      lowerOuter: FaceLandmarks.rightEyeLowerOuter,
      strokeWidth: strokeWidth,
    );

    _drawLiner(
      canvas: canvas,
      face: face,
      lashLine: FaceLandmarks.leftEyeUpperLash,
      outerCorner: FaceLandmarks.leftEyeOuterCorner,
      innerCorner: FaceLandmarks.leftEyeInnerCorner,
      lowerOuter: FaceLandmarks.leftEyeLowerOuter,
      strokeWidth: strokeWidth,
    );
  }

  void _drawLiner({
    required Canvas canvas,
    required FaceProjection face,
    required List<int> lashLine,
    required int outerCorner,
    required int innerCorner,
    required int lowerOuter,
    required double strokeWidth,
  }) {
    final lash = face.points(lashLine);
    final tip = face.wingTip(
      outerCorner: outerCorner,
      innerCorner: innerCorner,
      lowerOuter: lowerOuter,
    );

    final path = Path()..moveTo(lash.first.dx, lash.first.dy);
    for (var i = 1; i < lash.length; i++) {
      path.lineTo(lash[i].dx, lash[i].dy);
    }

    final wing = Path()
      ..moveTo(lash.first.dx, lash.first.dy)
      ..lineTo(tip.dx, tip.dy);

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = strokeWidth
      ..color = const Color(0xFFFF7E63).withValues(alpha: 0.45);

    final dashed = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth * 0.35
      ..color = const Color(0xFFFFFFFF);

    canvas.drawPath(path, glow);
    canvas.drawPath(wing, glow);
    canvas.drawPath(path, dashed);
    canvas.drawPath(wing, dashed);

    // Start dot at the inner corner, end ring at the wing tip.
    canvas.drawCircle(lash.last, strokeWidth * 0.45, Paint()..color = Colors.white);
    canvas.drawCircle(
      tip,
      strokeWidth * 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 0.22
        ..color = Colors.white,
    );
  }

  void _fillZone(Canvas canvas, List<Offset> polygon) {
    if (polygon.length < 3) return;
    final path = Path()..moveTo(polygon.first.dx, polygon.first.dy);
    for (var i = 1; i < polygon.length; i++) {
      path.lineTo(polygon[i].dx, polygon[i].dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFE58A94).withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  @override
  bool shouldRepaint(covariant GuidePainter old) =>
      old.landmarks != landmarks ||
      old.imageSize != imageSize ||
      old.showBlush != showBlush ||
      old.showMesh != showMesh;
}
