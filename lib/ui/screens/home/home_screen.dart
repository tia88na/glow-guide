import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_plan.dart';
import '../../data/look_progress.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_nav_bar.dart';
import '../../widgets/look_portrait.dart';

/// The main screen: where the user left off, two shortcuts, and the looks,
/// each drawn on the face. Design B ("Vitrin") on the canvas.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.looks,
    required this.products,
    this.progress,
    this.onScan,
    this.onAddProduct,
    this.onContinue,
    this.onOpenLook,
    this.onSeeAllLooks,
    this.onTabSelected,
  });

  final FaceProfile profile;

  /// Looks for the grid. The first four are shown; "Tümü" leads to all.
  final List<Look> looks;

  /// The user's products; each look card says how many it still needs.
  final List<UserProduct> products;

  /// The look the user left halfway. Without one there is no
  /// "Kaldığın yer" card.
  final LookProgress? progress;

  /// "Yüzünü tara".
  final VoidCallback? onScan;

  /// "Ürün ekle".
  final VoidCallback? onAddProduct;

  /// "Devam et" on the "Kaldığın yer" card.
  final VoidCallback? onContinue;

  /// A look card.
  final ValueChanged<Look>? onOpenLook;

  /// "Tümü" next to the looks.
  final VoidCallback? onSeeAllLooks;

  /// A tab of the bottom bar.
  final ValueChanged<GlowTab>? onTabSelected;

  static const _shownLooks = 4;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final progress = this.progress;
    // The bar floats 20 above the bottom edge, or just above the system's
    // gesture or button bar where that is taller.
    final barBottom =
        math.max(20.0, MediaQuery.paddingOf(context).bottom + 8);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        // The page runs on behind the floating bar. The bar sits in the
        // scaffold's bottom slot rather than over the page, so messages
        // (snack bars) open above it instead of covering it.
        extendBody: true,
        bottomNavigationBar: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, barBottom),
          child: GlowNavBar(
            selected: GlowTab.home,
            onSelected: onTabSelected,
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Builder(
            // The scaffold gives the page a bottom padding as tall as the
            // bar and its margin, so the last cards can scroll clear of it.
            builder: (context) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.paddingOf(context).bottom + 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Merhaba', style: text.headlineMedium),
                  const SizedBox(height: 4),
                  _ProfileLine(profile: profile),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PillButton(
                        icon: GlowIconShape.scanFace,
                        label: 'Yüzünü tara',
                        onPressed: onScan,
                      ),
                      _PillButton(
                        icon: GlowIconShape.plus,
                        label: 'Ürün ekle',
                        onPressed: onAddProduct,
                      ),
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 14),
                    _ResumeCard(progress: progress, onContinue: onContinue),
                  ],
                  const SizedBox(height: 14),
                  _SectionHeader(
                    title: 'Görünümler',
                    onSeeAll: onSeeAllLooks,
                  ),
                  const SizedBox(height: 6),
                  if (looks.isEmpty)
                    Text('Henüz görünüm yok.', style: text.bodyMedium)
                  else
                    _LookGrid(
                      looks: looks.take(_shownLooks).toList(),
                      products: products,
                      onOpenLook: onOpenLook,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Uzun oval yüz · Badem göz · Karma cilt" under the greeting.
class _ProfileLine extends StatelessWidget {
  const _ProfileLine({required this.profile});

  final FaceProfile profile;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          height: 1.4,
          color: GlowColors.inkFaint,
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1.5),
          child: GlowLineIcon(
            GlowIconShape.faceOval,
            size: 16,
            strokeWidth: 1.8,
            color: GlowColors.accentDeep,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '${profile.faceShape.phrase} · ${profile.eyeShape.phrase} · '
            '${profile.skinType.phrase}',
            style: style,
          ),
        ),
      ],
    );
  }
}

/// White pill with an icon, for the two shortcuts.
class _PillButton extends StatelessWidget {
  const _PillButton({required this.icon, required this.label, this.onPressed});

  final GlowIconShape icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.fromLTRB(14, 0, 16, 0),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlowLineIcon(
            icon,
            size: 18,
            strokeWidth: 1.8,
            color: GlowColors.accentDeep,
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}

/// Dark card with the look in progress, the next step and a round
/// "Devam et" button.
class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.progress, this.onContinue});

  final LookProgress progress;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final look = progress.look;
    final next = progress.nextStep;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GlowColors.night,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _FaceThumb(look: look),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kaldığın yer',
                      style: text.labelMedium?.copyWith(
                        color: GlowColors.onNightSoft,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      look.name,
                      style: text.titleLarge?.copyWith(
                        fontSize: 21,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      next == null
                          ? 'Bütün adımlar bitti'
                          : 'Sıradaki: ${next.category.label}',
                      style: text.bodyMedium?.copyWith(
                        fontSize: 13,
                        height: 1.35,
                        color: GlowColors.onNightSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                onPressed: onContinue,
                tooltip: 'Devam et',
                style: IconButton.styleFrom(
                  backgroundColor: GlowColors.primary,
                  foregroundColor: Colors.white,
                  fixedSize: const Size.square(48),
                ),
                icon: const GlowLineIcon(
                  GlowIconShape.arrowForward,
                  size: 20,
                  strokeWidth: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _ProgressTrack(fraction: progress.fraction)),
              const SizedBox(width: 10),
              Text(
                '${progress.doneSteps}/${look.stepCount}${_nbsp}adım',
                style: text.labelMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: GlowColors.onNightSoft,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The look's face in a circle with a thin light ring.
class _FaceThumb extends StatelessWidget {
  const _FaceThumb({required this.look});

  final Look look;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.22),
      ),
      child: ClipOval(
        child: LookPortrait(look: look, viewport: LookPortrait.faceViewport),
      ),
    );
  }
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 4,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Colors.white.withValues(alpha: 0.16)),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: fraction,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: GlowColors.progressOnNight,
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: text.titleLarge),
          ),
        ),
        // Shifted by its own padding, so the label lines up with the right
        // edge of the cards below.
        Transform.translate(
          offset: const Offset(8, 0),
          child: TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              foregroundColor: GlowColors.accentDeep,
              textStyle: text.titleMedium?.copyWith(fontSize: 14),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(48, 40),
            ),
            child: const Text('Tümü'),
          ),
        ),
      ],
    );
  }
}

/// Two columns; cards in a row share the height of the taller one.
class _LookGrid extends StatelessWidget {
  const _LookGrid({
    required this.looks,
    required this.products,
    this.onOpenLook,
  });

  final List<Look> looks;
  final List<UserProduct> products;
  final ValueChanged<Look>? onOpenLook;

  @override
  Widget build(BuildContext context) {
    final onOpenLook = this.onOpenLook;

    Widget card(Look look) => _LookCard(
          look: look,
          missing: missingCategories(look, products),
          onTap: onOpenLook == null ? null : () => onOpenLook(look),
        );

    return Column(
      children: [
        for (var i = 0; i < looks.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: card(looks[i])),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < looks.length
                      ? card(looks[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// No-break space: keeps a number and its unit on one line.
const _nbsp = ' ';

const _cardShadow = [
  BoxShadow(color: Color(0x0D261D1A), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x0F261D1A), blurRadius: 20, offset: Offset(0, 8)),
];

/// A look: the face wearing it, whether the user's products are enough,
/// its name and how long it takes.
class _LookCard extends StatelessWidget {
  const _LookCard({required this.look, required this.missing, this.onTap});

  final Look look;

  /// Categories the user owns nothing in.
  final List<ProductCategory> missing;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final minutes = estimatedMinutes(look);
    // A number stays on the line of its unit ("9 dk"), joined by a
    // no-break space.
    final facts = [
      look.difficulty.label,
      '${look.stepCount}${_nbsp}adım',
      if (minutes != null) '$minutes${_nbsp}dk',
    ].join(' · ');
    final spokenFacts = [
      look.difficulty.label,
      '${look.stepCount} adım',
      if (minutes != null) '$minutes dakika',
    ].join(', ');
    final readiness = missing.isEmpty
        ? 'Ürünlerin hazır'
        : '${missing.length} ürün eksik: '
            '${missing.map((category) => category.label).join(', ')}';

    return Semantics(
      button: true,
      label: [look.name, spokenFacts, readiness].join('. '),
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: _cardShadow,
        ),
        child: Material(
          color: GlowColors.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 170 / 124,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      LookPortrait(look: look),
                      Positioned(
                        left: 8,
                        top: 8,
                        right: 8,
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          child: _ReadinessPill(missing: missing.length),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(look.name, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(facts, style: text.labelMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Hazır" with a tick, or how many products are missing.
class _ReadinessPill extends StatelessWidget {
  const _ReadinessPill({required this.missing});

  final int missing;

  @override
  Widget build(BuildContext context) {
    final ready = missing == 0;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 11.5,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 9, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ready)
              const GlowLineIcon(
                GlowIconShape.check,
                size: 13,
                strokeWidth: 3,
                color: GlowColors.success,
              )
            else
              const SizedBox.square(
                dimension: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: GlowColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                ready ? 'Hazır' : '$missing$_nbspürün eksik',
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
