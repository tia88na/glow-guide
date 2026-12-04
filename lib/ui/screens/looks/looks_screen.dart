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
import '../../widgets/glow_filter_chip.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_nav_bar.dart';
import '../../widgets/look_pills.dart';
import '../../widgets/look_portrait.dart';
import '../../widgets/whole_words_text.dart';

/// Every look, one per row, with filters: what it gives, how long it takes
/// and what the user still needs for it. Design A ("Katalog") on the
/// canvas.
class LooksScreen extends StatefulWidget {
  const LooksScreen({
    super.key,
    required this.looks,
    required this.products,
    this.progress,
    this.onOpenLook,
    this.onTabSelected,
  });

  final List<Look> looks;

  /// The user's products; each look says what it still needs.
  final List<UserProduct> products;

  /// The look the user left halfway; its picture shows how far they got.
  final LookProgress? progress;

  /// A look's row.
  final ValueChanged<Look>? onOpenLook;

  /// A tab of the bottom bar.
  final ValueChanged<GlowTab>? onTabSelected;

  @override
  State<LooksScreen> createState() => _LooksScreenState();
}

class _LooksScreenState extends State<LooksScreen> {
  /// Looks under this many minutes are under "10 dk'dan kısa".
  static const _shortMinutes = 10;

  static const _all = 'all';

  /// Key of the chosen filter.
  var _selected = _all;

  /// The chips above the list, "Tümü" first. There is a difficulty chip for
  /// each difficulty some look has.
  List<_Filter> _filters(
    GlowStrings s,
    Map<String, List<ProductCategory>> missing,
  ) {
    final difficulties = {for (final look in widget.looks) look.difficulty};
    return [
      _Filter(_all, s.looks.filterAll, (_) => true),
      _Filter(
        'ready',
        s.ready,
        (look) => missing[look.id]!.isEmpty,
        icon: GlowIconShape.check,
      ),
      for (final difficulty in LookDifficulty.values)
        if (difficulties.contains(difficulty))
          _Filter(
            'difficulty-${difficulty.name}',
            difficulty.label(s),
            (look) => look.difficulty == difficulty,
          ),
      _Filter('short', s.looks.filterShorterThan(_shortMinutes), (look) {
        final minutes = estimatedMinutes(look);
        return minutes != null && minutes < _shortMinutes;
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final missing = {
      for (final look in widget.looks)
        look.id: missingCategories(look, widget.products),
    };
    final filters = _filters(s, missing);
    final filter = filters.firstWhere(
      (filter) => filter.key == _selected,
      orElse: () => filters.first,
    );
    final shown = widget.looks.where(filter.keeps).toList();
    final ready = missing.values.where((categories) => categories.isEmpty);
    final progress = widget.progress;
    final onOpenLook = widget.onOpenLook;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        // The page runs on behind the floating bar.
        extendBody: true,
        bottomNavigationBar: GlowFloatingNavBar(
          selected: GlowTab.looks,
          onSelected: widget.onTabSelected,
        ),
        body: SafeArea(
          bottom: false,
          child: Builder(
            builder: (context) => SingleChildScrollView(
              padding: EdgeInsets.only(
                top: 16,
                bottom: MediaQuery.paddingOf(context).bottom + 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // One word: with very large text it shrinks to the
                        // width instead of breaking in the middle.
                        Semantics(
                          header: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              s.looks.title,
                              style: text.headlineMedium,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.looks.countLine(widget.looks.length, ready.length),
                          style: text.bodyMedium?.copyWith(
                            fontSize: 13,
                            height: 1.4,
                            color: GlowColors.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  // The chips run to the screen edges and scroll sideways
                  // when they do not fit.
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        for (final (index, chip) in filters.indexed) ...[
                          if (index > 0) const SizedBox(width: 8),
                          GlowFilterChip(
                            label: chip.label,
                            icon: chip.icon,
                            selected: chip == filter,
                            onTap: () => setState(() => _selected = chip.key),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: shown.isEmpty
                        ? _NoMatch(
                            onShowAll: () => setState(() => _selected = _all),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (index, look) in shown.indexed) ...[
                                if (index > 0) const SizedBox(height: 10),
                                _LookRow(
                                  look: look,
                                  missing: missing[look.id]!,
                                  progress: progress?.look.id == look.id
                                      ? progress
                                      : null,
                                  onTap: onOpenLook == null
                                      ? null
                                      : () => onOpenLook(look),
                                ),
                              ],
                            ],
                          ),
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

/// A chip above the list and the looks it keeps.
class _Filter {
  const _Filter(this.key, this.label, this.keeps, {this.icon});

  final String key;
  final String label;
  final bool Function(Look look) keeps;
  final GlowIconShape? icon;
}

/// A look: its picture, name and description, how long it takes, and what
/// the user still needs for it.
class _LookRow extends StatelessWidget {
  const _LookRow({
    required this.look,
    required this.missing,
    this.progress,
    this.onTap,
  });

  final Look look;

  /// Categories the user owns nothing in.
  final List<ProductCategory> missing;

  /// Set when this is the look the user left halfway.
  final LookProgress? progress;

  final VoidCallback? onTap;

  /// Around the picture and the words.
  static const _padding = 10.0;

  /// Between the picture and the words.
  static const _gap = 14.0;

  /// After the words, at the row's end.
  static const _textEnd = 4.0;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final progress = this.progress;
    final spoken = [
      look.name,
      look.description,
      lookFactsSpoken(s, look),
      readinessText(s, missing),
      if (progress != null)
        s.stepsProgressSpoken(progress.doneSteps, look.stepCount),
    ].map(_withoutFullStop).where((part) => part.isNotEmpty).join('. ');

    // The name is measured against the room the picture leaves it, which
    // the row of one height cannot tell it.
    final content = LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: const EdgeInsets.all(_padding),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: _Thumbnail(look: look, progress: progress),
              ),
              const SizedBox(width: _gap),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    0,
                    3,
                    _textEnd,
                    3,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WholeWordsText(
                        look.name,
                        style: text.titleLarge?.copyWith(fontSize: 19),
                        width: constraints.maxWidth -
                            2 * _padding -
                            _Thumbnail.size.width -
                            _gap -
                            _textEnd,
                      ),
                      if (look.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          look.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            fontSize: 13,
                            height: 1.4,
                            color: GlowColors.inkFaint,
                          ),
                        ),
                      ],
                      // The facts sit at the bottom of the row, at least 8
                      // under the description.
                      const SizedBox(height: 8),
                      const Spacer(),
                      Text(lookFacts(s, look), style: text.labelMedium),
                      const SizedBox(height: 3),
                      _ReadinessLine(missing: missing),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // The row's words stay out of the screen reader's way; the label says
    // it all, and the ink well adds the tap and focus actions.
    return Semantics(
      button: true,
      label: spoken,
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
            child: ExcludeSemantics(child: content),
          ),
        ),
      ),
    );
  }

  static String _withoutFullStop(String part) {
    final trimmed = part.trim();
    return trimmed.endsWith('.')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}

/// The look's face on its colour, with how far the user got along the
/// bottom.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.look, this.progress});

  static const size = Size(104, 124);

  final Look look;
  final LookProgress? progress;

  @override
  Widget build(BuildContext context) {
    final progress = this.progress;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox.fromSize(
        size: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LookPortrait(look: look, viewport: LookPortrait.rowViewport),
            if (progress != null)
              Positioned(
                left: 6,
                right: 6,
                bottom: 6,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ProgressPill(
                      done: progress.doneSteps,
                      total: look.stepCount,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Eksik: Aydınlatıcı" after a terracotta dot, or "Ürünlerin hazır" after
/// a tick.
class _ReadinessLine extends StatelessWidget {
  const _ReadinessLine({required this.missing});

  final List<ProductCategory> missing;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final ready = missing.isEmpty;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        );

    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: ready ? 5 : 6),
              child: ready
                  ? const GlowLineIcon(
                      GlowIconShape.check,
                      size: 13,
                      strokeWidth: 3,
                      color: GlowColors.success,
                    )
                  : const SizedBox.square(
                      dimension: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: GlowColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
            ),
          ),
          TextSpan(
            text: ready
                ? s.productsReady
                : s.looks.missingLine([
                    for (final category in missing) category.label(s),
                  ]),
          ),
        ],
      ),
      style: style,
    );
  }
}

/// Shown when no look passes the chosen filter.
class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children: [
          Text(
            s.looks.noMatch,
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onShowAll,
            style: TextButton.styleFrom(
              foregroundColor: GlowColors.accentDeep,
              textStyle: text.titleMedium?.copyWith(fontSize: 14),
              minimumSize: const Size(48, 44),
            ),
            child: Text(s.looks.showAll),
          ),
        ],
      ),
    );
  }
}
