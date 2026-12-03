import '../../models/look.dart';
import '../l10n/glow_strings.dart';

// What the eye guide says for each eye shape: eyeliner styles ranked by fit,
// two tips, and how the face proportion the user wants changes the wing and
// the blush. Checked against brand guides (Charlotte Tilbury, L'Oréal,
// Revlon, ipsy, e.l.f.); see the notes on each part. The words are in
// l10n/eye_guide_strings.dart, in Turkish and English.
//
// Not part of the shared model (lib/models/look.dart): until the content
// gets a home there, it lives with the UI's other stand-in data.

/// Eyeliner styles the guide ranks.
enum EyelinerStyle {
  catEye,
  shortWing,
  foxEye,
  thickWing,
  straightWing,
  puppyWing,
  batwing,
  tightline,
  thinLine,
  thickLine,
  fullRim,
  smudged;

  /// The style's name: "Kedi gözü".
  String label(GlowStrings s) => s.eyeGuide.styleName(this);

  /// Whether the style ends in a wing, which the face proportion turns and
  /// lengthens.
  bool get hasWing => switch (this) {
        catEye ||
        shortWing ||
        foxEye ||
        thickWing ||
        straightWing ||
        puppyWing ||
        batwing =>
          true,
        tightline || thinLine || thickLine || fullRim || smudged => false,
      };
}

/// How well a style suits an eye shape.
enum StyleFit {
  best,
  good,
  weak;

  /// "Çok uygun", "Uygun", "Az uygun".
  String label(GlowStrings s) => s.eyeGuide.fitName(this);
}

/// One style in an eye shape's list and how well it suits the shape;
/// [EyeShapeGuide.styleReason] says why.
typedef RankedStyle = ({EyelinerStyle style, StyleFit fit});

extension EyeShapeGuide on EyeShape {
  /// Four styles, the best fit first. Each has its reason in both languages
  /// (EyeGuideStrings.styleReason).
  ///
  /// Hooded lids take a batwing drawn with the eye open; round eyes are
  /// lengthened from the outer third and never lined all round; upturned
  /// eyes are balanced with a straight wing, downturned ones lifted early.
  List<RankedStyle> get rankedStyles => switch (this) {
        EyeShape.almond => const [
            (style: EyelinerStyle.catEye, fit: StyleFit.best),
            (style: EyelinerStyle.shortWing, fit: StyleFit.best),
            (style: EyelinerStyle.foxEye, fit: StyleFit.good),
            (style: EyelinerStyle.fullRim, fit: StyleFit.weak),
          ],
        EyeShape.monolid => const [
            (style: EyelinerStyle.thickWing, fit: StyleFit.best),
            (style: EyelinerStyle.tightline, fit: StyleFit.good),
            (style: EyelinerStyle.smudged, fit: StyleFit.good),
            (style: EyelinerStyle.thinLine, fit: StyleFit.weak),
          ],
        EyeShape.hooded => const [
            (style: EyelinerStyle.batwing, fit: StyleFit.best),
            (style: EyelinerStyle.tightline, fit: StyleFit.best),
            (style: EyelinerStyle.shortWing, fit: StyleFit.good),
            (style: EyelinerStyle.thickLine, fit: StyleFit.weak),
          ],
        EyeShape.round => const [
            (style: EyelinerStyle.catEye, fit: StyleFit.best),
            (style: EyelinerStyle.shortWing, fit: StyleFit.good),
            (style: EyelinerStyle.foxEye, fit: StyleFit.good),
            (style: EyelinerStyle.fullRim, fit: StyleFit.weak),
          ],
        EyeShape.upturned => const [
            (style: EyelinerStyle.straightWing, fit: StyleFit.best),
            (style: EyelinerStyle.thinLine, fit: StyleFit.good),
            (style: EyelinerStyle.smudged, fit: StyleFit.good),
            (style: EyelinerStyle.foxEye, fit: StyleFit.weak),
          ],
        EyeShape.downturned => const [
            (style: EyelinerStyle.foxEye, fit: StyleFit.best),
            (style: EyelinerStyle.catEye, fit: StyleFit.good),
            (style: EyelinerStyle.tightline, fit: StyleFit.good),
            (style: EyelinerStyle.puppyWing, fit: StyleFit.weak),
          ],
      };

  /// Why [style], one of [rankedStyles], suits the shape or not: "Dış
  /// köşenin doğal açısını izler."
  String styleReason(GlowStrings s, EyelinerStyle style) =>
      s.eyeGuide.styleReason(this, style);

  /// Two tips for the shape: the first about the wing, the second about the
  /// line. The numbered pins on the eye drawing follow this order.
  (String, String) tips(GlowStrings s) => s.eyeGuide.tips(this);
}

/// How the user wants their face to look, from the guide's two sliders,
/// each from -2 to 2; 0 leaves the face as it is.
///
/// A longer face takes a more lifted wing and a diagonal blush; a shorter
/// one a more level wing and a level blush; a wider one a longer wing. The
/// blush rule is the brand guides' (Charlotte Tilbury, L'Oréal, NYX); the
/// wing follows from the same "level lines widen" idea, which only one weak
/// source says of eyeliner.
class FaceProportion {
  const FaceProportion({this.length = 0, this.width = 0})
      : assert(length >= min && length <= max),
        assert(width >= min && width <= max);

  /// "Boy": below 0 shorter, above 0 longer.
  final int length;

  /// "En": below 0 narrower, above 0 wider.
  final int width;

  static const min = -2;
  static const max = 2;

  /// Degrees a wing lifts per step of a longer face.
  static const _liftStep = 9.0;

  /// Share of a wing's length it gains per step of a wider face.
  static const _lengthStep = 0.2;

  bool get isNeutral => length == 0 && width == 0;

  /// The angle of a wing drawn [degrees] above level on the face as it is.
  ///
  /// A longer face lifts it [_liftStep] degrees a step. A shorter one
  /// brings it a third of the way nearer level a step, so a wing that points
  /// down (a puppy wing) also gets more level, never steeper.
  double wingAngle(double degrees) =>
      length >= 0 ? degrees + length * _liftStep : degrees * (1 + length / 3);

  /// The length of a wing drawn [length] long on the face as it is.
  double wingLength(double length) => length * (1 + width * _lengthStep);

  FaceProportion copyWith({int? length, int? width}) =>
      FaceProportion(length: length ?? this.length, width: width ?? this.width);

  @override
  bool operator ==(Object other) =>
      other is FaceProportion && other.length == length && other.width == width;

  @override
  int get hashCode => Object.hash(length, width);
}

/// The two sliders of the guide.
enum ProportionAxis {
  length,
  width;

  /// The slider's name: "Boy".
  String title(GlowStrings s) => s.eyeGuide.axisTitle(this);

  /// Words at the low end of the slider.
  String lower(GlowStrings s) => s.eyeGuide.axisLower(this);

  /// Words at the high end of the slider.
  String higher(GlowStrings s) => s.eyeGuide.axisHigher(this);

  /// What each value means, from [FaceProportion.min] up.
  List<String> steps(GlowStrings s) => s.eyeGuide.axisSteps(this);

  String describe(GlowStrings s, int value) =>
      steps(s)[value - FaceProportion.min];

  int valueIn(FaceProportion proportion) => switch (this) {
        length => proportion.length,
        width => proportion.width,
      };

  FaceProportion change(FaceProportion proportion, int value) =>
      switch (this) {
        length => proportion.copyWith(length: value),
        width => proportion.copyWith(width: value),
      };
}

/// What [proportion] asks of the wing of [style] and of the blush, for a
/// line under the sliders; null while the face is left as it is.
String? proportionAdvice(
  GlowStrings s,
  FaceProportion proportion,
  EyelinerStyle style,
) {
  if (proportion.isNeutral) return null;
  final wing =
      style.hasWing ? _wingChange(s, proportion) : s.eyeGuide.noWing;
  return [?wing, _blush(s, proportion)].join(' ');
}

/// "Kanadı biraz daha yatay ve biraz daha uzun çiz."; null when the wing
/// stays as it is. A longer face lifts the wing, a wider one lengthens it.
String? _wingChange(GlowStrings s, FaceProportion proportion) =>
    proportion.isNeutral
        ? null
        : s.eyeGuide.wingChange(proportion.length, proportion.width);

String _blush(GlowStrings s, FaceProportion proportion) {
  // Wider or shorter: level blush; narrower or longer: lifted. When the two
  // pull apart equally, the blush stays on the cheekbone.
  final lean = proportion.width - proportion.length;
  if (lean > 0) return s.eyeGuide.blushLevel;
  if (lean < 0) return s.eyeGuide.blushLifted;
  return s.eyeGuide.blushOnCheekbones;
}

/// [style] on [shape] as a look of its own, for the step screen: its steps
/// on both eyes, the wing turned and lengthened for [proportion], in the
/// words of [s].
Look eyelinerLook(
  GlowStrings s,
  EyeShape shape,
  EyelinerStyle style,
  FaceProportion proportion,
) {
  return Look(
    id: 'eyeliner_${style.name}',
    name: style.label(s),
    description: s.eyeGuide.lookDescription(shape),
    difficulty: switch (style) {
      EyelinerStyle.catEye ||
      EyelinerStyle.foxEye ||
      EyelinerStyle.batwing =>
        LookDifficulty.medium,
      _ => LookDifficulty.easy,
    },
    steps: _eyelinerSteps(s, style, proportion),
  );
}

/// The steps of [style]. Each step's title and instruction are the strings'
/// for its id (EyeGuideStrings.eyelinerStep).
List<LookStep> _eyelinerSteps(
  GlowStrings s,
  EyelinerStyle style,
  FaceProportion proportion,
) {
  final change = style.hasWing ? _wingChange(s, proportion) : null;

  LookStep step(
    String id,
    int seconds, {
    List<ZoneId> zones = _lashLines,
    String? zoneLabel,
    ProductForm? form,
  }) {
    final text = s.eyeGuide.eyelinerStep(style, id);
    return _step(
      id,
      text.title,
      text.instruction,
      seconds,
      zones: zones,
      zoneLabel: zoneLabel,
      form: form,
    );
  }

  // The wing's first stroke, with the proportion's change after it.
  LookStep wing(String id, int seconds) {
    final text = s.eyeGuide.eyelinerStep(style, id);
    return _step(
      id,
      text.title,
      change == null ? text.instruction : '${text.instruction} $change',
      seconds,
      zoneLabel: s.eyeGuide.outerCorners,
    );
  }

  return switch (style) {
    EyelinerStyle.catEye => [
        wing('wing', 60),
        step('back', 60),
        step('fill', 90),
      ],
    EyelinerStyle.shortWing => [
        wing('wing', 45),
        step('line', 60),
      ],
    EyelinerStyle.foxEye => [
        wing('wing', 60),
        step('back', 60),
        step('inner', 45),
      ],
    EyelinerStyle.thickWing => [
        wing('wing', 60),
        step('line', 60),
        step('fill', 60),
      ],
    EyelinerStyle.straightWing => [
        wing('wing', 45),
        step('line', 60),
      ],
    EyelinerStyle.puppyWing => [
        wing('wing', 45),
        step('line', 60),
        step('lower', 45),
      ],
    EyelinerStyle.batwing => [
        wing('mark', 45),
        step(
          'fold',
          60,
          zones: const [ZoneId.eyelidLeft, ZoneId.eyelidRight],
          zoneLabel: s.eyeGuide.lidCrease,
        ),
        step('line', 60),
      ],
    EyelinerStyle.tightline => [
        step('tight', 90, form: ProductForm.pencil),
        step('check', 30),
      ],
    EyelinerStyle.thinLine => [
        step('line', 60),
        step('outer', 30),
      ],
    EyelinerStyle.thickLine => [
        step('line', 60),
        step('thicken', 60),
      ],
    EyelinerStyle.fullRim => [
        step('upper', 60),
        step('lower', 60),
      ],
    EyelinerStyle.smudged => [
        step('line', 45, form: ProductForm.pencil),
        step('smudge', 45),
        step('lower', 45),
      ],
  };
}

const _lashLines = [ZoneId.lashLineLeft, ZoneId.lashLineRight];

LookStep _step(
  String id,
  String title,
  String instruction,
  int seconds, {
  List<ZoneId> zones = _lashLines,
  String? zoneLabel,
  ProductForm? form,
}) {
  return LookStep(
    id: id,
    title: title,
    instruction: instruction,
    zones: zones,
    category: ProductCategory.eyeliner,
    preferredForm: form,
    zoneLabel: zoneLabel,
    estimatedSeconds: seconds,
  );
}
