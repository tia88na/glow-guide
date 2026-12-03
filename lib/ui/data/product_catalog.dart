import '../../models/look.dart';

// What the UI knows about product categories beyond the shared model: where
// on the face they go, the forms they come in and the colours offered when
// one is added.

/// Where on the face a product goes; the products screen groups by it.
enum ProductArea {
  face('Yüz'),
  eyes('Göz'),
  lips('Dudak');

  const ProductArea(this.label);

  final String label;

  /// Categories of this area, in the order a look applies them.
  List<ProductCategory> get categories => [
        for (final category in ProductCategory.values)
          if (category.area == this) category,
      ];
}

/// A colour with a Turkish name, offered when adding a product.
///
/// [argb] is null for a product without a colour of its own, such as a
/// clear lip balm or a translucent powder.
typedef NamedColour = ({String name, int? argb});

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

  /// Colours offered first when adding a product of this category; empty
  /// when its colour does not matter.
  List<NamedColour> get palette => switch (this) {
        ProductCategory.moisturizer => const [],
        ProductCategory.foundation ||
        ProductCategory.concealer =>
          _skin,
        ProductCategory.powder => const [
            (name: 'Şeffaf', argb: null),
            (name: 'Fildişi', argb: 0xFFF1DCCB),
            (name: 'Açık bej', argb: 0xFFE9CDB9),
            (name: 'Bej', argb: 0xFFDDB89E),
            (name: 'Bal', argb: 0xFFC99A76),
          ],
        ProductCategory.bronzer || ProductCategory.contour => _bronze,
        ProductCategory.blush => _blush,
        ProductCategory.highlighter => _glow,
        ProductCategory.eyeshadow => _shadow,
        ProductCategory.eyeliner => _liner,
        ProductCategory.mascara => const [
            (name: 'Siyah', argb: 0xFF1E1A1B),
            (name: 'Kahve', argb: 0xFF5A3E33),
            (name: 'Lacivert', argb: 0xFF27324F),
            (name: 'Şeffaf', argb: null),
          ],
        ProductCategory.browPencil => _brow,
        ProductCategory.lipBalm => const [
            (name: 'Renksiz', argb: null),
            (name: 'Nude', argb: 0xFFD9A596),
            (name: 'Pembe', argb: 0xFFE39AA3),
            (name: 'Mercan', argb: 0xFFE0806E),
            (name: 'Kiraz', argb: 0xFFB8404F),
          ],
        ProductCategory.lipstick || ProductCategory.lipLiner => _lip,
      };
}

/// Every named colour, in families: the choice behind "Başka renk".
const colourFamilies = <(String, List<NamedColour>)>[
  ('Ten', _skin),
  ('Bronz ve kontür', _bronze),
  ('Allık', _blush),
  ('Işıltı', _glow),
  ('Far', _shadow),
  ('Göz kalemi', _liner),
  ('Kaş', _brow),
  ('Dudak', _lip),
];

const _skin = <NamedColour>[
  (name: 'Fildişi', argb: 0xFFF1DCCB),
  (name: 'Açık bej', argb: 0xFFE9CDB9),
  (name: 'Bej', argb: 0xFFDDB89E),
  (name: 'Bal', argb: 0xFFC99A76),
  (name: 'Karamel', argb: 0xFFA9744F),
];

const _bronze = <NamedColour>[
  (name: 'Açık bronz', argb: 0xFFD4A98C),
  (name: 'Bronz', argb: 0xFFC08A68),
  (name: 'Taupe', argb: 0xFF9C8270),
  (name: 'Kahve', argb: 0xFF7A5640),
  (name: 'Koyu kahve', argb: 0xFF5C3F31),
];

const _blush = <NamedColour>[
  (name: 'Şeftali', argb: 0xFFEDA88E),
  (name: 'Pembe', argb: 0xFFE9A0A8),
  (name: 'Gül', argb: 0xFFCF8F96),
  (name: 'Mercan', argb: 0xFFE07A64),
  (name: 'Erik', argb: 0xFFA0566A),
];

const _glow = <NamedColour>[
  (name: 'Şampanya', argb: 0xFFF1DCC0),
  (name: 'İnci', argb: 0xFFF3E9E4),
  (name: 'Altın', argb: 0xFFE2C48E),
  (name: 'Gül altın', argb: 0xFFE6B4A2),
  (name: 'Bronz', argb: 0xFFC8996E),
];

const _shadow = <NamedColour>[
  (name: 'Şampanya', argb: 0xFFEBD5B8),
  (name: 'Bakır', argb: 0xFFB8693F),
  (name: 'Taupe', argb: 0xFF8E7666),
  (name: 'Mürdüm', argb: 0xFF6B3A4F),
  (name: 'Füme', argb: 0xFF4A4246),
];

const _liner = <NamedColour>[
  (name: 'Siyah', argb: 0xFF1E1A1B),
  (name: 'Kahve', argb: 0xFF5A3E33),
  (name: 'Füme', argb: 0xFF4A4246),
  (name: 'Lacivert', argb: 0xFF27324F),
  (name: 'Zümrüt', argb: 0xFF1F5A4A),
];

const _brow = <NamedColour>[
  (name: 'Küllü sarı', argb: 0xFFA88F70),
  (name: 'Açık kahve', argb: 0xFF8A6A58),
  (name: 'Kahve', argb: 0xFF6B4C3B),
  (name: 'Koyu kahve', argb: 0xFF4A3328),
  (name: 'Siyah', argb: 0xFF261D1A),
];

const _lip = <NamedColour>[
  (name: 'Nude', argb: 0xFFC8907F),
  (name: 'Gül', argb: 0xFFC46A72),
  (name: 'Mercan', argb: 0xFFD9634F),
  (name: 'Kırmızı', argb: 0xFFA51E29),
  (name: 'Vişne', argb: 0xFF74203A),
];
