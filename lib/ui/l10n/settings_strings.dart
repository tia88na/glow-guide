/// Text of the settings page and its language page.
abstract class SettingsStrings {
  const SettingsStrings();

  String get title;

  /// Heading over the face card.
  String get yourFace;

  /// Under the face shape: "Badem göz · Karma cilt · Sıcak alt ton".
  String faceTraits(String eyes, String skin, String undertone);

  String get rescan;

  /// Heading over the language row.
  String get app;

  String get language;

  /// The language row's value while the app follows the phone:
  /// "Telefonun dili · Türkçe".
  String followingPhone(String language);

  /// Heading over the version row.
  String get about;

  String get version;

  // The language page.

  String get languageHint;
  String get phoneLanguage;

  /// Under "Telefonun dili": "Şu an Türkçe".
  String phoneLanguageNow(String language);

  String get phoneLanguageNote;
}

class SettingsStringsTr extends SettingsStrings {
  const SettingsStringsTr();

  @override
  String get title => 'Ayarlar';
  @override
  String get yourFace => 'Yüzün';
  @override
  String faceTraits(String eyes, String skin, String undertone) =>
      '$eyes · $skin · $undertone';
  @override
  String get rescan => 'Yüzünü yeniden tara';
  @override
  String get app => 'Uygulama';
  @override
  String get language => 'Dil';
  @override
  String followingPhone(String language) => 'Telefonun dili · $language';
  @override
  String get about => 'Hakkında';
  @override
  String get version => 'Sürüm';
  @override
  String get languageHint => 'Seçtiğin dil hemen uygulanır.';
  @override
  String get phoneLanguage => 'Telefonun dili';
  @override
  String phoneLanguageNow(String language) => 'Şu an $language';
  @override
  String get phoneLanguageNote =>
      'Telefonun Türkçe değilse uygulama İngilizce açılır.';
}

class SettingsStringsEn extends SettingsStrings {
  const SettingsStringsEn();

  @override
  String get title => 'Settings';
  @override
  String get yourFace => 'Your face';
  @override
  String faceTraits(String eyes, String skin, String undertone) =>
      '$eyes · $skin · $undertone';
  @override
  String get rescan => 'Scan your face again';
  @override
  String get app => 'App';
  @override
  String get language => 'Language';
  @override
  String followingPhone(String language) => 'Phone language · $language';
  @override
  String get about => 'About';
  @override
  String get version => 'Version';
  @override
  String get languageHint => 'The language you pick applies right away.';
  @override
  String get phoneLanguage => 'Phone language';
  @override
  String phoneLanguageNow(String language) => 'Currently $language';
  @override
  String get phoneLanguageNote =>
      'If your phone isn’t set to Turkish, the app opens in English.';
}
