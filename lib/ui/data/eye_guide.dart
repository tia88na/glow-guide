import '../../models/look.dart';
import 'labels.dart';

// What the eye guide says for each eye shape: eyeliner styles ranked by fit,
// two tips, and how the face proportion the user wants changes the wing and
// the blush. Checked against brand guides (Charlotte Tilbury, L'Oréal,
// Revlon, ipsy, e.l.f.); see the notes on each part.
//
// Not part of the shared model (lib/models/look.dart): until the content
// gets a home there, it lives with the UI's other stand-in data.

/// Eyeliner styles the guide ranks.
enum EyelinerStyle {
  catEye('Kedi gözü'),
  shortWing('Kısa kanat'),
  foxEye('Tilki gözü'),
  thickWing('Kalın kanat'),
  straightWing('Yatay kanat'),
  puppyWing('Aşağı kanat'),
  batwing('Yarasa kanadı'),
  tightline('Kirpik dibi'),
  thinLine('İnce çizgi'),
  thickLine('Kalın çizgi'),
  fullRim('Tam çevre'),
  smudged('Dağıtılmış çizgi');

  const EyelinerStyle(this.label);

  final String label;

  /// Whether the style ends in a wing, which the face proportion turns and
  /// lengthens.
  bool get hasWing => switch (this) {
        catEye ||
        shortWing ||
        foxEye ||
        thickWing ||
        straightWing ||
        puppyWing ||
        batwing =>
          true,
        tightline || thinLine || thickLine || fullRim || smudged => false,
      };
}

/// How well a style suits an eye shape.
enum StyleFit {
  best('Çok uygun'),
  good('Uygun'),
  weak('Az uygun');

  const StyleFit(this.label);

  final String label;
}

/// One style in an eye shape's list, with why it suits the shape or not.
typedef RankedStyle = ({EyelinerStyle style, StyleFit fit, String reason});

extension EyeShapeGuide on EyeShape {
  /// The shape as the object of "uyan stiller": "Badem göze".
  String get dative => switch (this) {
        EyeShape.almond => 'Badem göze',
        EyeShape.monolid => 'Tek katlı göz kapağına',
        EyeShape.hooded => 'Düşük göz kapağına',
        EyeShape.round => 'Yuvarlak göze',
        EyeShape.upturned => 'Yukarı çekik göze',
        EyeShape.downturned => 'Aşağı çekik göze',
      };

  /// Four styles, the best fit first.
  ///
  /// Hooded lids take a batwing drawn with the eye open; round eyes are
  /// lengthened from the outer third and never lined all round; upturned
  /// eyes are balanced with a straight wing, downturned ones lifted early.
  List<RankedStyle> get rankedStyles => switch (this) {
        EyeShape.almond => const [
            (
              style: EyelinerStyle.catEye,
              fit: StyleFit.best,
              reason: 'Dış köşenin doğal açısını izler.',
            ),
            (
              style: EyelinerStyle.shortWing,
              fit: StyleFit.best,
              reason: 'Aynı açı, gündüz için hafif.',
            ),
            (
              style: EyelinerStyle.foxEye,
              fit: StyleFit.good,
              reason: 'Gözü uzatır, dış köşeyi kaldırır.',
            ),
            (
              style: EyelinerStyle.fullRim,
              fit: StyleFit.weak,
              reason: 'Gözü küçük gösterebilir.',
            ),
          ],
        EyeShape.monolid => const [
            (
              style: EyelinerStyle.thickWing,
              fit: StyleFit.best,
              reason: 'Göz açıkken de görünür.',
            ),
            (
              style: EyelinerStyle.tightline,
              fit: StyleFit.good,
              reason: 'Kapakta yer kaplamadan tanımlar.',
            ),
            (
              style: EyelinerStyle.smudged,
              fit: StyleFit.good,
              reason: 'Yumuşak gölge gibi derinlik verir.',
            ),
            (
              style: EyelinerStyle.thinLine,
              fit: StyleFit.weak,
              reason: 'Göz açılınca kaybolabilir.',
            ),
          ],
        EyeShape.hooded => const [
            (
              style: EyelinerStyle.batwing,
              fit: StyleFit.best,
              reason: 'Göz açıkken kıvrımda kırılmaz.',
            ),
            (
              style: EyelinerStyle.tightline,
              fit: StyleFit.best,
              reason: 'Kapakta yer kaplamaz.',
            ),
            (
              style: EyelinerStyle.shortWing,
              fit: StyleFit.good,
              reason: 'İnce ve kalkık olursa görünür.',
            ),
            (
              style: EyelinerStyle.thickLine,
              fit: StyleFit.weak,
              reason: 'Kıvrımın altında kaybolur.',
            ),
          ],
        EyeShape.round => const [
            (
              style: EyelinerStyle.catEye,
              fit: StyleFit.best,
              reason: 'Kanat dışa uzar, göz uzun görünür.',
            ),
            (
              style: EyelinerStyle.shortWing,
              fit: StyleFit.good,
              reason: 'Dış uçta kalırsa gözü uzatır.',
            ),
            (
              style: EyelinerStyle.foxEye,
              fit: StyleFit.good,
              reason: 'Dış köşeyi kaldırıp uzatır.',
            ),
            (
              style: EyelinerStyle.fullRim,
              fit: StyleFit.weak,
              reason: 'Gözü daha da yuvarlak gösterir.',
            ),
          ],
        EyeShape.upturned => const [
            (
              style: EyelinerStyle.straightWing,
              fit: StyleFit.best,
              reason: 'Düz dışa uzanır, eğimi dengeler.',
            ),
            (
              style: EyelinerStyle.thinLine,
              fit: StyleFit.good,
              reason: 'Doğal kalkışı bozmadan tanımlar.',
            ),
            (
              style: EyelinerStyle.smudged,
              fit: StyleFit.good,
              reason: 'Alt dış köşede dengeyi kurar.',
            ),
            (
              style: EyelinerStyle.foxEye,
              fit: StyleFit.weak,
              reason: 'Kalkık köşeyi daha da kaldırır.',
            ),
          ],
        EyeShape.downturned => const [
            (
              style: EyelinerStyle.foxEye,
              fit: StyleFit.best,
              reason: 'Dış köşeyi yukarı kaldırır.',
            ),
            (
              style: EyelinerStyle.catEye,
              fit: StyleFit.good,
              reason: 'Erken başlarsa gözü kaldırır.',
            ),
            (
              style: EyelinerStyle.tightline,
              fit: StyleFit.good,
              reason: 'Alt çizgisiz tanımlar.',
            ),
            (
              style: EyelinerStyle.puppyWing,
              fit: StyleFit.weak,
              reason: 'Dış köşeyi daha da düşürür.',
            ),
          ],
      };

  /// Two tips for the shape: the first about the wing, the second about the
  /// line. The numbered pins on the eye drawing follow this order.
  (String, String) get tips => switch (this) {
        EyeShape.almond => (
            'Kanadı alt kirpik çizgisinin yönünde kaldır.',
            'İç köşede ince başla, dışa doğru kalınlaştır.',
          ),
        EyeShape.monolid => (
            'Göz açıkken bak; çizgi görünmüyorsa kalınlaştır.',
            'Kirpik dibini doldur; kirpikler gür görünür.',
          ),
        EyeShape.hooded => (
            'Kanadı gözün açıkken, karşıya bakarak çiz.',
            'Çizgiyi ince tut, kalınlığı kanatta ver.',
          ),
        EyeShape.round => (
            'Kalınlığı dış uca ver, kanadı dışa uzat.',
            'Çizgiyi iç köşeye kadar götürme.',
          ),
        EyeShape.upturned => (
            'Kanadı yukarı değil, yatay uzat.',
            'Alt dış köşeye ince bir çizgi çekip dağıt.',
          ),
        EyeShape.downturned => (
            'Kanada dış köşeden önce başla, kaşa doğru kaldır.',
            'Alt kirpiklerin dış ucunu boş bırak.',
          ),
      };
}

/// How the user wants their face to look, from the guide's two sliders,
/// each from -2 to 2; 0 leaves the face as it is.
///
/// A longer face takes a more lifted wing and a diagonal blush; a shorter
/// one a more level wing and a level blush; a wider one a longer wing. The
/// blush rule is the brand guides' (Charlotte Tilbury, L'Oréal, NYX); the
/// wing follows from the same "level lines widen" idea, which only one weak
/// source says of eyeliner.
class FaceProportion {
  const FaceProportion({this.length = 0, this.width = 0})
      : assert(length >= min && length <= max),
        assert(width >= min && width <= max);

  /// "Boy": below 0 shorter, above 0 longer.
  final int length;

  /// "En": below 0 narrower, above 0 wider.
  final int width;

  static const min = -2;
  static const max = 2;

  /// Degrees a wing lifts per step of a longer face.
  static const _liftStep = 9.0;

  /// Share of a wing's length it gains per step of a wider face.
  static const _lengthStep = 0.2;

  bool get isNeutral => length == 0 && width == 0;

  /// The angle of a wing drawn [degrees] above level on the face as it is.
  ///
  /// A longer face lifts it [_liftStep] degrees a step. A shorter one
  /// brings it a third of the way nearer level a step, so a wing that points
  /// down (a puppy wing) also gets more level, never steeper.
  double wingAngle(double degrees) =>
      length >= 0 ? degrees + length * _liftStep : degrees * (1 + length / 3);

  /// The length of a wing drawn [length] long on the face as it is.
  double wingLength(double length) => length * (1 + width * _lengthStep);

  FaceProportion copyWith({int? length, int? width}) =>
      FaceProportion(length: length ?? this.length, width: width ?? this.width);

  @override
  bool operator ==(Object other) =>
      other is FaceProportion && other.length == length && other.width == width;

  @override
  int get hashCode => Object.hash(length, width);
}

/// The two sliders of the guide.
enum ProportionAxis {
  length(
    title: 'Boy',
    lower: 'Daha kısa',
    higher: 'Daha uzun',
    steps: ['Daha kısa', 'Biraz kısa', 'Olduğu gibi', 'Biraz uzun', 'Daha uzun'],
  ),
  width(
    title: 'En',
    lower: 'Daha ince',
    higher: 'Daha geniş',
    steps: [
      'Daha ince',
      'Biraz ince',
      'Olduğu gibi',
      'Biraz geniş',
      'Daha geniş',
    ],
  );

  const ProportionAxis({
    required this.title,
    required this.lower,
    required this.higher,
    required this.steps,
  });

  final String title;

  /// Words at the low end of the slider.
  final String lower;

  /// Words at the high end of the slider.
  final String higher;

  /// What each value means, from [FaceProportion.min] up.
  final List<String> steps;

  String describe(int value) => steps[value - FaceProportion.min];

  int valueIn(FaceProportion proportion) => switch (this) {
        length => proportion.length,
        width => proportion.width,
      };

  FaceProportion change(FaceProportion proportion, int value) =>
      switch (this) {
        length => proportion.copyWith(length: value),
        width => proportion.copyWith(width: value),
      };
}

/// What [proportion] asks of the wing of [style] and of the blush, for a
/// line under the sliders; null while the face is left as it is.
String? proportionAdvice(FaceProportion proportion, EyelinerStyle style) {
  if (proportion.isNeutral) return null;
  final wing = style.hasWing
      ? _wingChange(proportion)
      : 'Bu stilde kanat yok, çizgi aynı kalır.';
  return [?wing, _blush(proportion)].join(' ');
}

/// "Kanadı biraz daha yatay ve biraz daha uzun çiz."; null when the wing
/// stays as it is.
String? _wingChange(FaceProportion proportion) {
  String? amount(int value, String down, String up) => switch (value) {
        0 => null,
        1 || -1 => 'biraz daha ${value > 0 ? up : down}',
        _ => 'daha ${value > 0 ? up : down}',
      };
  final turn = amount(proportion.length, 'yatay', 'kalkık');
  final stretch = amount(proportion.width, 'kısa', 'uzun');
  final change = [?turn, ?stretch].join(' ve ');
  return change.isEmpty ? null : 'Kanadı $change çiz.';
}

String _blush(FaceProportion proportion) {
  // Wider or shorter: level blush; narrower or longer: lifted. When the two
  // pull apart equally, the blush stays on the cheekbone.
  final lean = proportion.width - proportion.length;
  if (lean > 0) {
    return 'Allığı elmacık kemiğinin üstünde, kulağa doğru yatay sür.';
  }
  if (lean < 0) {
    return 'Allığı elmacık kemiğinden şakağa doğru, yukarı çapraz sür.';
  }
  return 'Allığı elmacık kemiğinin tam üstüne sür.';
}

/// [style] on [shape] as a look of its own, for the step screen: its steps
/// on both eyes, the wing turned and lengthened for [proportion].
Look eyelinerLook(
  EyeShape shape,
  EyelinerStyle style,
  FaceProportion proportion,
) {
  return Look(
    id: 'eyeliner_${style.name}',
    name: style.label,
    description: '${shape.phrase} için eyeliner adımları.',
    difficulty: switch (style) {
      EyelinerStyle.catEye ||
      EyelinerStyle.foxEye ||
      EyelinerStyle.batwing =>
        LookDifficulty.medium,
      _ => LookDifficulty.easy,
    },
    steps: _eyelinerSteps(style, proportion),
  );
}

List<LookStep> _eyelinerSteps(EyelinerStyle style, FaceProportion proportion) {
  final change = style.hasWing ? _wingChange(proportion) : null;

  // The wing's first stroke, with the proportion's change after it.
  LookStep wing(String id, String title, String instruction, int seconds) =>
      _step(
        id,
        title,
        change == null ? instruction : '$instruction $change',
        seconds,
        zoneLabel: 'Dış köşeler',
      );

  return switch (style) {
    EyelinerStyle.catEye => [
        wing(
          'wing',
          'Kanadın ucu',
          'Dış köşeden, alt kirpik çizgisinin devamı yönünde kaşın ucuna '
              'doğru kısa bir çizgi çek.',
          60,
        ),
        _step(
          'back',
          'Kirpik dibine dön',
          'Kanadın ucundan, gözbebeğinin üstündeki kirpik dibine ikinci bir '
              'çizgi çek.',
          60,
        ),
        _step(
          'fill',
          'Doldur',
          'Aradaki boşluğu doldur; çizgiyi iç köşeye doğru incelterek bitir.',
          90,
        ),
      ],
    EyelinerStyle.shortWing => [
        wing(
          'wing',
          'Kısa kanat',
          'Dış köşeden, alt kirpik çizgisinin yönünde kısa bir çizgi çek.',
          45,
        ),
        _step(
          'line',
          'Çizgi',
          'Kirpik dibine iç köşeden dışa ince bir çizgi çek, kanatla '
              'birleştir.',
          60,
        ),
      ],
    EyelinerStyle.foxEye => [
        wing(
          'wing',
          'Kanadın ucu',
          'Dış köşeden şakağa doğru, uzun ve yukarı bir çizgi çek.',
          60,
        ),
        _step(
          'back',
          'Kirpik dibine dön',
          'Kanadın ucundan kirpik dibinin ortasına dön; çizginin iç yarısını '
              'boş bırak.',
          60,
        ),
        _step(
          'inner',
          'İç köşe',
          'İç köşede, gözyaşı kanalının önüne aşağı bakan küçük bir uç çiz.',
          45,
        ),
      ],
    EyelinerStyle.thickWing => [
        wing(
          'wing',
          'Kanadın ucu',
          'Dış köşeden, alt kirpik çizgisinin yönünde kısa bir çizgi çek.',
          60,
        ),
        _step(
          'line',
          'Kalın çizgi',
          'Kirpik dibine iç köşeden dışa, kalınlaşan bir çizgi çek; göz '
              'açıkken görünecek kadar kalın olsun.',
          60,
        ),
        _step(
          'fill',
          'Doldur',
          'Kanadı çizgiyle birleştirip içini doldur.',
          60,
        ),
      ],
    EyelinerStyle.straightWing => [
        wing(
          'wing',
          'Yatay kanat',
          'Dış köşeden yere paralel, düz dışa kısa bir çizgi çek.',
          45,
        ),
        _step(
          'line',
          'Çizgi',
          'Kirpik dibine iç köşeden dışa ince bir çizgi çek, kanatla '
              'birleştir.',
          60,
        ),
      ],
    EyelinerStyle.puppyWing => [
        wing(
          'wing',
          'Aşağı kanat',
          'Dış köşeden, alt kirpik çizgisinin devamı yönünde hafif aşağı kısa '
              'bir çizgi çek.',
          45,
        ),
        _step(
          'line',
          'Çizgi',
          'Kirpik dibine ince bir çizgi çek, dış köşede kanatla birleştir.',
          60,
        ),
        _step(
          'lower',
          'Alt köşe',
          'Alt kirpiklerin dış ucuna, kanada uzanan ince bir çizgi ekle.',
          45,
        ),
      ],
    EyelinerStyle.batwing => [
        wing(
          'mark',
          'Gözün açıkken',
          'Aynaya karşıdan bak; kanadın ucunu dış köşenin yukarısına nokta '
              'koyarak işaretle.',
          45,
        ),
        _step(
          'fold',
          'Kıvrımda kanat',
          'Noktadan kapağın katlandığı yere kanadın üst kenarını çiz; göz '
              'açıkken düz görünmeli.',
          60,
          zones: const [ZoneId.eyelidLeft, ZoneId.eyelidRight],
          zoneLabel: 'Kapak kıvrımı',
        ),
        _step(
          'line',
          'İnce çizgi',
          'Kirpik dibine ince bir çizgi çek, kanatla birleştir.',
          60,
        ),
      ],
    EyelinerStyle.tightline => [
        _step(
          'tight',
          'Kirpik dibi',
          'Üst kapağı parmağınla hafifçe kaldır; kalemi kirpiklerin arasına '
              'bastırarak iç köşeden dışa kısa hareketlerle çiz.',
          90,
          form: ProductForm.pencil,
        ),
        _step(
          'check',
          'Kontrol',
          'Gözünü aç, karşıya bak; kirpiklerin arasında boşluk kaldıysa '
              'doldur.',
          30,
        ),
      ],
    EyelinerStyle.thinLine => [
        _step(
          'line',
          'İnce çizgi',
          'İç köşeden dışa, kirpik dibine olabildiğince yakın ince bir çizgi '
              'çek.',
          60,
        ),
        _step(
          'outer',
          'Dış köşe',
          'Dış köşede çizgiyi biraz kalınlaştır; kanat yapma.',
          30,
        ),
      ],
    EyelinerStyle.thickLine => [
        _step(
          'line',
          'Çizgi',
          'Kirpik dibine iç köşeden dışa bir çizgi çek.',
          60,
        ),
        _step(
          'thicken',
          'Kalınlaştır',
          'Üstüne, dışa doğru kalınlaşan ikinci bir çizgi çek ve ilkiyle '
              'birleştir.',
          60,
        ),
      ],
    EyelinerStyle.fullRim => [
        _step(
          'upper',
          'Üst çizgi',
          'Üst kirpik dibine iç köşeden dışa bir çizgi çek.',
          60,
        ),
        _step(
          'lower',
          'Alt çizgi',
          'Alt kirpik dibine ince bir çizgi çek, iki köşede üsttekiyle '
              'birleştir.',
          60,
        ),
      ],
    EyelinerStyle.smudged => [
        _step(
          'line',
          'Çizgi',
          'Kalemle üst kirpik dibine bir çizgi çek.',
          45,
          form: ProductForm.pencil,
        ),
        _step(
          'smudge',
          'Dağıt',
          'Kurumadan fırçayla ya da parmak ucuyla dışa ve yukarı doğru dağıt.',
          45,
        ),
        _step(
          'lower',
          'Alt dış köşe',
          'Alt kirpiklerin dış ucuna ince bir çizgi çekip aynı fırçayla '
              'dağıt.',
          45,
        ),
      ],
  };
}

LookStep _step(
  String id,
  String title,
  String instruction,
  int seconds, {
  List<ZoneId> zones = const [ZoneId.lashLineLeft, ZoneId.lashLineRight],
  String? zoneLabel,
  ProductForm? form,
}) {
  return LookStep(
    id: id,
    title: title,
    instruction: instruction,
    zones: zones,
    category: ProductCategory.eyeliner,
    preferredForm: form,
    zoneLabel: zoneLabel,
    estimatedSeconds: seconds,
  );
}
