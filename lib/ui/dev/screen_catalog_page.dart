import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../data/labels.dart';
import '../data/look_plan.dart';
import '../data/look_progress.dart';
import '../data/look_repository.dart';
import '../data/mock_data.dart';
import '../data/product_list.dart';
import '../l10n/glow_strings.dart';
import '../screens/eye_guide/eye_guide_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/looks/look_detail_screen.dart';
import '../screens/looks/looks_screen.dart';
import '../screens/products/product_sheet.dart';
import '../screens/products/products_screen.dart';
import '../screens/scan_result/scan_result_screen.dart';
import '../screens/settings/language_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/step/step_screen.dart';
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
          'Kaldığın yer, görünümler, kısayollar',
          'Where you left off, looks, shortcuts',
        ),
        () => _openTabs(GlowTab.home),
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
        t('Göz rehberi', 'Eye guide'),
        t(
          'Göz tipi, eyeliner stilleri, oranlar',
          'Eye shape, eyeliner styles, proportions',
        ),
        () => _openTabs(GlowTab.eyeGuide),
      ),
      (
        t('Ayarlar', 'Settings'),
        t('Yüzün, dil, sürüm', 'Your face, language, version'),
        () => _openSettings(context, language: widget.language, say: _say),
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
            onRescan: () => _say(s.cameraNotConnected),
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
  /// the mock products.
  Future<void> _openStepScreen() async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          final s = GlowStrings.of(routeContext);
          final look = _cleanGirl([...bundled, ...mockExtraLooks(s.language)]);
          return StepScreen(
            look: look,
            products: mockProducts(s.language),
            startStep: 2,
            doneSteps: 2,
            onFinished: () => _say(s.lookFinished(look.name)),
          );
        },
      ),
    );
  }

  /// The main screens on [tab], with the bundled looks and the mock ones,
  /// Clean Girl left at its third step.
  Future<void> _openTabs(GlowTab tab) async {
    final bundled = await _bundledLooks();
    if (bundled == null || !mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => _MainTabs(
          initialTab: tab,
          bundled: bundled,
          language: widget.language,
          say: _say,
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

/// The settings page over the screen of [context], with the language page
/// and the face profile behind its rows. The language picked there goes to
/// [language], which the app listens to.
void _openSettings(
  BuildContext context, {
  required ValueNotifier<GlowLanguage?> language,
  required ValueChanged<String> say,
}) {
  final navigator = Navigator.of(context);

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
            profile: mockFaceProfile,
            onRescan: () =>
                say(GlowStrings.of(routeContext).cameraNotConnected),
            onContinue: (_) => Navigator.of(routeContext).pop(),
          ),
        ),
      );

  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => ValueListenableBuilder<GlowLanguage?>(
        valueListenable: language,
        builder: (context, picked, _) => SettingsScreen(
          profile: mockFaceProfile,
          language: picked,
          appVersion: _appVersion,
          onOpenProfile: openProfile,
          onRescan: () => say(GlowStrings.of(context).cameraNotConnected),
          onOpenLanguage: openLanguage,
        ),
      ),
    ),
  );
}

/// The home, looks, products and eye guide screens as the tabs of one page,
/// so the bottom bar and "Tümü" move between them, a look opens its page,
/// and its steps open the step screen, as do a style's steps in the eye
/// guide. The gear on the home screen opens the settings. The products
/// start as the mock ones; adding or removing one shows at once on every
/// screen, the open look's page included. So do the steps finished on the
/// step screen, and a language picked in the settings. Actions that have
/// no screen yet say so in a message.
class _MainTabs extends StatefulWidget {
  const _MainTabs({
    required this.initialTab,
    required this.bundled,
    required this.language,
    required this.say,
  });

  final GlowTab initialTab;

  /// The looks bundled with the app; the mock ones are added in the app's
  /// language.
  final List<Look> bundled;

  final ValueNotifier<GlowLanguage?> language;

  /// Shows a message.
  final ValueChanged<String> say;

  @override
  State<_MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<_MainTabs> {
  late GlowTab _tab = widget.initialTab;

  /// The user's products, shared by every screen of the page. A mock one
  /// the user has not changed is shown in the app's language (see
  /// [_shownProducts]).
  final _products =
      ValueNotifier<List<UserProduct>>(mockProducts(GlowLanguage.tr));

  /// The look in progress and how far the user got; moves on as steps are
  /// finished on the step screen.
  late final _progress = ValueNotifier<LookProgress>(
    LookProgress(look: _cleanGirl(widget.bundled), doneSteps: 2),
  );

  late final _changes = Listenable.merge([_products, _progress]);

  final _looks = <GlowLanguage, List<Look>>{};

  @override
  void dispose() {
    _products.dispose();
    _progress.dispose();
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

  LookProgress _progressIn(GlowLanguage language) {
    final progress = _progress.value;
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

  /// Steps finished on [look], as the page counts them; 0 unless it is the
  /// look in progress.
  int _doneOn(Look look) {
    final progress = _progress.value;
    return look.id == progress.look.id ? progress.doneSteps : 0;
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
            );
          },
        ),
      ),
    );
  }

  /// The step screen over the screen of [context], on [look] from step
  /// [from], [done] steps finished. Each step finished there becomes the
  /// page's progress.
  void _openSteps(
    BuildContext context,
    Look look, {
    required int from,
    required int done,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          final s = GlowStrings.of(routeContext);
          final shown = _lookIn(s.language, look);
          return StepScreen(
            look: shown,
            products: _shownProducts(s.language),
            startStep: from,
            doneSteps: done,
            onProgress: (doneSteps) => _progress.value =
                LookProgress(look: shown, doneSteps: doneSteps),
            onFinished: () => widget.say(s.lookFinished(shown.name)),
          );
        },
      ),
    );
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
            onFinished: () => widget.say(s.lookFinished(look.name)),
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
          GlowTab.eyeGuide => EyeGuideScreen(
              profile: mockFaceProfile,
              onPractice: (look) => _practice(context, look),
              onTabSelected: _select,
            ),
          _ => HomeScreen(
              profile: mockFaceProfile,
              looks: looks,
              products: products,
              progress: progress,
              onScan: () => widget.say(s.cameraNotConnected),
              onAddProduct: () => _addProduct(context),
              onContinue: () => _continue(context),
              onOpenLook: _openLook,
              onSeeAllLooks: () => _select(GlowTab.looks),
              onTabSelected: _select,
              onOpenSettings: () => _openSettings(
                context,
                language: widget.language,
                say: widget.say,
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
