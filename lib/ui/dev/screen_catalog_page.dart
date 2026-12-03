import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../data/labels.dart';
import '../data/look_plan.dart';
import '../data/look_progress.dart';
import '../data/look_repository.dart';
import '../data/mock_data.dart';
import '../data/product_list.dart';
import '../screens/home/home_screen.dart';
import '../screens/looks/look_detail_screen.dart';
import '../screens/looks/looks_screen.dart';
import '../screens/products/product_sheet.dart';
import '../screens/products/products_screen.dart';
import '../screens/scan_result/scan_result_screen.dart';
import '../theme/glow_colors.dart';
import '../widgets/glow_nav_bar.dart';

/// Developer menu: opens each screen on its own, without the camera, and
/// checks that the mock data loads. Not part of the product.
class ScreenCatalogPage extends StatefulWidget {
  const ScreenCatalogPage({super.key});

  @override
  State<ScreenCatalogPage> createState() => _ScreenCatalogPageState();
}

class _ScreenCatalogPageState extends State<ScreenCatalogPage> {
  late final Future<List<Look>> _looks = LookRepository().loadAll();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // Screens of the UI package, in HANDOFF order. A screen gets its opener
    // here once it is built.
    final screens = <(String, String, VoidCallback?)>[
      ('Yüz tarama sonucu', 'Yüz profili, iki öneri, devam', _openScanResult),
      (
        'Ana ekran',
        'Kaldığın yer, görünümler, kısayollar',
        () => _openTabs(GlowTab.home),
      ),
      (
        'Görünümler',
        'Liste, filtre, görünüm ayrıntısı',
        () => _openTabs(GlowTab.looks),
      ),
      (
        'Ürünlerim',
        'Bölgelere göre ürünler, ara, ekle, çıkar',
        () => _openTabs(GlowTab.products),
      ),
      ('Adım ekranı', 'Adım adım uygulama, yüz alanı', null),
      ('Göz rehberi', 'Göz tipi, eyeliner stilleri, oranlar', null),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text('GlowGuide', style: text.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Geliştirici menüsü: ekranlar kamerasız, örnek verilerle açılır.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 20),
            for (final (title, subtitle, open) in screens)
              _ScreenTile(title: title, subtitle: subtitle, onTap: open),
            const SizedBox(height: 24),
            Text('Veri kontrolü', style: text.titleMedium),
            const SizedBox(height: 8),
            FutureBuilder<List<Look>>(
              future: _looks,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _DataCard(
                    lines: ['Görünümler okunamadı:', '${snapshot.error}'],
                    isError: true,
                  );
                }
                final looks = snapshot.data;
                if (looks == null) {
                  return const _DataCard(lines: ['Görünümler okunuyor…']);
                }
                return _DataCard(lines: _summary(looks));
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
        builder: (routeContext) => ScanResultScreen(
          profile: mockFaceProfile,
          onRescan: () => _say('Kamera henüz bağlı değil.'),
          onContinue: (profile) {
            Navigator.of(routeContext).pop();
            _say('Devam edilen profil: ${_profileLine(profile)}');
          },
        ),
      ),
    );
  }

  /// The main screens on [tab], with the bundled looks and the mock ones,
  /// Clean Girl left at its third step.
  Future<void> _openTabs(GlowTab tab) async {
    final List<Look> bundled;
    try {
      bundled = await _looks;
    } on Object {
      _say('Görünümler okunamadı.');
      return;
    }
    if (!mounted) return;
    final looks = [...bundled, ...mockExtraLooks];
    final started = looks.firstWhere(
      (look) => look.id == 'clean_girl',
      orElse: () => looks.first,
    );

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => _MainTabs(
          initialTab: tab,
          looks: looks,
          progress: LookProgress(look: started, doneSteps: 2),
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

  List<String> _summary(List<Look> looks) {
    return [
      'Yüz profili: ${_profileLine(mockFaceProfile)}',
      'Ürünler: ${mockProducts.length}',
      'Görünümler: ${looks.length} dosyadan, '
          '${mockExtraLooks.length} örnek',
      for (final look in [...looks, ...mockExtraLooks]) _lookLine(look),
    ];
  }

  String _profileLine(FaceProfile profile) =>
      '${profile.faceShape.label} · ${profile.eyeShape.label} · '
      '${profile.skinType.label} · ${profile.undertone.label}';

  String _lookLine(Look look) {
    final doable = look.stepCount - missingSteps(look, mockProducts).length;
    final toBuy = missingCategories(look, mockProducts);
    final missingText = toBuy.isEmpty
        ? ''
        : ' · eksik: ${toBuy.map((category) => category.label).join(', ')}';
    return '${look.name} (${look.difficulty.label}): ${look.stepCount} adım, '
        '$doable tanesi elindeki ürünlerle$missingText';
  }
}

/// The home, looks and products screens as the tabs of one page, so the
/// bottom bar and "Tümü" move between them, and a look opens its page. The
/// products start as the mock ones; adding or removing one shows at once on
/// every screen, the open look's page included. Tabs and actions that have
/// no screen yet say so in a message.
class _MainTabs extends StatefulWidget {
  const _MainTabs({
    required this.initialTab,
    required this.looks,
    required this.progress,
    required this.say,
  });

  final GlowTab initialTab;
  final List<Look> looks;
  final LookProgress progress;

  /// Shows a message.
  final ValueChanged<String> say;

  @override
  State<_MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<_MainTabs> {
  late GlowTab _tab = widget.initialTab;

  /// The user's products, shared by every screen of the page.
  final _products = ValueNotifier<List<UserProduct>>(mockProducts);

  @override
  void dispose() {
    _products.dispose();
    super.dispose();
  }

  void _select(GlowTab tab) {
    switch (tab) {
      case GlowTab.home:
      case GlowTab.looks:
      case GlowTab.products:
        setState(() => _tab = tab);
      case GlowTab.eyeGuide:
        widget.say('${tab.label} henüz yok.');
    }
  }

  void _edit(ProductListEdit edit) => _products.value = edit(_products.value);

  /// The add sheet over the screen of [context], from the home screen's
  /// shortcut or a look's empty product slot.
  Future<void> _addProduct(
    BuildContext context, {
    ProductCategory? category,
  }) async {
    final product = await showAddProductSheet(
      context: context,
      looks: widget.looks,
      products: _products.value,
      category: category,
    );
    if (product == null) return;
    _edit(addProduct(product));
    widget.say('${product.name} eklendi');
  }

  void _openLook(Look look) {
    final progress = widget.progress;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ValueListenableBuilder(
          valueListenable: _products,
          builder: (context, products, _) => LookDetailScreen(
            look: look,
            products: products,
            doneSteps: look.id == progress.look.id ? progress.doneSteps : 0,
            onStart: (step) =>
                widget.say('Adım ekranı henüz yok (${step + 1}. adım).'),
            onRestart: () => widget.say('Adım ekranı henüz yok.'),
            onAddProduct: (category) =>
                _addProduct(routeContext, category: category),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _products,
      builder: (context, products, _) => switch (_tab) {
        GlowTab.looks => LooksScreen(
            looks: widget.looks,
            products: products,
            progress: widget.progress,
            onOpenLook: _openLook,
            onTabSelected: _select,
          ),
        GlowTab.products => ProductsScreen(
            products: products,
            looks: widget.looks,
            onEdit: _edit,
            onTabSelected: _select,
          ),
        _ => HomeScreen(
            profile: mockFaceProfile,
            looks: widget.looks,
            products: products,
            progress: widget.progress,
            onScan: () => widget.say('Kamera henüz bağlı değil.'),
            onAddProduct: () => _addProduct(context),
            onContinue: () => widget.say('Adım ekranı henüz yok.'),
            onOpenLook: _openLook,
            onSeeAllLooks: () => _select(GlowTab.looks),
            onTabSelected: _select,
          ),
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
                  Text('henüz yok', style: text.labelSmall)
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
