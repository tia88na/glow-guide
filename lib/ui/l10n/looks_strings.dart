import 'glow_strings.dart' show nbsp;

/// Text of the looks list and a look's page.
abstract class LooksStrings {
  const LooksStrings();

  // The looks list.

  String get title;

  /// Under the title: "4 görünüm · 1 tanesi ürünlerinle hazır" /
  /// "4 looks · 1 ready with your products". [ready] of the [looks] need
  /// nothing the user doesn't own.
  String countLine(int looks, int ready);

  /// The filter chip that keeps every look: "Tümü" / "All".
  String get filterAll;

  /// The filter chip for quick looks: "10 dk'dan kısa" / "Under 10 min".
  String filterShorterThan(int minutes);

  /// Under a look's facts, the categories the user owns nothing in:
  /// "Eksik: Aydınlatıcı, Allık" / "Missing: Highlighter, Blush".
  String missingLine(List<String> categories);

  /// Shown when no look passes the chosen filter.
  String get noMatch;

  /// The button under [noMatch] that brings every look back.
  String get showAll;

  // A look's page.

  /// Heading over the user's products the look takes.
  String get productsTitle;

  /// Next to [productsTitle], how many of the look's [total] products the
  /// user has: "Hepsi sende", "Hiçbiri sende yok", "3 üründen 2 tanesi
  /// sende" / "You have them all", "You have none of them", "You have 2 of 3".
  String productsOwned(int owned, int total);

  /// Under the empty slot of a product the user can add: "Ekle" / "Add".
  String get add;

  /// Under the empty slot when it can't be tapped: "Yok" / "Missing".
  String get notOwned;

  /// What a screen reader says for an empty slot to add:
  /// "Allık ekle" / "Add Blush".
  String addSpoken(String category);

  /// What a screen reader says for an empty slot that can't be tapped:
  /// "Allık: sende yok" / "Blush: you don’t have one".
  String notOwnedSpoken(String category);

  /// Heading over the steps.
  String get stepsTitle;

  /// The main button of a look not started yet.
  String get start;

  String get startOver;

  /// The main button of a look underway: "3. adımdan devam et" /
  /// "Continue from step 3".
  String continueFrom(int step);
}

class LooksStringsTr extends LooksStrings {
  const LooksStringsTr();

  @override
  String get title => 'Görünümler';
  @override
  String countLine(int looks, int ready) {
    final count = '$looks${nbsp}görünüm';
    if (ready == 0) return count;
    if (ready == looks) return '$count · hepsi ürünlerinle hazır';
    return '$count · $ready tanesi ürünlerinle hazır';
  }

  @override
  String get filterAll => 'Tümü';
  @override
  String filterShorterThan(int minutes) => "$minutes${nbsp}dk'dan kısa";
  @override
  String missingLine(List<String> categories) =>
      'Eksik: ${categories.join(', ')}';
  @override
  String get noMatch => 'Bu filtreye uyan görünüm yok.';
  @override
  String get showAll => 'Tümünü göster';
  @override
  String get productsTitle => 'Ürünlerin';
  @override
  String productsOwned(int owned, int total) => owned == total
      ? 'Hepsi sende'
      : owned == 0
          ? 'Hiçbiri sende yok'
          : '$total üründen $owned tanesi sende';
  @override
  String get add => 'Ekle';
  @override
  String get notOwned => 'Yok';
  @override
  String addSpoken(String category) => '$category ekle';
  @override
  String notOwnedSpoken(String category) => '$category: sende yok';
  @override
  String get stepsTitle => 'Adımlar';
  @override
  String get start => 'Başla';
  @override
  String get startOver => 'Baştan başla';
  @override
  String continueFrom(int step) => '$step. adımdan devam et';
}

class LooksStringsEn extends LooksStrings {
  const LooksStringsEn();

  @override
  String get title => 'Looks';
  @override
  String countLine(int looks, int ready) {
    final count = '$looks$nbsp${looks == 1 ? 'look' : 'looks'}';
    if (ready == 0) return count;
    if (ready == looks) {
      return looks == 1
          ? '$count · ready with your products'
          : '$count · all ready with your products';
    }
    return '$count · $ready ready with your products';
  }

  @override
  String get filterAll => 'All';
  @override
  String filterShorterThan(int minutes) => 'Under $minutes${nbsp}min';
  @override
  String missingLine(List<String> categories) =>
      'Missing: ${categories.join(', ')}';
  @override
  String get noMatch => 'No looks match this filter.';
  @override
  String get showAll => 'Show all';
  @override
  String get productsTitle => 'Your products';
  @override
  String productsOwned(int owned, int total) => owned == total
      ? 'You have them all'
      : owned == 0
          ? 'You have none of them'
          : 'You have $owned of $total';
  @override
  String get add => 'Add';
  @override
  String get notOwned => 'Missing';
  @override
  String addSpoken(String category) => 'Add $category';
  @override
  String notOwnedSpoken(String category) => '$category: you don’t have one';
  @override
  String get stepsTitle => 'Steps';
  @override
  String get start => 'Start';
  @override
  String get startOver => 'Start over';
  @override
  String continueFrom(int step) => 'Continue from step$nbsp$step';
}
