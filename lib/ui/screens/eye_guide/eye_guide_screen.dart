import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/eye_guide.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/eye_close_up.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_nav_bar.dart';
import '../../widgets/whole_words_text.dart';

/// Eyeliner for the user's eyes: a close-up of the eye wearing a style,
/// with numbered pins where the two tips apply; the six eye shapes to
/// switch between; the styles that suit the shape, best first, in a row of
/// cards; and two sliders for how the user wants their face to look, which
/// turn and lengthen the wing. Design B ("Atölye") on the canvas.
///
/// The card at the start of the row is the style on the eye. Its arrow,
/// "Adım adım çiz", hands the style's steps to [onPractice].
class EyeGuideScreen extends StatefulWidget {
  const EyeGuideScreen({
    super.key,
    required this.profile,
    this.onPractice,
    this.onTabSelected,
  });

  /// The scan's result: the guide opens on its eye shape, which keeps a
  /// green dot among the six.
  final FaceProfile profile;

  /// "Adım adım çiz" on a style card: the style's steps on the shape shown,
  /// the wing changed for the sliders, as a look of their own.
  final ValueChanged<Look>? onPractice;

  /// A tab of the bottom bar.
  final ValueChanged<GlowTab>? onTabSelected;

  @override
  State<EyeGuideScreen> createState() => _EyeGuideScreenState();
}

class _EyeGuideScreenState extends State<EyeGuideScreen> {
  late EyeShape _shape = widget.profile.eyeShape;

  var _proportion = const FaceProportion();

  /// Index of the style card at the start of the row: the style on the eye.
  var _active = 0;

  /// The card a tap is scrolling to. While the row moves there, the cards
  /// it passes do not take over the eye.
  int? _goingTo;

  final _cards = ScrollController();

  /// The page, for the strip behind the status bar.
  final _page = ScrollController();

  /// The last [_Hero.growthFor] and what it was measured for, so a move of
  /// a slider or of the cards does not measure every caption again.
  (Object, double)? _growth;

  double _heroGrowth(BuildContext context, double width) {
    final key = (
      width,
      MediaQuery.paddingOf(context).top,
      MediaQuery.textScalerOf(context),
      MediaQuery.boldTextOf(context),
      GlowStrings.of(context),
      Theme.of(context).textTheme,
    );
    final last = _growth;
    if (last != null && last.$1 == key) return last.$2;
    final growth = _Hero.growthFor(context, width);
    _growth = (key, growth);
    return growth;
  }

  @override
  void initState() {
    super.initState();
    _cards.addListener(_cardsMoved);
  }

  @override
  void dispose() {
    _cards
      ..removeListener(_cardsMoved)
      ..dispose();
    _page.dispose();
    super.dispose();
  }

  void _cardsMoved() {
    if (_goingTo != null || !_cards.hasClients) return;
    final position = _cards.position;
    final card = (position.pixels / _cardStride(position.viewportDimension))
        .round()
        .clamp(0, _shape.rankedStyles.length - 1);
    if (card != _active) setState(() => _active = card);
  }

  void _chooseShape(EyeShape shape) {
    if (shape == _shape) return;
    setState(() {
      _shape = shape;
      _active = 0;
      _goingTo = null;
    });
    if (_cards.hasClients) _cards.jumpTo(0);
  }

  /// Brings card [index] to the start of the row.
  Future<void> _showCard(int index) async {
    setState(() => _active = index);
    if (!_cards.hasClients) return;
    final position = _cards.position;
    final target = (index * _cardStride(position.viewportDimension))
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _cards.jumpTo(target);
      return;
    }
    _goingTo = index;
    await _cards.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    // Done, or stopped by a drag: from here the row says which card is on
    // the eye again.
    if (_goingTo == index) _goingTo = null;
    if (mounted) _cardsMoved();
  }

  void _practice(EyelinerStyle style) => widget.onPractice?.call(
        eyelinerLook(GlowStrings.of(context), _shape, style, _proportion),
      );

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final shape = _shape;
    final style = shape.rankedStyles[_active].style;
    final proportion = _proportion;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        // The page runs on behind the floating bar.
        extendBody: true,
        bottomNavigationBar: GlowFloatingNavBar(
          selected: GlowTab.eyeGuide,
          onSelected: widget.onTabSelected,
        ),
        // No safe area at the top: the eye runs up under the status bar.
        body: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            // As on the canvas, 300 high on a 390 wide phone; taller when
            // large text needs the room for the caption over the brow.
            final growth = _heroGrowth(context, width);
            final heroHeight = width * 300 / 390 + growth;
            final statusBar = MediaQuery.paddingOf(context).top;
            // How far the page scrolls before the shape bar meets the
            // status bar.
            final barMeetsStatusBar = heroHeight - 16 - statusBar;

            final page = SingleChildScrollView(
              controller: _page,
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        right: 0,
                        height: heroHeight,
                        child: _Hero(
                          shape: shape,
                          style: style,
                          proportion: proportion,
                          viewport: _Hero.viewportFor(width, growth),
                        ),
                      ),
                      // The shape bar sits over the bottom of the eye.
                      Padding(
                        padding:
                            EdgeInsets.fromLTRB(16, heroHeight - 16, 16, 0),
                        child: _ShapeBar(
                          selected: shape,
                          scanned: widget.profile.eyeShape,
                          onSelected: _chooseShape,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: _pageInset),
                    child: _TipPair(tips: shape.tips(s)),
                  ),
                  const SizedBox(height: 12),
                  _StyleCards(
                    shape: shape,
                    active: _active,
                    viewportWidth: width,
                    controller: _cards,
                    onShow: _showCard,
                    onPractice: _practice,
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: _pageInset),
                    child: _ProportionCard(
                      proportion: proportion,
                      style: style,
                      onChanged: (value) =>
                          setState(() => _proportion = value),
                    ),
                  ),
                ],
              ),
            );

            return Stack(
              children: [
                page,
                // Once the eye has scrolled away, the status bar gets the
                // page's colour, so the clock never sits on the cards.
                Positioned(
                  left: 0,
                  top: 0,
                  right: 0,
                  height: statusBar,
                  child: IgnorePointer(
                    child: ListenableBuilder(
                      listenable: _page,
                      builder: (context, _) {
                        final offset = _page.hasClients ? _page.offset : 0.0;
                        final shown =
                            ((offset - barMeetsStatusBar) / 16).clamp(0.0, 1.0);
                        return ColoredBox(
                          color: GlowColors.background.withValues(alpha: shown),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Space between the page's cards and the screen's sides.
const _pageInset = 20.0;

/// Space between the style cards.
const _cardGap = 10.0;

/// Width of a style card: on a 390 wide phone 276, so the next card shows
/// a third of itself.
double _cardWidth(double viewportWidth) =>
    (viewportWidth - 114).clamp(220.0, 320.0).toDouble();

/// How far the row moves from one card to the next.
double _cardStride(double viewportWidth) =>
    _cardWidth(viewportWidth) + _cardGap;

/// A painter for [words] in [style] at [scaler], set as a Text here sets
/// them: on the default text style, and bold when the phone asks for bold
/// text.
TextPainter _textPainter(
  BuildContext context,
  String words,
  TextStyle? style,
  TextScaler scaler, {
  int? maxLines,
}) {
  var effective = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) {
    effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  return TextPainter(
    text: TextSpan(text: words, style: effective),
    textDirection: Directionality.of(context),
    textScaler: scaler,
    maxLines: maxLines,
    locale: Localizations.maybeLocaleOf(context),
  );
}

/// The eye, under the status bar, with the title over its brow.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.shape,
    required this.style,
    required this.proportion,
    required this.viewport,
  });

  final EyeShape shape;
  final EyelinerStyle style;
  final FaceProportion proportion;

  /// The part of the drawing to show (see [viewportFor]).
  final Rect viewport;

  /// A caption on a picture: it grows with the text size only so far, so
  /// it does not cover the eye.
  static const _captionMaxScale = 1.5;

  /// Between the status bar and the caption.
  static const _captionTop = 11.0;

  /// Between the caption and the screen's right side.
  static const _captionEnd = 16.0;

  /// Between the title and the line under it.
  static const _titleGap = 3.0;

  /// Before the former wing's key, beside the caption.
  static const _keyGap = 12.0;

  /// How far the key sits below the caption's top.
  static const _keyDrop = 2.0;

  /// Between the caption and the brow, at the least.
  static const _browClearance = 8.0;

  static TextStyle? _titleStyle(TextTheme text) =>
      text.headlineMedium?.copyWith(
        fontSize: 26,
        height: 1.1,
        letterSpacing: -0.26,
      );

  static TextStyle? _lineStyle(TextTheme text) => text.bodyMedium?.copyWith(
        fontSize: 13,
        height: 1.35,
        fontWeight: FontWeight.w500,
      );

  /// The line under the title: "Badem göz · Kedi gözü".
  static String _line(GlowStrings s, EyeShape shape, EyelinerStyle style) =>
      '${shape.phrase(s)} · ${style.label(s)}';

  /// How much taller than on the canvas the picture is on a screen [width]
  /// wide, so that the caption ends above the brow: nothing with the usual
  /// text size, more with large text on a narrow phone. Each shape's
  /// longest caption, with room kept for the former wing's key, is set
  /// against that shape's brow, so the page keeps its height while the
  /// shape, the style or the sliders change.
  static double growthFor(BuildContext context, double width) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _captionMaxScale);
    const canvas = EyeCloseUp.heroViewport;
    final scale = width / canvas.width;
    final top = MediaQuery.paddingOf(context).top + _captionTop;
    final room = width - _pageInset - _captionEnd;
    final key = _FormerWingKey.sizeFor(context, scaler);

    final title = _textPainter(
      context,
      s.eyeGuide.title,
      _titleStyle(text),
      scaler,
      maxLines: 1,
    )..layout();
    // Its FittedBox brings the title down to the room, on one line.
    double titleHeight(double room) =>
        title.height * math.min(1.0, room / title.width);

    var growth = 0.0;
    for (final shape in EyeShape.values) {
      final brow = (EyeCloseUp.browTop(shape) - canvas.top) * scale;
      for (final (:style, fit: _) in shape.rankedStyles) {
        final beside = style.hasWing ? _keyGap + key.width : 0.0;
        final line = _textPainter(
          context,
          _line(s, shape, style),
          _lineStyle(text),
          scaler,
        )..layout(maxWidth: room - beside);
        var caption = titleHeight(room - beside) + _titleGap + line.height;
        if (style.hasWing) caption = math.max(caption, _keyDrop + key.height);
        line.dispose();
        growth = math.max(growth, top + caption + _browClearance - brow);
      }
    }
    title.dispose();
    return growth;
  }

  /// The part of the drawing the picture shows on a screen [width] wide
  /// when it is [growth] taller than on the canvas: at the same scale,
  /// reaching higher above the brow.
  static Rect viewportFor(double width, double growth) {
    const canvas = EyeCloseUp.heroViewport;
    return Rect.fromLTRB(
      canvas.left,
      canvas.top - growth * canvas.width / width,
      canvas.right,
      canvas.bottom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final formerWing = EyeCloseUp.showsFormerWing(style, proportion);

    // Title first for a screen reader, then the picture.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ColoredBox(
        color: const Color(0xFFEECDB8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              sortKey: const OrdinalSortKey(1),
              child: EyeCloseUp(
                shape: shape,
                style: style,
                proportion: proportion,
                viewport: viewport,
                showPins: true,
                semanticLabel: s.eyeGuide
                    .eyePicture(shape, style, formerWing: formerWing),
              ),
            ),
            Positioned(
              left: _pageInset,
              top: MediaQuery.paddingOf(context).top + _captionTop,
              right: _captionEnd,
              // Laid out as growthFor measures it.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: _captionMaxScale,
                child: Semantics(
                  sortKey: const OrdinalSortKey(0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  s.eyeGuide.title,
                                  maxLines: 1,
                                  style: _titleStyle(text),
                                ),
                              ),
                            ),
                            const SizedBox(height: _titleGap),
                            Text(
                              _line(s, shape, style),
                              style: _lineStyle(text),
                            ),
                          ],
                        ),
                      ),
                      if (formerWing) ...[
                        const SizedBox(width: _keyGap),
                        const Padding(
                          padding: EdgeInsets.only(top: _keyDrop),
                          child: _FormerWingKey(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Önceki kanat": the key to the dashed outline on the eye.
class _FormerWingKey extends StatelessWidget {
  const _FormerWingKey();

  static const _padding = EdgeInsets.fromLTRB(10, 4, 11, 4);
  static const _minHeight = 30.0;
  static const _dash = 4.0;
  static const _dashGap = 2.0;

  /// Between the dashes and the words.
  static const _wordsGap = 7.0;

  static TextStyle? _wordsStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 12,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: GlowColors.ink,
          );

  /// The key's size with its words at [scaler], as build lays it out.
  static Size sizeFor(BuildContext context, TextScaler scaler) {
    final words = _textPainter(
      context,
      GlowStrings.of(context).eyeGuide.formerWing,
      _wordsStyle(context),
      scaler,
      maxLines: 1,
    )..layout();
    final size = Size(
      _padding.horizontal + 3 * _dash + 2 * _dashGap + _wordsGap + words.width,
      math.max(_minHeight, _padding.vertical + words.height),
    );
    words.dispose();
    return size;
  }

  @override
  Widget build(BuildContext context) {
    const dash = SizedBox(
      width: _dash,
      height: 2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.primary,
          borderRadius: BorderRadius.all(Radius.circular(1)),
        ),
      ),
    );

    // The picture's label already says what the dashes show.
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: _minHeight),
        padding: _padding,
        decoration: const ShapeDecoration(
          color: Color(0xE6FFFFFF),
          shape: StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dash,
            const SizedBox(width: _dashGap),
            dash,
            const SizedBox(width: _dashGap),
            dash,
            const SizedBox(width: _wordsGap),
            Text(
              GlowStrings.of(context).eyeGuide.formerWing,
              style: _wordsStyle(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// The six eye shapes on a white bar: one row, or two rows of three when
/// large text would not fit six across.
class _ShapeBar extends StatelessWidget {
  const _ShapeBar({
    required this.selected,
    required this.scanned,
    required this.onSelected,
  });

  final EyeShape selected;

  /// The scan's shape, marked with a green dot.
  final EyeShape scanned;

  final ValueChanged<EyeShape> onSelected;

  static const _inset = 6.0;

  /// The width of the longest line of the labels in [s]'s language, at
  /// [style].
  static double _widestLine(
    GlowStrings s,
    TextStyle style,
    TextDirection direction,
  ) {
    var widest = 0.0;
    for (final shape in EyeShape.values) {
      for (final line in s.eyeGuide.shapeOnBar(shape).split('\n')) {
        final painter = TextPainter(
          text: TextSpan(text: line, style: style),
          textDirection: direction,
          textScaler: TextScaler.noScaling,
          maxLines: 1,
        )..layout();
        widest = math.max(widest, painter.width);
        painter.dispose();
      }
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final words = DefaultTextStyle.of(context)
        .style
        .merge(_ShapeOption.labelStyle(context, selected: true));
    final fontSize = MediaQuery.textScalerOf(context).scale(words.fontSize!);
    final widest = _widestLine(
      s,
      words.copyWith(fontSize: fontSize),
      Directionality.of(context),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: s.eyeGuide.yourEyeShape,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F261D1A),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
            BoxShadow(
              color: Color(0x1A261D1A),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          child: LayoutBuilder(
            builder: (context, constraints) {
              double fit(int columns) =>
                  (constraints.maxWidth / columns -
                      2 * _ShapeOption.labelInset) /
                  widest;
              // Six across while the words keep nearly their size; with
              // larger text, three across and the words at full size.
              final columns = fit(6) >= 0.9 ? 6 : 3;
              // One size for every label, the largest that fits.
              final labelSize = fontSize * math.min(1.0, fit(columns));
              const shapes = EyeShape.values;

              return Column(
                children: [
                  for (var start = 0; start < shapes.length; start += columns)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final shape in shapes.skip(start).take(columns))
                            Expanded(
                              child: _ShapeOption(
                                shape: shape,
                                selected: shape == selected,
                                scanned: shape == scanned,
                                fontSize: labelSize,
                                onTap: () => onSelected(shape),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ShapeOption extends StatelessWidget {
  const _ShapeOption({
    required this.shape,
    required this.selected,
    required this.scanned,
    required this.fontSize,
    required this.onTap,
  });

  final EyeShape shape;
  final bool selected;
  final bool scanned;

  /// The label's size, text scaling already applied.
  final double fontSize;

  final VoidCallback onTap;

  /// The space on each side of the label.
  static const labelInset = 2.0;

  /// The label's style, at its size before text scaling.
  static TextStyle labelStyle(BuildContext context, {required bool selected}) =>
      Theme.of(context).textTheme.labelSmall!.copyWith(
            fontSize: 11,
            height: 1.2,
            letterSpacing: 0,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? GlowColors.ink : GlowColors.inkFaint,
          );

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final label = shape.label(s);

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: scanned ? s.eyeGuide.scannedShape(label) : label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(labelInset, 8, labelInset, 6),
            child: Column(
              children: [
                SizedBox.square(
                  dimension: 40,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: selected
                                ? GlowColors.night
                                : GlowColors.background,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: EyeShapeGlyph(
                              shape: shape,
                              color: selected
                                  ? GlowColors.surface
                                  : GlowColors.inkSoft,
                            ),
                          ),
                        ),
                      ),
                      if (scanned)
                        Positioned(
                          top: -1,
                          right: -1,
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              color: GlowColors.success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: GlowColors.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                // Sized by the bar, so all six share one size.
                Text(
                  s.eyeGuide.shapeOnBar(shape),
                  textAlign: TextAlign.center,
                  softWrap: false,
                  textScaler: TextScaler.noScaling,
                  style: labelStyle(context, selected: selected)
                      .copyWith(fontSize: fontSize),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The shape's two tips side by side, numbered as the pins on the eye;
/// one under the other when larger text would leave each only a few
/// letters a line.
class _TipPair extends StatelessWidget {
  const _TipPair({required this.tips});

  final (String, String) tips;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final first = _TipCard(number: 1, tip: tips.$1);
    final second = _TipCard(number: 2, tip: tips.$2);
    final em = MediaQuery.textScalerOf(context).scale(_TipCard.fontSize);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: GlowStrings.of(context).eyeGuide.twoTips,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Side by side while each tip has room for about twelve letters
          // a line.
          final room = (constraints.maxWidth - _gap) / 2 - _TipCard.chrome;
          if (room < 6 * em) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [first, const SizedBox(height: _gap), second],
            );
          }
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: first),
                const SizedBox(width: _gap),
                Expanded(child: second),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.number, required this.tip});

  final int number;
  final String tip;

  static const fontSize = 12.5;

  /// The card's width beside its words: padding, badge and gap.
  static const chrome = 10.0 + _badge + 8 + 12;

  static const _badge = 20.0;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: fontSize,
          height: 1.35,
          color: GlowColors.ink,
        );
    // The badge sits on the first line, however large the text.
    final line = MediaQuery.textScalerOf(context).scale(fontSize) * 1.35;
    final badgeTop = math.max(0.0, (line - _badge) / 2);

    return Semantics(
      label: GlowStrings.of(context).eyeGuide.tipLabel(number, tip),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: GlowColors.blush,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: badgeTop),
                  child: _NumberBadge(
                    number: number,
                    size: _badge,
                    fontSize: 11,
                    color: GlowColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(tip, style: style)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A white number on a coloured disc; with large text the number shrinks
/// to fit the disc.
class _NumberBadge extends StatelessWidget {
  const _NumberBadge({
    required this.number,
    required this.size,
    required this.fontSize,
    required this.color,
  });

  final int number;
  final double size;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: fontSize,
          height: 1,
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
          color: GlowColors.surface,
        );

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$number', style: style),
            ),
          ),
        ),
      ),
    );
  }
}

/// The styles that suit [shape], best first, as cards in a row that comes
/// to rest with one card at its start: the style on the eye.
class _StyleCards extends StatelessWidget {
  const _StyleCards({
    required this.shape,
    required this.active,
    required this.viewportWidth,
    required this.controller,
    required this.onShow,
    required this.onPractice,
  });

  final EyeShape shape;
  final int active;
  final double viewportWidth;
  final ScrollController controller;

  /// A card tapped: bring it to the start.
  final ValueChanged<int> onShow;

  /// "Adım adım çiz" on a card.
  final ValueChanged<EyelinerStyle> onPractice;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final cardWidth = _cardWidth(viewportWidth);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: s.eyeGuide.stylesFor(shape),
      child: SingleChildScrollView(
        controller: controller,
        scrollDirection: Axis.horizontal,
        physics: const _CardSnapPhysics(),
        // The cards' shadows, and the next card, show past the row's edges.
        clipBehavior: Clip.none,
        // Room after the last card, so it too can come to the start.
        padding: EdgeInsets.only(
          left: _pageInset,
          right: viewportWidth - _pageInset - cardWidth,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, ranked) in shape.rankedStyles.indexed) ...[
                if (index > 0) const SizedBox(width: _cardGap),
                SizedBox(
                  width: cardWidth,
                  child: _StyleCard(
                    rank: index + 1,
                    ranked: ranked,
                    reason: shape.styleReason(s, ranked.style),
                    active: index == active,
                    onTap: () => onShow(index),
                    onPractice: () => onPractice(ranked.style),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({
    required this.rank,
    required this.ranked,
    required this.reason,
    required this.active,
    required this.onTap,
    required this.onPractice,
  });

  final int rank;
  final RankedStyle ranked;

  /// Why the style suits the shape or not.
  final String reason;

  /// The card at the start of the row, whose style is on the eye.
  final bool active;

  final VoidCallback onTap;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final (:style, :fit) = ranked;
    final name = style.label(s);
    final radius = BorderRadius.circular(20);

    return Semantics(
      container: true,
      button: true,
      selected: active,
      label: s.eyeGuide.styleCard(rank, name, fit.label(s), reason),
      child: Container(
        decoration: BoxDecoration(
          color: GlowColors.surface,
          borderRadius: radius,
          boxShadow: glowCardShadow,
        ),
        // Drawn over the card, so the thicker edge of the active card does
        // not move what is inside.
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: active
              ? Border.all(color: GlowColors.primary, width: 2)
              : Border.all(color: GlowColors.outline),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        _NumberBadge(
                          number: rank,
                          size: 24,
                          fontSize: 12,
                          color: GlowColors.night,
                        ),
                        const SizedBox(width: 8),
                        Flexible(child: _FitPill(fit: fit)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ExcludeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: text.headlineMedium?.copyWith(
                                  fontSize: 22,
                                  height: 1.15,
                                  letterSpacing: -0.22,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                reason,
                                style: text.bodyMedium?.copyWith(
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: onPractice,
                        tooltip: s.eyeGuide.practice(name),
                        style: IconButton.styleFrom(
                          fixedSize: const Size.square(44),
                          padding: EdgeInsets.zero,
                          backgroundColor: active
                              ? GlowColors.primary
                              : GlowColors.blushSoft,
                          foregroundColor: active
                              ? GlowColors.surface
                              : GlowColors.accentDeep,
                        ),
                        icon: GlowLineIcon(
                          GlowIconShape.arrowForward,
                          size: 18,
                          strokeWidth: 2,
                          color: active
                              ? GlowColors.surface
                              : GlowColors.accentDeep,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FitPill extends StatelessWidget {
  const _FitPill({required this.fit});

  final StyleFit fit;

  @override
  Widget build(BuildContext context) {
    // Each pair passes 4.5:1: 5.2, 6.7 and 5.2.
    final (foreground, background) = switch (fit) {
      StyleFit.best => (GlowColors.successText, const Color(0xFFE4F1E9)),
      StyleFit.good => (GlowColors.inkSoft, const Color(0xFFEFE7E1)),
      StyleFit.weak => (GlowColors.accentDeep, const Color(0xFFF7E7E1)),
    };

    // As wide as its words: a pill, not a bar across the card.
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Align(
        widthFactor: 1,
        child: Text(
          fit.label(GlowStrings.of(context)),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
        ),
      ),
    );
  }
}

/// Lets the row of style cards come to rest with a card at its start, as a
/// page view does with pages.
class _CardSnapPhysics extends ScrollPhysics {
  const _CardSnapPhysics({super.parent});

  @override
  _CardSnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _CardSnapPhysics(parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final stride = _cardStride(position.viewportDimension);
    var card = position.pixels / stride;
    // A flick moves on to the next card even if it was not dragged halfway.
    if (velocity < -tolerance.velocity) {
      card -= 0.5;
    } else if (velocity > tolerance.velocity) {
      card += 0.5;
    }
    final target = (card.roundToDouble() * stride)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if (target == position.pixels) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}

/// "Yüzün nasıl görünsün?": the two sliders and, once they have moved,
/// what that asks of the wing and the blush.
class _ProportionCard extends StatelessWidget {
  const _ProportionCard({
    required this.proportion,
    required this.style,
    required this.onChanged,
  });

  final FaceProportion proportion;

  /// The style on the eye: whether the sliders change a wing.
  final EyelinerStyle style;

  final ValueChanged<FaceProportion> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final advice = proportionAdvice(s, proportion, style);
    final note = text.bodyMedium?.copyWith(fontSize: 13, height: 1.3);
    final labelWidth = _endLabelWidth(context, _endStyle(context, true));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: glowCardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: WholeWordsText(
                        s.eyeGuide.proportionTitle,
                        style: text.titleMedium?.copyWith(fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (proportion.isNeutral)
                    Text(
                      s.eyeGuide.asItIs,
                      style: note?.copyWith(color: GlowColors.inkFaint),
                    )
                  else
                    // The ink reaches into the card's margin, so the word
                    // ends where "Olduğu gibi" did.
                    Transform.translate(
                      offset: const Offset(10, 0),
                      child: TextButton(
                        onPressed: () => onChanged(const FaceProportion()),
                        style: TextButton.styleFrom(
                          foregroundColor: GlowColors.accentDeep,
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: note?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        child: Text(s.eyeGuide.reset),
                      ),
                    ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                // The labels beside the track while it keeps a useful
                // length; above it with large text.
                final inline =
                    constraints.maxWidth - 2 * (labelWidth + _labelGap) >=
                        140;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final axis in ProportionAxis.values)
                      _ProportionSlider(
                        axis: axis,
                        value: axis.valueIn(proportion),
                        labelWidth: labelWidth,
                        inline: inline,
                        onChanged: (value) =>
                            onChanged(axis.change(proportion, value)),
                      ),
                  ],
                );
              },
            ),
            if (advice != null) ...[
              const SizedBox(height: 6),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: GlowColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Text(
                    advice,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.4,
                      color: GlowColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Space between a slider's end label and its track.
const _labelGap = 6.0;

/// The words at the ends of a slider; the end the thumb is towards is dark
/// and bold.
TextStyle? _endStyle(BuildContext context, bool active) {
  return Theme.of(context).textTheme.labelMedium?.copyWith(
        fontSize: 12.5,
        height: 1.25,
        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
        color: active ? GlowColors.ink : GlowColors.inkFaint,
      );
}

/// The width of the widest end label in bold, [style], at the text size
/// the user chose, in the app's language: every label gets it, so the two
/// tracks line up and a label does not move when it turns bold.
double _endLabelWidth(BuildContext context, TextStyle? style) {
  final s = GlowStrings.of(context);
  final scaler = MediaQuery.textScalerOf(context);
  var widest = 0.0;
  for (final axis in ProportionAxis.values) {
    for (final words in [axis.lower(s), axis.higher(s)]) {
      final painter = TextPainter(
        text: TextSpan(text: words, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
  }
  return widest.ceilToDouble() + 1;
}

class _ProportionSlider extends StatelessWidget {
  const _ProportionSlider({
    required this.axis,
    required this.value,
    required this.labelWidth,
    required this.inline,
    required this.onChanged,
  });

  final ProportionAxis axis;
  final int value;
  final double labelWidth;

  /// Labels beside the track rather than above it.
  final bool inline;

  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);

    Widget end(String words, {required bool active, required bool start}) {
      return Text(
        words,
        textAlign: start ? TextAlign.left : TextAlign.right,
        maxLines: inline ? 1 : null,
        softWrap: !inline,
        style: _endStyle(context, active),
      );
    }

    final lower = end(axis.lower(s), active: value < 0, start: true);
    final higher = end(axis.higher(s), active: value > 0, start: false);
    final slider = SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 4,
        activeTrackColor: GlowColors.primary,
        inactiveTrackColor: const Color(0xFFE7DDD6),
        overlayColor: GlowColors.primary.withValues(alpha: 0.12),
        trackShape: const _ProportionTrack(),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        thumbShape: _RingThumb(moved: value != 0),
        overlayShape: const _TouchHalo(),
        showValueIndicator: ShowValueIndicator.never,
      ),
      child: Slider(
        value: value.toDouble(),
        min: FaceProportion.min.toDouble(),
        max: FaceProportion.max.toDouble(),
        divisions: FaceProportion.max - FaceProportion.min,
        onChanged: (changed) {
          final step = changed.round();
          if (step != value) onChanged(step);
        },
        // The end labels are hidden from the screen reader; the value
        // says both the slider's name and where it stands.
        semanticFormatterCallback: (changed) => s.eyeGuide.sliderValue(
          axis.title(s),
          axis.describe(s, changed.round()),
        ),
      ),
    );

    if (inline) {
      return Row(
        children: [
          ExcludeSemantics(
            child: SizedBox(width: labelWidth, child: lower),
          ),
          const SizedBox(width: _labelGap),
          Expanded(child: slider),
          const SizedBox(width: _labelGap),
          ExcludeSemantics(
            child: SizedBox(width: labelWidth, child: higher),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: lower),
              const SizedBox(width: 12),
              Expanded(child: higher),
            ],
          ),
        ),
        slider,
      ],
    );
  }
}

/// The slider's track: a thin line with a tick for each step, a taller one
/// in the middle for "Olduğu gibi", and the stretch from the middle to the
/// thumb filled in.
class _ProportionTrack extends SliderTrackShape with BaseSliderTrackShape {
  const _ProportionTrack();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final canvas = context.canvas
      ..drawRRect(
        RRect.fromRectAndRadius(track, Radius.circular(track.height / 2)),
        Paint()..color = sliderTheme.inactiveTrackColor!,
      );
    const steps = FaceProportion.max - FaceProportion.min;
    for (var step = 0; step <= steps; step++) {
      final middle = step * 2 == steps;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(
              track.left + track.width * step / steps,
              track.center.dy,
            ),
            width: 2,
            height: middle ? 10 : 7,
          ),
          const Radius.circular(1),
        ),
        Paint()
          ..color = middle ? const Color(0xFFB3A399) : const Color(0xFFD9CDC5),
      );
    }
    final from = math.min(track.center.dx, thumbCenter.dx);
    final to = math.max(track.center.dx, thumbCenter.dx);
    if (to - from >= 1) {
      canvas.drawRect(
        Rect.fromLTRB(from, track.top, to, track.bottom),
        Paint()..color = sliderTheme.activeTrackColor!,
      );
    }
  }
}

/// A white thumb with a ring: terracotta once moved, grey in the middle.
class _RingThumb extends SliderComponentShape {
  const _RingThumb({required this.moved});

  final bool moved;

  static const _radius = 12.0;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(2 * _radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas
      ..drawCircle(
        center.translate(0, 2),
        _radius,
        Paint()
          ..color = const Color(0x2E261D1A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawCircle(center, _radius, Paint()..color = GlowColors.surface)
      ..drawCircle(
        center,
        _radius - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          // The grey passes 3:1 on white, as a control's edge must.
          ..color = moved ? GlowColors.primary : const Color(0xFF9C8B82),
      );
  }
}

/// The slider's touch area, 44 high, and the halo round the thumb while it
/// is held. Only as wide as the thumb, so the track runs to within half a
/// thumb of the ends.
class _TouchHalo extends SliderComponentShape {
  const _TouchHalo();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(24, 44);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final radius = 20 * activationAnimation.value;
    if (radius <= 0) return;
    context.canvas.drawCircle(
      center,
      radius,
      Paint()..color = sliderTheme.overlayColor!,
    );
  }
}
