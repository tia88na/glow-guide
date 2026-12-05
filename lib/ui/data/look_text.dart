import '../../models/look.dart';
import '../l10n/glow_strings.dart';
import 'labels.dart';
import 'look_plan.dart';

export '../l10n/glow_strings.dart' show nbsp;

// Lines about looks that more than one screen shows, written in one place so
// the screens keep saying the same thing. The words come from [GlowStrings].

/// "Kolay · 8 adım · 9 dk"; without the steps when not [steps], for a
/// small card: "Kolay · 9 dk".
String lookFacts(GlowStrings s, Look look, {bool steps = true}) {
  final minutes = estimatedMinutes(look);
  return [
    look.difficulty.label(s),
    if (steps) s.steps(look.stepCount),
    if (minutes != null) s.minutesShort(minutes),
  ].join(' · ');
}

/// [lookFacts] as a screen reader says it: "Kolay, 8 adım, 9 dakika".
String lookFactsSpoken(GlowStrings s, Look look, {bool steps = true}) {
  final minutes = estimatedMinutes(look);
  return [
    look.difficulty.label(s),
    if (steps) s.stepsSpoken(look.stepCount),
    if (minutes != null) s.minutesSpoken(minutes),
  ].join(', ');
}

/// Whether the user's products are enough for a look: "Ürünlerin hazır",
/// or "1 ürün eksik: Aydınlatıcı" with the categories they own nothing in.
String readinessText(GlowStrings s, List<ProductCategory> missing) =>
    missing.isEmpty
        ? s.productsReady
        : '${s.productsMissing(missing.length)}: '
            '${missing.map((category) => category.label(s)).join(', ')}';

/// How long a step takes, rounded for reading: seconds under a minute
/// ("40 sn"), otherwise minutes to the nearest half ("1,5 dk").
String stepDuration(GlowStrings s, int seconds) => seconds < 60
    ? s.secondsShort(seconds)
    : s.minutesShort(_halfMinutes(seconds));

/// [stepDuration] as a screen reader says it: "40 saniye", "1,5 dakika".
String stepDurationSpoken(GlowStrings s, int seconds) => seconds < 60
    ? s.secondsSpoken(seconds)
    : s.minutesSpoken(_halfMinutes(seconds));

/// Where [step] goes on the face, for its zone chip: the step's own label
/// when it has one, otherwise [zonesText] of its zones.
String stepZoneText(GlowStrings s, LookStep step) {
  final label = step.zoneLabel?.trim();
  return label == null || label.isEmpty ? zonesText(s, step.zones) : label;
}

/// [zones] in their order, a zone and its other side named once together:
/// "Şakaklar, çene hattı, burun yanları".
String zonesText(GlowStrings s, List<ZoneId> zones) {
  final names = <String>[];
  final named = <ZoneId>{};
  for (final zone in zones) {
    if (!named.add(zone)) continue;
    final other = zone.otherSide;
    if (other != null && zones.contains(other)) {
      named.add(other);
      names.add(zone.pairPhrase(s) ?? zone.phrase(s));
    } else {
      names.add(zone.phrase(s));
    }
  }
  return s.capitalise(names.join(', '));
}

/// Minutes to the nearest half: 1, 1.5, 2.
double _halfMinutes(int seconds) => (seconds / 30).round() / 2;
