import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import '../theme/glow_colors.dart';
import 'mannequin_face.dart';

/// The drawn face wearing [look], on the look's accent colour: the picture
/// of a look until there are real photos.
///
/// Decorative: the card or row around it carries the look's name for
/// screen readers.
class LookPortrait extends StatelessWidget {
  const LookPortrait({
    super.key,
    required this.look,
    this.viewport = cardViewport,
  });

  /// Head close-up, for the look cards.
  static const cardViewport = Rect.fromLTWH(0, 120, 390, 285);

  /// Face only, for round thumbnails.
  static const faceViewport = Rect.fromLTWH(70, 150, 250, 250);

  /// Head, for the tall narrow pictures of the look list.
  static const rowViewport = Rect.fromLTWH(60, 112, 270, 322);

  /// Head with room around it, for the wide picture at the top of a
  /// look's page.
  static const heroViewport = Rect.fromLTWH(-70, 62, 530, 364);

  final Look look;
  final Rect viewport;

  @override
  Widget build(BuildContext context) {
    final accent = look.accentColor;
    return ExcludeSemantics(
      child: MannequinFace(
        viewport: viewport,
        makeup: makeupForLook(look),
        backdropColor: accent == null ? GlowColors.blush : Color(accent),
      ),
    );
  }
}

/// How the face looks with [look] done.
///
/// Looks are matched by id. A look without an entry here (one added later
/// as a JSON file, say) shows the bare face until it gets one.
MannequinMakeup makeupForLook(Look look) => switch (look.id) {
      'clean_girl' => _cleanGirl,
      'messy_look' => _messyLook,
      'smokey_eye' => _smokeyEye,
      'red_lip' => _redLip,
      _ => MannequinMakeup.bare,
    };

/// Fresh cheeks, a glow on the cheekbones, a short wing, rosy lips.
const _cleanGirl = MannequinMakeup(
  blush: 0.3,
  highlight: 0.35,
  wing: EyelinerWing.kitten,
  upperLip: Color(0xFFC07A6B),
  lowerLip: Color(0xFFD39384),
  lipShine: 0.3,
);

/// Bronzed cheeks, a warm lid, liner smudged under the eye.
const _messyLook = MannequinMakeup(
  bronzer: 0.18,
  lidWash: Color(0x408E6A5A),
  lowerSmudge: Color(0x593A2E2B),
  browWidth: 5.5,
  lashWidth: 3,
  upperLip: Color(0xFFB9786A),
  lowerLip: Color(0xFFC98A7C),
  lipShine: 0.22,
);

/// Two layers of grey-brown shadow around the eye, nude lips.
const _smokeyEye = MannequinMakeup(
  blush: 0.15,
  smokeOuter: Color(0x598E7B83),
  smokeInner: Color(0x8C3E3438),
  lowerSmudge: Color(0x733E3438),
  lashWidth: 3.6,
  wing: EyelinerWing.smudged,
  crease: false,
  upperLip: Color(0xFFB98274),
  lowerLip: Color(0xFFC99486),
  lipShine: 0.2,
);

/// A lifted wing and a true red lip.
const _redLip = MannequinMakeup(
  blush: 0.2,
  highlight: 0.25,
  wing: EyelinerWing.cat,
  upperLip: Color(0xFFA51E29),
  lowerLip: Color(0xFFB3242E),
  lipShine: 0.28,
);
