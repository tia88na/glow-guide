import '../../models/look.dart';
import 'labels.dart';
import 'look_plan.dart';

// Turkish lines about looks that more than one screen shows, written in one
// place so the screens keep saying the same thing.

/// No-break space: keeps a number on the line of its unit ("9 dk").
const nbsp = ' ';

/// "Kolay · 8 adım · 9 dk".
String lookFacts(Look look) {
  final minutes = estimatedMinutes(look);
  return [
    look.difficulty.label,
    '${look.stepCount}${nbsp}adım',
    if (minutes != null) '$minutes${nbsp}dk',
  ].join(' · ');
}

/// [lookFacts] as a screen reader says it: "Kolay, 8 adım, 9 dakika".
String lookFactsSpoken(Look look) {
  final minutes = estimatedMinutes(look);
  return [
    look.difficulty.label,
    '${look.stepCount} adım',
    if (minutes != null) '$minutes dakika',
  ].join(', ');
}

/// Whether the user's products are enough for a look: "Ürünlerin hazır",
/// or "1 ürün eksik: Aydınlatıcı" with the categories they own nothing in.
String readinessText(List<ProductCategory> missing) => missing.isEmpty
    ? 'Ürünlerin hazır'
    : '${missing.length} ürün eksik: '
        '${missing.map((category) => category.label).join(', ')}';

/// How long a step takes, rounded for reading: seconds under a minute
/// ("40 sn"), otherwise minutes to the nearest half ("1,5 dk").
String stepDuration(int seconds) => seconds < 60
    ? '$seconds${nbsp}sn'
    : '${_halfMinutes(seconds)}${nbsp}dk';

/// [stepDuration] as a screen reader says it: "40 saniye", "1,5 dakika".
String stepDurationSpoken(int seconds) => seconds < 60
    ? '$seconds saniye'
    : '${_halfMinutes(seconds)} dakika';

/// Where [step] goes on the face, for its zone chip: the step's own label
/// when it has one, otherwise [zonesText] of its zones.
String stepZoneText(LookStep step) {
  final label = step.zoneLabel?.trim();
  return label == null || label.isEmpty ? zonesText(step.zones) : label;
}

/// [zones] in Turkish, in their order, a zone and its other side named once
/// together: "Şakaklar, çene hattı, burun yanları".
String zonesText(List<ZoneId> zones) {
  final names = <String>[];
  final named = <ZoneId>{};
  for (final zone in zones) {
    if (!named.add(zone)) continue;
    final other = zone.otherSide;
    if (other != null && zones.contains(other)) {
      named.add(other);
      names.add(zone.pairPhrase ?? zone.phrase);
    } else {
      names.add(zone.phrase);
    }
  }
  return _capitalised(names.join(', '));
}

/// [text] with a capital first letter, the Turkish way: "i" becomes "İ".
String _capitalised(String text) {
  if (text.isEmpty) return text;
  final first = switch (text[0]) {
    'i' => 'İ',
    'ı' => 'I',
    final letter => letter.toUpperCase(),
  };
  return '$first${text.substring(1)}';
}

/// Minutes to the nearest half, with a decimal comma: "1", "1,5".
String _halfMinutes(int seconds) {
  final halves = (seconds / 30).round();
  final whole = halves ~/ 2;
  return halves.isEven ? '$whole' : '$whole,5';
}
