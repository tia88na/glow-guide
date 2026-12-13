/// How the records the app keeps on the phone are written as JSON and read
/// back. They are extensions, so the shared model in `look.dart` stays as
/// it is.
///
/// An enum is written by its name, never by its index: an index changes
/// when someone adds a value. Reading a record of the wrong shape, or one
/// that names a value the app no longer has, throws a [FormatException],
/// for the caller to treat the record as missing.
library;

import '../models/look.dart';
import '../ui/data/look_history.dart';
import '../ui/data/look_progress.dart';

extension FaceProfileJson on FaceProfile {
  Map<String, Object?> toJson() => {
        'faceShape': faceShape.name,
        'eyeShape': eyeShape.name,
        'skinType': skinType.name,
        'undertone': undertone.name,
      };

  static FaceProfile fromJson(Object? json) {
    final fields = _Fields(json);
    return FaceProfile(
      faceShape: fields.enumValue('faceShape', FaceShape.values),
      eyeShape: fields.enumValue('eyeShape', EyeShape.values),
      skinType: fields.enumValue('skinType', SkinType.values),
      undertone: fields.enumValue('undertone', Undertone.values),
    );
  }
}

extension UserProductJson on UserProduct {
  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'form': form.name,
        if (shade != null) 'shade': shade,
        if (swatchColor != null) 'swatchColor': swatchColor,
      };

  static UserProduct fromJson(Object? json) {
    final fields = _Fields(json);
    return UserProduct(
      id: fields.value<String>('id'),
      name: fields.value<String>('name'),
      category: fields.enumValue('category', ProductCategory.values),
      form: fields.enumValue('form', ProductForm.values),
      shade: fields.value<String?>('shade'),
      swatchColor: fields.value<int?>('swatchColor'),
    );
  }
}

extension LookSessionJson on LookSession {
  /// [at] goes in UTC, so the record names the same moment wherever the
  /// phone is; it reads back in the phone's own time.
  Map<String, Object?> toJson() => {
        'lookId': lookId,
        'at': at.toUtc().toIso8601String(),
        'stepSeconds': stepSeconds,
        'onFace': onFace,
        'finished': finished,
        'leftOut': leftOut.toList()..sort(),
      };

  /// A record without [onFace], [finished] or [leftOut] gets the
  /// constructor's defaults for them.
  static LookSession fromJson(Object? json) {
    final fields = _Fields(json);
    return LookSession(
      lookId: fields.value<String>('lookId'),
      at: fields.time('at'),
      stepSeconds: fields.list<int?>('stepSeconds'),
      onFace: fields.value<bool?>('onFace') ?? true,
      finished: fields.value<bool?>('finished') ?? true,
      leftOut: {...?fields.optionalList<int>('leftOut')},
    );
  }
}

/// A look left halfway is kept by the look's id, not the whole look: the
/// caller finds the look again among the ones it loaded.
extension LookProgressJson on LookProgress {
  Map<String, Object?> toJson() => {
        'lookId': look.id,
        'doneSteps': doneSteps,
      };

  static ({String lookId, int doneSteps}) fromJson(Object? json) {
    final fields = _Fields(json);
    final doneSteps = fields.value<int>('doneSteps');
    if (doneSteps < 0) throw const FormatException('"doneSteps" < 0');
    return (lookId: fields.value<String>('lookId'), doneSteps: doneSteps);
  }
}

/// The value of [values] that [name] names.
T enumByName<T extends Enum>(List<T> values, Object? name) {
  final value = name is String ? values.asNameMap()[name] : null;
  return value ?? (throw FormatException('Unknown value: $name'));
}

/// Typed reads from one JSON object. Anything of the wrong type throws a
/// [FormatException].
class _Fields {
  _Fields(Object? json)
      : _json = json is Map<String, Object?>
            ? json
            : throw const FormatException('Not a JSON object');

  final Map<String, Object?> _json;

  /// The value under [key], which must be a [T]. A nullable [T] lets the
  /// key be missing.
  T value<T>(String key) {
    final value = _json[key];
    if (value is T) return value;
    throw FormatException('"$key" is not a $T');
  }

  T enumValue<T extends Enum>(String key, List<T> values) =>
      enumByName(values, _json[key]);

  /// The list under [key], every entry of which must be a [T].
  List<T> list<T>(String key) => [
        for (final entry in value<List<Object?>>(key))
          entry is T ? entry : throw FormatException('"$key" holds a non-$T'),
      ];

  /// The same, or null when [key] is missing.
  List<T>? optionalList<T>(String key) =>
      _json[key] == null ? null : list<T>(key);

  /// A moment written in ISO 8601, in the phone's own time.
  DateTime time(String key) =>
      DateTime.tryParse(value<String>(key))?.toLocal() ??
      (throw FormatException('"$key" is not a time'));
}
