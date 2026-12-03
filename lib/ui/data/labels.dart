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

extension ZoneIdLabel on ZoneId {
  /// The zone as it reads inside a sentence: "sol şakak", "burun sırtı".
  String get phrase => switch (this) {
        ZoneId.wholeFace => 'tüm yüz',
        ZoneId.underEyeLeft => 'sol göz altı',
        ZoneId.underEyeRight => 'sağ göz altı',
        ZoneId.templeLeft => 'sol şakak',
        ZoneId.templeRight => 'sağ şakak',
        ZoneId.jawLeft => 'çene hattının solu',
        ZoneId.jawRight => 'çene hattının sağı',
        ZoneId.noseSideLeft => 'burnun sol yanı',
        ZoneId.noseSideRight => 'burnun sağ yanı',
        ZoneId.noseBridge => 'burun sırtı',
        ZoneId.cheekLeft => 'sol yanak',
        ZoneId.cheekRight => 'sağ yanak',
        ZoneId.cheekboneLeft => 'sol elmacık kemiği',
        ZoneId.cheekboneRight => 'sağ elmacık kemiği',
        ZoneId.cupidsBow => 'dudak kavsi',
        ZoneId.chin => 'çene ucu',
        ZoneId.eyelidLeft => 'sol göz kapağı',
        ZoneId.eyelidRight => 'sağ göz kapağı',
        ZoneId.lashLineLeft => 'sol kirpik dibi',
        ZoneId.lashLineRight => 'sağ kirpik dibi',
        ZoneId.browLeft => 'sol kaş',
        ZoneId.browRight => 'sağ kaş',
        ZoneId.lips => 'dudaklar',
      };

  /// The same zone on the other side of the face; null for one in the
  /// middle.
  ZoneId? get otherSide => switch (this) {
        ZoneId.underEyeLeft => ZoneId.underEyeRight,
        ZoneId.underEyeRight => ZoneId.underEyeLeft,
        ZoneId.templeLeft => ZoneId.templeRight,
        ZoneId.templeRight => ZoneId.templeLeft,
        ZoneId.jawLeft => ZoneId.jawRight,
        ZoneId.jawRight => ZoneId.jawLeft,
        ZoneId.noseSideLeft => ZoneId.noseSideRight,
        ZoneId.noseSideRight => ZoneId.noseSideLeft,
        ZoneId.cheekLeft => ZoneId.cheekRight,
        ZoneId.cheekRight => ZoneId.cheekLeft,
        ZoneId.cheekboneLeft => ZoneId.cheekboneRight,
        ZoneId.cheekboneRight => ZoneId.cheekboneLeft,
        ZoneId.eyelidLeft => ZoneId.eyelidRight,
        ZoneId.eyelidRight => ZoneId.eyelidLeft,
        ZoneId.lashLineLeft => ZoneId.lashLineRight,
        ZoneId.lashLineRight => ZoneId.lashLineLeft,
        ZoneId.browLeft => ZoneId.browRight,
        ZoneId.browRight => ZoneId.browLeft,
        ZoneId.wholeFace ||
        ZoneId.noseBridge ||
        ZoneId.cupidsBow ||
        ZoneId.chin ||
        ZoneId.lips =>
          null,
      };

  /// The zone and its [otherSide] together: "şakaklar". Null for a zone in
  /// the middle.
  String? get pairPhrase => switch (this) {
        ZoneId.underEyeLeft || ZoneId.underEyeRight => 'göz altları',
        ZoneId.templeLeft || ZoneId.templeRight => 'şakaklar',
        ZoneId.jawLeft || ZoneId.jawRight => 'çene hattı',
        ZoneId.noseSideLeft || ZoneId.noseSideRight => 'burun yanları',
        ZoneId.cheekLeft || ZoneId.cheekRight => 'yanaklar',
        ZoneId.cheekboneLeft || ZoneId.cheekboneRight => 'elmacık kemikleri',
        ZoneId.eyelidLeft || ZoneId.eyelidRight => 'göz kapakları',
        ZoneId.lashLineLeft || ZoneId.lashLineRight => 'kirpik dipleri',
        ZoneId.browLeft || ZoneId.browRight => 'kaşlar',
        ZoneId.wholeFace ||
        ZoneId.noseBridge ||
        ZoneId.cupidsBow ||
        ZoneId.chin ||
        ZoneId.lips =>
          null,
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
