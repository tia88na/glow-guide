import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../data/labels.dart';
import '../data/look_plan.dart';
import '../data/look_progress.dart';
import '../data/look_repository.dart';
import '../data/mock_data.dart';
import '../screens/home/home_screen.dart';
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
      ('Ana ekran', 'Kaldığın yer, görünümler, kısayollar', _openHome),
      ('Görünümler', 'Liste, filtre, görünüm ayrıntısı', null),
      ('Ürünlerim', 'Kategoriye göre ürünler, ara, ekle, çıkar', null),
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

  /// The bundled looks and the mock ones, Clean Girl left at its third
  /// step.
  Future<void> _openHome() async {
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
        builder: (routeContext) => HomeScreen(
          profile: mockFaceProfile,
          looks: looks,
          products: mockProducts,
          progress: LookProgress(look: started, doneSteps: 2),
          onScan: () => _say('Kamera henüz bağlı değil.'),
          onAddProduct: () => _say('Ürün ekleme henüz yok.'),
          onContinue: () => _say('Adım ekranı henüz yok.'),
          onOpenLook: (look) => _say('${look.name}: ayrıntı henüz yok.'),
          onSeeAllLooks: () => _say('Görünüm listesi henüz yok.'),
          onTabSelected: (tab) {
            if (tab != GlowTab.home) _say('${tab.label} henüz yok.');
          },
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
