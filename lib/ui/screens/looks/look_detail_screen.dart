import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_plan.dart';
import '../../data/look_text.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/look_pills.dart';
import '../../widgets/look_portrait.dart';

/// One look: the face wearing it, the user's products it takes, and its
/// steps, with where the user left off. Design B ("Vitrin") on the canvas.
class LookDetailScreen extends StatelessWidget {
  const LookDetailScreen({
    super.key,
    required this.look,
    required this.products,
    this.doneSteps = 0,
    this.onStart,
    this.onRestart,
    this.onAddProduct,
  });

  final Look look;

  /// The user's products: the swatches, and which steps can be done.
  final List<UserProduct> products;

  /// Steps finished, from the first; 0 when the look is not started.
  final int doneSteps;

  /// The main button, with the index of the step to start from: the next
  /// step the user has a product for.
  final ValueChanged<int>? onStart;

  /// "Baştan başla", once the look is started.
  final VoidCallback? onRestart;

  /// The empty slot of a product the user owns nothing in.
  final ValueChanged<ProductCategory>? onAddProduct;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = doneSteps.clamp(0, look.stepCount);
    final next = nextStepIndex(look, products, done);
    final started = done > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        bottomNavigationBar: _ActionBar(
          started: started,
          next: next,
          onStart: onStart,
          onRestart: onRestart,
        ),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _BackButton(),
                      const SizedBox(height: 10),
                      _Hero(
                        look: look,
                        missing: missingCategories(look, products).length,
                        done: started ? done : null,
                      ),
                      const SizedBox(height: 14),
                      Semantics(
                        header: true,
                        child: Text(
                          look.name,
                          style: text.headlineMedium?.copyWith(fontSize: 28),
                        ),
                      ),
                      if (look.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(look.description, style: text.bodyMedium),
                      ],
                      const SizedBox(height: 8),
                      _Facts(look: look),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _ProductsSection(
                  look: look,
                  products: products,
                  onAddProduct: onAddProduct,
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _StepsSection(
                    look: look,
                    products: products,
                    done: done,
                    next: started ? next : null,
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

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.maybePop(context),
      tooltip: 'Geri',
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: GlowColors.surface,
        foregroundColor: GlowColors.ink,
        side: const BorderSide(color: GlowColors.outlineStrong),
      ),
      icon: const GlowLineIcon(
        GlowIconShape.arrowBack,
        size: 20,
        strokeWidth: 2,
      ),
    );
  }
}

/// The face wearing the look, wide, with how ready the user is and how far
/// they got.
class _Hero extends StatelessWidget {
  const _Hero({required this.look, required this.missing, this.done});

  final Look look;

  /// Categories the user owns nothing in.
  final int missing;

  /// Steps done; null when the look is not started.
  final int? done;

  @override
  Widget build(BuildContext context) {
    final done = this.done;

    return AspectRatio(
      aspectRatio: 350 / 240,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            LookPortrait(look: look, viewport: LookPortrait.heroViewport),
            Positioned(
              left: 12,
              top: 12,
              right: 12,
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ReadinessPill(missing: missing),
                    ),
                  ),
                  if (done != null) ...[
                    const SizedBox(width: 8),
                    ProgressPill(done: done, total: look.stepCount),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Difficulty, number of steps and time, each after a small icon.
class _Facts extends StatelessWidget {
  const _Facts({required this.look});

  final Look look;

  @override
  Widget build(BuildContext context) {
    final minutes = estimatedMinutes(look);

    return Semantics(
      label: lookFactsSpoken(look),
      excludeSemantics: true,
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          _Fact(GlowIconShape.difficulty, look.difficulty.label),
          _Fact(GlowIconShape.steps, '${look.stepCount}${nbsp}adım'),
          if (minutes != null) _Fact(GlowIconShape.clock, '$minutes${nbsp}dk'),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label);

  final GlowIconShape icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final style =
        Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 13);

    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 5),
              child: GlowLineIcon(
                icon,
                size: 15,
                strokeWidth: 1.8,
                color: GlowColors.inkFaint,
              ),
            ),
          ),
          TextSpan(text: label),
        ],
      ),
      style: style,
    );
  }
}

/// What the look takes, one category each, from the user's own products:
/// a swatch with the product's name and shade, or an empty slot to add one.
/// The empty slots come first, so what is missing is seen first.
class _ProductsSection extends StatelessWidget {
  const _ProductsSection({
    required this.look,
    required this.products,
    this.onAddProduct,
  });

  final Look look;
  final List<UserProduct> products;
  final ValueChanged<ProductCategory>? onAddProduct;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final onAddProduct = this.onAddProduct;

    // One entry per category, in step order.
    final entries = <(ProductCategory, UserProduct?)>[];
    final seen = <ProductCategory>{};
    for (final step in look.steps) {
      if (seen.add(step.category)) {
        entries.add((step.category, productForStep(step, products)));
      }
    }
    final owned = entries.where((entry) => entry.$2 != null).length;
    final summary = owned == entries.length
        ? 'Hepsi sende'
        : owned == 0
            ? 'Hiçbiri sende yok'
            : '${entries.length} üründen $owned tanesi sende';
    final ordered = [
      ...entries.where((entry) => entry.$2 == null),
      ...entries.where((entry) => entry.$2 != null),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Semantics(
                header: true,
                child: Text('Ürünlerin', style: text.titleMedium),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  summary,
                  textAlign: TextAlign.end,
                  style: text.labelMedium?.copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // The row runs to the screen edges and scrolls sideways.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, (category, product)) in ordered.indexed) ...[
                if (index > 0) const SizedBox(width: 8),
                if (product == null)
                  _MissingProduct(
                    category: category,
                    onAdd: onAddProduct == null
                        ? null
                        : () => onAddProduct(category),
                  )
                else
                  _OwnedProduct(product: product),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Width of a product in the row.
const _productWidth = 72.0;

TextStyle? _productNameStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 11.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        );

TextStyle? _productNoteStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 11,
          height: 1.3,
        );

/// Swatch for a product with no colour of its own.
const _noSwatch = Color(0xFFE6E0DC);

class _OwnedProduct extends StatelessWidget {
  const _OwnedProduct({required this.product});

  final UserProduct product;

  @override
  Widget build(BuildContext context) {
    final swatch = product.swatchColor;
    final shade = product.shade;

    return Semantics(
      label: [product.name, ?shade].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        width: _productWidth,
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: swatch == null ? _noSwatch : Color(swatch),
                border: Border.all(color: const Color(0x14261D1A)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              product.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _productNameStyle(context),
            ),
            if (shade != null)
              Text(
                shade,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _productNoteStyle(context),
              ),
          ],
        ),
      ),
    );
  }
}

/// A dashed empty circle with a plus: a category the user owns nothing in.
class _MissingProduct extends StatelessWidget {
  const _MissingProduct({required this.category, this.onAdd});

  final ProductCategory category;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final visuals = SizedBox(
      width: _productWidth,
      child: Column(
        children: [
          const SizedBox.square(
            dimension: 44,
            child: CustomPaint(
              painter: _DashedCirclePainter(
                color: GlowColors.primary,
                fill: GlowColors.surface,
              ),
              child: Center(
                child: GlowLineIcon(
                  GlowIconShape.plus,
                  size: 18,
                  strokeWidth: 2,
                  color: GlowColors.accentDeep,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            category.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _productNameStyle(context),
          ),
          Text(
            onAdd != null ? 'Ekle' : 'Yok',
            textAlign: TextAlign.center,
            style: _productNoteStyle(context)?.copyWith(
              fontWeight: FontWeight.w600,
              color: GlowColors.accentDeep,
            ),
          ),
        ],
      ),
    );

    // The words under the circle stay out of the screen reader's way; the
    // label says it all, and the ink well adds the tap and focus actions.
    return Semantics(
      button: onAdd != null,
      label: onAdd != null
          ? '${category.label} ekle'
          : '${category.label}: sende yok',
      child: InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(14),
        child: ExcludeSemantics(child: visuals),
      ),
    );
  }
}

enum _StepState {
  /// Finished.
  done,

  /// To do next, while the look is underway.
  next,

  /// Still to come.
  upcoming,

  /// The user owns nothing for it, so it is skipped.
  noProduct,
}

/// Every step of the look, with where the user left off.
class _StepsSection extends StatelessWidget {
  const _StepsSection({
    required this.look,
    required this.products,
    required this.done,
    this.next,
  });

  final Look look;
  final List<UserProduct> products;

  /// Steps finished, from the first.
  final int done;

  /// The step to do next while the look is underway; null otherwise.
  final int? next;

  _StepState _stateOf(int index, LookStep step) {
    if (productForStep(step, products) == null) return _StepState.noProduct;
    if (index < done) return _StepState.done;
    if (index == next) return _StepState.next;
    return _StepState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Adımlar', style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 6),
        for (final (index, step) in look.steps.indexed)
          _StepRow(
            number: index + 1,
            step: step,
            state: _stateOf(index, step),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.step,
    required this.state,
  });

  final int number;
  final LookStep step;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final seconds = step.estimatedSeconds;
    final isNext = state == _StepState.next;
    final faded = state == _StepState.done || state == _StepState.noProduct;

    final titleStyle = text.bodyMedium?.copyWith(
      fontSize: isNext ? 14.5 : 14,
      height: 1.3,
      fontWeight: state == _StepState.done ? FontWeight.w500 : FontWeight.w600,
      color: faded ? GlowColors.inkFaint : GlowColors.ink,
    );
    final timeStyle = text.labelMedium?.copyWith(
      fontWeight: isNext ? FontWeight.w600 : null,
      color: isNext ? GlowColors.ink : GlowColors.inkFaint,
    );
    final spoken = [
      '$number. adım',
      step.title,
      if (seconds != null) stepDurationSpoken(seconds),
      switch (state) {
        _StepState.done => 'bitti',
        _StepState.next => 'sıradaki',
        _StepState.upcoming => null,
        _StepState.noProduct => 'ürünün yok, atlanacak',
      },
    ].nonNulls.join(', ');

    // With large text the time joins the title's lines instead of keeping a
    // column of its own, so a long word gets the row's width and stays whole.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final time =
        seconds == null ? null : Text(stepDuration(seconds), style: timeStyle);

    Widget row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: isNext ? 48 : 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            _StepBadge(number: number, state: state),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(step.title, style: titleStyle),
                  if (isNext)
                    const _Tag(
                      'Sıradaki',
                      background: GlowColors.blushSoft,
                      foreground: GlowColors.accentDeep,
                    ),
                  if (state == _StepState.noProduct)
                    const _Tag(
                      'Ürünün yok',
                      background: GlowColors.divider,
                      foreground: GlowColors.inkSoft,
                    ),
                  if (stacked && time != null) time,
                ],
              ),
            ),
            if (!stacked && time != null) ...[
              const SizedBox(width: 10),
              time,
            ],
          ],
        ),
      ),
    );
    if (isNext) {
      row = DecoratedBox(
        decoration: BoxDecoration(
          color: GlowColors.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: glowCardShadow,
        ),
        child: row,
      );
    }

    return Semantics(label: spoken, excludeSemantics: true, child: row);
  }
}

/// The step's number in a circle: a tick once done, terracotta when next,
/// dashed when the user owns nothing for it.
class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.number, required this.state});

  final int number;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    // Grows with the text size, so a large number still fits.
    final size = MediaQuery.textScalerOf(context).scale(26).clamp(26.0, 40.0);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 12.5,
          height: 1,
          fontWeight: FontWeight.w700,
        );
    Text numberText(Color color) =>
        Text('$number', style: style?.copyWith(color: color));

    final Widget badge = switch (state) {
      _StepState.done => const DecoratedBox(
          decoration: BoxDecoration(
            color: GlowColors.success,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: GlowLineIcon(
              GlowIconShape.check,
              size: 13,
              strokeWidth: 3,
              color: Colors.white,
            ),
          ),
        ),
      _StepState.next => DecoratedBox(
          decoration: const BoxDecoration(
            color: GlowColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(child: numberText(Colors.white)),
        ),
      _StepState.upcoming => DecoratedBox(
          decoration: BoxDecoration(
            color: GlowColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: GlowColors.outlineStrong),
          ),
          child: Center(child: numberText(GlowColors.ink)),
        ),
      _StepState.noProduct => CustomPaint(
          painter: const _DashedCirclePainter(
            color: GlowColors.inkMuted,
            dashes: 12,
          ),
          child: Center(child: numberText(GlowColors.inkFaint)),
        ),
    };

    return SizedBox.square(dimension: size, child: badge);
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.background, required this.foreground});

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontSize: 11,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
        ),
      ),
    );
  }
}

/// White bar along the bottom: start or go on with the look, or start over.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.started,
    required this.next,
    this.onStart,
    this.onRestart,
  });

  final bool started;

  /// The step to start from; null when no step is left that the user has
  /// a product for.
  final int? next;

  final ValueChanged<int>? onStart;
  final VoidCallback? onRestart;

  @override
  Widget build(BuildContext context) {
    final next = this.next;
    final onStart = this.onStart;
    final bottom = math.max(24.0, MediaQuery.paddingOf(context).bottom + 12);
    // Past 1.3× text the two buttons no longer fit side by side.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    final VoidCallback? start =
        onStart == null || next == null ? null : () => onStart(next);
    final Widget primary;
    final bool showRestart;
    if (!started) {
      primary = FilledButton(
        onPressed: start,
        child: const _LabelWithArrow('Başla'),
      );
      showRestart = false;
    } else if (next == null) {
      // Every step the user can do is done.
      primary = FilledButton(
        onPressed: onRestart,
        child: const Text('Baştan başla'),
      );
      showRestart = false;
    } else {
      primary = FilledButton(
        onPressed: start,
        child: _LabelWithArrow('${next + 1}. adımdan devam et'),
      );
      showRestart = true;
    }
    final restart = OutlinedButton(
      onPressed: onRestart,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 18),
      ),
      child: const Text('Baştan başla'),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: GlowColors.surface,
        border: Border(top: BorderSide(color: GlowColors.outline)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0F261D1A),
            blurRadius: 24,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottom),
        child: stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  primary,
                  if (showRestart) ...[const SizedBox(height: 8), restart],
                ],
              )
            : Row(
                children: [
                  if (showRestart) ...[restart, const SizedBox(width: 10)],
                  Expanded(child: primary),
                ],
              ),
      ),
    );
  }
}

class _LabelWithArrow extends StatelessWidget {
  const _LabelWithArrow(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        const SizedBox(width: 8),
        const GlowLineIcon(GlowIconShape.arrowForward, size: 18, strokeWidth: 2),
      ],
    );
  }
}

/// A circle drawn as a dashed line, over an optional fill.
class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({
    required this.color,
    this.fill,
    this.dashes = 16,
  });

  final Color color;
  final Color? fill;
  final int dashes;

  static const _strokeWidth = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_strokeWidth / 2);
    final fill = this.fill;
    if (fill != null) canvas.drawOval(rect, Paint()..color = fill);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    final sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, line);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.fill != fill ||
      oldDelegate.dashes != dashes;
}
