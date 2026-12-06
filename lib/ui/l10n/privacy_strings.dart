import 'glow_strings.dart' show nbsp;

/// Text of the "Verilerin" page (what the app keeps on the phone, with a
/// way to delete it), its delete sheets, the privacy page and the page
/// about the tips.
abstract class PrivacyStrings {
  const PrivacyStrings();

  // The row in the settings that opens the page.

  String get dataRow;
  String get dataRowHint;

  // The page.

  String get title;
  String get lead;

  /// Heading over what the phone keeps.
  String get onThisPhone;

  String get faceProfile;

  /// In place of the traits when the phone keeps no face profile.
  String get noFaceProfile;

  String get products;

  /// "8 ürün" / "8 products"; "Ürün yok" / "No products" for none.
  String productCount(int count);

  String get progress;

  /// Under "Kaldığın yer": "Clean Girl · 2/8 adım"; [steps] comes written
  /// out.
  String progressValue(String look, String steps);

  /// In place of [progressValue] when no look is halfway.
  String get noProgress;

  /// What the user did: the history.
  String get history;

  /// Under it: "3 görünüm · 5 kez" / "3 looks · 5 times".
  String historyValue(int looks, int times);

  /// In place of [historyValue] when the user has done no look yet.
  String get noHistory;

  /// The looks the user saved.
  String get saved;

  /// Under it: "4 görünüm" / "4 looks"; "Henüz yok" / "Nothing yet" for
  /// none.
  String savedCount(int count);

  /// The button at the end of a row.
  String get delete;

  // What a screen reader says for [delete] on each row.

  String get deleteFaceSpoken;
  String get deleteProductsSpoken;
  String get deleteProgressSpoken;
  String get deleteHistorySpoken;
  String get deleteSavedSpoken;

  /// Heading over what the app never keeps.
  String get neverKept;

  String get cameraPicture;
  String get cameraPictureText;
  String get account;
  String get accountText;

  String get deleteAll;

  // The links under the page.

  String get privacyLink;
  String get tipsLink;
  String get licences;

  /// "Sürüm 1.0.0" / "Version 1.0.0".
  String version(String version);

  // The delete sheets. Each says what goes, then that it cannot be undone.

  String get deleteAllTitle;

  /// What goes when everything goes; [products] is the number of products.
  String deleteAllText(int products);

  String get deleteAllAfter;
  String get deleteAllButton;

  String get deleteFaceTitle;
  String get deleteFaceText;
  String get deleteProductsTitle;

  /// "8 ürün listenden silinir." / "The 8 products leave your list."
  String deleteProductsText(int count);

  String get deleteProgressTitle;

  /// "Clean Girl'de kaldığın adım unutulur; görünüm silinmez." / "The step
  /// you reached in Clean Girl is forgotten; the look itself stays."
  String deleteProgressText(String look);

  String get deleteHistoryTitle;
  String get deleteHistoryText;
  String get deleteSavedTitle;

  /// "Kaydettiğin 4 görünüm listenden çıkar; görünümler silinmez." / "Your
  /// 4 saved looks leave your list; the looks themselves stay."
  String deleteSavedText(int count);

  /// The last sentence of each sheet.
  String get cannotUndo;

  String get cancel;

  // Messages after a delete.

  String get faceDeleted;
  String get productsDeleted;
  String get progressDeleted;
  String get historyDeleted;
  String get savedDeleted;

  // The privacy page: a lead, then seven topics with a title and a line.

  String get privacyTitle;
  String get privacyLead;
  String get cameraTopic;
  String get cameraTopicText;
  String get faceTopic;
  String get faceTopicText;
  String get productsTopic;
  String get productsTopicText;
  String get historyTopic;
  String get historyTopicText;
  String get savedTopic;
  String get savedTopicText;
  String get accountTopic;
  String get accountTopicText;
  String get trackingTopic;
  String get trackingTopicText;

  // The page about the tips: a lead, then three topics.

  String get tipsTitle;
  String get tipsLead;
  String get tipsFaceTopic;
  String get tipsFaceTopicText;
  String get tipsSkinTopic;
  String get tipsSkinTopicText;
  String get tipsPackTopic;
  String get tipsPackTopicText;
}

class PrivacyStringsTr extends PrivacyStrings {
  const PrivacyStringsTr();

  @override
  String get dataRow => 'Verilerin';
  @override
  String get dataRowHint => 'Hepsi bu telefonda';
  @override
  String get title => 'Verilerin';
  @override
  String get lead => 'Hepsi bu telefonda durur; hiçbiri bize gönderilmez. '
      'İstediğini buradan silebilirsin.';
  @override
  String get onThisPhone => 'Bu telefonda';
  @override
  String get faceProfile => 'Yüz profilin';
  @override
  String get noFaceProfile => 'Bu telefonda yok';
  @override
  String get products => 'Ürünlerin';
  @override
  String productCount(int count) => count == 0 ? 'Ürün yok' : '$count ürün';
  @override
  String get progress => 'Kaldığın yer';
  @override
  String progressValue(String look, String steps) => '$look · $steps';
  @override
  String get noProgress => 'Yarım kalan görünüm yok';
  @override
  String get history => 'Yaptıkların';
  @override
  String historyValue(int looks, int times) =>
      '$looks${nbsp}görünüm · $times${nbsp}kez';
  @override
  String get noHistory => 'Henüz yok';
  @override
  String get saved => 'Kaydettiklerin';
  @override
  String savedCount(int count) =>
      count == 0 ? 'Henüz yok' : '$count${nbsp}görünüm';
  @override
  String get delete => 'Sil';
  @override
  String get deleteFaceSpoken => 'Yüz profilini sil';
  @override
  String get deleteProductsSpoken => 'Ürünlerini sil';
  @override
  String get deleteProgressSpoken => 'Kaldığın yeri sil';
  @override
  String get deleteHistorySpoken => 'Yaptıklarını sil';
  @override
  String get deleteSavedSpoken => 'Kaydettiklerini sil';
  @override
  String get neverKept => 'Hiç tutulmayanlar';
  @override
  String get cameraPicture => 'Kamera görüntüsü';
  @override
  String get cameraPictureText => 'Kaydedilmez, gönderilmez';
  @override
  String get account => 'Ad, e-posta, hesap';
  @override
  String get accountText => 'İstenmez';
  @override
  String get deleteAll => 'Tüm verilerimi sil';
  @override
  String get privacyLink => 'Gizlilik metni';
  @override
  String get tipsLink => 'Öneriler hakkında';
  @override
  String get licences => 'Lisanslar';
  @override
  String version(String version) => 'Sürüm $version';
  @override
  String get deleteAllTitle => 'Tüm verilerin silinsin mi?';
  @override
  String deleteAllText(int products) => products == 0
      ? 'Yüz profilin, kaldığın yer, yaptıkların ve kaydettiklerin bu '
          'telefondan silinir.'
      : 'Yüz profilin, $products$nbspürünün, kaldığın yer, yaptıkların ve '
          'kaydettiklerin bu telefondan silinir.';
  @override
  String get deleteAllAfter =>
      'Sonra uygulama ilk açılıştaki gibi baştan başlar.';
  @override
  String get deleteAllButton => 'Hepsini sil';
  @override
  String get deleteFaceTitle => 'Yüz profilin silinsin mi?';
  @override
  String get deleteFaceText => 'Yüz şeklin, göz tipin, cilt tipin ve alt '
      'tonun bu telefondan silinir. Öneriler için yüzünü yeniden '
      'tarayabilirsin.';
  @override
  String get deleteProductsTitle => 'Ürünlerin silinsin mi?';
  @override
  String deleteProductsText(int count) => '$count ürün listenden silinir.';
  @override
  String get deleteProgressTitle => 'Kaldığın yer silinsin mi?';
  @override
  String deleteProgressText(String look) =>
      '$look görünümünde kaldığın adım unutulur; görünümün kendisi '
      'silinmez.';
  @override
  String get deleteHistoryTitle => 'Yaptıkların silinsin mi?';
  @override
  String get deleteHistoryText => 'Hangi görünümü ne zaman ve kaç dakikada '
      'yaptığın bu telefondan silinir; görünümler ve kaldığın yer silinmez.';
  @override
  String get deleteSavedTitle => 'Kaydettiklerin silinsin mi?';
  @override
  String deleteSavedText(int count) => count == 1
      ? 'Kaydettiğin görünüm listenden çıkar; görünümün kendisi silinmez.'
      : 'Kaydettiğin $count${nbsp}görünüm listenden çıkar; görünümler '
          'silinmez.';
  @override
  String get cannotUndo => 'Bu geri alınamaz.';
  @override
  String get cancel => 'Vazgeç';
  @override
  String get faceDeleted => 'Yüz profilin silindi.';
  @override
  String get productsDeleted => 'Ürünlerin silindi.';
  @override
  String get progressDeleted => 'Kaldığın yer silindi.';
  @override
  String get historyDeleted => 'Yaptıkların silindi.';
  @override
  String get savedDeleted => 'Kaydettiklerin silindi.';
  @override
  String get privacyTitle => 'Gizlilik';
  @override
  String get privacyLead => 'Kısaca: yüzün ve ürünlerin bu telefonda kalır. '
      'Hesap, reklam ya da izleme yok.';
  @override
  String get cameraTopic => 'Kamera';
  @override
  String get cameraTopicText => 'Görüntü yalnız telefonunda, o anda işlenir. '
      'Kaydedilmez, hiçbir yere gönderilmez.';
  @override
  String get faceTopic => 'Yüz bilgin';
  @override
  String get faceTopicText => 'Yüz şeklin, göz tipin, cilt tipin ve alt '
      'tonun bu telefonda tutulur, bize gönderilmez. İstediğin an yeniden '
      'tarayabilirsin.';
  @override
  String get productsTopic => 'Ürünlerin';
  @override
  String get productsTopicText =>
      'Eklediğin ürünler de bu telefonda durur, bize gönderilmez.';
  @override
  String get historyTopic => 'Yaptıkların';
  @override
  String get historyTopicText => 'Hangi görünümü ne zaman ve kaç dakikada '
      'yaptığın da bu telefonda durur, bize gönderilmez. Fotoğraf tutulmaz.';
  @override
  String get savedTopic => 'Kaydettiklerin';
  @override
  String get savedTopicText =>
      'Kaydettiğin görünümler de bu telefonda durur, bize gönderilmez.';
  @override
  String get accountTopic => 'Hesap yok';
  @override
  String get accountTopicText =>
      'Hesap açmanı, ad ya da e-posta vermeni istemeyiz.';
  @override
  String get trackingTopic => 'Reklam ve izleme yok';
  @override
  String get trackingTopicText =>
      'Uygulamada reklam yok; ne yaptığını bize bildiren bir araç da yok.';
  @override
  String get tipsTitle => 'Öneriler hakkında';
  @override
  String get tipsLead =>
      'Öneriler genel bilgidir; tıbbi ya da dermatolojik tavsiye değildir.';
  @override
  String get tipsFaceTopic => 'Yüzüne göre';
  @override
  String get tipsFaceTopicText => 'Öneriler yüz şekline, göz tipine, cilt '
      'tipine ve alt tonuna göre seçilir. Taramada yanlış bir şey varsa '
      'düzeltebilirsin; öneriler de ona göre değişir.';
  @override
  String get tipsSkinTopic => 'Hassas cilt';
  @override
  String get tipsSkinTopicText => 'Cildin hassassa yeni bir ürünü önce küçük '
      'bir alanda dene; kızarıklık ya da kaşıntı olursa kullanma.';
  @override
  String get tipsPackTopic => 'Ürünün talimatı';
  @override
  String get tipsPackTopicText =>
      'Ürünün ambalajındaki kullanım talimatı her zaman önce gelir.';
}

class PrivacyStringsEn extends PrivacyStrings {
  const PrivacyStringsEn();

  @override
  String get dataRow => 'Your data';
  @override
  String get dataRowHint => 'All on this phone';
  @override
  String get title => 'Your data';
  @override
  String get lead => 'It all stays on this phone; none of it is sent to us. '
      'You can delete any of it here.';
  @override
  String get onThisPhone => 'On this phone';
  @override
  String get faceProfile => 'Your face profile';
  @override
  String get noFaceProfile => 'None on this phone';
  @override
  String get products => 'Your products';
  @override
  String productCount(int count) => switch (count) {
        0 => 'No products',
        1 => '1 product',
        _ => '$count products',
      };
  @override
  String get progress => 'Where you left off';
  @override
  String progressValue(String look, String steps) => '$look · $steps';
  @override
  String get noProgress => 'No look in progress';
  @override
  String get history => 'Your history';
  @override
  String historyValue(int looks, int times) => [
        looks == 1 ? '1${nbsp}look' : '$looks${nbsp}looks',
        switch (times) {
          1 => 'once',
          2 => 'twice',
          _ => '$times${nbsp}times',
        },
      ].join(' · ');
  @override
  String get noHistory => 'Nothing yet';
  @override
  String get saved => 'Your saved looks';
  @override
  String savedCount(int count) => switch (count) {
        0 => 'Nothing yet',
        1 => '1${nbsp}look',
        _ => '$count${nbsp}looks',
      };
  @override
  String get delete => 'Delete';
  @override
  String get deleteFaceSpoken => 'Delete your face profile';
  @override
  String get deleteProductsSpoken => 'Delete your products';
  @override
  String get deleteProgressSpoken => 'Delete where you left off';
  @override
  String get deleteHistorySpoken => 'Delete your history';
  @override
  String get deleteSavedSpoken => 'Delete your saved looks';
  @override
  String get neverKept => 'Never kept';
  @override
  String get cameraPicture => 'Camera picture';
  @override
  String get cameraPictureText => 'Not saved, not sent';
  @override
  String get account => 'Name, email, account';
  @override
  String get accountText => 'Never asked for';
  @override
  String get deleteAll => 'Delete all my data';
  @override
  String get privacyLink => 'Privacy notice';
  @override
  String get tipsLink => 'About the tips';
  @override
  String get licences => 'Licences';
  @override
  String version(String version) => 'Version $version';
  @override
  String get deleteAllTitle => 'Delete all your data?';
  @override
  String deleteAllText(int products) => switch (products) {
        0 => 'Your face profile, where you left off, your history and your '
            'saved looks are deleted from this phone.',
        1 => 'Your face profile, your product, where you left off, your '
            'history and your saved looks are deleted from this phone.',
        _ => 'Your face profile, your $products${nbsp}products, where you left '
            'off, your history and your saved looks are deleted from this '
            'phone.',
      };
  @override
  String get deleteAllAfter =>
      'The app then starts over, as it did the first time.';
  @override
  String get deleteAllButton => 'Delete everything';
  @override
  String get deleteFaceTitle => 'Delete your face profile?';
  @override
  String get deleteFaceText => 'Your face shape, eye shape, skin type and '
      'undertone are deleted from this phone. You can scan your face again '
      'for tips.';
  @override
  String get deleteProductsTitle => 'Delete your products?';
  @override
  String deleteProductsText(int count) => count == 1
      ? 'The product leaves your list.'
      : 'The $count products leave your list.';
  @override
  String get deleteProgressTitle => 'Forget where you left off?';
  @override
  String deleteProgressText(String look) =>
      'The step you reached in $look is forgotten; the look itself stays.';
  @override
  String get deleteHistoryTitle => 'Delete your history?';
  @override
  String get deleteHistoryText => 'When you did each look and how long it '
      'took are deleted from this phone; the looks and where you left off '
      'stay.';
  @override
  String get deleteSavedTitle => 'Delete your saved looks?';
  @override
  String deleteSavedText(int count) => count == 1
      ? 'Your saved look leaves your list; the look itself stays.'
      : 'Your $count${nbsp}saved looks leave your list; the looks themselves '
          'stay.';
  @override
  String get cannotUndo => 'This can’t be undone.';
  @override
  String get cancel => 'Cancel';
  @override
  String get faceDeleted => 'Face profile deleted.';
  @override
  String get productsDeleted => 'Products deleted.';
  @override
  String get progressDeleted => 'Progress forgotten.';
  @override
  String get historyDeleted => 'History deleted.';
  @override
  String get savedDeleted => 'Saved looks deleted.';
  @override
  String get privacyTitle => 'Privacy';
  @override
  String get privacyLead => 'In short: your face and your products stay on '
      'this phone. No account, no ads, no tracking.';
  @override
  String get cameraTopic => 'Camera';
  @override
  String get cameraTopicText => 'The picture is processed only on your phone, '
      'in the moment. It’s not saved and not sent anywhere.';
  @override
  String get faceTopic => 'Your face';
  @override
  String get faceTopicText => 'Your face shape, eye shape, skin type and '
      'undertone are kept on this phone and not sent to us. You can scan '
      'again whenever you like.';
  @override
  String get productsTopic => 'Your products';
  @override
  String get productsTopicText =>
      'The products you add stay on this phone too, and aren’t sent to us.';
  @override
  String get historyTopic => 'Your history';
  @override
  String get historyTopicText => 'When you did each look and how long it '
      'took stay on this phone too, and aren’t sent to us. No photos are '
      'kept.';
  @override
  String get savedTopic => 'Your saved looks';
  @override
  String get savedTopicText =>
      'The looks you save stay on this phone too, and aren’t sent to us.';
  @override
  String get accountTopic => 'No account';
  @override
  String get accountTopicText =>
      'We don’t ask you to sign up or give a name or email.';
  @override
  String get trackingTopic => 'No ads, no tracking';
  @override
  String get trackingTopicText => 'There are no ads in the app, and nothing '
      'that reports what you do to us.';
  @override
  String get tipsTitle => 'About the tips';
  @override
  String get tipsLead => 'The tips are general information, not medical or '
      'dermatological advice.';
  @override
  String get tipsFaceTopic => 'Made for your face';
  @override
  String get tipsFaceTopicText => 'Tips are picked for your face shape, eye '
      'shape, skin type and undertone. If the scan got something wrong, you '
      'can correct it and the tips change with it.';
  @override
  String get tipsSkinTopic => 'Sensitive skin';
  @override
  String get tipsSkinTopicText => 'If your skin is sensitive, try a new '
      'product on a small patch first; if it turns red or itches, don’t use '
      'it.';
  @override
  String get tipsPackTopic => 'The product’s directions';
  @override
  String get tipsPackTopicText =>
      'The directions on a product’s packaging always come first.';
}
