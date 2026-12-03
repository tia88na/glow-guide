import '../../models/look.dart';
import '../l10n/glow_strings.dart';
import 'labels.dart';

// What the UI knows about product categories beyond the shared model: where
// on the face they go, the forms they come in and the colours offered when
// one is added. The names are in l10n/products_strings.dart.

/// Where on the face a product goes; the products screen groups by it.
enum ProductArea {
  face,
  eyes,
  lips;

  /// "Yüz" / "Face".
  String label(GlowStrings s) => s.products.area(this);

  /// Categories of this area, in the order a look applies them.
  List<ProductCategory> get categories => [
        for (final category in ProductCategory.values)
          if (category.area == this) category,
      ];
}

/// A colour with a name in the app's language, offered when adding a
/// product.
///
/// [argb] is null for a product without a colour of its own, such as a
/// clear lip balm or a translucent powder.
typedef NamedColour = ({String name, int? argb});

/// The names the offered colours go by: "Açık bej" / "Light beige".
enum ColourName {
  /// Of a powder.
  translucent,

  /// Of a mascara.
  clear,

  /// Of a lip balm.
  colourless,
  ivory,
  lightBeige,
  beige,
  honey,
  caramel,
  lightBronze,
  bronze,
  taupe,
  ashBlonde,
  lightBrown,
  brown,
  darkBrown,
  black,
  charcoal,
  navy,
  emerald,
  peach,
  pink,
  rose,
  coral,
  plum,
  deepPlum,
  champagne,
  pearl,
  gold,
  roseGold,
  copper,
  nude,
  cherry,
  red,
  burgundy,
}

/// Every named colour, in families: the choice behind "Başka renk".
enum ColourFamily {
  skin(_skin),
  bronze(_bronze),
  blush(_blush),
  glow(_glow),
  shadow(_shadow),
  liner(_liner),
  brow(_brow),
  lip(_lip);

  const ColourFamily(this._colours);

  final List<_Colour> _colours;

  /// The family's colours, named in [s]'s language.
  List<NamedColour> colours(GlowStrings s) => _named(s, _colours);
}

/// Every named colour by family, with the family's name: "Ten" /
/// "Skin tone".
List<(String, List<NamedColour>)> colourFamilies(GlowStrings s) => [
      for (final family in ColourFamily.values)
        (s.products.colourFamily(family), family.colours(s)),
    ];

extension ProductCategoryCatalog on ProductCategory {
  ProductArea get area => switch (this) {
        ProductCategory.moisturizer ||
        ProductCategory.foundation ||
        ProductCategory.concealer ||
        ProductCategory.powder ||
        ProductCategory.bronzer ||
        ProductCategory.contour ||
        ProductCategory.blush ||
        ProductCategory.highlighter =>
          ProductArea.face,
        ProductCategory.eyeshadow ||
        ProductCategory.eyeliner ||
        ProductCategory.mascara ||
        ProductCategory.browPencil =>
          ProductArea.eyes,
        ProductCategory.lipBalm ||
        ProductCategory.lipstick ||
        ProductCategory.lipLiner =>
          ProductArea.lips,
      };

  /// Forms a product of this category comes in, the most usual first.
  List<ProductForm> get forms => switch (this) {
        ProductCategory.moisturizer => const [
            ProductForm.cream,
            ProductForm.gel,
            ProductForm.liquid,
          ],
        ProductCategory.foundation => const [
            ProductForm.liquid,
            ProductForm.cream,
            ProductForm.powder,
            ProductForm.stick,
          ],
        ProductCategory.concealer => const [
            ProductForm.liquid,
            ProductForm.cream,
            ProductForm.stick,
          ],
        ProductCategory.powder => const [ProductForm.powder],
        ProductCategory.bronzer ||
        ProductCategory.blush ||
        ProductCategory.highlighter =>
          const [
            ProductForm.powder,
            ProductForm.cream,
            ProductForm.liquid,
            ProductForm.stick,
          ],
        ProductCategory.contour => const [
            ProductForm.powder,
            ProductForm.cream,
            ProductForm.stick,
          ],
        ProductCategory.eyeshadow => const [
            ProductForm.powder,
            ProductForm.cream,
            ProductForm.stick,
          ],
        ProductCategory.eyeliner => const [
            ProductForm.pencil,
            ProductForm.liquid,
            ProductForm.gel,
          ],
        ProductCategory.mascara => const [ProductForm.liquid],
        ProductCategory.browPencil => const [
            ProductForm.pencil,
            ProductForm.gel,
            ProductForm.powder,
          ],
        ProductCategory.lipBalm => const [ProductForm.stick, ProductForm.cream],
        ProductCategory.lipstick => const [
            ProductForm.stick,
            ProductForm.liquid,
            ProductForm.cream,
          ],
        ProductCategory.lipLiner => const [ProductForm.pencil],
      };

  /// Colours offered first when adding a product of this category, named
  /// in [s]'s language; empty when its colour does not matter.
  List<NamedColour> palette(GlowStrings s) => _named(s, _palette);

  List<_Colour> get _palette => switch (this) {
        ProductCategory.moisturizer => const [],
        ProductCategory.foundation ||
        ProductCategory.concealer =>
          _skin,
        ProductCategory.powder => const [
            (ColourName.translucent, null),
            (ColourName.ivory, 0xFFF1DCCB),
            (ColourName.lightBeige, 0xFFE9CDB9),
            (ColourName.beige, 0xFFDDB89E),
            (ColourName.honey, 0xFFC99A76),
          ],
        ProductCategory.bronzer || ProductCategory.contour => _bronze,
        ProductCategory.blush => _blush,
        ProductCategory.highlighter => _glow,
        ProductCategory.eyeshadow => _shadow,
        ProductCategory.eyeliner => _liner,
        ProductCategory.mascara => const [
            (ColourName.black, 0xFF1E1A1B),
            (ColourName.brown, 0xFF5A3E33),
            (ColourName.navy, 0xFF27324F),
            (ColourName.clear, null),
          ],
        ProductCategory.browPencil => _brow,
        ProductCategory.lipBalm => const [
            (ColourName.colourless, null),
            (ColourName.nude, 0xFFD9A596),
            (ColourName.pink, 0xFFE39AA3),
            (ColourName.coral, 0xFFE0806E),
            (ColourName.cherry, 0xFFB8404F),
          ],
        ProductCategory.lipstick || ProductCategory.lipLiner => _lip,
      };
}

/// A colour of the catalog: its name and its value.
typedef _Colour = (ColourName, int?);

List<NamedColour> _named(GlowStrings s, List<_Colour> colours) => [
      for (final (name, argb) in colours)
        (name: s.products.colourName(name), argb: argb),
    ];

const _skin = <_Colour>[
  (ColourName.ivory, 0xFFF1DCCB),
  (ColourName.lightBeige, 0xFFE9CDB9),
  (ColourName.beige, 0xFFDDB89E),
  (ColourName.honey, 0xFFC99A76),
  (ColourName.caramel, 0xFFA9744F),
];

const _bronze = <_Colour>[
  (ColourName.lightBronze, 0xFFD4A98C),
  (ColourName.bronze, 0xFFC08A68),
  (ColourName.taupe, 0xFF9C8270),
  (ColourName.brown, 0xFF7A5640),
  (ColourName.darkBrown, 0xFF5C3F31),
];

const _blush = <_Colour>[
  (ColourName.peach, 0xFFEDA88E),
  (ColourName.pink, 0xFFE9A0A8),
  (ColourName.rose, 0xFFCF8F96),
  (ColourName.coral, 0xFFE07A64),
  (ColourName.plum, 0xFFA0566A),
];

const _glow = <_Colour>[
  (ColourName.champagne, 0xFFF1DCC0),
  (ColourName.pearl, 0xFFF3E9E4),
  (ColourName.gold, 0xFFE2C48E),
  (ColourName.roseGold, 0xFFE6B4A2),
  (ColourName.bronze, 0xFFC8996E),
];

const _shadow = <_Colour>[
  (ColourName.champagne, 0xFFEBD5B8),
  (ColourName.copper, 0xFFB8693F),
  (ColourName.taupe, 0xFF8E7666),
  (ColourName.deepPlum, 0xFF6B3A4F),
  (ColourName.charcoal, 0xFF4A4246),
];

const _liner = <_Colour>[
  (ColourName.black, 0xFF1E1A1B),
  (ColourName.brown, 0xFF5A3E33),
  (ColourName.charcoal, 0xFF4A4246),
  (ColourName.navy, 0xFF27324F),
  (ColourName.emerald, 0xFF1F5A4A),
];

const _brow = <_Colour>[
  (ColourName.ashBlonde, 0xFFA88F70),
  (ColourName.lightBrown, 0xFF8A6A58),
  (ColourName.brown, 0xFF6B4C3B),
  (ColourName.darkBrown, 0xFF4A3328),
  (ColourName.black, 0xFF261D1A),
];

const _lip = <_Colour>[
  (ColourName.nude, 0xFFC8907F),
  (ColourName.rose, 0xFFC46A72),
  (ColourName.coral, 0xFFD9634F),
  (ColourName.red, 0xFFA51E29),
  (ColourName.burgundy, 0xFF74203A),
];

/// A product's name and shade as the screens show them. What the app wrote
/// for the user follows the app's language: the category's name, which a
/// product saved without a name of its own gets, and a colour's name, which
/// the shade starts as. What the user typed stays as typed.
extension UserProductText on UserProduct {
  /// The product's name; one that only repeats its category's name, in any
  /// language, is the category's name in [s]'s language.
  String displayName(GlowStrings s) =>
      _inSomeLanguage((words) => category.label(words) == name)
          ? category.label(s)
          : name;

  /// The product's shade; one that is only the name of its catalog colour,
  /// in any language, is that colour's name in [s]'s language.
  String? displayShade(GlowStrings s) {
    final shade = this.shade;
    final colour = catalogColour;
    return shade == null || colour == null
        ? shade
        : s.products.colourName(colour);
  }

  /// The catalog colour the product was given: one with its colour value
  /// whose name, in any language, is its shade, or the first with its
  /// colour value when it has no shade. Null when the colour is its own.
  ColourName? get catalogColour {
    final argb = swatchColor;
    final shade = this.shade;
    for (final (name, value) in [
      ...category._palette,
      for (final family in ColourFamily.values) ...family._colours,
    ]) {
      if (value == argb &&
          (shade == null ||
              _inSomeLanguage(
                (words) => words.products.colourName(name) == shade,
              ))) {
        return name;
      }
    }
    return null;
  }
}

bool _inSomeLanguage(bool Function(GlowStrings words) test) => GlowLanguage
    .values
    .any((language) => test(GlowStrings.forLanguage(language)));
