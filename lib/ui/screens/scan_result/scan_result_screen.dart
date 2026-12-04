import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/face_advice.dart';
import '../../data/face_profile_edit.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/text_measure.dart';
import '../../widgets/mannequin_face.dart';
import 'trait_picker_sheet.dart';

/// Shown after the face scan: what the scan found, a way to correct each
/// trait, and two tips for this face. Design A ("Editoryal") on the canvas.
///
/// After "Yüzünü kur" it shows the traits picked there, with
/// [pickedByHand].
class ScanResultScreen extends StatefulWidget {
  const ScanResultScreen({
    super.key,
    required this.profile,
    this.pickedByHand = false,
    this.preview,
    this.onRescan,
    this.onContinue,
  });

  /// What the scan found, or what was picked by hand. The user can correct
  /// each trait here.
  final FaceProfile profile;

  /// The traits were picked by hand on "Yüzünü kur", not found by a scan.
  /// The page then does not speak of a scan: no "Tarama tamamlandı", a
  /// title of its own, and "Yüzünü tara" in place of "Tekrar tara". At the
  /// top is the drawn face with the traits as they stand, in place of
  /// [preview].
  final bool pickedByHand;

  /// Picture at the top. The camera side can pass the captured frame with
  /// its landmarks here; until then a drawn face stands in.
  final Widget? preview;

  /// "Tekrar tara", or "Yüzünü tara" with [pickedByHand]. The button is
  /// disabled while this is null.
  final VoidCallback? onRescan;

  /// "Devam et", with the profile as the user left it.
  final ValueChanged<FaceProfile>? onContinue;

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  late FaceProfile _profile = widget.profile;

  @override
  void didUpdateWidget(ScanResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.profile, widget.profile)) {
      _profile = widget.profile;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;
    final profile = _profile;
    final advice = adviceFor(s, profile);
    final onContinue = widget.onContinue;
    final byHand = widget.pickedByHand;
    final picture = byHand
        ? MannequinFace(
            faceShape: profile.faceShape,
            eyeShape: profile.eyeShape,
            skinType: profile.skinType,
            undertone: profile.undertone,
            earrings: true,
            semanticLabel: s.faceBuilder.preview([
              profile.faceShape.phrase(s),
              profile.eyeShape.phrase(s),
              profile.skinType.phrase(s),
              profile.undertone.phrase(s),
            ]),
          )
        : widget.preview ?? const MannequinFace(showScan: true);

    final tiles = [
      _traitTile<FaceShape>(
        icon: GlowIconShape.faceOval,
        label: s.scan.faceShape,
        value: profile.faceShape,
        values: FaceShape.values,
        labelOf: (value) => value.label(s),
        apply: (current, value) => current.copyWith(faceShape: value),
      ),
      _traitTile<EyeShape>(
        icon: GlowIconShape.eye,
        label: s.scan.eyeShape,
        value: profile.eyeShape,
        values: EyeShape.values,
        labelOf: (value) => value.label(s),
        apply: (current, value) => current.copyWith(eyeShape: value),
      ),
      _traitTile<SkinType>(
        icon: GlowIconShape.droplet,
        label: s.scan.skinType,
        value: profile.skinType,
        values: SkinType.values,
        labelOf: (value) => value.label(s),
        apply: (current, value) => current.copyWith(skinType: value),
      ),
      _traitTile<Undertone>(
        icon: GlowIconShape.sun,
        label: s.scan.undertone,
        value: profile.undertone,
        values: Undertone.values,
        labelOf: (value) => value.label(s),
        apply: (current, value) => current.copyWith(undertone: value),
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Hero(picture: picture, scanDone: !byHand),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            byHand ? s.scan.pickedTitle : s.scan.title,
                            style: text.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            byHand ? s.scan.pickedHint : s.scan.correctHint,
                            style: text.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          _TileGrid(tiles: tiles),
                          const SizedBox(height: 16),
                          Text(s.scan.forYou, style: text.titleSmall),
                          for (final (index, tip) in advice.indexed) ...[
                            const SizedBox(height: 10),
                            // The first tip is the main one and gets the tint.
                            _AdviceCard(advice: tip, tinted: index == 0),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _BottomBar(
              rescanLabel: byHand ? s.scan.scanFace : s.scan.rescan,
              rescanIcon:
                  byHand ? GlowIconShape.scanFace : GlowIconShape.refresh,
              onRescan: widget.onRescan,
              onContinue: onContinue == null ? null : () => onContinue(_profile),
            ),
          ],
        ),
      ),
    );
  }

  /// A tile showing one trait; tapping it opens the list to correct it.
  _TraitTile _traitTile<T extends Enum>({
    required GlowIconShape icon,
    required String label,
    required T value,
    required List<T> values,
    required String Function(T value) labelOf,
    required FaceProfile Function(FaceProfile profile, T value) apply,
  }) {
    return _TraitTile(
      icon: icon,
      label: label,
      value: labelOf(value),
      onTap: () async {
        final picked = await showTraitPicker<T>(
          context: context,
          title: label,
          values: values,
          selected: value,
          labelOf: labelOf,
        );
        if (!mounted || picked == null || picked == value) return;
        setState(() => _profile = apply(_profile, picked));
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.picture, required this.scanDone});

  final Widget picture;

  /// Puts "Tarama tamamlandı" over the picture.
  final bool scanDone;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Same proportions as the canvas (390 × 318), capped on wide screens.
    final height = math.min(media.size.width * 318 / 390, 440.0);

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            picture,
            if (scanDone)
              Positioned(
                left: 20,
                top: media.padding.top + 10,
                child: const _ScanDoneChip(),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScanDoneChip extends StatelessWidget {
  const _ScanDoneChip();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 13,
          height: 1.2,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.night.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 8, 13, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: GlowColors.scanGreenBright,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(GlowStrings.of(context).scan.scanDone, style: style),
          ],
        ),
      ),
    );
  }
}

/// Two columns; tiles in a row share the height of the taller one, so a
/// value that wraps to two lines does not make the grid ragged. When a word
/// of some tile is too wide for half the width, as "Combination" is on most
/// phones, each tile takes a row of its own instead of breaking the word.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<_TraitTile> tiles;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - _gap) / 2;
        if (!tiles.every((tile) => tile.wordsFit(context, half))) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, tile) in tiles.indexed) ...[
                if (index > 0) const SizedBox(height: _gap),
                tile,
              ],
            ],
          );
        }
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += 2) ...[
              if (i > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tiles[i]),
                    const SizedBox(width: _gap),
                    Expanded(
                      child: i + 1 < tiles.length
                          ? tiles[i + 1]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TraitTile extends StatelessWidget {
  const _TraitTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final GlowIconShape icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  static const _padding = 12.0;
  static const _iconBox = 38.0;
  static const _iconGap = 12.0;

  /// Whether every word of the label and the value fits on a line of a
  /// tile [width] wide.
  bool wordsFit(BuildContext context, double width) {
    final room = width - 2 * _padding - _iconBox - _iconGap;
    final text = Theme.of(context).textTheme;
    final base = DefaultTextStyle.of(context).style;
    return widestWord(context, label, base.merge(text.labelMedium)) <= room &&
        widestWord(context, value, base.merge(text.titleMedium)) <= room;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: GlowStrings.of(context).scan.traitSpoken(label, value),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: GlowColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: GlowColors.outline),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 66),
            child: Padding(
              padding: const EdgeInsets.all(_padding),
              child: Row(
                children: [
                  Container(
                    width: _iconBox,
                    height: _iconBox,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: GlowColors.blushSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GlowLineIcon(icon, color: GlowColors.accentDeep),
                  ),
                  const SizedBox(width: _iconGap),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: text.labelMedium),
                        const SizedBox(height: 2),
                        Text(value, style: text.titleMedium),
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
}

class _AdviceCard extends StatelessWidget {
  const _AdviceCard({required this.advice, required this.tinted});

  final FaceAdvice advice;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final icon = switch (advice.topic) {
      AdviceTopic.contour => GlowIconShape.contour,
      AdviceTopic.skin => GlowIconShape.droplet,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: tinted ? GlowColors.blush : GlowColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: tinted ? null : Border.all(color: GlowColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: GlowLineIcon(icon, color: GlowColors.accentDeep),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: advice.lead,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: GlowColors.ink,
                    ),
                  ),
                  TextSpan(text: ' ${advice.body}'),
                ],
              ),
              style: text.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.rescanLabel,
    required this.rescanIcon,
    required this.onRescan,
    required this.onContinue,
  });

  /// "Tekrar tara" or "Yüzünü tara", and its icon.
  final String rescanLabel;
  final GlowIconShape rescanIcon;

  final VoidCallback? onRescan;
  final VoidCallback? onContinue;

  static const _gap = 10.0;
  static const _iconSize = 18.0;
  static const _iconGap = 8.0;
  static const _padding = 18.0;

  @override
  Widget build(BuildContext context) {
    final continueLabel = GlowStrings.of(context).scan.continueLabel;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const padding = EdgeInsets.symmetric(horizontal: _padding);
    final rescan = OutlinedButton(
      onPressed: onRescan,
      style: OutlinedButton.styleFrom(padding: padding),
      child: _ButtonLabel(rescanLabel, rescanIcon, iconFirst: true),
    );
    final next = FilledButton(
      onPressed: onContinue,
      style: FilledButton.styleFrom(padding: padding),
      child: _ButtonLabel(continueLabel, GlowIconShape.arrowForward),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, math.max(16, bottomInset + 8)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rescanWidth = _widthFor(context, rescanLabel);
          final fitsInRow =
              rescanWidth + _gap + _widthFor(context, continueLabel) <=
                  constraints.maxWidth;
          if (!fitsInRow) {
            // Large text or a narrow phone: one button per line, the main
            // one first, instead of labels broken over several lines.
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [next, const SizedBox(height: _gap), rescan],
            );
          }
          // "Tekrar tara" as wide as its label, the main button gets the
          // rest: close to the canvas's 2 : 3 split, without cutting the
          // label on small phones.
          return Row(
            children: [
              SizedBox(width: rescanWidth, child: rescan),
              const SizedBox(width: _gap),
              Expanded(child: next),
            ],
          );
        },
      ),
    );
  }

  /// Width a button needs for its icon and its label on one line.
  double _widthFor(BuildContext context, String label) {
    final style = Theme.of(context)
        .filledButtonTheme
        .style
        ?.textStyle
        ?.resolve(const <WidgetState>{});
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble() + 1 + _iconSize + _iconGap + 2 * _padding;
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.text, this.icon, {this.iconFirst = false});

  final String text;
  final GlowIconShape icon;
  final bool iconFirst;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(width: _BottomBar._iconGap);
    final glyph = GlowLineIcon(
      icon,
      size: _BottomBar._iconSize,
      strokeWidth: 1.9,
    );
    final label = Flexible(child: Text(text, textAlign: TextAlign.center));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: iconFirst ? [glyph, gap, label] : [label, gap, glyph],
    );
  }
}
