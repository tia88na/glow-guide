import '../../models/look.dart';
import '../l10n/glow_strings.dart';

/// What a tip is about; the screen picks an icon for each.
enum AdviceTopic { contour, skin }

/// One short tip shown after a scan: a bold lead and one sentence.
class FaceAdvice {
  const FaceAdvice({
    required this.topic,
    required this.lead,
    required this.body,
  });

  final AdviceTopic topic;
  final String lead;
  final String body;
}

/// Tips for a face profile, most useful first, in [s]'s language. Mock text
/// for the UI; the analysis side can replace this with its own rules. The
/// words are in l10n/scan_strings.dart.
List<FaceAdvice> adviceFor(GlowStrings s, FaceProfile profile) => [
      _contour(s, profile.faceShape),
      _skin(s, profile.skinType),
    ];

FaceAdvice _contour(GlowStrings s, FaceShape shape) => FaceAdvice(
      topic: AdviceTopic.contour,
      lead: s.scan.contourLead(shape),
      body: s.scan.contourTip(shape),
    );

FaceAdvice _skin(GlowStrings s, SkinType type) => FaceAdvice(
      topic: AdviceTopic.skin,
      lead: s.scan.skinLead(type),
      body: s.scan.skinTip(type),
    );
