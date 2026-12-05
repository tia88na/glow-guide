import 'dart:math' as math;

import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_plan.dart';
import '../../data/look_text.dart';
import '../../data/saved_looks.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_title_bar.dart';
import '../../widgets/look_portrait.dart';
import '../../widgets/save_heart_button.dart';
import '../../widgets/text_measure.dart';
import '../../widgets/whole_words_text.dart';

/// Every look the user saved, from "Tümü" beside the shelf on the home
/// screen: those the user has every product for on large cards with
/// "Başla", then those missing one product, then those missing more, each
/// with what it lacks and "Ürünlerime ekle". Design B ("Ana ekranda raf")
/// of Kaydettiklerim on the canvas.
///
/// The heart takes a look off the page at once; the message under it can
/// bring it back.
class SavedLooksScreen extends StatelessWidget {
  const SavedLooksScreen({
    super.key,
    required this.looks,
    required this.products,
    this.onOpenLook,
    this.onStart,
    this.onAddProduct,
    this.onSavedChanged,
  });

  /// The saved looks, the last saved first; each group keeps this order.
  final List<Look> looks;

  /// The user's products, which decide each look's group.
  final List<UserProduct> products;

  /// A look's card or row: its page.
  final ValueChanged<Look>? onOpenLook;

  /// "Başla" on a look the user has every product for.
  final ValueChanged<Look>? onStart;

  /// "Ürünlerime ekle" on a look that lacks products, with the first one
  /// it lacks.
  final ValueChanged<ProductCategory>? onAddProduct;

  /// The saved looks once the user takes one off with its heart, and as
  /// they were again if the user undoes it.
  final ValueChanged<List<Look>>? onSavedChanged;

  void _unsave(BuildContext context, Look look) {
    final onSavedChanged = this.onSavedChanged;
    if (onSavedChanged == null) return;
    final s = GlowStrings.of(context);
    final before = looks;
    onSavedChanged([
      for (final other in looks)
        if (other.id != look.id) other,
    ]);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.saved.removed(look.name)),
          // It goes after a while, unless a screen reader is on and the
          // user needs the time to reach "Geri al".
          persist: MediaQuery.accessibleNavigationOf(context),
          action: SnackBarAction(
            label: s.saved.undo,
            onPressed: () => onSavedChanged(before),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final groups = groupSaved(looks, products);
    final shown = [
      for (final group in SavedGroup.values)
        if (groups[group] case final looks?) (group, looks),
    ];
    final lacking = shown.any((entry) => entry.$1 != SavedGroup.ready);
    final onOpenLook = this.onOpenLook;
    final onStart = this.onStart;
    final onAddProduct = this.onAddProduct;
    final canUnsave = onSavedChanged != null;

    Widget card(SavedGroup group, Look look) {
      final open = onOpenLook == null ? null : () => onOpenLook(look);
      final unsave = canUnsave ? () => _unsave(context, look) : null;
      if (group == SavedGroup.ready) {
        return _ReadyCard(
          look: look,
          onOpen: open,
          onStart: onStart == null ? null : () => onStart(look),
          onUnsave: unsave,
        );
      }
      final missing = missingCategories(look, products);
      return _MissingRow(
        look: look,
        missing: missing,
        onOpen: open,
        onAddProduct:
            onAddProduct == null ? null : () => onAddProduct(missing.first),
        onUnsave: unsave,
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlowTitleBar(title: s.saved.title),
                if (looks.isEmpty)
                  const _Empty()
                else ...[
                  for (final (index, (group, looks)) in shown.indexed) ...[
                    SizedBox(height: index == 0 ? 14 : 28),
                    _GroupHeader(group: group, count: looks.length),
                    const SizedBox(height: 12),
                    for (final (index, look) in looks.indexed) ...[
                      if (index > 0) const SizedBox(height: 10),
                      card(group, look),
                    ],
                  ],
                  if (lacking) ...[
                    const SizedBox(height: 14),
                    const _Footer(),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [child] as its own stop for a screen reader, at [order] among the other
/// stops of its card: the look first, then its button, then its heart,
/// wherever they sit on the card.
Widget _inOrder(double order, Widget child) => Semantics(
      container: true,
      sortKey: OrdinalSortKey(order),
      child: child,
    );

/// A group's name, and how many looks it has at the other end.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.group, required this.count});

  final SavedGroup group;
  final int count;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final title = switch (group) {
      SavedGroup.ready => s.saved.readyNow,
      SavedGroup.oneMissing => s.saved.oneMissing,
      SavedGroup.fewMissing => s.saved.fewMissing,
    };

    return Semantics(
      header: true,
      // "Bir ürün eksik, 2 görünüm".
      label: '$title, ${s.saved.countSpoken(count)}',
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(
            child: WholeWordsText(
              title,
              style: text.titleLarge?.copyWith(fontSize: 20),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$count',
            style: text.labelMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A look the user can do now: the face wearing it, wide, with its heart;
/// under it the look's name, facts and "Tüm ürünlerin var", and "Başla".
/// Where the facts or "Tüm ürünlerin var" would not fit on one line beside
/// "Başla", it goes under them.
class _ReadyCard extends StatelessWidget {
  const _ReadyCard({
    required this.look,
    this.onOpen,
    this.onStart,
    this.onUnsave,
  });

  /// The part of the drawing on the card: the eyes and the cheeks, wide.
  static const _viewport = Rect.fromLTWH(0, 120, 390, 187.2);

  static const _padding = EdgeInsets.fromLTRB(16, 14, 14, 16);
  static const _gap = 12.0;

  /// Less room than this beside "Başla", and the words go above it.
  static const _minWords = 140.0;

  final Look look;
  final VoidCallback? onOpen;
  final VoidCallback? onStart;
  final VoidCallback? onUnsave;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final nameStyle = text.titleLarge?.copyWith(fontSize: 20);
    final factsStyle = text.bodyMedium?.copyWith(
      fontSize: 13,
      height: 1.35,
      color: GlowColors.inkFaint,
    );

    final words = _inOrder(
      0,
      Semantics(
        button: onOpen != null,
        label: [look.name, lookFactsSpoken(s, look), s.saved.allProducts]
            .join('. '),
        excludeSemantics: true,
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WholeWordsText(look.name, style: nameStyle),
            const SizedBox(height: 3),
            Text(lookFacts(s, look), style: factsStyle),
            const SizedBox(height: 6),
            const _ReadinessLine(missing: []),
          ],
        ),
      ),
    );
    final start = _inOrder(
      1,
      FilledButton(
        onPressed: onStart,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22),
        ),
        child: GlowButtonLabel(s.saved.start, icon: GlowIconShape.play),
      ),
    );

    return _CardSurface(
      radius: 22,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 350 / 168,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LookPortrait(look: look, viewport: _viewport),
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: _inOrder(
                    2,
                    SaveHeartButton(
                      saved: true,
                      floating: true,
                      onPressed: onUnsave,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: _padding,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final buttonText = DefaultTextStyle.of(context).style.merge(
                      Theme.of(context)
                          .filledButtonTheme
                          .style
                          ?.textStyle
                          ?.resolve(const {}),
                    );
                // The button's words, its icon and the gap after it, and
                // its padding.
                final button =
                    lineWidth(context, s.saved.start, buttonText) + 29 + 44;
                final room = constraints.maxWidth - _gap - button;
                final base = DefaultTextStyle.of(context).style;
                final widest = [
                  widestWord(context, look.name, base.merge(nameStyle)),
                  lineWidth(
                    context,
                    lookFacts(s, look),
                    base.merge(factsStyle),
                  ),
                  _ReadinessLine.lineWidthOf(context, s.saved.allProducts),
                ].reduce(math.max);
                if (room >= math.max(_minWords, widest)) {
                  return Row(
                    children: [
                      Expanded(child: words),
                      const SizedBox(width: _gap),
                      start,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [words, const SizedBox(height: 14), start],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A look that lacks products: the face wearing it, small, its name and
/// facts, what it lacks and "Ürünlerime ekle", and its heart. With too
/// little room beside the face for the words, they go under it.
class _MissingRow extends StatelessWidget {
  const _MissingRow({
    required this.look,
    required this.missing,
    this.onOpen,
    this.onAddProduct,
    this.onUnsave,
  });

  /// The part of the drawing beside the row: the face, forehead to chin.
  static const _viewport = Rect.fromLTWH(60, 128, 270, 296);

  static const _padding = 10.0;
  static const _thumbGap = 14.0;
  static const _heartGap = 8.0;

  /// The picture's widest, and its share of a narrow row.
  static const _thumbWidth = 84.0;
  static const _thumbShare = 0.3;

  /// Less room than this beside the picture, and the words go under it.
  static const _minWords = 110.0;

  final Look look;

  /// Categories the user owns nothing in, in the order of the look.
  final List<ProductCategory> missing;

  final VoidCallback? onOpen;
  final VoidCallback? onAddProduct;
  final VoidCallback? onUnsave;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final nameStyle = text.titleMedium?.copyWith(fontSize: 16);
    final factsStyle = text.bodyMedium?.copyWith(
      fontSize: 13,
      height: 1.35,
      color: GlowColors.inkFaint,
    );
    final linkStyle = text.titleMedium?.copyWith(fontSize: 13.5);
    final lacking = s.saved.missing([
      for (final category in missing) category.label(s),
    ]);

    final words = _inOrder(
      0,
      Semantics(
        button: onOpen != null,
        label: [look.name, lookFactsSpoken(s, look), lacking].join('. '),
        excludeSemantics: true,
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WholeWordsText(look.name, style: nameStyle),
            const SizedBox(height: 2),
            Text(lookFacts(s, look), style: factsStyle),
            const SizedBox(height: 5),
            _ReadinessLine(missing: [lacking]),
          ],
        ),
      ),
    );
    // Shifted by its own padding, so the words line up with those above.
    final add = _inOrder(
      1,
      Transform.translate(
        offset: const Offset(-8, 0),
        child: TextButton(
          onPressed: onAddProduct,
          style: TextButton.styleFrom(
            foregroundColor: GlowColors.accentDeep,
            textStyle: linkStyle,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(0, 44),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            alignment: AlignmentDirectional.centerStart,
          ),
          child: Text(s.saved.addToProducts),
        ),
      ),
    );
    final heart = _inOrder(
      2,
      SaveHeartButton(saved: true, floating: true, onPressed: onUnsave),
    );
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [words, add],
    );

    return _CardSurface(
      radius: 20,
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final thumbWidth = (constraints.maxWidth * _thumbShare)
                .clamp(64.0, _thumbWidth);
            final room = constraints.maxWidth -
                thumbWidth -
                _thumbGap -
                _heartGap -
                SaveHeartButton.size;
            final base = DefaultTextStyle.of(context).style;
            final widest = [
              widestWord(context, look.name, base.merge(nameStyle)),
              widestWord(context, lookFacts(s, look), base.merge(factsStyle)),
              _ReadinessLine.narrowest(context, lacking),
              // The link's words and its padding.
              widestWord(
                    context,
                    s.saved.addToProducts,
                    base.merge(linkStyle),
                  ) +
                  16,
            ].reduce(math.max);
            final thumb = _Thumb(look: look, width: thumbWidth);

            if (room >= math.max(_minWords, widest)) {
              return Row(
                children: [
                  thumb,
                  const SizedBox(width: _thumbGap),
                  Expanded(child: column),
                  const SizedBox(width: _heartGap),
                  heart,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [thumb, const Spacer(), heart],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: column,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The small face beside a row.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.look, required this.width});

  final Look look;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 92 / 84,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: LookPortrait(look: look, viewport: _MissingRow._viewport),
      ),
    );
  }
}

/// A white card with the cards' shadow, which opens its look when tapped
/// anywhere but on its buttons.
class _CardSurface extends StatelessWidget {
  const _CardSurface({
    required this.radius,
    required this.child,
    this.onTap,
  });

  final double radius;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);

    // One stop for the screen reader per part of the card, in [_inOrder]'s
    // order.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: glowCardShadow,
        ),
        child: Material(
          color: GlowColors.surface,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            // The look's words carry the tap for a screen reader.
            excludeFromSemantics: true,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// "Tüm ürünlerin var" after a tick, or what a look lacks after a dot:
/// "Aydınlatıcı eksik".
class _ReadinessLine extends StatelessWidget {
  const _ReadinessLine({required this.missing});

  /// The line about the products a look lacks, as one item; empty when it
  /// lacks none.
  final List<String> missing;

  static const _iconRoom = 6.0 + 7.0;

  static TextStyle? _style(BuildContext context, {required bool ready}) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 12.5,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: ready ? GlowColors.successText : GlowColors.accentDeep,
          );

  /// The narrowest [line] can be, with its tick or dot.
  static double narrowest(BuildContext context, String line) =>
      _iconRoom + widestWord(context, line, _merged(context));

  /// The width of [line] on one line, with its tick or dot.
  static double lineWidthOf(BuildContext context, String line) =>
      _iconRoom + lineWidth(context, line, _merged(context));

  static TextStyle _merged(BuildContext context) =>
      DefaultTextStyle.of(context).style.merge(_style(context, ready: false));

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final ready = missing.isEmpty;
    final style = _style(context, ready: ready);
    // The tick or dot in the middle of the first line.
    final line = MediaQuery.textScalerOf(context).scale(12.5) * 1.3;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ready)
          Padding(
            padding: EdgeInsets.only(top: math.max(0, (line - 13) / 2)),
            child: const GlowLineIcon(
              GlowIconShape.check,
              size: 13,
              strokeWidth: 3,
              color: GlowColors.success,
            ),
          )
        else
          Padding(
            padding: EdgeInsets.only(top: math.max(0, (line - 6) / 2)),
            child: const SizedBox.square(
              dimension: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: GlowColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        SizedBox(width: ready ? 5 : 7),
        Flexible(
          child: Text(
            ready ? s.saved.allProducts : missing.first,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// Under the groups, while a look lacks a product: what adding it does.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          height: 1.4,
          color: GlowColors.inkFaint,
        );
    final line = MediaQuery.textScalerOf(context).scale(13) * 1.4;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: math.max(0, (line - 15) / 2)),
          child: const GlowLineIcon(
            GlowIconShape.info,
            size: 15,
            strokeWidth: 2,
            color: GlowColors.inkFaint,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(s.saved.footer, style: style)),
      ],
    );
  }
}

/// The page with nothing saved: how to save a look.
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 56, 12, 0),
      child: Column(
        children: [
          const GlowLineIcon(
            GlowIconShape.heart,
            size: 34,
            strokeWidth: 1.6,
            color: GlowColors.inkFaint,
          ),
          const SizedBox(height: 14),
          Text(
            s.saved.empty,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
