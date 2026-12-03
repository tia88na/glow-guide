import 'dart:convert';

import '../../models/look.dart';

/// Reads look files that have the same shape as `assets/looks/clean_girl.json`.
///
/// A mistake in a file fails loudly and names the file and the field, e.g.
/// `assets/looks/clean_girl.json: steps[2].zones[1]: unknown value "templeLeftt"`,
/// so a typo shows up at once instead of as a step that silently goes missing.
abstract final class LookParser {
  static Look parse(String source, {String sourceName = 'look'}) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw FormatException('$sourceName: not valid JSON (${e.message})');
    }
    if (decoded is! Map<String, Object?>) {
      throw FormatException('$sourceName: the top level must be an object');
    }
    return _look(_Fields(decoded, sourceName, ''));
  }

  static Look _look(_Fields fields) {
    final stepObjects = fields.objectList('steps');
    final steps = <LookStep>[];
    final seenIds = <String>{};
    for (var i = 0; i < stepObjects.length; i++) {
      final stepFields = fields.child(stepObjects[i], 'steps[$i].');
      final step = _step(stepFields);
      if (!seenIds.add(step.id)) {
        stepFields.fail('id', '"${step.id}" is already used by another step');
      }
      steps.add(step);
    }

    return Look(
      id: fields.string('id'),
      name: fields.string('name'),
      description: fields.string('description'),
      steps: steps,
      difficulty: fields.optionalEnum('difficulty', LookDifficulty.values) ??
          LookDifficulty.easy,
      accentColor: fields.optionalColor('accentColor'),
    );
  }

  static LookStep _step(_Fields fields) => LookStep(
        id: fields.string('id'),
        title: fields.string('title'),
        instruction: fields.string('instruction'),
        zones: fields.enumList('zones', ZoneId.values),
        category: fields.enumValue('category', ProductCategory.values),
        preferredForm: fields.optionalEnum('preferredForm', ProductForm.values),
        zoneLabel: fields.optionalString('zoneLabel'),
        tip: fields.optionalString('tip'),
        estimatedSeconds: fields.optionalInt('estimatedSeconds'),
        optional: fields.optionalBool('optional') ?? false,
      );
}

/// Typed access to one JSON object, with error messages that carry the path.
class _Fields {
  _Fields(this._json, this._source, this._prefix);

  final Map<String, Object?> _json;
  final String _source;

  /// Path of this object inside the file, e.g. `steps[2].`; empty at the top.
  final String _prefix;

  _Fields child(Map<String, Object?> json, String prefix) =>
      _Fields(json, _source, '$_prefix$prefix');

  Never fail(String key, String problem) =>
      throw FormatException('$_source: $_prefix$key: $problem');

  String string(String key) {
    final value = _json[key];
    if (value is String && value.trim().isNotEmpty) return value;
    fail(key, value == null ? 'missing' : 'must be non-empty text');
  }

  String? optionalString(String key) {
    final value = _json[key];
    if (value == null) return null;
    if (value is String) return value;
    fail(key, 'must be text');
  }

  int? optionalInt(String key) {
    final value = _json[key];
    if (value == null) return null;
    if (value is int) return value;
    if (value is double && value == value.truncateToDouble()) {
      return value.toInt();
    }
    fail(key, 'must be a whole number');
  }

  bool? optionalBool(String key) {
    final value = _json[key];
    if (value == null) return null;
    if (value is bool) return value;
    fail(key, 'must be true or false');
  }

  /// A colour written as `"#RRGGBB"`, returned as an opaque ARGB value.
  ///
  /// Eight-digit values are refused on purpose: CSS reads them as RRGGBBAA,
  /// Flutter as AARRGGBB, and the two would silently disagree.
  int? optionalColor(String key) {
    final value = optionalString(key);
    if (value == null) return null;
    final match = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(value.trim());
    if (match == null) {
      fail(key, 'must be a colour written as "#RRGGBB", e.g. "#EFE2DA"');
    }
    return 0xFF000000 | int.parse(match.group(1)!, radix: 16);
  }

  T enumValue<T extends Enum>(String key, List<T> values) {
    final value = _json[key];
    if (value == null) fail(key, 'missing');
    return _enum(key, value, values);
  }

  T? optionalEnum<T extends Enum>(String key, List<T> values) {
    final value = _json[key];
    return value == null ? null : _enum(key, value, values);
  }

  List<T> enumList<T extends Enum>(String key, List<T> values) {
    final value = _json[key];
    if (value is! List) fail(key, value == null ? 'missing' : 'must be a list');
    return [
      for (var i = 0; i < value.length; i++) _enum('$key[$i]', value[i], values),
    ];
  }

  List<Map<String, Object?>> objectList(String key) {
    final value = _json[key];
    if (value is! List) fail(key, value == null ? 'missing' : 'must be a list');
    final objects = <Map<String, Object?>>[];
    for (var i = 0; i < value.length; i++) {
      final item = value[i];
      if (item is! Map<String, Object?>) fail('$key[$i]', 'must be an object');
      objects.add(item);
    }
    return objects;
  }

  T _enum<T extends Enum>(String key, Object? value, List<T> values) {
    if (value is String) {
      final match = values.asNameMap()[value];
      if (match != null) return match;
    }
    fail(
      key,
      'unknown value ${jsonEncode(value)}; '
      'expected one of: ${values.map((v) => v.name).join(', ')}',
    );
  }
}
