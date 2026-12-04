import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/look_plan.dart';
import '../../data/look_run.dart';
import '../../data/look_text.dart';
import '../../data/product_catalog.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/dashed_path.dart';
import '../../widgets/face_zone_chart.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/product_swatch.dart';
import '../../widgets/whole_words_text.dart';
import 'step_camera_placeholder.dart';
import 'step_list_sheet.dart';

/// What the mirror of [StepScreen] shows while the user applies [step] on
/// their own face.
typedef StepCameraBuilder = Widget Function(BuildContext context, LookStep step);

/// The camera view of [StepScreen]. Until the camera is connected it is a
/// drawn stand-in of the same shape; connecting the camera is swapping this
/// one line for the live view.
Widget stepCameraView(BuildContext context, LookStep step) =>
    StepCameraPlaceholder(step: step);

/// A look one step at a time, in a round mirror: first on the drawn face
/// with the step's zones marked, then on the user's own face while a timer
/// runs round the mirror. Design C ("Ayna") on the canvas: a big title and
/// big buttons, readable with the phone propped up at arm's length.
///
/// Steps the user has no product for are skipped: the dots at the top show
/// them as empty rings, and "Önceki" and "Sonraki" pass them by.
class StepScreen extends StatefulWidget {
  const StepScreen({
    super.key,
    required this.look,
    required this.products,
    this.startStep = 0,
    this.doneSteps = 0,
    this.startOnFace = false,
    this.onProgress,
    this.onFinished,
    this.cameraView = stepCameraView,
  });

  final Look look;

  /// The user's products: the product each step takes, and the steps that
  /// are skipped.
  final List<UserProduct> products;

  /// Index of the step to open on. A step the user has no product for gives
  /// way to the next one they have.
  final int startStep;

  /// Steps already finished, from the first, as [LookProgress] counts them.
  final int doneSteps;

  /// Opens on the user's own face, the timer running, as after "Yüzümde
  /// başla"; for a look the user starts again from the page that closes
  /// it.
  final bool startOnFace;

  /// Each time a step is finished, the new count of finished steps from the
  /// first, the skipped ones among them, for [LookProgress.doneSteps].
  final ValueChanged<int>? onProgress;

  /// The last step is finished, with how the look went. The screen then
  /// leaves it to the caller to move on, say to the page that closes the
  /// look in its place; while this is null the screen closes itself.
  final ValueChanged<LookRun>? onFinished;

  /// What the mirror shows while the user applies the step.
  final StepCameraBuilder cameraView;

  @override
  State<StepScreen> createState() => _StepScreenState();
}

class _StepScreenState extends State<StepScreen>
    with SingleTickerProviderStateMixin {
  /// Indexes of the steps the user has a product for, in look order.
  late final List<int> _doable = [
    for (final (index, step) in widget.look.steps.indexed)
      if (productForStep(step, widget.products) != null) index,
  ];

  late final Set<int> _done = {
    for (final index in _doable)
      if (index < widget.doneSteps) index,
  };

  /// The step on screen; -1 when the user has a product for none.
  late int _index = _openingIndex();

  /// Whether the mirror shows the user's face rather than the drawn one.
  late bool _onFace = widget.startOnFace && _doable.isNotEmpty;

  /// Runs while the mirror shows the user's face: how long the look took
  /// on it.
  final Stopwatch _onFaceClock = Stopwatch();

  /// Runs over the step's estimated time while the user applies it; has no
  /// duration when the step has no estimate. A clock, not an effect: it
  /// keeps its pace when the phone asks for less motion, where an
  /// animation would run 20 times faster.
  late final AnimationController _timer = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_timerStatusChanged);

  /// The mirror and the step's words, which scroll on a short screen.
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _resetTimer();
    if (_onFace) {
      _onFaceClock.start();
      if (_hasTimer) _timer.forward();
    }
  }

  @override
  void dispose() {
    _timer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  int _openingIndex() {
    if (_doable.isEmpty) return -1;
    for (final index in _doable) {
      if (index >= widget.startStep) return index;
    }
    return _doable.last;
  }

  LookStep? get _step => _index < 0 ? null : widget.look.steps[_index];

  int? get _previousIndex {
    for (final index in _doable.reversed) {
      if (index < _index) return index;
    }
    return null;
  }

  int? get _nextIndex {
    for (final index in _doable) {
      if (index > _index) return index;
    }
    return null;
  }

  /// [StepScreen.onProgress]'s count: the steps before the first one the
  /// user has a product for and has not finished.
  int _doneCount() {
    for (final index in _doable) {
      if (!_done.contains(index)) return index;
    }
    return widget.look.stepCount;
  }

  bool get _hasTimer => _timer.duration != null;

  void _timerStatusChanged(AnimationStatus status) {
    // The chip says the time is up.
    if (status == AnimationStatus.completed && mounted) setState(() {});
  }

  void _resetTimer() {
    final seconds = _step?.estimatedSeconds;
    _timer
      ..stop()
      ..duration = seconds != null && seconds > 0
          ? Duration(seconds: seconds)
          : null
      ..value = 0;
  }

  void _applyOnFace() {
    setState(() => _onFace = true);
    _onFaceClock.start();
    if (_hasTimer && !_timer.isCompleted) _timer.forward();
    _scrollToTop();
  }

  /// Stops the timer and turns the mirror back to the drawn face.
  void _pause() {
    _timer.stop();
    _onFaceClock.stop();
    setState(() => _onFace = false);
  }

  void _open(int index) {
    if (index == _index) return;
    setState(() {
      _index = index;
      _resetTimer();
    });
    // On the user's face, the next step's time starts at once.
    if (_onFace && _hasTimer) _timer.forward();
    _scrollToTop();
  }

  /// Brings the whole mirror back into view, on a screen short enough that
  /// the user scrolled down to read the step.
  void _scrollToTop() {
    if (!_scroll.hasClients || _scroll.offset <= 0) return;
    final duration = _motion(context, 300);
    if (duration == Duration.zero) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(0, duration: duration, curve: Curves.easeOutCubic);
    }
  }

  void _finishStep() {
    var finished = false;
    setState(() => finished = _done.add(_index));
    if (finished) widget.onProgress?.call(_doneCount());

    final next = _nextIndex;
    if (next != null) {
      _open(next);
      return;
    }
    _timer.stop();
    _onFaceClock.stop();
    final onFinished = widget.onFinished;
    if (onFinished == null) {
      Navigator.maybePop(context);
      return;
    }
    onFinished(LookRun(done: {..._done}, onFaceTime: _onFaceClock.elapsed));
  }

  Future<void> _showAllSteps() async {
    final index = await showStepListSheet(
      context: context,
      look: widget.look,
      current: _index,
      done: {..._done},
      doable: _doable.toSet(),
    );
    if (index != null && mounted) _open(index);
  }

  @override
  Widget build(BuildContext context) {
    final step = _step;
    final previous = _previousIndex;
    final next = _nextIndex;
    final steps = widget.look.steps;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: step == null
              ? _NothingToDo(look: widget.look)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: _Header(
                        look: widget.look,
                        index: _index,
                        done: _done,
                        doable: _doable,
                        onShowAll: _showAllSteps,
                      ),
                    ),
                    Expanded(
                      child: _StepBody(
                        look: widget.look,
                        products: widget.products,
                        doable: _doable,
                        index: _index,
                        onFace: _onFace,
                        timer: _timer,
                        cameraView: widget.cameraView,
                        scroll: _scroll,
                      ),
                    ),
                    _Controls(
                      onFace: _onFace,
                      timerStarted: _timer.value > 0,
                      previousTitle:
                          previous == null ? null : steps[previous].title,
                      nextTitle: next == null ? null : steps[next].title,
                      onPrevious:
                          previous == null ? null : () => _open(previous),
                      onNext: _finishStep,
                      onApply: _applyOnFace,
                      onPause: _pause,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Short animations, none when the phone asks for less motion.
Duration _motion(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: milliseconds);

class _Header extends StatelessWidget {
  const _Header({
    required this.look,
    required this.index,
    required this.done,
    required this.doable,
    required this.onShowAll,
  });

  final Look look;
  final int index;
  final Set<int> done;
  final List<int> doable;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final style = Theme.of(context)
        .textTheme
        .labelMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return Row(
      children: [
        _HeaderButton(
          icon: GlowIconShape.close,
          tooltip: s.step.exit,
          onPressed: () => Navigator.maybePop(context),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            label: _progressSpoken(s),
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Dots(
                  count: look.stepCount,
                  index: index,
                  done: done,
                  doable: doable,
                ),
                const SizedBox(height: 7),
                Text(
                  '${look.name} · ${index + 1}$nbsp/$nbsp${look.stepCount}',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        _HeaderButton(
          icon: GlowIconShape.steps,
          tooltip: s.step.allSteps,
          onPressed: onShowAll,
        ),
      ],
    );
  }

  /// "Clean Girl, 8 adımdan 3. adım. 1. ve 2. adım bitti. 5. adımın ürünü
  /// yok, atlanacak."
  String _progressSpoken(GlowStrings s) {
    final finished = [
      for (var i = 0; i < look.stepCount; i++)
        if (done.contains(i)) i + 1,
    ];
    final skipped = [
      for (var i = 0; i < look.stepCount; i++)
        if (!doable.contains(i)) i + 1,
    ];
    return [
      s.step.positionSpoken(look.name, index + 1, look.stepCount),
      if (finished.isNotEmpty) s.step.stepsDoneSpoken(finished),
      if (skipped.isNotEmpty) s.step.stepsSkippedSpoken(skipped),
    ].join(' ');
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final GlowIconShape icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: GlowColors.surface,
        foregroundColor: GlowColors.ink,
        side: const BorderSide(color: GlowColors.outlineStrong),
      ),
      icon: GlowLineIcon(icon, size: 18, strokeWidth: 2),
    );
  }
}

/// One dot per step: green once done, a terracotta bar for the open one,
/// an empty ring for one the user has no product for, grey for the rest.
class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.index,
    required this.done,
    required this.doable,
  });

  final int count;
  final int index;
  final Set<int> done;
  final List<int> doable;

  @override
  Widget build(BuildContext context) {
    final duration = _motion(context, 250);

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: duration,
            curve: Curves.easeOut,
            width: i == index ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index
                  ? GlowColors.primary
                  : !doable.contains(i)
                      ? null
                      : done.contains(i)
                          ? GlowColors.success
                          : GlowColors.handle,
              borderRadius: BorderRadius.circular(4),
              border: i != index && !doable.contains(i)
                  ? Border.all(color: GlowColors.inkMuted, width: 1.5)
                  : null,
            ),
          ),
      ],
    );
  }
}

/// The mirror and the words of the step, midway between the header and the
/// buttons, scrolling when the screen is too short for them.
class _StepBody extends StatelessWidget {
  const _StepBody({
    required this.look,
    required this.products,
    required this.doable,
    required this.index,
    required this.onFace,
    required this.timer,
    required this.cameraView,
    required this.scroll,
  });

  final Look look;
  final List<UserProduct> products;

  /// Indexes of the steps the user has a product for.
  final List<int> doable;

  /// The step on screen.
  final int index;

  final bool onFace;
  final AnimationController timer;
  final StepCameraBuilder cameraView;
  final ScrollController scroll;

  static const _padding = EdgeInsets.fromLTRB(20, 18, 20, 20);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // As on the canvas, 20 from each edge, but not so big on a short
        // screen that the title drops out of sight.
        final mirror = math.min(
          math.min(constraints.maxWidth - 40, 360.0),
          math.max(200.0, constraints.maxHeight * 0.6),
        );

        return _EdgeFades(
          child: SingleChildScrollView(
            controller: scroll,
            padding: _padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    math.max(0.0, constraints.maxHeight - _padding.vertical),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: mirror,
                    child: _Mirror(
                      stepKey: index,
                      step: look.steps[index],
                      onFace: onFace,
                      timer: timer,
                      cameraView: cameraView,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _StepWords(
                    look: look,
                    products: products,
                    doable: doable,
                    index: index,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The words of the step on screen. Every step the user has a product for
/// is laid out, and the block keeps the tallest one's height, so the mirror
/// stays where it is from one step to the next.
class _StepWords extends StatelessWidget {
  const _StepWords({
    required this.look,
    required this.products,
    required this.doable,
    required this.index,
  });

  final Look look;
  final List<UserProduct> products;
  final List<int> doable;
  final int index;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: _motion(context, 220),
      child: IndexedStack(
        key: ValueKey(index),
        index: doable.indexOf(index),
        alignment: Alignment.topCenter,
        children: [
          for (final i in doable)
            _StepText(
              step: look.steps[i],
              product: productForStep(look.steps[i], products)!,
            ),
        ],
      ),
    );
  }
}

/// Soft edges where the step runs on under the header or the buttons: on a
/// short screen, a sign that there is more to scroll to.
class _EdgeFades extends StatefulWidget {
  const _EdgeFades({required this.child});

  /// The scrolling mirror and words.
  final Widget child;

  @override
  State<_EdgeFades> createState() => _EdgeFadesState();
}

class _EdgeFadesState extends State<_EdgeFades> {
  static const _topHeight = 16.0;
  static const _bottomHeight = 28.0;

  /// How strong each fade is, from 0 with nothing past that edge to 1 once
  /// there is a fade's height of it.
  double _top = 0;
  double _bottom = 0;

  void _measure(ScrollMetrics metrics) {
    final top = ((metrics.pixels - metrics.minScrollExtent) / _topHeight)
        .clamp(0.0, 1.0);
    final bottom = ((metrics.maxScrollExtent - metrics.pixels) / _bottomHeight)
        .clamp(0.0, 1.0);
    if (top == _top && bottom == _bottom) return;
    setState(() {
      _top = top;
      _bottom = bottom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    Widget fade({required bool top}) {
      final strength = top ? _top : _bottom;
      return Positioned(
        left: 0,
        right: 0,
        top: top ? 0 : null,
        bottom: top ? null : 0,
        height: top ? _topHeight : _bottomHeight,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                end: top ? Alignment.bottomCenter : Alignment.topCenter,
                colors: [
                  background.withValues(alpha: background.a * strength),
                  background.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return NotificationListener<ScrollMetricsNotification>(
      // When the words change or the screen turns, without a scroll.
      onNotification: (notification) {
        if (notification.depth == 0) _measure(notification.metrics);
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.depth == 0) _measure(notification.metrics);
          return false;
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (_top > 0) fade(top: true),
            if (_bottom > 0) fade(top: false),
          ],
        ),
      ),
    );
  }
}

/// Where the ring and the mirror sit in the square, as on the canvas: the
/// ring's centre line at 168 of 350 from the middle, the mirror 312 across.
const _ringRadius = 168 / 350;
const _mirrorShare = 312 / 350;

/// The face chart's framing in the mirror: forehead to chin, ears at the
/// edges.
const _chartViewport = Rect.fromLTWH(15, 70, 360, 360);

/// The face view: a round mirror inside a ring that fills with the step's
/// time. One square widget whatever it shows, so the camera's live view
/// takes the drawn face's place without anything moving.
class _Mirror extends StatelessWidget {
  const _Mirror({
    required this.stepKey,
    required this.step,
    required this.onFace,
    required this.timer,
    required this.cameraView,
  });

  /// Tells the steps apart, for the change from one to the next.
  final int stepKey;
  final LookStep step;
  final bool onFace;
  final AnimationController timer;
  final StepCameraBuilder cameraView;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final seconds = timer.duration?.inSeconds;

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth;
          final ringTop = size * (0.5 - _ringRadius);
          final ringBottom = size * (0.5 + _ringRadius);

          final Widget face = onFace
              ? cameraView(context, step)
              : FaceZoneChart(
                  zones: step.zones,
                  viewport: _chartViewport,
                  // "Örnek yüz. Sürülecek yer: Şakaklar"
                  semanticLabel: [
                    s.sampleFace,
                    s.step.whereToApply(stepZoneText(s, step)),
                  ].join('. '),
                );

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _RingPainter(timer)),
                ),
              ),
              Center(
                child: SizedBox.square(
                  dimension: size * _mirrorShare,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFEFE2DA),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x24261D1A),
                          blurRadius: 32,
                          offset: Offset(0, 12),
                        ),
                        BoxShadow(color: Colors.white, spreadRadius: 4),
                      ],
                    ),
                    child: ClipOval(
                      child: RepaintBoundary(
                        child: AnimatedSwitcher(
                          duration: _motion(context, 260),
                          // Whatever the mirror shows fills it, the camera's
                          // view as much as the drawn face.
                          layoutBuilder: (current, previous) => Stack(
                            fit: StackFit.expand,
                            children: [...previous, ?current],
                          ),
                          child: KeyedSubtree(
                            key: ValueKey((stepKey, onFace)),
                            child: face,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (seconds != null)
                _OnRing(
                  top: ringTop,
                  child: _TimerChip(
                    timer: timer,
                    seconds: seconds,
                    dark: onFace,
                  ),
                ),
              if (!onFace)
                _OnRing(
                  top: ringBottom,
                  child: _RingChip(
                    leading: const GlowLineIcon(
                      GlowIconShape.faceOval,
                      size: 14,
                      strokeWidth: 1.9,
                      color: GlowColors.accentDeep,
                    ),
                    children: [TextSpan(text: s.step.mannequin)],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Centres [child] on the ring's line at height [top].
class _OnRing extends StatelessWidget {
  const _OnRing({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: top,
      child: FractionalTranslation(
        translation: const Offset(0, -0.5),
        child: Center(child: child),
      ),
    );
  }
}

/// The track round the mirror, and the share of the step's time gone,
/// clockwise from the top with a knob at its end.
class _RingPainter extends CustomPainter {
  _RingPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width * _ringRadius;
    final width = math.max(4.0, size.width * 6 / 350);
    Paint line(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(centre, radius, line(GlowColors.outlineStrong));
    final value = progress.value;
    if (value <= 0) return;

    final sweep = 2 * math.pi * value;
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      line(GlowColors.primary),
    );
    final angle = sweep - math.pi / 2;
    final knob = centre + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas
      ..drawCircle(knob, 7, Paint()..color = Colors.white)
      ..drawCircle(
        knob,
        7,
        Paint()
          ..color = GlowColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// The step's time on top of the ring: how long it takes before the user
/// starts, then how long is left.
class _TimerChip extends StatelessWidget {
  const _TimerChip({
    required this.timer,
    required this.seconds,
    required this.dark,
  });

  final Animation<double> timer;
  final int seconds;

  /// Dark over the camera, white over the drawn face.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);

    return AnimatedBuilder(
      animation: timer,
      builder: (context, _) {
        final value = timer.value;
        if (value <= 0 && !dark) {
          return _RingChip(
            semanticLabel: s.step.takesAbout(stepDurationSpoken(s, seconds)),
            leading: const GlowLineIcon(
              GlowIconShape.clock,
              size: 14,
              strokeWidth: 1.9,
              color: GlowColors.inkFaint,
            ),
            children: [TextSpan(text: stepDuration(s, seconds))],
          );
        }
        if (value >= 1) {
          return _RingChip(
            dark: dark,
            semanticLabel: s.step.timeUp,
            children: [TextSpan(text: s.step.timeUp)],
          );
        }
        final left = ((1 - value) * seconds).ceil();
        return _RingChip(
          dark: dark,
          semanticLabel: s.step.timeLeftSpoken(left),
          children: [
            TextSpan(text: '${left ~/ 60}:${'${left % 60}'.padLeft(2, '0')}'),
            TextSpan(
              text: '$nbsp${s.step.timeLeft}',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: dark ? GlowColors.onNightSoft : GlowColors.inkFaint,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A pill sitting on the ring: white with a hairline, or dark.
class _RingChip extends StatelessWidget {
  const _RingChip({
    required this.children,
    this.semanticLabel,
    this.leading,
    this.dark = false,
  });

  final List<InlineSpan> children;

  /// What a screen reader says; null keeps the chip out of its way.
  final String? semanticLabel;

  final Widget? leading;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: dark ? Colors.white : GlowColors.ink,
          fontFeatures: const [ui.FontFeature.tabularFigures()],
        );

    final chip = DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? GlowColors.night : GlowColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: dark ? null : Border.all(color: GlowColors.outlineStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 30),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            leading == null ? 13 : 10,
            5,
            13,
            5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading, const SizedBox(width: 6)],
              Flexible(
                child: Text.rich(
                  TextSpan(children: children),
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final semanticLabel = this.semanticLabel;
    if (semanticLabel == null) return ExcludeSemantics(child: chip);
    return Semantics(label: semanticLabel, excludeSemantics: true, child: chip);
  }
}

/// The step's title, where it goes, the product it takes, and what to do.
class _StepText extends StatelessWidget {
  const _StepText({required this.step, required this.product});

  final LookStep step;
  final UserProduct product;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        _StepTitle(step.title),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            _ZoneChip(label: stepZoneText(s, step)),
            _ProductChip(product: product),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          step.instruction,
          textAlign: TextAlign.center,
          style: text.bodyLarge?.copyWith(
            fontSize: 17.5,
            height: 1.45,
            color: GlowColors.ink,
          ),
        ),
      ],
    );
  }
}

/// The step's name, large, as on the canvas. Where a word of it is too long
/// for the line at the user's text size, the whole name gets smaller rather
/// than the word breaking in two.
class _StepTitle extends StatelessWidget {
  const _StepTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final base = (Theme.of(context).textTheme.headlineMedium ??
            const TextStyle())
        .copyWith(fontSize: 40, height: 1.05, letterSpacing: -0.8);

    return LayoutBuilder(
      builder: (context, constraints) {
        var style = base;
        // A few rounds, as large text sizes need not grow in proportion.
        for (var round = 0; round < 3; round++) {
          final widest = _widestWord(context, style);
          if (widest <= constraints.maxWidth) break;
          final shrink = constraints.maxWidth / widest * 0.98;
          style = style.copyWith(
            fontSize: style.fontSize! * shrink,
            letterSpacing: style.letterSpacing! * shrink,
          );
        }
        return Semantics(
          header: true,
          child: Text(title, textAlign: TextAlign.center, style: style),
        );
      },
    );
  }

  /// Width of the title's longest word in [style].
  double _widestWord(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: title, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width;
  }
}

TextStyle? _chipTextStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 13,
          height: 1.3,
          fontWeight: FontWeight.w600,
        );

/// Where the step goes, after a small dashed square like the zones on the
/// face.
class _ZoneChip extends StatelessWidget {
  const _ZoneChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: GlowStrings.of(context).step.zoneSpoken(label),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.blushSoft,
          borderRadius: BorderRadius.circular(15),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 12, 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 12,
                  child: CustomPaint(painter: _ZoneMarkPainter()),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    style: _chipTextStyle(context)?.copyWith(
                      color: GlowColors.accentDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded square, tinted and dashed as the zones on the face are.
class _ZoneMarkPainter extends CustomPainter {
  const _ZoneMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final square = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.6),
          const Radius.circular(4),
        ),
      );
    canvas
      ..drawPath(
        square,
        Paint()..color = GlowColors.primary.withValues(alpha: 0.22),
      )
      ..drawPath(
        dashedPath(square, dash: 3, gap: 2),
        Paint()
          ..color = GlowColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
  }

  @override
  bool shouldRepaint(_ZoneMarkPainter oldDelegate) => false;
}

/// The user's product for the step: its colour, name and shade, and that
/// they have it.
class _ProductChip extends StatelessWidget {
  const _ProductChip({required this.product});

  final UserProduct product;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final name = product.displayName(s);
    final shade = product.displayShade(s);
    final style = _chipTextStyle(context);

    return Semantics(
      label: '${s.step.productSpoken([name, ?shade].join(', '))} '
          '${s.step.ownedSpoken}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: GlowColors.outlineStrong),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 5, 12, 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProductSwatch(argb: product.swatchColor, size: 18),
                const SizedBox(width: 7),
                Flexible(
                  child: WholeWordsText.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: name),
                        if (shade != null)
                          TextSpan(
                            text: ' · $shade',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: GlowColors.inkFaint,
                            ),
                          ),
                      ],
                    ),
                    style: style?.copyWith(color: GlowColors.ink),
                  ),
                ),
                const SizedBox(width: 7),
                const GlowLineIcon(
                  GlowIconShape.check,
                  size: 12,
                  strokeWidth: 3,
                  color: GlowColors.successText,
                ),
                const SizedBox(width: 3),
                Text(
                  s.step.owned,
                  style: style?.copyWith(color: GlowColors.successText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The buttons along the bottom: back a step, the main action in the
/// middle, and on to the next step.
///
/// The middle one starts the user on their own face; there, it pauses. It
/// sits between the round buttons when it fits, otherwise above them.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.onFace,
    required this.timerStarted,
    required this.previousTitle,
    required this.nextTitle,
    required this.onPrevious,
    required this.onNext,
    required this.onApply,
    required this.onPause,
  });

  final bool onFace;

  /// Whether part of the step's time has gone: the middle button goes on
  /// rather than starts.
  final bool timerStarted;

  /// Title of the step "Önceki" opens; null on the first one.
  final String? previousTitle;

  /// Title of the step "Sonraki" opens; null on the last one, where the
  /// button finishes the look.
  final String? nextTitle;

  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final VoidCallback onApply;
  final VoidCallback onPause;

  /// The middle button's room before its icon and after its label, the
  /// roomiest that fits between the round buttons.
  static const _pillPaddings = [(22.0, 26.0), (14.0, 16.0), (12.0, 12.0)];

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final previousTitle = this.previousTitle;
    final nextTitle = this.nextTitle;
    // All the middle button says, and the names under the round buttons.
    final centreLabels = [s.step.startOnFace, s.step.resume, s.step.pause];
    final sideLabels = [s.step.previous, s.step.next, s.step.finish];
    final bottom = math.max(20.0, MediaQuery.paddingOf(context).bottom);
    final pillStyle = text.labelLarge?.copyWith(
      fontSize: 16,
      height: 1.25,
      fontWeight: FontWeight.w600,
    );
    final sideStyle = text.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    final (centreIcon, centreLabel) = onFace
        ? (GlowIconShape.pause, s.step.pause)
        : (
            GlowIconShape.camera,
            timerStarted ? s.step.resume : s.step.startOnFace,
          );
    final previous = _RoundAction(
      icon: GlowIconShape.arrowBack,
      label: s.step.previous,
      semanticLabel: s.step.previousStep(previousTitle),
      style: sideStyle,
      onPressed: onPrevious,
    );
    final next = _RoundAction(
      icon: nextTitle == null ? GlowIconShape.check : GlowIconShape.arrowForward,
      label: nextTitle == null ? s.step.finish : s.step.next,
      semanticLabel: nextTitle == null
          ? s.step.finishLook
          : s.step.nextStep(nextTitle),
      style: sideStyle,
      filled: onFace,
      onPressed: onNext,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 10, 24, bottom),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double widest(List<String> labels, TextStyle? style) => labels
              .map((label) => _textWidth(context, label, style))
              .reduce(math.max);
          // Sized for the longest of what the buttons can say, so nothing
          // moves or changes size as the user starts, pauses and goes on.
          final side = math.max(60.0, widest(sideLabels, sideStyle));
          final content = 20 + 9 + widest(centreLabels, pillStyle);
          final room = constraints.maxWidth - 2 * side - 2 * 8;

          Widget centre({required bool wide, required EdgeInsetsGeometry padding}) =>
              _CentreButton(
                icon: centreIcon,
                label: centreLabel,
                filled: !onFace,
                wide: wide,
                padding: padding,
                style: pillStyle,
                onPressed: onFace ? onPause : onApply,
              );

          for (final (start, end) in _pillPaddings) {
            final pill = (content + start + end).ceilToDouble();
            if (pill > room) continue;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: side, child: previous),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: pill,
                      child: centre(
                        wide: false,
                        padding: EdgeInsetsDirectional.fromSTEB(start, 0, end, 0),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: side, child: next),
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              centre(
                wide: true,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: side, child: previous),
                  SizedBox(width: side, child: next),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  static double _textWidth(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

/// A 60 point round button with its name underneath.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.style,
    required this.onPressed,
    this.filled = false,
  });

  final GlowIconShape icon;
  final String label;
  final String semanticLabel;
  final TextStyle? style;
  final VoidCallback? onPressed;

  /// Terracotta, for the main action.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final foreground = filled
        ? Colors.white
        : enabled
            ? GlowColors.ink
            : GlowColors.inkMuted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: enabled,
          label: semanticLabel,
          onTap: onPressed,
          excludeSemantics: true,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: const CircleBorder(),
              shadows: filled ? _primaryShadow : null,
            ),
            child: Material(
              color: filled ? GlowColors.primary : GlowColors.surface,
              shape: CircleBorder(
                side: filled
                    ? BorderSide.none
                    : BorderSide(
                        color: enabled
                            ? GlowColors.outlineStrong
                            : GlowColors.outline,
                      ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: 60,
                  child: Center(
                    child: GlowLineIcon(
                      icon,
                      size: 22,
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: style?.copyWith(
              color: enabled ? GlowColors.inkFaint : GlowColors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Soft terracotta glow under the main button.
const _primaryShadow = [
  BoxShadow(color: Color(0x47B0573F), blurRadius: 20, offset: Offset(0, 8)),
];

/// The 60 point pill in the middle: terracotta to start on the user's face,
/// white to pause.
class _CentreButton extends StatelessWidget {
  const _CentreButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.wide,
    required this.padding,
    required this.style,
    required this.onPressed,
  });

  final GlowIconShape icon;
  final String label;
  final bool filled;

  /// Takes the whole width, above the round buttons.
  final bool wide;

  final EdgeInsetsGeometry padding;
  final TextStyle? style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final minimumSize = wide ? const Size.fromHeight(60) : const Size(0, 60);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlowLineIcon(icon, size: 20, strokeWidth: filled ? 1.9 : 2.4),
        const SizedBox(width: 9),
        // One line whatever the label, so the button keeps its height from
        // "Yüzümde başla" to "Duraklat"; only the largest text sizes on the
        // narrowest phones need it a little smaller.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1),
          ),
        ),
      ],
    );

    if (!filled) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: minimumSize,
          padding: padding,
          shape: const StadiumBorder(),
          textStyle: style,
        ),
        child: child,
      );
    }
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        shadows: _primaryShadow,
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: minimumSize,
          padding: padding,
          shape: const StadiumBorder(),
          textStyle: style,
        ),
        child: child,
      ),
    );
  }
}

/// The user has a product for none of the look's steps.
class _NothingToDo extends StatelessWidget {
  const _NothingToDo({required this.look});

  final Look look;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _HeaderButton(
              icon: GlowIconShape.close,
              tooltip: s.step.exit,
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      s.step.noProductsTitle,
                      textAlign: TextAlign.center,
                      style: text.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${s.step.noProducts(look.name)} ${s.step.noProductsHint}',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
