import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import 'eye_guide_strings.dart';
import 'face_builder_strings.dart';
import 'finish_strings.dart';
import 'guide_strings.dart';
import 'history_strings.dart';
import 'home_strings.dart';
import 'looks_strings.dart';
import 'privacy_strings.dart';
import 'products_strings.dart';
import 'saved_strings.dart';
import 'scan_strings.dart';
import 'scanning_strings.dart';
import 'settings_strings.dart';
import 'step_strings.dart';
import 'welcome_strings.dart';

// The app's text in Turkish and English.
//
// A screen reads its text with `GlowStrings.of(context)`: `s.home.hello`,
// `s.steps(8)`. The app picks the language through its MaterialApp:
//
//   MaterialApp(
//     locale: choice?.locale, // null follows the phone
//     supportedLocales: GlowLanguage.supportedLocales,
//     localeListResolutionCallback: GlowLanguage.resolveLocales,
//     localizationsDelegates: GlowStrings.localizationsDelegates,
//   )
//
// Without GlowStrings.delegate in the app the screens fall back to Turkish.
//
// Words shared by several screens live here; each area keeps the rest in its
// own file next to this one (home_strings.dart, step_strings.dart...). Every
// text is written in both languages side by side, the abstract class saying
// what it is. Counted text goes through a method so English can say
// "1 step" and "2 steps". Turkish capitals are written out by hand: in Dart
// 'i'.toUpperCase() is 'I', not 'İ' (see [GlowStrings.capitalise]).

/// The app's name, the same in every language.
const glowAppName = 'GlowGuide';

/// No-break space: keeps a number on the line of its unit ("9 dk").
const nbsp = ' ';

/// The languages the app is written in.
enum GlowLanguage {
  tr(Locale('tr'), 'Türkçe'),
  en(Locale('en'), 'English');

  const GlowLanguage(this.locale, this.nativeName);

  final Locale locale;

  /// The language's name in itself, as the language list shows it whatever
  /// language the app is in.
  final String nativeName;

  /// For MaterialApp.supportedLocales. English comes first: it is the
  /// language for a phone that prefers neither.
  static const supportedLocales = [Locale('en'), Locale('tr')];

  /// The language for a phone's preferred [locales], most preferred first:
  /// the first one the app is written in, English when there is none.
  static GlowLanguage fromLocales(Iterable<Locale>? locales) {
    for (final locale in locales ?? const <Locale>[]) {
      for (final language in values) {
        if (language.locale.languageCode == locale.languageCode) {
          return language;
        }
      }
    }
    return en;
  }

  /// For MaterialApp.localeListResolutionCallback, so the app and the
  /// language page agree on what "the phone's language" comes to.
  static Locale resolveLocales(
    List<Locale>? locales,
    Iterable<Locale> supportedLocales,
  ) =>
      fromLocales(locales).locale;
}

abstract class GlowStrings {
  const GlowStrings();

  /// The strings in [language], for code that has no context to read them
  /// from.
  static GlowStrings forLanguage(GlowLanguage language) => switch (language) {
        GlowLanguage.tr => const GlowStringsTr(),
        GlowLanguage.en => const GlowStringsEn(),
      };

  /// The strings of the app's language: Turkish when the app has no
  /// [delegate].
  static GlowStrings of(BuildContext context) =>
      Localizations.of<GlowStrings>(context, GlowStrings) ??
      const GlowStringsTr();

  static const LocalizationsDelegate<GlowStrings> delegate =
      _GlowStringsDelegate();

  /// For MaterialApp.localizationsDelegates: these strings and the Material,
  /// Cupertino and widgets libraries' own (tooltips, text selection menus).
  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  GlowLanguage get language;

  HomeStrings get home;
  LooksStrings get looks;
  ScanStrings get scan;
  ProductsStrings get products;
  StepStrings get step;
  EyeGuideStrings get eyeGuide;
  SettingsStrings get settings;
  WelcomeStrings get welcome;
  ScanningStrings get scanning;
  FaceBuilderStrings get faceBuilder;
  FinishStrings get finish;
  PrivacyStrings get privacy;
  GuideStrings get guide;
  SavedStrings get saved;
  HistoryStrings get history;

  // Bottom bar.
  String get tabHome;
  String get tabLooks;
  String get tabProducts;
  String get tabGuide;

  /// Tooltip of the round back button.
  String get back;

  /// [text] with a capital first letter: Turkish turns "i" into "İ".
  String capitalise(String text);

  /// "A, B ve C" / "A, B, and C".
  String andList(List<String> items);

  /// A number with one decimal at most: "1,5" / "1.5".
  String decimal(num value);

  // Units. The short forms keep the number and the unit on one line.

  /// "8 adım" / "8 steps".
  String steps(int count);

  /// [steps] as a screen reader says it.
  String stepsSpoken(int count);

  /// "9 dk" / "9 min".
  String minutesShort(num minutes);

  /// "9 dakika" / "9 minutes", as a screen reader says it.
  String minutesSpoken(num minutes);

  /// "40 sn" / "40 sec".
  String secondsShort(int seconds);

  /// "40 saniye" / "40 seconds", as a screen reader says it.
  String secondsSpoken(int seconds);

  // How ready a look is and how far the user got.

  /// The badge on a look the user has every product for.
  String get ready;

  /// "2 ürün eksik" / "2 products missing".
  String productsMissing(int count);

  /// "Ürünlerin hazır" / "You have every product".
  String get productsReady;

  /// "2/8 adım" / "2/8 steps".
  String stepsProgress(int done, int total);

  /// "8 adımdan 2 tanesi bitti" / "2 of 8 steps done".
  String stepsProgressSpoken(int done, int total);

  // The drawn face.

  /// What a screen reader says for the drawn face.
  String get sampleFace;

  /// The same, with the scan's points drawn over it.
  String get scannedFace;

  // Messages the developer menu shows in place of what the app will do.
  String get cameraNotConnected;
  String lookFinished(String look);

  /// "Ruj eklendi" / "Lipstick added": the products screen says it too.
  String productAdded(String product);

  // Names of the shared enums; data/labels.dart reads them as
  // `shape.label(s)`, `shape.phrase(s)`.

  String faceShape(FaceShape shape);

  /// "Uzun oval yüz" / "Long oval face".
  String faceShapePhrase(FaceShape shape);

  String eyeShape(EyeShape shape);

  /// "Badem göz" / "Almond eyes".
  String eyeShapePhrase(EyeShape shape);

  String skinType(SkinType type);

  /// "Karma cilt" / "Combination skin".
  String skinTypePhrase(SkinType type);

  String undertone(Undertone undertone);

  /// "Sıcak alt ton" / "Warm undertone".
  String undertonePhrase(Undertone undertone);

  String difficulty(LookDifficulty difficulty);
  String category(ProductCategory category);
  String productForm(ProductForm form);

  /// The zone as it reads inside a sentence: "sol şakak" / "left temple".
  String zone(ZoneId zone);

  /// The zone and its other side together: "şakaklar" / "temples". Null for
  /// a zone in the middle of the face.
  String? zonePair(ZoneId zone);

  /// [language]'s name in this language: "İngilizce" / "English".
  String languageName(GlowLanguage language);
}

class _GlowStringsDelegate extends LocalizationsDelegate<GlowStrings> {
  const _GlowStringsDelegate();

  // Any language loads: one the app is not written in gets English.
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<GlowStrings> load(Locale locale) => SynchronousFuture(
        GlowStrings.forLanguage(GlowLanguage.fromLocales([locale])),
      );

  @override
  bool shouldReload(_GlowStringsDelegate old) => false;
}

class GlowStringsTr extends GlowStrings {
  const GlowStringsTr();

  @override
  GlowLanguage get language => GlowLanguage.tr;

  @override
  HomeStrings get home => const HomeStringsTr();
  @override
  LooksStrings get looks => const LooksStringsTr();
  @override
  ScanStrings get scan => const ScanStringsTr();
  @override
  ProductsStrings get products => const ProductsStringsTr();
  @override
  StepStrings get step => const StepStringsTr();
  @override
  EyeGuideStrings get eyeGuide => const EyeGuideStringsTr();
  @override
  SettingsStrings get settings => const SettingsStringsTr();
  @override
  WelcomeStrings get welcome => const WelcomeStringsTr();
  @override
  ScanningStrings get scanning => const ScanningStringsTr();
  @override
  FaceBuilderStrings get faceBuilder => const FaceBuilderStringsTr();
  @override
  FinishStrings get finish => const FinishStringsTr();
  @override
  PrivacyStrings get privacy => const PrivacyStringsTr();
  @override
  GuideStrings get guide => const GuideStringsTr();
  @override
  SavedStrings get saved => const SavedStringsTr();
  @override
  HistoryStrings get history => const HistoryStringsTr();

  @override
  String get tabHome => 'Ana sayfa';
  @override
  String get tabLooks => 'Görünümler';
  @override
  String get tabProducts => 'Ürünlerim';
  @override
  String get tabGuide => 'Rehber';

  @override
  String get back => 'Geri';

  @override
  String capitalise(String text) {
    if (text.isEmpty) return text;
    final first = switch (text[0]) {
      'i' => 'İ',
      'ı' => 'I',
      final letter => letter.toUpperCase(),
    };
    return '$first${text.substring(1)}';
  }

  @override
  String andList(List<String> items) => switch (items) {
        [] => '',
        [final only] => only,
        [...final rest, final last] => '${rest.join(', ')} ve $last',
      };

  @override
  String decimal(num value) => _decimal(value, ',');

  @override
  String steps(int count) => '$count${nbsp}adım';

  @override
  String stepsSpoken(int count) => '$count adım';

  @override
  String minutesShort(num minutes) => '${decimal(minutes)}${nbsp}dk';

  @override
  String minutesSpoken(num minutes) => '${decimal(minutes)} dakika';

  @override
  String secondsShort(int seconds) => '$seconds${nbsp}sn';

  @override
  String secondsSpoken(int seconds) => '$seconds saniye';

  @override
  String get ready => 'Hazır';

  @override
  String productsMissing(int count) => '$count$nbspürün eksik';

  @override
  String get productsReady => 'Ürünlerin hazır';

  @override
  String stepsProgress(int done, int total) => '$done/$total${nbsp}adım';

  @override
  String stepsProgressSpoken(int done, int total) =>
      '$total adımdan $done tanesi bitti';

  @override
  String get sampleFace => 'Örnek yüz';

  @override
  String get scannedFace => 'Taranan yüz ve eşleşen yüz noktaları';

  @override
  String get cameraNotConnected => 'Kamera henüz bağlı değil.';

  @override
  String lookFinished(String look) => '$look bitti.';

  @override
  String productAdded(String product) => '$product eklendi';

  @override
  String faceShape(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Oval',
        FaceShape.longOval => 'Uzun oval',
        FaceShape.round => 'Yuvarlak',
        FaceShape.square => 'Kare',
        FaceShape.heart => 'Kalp',
        FaceShape.diamond => 'Elmas',
      };

  @override
  String faceShapePhrase(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Oval yüz',
        FaceShape.longOval => 'Uzun oval yüz',
        FaceShape.round => 'Yuvarlak yüz',
        FaceShape.square => 'Kare yüz',
        FaceShape.heart => 'Kalp biçimli yüz',
        FaceShape.diamond => 'Elmas biçimli yüz',
      };

  @override
  String eyeShape(EyeShape shape) => switch (shape) {
        EyeShape.almond => 'Badem',
        EyeShape.monolid => 'Tek katlı kapak',
        EyeShape.hooded => 'Düşük kapak',
        EyeShape.round => 'Yuvarlak',
        EyeShape.upturned => 'Yukarı çekik',
        EyeShape.downturned => 'Aşağı çekik',
      };

  @override
  String eyeShapePhrase(EyeShape shape) => switch (shape) {
        EyeShape.almond => 'Badem göz',
        EyeShape.monolid => 'Tek katlı göz kapağı',
        EyeShape.hooded => 'Düşük göz kapağı',
        EyeShape.round => 'Yuvarlak göz',
        EyeShape.upturned => 'Yukarı çekik göz',
        EyeShape.downturned => 'Aşağı çekik göz',
      };

  @override
  String skinType(SkinType type) => switch (type) {
        SkinType.dry => 'Kuru',
        SkinType.oily => 'Yağlı',
        SkinType.combination => 'Karma',
        SkinType.normal => 'Normal',
      };

  @override
  String skinTypePhrase(SkinType type) => '${skinType(type)} cilt';

  @override
  String undertone(Undertone undertone) => switch (undertone) {
        Undertone.warm => 'Sıcak',
        Undertone.cool => 'Soğuk',
        Undertone.neutral => 'Nötr',
      };

  @override
  String undertonePhrase(Undertone undertone) =>
      '${this.undertone(undertone)} alt ton';

  @override
  String difficulty(LookDifficulty difficulty) => switch (difficulty) {
        LookDifficulty.easy => 'Kolay',
        LookDifficulty.medium => 'Orta',
        LookDifficulty.hard => 'Zor',
      };

  @override
  String category(ProductCategory category) => switch (category) {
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

  @override
  String productForm(ProductForm form) => switch (form) {
        ProductForm.cream => 'Krem',
        ProductForm.powder => 'Toz',
        ProductForm.liquid => 'Likit',
        ProductForm.stick => 'Stick',
        ProductForm.pencil => 'Kalem',
        ProductForm.gel => 'Jel',
      };

  @override
  String zone(ZoneId zone) => switch (zone) {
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

  @override
  String? zonePair(ZoneId zone) => switch (zone) {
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

  @override
  String languageName(GlowLanguage language) => switch (language) {
        GlowLanguage.tr => 'Türkçe',
        GlowLanguage.en => 'İngilizce',
      };
}

class GlowStringsEn extends GlowStrings {
  const GlowStringsEn();

  @override
  GlowLanguage get language => GlowLanguage.en;

  @override
  HomeStrings get home => const HomeStringsEn();
  @override
  LooksStrings get looks => const LooksStringsEn();
  @override
  ScanStrings get scan => const ScanStringsEn();
  @override
  ProductsStrings get products => const ProductsStringsEn();
  @override
  StepStrings get step => const StepStringsEn();
  @override
  EyeGuideStrings get eyeGuide => const EyeGuideStringsEn();
  @override
  SettingsStrings get settings => const SettingsStringsEn();
  @override
  WelcomeStrings get welcome => const WelcomeStringsEn();
  @override
  ScanningStrings get scanning => const ScanningStringsEn();
  @override
  FaceBuilderStrings get faceBuilder => const FaceBuilderStringsEn();
  @override
  FinishStrings get finish => const FinishStringsEn();
  @override
  PrivacyStrings get privacy => const PrivacyStringsEn();
  @override
  GuideStrings get guide => const GuideStringsEn();
  @override
  SavedStrings get saved => const SavedStringsEn();
  @override
  HistoryStrings get history => const HistoryStringsEn();

  @override
  String get tabHome => 'Home';
  @override
  String get tabLooks => 'Looks';
  @override
  String get tabProducts => 'My products';
  @override
  String get tabGuide => 'Guides';

  @override
  String get back => 'Back';

  @override
  String capitalise(String text) => text.isEmpty
      ? text
      : '${text[0].toUpperCase()}${text.substring(1)}';

  @override
  String andList(List<String> items) => switch (items) {
        [] => '',
        [final only] => only,
        [final first, final second] => '$first and $second',
        [...final rest, final last] => '${rest.join(', ')}, and $last',
      };

  @override
  String decimal(num value) => _decimal(value, '.');

  @override
  String steps(int count) => '$count$nbsp${count == 1 ? 'step' : 'steps'}';

  @override
  String stepsSpoken(int count) => '$count ${count == 1 ? 'step' : 'steps'}';

  @override
  String minutesShort(num minutes) => '${decimal(minutes)}${nbsp}min';

  @override
  String minutesSpoken(num minutes) =>
      '${decimal(minutes)} ${minutes == 1 ? 'minute' : 'minutes'}';

  @override
  String secondsShort(int seconds) => '$seconds${nbsp}sec';

  @override
  String secondsSpoken(int seconds) =>
      '$seconds ${seconds == 1 ? 'second' : 'seconds'}';

  @override
  String get ready => 'Ready';

  @override
  String productsMissing(int count) =>
      '$count$nbsp${count == 1 ? 'product' : 'products'} missing';

  @override
  String get productsReady => 'You have every product';

  @override
  String stepsProgress(int done, int total) =>
      '$done/$total$nbsp${total == 1 ? 'step' : 'steps'}';

  @override
  String stepsProgressSpoken(int done, int total) =>
      '$done of $total ${total == 1 ? 'step' : 'steps'} done';

  @override
  String get sampleFace => 'Sample face';

  @override
  String get scannedFace => 'Scanned face with the matched face points';

  @override
  String get cameraNotConnected => 'The camera isn’t connected yet.';

  @override
  String lookFinished(String look) => '$look is done.';

  @override
  String productAdded(String product) => '$product added';

  @override
  String faceShape(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Oval',
        FaceShape.longOval => 'Long oval',
        FaceShape.round => 'Round',
        FaceShape.square => 'Square',
        FaceShape.heart => 'Heart',
        FaceShape.diamond => 'Diamond',
      };

  @override
  String faceShapePhrase(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Oval face',
        FaceShape.longOval => 'Long oval face',
        FaceShape.round => 'Round face',
        FaceShape.square => 'Square face',
        FaceShape.heart => 'Heart-shaped face',
        FaceShape.diamond => 'Diamond-shaped face',
      };

  @override
  String eyeShape(EyeShape shape) => switch (shape) {
        EyeShape.almond => 'Almond',
        EyeShape.monolid => 'Monolid',
        EyeShape.hooded => 'Hooded',
        EyeShape.round => 'Round',
        EyeShape.upturned => 'Upturned',
        EyeShape.downturned => 'Downturned',
      };

  @override
  String eyeShapePhrase(EyeShape shape) => switch (shape) {
        EyeShape.almond => 'Almond eyes',
        EyeShape.monolid => 'Monolid eyes',
        EyeShape.hooded => 'Hooded eyes',
        EyeShape.round => 'Round eyes',
        EyeShape.upturned => 'Upturned eyes',
        EyeShape.downturned => 'Downturned eyes',
      };

  @override
  String skinType(SkinType type) => switch (type) {
        SkinType.dry => 'Dry',
        SkinType.oily => 'Oily',
        SkinType.combination => 'Combination',
        SkinType.normal => 'Normal',
      };

  @override
  String skinTypePhrase(SkinType type) => '${skinType(type)} skin';

  @override
  String undertone(Undertone undertone) => switch (undertone) {
        Undertone.warm => 'Warm',
        Undertone.cool => 'Cool',
        Undertone.neutral => 'Neutral',
      };

  @override
  String undertonePhrase(Undertone undertone) =>
      '${this.undertone(undertone)} undertone';

  @override
  String difficulty(LookDifficulty difficulty) => switch (difficulty) {
        LookDifficulty.easy => 'Easy',
        LookDifficulty.medium => 'Medium',
        LookDifficulty.hard => 'Hard',
      };

  @override
  String category(ProductCategory category) => switch (category) {
        ProductCategory.moisturizer => 'Moisturizer',
        ProductCategory.foundation => 'Foundation',
        ProductCategory.concealer => 'Concealer',
        ProductCategory.powder => 'Powder',
        ProductCategory.bronzer => 'Bronzer',
        ProductCategory.contour => 'Contour',
        ProductCategory.blush => 'Blush',
        ProductCategory.highlighter => 'Highlighter',
        ProductCategory.eyeshadow => 'Eyeshadow',
        ProductCategory.eyeliner => 'Eyeliner',
        ProductCategory.mascara => 'Mascara',
        ProductCategory.browPencil => 'Brow pencil',
        ProductCategory.lipBalm => 'Lip balm',
        ProductCategory.lipstick => 'Lipstick',
        ProductCategory.lipLiner => 'Lip liner',
      };

  @override
  String productForm(ProductForm form) => switch (form) {
        ProductForm.cream => 'Cream',
        ProductForm.powder => 'Powder',
        ProductForm.liquid => 'Liquid',
        ProductForm.stick => 'Stick',
        ProductForm.pencil => 'Pencil',
        ProductForm.gel => 'Gel',
      };

  @override
  String zone(ZoneId zone) => switch (zone) {
        ZoneId.wholeFace => 'whole face',
        ZoneId.underEyeLeft => 'left under-eye',
        ZoneId.underEyeRight => 'right under-eye',
        ZoneId.templeLeft => 'left temple',
        ZoneId.templeRight => 'right temple',
        ZoneId.jawLeft => 'left jawline',
        ZoneId.jawRight => 'right jawline',
        ZoneId.noseSideLeft => 'left side of the nose',
        ZoneId.noseSideRight => 'right side of the nose',
        ZoneId.noseBridge => 'bridge of the nose',
        ZoneId.cheekLeft => 'left cheek',
        ZoneId.cheekRight => 'right cheek',
        ZoneId.cheekboneLeft => 'left cheekbone',
        ZoneId.cheekboneRight => 'right cheekbone',
        ZoneId.cupidsBow => 'cupid’s bow',
        ZoneId.chin => 'chin',
        ZoneId.eyelidLeft => 'left eyelid',
        ZoneId.eyelidRight => 'right eyelid',
        ZoneId.lashLineLeft => 'left lash line',
        ZoneId.lashLineRight => 'right lash line',
        ZoneId.browLeft => 'left brow',
        ZoneId.browRight => 'right brow',
        ZoneId.lips => 'lips',
      };

  @override
  String? zonePair(ZoneId zone) => switch (zone) {
        ZoneId.underEyeLeft || ZoneId.underEyeRight => 'under-eyes',
        ZoneId.templeLeft || ZoneId.templeRight => 'temples',
        ZoneId.jawLeft || ZoneId.jawRight => 'jawline',
        ZoneId.noseSideLeft || ZoneId.noseSideRight => 'sides of the nose',
        ZoneId.cheekLeft || ZoneId.cheekRight => 'cheeks',
        ZoneId.cheekboneLeft || ZoneId.cheekboneRight => 'cheekbones',
        ZoneId.eyelidLeft || ZoneId.eyelidRight => 'eyelids',
        ZoneId.lashLineLeft || ZoneId.lashLineRight => 'lash lines',
        ZoneId.browLeft || ZoneId.browRight => 'brows',
        ZoneId.wholeFace ||
        ZoneId.noseBridge ||
        ZoneId.cupidsBow ||
        ZoneId.chin ||
        ZoneId.lips =>
          null,
      };

  @override
  String languageName(GlowLanguage language) => switch (language) {
        GlowLanguage.tr => 'Turkish',
        GlowLanguage.en => 'English',
      };
}

/// [value] with at most one decimal, after [separator]: "1", "1,5".
String _decimal(num value, String separator) {
  final tenths = (value * 10).round();
  final whole = tenths ~/ 10;
  final rest = tenths % 10;
  return rest == 0 ? '$whole' : '$whole$separator$rest';
}
