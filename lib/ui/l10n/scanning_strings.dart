import '../data/face_scan_progress.dart';
import 'glow_strings.dart';

/// Text of the face scan while it runs.
abstract class ScanningStrings {
  const ScanningStrings();

  /// Tooltip of the cross that leaves the scan.
  String get exit;

  // Over the camera picture: what the user should do, a title and a line.

  String get holdStill;

  /// Under [holdStill] while fewer than half the traits are found.
  String get fewSeconds;

  /// Under [holdStill] from half the traits on.
  String get almostDone;

  String get noFaceTitle;
  String get noFaceText;
  String get lowLightTitle;
  String get lowLightText;

  // The sheet.

  /// "Yüzünü tanıyorum" / "Reading your face".
  String get title;

  /// The count beside the title as a screen reader says it: "4 özellikten 2
  /// tanesi bulundu" / "2 of 4 traits found".
  String foundSpoken(int found, int total);

  /// On the tile of the trait the scan is reading.
  String get looking;

  /// On the tiles of the traits the scan comes to later.
  String get waiting;

  /// What a screen reader says for a tile: "Yüz şekli: Uzun oval".
  String traitSpoken(String trait, String state);

  /// [trait] inside a sentence: "yüz şekli" / "face shape".
  String traitInSentence(FaceTrait trait);

  // Not enough light.

  String get lightTitle;
  String get lightText;

  /// [traits] are found; not empty: "Yüz şekli ve göz tipi bulundu." /
  /// "Face shape and eye shape found."
  String traitsFound(List<FaceTrait> traits);

  /// What the scan waits for. [colourTraits] are the traits still missing
  /// that are read from colour; when there are none the sentence only says
  /// that the scan goes on by itself.
  String waitsForLight(List<FaceTrait> colourTraits);

  /// The button under the tiles that lets the user pick the traits by hand.
  String get pickMyself;
}

class ScanningStringsTr extends ScanningStrings {
  const ScanningStringsTr();

  static const _shared = GlowStringsTr();

  @override
  String get exit => 'Taramadan çık';
  @override
  String get holdStill => 'Sabit dur';
  @override
  String get fewSeconds => 'Birkaç saniye sürer';
  @override
  String get almostDone => 'Neredeyse bitti';
  @override
  String get noFaceTitle => 'Yüzünü ovale yerleştir';
  @override
  String get noFaceText => 'Telefonu göz hizasında tut';
  @override
  String get lowLightTitle => 'Işık az';
  @override
  String get lowLightText => 'Yüzünü ışığa dön';
  @override
  String get title => 'Yüzünü tanıyorum';
  @override
  String foundSpoken(int found, int total) =>
      '$total özellikten $found tanesi bulundu';
  @override
  String get looking => 'Bakılıyor';
  @override
  String get waiting => 'Sırada';
  @override
  String traitSpoken(String trait, String state) => '$trait: $state';
  @override
  String traitInSentence(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => 'yüz şekli',
        FaceTrait.eyeShape => 'göz tipi',
        FaceTrait.skinType => 'cilt tipi',
        FaceTrait.undertone => 'alt ton',
      };
  @override
  String get lightTitle => 'Biraz ışık lazım';
  @override
  String get lightText =>
      'Pencereye ya da lambaya dön; ışık önden gelsin, arkandan değil.';
  @override
  String traitsFound(List<FaceTrait> traits) =>
      '${_shared.capitalise(_list(traits))} bulundu.';
  @override
  String waitsForLight(List<FaceTrait> colourTraits) => colourTraits.isEmpty
      ? 'Işık gelince tarama kendiliğinden devam eder.'
      : '${_shared.capitalise(_list(colourTraits))} renge bakar; '
          'ışık gelince kendiliğinden devam eder.';
  @override
  String get pickMyself => 'Kendim seçeyim';

  String _list(List<FaceTrait> traits) =>
      _shared.andList([for (final trait in traits) traitInSentence(trait)]);
}

class ScanningStringsEn extends ScanningStrings {
  const ScanningStringsEn();

  static const _shared = GlowStringsEn();

  @override
  String get exit => 'Leave the scan';
  @override
  String get holdStill => 'Hold still';
  @override
  String get fewSeconds => 'It takes a few seconds';
  @override
  String get almostDone => 'Almost done';
  @override
  String get noFaceTitle => 'Bring your face into the oval';
  @override
  String get noFaceText => 'Hold the phone at eye level';
  @override
  String get lowLightTitle => 'Too dark';
  @override
  String get lowLightText => 'Turn towards the light';
  @override
  String get title => 'Reading your face';
  @override
  String foundSpoken(int found, int total) => '$found of $total traits found';
  @override
  String get looking => 'Looking';
  @override
  String get waiting => 'Waiting';
  @override
  String traitSpoken(String trait, String state) => '$trait: $state';
  @override
  String traitInSentence(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => 'face shape',
        FaceTrait.eyeShape => 'eye shape',
        FaceTrait.skinType => 'skin type',
        FaceTrait.undertone => 'undertone',
      };
  @override
  String get lightTitle => 'A little more light';
  @override
  String get lightText =>
      'Face a window or a lamp, with the light in front of you, not behind.';
  @override
  String traitsFound(List<FaceTrait> traits) =>
      '${_shared.capitalise(_list(traits))} found.';
  @override
  String waitsForLight(List<FaceTrait> colourTraits) => colourTraits.isEmpty
      ? 'The scan carries on by itself once there’s light.'
      : '${_shared.capitalise(_list(colourTraits))} '
          '${colourTraits.length == 1 ? 'depends' : 'depend'} on colour; '
          'the scan carries on by itself once there’s light.';
  @override
  String get pickMyself => 'I’ll pick them myself';

  String _list(List<FaceTrait> traits) =>
      _shared.andList([for (final trait in traits) traitInSentence(trait)]);
}
