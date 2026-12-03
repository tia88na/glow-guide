/// Shared data model between the UI and the camera/analysis side.
///
/// This file is the contract. The UI builds screens against these types with
/// mock data; the camera and analysis code fills them with real data later.
/// Neither side should change this file alone — agree on changes first.

/// A face zone a product is applied to.
///
/// Phase 1: identified by name only, drawn from hard-coded landmark indices.
/// Phase 2: the zone editor exports triangle indices into `zones.json` and
/// [id] becomes the key into that file. The UI never needs to know which.
enum ZoneId {
  wholeFace,
  underEyeLeft,
  underEyeRight,
  templeLeft,
  templeRight,
  jawLeft,
  jawRight,
  noseSideLeft,
  noseSideRight,
  noseBridge,
  cheekLeft,
  cheekRight,
  cheekboneLeft,
  cheekboneRight,
  cupidsBow,
  chin,
  eyelidLeft,
  eyelidRight,
  lashLineLeft,
  lashLineRight,
  browLeft,
  browRight,
  lips,
}

/// Product category a step needs. Used to skip steps the user does not own.
enum ProductCategory {
  moisturizer,
  foundation,
  concealer,
  powder,
  bronzer,
  contour,
  blush,
  highlighter,
  eyeshadow,
  eyeliner,
  mascara,
  browPencil,
  lipBalm,
  lipstick,
  lipLiner,
}

/// Product form, because the instruction text changes with it
/// (a cream blush is applied differently from a powder one).
enum ProductForm { cream, powder, liquid, stick, pencil, gel }

/// One product the user owns.
class UserProduct {
  const UserProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.form,
    this.shade,
    this.swatchColor,
  });

  final String id;
  final String name;
  final ProductCategory category;
  final ProductForm form;

  /// Free text as the user entered it, e.g. "W2", "cool pink".
  final String? shade;

  /// ARGB value used for the swatch dot in the UI. Null means grey.
  final int? swatchColor;
}

/// One step of a look.
class LookStep {
  const LookStep({
    required this.id,
    required this.title,
    required this.instruction,
    required this.zones,
    required this.category,
    this.preferredForm,
    this.zoneLabel,
    this.tip,
    this.estimatedSeconds,
    this.optional = false,
  });

  final String id;

  /// Short title, e.g. "Cream blush".
  final String title;

  /// What to do, one or two sentences.
  final String instruction;

  /// Zones this step paints on the face.
  final List<ZoneId> zones;

  /// Product needed. If the user owns nothing in this category the step is
  /// skipped (or shown greyed out) and the look adapts.
  final ProductCategory category;

  /// Preferred form when it matters for the result.
  final ProductForm? preferredForm;

  /// Human label for the zone, shown as a chip, e.g. "Cheekbone".
  final String? zoneLabel;

  /// Extra advice shown under the instruction.
  final String? tip;

  final int? estimatedSeconds;

  /// Optional steps can be dropped without breaking the look.
  final bool optional;
}

/// A complete makeup look.
class Look {
  const Look({
    required this.id,
    required this.name,
    required this.description,
    required this.steps,
    this.difficulty = LookDifficulty.easy,
    this.accentColor,
  });

  final String id;

  /// Display name, e.g. "Clean Girl".
  final String name;

  final String description;

  final List<LookStep> steps;

  final LookDifficulty difficulty;

  /// ARGB value for the look's card in the UI.
  final int? accentColor;

  int get stepCount => steps.length;
}

enum LookDifficulty { easy, medium, hard }

/// Result of the face scan. The UI shows it; the analysis code produces it.
class FaceProfile {
  const FaceProfile({
    required this.faceShape,
    required this.eyeShape,
    required this.skinType,
    required this.undertone,
  });

  final FaceShape faceShape;
  final EyeShape eyeShape;
  final SkinType skinType;
  final Undertone undertone;
}

enum FaceShape { oval, longOval, round, square, heart, diamond }

enum EyeShape { almond, monolid, hooded, round, upturned, downturned }

enum SkinType { dry, oily, combination, normal }

enum Undertone { warm, cool, neutral }
