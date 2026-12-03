import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/product_catalog.dart';
import '../../data/product_needs.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../widgets/dashed_circle.dart';
import '../../widgets/glow_filter_chip.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/product_swatch.dart';
import '../../widgets/whole_words_text.dart';

/// How the product sheet was left, other than by closing it.
sealed class ProductSheetResult {
  const ProductSheetResult();
}

/// "Ekle" or "Kaydet": the product as entered.
final class ProductSaved extends ProductSheetResult {
  const ProductSaved(this.product);

  final UserProduct product;
}

/// "Çıkar", on a product the user already has.
final class ProductRemoved extends ProductSheetResult {
  const ProductRemoved();
}

/// Bottom sheet to add a product: [category] chosen, or else the first one
/// a look needs, and a line on what the product would change for [looks].
/// Returns the new product, or null when the sheet is closed.
Future<UserProduct?> showAddProductSheet({
  required BuildContext context,
  required List<Look> looks,
  required List<UserProduct> products,
  ProductCategory? category,
}) async {
  final result = await _showSheet(
    context,
    _ProductSheet(
      category: category ?? firstCategoryToAdd(looks, products),
      looks: looks,
      products: products,
    ),
  );
  return result is ProductSaved ? result.product : null;
}

/// Bottom sheet to change [product] or remove it. Its category stays.
Future<ProductSheetResult?> showEditProductSheet({
  required BuildContext context,
  required UserProduct product,
}) =>
    _showSheet(
      context,
      _ProductSheet(category: product.category, product: product),
    );

Future<ProductSheetResult?> _showSheet(BuildContext context, Widget sheet) =>
    showModalBottomSheet<ProductSheetResult>(
      context: context,
      // Lets the form take most of the screen; it scrolls when even that
      // is not enough, as with large text or the keyboard open.
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: GlowColors.surface,
      builder: (context) => sheet,
    );

class _ProductSheet extends StatefulWidget {
  const _ProductSheet({
    required this.category,
    this.product,
    this.looks = const [],
    this.products = const [],
  });

  /// The category the sheet opens with.
  final ProductCategory category;

  /// The product being changed; null when adding one.
  final UserProduct? product;

  final List<Look> looks;
  final List<UserProduct> products;

  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<_ProductSheet> {
  late ProductCategory _category = widget.category;
  late ProductForm _form;

  /// The colour chosen; null when none is.
  NamedColour? _colour;

  final _name = TextEditingController();

  /// The colour's name as the user calls it, such as "W2".
  final _shade = TextEditingController();

  bool get _editing => widget.product != null;

  /// Whether the fields have their first values. They wait for the app's
  /// strings, which initState cannot read: a colour's name, the shade it
  /// starts with, is in the app's language.
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final s = GlowStrings.of(context);
    final product = widget.product;
    if (product == null) {
      _startWith(s, _category);
    } else {
      _form = product.form;
      // A name that only repeats the category stays out of the box, as
      // when it was added.
      if (product.displayName(s) != product.category.label(s)) {
        _name.text = product.name;
      }
      _shade.text = product.displayShade(s) ?? '';
      _colour = _colourOf(s, product);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _shade.dispose();
    super.dispose();
  }

  /// The form and colour a new product of [category] starts with: the
  /// form a look's step asks for, and the first colour offered.
  void _startWith(GlowStrings s, ProductCategory category) {
    _form = _preferredForm(category) ?? category.forms.first;
    final palette = category.palette(s);
    _colour = palette.isEmpty ? null : palette.first;
    _shade.text = _colour?.name ?? '';
  }

  ProductForm? _preferredForm(ProductCategory category) {
    for (final look in widget.looks) {
      for (final step in look.steps) {
        final form = step.preferredForm;
        if (step.category == category &&
            form != null &&
            category.forms.contains(form)) {
          return form;
        }
      }
    }
    return null;
  }

  /// The named colour [product] was given, named in [s]'s language even when
  /// it was saved in another, or its own colour under its shade's name.
  static NamedColour? _colourOf(GlowStrings s, UserProduct product) {
    final argb = product.swatchColor;
    final shade = product.shade;
    final named = product.catalogColour;
    if (named != null) return (name: s.products.colourName(named), argb: argb);
    if (argb == null && shade == null) return null;
    return (name: shade ?? s.products.ownColour, argb: argb);
  }

  /// The colours to choose from: the category's, after the chosen one when
  /// it is not among them.
  List<NamedColour> _swatches(GlowStrings s) {
    final palette = _category.palette(s);
    final colour = _colour;
    return [
      if (colour != null && !palette.contains(colour)) colour,
      ...palette,
    ];
  }

  Future<void> _pickCategory() async {
    final picked = await _showCategoryPicker(
      context: context,
      selected: _category,
      needed: neededCategories(widget.looks, widget.products).toSet(),
      owned: {for (final product in widget.products) product.category},
    );
    if (picked == null || picked == _category || !mounted) return;
    final s = GlowStrings.of(context);
    setState(() {
      _category = picked;
      _startWith(s, picked);
    });
  }

  void _chooseColour(NamedColour colour) => setState(() {
        _colour = colour;
        _shade.text = colour.name;
      });

  Future<void> _pickOtherColour() async {
    final picked = await _showColourPicker(context: context, selected: _colour);
    if (picked != null && mounted) _chooseColour(picked);
  }

  void _save() {
    final s = GlowStrings.of(context);
    final name = _name.text.trim();
    final shade = _shade.text.trim();
    Navigator.of(context).pop(
      ProductSaved(
        UserProduct(
          id: widget.product?.id ?? 'p-${DateTime.now().microsecondsSinceEpoch}',
          name: name.isEmpty ? _category.label(s) : name,
          category: _category,
          form: _form,
          shade: shade.isEmpty ? null : shade,
          swatchColor: _colour?.argb,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final product = widget.product;
    final impact = _editing
        ? null
        : additionImpact(s, _category, widget.looks, widget.products);
    final colour = _colour;
    final forms = [
      ..._category.forms,
      if (product != null && !_category.forms.contains(product.form))
        product.form,
    ];
    final hasColour = _category.palette(s).isNotEmpty || colour != null;

    // Rises with the keyboard; the form scrolls in what is left.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _editing ? s.products.editProduct : s.products.addProduct,
                      style: text.titleLarge,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: s.products.close,
                  style: IconButton.styleFrom(
                    backgroundColor: GlowColors.background,
                    foregroundColor: GlowColors.ink,
                    fixedSize: const Size.square(44),
                    minimumSize: const Size.square(44),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const GlowLineIcon(
                    GlowIconShape.close,
                    size: 18,
                    strokeWidth: 2.2,
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (impact != null) ...[
                    _ImpactBox(parts: impact),
                    const SizedBox(height: 16),
                  ],
                  _FieldLabel(s.products.category),
                  const SizedBox(height: 6),
                  _CategoryButton(
                    category: _category,
                    onTap: _editing ? null : _pickCategory,
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel(
                    s.products.productName,
                    note: s.products.optional,
                  ),
                  const SizedBox(height: 6),
                  // Left empty, the product is called by its category,
                  // which the box shows until something is typed.
                  _TextBox(controller: _name, hint: _category.label(s)),
                  const SizedBox(height: 16),
                  _FieldLabel(s.products.form),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final form in forms)
                        GlowFilterChip(
                          label: form.label(s),
                          selected: form == _form,
                          exclusive: true,
                          onTap: () => setState(() => _form = form),
                        ),
                    ],
                  ),
                  if (hasColour) ...[
                    const SizedBox(height: 14),
                    _FieldLabel(s.products.colour, value: colour?.name),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final swatch in _swatches(s))
                          _ColourChoice(
                            colour: swatch,
                            selected: swatch == colour,
                            onTap: () => _chooseColour(swatch),
                          ),
                        _OtherColourButton(onTap: _pickOtherColour),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(s.products.shadeName),
                    const SizedBox(height: 6),
                    _TextBox(
                      controller: _shade,
                      hint: s.products.shadeHint,
                    ),
                  ],
                ],
              ),
            ),
          ),
          _SheetActions(
            saveLabel: _editing ? s.products.save : s.products.add,
            onSave: _save,
            onRemove: _editing
                ? () => Navigator.of(context).pop(const ProductRemoved())
                : null,
          ),
        ],
      ),
    );
  }
}

/// A field's name above it, with a quiet note after it or its value at the
/// end of the line.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.note, this.value});

  final String label;

  /// "isteğe bağlı".
  final String? note;

  /// What is chosen, such as the colour's name.
  final String? value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        );
    final quiet = style?.copyWith(
      fontWeight: FontWeight.w400,
      color: GlowColors.inkFaint,
    );
    final note = this.note;
    final value = this.value;

    // The value goes to the end of the line.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: label),
                if (note != null) TextSpan(text: ' · $note', style: quiet),
              ],
            ),
            style: style,
          ),
        ),
        if (value != null)
          // The chosen choice below already says its name to a screen
          // reader.
          Flexible(
            child: ExcludeSemantics(
              child: WholeWordsText(
                value,
                textAlign: TextAlign.end,
                style: quiet,
              ),
            ),
          ),
      ],
    );
  }
}

/// What adding the product would change, on a blush card with a sparkle.
class _ImpactBox extends StatelessWidget {
  const _ImpactBox({required this.parts});

  final List<TextPart> parts;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 13.5,
          height: 1.4,
          color: GlowColors.ink,
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.blushSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 14, 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: GlowLineIcon(
                GlowIconShape.sparkle,
                size: 18,
                strokeWidth: 1.8,
                color: GlowColors.accentDeep,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    for (final part in parts)
                      TextSpan(
                        text: part.text,
                        style: part.strong
                            ? const TextStyle(fontWeight: FontWeight.w600)
                            : null,
                      ),
                  ],
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

GlowIconShape _areaIcon(ProductArea area) => switch (area) {
      ProductArea.face => GlowIconShape.faceOval,
      ProductArea.eyes => GlowIconShape.eye,
      ProductArea.lips => GlowIconShape.lipstick,
    };

/// The chosen category and its area; opens the list of categories. Fixed,
/// without the chevron, when [onTap] is null.
class _CategoryButton extends StatelessWidget {
  const _CategoryButton({required this.category, this.onTap});

  final ProductCategory category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final area = category.area;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            GlowLineIcon(
              _areaIcon(area),
              size: 20,
              strokeWidth: 1.8,
              color: GlowColors.accentDeep,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: category.label(s)),
                    TextSpan(
                      text: ' · ${area.label(s)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        color: GlowColors.inkFaint,
                      ),
                    ),
                  ],
                ),
                style: text.titleMedium?.copyWith(fontSize: 15),
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 10),
              const GlowLineIcon(
                GlowIconShape.chevronDown,
                size: 18,
                strokeWidth: 2,
                color: GlowColors.inkFaint,
              ),
            ],
          ],
        ),
      ),
    );

    return Semantics(
      button: onTap != null,
      label: s.products.categorySpoken(category.label(s), area.label(s)),
      child: Material(
        color: GlowColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: GlowColors.outlineStrong),
        ),
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(child: content),
        ),
      ),
    );
  }
}

class _TextBox extends StatelessWidget {
  const _TextBox({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: GlowColors.outlineStrong),
    );

    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      cursorColor: GlowColors.primary,
      style: text.bodyLarge?.copyWith(height: 1.3, color: GlowColors.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: text.bodyLarge?.copyWith(
          height: 1.3,
          color: GlowColors.inkFaint,
        ),
        filled: true,
        fillColor: GlowColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: GlowColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// A colour as a dot with a ring around it when chosen; 48 across, the
/// dot 40.
class _ColourDot extends StatelessWidget {
  const _ColourDot({required this.colour, required this.selected});

  final NamedColour colour;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? GlowColors.ink : const Color(0x00000000),
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: ProductSwatch(argb: colour.argb, size: 40),
        ),
      ),
    );
  }
}

/// A colour of the category's row.
class _ColourChoice extends StatelessWidget {
  const _ColourChoice({
    required this.colour,
    required this.selected,
    required this.onTap,
  });

  final NamedColour colour;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: colour.name,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: ExcludeSemantics(
          child: _ColourDot(colour: colour, selected: selected),
        ),
      ),
    );
  }
}

/// A dashed circle with a plus: every colour, beyond the category's own.
class _OtherColourButton extends StatelessWidget {
  const _OtherColourButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: GlowStrings.of(context).products.moreColours,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox.square(
          dimension: 48,
          child: Padding(
            padding: EdgeInsets.all(4),
            child: CustomPaint(
              painter: DashedCirclePainter(color: GlowColors.inkMuted),
              child: Center(
                child: GlowLineIcon(
                  GlowIconShape.plus,
                  size: 16,
                  strokeWidth: 2.2,
                  color: GlowColors.inkFaint,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Ekle" or "Kaydet" along the bottom, with "Çıkar" beside it for a
/// product the user already has.
class _SheetActions extends StatelessWidget {
  const _SheetActions({
    required this.saveLabel,
    required this.onSave,
    this.onRemove,
  });

  final String saveLabel;
  final VoidCallback onSave;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(24.0, MediaQuery.paddingOf(context).bottom + 12);
    // Past 1.3× text the two buttons no longer fit side by side.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final save = FilledButton(onPressed: onSave, child: Text(saveLabel));
    final onRemove = this.onRemove;
    final remove = onRemove == null
        ? null
        : OutlinedButton(
            onPressed: onRemove,
            style: OutlinedButton.styleFrom(
              foregroundColor: GlowColors.accentDeep,
              minimumSize: const Size(0, 54),
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const GlowLineIcon(
                  GlowIconShape.trash,
                  size: 18,
                  strokeWidth: 1.9,
                ),
                const SizedBox(width: 8),
                Text(GlowStrings.of(context).products.remove),
              ],
            ),
          );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: GlowColors.surface,
        border: Border(top: BorderSide(color: GlowColors.divider)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottom),
        child: stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  save,
                  if (remove != null) ...[const SizedBox(height: 8), remove],
                ],
              )
            : Row(
                children: [
                  if (remove != null) ...[remove, const SizedBox(width: 10)],
                  Expanded(child: save),
                ],
              ),
      ),
    );
  }
}

/// The categories by area, the chosen one ticked, those a look needs
/// marked. Returns the one tapped, or null when closed.
Future<ProductCategory?> _showCategoryPicker({
  required BuildContext context,
  required ProductCategory selected,
  required Set<ProductCategory> needed,
  required Set<ProductCategory> owned,
}) {
  return showModalBottomSheet<ProductCategory>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final s = GlowStrings.of(context);
      final text = Theme.of(context).textTheme;
      final bottomInset = MediaQuery.paddingOf(context).bottom;

      return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(s.products.category, style: text.titleLarge),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, area) in ProductArea.values.indexed) ...[
                      if (index > 0) const SizedBox(height: 16),
                      Semantics(
                        header: true,
                        child: Text(area.label(s), style: text.titleSmall),
                      ),
                      const SizedBox(height: 6),
                      _OptionCard(
                        children: [
                          for (final category in area.categories)
                            _CategoryOption(
                              category: category,
                              selected: category == selected,
                              needed: needed.contains(category),
                              owned: owned.contains(category),
                              onTap: () =>
                                  Navigator.of(context).pop(category),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// White card with hairlines between its rows.
class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GlowColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: GlowColors.outline),
      ),
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: GlowColors.divider,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption({
    required this.category,
    required this.selected,
    required this.needed,
    required this.owned,
    required this.onTap,
  });

  final ProductCategory category;
  final bool selected;

  /// A look needs it and the user owns nothing in it.
  final bool needed;

  /// The user owns something in it.
  final bool owned;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final note = needed
        ? s.products.neededByLooks
        : owned
            ? s.products.owned
            : null;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: [category.label(s), ?note].join(', '),
      child: InkWell(
        onTap: onTap,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          category.label(s),
                          style: text.titleMedium?.copyWith(
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        if (note != null)
                          Text.rich(
                            TextSpan(
                              children: [
                                if (needed)
                                  const WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding:
                                          EdgeInsetsDirectional.only(end: 6),
                                      child: SizedBox.square(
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
                                TextSpan(text: note),
                              ],
                            ),
                            style: text.labelMedium?.copyWith(
                              fontWeight: needed ? FontWeight.w600 : null,
                              color: needed
                                  ? GlowColors.accentDeep
                                  : GlowColors.inkFaint,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 12),
                    const GlowLineIcon(
                      GlowIconShape.check,
                      size: 22,
                      strokeWidth: 2,
                      color: GlowColors.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Every named colour by family, each with its name under it. Returns the
/// one tapped, or null when closed.
Future<NamedColour?> _showColourPicker({
  required BuildContext context,
  NamedColour? selected,
}) {
  return showModalBottomSheet<NamedColour>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final s = GlowStrings.of(context);
      final text = Theme.of(context).textTheme;
      final bottomInset = MediaQuery.paddingOf(context).bottom;
      final nameStyle = text.labelMedium?.copyWith(
        fontSize: 11.5,
        height: 1.25,
        color: GlowColors.inkSoft,
      );

      return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(s.products.chooseColour, style: text.titleLarge),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, (family, colours))
                        in colourFamilies(s).indexed) ...[
                      if (index > 0) const SizedBox(height: 16),
                      Semantics(
                        header: true,
                        child: Text(family, style: text.titleSmall),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 10,
                        children: [
                          for (final colour in colours)
                            Semantics(
                              button: true,
                              selected: colour == selected,
                              inMutuallyExclusiveGroup: true,
                              label: colour.name,
                              child: InkWell(
                                onTap: () => Navigator.of(context).pop(colour),
                                borderRadius: BorderRadius.circular(12),
                                child: ExcludeSemantics(
                                  child: SizedBox(
                                    width: 64,
                                    child: Column(
                                      children: [
                                        _ColourDot(
                                          colour: colour,
                                          selected: colour == selected,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          colour.name,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          style: nameStyle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
