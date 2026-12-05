import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_nav_bar.dart';
import '../../widgets/text_measure.dart';
import '../eye_guide/eye_guide_screen.dart';
import 'face_guide_view.dart';
import 'mirror_guide_view.dart';

/// The guides of the guides tab, in the order of its switch.
enum GuideTopic {
  face(GlowIconShape.faceOval),
  eye(GlowIconShape.eye),
  brow(GlowIconShape.brow),
  lips(GlowIconShape.lips);

  const GuideTopic(this.icon);

  final GlowIconShape icon;

  /// "Yüz", "Göz", "Kaş", "Dudak".
  String label(GlowStrings s) => switch (this) {
        face => s.guide.topicFace,
        eye => s.guide.topicEye,
        brow => s.guide.topicBrow,
        lips => s.guide.topicLips,
      };
}

/// The guides tab: a switch between the four guides at the top, the guide
/// under it.
///
/// * Yüz: contour, blush and highlighter for the user's face shape, before
///   and after ([FaceGuideView], design B "Önce ve sonra" on the canvas).
/// * Göz: eyeliner for the user's eyes ([EyeGuideView], design B
///   "Atölye").
/// * Kaş and Dudak: guide lines in the mirror, step by step
///   ([MirrorGuideView], design C "Ayna").
///
/// A guide keeps where the user was in it while another one is open.
class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    required this.profile,
    required this.products,
    this.initialTopic = GuideTopic.face,
    this.onTopicChanged,
    this.onTryOnFace,
    this.onPractice,
    this.onAddProduct,
    this.onGuideFinished,
    this.mirrorCameraView = guideCameraView,
    this.onTabSelected,
  });

  /// The scan's result: the face guide is for its face shape, the eye guide
  /// opens on its eye shape.
  final FaceProfile profile;

  /// The user's products: the brow and lip guides say whether there is a
  /// brow pencil or a lip liner among them.
  final List<UserProduct> products;

  final GuideTopic initialTopic;

  /// Called with the guide the user switches to, so the page can open on
  /// it again.
  final ValueChanged<GuideTopic>? onTopicChanged;

  /// The face guide's "Yüzümde dene".
  final VoidCallback? onTryOnFace;

  /// The eye guide's "Adım adım çiz": a style's steps as a look of their
  /// own.
  final ValueChanged<Look>? onPractice;

  /// "Ürünlerime ekle" in the brow or lip guide, with the product it lacks.
  final ValueChanged<ProductCategory>? onAddProduct;

  /// "Bitir" at the end of the brow or lip guide, with the message to show:
  /// "Kaşların bitti."
  final ValueChanged<String>? onGuideFinished;

  /// What the mirror of the brow and lip guides shows (see
  /// [GuideCameraBuilder]).
  final GuideCameraBuilder mirrorCameraView;

  /// A tab of the bottom bar.
  final ValueChanged<GlowTab>? onTabSelected;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  late GuideTopic _topic = widget.initialTopic;

  /// The guides opened so far. Each is built the first time it opens and
  /// then kept, so it is where the user left it when they come back.
  late final _opened = {widget.initialTopic};

  void _choose(GuideTopic topic) {
    if (topic == _topic) return;
    setState(() {
      _topic = topic;
      _opened.add(topic);
    });
    widget.onTopicChanged?.call(topic);
  }

  Widget _guide(GuideTopic topic) => switch (topic) {
        GuideTopic.face => FaceGuideView(
            profile: widget.profile,
            onTryOnFace: widget.onTryOnFace,
          ),
        // The same gap under the switch as the other guides have; the eye
        // still runs to the screen's sides.
        GuideTopic.eye => Padding(
            padding: const EdgeInsets.only(top: 10),
            child: EyeGuideView(
              profile: widget.profile,
              onPractice: widget.onPractice,
            ),
          ),
        GuideTopic.brow || GuideTopic.lips => MirrorGuideView(
            guide: topic == GuideTopic.brow
                ? MirrorGuide.brows
                : MirrorGuide.lips,
            products: widget.products,
            onAddProduct: widget.onAddProduct,
            onFinished: widget.onGuideFinished,
            cameraView: widget.mirrorCameraView,
          ),
      };

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        // The guides run on behind the floating bar.
        extendBody: true,
        bottomNavigationBar: GlowFloatingNavBar(
          selected: GlowTab.guide,
          onSelected: widget.onTabSelected,
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: _TopicBar(selected: _topic, onSelected: _choose),
              ),
              Expanded(
                child: IndexedStack(
                  index: _topic.index,
                  sizing: StackFit.expand,
                  children: [
                    for (final topic in GuideTopic.values)
                      if (_opened.contains(topic))
                        _guide(topic)
                      else
                        const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The four guides side by side in a tinted track, the open one on a white
/// tab. Each tab has its icon while every name fits a quarter of the track
/// with it, and drops it when only the names fit; with names too large for
/// a quarter, the tabs go two by two.
class _TopicBar extends StatelessWidget {
  const _TopicBar({required this.selected, required this.onSelected});

  final GuideTopic selected;
  final ValueChanged<GuideTopic> onSelected;

  static const _inset = 4.0;
  static const _gap = 2.0;
  static const _track = Color(0xFFEFE6E0);

  static TextStyle? labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 14,
            height: 1.25,
          );

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    var style = DefaultTextStyle.of(context).style.merge(labelStyle(context));
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final widest = GuideTopic.values
        .map((topic) => lineWidth(context, topic.label(s), style))
        .reduce(math.max);

    Widget row(List<GuideTopic> topics, {required bool icons}) =>
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, topic) in topics.indexed) ...[
                if (index > 0) const SizedBox(width: _gap),
                Expanded(
                  child: _TopicTab(
                    topic: topic,
                    selected: topic == selected,
                    showIcon: icons,
                    onTap: () => onSelected(topic),
                  ),
                ),
              ],
            ],
          ),
        );

    return Semantics(
      container: true,
      label: s.guide.topics,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _track,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final quarter =
                  (constraints.maxWidth - 3 * _gap) / 4 - 2 * _TopicTab.padding;
              if (widest + _TopicTab.iconRoom <= quarter) {
                return row(GuideTopic.values, icons: true);
              }
              if (widest <= quarter) {
                return row(GuideTopic.values, icons: false);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row(GuideTopic.values.sublist(0, 2), icons: true),
                  const SizedBox(height: _gap),
                  row(GuideTopic.values.sublist(2), icons: true),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopicTab extends StatelessWidget {
  const _TopicTab({
    required this.topic,
    required this.selected,
    required this.showIcon,
    required this.onTap,
  });

  final GuideTopic topic;
  final bool selected;
  final bool showIcon;
  final VoidCallback onTap;

  /// Between the tab's edges and its words.
  static const padding = 6.0;

  static const _iconSize = 17.0;
  static const _iconGap = 6.0;

  /// The width the icon takes beside the words.
  static const iconRoom = _iconSize + _iconGap;

  static const _radius = BorderRadius.all(Radius.circular(13));

  static const _shadow = [
    BoxShadow(color: Color(0x14261D1A), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x14261D1A), blurRadius: 10, offset: Offset(0, 4)),
  ];

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    // On the track inkFaint is too pale to read well (4.4 to 1).
    final colour = selected ? GlowColors.ink : GlowColors.inkSoft;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: topic.label(s),
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected
              ? GlowColors.surface
              : GlowColors.surface.withAlpha(0),
          borderRadius: _radius,
          boxShadow: selected ? _shadow : const [],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: _radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (showIcon) ...[
                      GlowLineIcon(
                        topic.icon,
                        size: _iconSize,
                        strokeWidth: 1.9,
                        color: colour,
                      ),
                      const SizedBox(width: _iconGap),
                    ],
                    // The bar picks a layout the names fit; only when even
                    // two by two is too narrow does a name shrink.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          topic.label(s),
                          maxLines: 1,
                          style: _TopicBar.labelStyle(context)?.copyWith(
                            color: colour,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
