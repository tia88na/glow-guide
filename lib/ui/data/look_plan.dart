import '../../models/look.dart';

/// The product the user would use for [step], or null when they own nothing
/// in the step's category (the step is then skipped or shown greyed out).
///
/// When the step names a preferred form, a product in that form wins over
/// another product of the same category.
UserProduct? productForStep(LookStep step, List<UserProduct> products) {
  UserProduct? fallback;
  for (final product in products) {
    if (product.category != step.category) continue;
    if (step.preferredForm == null || product.form == step.preferredForm) {
      return product;
    }
    fallback ??= product;
  }
  return fallback;
}

/// Steps of [look] the user has no product for, in look order.
List<LookStep> missingSteps(Look look, List<UserProduct> products) => [
      for (final step in look.steps)
        if (productForStep(step, products) == null) step,
    ];

/// Categories [look] needs that the user owns nothing in, in look order,
/// each once: what to buy before the look is complete.
List<ProductCategory> missingCategories(
  Look look,
  List<UserProduct> products,
) =>
    {for (final step in missingSteps(look, products)) step.category}.toList();

/// Index of the step to do once the first [done] steps of [look] are
/// finished: the first step from there that the user has a product for.
/// Null when none is left.
int? nextStepIndex(Look look, List<UserProduct> products, int done) {
  for (var i = done < 0 ? 0 : done; i < look.steps.length; i++) {
    if (productForStep(look.steps[i], products) != null) return i;
  }
  return null;
}

/// About how long [look] takes, in whole minutes, from the steps that have
/// an estimate; null when none has.
int? estimatedMinutes(Look look) {
  var seconds = 0;
  var known = false;
  for (final step in look.steps) {
    final estimate = step.estimatedSeconds;
    if (estimate == null) continue;
    seconds += estimate;
    known = true;
  }
  if (!known) return null;
  final minutes = (seconds / 60).round();
  return minutes < 1 ? 1 : minutes;
}
