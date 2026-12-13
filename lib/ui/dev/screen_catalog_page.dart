import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../camera/scan_live_view.dart';
import '../../camera/face_guide_live_view.dart';
import '../../models/look.dart';
import '../data/face_scan_progress.dart';
import '../data/labels.dart';
import '../data/look_history.dart';
import '../data/look_plan.dart';
import '../data/look_progress.dart';
import '../data/look_run.dart';
import '../data/look_repository.dart';
import '../data/mock_data.dart';
import '../data/product_list.dart';
import '../l10n/glow_strings.dart';
import '../screens/face_builder/face_builder_screen.dart';
import '../screens/face_scan/face_scan_screen.dart';
import '../screens/finish/look_finish_screen.dart';
import '../screens/guide/guide_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/history/look_history_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/looks/look_detail_screen.dart';
import '../screens/looks/looks_screen.dart';
import '../screens/products/product_sheet.dart';
import '../screens/products/products_screen.dart';
import '../screens/saved/saved_looks_screen.dart';
import '../screens/scan_result/scan_result_screen.dart';
import '../screens/settings/data_screen.dart';
import '../screens/settings/language_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/step/step_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../theme/glow_colors.dart';
import '../widgets/glow_nav_bar.dart';

/// pubspec.yaml's version, for the settings page. Reading it at run time
/// needs a package the app does not have yet.
const _appVersion = '1.0.0';

/// [tr] or [en], whichever the app is in: the menu's own words. The menu is
/// not part of the product, so they are not in l10n/.
String _pick(GlowStrings s, String tr, String en) =>
    s.language == GlowLanguage.tr ? tr : en;

/// Developer menu: opens each screen on its own, without the camera, and
/// checks that the mock data loads. Not part of the product.
class ScreenCatalogPage extends StatefulWidget {
  const ScreenCatalogPage({super.key, required this.language});

  /// The language picked in the settings, null to follow the phone. The app
  /// above listens to it.
  final ValueNotifier<GlowLanguage?> language;

  @override
  State<ScreenCatalogPage> createState() => _ScreenCatalogPageState();
}

class _ScreenCatalogPageState extends State<ScreenCatalogPage> {
  late final Future<List<Look>> _looks = LookRepository().loadAll();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = GlowStrings.of(context);
    String t(String tr, String en) => _pick(s, tr, en);

    // Screens of the UI package, in HANDOFF order, then the ones added
    // since. A screen gets its opener here once it is built.
    final screens = <(String, String, VoidCallback?)>[
      (
        t('Yüz tarama sonucu', 'Face scan result'),
        t('Yüz profili, iki öneri, devam', 'Face profile, two tips, continue'),
        _openScanResult,
      ),
      (
        t('Ana ekran', 'Home'),
        t(
          'Kaldığın yer, kaydettiklerin, görünümler, kısayollar',
          'Where you left off, saved looks, looks, shortcuts',
        ),
        () => _openTabs(GlowTab.home),
      ),
      (
        t('Kaydettiklerin', 'Saved looks'),
        t(
          'Ana ekranda raf; tümü: hazır olan, eksik olan',
          'A shelf on the home screen; all: ready, missing a product',
        ),
        () => _openTabs(GlowTab.home, andOpen: (tabs) => tabs._openSaved()),
      ),
      (
        t('Yaptıklarım', 'History'),
        t(
          'Haftalar, görünümlerin; bir görünümün süresi ve adımları',
          'Weeks, your looks; a look’s times and steps',
        ),
        () => _openTabs(
              GlowTab.home,
              andOpen: (tabs) => tabs._openHistory(),
            ),
      ),
      (
        t('Görünümler', 'Looks'),
        t('Liste, filtre, görünüm ayrıntısı', 'List, filters, a look’s page'),
        () => _openTabs(GlowTab.looks),
      ),
      (
        t('Ürünlerim', 'My products'),
        t(
          'Bölgelere göre ürünler, ara, ekle, çıkar',
          'Products by area: search, add, remove',
        ),
        () => _openTabs(GlowTab.products),
      ),
      (
        t('Adım ekranı', 'Step screen'),
        t('Adım adım uygulama, yüz alanı', 'Step by step, with the face area'),
        _openStepScreen,
      ),
      (
        t('Rehber', 'Guides'),
        t(
          'Yüz: önce ve sonra · göz: eyeliner · kaş ve dudak: ayna',
          'Face: before and after · eyes: eyeliner · brows and lips: '
              'mirror',
        ),
        () => _openTabs(GlowTab.guide),
      ),
      (
        t('Ayarlar', 'Settings'),
        t(
          'Yüzün, dil, verilerin, sürüm',
          'Your face, language, your data, version',
        ),
        _openMenuSettings,
      ),
      (
        t('İlk açılış', 'Welcome'),
        t(
          'Karşılama, kamera izni, örnek tarama',
          'Welcome, camera permission, sample scan',
        ),
        _openWelcome,
      ),
      (
        t('Yüz tarama', 'Face scan'),
        t(
          'Oval, bulunan özellikler, az ışık',
          'Oval, traits as found, low light',
        ),
        () => Navigator.of(context).push(_scanRoute()),
      ),
      (
        t('Yüzünü kur', 'Build your face'),
        t(
          'Kendim seçeyim: dört özelliği elle seç',
          'Pick it myself: the four traits by hand',
        ),
        () => Navigator.of(context)
            .push(_builderRoute(const FaceScanProgress())),
      ),
      (
        t('Görünüm bitti: yüzünde', 'Look finished: on the face'),
        t(
          'Yapılan adımlar, süre, eksik ürün',
          'Steps done, time taken, a missing product',
        ),
        () => _openFinish(onFace: true),
      ),
      (
        t('Görünüm bitti: mankende', 'Look finished: on the mannequin'),
        t(
          'İzlenen adımlar, yüzünde başla',
          'Steps watched, start on the face',
        ),
        () => _openFinish(onFace: false),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text('GlowGuide', style: text.headlineMedium),
            const SizedBox(height: 4),
            Text(
              t(
                'Geliştirici menüsü: ekranlar kamerasız, örnek verilerle açılır.',
                'Developer menu: the screens open without the camera, on '
                    'sample data.',
              ),
              style: text.bodyMedium,
            ),
            const SizedBox(height: 20),
            for (final (title, subtitle, open) in screens)
              _ScreenTile(title: title, subtitle: subtitle, onTap: open),
            const SizedBox(height: 24),
            Text(t('Veri kontrolü', 'Data check'), style: text.titleMedium),
            const SizedBox(height: 8),
            FutureBuilder<List<Look>>(
              future: _looks,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _DataCard(
                    lines: [
                      t('Görünümler okunamadı:', 'The looks could not be read:'),
                      '${snapshot.error}',
                    ],
                    isError: true,
                  );
                }
                final looks = snapshot.data;
                if (looks == null) {
                  return _DataCard(
                    lines: [t('Görünümler okunuyor…', 'Reading the looks…')],
                  );
                }
                return _DataCard(lines: _summary(s, looks));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openScanResult() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          final s = GlowStrings.of(routeContext);
          return ScanResultScreen(
            profile: mockFaceProfile,
            onRescan: () => Navigator.of(routeContext).push(_rescanRoute()),
            onContinue: (profile) {
              Navigator.of(routeContext).pop();
              _say(
                _pick(s, 'Devam edilen profil: ', 'Going on with: ') +
                    _profileLine(s, profile),
              );
            },
          );
        },
      ),
    );
  }

  /// The looks bundled with the app, or null when they cannot be read.
  Future<List<Look>?> _bundledLooks() async {
    try {
      return await _looks;
    } on Object {
      if (mounted) {
        final s = GlowStrings.of(context);
        _say(_pick(s, 'Görünümler okunamadı.', 'The looks could not be read.'));
      }
      return null;
    }
  }

  /// The step screen on Clean Girl's third step, the first two done, with
  /// the mock products; the page that closes the look after the last step.
  Future<void> _openStepScreen() async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;
    await Navigator.of(context).push(_stepRoute(bundled, from: 2, done: 2));
  }

  /// Clean Girl on the step screen with the mock products, from step
  /// [from], [done] steps finished; on the user's face at once when
  /// [onFace].
  Route<void> _stepRoute(
    List<Look> bundled, {
    int from = 0,
    int done = 0,
    bool onFace = false,
  }) {
    return MaterialPageRoute<void>(
      builder: (routeContext) {
        final s = GlowStrings.of(routeContext);
        final look = _cleanGirl([...bundled, ...mockExtraLooks(s.language)]);
        return StepScreen(
          look: look,
          products: mockProducts(s.language),
          startStep: from,
          doneSteps: done,
          startOnFace: onFace,
          onFinished: (run) => Navigator.of(routeContext)
              .pushReplacement(_finishRoute(bundled, run)),
        );
      },
    );
  }

  /// The page that closes Clean Girl after [run], with the mock products.
  /// "Ekle" opens the add sheet; the product is not kept.
  Route<void> _finishRoute(List<Look> bundled, LookRun run) {
    return MaterialPageRoute<void>(
      builder: (routeContext) {
        final s = GlowStrings.of(routeContext);
        final looks = [...bundled, ...mockExtraLooks(s.language)];
        final products = mockProducts(s.language);
        void again() => Navigator.of(routeContext)
            .pushReplacement(_stepRoute(bundled, onFace: true));
        return LookFinishScreen(
          look: _cleanGirl(looks),
          products: products,
          run: run,
          onAgain: again,
          onStartOnFace: again,
          onAddProduct: (category) async {
            final product = await showAddProductSheet(
              context: routeContext,
              looks: looks,
              products: products,
              category: category,
            );
            if (product != null) _say(s.productAdded(product.name));
          },
        );
      },
    );
  }

  /// The page that closes Clean Girl as if the user had just done it: on
  /// the face in 11 minutes, every step they have a product for done, or
  /// only watched on the mannequin.
  Future<void> _openFinish({required bool onFace}) async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;
    final s = GlowStrings.of(context);
    final look = _cleanGirl([...bundled, ...mockExtraLooks(s.language)]);
    final products = mockProducts(s.language);
    final run = onFace
        ? LookRun(
            done: {
              for (final (index, step) in look.steps.indexed)
                if (productForStep(step, products) != null) index,
            },
            onFaceTime: const Duration(minutes: 11),
          )
        : LookRun(done: {for (var i = 0; i < look.stepCount; i++) i});
    await Navigator.of(context).push(_finishRoute(bundled, run));
  }

  /// The first screen, as on a fresh install or after "Tüm verilerimi
  /// sil": "Kamerayı aç" runs the sample scan, "Kamerasız devam et" opens
  /// "Yüzünü kur" to pick the traits by hand.
  void _openWelcome() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => WelcomeScreen(
          onOpenCamera: () => Navigator.of(routeContext).push(_scanRoute()),
          onContinueWithoutCamera: () => Navigator.of(routeContext)
              .push(_builderRoute(const FaceScanProgress())),
        ),
      ),
    );
  }

  /// The face scan on sample progress; the scan result in its place once
  /// it has every trait, or at "Kendim seçeyim", "Yüzünü kur" with the
  /// traits found so far.
  Route<void> _scanRoute() {
    return MaterialPageRoute<void>(
      builder: (routeContext) => _SampleScan(
        onDone: (profile) => Navigator.of(routeContext)
            .pushReplacement(_resultRoute(profile)),
        onPickMyself: (found) => Navigator.of(routeContext)
            .pushReplacement(_builderRoute(found)),
      ),
    );
  }

  /// "Yüzünü kur" with the traits in [found] picked: "Bitti" shows the
  /// scan result for the traits picked, in its place, as on the canvas.
  Route<void> _builderRoute(FaceScanProgress found) {
    return MaterialPageRoute<void>(
      builder: (routeContext) => FaceBuilderScreen(
        found: found,
        onDone: (profile) => Navigator.of(routeContext)
            .pushReplacement(
              _resultRoute(profile, mode: ScanResultMode.pickedByHand),
            ),
      ),
    );
  }

  /// The scan result for [profile]: "Tekrar tara" ("Yüzünü tara" past a
  /// [mode] other than a scan) scans in its place, "Devam et" goes on to
  /// the home screen.
  Route<void> _resultRoute(
    FaceProfile profile, {
    ScanResultMode mode = ScanResultMode.scanned,
  }) {
    return MaterialPageRoute<void>(
      builder: (routeContext) => ScanResultScreen(
        profile: profile,
        mode: mode,
        onRescan: () =>
            Navigator.of(routeContext).pushReplacement(_scanRoute()),
        onContinue: (_) {
          Navigator.of(context).popUntil((route) => route.isFirst);
          _openTabs(GlowTab.home);
        },
      ),
    );
  }

  /// The settings from the menu, with the mock products, Clean Girl left
  /// at its third step, the mock history and the mock saved looks on the
  /// data page. Deleting there changes nothing the menu keeps.
  Future<void> _openMenuSettings() async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;
    _openSettings(
      context,
      language: widget.language,
      say: _say,
      onStartOver: _startOver,
      productCount: () =>
          mockProducts(GlowStrings.of(context).language).length,
      progress: () => LookProgress(
        look: _cleanGirl([
          ...bundled,
          ...mockExtraLooks(GlowStrings.of(context).language),
        ]),
        doneSteps: 2,
      ),
      history: () => mockSessions(DateTime.now()),
      savedCount: () => mockSavedLooks.length,
    );
  }

  /// After "Tüm verilerimi sil": every page over the menu closes, and the
  /// app starts again from its first screen.
  void _startOver() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _openWelcome();
  }

  /// The main screens on [tab], with the bundled looks and the mock ones,
  /// Smokey Eye left after its fourth step; then, when given, [andOpen]
  /// opens a page over them.
  Future<void> _openTabs(
    GlowTab tab, {
    void Function(_MainTabsState tabs)? andOpen,
  }) async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => _MainTabs(
          initialTab: tab,
          bundled: bundled,
          language: widget.language,
          say: _say,
          startOver: _startOver,
          andOpen: andOpen,
        ),
      ),
    );
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<String> _summary(GlowStrings s, List<Look> bundled) {
    final products = mockProducts(s.language);
    final extra = mockExtraLooks(s.language);
    return [
      _pick(s, 'Yüz profili: ', 'Face profile: ') +
          _profileLine(s, mockFaceProfile),
      _pick(s, 'Ürünler: ${products.length}', 'Products: ${products.length}'),
      _pick(
        s,
        'Görünümler: ${bundled.length} dosyadan, ${extra.length} örnek',
        'Looks: ${bundled.length} from files, ${extra.length} samples',
      ),
      for (final look in [...bundled, ...extra]) _lookLine(s, look, products),
    ];
  }

  String _profileLine(GlowStrings s, FaceProfile profile) =>
      '${profile.faceShape.label(s)} · ${profile.eyeShape.label(s)} · '
      '${profile.skinType.label(s)} · ${profile.undertone.label(s)}';

  String _lookLine(GlowStrings s, Look look, List<UserProduct> products) {
    final doable = look.stepCount - missingSteps(look, products).length;
    final toBuy = [
      for (final category in missingCategories(look, products))
        category.label(s),
    ];
    final head = '${look.name} (${look.difficulty.label(s)}): '
        '${s.steps(look.stepCount)}, ';
    return _pick(
      s,
      '$head$doable tanesi elindeki ürünlerle'
          '${toBuy.isEmpty ? '' : ' · eksik: ${toBuy.join(', ')}'}',
      '$head$doable with the products you have'
          '${toBuy.isEmpty ? '' : ' · missing: ${toBuy.join(', ')}'}',
    );
  }
}

/// Clean Girl, which the menu's screens show as started.
Look _cleanGirl(List<Look> looks) => looks.firstWhere(
      (look) => look.id == 'clean_girl',
      orElse: () => looks.first,
    );

/// The settings page over the screen of [context], with the language page,
/// the face profile and the data page behind its rows. The language picked
/// there goes to [language], which the app listens to. The data page reads
/// [productCount], [progress], [history] and [savedCount] each time it
/// opens; "Tüm verilerimi sil" calls [onStartOver]. "Kaydet" on the face's
/// page keeps what was changed there while the settings are open; the
/// menu's other screens keep the sample face.
void _openSettings(
  BuildContext context, {
  required ValueNotifier<GlowLanguage?> language,
  required ValueChanged<String> say,
  required VoidCallback onStartOver,
  required int Function() productCount,
  required LookProgress? Function() progress,
  required List<LookSession> Function() history,
  required int Function() savedCount,
  VoidCallback? onDeleteProducts,
  VoidCallback? onDeleteProgress,
  VoidCallback? onDeleteHistory,
  VoidCallback? onDeleteSaved,
}) {
  final navigator = Navigator.of(context);
  final face = ValueNotifier<FaceProfile>(mockFaceProfile);

  void openLanguage() => navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => ValueListenableBuilder<GlowLanguage?>(
            valueListenable: language,
            builder: (context, picked, _) => LanguageScreen(
              language: picked,
              onChanged: (choice) => language.value = choice,
            ),
          ),
        ),
      );

  void openProfile() => navigator.push(
        MaterialPageRoute<void>(
          builder: (routeContext) => ScanResultScreen(
            profile: face.value,
            mode: ScanResultMode.saved,
            onRescan: () => Navigator.of(routeContext).push(_rescanRoute()),
            onContinue: (profile) {
              face.value = profile;
              Navigator.of(routeContext).pop();
            },
          ),
        ),
      );

  void openData() => navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => DataScreen(
            profile: face.value,
            productCount: productCount(),
            progress: progress(),
            history: history(),
            savedCount: savedCount(),
            onDeleteProducts: onDeleteProducts,
            onDeleteProgress: onDeleteProgress,
            onDeleteHistory: onDeleteHistory,
            onDeleteSaved: onDeleteSaved,
            onDeleteAll: onStartOver,
            appVersion: _appVersion,
          ),
        ),
      );

  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => ListenableBuilder(
        listenable: Listenable.merge([language, face]),
        builder: (context, _) => SettingsScreen(
          profile: face.value,
          language: language.value,
          appVersion: _appVersion,
          onOpenProfile: openProfile,
          onRescan: () => navigator.push(_rescanRoute()),
          onOpenLanguage: openLanguage,
          onOpenData: openData,
        ),
      ),
    ),
  );
}

/// The live face scan opened from a screen past the welcome: once it is
/// done, or at "Kendim seçeyim", it closes and leaves the screen under it.
Route<void> _rescanRoute() {
  return MaterialPageRoute<void>(
    builder: (routeContext) => _SampleScan(
      onDone: (_) => Navigator.of(routeContext).pop(),
      onPickMyself: (_) => Navigator.of(routeContext).pop(),
    ),
  );
}

/// "Yüzümde dene" in the face guide: the live camera with the guide's
/// contour, blush and highlight for [shape] on the user's own face.
Route<void> _tryOnRoute(FaceShape shape) {
  return MaterialPageRoute<void>(
    builder: (routeContext) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(GlowStrings.of(routeContext).guide.tryOnFace),
      ),
      body: FaceGuideLiveView(shape: shape),
    ),
  );
}

/// The face scan on sample progress: no face at first, then the traits one
/// by one with a spell of low light halfway, and [onDone] once all four are
/// found. Stands in for the camera side until it reports real progress.
class _SampleScan extends StatefulWidget {
  const _SampleScan({required this.onDone, required this.onPickMyself});

  final ValueChanged<FaceProfile> onDone;

  /// "Kendim seçeyim", with what the scan has found so far.
  final ValueChanged<FaceScanProgress> onPickMyself;

  @override
  State<_SampleScan> createState() => _SampleScanState();
}

class _SampleScanState extends State<_SampleScan> {
  static const _face = mockFaceProfile;

  /// What the scan has found at each stage, and how long the stage lasts.
  static final _stages = <(FaceScanProgress, Duration)>[
    (const FaceScanProgress(), const Duration(milliseconds: 1600)),
    (
      const FaceScanProgress(faceFound: true),
      const Duration(milliseconds: 1400),
    ),
    (
      FaceScanProgress(faceFound: true, faceShape: _face.faceShape),
      const Duration(milliseconds: 1600),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
      ),
      const Duration(milliseconds: 1400),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
        lowLight: true,
      ),
      const Duration(milliseconds: 3600),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
      ),
      const Duration(milliseconds: 1400),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
        skinType: _face.skinType,
      ),
      const Duration(milliseconds: 1600),
    ),
    (
      FaceScanProgress(
        faceFound: true,
        faceShape: _face.faceShape,
        eyeShape: _face.eyeShape,
        skinType: _face.skinType,
        undertone: _face.undertone,
      ),
      const Duration(milliseconds: 1000),
    ),
  ];

  var _stage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer = Timer(_stages[_stage].$2, () {
      if (!mounted) return;
      if (_stage == _stages.length - 1) {
        widget.onDone(_stages[_stage].$1.profile ?? _face);
        return;
      }
      setState(() => _stage++);
      _schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FaceScanScreen(
      progress: _stages[_stage].$1,
      cameraView: const ScanLiveView(),
      onPickMyself: () {
        _timer?.cancel();
        widget.onPickMyself(_stages[_stage].$1);
      },
    );
  }
}

/// The home, looks, products and guides screens as the tabs of one page,
/// so the bottom bar and "Tümü" move between them, a look opens its page,
/// and its steps open the step screen, as do a style's steps in the eye
/// guide. The guides tab opens on the guide last open in it, and "Tümü"
/// beside the saved looks opens their page. The calendar on the home
/// screen opens the history, the gear the settings. The products start as
/// the mock ones; adding or removing one shows at once on every screen, the
/// open look's page included. So do the steps finished on the step screen,
/// a look finished there, which joins the history, the hearts, and a
/// language picked in the settings. Actions that have no screen yet say so
/// in a message.
class _MainTabs extends StatefulWidget {
  const _MainTabs({
    required this.initialTab,
    required this.bundled,
    required this.language,
    required this.say,
    required this.startOver,
    this.andOpen,
  });

  final GlowTab initialTab;

  /// The looks bundled with the app; the mock ones are added in the app's
  /// language.
  final List<Look> bundled;

  final ValueNotifier<GlowLanguage?> language;

  /// Shows a message.
  final ValueChanged<String> say;

  /// "Tüm verilerimi sil" on the data page.
  final VoidCallback startOver;

  /// Opens a page over the tabs once they are on screen: the menu's way to
  /// a page the tabs lead to.
  final void Function(_MainTabsState tabs)? andOpen;

  @override
  State<_MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<_MainTabs> {
  late GlowTab _tab = widget.initialTab;

  /// The guide open in the guides tab, kept while another tab is open.
  var _guideTopic = GuideTopic.face;

  /// The user's products, shared by every screen of the page. A mock one
  /// the user has not changed is shown in the app's language (see
  /// [_shownProducts]).
  final _products =
      ValueNotifier<List<UserProduct>>(mockProducts(GlowLanguage.tr));

  /// The look in progress and how far the user got; moves on as steps are
  /// finished on the step screen. Null once deleted on the data page. It
  /// starts on Smokey Eye after its fourth step, the next one eyeliner:
  /// the user has no eyeshadow for the two before it.
  late final _progress = ValueNotifier<LookProgress?>(
    LookProgress(
      look: _looksIn(GlowLanguage.tr)
          .firstWhere((look) => look.id == 'smokey_eye'),
      doneSteps: 4,
    ),
  );

  /// The looks the user saved, by id, the last saved first; at first the
  /// mock ones.
  final _saved = ValueNotifier<List<String>>(mockSavedLooks);

  /// Every time the user did a look, the oldest first: the mock history,
  /// then each look finished or left halfway on the step screen.
  final _sessions =
      ValueNotifier<List<LookSession>>(mockSessions(DateTime.now()));

  /// The route of this page, which "Ana sayfaya dön" goes back to.
  ModalRoute<Object?>? _route;

  late final _changes =
      Listenable.merge([_products, _progress, _saved, _sessions]);

  final _looks = <GlowLanguage, List<Look>>{};

  @override
  void initState() {
    super.initState();
    final andOpen = widget.andOpen;
    if (andOpen != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) andOpen(this);
      });
    }
  }

  @override
  void dispose() {
    _products.dispose();
    _progress.dispose();
    _saved.dispose();
    _sessions.dispose();
    super.dispose();
  }

  void _select(GlowTab tab) => setState(() => _tab = tab);

  void _edit(ProductListEdit edit) => _products.value = edit(_products.value);

  /// The bundled looks and the mock ones in [language].
  List<Look> _looksIn(GlowLanguage language) => _looks[language] ??= [
        ...widget.bundled,
        ...mockExtraLooks(language),
      ];

  /// [look] in [language]: a mock look is written in each.
  Look _lookIn(GlowLanguage language, Look look) => _looksIn(language)
      .firstWhere((other) => other.id == look.id, orElse: () => look);

  LookProgress? _progressIn(GlowLanguage language) {
    final progress = _progress.value;
    if (progress == null) return null;
    return LookProgress(
      look: _lookIn(language, progress.look),
      doneSteps: progress.doneSteps,
    );
  }

  /// The products, the mock ones the user has not changed in [language], so
  /// the developer menu reads in one language.
  List<UserProduct> _shownProducts(GlowLanguage language) {
    final mocks = {
      for (final made in GlowLanguage.values)
        made: {for (final product in mockProducts(made)) product.id: product},
    };
    return [
      for (final product in _products.value)
        if (mocks.values.any((byId) => _same(product, byId[product.id])))
          mocks[language]![product.id]!
        else
          product,
    ];
  }

  static bool _same(UserProduct a, UserProduct? b) =>
      b != null &&
      a.id == b.id &&
      a.name == b.name &&
      a.category == b.category &&
      a.form == b.form &&
      a.shade == b.shade &&
      a.swatchColor == b.swatchColor;

  /// The add sheet over the screen of [context], from the home screen's
  /// shortcut or a look's empty product slot.
  Future<void> _addProduct(
    BuildContext context, {
    ProductCategory? category,
  }) async {
    final s = GlowStrings.of(context);
    final product = await showAddProductSheet(
      context: context,
      looks: _looksIn(s.language),
      products: _shownProducts(s.language),
      category: category,
    );
    if (product == null) return;
    _edit(addProduct(product));
    widget.say(s.productAdded(product.name));
  }

  /// The saved looks in [language], the last saved first.
  List<Look> _savedIn(GlowLanguage language) {
    final looks = _looksIn(language);
    return [
      for (final id in _saved.value) ...looks.where((look) => look.id == id),
    ];
  }

  /// The heart on a look's page: the look saved, as the last one, or taken
  /// off.
  void _setSaved(Look look, bool saved) {
    final others = [
      for (final id in _saved.value)
        if (id != look.id) id,
    ];
    _saved.value = saved ? [look.id, ...others] : others;
  }

  /// "Tümü" beside the saved looks: every one of them, in groups.
  void _openSaved() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            return SavedLooksScreen(
              looks: _savedIn(language),
              products: _shownProducts(language),
              onOpenLook: _openLook,
              onStart: (look) => _start(routeContext, look),
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
              onSavedChanged: (looks) =>
                  _saved.value = [for (final look in looks) look.id],
            );
          },
        ),
      ),
    );
  }

  /// The calendar on the home screen: the weeks and the looks the user did,
  /// then the saved looks not tried yet.
  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            return HistoryScreen(
              sessions: _sessions.value,
              looks: _looksIn(language),
              products: _shownProducts(language),
              now: DateTime.now(),
              untried: _savedIn(language),
              onOpenRecord: _openLookHistory,
              onOpenLook: _openLook,
              onContinue: (look) => _goOn(routeContext, look),
            );
          },
        ),
      ),
    );
  }

  /// A look in the history: how long each time took and how the last
  /// time's steps went.
  void _openLookHistory(Look look) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            final shown = _lookIn(language, look);
            return LookHistoryScreen(
              record: LookRecord(
                shown,
                _sessions.value.where((session) => session.lookId == look.id),
              ),
              products: _shownProducts(language),
              now: DateTime.now(),
              onAgain: () => _openSteps(routeContext, shown, from: 0, done: 0),
              onContinue: () => _goOn(routeContext, shown),
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
            );
          },
        ),
      ),
    );
  }

  /// "Devam et" on a look left halfway, over the screen of [context]: its
  /// next step when it is the look in progress, otherwise its page.
  void _goOn(BuildContext context, Look look) {
    if (_progress.value?.look.id == look.id) {
      _continue(context);
    } else {
      _openLook(look);
    }
  }

  /// [run] of [look] in the history, as a time done now, to the end or
  /// left halfway: in place of the look's last time when that one was left
  /// halfway and the run went on from it.
  void _log(Look look, LookRun run, {required bool continued}) {
    final sessions = [..._sessions.value];
    final last =
        sessions.lastIndexWhere((session) => session.lookId == look.id);
    final before = continued && last >= 0 && !sessions[last].finished
        ? sessions.removeAt(last)
        : null;
    _sessions.value = [
      ...sessions,
      sessionFromRun(look, run, DateTime.now(), before: before),
    ];
  }

  /// "Başla" on a saved look: its steps on the screen of [context], from
  /// where the user left off when it is the look in progress.
  void _start(BuildContext context, Look look) {
    final language = GlowStrings.of(context).language;
    final shown = _lookIn(language, look);
    final done = _doneOn(shown);
    final next = nextStepIndex(shown, _shownProducts(language), done);
    if (next == null) {
      _openSteps(context, shown, from: 0, done: 0);
    } else {
      _openSteps(context, shown, from: next, done: done);
    }
  }

  /// Steps finished on [look], as the page counts them; 0 unless it is the
  /// look in progress.
  int _doneOn(Look look) {
    final progress = _progress.value;
    return progress != null && look.id == progress.look.id
        ? progress.doneSteps
        : 0;
  }

  void _openLook(Look look) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            final shown = _lookIn(language, look);
            return LookDetailScreen(
              look: shown,
              products: _shownProducts(language),
              doneSteps: _doneOn(shown),
              onStart: (step) => _openSteps(
                routeContext,
                shown,
                from: step,
                done: _doneOn(shown),
              ),
              onRestart: () =>
                  _openSteps(routeContext, shown, from: 0, done: 0),
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
              saved: _saved.value.contains(shown.id),
              onSavedChanged: (saved) => _setSaved(shown, saved),
            );
          },
        ),
      ),
    );
  }

  /// The step screen over the screen of [context], or in its place when
  /// [replace], on [look] from step [from], [done] steps finished; on the
  /// user's face at once when [onFace]. Each step finished there becomes
  /// the page's progress; after the last one the page that closes the look
  /// takes its place. Left halfway, further than it opened, the run joins
  /// the history as a time left halfway.
  void _openSteps(
    BuildContext context,
    Look look, {
    required int from,
    required int done,
    bool onFace = false,
    bool replace = false,
  }) {
    final route = MaterialPageRoute<void>(
      builder: (routeContext) {
        final s = GlowStrings.of(routeContext);
        final shown = _lookIn(s.language, look);
        return StepScreen(
          look: shown,
          products: _shownProducts(s.language),
          startStep: from,
          doneSteps: done,
          startOnFace: onFace,
          onProgress: (doneSteps) => _progress.value =
              LookProgress(look: shown, doneSteps: doneSteps),
          onFinished: (run) =>
              _finish(routeContext, look, run, continued: done > 0),
          onStopped: (run) => _log(look, run, continued: done > 0),
        );
      },
    );
    final navigator = Navigator.of(context);
    if (replace) {
      navigator.pushReplacement(route);
    } else {
      navigator.push(route);
    }
  }

  /// The page that closes [look] after [run], in place of the step screen
  /// of [context]; the run joins the history, [continued] when it went on
  /// from where the user left off. A product added from the page shows
  /// there at once.
  void _finish(
    BuildContext context,
    Look look,
    LookRun run, {
    bool continued = false,
  }) {
    _log(look, run, continued: continued);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _products,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            void again() => _openSteps(
                  routeContext,
                  look,
                  from: 0,
                  done: 0,
                  onFace: true,
                  replace: true,
                );
            return LookFinishScreen(
              look: _lookIn(language, look),
              products: _shownProducts(language),
              run: run,
              onHome: _goHome,
              onAgain: again,
              onStartOnFace: again,
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
            );
          },
        ),
      ),
    );
  }

  /// "Ana sayfaya dön": every page over this one closes, on the home tab.
  void _goHome() {
    final route = _route;
    if (route != null) {
      Navigator.of(context).popUntil((other) => other == route);
    }
    _select(GlowTab.home);
  }

  /// The eye guide's "Adım adım çiz": the style's steps on the step screen.
  /// Practice, not the look in progress: finishing a step there does not
  /// move the home screen's "Kaldığın yer".
  void _practice(BuildContext context, Look look) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          final s = GlowStrings.of(routeContext);
          return StepScreen(
            look: look,
            products: _shownProducts(s.language),
            onFinished: (_) {
              Navigator.of(routeContext).pop();
              widget.say(s.lookFinished(look.name));
            },
          );
        },
      ),
    );
  }

  /// Home's "Devam et": the next step of the look in progress, or the
  /// look's page once every step the user can do is done.
  void _continue(BuildContext context) {
    final language = GlowStrings.of(context).language;
    final progress = _progressIn(language);
    if (progress == null) return;
    final next = nextStepIndex(
      progress.look,
      _shownProducts(language),
      progress.doneSteps,
    );
    if (next == null) {
      _openLook(progress.look);
    } else {
      _openSteps(
        context,
        progress.look,
        from: next,
        done: progress.doneSteps,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    _route = ModalRoute.of(context);

    return ListenableBuilder(
      listenable: _changes,
      builder: (context, _) {
        final looks = _looksIn(s.language);
        final products = _shownProducts(s.language);
        final progress = _progressIn(s.language);
        return switch (_tab) {
          GlowTab.looks => LooksScreen(
              looks: looks,
              products: products,
              progress: progress,
              onOpenLook: _openLook,
              onTabSelected: _select,
            ),
          GlowTab.products => ProductsScreen(
              products: products,
              looks: looks,
              onEdit: _edit,
              onTabSelected: _select,
            ),
          GlowTab.guide => GuideScreen(
              profile: mockFaceProfile,
              products: products,
              initialTopic: _guideTopic,
              onTopicChanged: (topic) => _guideTopic = topic,
              onTryOnFace: () => Navigator.of(context)
                  .push(_tryOnRoute(mockFaceProfile.faceShape)),
              onPractice: (look) => _practice(context, look),
              onAddProduct: (category) =>
                  _addProduct(context, category: category),
              onGuideFinished: widget.say,
              onTabSelected: _select,
            ),
          _ => HomeScreen(
              profile: mockFaceProfile,
              looks: looks,
              products: products,
              progress: progress,
              saved: _savedIn(s.language),
              onScan: () => Navigator.of(context).push(_rescanRoute()),
              onAddProduct: () => _addProduct(context),
              onContinue: () => _continue(context),
              onOpenLook: _openLook,
              onSeeAllLooks: () => _select(GlowTab.looks),
              onOpenSaved: _openSaved,
              onTabSelected: _select,
              onOpenHistory: _openHistory,
              onOpenSettings: () => _openSettings(
                context,
                language: widget.language,
                say: widget.say,
                onStartOver: widget.startOver,
                productCount: () => _products.value.length,
                progress: () => _progressIn(GlowStrings.of(context).language),
                history: () => _sessions.value,
                savedCount: () => _saved.value.length,
                onDeleteProducts: () => _products.value = const [],
                onDeleteProgress: () => _progress.value = null,
                onDeleteHistory: () => _sessions.value = const [],
                onDeleteSaved: () => _saved.value = const [],
              ),
            ),
        };
      },
    );
  }
}

class _ScreenTile extends StatelessWidget {
  const _ScreenTile({required this.title, required this.subtitle, this.onTap});

  final String title;
  final String subtitle;

  /// Opens the screen; null while the screen is not built yet.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = GlowStrings.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: GlowColors.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(subtitle, style: text.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (onTap == null)
                  Text(
                    _pick(s, 'henüz yok', 'not yet'),
                    style: text.labelSmall,
                  )
                else
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: GlowColors.inkMuted,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DataCard extends StatelessWidget {
  const _DataCard({required this.lines, this.isError = false});

  final List<String> lines;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: isError ? GlowColors.accentDeep : null,
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GlowColors.blush,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final line in lines) Text(line, style: style)],
      ),
    );
  }
}
