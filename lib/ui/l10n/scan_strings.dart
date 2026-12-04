import '../../models/look.dart';

/// Text of the scan result and the trait picker.
abstract class ScanStrings {
  const ScanStrings();

  /// The chip over the scanned face.
  String get scanDone;

  /// "Yüzünü tanıdım" / "Here’s what I found".
  String get title;

  /// Under the title: the traits below can be corrected.
  String get correctHint;

  /// [title] when the traits were picked by hand on "Yüzünü kur", not
  /// found by a scan: "Yüzün hazır" / "Here’s your face".
  String get pickedTitle;

  /// [title] for the face saved before, opened from the settings: "Yüzün"
  /// / "Your face".
  String get savedTitle;

  /// [correctHint] when the traits were picked by hand or saved before.
  String get changeHint;

  // The four traits, on their tiles and as the title of the list that
  // corrects one.
  String get faceShape;
  String get eyeShape;
  String get skinType;
  String get undertone;

  /// What a screen reader says for a trait's tile:
  /// "Yüz şekli: Oval. Değiştir" / "Face shape: Oval. Change".
  String traitSpoken(String trait, String value);

  /// Heading over the tips.
  String get forYou;

  // A tip is a bold lead and one sentence after it (data/face_advice.dart).

  /// Lead of the contour tip, such as "Kalp yüz." / "Heart-shaped face."
  String contourLead(FaceShape shape);

  /// Where contour goes on a [shape] face, and what it does.
  String contourTip(FaceShape shape);

  /// Lead of the skin tip, such as "Kuru cilt." / "Dry skin."
  String skinLead(SkinType type);

  /// Which textures suit a [type] skin.
  String skinTip(SkinType type);

  // The buttons along the bottom.
  String get rescan;
  String get continueLabel;

  /// [rescan] when the traits were not just found by a scan: there may
  /// have been no scan to do again.
  String get scanFace;

  /// [continueLabel] for the face saved before: what was changed here is
  /// kept.
  String get save;

  /// Under the trait picker's title.
  String get pickerHint;
}

class ScanStringsTr extends ScanStrings {
  const ScanStringsTr();

  @override
  String get scanDone => 'Tarama tamamlandı';
  @override
  String get title => 'Yüzünü tanıdım';
  @override
  String get correctHint => 'Yanlış bir şey varsa dokunup değiştir.';
  @override
  String get pickedTitle => 'Yüzün hazır';
  @override
  String get savedTitle => 'Yüzün';
  @override
  String get changeHint => 'Değiştirmek istediğine dokun.';
  @override
  String get faceShape => 'Yüz şekli';
  @override
  String get eyeShape => 'Göz tipi';
  @override
  String get skinType => 'Cilt tipi';
  @override
  String get undertone => 'Alt ton';
  @override
  String traitSpoken(String trait, String value) => '$trait: $value. Değiştir';
  @override
  String get forYou => 'Senin için';

  @override
  String contourLead(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Oval yüz.',
        FaceShape.longOval => 'Uzun oval yüz.',
        FaceShape.round => 'Yuvarlak yüz.',
        FaceShape.square => 'Kare yüz.',
        FaceShape.heart => 'Kalp yüz.',
        FaceShape.diamond => 'Elmas yüz.',
      };

  @override
  String contourTip(FaceShape shape) => switch (shape) {
        FaceShape.oval =>
          'Kontürü elmacık altına hafifçe sür; fazlası gerekmez.',
        FaceShape.longOval =>
          'Kontürü saç çizgisine ve çene ucuna sür; yüz daha kısa görünür.',
        FaceShape.round =>
          'Kontürü şakaktan elmacık altına doğru çapraz sür; yüz daha ince '
              'görünür.',
        FaceShape.square =>
          'Kontürü çene köşelerine ve şakaklara sür; köşeler yumuşar.',
        FaceShape.heart =>
          'Kontürü şakaklara ve alnın iki yanına sür; alın daha dar görünür.',
        FaceShape.diamond =>
          'Kontürü elmacık kemiklerinin altına sür; alnın ortasını ve çeneyi '
              'aydınlat.',
      };

  @override
  String skinLead(SkinType type) => switch (type) {
        SkinType.dry => 'Kuru cilt.',
        SkinType.oily => 'Yağlı cilt.',
        SkinType.combination => 'T bölgen parlak.',
        SkinType.normal => 'Normal cilt.',
      };

  @override
  String skinTip(SkinType type) => switch (type) {
        SkinType.dry => 'Pudrayı azalt; allık ve aydınlatıcı krem olsun.',
        SkinType.oily =>
          'İnce bir pudrayla sabitle; toz allık daha uzun kalır.',
        SkinType.combination =>
          'Pudra yalnız burun ve alına; allık krem olsun.',
        SkinType.normal =>
          'Krem de toz da olur; pudrayı yalnız gerekirse kullan.',
      };

  @override
  String get rescan => 'Tekrar tara';
  @override
  String get continueLabel => 'Devam et';
  @override
  String get scanFace => 'Yüzünü tara';
  @override
  String get save => 'Kaydet';
  @override
  String get pickerHint => 'Sana en yakın olanı seç.';
}

class ScanStringsEn extends ScanStrings {
  const ScanStringsEn();

  @override
  String get scanDone => 'Scan complete';
  @override
  String get title => 'Here’s what I found';
  @override
  String get correctHint => 'If anything’s off, tap to change it.';
  @override
  String get pickedTitle => 'Here’s your face';
  @override
  String get savedTitle => 'Your face';
  @override
  String get changeHint => 'Tap any of them to change it.';
  @override
  String get faceShape => 'Face shape';
  @override
  String get eyeShape => 'Eye shape';
  @override
  String get skinType => 'Skin type';
  @override
  String get undertone => 'Undertone';
  @override
  String traitSpoken(String trait, String value) => '$trait: $value. Change';
  @override
  String get forYou => 'For you';

  @override
  String contourLead(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Oval face.',
        FaceShape.longOval => 'Long oval face.',
        FaceShape.round => 'Round face.',
        FaceShape.square => 'Square face.',
        FaceShape.heart => 'Heart-shaped face.',
        FaceShape.diamond => 'Diamond-shaped face.',
      };

  @override
  String contourTip(FaceShape shape) => switch (shape) {
        FaceShape.oval =>
          'A light sweep of contour under your cheekbones is all you need.',
        FaceShape.longOval =>
          'Contour along your hairline and the tip of your chin to shorten '
              'the face.',
        FaceShape.round =>
          'Sweep contour diagonally from your temples down under your '
              'cheekbones to slim the face.',
        FaceShape.square =>
          'Contour the corners of your jaw and your temples to soften the '
              'angles.',
        FaceShape.heart =>
          'Contour your temples and the sides of your forehead to make it '
              'look narrower.',
        FaceShape.diamond =>
          'Contour under your cheekbones, then highlight the center of your '
              'forehead and your chin.',
      };

  @override
  String skinLead(SkinType type) => switch (type) {
        SkinType.dry => 'Dry skin.',
        SkinType.oily => 'Oily skin.',
        SkinType.combination => 'Your T-zone gets shiny.',
        SkinType.normal => 'Normal skin.',
      };

  @override
  String skinTip(SkinType type) => switch (type) {
        SkinType.dry =>
          'Go easy on powder; reach for cream blush and highlighter.',
        SkinType.oily =>
          'Set with a fine dusting of powder; powder blush lasts longer.',
        SkinType.combination =>
          'Powder just your nose and forehead, and go for a cream blush.',
        SkinType.normal =>
          'Cream and powder formulas both work; set with powder only if you '
              'need to.',
      };

  @override
  String get rescan => 'Scan again';
  @override
  String get continueLabel => 'Continue';
  @override
  String get scanFace => 'Scan your face';
  @override
  String get save => 'Save';
  @override
  String get pickerHint => 'Pick the closest match.';
}
