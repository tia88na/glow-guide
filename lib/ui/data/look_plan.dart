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
