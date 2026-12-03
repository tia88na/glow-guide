import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../l10n/glow_strings.dart';
import '../../widgets/look_step_row.dart';

/// Every step of [look] in a sheet: [current] marked, those in [done]
/// ticked, and those not in [doable] shown as skipped. Returns the index of
/// the step tapped, or null; a skipped step cannot be opened.
Future<int?> showStepListSheet({
  required BuildContext context,
  required Look look,
  required int current,
  required Set<int> done,
  required Set<int> doable,
}) {
  LookStepState stateOf(int index) {
    if (!doable.contains(index)) return LookStepState.noProduct;
    if (index == current) return LookStepState.current;
    if (done.contains(index)) return LookStepState.done;
    return LookStepState.upcoming;
  }

  return showModalBottomSheet<int>(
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
              child: Text(s.step.listTitle, style: text.titleLarge),
            ),
            const SizedBox(height: 2),
            Text(
              '${look.name} · ${s.steps(look.stepCount)}',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, step) in look.steps.indexed)
                      LookStepRow(
                        number: index + 1,
                        step: step,
                        state: stateOf(index),
                        onTap: doable.contains(index)
                            ? () => Navigator.pop(context, index)
                            : null,
                      ),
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
