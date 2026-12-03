import '../../models/look.dart';
import 'labels.dart';
import 'look_plan.dart';
import 'look_text.dart';

// How the user's products meet the looks: what is missing, what a product is
// used for, and what adding one would change. Look names are never given a
// Turkish suffix here; they stand before a colon or next to "görünüm".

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
String skippedStepsNote(ProductCategory category, List<Look> looks) {
  final affected = _looksWith(category, looks);
  final steps = affected.fold(
    0,
    (count, look) => count + _stepsWith(category, look).length,
  );
  final skipped = '$steps${nbsp}adım atlanıyor';
  return switch (affected.length) {
    0 => 'Görünümlerin bunu kullanmıyor',
    1 => '${affected.single.name}: $skipped',
    2 => '${affected.first.name}, ${affected.last.name}: $skipped',
    _ => '${affected.length}${nbsp}görünümde $skipped',
  };
}

/// What adding a product of [category] would change for [looks], or null
/// when nothing: the user already owns one, or no look uses it.
///
/// "Eklersen **Clean Girl** hazır olur: 5. adım artık atlanmaz."
List<TextPart>? additionImpact(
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
    if (left.isEmpty) {
      return [
        (text: 'Eklersen ', strong: false),
        (text: look.name, strong: true),
        (text: ' hazır olur: $steps artık atlanmaz.', strong: false),
      ];
    }
    return [
      (text: 'Eklersen ', strong: false),
      (text: look.name, strong: true),
      (text: ' görünümünde $steps artık atlanmaz. Geriye ', strong: false),
      ..._joined([for (final missing in left) missing.label]),
      (text: ' kalıyor.', strong: false),
    ];
  }

  final steps = affected.fold(
    0,
    (count, look) => count + _stepsWith(category, look).length,
  );
  final ready = [
    for (final look in affected)
      if (stillMissing(look).isEmpty) look.name,
  ];
  return [
    (
      text: 'Eklersen ${affected.length}${nbsp}görünümde '
          '$steps${nbsp}adım artık atlanmaz.',
      strong: false,
    ),
    if (ready.isNotEmpty) ...[
      (text: ' ', strong: false),
      ..._joined(ready),
      (text: ' hazır olur.', strong: false),
    ],
  ];
}

List<Look> _looksWith(ProductCategory category, List<Look> looks) => [
      for (final look in looks)
        if (look.steps.any((step) => step.category == category)) look,
    ];

List<LookStep> _stepsWith(ProductCategory category, Look look) => [
      for (final step in look.steps)
        if (step.category == category) step,
    ];

/// "5. adım", "3. ve 4. adımlar", "2., 3. ve 4. adımlar".
String _stepNumbers(ProductCategory category, Look look) {
  final numbers = [
    for (final (index, step) in look.steps.indexed)
      if (step.category == category) '${index + 1}.',
  ];
  if (numbers.length == 1) return '${numbers.single}${nbsp}adım';
  final head = numbers.sublist(0, numbers.length - 1).join(', ');
  return '$head ve ${numbers.last}${nbsp}adımlar';
}

/// Names in bold, "A, B ve C".
List<TextPart> _joined(List<String> names) => [
      for (final (index, name) in names.indexed) ...[
        if (index > 0)
          (
            text: index == names.length - 1 ? ' ve ' : ', ',
            strong: false,
          ),
        (text: name, strong: true),
      ],
    ];
