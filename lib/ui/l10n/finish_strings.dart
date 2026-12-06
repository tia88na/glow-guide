/// Text of the page that closes a look.
abstract class FinishStrings {
  const FinishStrings();

  /// Tooltip of the cross.
  String get close;

  /// Over the look's name once the user did it on their face.
  String get doneToday;

  /// Over the look's name once the user watched it on the mannequin.
  String get watched;

  /// Under the look's name after a look done on the face; [minutes] and
  /// [steps] come written out: "Yüzünde · 11 dk · 7 adım" / "On your face ·
  /// 11 min · 7 steps".
  String onFaceMeta(String minutes, String steps);

  /// Under the look's name after watching it: "8 adım · yaklaşık 9 dk" /
  /// "8 steps · about 9 min". [minutes] is null for a look without
  /// estimates.
  String watchedMeta(String steps, String? minutes);

  /// What a screen reader says before the steps, after a look done on the
  /// face.
  String get stepsDone;

  /// The same after watching it.
  String get stepsWatched;

  /// Under a step the user had no product for, after a look done on the
  /// face.
  String get skipped;

  /// The same after watching: the step is skipped when the user does it.
  String get willSkip;

  /// Under a step the user had the product for but went past, say by
  /// picking a later step from the list of steps, after a look done on the
  /// face.
  String get notDone;

  /// The same after watching the look on the mannequin.
  String get notWatched;

  /// The button on such a row.
  String get add;

  /// What a screen reader says for it: "Aydınlatıcı ekle" / "Add
  /// highlighter".
  String addSpoken(String category);

  /// After a done step's title, for a screen reader.
  String get doneSpoken;

  String get home;

  /// Starts the look again from the first step.
  String get again;
}

class FinishStringsTr extends FinishStrings {
  const FinishStringsTr();

  @override
  String get close => 'Kapat';
  @override
  String get doneToday => 'Bitti · bugün';
  @override
  String get watched => 'Mankende izledin';
  @override
  String onFaceMeta(String minutes, String steps) =>
      'Yüzünde · $minutes · $steps';
  @override
  String watchedMeta(String steps, String? minutes) =>
      minutes == null ? steps : '$steps · yaklaşık $minutes';
  @override
  String get stepsDone => 'Yaptığın adımlar';
  @override
  String get stepsWatched => 'İzlediğin adımlar';
  @override
  String get skipped => 'Ürünün yok, atlandı';
  @override
  String get willSkip => 'Ürünün yok, atlanır';
  @override
  String get notDone => 'Yapılmadı';
  @override
  String get notWatched => 'İzlenmedi';
  @override
  String get add => 'Ekle';
  @override
  String addSpoken(String category) => '$category ekle';
  @override
  String get doneSpoken => 'Yapıldı';
  @override
  String get home => 'Ana sayfaya dön';
  @override
  String get again => 'Baştan yap';
}

class FinishStringsEn extends FinishStrings {
  const FinishStringsEn();

  @override
  String get close => 'Close';
  @override
  String get doneToday => 'Done · today';
  @override
  String get watched => 'Watched on the mannequin';
  @override
  String onFaceMeta(String minutes, String steps) =>
      'On your face · $minutes · $steps';
  @override
  String watchedMeta(String steps, String? minutes) =>
      minutes == null ? steps : '$steps · about $minutes';
  @override
  String get stepsDone => 'Steps you did';
  @override
  String get stepsWatched => 'Steps you watched';
  @override
  String get skipped => 'No product, skipped';
  @override
  String get willSkip => 'No product, will be skipped';
  @override
  String get notDone => 'Not done';
  @override
  String get notWatched => 'Not watched';
  @override
  String get add => 'Add';
  @override
  String addSpoken(String category) => 'Add ${category.toLowerCase()}';
  @override
  String get doneSpoken => 'Done';
  @override
  String get home => 'Back to home';
  @override
  String get again => 'Do it again';
}
