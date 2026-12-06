import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_history.dart';
import '../../data/look_plan.dart';
import '../../data/look_text.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/dashed_path.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_title_bar.dart';
import '../../widgets/look_avatar.dart';
import '../../widgets/text_measure.dart';
import '../../widgets/whole_words_text.dart';

/// One look in the history: how many times the user did it and since when,
/// how long each time on their face took against the time the look
/// suggests, how the last time's steps went, and the product that would
/// leave no step skipped; "Yine yap" at the bottom. Design B ("İlerleme")
/// of Yaptıklarım on the canvas, a look's page.
class LookHistoryScreen extends StatelessWidget {
  const LookHistoryScreen({
    super.key,
    required this.record,
    required this.products,
    required this.now,
    this.onAgain,
    this.onContinue,
    this.onAddProduct,
  });

  final LookRecord record;

  /// The user's products: the goal names what the look still lacks.
  final List<UserProduct> products;

  /// The time the page counts from: "Bugün" under the chart.
  final DateTime now;

  /// "Yine yap": the look from its first step.
  final VoidCallback? onAgain;

  /// "Devam et", in place of "Yine yap", while the last time is left
  /// halfway.
  final VoidCallback? onContinue;

  /// "Ekle" on the goal, with the first product the look lacks.
  final ValueChanged<ProductCategory>? onAddProduct;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final look = record.look;
    final missing = missingCategories(look, products);
    final halfway = !record.last.finished && onContinue != null;
    final onAddProduct = this.onAddProduct;
    final chart = record.timed.length >= 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        bottomNavigationBar: _BottomButton(
          label: halfway ? s.history.continueLook : s.history.again,
          icon: halfway ? GlowIconShape.arrowForward : GlowIconShape.restart,
          iconFirst: !halfway,
          onPressed: halfway ? onContinue : onAgain,
        ),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlowTitleBar(title: look.name),
                const SizedBox(height: 12),
                _Header(record: record),
                const SizedBox(height: 18),
                if (chart) ...[
                  _TimeCard(record: record, now: now),
                  const SizedBox(height: 14),
                ],
                _StepsCard(look: look, session: record.last),
                if (missing.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _GoalCard(
                    steps: look.stepCount,
                    missing: missing,
                    onAdd: onAddProduct == null
                        ? null
                        : () => onAddProduct(missing.first),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The look's face, how many times the user did it, and when the first
/// time was and where.
class _Header extends StatelessWidget {
  const _Header({required this.record});

  final LookRecord record;

  @override
  Widget build(BuildContext context) {
    final h = GlowStrings.of(context).history;
    final text = Theme.of(context).textTheme;
    final finished = record.finished.length;

    return Row(
      children: [
        LookAvatar(look: record.look, size: 56, ring: GlowColors.outlineStrong),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: WholeWordsText(
                  finished == 0 ? h.notFinished : h.doneTimes(finished),
                  style: text.titleLarge?.copyWith(fontSize: 24, height: 1.15),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                h.firstLine(
                  h.longDate(record.first.at),
                  count: record.sessions.length,
                  onFace: record.onFace,
                ),
                style: text.bodyMedium?.copyWith(
                  fontSize: 13,
                  height: 1.35,
                  color: GlowColors.inkFaint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A white card with the cards' shadow.
class _Card extends StatelessWidget {
  const _Card({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: glowCardShadow,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// A card's title: "Süre", "Bu seferki adımlar".
TextStyle? _cardTitle(BuildContext context) =>
    Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15);

/// How long the times finished on the user's face took, the last few, on a
/// line against the time the look suggests.
class _TimeCard extends StatelessWidget {
  const _TimeCard({required this.record, required this.now});

  final LookRecord record;
  final DateTime now;

  /// The most times the chart shows: the last ones, as many as fit.
  static const _points = 6;

  /// The chart's height at the normal text size.
  static const _height = 132.0;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final h = s.history;
    final text = Theme.of(context).textTheme;
    final timed = record.timed;
    final first = timed.first.minutes;
    final last = timed.last.minutes;
    final suggested = estimatedMinutes(record.look);
    final today = dayOf(now);
    final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
    String date(DateTime at, {bool spoken = false}) => dayOf(at) == today
        ? h.today
        : spoken
            ? h.longDate(at)
            : h.shortDate(at);
    // Under a time on the same day as the one before it, its time of day
    // in place of the day again.
    List<String> dates(List<LookSession> times) => [
          for (final (index, time) in times.indexed)
            index > 0 && dayOf(times[index - 1].at) == dayOf(time.at)
                ? h.clock(time.at, use24: use24)
                : date(time.at),
        ];
    // A screen reader hears the time of day of each time on a day with
    // more than one.
    String spokenDate(List<LookSession> times, LookSession time) {
      final day = date(time.at, spoken: true);
      final sameDay = times.where((other) => dayOf(other.at) == dayOf(time.at));
      return sameDay.length > 1
          ? h.dayAtClock(day, h.clock(time.at, use24: use24))
          : day;
    }
    // The chart's words grow with the text size only so far, and the
    // chart grows with them.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final grow = scaler.scale(10) / 10;
    final small = text.labelMedium?.copyWith(height: 1.2);
    final axisStyle = small?.copyWith(
      fontSize: 11,
      color: GlowColors.inkFaint,
    );
    final valueStyle = small?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: GlowColors.ink,
    );
    final dateStyle = small?.copyWith(
      fontSize: 11.5,
      color: GlowColors.inkFaint,
    );

    return _Card(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(h.time, style: _cardTitle(context)),
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: h.firstToLastSpoken(first, last),
                excludeSemantics: true,
                child: Text(
                  h.firstToLast(first, last),
                  style: text.labelMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: last < first
                        ? GlowColors.successText
                        : GlowColors.inkFaint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              // The most of the last times whose dates and minutes fit side
              // by side, each clear of the next; two at least.
              double width(String words, TextStyle? style) =>
                  lineWidth(context, words, style, textScaler: scaler);
              final latest = timed
                  .skip(math.max(0, timed.length - _points))
                  .toList();
              final top = _TimeChartPainter.topFor(
                [for (final session in latest) session.minutes],
                suggested,
              );
              final axis = width('$top', axisStyle) + 8;
              bool fits(List<LookSession> times) {
                final labels = dates(times);
                final widest = [
                  for (final (index, time) in times.indexed) ...[
                    width(labels[index], dateStyle),
                    width(s.minutesShort(time.minutes), valueStyle),
                  ],
                ].reduce(math.max);
                final room = constraints.maxWidth - axis - 12 - widest;
                return times.length <= (room / (widest + 8)).floor() + 1;
              }

              var shown = latest.sublist(latest.length - 2);
              for (var count = latest.length; count > 2; count--) {
                final times = latest.sublist(latest.length - count);
                if (fits(times)) {
                  shown = times;
                  break;
                }
              }

              return Semantics(
                label: h.chartSpoken(
                  [
                    for (final session in shown)
                      (spokenDate(shown, session), session.minutes),
                  ],
                  suggested,
                ),
                excludeSemantics: true,
                child: SizedBox(
                  height: _height + (grow - 1) * 50,
                  child: CustomPaint(
                    painter: _TimeChartPainter(
                      dates: dates(shown),
                      minutes: [
                        for (final session in shown) session.minutes,
                      ],
                      minuteLabels: [
                        for (final session in shown)
                          s.minutesShort(session.minutes),
                      ],
                      suggested: suggested,
                      suggestedLabel: suggested == null
                          ? ''
                          : h.suggested(s.minutesShort(suggested)),
                      textScaler: scaler,
                      textDirection: Directionality.of(context),
                      axisStyle: axisStyle,
                      valueStyle: valueStyle,
                      dateStyle: dateStyle,
                      suggestedStyle: small?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: GlowColors.successText,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The times as points on a line, each with its minutes over it and its
/// date under the chart; the look's suggested time as a dashed green line.
class _TimeChartPainter extends CustomPainter {
  const _TimeChartPainter({
    required this.dates,
    required this.minutes,
    required this.minuteLabels,
    required this.suggested,
    required this.suggestedLabel,
    required this.textScaler,
    required this.textDirection,
    required this.axisStyle,
    required this.valueStyle,
    required this.dateStyle,
    required this.suggestedStyle,
  });

  final List<String> dates;
  final List<int> minutes;

  /// "14 dk" over each point.
  final List<String> minuteLabels;

  final int? suggested;

  /// "önerilen 9 dk" by the dashed line.
  final String suggestedLabel;

  final TextScaler textScaler;
  final TextDirection textDirection;
  final TextStyle? axisStyle;
  final TextStyle? valueStyle;
  final TextStyle? dateStyle;
  final TextStyle? suggestedStyle;

  static const _grid = Color(0xFFEFE6E0);

  /// The top tick: a multiple of four above the longest of [minutes] and
  /// the [suggested] time.
  static int topFor(List<int> minutes, int? suggested) {
    final longest = math.max(minutes.reduce(math.max), suggested ?? 0);
    return math.max(4, ((longest + 1) / 4).ceil() * 4);
  }

  TextPainter _text(String text, TextStyle? style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    if (minutes.length < 2 || size.isEmpty) return;
    final painters = <TextPainter>[];
    TextPainter text(String text, TextStyle? style) {
      final painter = _text(text, style);
      painters.add(painter);
      return painter;
    }

    // Ticks at nothing, half way and the top.
    final top = topFor(minutes, suggested);
    final ticks = [0, top ~/ 2, top];
    final tickLabels = [for (final tick in ticks) text('$tick', axisStyle)];
    final axis = tickLabels.map((label) => label.width).reduce(math.max) + 8;

    final values = [
      for (final label in minuteLabels) text(label, valueStyle),
    ];
    final dateLabels = [for (final date in dates) text(date, dateStyle)];
    final plotTop = values.first.height + 8;
    final plotBottom = size.height - dateLabels.first.height - 10;
    double y(num value) =>
        plotTop + (top - value) / top * (plotBottom - plotTop);

    for (final (index, tick) in ticks.indexed) {
      final at = y(tick);
      canvas.drawLine(
        Offset(axis, at),
        Offset(size.width, at),
        Paint()
          ..color = _grid
          ..strokeWidth = 1,
      );
      final label = tickLabels[index];
      label.paint(canvas, Offset(0, at - label.height / 2));
    }

    // The first and last points stay far enough in for their words: the
    // first one's minutes clear of the ticks' numbers.
    double half(int index) =>
        math.max(dateLabels[index].width, values[index].width) / 2;
    final left = [
      axis + 6,
      axis + 2 + values.first.width / 2,
      dateLabels.first.width / 2,
    ].reduce(math.max);
    final right = size.width - math.max(6, half(minutes.length - 1));
    final points = [
      for (final (index, value) in minutes.indexed)
        Offset(
          left + index * (right - left) / (minutes.length - 1),
          y(value),
        ),
    ];
    final valueRects = [
      for (final (index, point) in points.indexed)
        Rect.fromLTWH(
          point.dx - values[index].width / 2,
          point.dy - 9 - values[index].height,
          values[index].width,
          values[index].height,
        ),
    ];

    final target = suggested;
    if (target != null) {
      final at = y(target);
      final line = Path()
        ..moveTo(axis, at)
        ..lineTo(size.width, at);
      canvas.drawPath(
        dashedPath(line, dash: 4, gap: 4),
        Paint()
          ..color = GlowColors.success
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      final label = text(suggestedLabel, suggestedStyle);
      label.paint(
        canvas,
        _clearSpot(
          label.size,
          at,
          left: left,
          right: right,
          bottom: plotBottom,
          values: valueRects,
          points: points,
        ),
      );
    }

    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = GlowColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (final (index, point) in points.indexed) {
      canvas
        ..drawCircle(point, 5, Paint()..color = Colors.white)
        ..drawCircle(
          point,
          5,
          Paint()
            ..color = GlowColors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      values[index].paint(canvas, valueRects[index].topLeft);
      final date = dateLabels[index];
      date.paint(
        canvas,
        Offset(point.dx - date.width / 2, plotBottom + 10),
      );
    }

    for (final painter in painters) {
      painter.dispose();
    }
  }

  /// Where the suggested time's [words] go along its line at [at]: under
  /// it from the first point on, as on the canvas, a few pixels further
  /// along at a time, then over it. The first spot that runs into none of
  /// the minutes, points and line between them wins, or else the one that
  /// runs into the least; never one in the dates under [bottom].
  static Offset _clearSpot(
    Size words,
    double at, {
    required double left,
    required double right,
    required double bottom,
    required List<Rect> values,
    required List<Offset> points,
  }) {
    final last = math.max(left, right - words.width);
    final along = [
      for (var x = left; x < last; x += 6) x,
      last,
    ];
    final spots = [
      for (final x in along) Offset(x, at + 4),
      for (final x in along) Offset(x, at - 4 - words.height),
    ];
    double clash(Offset spot) {
      final box = (spot & words).inflate(2);
      if (box.bottom > bottom + 2) return double.infinity;
      var clash = 0.0;
      for (final other in [
        ...values,
        for (final point in points) Rect.fromCircle(center: point, radius: 6),
      ]) {
        final overlap = box.intersect(other);
        if (!overlap.isEmpty) clash += overlap.width * overlap.height;
      }
      for (var index = 1; index < points.length; index++) {
        final from = points[index - 1];
        final to = points[index];
        final steps = math.max(1, ((to - from).distance / 3).ceil());
        for (var step = 0; step <= steps; step++) {
          if (box.contains(Offset.lerp(from, to, step / steps)!)) clash += 9;
        }
      }
      return clash;
    }

    var best = spots.first;
    var least = clash(best);
    for (final spot in spots.skip(1)) {
      if (least == 0) break;
      final score = clash(spot);
      if (score < least) {
        best = spot;
        least = score;
      }
    }
    return best;
  }

  @override
  bool shouldRepaint(_TimeChartPainter oldDelegate) =>
      oldDelegate.dates.join('|') != dates.join('|') ||
      oldDelegate.minutes.join('|') != minutes.join('|') ||
      oldDelegate.minuteLabels.join('|') != minuteLabels.join('|') ||
      oldDelegate.suggested != suggested ||
      oldDelegate.suggestedLabel != suggestedLabel ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.axisStyle != axisStyle ||
      oldDelegate.valueStyle != valueStyle ||
      oldDelegate.dateStyle != dateStyle ||
      oldDelegate.suggestedStyle != suggestedStyle;
}

enum _StepState { done, skipped, notDone }

/// The last time's steps: a bar for the time each took, or that it was
/// skipped for want of a product, or not done: not reached, or gone past
/// though the user had the product.
class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.look, required this.session});

  final Look look;
  final LookSession session;

  static const _track = Color(0xFFF1E8E2);
  static const _fill = Color(0xFFC98D7A);
  static const _gap = 10.0;

  /// Less room than this for a bar, and each step's name goes over it.
  static const _minBar = 56.0;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final h = s.history;
    final text = Theme.of(context).textTheme;
    final nameStyle = text.bodyMedium?.copyWith(
      fontSize: 13,
      height: 1.3,
      color: GlowColors.ink,
    );
    final valueStyle = text.labelMedium?.copyWith(
      fontSize: 12.5,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: GlowColors.inkSoft,
    );
    final seconds = session.stepSeconds;
    final longest = seconds.whereType<int>().fold(0, math.max);
    final steps = [
      for (final (index, step) in look.steps.indexed)
        (
          name: step.category.label(s),
          seconds: index < seconds.length ? seconds[index] : null,
          state: index >= session.reached || session.leftOut.contains(index)
              ? _StepState.notDone
              : seconds[index] == null
                  ? _StepState.skipped
                  : _StepState.done,
        ),
    ];

    return _Card(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final base = DefaultTextStyle.of(context).style;
          final names = base.merge(nameStyle);
          final values = base.merge(valueStyle);
          final nameWidth = steps
                  .map((step) => lineWidth(context, step.name, names))
                  .reduce(math.max) +
              4;
          final valueWidth = math.max(
            36.0,
            steps
                .map((step) => step.seconds == null
                    ? 0.0
                    : lineWidth(
                        context,
                        stepDuration(s, step.seconds!),
                        values,
                      ))
                .reduce(math.max),
          );
          // Each name on one line beside its bar, or, when a name would
          // not fit, every name over its bar.
          final stacked = nameWidth > constraints.maxWidth * 0.42 ||
              constraints.maxWidth - nameWidth - valueWidth - 2 * _gap <
                  _minBar;

          Widget row(
            ({String name, int? seconds, _StepState state}) step,
          ) {
            final name = Text(step.name, style: nameStyle);
            final Widget rest;
            final String spoken;
            switch (step.state) {
              case _StepState.done:
                final seconds = step.seconds!;
                spoken = stepDurationSpoken(s, seconds);
                rest = Row(
                  children: [
                    Expanded(
                      child: _Bar(
                        fraction: longest == 0 ? 0 : seconds / longest,
                      ),
                    ),
                    const SizedBox(width: _gap),
                    SizedBox(
                      width: valueWidth,
                      child: Text(
                        stepDuration(s, seconds),
                        textAlign: TextAlign.end,
                        style: valueStyle,
                      ),
                    ),
                  ],
                );
              case _StepState.skipped:
                spoken = h.skippedSpoken;
                rest = Text(
                  h.skipped,
                  style: valueStyle?.copyWith(color: GlowColors.accentDeep),
                );
              case _StepState.notDone:
                spoken = h.notDone;
                rest = Text(
                  h.notDone,
                  style: valueStyle?.copyWith(color: GlowColors.inkFaint),
                );
            }
            return Semantics(
              label: '${step.name}, $spoken',
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 22),
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [name, const SizedBox(height: 4), rest],
                      )
                    : Row(
                        children: [
                          SizedBox(width: nameWidth, child: name),
                          const SizedBox(width: _gap),
                          Expanded(child: rest),
                        ],
                      ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(h.stepsThisTime, style: _cardTitle(context)),
              ),
              const SizedBox(height: 10),
              for (final (index, step) in steps.indexed) ...[
                if (index > 0) SizedBox(height: stacked ? 10 : 5),
                row(step),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// How long a step took against the longest one.
class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: _StepsCard._track),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: fraction.clamp(0.0, 1.0),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: _StepsCard._fill,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// On blush: every step next time, with the product the look lacks, and
/// "Ekle". With too little room beside the words, "Ekle" goes under them.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.steps, required this.missing, this.onAdd});

  /// The look's steps.
  final int steps;

  /// Categories the user owns nothing in.
  final List<ProductCategory> missing;

  final VoidCallback? onAdd;

  /// Less room than this beside the icon and "Ekle", and "Ekle" goes
  /// under the words.
  static const _minWords = 120.0;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final h = s.history;
    final text = Theme.of(context).textTheme;
    final names = [for (final category in missing) category.label(s)];
    final titleStyle = text.titleMedium?.copyWith(fontSize: 14.5);
    final bodyStyle = text.bodyMedium?.copyWith(
      fontSize: 13,
      height: 1.35,
      color: GlowColors.inkSoft,
    );
    final linkStyle = text.titleMedium?.copyWith(fontSize: 14.5);
    final goal = h.goalText(names);

    final words = Semantics(
      label: '${h.nextGoalSpoken(steps)}. $goal',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(h.nextGoal(steps), style: titleStyle),
          const SizedBox(height: 1),
          Text(goal, style: bodyStyle),
        ],
      ),
    );
    final add = TextButton(
      onPressed: onAdd,
      style: TextButton.styleFrom(
        foregroundColor: GlowColors.accentDeep,
        textStyle: linkStyle,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Semantics(
        label: s.finish.addSpoken(names.first),
        excludeSemantics: true,
        child: Text(h.add),
      ),
    );
    const icon = GlowLineIcon(
      GlowIconShape.sparkle,
      size: 22,
      strokeWidth: 1.9,
      color: GlowColors.accentDeep,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.blush,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final base = DefaultTextStyle.of(context).style;
            final addWidth =
                lineWidth(context, h.add, base.merge(linkStyle)) + 16;
            final room = constraints.maxWidth - 22 - 12 - 4 - addWidth;
            final widest = math.max(
              widestWord(context, goal, base.merge(bodyStyle)),
              widestWord(context, h.nextGoal(steps), base.merge(titleStyle)),
            );
            if (room >= math.max(_minWords, widest)) {
              return Row(
                children: [
                  icon,
                  const SizedBox(width: 12),
                  Expanded(child: words),
                  const SizedBox(width: 4),
                  add,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      words,
                      Transform.translate(
                        offset: const Offset(-8, 0),
                        child: add,
                      ),
                    ],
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

/// The page's button, at the bottom on the page's own colour.
class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.label,
    required this.icon,
    required this.iconFirst,
    this.onPressed,
  });

  final String label;
  final GlowIconShape icon;
  final bool iconFirst;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(24.0, MediaQuery.paddingOf(context).bottom + 12);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, bottom),
      child: FilledButton(
        onPressed: onPressed,
        child: GlowButtonLabel(label, icon: icon, iconFirst: iconFirst),
      ),
    );
  }
}
