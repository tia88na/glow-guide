import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_plan.dart';
import '../../data/look_text.dart';
import '../../data/product_catalog.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/dashed_circle.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/look_pills.dart';
import '../../widgets/look_portrait.dart';
import '../../widgets/look_step_row.dart';
import '../../widgets/product_swatch.dart';
import '../../widgets/save_heart_button.dart';
import '../../widgets/text_measure.dart';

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
    this.saved = false,
    this.onSavedChanged,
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

  /// Whether the user saved the look: the heart at the top, filled.
  final bool saved;

  /// The heart, with whether the look is saved after the tap. Without it
  /// there is no heart.
  final ValueChanged<bool>? onSavedChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = doneSteps.clamp(0, look.stepCount);
    final next = nextStepIndex(look, products, done);
    final started = done > 0;
    final onSavedChanged = this.onSavedChanged;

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
                      Row(
                        children: [
                          const GlowBackButton(),
                          const Spacer(),
                          if (onSavedChanged != null)
                            SaveHeartButton(
                              saved: saved,
                              onPressed: () => onSavedChanged(!saved),
                            ),
                        ],
                      ),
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
    final s = GlowStrings.of(context);
    final minutes = estimatedMinutes(look);

    return Semantics(
      label: lookFactsSpoken(s, look),
      excludeSemantics: true,
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          _Fact(GlowIconShape.difficulty, look.difficulty.label(s)),
          _Fact(GlowIconShape.steps, s.steps(look.stepCount)),
          if (minutes != null)
            _Fact(GlowIconShape.clock, s.minutesShort(minutes)),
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
    final s = GlowStrings.of(context);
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
    final summary = s.looks.productsOwned(owned, entries.length);
    final ordered = [
      ...entries.where((entry) => entry.$2 == null),
      ...entries.where((entry) => entry.$2 != null),
    ];
    final width = _productWidthFor(context, s, entries, canAdd: onAddProduct != null);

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
                child: Text(s.looks.productsTitle, style: text.titleMedium),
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
                    width: width,
                    onAdd: onAddProduct == null
                        ? null
                        : () => onAddProduct(category),
                  )
                else
                  _OwnedProduct(product: product, width: width),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Width of a product in the row, unless a word needs more.
const _productWidth = 72.0;

/// The width every product in the row gets: [_productWidth], or the room
/// the widest word under a product needs, as "Highlighter" does with large
/// text, so no word is cut in two. A word of the user's own wider than
/// twice [_productWidth] still breaks.
double _productWidthFor(
  BuildContext context,
  GlowStrings s,
  List<(ProductCategory, UserProduct?)> entries, {
  required bool canAdd,
}) {
  final base = DefaultTextStyle.of(context).style;
  final name = base.merge(_productNameStyle(context));
  final note = base.merge(_productNoteStyle(context));
  final words = [
    for (final (category, product) in entries)
      if (product == null) ...[
        (category.label(s), name),
        (
          canAdd ? s.looks.add : s.looks.notOwned,
          note.copyWith(fontWeight: FontWeight.w600),
        ),
      ] else ...[
        (product.displayName(s), name),
        if (product.displayShade(s) case final shade?) (shade, note),
      ],
  ];
  final widest = words.fold(
    0.0,
    (widest, word) => math.max(widest, widestWord(context, word.$1, word.$2)),
  );
  return (widest.ceilToDouble() + 1).clamp(_productWidth, 2 * _productWidth);
}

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

class _OwnedProduct extends StatelessWidget {
  const _OwnedProduct({required this.product, required this.width});

  final UserProduct product;
  final double width;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final name = product.displayName(s);
    final shade = product.displayShade(s);

    return Semantics(
      label: [name, ?shade].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            ProductSwatch(argb: product.swatchColor, size: 44),
            const SizedBox(height: 6),
            Text(
              name,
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
  const _MissingProduct({
    required this.category,
    required this.width,
    this.onAdd,
  });

  final ProductCategory category;
  final double width;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final name = category.label(s);
    final visuals = SizedBox(
      width: width,
      child: Column(
        children: [
          const SizedBox.square(
            dimension: 44,
            child: CustomPaint(
              painter: DashedCirclePainter(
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
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _productNameStyle(context),
          ),
          Text(
            onAdd != null ? s.looks.add : s.looks.notOwned,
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
          ? s.looks.addSpoken(name)
          : s.looks.notOwnedSpoken(name),
      child: InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(14),
        child: ExcludeSemantics(child: visuals),
      ),
    );
  }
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

  LookStepState _stateOf(int index, LookStep step) {
    if (productForStep(step, products) == null) return LookStepState.noProduct;
    if (index < done) return LookStepState.done;
    if (index == next) return LookStepState.next;
    return LookStepState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            GlowStrings.of(context).looks.stepsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 6),
        for (final (index, step) in look.steps.indexed)
          LookStepRow(
            number: index + 1,
            step: step,
            state: _stateOf(index, step),
          ),
      ],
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
    final s = GlowStrings.of(context);
    final next = this.next;
    final onStart = this.onStart;
    final bottom = math.max(24.0, MediaQuery.paddingOf(context).bottom + 12);

    final VoidCallback? start =
        onStart == null || next == null ? null : () => onStart(next);
    final Widget primary;
    // The label of the button beside "Start over", when there is one.
    final String? besideRestart;
    if (!started) {
      primary = FilledButton(
        onPressed: start,
        child: _LabelWithArrow(s.looks.start),
      );
      besideRestart = null;
    } else if (next == null) {
      // Every step the user can do is done.
      primary = FilledButton(
        onPressed: onRestart,
        child: Text(s.looks.startOver),
      );
      besideRestart = null;
    } else {
      besideRestart = s.looks.continueFrom(next + 1);
      primary = FilledButton(
        onPressed: start,
        child: _LabelWithArrow(besideRestart),
      );
    }
    final showRestart = besideRestart != null;
    final restart = OutlinedButton(
      onPressed: onRestart,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 18),
      ),
      child: Text(s.looks.startOver),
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Past 1.3× text the two buttons no longer fit side by side,
            // nor where a word beside "Start over" would be cut in two.
            final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3 ||
                (besideRestart != null &&
                    !_fitSideBySide(
                      context,
                      constraints.maxWidth,
                      s.looks.startOver,
                      besideRestart,
                    ));
            return stacked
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
                  );
          },
        ),
      ),
    );
  }
}

/// Whether "Start over" ([restartLabel]) and the button beside it fit on
/// one row of [width] without a word of [label] cut in two, as
/// "3. adımdan devam et" was on a narrow phone.
bool _fitSideBySide(
  BuildContext context,
  double width,
  String restartLabel,
  String label,
) {
  final style = Theme.of(context)
          .filledButtonTheme
          .style
          ?.textStyle
          ?.resolve(const <WidgetState>{}) ??
      DefaultTextStyle.of(context).style;
  // "Start over" keeps its label on one line, 18 in from each side.
  final restart = 2 * 18 + lineWidth(context, restartLabel, style);
  // The other button: Material's 24 a side, the widest word and the arrow.
  final other = 2 * 24 + widestWord(context, label, style) + 8 + 18;
  return restart + 10 + other <= width;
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
