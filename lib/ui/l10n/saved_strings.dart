/// Text of the saved looks: the shelf on the home screen, the page with
/// all of them, and the heart on a look's page.
abstract class SavedStrings {
  const SavedStrings();

  /// The shelf's heading and the page's title.
  String get title;

  /// The link to the page: "Tümü (3)".
  String seeAll(int count);

  /// The same as a screen reader says it.
  String seeAllSpoken(int count);

  /// The page's three groups.
  String get readyNow;
  String get oneMissing;
  String get fewMissing;

  /// How many looks a group has, as a screen reader says it.
  String countSpoken(int count);

  /// Under a ready look.
  String get allProducts;

  /// Under a look the user lacks products for, from the products' names:
  /// "Aydınlatıcı eksik" / "Highlighter missing".
  String missing(List<String> categories);

  String get start;
  String get addToProducts;

  /// Under the groups, while a look lacks a product.
  String get footer;

  /// The heart, as a screen reader says it: what it does.
  String get save;
  String get unsave;

  /// The message once a look is taken off the page, and its button.
  String removed(String look);
  String get undo;

  /// The page with nothing saved.
  String get empty;
}

class SavedStringsTr extends SavedStrings {
  const SavedStringsTr();

  @override
  String get title => 'Kaydettiklerin';
  @override
  String seeAll(int count) => 'Tümü ($count)';
  @override
  String seeAllSpoken(int count) => 'Kaydettiğin $count görünümün tümü';

  @override
  String get readyNow => 'Hemen yapabileceğin';
  @override
  String get oneMissing => 'Bir ürün eksik';
  @override
  String get fewMissing => 'Birkaç ürün eksik';
  @override
  String countSpoken(int count) => '$count görünüm';

  @override
  String get allProducts => 'Tüm ürünlerin var';

  @override
  String missing(List<String> categories) => '${_list(categories)} eksik';

  /// "Dudak kalemi, ruj".
  static String _list(List<String> names) => [
        for (final (index, name) in names.indexed)
          index == 0 ? name : _lowerFirst(name),
      ].join(', ');

  /// "Ruj" as it reads after a comma: "ruj". The dotted and dotless I keep
  /// their dots, which toLowerCase does not do in Turkish.
  static String _lowerFirst(String text) {
    if (text.isEmpty) return text;
    final first = switch (text[0]) {
      'I' => 'ı',
      'İ' => 'i',
      final letter => letter.toLowerCase(),
    };
    return '$first${text.substring(1)}';
  }

  @override
  String get start => 'Başla';
  @override
  String get addToProducts => 'Ürünlerime ekle';
  @override
  String get footer => 'Eksik ürünü eklediğinde görünüm yukarı geçer.';

  @override
  String get save => 'Kaydet';
  @override
  String get unsave => 'Kaydettiklerimden çıkar';

  @override
  String removed(String look) => '$look kaydettiklerinden çıktı.';
  @override
  String get undo => 'Geri al';

  @override
  String get empty => 'Henüz kaydettiğin görünüm yok. Bir görünümün '
      'sayfasında kalbe dokunarak kaydedebilirsin.';
}

class SavedStringsEn extends SavedStrings {
  const SavedStringsEn();

  @override
  String get title => 'Saved';
  @override
  String seeAll(int count) => 'All ($count)';
  @override
  String seeAllSpoken(int count) =>
      count == 1 ? 'Your saved look' : 'All $count of your saved looks';

  @override
  String get readyNow => 'Ready to do now';
  @override
  String get oneMissing => 'One product missing';
  @override
  String get fewMissing => 'A few products missing';
  @override
  String countSpoken(int count) => count == 1 ? '1 look' : '$count looks';

  @override
  String get allProducts => 'You have every product';

  @override
  String missing(List<String> categories) => '${_list(categories)} missing';

  /// "Lip liner, lipstick".
  static String _list(List<String> names) => [
        for (final (index, name) in names.indexed)
          index == 0 ? name : name.toLowerCase(),
      ].join(', ');

  @override
  String get start => 'Start';
  @override
  String get addToProducts => 'Add to my products';
  @override
  String get footer => 'Add the missing product and the look moves up.';

  @override
  String get save => 'Save';
  @override
  String get unsave => 'Remove from saved';

  @override
  String removed(String look) => '$look removed from saved.';
  @override
  String get undo => 'Undo';

  @override
  String get empty => 'No saved looks yet. Tap the heart on a look’s page '
      'to save it.';
}
