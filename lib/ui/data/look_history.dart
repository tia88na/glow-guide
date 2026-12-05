import 'dart:math' as math;

import '../../models/look.dart';
import 'look_run.dart';

/// One go at a look, as the history keeps it: when, on the user's face or
/// on the mannequin, and how long each step took. No photos.
class LookSession {
  const LookSession({
    required this.lookId,
    required this.at,
    required this.stepSeconds,
    this.onFace = true,
    this.finished = true,
  });

  final String lookId;

  /// When the user finished the look, or stopped.
  final DateTime at;

  /// The seconds each step took, in the look's order, up to the step the
  /// user stopped at; null for a step skipped for want of a product.
  final List<int?> stepSeconds;

  /// The user did the look on their own face, not only watched it on the
  /// mannequin.
  final bool onFace;

  /// The user went through every step; false when they stopped after the
  /// steps in [stepSeconds].
  final bool finished;

  /// How far the user got: the steps done or skipped.
  int get reached => stepSeconds.length;

  /// The steps the user did.
  int get done => stepSeconds.whereType<int>().length;

  int get seconds =>
      stepSeconds.whereType<int>().fold(0, (sum, step) => sum + step);

  /// [seconds] in whole minutes, at least one.
  int get minutes => math.max(1, (seconds / 60).round());
}

/// [time]'s day, at midnight.
DateTime dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

/// The Monday of [time]'s week, at midnight.
DateTime mondayOf(DateTime time) =>
    DateTime(time.year, time.month, time.day - (time.weekday - 1));

/// [monday] moved by [weeks] weeks.
DateTime _weeksFrom(DateTime monday, int weeks) =>
    DateTime(monday.year, monday.month, monday.day + 7 * weeks);

/// The weeks the rhythm card shows: whether the user did a look on each
/// day of the last [weeks] weeks up to [now]'s, Monday first.
class WeekRhythm {
  WeekRhythm(List<LookSession> sessions, this.now, {this.weeks = 4})
      : _days = {for (final session in sessions) dayOf(session.at)},
        _sessions = sessions;

  final DateTime now;
  final int weeks;
  final Set<DateTime> _days;
  final List<LookSession> _sessions;

  /// The Mondays of the weeks, the oldest first.
  List<DateTime> get mondays => [
        for (var week = weeks - 1; week >= 0; week--)
          _weeksFrom(mondayOf(now), -week),
      ];

  /// The day [weekday] days after [monday].
  static DateTime dayAfter(DateTime monday, int weekday) =>
      DateTime(monday.year, monday.month, monday.day + weekday);

  bool didLookOn(DateTime day) => _days.contains(dayOf(day));

  bool isToday(DateTime day) => dayOf(day) == dayOf(now);

  bool isFuture(DateTime day) => dayOf(day).isAfter(dayOf(now));

  /// Times the user did a look this week, up to now.
  int get thisWeek => _sessionsSince(mondayOf(now));

  /// Times the user did a look in the weeks shown.
  int get inWeeks => _sessionsSince(mondays.first);

  int _sessionsSince(DateTime monday) => _sessions
      .where((session) =>
          !session.at.isBefore(monday) && !session.at.isAfter(now))
      .length;

  /// The days the user did a look on in each week shown, this week first.
  List<int> get daysPerWeek => [
        for (final monday in mondays.reversed)
          [
            for (var day = 0; day < 7; day++)
              if (didLookOn(dayAfter(monday, day)) &&
                  !isFuture(dayAfter(monday, day)))
                day,
          ].length,
      ];

  /// The weeks in a row the user did a look in, up to this week, or up to
  /// last week while this one has none yet.
  int get weeksInARow {
    final weeks = {for (final day in _days) mondayOf(day)};
    var monday = mondayOf(now);
    if (!weeks.contains(monday)) monday = _weeksFrom(monday, -1);
    var count = 0;
    while (weeks.contains(monday)) {
      count++;
      monday = _weeksFrom(monday, -1);
    }
    return count;
  }
}

/// A look the user did, with every time they did it, the oldest first.
class LookRecord {
  LookRecord(this.look, Iterable<LookSession> sessions)
      : sessions = [...sessions]..sort((a, b) => a.at.compareTo(b.at));

  final Look look;
  final List<LookSession> sessions;

  /// The times the user went through every step, the oldest first.
  List<LookSession> get finished => [
        for (final session in sessions)
          if (session.finished) session,
      ];

  LookSession get first => sessions.first;
  LookSession get last => sessions.last;

  /// Of [sessions], those on the user's face.
  int get onFace => sessions.where((session) => session.onFace).length;

  /// How many minutes longer the last finished time took than the first:
  /// below zero when it was shorter; null with fewer than two finished
  /// times.
  int? get change {
    final finished = this.finished;
    if (finished.length < 2) return null;
    return finished.last.minutes - finished.first.minutes;
  }
}

/// The looks of [looks] the user did, each with its times, the one done
/// last first.
List<LookRecord> lookRecords(List<Look> looks, List<LookSession> sessions) {
  final records = [
    for (final look in looks)
      if (sessions.any((session) => session.lookId == look.id))
        LookRecord(
          look,
          sessions.where((session) => session.lookId == look.id),
        ),
  ]..sort((a, b) => b.last.at.compareTo(a.last.at));
  return records;
}

/// [run] of [look], finished [at], as the history keeps it: the steps the
/// user did with their time, the others null. The step screen does not
/// time each step yet, so on the user's face the time on it is shared out
/// by the steps' estimates, and on the mannequin each step counts its
/// estimate. When the run went on from [before], a time left halfway, the
/// steps done then keep their time.
LookSession sessionFromRun(
  Look look,
  LookRun run,
  DateTime at, {
  LookSession? before,
}) {
  int? earlier(int index) {
    final seconds = before?.stepSeconds;
    return seconds != null && index < seconds.length ? seconds[index] : null;
  }

  int estimate(int index) => look.steps[index].estimatedSeconds ?? 60;
  final fresh = [
    for (final index in run.done)
      if (earlier(index) == null) index,
  ];
  final estimated = fresh.fold(0, (sum, index) => sum + estimate(index));
  int seconds(int index) => run.onFace && estimated > 0
      ? math.max(
          1,
          (run.onFaceTime.inSeconds * estimate(index) / estimated).round(),
        )
      : estimate(index);

  return LookSession(
    lookId: look.id,
    at: at,
    stepSeconds: [
      for (var index = 0; index < look.steps.length; index++)
        earlier(index) ?? (run.done.contains(index) ? seconds(index) : null),
    ],
    onFace: run.onFace || (before?.onFace ?? false),
  );
}
