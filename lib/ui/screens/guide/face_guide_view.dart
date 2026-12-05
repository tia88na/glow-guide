import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/face_guide.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../widgets/dashed_path.dart';
import '../../widgets/face_outline.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/mannequin_face.dart';
import '../../widgets/round_mirror.dart';
import '../../widgets/text_measure.dart';

/// Contour, blush and highlighter for the user's face shape, before and
/// after: the drawn face of that shape bare on one side of a line and made
/// up on the other, the line dragged across to compare. Under it, what each
/// of the three does for the shape, and "Yüzümde dene". "Neden böyle?"
/// opens a sheet that sets the face against a balanced oval. Design B
/// ("Önce ve sonra") on the canvas; the "Yüz" part of the guides tab.
class FaceGuideView extends StatelessWidget {
  const FaceGuideView({super.key, required this.profile, this.onTryOnFace});

  /// The scan's result: the guide is for its face shape.
  final FaceProfile profile;

  /// "Yüzümde dene": the camera, with the layers on the user's own face.
  final VoidCallback? onTryOnFace;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final shape = profile.faceShape;

    // The page runs on behind the floating bar of the guides tab, whose
    // scaffold pads the bottom for it.
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.paddingOf(context).bottom + 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(shape: shape),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 350 / 372,
            child: _BeforeAfter(shape: shape),
          ),
          const SizedBox(height: 12),
          _LayerTiles(shape: shape),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: onTryOnFace,
            child: GlowButtonLabel(
              s.guide.tryOnFace,
              icon: GlowIconShape.camera,
            ),
          ),
        ],
      ),
    );
  }
}

/// [style] as a Text sets it: on the default text style, and bold when the
/// phone asks for bold text. For measuring.
TextStyle _asSet(BuildContext context, TextStyle? style) {
  final set = DefaultTextStyle.of(context).style.merge(style);
  return MediaQuery.boldTextOf(context)
      ? set.merge(const TextStyle(fontWeight: FontWeight.bold))
      : set;
}

/// "Uzun oval yüzün" over "Önce ve sonra", with "Neden böyle?" beside the
/// title, or under it when the two do not fit on one line.
class _Heading extends StatelessWidget {
  const _Heading({required this.shape});

  final FaceShape shape;

  static TextStyle? _titleStyle(TextTheme text) =>
      text.headlineMedium?.copyWith(
        fontSize: 26,
        height: 1.12,
        letterSpacing: -0.39,
      );

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final title = Semantics(
      header: true,
      child: Text(s.guide.beforeAfter, style: _titleStyle(text)),
    );
    final link = _WhyLink(onPressed: () => _showWhy(context, shape));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.guide.yourFace(shape), style: text.titleSmall),
        const SizedBox(height: 2),
        LayoutBuilder(
          builder: (context, constraints) {
            final titleWidth = lineWidth(
              context,
              s.guide.beforeAfter,
              _asSet(context, _titleStyle(text)),
            );
            if (titleWidth + 12 + _WhyLink.widthFor(context) <=
                constraints.maxWidth) {
              return Row(children: [Expanded(child: title), link]);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title,
                // The link's own padding lines its icon up with the title.
                Transform.translate(
                  offset: const Offset(-_WhyLink.padding, 0),
                  child: link,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// "Neden böyle?" with an info sign, in the accent colour.
class _WhyLink extends StatelessWidget {
  const _WhyLink({required this.onPressed});

  final VoidCallback onPressed;

  static const padding = 4.0;
  static const _iconSize = 17.0;
  static const _iconGap = 5.0;

  static TextStyle? _style(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14);

  /// The link's width, as build lays it out.
  static double widthFor(BuildContext context) =>
      2 * padding +
      _iconSize +
      _iconGap +
      lineWidth(
        context,
        GlowStrings.of(context).guide.why,
        _asSet(context, _style(context)),
      );

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: GlowColors.accentDeep,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: padding),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: _style(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GlowLineIcon(
            GlowIconShape.info,
            size: _iconSize,
            strokeWidth: 2,
          ),
          const SizedBox(width: _iconGap),
          Text(GlowStrings.of(context).guide.why, maxLines: 1),
        ],
      ),
    );
  }
}

/// The drawn face of [shape] bare left of a white line and made up right
/// of it; dragging anywhere on the picture, or a tap, moves the line.
class _BeforeAfter extends StatefulWidget {
  const _BeforeAfter({required this.shape});

  final FaceShape shape;

  @override
  State<_BeforeAfter> createState() => _BeforeAfterState();
}

class _BeforeAfterState extends State<_BeforeAfter> {
  /// Where the line is, from the picture's left edge (0) to its right (1).
  var _split = 0.5;

  /// The face, as on the canvas: from the forehead to below the chin.
  static const _viewport = Rect.fromLTWH(36, 90, 318, 338);

  static const _handle = 44.0;

  /// How far a screen reader's swipe moves the line.
  static const _step = 0.1;

  void _moveTo(double x, double width) {
    if (width <= 0) return;
    setState(() => _split = (x / width).clamp(0.0, 1.0));
  }

  void _nudge(double by) =>
      setState(() => _split = (_split + by).clamp(0.0, 1.0));

  /// The made-up share of the picture, in percent.
  static int _madeUp(double split) => ((1 - split) * 100).round();

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final shape = widget.shape;
    final split = _split;

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: ColoredBox(
        color: const Color(0xFFEFE2DA),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final x = split * width;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (details) =>
                  _moveTo(details.localPosition.dx, width),
              onHorizontalDragUpdate: (details) =>
                  _moveTo(details.localPosition.dx, width),
              onTapUp: (details) => _moveTo(details.localPosition.dx, width),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Semantics(
                    image: true,
                    label: s.guide.beforeAfterPicture(shape),
                    excludeSemantics: true,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Each side keeps its pill: as the line passes over
                        // one, it goes with its side.
                        ClipRect(
                          clipper: _SideClipper(split, left: true),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              MannequinFace(
                                viewport: _viewport,
                                faceShape: shape,
                              ),
                              PositionedDirectional(
                                start: 12,
                                top: 12,
                                child: MirrorRingChip(
                                  children: [TextSpan(text: s.guide.before)],
                                ),
                              ),
                            ],
                          ),
                        ),
                        ClipRect(
                          clipper: _SideClipper(split, left: false),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              MannequinFace(
                                viewport: _viewport,
                                faceShape: shape,
                                faceGuide: true,
                                // The guide's blush in place of the
                                // drawing's own.
                                makeup: const MannequinMakeup(blush: 0),
                              ),
                              PositionedDirectional(
                                end: 12,
                                top: 12,
                                child: MirrorRingChip(
                                  dark: true,
                                  children: [TextSpan(text: s.guide.after)],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: x - 1,
                    top: 0,
                    bottom: 0,
                    width: 2,
                    child: const IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(color: Color(0x40261D1A), blurRadius: 6),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: x - _handle / 2,
                    top: 0,
                    bottom: 0,
                    width: _handle,
                    child: Center(
                      child: Semantics(
                        slider: true,
                        label: s.guide.divider,
                        value: s.guide.dividerValue(_madeUp(split)),
                        increasedValue: s.guide.dividerValue(
                          _madeUp((split - _step).clamp(0.0, 1.0)),
                        ),
                        decreasedValue: s.guide.dividerValue(
                          _madeUp((split + _step).clamp(0.0, 1.0)),
                        ),
                        onIncrease: () => _nudge(-_step),
                        onDecrease: () => _nudge(_step),
                        child: const _Handle(),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The left or right of a split picture, [split] of the way across.
class _SideClipper extends CustomClipper<Rect> {
  _SideClipper(this.split, {required this.left});

  final double split;
  final bool left;

  @override
  Rect getClip(Size size) {
    final x = size.width * split;
    return left
        ? Rect.fromLTRB(0, 0, x, size.height)
        : Rect.fromLTRB(x, 0, size.width, size.height);
  }

  @override
  bool shouldReclip(_SideClipper oldClipper) =>
      oldClipper.split != split || oldClipper.left != left;
}

/// The white knob on the line, with an arrow each way.
class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    const chevron = GlowLineIcon(
      GlowIconShape.chevronRight,
      size: 16,
      strokeWidth: 2.4,
      color: GlowColors.ink,
    );
    return SizedBox.square(
      dimension: _BeforeAfterState._handle,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x40261D1A),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.flip(flipX: true, child: chevron),
            chevron,
          ],
        ),
      ),
    );
  }
}

/// The colour of [layer]'s dot on its tile, and of its name, dark enough to
/// read on white (4.5 to 1).
(Color dot, Color name) _layerColours(FaceLayer layer) => switch (layer) {
      FaceLayer.contour => (const Color(0xFF6B4130), const Color(0xFF6B4130)),
      FaceLayer.blush => (const Color(0xFFB4483A), const Color(0xFFB4483A)),
      FaceLayer.highlight => (
          const Color(0xFF9A7A22),
          const Color(0xFF7E5F14),
        ),
    };

/// What each layer does for the shape, on three tiles side by side, or one
/// under the other when a word would not fit a third of the width.
class _LayerTiles extends StatelessWidget {
  const _LayerTiles({required this.shape});

  final FaceShape shape;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final nameStyle = _LayerTile.nameStyle(context);
    final effectStyle = _LayerTile.effectStyle(context);
    final tiles = [
      for (final layer in FaceLayer.values)
        _LayerTile(
          layer: layer,
          name: layer.label(s),
          effect: s.guide.layerEffect(shape, layer),
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final third = (constraints.maxWidth - 2 * _gap) / 3 -
            _LayerTile.padding.horizontal;
        final fits = tiles.every(
          (tile) =>
              _LayerTile.dotRoom +
                      widestWord(
                        context,
                        tile.name,
                        _asSet(context, nameStyle),
                      ) <=
                  third &&
              widestWord(
                    context,
                    tile.effect,
                    _asSet(context, effectStyle),
                  ) <=
                  third,
        );
        if (!fits) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, tile) in tiles.indexed) ...[
                if (index > 0) const SizedBox(height: _gap),
                tile,
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, tile) in tiles.indexed) ...[
                if (index > 0) const SizedBox(width: _gap),
                Expanded(child: tile),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LayerTile extends StatelessWidget {
  const _LayerTile({
    required this.layer,
    required this.name,
    required this.effect,
  });

  final FaceLayer layer;

  /// "Kontür".
  final String name;

  /// "Yüzü kısa gösterir".
  final String effect;

  static const padding = EdgeInsets.fromLTRB(10, 11, 10, 12);

  static const _dot = 10.0;
  static const _dotGap = 6.0;

  /// The width the dot takes before the name.
  static const dotRoom = _dot + _dotGap;

  static TextStyle? nameStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w700,
          );

  static TextStyle? effectStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 13,
            height: 1.3,
          );

  @override
  Widget build(BuildContext context) {
    final (dot, nameColour) = _layerColours(layer);

    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: glowCardShadow,
        ),
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox.square(
                    dimension: _dot,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: dot,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: _dotGap),
                  Flexible(
                    child: Text(
                      name,
                      style: nameStyle(context)?.copyWith(color: nameColour),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(effect, style: effectStyle(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Neden böyle?": why the layers go where they do on a face of [shape].
Future<void> _showWhy(BuildContext context, FaceShape shape) =>
    showModalBottomSheet<void>(
      context: context,
      // Long text with large letters takes more than the default 9/16 of
      // the screen; it scrolls when even that is not enough.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _WhySheet(shape: shape),
    );

class _WhySheet extends StatelessWidget {
  const _WhySheet({required this.shape});

  final FaceShape shape;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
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
                  Semantics(
                    header: true,
                    child: Text(
                      s.guide.why,
                      style: text.titleLarge?.copyWith(fontSize: 24),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(s.guide.whyText(shape), style: text.bodyLarge),
                  const SizedBox(height: 18),
                  _OvalCard(shape: shape),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.guide.gotIt),
          ),
        ],
      ),
    );
  }
}

/// The face against the balanced oval, and the key to the picture.
class _OvalCard extends StatelessWidget {
  const _OvalCard({required this.shape});

  final FaceShape shape;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final oval = shape == FaceShape.oval;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: glowCardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Semantics(
              image: true,
              label: s.guide.whyPicture(shape),
              child: SizedBox(
                width: 132,
                height: 198,
                child: CustomPaint(painter: _OvalDiagramPainter(shape)),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _KeyRow(
                      swatch: const _DashSwatch(),
                      text: oval ? s.guide.ovalIsYours : s.guide.balancedOval,
                    ),
                    if (!oval) ...[
                      const SizedBox(height: 14),
                      _KeyRow(
                        swatch: const _BlockSwatch(_OvalDiagramPainter.past),
                        text: s.guide.pastOval,
                      ),
                      const SizedBox(height: 14),
                      _KeyRow(
                        swatch: const _BlockSwatch(_OvalDiagramPainter.short),
                        text: s.guide.shortOfOval,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyRow extends StatelessWidget {
  const _KeyRow({required this.swatch, required this.text});

  final Widget swatch;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: swatch),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  height: 1.4,
                  color: GlowColors.ink,
                ),
          ),
        ),
      ],
    );
  }
}

class _BlockSwatch extends StatelessWidget {
  const _BlockSwatch(this.colour);

  final Color colour;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 18,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colour,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}

/// A short dashed line: the balanced oval's key.
class _DashSwatch extends StatelessWidget {
  const _DashSwatch();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 18,
      child: CustomPaint(painter: _DashPainter()),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawPath(
      dashedPath(
        Path()
          ..moveTo(1, y)
          ..lineTo(size.width - 1, y),
        dash: 4,
        gap: 3,
      ),
      Paint()
        ..color = GlowColors.accentDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

/// The face of a shape over the balanced oval, the difference between them
/// drawn twice as large as it is so it reads at a glance: brown where the
/// face runs past the oval, gold where it falls short of it. The oval face
/// is the oval itself.
class _OvalDiagramPainter extends CustomPainter {
  const _OvalDiagramPainter(this.shape);

  final FaceShape shape;

  /// Where the face runs past the oval.
  static const past = Color(0xFFA37A66);

  /// Where the face falls short of the oval.
  static const short = Color(0xFFEBCB86);

  static const _skin = Color(0xFFF6E3D6);
  static const _edge = Color(0xFF5A4D48);

  /// How much larger than it is the difference from the oval is drawn.
  static const _exaggeration = 2.0;

  /// The middle of the face, which the difference is drawn out from.
  static const _centre = Offset(FaceOutline.centreX, 260);

  static final _faces = <FaceShape, Path>{};

  static Path _face(FaceShape shape) => _faces[shape] ??= shape ==
          FaceShape.oval
      ? FaceOutline.of(shape)
      : _exaggerated(FaceOutline.of(shape), FaceOutline.of(FaceShape.oval));

  /// [face] with its distance from [oval], measured out from [_centre],
  /// made [_exaggeration] times as large.
  static Path _exaggerated(Path face, Path oval) {
    final ovalRadius = _radiusAlong(oval);
    final path = Path();
    for (final (index, point) in _points(face, 240).indexed) {
      final offset = point - _centre;
      final r0 = ovalRadius(offset.direction);
      final out = _centre +
          Offset.fromDirection(
            offset.direction,
            r0 + _exaggeration * (offset.distance - r0),
          );
      if (index == 0) {
        path.moveTo(out.dx, out.dy);
      } else {
        path.lineTo(out.dx, out.dy);
      }
    }
    return path..close();
  }

  /// [count] points spread evenly along [path].
  static List<Offset> _points(Path path, int count) {
    final metric = path.computeMetrics().first;
    return [
      for (var i = 0; i < count; i++)
        metric.getTangentForOffset(metric.length * i / count)!.position,
    ];
  }

  /// How far [path] is from [_centre] in a direction, in radians.
  static double Function(double) _radiusAlong(Path path) {
    final samples = [
      for (final point in _points(path, 720))
        ((point - _centre).direction, (point - _centre).distance),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return (direction) {
      // The samples either side of the direction, round the circle.
      var after = samples.indexWhere((sample) => sample.$1 >= direction);
      if (after == -1) after = 0;
      final before = (after - 1) % samples.length;
      final (a, ra) = samples[before];
      final (b, rb) = samples[after];
      var gap = b - a;
      if (gap <= 0) gap += 2 * math.pi;
      var into = direction - a;
      if (into < 0) into += 2 * math.pi;
      return ra + (rb - ra) * (into / gap).clamp(0.0, 1.0);
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final face = _face(shape);
    final oval = FaceOutline.of(FaceShape.oval);
    final bounds =
        face.getBounds().expandToInclude(oval.getBounds()).inflate(3);
    final scale = math.min(
      size.width / bounds.width,
      size.height / bounds.height,
    );
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-bounds.center.dx, -bounds.center.dy)
      ..drawPath(oval, Paint()..color = short)
      ..drawPath(face, Paint()..color = _skin)
      ..save()
      ..clipPath(face)
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(bounds)
          ..addPath(oval, Offset.zero),
        Paint()..color = past,
      )
      ..restore()
      ..drawPath(
        face,
        Paint()
          ..color = _edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 / scale
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        dashedPath(oval, dash: 5 / scale, gap: 4 / scale),
        Paint()
          ..color = GlowColors.accentDeep
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 / scale,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_OvalDiagramPainter oldDelegate) =>
      oldDelegate.shape != shape;
}
