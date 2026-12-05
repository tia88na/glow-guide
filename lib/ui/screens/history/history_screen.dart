import 'dart:math' as math;

import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/look_history.dart';
import '../../data/look_plan.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_title_bar.dart';
import '../../widgets/look_avatar.dart';
import '../../widgets/text_measure.dart';
import '../../widgets/whole_words_text.dart';

/// What the user did, opened from the home screen: the last four weeks on
/// a dark card, the days with a look lit, then each look the user did, how
/// often and whether it is getting quicker, and the saved looks not tried
/// yet. Design B ("İlerleme") of Yaptıklarım on the canvas.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.sessions,
    required this.looks,
    required this.products,
    required this.now,
    this.untried = const [],
    this.onOpenRecord,
    this.onOpenLook,
    this.onContinue,
  });

  /// Every time the user did a look.
  final List<LookSession> sessions;

  /// The looks the sessions are of.
  final List<Look> looks;

  /// The user's products: a look not tried yet says how many it lacks.
  final List<UserProduct> products;

  /// The time the page counts back from: this week, today.
  final DateTime now;

  /// Looks to suggest under those the user did, "Henüz denemedin": the
  /// saved ones, say. Any the user did are left out.
  final List<Look> untried;

  /// A look the user did: its page in the history.
  final ValueChanged<Look>? onOpenRecord;

  /// A look the user has not tried: its page.
  final ValueChanged<Look>? onOpenLook;

  /// "Devam et" on a look the user left halfway.
  final ValueChanged<Look>? onContinue;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final records = lookRecords(looks, sessions);
    final tried = {for (final record in records) record.look.id};
    final toTry = [
      for (final look in untried)
        if (!tried.contains(look.id)) look,
    ];
    final seconds = sessions.fold(0, (sum, session) => sum + session.seconds);
    final minutes = (seconds / 60).round();
    final onOpenRecord = this.onOpenRecord;
    final onOpenLook = this.onOpenLook;
    final onContinue = this.onContinue;

    final rows = <Widget>[
      for (final record in records)
        _RecordRow(
          record: record,
          onTap: onOpenRecord == null ? null : () => onOpenRecord(record.look),
          onContinue: onContinue == null || record.last.finished
              ? null
              : () => onContinue(record.look),
        ),
      for (final look in toTry)
        _UntriedRow(
          look: look,
          missing: missingCategories(look, products).length,
          onTap: onOpenLook == null ? null : () => onOpenLook(look),
        ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlowTitleBar(title: s.history.title),
                const SizedBox(height: 12),
                if (sessions.isEmpty)
                  const _Empty()
                else ...[
                  _RhythmCard(rhythm: WeekRhythm(sessions, now)),
                  const SizedBox(height: 28),
                  Semantics(
                    header: true,
                    label: '${s.history.looksTitle}. '
                        '${s.history.totalMinutesSpoken(minutes)}',
                    excludeSemantics: true,
                    child: _LooksHeader(
                      title: s.history.looksTitle,
                      total: s.history.totalMinutes(minutes),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final (index, row) in rows.indexed) ...[
                    if (index > 0) const SizedBox(height: 10),
                    row,
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Görünümlerin" with the time of every look at the other end, or under
/// it when the two do not fit on one line.
class _LooksHeader extends StatelessWidget {
  const _LooksHeader({required this.title, required this.total});

  final String title;
  final String total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final titleStyle = text.titleLarge?.copyWith(fontSize: 20);
    final totalStyle = text.labelMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );
    final titleText = WholeWordsText(title, style: titleStyle);
    final totalText = Text(total, style: totalStyle);

    return LayoutBuilder(
      builder: (context, constraints) {
        final base = DefaultTextStyle.of(context).style;
        final oneLine = lineWidth(context, title, base.merge(titleStyle)) +
            12 +
            lineWidth(context, total, base.merge(totalStyle));
        if (oneLine <= constraints.maxWidth) {
          return Row(
            children: [
              Expanded(child: titleText),
              const SizedBox(width: 12),
              totalText,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [titleText, const SizedBox(height: 2), totalText],
        );
      },
    );
  }
}

/// The weeks on a dark card: how many times this week under a flame, how
/// the weeks have gone, and a dot for each day, lit where the user did a
/// look, today ringed.
class _RhythmCard extends StatelessWidget {
  const _RhythmCard({required this.rhythm});

  final WeekRhythm rhythm;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final inARow = rhythm.weeksInARow;
    final titleStyle = text.titleLarge?.copyWith(
      fontSize: 23,
      color: Colors.white,
    );
    // The flame stays by the title's first line when the title wraps.
    final firstLine = MediaQuery.textScalerOf(context).scale(23) *
        (titleStyle?.height ?? 1.2);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.night,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: math.max(24, firstLine),
                    child: const Center(
                      child: GlowLineIcon(
                        GlowIconShape.flame,
                        size: 24,
                        strokeWidth: 1.9,
                        color: GlowColors.progressOnNight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: WholeWordsText(
                      s.history.thisWeek(rhythm.thisWeek),
                      style: titleStyle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              inARow >= 2
                  ? s.history.weeksInARow(inARow)
                  : s.history.lastFourWeeks(rhythm.inWeeks),
              style: text.bodyMedium?.copyWith(
                fontSize: 13,
                height: 1.4,
                color: GlowColors.onNightSoft,
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              label: s.history.rhythmSpoken(rhythm.daysPerWeek),
              excludeSemantics: true,
              child: _WeekGrid(rhythm: rhythm),
            ),
          ],
        ),
      ),
    );
  }
}

/// The days of the weeks: their initials along the top, each week's Monday
/// down the side.
class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.rhythm});

  final WeekRhythm rhythm;

  /// The initials and dates on the dark card.
  static const _labelColour = Color(0xFFA8978E);

  /// A day's column at its widest, as on the canvas: the days stay
  /// together on a wide phone rather than spread across the card.
  static const _maxCell = 28.0;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 11.5,
          height: 1.2,
          color: _labelColour,
        );
    final initials = style?.copyWith(fontWeight: FontWeight.w600);
    final mondays = rhythm.mondays;
    final dates = [for (final monday in mondays) s.history.shortDate(monday)];
    final base = DefaultTextStyle.of(context).style.merge(style);
    final dateWidth =
        dates.map((date) => lineWidth(context, date, base)).reduce(math.max) +
            10;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = math.min(_maxCell, (constraints.maxWidth - dateWidth) / 7);

        Widget row(Widget label, List<Widget> days) => Row(
              children: [
                SizedBox(width: dateWidth, child: label),
                for (final day in days)
                  SizedBox(width: cell, child: Center(child: day)),
              ],
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row(const SizedBox.shrink(), [
              for (final initial in s.history.weekdayInitials)
                Text(initial, style: initials),
            ]),
            for (final (index, monday) in mondays.indexed) ...[
              const SizedBox(height: 7),
              row(Text(dates[index], style: style), [
                for (var weekday = 0; weekday < 7; weekday++)
                  _DayDot(
                    rhythm: rhythm,
                    day: WeekRhythm.dayAfter(monday, weekday),
                  ),
              ]),
            ],
          ],
        );
      },
    );
  }
}

/// A day: lit when the user did a look on it, an empty ring when it is
/// still to come, ringed in white when it is today.
class _DayDot extends StatelessWidget {
  const _DayDot({required this.rhythm, required this.day});

  final WeekRhythm rhythm;
  final DateTime day;

  static const _size = 16.0;

  @override
  Widget build(BuildContext context) {
    final future = rhythm.isFuture(day);
    final done = !future && rhythm.didLookOn(day);
    final dot = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? GlowColors.progressOnNight
            : future
                ? null
                : Colors.white.withValues(alpha: 0.12),
        border: future
            ? Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1.5,
              )
            : null,
      ),
      child: const SizedBox.square(dimension: _size),
    );
    if (!rhythm.isToday(day)) return dot;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Padding(padding: const EdgeInsets.all(2), child: dot),
    );
  }
}

/// A white row: a look's face, its name and a line about it, and something
/// at the end; with too little room beside the words, the end goes under
/// them.
class _Row extends StatelessWidget {
  const _Row({
    required this.look,
    required this.line,
    required this.spoken,
    required this.trailing,
    required this.trailingWidth,
    this.trailingIsButton = false,
    this.onTap,
  });

  final Look look;
  final String line;

  /// The row as a screen reader says it, the end included unless it is a
  /// button of its own.
  final String spoken;

  final Widget trailing;

  /// The width [trailing] takes.
  final double trailingWidth;

  /// [trailing] is a button: a stop of its own for a screen reader.
  final bool trailingIsButton;

  final VoidCallback? onTap;

  static const _padding = 12.0;
  static const _avatar = 48.0;
  static const _gap = 12.0;

  /// Less room than this beside the face, and the end goes under the words.
  static const _minWords = 120.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final nameStyle = text.titleMedium?.copyWith(fontSize: 15.5);
    final lineStyle = text.bodyMedium?.copyWith(
      fontSize: 13,
      height: 1.35,
      color: GlowColors.inkSoft,
    );
    final shape = BorderRadius.circular(20);

    final words = Semantics(
      container: true,
      sortKey: const OrdinalSortKey(0),
      button: onTap != null,
      label: spoken,
      excludeSemantics: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WholeWordsText(look.name, style: nameStyle),
          const SizedBox(height: 2),
          Text(line, style: lineStyle),
        ],
      ),
    );
    final end = trailingIsButton
        ? Semantics(
            container: true,
            sortKey: const OrdinalSortKey(1),
            child: trailing,
          )
        : ExcludeSemantics(child: trailing);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: glowCardShadow,
        ),
        child: Material(
          color: GlowColors.surface,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            excludeFromSemantics: true,
            child: Padding(
              padding: const EdgeInsets.all(_padding),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final base = DefaultTextStyle.of(context).style;
                  final widest = [
                    widestWord(context, look.name, base.merge(nameStyle)),
                    widestWord(context, line, base.merge(lineStyle)),
                  ].reduce(math.max);
                  final room = constraints.maxWidth -
                      _avatar -
                      _gap -
                      _gap -
                      trailingWidth;
                  final avatar = LookAvatar(look: look, size: _avatar);
                  if (room >= math.max(_minWords, widest)) {
                    return Row(
                      children: [
                        avatar,
                        const SizedBox(width: _gap),
                        Expanded(child: words),
                        const SizedBox(width: _gap),
                        end,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      avatar,
                      const SizedBox(width: _gap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [words, const SizedBox(height: 8), end],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A look the user did: how many times and how long, with a line of the
/// times on their face getting shorter; or, when they left it halfway, how
/// far they got and "Devam et".
class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record, this.onTap, this.onContinue});

  final LookRecord record;
  final VoidCallback? onTap;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final h = s.history;
    final text = Theme.of(context).textTheme;
    final base = DefaultTextStyle.of(context).style;
    final look = record.look;
    final last = record.last;
    final finished = record.finished;
    // Minutes compare only between times on the user's face.
    final timed = record.timed;
    final change = record.change;

    if (!last.finished) {
      final style = text.titleMedium?.copyWith(
        fontSize: 14,
        color: GlowColors.accentDeep,
      );
      return _Row(
        look: look,
        line: '${h.stoppedHalfway} · '
            '${s.stepsProgress(last.reached, look.stepCount)}',
        spoken: '${look.name}. ${h.stoppedHalfway}, '
            '${s.stepsProgressSpoken(last.reached, look.stepCount)}',
        trailing: TextButton(
          onPressed: onContinue,
          style: TextButton.styleFrom(
            foregroundColor: GlowColors.accentDeep,
            textStyle: style,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 44),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(h.continueLook),
        ),
        trailingWidth:
            lineWidth(context, h.continueLook, base.merge(style)) + 12,
        trailingIsButton: true,
        onTap: onTap,
      );
    }

    if (change != null) {
      final first = timed.first.minutes;
      final latest = timed.last.minutes;
      final shorter = change < 0;
      final style = text.labelMedium?.copyWith(
        fontSize: 12,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: shorter ? GlowColors.successText : GlowColors.inkFaint,
      );
      final changeText = h.change(change);
      return _Row(
        look: look,
        line: '${h.times(finished.length)} · ${h.firstToLast(first, latest)}',
        spoken: '${look.name}. ${h.times(finished.length)}, '
            '${h.firstToLastSpoken(first, latest)}. ${h.changeSpoken(change)}',
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _Spark(
              minutes: [
                for (final session in timed.skip(
                  math.max(0, timed.length - _Spark.points),
                ))
                  session.minutes,
              ],
              colour: shorter ? GlowColors.success : GlowColors.inkFaint,
            ),
            const SizedBox(height: 2),
            Text(changeText, style: style),
          ],
        ),
        trailingWidth: math.max(
          _Spark.width,
          lineWidth(context, changeText, base.merge(style)),
        ),
        onTap: onTap,
      );
    }

    // The last time on the user's face; the last time for a look only
    // watched on the drawn face.
    final session = timed.isEmpty ? last : timed.last;
    final all = session.done == look.stepCount;
    final chip = _Chip(
      '${session.done}/${look.stepCount}',
      kind: all ? _ChipKind.done : _ChipKind.plain,
    );
    return _Row(
      look: look,
      line: [
        h.times(finished.length),
        s.minutesShort(session.minutes),
        if (all) h.allSteps,
      ].join(' · '),
      spoken: '${look.name}. ${[
        h.times(finished.length),
        s.minutesSpoken(session.minutes),
        if (all) h.allSteps,
      ].join(', ')}. '
          '${s.stepsProgressSpoken(session.done, look.stepCount)}',
      trailing: chip,
      trailingWidth: chip.widthIn(context),
      onTap: onTap,
    );
  }
}

/// A look the user has not tried: whether their products are enough.
class _UntriedRow extends StatelessWidget {
  const _UntriedRow({required this.look, required this.missing, this.onTap});

  final Look look;

  /// Categories the user owns nothing in.
  final int missing;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final chip = missing == 0
        ? _Chip(s.ready, kind: _ChipKind.done)
        : _Chip(s.productsMissing(missing), kind: _ChipKind.missing);

    return _Row(
      look: look,
      line: s.history.notTried,
      spoken: '${look.name}. ${s.history.notTried}. '
          '${missing == 0 ? s.productsReady : s.productsMissing(missing)}',
      trailing: chip,
      trailingWidth: chip.widthIn(context),
      onTap: onTap,
    );
  }
}

enum _ChipKind { done, missing, plain }

/// A small round-ended label: "✓ 6/6" on green, "● 2 ürün eksik" on blush,
/// or plain.
class _Chip extends StatelessWidget {
  const _Chip(this.text, {required this.kind});

  final String text;
  final _ChipKind kind;

  static TextStyle? _style(BuildContext context, _ChipKind kind) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w600,
            color: switch (kind) {
              _ChipKind.done => GlowColors.successText,
              _ChipKind.missing => GlowColors.accentDeep,
              _ChipKind.plain => GlowColors.inkSoft,
            },
          );

  static EdgeInsetsDirectional _padding(_ChipKind kind) => switch (kind) {
        _ChipKind.done => const EdgeInsetsDirectional.fromSTEB(7, 5, 9, 5),
        _ChipKind.missing => const EdgeInsetsDirectional.fromSTEB(8, 5, 10, 5),
        _ChipKind.plain =>
          const EdgeInsetsDirectional.symmetric(horizontal: 9, vertical: 5),
      };

  /// The mark before the words and the gap after it.
  static double _mark(_ChipKind kind) => switch (kind) {
        _ChipKind.done => 12 + 4,
        _ChipKind.missing => 6 + 6,
        _ChipKind.plain => 0,
      };

  /// The width the chip takes on one line.
  double widthIn(BuildContext context) =>
      lineWidth(
        context,
        text,
        DefaultTextStyle.of(context).style.merge(_style(context, kind)),
      ) +
      _mark(kind) +
      _padding(kind).horizontal;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: switch (kind) {
          _ChipKind.done => GlowColors.successTint,
          _ChipKind.missing => GlowColors.blush,
          _ChipKind.plain => GlowColors.outline,
        },
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: _padding(kind),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            switch (kind) {
              _ChipKind.done => const Padding(
                  padding: EdgeInsetsDirectional.only(end: 4),
                  child: GlowLineIcon(
                    GlowIconShape.check,
                    size: 12,
                    strokeWidth: 2.8,
                    color: GlowColors.successText,
                  ),
                ),
              _ChipKind.missing => const Padding(
                  padding: EdgeInsetsDirectional.only(end: 6),
                  child: SizedBox.square(
                    dimension: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: GlowColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              _ChipKind.plain => const SizedBox.shrink(),
            },
            Flexible(child: Text(text, style: _style(context, kind))),
          ],
        ),
      ),
    );
  }
}

/// The last few times a look took, as a small line that rises as they get
/// shorter.
class _Spark extends StatelessWidget {
  const _Spark({required this.minutes, required this.colour});

  final List<int> minutes;
  final Color colour;

  /// The most times the line shows.
  static const points = 5;

  static const width = 64.0;
  static const height = 30.0;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(width, height),
      painter: _SparkPainter(minutes, colour),
    );
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.minutes, this.colour);

  final List<int> minutes;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    if (minutes.length < 2) return;
    final low = minutes.reduce(math.min) - 1;
    final high = minutes.reduce(math.max) + 1;
    const inset = 4.0;
    final points = [
      for (final (index, value) in minutes.indexed)
        Offset(
          inset + index * (size.width - 2 * inset) / (minutes.length - 1),
          // Shorter is higher.
          inset + (value - low) / (high - low) * (size.height - 2 * inset),
        ),
    ];
    final line = Path()..addPolygon(points, false);
    canvas.drawPath(
      line,
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final dot = Paint()..color = colour;
    for (final point in points) {
      canvas.drawCircle(point, 2.6, dot);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter oldDelegate) =>
      oldDelegate.colour != colour ||
      oldDelegate.minutes.length != minutes.length ||
      [
        for (final (index, value) in minutes.indexed)
          value == oldDelegate.minutes[index],
      ].contains(false);
}

/// The page before the user has done a look.
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 48, 12, 0),
      child: Column(
        children: [
          const GlowLineIcon(
            GlowIconShape.calendar,
            size: 34,
            strokeWidth: 1.6,
            color: GlowColors.inkFaint,
          ),
          const SizedBox(height: 14),
          Text(
            s.history.empty,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
