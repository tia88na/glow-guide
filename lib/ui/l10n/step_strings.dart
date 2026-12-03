import 'glow_strings.dart';

/// Text of the step screen and the step list.
///
/// A step's own words (its title, instruction, tip and zone label) are look
/// content: the screen shows them as the look gives them.
abstract class StepStrings {
  const StepStrings();

  // The header.

  /// Tooltip of the cross that leaves the step screen.
  String get exit;

  /// Tooltip of the button that opens the list of steps.
  String get allSteps;

  // The header as a screen reader says it, a sentence each.

  /// "Clean Girl, 8 adımdan 3. adım." / "Clean Girl, step 3 of 8."
  String positionSpoken(String look, int number, int total);

  /// The finished steps, by number; [numbers] is not empty:
  /// "1. ve 2. adım bitti." / "Steps 1 and 2 are done."
  String stepsDoneSpoken(List<int> numbers);

  /// The steps the user has no product for, by number; [numbers] is not
  /// empty: "5. adımın ürünü yok, atlanacak." / "No product for step 5, so
  /// it’ll be skipped."
  String stepsSkippedSpoken(List<int> numbers);

  // The mirror.

  /// Where the step goes, said after what the mirror shows ("Örnek yüz"):
  /// "Sürülecek yer: Şakaklar" / "Where to apply: Temples".
  String whereToApply(String zones);

  /// The chip under the drawn face.
  String get mannequin;

  /// The step's time before the user starts, as a screen reader says it:
  /// "Bu adım yaklaşık 1,5 dakika sürer" / "This step takes about 1.5
  /// minutes".
  String takesAbout(String duration);

  /// The step's time has run out.
  String get timeUp;

  /// After the countdown, in a lighter weight: "1:15 kaldı" / "1:15 left".
  String get timeLeft;

  /// The countdown as a screen reader says it: "1 dakika 15 saniye kaldı" /
  /// "1 minute 15 seconds left".
  String timeLeftSpoken(int seconds);

  /// The note on the drawn face the mirror shows in place of the camera.
  String get cameraNote;

  /// What a screen reader says for that face, before [whereToApply].
  String get cameraNoteSpoken;

  // The step's chips.

  /// "Bölge: Şakaklar" / "Area: Temples".
  String zoneSpoken(String zones);

  /// "Ürün: Bronzer, Soğuk ton." / "Product: Bronzer, Cool tone.", said
  /// before [ownedSpoken].
  String productSpoken(String product);

  /// The user has the step's product.
  String get owned;

  /// [owned] as a sentence a screen reader says.
  String get ownedSpoken;

  // The buttons along the bottom.

  /// The middle button, to apply the step on the user's own face.
  String get startOnFace;

  /// The middle button after a pause.
  String get resume;

  /// The middle button while the user applies the step.
  String get pause;

  // Under the round buttons.

  String get previous;
  String get next;

  /// Under the round button on the last step, which finishes the look.
  String get finish;

  /// "Önceki adım: Concealer" / "Previous step: Concealer"; on the first
  /// step, without a [title], "Önceki adım" / "Previous step".
  String previousStep(String? title);

  /// "Sonraki adım: Allık" / "Next step: Blush".
  String nextStep(String title);

  /// What a screen reader says for [finish].
  String get finishLook;

  // The user has a product for none of the look's steps.

  String get noProductsTitle;

  /// "Clean Girl adımlarının ürünlerinden hiçbiri sende yok." / "You don’t
  /// have any of the products for Clean Girl."
  String noProducts(String look);

  /// The sentence after [noProducts].
  String get noProductsHint;

  // The list of steps.

  String get listTitle;

  // A row of the list, also on the look page.

  /// What a screen reader says first for a row: "3. adım" / "Step 3".
  String stepNumber(int number);

  // Where the step stands, as a screen reader says it at the row's end.

  String get rowDone;
  String get rowNext;
  String get rowCurrent;

  /// "ürünün yok, atlanacak" / "no product, will be skipped".
  String get rowNoProduct;

  // The tags after the step's title.

  String get tagNext;
  String get tagCurrent;
  String get tagNoProduct;
}

class StepStringsTr extends StepStrings {
  const StepStringsTr();

  /// The words every screen shares: units and lists.
  static const _shared = GlowStringsTr();

  @override
  String get exit => 'Adımlardan çık';
  @override
  String get allSteps => 'Tüm adımlar';
  @override
  String positionSpoken(String look, int number, int total) =>
      '$look, $total adımdan $number. adım.';
  @override
  String stepsDoneSpoken(List<int> numbers) =>
      '${_ordinals(numbers)} adım bitti.';
  @override
  String stepsSkippedSpoken(List<int> numbers) =>
      '${_ordinals(numbers)} '
      '${numbers.length == 1 ? 'adımın' : 'adımların'} ürünü yok, atlanacak.';
  @override
  String whereToApply(String zones) => 'Sürülecek yer: $zones';
  @override
  String get mannequin => 'Manken';
  @override
  String takesAbout(String duration) => 'Bu adım yaklaşık $duration sürer';
  @override
  String get timeUp => 'Süre doldu';
  @override
  String get timeLeft => 'kaldı';
  @override
  String timeLeftSpoken(int seconds) =>
      '${_spokenTime(_shared, seconds)} kaldı';
  @override
  String get cameraNote => 'Kamera yerine örnek';
  @override
  String get cameraNoteSpoken => 'Kamera yerine örnek görüntü';
  @override
  String zoneSpoken(String zones) => 'Bölge: $zones';
  @override
  String productSpoken(String product) => 'Ürün: $product.';
  @override
  String get owned => 'Sende var';
  @override
  String get ownedSpoken => 'Sende var.';
  @override
  String get startOnFace => 'Yüzümde başla';
  @override
  String get resume => 'Devam et';
  @override
  String get pause => 'Duraklat';
  @override
  String get previous => 'Önceki';
  @override
  String get next => 'Sonraki';
  @override
  String get finish => 'Bitir';
  @override
  String previousStep(String? title) =>
      title == null ? 'Önceki adım' : 'Önceki adım: $title';
  @override
  String nextStep(String title) => 'Sonraki adım: $title';
  @override
  String get finishLook => 'Görünümü bitir';
  @override
  String get noProductsTitle => 'Bu görünüm için ürünün yok';
  @override
  String noProducts(String look) =>
      '$look adımlarının ürünlerinden hiçbiri sende yok.';
  @override
  String get noProductsHint => 'Ürün ekledikçe adımlar açılır.';
  @override
  String get listTitle => 'Adımlar';
  @override
  String stepNumber(int number) => '$number. adım';
  @override
  String get rowDone => 'bitti';
  @override
  String get rowNext => 'sıradaki';
  @override
  String get rowCurrent => 'şu an açık';
  @override
  String get rowNoProduct => 'ürünün yok, atlanacak';
  @override
  String get tagNext => 'Sıradaki';
  @override
  String get tagCurrent => 'Şu an';
  @override
  String get tagNoProduct => 'Ürünün yok';

  /// "1.", "1. ve 2.", "1., 2. ve 4."
  static String _ordinals(List<int> numbers) =>
      _shared.andList([for (final number in numbers) '$number.']);
}

class StepStringsEn extends StepStrings {
  const StepStringsEn();

  /// The words every screen shares: units and lists.
  static const _shared = GlowStringsEn();

  @override
  String get exit => 'Exit steps';
  @override
  String get allSteps => 'All steps';
  @override
  String positionSpoken(String look, int number, int total) =>
      '$look, step $number of $total.';
  @override
  String stepsDoneSpoken(List<int> numbers) => numbers.length == 1
      ? 'Step ${numbers.single} is done.'
      : 'Steps ${_numbers(numbers)} are done.';
  @override
  String stepsSkippedSpoken(List<int> numbers) => numbers.length == 1
      ? 'No product for step ${numbers.single}, so it’ll be skipped.'
      : 'No products for steps ${_numbers(numbers)}, so they’ll be skipped.';
  @override
  String whereToApply(String zones) => 'Where to apply: $zones';
  @override
  String get mannequin => 'Mannequin';
  @override
  String takesAbout(String duration) => 'This step takes about $duration';
  @override
  String get timeUp => 'Time’s up';
  @override
  String get timeLeft => 'left';
  @override
  String timeLeftSpoken(int seconds) =>
      '${_spokenTime(_shared, seconds)} left';
  @override
  String get cameraNote => 'Camera stand-in';
  @override
  String get cameraNoteSpoken => 'Sample image in place of the camera';
  @override
  String zoneSpoken(String zones) => 'Area: $zones';
  @override
  String productSpoken(String product) => 'Product: $product.';
  @override
  String get owned => 'You have it';
  @override
  String get ownedSpoken => 'You have it.';
  @override
  String get startOnFace => 'Start applying';
  @override
  String get resume => 'Continue';
  @override
  String get pause => 'Pause';
  @override
  String get previous => 'Previous';
  @override
  String get next => 'Next';
  @override
  String get finish => 'Finish';
  @override
  String previousStep(String? title) =>
      title == null ? 'Previous step' : 'Previous step: $title';
  @override
  String nextStep(String title) => 'Next step: $title';
  @override
  String get finishLook => 'Finish the look';
  @override
  String get noProductsTitle => 'You have no products for this look';
  @override
  String noProducts(String look) =>
      'You don’t have any of the products for $look.';
  @override
  String get noProductsHint => 'Steps open up as you add products.';
  @override
  String get listTitle => 'Steps';
  @override
  String stepNumber(int number) => 'Step $number';
  @override
  String get rowDone => 'done';
  @override
  String get rowNext => 'next';
  @override
  String get rowCurrent => 'currently open';
  @override
  String get rowNoProduct => 'no product, will be skipped';
  @override
  String get tagNext => 'Next';
  @override
  String get tagCurrent => 'Now';
  @override
  String get tagNoProduct => 'No product';

  /// "1", "1 and 2", "1, 2, and 4".
  static String _numbers(List<int> numbers) =>
      _shared.andList([for (final number in numbers) '$number']);
}

/// [seconds] as a screen reader says a time, in [s]'s words: "45 saniye",
/// "1 dakika", "1 dakika 15 saniye".
String _spokenTime(GlowStrings s, int seconds) {
  final minutes = seconds ~/ 60;
  final rest = seconds % 60;
  if (minutes == 0) return s.secondsSpoken(rest);
  return rest == 0
      ? s.minutesSpoken(minutes)
      : '${s.minutesSpoken(minutes)} ${s.secondsSpoken(rest)}';
}
