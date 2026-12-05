import '../../models/look.dart';
import 'look_plan.dart';

/// How far the user's products go for a saved look: the groups of the
/// saved looks' page, in its order.
enum SavedGroup {
  /// The user has a product for every step: "Hemen yapabileceğin".
  ready,

  /// One product is missing: "Bir ürün eksik".
  oneMissing,

  /// Two or more are missing: "Birkaç ürün eksik".
  fewMissing;

  /// The group of a look the user owns nothing in [missing] for.
  static SavedGroup of(List<ProductCategory> missing) =>
      switch (missing.length) {
        0 => ready,
        1 => oneMissing,
        _ => fewMissing,
      };
}

/// [looks] in their groups, each in the order of [looks]. A group with no
/// look is left out.
Map<SavedGroup, List<Look>> groupSaved(
  List<Look> looks,
  List<UserProduct> products,
) {
  final groups = <SavedGroup, List<Look>>{};
  for (final look in looks) {
    groups
        .putIfAbsent(
          SavedGroup.of(missingCategories(look, products)),
          () => [],
        )
        .add(look);
  }
  return groups;
}

/// [looks] those the user can do now first, as the shelf on the home screen
/// shows them: in the order of [SavedGroup], each group in the order of
/// [looks].
List<Look> readyFirst(List<Look> looks, List<UserProduct> products) {
  final groups = groupSaved(looks, products);
  return [for (final group in SavedGroup.values) ...?groups[group]];
}
