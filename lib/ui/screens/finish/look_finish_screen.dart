import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_plan.dart';
import '../../data/look_run.dart';
import '../../data/look_text.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/dashed_circle.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/look_portrait.dart';
import '../../widgets/mannequin_face.dart';
import '../../widgets/whole_words_text.dart';

/// The page after a look's last step: the look's name with how it went,
/// and its steps in a card, each done, open, gone past, or skipped for
/// want of a product with a way to add one. After a look done on the face
/// it leads home; after one watched on the mannequin it offers to start
/// it on the face. Design B ("Özet kartı") on the canvas.
class LookFinishScreen extends StatelessWidget {
  const LookFinishScreen({
    super.key,
    required this.look,
    required this.products,
    required this.run,
    this.onHome,
    this.onAgain,
    this.onStartOnFace,
    this.onAddProduct,
    this.onClose,
  });

  final Look look;

  /// The user's products: which steps had none.
  final List<UserProduct> products;

  final LookRun run;

  /// "Ana sayfaya dön"; it closes the page when this is null.
  final VoidCallback? onHome;

  /// "Baştan yap", after a look done on the face. Disabled while null.
  final VoidCallback? onAgain;

  /// "Yüzümde başla", after a look watched on the mannequin. Disabled
  /// while null.
  final VoidCallback? onStartOnFace;

  /// "Ekle" on a step the user had no product for; without it the rows
  /// have no such button.
  final ValueChanged<ProductCategory>? onAddProduct;

  /// The cross at the top; it closes the page when this is null.
  final VoidCallback? onClose;

  /// Where the step at [index] stands after the run.
  _RowState _rowState(int index, LookStep step) {
    if (productForStep(step, products) == null) return _RowState.noProduct;
    if (run.leftOut.contains(index)) return _RowState.leftOut;
    return run.onFace && run.done.contains(index)
        ? _RowState.done
        : _RowState.open;
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final steps = look.steps;
    final onAddProduct = this.onAddProduct;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: GlowRoundButton(
                          icon: GlowIconShape.close,
                          tooltip: s.finish.close,
                          onPressed:
                              onClose ?? () => Navigator.maybePop(context),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Header(look: look, run: run),
                      const SizedBox(height: 24),
                      _StepsCard(
                        label: run.onFace
                            ? s.finish.stepsDone
                            : s.finish.stepsWatched,
                        rows: [
                          for (final (index, step) in steps.indexed)
                            _StepRow(
                              number: index + 1,
                              step: step,
                              state: _rowState(index, step),
                              onFace: run.onFace,
                              onAdd: onAddProduct == null
                                  ? null
                                  : () => onAddProduct(step.category),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              _Buttons(
                onFace: run.onFace,
                onHome: onHome ?? () => Navigator.maybePop(context),
                onAgain: onAgain,
                onStartOnFace: onStartOnFace,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How it went, the look's name and what it took, beside the face wearing
/// the look.
class _Header extends StatelessWidget {
  const _Header({required this.look, required this.run});

  final Look look;
  final LookRun run;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final minutes = estimatedMinutes(look);
    final done = run.done.length;

    final String meta;
    final String metaSpoken;
    if (run.onFace) {
      meta = s.finish.onFaceMeta(
        s.minutesShort(run.onFaceMinutes),
        s.steps(done),
      );
      metaSpoken = s.finish.onFaceMeta(
        s.minutesSpoken(run.onFaceMinutes),
        s.stepsSpoken(done),
      );
    } else {
      meta = s.finish.watchedMeta(
        s.steps(look.stepCount),
        minutes == null ? null : s.minutesShort(minutes),
      );
      metaSpoken = s.finish.watchedMeta(
        s.stepsSpoken(look.stepCount),
        minutes == null ? null : s.minutesSpoken(minutes),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                run.onFace ? s.finish.doneToday : s.finish.watched,
                style: text.titleSmall?.copyWith(color: GlowColors.accentDeep),
              ),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: WholeWordsText(
                  look.name,
                  style: text.headlineMedium?.copyWith(
                    fontSize: 34,
                    height: 1.12,
                    letterSpacing: -0.51,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                label: metaSpoken,
                excludeSemantics: true,
                child: Text(
                  meta,
                  style: text.bodyMedium?.copyWith(
                    height: 1.4,
                    color: GlowColors.inkFaint,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        _Avatar(look: look, onFace: run.onFace),
      ],
    );
  }
}

/// The face wearing the look in a circle with a white ring: in the dim
/// room of the camera after a look done on the face.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.look, required this.onFace});

  final Look look;
  final bool onFace;

  static const _size = 76.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: GlowColors.surface,
            width: 3,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: SizedBox.square(
          dimension: _size,
          child: ClipOval(
            child: MannequinFace(
              viewport: const Rect.fromLTWH(40, 96, 310, 310),
              makeup: makeupForLook(look),
              backdropColor: onFace ? const Color(0xFF3A2D2B) : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// White card of the look's steps, a thin line between them.
class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.label, required this.rows});

  /// What a screen reader says before the steps.
  final String label;

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: glowCardShadow,
        ),
        child: Material(
          color: GlowColors.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(start: 54, end: 16),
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
      ),
    );
  }
}

enum _RowState {
  /// Done on the face: a green tick.
  done,

  /// Not done, or only watched: the step's number.
  open,

  /// Gone past though the user had the product, say by picking a later
  /// step from the list of steps: the number in a plain ring, as the list
  /// of steps shows a step still to come, and "not done", or "not watched"
  /// after watching.
  leftOut,

  /// The user has no product for it: a dashed ring and "Ekle".
  noProduct,
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.step,
    required this.state,
    required this.onFace,
    required this.onAdd,
  });

  final int number;
  final LookStep step;
  final _RowState state;

  /// The look was done on the face: a skipped step "was" skipped rather
  /// than "will be", and one gone past was not done rather than not
  /// watched.
  final bool onFace;

  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final noProduct = state == _RowState.noProduct;
    final onAdd = this.onAdd;
    final line = switch (state) {
      _RowState.noProduct => onFace ? s.finish.skipped : s.finish.willSkip,
      _RowState.leftOut => onFace ? s.finish.notDone : s.finish.notWatched,
      _RowState.done || _RowState.open => stepZoneText(s, step),
    };

    final number = MediaQuery.withNoTextScaling(
      child: Text(
        '${this.number}',
        style: text.labelMedium?.copyWith(
          height: 1,
          fontWeight: FontWeight.w600,
          color: switch (state) {
            _RowState.noProduct => GlowColors.inkFaint,
            _RowState.leftOut => GlowColors.inkSoft,
            _RowState.done || _RowState.open => GlowColors.accentDeep,
          },
        ),
      ),
    );
    final mark = SizedBox.square(
      dimension: 28,
      child: switch (state) {
        _RowState.done => const DecoratedBox(
            decoration: BoxDecoration(
              color: GlowColors.successTint,
              shape: BoxShape.circle,
            ),
            child: GlowLineIcon(
              GlowIconShape.check,
              size: 15,
              strokeWidth: 2.6,
              color: GlowColors.successText,
            ),
          ),
        _RowState.open => DecoratedBox(
            decoration: const BoxDecoration(
              color: GlowColors.blushSoft,
              shape: BoxShape.circle,
            ),
            child: Center(child: number),
          ),
        _RowState.leftOut => DecoratedBox(
            decoration: BoxDecoration(
              color: GlowColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: GlowColors.outlineStrong),
            ),
            child: Center(child: number),
          ),
        _RowState.noProduct => CustomPaint(
            painter: const DashedCirclePainter(color: Color(0xFF9C8B82)),
            child: Center(child: number),
          ),
      },
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          14,
          8,
          noProduct && onAdd != null ? 6 : 16,
          8,
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                label: [
                  s.step.stepNumber(this.number),
                  step.title,
                  line,
                  if (state == _RowState.done) s.finish.doneSpoken,
                ].join(', '),
                excludeSemantics: true,
                child: Row(
                  children: [
                    mark,
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WholeWordsText(
                            step.title,
                            style: text.titleMedium?.copyWith(
                              fontSize: 15,
                              color: noProduct
                                  ? GlowColors.inkFaint
                                  : GlowColors.ink,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            line,
                            style: text.labelMedium?.copyWith(
                              color: GlowColors.inkFaint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (noProduct && onAdd != null)
              TextButton(
                onPressed: onAdd,
                style: TextButton.styleFrom(
                  foregroundColor: GlowColors.accentDeep,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: text.titleMedium?.copyWith(fontSize: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  s.finish.add,
                  semanticsLabel: s.finish.addSpoken(step.category.label(s)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The main button and the quiet one under it, kept at the bottom.
class _Buttons extends StatelessWidget {
  const _Buttons({
    required this.onFace,
    required this.onHome,
    required this.onAgain,
    required this.onStartOnFace,
  });

  final bool onFace;
  final VoidCallback onHome;
  final VoidCallback? onAgain;
  final VoidCallback? onStartOnFace;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, math.max(16, bottomInset + 8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: onFace
            ? [
                FilledButton(
                  onPressed: onHome,
                  child: GlowButtonLabel(
                    s.finish.home,
                    icon: GlowIconShape.home,
                  ),
                ),
                const SizedBox(height: 4),
                _QuietButton(
                  s.finish.again,
                  icon: GlowIconShape.restart,
                  onPressed: onAgain,
                ),
              ]
            : [
                FilledButton(
                  onPressed: onStartOnFace,
                  child: GlowButtonLabel(
                    s.step.startOnFace,
                    icon: GlowIconShape.camera,
                  ),
                ),
                const SizedBox(height: 4),
                _QuietButton(s.finish.home, onPressed: onHome),
              ],
      ),
    );
  }
}

/// Plain words under the main button, with an optional small icon.
class _QuietButton extends StatelessWidget {
  const _QuietButton(this.text, {this.icon, this.onPressed});

  final String text;
  final GlowIconShape? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return Center(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: GlowColors.inkSoft,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              GlowLineIcon(icon, size: 17, strokeWidth: 1.9),
              const SizedBox(width: 7),
            ],
            Flexible(child: Text(text, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}
