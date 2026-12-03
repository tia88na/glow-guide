import '../../models/look.dart';
import '../l10n/glow_strings.dart';
import 'labels.dart';
import 'look_plan.dart';

// How the user's products meet the looks: what is missing, what a product is
// used for, and what adding one would change. The sentences are in
// l10n/products_strings.dart; this file picks one and gives it the looks and
// steps.

/// A piece of a line, shown in bold when [strong].
typedef TextPart = ({String text, bool strong});

/// Categories some look needs that the user owns nothing in, each once, in
/// the order of [ProductCategory].
List<ProductCategory> neededCategories(
  List<Look> looks,
  List<UserProduct> products,
) {
  final needed = {
    for (final look in looks) ...missingCategories(look, products),
  };
  return [
    for (final category in ProductCategory.values)
      if (needed.contains(category)) category,
  ];
}

/// How many of [looks] use [product]: it is the product one of their steps
/// would be done with.
int looksUsing(
  UserProduct product,
  List<Look> looks,
  List<UserProduct> products,
) =>
    looks
        .where((look) => look.steps
            .any((step) => productForStep(step, products)?.id == product.id))
        .length;

/// The category to offer when the user adds a product without choosing
/// one: the first a look needs, otherwise the first they own nothing in.
ProductCategory firstCategoryToAdd(
  List<Look> looks,
  List<UserProduct> products,
) {
  final needed = neededCategories(looks, products);
  if (needed.isNotEmpty) return needed.first;
  final owned = {for (final product in products) product.category};
  return ProductCategory.values.firstWhere(
    (category) => !owned.contains(category),
    orElse: () => ProductCategory.foundation,
  );
}

/// What a missing [category] costs the looks: "Clean Girl: 1 adım
/// atlanıyor", "Clean Girl, Smokey Eye: 3 adım atlanıyor", or with more
/// looks "3 görünümde 4 adım atlanıyor".
String skippedStepsNote(
  GlowStrings s,
  ProductCategory category,
  List<Look> looks,
) {
  final affected = _looksWith(category, looks);
  final steps = affected.fold(
    0,
    (count, look) => count + _stepsWith(category, look).length,
  );
  return switch (affected.length) {
    0 => s.products.unusedByLooks,
    1 || 2 => s.products.stepsSkipped(
        [for (final look in affected) look.name],
        steps,
      ),
    _ => s.products.stepsSkippedInLooks(affected.length, steps),
  };
}

/// What adding a product of [category] would change for [looks], or null
/// when nothing: the user already owns one, or no look uses it.
///
/// "Eklersen **Clean Girl** hazır olur: 5. adım artık atlanmaz."
List<TextPart>? additionImpact(
  GlowStrings s,
  ProductCategory category,
  List<Look> looks,
  List<UserProduct> products,
) {
  if (products.any((product) => product.category == category)) return null;
  final affected = _looksWith(category, looks);
  if (affected.isEmpty) return null;

  List<ProductCategory> stillMissing(Look look) => [
        for (final missing in missingCategories(look, products))
          if (missing != category) missing,
      ];

  if (affected.length == 1) {
    final look = affected.single;
    final steps = _stepNumbers(category, look);
    final left = stillMissing(look);
    if (left.isEmpty) return s.products.impactReady(look.name, steps);
    return s.products.impactStillMissing(
      look.name,
      steps,
      [for (final missing in left) missing.label(s)],
    );
  }

  final steps = affected.fold(
    0,
    (count, look) => count + _stepsWith(category, look).length,
  );
  final ready = [
    for (final look in affected)
      if (stillMissing(look).isEmpty) look.name,
  ];
  return s.products.impactLooks(affected.length, steps, ready);
}

List<Look> _looksWith(ProductCategory category, List<Look> looks) => [
      for (final look in looks)
        if (look.steps.any((step) => step.category == category)) look,
    ];

List<LookStep> _stepsWith(ProductCategory category, Look look) => [
      for (final step in look.steps)
        if (step.category == category) step,
    ];

/// The numbers of [look]'s steps that use [category], counted from 1: the
/// strings say them as "5. adım", "3. ve 4. adımlar".
List<int> _stepNumbers(ProductCategory category, Look look) => [
      for (final (index, step) in look.steps.indexed)
        if (step.category == category) index + 1,
    ];
