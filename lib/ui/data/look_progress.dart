import '../../models/look.dart';

/// A look the user started and left halfway: what the home screen's
/// "Kaldığın yer" card shows. Lives on the UI side until progress is saved
/// somewhere.
class LookProgress {
  const LookProgress({required this.look, required this.doneSteps});

  final Look look;

  /// Steps finished, from the first; 0 to the look's step count.
  final int doneSteps;

  /// The step to do next, or null when every step is done.
  LookStep? get nextStep =>
      doneSteps < look.steps.length ? look.steps[doneSteps] : null;

  /// Share of the steps done, 0 to 1.
  double get fraction =>
      look.steps.isEmpty ? 0 : (doneSteps / look.steps.length).clamp(0.0, 1.0);
}
