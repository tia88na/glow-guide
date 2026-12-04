import '../../models/look.dart';
import '../data/face_scan_progress.dart';

/// Text of "Yüzünü kur", where the user picks the four traits by hand. The
/// tabs carry the traits' names from ScanStrings, and the choices the names
/// of the shared enums from GlowStrings.
abstract class FaceBuilderStrings {
  const FaceBuilderStrings();

  /// "Yüzünü kur" / "Build your face".
  String get title;

  /// What a screen reader calls the row of tabs.
  String get traits;

  /// A tab's value for a screen reader while nothing is picked on it.
  String get notPicked;

  /// What a screen reader says for the drawn face: a preview, then the
  /// traits picked so far as phrases ("Kalp biçimli yüz").
  String preview(List<String> traits);

  // Under the choices: what to look for while nothing is picked, then what
  // marks the one picked. A cue follows the trait's name and a colon:
  // "Kalp: alnın en geniş yerin, çenen sivri."

  /// Before anything is picked on [trait]'s tab. The undertone's tab shows
  /// [veinTip] instead.
  String lookFor(FaceTrait trait);

  String faceCue(FaceShape shape);
  String eyeCue(EyeShape shape);
  String skinCue(SkinType type);

  /// On the undertone's tab: how the veins of the wrist tell it.
  String get veinTip;

  /// Under an undertone's name, and on the drawn face by its earrings: the
  /// metal that suits it.
  String metal(Undertone undertone);

  /// The button for a user who cannot tell.
  String get notSure;

  /// In place of the cue after [notSure]: what the app starts with, and
  /// where to change it later. The app starts with an oval face, almond
  /// eyes, normal skin and a neutral undertone.
  String startsWith(FaceTrait trait);

  /// On a trait the scan found before the user chose to pick by hand:
  /// "Tarama buldu: Uzun oval" / "Found by the scan: Long oval".
  String scanFound(String value);

  /// The main button while [trait] is still to pick: "Göz tipine geç" /
  /// "Next: eye shape".
  String goTo(FaceTrait trait);

  /// The main button once all four are picked.
  String get done;

  // Notes on the drawn face.

  /// On the line across the face, or along it: "Alın geniş" / "Wide brow".
  String faceNote(FaceShape shape);

  /// By the chin; null for a shape whose chin says nothing.
  String? chinNote(FaceShape shape);
}

class FaceBuilderStringsTr extends FaceBuilderStrings {
  const FaceBuilderStringsTr();

  @override
  String get title => 'Yüzünü kur';
  @override
  String get traits => 'Yüzünün özellikleri';
  @override
  String get notPicked => 'Seçilmedi';
  @override
  String preview(List<String> traits) =>
      ['Yüzünün önizlemesi', ...traits].join('. ');

  @override
  String lookFor(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape =>
          'Saçını geriye topla, aynaya düz bak ve en yakın olanı seç.',
        FaceTrait.eyeShape =>
          'Aynaya düz bak, gözlerin rahat açık olsun ve en yakın olanı seç.',
        FaceTrait.skinType =>
          'Yüzünü yıkadıktan birkaç saat sonra cildine bak ve en yakın olanı '
              'seç.',
        FaceTrait.undertone => veinTip,
      };

  @override
  String faceCue(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'alnın çenenden biraz geniş, hatların yumuşak.',
        FaceShape.longOval => 'yüzünün boyu eninden belirgin uzun.',
        FaceShape.round => 'yüzünün eni boyuna yakın, yanakların dolgun.',
        FaceShape.square => 'alnın ve çenen aynı genişlikte, çenen köşeli.',
        FaceShape.heart => 'alnın en geniş yerin, çenen sivri.',
        FaceShape.diamond => 'en geniş yerin elmacık kemiklerin, çenen sivri.',
      };

  @override
  String eyeCue(EyeShape shape) => switch (shape) {
        EyeShape.almond => 'iris iki kapağa da değer, dış köşe hafif kalkık.',
        EyeShape.monolid => 'göz kapağında kıvrım görünmez.',
        EyeShape.hooded => 'kaşın altındaki deri kapağın kıvrımını örter.',
        EyeShape.round => 'irisin altında ya da üstünde beyaz görünür.',
        EyeShape.upturned => 'dış köşe iç köşeden yukarıda.',
        EyeShape.downturned => 'dış köşe iç köşeden aşağıda.',
      };

  @override
  String skinCue(SkinType type) => switch (type) {
        SkinType.dry => 'gün içinde gerilir, pul pul olabilir.',
        SkinType.oily => 'öğlene doğru her yerin parlar.',
        SkinType.combination => 'yalnız alnın, burnun ve çenen parlar.',
        SkinType.normal => 'ne gerilir ne parlar.',
      };

  @override
  String get veinTip => 'Bileğindeki damarlar yeşilimsiyse sıcak, mavi ya da '
      'morsa soğuk, ikisi de varsa nötr.';

  @override
  String metal(Undertone undertone) => switch (undertone) {
        Undertone.warm => 'Altın yakışır',
        Undertone.cool => 'Gümüş yakışır',
        Undertone.neutral => 'İkisi de yakışır',
      };

  @override
  String get notSure => 'Emin değilim';

  @override
  String startsWith(FaceTrait trait) {
    final start = switch (trait) {
      FaceTrait.faceShape => 'Oval yüzle',
      FaceTrait.eyeShape => 'Badem gözle',
      FaceTrait.skinType => 'Normal ciltle',
      FaceTrait.undertone => 'Nötr alt tonla',
    };
    return '$start başlarız; sonra Ayarlar’dan değiştirebilirsin.';
  }

  @override
  String scanFound(String value) => 'Tarama buldu: $value';

  @override
  String goTo(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => 'Yüz şekline geç',
        FaceTrait.eyeShape => 'Göz tipine geç',
        FaceTrait.skinType => 'Cilt tipine geç',
        FaceTrait.undertone => 'Alt tona geç',
      };

  @override
  String get done => 'Bitti';

  @override
  String faceNote(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Alın biraz geniş',
        FaceShape.longOval => 'Boy eninden uzun',
        FaceShape.round => 'Yanaklar dolgun',
        FaceShape.square => 'Alın ve çene eş',
        FaceShape.heart => 'Alın geniş',
        FaceShape.diamond => 'Elmacık geniş',
      };

  @override
  String? chinNote(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Çene yumuşak',
        FaceShape.longOval => null,
        FaceShape.round => 'Çene yuvarlak',
        FaceShape.square => 'Çene köşeli',
        FaceShape.heart || FaceShape.diamond => 'Çene sivri',
      };
}

class FaceBuilderStringsEn extends FaceBuilderStrings {
  const FaceBuilderStringsEn();

  @override
  String get title => 'Build your face';
  @override
  String get traits => 'Your face’s traits';
  @override
  String get notPicked => 'Not picked';
  @override
  String preview(List<String> traits) =>
      ['Preview of your face', ...traits].join('. ');

  @override
  String lookFor(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape =>
          'Pull your hair back, look straight into a mirror and pick the '
              'closest.',
        FaceTrait.eyeShape =>
          'Look straight into a mirror with your eyes relaxed and pick the '
              'closest.',
        FaceTrait.skinType =>
          'Look at your skin a few hours after washing your face and pick '
              'the closest.',
        FaceTrait.undertone => veinTip,
      };

  @override
  String faceCue(FaceShape shape) => switch (shape) {
        FaceShape.oval =>
          'your forehead is a little wider than your chin, with soft lines.',
        FaceShape.longOval => 'your face is clearly longer than it is wide.',
        FaceShape.round =>
          'your face is about as wide as it is long, with full cheeks.',
        FaceShape.square =>
          'your forehead and jaw are the same width, and your jaw is square.',
        FaceShape.heart =>
          'your forehead is the widest part, and your chin is pointed.',
        FaceShape.diamond =>
          'your cheekbones are the widest part, and your chin is pointed.',
      };

  @override
  String eyeCue(EyeShape shape) => switch (shape) {
        EyeShape.almond =>
          'the iris touches both lids, and the outer corner lifts a little.',
        EyeShape.monolid => 'no crease shows on the lid.',
        EyeShape.hooded => 'skin from under the brow covers the lid’s crease.',
        EyeShape.round => 'white shows above or below the iris.',
        EyeShape.upturned => 'the outer corner sits higher than the inner one.',
        EyeShape.downturned =>
          'the outer corner sits lower than the inner one.',
      };

  @override
  String skinCue(SkinType type) => switch (type) {
        SkinType.dry => 'it feels tight during the day and may flake.',
        SkinType.oily => 'it shines all over by midday.',
        SkinType.combination => 'only your forehead, nose and chin shine.',
        SkinType.normal => 'it neither feels tight nor shines.',
      };

  @override
  String get veinTip => 'If the veins on your wrist look greenish, you’re '
      'warm; blue or purple, cool; both, neutral.';

  @override
  String metal(Undertone undertone) => switch (undertone) {
        Undertone.warm => 'Gold suits you',
        Undertone.cool => 'Silver suits you',
        Undertone.neutral => 'Both suit you',
      };

  @override
  String get notSure => 'I’m not sure';

  @override
  String startsWith(FaceTrait trait) {
    final start = switch (trait) {
      FaceTrait.faceShape => 'an oval face',
      FaceTrait.eyeShape => 'almond eyes',
      FaceTrait.skinType => 'normal skin',
      FaceTrait.undertone => 'a neutral undertone',
    };
    return 'We’ll start with $start; you can change it later in Settings.';
  }

  @override
  String scanFound(String value) => 'Found by the scan: $value';

  @override
  String goTo(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => 'Next: face shape',
        FaceTrait.eyeShape => 'Next: eye shape',
        FaceTrait.skinType => 'Next: skin type',
        FaceTrait.undertone => 'Next: undertone',
      };

  @override
  String get done => 'Done';

  @override
  String faceNote(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Forehead a little wider',
        FaceShape.longOval => 'Longer than wide',
        FaceShape.round => 'Full cheeks',
        FaceShape.square => 'Forehead and jaw match',
        FaceShape.heart => 'Wide forehead',
        FaceShape.diamond => 'Wide cheekbones',
      };

  @override
  String? chinNote(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Soft chin',
        FaceShape.longOval => null,
        FaceShape.round => 'Rounded chin',
        FaceShape.square => 'Square jaw',
        FaceShape.heart || FaceShape.diamond => 'Pointed chin',
      };
}
