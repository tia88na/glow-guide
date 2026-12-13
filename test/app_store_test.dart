import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glow_guide/data/app_store.dart';
import 'package:glow_guide/models/look.dart';
import 'package:glow_guide/ui/data/look_history.dart';
import 'package:glow_guide/ui/data/look_progress.dart';
import 'package:glow_guide/ui/l10n/glow_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Gives the app a phone whose storage holds [data]. A store opened again
/// reads what an earlier one wrote there, as after the app is closed and
/// opened.
void _usePhone([Map<String, Object> data = const {}]) =>
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(data);

/// The text the phone holds under [key], read as JSON.
Future<Object?> _stored(String key) async {
  final text = await SharedPreferencesAsync().getString(key);
  return text == null ? null : jsonDecode(text);
}

const _profile = FaceProfile(
  faceShape: FaceShape.longOval,
  eyeShape: EyeShape.downturned,
  skinType: SkinType.combination,
  undertone: Undertone.neutral,
);

const _products = [
  UserProduct(
    id: 'p1',
    name: 'Soft Matte Foundation',
    category: ProductCategory.foundation,
    form: ProductForm.liquid,
    shade: 'W2',
    swatchColor: 0xFFE0B9A0,
  ),
  UserProduct(
    id: 'p2',
    name: 'Brow Pencil',
    category: ProductCategory.browPencil,
    form: ProductForm.pencil,
  ),
];

const _smokeyEye = Look(
  id: 'smokey_eye',
  name: 'Smokey Eye',
  description: '',
  steps: [],
);

final _sessions = [
  LookSession(
    lookId: 'clean_girl',
    at: DateTime(2026, 12, 13, 9, 5, 30),
    stepSeconds: const [90, 60, null, 75],
  ),
  LookSession(
    lookId: 'smokey_eye',
    at: DateTime(2026, 12, 12, 21, 40),
    stepSeconds: const [80, null, null, 120],
    onFace: false,
    finished: false,
    leftOut: const {2},
  ),
];

Matcher _isProfile(FaceProfile profile) => isA<FaceProfile>()
    .having((p) => p.faceShape, 'faceShape', profile.faceShape)
    .having((p) => p.eyeShape, 'eyeShape', profile.eyeShape)
    .having((p) => p.skinType, 'skinType', profile.skinType)
    .having((p) => p.undertone, 'undertone', profile.undertone);

Matcher _isProduct(UserProduct product) => isA<UserProduct>()
    .having((p) => p.id, 'id', product.id)
    .having((p) => p.name, 'name', product.name)
    .having((p) => p.category, 'category', product.category)
    .having((p) => p.form, 'form', product.form)
    .having((p) => p.shade, 'shade', product.shade)
    .having((p) => p.swatchColor, 'swatchColor', product.swatchColor);

Matcher _isSession(LookSession session) => isA<LookSession>()
    .having((s) => s.lookId, 'lookId', session.lookId)
    .having((s) => s.at, 'at', session.at)
    .having((s) => s.stepSeconds, 'stepSeconds', session.stepSeconds)
    .having((s) => s.onFace, 'onFace', session.onFace)
    .having((s) => s.finished, 'finished', session.finished)
    .having((s) => s.leftOut, 'leftOut', session.leftOut);

/// Writes a value of every kind to [store].
Future<void> _fill(AppStore store) async {
  await store.setLanguage(GlowLanguage.tr);
  await store.setProfile(_profile);
  await store.setProducts(_products);
  await store.setProgress(const LookProgress(look: _smokeyEye, doneSteps: 4));
  await store.setSavedLookIds(const ['red_lip', 'clean_girl']);
  await store.setSessions(_sessions);
}

void main() {
  setUp(_usePhone);

  test('a new phone holds nothing', () async {
    final store = await AppStore.open();
    expect(store.language, isNull);
    expect(store.profile, isNull);
    expect(store.products, isEmpty);
    expect(store.progress, isNull);
    expect(store.savedLookIds, isEmpty);
    expect(store.sessions, isEmpty);
  });

  test('every value comes back when the app opens again', () async {
    await _fill(await AppStore.open());

    final store = await AppStore.open();
    expect(store.language, GlowLanguage.tr);
    expect(store.profile, _isProfile(_profile));
    expect(store.products, [for (final p in _products) _isProduct(p)]);
    expect(store.progress, (lookId: 'smokey_eye', doneSteps: 4));
    expect(store.savedLookIds, ['red_lip', 'clean_girl']);
    expect(store.sessions, [for (final s in _sessions) _isSession(s)]);
  });

  test('each value is JSON under its own key, enums by their name',
      () async {
    await _fill(await AppStore.open());

    expect(
      await SharedPreferencesAsync().getKeys(),
      {'language', 'profile', 'products', 'progress', 'saved', 'sessions'},
    );
    expect(await _stored('language'), 'tr');
    expect(await _stored('profile'), {
      'faceShape': 'longOval',
      'eyeShape': 'downturned',
      'skinType': 'combination',
      'undertone': 'neutral',
    });
    expect(await _stored('products'), [
      {
        'id': 'p1',
        'name': 'Soft Matte Foundation',
        'category': 'foundation',
        'form': 'liquid',
        'shade': 'W2',
        'swatchColor': 0xFFE0B9A0,
      },
      {
        'id': 'p2',
        'name': 'Brow Pencil',
        'category': 'browPencil',
        'form': 'pencil',
      },
    ]);
    // The look by its id, not the whole look.
    expect(await _stored('progress'), {'lookId': 'smokey_eye', 'doneSteps': 4});
    expect(await _stored('saved'), ['red_lip', 'clean_girl']);
    expect(await _stored('sessions'), [
      {
        'lookId': 'clean_girl',
        'at': DateTime(2026, 12, 13, 9, 5, 30).toUtc().toIso8601String(),
        'stepSeconds': [90, 60, null, 75],
        'onFace': true,
        'finished': true,
        'leftOut': <int>[],
      },
      {
        'lookId': 'smokey_eye',
        'at': DateTime(2026, 12, 12, 21, 40).toUtc().toIso8601String(),
        'stepSeconds': [80, null, null, 120],
        'onFace': false,
        'finished': false,
        'leftOut': [2],
      },
    ]);
  });

  test('null takes a value away', () async {
    final store = await AppStore.open();
    await _fill(store);
    await store.setLanguage(null);
    await store.setProfile(null);
    await store.setProgress(null);

    expect(store.language, isNull);
    expect(store.profile, isNull);
    expect(store.progress, isNull);
    final keys = await SharedPreferencesAsync().getKeys();
    expect(keys, isNot(contains('language')));
    expect(keys, isNot(contains('profile')));
    expect(keys, isNot(contains('progress')));
    final again = await AppStore.open();
    expect(again.language, isNull);
    expect(again.profile, isNull);
    expect(again.progress, isNull);
  });

  test('deleting all data keeps the language', () async {
    final store = await AppStore.open();
    await _fill(store);
    await store.clearAll();

    for (final opened in [store, await AppStore.open()]) {
      expect(opened.language, GlowLanguage.tr);
      expect(opened.profile, isNull);
      expect(opened.products, isEmpty);
      expect(opened.progress, isNull);
      expect(opened.savedLookIds, isEmpty);
      expect(opened.sessions, isEmpty);
    }
    expect(await SharedPreferencesAsync().getKeys(), {'language'});
  });

  test('a value that cannot be read reads as missing', () async {
    _usePhone({
      'language': '"klingon"',
      'profile': '{"faceShape": "oval"',
      'products': '{"not": "a list"}',
      'progress': '{"lookId": 3, "doneSteps": 1}',
      'saved': '42',
      'sessions': 'null',
    });
    final store = await AppStore.open();
    expect(store.language, isNull);
    expect(store.profile, isNull);
    expect(store.products, isEmpty);
    expect(store.progress, isNull);
    expect(store.savedLookIds, isEmpty);
    expect(store.sessions, isEmpty);
  });

  test('a value of another type, or a record with a field of another type, '
      'reads as missing', () async {
    _usePhone({
      'language': true,
      'profile': jsonEncode({
        'faceShape': 'oval',
        'eyeShape': 'almond',
        'skinType': 'normal',
        'undertone': 3,
      }),
      'progress': jsonEncode({'lookId': 'red_lip', 'doneSteps': -1}),
    });
    final store = await AppStore.open();
    expect(store.language, isNull);
    expect(store.profile, isNull);
    expect(store.progress, isNull);
  });

  test('in a list, only the entries that cannot be read are left out',
      () async {
    _usePhone({
      'products': jsonEncode([
        // A category the app does not have.
        {'id': 'p1', 'name': 'Glitter', 'category': 'glitter', 'form': 'gel'},
        {'id': 'p2', 'name': 'Balm', 'category': 'lipBalm', 'form': 'stick'},
        // A shade that is not text.
        {
          'id': 'p3',
          'name': 'Liner',
          'category': 'eyeliner',
          'form': 'pencil',
          'shade': 7,
        },
      ]),
      'saved': jsonEncode(['red_lip', 3, 'clean_girl']),
      'sessions': jsonEncode([
        {'lookId': 'clean_girl', 'at': 'yesterday', 'stepSeconds': [60]},
        // Written without the fields that have defaults.
        {
          'lookId': 'red_lip',
          'at': '2026-12-12T18:40:00.000Z',
          'stepSeconds': [45, null],
        },
      ]),
    });
    final store = await AppStore.open();
    expect(store.products.map((p) => p.id), ['p2']);
    expect(store.savedLookIds, ['red_lip', 'clean_girl']);
    expect(store.sessions, [
      _isSession(
        LookSession(
          lookId: 'red_lip',
          at: DateTime.utc(2026, 12, 12, 18, 40).toLocal(),
          stepSeconds: const [45, null],
        ),
      ),
    ]);
  });
}
