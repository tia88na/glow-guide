import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/choice_sheet.dart';
import '../../widgets/dashed_path.dart';
import '../../widgets/face_zone_chart.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/whole_words_text.dart';
import '../settings/settings_list.dart';

/// The first screen: what the app does, in a picture and three steps, and a
/// button that asks for the camera. Design A ("Editoryal") on the canvas.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    this.onOpenCamera,
    this.onContinueWithoutCamera,
  });

  /// "Kamerayı aç" on the camera sheet: the camera side asks the phone for
  /// the permission and starts the scan.
  final VoidCallback? onOpenCamera;

  /// "Kamerasız devam et": the user picks the face traits by hand and
  /// watches the steps on the mannequin.
  final VoidCallback? onContinueWithoutCamera;

  static const _side = 20.0;

  Future<void> _askForCamera(BuildContext context) async {
    final choice = await showCameraPermissionSheet(context);
    switch (choice) {
      case CameraChoice.open:
        onOpenCamera?.call();
      case CameraChoice.withoutCamera:
        onContinueWithoutCamera?.call();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final text = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth - 2 * _side;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(_side, 8, _side, 0),
                      // At least as tall as the screen, so the picture can
                      // take the room the text leaves; with large text the
                      // page is taller and scrolls, the picture at its
                      // smallest.
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(0, constraints.maxHeight - 8),
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _Wordmark(),
                              const SizedBox(height: 10),
                              Flexible(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: _Hero.minHeight,
                                    maxHeight: math.max(
                                      _Hero.minHeight,
                                      width * _Hero.maxAspect,
                                    ),
                                  ),
                                  child: const _Hero(),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Semantics(
                                header: true,
                                child: WholeWordsText(
                                  s.welcome.title,
                                  width: width,
                                  style: text.headlineMedium?.copyWith(
                                    fontSize: 32,
                                    height: 1.12,
                                    letterSpacing: -0.48,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              const _Steps(),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              _BottomBar(onStart: () => _askForCamera(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The app's sparkle and its name, at the top of the page.
class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const GlowLineIcon(
            GlowIconShape.sparkle,
            size: 22,
            strokeWidth: 1.7,
            color: GlowColors.primary,
          ),
          const SizedBox(width: 8),
          Text(
            glowAppName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 22,
                  height: 1,
                  letterSpacing: -0.22,
                ),
          ),
        ],
      ),
    );
  }
}

/// The drawn face with the places for bronzer and blush marked on it, and a
/// named tag pointing at each.
class _Hero extends StatelessWidget {
  const _Hero();

  /// The face, its top cropped, as on the canvas.
  static const viewport = Rect.fromLTWH(-15, 64, 420, 364.8);

  /// Height for width at the most, as on the canvas (350 by 304): a taller
  /// picture would crop the sides of the face and leave the tags off it.
  static const maxAspect = 304 / 350;

  /// Height on a short phone or with large text.
  static const minHeight = 170.0;

  static const _zones = [
    ZoneId.templeLeft,
    ZoneId.templeRight,
    ZoneId.jawLeft,
    ZoneId.jawRight,
    ZoneId.noseSideLeft,
    ZoneId.noseSideRight,
    ZoneId.cheekLeft,
    ZoneId.cheekRight,
  ];

  static const _radius = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 12.5,
          height: 1.2,
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        );

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: glowCardShadow,
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The zones breathe; the tags over them need not repaint.
            RepaintBoundary(
              child: FaceZoneChart(
                zones: _zones,
                viewport: viewport,
                semanticLabel: s.welcome.heroSpoken,
              ),
            ),
            CustomPaint(
              painter: _HeroTagsPainter(
                bronzer: ProductCategory.bronzer.label(s),
                blush: ProductCategory.blush.label(s),
                style: labelStyle ?? const TextStyle(),
                textDirection: Directionality.of(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The white tags on the hero, each with a thin line to its zone.
///
/// They are part of the picture, which the screen reader describes as a
/// whole, and keep their size with large text: bigger, they would cover
/// the face they point at.
class _HeroTagsPainter extends CustomPainter {
  const _HeroTagsPainter({
    required this.bronzer,
    required this.blush,
    required this.style,
    required this.textDirection,
  });

  final String bronzer;
  final String blush;
  final TextStyle style;
  final TextDirection textDirection;

  // Where the lines start and end, in the face drawing's units: from under
  // the bronzer tag to the left temple, from the blush tag to the right
  // cheek.
  static const _bronzerFrom = Offset(95.4, 174.4);
  static const _bronzerTo = Offset(109.2, 206.8);
  static const _blushFrom = Offset(299.4, 329.2);
  static const _blushTo = Offset(259.8, 300.4);

  static const _height = 30.0;
  static const _swatch = 12.0;

  /// Where the bronzer line leaves its tag, from the tag's right end.
  static const _bronzerInset = 15.0;

  /// Room kept between a tag and the edge of the picture.
  static const _margin = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    final viewport = _Hero.viewport;
    final scale = math.max(
      size.width / viewport.width,
      size.height / viewport.height,
    );
    // The same placing as the face's: the viewport's middle in the middle,
    // scaled to cover.
    Offset place(Offset point) =>
        (point - viewport.center) * scale + size.center(Offset.zero);

    final bronzerWords = _words(bronzer);
    final from = place(_bronzerFrom);
    final bronzerTag = _keepInside(
      Rect.fromLTWH(
        from.dx + _bronzerInset - _width(bronzerWords),
        from.dy - _height,
        _width(bronzerWords),
        _height,
      ),
      size,
    );
    _line(
      canvas,
      Offset(bronzerTag.right - _bronzerInset, bronzerTag.bottom),
      place(_bronzerTo),
    );
    _tag(canvas, bronzerTag, bronzerWords);

    final blushWords = _words(blush);
    final blushFrom = place(_blushFrom);
    final blushTag = _keepInside(
      Rect.fromLTWH(
        blushFrom.dx,
        blushFrom.dy - _height / 2,
        _width(blushWords),
        _height,
      ),
      size,
    );
    _line(canvas, blushTag.centerLeft, place(_blushTo));
    _tag(canvas, blushTag, blushWords);

    bronzerWords.dispose();
    blushWords.dispose();
  }

  TextPainter _words(String text) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
        maxLines: 1,
      )..layout();

  /// The tag's width: the swatch, the words and the room around them.
  double _width(TextPainter words) => 9 + _swatch + 7 + words.width + 11;

  Rect _keepInside(Rect tag, Size size) {
    final dx = tag.left < _margin
        ? _margin - tag.left
        : math.min(0.0, size.width - _margin - tag.right);
    final dy = tag.top < _margin
        ? _margin - tag.top
        : math.min(0.0, size.height - _margin - tag.bottom);
    return tag.shift(Offset(dx, dy));
  }

  void _line(Canvas canvas, Offset from, Offset to) {
    const ink = Color(0xFF261D1A);
    canvas
      ..drawLine(
        from,
        to,
        Paint()
          ..color = ink.withValues(alpha: 0.55)
          ..strokeWidth = 1.2,
      )
      ..drawCircle(to, 2.4, Paint()..color = ink);
  }

  void _tag(Canvas canvas, Rect rect, TextPainter words) {
    final pill = RRect.fromRectAndRadius(rect, const Radius.circular(_height));
    canvas
      ..drawRRect(
        pill.shift(const Offset(0, 2)),
        Paint()
          ..color = const Color(0x1F261D1A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawRRect(pill, Paint()..color = GlowColors.surface);

    final swatch = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        rect.left + 9,
        rect.center.dy - _swatch / 2,
        _swatch,
        _swatch,
      ),
      const Radius.circular(4),
    );
    canvas
      ..drawRRect(swatch, Paint()..color = const Color(0x38B0573F))
      ..drawPath(
        dashedPath(
          Path()..addRRect(swatch.deflate(0.6)),
          dash: 2.6,
          gap: 1.6,
        ),
        Paint()
          ..color = GlowColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    words.paint(
      canvas,
      Offset(rect.left + 9 + _swatch + 7, rect.center.dy - words.height / 2),
    );
  }

  @override
  bool shouldRepaint(_HeroTagsPainter oldDelegate) =>
      oldDelegate.bronzer != bronzer ||
      oldDelegate.blush != blush ||
      oldDelegate.style != style ||
      oldDelegate.textDirection != textDirection;
}

/// The three steps the app takes the user through, numbered.
class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final w = GlowStrings.of(context).welcome;
    final steps = [
      (w.scanTitle, w.scanText),
      (w.pickTitle, w.pickText),
      (w.applyTitle, w.applyText),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: w.howItWorks,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (title, line)) in steps.indexed) ...[
            if (index > 0) const SizedBox(height: 14),
            _StepRow(number: index + 1, title: title, line: line),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.title,
    required this.line,
  });

  final int number;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Row(
        children: [
          // The number is the list's order, which a screen reader already
          // gives; it keeps its size, so it stays inside its circle.
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 32,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: GlowColors.blushSoft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: MediaQuery.withNoTextScaling(
                    child: Text(
                      '$number',
                      style: text.titleMedium?.copyWith(
                        fontSize: 14,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: GlowColors.accentDeep,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                const SizedBox(height: 1),
                Text(
                  line,
                  style: text.bodyMedium?.copyWith(
                    fontSize: 13.5,
                    height: 1.35,
                    color: GlowColors.inkFaint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Başlayalım" and the note under it, kept at the bottom of the screen.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, math.max(16, bottomInset + 8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: onStart,
            child: GlowButtonLabel(
              s.welcome.start,
              icon: GlowIconShape.arrowForward,
              iconFirst: false,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            s.welcome.noAccount,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  height: 1.4,
                  color: GlowColors.inkFaint,
                ),
          ),
        ],
      ),
    );
  }
}

/// What the user chose on the camera sheet.
enum CameraChoice { open, withoutCamera }

/// Asks for the camera before the scan: what the app does with the picture,
/// and a way on without it. Null when the user closes the sheet.
Future<CameraChoice?> showCameraPermissionSheet(BuildContext context) {
  return showChoiceSheet<CameraChoice>(
    context: context,
    builder: (context) => const CameraPermissionSheet(),
  );
}

/// The sheet [showCameraPermissionSheet] opens: it comes before the phone's
/// own permission question, which the camera side asks after "Kamerayı
/// aç".
class CameraPermissionSheet extends StatelessWidget {
  const CameraPermissionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final w = GlowStrings.of(context).welcome;

    return ChoiceSheet(
      icon: GlowIconShape.camera,
      title: w.cameraTitle,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, CameraChoice.open),
          child: GlowButtonLabel(w.openCamera, icon: GlowIconShape.camera),
        ),
        ChoiceSheetTextButton(
          w.withoutCamera,
          onPressed: () => Navigator.pop(context, CameraChoice.withoutCamera),
        ),
      ],
      children: [
        ChoiceSheetText(w.cameraLead),
        const SizedBox(height: 20),
        _Promise(
          icon: GlowIconShape.cloudOff,
          title: w.onPhoneTitle,
          line: w.onPhoneText,
        ),
        const SizedBox(height: 14),
        _Promise(
          icon: GlowIconShape.imageOff,
          title: w.notSavedTitle,
          line: w.notSavedText,
        ),
        const SizedBox(height: 14),
        _Promise(
          icon: GlowIconShape.toggle,
          title: w.revocableTitle,
          line: w.revocableText,
        ),
      ],
    );
  }
}

/// One thing the app promises about the camera: a tile, a title, a line.
class _Promise extends StatelessWidget {
  const _Promise({
    required this.icon,
    required this.title,
    required this.line,
  });

  final GlowIconShape icon;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsTile.icon(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.titleMedium?.copyWith(
                      fontSize: 15,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      height: 1.4,
                      color: GlowColors.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
