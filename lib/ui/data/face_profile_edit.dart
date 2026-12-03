import '../../models/look.dart';

/// [FaceProfile] has no copyWith; this adds one on the UI side, so the user
/// can correct a single trait without the shared model file changing.
extension FaceProfileEdit on FaceProfile {
  FaceProfile copyWith({
    FaceShape? faceShape,
    EyeShape? eyeShape,
    SkinType? skinType,
    Undertone? undertone,
  }) {
    return FaceProfile(
      faceShape: faceShape ?? this.faceShape,
      eyeShape: eyeShape ?? this.eyeShape,
      skinType: skinType ?? this.skinType,
      undertone: undertone ?? this.undertone,
    );
  }
}
