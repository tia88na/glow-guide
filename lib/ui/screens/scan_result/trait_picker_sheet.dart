import 'package:material_ui/material_ui.dart';

import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../widgets/glow_line_icon.dart';

/// Bottom sheet for correcting one trait the scan found. Returns the chosen
/// value, or null when the sheet is closed without a choice.
Future<T?> showTraitPicker<T extends Enum>({
  required BuildContext context,
  required String title,
  required List<T> values,
  required T selected,
  required String Function(T value) labelOf,
}) {
  return showModalBottomSheet<T>(
    context: context,
    // Lets a long list take more than the default 9/16 of the screen; the
    // list scrolls when even that is not enough.
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _TraitPickerSheet<T>(
      title: title,
      values: values,
      selected: selected,
      labelOf: labelOf,
    ),
  );
}

class _TraitPickerSheet<T extends Enum> extends StatelessWidget {
  const _TraitPickerSheet({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(s.scan.pickerHint, style: text.bodyMedium),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Material(
                color: GlowColors.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: GlowColors.outline),
                ),
                child: Column(
                  children: [
                    for (final (index, value) in values.indexed) ...[
                      if (index > 0)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          indent: 16,
                          endIndent: 16,
                          color: GlowColors.divider,
                        ),
                      _OptionRow(
                        label: labelOf(value),
                        selected: value == selected,
                        onTap: () => Navigator.of(context).pop(value),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        );

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(child: Text(label, style: style)),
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
    );
  }
}
