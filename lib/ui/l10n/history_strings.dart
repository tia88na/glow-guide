import 'glow_strings.dart' show nbsp;

/// Text of the history: what the user did, week by week and look by look.
abstract class HistoryStrings {
  const HistoryStrings();

  /// The page's title, and the button to it on the home screen.
  String get title;

  // The rhythm card.

  /// Its heading: "Bu hafta 3 kez", "Bu hafta henüz yok".
  String thisWeek(int times);

  /// Under it, while the user did a look in each of two or more weeks in a
  /// row: "İki haftadır her hafta makyaj yaptın."
  String weeksInARow(int weeks);

  /// Under it otherwise: "Son dört haftada 2 kez makyaj yaptın."
  String lastFourWeeks(int times);

  /// The card's days, as a screen reader says them: on how many days of
  /// each week the user did a look, [daysPerWeek] this week first.
  String rhythmSpoken(List<int> daysPerWeek);

  /// The days' initials, Monday first.
  List<String> get weekdayInitials;

  /// "27 Kas".
  String shortDate(DateTime date);

  /// "27 Kasım".
  String longDate(DateTime date);

  String get today;

  /// The time of day, under a time on the chart done the same day as the
  /// one before it: "21:40"; "9:40 PM" in English on a phone set to twelve
  /// hours, when [use24] is false.
  String clock(DateTime time, {required bool use24});

  /// [day] with [clock], as a screen reader says them: "Bugün saat 21:40".
  String dayAtClock(String day, String clock);

  // The list of looks.

  String get looksTitle;

  /// Beside it: "52 dk toplam".
  String totalMinutes(int minutes);
  String totalMinutesSpoken(int minutes);

  /// "3 kez".
  String times(int count);

  /// The first time a look took and the last: "14 → 9 dk".
  String firstToLast(int first, int last);
  String firstToLastSpoken(int first, int last);

  /// How much shorter the last time was than the first, in minutes, or
  /// longer when [minutes] is above zero: "5 dk kısaldı".
  String change(int minutes);
  String changeSpoken(int minutes);

  /// After the time of a look done in full: "tamamı".
  String get allSteps;

  /// A look the user stopped halfway.
  String get stoppedHalfway;

  String get continueLook;

  /// A look the user has not done yet.
  String get notTried;

  // A look's page.

  /// "3 kez yaptın".
  String doneTimes(int count);

  /// Instead, when the user never finished it.
  String get notFinished;

  /// Under it: when the first time was, and where the user did it:
  /// "İlki 27 Kasım · hep yüzünde". [count] is how many times the user
  /// did it, [onFace] how many of them on their face.
  String firstLine(String date, {required int count, required int onFace});

  /// The chart's title.
  String get time;

  /// The chart's line for the time the look takes: "önerilen 9 dk".
  String suggested(String minutes);

  /// The chart as a screen reader says it: each time's date and minutes,
  /// then the suggested time.
  String chartSpoken(List<(String, int)> points, int? suggested);

  /// The steps card's title.
  String get stepsThisTime;

  /// A step skipped for want of a product.
  String get skipped;
  String get skippedSpoken;

  /// A step the user did not do: one after where they stopped, or one
  /// they went past though they had its product.
  String get notDone;

  /// "Sıradaki hedef: 8/8".
  String nextGoal(int steps);
  String nextGoalSpoken(int steps);

  /// "Aydınlatıcı eklersen hiçbir adım atlanmaz."
  String goalText(List<String> categories);

  String get add;
  String get again;

  /// The page with nothing done yet.
  String get empty;
}

class HistoryStringsTr extends HistoryStrings {
  const HistoryStringsTr();

  static const _months = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  static const _monthsShort = [
    'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', //
    'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
  ];
  static const _numbers = {
    2: 'İki', 3: 'Üç', 4: 'Dört', 5: 'Beş', 6: 'Altı', //
    7: 'Yedi', 8: 'Sekiz', 9: 'Dokuz', 10: 'On',
  };

  @override
  String get title => 'Yaptıklarım';

  @override
  String thisWeek(int times) =>
      times == 0 ? 'Bu hafta henüz yok' : 'Bu hafta $times kez';
  @override
  String weeksInARow(int weeks) =>
      '${_numbers[weeks] ?? '$weeks'} haftadır her hafta makyaj yaptın.';
  @override
  String lastFourWeeks(int times) => times == 0
      ? 'Son dört haftada makyaj yapmadın.'
      : 'Son dört haftada $times kez makyaj yaptın.';
  @override
  String rhythmSpoken(List<int> daysPerWeek) {
    final weeks = [
      for (final (index, days) in daysPerWeek.indexed)
        '${switch (index) {
          0 => 'bu hafta',
          1 => 'geçen hafta',
          _ => '$index hafta önce',
        }} ${days == 0 ? 'hiç' : '$days gün'}',
    ];
    return 'Makyaj yaptığın günler: ${weeks.join(', ')}.';
  }

  @override
  List<String> get weekdayInitials => const ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];
  @override
  String shortDate(DateTime date) =>
      '${date.day}$nbsp${_monthsShort[date.month - 1]}';
  @override
  String longDate(DateTime date) => '${date.day} ${_months[date.month - 1]}';
  @override
  String get today => 'Bugün';
  @override
  String clock(DateTime time, {required bool use24}) =>
      '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';
  @override
  String dayAtClock(String day, String clock) => '$day saat $clock';

  @override
  String get looksTitle => 'Görünümlerin';
  @override
  String totalMinutes(int minutes) => '$minutes${nbsp}dk toplam';
  @override
  String totalMinutesSpoken(int minutes) => 'Toplam $minutes dakika';
  @override
  String times(int count) => '$count kez';
  @override
  String firstToLast(int first, int last) => '$first → $last${nbsp}dk';
  @override
  String firstToLastSpoken(int first, int last) =>
      '$first dakikadan $last dakikaya';
  @override
  String change(int minutes) => minutes == 0
      ? 'Aynı sürede'
      : minutes < 0
          ? '${-minutes}${nbsp}dk kısaldı'
          : '$minutes${nbsp}dk uzadı';
  @override
  String changeSpoken(int minutes) => minutes == 0
      ? 'Aynı sürede'
      : minutes < 0
          ? '${-minutes} dakika kısaldı'
          : '$minutes dakika uzadı';
  @override
  String get allSteps => 'tamamı';
  @override
  String get stoppedHalfway => 'Yarıda kaldı';
  @override
  String get continueLook => 'Devam et';
  @override
  String get notTried => 'Henüz denemedin';

  @override
  String doneTimes(int count) => '$count kez yaptın';
  @override
  String get notFinished => 'Henüz bitirmedin';
  @override
  String firstLine(String date, {required int count, required int onFace}) {
    final where = onFace == count
        ? (count == 1 ? 'yüzünde' : 'hep yüzünde')
        : onFace == 0
            ? (count == 1 ? 'mankende' : 'hep mankende')
            : '$onFace kez yüzünde';
    return count == 1 ? '$date · $where' : 'İlki $date · $where';
  }

  @override
  String get time => 'Süre';
  @override
  String suggested(String minutes) => 'önerilen $minutes';
  @override
  String chartSpoken(List<(String, int)> points, int? suggested) => [
        'Süre: ${[
          for (final (date, minutes) in points) '$date, $minutes dakika',
        ].join('; ')}',
        if (suggested != null) 'önerilen $suggested dakika',
      ].join('; ');

  @override
  String get stepsThisTime => 'Bu seferki adımlar';
  @override
  String get skipped => 'atlandı · ürünün yok';
  @override
  String get skippedSpoken => 'atlandı, ürünün yoktu';
  @override
  String get notDone => 'yapılmadı';

  @override
  String nextGoal(int steps) => 'Sıradaki hedef: $steps/$steps';
  @override
  String nextGoalSpoken(int steps) => 'Sıradaki hedef: $steps adımın tamamı';
  @override
  String goalText(List<String> categories) =>
      '${_list(categories)} eklersen hiçbir adım atlanmaz.';

  /// "Dudak kalemi ve ruj": the names after the first start lower case,
  /// the dotted and dotless I keeping their dots.
  static String _list(List<String> names) {
    final words = [
      for (final (index, name) in names.indexed)
        index == 0 ? name : _lowerFirst(name),
    ];
    if (words.length < 2) return words.join();
    return '${words.sublist(0, words.length - 1).join(', ')} ve ${words.last}';
  }

  static String _lowerFirst(String text) {
    if (text.isEmpty) return text;
    final first = switch (text[0]) {
      'I' => 'ı',
      'İ' => 'i',
      final letter => letter.toLowerCase(),
    };
    return '$first${text.substring(1)}';
  }

  @override
  String get add => 'Ekle';
  @override
  String get again => 'Yine yap';

  @override
  String get empty => 'Henüz bir görünüm yapmadın. Bir görünümü '
      'bitirdiğinde burada görürsün: ne zaman yaptığını, ne kadar '
      'sürdüğünü.';
}

class HistoryStringsEn extends HistoryStrings {
  const HistoryStringsEn();

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _monthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _numbers = {
    2: 'two', 3: 'three', 4: 'four', 5: 'five', 6: 'six', //
    7: 'seven', 8: 'eight', 9: 'nine', 10: 'ten',
  };

  @override
  String get title => 'History';

  @override
  String thisWeek(int times) => switch (times) {
        0 => 'None yet this week',
        1 => 'Once this week',
        2 => 'Twice this week',
        _ => '$times times this week',
      };
  @override
  String weeksInARow(int weeks) =>
      'You’ve done your makeup every week for '
      '${_numbers[weeks] ?? '$weeks'} weeks.';
  @override
  String lastFourWeeks(int times) => times == 0
      ? 'No makeup in the last four weeks.'
      : 'You did your makeup ${this.times(times)} in the last four weeks.';
  @override
  String rhythmSpoken(List<int> daysPerWeek) {
    final weeks = [
      for (final (index, days) in daysPerWeek.indexed)
        '${switch (index) {
          0 => 'this week',
          1 => 'last week',
          _ => '$index weeks ago',
        }} ${switch (days) {
          0 => 'none',
          1 => '1 day',
          _ => '$days days',
        }}',
    ];
    return 'Days you did your makeup: ${weeks.join(', ')}.';
  }

  @override
  List<String> get weekdayInitials => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  @override
  String shortDate(DateTime date) =>
      '${_monthsShort[date.month - 1]}$nbsp${date.day}';
  @override
  String longDate(DateTime date) => '${_months[date.month - 1]} ${date.day}';
  @override
  String get today => 'Today';
  @override
  String clock(DateTime time, {required bool use24}) {
    final minutes = _twoDigits(time.minute);
    if (use24) return '${_twoDigits(time.hour)}:$minutes';
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '$hour:$minutes$nbsp${time.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  String dayAtClock(String day, String clock) => '$day at $clock';

  @override
  String get looksTitle => 'Your looks';
  @override
  String totalMinutes(int minutes) => '$minutes${nbsp}min in all';
  @override
  String totalMinutesSpoken(int minutes) =>
      minutes == 1 ? '1 minute in all' : '$minutes minutes in all';
  @override
  String times(int count) => switch (count) {
        1 => 'once',
        2 => 'twice',
        _ => '$count times',
      };
  @override
  String firstToLast(int first, int last) => '$first → $last${nbsp}min';
  @override
  String firstToLastSpoken(int first, int last) =>
      'from $first to $last ${last == 1 ? 'minute' : 'minutes'}';
  @override
  String change(int minutes) => minutes == 0
      ? 'Same time'
      : minutes < 0
          ? '${-minutes}${nbsp}min shorter'
          : '$minutes${nbsp}min longer';
  @override
  String changeSpoken(int minutes) => switch (minutes) {
        0 => 'Same time',
        -1 => '1 minute shorter',
        1 => '1 minute longer',
        < 0 => '${-minutes} minutes shorter',
        _ => '$minutes minutes longer',
      };
  @override
  String get allSteps => 'every step';
  @override
  String get stoppedHalfway => 'Left halfway';
  @override
  String get continueLook => 'Continue';
  @override
  String get notTried => 'Not tried yet';

  @override
  String doneTimes(int count) => 'You did it ${times(count)}';
  @override
  String get notFinished => 'Not finished yet';
  @override
  String firstLine(String date, {required int count, required int onFace}) {
    final where = onFace == count
        ? (count == 1 ? 'on your face' : 'always on your face')
        : onFace == 0
            ? (count == 1 ? 'on the mannequin' : 'always on the mannequin')
            : '${times(onFace)} on your face';
    return count == 1 ? '$date · $where' : 'First on $date · $where';
  }

  @override
  String get time => 'Time';
  @override
  String suggested(String minutes) => 'suggested $minutes';
  @override
  String chartSpoken(List<(String, int)> points, int? suggested) => [
        'Time: ${[
          for (final (date, minutes) in points)
            '$date, ${minutes == 1 ? '1 minute' : '$minutes minutes'}',
        ].join('; ')}',
        if (suggested != null) 'suggested $suggested minutes',
      ].join('; ');

  @override
  String get stepsThisTime => 'Steps this time';
  @override
  String get skipped => 'skipped · no product';
  @override
  String get skippedSpoken => 'skipped, no product';
  @override
  String get notDone => 'not done';

  @override
  String nextGoal(int steps) => 'Next goal: $steps/$steps';
  @override
  String nextGoalSpoken(int steps) => 'Next goal: all $steps steps';
  @override
  String goalText(List<String> categories) => categories.length < 2
      ? 'Add ${_list(categories)} and no step is skipped.'
      : 'Add ${_list(categories)}, and no step is skipped.';

  /// "lip liner and lipstick".
  static String _list(List<String> names) {
    final words = [for (final name in names) name.toLowerCase()];
    if (words.length < 2) return words.join();
    return '${words.sublist(0, words.length - 1).join(', ')} and '
        '${words.last}';
  }

  @override
  String get add => 'Add';
  @override
  String get again => 'Do it again';

  @override
  String get empty => 'You haven’t done a look yet. Finish one and it '
      'shows here: when you did it and how long it took.';
}

/// [value] with a nought in front when it has one digit: "09".
String _twoDigits(int value) => value.toString().padLeft(2, '0');
