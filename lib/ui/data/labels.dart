import '../../models/look.dart';
import '../l10n/glow_strings.dart';

// Display names for the shared enums, in the app's language:
// `profile.faceShape.label(s)` with `s = GlowStrings.of(context)`. The
// words themselves are in l10n/glow_strings.dart.

extension FaceShapeLabel on FaceShape {
  String label(GlowStrings s) => s.faceShape(this);

  /// The label as a phrase that stands alone: "Uzun oval yüz".
  String phrase(GlowStrings s) => s.faceShapePhrase(this);
}

extension EyeShapeLabel on EyeShape {
  String label(GlowStrings s) => s.eyeShape(this);

  /// The label as a phrase that stands alone: "Badem göz".
  String phrase(GlowStrings s) => s.eyeShapePhrase(this);
}

extension SkinTypeLabel on SkinType {
  String label(GlowStrings s) => s.skinType(this);

  /// The label as a phrase that stands alone: "Karma cilt".
  String phrase(GlowStrings s) => s.skinTypePhrase(this);
}

extension UndertoneLabel on Undertone {
  String label(GlowStrings s) => s.undertone(this);

  /// The label as a phrase that stands alone: "Sıcak alt ton".
  String phrase(GlowStrings s) => s.undertonePhrase(this);
}

extension LookDifficultyLabel on LookDifficulty {
  String label(GlowStrings s) => s.difficulty(this);
}

extension ProductCategoryLabel on ProductCategory {
  String label(GlowStrings s) => s.category(this);
}

extension ProductFormLabel on ProductForm {
  String label(GlowStrings s) => s.productForm(this);
}

extension ZoneIdLabel on ZoneId {
  /// The zone as it reads inside a sentence: "sol şakak", "burun sırtı".
  String phrase(GlowStrings s) => s.zone(this);

  /// The zone and its [otherSide] together: "şakaklar". Null for a zone in
  /// the middle.
  String? pairPhrase(GlowStrings s) => s.zonePair(this);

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
}
