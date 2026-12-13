import 'package:flutter/foundation.dart';

import '../data/app_store.dart';
import '../models/look.dart';
import '../ui/data/look_history.dart';
import '../ui/data/look_progress.dart';
import '../ui/data/mock_data.dart';
import '../ui/l10n/glow_strings.dart';

/// The values every screen shares, while the app runs. With a [store],
/// each change is saved on the phone at once; without one (the developer
/// menu) nothing is saved.
class AppState {
  AppState({
    this.store,
    required this.bundled,
    ValueNotifier<GlowLanguage?>? language,
    FaceProfile? profile,
    List<UserProduct> products = const [],
    LookProgress? progress,
    List<String> saved = const [],
    List<LookSession> sessions = const [],
  })  : language = language ?? ValueNotifier<GlowLanguage?>(null),
        profile = ValueNotifier<FaceProfile?>(profile),
        products = ValueNotifier<List<UserProduct>>(products),
        progress = ValueNotifier<LookProgress?>(progress),
        saved = ValueNotifier<List<String>>(saved),
        sessions = ValueNotifier<List<LookSession>>(sessions) {
    final store = this.store;
    if (store == null) return;
    this.language.addListener(() => store.setLanguage(this.language.value));
    this.profile.addListener(() => store.setProfile(this.profile.value));
    this.products.addListener(() => store.setProducts(this.products.value));
    this.progress.addListener(() => store.setProgress(this.progress.value));
    this.saved.addListener(() => store.setSavedLookIds(this.saved.value));
    this.sessions.addListener(() => store.setSessions(this.sessions.value));
  }

  /// Everything [store] kept, as the app left it. A look left halfway
  /// comes back only while the app still has that look, with no more steps
  /// done than it has.
  factory AppState.load(AppStore store, List<Look> bundled) {
    final kept = store.progress;
    LookProgress? progress;
    if (kept != null) {
      final look = _allLooks(bundled, GlowLanguage.en)
          .where((look) => look.id == kept.lookId)
          .firstOrNull;
      if (look != null && kept.doneSteps <= look.stepCount) {
        progress = LookProgress(look: look, doneSteps: kept.doneSteps);
      }
    }
    return AppState(
      store: store,
      bundled: bundled,
      language: ValueNotifier<GlowLanguage?>(store.language),
      profile: store.profile,
      products: store.products,
      progress: progress,
      saved: store.savedLookIds,
      sessions: store.sessions,
    );
  }

  final AppStore? store;

  /// The looks from assets/looks/.
  final List<Look> bundled;

  /// The language picked in the settings; null to follow the phone.
  final ValueNotifier<GlowLanguage?> language;

  /// The user's face; null until the first scan, or once deleted.
  final ValueNotifier<FaceProfile?> profile;

  final ValueNotifier<List<UserProduct>> products;

  /// The look left halfway, in the language it was in when it was left;
  /// [progressIn] gives it in another.
  final ValueNotifier<LookProgress?> progress;

  /// The ids of the saved looks, the last saved first.
  final ValueNotifier<List<String>> saved;

  /// Every time the user did a look, the oldest first.
  final ValueNotifier<List<LookSession>> sessions;

  final _looks = <GlowLanguage, List<Look>>{};

  /// Every look the app has, in [language].
  List<Look> looksIn(GlowLanguage language) =>
      _looks[language] ??= _allLooks(bundled, language);

  /// [progress] with its look in [language]: a look written in Dart has a
  /// text for each.
  LookProgress? progressIn(GlowLanguage language) {
    final progress = this.progress.value;
    if (progress == null) return null;
    return LookProgress(
      look: looksIn(language).firstWhere(
        (look) => look.id == progress.look.id,
        orElse: () => progress.look,
      ),
      doneSteps: progress.doneSteps,
    );
  }

  /// "Delete all my data": everything but the language. Each value saves
  /// itself through its listener; then [AppStore.clearAll] takes off the
  /// keys the empty lists were written to, so the phone keeps nothing but
  /// the language.
  void deleteAll() {
    profile.value = null;
    products.value = const [];
    progress.value = null;
    saved.value = const [];
    sessions.value = const [];
    store?.clearAll();
  }

  /// The bundled looks plus the three written in Dart (Messy Look, Smokey
  /// Eye, Red Lip). They stay in mock_data.dart until they move into
  /// assets/looks/ as JSON with a "tr" section; then this becomes `bundled`.
  static List<Look> _allLooks(List<Look> bundled, GlowLanguage language) =>
      [...bundled, ...mockExtraLooks(language)];
}
