import 'package:flutter/widgets.dart';

/// The live camera's words, in Turkish or English after the app's language.
///
/// Kept apart from the UI's strings so the camera can be worked on without
/// touching them; they can move into `GlowStrings` once both settle.
abstract class CameraStrings {
  const CameraStrings();

  static CameraStrings of(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'en'
          ? const _English()
          : const _Turkish();

  /// On a chip over the picture once the guide sits on the face.
  String get faceLocked;

  /// On the chip while there is no face in the picture.
  String get lookingForFace;

  String get starting;
  String get permissionDenied;
  String get noCamera;
  String get failed;
  String get openSettings;
  String get tryAgain;

  /// What a screen reader says for the live picture.
  String get liveSpoken;
}

class _Turkish extends CameraStrings {
  const _Turkish();

  @override
  String get faceLocked => 'Yüzüne kilitlendi';
  @override
  String get lookingForFace => 'Yüzünü arıyorum';
  @override
  String get starting => 'Kamera açılıyor';
  @override
  String get permissionDenied =>
      'Kameraya izin yok. Ayarlardan izin verirsen yüzünde gösterebilirim.';
  @override
  String get noCamera => 'Bu telefonda ön kamera bulunamadı.';
  @override
  String get failed => 'Kamera açılamadı.';
  @override
  String get openSettings => 'Ayarları aç';
  @override
  String get tryAgain => 'Tekrar dene';
  @override
  String get liveSpoken => 'Canlı kamera görüntüsü';
}

class _English extends CameraStrings {
  const _English();

  @override
  String get faceLocked => 'Locked on your face';
  @override
  String get lookingForFace => 'Looking for your face';
  @override
  String get starting => 'Starting the camera';
  @override
  String get permissionDenied =>
      'No camera access. Allow it in Settings and I can show it on your face.';
  @override
  String get noCamera => 'This phone has no front camera.';
  @override
  String get failed => 'The camera could not start.';
  @override
  String get openSettings => 'Open Settings';
  @override
  String get tryAgain => 'Try again';
  @override
  String get liveSpoken => 'Live camera picture';
}
