import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/product_catalog.dart';
import '../../data/product_list.dart';
import '../../data/product_needs.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/dashed_circle.dart';
import '../../widgets/glow_filter_chip.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_nav_bar.dart';
import '../../widgets/product_swatch.dart';
import 'product_sheet.dart';

/// The user's products, grouped by where on the face they go, with search.
/// Under each group comes what the looks need and the user does not own,
/// with the steps that are skipped without it. Design A ("Çekmece") on the
/// canvas.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    super.key,
    required this.products,
    required this.looks,
    this.onEdit,
    this.onTabSelected,
  });

  final List<UserProduct> products;

  /// The looks of the app: what each product is used for, and what is
  /// missing.
  final List<Look> looks;

  /// Adds, changes or removes products. Without it the list is read-only.
  final ValueChanged<ProductListEdit>? onEdit;

  /// A tab of the bottom bar.
  final ValueChanged<GlowTab>? onTabSelected;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _search = TextEditingController();

  /// The area chosen above the list; null for every area.
  ProductArea? _area;

  /// "Eksik" chosen: only what the looks need and the user does not own.
  var _missingOnly = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_searchChanged);
  }

  @override
  void dispose() {
    _search
      ..removeListener(_searchChanged)
      ..dispose();
    super.dispose();
  }

  void _searchChanged() => setState(() {});

  void _show({ProductArea? area, bool missingOnly = false}) => setState(() {
        _area = area;
        _missingOnly = missingOnly;
      });

  /// Opens the sheet to add a product, [category] chosen in it.
  Future<void> _add([ProductCategory? category]) async {
    final onEdit = widget.onEdit;
    if (onEdit == null) return;
    final product = await showAddProductSheet(
      context: context,
      looks: widget.looks,
      products: widget.products,
      category: category,
    );
    if (product == null || !mounted) return;
    onEdit(addProduct(product));
    final s = GlowStrings.of(context);
    _say(s.productAdded(product.displayName(s)));
  }

  /// Opens the sheet to change [product] or remove it.
  Future<void> _change(UserProduct product) async {
    final onEdit = widget.onEdit;
    if (onEdit == null) return;
    final result = await showEditProductSheet(
      context: context,
      product: product,
    );
    if (!mounted) return;
    switch (result) {
      case ProductSaved(product: final changed):
        onEdit(replaceProduct(changed));
      case ProductRemoved():
        _remove(product);
      case null:
        break;
    }
  }

  /// Takes [product] out, with a message that can put it back.
  void _remove(UserProduct product) {
    final onEdit = widget.onEdit;
    if (onEdit == null) return;
    final index = widget.products.indexWhere((old) => old.id == product.id);
    onEdit(removeProduct(product.id));
    final s = GlowStrings.of(context);
    _say(
      s.products.removed(product.displayName(s)),
      undo: () => onEdit(restoreProduct(product, index)),
    );
  }

  void _say(String message, {VoidCallback? undo}) {
    final s = GlowStrings.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: undo == null
              ? null
              : SnackBarAction(label: s.products.undo, onPressed: undo),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final products = widget.products;
    final looks = widget.looks;
    final canEdit = widget.onEdit != null;
    final needed = neededCategories(looks, products);
    final missingOnly = _missingOnly && needed.isNotEmpty;
    final query = _search.text;

    final groups = [
      for (final area in ProductArea.values)
        if (_area == null || _area == area)
          _Group(
            area: area,
            owned: missingOnly
                ? const []
                : [
                    for (final product in _inCategoryOrder(products))
                      if (product.category.area == area &&
                          productMatches(s, product, query))
                        product,
                  ],
            missing: [
              for (final category in needed)
                if (category.area == area &&
                    categoryMatches(s, category, query))
                  category,
            ],
          ),
    ].where((group) => group.owned.isNotEmpty || group.missing.isNotEmpty);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        // The page runs on behind the floating bar.
        extendBody: true,
        bottomNavigationBar: GlowFloatingNavBar(
          selected: GlowTab.products,
          onSelected: widget.onTabSelected,
        ),
        body: SafeArea(
          bottom: false,
          child: Builder(
            builder: (context) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            // One line: with very large text it shrinks to
                            // the width instead of breaking in the middle.
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    s.products.title,
                                    style: text.headlineMedium,
                                  ),
                                ),
                              ),
                            ),
                            if (canEdit) ...[
                              const SizedBox(width: 12),
                              IconButton.filled(
                                onPressed: () => _add(),
                                tooltip: s.products.addProduct,
                                style: IconButton.styleFrom(
                                  backgroundColor: GlowColors.primary,
                                  foregroundColor: Colors.white,
                                  fixedSize: const Size.square(44),
                                  minimumSize: const Size.square(44),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon: const GlowLineIcon(
                                  GlowIconShape.plus,
                                  size: 20,
                                  strokeWidth: 2.2,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.products.countLine(products.length, needed.length),
                          style: text.bodyMedium?.copyWith(
                            fontSize: 13,
                            height: 1.4,
                            color: GlowColors.inkFaint,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SearchField(controller: _search),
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
                        GlowFilterChip(
                          label: s.products.all,
                          selected: _area == null && !missingOnly,
                          onTap: _show,
                        ),
                        if (needed.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          GlowFilterChip(
                            label: s.products.missing,
                            dot: true,
                            count: needed.length,
                            selected: missingOnly,
                            onTap: () => _show(missingOnly: true),
                          ),
                        ],
                        for (final area in ProductArea.values) ...[
                          const SizedBox(width: 8),
                          GlowFilterChip(
                            label: area.label(s),
                            selected: _area == area && !missingOnly,
                            onTap: () => _show(area: area),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: groups.isEmpty
                        ? _nothingShown(needed)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final group in groups)
                                Padding(
                                  padding: const EdgeInsets.only(top: 14),
                                  child: _GroupSection(
                                    group: group,
                                    looks: looks,
                                    products: products,
                                    onChange: canEdit ? _change : null,
                                    onRemove: canEdit ? _remove : null,
                                    onAdd: canEdit ? _add : null,
                                  ),
                                ),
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

  /// Said when the search or the chosen chip leaves nothing to show.
  Widget _nothingShown(List<ProductCategory> needed) {
    final s = GlowStrings.of(context);
    final area = _area;
    if (_search.text.trim().isNotEmpty) {
      return _Nothing(
        message: s.products.noMatches,
        action: s.products.clearSearch,
        onAction: _search.clear,
      );
    }
    if (widget.onEdit == null) {
      return _Nothing(message: s.products.nothingToShow);
    }
    if (area != null) {
      final first = needed.firstWhere(
        (category) => category.area == area,
        orElse: () => area.categories.first,
      );
      return _Nothing(
        message: s.products.noProductsIn(area),
        action: s.products.addProduct,
        onAction: () => _add(first),
      );
    }
    return _Nothing(
      message: s.products.noProductsYet,
      action: s.products.addProduct,
      onAction: _add,
    );
  }

  /// [products] in the order of their categories, the user's own order
  /// kept within a category.
  static List<UserProduct> _inCategoryOrder(List<UserProduct> products) {
    final indexed = [...products.indexed]..sort((a, b) {
        final byCategory = a.$2.category.index.compareTo(b.$2.category.index);
        return byCategory != 0 ? byCategory : a.$1.compareTo(b.$1);
      });
    return [for (final (_, product) in indexed) product];
  }
}

/// One area's part of the list: the products shown and the missing
/// categories shown.
class _Group {
  const _Group({required this.area, required this.owned, required this.missing});

  final ProductArea area;
  final List<UserProduct> owned;
  final List<ProductCategory> missing;
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: GlowColors.outlineStrong),
    );

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      cursorColor: GlowColors.primary,
      style: text.bodyLarge?.copyWith(height: 1.3, color: GlowColors.ink),
      decoration: InputDecoration(
        hintText: s.products.searchHint,
        hintStyle: text.bodyLarge?.copyWith(
          height: 1.3,
          color: GlowColors.inkFaint,
        ),
        filled: true,
        fillColor: GlowColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        prefixIcon: const GlowLineIcon(
          GlowIconShape.search,
          size: 18,
          strokeWidth: 2,
          color: GlowColors.inkFaint,
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 46, minHeight: 46),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: controller.clear,
                tooltip: s.products.clearSearch,
                icon: const GlowLineIcon(
                  GlowIconShape.close,
                  size: 18,
                  strokeWidth: 2,
                  color: GlowColors.inkFaint,
                ),
              ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: GlowColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// An area's heading with its counts, and its card: the products, then
/// what is missing.
class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.group,
    required this.looks,
    required this.products,
    this.onChange,
    this.onRemove,
    this.onAdd,
  });

  final _Group group;
  final List<Look> looks;
  final List<UserProduct> products;
  final ValueChanged<UserProduct>? onChange;
  final ValueChanged<UserProduct>? onRemove;
  final ValueChanged<ProductCategory>? onAdd;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final onChange = this.onChange;
    final onRemove = this.onRemove;
    final onAdd = this.onAdd;
    final counts = [
      if (group.owned.isNotEmpty) s.products.productCount(group.owned.length),
      if (group.missing.isNotEmpty)
        s.products.missingCount(group.missing.length),
    ].join(' · ');

    final rows = <Widget>[
      for (final product in group.owned)
        _ProductRow(
          product: product,
          uses: looksUsing(product, looks, products),
          onTap: onChange == null ? null : () => onChange(product),
          onRemove: onRemove == null ? null : () => onRemove(product),
        ),
      for (final category in group.missing)
        _MissingRow(
          category: category,
          note: skippedStepsNote(s, category, looks),
          onAdd: onAdd == null ? null : () => onAdd(category),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Semantics(
              header: true,
              child: Text(group.area.label(s), style: text.titleMedium),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                counts,
                textAlign: TextAlign.end,
                style: text.labelMedium?.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: glowCardShadow,
          ),
          child: Material(
            color: GlowColors.surface,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    // Starts where the words start, past the colour dots.
                    const Padding(
                      padding: EdgeInsetsDirectional.only(start: 62),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: GlowColors.divider,
                      ),
                    ),
                  row,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// With large text, a row's note leaves its own column and joins the lines
/// under the name, so the name keeps the width.
bool _stacked(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;

/// A product: its colour, name, shade and form, and how many looks use it.
/// Tapping opens it; swiping it to the start removes it.
class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.uses,
    this.onTap,
    this.onRemove,
  });

  final UserProduct product;

  /// Looks that use this product.
  final int uses;

  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final onRemove = this.onRemove;
    final name = product.displayName(s);
    final shade = product.displayShade(s);
    final usesText = uses == 0 ? null : s.products.usedIn(uses);
    final stacked = _stacked(context);

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            ProductSwatch(argb: product.swatchColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name, style: text.titleMedium),
                  const SizedBox(height: 1),
                  Text(
                    [?shade, product.form.label(s)].join(' · '),
                    style: text.labelMedium,
                  ),
                  if (stacked && usesText != null)
                    Text(usesText, style: text.labelMedium),
                ],
              ),
            ),
            if (!stacked && usesText != null) ...[
              const SizedBox(width: 10),
              Text(usesText, style: text.labelMedium),
            ],
          ],
        ),
      ),
    );

    // The row's words stay out of the screen reader's way; the label says
    // it all, and the ink well adds the tap and focus actions. Removing has
    // its own action, as a swipe is hard to find without seeing it.
    final Widget row = Semantics(
      button: onTap != null,
      label: [
        name,
        ?shade,
        product.form.label(s),
        if (uses > 0) s.products.usedInSpoken(uses),
      ].join(', '),
      customSemanticsActions: onRemove == null
          ? null
          : {CustomSemanticsAction(label: s.products.remove): onRemove},
      // Its own colour, so the red of a swipe shows only beside it.
      child: Material(
        color: GlowColors.surface,
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(child: content),
        ),
      ),
    );

    if (onRemove == null) return row;
    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      background: const _RemoveBackground(),
      onDismissed: (_) => onRemove(),
      child: row,
    );
  }
}

/// What a row shows under it while it is swiped away.
class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: GlowColors.primary,
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlowLineIcon(
                GlowIconShape.trash,
                size: 18,
                strokeWidth: 1.9,
                color: Colors.white,
              ),
              const SizedBox(height: 3),
              Text(
                GlowStrings.of(context).products.remove,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 11.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A category a look needs that the user owns nothing in: a dashed empty
/// circle, the steps skipped without it, and "Ekle".
class _MissingRow extends StatelessWidget {
  const _MissingRow({required this.category, required this.note, this.onAdd});

  final ProductCategory category;

  /// "Clean Girl: 1 adım atlanıyor".
  final String note;

  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final stacked = _stacked(context);
    final add = onAdd == null
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              color: GlowColors.blushSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Text(
                s.products.add,
                style: text.labelMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GlowColors.accentDeep,
                ),
              ),
            ),
          );

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 36,
              child: CustomPaint(
                painter: DashedCirclePainter(color: GlowColors.primary),
                child: Center(
                  child: GlowLineIcon(
                    GlowIconShape.plus,
                    size: 16,
                    strokeWidth: 2.2,
                    color: GlowColors.accentDeep,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(category.label(s), style: text.titleMedium),
                  const SizedBox(height: 1),
                  Text(note, style: text.labelMedium),
                  if (stacked && add != null) ...[
                    const SizedBox(height: 6),
                    add,
                  ],
                ],
              ),
            ),
            if (!stacked && add != null) ...[
              const SizedBox(width: 10),
              add,
            ],
          ],
        ),
      ),
    );

    return Semantics(
      button: onAdd != null,
      label: [
        if (onAdd != null)
          s.products.addCategory(category.label(s))
        else
          category.label(s),
        s.products.notOwned,
        note,
      ].join('. '),
      child: Material(
        color: GlowColors.surface,
        child: InkWell(
          onTap: onAdd,
          child: ExcludeSemantics(child: content),
        ),
      ),
    );
  }
}

/// Said in place of the list when nothing is shown, with a way out.
class _Nothing extends StatelessWidget {
  const _Nothing({required this.message, this.action, this.onAction});

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final action = this.action;

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center, style: text.bodyMedium),
          if (action != null) ...[
            const SizedBox(height: 4),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: GlowColors.accentDeep,
                textStyle: text.titleMedium?.copyWith(fontSize: 14),
                minimumSize: const Size(48, 44),
              ),
              child: Text(action),
            ),
          ],
        ],
      ),
    );
  }
}
