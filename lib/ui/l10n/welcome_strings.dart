/// Text of the first screen and of its camera permission sheet.
abstract class WelcomeStrings {
  const WelcomeStrings();

  /// What a screen reader says for the drawn face at the top.
  String get heroSpoken;

  /// The title under the face.
  String get title;

  /// What a screen reader says before the three steps.
  String get howItWorks;

  // The three steps, a title and a line each.

  String get scanTitle;
  String get scanText;
  String get pickTitle;
  String get pickText;
  String get applyTitle;
  String get applyText;

  /// The main button, which asks for the camera.
  String get start;

  /// Under the main button.
  String get noAccount;

  // The camera permission sheet.

  String get cameraTitle;
  String get cameraLead;

  // What the app promises about the camera, a title and a line each.

  String get onPhoneTitle;
  String get onPhoneText;
  String get notSavedTitle;
  String get notSavedText;
  String get revocableTitle;
  String get revocableText;

  String get openCamera;
  String get withoutCamera;
}

class WelcomeStringsTr extends WelcomeStrings {
  const WelcomeStringsTr();

  @override
  String get heroSpoken => 'Manken: bronzerin ve allığın yeri yüzde işaretli';
  @override
  String get title => 'Yüzüne göre makyaj, adım adım.';
  @override
  String get howItWorks => 'Nasıl çalışır';
  @override
  String get scanTitle => 'Yüzünü tara';
  @override
  String get scanText => 'Yüz şekli, göz tipi, cilt ve alt ton';
  @override
  String get pickTitle => 'Görünümünü seç';
  @override
  String get pickText => 'Elindeki ürünlerle yapılabilenler önde';
  @override
  String get applyTitle => 'Yüzünde uygula';
  @override
  String get applyText => 'Kamerada çizgiler yüzüne oturur';
  @override
  String get start => 'Başlayalım';
  @override
  String get noAccount => 'Hesap açman gerekmez.';
  @override
  String get cameraTitle => 'Kamerana izin ver';
  @override
  String get cameraLead =>
      'Çizgileri yüzüne oturtmak için kamerayı kullanırız.';
  @override
  String get onPhoneTitle => 'Telefonunda işlenir';
  @override
  String get onPhoneText => 'Görüntü internete gönderilmez.';
  @override
  String get notSavedTitle => 'Kaydedilmez';
  @override
  String get notSavedText => 'Fotoğraf ya da video saklanmaz.';
  @override
  String get revocableTitle => 'İzni geri alabilirsin';
  @override
  String get revocableText => 'Telefonunun ayarlarından, istediğin an.';
  @override
  String get openCamera => 'Kamerayı aç';
  @override
  String get withoutCamera => 'Kamerasız devam et';
}

class WelcomeStringsEn extends WelcomeStrings {
  const WelcomeStringsEn();

  @override
  String get heroSpoken =>
      'Mannequin with the places for bronzer and blush marked on the face';
  @override
  String get title => 'Makeup for your face, step by step.';
  @override
  String get howItWorks => 'How it works';
  @override
  String get scanTitle => 'Scan your face';
  @override
  String get scanText => 'Face shape, eye shape, skin and undertone';
  @override
  String get pickTitle => 'Pick a look';
  @override
  String get pickText => 'The ones your products can do come first';
  @override
  String get applyTitle => 'Apply it on your face';
  @override
  String get applyText => 'On camera, the guides sit on your face';
  @override
  String get start => 'Get started';
  @override
  String get noAccount => 'No account needed.';
  @override
  String get cameraTitle => 'Allow the camera';
  @override
  String get cameraLead => 'We use the camera to fit the guides to your face.';
  @override
  String get onPhoneTitle => 'Processed on your phone';
  @override
  String get onPhoneText => 'The picture isn’t sent over the internet.';
  @override
  String get notSavedTitle => 'Nothing is saved';
  @override
  String get notSavedText => 'No photo or video is kept.';
  @override
  String get revocableTitle => 'You can take it back';
  @override
  String get revocableText => 'In your phone’s settings, whenever you like.';
  @override
  String get openCamera => 'Turn on the camera';
  @override
  String get withoutCamera => 'Continue without camera';
}
