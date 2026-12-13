import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/look.dart';
import '../ui/data/look_history.dart';
import '../ui/data/look_progress.dart';
import '../ui/l10n/glow_strings.dart';
import 'json_codecs.dart';

/// What the app keeps on the phone between launches: the only class that
/// reads or writes the phone's storage.
///
/// Each value is a JSON string under its own key. A value that cannot be
/// read, such as one written by a version of the app with other types,
/// reads as missing instead of stopping the app; in a list, only the
/// entries that cannot be read are left out.
class AppStore {
  AppStore._(this._storage);

  /// Loads every value from the phone once; the getters then read them from
  /// memory.
  static Future<AppStore> open() async => AppStore._(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: _keys,
          ),
        ),
      );

  static const _languageKey = 'language';
  static const _profileKey = 'profile';
  static const _productsKey = 'products';
  static const _progressKey = 'progress';
  static const _savedKey = 'saved';
  static const _sessionsKey = 'sessions';
  static const _keys = {
    _languageKey,
    _profileKey,
    _productsKey,
    _progressKey,
    _savedKey,
    _sessionsKey,
  };

  final SharedPreferencesWithCache _storage;

  /// The language the user picked in the settings; null to follow the
  /// phone's.
  GlowLanguage? get language =>
      _read(_languageKey, (json) => enumByName(GlowLanguage.values, json));

  Future<void> setLanguage(GlowLanguage? value) =>
      _write(_languageKey, value?.name);

  /// The user's face profile; null before the first scan, on the first
  /// launch.
  FaceProfile? get profile => _read(_profileKey, FaceProfileJson.fromJson);

  Future<void> setProfile(FaceProfile? value) =>
      _write(_profileKey, value?.toJson());

  /// The products the user owns; none on the first launch.
  List<UserProduct> get products =>
      _readList(_productsKey, UserProductJson.fromJson);

  Future<void> setProducts(List<UserProduct> value) =>
      _write(_productsKey, [for (final product in value) product.toJson()]);

  /// The look the user left halfway, by the look's id, for the caller to
  /// find among the looks it loaded; null when there is none.
  ({String lookId, int doneSteps})? get progress =>
      _read(_progressKey, LookProgressJson.fromJson);

  Future<void> setProgress(LookProgress? value) =>
      _write(_progressKey, value?.toJson());

  /// The ids of the looks the user saved, in the order they were given.
  List<String> get savedLookIds => _readList(
        _savedKey,
        (json) =>
            json is String ? json : throw const FormatException('Not an id'),
      );

  Future<void> setSavedLookIds(List<String> value) => _write(_savedKey, value);

  /// The history: one entry each time the user did a look, or left one
  /// halfway.
  List<LookSession> get sessions =>
      _readList(_sessionsKey, LookSessionJson.fromJson);

  Future<void> setSessions(List<LookSession> value) =>
      _write(_sessionsKey, [for (final session in value) session.toJson()]);

  /// "Delete all my data": deletes what its dialog lists, the face
  /// profile, the products, where the user left off, the history and the
  /// saved looks. The language stays: a setting, not the user's data.
  Future<void> clearAll() async {
    for (final key in _keys) {
      if (key != _languageKey) await _storage.remove(key);
    }
  }

  /// The value under [key] as [read] makes it; null when there is none, or
  /// when it cannot be read.
  T? _read<T extends Object>(String key, T Function(Object? json) read) {
    final text = _storage.get(key);
    if (text is! String) return null;
    try {
      return read(jsonDecode(text));
    } on FormatException {
      return null;
    }
  }

  /// The list under [key], each entry as [read] makes it, leaving out the
  /// entries it cannot read.
  List<T> _readList<T extends Object>(
    String key,
    T Function(Object? json) read,
  ) {
    final entries = _read(
      key,
      (json) => json is List<Object?>
          ? json
          : throw const FormatException('Not a list'),
    );
    return [
      for (final entry in entries ?? const <Object?>[]) ?_tryRead(entry, read),
    ];
  }

  /// Writes [value] as JSON under [key]; null takes the key away.
  Future<void> _write(String key, Object? value) => value == null
      ? _storage.remove(key)
      : _storage.setString(key, jsonEncode(value));
}

/// [json] as [read] makes it, or null when it cannot be read.
T? _tryRead<T extends Object>(Object? json, T Function(Object? json) read) {
  try {
    return read(json);
  } on FormatException {
    return null;
  }
}
