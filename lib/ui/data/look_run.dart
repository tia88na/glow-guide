/// How one go at a look went, from the step screen to the page that closes
/// the look.
class LookRun {
  const LookRun({required this.done, this.onFaceTime = Duration.zero});

  /// Indexes of the steps the user finished, in the look's step list.
  final Set<int> done;

  /// How long the user applied steps on their own face; zero when they only
  /// watched the steps on the mannequin.
  final Duration onFaceTime;

  /// The user applied the look on their own face, not only watched it.
  bool get onFace => onFaceTime > Duration.zero;

  /// [onFaceTime] in whole minutes, at least one.
  int get onFaceMinutes {
    final minutes = (onFaceTime.inSeconds / 60).round();
    return minutes < 1 ? 1 : minutes;
  }
}
