import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../camera/face_analyzer.dart';
import '../../camera/face_camera_view.dart';
import '../../camera/face_tracker.dart';
import '../../camera/live_face.dart';
import '../../camera/skin_sample.dart';
import '../../models/look.dart';
import '../data/labels.dart';
import '../l10n/glow_strings.dart';
import '../theme/glow_colors.dart';
import '../theme/system_bars.dart';
import '../widgets/glow_round_button.dart';

/// The colours of the points the skin is read at, on the camera and next
/// to the colours read there.
const _cheekMark = Color(0xFFFFD54F);
const _foreheadMark = Color(0xFF4DD0E1);

/// The live scan's numbers, to check the scan on a phone and to tune its
/// thresholds. The camera shows the lines the face is measured along and
/// the points the skin's colours are read at; under it is each number the
/// scan decides by, next to its threshold from `face_analyzer.dart`.
///
/// For the developer menu: its words are not in l10n/.
class ScanProbeScreen extends StatelessWidget {
  const ScanProbeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tr = GlowStrings.of(context).language == GlowLanguage.tr;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowCameraSystemBars,
      child: Scaffold(
        backgroundColor: GlowColors.background,
        body: Column(
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.42,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // The camera's message when it can't start has to fit
                  // in this box, which is as tall on every text size.
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: FaceCameraView(
                      showStatus: false,
                      overlay: (face) => ScanProbePainter(
                        face: face,
                        cheekLabel: tr ? 'Yanak' : 'Cheek',
                        foreheadLabel: tr ? 'Alın' : 'Forehead',
                      ),
                    ),
                  ),
                  const SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: GlowBackButton(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(child: _ProbePanel()),
          ],
        ),
      ),
    );
  }
}

/// Over the camera: the lines the face is measured along, and a ring round
/// each point the skin's colours are read at, with the square of pixels
/// read there in the middle of it.
class ScanProbePainter extends CustomPainter {
  ScanProbePainter({
    required this.face,
    required this.cheekLabel,
    required this.foreheadLabel,
  }) : super(repaint: face);

  final ValueListenable<FaceFrame?> face;
  final String cheekLabel;
  final String foreheadLabel;

  /// The face's length, cheekbones, forehead, jaw and chin, and the line
  /// between the eyes the head's tilt is read from.
  static const _spans = [
    (10, 152),
    (234, 454),
    (54, 284),
    (172, 397),
    (149, 378),
    (33, 263),
  ];

  /// Where the tracker reads the skin: the cheeks, and the forehead.
  static const _cheeks = [50, 280, 123, 352];
  static const _forehead = 151;

  /// The side of the square read round each point, in camera pixels.
  static const _patch = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = face.value;
    if (frame == null ||
        size.isEmpty ||
        frame.points.length < 468 ||
        frame.imageSize.isEmpty) {
      return;
    }
    final live = LiveFace(frame.points, size);
    final unit = live.eyeWidth;

    final span = Paint()
      ..color = const Color(0xB3FFFFFF)
      ..strokeWidth = math.max(1.0, unit * 0.02);
    for (final (from, to) in _spans) {
      canvas.drawLine(live.p(from), live.p(to), span);
    }

    // The picture is drawn at the box's size: the camera's pixels scale by
    // the same factor.
    final square = _patch * size.width / frame.imageSize.width;
    final labelSize = size.width * 0.034;
    void mark(int landmark, Color colour) {
      final centre = live.p(landmark);
      canvas
        ..drawCircle(
          centre,
          unit * 0.14,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1.5, unit * 0.03)
            ..color = colour,
        )
        ..drawRect(
          Rect.fromCenter(center: centre, width: square, height: square),
          Paint()..color = colour,
        );
    }

    for (final landmark in _cheeks) {
      mark(landmark, _cheekMark);
    }
    mark(_forehead, _foreheadMark);

    _label(
      canvas,
      foreheadLabel,
      live.p(_forehead) - Offset(0, unit * 0.2 + labelSize),
      _foreheadMark,
      labelSize,
    );
    for (final landmark in const [50, 280]) {
      _label(
        canvas,
        cheekLabel,
        live.p(landmark) + Offset(0, unit * 0.2),
        _cheekMark,
        labelSize,
      );
    }
  }

  /// [text] centred under [top].
  void _label(
    Canvas canvas,
    String text,
    Offset top,
    Color colour,
    double fontSize,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: colour,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, top - Offset(painter.width / 2, 0))
      ..dispose();
  }

  @override
  bool shouldRepaint(ScanProbePainter oldDelegate) =>
      oldDelegate.face != face ||
      oldDelegate.cheekLabel != cheekLabel ||
      oldDelegate.foreheadLabel != foreheadLabel;
}

/// The numbers under the camera, four times a second.
class _ProbePanel extends StatefulWidget {
  const _ProbePanel();

  @override
  State<_ProbePanel> createState() => _ProbePanelState();
}

class _ProbePanelState extends State<_ProbePanel> {
  final _tracker = FaceTracker.instance;

  /// The latest frames of a face looking straight at the camera, at most
  /// [framesToAverage]: the shapes are read from their average, as the
  /// scan reads them.
  final _frames = <FaceMeasures>[];

  /// The latest samples taken in good light off such a face, at most
  /// [colourSamples]: the skin type and the undertone are read from them.
  final _samples = <SkinSample>[];

  FaceFrame? _frame;
  _Pose? _pose;
  bool _frontal = false;
  SkinSample? _sample;
  int _sampleCount = 0;
  late final Timer _refresh;

  @override
  void initState() {
    super.initState();
    _tracker.face.addListener(_onFace);
    _tracker.skin.addListener(_onSkin);
    _onFace();
    // The numbers move with every frame; four times a second they can
    // still be read.
    _refresh = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refresh.cancel();
    _tracker.face.removeListener(_onFace);
    _tracker.skin.removeListener(_onSkin);
    super.dispose();
  }

  void _onFace() {
    final frame = _tracker.face.value;
    _frame = frame;
    _pose = frame == null ? null : _Pose.of(frame);
    final measures =
        frame == null ? null : measure(frame.points, frame.imageSize);
    _frontal = measures != null;
    if (measures == null) return;
    _frames.add(measures);
    if (_frames.length > framesToAverage) _frames.removeAt(0);
  }

  void _onSkin() {
    final sample = _tracker.skin.value;
    if (sample == null) return;
    _sample = sample;
    _sampleCount++;
    // As the scan counts them: in good light, off a face looking straight
    // at the camera.
    if (isLowLight(sample) || !_frontal) return;
    _samples.add(sample);
    if (_samples.length > colourSamples) _samples.removeAt(0);
  }

  void _countAgain() {
    setState(() {
      _frames.clear();
      _samples.clear();
      _sampleCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final f = _Format(s.language == GlowLanguage.tr);
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(f.t('Tarama ölçüleri', 'Scan measures'), style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          f.t(
            'Taramanın karar verdiği sayılar, eşikleriyle. Eşikler '
                'face_analyzer.dart dosyasında.',
            'The numbers the scan decides by, with their thresholds. The '
                'thresholds are in face_analyzer.dart.',
          ),
          style: text.bodyMedium?.copyWith(color: GlowColors.inkSoft),
        ),
        const SizedBox(height: 16),
        _poseCard(f),
        const SizedBox(height: 12),
        _skinCard(s, f),
        const SizedBox(height: 12),
        _faceCard(s, f),
        const SizedBox(height: 12),
        _eyeCard(s, f),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: _countAgain,
            child: Text(f.t('Baştan say', 'Count again')),
          ),
        ),
      ],
    );
  }

  Widget _skinCard(GlowStrings s, _Format f) {
    final sample = _sample;
    final count =
        f.t('$_sampleCount\u00A0örnek', '$_sampleCount\u00A0samples');
    if (sample == null) {
      return _Card(
        title: f.t('Deri ve ışık', 'Skin and light'),
        trailing: count,
        children: [
          _Note(
            f.t(
              'Yüz bulununca saniyede bir örnek alınır.',
              'Once a face is found, a sample comes every second.',
            ),
          ),
        ],
      );
    }
    final hue = labHue(sample.cheek);
    return _Card(
      title: f.t('Deri ve ışık', 'Skin and light'),
      trailing: count,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Swatch(
                label: f.t('Yanaklar', 'Cheeks'),
                colour: sample.cheek,
                mark: _cheekMark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Swatch(
                label: f.t('Alın', 'Forehead'),
                colour: sample.forehead,
                mark: _foreheadMark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Note(
          f.t(
            'Kırmızı kapak: alındaki işarete tutunca Alın kutusu kırmızıya '
                'döner. Yanaklar iki yanağın ortalaması, kapak tek yanaktaysa '
                'yarı yarıya kızarır.',
            'Red cap: held on the forehead mark, it turns the Forehead box '
                'red. Cheeks is the average of both cheeks, so a cap on one '
                'cheek turns it half red.',
          ),
        ),
        _Measure(
          f.t('Parlaklık', 'Brightness'),
          f.n(sample.brightness, 0),
          rules: [
            (
              '${f.t('Işık az', 'Too dark')} < '
                  '${f.n(lowLightBrightness, 0)}',
              isLowLight(sample),
            ),
          ],
        ),
        _Measure(
          f.t('Parlama, yanaklar', 'Shine, cheeks'),
          f.pct(sample.cheekShine),
          rules: [
            (
              '${f.t('Parlıyor', 'Shines')} > ${f.pct(oilyShine)}',
              sample.cheekShine > oilyShine,
            ),
          ],
        ),
        _Measure(
          f.t('Parlama, alın', 'Shine, forehead'),
          f.pct(sample.foreheadShine),
          rules: [
            (
              '${f.t('Parlıyor', 'Shines')} > ${f.pct(oilyShine)}',
              sample.foreheadShine > oilyShine,
            ),
          ],
        ),
        _Measure(
          f.t('Yanakların ton açısı', 'Cheeks\' hue angle'),
          f.deg(hue),
          rules: [
            ('${f.t('Sıcak', 'Warm')} > ${f.deg(warmHue)}', hue > warmHue),
            ('${f.t('Soğuk', 'Cool')} < ${f.deg(coolHue)}', hue < coolHue),
          ],
        ),
        const SizedBox(height: 4),
        if (_samples.isEmpty)
          _Note(
            f.t(
              'Sonuç için örnekler düz bakan yüzden, yeterli ışıkta sayılır.',
              'For a result, samples count off a face looking straight at '
                  'the camera, in good light.',
            ),
          )
        else ...[
          _Verdict(
            f.t('Cilt tipi', 'Skin type'),
            classifySkin(_samples).label(s),
            f.t(
              'son ${_samples.length}\u00A0örnek',
              'last ${_samples.length}\u00A0samples',
            ),
          ),
          _Verdict(
            f.t('Alt ton', 'Undertone'),
            classifyUndertone(_samples).label(s),
            f.t(
              'son ${_samples.length}\u00A0örnek',
              'last ${_samples.length}\u00A0samples',
            ),
          ),
        ],
      ],
    );
  }

  Widget _poseCard(_Format f) {
    final frame = _frame;
    final pose = _pose;
    final (status, good) = switch (pose) {
      null => (f.t('Yüz yok', 'No face'), false),
      _Pose(:final noseOff) when noseOff > maxNoseOffCentre => (
          f.t('Baş dönük', 'Head turned'),
          false,
        ),
      _Pose(:final tilt) when tilt > maxHeadTilt => (
          f.t('Baş eğik', 'Head tilted'),
          false,
        ),
      _Pose() => (f.t('Düz bakıyor', 'Looking straight'), true),
    };
    return _Card(
      title: f.t('Duruş', 'Pose'),
      trailing: status,
      trailingColour: good ? GlowColors.successText : GlowColors.accentDeep,
      children: [
        if (pose == null)
          _Note(
            f.t(
              'Yüzler yalnız düz bakarken ölçülür.',
              'Faces are measured only while they look straight ahead.',
            ),
          )
        else ...[
          _Measure(
            f.t('Burnun ortadan kayması', 'Nose off the middle'),
            f.pct(pose.noseOff),
            rules: [
              (
                '${f.t('Dönük', 'Turned')} > ${f.pct(maxNoseOffCentre)}',
                pose.noseOff > maxNoseOffCentre,
              ),
            ],
          ),
          _Measure(
            f.t('Göz hattının eğimi', 'Tilt of the eye line'),
            f.deg(pose.tilt),
            rules: [
              (
                '${f.t('Eğik', 'Tilted')} > ${f.deg(maxHeadTilt)}',
                pose.tilt > maxHeadTilt,
              ),
            ],
          ),
        ],
        if (frame != null)
          _Measure(
            f.t('Görüntü', 'Picture'),
            '${frame.imageSize.width.round()}\u00A0×\u00A0'
                '${frame.imageSize.height.round()}',
          ),
      ],
    );
  }

  /// "12 / 30 kare": how many frames the shapes are read from, in one
  /// piece.
  String _frameCount(_Format f) => f.t(
        '${_frames.length}\u00A0/\u00A0$framesToAverage\u00A0kare',
        '${_frames.length}\u00A0/\u00A0$framesToAverage\u00A0frames',
      );

  Widget _faceCard(GlowStrings s, _Format f) {
    if (_frames.isEmpty) {
      return _Card(
        title: f.t('Yüz şekli', 'Face shape'),
        trailing: _frameCount(f),
        children: [_waiting(f)],
      );
    }
    final m = FaceMeasures.average(_frames);
    final length = m.length / m.cheekbones;
    final overForehead = m.cheekbones / m.forehead;
    final overJaw = m.cheekbones / m.jaw;
    final chin = m.chin / m.cheekbones;
    final foreheadOverJaw = m.forehead / m.jaw;
    final jaw = m.jaw / m.cheekbones;
    return _Card(
      title: f.t('Yüz şekli', 'Face shape'),
      trailing: _frameCount(f),
      children: [
        _Measure(
          f.t('Boy / elmacık kemikleri', 'Length / cheekbones'),
          f.n(length),
          rules: [
            (
              '${FaceShape.longOval.label(s)} > ${f.n(longFaceRatio)}',
              length > longFaceRatio,
            ),
            (
              '${f.t('Kısa yüz', 'Short face')} < ${f.n(shortFaceRatio)} '
                  '${f.t('(kare ya da yuvarlak)', '(square or round)')}',
              length < shortFaceRatio,
            ),
          ],
        ),
        _Measure(
          f.t('Elmacık / alın', 'Cheekbones / forehead'),
          f.n(overForehead),
          rules: [
            (
              '${FaceShape.diamond.label(s)} > '
                  '${f.n(diamondCheekboneRatio)} '
                  '${f.t('(dar çeneyle)', '(with a narrow chin)')}',
              overForehead > diamondCheekboneRatio,
            ),
          ],
        ),
        _Measure(
          f.t('Elmacık / çene hattı', 'Cheekbones / jaw'),
          f.n(overJaw),
          rules: [
            (
              '${FaceShape.diamond.label(s)} > '
                  '${f.n(diamondCheekboneRatio)} '
                  '${f.t('(dar çeneyle)', '(with a narrow chin)')}',
              overJaw > diamondCheekboneRatio,
            ),
          ],
        ),
        _Measure(
          f.t('Çene ucu / elmacık', 'Chin / cheekbones'),
          f.n(chin),
          rules: [
            (
              '${f.t('Dar çene', 'Narrow chin')} < ${f.n(narrowChinRatio)} '
                  '${f.t('(elmas, kalp)', '(diamond, heart)')}',
              chin < narrowChinRatio,
            ),
          ],
        ),
        _Measure(
          f.t('Alın / çene hattı', 'Forehead / jaw'),
          f.n(foreheadOverJaw),
          rules: [
            (
              '${FaceShape.heart.label(s)} > ${f.n(heartForeheadRatio)} '
                  '${f.t('(dar çeneyle)', '(with a narrow chin)')}',
              foreheadOverJaw > heartForeheadRatio,
            ),
          ],
        ),
        _Measure(
          f.t('Çene hattı / elmacık', 'Jaw / cheekbones'),
          f.n(jaw),
          rules: [
            (
              '${FaceShape.square.label(s)} > ${f.n(squareJawRatio)} '
                  '${f.t('(kısa yüzde)', '(in a short face)')}',
              jaw > squareJawRatio,
            ),
          ],
        ),
        const SizedBox(height: 4),
        _Verdict(
          f.t('Sonuç', 'Result'),
          classifyFace(m).label(s),
          _frameCount(f),
        ),
      ],
    );
  }

  Widget _eyeCard(GlowStrings s, _Format f) {
    if (_frames.isEmpty) {
      return _Card(
        title: f.t('Göz tipi', 'Eye shape'),
        trailing: _frameCount(f),
        children: [_waiting(f)],
      );
    }
    final m = FaceMeasures.average(_frames);
    return _Card(
      title: f.t('Göz tipi', 'Eye shape'),
      trailing: _frameCount(f),
      children: [
        _Measure(
          f.t('Dış köşenin eğimi', 'Outer corner\'s tilt'),
          f.deg(m.eyeTilt),
          rules: [
            (
              '${EyeShape.upturned.label(s)} > ${f.deg(upturnedTilt)}',
              m.eyeTilt > upturnedTilt,
            ),
            (
              '${EyeShape.downturned.label(s)} < ${f.deg(downturnedTilt)}',
              m.eyeTilt < downturnedTilt,
            ),
          ],
        ),
        _Measure(
          f.t('Kapaklar arası / göz eni', 'Lid gap / eye width'),
          f.n(m.eyeOpening),
          rules: [
            (
              '${EyeShape.round.label(s)} > ${f.n(roundEyeOpening)}',
              m.eyeOpening > roundEyeOpening,
            ),
          ],
        ),
        _Measure(
          f.t('Kapaktan kaşa / göz eni', 'Lid to brow / eye width'),
          f.n(m.lidSpace),
          rules: [
            (
              '${EyeShape.hooded.label(s)} < ${f.n(hoodedLidSpace)}',
              m.lidSpace < hoodedLidSpace,
            ),
          ],
        ),
        const SizedBox(height: 4),
        _Verdict(
          f.t('Sonuç', 'Result'),
          classifyEye(m).label(s),
          _frameCount(f),
        ),
      ],
    );
  }

  Widget _waiting(_Format f) => _Note(
        f.t(
          'Düz bakan bir yüz bekleniyor.',
          'Waiting for a face looking straight ahead.',
        ),
      );
}

/// What `measure` checks before it measures: how far the nose sits off
/// the middle between the face's sides, as a share of its width, and how
/// far the line between the eyes tilts from level, in degrees. The same
/// landmarks and sums as there, where they are not public.
class _Pose {
  const _Pose(this.noseOff, this.tilt);

  final double noseOff;
  final double tilt;

  static _Pose? of(FaceFrame frame) {
    if (frame.points.length < 468 || frame.imageSize.isEmpty) return null;
    Offset px(int i) => Offset(
          frame.points[i].dx * frame.imageSize.width,
          frame.points[i].dy * frame.imageSize.height,
        );
    final across = px(454).dx - px(234).dx;
    final eyeLine = px(263) - px(33);
    if (across == 0 || eyeLine.distance == 0) return null;
    return _Pose(
      ((px(1).dx - px(234).dx) / across - 0.5).abs(),
      math.atan2(eyeLine.dy.abs(), eyeLine.dx.abs()) * 180 / math.pi,
    );
  }
}

/// Numbers as the app's language writes them: "1,48", "%3,1" and "−4,0°"
/// in Turkish; "1.48", "3.1%" and "−4.0°" in English.
class _Format {
  const _Format(this.tr);

  final bool tr;

  String t(String turkish, String english) => tr ? turkish : english;

  String n(double value, [int digits = 2]) {
    if (!value.isFinite) return '–';
    final text = value.abs().toStringAsFixed(digits);
    final sign = value < 0 && double.parse(text) != 0 ? '−' : '';
    return sign + (tr ? text.replaceAll('.', ',') : text);
  }

  String pct(double share) {
    final number = n(share * 100, 1);
    return tr ? '%$number' : '$number%';
  }

  String deg(double value) => '${n(value, 1)}°';
}

/// A white card with a title, and a short status at the end of its title
/// line.
class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.children,
    this.trailing,
    this.trailingColour,
  });

  final String title;
  final String? trailing;
  final Color? trailingColour;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: GlowColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GlowColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // As wide as the card, for the status to go to its end.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 2,
              children: [
                Text(title, style: text.titleMedium),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: text.labelLarge?.copyWith(
                      color: trailingColour ?? GlowColors.inkSoft,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

/// One number: what it is, its value, and the rules it is checked
/// against. The rules it meets are ticked, in the accent colour.
class _Measure extends StatelessWidget {
  const _Measure(this.label, this.value, {this.rules = const []});

  final String label;
  final String value;
  final List<(String, bool)> rules;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(label, style: text.bodyMedium)),
              const SizedBox(width: 12),
              Text(
                value,
                style: text.titleSmall?.copyWith(
                  color: GlowColors.ink,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          for (final (rule, met) in rules)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      met
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 15,
                      color: met ? GlowColors.accentDeep : GlowColors.inkMuted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      rule,
                      style: text.bodySmall?.copyWith(
                        color: met ? GlowColors.accentDeep : GlowColors.inkSoft,
                        fontWeight: met ? FontWeight.w600 : null,
                      ),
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

/// What the scan would read: the trait, its value, and what it is read
/// from.
class _Verdict extends StatelessWidget {
  const _Verdict(this.label, this.value, this.from);

  final String label;
  final String value;
  final String from;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: GlowColors.blushSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          Text('$label:', style: text.bodyMedium),
          Text(
            value,
            style: text.titleSmall?.copyWith(
              color: GlowColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '($from)',
            style: text.bodySmall?.copyWith(color: GlowColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

/// A colour read off the skin, with its RGB values, named next to a dot
/// of the colour its points are marked in on the camera.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.colour,
    required this.mark,
  });

  final String label;
  final Color colour;
  final Color mark;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    int channel(double value) => (value * 255).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: colour,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: GlowColors.outlineStrong),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: mark,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x59261D1A)),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(label, style: text.labelLarge)),
          ],
        ),
        Text(
          'R ${channel(colour.r)} · G ${channel(colour.g)} · '
          'B ${channel(colour.b)}',
          style: text.bodySmall?.copyWith(
            color: GlowColors.inkSoft,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// A line of explanation, in the soft ink.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: GlowColors.inkSoft),
      ),
    );
  }
}
