import '../../models/look.dart';
import '../data/eye_guide.dart';
import 'glow_strings.dart';

/// A practice step's words: its title and what to do.
typedef EyelinerStepText = ({String title, String instruction});

/// Text of the eye guide.
abstract class EyeGuideStrings {
  const EyeGuideStrings();

  String get title;

  /// Key to the dashed outline of the wing as it was before the sliders
  /// moved: "Önceki kanat" / "Original wing".
  String get formerWing;

  /// What a screen reader says for the eye picture: "Badem göz, Kedi gözü
  /// eyeliner. 1: kanadın ucu, 2: çizginin başladığı yer." The numbers are
  /// the pins on the eye; with [formerWing] it also says what the dashed
  /// line is.
  String eyePicture(
    EyeShape shape,
    EyelinerStyle style, {
    required bool formerWing,
  });

  // The bar of eye shapes.

  /// What a screen reader calls the bar: "Göz şeklin" / "Your eye shape".
  String get yourEyeShape;

  /// The shape the scan found, in the bar: "Badem, taramana göre" /
  /// "Almond, from your scan".
  String scannedShape(String shape);

  /// [shape]'s name on the bar, broken where it may take two lines so the
  /// six fit side by side: "Aşağı\nçekik" / "Down-\nturned".
  String shapeOnBar(EyeShape shape);

  // The tips.

  /// What a screen reader calls the pair of tips.
  String get twoTips;

  /// A tip as a screen reader says it: "1. ipucu: ..." / "Tip 1: ...".
  String tipLabel(int number, String tip);

  /// [shape]'s two tips: the first about the wing, the second about the
  /// line, as the pins on the eye are numbered.
  (String, String) tips(EyeShape shape);

  // The style cards.

  /// What a screen reader calls the row of cards: "Badem göze uyan
  /// stiller, uyuma göre" / "Styles that suit almond eyes, best first".
  String stylesFor(EyeShape shape);

  /// "Kedi gözü" / "Cat eye".
  String styleName(EyelinerStyle style);

  /// How well a style suits the shape: "Çok uygun" / "Great fit".
  String fitName(StyleFit fit);

  /// Why [style] suits [shape] or not: "Dış köşenin doğal açısını izler."
  /// Only for the styles in the shape's list (EyeShapeGuide.rankedStyles).
  String styleReason(EyeShape shape, EyelinerStyle style);

  /// A card as a screen reader says it: "1. Kedi gözü, Çok uygun. Dış
  /// köşenin doğal açısını izler."
  String styleCard(int rank, String style, String fit, String reason);

  /// Tooltip of a card's arrow: "Adım adım çiz: Kedi gözü".
  String practice(String style);

  // The sliders.

  /// "Yüzün nasıl görünsün?" / "How should your face look?"
  String get proportionTitle;

  /// Beside the title while both sliders are in the middle: "Olduğu gibi" /
  /// "As it is".
  String get asItIs;

  /// Puts the sliders back in the middle.
  String get reset;

  /// The slider's name, which a screen reader says with its value: "Boy" /
  /// "Length".
  String axisTitle(ProportionAxis axis);

  /// Words at the slider's low end: "Daha kısa" / "Shorter".
  String axisLower(ProportionAxis axis);

  /// Words at the slider's high end: "Daha uzun" / "Longer".
  String axisHigher(ProportionAxis axis);

  /// What each value means, from FaceProportion.min up: "Daha kısa",
  /// "Biraz kısa", "Olduğu gibi"...
  List<String> axisSteps(ProportionAxis axis);

  /// The slider's value as a screen reader says it: "Boy: Biraz kısa".
  String sliderValue(String axis, String step);

  // What the sliders ask for: under them, and in the practice steps.

  /// "Kanadı biraz daha yatay ve biraz daha uzun çiz." / "Draw the wing a
  /// little flatter and a little longer." [lift] above 0 lifts the wing,
  /// below 0 makes it more level; [stretch] above 0 lengthens it, below 0
  /// shortens it. 1 is a little, 2 more. Not both 0.
  String wingChange(int lift, int stretch);

  /// In place of [wingChange] for a style without a wing.
  String get noWing;

  /// Blush for a face to look wider or shorter.
  String get blushLevel;

  /// Blush for a face to look narrower or longer.
  String get blushLifted;

  /// Blush when the two sliders pull apart equally.
  String get blushOnCheekbones;

  // A style's steps as a look of its own, for the step screen.

  /// "Badem göz için eyeliner adımları." / "Eyeliner steps for almond eyes."
  String lookDescription(EyeShape shape);

  /// The words of [style]'s step [id], as eyelinerLook in
  /// data/eye_guide.dart lists the steps.
  EyelinerStepText eyelinerStep(EyelinerStyle style, String id);

  /// Where the wing goes: "Dış köşeler" / "Outer corners".
  String get outerCorners;

  /// Where a batwing's wing goes: "Kapak kıvrımı" / "Lid crease".
  String get lidCrease;
}

class EyeGuideStringsTr extends EyeGuideStrings {
  const EyeGuideStringsTr();

  static const _glow = GlowStringsTr();

  /// [shape] as the object of "uyan": "Badem göze".
  static String _dative(EyeShape shape) => switch (shape) {
        EyeShape.almond => 'Badem göze',
        EyeShape.monolid => 'Tek katlı göz kapağına',
        EyeShape.hooded => 'Düşük göz kapağına',
        EyeShape.round => 'Yuvarlak göze',
        EyeShape.upturned => 'Yukarı çekik göze',
        EyeShape.downturned => 'Aşağı çekik göze',
      };

  @override
  String get title => 'Göz rehberi';
  @override
  String get formerWing => 'Önceki kanat';

  @override
  String eyePicture(
    EyeShape shape,
    EyelinerStyle style, {
    required bool formerWing,
  }) {
    final pinOne = style.hasWing ? 'kanadın ucu' : 'dış köşe';
    return '${_glow.eyeShapePhrase(shape)}, ${styleName(style)} eyeliner. '
        '1: $pinOne, 2: çizginin başladığı yer.'
        '${formerWing ? ' Kesik çizgi kanadın önceki hâlini '
            'gösteriyor.' : ''}';
  }

  @override
  String get yourEyeShape => 'Göz şeklin';
  @override
  String scannedShape(String shape) => '$shape, taramana göre';
  @override
  String shapeOnBar(EyeShape shape) {
    final name = _glow.eyeShape(shape);
    final space = name.lastIndexOf(' ');
    return space < 0 ? name : name.replaceRange(space, space + 1, '\n');
  }

  @override
  String get twoTips => 'İki ipucu';
  @override
  String tipLabel(int number, String tip) => '$number. ipucu: $tip';

  @override
  (String, String) tips(EyeShape shape) => switch (shape) {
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

  @override
  String stylesFor(EyeShape shape) =>
      '${_dative(shape)} uyan stiller, uyuma göre';

  @override
  String styleName(EyelinerStyle style) => switch (style) {
        EyelinerStyle.catEye => 'Kedi gözü',
        EyelinerStyle.shortWing => 'Kısa kanat',
        EyelinerStyle.foxEye => 'Tilki gözü',
        EyelinerStyle.thickWing => 'Kalın kanat',
        EyelinerStyle.straightWing => 'Yatay kanat',
        EyelinerStyle.puppyWing => 'Aşağı kanat',
        EyelinerStyle.batwing => 'Yarasa kanadı',
        EyelinerStyle.tightline => 'Kirpik dibi',
        EyelinerStyle.thinLine => 'İnce çizgi',
        EyelinerStyle.thickLine => 'Kalın çizgi',
        EyelinerStyle.fullRim => 'Tam çevre',
        EyelinerStyle.smudged => 'Dağıtılmış çizgi',
      };

  @override
  String fitName(StyleFit fit) => switch (fit) {
        StyleFit.best => 'Çok uygun',
        StyleFit.good => 'Uygun',
        StyleFit.weak => 'Az uygun',
      };

  @override
  String styleReason(EyeShape shape, EyelinerStyle style) =>
      switch ((shape, style)) {
        (EyeShape.almond, EyelinerStyle.catEye) =>
          'Dış köşenin doğal açısını izler.',
        (EyeShape.almond, EyelinerStyle.shortWing) =>
          'Aynı açı, gündüz için hafif.',
        (EyeShape.almond, EyelinerStyle.foxEye) =>
          'Gözü uzatır, dış köşeyi kaldırır.',
        (EyeShape.almond, EyelinerStyle.fullRim) => 'Gözü küçük gösterebilir.',
        (EyeShape.monolid, EyelinerStyle.thickWing) =>
          'Göz açıkken de görünür.',
        (EyeShape.monolid, EyelinerStyle.tightline) =>
          'Kapakta yer kaplamadan tanımlar.',
        (EyeShape.monolid, EyelinerStyle.smudged) =>
          'Yumuşak gölge gibi derinlik verir.',
        (EyeShape.monolid, EyelinerStyle.thinLine) =>
          'Göz açılınca kaybolabilir.',
        (EyeShape.hooded, EyelinerStyle.batwing) =>
          'Göz açıkken kıvrımda kırılmaz.',
        (EyeShape.hooded, EyelinerStyle.tightline) => 'Kapakta yer kaplamaz.',
        (EyeShape.hooded, EyelinerStyle.shortWing) =>
          'İnce ve kalkık olursa görünür.',
        (EyeShape.hooded, EyelinerStyle.thickLine) =>
          'Kıvrımın altında kaybolur.',
        (EyeShape.round, EyelinerStyle.catEye) =>
          'Kanat dışa uzar, göz uzun görünür.',
        (EyeShape.round, EyelinerStyle.shortWing) =>
          'Dış uçta kalırsa gözü uzatır.',
        (EyeShape.round, EyelinerStyle.foxEye) => 'Dış köşeyi kaldırıp uzatır.',
        (EyeShape.round, EyelinerStyle.fullRim) =>
          'Gözü daha da yuvarlak gösterir.',
        (EyeShape.upturned, EyelinerStyle.straightWing) =>
          'Düz dışa uzanır, eğimi dengeler.',
        (EyeShape.upturned, EyelinerStyle.thinLine) =>
          'Doğal kalkışı bozmadan tanımlar.',
        (EyeShape.upturned, EyelinerStyle.smudged) =>
          'Alt dış köşede dengeyi kurar.',
        (EyeShape.upturned, EyelinerStyle.foxEye) =>
          'Kalkık köşeyi daha da kaldırır.',
        (EyeShape.downturned, EyelinerStyle.foxEye) =>
          'Dış köşeyi yukarı kaldırır.',
        (EyeShape.downturned, EyelinerStyle.catEye) =>
          'Erken başlarsa gözü kaldırır.',
        (EyeShape.downturned, EyelinerStyle.tightline) =>
          'Alt çizgisiz tanımlar.',
        (EyeShape.downturned, EyelinerStyle.puppyWing) =>
          'Dış köşeyi daha da düşürür.',
        _ => _notInGuide('the reason for $style on $shape'),
      };

  @override
  String styleCard(int rank, String style, String fit, String reason) =>
      '$rank. $style, $fit. $reason';

  @override
  String practice(String style) => 'Adım adım çiz: $style';

  @override
  String get proportionTitle => 'Yüzün nasıl görünsün?';
  @override
  String get asItIs => 'Olduğu gibi';
  @override
  String get reset => 'Sıfırla';

  @override
  String axisTitle(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => 'Boy',
        ProportionAxis.width => 'En',
      };

  @override
  String axisLower(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => 'Daha kısa',
        ProportionAxis.width => 'Daha ince',
      };

  @override
  String axisHigher(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => 'Daha uzun',
        ProportionAxis.width => 'Daha geniş',
      };

  @override
  List<String> axisSteps(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => const [
            'Daha kısa',
            'Biraz kısa',
            'Olduğu gibi',
            'Biraz uzun',
            'Daha uzun',
          ],
        ProportionAxis.width => const [
            'Daha ince',
            'Biraz ince',
            'Olduğu gibi',
            'Biraz geniş',
            'Daha geniş',
          ],
      };

  @override
  String sliderValue(String axis, String step) => '$axis: $step';

  @override
  String wingChange(int lift, int stretch) {
    String? amount(int value, String down, String up) => switch (value) {
          0 => null,
          1 || -1 => 'biraz daha ${value > 0 ? up : down}',
          _ => 'daha ${value > 0 ? up : down}',
        };
    final turn = amount(lift, 'yatay', 'kalkık');
    final length = amount(stretch, 'kısa', 'uzun');
    return 'Kanadı ${[?turn, ?length].join(' ve ')} çiz.';
  }

  @override
  String get noWing => 'Bu stilde kanat yok, çizgi aynı kalır.';
  @override
  String get blushLevel =>
      'Allığı elmacık kemiğinin üstünde, kulağa doğru yatay sür.';
  @override
  String get blushLifted =>
      'Allığı elmacık kemiğinden şakağa doğru, yukarı çapraz sür.';
  @override
  String get blushOnCheekbones => 'Allığı elmacık kemiğinin tam üstüne sür.';

  @override
  String lookDescription(EyeShape shape) =>
      '${_glow.eyeShapePhrase(shape)} için eyeliner adımları.';

  @override
  EyelinerStepText eyelinerStep(EyelinerStyle style, String id) =>
      switch ((style, id)) {
        (EyelinerStyle.catEye, 'wing') => (
            title: 'Kanadın ucu',
            instruction: 'Dış köşeden, alt kirpik çizgisinin devamı yönünde '
                'kaşın ucuna doğru kısa bir çizgi çek.',
          ),
        (EyelinerStyle.catEye, 'back') => (
            title: 'Kirpik dibine dön',
            instruction: 'Kanadın ucundan, gözbebeğinin üstündeki kirpik '
                'dibine ikinci bir çizgi çek.',
          ),
        (EyelinerStyle.catEye, 'fill') => (
            title: 'Doldur',
            instruction: 'Aradaki boşluğu doldur; çizgiyi iç köşeye doğru '
                'incelterek bitir.',
          ),
        (EyelinerStyle.shortWing, 'wing') => (
            title: 'Kısa kanat',
            instruction: 'Dış köşeden, alt kirpik çizgisinin yönünde kısa bir '
                'çizgi çek.',
          ),
        (EyelinerStyle.shortWing, 'line') => (
            title: 'Çizgi',
            instruction: 'Kirpik dibine iç köşeden dışa ince bir çizgi çek, '
                'kanatla birleştir.',
          ),
        (EyelinerStyle.foxEye, 'wing') => (
            title: 'Kanadın ucu',
            instruction:
                'Dış köşeden şakağa doğru, uzun ve yukarı bir çizgi çek.',
          ),
        (EyelinerStyle.foxEye, 'back') => (
            title: 'Kirpik dibine dön',
            instruction: 'Kanadın ucundan kirpik dibinin ortasına dön; '
                'çizginin iç yarısını boş bırak.',
          ),
        (EyelinerStyle.foxEye, 'inner') => (
            title: 'İç köşe',
            instruction: 'İç köşede, gözyaşı kanalının önüne aşağı bakan '
                'küçük bir uç çiz.',
          ),
        (EyelinerStyle.thickWing, 'wing') => (
            title: 'Kanadın ucu',
            instruction: 'Dış köşeden, alt kirpik çizgisinin yönünde kısa bir '
                'çizgi çek.',
          ),
        (EyelinerStyle.thickWing, 'line') => (
            title: 'Kalın çizgi',
            instruction: 'Kirpik dibine iç köşeden dışa, kalınlaşan bir çizgi '
                'çek; göz açıkken görünecek kadar kalın olsun.',
          ),
        (EyelinerStyle.thickWing, 'fill') => (
            title: 'Doldur',
            instruction: 'Kanadı çizgiyle birleştirip içini doldur.',
          ),
        (EyelinerStyle.straightWing, 'wing') => (
            title: 'Yatay kanat',
            instruction:
                'Dış köşeden yere paralel, düz dışa kısa bir çizgi çek.',
          ),
        (EyelinerStyle.straightWing, 'line') => (
            title: 'Çizgi',
            instruction: 'Kirpik dibine iç köşeden dışa ince bir çizgi çek, '
                'kanatla birleştir.',
          ),
        (EyelinerStyle.puppyWing, 'wing') => (
            title: 'Aşağı kanat',
            instruction: 'Dış köşeden, alt kirpik çizgisinin devamı yönünde '
                'hafif aşağı kısa bir çizgi çek.',
          ),
        (EyelinerStyle.puppyWing, 'line') => (
            title: 'Çizgi',
            instruction: 'Kirpik dibine ince bir çizgi çek, dış köşede '
                'kanatla birleştir.',
          ),
        (EyelinerStyle.puppyWing, 'lower') => (
            title: 'Alt köşe',
            instruction: 'Alt kirpiklerin dış ucuna, kanada uzanan ince bir '
                'çizgi ekle.',
          ),
        (EyelinerStyle.batwing, 'mark') => (
            title: 'Gözün açıkken',
            instruction: 'Aynaya karşıdan bak; kanadın ucunu dış köşenin '
                'yukarısına nokta koyarak işaretle.',
          ),
        (EyelinerStyle.batwing, 'fold') => (
            title: 'Kıvrımda kanat',
            instruction: 'Noktadan kapağın katlandığı yere kanadın üst '
                'kenarını çiz; göz açıkken düz görünmeli.',
          ),
        (EyelinerStyle.batwing, 'line') => (
            title: 'İnce çizgi',
            instruction: 'Kirpik dibine ince bir çizgi çek, kanatla birleştir.',
          ),
        (EyelinerStyle.tightline, 'tight') => (
            title: 'Kirpik dibi',
            instruction: 'Üst kapağı parmağınla hafifçe kaldır; kalemi '
                'kirpiklerin arasına bastırarak iç köşeden dışa kısa '
                'hareketlerle çiz.',
          ),
        (EyelinerStyle.tightline, 'check') => (
            title: 'Kontrol',
            instruction: 'Gözünü aç, karşıya bak; kirpiklerin arasında boşluk '
                'kaldıysa doldur.',
          ),
        (EyelinerStyle.thinLine, 'line') => (
            title: 'İnce çizgi',
            instruction: 'İç köşeden dışa, kirpik dibine olabildiğince yakın '
                'ince bir çizgi çek.',
          ),
        (EyelinerStyle.thinLine, 'outer') => (
            title: 'Dış köşe',
            instruction: 'Dış köşede çizgiyi biraz kalınlaştır; kanat yapma.',
          ),
        (EyelinerStyle.thickLine, 'line') => (
            title: 'Çizgi',
            instruction: 'Kirpik dibine iç köşeden dışa bir çizgi çek.',
          ),
        (EyelinerStyle.thickLine, 'thicken') => (
            title: 'Kalınlaştır',
            instruction: 'Üstüne, dışa doğru kalınlaşan ikinci bir çizgi çek '
                've ilkiyle birleştir.',
          ),
        (EyelinerStyle.fullRim, 'upper') => (
            title: 'Üst çizgi',
            instruction: 'Üst kirpik dibine iç köşeden dışa bir çizgi çek.',
          ),
        (EyelinerStyle.fullRim, 'lower') => (
            title: 'Alt çizgi',
            instruction: 'Alt kirpik dibine ince bir çizgi çek, iki köşede '
                'üsttekiyle birleştir.',
          ),
        (EyelinerStyle.smudged, 'line') => (
            title: 'Çizgi',
            instruction: 'Kalemle üst kirpik dibine bir çizgi çek.',
          ),
        (EyelinerStyle.smudged, 'smudge') => (
            title: 'Dağıt',
            instruction: 'Kurumadan fırçayla ya da parmak ucuyla dışa ve '
                'yukarı doğru dağıt.',
          ),
        (EyelinerStyle.smudged, 'lower') => (
            title: 'Alt dış köşe',
            instruction: 'Alt kirpiklerin dış ucuna ince bir çizgi çekip aynı '
                'fırçayla dağıt.',
          ),
        _ => _notInGuide('step "$id" of $style'),
      };

  @override
  String get outerCorners => 'Dış köşeler';
  @override
  String get lidCrease => 'Kapak kıvrımı';
}

class EyeGuideStringsEn extends EyeGuideStrings {
  const EyeGuideStringsEn();

  static const _glow = GlowStringsEn();

  /// [shape] inside a sentence: "almond eyes".
  static String _eyes(EyeShape shape) {
    final phrase = _glow.eyeShapePhrase(shape);
    return '${phrase[0].toLowerCase()}${phrase.substring(1)}';
  }

  @override
  String get title => 'Eye guide';
  @override
  String get formerWing => 'Original wing';

  @override
  String eyePicture(
    EyeShape shape,
    EyelinerStyle style, {
    required bool formerWing,
  }) {
    final pinOne = style.hasWing ? 'wing tip' : 'outer corner';
    return '${_glow.eyeShapePhrase(shape)}, ${styleName(style)} eyeliner. '
        '1: $pinOne, 2: where the line starts.'
        '${formerWing ? ' The dashed line shows the wing as it was.' : ''}';
  }

  @override
  String get yourEyeShape => 'Your eye shape';
  @override
  String scannedShape(String shape) => '$shape, from your scan';
  @override
  String shapeOnBar(EyeShape shape) => switch (shape) {
        EyeShape.upturned => 'Up-\nturned',
        EyeShape.downturned => 'Down-\nturned',
        _ => _glow.eyeShape(shape),
      };

  @override
  String get twoTips => 'Two tips';
  @override
  String tipLabel(int number, String tip) => 'Tip $number: $tip';

  @override
  (String, String) tips(EyeShape shape) => switch (shape) {
        EyeShape.almond => (
            'Lift the wing in line with your lower lashes.',
            'Start thin at the inner corner and thicken outward.',
          ),
        EyeShape.monolid => (
            'Look with your eyes open; if the line doesn’t show, thicken it.',
            'Fill in the lash line so your lashes look fuller.',
          ),
        EyeShape.hooded => (
            'Draw the wing with your eyes open, looking straight ahead.',
            'Keep the line thin; put the thickness in the wing.',
          ),
        EyeShape.round => (
            'Thicken the outer end and stretch the wing outward.',
            'Stop the line short of the inner corner.',
          ),
        EyeShape.upturned => (
            'Extend the wing straight out, not up.',
            'Smudge a thin line into the lower outer corner.',
          ),
        EyeShape.downturned => (
            'Start the wing before the outer corner and lift it toward your '
                'brow.',
            'Leave the outer lower lash line bare.',
          ),
      };

  @override
  String stylesFor(EyeShape shape) =>
      'Styles that suit ${_eyes(shape)}, best first';

  @override
  String styleName(EyelinerStyle style) => switch (style) {
        EyelinerStyle.catEye => 'Cat eye',
        EyelinerStyle.shortWing => 'Short wing',
        EyelinerStyle.foxEye => 'Fox eye',
        EyelinerStyle.thickWing => 'Thick wing',
        EyelinerStyle.straightWing => 'Straight wing',
        EyelinerStyle.puppyWing => 'Puppy wing',
        EyelinerStyle.batwing => 'Batwing',
        EyelinerStyle.tightline => 'Tightline',
        EyelinerStyle.thinLine => 'Thin line',
        EyelinerStyle.thickLine => 'Thick line',
        EyelinerStyle.fullRim => 'Full rim',
        EyelinerStyle.smudged => 'Smudged line',
      };

  @override
  String fitName(StyleFit fit) => switch (fit) {
        StyleFit.best => 'Great fit',
        StyleFit.good => 'Good fit',
        StyleFit.weak => 'Not ideal',
      };

  @override
  String styleReason(EyeShape shape, EyelinerStyle style) =>
      switch ((shape, style)) {
        (EyeShape.almond, EyelinerStyle.catEye) =>
          'Follows your outer corner’s natural angle.',
        (EyeShape.almond, EyelinerStyle.shortWing) =>
          'Same angle, light enough for day.',
        (EyeShape.almond, EyelinerStyle.foxEye) =>
          'Lengthens the eye, lifts the outer corner.',
        (EyeShape.almond, EyelinerStyle.fullRim) =>
          'Can make the eye look smaller.',
        (EyeShape.monolid, EyelinerStyle.thickWing) =>
          'Still shows with your eyes open.',
        (EyeShape.monolid, EyelinerStyle.tightline) =>
          'Defines without taking up lid space.',
        (EyeShape.monolid, EyelinerStyle.smudged) =>
          'Adds depth like a soft shadow.',
        (EyeShape.monolid, EyelinerStyle.thinLine) =>
          'Can vanish when you open your eyes.',
        (EyeShape.hooded, EyelinerStyle.batwing) =>
          'Won’t break at the crease with your eyes open.',
        (EyeShape.hooded, EyelinerStyle.tightline) => 'Takes up no lid space.',
        (EyeShape.hooded, EyelinerStyle.shortWing) =>
          'Shows if you keep it thin and lifted.',
        (EyeShape.hooded, EyelinerStyle.thickLine) =>
          'Gets lost under the hooded lid.',
        (EyeShape.round, EyelinerStyle.catEye) =>
          'Reaches outward, so the eye looks longer.',
        (EyeShape.round, EyelinerStyle.shortWing) =>
          'Lengthens the eye if kept to the outer end.',
        (EyeShape.round, EyelinerStyle.foxEye) =>
          'Lifts and lengthens the outer corner.',
        (EyeShape.round, EyelinerStyle.fullRim) =>
          'Makes the eye look even rounder.',
        (EyeShape.upturned, EyelinerStyle.straightWing) =>
          'Runs straight out, balancing the tilt.',
        (EyeShape.upturned, EyelinerStyle.thinLine) =>
          'Defines while keeping the natural lift.',
        (EyeShape.upturned, EyelinerStyle.smudged) =>
          'Balances the eye at the lower outer corner.',
        (EyeShape.upturned, EyelinerStyle.foxEye) =>
          'Lifts an upturned corner even higher.',
        (EyeShape.downturned, EyelinerStyle.foxEye) =>
          'Lifts the outer corner.',
        (EyeShape.downturned, EyelinerStyle.catEye) =>
          'Lifts the eye if you start it early.',
        (EyeShape.downturned, EyelinerStyle.tightline) =>
          'Defines without a lower line.',
        (EyeShape.downturned, EyelinerStyle.puppyWing) =>
          'Drags the outer corner down even more.',
        _ => _notInGuide('the reason for $style on $shape'),
      };

  @override
  String styleCard(int rank, String style, String fit, String reason) =>
      '$rank. $style, $fit. $reason';

  @override
  String practice(String style) => 'Draw step by step: $style';

  @override
  String get proportionTitle => 'How should your face look?';
  @override
  String get asItIs => 'As it is';
  @override
  String get reset => 'Reset';

  @override
  String axisTitle(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => 'Length',
        ProportionAxis.width => 'Width',
      };

  @override
  String axisLower(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => 'Shorter',
        ProportionAxis.width => 'Narrower',
      };

  @override
  String axisHigher(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => 'Longer',
        ProportionAxis.width => 'Wider',
      };

  @override
  List<String> axisSteps(ProportionAxis axis) => switch (axis) {
        ProportionAxis.length => const [
            'Shorter',
            'A little shorter',
            'As it is',
            'A little longer',
            'Longer',
          ],
        ProportionAxis.width => const [
            'Narrower',
            'A little narrower',
            'As it is',
            'A little wider',
            'Wider',
          ],
      };

  @override
  String sliderValue(String axis, String step) => '$axis: $step';

  @override
  String wingChange(int lift, int stretch) {
    String? amount(int value, String down, String up) => switch (value) {
          0 => null,
          1 || -1 => 'a little ${value > 0 ? up : down}',
          _ => value > 0 ? up : down,
        };
    final turn = amount(lift, 'flatter', 'more lifted');
    final length = amount(stretch, 'shorter', 'longer');
    return 'Draw the wing ${[?turn, ?length].join(' and ')}.';
  }

  @override
  String get noWing => 'This style has no wing, so the line stays the same.';
  @override
  String get blushLevel =>
      'Apply blush horizontally along the cheekbones, toward the ears.';
  @override
  String get blushLifted =>
      'Apply blush diagonally up from the cheekbones toward the temples.';
  @override
  String get blushOnCheekbones => 'Apply blush right on top of the cheekbones.';

  @override
  String lookDescription(EyeShape shape) =>
      'Eyeliner steps for ${_eyes(shape)}.';

  @override
  EyelinerStepText eyelinerStep(EyelinerStyle style, String id) =>
      switch ((style, id)) {
        (EyelinerStyle.catEye, 'wing') => (
            title: 'Wing tip',
            instruction: 'From the outer corner, draw a short line toward the '
                'tail of your brow, as if continuing your lower lash line.',
          ),
        (EyelinerStyle.catEye, 'back') => (
            title: 'Back to the lash line',
            instruction: 'From the wing tip, draw a second line back to the '
                'lash line above your pupil.',
          ),
        (EyelinerStyle.catEye, 'fill') => (
            title: 'Fill in',
            instruction: 'Fill in the gap, then taper the line off toward the '
                'inner corner.',
          ),
        (EyelinerStyle.shortWing, 'wing') => (
            title: 'Short wing',
            instruction: 'From the outer corner, draw a short line following '
                'the angle of your lower lash line.',
          ),
        (EyelinerStyle.shortWing, 'line') => (
            title: 'Line',
            instruction: 'Draw a thin line along the lash line from the inner '
                'corner out, then join it to the wing.',
          ),
        (EyelinerStyle.foxEye, 'wing') => (
            title: 'Wing tip',
            instruction: 'From the outer corner, draw a long line up toward '
                'your temple.',
          ),
        (EyelinerStyle.foxEye, 'back') => (
            title: 'Back to the lash line',
            instruction: 'From the wing tip, come back to the middle of the '
                'lash line; leave the inner half bare.',
          ),
        (EyelinerStyle.foxEye, 'inner') => (
            title: 'Inner corner',
            instruction: 'At the inner corner, draw a small point angled down, '
                'just in front of the tear duct.',
          ),
        (EyelinerStyle.thickWing, 'wing') => (
            title: 'Wing tip',
            instruction: 'From the outer corner, draw a short line following '
                'the angle of your lower lash line.',
          ),
        (EyelinerStyle.thickWing, 'line') => (
            title: 'Thick line',
            instruction: 'Draw a line along the lash line from the inner corner '
                'out, thickening as you go; make it thick enough to show '
                'with your eyes open.',
          ),
        (EyelinerStyle.thickWing, 'fill') => (
            title: 'Fill in',
            instruction: 'Join the wing to the line and fill it in.',
          ),
        (EyelinerStyle.straightWing, 'wing') => (
            title: 'Straight wing',
            instruction: 'From the outer corner, draw a short line straight '
                'out, parallel to the floor.',
          ),
        (EyelinerStyle.straightWing, 'line') => (
            title: 'Line',
            instruction: 'Draw a thin line along the lash line from the inner '
                'corner out, then join it to the wing.',
          ),
        (EyelinerStyle.puppyWing, 'wing') => (
            title: 'Puppy wing',
            instruction: 'From the outer corner, draw a short line angled '
                'slightly down, as if continuing your lower lash line.',
          ),
        (EyelinerStyle.puppyWing, 'line') => (
            title: 'Line',
            instruction: 'Draw a thin line along the lash line and join it to '
                'the wing at the outer corner.',
          ),
        (EyelinerStyle.puppyWing, 'lower') => (
            title: 'Lower corner',
            instruction: 'Add a thin line under the outer lower lashes, '
                'running out to meet the wing.',
          ),
        (EyelinerStyle.batwing, 'mark') => (
            title: 'Eyes open',
            instruction: 'Look straight into the mirror and mark the wing tip '
                'with a dot above your outer corner.',
          ),
        (EyelinerStyle.batwing, 'fold') => (
            title: 'Wing on the crease',
            instruction: 'From the dot, draw the top edge of the wing to where '
                'your lid folds; it should look straight with your eyes open.',
          ),
        (EyelinerStyle.batwing, 'line') => (
            title: 'Thin line',
            instruction: 'Draw a thin line along the lash line and join it to '
                'the wing.',
          ),
        (EyelinerStyle.tightline, 'tight') => (
            title: 'Tightline',
            instruction: 'Gently lift your upper lid with a finger; press the '
                'pencil in between your lashes and work from the inner corner '
                'out in short strokes.',
          ),
        (EyelinerStyle.tightline, 'check') => (
            title: 'Check',
            instruction: 'Open your eyes and look straight ahead; fill any gaps '
                'left between your lashes.',
          ),
        (EyelinerStyle.thinLine, 'line') => (
            title: 'Thin line',
            instruction: 'Draw a thin line from the inner corner out, as close '
                'to your lashes as you can.',
          ),
        (EyelinerStyle.thinLine, 'outer') => (
            title: 'Outer corner',
            instruction: 'Thicken the line a little at the outer corner; don’t '
                'add a wing.',
          ),
        (EyelinerStyle.thickLine, 'line') => (
            title: 'Line',
            instruction: 'Draw a line along the lash line from the inner corner '
                'out.',
          ),
        (EyelinerStyle.thickLine, 'thicken') => (
            title: 'Thicken',
            instruction: 'Draw a second line on top that gets thicker toward '
                'the outer corner, and join it to the first.',
          ),
        (EyelinerStyle.fullRim, 'upper') => (
            title: 'Upper line',
            instruction: 'Draw a line along your upper lash line from the inner '
                'corner out.',
          ),
        (EyelinerStyle.fullRim, 'lower') => (
            title: 'Lower line',
            instruction: 'Draw a thin line along your lower lash line and join '
                'it to the upper one at both corners.',
          ),
        (EyelinerStyle.smudged, 'line') => (
            title: 'Line',
            instruction: 'Draw a line along your upper lash line with a pencil.',
          ),
        (EyelinerStyle.smudged, 'smudge') => (
            title: 'Smudge',
            instruction: 'Before it sets, smudge it out and up with a brush or '
                'your fingertip.',
          ),
        (EyelinerStyle.smudged, 'lower') => (
            title: 'Lower outer corner',
            instruction: 'Draw a thin line under the outer lower lashes and '
                'smudge it with the same brush.',
          ),
        _ => _notInGuide('step "$id" of $style'),
      };

  @override
  String get outerCorners => 'Outer corners';
  @override
  String get lidCrease => 'Lid crease';
}

/// For a text the guide never asks for: a style a shape does not rank, or a
/// step a style does not have.
Never _notInGuide(String what) =>
    throw ArgumentError('The eye guide has no text for $what.');
