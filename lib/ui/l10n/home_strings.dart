/// Text of the home screen.
abstract class HomeStrings {
  const HomeStrings();

  String get hello;

  /// Tooltip of the gear that opens the settings.
  String get settings;

  String get scanFace;
  String get addProduct;

  /// Title of the card with the look the user left halfway.
  String get resumeTitle;

  /// "Sıradaki: Bronzer" / "Next: Bronzer".
  String nextStep(String category);

  String get allStepsDone;

  /// Tooltip of the card's round button.
  String get resume;

  String get looksTitle;
  String get seeAll;
  String get noLooks;
}

class HomeStringsTr extends HomeStrings {
  const HomeStringsTr();

  @override
  String get hello => 'Merhaba';
  @override
  String get settings => 'Ayarlar';
  @override
  String get scanFace => 'Yüzünü tara';
  @override
  String get addProduct => 'Ürün ekle';
  @override
  String get resumeTitle => 'Kaldığın yer';
  @override
  String nextStep(String category) => 'Sıradaki: $category';
  @override
  String get allStepsDone => 'Bütün adımlar bitti';
  @override
  String get resume => 'Devam et';
  @override
  String get looksTitle => 'Görünümler';
  @override
  String get seeAll => 'Tümü';
  @override
  String get noLooks => 'Henüz görünüm yok.';
}

class HomeStringsEn extends HomeStrings {
  const HomeStringsEn();

  @override
  String get hello => 'Hello';
  @override
  String get settings => 'Settings';
  @override
  String get scanFace => 'Scan your face';
  @override
  String get addProduct => 'Add product';
  @override
  String get resumeTitle => 'Where you left off';
  @override
  String nextStep(String category) => 'Next: $category';
  @override
  String get allStepsDone => 'All steps done';
  @override
  String get resume => 'Continue';
  @override
  String get looksTitle => 'Looks';
  @override
  String get seeAll => 'See all';
  @override
  String get noLooks => 'No looks yet.';
}
