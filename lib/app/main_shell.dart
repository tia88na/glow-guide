import 'package:material_ui/material_ui.dart';

import '../models/look.dart';
import '../ui/data/look_history.dart';
import '../ui/data/look_plan.dart';
import '../ui/data/look_progress.dart';
import '../ui/data/look_run.dart';
import '../ui/data/product_list.dart';
import '../ui/l10n/glow_strings.dart';
import '../ui/screens/finish/look_finish_screen.dart';
import '../ui/screens/guide/guide_screen.dart';
import '../ui/screens/history/history_screen.dart';
import '../ui/screens/history/look_history_screen.dart';
import '../ui/screens/home/home_screen.dart';
import '../ui/screens/looks/look_detail_screen.dart';
import '../ui/screens/looks/looks_screen.dart';
import '../ui/screens/products/product_sheet.dart';
import '../ui/screens/products/products_screen.dart';
import '../ui/screens/saved/saved_looks_screen.dart';
import '../ui/screens/step/step_screen.dart';
import '../ui/widgets/glow_nav_bar.dart';
import 'app_state.dart';
import 'face_flow.dart';
import 'settings_flow.dart';

/// The home, looks, products and guides screens as the tabs of one page,
/// so the bottom bar and "Tümü" move between them, a look opens its page,
/// and its steps open the step screen, as do a style's steps in the eye
/// guide. The guides tab opens on the guide last open in it, and "Tümü"
/// beside the saved looks opens their page. The calendar on the home
/// screen opens the history, the gear the settings.
///
/// Every value comes from [state] and goes back to it. A product added or
/// removed shows at once on every screen, the open look's page included;
/// so do the steps finished on the step screen, a look finished there,
/// which joins the history, the hearts, a face scanned again and a
/// language picked in the settings. Actions that have no screen yet say so
/// in a message.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.state,
    required this.initialTab,
    required this.say,
    this.andOpen,
  });

  /// The values the tabs show and change.
  final AppState state;

  final GlowTab initialTab;

  /// Shows a message.
  final ValueChanged<String> say;

  /// Opens a page over the tabs once they are on screen: the developer
  /// menu's way to a page the tabs lead to.
  final void Function(MainShellState shell)? andOpen;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  late GlowTab _tab = widget.initialTab;

  /// The guide open in the guides tab, kept while another tab is open.
  var _guideTopic = GuideTopic.face;

  /// The route of this page, which "Ana sayfaya dön" goes back to.
  ModalRoute<Object?>? _route;

  AppState get _state => widget.state;

  /// Every value the tabs, and the pages they open, show.
  late final _changes = Listenable.merge([
    _state.profile,
    _state.products,
    _state.progress,
    _state.saved,
    _state.sessions,
  ]);

  @override
  void initState() {
    super.initState();
    final andOpen = widget.andOpen;
    if (andOpen != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) andOpen(this);
      });
    }
  }

  void _select(GlowTab tab) => setState(() => _tab = tab);

  void _edit(ProductListEdit edit) =>
      _state.products.value = edit(_state.products.value);

  /// [look] in [language]: a look written in Dart has a text for each.
  Look _lookIn(GlowLanguage language, Look look) => _state
      .looksIn(language)
      .firstWhere((other) => other.id == look.id, orElse: () => look);

  /// The add sheet over the screen of [context], from the home screen's
  /// shortcut or a look's empty product slot.
  Future<void> _addProduct(
    BuildContext context, {
    ProductCategory? category,
  }) async {
    final s = GlowStrings.of(context);
    final product = await showAddProductSheet(
      context: context,
      looks: _state.looksIn(s.language),
      products: _state.products.value,
      category: category,
    );
    if (product == null) return;
    _edit(addProduct(product));
    widget.say(s.productAdded(product.name));
  }

  /// The saved looks in [language], the last saved first.
  List<Look> _savedIn(GlowLanguage language) {
    final looks = _state.looksIn(language);
    return [
      for (final id in _state.saved.value)
        ...looks.where((look) => look.id == id),
    ];
  }

  /// The heart on a look's page: the look saved, as the last one, or taken
  /// off.
  void _setSaved(Look look, bool saved) {
    final others = [
      for (final id in _state.saved.value)
        if (id != look.id) id,
    ];
    _state.saved.value = saved ? [look.id, ...others] : others;
  }

  /// "Tümü" beside the saved looks: every one of them, in groups.
  void openSaved() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            return SavedLooksScreen(
              looks: _savedIn(language),
              products: _state.products.value,
              onOpenLook: _openLook,
              onStart: (look) => _start(routeContext, look),
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
              onSavedChanged: (looks) =>
                  _state.saved.value = [for (final look in looks) look.id],
            );
          },
        ),
      ),
    );
  }

  /// The calendar on the home screen: the weeks and the looks the user did,
  /// then the saved looks not tried yet.
  void openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            return HistoryScreen(
              sessions: _state.sessions.value,
              looks: _state.looksIn(language),
              products: _state.products.value,
              now: DateTime.now(),
              untried: _savedIn(language),
              onOpenRecord: _openLookHistory,
              onOpenLook: _openLook,
              onContinue: (look) => _goOn(routeContext, look),
            );
          },
        ),
      ),
    );
  }

  /// A look in the history: how long each time took and how the last
  /// time's steps went.
  void _openLookHistory(Look look) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            final shown = _lookIn(language, look);
            return LookHistoryScreen(
              record: LookRecord(
                shown,
                _state.sessions.value
                    .where((session) => session.lookId == look.id),
              ),
              products: _state.products.value,
              now: DateTime.now(),
              onAgain: () => _openSteps(routeContext, shown, from: 0, done: 0),
              onContinue: () => _goOn(routeContext, shown),
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
            );
          },
        ),
      ),
    );
  }

  /// "Devam et" on a look left halfway, over the screen of [context]: its
  /// next step when it is the look in progress, otherwise its page.
  void _goOn(BuildContext context, Look look) {
    if (_state.progress.value?.look.id == look.id) {
      _continue(context);
    } else {
      _openLook(look);
    }
  }

  /// [run] of [look] in the history, as a time done now, to the end or
  /// left halfway: in place of the look's last time when that one was left
  /// halfway and the run went on from it.
  void _log(Look look, LookRun run, {required bool continued}) {
    final sessions = [..._state.sessions.value];
    final last =
        sessions.lastIndexWhere((session) => session.lookId == look.id);
    final before = continued && last >= 0 && !sessions[last].finished
        ? sessions.removeAt(last)
        : null;
    _state.sessions.value = [
      ...sessions,
      sessionFromRun(look, run, DateTime.now(), before: before),
    ];
  }

  /// "Başla" on a saved look: its steps on the screen of [context], from
  /// where the user left off when it is the look in progress.
  void _start(BuildContext context, Look look) {
    final language = GlowStrings.of(context).language;
    final shown = _lookIn(language, look);
    final done = _doneOn(shown);
    final next = nextStepIndex(shown, _state.products.value, done);
    if (next == null) {
      _openSteps(context, shown, from: 0, done: 0);
    } else {
      _openSteps(context, shown, from: next, done: done);
    }
  }

  /// Steps finished on [look], as the page counts them; 0 unless it is the
  /// look in progress.
  int _doneOn(Look look) {
    final progress = _state.progress.value;
    return progress != null && look.id == progress.look.id
        ? progress.doneSteps
        : 0;
  }

  void _openLook(Look look) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            final shown = _lookIn(language, look);
            return LookDetailScreen(
              look: shown,
              products: _state.products.value,
              doneSteps: _doneOn(shown),
              onStart: (step) => _openSteps(
                routeContext,
                shown,
                from: step,
                done: _doneOn(shown),
              ),
              onRestart: () =>
                  _openSteps(routeContext, shown, from: 0, done: 0),
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
              saved: _state.saved.value.contains(shown.id),
              onSavedChanged: (saved) => _setSaved(shown, saved),
            );
          },
        ),
      ),
    );
  }

  /// The step screen over the screen of [context], or in its place when
  /// [replace], on [look] from step [from], [done] steps finished; on the
  /// user's face at once when [onFace]. Each step finished there becomes
  /// the page's progress; after the last one the page that closes the look
  /// takes its place. Left halfway, further than it opened, the run joins
  /// the history as a time left halfway.
  void _openSteps(
    BuildContext context,
    Look look, {
    required int from,
    required int done,
    bool onFace = false,
    bool replace = false,
  }) {
    final route = MaterialPageRoute<void>(
      builder: (routeContext) {
        final s = GlowStrings.of(routeContext);
        final shown = _lookIn(s.language, look);
        return StepScreen(
          look: shown,
          products: _state.products.value,
          startStep: from,
          doneSteps: done,
          startOnFace: onFace,
          onProgress: (doneSteps) => _state.progress.value =
              LookProgress(look: shown, doneSteps: doneSteps),
          onFinished: (run) =>
              _finish(routeContext, look, run, continued: done > 0),
          onStopped: (run) => _log(look, run, continued: done > 0),
        );
      },
    );
    final navigator = Navigator.of(context);
    if (replace) {
      navigator.pushReplacement(route);
    } else {
      navigator.push(route);
    }
  }

  /// The page that closes [look] after [run], in place of the step screen
  /// of [context]; the run joins the history, [continued] when it went on
  /// from where the user left off. A product added from the page shows
  /// there at once.
  void _finish(
    BuildContext context,
    Look look,
    LookRun run, {
    bool continued = false,
  }) {
    _log(look, run, continued: continued);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (routeContext) => ListenableBuilder(
          listenable: _state.products,
          builder: (context, _) {
            final language = GlowStrings.of(context).language;
            void again() => _openSteps(
                  routeContext,
                  look,
                  from: 0,
                  done: 0,
                  onFace: true,
                  replace: true,
                );
            return LookFinishScreen(
              look: _lookIn(language, look),
              products: _state.products.value,
              run: run,
              onHome: _goHome,
              onAgain: again,
              onStartOnFace: again,
              onAddProduct: (category) =>
                  _addProduct(routeContext, category: category),
            );
          },
        ),
      ),
    );
  }

  /// "Ana sayfaya dön": every page over this one closes, on the home tab.
  void _goHome() {
    final route = _route;
    if (route != null) {
      Navigator.of(context).popUntil((other) => other == route);
    }
    _select(GlowTab.home);
  }

  /// The eye guide's "Adım adım çiz": the style's steps on the step screen.
  /// Practice, not the look in progress: finishing a step there does not
  /// move the home screen's "Kaldığın yer".
  void _practice(BuildContext context, Look look) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          final s = GlowStrings.of(routeContext);
          return StepScreen(
            look: look,
            products: _state.products.value,
            onFinished: (_) {
              Navigator.of(routeContext).pop();
              widget.say(s.lookFinished(look.name));
            },
          );
        },
      ),
    );
  }

  /// Home's "Devam et": the next step of the look in progress, or the
  /// look's page once every step the user can do is done.
  void _continue(BuildContext context) {
    final progress = _state.progressIn(GlowStrings.of(context).language);
    if (progress == null) return;
    final next = nextStepIndex(
      progress.look,
      _state.products.value,
      progress.doneSteps,
    );
    if (next == null) {
      _openLook(progress.look);
    } else {
      _openSteps(
        context,
        progress.look,
        from: next,
        done: progress.doneSteps,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    _route = ModalRoute.of(context);

    return ListenableBuilder(
      listenable: _changes,
      builder: (context, _) {
        // Without a face the guides have nothing to fit; the app shows the
        // welcome page in this page's place.
        final profile = _state.profile.value;
        if (profile == null) return const SizedBox.shrink();
        final looks = _state.looksIn(s.language);
        final products = _state.products.value;
        final progress = _state.progressIn(s.language);
        return switch (_tab) {
          GlowTab.looks => LooksScreen(
              looks: looks,
              products: products,
              progress: progress,
              onOpenLook: _openLook,
              onTabSelected: _select,
            ),
          GlowTab.products => ProductsScreen(
              products: products,
              looks: looks,
              onEdit: _edit,
              onTabSelected: _select,
            ),
          GlowTab.guide => GuideScreen(
              profile: profile,
              products: products,
              initialTopic: _guideTopic,
              onTopicChanged: (topic) => _guideTopic = topic,
              onTryOnFace: () =>
                  Navigator.of(context).push(tryOnRoute(profile.faceShape)),
              onPractice: (look) => _practice(context, look),
              onAddProduct: (category) =>
                  _addProduct(context, category: category),
              onGuideFinished: widget.say,
              onTabSelected: _select,
            ),
          _ => HomeScreen(
              profile: profile,
              looks: looks,
              products: products,
              progress: progress,
              saved: _savedIn(s.language),
              onScan: () => Navigator.of(context).push(
                scanRoute(
                  onSaved: (scanned) => _state.profile.value = scanned,
                ),
              ),
              onAddProduct: () => _addProduct(context),
              onContinue: () => _continue(context),
              onOpenLook: _openLook,
              onSeeAllLooks: () => _select(GlowTab.looks),
              onOpenSaved: openSaved,
              onTabSelected: _select,
              onOpenHistory: openHistory,
              onOpenSettings: () =>
                  openSettings(context, state: _state, say: widget.say),
            ),
        };
      },
    );
  }
}
