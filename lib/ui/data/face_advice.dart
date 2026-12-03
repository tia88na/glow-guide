import '../../models/look.dart';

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

/// Tips for a face profile, most useful first. Mock text for the UI; the
/// analysis side can replace this with its own rules.
List<FaceAdvice> adviceFor(FaceProfile profile) => [
      _contour(profile.faceShape),
      _skin(profile.skinType),
    ];

FaceAdvice _contour(FaceShape shape) {
  final (lead, body) = switch (shape) {
    FaceShape.oval => (
        'Oval yüz.',
        'Kontürü elmacık altına hafifçe sür; fazlası gerekmez.',
      ),
    FaceShape.longOval => (
        'Uzun oval yüz.',
        'Kontürü saç çizgisine ve çene ucuna sür; yüz daha kısa görünür.',
      ),
    FaceShape.round => (
        'Yuvarlak yüz.',
        'Kontürü şakaktan elmacık altına doğru çapraz sür; yüz daha ince '
            'görünür.',
      ),
    FaceShape.square => (
        'Kare yüz.',
        'Kontürü çene köşelerine ve şakaklara sür; köşeler yumuşar.',
      ),
    FaceShape.heart => (
        'Kalp yüz.',
        'Kontürü şakaklara ve alnın iki yanına sür; alın daha dar görünür.',
      ),
    FaceShape.diamond => (
        'Elmas yüz.',
        'Kontürü elmacık kemiklerinin altına sür; alnın ortasını ve çeneyi '
            'aydınlat.',
      ),
  };
  return FaceAdvice(topic: AdviceTopic.contour, lead: lead, body: body);
}

FaceAdvice _skin(SkinType type) {
  final (lead, body) = switch (type) {
    SkinType.dry => (
        'Kuru cilt.',
        'Pudrayı azalt; allık ve aydınlatıcı krem olsun.',
      ),
    SkinType.oily => (
        'Yağlı cilt.',
        'İnce bir pudrayla sabitle; toz allık daha uzun kalır.',
      ),
    SkinType.combination => (
        'T bölgen parlak.',
        'Pudra yalnız burun ve alına; allık krem olsun.',
      ),
    SkinType.normal => (
        'Normal cilt.',
        'Krem de toz da olur; pudrayı yalnız gerekirse kullan.',
      ),
  };
  return FaceAdvice(topic: AdviceTopic.skin, lead: lead, body: body);
}
