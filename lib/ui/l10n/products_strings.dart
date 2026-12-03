import '../data/product_catalog.dart';
import '../data/product_needs.dart';
import 'glow_strings.dart';

/// Text of My products and the product sheet.
abstract class ProductsStrings {
  const ProductsStrings();

  // The products tab.

  String get title;

  /// The plus button's tooltip, the add sheet's title and the way out of an
  /// empty list.
  String get addProduct;

  /// Under the title: "8 ürün · görünümlerin için 4 ürün eksik" /
  /// "8 products · 4 missing for your looks".
  String countLine(int products, int needed);

  String get searchHint;
  String get clearSearch;

  /// The chip that shows every area.
  String get all;

  /// The chip that shows only what the looks need and the user does not
  /// own.
  String get missing;

  /// Where on the face a product goes: "Yüz" / "Face".
  String area(ProductArea area);

  // Said in place of the list when nothing is shown.

  String get noMatches;

  /// The list is read-only and has nothing to show.
  String get nothingToShow;

  /// The chip of [area] is chosen and the user has nothing there.
  String noProductsIn(ProductArea area);

  String get noProductsYet;

  // An area's heading and rows.

  /// "8 ürün" / "8 products".
  String productCount(int count);

  /// "2 eksik" / "2 missing".
  String missingCount(int count);

  /// At the end of a product's row: "2 görünümde" / "In 2 looks".
  String usedIn(int looks);

  /// [usedIn] as a screen reader says it: "2 görünümde kullanılıyor" /
  /// "used in 2 looks".
  String usedInSpoken(int looks);

  /// Swiping a product away, and the sheet's button that does the same.
  String get remove;

  /// "Ruj çıkarıldı" / "Lipstick removed".
  String removed(String product);

  /// The action that puts a removed product back.
  String get undo;

  /// The pill on a missing category's row, and the add sheet's button.
  String get add;

  /// A missing category's row as a screen reader says it: "Aydınlatıcı
  /// ekle" / "Add Highlighter".
  String addCategory(String category);

  /// Said of a missing category: "Sende yok" / "You don’t have one".
  String get notOwned;

  // What a missing category costs the looks, under its name. A look's name
  // never takes a Turkish suffix: it stands before a colon or next to
  // "görünüm".

  /// "Clean Girl: 1 adım atlanıyor", "Clean Girl, Smokey Eye: 3 adım
  /// atlanıyor" / "Clean Girl: 1 step skipped".
  String stepsSkipped(List<String> looks, int steps);

  /// With more looks: "3 görünümde 4 adım atlanıyor" / "4 steps skipped in
  /// 3 looks".
  String stepsSkippedInLooks(int looks, int steps);

  /// No look uses the category.
  String get unusedByLooks;

  // What adding a product would change, on top of the add sheet, the names
  // in bold. [steps] are a look's step numbers, counted from 1.

  /// It makes [look] ready: "Eklersen **Clean Girl** hazır olur: 5. adım
  /// artık atlanmaz." / "Add it and **Clean Girl** is ready: step 5 won’t
  /// be skipped anymore."
  List<TextPart> impactReady(String look, List<int> steps);

  /// [look] still lacks the categories [missing]: "Eklersen **Clean Girl**
  /// görünümünde 3. ve 4. adımlar artık atlanmaz. Geriye **Aydınlatıcı**
  /// kalıyor." / "Add it and steps 3 and 4 in **Clean Girl** won’t be
  /// skipped anymore. Still missing: **Highlighter**."
  List<TextPart> impactStillMissing(
    String look,
    List<int> steps,
    List<String> missing,
  );

  /// Several looks use it, [steps] of their steps in all: "Eklersen
  /// 3 görünümde 4 adım artık atlanmaz. **Clean Girl** ve **Smokey Eye**
  /// hazır olur." / "Add it and 4 steps in 3 looks won’t be skipped
  /// anymore. **Clean Girl** and **Smokey Eye** will be ready." The looks
  /// it makes ready, [ready], may be none.
  List<TextPart> impactLooks(int looks, int steps, List<String> ready);

  // The product sheet.

  String get editProduct;

  /// Tooltip of the sheet's close button.
  String get close;

  String get category;

  /// The category button as a screen reader says it: "Kategori: Fondöten,
  /// Yüz" / "Category: Foundation, Face".
  String categorySpoken(String category, String area);

  String get productName;

  /// After the name's label: "isteğe bağlı" / "optional".
  String get optional;

  /// Label of the forms a product comes in: "Doku" / "Formula".
  String get form;

  String get colour;

  /// Label of the box with the colour's name as the user calls it, such as
  /// "W2".
  String get shadeName;

  String get shadeHint;
  String get save;

  /// The dashed button that opens every colour: "Başka renk" /
  /// "More colors".
  String get moreColours;

  /// The name of a product's colour that is in no list and has no shade:
  /// "Kendi rengi" / "Custom color".
  String get ownColour;

  // The category list.

  /// Under a category a look needs and the user owns nothing in.
  String get neededByLooks;

  /// Under a category the user owns something in.
  String get owned;

  // The colour list.

  String get chooseColour;

  /// A family's heading: "Ten" / "Skin tone".
  String colourFamily(ColourFamily family);

  /// "Açık bej" / "Light beige".
  String colourName(ColourName name);
}

class ProductsStringsTr extends ProductsStrings {
  const ProductsStringsTr();

  @override
  String get title => 'Ürünlerim';
  @override
  String get addProduct => 'Ürün ekle';
  @override
  String countLine(int products, int needed) {
    final count = products == 0 ? 'Henüz ürün yok' : productCount(products);
    if (needed == 0) {
      return products == 0 ? count : '$count · görünümlerin için eksik yok';
    }
    return '$count · görünümlerin için $needed$nbspürün eksik';
  }

  @override
  String get searchHint => 'Ürün ya da renk ara';
  @override
  String get clearSearch => 'Aramayı temizle';
  @override
  String get all => 'Hepsi';
  @override
  String get missing => 'Eksik';
  @override
  String area(ProductArea area) => switch (area) {
        ProductArea.face => 'Yüz',
        ProductArea.eyes => 'Göz',
        ProductArea.lips => 'Dudak',
      };

  @override
  String get noMatches => 'Aramana uyan ürün yok.';
  @override
  String get nothingToShow => 'Burada gösterilecek ürün yok.';
  @override
  String noProductsIn(ProductArea area) => 'Bu bölgede ürünün yok.';
  @override
  String get noProductsYet => 'Henüz ürün eklemedin.';

  @override
  String productCount(int count) => '$count$nbspürün';
  @override
  String missingCount(int count) => '$count${nbsp}eksik';
  @override
  String usedIn(int looks) => '$looks${nbsp}görünümde';
  @override
  String usedInSpoken(int looks) => '$looks görünümde kullanılıyor';
  @override
  String get remove => 'Çıkar';
  @override
  String removed(String product) => '$product çıkarıldı';
  @override
  String get undo => 'Geri al';
  @override
  String get add => 'Ekle';
  @override
  String addCategory(String category) => '$category ekle';
  @override
  String get notOwned => 'Sende yok';

  @override
  String stepsSkipped(List<String> looks, int steps) =>
      '${looks.join(', ')}: $steps${nbsp}adım atlanıyor';
  @override
  String stepsSkippedInLooks(int looks, int steps) =>
      '$looks${nbsp}görünümde $steps${nbsp}adım atlanıyor';
  @override
  String get unusedByLooks => 'Görünümlerin bunu kullanmıyor';

  @override
  List<TextPart> impactReady(String look, List<int> steps) => [
        _plain('Eklersen '),
        _bold(look),
        _plain(' hazır olur: ${_stepNumbers(steps)} artık atlanmaz.'),
      ];

  @override
  List<TextPart> impactStillMissing(
    String look,
    List<int> steps,
    List<String> missing,
  ) =>
      [
        _plain('Eklersen '),
        _bold(look),
        _plain(' görünümünde ${_stepNumbers(steps)} artık atlanmaz. Geriye '),
        ..._boldList(missing),
        _plain(' kalıyor.'),
      ];

  @override
  List<TextPart> impactLooks(int looks, int steps, List<String> ready) => [
        _plain(
          'Eklersen $looks${nbsp}görünümde $steps${nbsp}adım artık atlanmaz.',
        ),
        if (ready.isNotEmpty) ...[
          _plain(' '),
          ..._boldList(ready),
          _plain(' hazır olur.'),
        ],
      ];

  /// "5. adım", "3. ve 4. adımlar", "2., 3. ve 4. adımlar".
  static String _stepNumbers(List<int> steps) => switch (steps) {
        [] => '',
        [final only] => '$only.${nbsp}adım',
        [...final rest, final last] =>
          '${rest.map((step) => '$step.').join(', ')} ve $last.${nbsp}adımlar',
      };

  /// [names] in bold, "A, B ve C".
  static List<TextPart> _boldList(List<String> names) => [
        for (final (index, name) in names.indexed) ...[
          if (index > 0) _plain(index == names.length - 1 ? ' ve ' : ', '),
          _bold(name),
        ],
      ];

  @override
  String get editProduct => 'Ürünü düzenle';
  @override
  String get close => 'Kapat';
  @override
  String get category => 'Kategori';
  @override
  String categorySpoken(String category, String area) =>
      'Kategori: $category, $area';
  @override
  String get productName => 'Ürünün adı';
  @override
  String get optional => 'isteğe bağlı';
  @override
  String get form => 'Doku';
  @override
  String get colour => 'Renk';
  @override
  String get shadeName => 'Renk adı';
  @override
  String get shadeHint => 'Örn. W2 ya da soğuk pembe';
  @override
  String get save => 'Kaydet';
  @override
  String get moreColours => 'Başka renk';
  @override
  String get ownColour => 'Kendi rengi';
  @override
  String get neededByLooks => 'Görünümlerin istiyor';
  @override
  String get owned => 'Sende var';
  @override
  String get chooseColour => 'Renk seç';

  @override
  String colourFamily(ColourFamily family) => switch (family) {
        ColourFamily.skin => 'Ten',
        ColourFamily.bronze => 'Bronz ve kontür',
        ColourFamily.blush => 'Allık',
        ColourFamily.glow => 'Işıltı',
        ColourFamily.shadow => 'Far',
        ColourFamily.liner => 'Göz kalemi',
        ColourFamily.brow => 'Kaş',
        ColourFamily.lip => 'Dudak',
      };

  @override
  String colourName(ColourName name) => switch (name) {
        ColourName.translucent || ColourName.clear => 'Şeffaf',
        ColourName.colourless => 'Renksiz',
        ColourName.ivory => 'Fildişi',
        ColourName.lightBeige => 'Açık bej',
        ColourName.beige => 'Bej',
        ColourName.honey => 'Bal',
        ColourName.caramel => 'Karamel',
        ColourName.lightBronze => 'Açık bronz',
        ColourName.bronze => 'Bronz',
        ColourName.taupe => 'Taupe',
        ColourName.ashBlonde => 'Küllü sarı',
        ColourName.lightBrown => 'Açık kahve',
        ColourName.brown => 'Kahve',
        ColourName.darkBrown => 'Koyu kahve',
        ColourName.black => 'Siyah',
        ColourName.charcoal => 'Füme',
        ColourName.navy => 'Lacivert',
        ColourName.emerald => 'Zümrüt',
        ColourName.peach => 'Şeftali',
        ColourName.pink => 'Pembe',
        ColourName.rose => 'Gül',
        ColourName.coral => 'Mercan',
        ColourName.plum => 'Erik',
        ColourName.deepPlum => 'Mürdüm',
        ColourName.champagne => 'Şampanya',
        ColourName.pearl => 'İnci',
        ColourName.gold => 'Altın',
        ColourName.roseGold => 'Gül altın',
        ColourName.copper => 'Bakır',
        ColourName.nude => 'Nude',
        ColourName.cherry => 'Kiraz',
        ColourName.red => 'Kırmızı',
        ColourName.burgundy => 'Vişne',
      };
}

class ProductsStringsEn extends ProductsStrings {
  const ProductsStringsEn();

  @override
  String get title => 'My products';
  @override
  String get addProduct => 'Add product';
  @override
  String countLine(int products, int needed) {
    final count = products == 0 ? 'No products yet' : productCount(products);
    if (needed == 0) {
      return products == 0 ? count : '$count · nothing missing for your looks';
    }
    return '$count · $needed${nbsp}missing for your looks';
  }

  @override
  String get searchHint => 'Search products or colors';
  @override
  String get clearSearch => 'Clear search';
  @override
  String get all => 'All';
  @override
  String get missing => 'Missing';
  @override
  String area(ProductArea area) => switch (area) {
        ProductArea.face => 'Face',
        ProductArea.eyes => 'Eyes',
        ProductArea.lips => 'Lips',
      };

  @override
  String get noMatches => 'No products match your search.';
  @override
  String get nothingToShow => 'No products to show here.';
  @override
  String noProductsIn(ProductArea area) => switch (area) {
        ProductArea.face => 'You don’t have any face products.',
        ProductArea.eyes => 'You don’t have any eye products.',
        ProductArea.lips => 'You don’t have any lip products.',
      };
  @override
  String get noProductsYet => 'You haven’t added any products yet.';

  @override
  String productCount(int count) =>
      '$count$nbsp${count == 1 ? 'product' : 'products'}';
  @override
  String missingCount(int count) => '$count${nbsp}missing';
  @override
  String usedIn(int looks) => 'In ${_looks(looks)}';
  @override
  String usedInSpoken(int looks) =>
      'used in $looks ${looks == 1 ? 'look' : 'looks'}';
  @override
  String get remove => 'Remove';
  @override
  String removed(String product) => '$product removed';
  @override
  String get undo => 'Undo';
  @override
  String get add => 'Add';
  @override
  String addCategory(String category) => 'Add $category';
  @override
  String get notOwned => 'You don’t have one';

  @override
  String stepsSkipped(List<String> looks, int steps) =>
      '${looks.join(', ')}: ${_steps(steps)} skipped';
  @override
  String stepsSkippedInLooks(int looks, int steps) =>
      '${_steps(steps)} skipped in ${_looks(looks)}';
  @override
  String get unusedByLooks => 'Your looks don’t use this';

  @override
  List<TextPart> impactReady(String look, List<int> steps) => [
        _plain('Add it and '),
        _bold(look),
        _plain(' is ready: ${_stepNumbers(steps)} won’t be skipped anymore.'),
      ];

  @override
  List<TextPart> impactStillMissing(
    String look,
    List<int> steps,
    List<String> missing,
  ) =>
      [
        _plain('Add it and ${_stepNumbers(steps)} in '),
        _bold(look),
        _plain(' won’t be skipped anymore. Still missing: '),
        ..._boldList(missing),
        _plain('.'),
      ];

  @override
  List<TextPart> impactLooks(int looks, int steps, List<String> ready) => [
        _plain(
          'Add it and ${_steps(steps)} in ${_looks(looks)} won’t be skipped '
          'anymore.',
        ),
        if (ready.isNotEmpty) ...[
          _plain(' '),
          ..._boldList(ready),
          _plain(' will be ready.'),
        ],
      ];

  /// "1 step", "4 steps".
  static String _steps(int count) =>
      '$count$nbsp${count == 1 ? 'step' : 'steps'}';

  /// "1 look", "3 looks".
  static String _looks(int count) =>
      '$count$nbsp${count == 1 ? 'look' : 'looks'}';

  /// "step 5", "steps 3 and 4", "steps 2, 3, and 4".
  static String _stepNumbers(List<int> steps) => switch (steps) {
        [] => '',
        [final only] => 'step$nbsp$only',
        [final first, final second] => 'steps$nbsp$first and $second',
        [...final rest, final last] =>
          'steps$nbsp${rest.join(', ')}, and $last',
      };

  /// [names] in bold, "A and B", "A, B, and C".
  static List<TextPart> _boldList(List<String> names) => [
        for (final (index, name) in names.indexed) ...[
          if (index > 0)
            _plain(
              index < names.length - 1
                  ? ', '
                  : names.length == 2
                      ? ' and '
                      : ', and ',
            ),
          _bold(name),
        ],
      ];

  @override
  String get editProduct => 'Edit product';
  @override
  String get close => 'Close';
  @override
  String get category => 'Category';
  @override
  String categorySpoken(String category, String area) =>
      'Category: $category, $area';
  @override
  String get productName => 'Product name';
  @override
  String get optional => 'optional';
  @override
  String get form => 'Formula';
  @override
  String get colour => 'Color';
  @override
  String get shadeName => 'Shade name';
  @override
  String get shadeHint => 'E.g., W2 or cool pink';
  @override
  String get save => 'Save';
  @override
  String get moreColours => 'More colors';
  @override
  String get ownColour => 'Custom color';
  @override
  String get neededByLooks => 'Your looks need it';
  @override
  String get owned => 'You have one';
  @override
  String get chooseColour => 'Choose a color';

  @override
  String colourFamily(ColourFamily family) => switch (family) {
        ColourFamily.skin => 'Skin tone',
        ColourFamily.bronze => 'Bronzer and contour',
        ColourFamily.blush => 'Blush',
        ColourFamily.glow => 'Highlight',
        ColourFamily.shadow => 'Eyeshadow',
        ColourFamily.liner => 'Eyeliner',
        ColourFamily.brow => 'Brow',
        ColourFamily.lip => 'Lips',
      };

  @override
  String colourName(ColourName name) => switch (name) {
        ColourName.translucent => 'Translucent',
        ColourName.clear || ColourName.colourless => 'Clear',
        ColourName.ivory => 'Ivory',
        ColourName.lightBeige => 'Light beige',
        ColourName.beige => 'Beige',
        ColourName.honey => 'Honey',
        ColourName.caramel => 'Caramel',
        ColourName.lightBronze => 'Light bronze',
        ColourName.bronze => 'Bronze',
        ColourName.taupe => 'Taupe',
        ColourName.ashBlonde => 'Ash blonde',
        ColourName.lightBrown => 'Light brown',
        ColourName.brown => 'Brown',
        ColourName.darkBrown => 'Dark brown',
        ColourName.black => 'Black',
        ColourName.charcoal => 'Charcoal',
        ColourName.navy => 'Navy',
        ColourName.emerald => 'Emerald',
        ColourName.peach => 'Peach',
        ColourName.pink => 'Pink',
        ColourName.rose => 'Rose',
        ColourName.coral => 'Coral',
        ColourName.plum => 'Plum',
        ColourName.deepPlum => 'Deep plum',
        ColourName.champagne => 'Champagne',
        ColourName.pearl => 'Pearl',
        ColourName.gold => 'Gold',
        ColourName.roseGold => 'Rose gold',
        ColourName.copper => 'Copper',
        ColourName.nude => 'Nude',
        ColourName.cherry => 'Cherry',
        ColourName.red => 'Red',
        ColourName.burgundy => 'Burgundy',
      };
}

TextPart _plain(String text) => (text: text, strong: false);

TextPart _bold(String text) => (text: text, strong: true);
