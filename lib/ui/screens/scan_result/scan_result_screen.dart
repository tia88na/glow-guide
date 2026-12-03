import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/face_advice.dart';
import '../../data/face_profile_edit.dart';
import '../../data/labels.dart';
import '../../theme/glow_colors.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/mannequin_face.dart';
import 'trait_picker_sheet.dart';

/// Shown after the face scan: what the scan found, a way to correct each
/// trait, and two tips for this face. Design A ("Editoryal") on the canvas.
class ScanResultScreen extends StatefulWidget {
  const ScanResultScreen({
    super.key,
    required this.profile,
    this.preview,
    this.onRescan,
    this.onContinue,
  });

  /// What the scan found. The user can correct each trait here.
  final FaceProfile profile;

  /// Picture at the top. The camera side can pass the captured frame with
  /// its landmarks here; until then a drawn face stands in.
  final Widget? preview;

  /// "Tekrar tara". The button is disabled while this is null.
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
    final text = Theme.of(context).textTheme;
    final profile = _profile;
    final advice = adviceFor(profile);
    final onContinue = widget.onContinue;

    final tiles = [
      _traitTile<FaceShape>(
        icon: GlowIconShape.faceOval,
        label: 'Yüz şekli',
        value: profile.faceShape,
        values: FaceShape.values,
        labelOf: (value) => value.label,
        apply: (current, value) => current.copyWith(faceShape: value),
      ),
      _traitTile<EyeShape>(
        icon: GlowIconShape.eye,
        label: 'Göz tipi',
        value: profile.eyeShape,
        values: EyeShape.values,
        labelOf: (value) => value.label,
        apply: (current, value) => current.copyWith(eyeShape: value),
      ),
      _traitTile<SkinType>(
        icon: GlowIconShape.droplet,
        label: 'Cilt tipi',
        value: profile.skinType,
        values: SkinType.values,
        labelOf: (value) => value.label,
        apply: (current, value) => current.copyWith(skinType: value),
      ),
      _traitTile<Undertone>(
        icon: GlowIconShape.sun,
        label: 'Alt ton',
        value: profile.undertone,
        values: Undertone.values,
        labelOf: (value) => value.label,
        apply: (current, value) => current.copyWith(undertone: value),
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Hero(preview: widget.preview),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Yüzünü tanıdım', style: text.headlineMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Yanlış bir şey varsa dokunup değiştir.',
                            style: text.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          _TileGrid(tiles: tiles),
                          const SizedBox(height: 16),
                          Text('Senin için', style: text.titleSmall),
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
              onRescan: widget.onRescan,
              onContinue: onContinue == null ? null : () => onContinue(_profile),
            ),
          ],
        ),
      ),
    );
  }

  /// A tile showing one trait; tapping it opens the list to correct it.
  Widget _traitTile<T extends Enum>({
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

/// Dark status bar icons over the light picture.
const _overlayStyle = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: GlowColors.background,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class _Hero extends StatelessWidget {
  const _Hero({this.preview});

  final Widget? preview;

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
            preview ?? const MannequinFace(showScan: true),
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
            Text('Tarama tamamlandı', style: style),
          ],
        ),
      ),
    );
  }
}

/// Two columns; tiles in a row share the height of the taller one, so a
/// value that wraps to two lines does not make the grid ragged.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[i]),
                const SizedBox(width: 10),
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

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: '$label: $value. Değiştir',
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
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: GlowColors.blushSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GlowLineIcon(icon, color: GlowColors.accentDeep),
                  ),
                  const SizedBox(width: 12),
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
  const _BottomBar({required this.onRescan, required this.onContinue});

  final VoidCallback? onRescan;
  final VoidCallback? onContinue;

  static const _rescanLabel = 'Tekrar tara';
  static const _continueLabel = 'Devam et';
  static const _gap = 10.0;
  static const _iconSize = 18.0;
  static const _iconGap = 8.0;
  static const _padding = 18.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const padding = EdgeInsets.symmetric(horizontal: _padding);
    final rescan = OutlinedButton(
      onPressed: onRescan,
      style: OutlinedButton.styleFrom(padding: padding),
      child: const _ButtonLabel(
        _rescanLabel,
        GlowIconShape.refresh,
        iconFirst: true,
      ),
    );
    final next = FilledButton(
      onPressed: onContinue,
      style: FilledButton.styleFrom(padding: padding),
      child: const _ButtonLabel(_continueLabel, GlowIconShape.arrowForward),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, math.max(16, bottomInset + 8)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rescanWidth = _widthFor(context, _rescanLabel);
          final fitsInRow =
              rescanWidth + _gap + _widthFor(context, _continueLabel) <=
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
