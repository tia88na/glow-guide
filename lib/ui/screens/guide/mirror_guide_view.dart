import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/round_mirror.dart';
import 'guide_camera_placeholder.dart';

/// One step of the brow or lip guide: what the mirror marks on the face.
enum MirrorGuideStep {
  /// Three lines from the nose wing for the left brow: where it starts,
  /// where it arches and where it ends.
  leftBrow,

  /// The same for the right brow.
  rightBrow,

  /// The bow of the upper lip, between its two peaks.
  lipBow,

  /// The upper lip's line from each corner up to the bow.
  lipCorners,

  /// The lower lip's line and its middle.
  lowerLip;

  /// What a screen reader says for the mirror on this step.
  String picture(GlowStrings s) => switch (this) {
        leftBrow => s.guide.browPicture(left: true),
        rightBrow => s.guide.browPicture(left: false),
        lipBow => s.guide.lipPicture(0),
        lipCorners => s.guide.lipPicture(1),
        lowerLip => s.guide.lipPicture(2),
      };
}

/// The two guides in the mirror, the product each is for and its steps.
enum MirrorGuide {
  brows(
    ProductCategory.browPencil,
    [MirrorGuideStep.leftBrow, MirrorGuideStep.rightBrow],
  ),
  lips(
    ProductCategory.lipLiner,
    [
      MirrorGuideStep.lipBow,
      MirrorGuideStep.lipCorners,
      MirrorGuideStep.lowerLip,
    ],
  );

  const MirrorGuide(this.product, this.steps);

  final ProductCategory product;
  final List<MirrorGuideStep> steps;
}

/// What the mirror of [MirrorGuideView] shows on [step]: the user's face
/// with the step's guide lines on it.
typedef GuideCameraBuilder = Widget Function(
  BuildContext context,
  MirrorGuideStep step,
);

/// The mirror of [MirrorGuideView]. Until the camera is connected it is a
/// drawn stand-in, the lines on the drawn face; connecting the camera is
/// swapping this one line for the live view, the lines placed on the face
/// it finds. Chips for the camera's state ("Yüzüne kilitlendi", "Canlı"
/// on the canvas) come with it.
Widget guideCameraView(BuildContext context, MirrorGuideStep step) =>
    GuideCameraPlaceholder(step: step);

/// The brow or the lip guide, one step at a time in a round mirror with the
/// step's guide lines; its title and what to do under it, the product it
/// takes, and buttons to go through the steps. Design C ("Ayna") on the
/// canvas; the "Kaş" and "Dudak" parts of the guides tab.
class MirrorGuideView extends StatefulWidget {
  const MirrorGuideView({
    super.key,
    required this.guide,
    required this.products,
    this.onAddProduct,
    this.onFinished,
    this.cameraView = guideCameraView,
  });

  final MirrorGuide guide;

  /// The user's products: the guide says whether the brow pencil or lip
  /// liner is among them.
  final List<UserProduct> products;

  /// "Ürünlerime ekle", when the user has no product for the guide.
  final ValueChanged<ProductCategory>? onAddProduct;

  /// "Bitir" on the last step, with the message to show: "Kaşların
  /// bitti." The guide then starts over.
  final ValueChanged<String>? onFinished;

  final GuideCameraBuilder cameraView;

  @override
  State<MirrorGuideView> createState() => _MirrorGuideViewState();
}

class _MirrorGuideViewState extends State<MirrorGuideView>
    with SingleTickerProviderStateMixin {
  var _index = 0;

  /// The share of the steps reached, drawn round the mirror.
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
    value: _share(0),
  );

  double _share(int index) => (index + 1) / widget.guide.steps.length;

  @override
  void didUpdateWidget(MirrorGuideView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.guide != widget.guide) {
      _index = 0;
      _ring.value = _share(0);
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  void _go(int index) {
    setState(() => _index = index);
    final share = _share(index);
    if (MediaQuery.disableAnimationsOf(context)) {
      _ring.value = share;
    } else {
      _ring.animateTo(share, curve: Curves.easeOutCubic);
    }
  }

  void _next() {
    if (_index < widget.guide.steps.length - 1) {
      _go(_index + 1);
      return;
    }
    final s = GlowStrings.of(context);
    widget.onFinished?.call(switch (widget.guide) {
      MirrorGuide.brows => s.guide.browsDone,
      MirrorGuide.lips => s.guide.lipsDone,
    });
    setState(() => _index = 0);
    _ring.value = _share(0);
  }

  /// "Sol kaş", or the product the lip guide is for: "Dudak kalemi".
  static String _stepName(GlowStrings s, MirrorGuideStep step) =>
      switch (step) {
        MirrorGuideStep.leftBrow => s.guide.leftBrow,
        MirrorGuideStep.rightBrow => s.guide.rightBrow,
        _ => ProductCategory.lipLiner.label(s),
      };

  static String _title(GlowStrings s, MirrorGuideStep step) => switch (step) {
        MirrorGuideStep.leftBrow ||
        MirrorGuideStep.rightBrow =>
          s.guide.browTitle,
        MirrorGuideStep.lipBow => s.guide.lipTitle(0),
        MirrorGuideStep.lipCorners => s.guide.lipTitle(1),
        MirrorGuideStep.lowerLip => s.guide.lipTitle(2),
      };

  static String _text(GlowStrings s, MirrorGuideStep step) => switch (step) {
        MirrorGuideStep.leftBrow ||
        MirrorGuideStep.rightBrow =>
          s.guide.browText,
        MirrorGuideStep.lipBow => s.guide.lipText(0),
        MirrorGuideStep.lipCorners => s.guide.lipText(1),
        MirrorGuideStep.lowerLip => s.guide.lipText(2),
      };

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final guide = widget.guide;
    final steps = guide.steps;
    final step = steps[_index];
    final last = _index == steps.length - 1;
    final onAddProduct = widget.onAddProduct;
    UserProduct? product;
    for (final owned in widget.products) {
      if (owned.category == guide.product) {
        product = owned;
        break;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The mirror and the words scroll when the screen is too short for
        // them; the buttons stay above the bottom bar.
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(
                  name: _stepName(s, step),
                  index: _index,
                  count: steps.length,
                ),
                const SizedBox(height: 8),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 350),
                    child: _GuideMirror(
                      step: step,
                      progress: _ring,
                      cameraView: widget.cameraView,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  child: Text(_title(s, step), style: text.headlineMedium),
                ),
                const SizedBox(height: 12),
                _ProductLine(
                  category: guide.product,
                  product: product,
                  onAdd: onAddProduct == null
                      ? null
                      : () => onAddProduct(guide.product),
                ),
                const SizedBox(height: 10),
                Text(_text(s, step), style: text.bodyLarge),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.paddingOf(context).bottom + 16,
          ),
          child: Row(
            children: [
              _BackButton(onPressed: _index > 0 ? () => _go(_index - 1) : null),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _next,
                  child: last
                      ? GlowButtonLabel(
                          s.guide.finish,
                          icon: GlowIconShape.check,
                        )
                      : GlowButtonLabel(
                          step == MirrorGuideStep.leftBrow
                              ? s.guide.toRightBrow
                              : s.guide.nextStep,
                          icon: GlowIconShape.arrowForward,
                          iconFirst: false,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Sol kaş · 1 / 2", and a dot for each step, the current one long.
class _Header extends StatelessWidget {
  const _Header({required this.name, required this.index, required this.count});

  final String name;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final step = index + 1;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);

    return Semantics(
      container: true,
      // Says the new step when the buttons move to it.
      liveRegion: true,
      label: '$name, ${s.guide.stepOfSpoken(step, count)}',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$name · ${s.guide.stepOf(step, count)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 12),
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              AnimatedContainer(
                duration: duration,
                curve: Curves.easeOut,
                width: i == index ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == index ? GlowColors.primary : GlowColors.handle,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The round mirror in its ring, the ring filled to the share of the steps
/// reached. One square whatever the mirror shows, so the camera's view
/// takes the drawn face's place without anything moving.
class _GuideMirror extends StatelessWidget {
  const _GuideMirror({
    required this.step,
    required this.progress,
    required this.cameraView,
  });

  final MirrorGuideStep step;
  final Animation<double> progress;
  final GuideCameraBuilder cameraView;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth;
          return Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: MirrorRingPainter(progress)),
                ),
              ),
              Center(
                child: SizedBox.square(
                  dimension: size * mirrorShare,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF2A2023),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x24261D1A),
                          blurRadius: 32,
                          offset: Offset(0, 12),
                        ),
                        BoxShadow(color: Colors.white, spreadRadius: 4),
                      ],
                    ),
                    child: ClipOval(
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 260),
                        layoutBuilder: (current, previous) => Stack(
                          fit: StackFit.expand,
                          children: [...previous, ?current],
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(step),
                          child: cameraView(context, step),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The product the guide takes: "Kaş kalemin: Açık kahve" on green when
/// the user has one, else "Dudak kalemin yok" and "Ürünlerime ekle".
class _ProductLine extends StatelessWidget {
  const _ProductLine({
    required this.category,
    required this.product,
    required this.onAdd,
  });

  final ProductCategory category;
  final UserProduct? product;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final product = this.product;
    final onAdd = this.onAdd;
    final chipStyle = text.labelMedium?.copyWith(
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w600,
    );

    if (product != null) {
      return _Chip(
        background: GlowColors.successTint,
        leading: const GlowLineIcon(
          GlowIconShape.check,
          size: 12,
          strokeWidth: 2.8,
          color: GlowColors.successText,
        ),
        text: Text(
          s.guide.yourProduct(category, product.shade),
          style: chipStyle?.copyWith(color: GlowColors.successText),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _Chip(
          background: GlowColors.blush,
          leading: const SizedBox.square(
            dimension: 6,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: GlowColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          text: Text(
            s.guide.noProduct(category),
            style: chipStyle?.copyWith(color: GlowColors.accentDeep),
          ),
        ),
        if (onAdd != null)
          TextButton(
            onPressed: onAdd,
            style: TextButton.styleFrom(
              foregroundColor: GlowColors.accentDeep,
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              textStyle: text.titleMedium?.copyWith(fontSize: 13.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlowLineIcon(
                  GlowIconShape.plus,
                  size: 16,
                  strokeWidth: 2.2,
                ),
                const SizedBox(width: 4),
                Flexible(child: Text(s.guide.addToProducts)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A rounded tint with a mark and a few words.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.background,
    required this.leading,
    required this.text,
  });

  final Color background;
  final Widget leading;
  final Widget text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 26),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 10, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading,
              const SizedBox(width: 6),
              Flexible(child: text),
            ],
          ),
        ),
      ),
    );
  }
}

/// The round button back to the step before; faded on the first step.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: IconButton(
        onPressed: onPressed,
        tooltip: GlowStrings.of(context).guide.previousStep,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(54),
          minimumSize: const Size.square(54),
          backgroundColor: GlowColors.surface,
          disabledBackgroundColor: GlowColors.surface,
          foregroundColor: GlowColors.ink,
          disabledForegroundColor: GlowColors.ink,
          side: const BorderSide(color: GlowColors.outlineStrong),
        ),
        icon: const GlowLineIcon(
          GlowIconShape.arrowBack,
          size: 20,
          strokeWidth: 2,
        ),
      ),
    );
  }
}
