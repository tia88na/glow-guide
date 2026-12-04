import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/face_scan_progress.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../l10n/scanning_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/dashed_path.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/text_measure.dart';
import '../../widgets/whole_words_text.dart';
import 'scan_camera_placeholder.dart';

/// The face scan while it runs: the camera over the whole screen, darkened
/// around an oval for the face, a ring round the oval that fills as the
/// traits are found, and a sheet that names each trait as it comes. When
/// the room is too dark the ring turns to an amber dashed line and the
/// sheet says what to do. Design A ("Tam ekran") on the canvas.
///
/// The screen shows [progress] and nothing more: the camera side runs the
/// scan, passes each new progress in, and moves on to the scan result once
/// [FaceScanProgress.isComplete].
class FaceScanScreen extends StatelessWidget {
  const FaceScanScreen({
    super.key,
    required this.progress,
    this.cameraView,
    this.onExit,
    this.onPickMyself,
  });

  final FaceScanProgress progress;

  /// The camera picture, filling the screen as a photo would (cropped, not
  /// stretched). Until there is one a drawn face stands in.
  final Widget? cameraView;

  /// The cross at the top; it closes the screen when this is null.
  final VoidCallback? onExit;

  /// "Kendim seçeyim": the user picks the traits by hand. The button is
  /// disabled while this is null.
  final VoidCallback? onPickMyself;

  /// How far the camera runs on under the sheet, so the sheet's round
  /// corners show the picture behind them.
  static const _underSheet = 32.0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowCameraSystemBars,
      child: Scaffold(
        backgroundColor: const Color(0xFF171214),
        body: LayoutBuilder(
          builder: (context, screen) {
            final statusScale = _statusScale(context, screen.biggest);
            return Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => _cameraArea(
                      context,
                      constraints.biggest,
                      statusScale,
                    ),
                  ),
                ),
                _Sheet(
                  progress: progress,
                  onPickMyself: onPickMyself,
                  maxHeight: _sheetRoom(context, screen.biggest, statusScale),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The most the sheet may take of [screen]. The oval comes first: the
  /// sheet leaves it at least [_ovalShare] of the screen's height, and
  /// scrolls what does not fit. It never takes more than [_sheetShare] of
  /// the screen, nor less than [_sheetLeast] above the bottom inset, unless
  /// the oval would be shorter than [_ovalLeast]; "Kendim seçeyim" always
  /// stays.
  static double _sheetRoom(
    BuildContext context,
    Size screen,
    double statusScale,
  ) {
    final room = _ovalAndSheet(context, screen, statusScale);
    final oval = (screen.height * _ovalShare).clamp(150.0, 300.0);
    final bottom = _Sheet.bottomPadding(MediaQuery.paddingOf(context).bottom);
    final most = screen.height * _sheetShare;
    final least = math.min(most, _sheetLeast + bottom);
    final sheet = (room - oval).clamp(least, most);
    return math.max(
      _sheetFloor(context, screen),
      math.min(sheet, room - _ovalLeast),
    );
  }

  /// How much the status grows with large text on [screen]: as much as
  /// [_Status.textScales] allows, and less where the oval would otherwise
  /// be shorter than [_ovalLeast] over the least the sheet takes.
  static double _statusScale(BuildContext context, Size screen) {
    final floor = _sheetFloor(context, screen);
    return _Status.textScales.firstWhere(
      (scale) => _ovalAndSheet(context, screen, scale) - floor >= _ovalLeast,
      orElse: () => _Status.textScales.last,
    );
  }

  /// The height the oval and the sheet share on [screen]: all of it but
  /// the status over the oval and the room for the note under it.
  static double _ovalAndSheet(
    BuildContext context,
    Size screen,
    double statusScale,
  ) {
    final statusWidth = math.max(0.0, screen.width - 2 * _Status.side);
    return screen.height -
        MediaQuery.paddingOf(context).top -
        _statusGap -
        _Status.tallest(context, statusWidth, statusScale) -
        _statusToOval -
        _belowOval;
  }

  /// The least the sheet takes: "Kendim seçeyim" and the room round it.
  static double _sheetFloor(BuildContext context, Size screen) =>
      _Sheet.topPadding +
      _Sheet.buttonGap +
      _PickMyselfButton.height(
        context,
        screen.width - 2 * _Sheet.sidePadding,
      ) +
      _Sheet.bottomPadding(MediaQuery.paddingOf(context).bottom);

  static const _ovalShare = 0.3;
  static const _ovalLeast = 100.0;
  static const _sheetShare = 0.6;
  static const _sheetLeast = 190.0;

  /// From the top inset to the status.
  static const _statusGap = 12.0;

  /// From the status to the oval.
  static const _statusToOval = 28.0;

  /// From the oval to the sheet: room for the note under it.
  static const _belowOval = 42.0;

  Widget _cameraArea(BuildContext context, Size area, double statusScale) {
    final topInset = MediaQuery.paddingOf(context).top;
    final statusTop = topInset + _statusGap;
    final statusWidth = math.max(0.0, area.width - 2 * _Status.side);
    final ovalTop = statusTop +
        _Status.tallest(context, statusWidth, statusScale) +
        _statusToOval;
    final ovalBottom = area.height - _belowOval;
    // As tall as the room allows, in the canvas's proportions (256 by 352),
    // and never wider than most of the screen.
    final rx = math.max(
      24.0,
      math.min((ovalBottom - ovalTop) / 2 / _ovalAspect, area.width * 0.36),
    );
    final ry = rx * _ovalAspect;
    final oval = Rect.fromCenter(
      center: Offset(area.width / 2, (ovalTop + ovalBottom) / 2),
      width: 2 * rx,
      height: 2 * ry,
    );
    final cameraView = this.cameraView;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          top: 0,
          right: 0,
          bottom: -_underSheet,
          child: Stack(
            fit: StackFit.expand,
            children: [
              cameraView ??
                  ScanCameraPlaceholder(
                    oval: oval,
                    showPoints: progress.faceFound && !progress.lowLight,
                    dark: progress.lowLight,
                  ),
              IgnorePointer(child: _Mask(oval: oval, progress: progress)),
            ],
          ),
        ),
        Positioned(
          left: 16,
          top: topInset + 6,
          child: _ExitButton(onPressed: onExit),
        ),
        Positioned(
          left: _Status.side,
          right: _Status.side,
          top: statusTop,
          child: _Status(progress: progress, maxTextScale: statusScale),
        ),
      ],
    );
  }

  static const _ovalAspect = 352 / 256;
}

/// The darkened picture around the oval, and the ring on it.
class _Mask extends StatelessWidget {
  const _Mask({required this.oval, required this.progress});

  final Rect oval;
  final FaceScanProgress progress;

  @override
  Widget build(BuildContext context) {
    final fraction = progress.found.length / FaceTrait.values.length;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: fraction),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => CustomPaint(
        painter: _MaskPainter(
          oval: oval,
          fraction: value,
          lowLight: progress.lowLight,
        ),
      ),
    );
  }
}

class _MaskPainter extends CustomPainter {
  const _MaskPainter({
    required this.oval,
    required this.fraction,
    required this.lowLight,
  });

  final Rect oval;

  /// Share of the ring filled, from the top clockwise.
  final double fraction;

  final bool lowLight;

  static const _found = Color(0xFF6CD39B);
  static const _amber = Color(0xFFF5C46B);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addOval(oval),
      Paint()..color = const Color(0x940F0B0C),
    );

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    if (lowLight) {
      canvas.drawPath(
        dashedPath(Path()..addOval(oval), dash: 9, gap: 8),
        line
          ..color = _amber
          ..strokeWidth = 3,
      );
      return;
    }
    canvas.drawOval(
      oval,
      Paint()
        ..color = const Color(0x59FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    if (fraction > 0) {
      canvas.drawArc(
        oval,
        -math.pi / 2,
        2 * math.pi * fraction,
        false,
        line
          ..color = _found
          ..strokeWidth = 4,
      );
    }
  }

  @override
  bool shouldRepaint(_MaskPainter oldDelegate) =>
      oldDelegate.oval != oval ||
      oldDelegate.fraction != fraction ||
      oldDelegate.lowLight != lowLight;
}

/// The cross at the top left, glass on the dark picture.
class _ExitButton extends StatelessWidget {
  const _ExitButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed ?? () => Navigator.maybePop(context),
      tooltip: GlowStrings.of(context).scanning.exit,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: const Color(0x24FFFFFF),
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0x3DFFFFFF)),
      ),
      icon: const GlowLineIcon(GlowIconShape.close, size: 20, strokeWidth: 2),
    );
  }
}

/// What the user should do now, over the picture: a title and a line.
class _Status extends StatelessWidget {
  const _Status({required this.progress, required this.maxTextScale});

  final FaceScanProgress progress;

  /// The most the status grows with large text: one of [textScales].
  final double maxTextScale;

  /// Room kept on each side, clear of the cross.
  static const side = 70.0;

  static const _iconSize = 24.0;
  static const _iconGap = 8.0;

  /// The status is large already and lies over the picture: with large
  /// text it grows at most 1.5 times, and on a short screen a step less at
  /// a time, so the oval keeps its room.
  static const textScales = [1.5, 1.4, 1.3, 1.2, 1.1, 1.0];

  /// The height of the tallest thing the status can say on [width], grown
  /// at most [maxScale] with large text, so the oval under it stays where
  /// it is as the status changes.
  static double tallest(BuildContext context, double width, double maxScale) {
    final s = GlowStrings.of(context).scanning;
    final title = _titleStyle(context);
    final line = _lineStyle(context);
    final scaler =
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: maxScale);
    double height(String text, TextStyle style, double room) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textAlign: TextAlign.center,
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout(maxWidth: math.max(1.0, room));
      final value = painter.height;
      painter.dispose();
      return value;
    }

    final withIcon = width - _iconSize - _iconGap;
    return [
      height(s.holdStill, title, width) +
          math.max(
            height(s.fewSeconds, line, width),
            height(s.almostDone, line, width),
          ),
      height(s.noFaceTitle, title, width) + height(s.noFaceText, line, width),
      math.max(height(s.lowLightTitle, title, withIcon), _iconSize) +
          height(s.lowLightText, line, width),
    ].reduce(math.max) + 4;
  }

  static TextStyle _titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!.copyWith(
            fontSize: 28,
            height: 1.1,
            letterSpacing: -0.28,
            color: Colors.white,
          );

  static TextStyle _lineStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge!.copyWith(
            height: 1.4,
            color: const Color(0xFFE9DFD9),
          );

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context).scanning;
    final (title, line) = progress.lowLight
        ? (s.lowLightTitle, s.lowLightText)
        : !progress.faceFound
            ? (s.noFaceTitle, s.noFaceText)
            : (
                s.holdStill,
                progress.found.length * 2 >= FaceTrait.values.length
                    ? s.almostDone
                    : s.fewSeconds,
              );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (progress.lowLight) ...[
                  const GlowLineIcon(
                    GlowIconShape.sunLow,
                    size: _iconSize,
                    strokeWidth: 2,
                    color: _MaskPainter._amber,
                  ),
                  const SizedBox(width: _iconGap),
                ],
                Flexible(
                  child: WholeWordsText(
                    title,
                    textAlign: TextAlign.center,
                    style: _titleStyle(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              line,
              textAlign: TextAlign.center,
              style: _lineStyle(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sheet under the picture: the traits as they are found, or what to
/// do about the light, and "Kendim seçeyim".
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.progress,
    required this.onPickMyself,
    required this.maxHeight,
  });

  final FaceScanProgress progress;
  final VoidCallback? onPickMyself;

  /// Beyond this the sheet scrolls rather than squeeze the oval.
  final double maxHeight;

  static const topPadding = 18.0;
  static const sidePadding = 20.0;

  /// Over "Kendim seçeyim".
  static const buttonGap = 8.0;

  /// With less room than this for the traits or the light, the sheet keeps
  /// only "Kendim seçeyim" rather than show a sliver of them.
  static const _contentLeast = 48.0;

  /// Under "Kendim seçeyim", above the bottom inset.
  static double bottomPadding(double bottomInset) =>
      math.max(16, bottomInset + 8);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: GlowColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            sidePadding,
            topPadding,
            sidePadding,
            bottomPadding(bottomInset),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: LayoutBuilder(
                  builder: (context, constraints) =>
                      constraints.maxHeight < _contentLeast
                          ? const SizedBox.shrink()
                          : SingleChildScrollView(
                              // Both contents are laid out and the sheet
                              // takes the taller one, so it keeps its height
                              // when the light changes. Each keeps the room
                              // of the most it can say, so the sheet keeps
                              // it as the scan goes on, too.
                              child: IndexedStack(
                                index: progress.lowLight ? 1 : 0,
                                sizing: StackFit.passthrough,
                                children: [
                                  _Reading(progress: progress),
                                  _NeedsLight(progress: progress),
                                ],
                              ),
                            ),
                ),
              ),
              const SizedBox(height: buttonGap),
              Center(child: _PickMyselfButton(onPressed: onPickMyself)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The scan going well: the title, the count, the bar and the four tiles.
class _Reading extends StatelessWidget {
  const _Reading({required this.progress});

  final FaceScanProgress progress;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context).scanning;
    final text = Theme.of(context).textTheme;
    final found = progress.found.length;
    final total = FaceTrait.values.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: WholeWordsText(s.title, style: text.titleLarge),
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: s.foundSpoken(found, total),
              excludeSemantics: true,
              child: Text(
                '$found$nbsp/$nbsp$total',
                style: text.titleMedium?.copyWith(
                  fontSize: 14,
                  color: GlowColors.inkFaint,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Bar(fraction: found / total, color: GlowColors.primary),
        const SizedBox(height: 14),
        _TraitGrid(progress: progress),
      ],
    );
  }
}

/// The scan waiting for light: what to do, what it has found so far, and
/// the bar at a standstill.
class _NeedsLight extends StatelessWidget {
  const _NeedsLight({required this.progress});

  final FaceScanProgress progress;

  static const _card = Color(0xFFFBEFD9);
  static const _tile = Color(0xFFF6DFB3);
  static const _icon = Color(0xFF9A6510);
  static const _words = Color(0xFF7A4F0A);

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context).scanning;
    final text = Theme.of(context).textTheme;
    final found = progress.found;
    final paragraphStyle = text.bodyMedium?.copyWith(height: 1.45);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _tile,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const GlowLineIcon(
                      GlowIconShape.bulb,
                      strokeWidth: 1.8,
                      color: _icon,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.lightTitle,
                        style: text.titleMedium?.copyWith(color: _words),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        s.lightText,
                        style: text.bodyMedium?.copyWith(
                          height: 1.45,
                          color: _words,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          // Whatever the scan has found when the light goes, the paragraph
          // takes the room of the longest it could be.
          child: IndexedStack(
            children: [
              _paragraph(s, found, paragraphStyle),
              for (final other in _anyFound)
                _paragraph(s, other, paragraphStyle),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Bar(
          fraction: found.length / FaceTrait.values.length,
          color: GlowColors.onNightSoft,
        ),
      ],
    );
  }

  /// Every set of traits the scan can have found.
  static final _anyFound = [
    for (var set = 0; set < 1 << FaceTrait.values.length; set++)
      [
        for (final (bit, trait) in FaceTrait.values.indexed)
          if (set & 1 << bit != 0) trait,
      ],
  ];

  /// What the scan has found, then what waits for the light.
  static Widget _paragraph(
    ScanningStrings s,
    List<FaceTrait> found,
    TextStyle? style,
  ) {
    final waiting = [
      for (final trait in FaceTrait.values)
        if (!found.contains(trait) && trait.readsColour) trait,
    ];
    return Text.rich(
      TextSpan(
        children: [
          if (found.isNotEmpty)
            TextSpan(
              text: '${s.traitsFound(found)} ',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: GlowColors.ink,
              ),
            ),
          TextSpan(text: s.waitsForLight(waiting)),
        ],
      ),
      style: style,
    );
  }
}

/// The thin progress bar under the title; the count beside the title says
/// it to a screen reader.
class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          height: 6,
          child: ColoredBox(
            color: const Color(0xFFE8DCD4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: fraction.clamp(0.0, 1.0)),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: value,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where each trait stands, on a tile each.
enum _TileState { found, looking, waiting }

/// The four traits in two columns, the tiles of a row as tall as each
/// other. When a word one of them could show is too wide for half the
/// sheet, as "Combination" is on a narrow phone, each tile takes a row of
/// its own. The choice does not wait for the word: the sheet keeps its
/// shape while the scan runs.
class _TraitGrid extends StatelessWidget {
  const _TraitGrid({required this.progress});

  final FaceScanProgress progress;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final current = progress.current;
    final tiles = [
      for (final trait in FaceTrait.values)
        _TraitTile(
          trait: trait,
          value: _value(s, trait),
          state: progress.has(trait)
              ? _TileState.found
              : trait == current && progress.faceFound && !progress.lowLight
                  ? _TileState.looking
                  : _TileState.waiting,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - _gap) / 2;
        if (!_TraitTile.wordsFit(context, half)) {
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
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += 2) ...[
              if (i > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tiles[i]),
                    const SizedBox(width: _gap),
                    Expanded(child: tiles[i + 1]),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  String? _value(GlowStrings s, FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => progress.faceShape?.label(s),
        FaceTrait.eyeShape => progress.eyeShape?.label(s),
        FaceTrait.skinType => progress.skinType?.label(s),
        FaceTrait.undertone => progress.undertone?.label(s),
      };
}

class _TraitTile extends StatelessWidget {
  const _TraitTile({
    required this.trait,
    required this.value,
    required this.state,
  });

  final FaceTrait trait;
  final String? value;
  final _TileState state;

  static const _padding = 10.0;
  static const _border = 1.0;
  static const _iconBox = 36.0;
  static const _iconGap = 10.0;

  static String label(GlowStrings s, FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => s.scan.faceShape,
        FaceTrait.eyeShape => s.scan.eyeShape,
        FaceTrait.skinType => s.scan.skinType,
        FaceTrait.undertone => s.scan.undertone,
      };

  static TextStyle _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium!;

  static TextStyle _valueStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium!.copyWith(
            fontSize: 14.5,
            height: 1.3,
          );

  /// Every value the scan can find for [trait].
  static List<String> values(GlowStrings s, FaceTrait trait) =>
      switch (trait) {
        FaceTrait.faceShape => [
            for (final shape in FaceShape.values) shape.label(s),
          ],
        FaceTrait.eyeShape => [
            for (final shape in EyeShape.values) shape.label(s),
          ],
        FaceTrait.skinType => [
            for (final type in SkinType.values) type.label(s),
          ],
        FaceTrait.undertone => [
            for (final tone in Undertone.values) tone.label(s),
          ],
      };

  /// Whether every word a tile can show, whichever trait the scan finds,
  /// fits on a line of a tile [width] wide. The tick after a found value
  /// goes down a line when the value fills its own.
  static bool wordsFit(BuildContext context, double width) {
    final s = GlowStrings.of(context);
    final room = width - 2 * (_padding + _border) - _iconBox - _iconGap;
    final base = DefaultTextStyle.of(context).style;
    final label = base.merge(_labelStyle(context));
    final value = base.merge(_valueStyle(context));
    bool fits(String text, TextStyle style, double room) =>
        widestWord(context, text, style) <= room;

    return [
          for (final trait in FaceTrait.values) _TraitTile.label(s, trait),
        ].every((text) => fits(text, label, room)) &&
        fits('${s.scanning.looking}...', value, room) &&
        fits(s.scanning.waiting, value, room) &&
        [
          for (final trait in FaceTrait.values) ..._TraitTile.values(s, trait),
        ].every((text) => fits(text, value, room));
  }

  /// A found value with its tick.
  static Widget _found(String value, TextStyle style) => Text.rich(
        TextSpan(
          children: [
            TextSpan(text: value),
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: 5),
                child: GlowLineIcon(
                  GlowIconShape.check,
                  size: 14,
                  strokeWidth: 2.8,
                  color: GlowColors.successText,
                ),
              ),
            ),
          ],
        ),
        style: style,
      );

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final waiting = state == _TileState.waiting;
    final icon = switch (trait) {
      FaceTrait.faceShape => GlowIconShape.faceOval,
      FaceTrait.eyeShape => GlowIconShape.eye,
      FaceTrait.skinType => GlowIconShape.droplet,
      FaceTrait.undertone => GlowIconShape.sun,
    };
    final valueStyle = _valueStyle(context);
    final waitingStyle = valueStyle.copyWith(
      fontWeight: FontWeight.w500,
      color: GlowColors.inkFaint,
    );

    final Widget status = switch (state) {
      _TileState.found => _found(value ?? '', valueStyle),
      _TileState.looking => _LookingText(
          s.scanning.looking,
          style: valueStyle.copyWith(color: GlowColors.accentDeep),
        ),
      _TileState.waiting => Text(s.scanning.waiting, style: waitingStyle),
    };

    return MergeSemantics(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        constraints: const BoxConstraints(minHeight: 62),
        padding: const EdgeInsets.symmetric(horizontal: _padding, vertical: 9),
        decoration: BoxDecoration(
          color: waiting ? const Color(0xFFFBF8F6) : GlowColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            width: _border,
            color: state == _TileState.looking
                ? GlowColors.primary
                : GlowColors.outline,
          ),
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: _iconBox,
                height: _iconBox,
                decoration: BoxDecoration(
                  color: GlowColors.blushSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: GlowLineIcon(
                  icon,
                  size: 18,
                  strokeWidth: 1.8,
                  color: GlowColors.accentDeep,
                ),
              ),
            ),
            const SizedBox(width: _iconGap),
            Expanded(
              // The tile keeps the room of the tallest thing it can say, so
              // it keeps its height as the scan finds the trait. What it
              // says now sits in the middle of that room, level with the
              // tile beside it.
              child: IndexedStack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  for (final line in [
                    status,
                    for (final value in values(s, trait))
                      _found(value, valueStyle),
                    Text('${s.scanning.looking}...', style: valueStyle),
                    Text(s.scanning.waiting, style: waitingStyle),
                  ])
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label(s, trait), style: _labelStyle(context)),
                        const SizedBox(height: 1),
                        line,
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Bakılıyor" with three dots that light up in turn; still dots when the
/// phone asks for less motion. A screen reader hears the word alone.
class _LookingText extends StatefulWidget {
  const _LookingText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  State<_LookingText> createState() => _LookingTextState();
}

class _LookingTextState extends State<_LookingText>
    with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _blink.stop();
    } else if (!_blink.isAnimating) {
      _blink.repeat();
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  /// A dot's opacity at [phase] of its cycle: dim, up to full at 40 %, dim
  /// again from 80 %.
  static double _opacity(double phase) {
    final t = phase % 1;
    if (t < 0.4) return 0.25 + 0.75 * Curves.easeInOut.transform(t / 0.4);
    if (t < 0.8) {
      return 1 - 0.75 * Curves.easeInOut.transform((t - 0.4) / 0.4);
    }
    return 0.25;
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.style.color ?? GlowColors.accentDeep;
    final still = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _blink,
        builder: (context, _) => Text.rich(
          TextSpan(
            children: [
              TextSpan(text: widget.text),
              for (var i = 0; i < 3; i++)
                TextSpan(
                  text: '.',
                  style: TextStyle(
                    color: still
                        ? color
                        : color.withValues(
                            alpha: _opacity(_blink.value - i / 6),
                          ),
                  ),
                ),
            ],
          ),
          style: widget.style,
        ),
      ),
    );
  }
}

/// "Kendim seçeyim", at the foot of the sheet.
class _PickMyselfButton extends StatelessWidget {
  const _PickMyselfButton({required this.onPressed});

  final VoidCallback? onPressed;

  static const _padding = 14.0;
  static const _iconSize = 17.0;
  static const _iconGap = 8.0;

  static TextStyle _textStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleMedium!
      .copyWith(fontSize: 15, fontWeight: FontWeight.w600);

  /// How tall the button is on a sheet [width] wide: its label may take
  /// two lines with large text. A tap target is never under 48.
  static double height(BuildContext context, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: GlowStrings.of(context).scanning.pickMyself,
        style: DefaultTextStyle.of(context).style.merge(_textStyle(context)),
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(
        maxWidth: math.max(1.0, width - 2 * _padding - _iconSize - _iconGap),
      );
    final value = painter.height;
    painter.dispose();
    return math.max(48, value + 4);
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: GlowColors.inkSoft,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: _padding),
        textStyle: _textStyle(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GlowLineIcon(
            GlowIconShape.pencil,
            size: _iconSize,
            strokeWidth: 1.9,
          ),
          const SizedBox(width: _iconGap),
          Flexible(
            child: Text(
              GlowStrings.of(context).scanning.pickMyself,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
