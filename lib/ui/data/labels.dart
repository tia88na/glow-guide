import '../../models/look.dart';

// Turkish display names for the shared enums.
//
// Uppercase labels must be written out by hand where needed: in Dart,
// 'i'.toUpperCase() is 'I', not the Turkish 'İ'.

extension FaceShapeLabel on FaceShape {
  String get label => switch (this) {
        FaceShape.oval => 'Oval',
        FaceShape.longOval => 'Uzun oval',
        FaceShape.round => 'Yuvarlak',
        FaceShape.square => 'Kare',
        FaceShape.heart => 'Kalp',
        FaceShape.diamond => 'Elmas',
      };

  /// The label as a phrase that stands alone, e.g. "Uzun oval yüz".
  String get phrase => switch (this) {
        FaceShape.oval => 'Oval yüz',
        FaceShape.longOval => 'Uzun oval yüz',
        FaceShape.round => 'Yuvarlak yüz',
        FaceShape.square => 'Kare yüz',
        FaceShape.heart => 'Kalp biçimli yüz',
        FaceShape.diamond => 'Elmas biçimli yüz',
      };
}

extension EyeShapeLabel on EyeShape {
  String get label => switch (this) {
        EyeShape.almond => 'Badem',
        EyeShape.monolid => 'Tek katlı kapak',
        EyeShape.hooded => 'Düşük kapak',
        EyeShape.round => 'Yuvarlak',
        EyeShape.upturned => 'Yukarı çekik',
        EyeShape.downturned => 'Aşağı çekik',
      };

  /// The label as a phrase that stands alone, e.g. "Badem göz".
  String get phrase => switch (this) {
        EyeShape.almond => 'Badem göz',
        EyeShape.monolid => 'Tek katlı göz kapağı',
        EyeShape.hooded => 'Düşük göz kapağı',
        EyeShape.round => 'Yuvarlak göz',
        EyeShape.upturned => 'Yukarı çekik göz',
        EyeShape.downturned => 'Aşağı çekik göz',
      };
}

extension SkinTypeLabel on SkinType {
  String get label => switch (this) {
        SkinType.dry => 'Kuru',
        SkinType.oily => 'Yağlı',
        SkinType.combination => 'Karma',
        SkinType.normal => 'Normal',
      };

  /// The label as a phrase that stands alone, e.g. "Karma cilt".
  String get phrase => '$label cilt';
}

extension UndertoneLabel on Undertone {
  String get label => switch (this) {
        Undertone.warm => 'Sıcak',
        Undertone.cool => 'Soğuk',
        Undertone.neutral => 'Nötr',
      };
}

extension LookDifficultyLabel on LookDifficulty {
  String get label => switch (this) {
        LookDifficulty.easy => 'Kolay',
        LookDifficulty.medium => 'Orta',
        LookDifficulty.hard => 'Zor',
      };
}

extension ProductCategoryLabel on ProductCategory {
  String get label => switch (this) {
        ProductCategory.moisturizer => 'Nemlendirici',
        ProductCategory.foundation => 'Fondöten',
        ProductCategory.concealer => 'Kapatıcı',
        ProductCategory.powder => 'Pudra',
        ProductCategory.bronzer => 'Bronzer',
        ProductCategory.contour => 'Kontür',
        ProductCategory.blush => 'Allık',
        ProductCategory.highlighter => 'Aydınlatıcı',
        ProductCategory.eyeshadow => 'Far',
        ProductCategory.eyeliner => 'Eyeliner',
        ProductCategory.mascara => 'Maskara',
        ProductCategory.browPencil => 'Kaş kalemi',
        ProductCategory.lipBalm => 'Dudak balmı',
        ProductCategory.lipstick => 'Ruj',
        ProductCategory.lipLiner => 'Dudak kalemi',
      };
}

extension ProductFormLabel on ProductForm {
  String get label => switch (this) {
        ProductForm.cream => 'Krem',
        ProductForm.powder => 'Toz',
        ProductForm.liquid => 'Likit',
        ProductForm.stick => 'Stick',
        ProductForm.pencil => 'Kalem',
        ProductForm.gel => 'Jel',
      };
}
