import '../../models/look.dart';
import '../data/face_guide.dart';
import 'glow_strings.dart' show nbsp;

/// Text of the guides tab: the switch between its four guides, the face
/// guide ("Önce ve sonra"), and the brow and lip guides in the mirror. The
/// eye guide keeps its own in eye_guide_strings.dart.
abstract class GuideStrings {
  const GuideStrings();

  // The switch at the top.

  /// What a screen reader calls the switch.
  String get topics;
  String get topicFace;
  String get topicEye;
  String get topicBrow;
  String get topicLips;

  // The face guide.

  /// Over the title: "Uzun oval yüzün" / "Your long oval face".
  String yourFace(FaceShape shape);

  String get beforeAfter;

  /// The link to the sheet that says why the layers go where they do.
  String get why;

  /// The pills on the two sides of the picture.
  String get before;
  String get after;

  /// What a screen reader says for the picture.
  String beforeAfterPicture(FaceShape shape);

  /// The line between the two sides, for a screen reader, and how much of
  /// the face it leaves made up.
  String get divider;
  String dividerValue(int percent);

  /// "Kontür" / "Contour".
  String layerName(FaceLayer layer);

  /// What [layer] does on a face of [shape], on its tile: "Yüzü kısa
  /// gösterir" / "Makes the face look shorter".
  String layerEffect(FaceShape shape, FaceLayer layer);

  String get tryOnFace;

  /// The sheet's paragraph for a face of [shape].
  String whyText(FaceShape shape);

  /// The key to the sheet's picture.
  String get balancedOval;
  String get pastOval;
  String get shortOfOval;

  /// The key's one line for an oval face, which is the oval.
  String get ovalIsYours;

  /// What a screen reader says for the sheet's picture.
  String whyPicture(FaceShape shape);

  String get gotIt;

  // The brow and lip guides in the mirror.

  String get leftBrow;
  String get rightBrow;

  /// The title of both brow steps.
  String get browTitle;

  /// What to do between the three lines.
  String get browText;

  /// The main button after the left brow.
  String get toRightBrow;

  /// What a screen reader says for the mirror on a brow step.
  String browPicture({required bool left});

  /// The message once both brows are done.
  String get browsDone;

  /// Title of lip step [index], from 0.
  String lipTitle(int index);
  String lipText(int index);

  /// What a screen reader says for the mirror on lip step [index].
  String lipPicture(int index);

  /// The message once the lip line is done.
  String get lipsDone;

  /// "1 / 2" after the step's name, kept on one line.
  String stepOf(int step, int total);

  /// The same as a screen reader says it.
  String stepOfSpoken(int step, int total);

  String get nextStep;
  String get previousStep;
  String get finish;

  /// The user's product for the guide: "Kaş kalemin: Açık kahve" / "Your
  /// brow pencil: Light brown"; without a shade, "Kaş kalemin var" / "You
  /// have a brow pencil".
  String yourProduct(ProductCategory category, String? shade);

  /// "Kaş kalemin yok" / "No brow pencil yet".
  String noProduct(ProductCategory category);

  String get addToProducts;
}

class GuideStringsTr extends GuideStrings {
  const GuideStringsTr();

  @override
  String get topics => 'Rehberler';
  @override
  String get topicFace => 'Yüz';
  @override
  String get topicEye => 'Göz';
  @override
  String get topicBrow => 'Kaş';
  @override
  String get topicLips => 'Dudak';

  @override
  String yourFace(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Oval yüzün',
        FaceShape.longOval => 'Uzun oval yüzün',
        FaceShape.round => 'Yuvarlak yüzün',
        FaceShape.square => 'Kare yüzün',
        FaceShape.heart => 'Kalp biçimli yüzün',
        FaceShape.diamond => 'Elmas biçimli yüzün',
      };

  @override
  String get beforeAfter => 'Önce ve sonra';
  @override
  String get why => 'Neden böyle?';
  @override
  String get before => 'Önce';
  @override
  String get after => 'Sonra';

  @override
  String beforeAfterPicture(FaceShape shape) =>
      'Örnek yüz, ${_shape(shape)}: sol yarısı makyajsız, sağ yarısında '
      'kontür, allık ve aydınlatıcı';

  @override
  String get divider => 'Önce ve sonra çizgisi';
  @override
  String dividerValue(int percent) => 'Makyajlı taraf %$percent';

  @override
  String layerName(FaceLayer layer) => switch (layer) {
        FaceLayer.contour => 'Kontür',
        FaceLayer.blush => 'Allık',
        FaceLayer.highlight => 'Aydınlatıcı',
      };

  @override
  String layerEffect(FaceShape shape, FaceLayer layer) =>
      switch ((shape, layer)) {
        (FaceShape.oval, FaceLayer.contour) => 'Elmacığı ortaya çıkarır',
        (FaceShape.oval, FaceLayer.blush) => 'Yanağı canlandırır',
        (FaceShape.oval, FaceLayer.highlight) => 'Elmacığı parlatır',
        (FaceShape.longOval, FaceLayer.contour) => 'Yüzü kısa gösterir',
        (FaceShape.longOval, FaceLayer.blush) => 'Yanağı doldurur',
        (FaceShape.longOval, FaceLayer.highlight) => 'Elmacığı parlatır',
        (FaceShape.round, FaceLayer.contour) => 'Yüzü inceltir',
        (FaceShape.round, FaceLayer.blush) => 'Yanağı yukarı taşır',
        (FaceShape.round, FaceLayer.highlight) => 'Yüzü uzun gösterir',
        (FaceShape.square, FaceLayer.contour) => 'Köşeleri yumuşatır',
        (FaceShape.square, FaceLayer.blush) => 'Hatları yuvarlar',
        (FaceShape.square, FaceLayer.highlight) => 'Ortayı öne çıkarır',
        (FaceShape.heart, FaceLayer.contour) => 'Alnı daraltır',
        (FaceShape.heart, FaceLayer.blush) => 'Yüzü dengeler',
        (FaceShape.heart, FaceLayer.highlight) => 'Çeneyi doldurur',
        (FaceShape.diamond, FaceLayer.contour) => 'Elmacığı yumuşatır',
        (FaceShape.diamond, FaceLayer.blush) => 'Yüzü ortaya toplar',
        (FaceShape.diamond, FaceLayer.highlight) => 'Alnı ve çeneyi açar',
      };

  @override
  String get tryOnFace => 'Yüzümde dene';

  static const _measure = 'Makyajda ölçü, dengeli bir oval yüzdür.';

  @override
  String whyText(FaceShape shape) => switch (shape) {
        FaceShape.oval => '$_measure Senin yüzün bu ovale zaten oturuyor. '
            'Kontür yalnızca elmacığın altını belirginleştirir; allık '
            'canlılık, aydınlatıcı ışık verir.',
        FaceShape.longOval => '$_measure Uzun yüzde alın ve çene bu ovalden '
            'taşar; kontür oraları gölgeler. Yanaklar ovalden dar kalır; '
            'yatay allık ve ışık orayı doldurur.',
        FaceShape.round => '$_measure Yuvarlak yüzde yanaklar ve çene hattı '
            'bu ovalden taşar; kontür oraları gölgeler. Alın ve çene ucu '
            'ovale yetişmez; ortadaki ışık yüzü uzun gösterir, çapraz allık '
            'yanağı yukarı taşır.',
        FaceShape.square => '$_measure Kare yüzde alnın ve çenenin köşeleri '
            'bu ovalden taşar; kontür oraları yumuşatır. Yanağa yuvarlak '
            'sürülen allık ve ortadaki ışık hatları ovale yaklaştırır.',
        FaceShape.heart => '$_measure Kalp biçimli yüzde alın ve şakaklar bu '
            'ovalden taşar; kontür oraları gölgeler. Çene ovale yetişmez; '
            'çenedeki ışık orayı doldurur, yatay allık yüzü dengeler.',
        FaceShape.diamond => '$_measure Elmas biçimli yüzde elmacıklar bu '
            'ovalden taşar; kontür oraları yumuşatır. Alın ve çene ovale '
            'yetişmez; ışık oraları doldurur, ortaya yakın allık yüzü '
            'toplar.',
      };

  @override
  String get balancedOval => 'Dengeli oval';
  @override
  String get pastOval => 'Ovalin dışı: kontürle gölgele';
  @override
  String get shortOfOval => 'Ovale eksik: allıkla, ışıkla doldur';
  @override
  String get ovalIsYours => 'Dengeli oval: senin yüzün';

  @override
  String whyPicture(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'Senin yüzün, dengeli ovalin üstünde: ikisi '
            'neredeyse aynı',
        _ => 'Senin yüzün ve üstünde kesik çizgili dengeli oval: '
            '${_past(shape)} ovalin dışına taşıyor, ${_short(shape)} ovale '
            'yetişmiyor',
      };

  static String _past(FaceShape shape) => switch (shape) {
        FaceShape.longOval => 'alın ve çene',
        FaceShape.round => 'yanaklar ve çene hattı',
        FaceShape.square => 'alnın ve çenenin köşeleri',
        FaceShape.heart => 'alın ve şakaklar',
        FaceShape.diamond => 'elmacıklar',
        FaceShape.oval => '',
      };

  static String _short(FaceShape shape) => switch (shape) {
        FaceShape.longOval => 'yanaklar',
        FaceShape.round => 'alın ve çene ucu',
        FaceShape.square => 'çenenin ucu',
        FaceShape.heart => 'çene',
        FaceShape.diamond => 'alın ve çene',
        FaceShape.oval => '',
      };

  static String _shape(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'oval',
        FaceShape.longOval => 'uzun oval',
        FaceShape.round => 'yuvarlak',
        FaceShape.square => 'kare',
        FaceShape.heart => 'kalp biçimli',
        FaceShape.diamond => 'elmas biçimli',
      };

  @override
  String get gotIt => 'Anladım';

  @override
  String get leftBrow => 'Sol kaş';
  @override
  String get rightBrow => 'Sağ kaş';
  @override
  String get browTitle => 'Çizgilerin arasında kal';
  @override
  String get browText => '1’den 2’ye kısa, kıl gibi darbelerle çiz; 2’den '
      'sonra incelterek 3’te bitir.';
  @override
  String get toRightBrow => 'Sağ kaşa geç';

  @override
  String browPicture({required bool left}) =>
      'Örnek yüzde ${left ? 'sol' : 'sağ'} kaş için üç kılavuz çizgi: 1 kaşın '
      'başladığı, 2 kemerin yükseldiği, 3 kaşın bittiği yer';

  @override
  String get browsDone => 'Kaşların bitti.';

  @override
  String lipTitle(int index) => switch (index) {
        0 => 'Yayı çiz',
        1 => 'Köşelerden yaya',
        _ => 'Alt dudak',
      };

  @override
  String lipText(int index) => switch (index) {
        0 => 'Üst dudağın iki tepesini kısa bir V ile birleştir; çizgiyi '
            'dudağın kendi sınırında tut.',
        1 => 'Her köşeden yayın tepesine doğru kısa çizgilerle ilerle; '
            'çizgiyi tepede V’ye bağla.',
        _ => 'Alt dudağın ortasını kısa bir çizgiyle işaretle; köşelerden '
            'ortaya doğru çizip birleştir.',
      };

  @override
  String lipPicture(int index) => switch (index) {
        0 => 'Örnek yüzde dudak yayı ve iki tepesi işaretli',
        1 => 'Örnek yüzde üst dudağın köşelerden yaya uzanan çizgisi '
            'işaretli',
        _ => 'Örnek yüzde alt dudağın çizgisi ve ortası işaretli',
      };

  @override
  String get lipsDone => 'Dudak çizgin bitti.';

  @override
  String stepOf(int step, int total) => '$step$nbsp/$nbsp$total';
  @override
  String stepOfSpoken(int step, int total) => 'Adım $step / $total';

  @override
  String get nextStep => 'Sonraki adım';
  @override
  String get previousStep => 'Önceki adım';
  @override
  String get finish => 'Bitir';

  @override
  String yourProduct(ProductCategory category, String? shade) =>
      shade == null || shade.trim().isEmpty
          ? '${_your(category)} var'
          : '${_your(category)}: ${shade.trim()}';

  @override
  String noProduct(ProductCategory category) => '${_your(category)} yok';

  /// "Kaş kalemin": the category as the user's own.
  static String _your(ProductCategory category) => switch (category) {
        ProductCategory.moisturizer => 'Nemlendiricin',
        ProductCategory.foundation => 'Fondötenin',
        ProductCategory.concealer => 'Kapatıcın',
        ProductCategory.powder => 'Pudran',
        ProductCategory.bronzer => 'Bronzerin',
        ProductCategory.contour => 'Kontürün',
        ProductCategory.blush => 'Allığın',
        ProductCategory.highlighter => 'Aydınlatıcın',
        ProductCategory.eyeshadow => 'Farın',
        ProductCategory.eyeliner => 'Eyelinerın',
        ProductCategory.mascara => 'Maskaran',
        ProductCategory.browPencil => 'Kaş kalemin',
        ProductCategory.lipBalm => 'Dudak balmın',
        ProductCategory.lipstick => 'Rujun',
        ProductCategory.lipLiner => 'Dudak kalemin',
      };

  @override
  String get addToProducts => 'Ürünlerime ekle';
}

class GuideStringsEn extends GuideStrings {
  const GuideStringsEn();

  @override
  String get topics => 'Guides';
  @override
  String get topicFace => 'Face';
  @override
  String get topicEye => 'Eyes';
  @override
  String get topicBrow => 'Brows';
  @override
  String get topicLips => 'Lips';

  @override
  String yourFace(FaceShape shape) => 'Your ${_shape(shape)} face';

  @override
  String get beforeAfter => 'Before and after';
  @override
  String get why => 'Why it works';
  @override
  String get before => 'Before';
  @override
  String get after => 'After';

  @override
  String beforeAfterPicture(FaceShape shape) =>
      'Sample face, ${_shape(shape)}: the left half bare, the right half with '
      'contour, blush and highlighter';

  @override
  String get divider => 'Before and after line';
  @override
  String dividerValue(int percent) => 'Made-up side $percent%';

  @override
  String layerName(FaceLayer layer) => switch (layer) {
        FaceLayer.contour => 'Contour',
        FaceLayer.blush => 'Blush',
        FaceLayer.highlight => 'Highlighter',
      };

  @override
  String layerEffect(FaceShape shape, FaceLayer layer) =>
      switch ((shape, layer)) {
        (FaceShape.oval, FaceLayer.contour) => 'Defines the cheekbones',
        (FaceShape.oval, FaceLayer.blush) => 'Brings the cheeks to life',
        (FaceShape.oval, FaceLayer.highlight) => 'Lights up the cheekbones',
        (FaceShape.longOval, FaceLayer.contour) =>
          'Makes the face look shorter',
        (FaceShape.longOval, FaceLayer.blush) => 'Fills out the cheeks',
        (FaceShape.longOval, FaceLayer.highlight) => 'Lights up the cheekbones',
        (FaceShape.round, FaceLayer.contour) => 'Slims the face',
        (FaceShape.round, FaceLayer.blush) => 'Lifts the cheeks',
        (FaceShape.round, FaceLayer.highlight) => 'Makes the face look longer',
        (FaceShape.square, FaceLayer.contour) => 'Softens the corners',
        (FaceShape.square, FaceLayer.blush) => 'Rounds out the lines',
        (FaceShape.square, FaceLayer.highlight) => 'Brings the middle forward',
        (FaceShape.heart, FaceLayer.contour) => 'Narrows the forehead',
        (FaceShape.heart, FaceLayer.blush) => 'Balances the face',
        (FaceShape.heart, FaceLayer.highlight) => 'Fills out the chin',
        (FaceShape.diamond, FaceLayer.contour) => 'Softens the cheekbones',
        (FaceShape.diamond, FaceLayer.blush) => 'Draws the face inward',
        (FaceShape.diamond, FaceLayer.highlight) =>
          'Widens the forehead and chin',
      };

  @override
  String get tryOnFace => 'Try it on my face';

  static const _measure = 'In makeup, the measure is a balanced oval face.';

  @override
  String whyText(FaceShape shape) => switch (shape) {
        FaceShape.oval => '$_measure Your face already sits on that oval. '
            'Contour only defines the hollow under the cheekbones; blush '
            'brings life and highlighter brings light.',
        FaceShape.longOval => '$_measure On a long face the forehead and '
            'chin run past the oval; contour shades them. The cheeks fall '
            'short of it; blush and light across them fill them out.',
        FaceShape.round => '$_measure On a round face the cheeks and jaw run '
            'past the oval; contour shades them. The forehead and the tip of '
            'the chin fall short of it; light down the middle makes the face '
            'look longer, and blush slanting up lifts the cheeks.',
        FaceShape.square => '$_measure On a square face the corners of the '
            'forehead and jaw run past the oval; contour softens them. Blush '
            'blended round on the cheeks and light in the middle bring the '
            'lines closer to the oval.',
        FaceShape.heart => '$_measure On a heart-shaped face the forehead '
            'and temples run past the oval; contour shades them. The chin '
            'falls short of it; light on the chin fills it out, and blush '
            'across the cheeks balances the face.',
        FaceShape.diamond => '$_measure On a diamond-shaped face the '
            'cheekbones run past the oval; contour softens them. The '
            'forehead and chin fall short of it; light fills them out, and '
            'blush near the middle draws the face inward.',
      };

  @override
  String get balancedOval => 'Balanced oval';
  @override
  String get pastOval => 'Past the oval: shade with contour';
  @override
  String get shortOfOval => 'Short of the oval: fill with blush and light';
  @override
  String get ovalIsYours => 'Balanced oval: your face';

  @override
  String whyPicture(FaceShape shape) => switch (shape) {
        FaceShape.oval =>
          'Your face over the balanced oval: the two are nearly the same',
        _ => 'Your face with the balanced oval dashed over it: '
            '${_past(shape)} run past the oval, ${_short(shape)} '
            '${_shortVerb(shape)} short of it',
      };

  static String _past(FaceShape shape) => switch (shape) {
        FaceShape.longOval => 'the forehead and chin',
        FaceShape.round => 'the cheeks and jaw',
        FaceShape.square => 'the corners of the forehead and jaw',
        FaceShape.heart => 'the forehead and temples',
        FaceShape.diamond => 'the cheekbones',
        FaceShape.oval => '',
      };

  static String _short(FaceShape shape) => switch (shape) {
        FaceShape.longOval => 'the cheeks',
        FaceShape.round => 'the forehead and the tip of the chin',
        FaceShape.square => 'the tip of the chin',
        FaceShape.heart => 'the chin',
        FaceShape.diamond => 'the forehead and chin',
        FaceShape.oval => '',
      };

  static String _shortVerb(FaceShape shape) => switch (shape) {
        FaceShape.square || FaceShape.heart => 'falls',
        _ => 'fall',
      };

  static String _shape(FaceShape shape) => switch (shape) {
        FaceShape.oval => 'oval',
        FaceShape.longOval => 'long oval',
        FaceShape.round => 'round',
        FaceShape.square => 'square',
        FaceShape.heart => 'heart-shaped',
        FaceShape.diamond => 'diamond-shaped',
      };

  @override
  String get gotIt => 'Got it';

  @override
  String get leftBrow => 'Left brow';
  @override
  String get rightBrow => 'Right brow';
  @override
  String get browTitle => 'Stay between the lines';
  @override
  String get browText => 'Draw short, hair-like strokes from 1 to 2; after 2, '
      'taper off and end at 3.';
  @override
  String get toRightBrow => 'On to the right brow';

  @override
  String browPicture({required bool left}) =>
      'Three guide lines on the sample face for the ${left ? 'left' : 'right'} '
      'brow: 1 where it starts, 2 where it arches, 3 where it ends';

  @override
  String get browsDone => 'Your brows are done.';

  @override
  String lipTitle(int index) => switch (index) {
        0 => 'Draw the bow',
        1 => 'Corners to the bow',
        _ => 'Lower lip',
      };

  @override
  String lipText(int index) => switch (index) {
        0 => 'Join the two peaks of your upper lip with a short V; keep the '
            'line on your lip’s own edge.',
        1 => 'Work in short strokes from each corner up to the peak, then '
            'join the line to the V.',
        _ => 'Mark the middle of your lower lip with a short line, then draw '
            'in from each corner to meet it.',
      };

  @override
  String lipPicture(int index) => switch (index) {
        0 => 'The sample face with the bow of the lips and its two peaks '
            'marked',
        1 => 'The sample face with the upper lip’s line from the corners to '
            'the bow marked',
        _ => 'The sample face with the lower lip’s line and its middle marked',
      };

  @override
  String get lipsDone => 'Your lip line is done.';

  @override
  String stepOf(int step, int total) => '$step$nbsp/$nbsp$total';
  @override
  String stepOfSpoken(int step, int total) => 'Step $step of $total';

  @override
  String get nextStep => 'Next step';
  @override
  String get previousStep => 'Previous step';
  @override
  String get finish => 'Finish';

  @override
  String yourProduct(ProductCategory category, String? shade) =>
      shade == null || shade.trim().isEmpty
          ? 'You have a ${_name(category)}'
          : 'Your ${_name(category)}: ${shade.trim()}';

  @override
  String noProduct(ProductCategory category) => 'No ${_name(category)} yet';

  static String _name(ProductCategory category) => switch (category) {
        ProductCategory.moisturizer => 'moisturizer',
        ProductCategory.foundation => 'foundation',
        ProductCategory.concealer => 'concealer',
        ProductCategory.powder => 'powder',
        ProductCategory.bronzer => 'bronzer',
        ProductCategory.contour => 'contour',
        ProductCategory.blush => 'blush',
        ProductCategory.highlighter => 'highlighter',
        ProductCategory.eyeshadow => 'eyeshadow',
        ProductCategory.eyeliner => 'eyeliner',
        ProductCategory.mascara => 'mascara',
        ProductCategory.browPencil => 'brow pencil',
        ProductCategory.lipBalm => 'lip balm',
        ProductCategory.lipstick => 'lipstick',
        ProductCategory.lipLiner => 'lip liner',
      };

  @override
  String get addToProducts => 'Add to my products';
}
