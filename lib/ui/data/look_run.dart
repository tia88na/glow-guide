/// How one go at a look went, from the step screen to the page that closes
/// the look, or to the history when the user stops halfway.
class LookRun {
  const LookRun({
    required this.done,
    this.onFaceTime = Duration.zero,
    this.stepTimes = const {},
    this.reached,
    this.leftOut = const {},
  });

  /// Indexes of the steps the user finished, in the look's step list.
  final Set<int> done;

  /// How long the user applied steps on their own face; zero when they only
  /// watched the steps on the mannequin.
  final Duration onFaceTime;

  /// How long each step took, by its index: its time on the user's face,
  /// or its time on screen for a step not applied on the face. Only time
  /// with the app in front counts. A step the run never opened is missing.
  final Map<int, Duration> stepTimes;

  /// For a run the user left before the end: how many steps from the first
  /// they got through, those skipped for want of a product among them, as
  /// [LookProgress.doneSteps] counts them. Null for a run that went to the
  /// end.
  final int? reached;

  /// Of the steps up to where the run ended, those the user went past
  /// without finishing though they had the product, say by picking a later
  /// step from the list of steps. A step skipped for want of a product is
  /// not among them.
  final Set<int> leftOut;

  /// The user went to the end of the look.
  bool get finished => reached == null;

  /// The user applied the look on their own face, not only watched it.
  bool get onFace => onFaceTime > Duration.zero;

  /// [onFaceTime] in whole minutes, at least one.
  int get onFaceMinutes {
    final minutes = (onFaceTime.inSeconds / 60).round();
    return minutes < 1 ? 1 : minutes;
  }
}

/// Times a go at a look step by step, for [LookRun]: how long each step
/// was open, and how much of that on the user's face. It counts only while
/// a step is open and the app is in front of the user.
class RunClock {
  /// [elapsed] is the time on a clock that only goes forward; a stopwatch
  /// started once for the whole app when not given.
  RunClock({Duration Function()? elapsed}) : _elapsed = elapsed ?? _uptime;

  static final _watch = Stopwatch()..start();
  static Duration _uptime() => _watch.elapsed;

  final Duration Function() _elapsed;

  int? _step;
  bool _onFace = false;
  bool _inFront = true;

  /// When the stretch being counted began; null while nothing counts.
  Duration? _since;

  final _open = <int, Duration>{};
  final _face = <int, Duration>{};

  /// [step] is now the step on screen; null for none.
  void stepOpened(int? step) => _change(() => _step = step);

  /// Whether the mirror shows the user's face.
  void faceShown(bool shown) => _change(() => _onFace = shown);

  /// Whether the app is in front of the user: not in the background, the
  /// phone not locked.
  void appInFront(bool inFront) => _change(() => _inFront = inFront);

  /// Counts the stretch under way for the step open until now, then makes
  /// the change and starts a new stretch.
  void _change(void Function() change) {
    final now = _elapsed();
    final since = _since;
    final step = _step;
    if (since != null && step != null) {
      final spent = now - since;
      _open[step] = (_open[step] ?? Duration.zero) + spent;
      if (_onFace) _face[step] = (_face[step] ?? Duration.zero) + spent;
    }
    change();
    _since = _step != null && _inFront ? now : null;
  }

  /// [LookRun.stepTimes] so far.
  Map<int, Duration> get stepTimes {
    _change(() {});
    return {
      for (final MapEntry(key: step, value: open) in _open.entries)
        step: switch (_face[step]) {
          final face? when face > Duration.zero => face,
          _ => open,
        },
    };
  }

  /// [LookRun.onFaceTime] so far.
  Duration get onFaceTime {
    _change(() {});
    return _face.values.fold(Duration.zero, (sum, face) => sum + face);
  }
}
