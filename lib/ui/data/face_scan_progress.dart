import '../../models/look.dart';

/// The four things the face scan finds, in the order the scan screen lists
/// them.
enum FaceTrait {
  faceShape,
  eyeShape,
  skinType,
  undertone;

  /// Read from the picture's colours, so it needs light: the scan waits
  /// for it in a dark room.
  bool get readsColour => this == skinType || this == undertone;
}

/// How far the face scan has got: what the camera side reports while the
/// scan runs, for the scan screen to show.
class FaceScanProgress {
  const FaceScanProgress({
    this.faceFound = false,
    this.faceShape,
    this.eyeShape,
    this.skinType,
    this.undertone,
    this.lowLight = false,
  });

  /// There is a face in the oval. Until there is, the screen asks the user
  /// to bring it in.
  final bool faceFound;

  final FaceShape? faceShape;
  final EyeShape? eyeShape;
  final SkinType? skinType;
  final Undertone? undertone;

  /// The picture is too dark to read colours by.
  final bool lowLight;

  /// Whether the scan has found [trait].
  bool has(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => faceShape != null,
        FaceTrait.eyeShape => eyeShape != null,
        FaceTrait.skinType => skinType != null,
        FaceTrait.undertone => undertone != null,
      };

  /// The traits found so far, in [FaceTrait] order.
  List<FaceTrait> get found => [
        for (final trait in FaceTrait.values)
          if (has(trait)) trait,
      ];

  /// The trait the scan is reading: the first one not found yet. Null once
  /// every trait is.
  FaceTrait? get current {
    for (final trait in FaceTrait.values) {
      if (!has(trait)) return trait;
    }
    return null;
  }

  bool get isComplete => current == null;

  /// What the scan found, once it has every trait.
  FaceProfile? get profile {
    final faceShape = this.faceShape;
    final eyeShape = this.eyeShape;
    final skinType = this.skinType;
    final undertone = this.undertone;
    if (faceShape == null ||
        eyeShape == null ||
        skinType == null ||
        undertone == null) {
      return null;
    }
    return FaceProfile(
      faceShape: faceShape,
      eyeShape: eyeShape,
      skinType: skinType,
      undertone: undertone,
    );
  }
}
