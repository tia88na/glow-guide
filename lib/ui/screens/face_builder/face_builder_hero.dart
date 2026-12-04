import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/face_scan_progress.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../widgets/dashed_path.dart';
import '../../widgets/face_outline.dart';
import '../../widgets/mannequin_face.dart';
import '../../widgets/text_measure.dart';

/// The drawn face of "Yüzünü kur" with the traits picked so far. On the eye
/// shape's tab it comes close to the eyes. On the face shape's tab, notes
/// on it point at what marks the shape picked; on the undertone's, at the
/// earrings in the metal that suits it.
class FaceBuilderHero extends StatelessWidget {
  const FaceBuilderHero({
    super.key,
    required this.tab,
    this.faceShape,
    this.eyeShape,
    this.skinType,
    this.undertone,
  });

  /// The trait whose tab is open.
  final FaceTrait tab;

  final FaceShape? faceShape;
  final EyeShape? eyeShape;
  final SkinType? skinType;
  final Undertone? undertone;

  /// The face from the top of the hair to the neck, and the eyes with the
  /// brows, in the drawing's units.
  static const _faceFocus = Rect.fromLTRB(20, 70, 370, 440);
  static const _eyeFocus = Rect.fromLTRB(112, 190, 278, 266);

  /// The part of the drawing to show on [tab]'s tab in a picture of
  /// [size]: all of the part in focus, grown to the picture's proportions.
  static Rect viewportFor(FaceTrait tab, Size size) {
    final focus = tab == FaceTrait.eyeShape ? _eyeFocus : _faceFocus;
    if (size.isEmpty) return focus;
    final aspect = size.width / size.height;
    return focus.width / focus.height < aspect
        ? Rect.fromCenter(
            center: focus.center,
            width: focus.height * aspect,
            height: focus.height,
          )
        : Rect.fromCenter(
            center: focus.center,
            width: focus.width,
            height: focus.width / aspect,
          );
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final traits = [
      faceShape?.phrase(s),
      eyeShape?.phrase(s),
      skinType?.phrase(s),
      undertone?.phrase(s),
    ].nonNulls.toList();
    final still = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return TweenAnimationBuilder<Rect?>(
            tween: RectTween(end: viewportFor(tab, size)),
            duration: still ? Duration.zero : const Duration(milliseconds: 420),
            curve: Curves.easeInOutCubic,
            builder: (context, viewport, _) {
              final view = viewport ?? viewportFor(tab, size);
              final notes = _notes(s, view, size);
              return Stack(
                fit: StackFit.expand,
                children: [
                  MannequinFace(
                    viewport: view,
                    faceShape: faceShape,
                    eyeShape: eyeShape,
                    skinType: skinType,
                    undertone: undertone,
                    earrings: undertone != null,
                    semanticLabel: s.faceBuilder.preview(traits),
                  ),
                  IgnorePointer(
                    child: ExcludeSemantics(
                      child: AnimatedSwitcher(
                        duration: still
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        child: notes ?? const SizedBox.expand(),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// The notes on the face for the open tab, placed for the part of the
  /// drawing in [view] shown at [size]; null when the tab has none.
  _Notes? _notes(GlowStrings s, Rect view, Size size) {
    final scale = math.max(
      size.width / view.width,
      size.height / view.height,
    );
    Offset place(Offset point) => Offset(
          (point.dx - view.center.dx) * scale + size.width / 2,
          (point.dy - view.center.dy) * scale + size.height / 2,
        );
    // On a big picture the notes sit on the face, as on the canvas. On a
    // small one, as on a small phone or with large text, a note there
    // would hide the features, so it goes beside the face where there is
    // room, and is not set larger with the text.
    final roomy = scale >= 0.7;

    final faceShape = this.faceShape;
    final undertone = this.undertone;
    if (tab == FaceTrait.faceShape && faceShape != null) {
      double half(double y) => FaceOutline.halfWidth(faceShape, y);
      final chin = place(FaceOutline.chin(faceShape));
      final lines = <(Offset, Offset)>[];
      final List<_Spot> lineSpots;
      var lineNoteOptional = false;
      if (faceShape == FaceShape.longOval) {
        // How long the face is, from its top to the chin.
        final top = place(
          Offset(FaceOutline.centreX, FaceOutline.top(faceShape)),
        );
        lines.add((top, chin));
        lineSpots = [
          (anchor: top.translate(0, -10), side: _Side.above, leader: null),
        ];
      } else {
        // How wide the face is where its shape shows: the forehead, the
        // cheeks under the eyes, and for a square face the jaw too, above
        // the lips.
        final levels = switch (faceShape) {
          FaceShape.oval || FaceShape.heart => const [186.0],
          FaceShape.round || FaceShape.diamond => const [274.0],
          FaceShape.square => const [186.0, 330.0],
          FaceShape.longOval => const <double>[],
        };
        for (final y in levels) {
          lines.add((
            place(Offset(FaceOutline.centreX - half(y), y)),
            place(Offset(FaceOutline.centreX + half(y), y)),
          ));
        }
        final (start, end) = lines.first;
        final middle = Offset((start.dx + end.dx) / 2, start.dy);
        lineSpots = [
          if (!roomy) ...[
            (anchor: end.translate(10, 0), side: _Side.right, leader: null),
            (anchor: start.translate(-10, 0), side: _Side.left, leader: null),
          ],
          // Over a line on the forehead; on one under the eyes, which a
          // note over it would hide. On a small picture a note there
          // would hide them all the same, so it is left out if there is
          // no room beside the face.
          if (levels.first < 230)
            (anchor: middle.translate(0, -10), side: _Side.above, leader: null)
          else if (roomy)
            (anchor: middle, side: _Side.centre, leader: null),
        ];
        lineNoteOptional = !roomy && levels.first >= 230;
      }
      final chinNote = s.faceBuilder.chinNote(faceShape);
      return _Notes(
        key: ValueKey(faceShape),
        size: size,
        roomy: roomy,
        lines: lines,
        dot: chinNote == null ? null : chin,
        pills: [
          (
            text: s.faceBuilder.faceNote(faceShape),
            spots: lineSpots,
            optional: lineNoteOptional,
          ),
          if (chinNote != null)
            (
              text: chinNote,
              optional: false,
              spots: [
                (
                  anchor: chin.translate(30, 9),
                  side: _Side.right,
                  leader: (chin.translate(4, 2), chin.translate(30, 9)),
                ),
              ],
            ),
        ],
      );
    }
    if (tab == FaceTrait.undertone && undertone != null) {
      final hoop = place(MannequinFace.leftHoopBottom(faceShape));
      final end = hoop.translate(-16, 21);
      return _Notes(
        key: ValueKey(undertone),
        size: size,
        roomy: roomy,
        lines: const [],
        pills: [
          (
            text: s.faceBuilder.metal(undertone),
            optional: false,
            spots: [
              // Beside the earring on a small picture, clear of the jaw.
              if (!roomy)
                (
                  anchor: hoop.translate(-10, -4),
                  side: _Side.left,
                  leader: null,
                ),
              (
                anchor: end,
                side: _Side.below,
                leader: (hoop.translate(-2, 2), end),
              ),
            ],
          ),
        ],
      );
    }
    return null;
  }
}

/// Where a note sits by its anchor: above it, on its right, below it, on
/// its left, or on it.
enum _Side { above, right, below, left, centre }

/// A place for a note: its anchor, the side of the anchor it is on, and a
/// line that leads to it there, if any.
typedef _Spot = ({Offset anchor, _Side side, (Offset, Offset)? leader});

/// A note and the places it may go, the best first; an optional one is
/// left out where none of them has room for it.
typedef _Pill = ({String text, List<_Spot> spots, bool optional});

/// Notes on the drawn face, in the picture's pixels: dashed lines that
/// measure it, a dot on the chin, and the notes, each in the first of its
/// places where it is all inside the picture, with the line that leads to
/// it there. Beside the face a note may take two lines.
class _Notes extends StatelessWidget {
  const _Notes({
    super.key,
    required this.size,
    required this.roomy,
    required this.lines,
    this.dot,
    required this.pills,
  });

  /// The picture's size.
  final Size size;

  /// Whether the picture is big enough for the notes to sit on the face.
  final bool roomy;

  final List<(Offset, Offset)> lines;
  final Offset? dot;
  final List<_Pill> pills;

  /// The least room between a note and the picture's edge.
  static const _margin = 8.0;

  @override
  Widget build(BuildContext context) {
    // The notes are a picture's labels; what they say is also said under
    // the choices, at the screen's text size.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: roomy ? 1.3 : 1,
      child: Builder(
        builder: (context) {
          final placed = [
            for (final pill in pills)
              if (_place(context, pill) case (final note, final leader))
                (pill.text, note, leader),
          ];
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _MarksPainter(
                  lines: lines,
                  dot: dot,
                  leaders: [for (final (_, _, leader) in placed) ?leader],
                ),
              ),
              for (final (text, note, _) in placed)
                Positioned(
                  left: note.left,
                  top: note.top,
                  width: note.width,
                  child: _NotePill(text),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Where [pill] goes, and the line that leads to it there: the first of
  /// its places where it is all inside the picture; failing that, the
  /// last, kept inside, or nowhere for an optional note.
  (Rect, (Offset, Offset)?)? _place(BuildContext context, _Pill pill) {
    final inside = (Offset.zero & size).deflate(_margin);

    Rect? noteAt(_Spot spot, {bool anyhow = false}) {
      final (:anchor, :side, leader: _) = spot;
      final room = switch (side) {
        _Side.right => inside.right - anchor.dx,
        _Side.left => anchor.dx - inside.left,
        _Side.above || _Side.below || _Side.centre => inside.width,
      };
      final note = _NotePill.measure(context, pill.text, room) ??
          (anyhow
              ? _NotePill.measure(context, pill.text, double.infinity)
              : null);
      if (note == null) return null;
      return switch (side) {
            _Side.above => anchor.translate(-note.width / 2, -note.height),
            _Side.right => anchor.translate(0, -note.height / 2),
            _Side.below => anchor.translate(-note.width / 2, 0),
            _Side.left => anchor.translate(-note.width, -note.height / 2),
            _Side.centre =>
              anchor.translate(-note.width / 2, -note.height / 2),
          } &
          note;
    }

    for (final spot in pill.spots) {
      final note = noteAt(spot);
      if (note != null &&
          note.left >= inside.left &&
          note.top >= inside.top &&
          note.right <= inside.right &&
          note.bottom <= inside.bottom) {
        return (note, spot.leader);
      }
    }
    if (pill.optional) return null;
    final last = pill.spots.last;
    final note = noteAt(last, anyhow: true)!;
    return (
      note.shift(
        Offset(
          note.left.clamp(
                inside.left,
                math.max(inside.left, inside.right - note.width),
              ) -
              note.left,
          note.top.clamp(
                inside.top,
                math.max(inside.top, inside.bottom - note.height),
              ) -
              note.top,
        ),
      ),
      last.leader,
    );
  }
}

class _NotePill extends StatelessWidget {
  const _NotePill(this.text);

  final String text;

  static const _padding = EdgeInsets.symmetric(horizontal: 11, vertical: 5);
  static const _minHeight = 28.0;

  static TextStyle _style(BuildContext context) =>
      DefaultTextStyle.of(context).style.merge(
            Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 12.5,
                  height: 1.2,
                ),
          );

  /// The note's size with its words on lines that fit in [maxWidth]; null
  /// when that would take more than two lines or cut a word in two.
  static Size? measure(BuildContext context, String text, double maxWidth) {
    final style = _style(context);
    final textWidth = maxWidth - _padding.horizontal;
    if (widestWord(context, text, style) > textWidth) return null;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textWidthBasis: TextWidthBasis.longestLine,
    )..layout(maxWidth: textWidth);
    final lines = painter.computeLineMetrics().length;
    final size = Size(
      painter.width.ceilToDouble() + _padding.horizontal,
      math.max(_minHeight, painter.height + _padding.vertical),
    );
    painter.dispose();
    return lines > 2 ? null : size;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: _minHeight),
      padding: _padding,
      decoration: BoxDecoration(
        color: GlowColors.surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E261D1A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      // In the middle of the pill's least height, as wide as its lines.
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          text,
          textAlign: TextAlign.center,
          textWidthBasis: TextWidthBasis.longestLine,
          style: _style(context),
        ),
      ),
    );
  }
}

class _MarksPainter extends CustomPainter {
  const _MarksPainter({
    required this.lines,
    required this.dot,
    required this.leaders,
  });

  final List<(Offset, Offset)> lines;
  final Offset? dot;
  final List<(Offset, Offset)> leaders;

  /// Half the length of the ticks at a line's ends.
  static const _tick = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    // White lines on a soft dark edge, so they show on skin and hair alike.
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.6
      ..color = const Color(0x33261D1A);
    final white = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6
      ..color = GlowColors.surface;

    final marks = Path();
    final dashes = Path();
    for (final (start, end) in lines) {
      final along = end - start;
      final across =
          Offset(-along.dy, along.dx) / math.max(along.distance, 1) * _tick;
      dashes.addPath(
        dashedPath(
          Path()
            ..moveTo(start.dx, start.dy)
            ..lineTo(end.dx, end.dy),
          dash: 5,
          gap: 4,
        ),
        Offset.zero,
      );
      for (final point in [start, end]) {
        marks
          ..moveTo((point - across).dx, (point - across).dy)
          ..lineTo((point + across).dx, (point + across).dy);
      }
    }
    for (final (start, end) in leaders) {
      marks
        ..moveTo(start.dx, start.dy)
        ..lineTo(end.dx, end.dy);
    }
    canvas
      ..drawPath(dashes, edge)
      ..drawPath(marks, edge)
      ..drawPath(dashes, white)
      ..drawPath(marks, white);

    final dot = this.dot;
    if (dot != null) {
      canvas
        ..drawCircle(dot, 4.5, Paint()..color = GlowColors.surface)
        ..drawCircle(
          dot,
          4.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = GlowColors.primary,
        );
    }
  }

  @override
  bool shouldRepaint(_MarksPainter oldDelegate) =>
      oldDelegate.lines != lines ||
      oldDelegate.dot != dot ||
      oldDelegate.leaders != leaders;
}
