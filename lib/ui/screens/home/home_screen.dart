import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_plan.dart';
import '../../data/look_progress.dart';
import '../../data/look_text.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_nav_bar.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/look_pills.dart';
import '../../widgets/look_portrait.dart';
import '../../widgets/whole_words_text.dart';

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
    this.onOpenSettings,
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

  /// The gear next to the greeting. Without it there is no gear.
  final VoidCallback? onOpenSettings;

  static const _shownLooks = 4;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final progress = this.progress;
    final onOpenSettings = this.onOpenSettings;

    // The gear is 44 high to tap, taller than the greeting's line at normal
    // text size. The line keeps its place: the gear reaches into the padding
    // above it and the gap below, as on the canvas.
    final greeting = text.headlineMedium!;
    final greetingLine =
        MediaQuery.textScalerOf(context).scale(greeting.fontSize!) *
            (greeting.height ?? 1);
    final reach = onOpenSettings == null
        ? 0.0
        : math.max(0.0, (GlowRoundButton.size - greetingLine) / 2);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        // The page runs on behind the floating bar.
        extendBody: true,
        bottomNavigationBar: GlowFloatingNavBar(
          selected: GlowTab.home,
          onSelected: onTabSelected,
        ),
        body: SafeArea(
          bottom: false,
          child: Builder(
            // The scaffold gives the page a bottom padding as tall as the
            // bar and its margin, so the last cards can scroll clear of it.
            builder: (context) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                16 - reach,
                20,
                MediaQuery.paddingOf(context).bottom + 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: WholeWordsText(s.home.hello, style: greeting),
                      ),
                      if (onOpenSettings != null) ...[
                        const SizedBox(width: 12),
                        GlowRoundButton(
                          icon: GlowIconShape.settings,
                          tooltip: s.home.settings,
                          onPressed: onOpenSettings,
                          iconSize: 21,
                          strokeWidth: 1.7,
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: math.max(0, 4 - reach)),
                  _ProfileLine(profile: profile),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PillButton(
                        icon: GlowIconShape.scanFace,
                        label: s.home.scanFace,
                        onPressed: onScan,
                      ),
                      _PillButton(
                        icon: GlowIconShape.plus,
                        label: s.home.addProduct,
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
                    title: s.home.looksTitle,
                    onSeeAll: onSeeAllLooks,
                  ),
                  const SizedBox(height: 6),
                  if (looks.isEmpty)
                    Text(s.home.noLooks, style: text.bodyMedium)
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
    final s = GlowStrings.of(context);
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
            '${profile.faceShape.phrase(s)} · ${profile.eyeShape.phrase(s)} · '
            '${profile.skinType.phrase(s)}',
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
    final s = GlowStrings.of(context);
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
                      s.home.resumeTitle,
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
                          ? s.home.allStepsDone
                          : s.home.nextStep(next.category.label(s)),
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
                tooltip: s.home.resume,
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
                s.stepsProgress(progress.doneSteps, look.stepCount),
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
            child: WholeWordsText(title, style: text.titleLarge),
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
            child: Text(GlowStrings.of(context).home.seeAll),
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

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final onOpenLook = this.onOpenLook;

    // The cards' names are measured against the card's width, which the
    // rows of one height cannot tell them.
    return LayoutBuilder(
      builder: (context, constraints) {
        final nameWidth = (constraints.maxWidth - _gap) / 2 -
            _LookCard.padding.horizontal;

        Widget card(Look look) => _LookCard(
              look: look,
              missing: missingCategories(look, products),
              nameWidth: nameWidth,
              onTap: onOpenLook == null ? null : () => onOpenLook(look),
            );

        return Column(
          children: [
            for (var i = 0; i < looks.length; i += 2) ...[
              if (i > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: card(looks[i])),
                    const SizedBox(width: _gap),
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
      },
    );
  }
}

/// A look: the face wearing it, whether the user's products are enough,
/// its name and how long it takes.
class _LookCard extends StatelessWidget {
  const _LookCard({
    required this.look,
    required this.missing,
    required this.nameWidth,
    this.onTap,
  });

  /// Around the name and facts under the picture.
  static const padding = EdgeInsets.fromLTRB(12, 10, 12, 12);

  final Look look;

  /// Categories the user owns nothing in.
  final List<ProductCategory> missing;

  /// The room the look's name has, so a long word in it shrinks rather
  /// than breaks with large text.
  final double nameWidth;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: [look.name, lookFactsSpoken(s, look), readinessText(s, missing)]
          .join('. '),
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: glowCardShadow,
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
                          child: ReadinessPill(missing: missing.length),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WholeWordsText(
                        look.name,
                        style: text.titleMedium,
                        width: nameWidth,
                      ),
                      const SizedBox(height: 2),
                      Text(lookFacts(s, look), style: text.labelMedium),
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
