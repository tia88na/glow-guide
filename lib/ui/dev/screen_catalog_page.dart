import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../app/face_flow.dart';
import '../../app/main_shell.dart';
import '../../app/settings_flow.dart';
import '../../models/look.dart';
import '../data/face_scan_progress.dart';
import '../data/labels.dart';
import '../data/look_plan.dart';
import '../data/look_progress.dart';
import '../data/look_run.dart';
import '../data/look_repository.dart';
import '../data/mock_data.dart';
import '../l10n/glow_strings.dart';
import '../screens/finish/look_finish_screen.dart';
import '../screens/products/product_sheet.dart';
import '../screens/step/step_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../theme/glow_colors.dart';
import '../widgets/glow_nav_bar.dart';
import 'sample_scan.dart';
import 'scan_probe.dart';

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

  /// The values the menu's tabs and settings share, made the first time a
  /// tile needs them: the menu's language, the sample face, the mock products,
  /// Smokey Eye left after its fourth step, the mock saved looks and the
  /// mock history. With no store, nothing done in the menu is kept.
  AppState? _mockState;

  AppState _mock(List<Look> bundled) {
    final state = _mockState ??= AppState(
      bundled: bundled,
      language: widget.language,
      profile: mockFaceProfile,
      products: mockProducts(GlowLanguage.tr),
      progress: LookProgress(
        look: mockExtraLooks(GlowLanguage.tr)
            .firstWhere((look) => look.id == 'smokey_eye'),
        doneSteps: 4,
      ),
      saved: mockSavedLooks,
      sessions: mockSessions(DateTime.now()),
    );
    // The face deleted on the data page: the tabs and the settings need
    // one, so the sample face comes back; the rest stays as it was left.
    state.profile.value ??= mockFaceProfile;
    return state;
  }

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
        () => _openTabs(GlowTab.home, andOpen: (shell) => shell.openSaved()),
      ),
      (
        t('Yaptıklarım', 'History'),
        t(
          'Haftalar, görünümlerin; bir görünümün süresi ve adımları',
          'Weeks, your looks; a look’s times and steps',
        ),
        () => _openTabs(
              GlowTab.home,
              andOpen: (shell) => shell.openHistory(),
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
          'Karşılama, kamera izni, canlı tarama',
          'Welcome, camera permission, live scan',
        ),
        _startOver,
      ),
      (
        t('Yüz tarama', 'Face scan'),
        t(
          'Canlı kamera: yüzünü okur',
          'Live camera: reads your face',
        ),
        () => Navigator.of(context).push(scanRoute(onSaved: _sayProfile)),
      ),
      (
        t('Yüz tarama: örnek', 'Face scan: sample'),
        t(
          'Yüz gerekmez: özellikler sırayla, az ışık',
          'No face needed: traits one by one, low light',
        ),
        _openSampleScan,
      ),
      (
        t('Tarama ölçüleri', 'Scan measures'),
        t(
          'Canlı kamera: renk noktaları, oranlar, eşikler',
          'Live camera: colour points, ratios, thresholds',
        ),
        _openScanProbe,
      ),
      (
        t('Yüzünü kur', 'Build your face'),
        t(
          'Kendim seçeyim: dört özelliği elle seç',
          'Pick it myself: the four traits by hand',
        ),
        () => Navigator.of(context).push(
              builderRoute(const FaceScanProgress(), onSaved: _sayProfile),
            ),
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

  void _openScanResult() => Navigator.of(context)
      .push(resultRoute(mockFaceProfile, onSaved: _sayProfile));

  /// The scan screen on sample progress, to look at it with no face in
  /// front of the camera; then the result, or the builder, in its place.
  void _openSampleScan() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SampleScan(
          onDone: (profile) => Navigator.of(routeContext)
              .pushReplacement(resultRoute(profile, onSaved: _sayProfile)),
          onPickMyself: (found) => Navigator.of(routeContext)
              .pushReplacement(builderRoute(found, onSaved: _sayProfile)),
        ),
      ),
    );
  }

  /// The live scan's numbers on the camera, each next to its threshold:
  /// for the phone checks and for tuning the scan.
  void _openScanProbe() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ScanProbeScreen()),
      );

  /// "Devam et" at the end of the menu's face pages: the menu keeps no
  /// face, so it says the one the user went on with.
  void _sayProfile(FaceProfile profile) {
    final s = GlowStrings.of(context);
    _say(
      _pick(s, 'Devam edilen profil: ', 'Going on with: ') +
          _profileLine(s, profile),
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
  /// sil": "Kamerayı aç" runs the live scan, "Kamerasız devam et" opens
  /// "Yüzünü kur" to pick the traits by hand.
  void _openWelcome() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => WelcomeScreen(
          onOpenCamera: () => Navigator.of(routeContext)
              .push(scanRoute(onSaved: _sayProfile)),
          onContinueWithoutCamera: () => Navigator.of(routeContext).push(
            builderRoute(const FaceScanProgress(), onSaved: _sayProfile),
          ),
        ),
      ),
    );
  }

  /// The settings from the menu, on the menu's shared values: what is
  /// deleted on the data page stays deleted until the menu restarts, but
  /// for the face, which comes back as the sample one (see [_mock]).
  Future<void> _openMenuSettings() async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;
    openSettings(context, state: _mock(bundled), say: _say);
  }

  /// Every page over the menu closes, and the app's first screen opens, as
  /// it does after "Tüm verilerimi sil".
  void _startOver() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _openWelcome();
  }

  /// The main screens on [tab], on the menu's shared values; then, when
  /// given, [andOpen] opens a page over them.
  Future<void> _openTabs(
    GlowTab tab, {
    void Function(MainShellState shell)? andOpen,
  }) async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;
    final state = _mock(bundled);

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => MainShell(
          state: state,
          initialTab: tab,
          say: _say,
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
