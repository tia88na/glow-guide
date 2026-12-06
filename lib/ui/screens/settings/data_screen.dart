import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/labels.dart';
import '../../data/look_history.dart';
import '../../data/look_progress.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/choice_sheet.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/look_portrait.dart';
import '../../widgets/mannequin_face.dart';
import '../../widgets/text_measure.dart';
import '../../widgets/whole_words_text.dart';
import 'privacy_pages.dart';
import 'settings_list.dart';

/// "Verilerin", opened from the settings: what the app keeps on the phone,
/// each with a way to delete it, what it never keeps, a way to delete
/// everything, and the privacy notice, the note on the tips and the
/// licences. Design C on the canvas.
///
/// Each delete asks first on a sheet; the callbacks run once the user
/// confirms. A deleted row shows as empty at once.
class DataScreen extends StatefulWidget {
  const DataScreen({
    super.key,
    this.profile,
    this.productCount = 0,
    this.progress,
    this.history = const [],
    this.savedCount = 0,
    this.onDeleteProfile,
    this.onDeleteProducts,
    this.onDeleteProgress,
    this.onDeleteHistory,
    this.onDeleteSaved,
    this.onDeleteAll,
    this.appVersion,
  });

  /// The face profile the phone keeps; null when it keeps none.
  final FaceProfile? profile;

  /// How many products the user added.
  final int productCount;

  /// The look the user left halfway; null when there is none.
  final LookProgress? progress;

  /// Every time the user did a look: the history.
  final List<LookSession> history;

  /// How many looks the user saved.
  final int savedCount;

  final VoidCallback? onDeleteProfile;
  final VoidCallback? onDeleteProducts;
  final VoidCallback? onDeleteProgress;
  final VoidCallback? onDeleteHistory;
  final VoidCallback? onDeleteSaved;

  /// "Hepsini sil": the caller deletes everything and starts the app over
  /// from its first screen. The button is disabled while this is null.
  final VoidCallback? onDeleteAll;

  /// The version under the links; without one there is no such line.
  final String? appVersion;

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  bool _profileGone = false;
  bool _productsGone = false;
  bool _progressGone = false;
  bool _historyGone = false;
  bool _savedGone = false;

  FaceProfile? get _profile => _profileGone ? null : widget.profile;
  int get _productCount => _productsGone ? 0 : widget.productCount;
  LookProgress? get _progress => _progressGone ? null : widget.progress;
  List<LookSession> get _history => _historyGone ? const [] : widget.history;
  int get _savedCount => _savedGone ? 0 : widget.savedCount;

  /// Asks on a sheet whether to delete; true once the user confirms.
  Future<bool> _confirm({
    required String title,
    required List<String> lines,
    required String button,
  }) async {
    final s = GlowStrings.of(context);
    final confirmed = await showChoiceSheet<bool>(
      context: context,
      builder: (context) => ChoiceSheet(
        icon: GlowIconShape.trash,
        tileColor: GlowColors.dangerTint,
        iconColor: GlowColors.danger,
        title: title,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: GlowColors.danger,
              foregroundColor: Colors.white,
            ),
            child: GlowButtonLabel(button, icon: GlowIconShape.trash),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.privacy.cancel),
          ),
        ],
        children: [
          for (final (index, line) in lines.indexed)
            ChoiceSheetText(line, secondary: index > 0),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _deleted(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteProfile() async {
    final s = GlowStrings.of(context).privacy;
    final yes = await _confirm(
      title: s.deleteFaceTitle,
      lines: ['${s.deleteFaceText} ${s.cannotUndo}'],
      button: s.delete,
    );
    if (!yes || !mounted) return;
    widget.onDeleteProfile?.call();
    setState(() => _profileGone = true);
    _deleted(s.faceDeleted);
  }

  Future<void> _deleteProducts() async {
    final s = GlowStrings.of(context).privacy;
    final yes = await _confirm(
      title: s.deleteProductsTitle,
      lines: ['${s.deleteProductsText(_productCount)} ${s.cannotUndo}'],
      button: s.delete,
    );
    if (!yes || !mounted) return;
    widget.onDeleteProducts?.call();
    setState(() => _productsGone = true);
    _deleted(s.productsDeleted);
  }

  Future<void> _deleteProgress(LookProgress progress) async {
    final s = GlowStrings.of(context).privacy;
    final yes = await _confirm(
      title: s.deleteProgressTitle,
      lines: ['${s.deleteProgressText(progress.look.name)} ${s.cannotUndo}'],
      button: s.delete,
    );
    if (!yes || !mounted) return;
    widget.onDeleteProgress?.call();
    setState(() => _progressGone = true);
    _deleted(s.progressDeleted);
  }

  Future<void> _deleteHistory() async {
    final s = GlowStrings.of(context).privacy;
    final yes = await _confirm(
      title: s.deleteHistoryTitle,
      lines: ['${s.deleteHistoryText} ${s.cannotUndo}'],
      button: s.delete,
    );
    if (!yes || !mounted) return;
    widget.onDeleteHistory?.call();
    setState(() => _historyGone = true);
    _deleted(s.historyDeleted);
  }

  Future<void> _deleteSaved() async {
    final s = GlowStrings.of(context).privacy;
    final yes = await _confirm(
      title: s.deleteSavedTitle,
      lines: ['${s.deleteSavedText(_savedCount)} ${s.cannotUndo}'],
      button: s.delete,
    );
    if (!yes || !mounted) return;
    widget.onDeleteSaved?.call();
    setState(() => _savedGone = true);
    _deleted(s.savedDeleted);
  }

  Future<void> _deleteAll() async {
    final s = GlowStrings.of(context).privacy;
    final yes = await _confirm(
      title: s.deleteAllTitle,
      lines: [
        '${s.deleteAllText(_productCount)} ${s.cannotUndo}',
        s.deleteAllAfter,
      ],
      button: s.deleteAllButton,
    );
    if (!yes || !mounted) return;
    widget.onDeleteAll?.call();
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final p = s.privacy;
    final text = Theme.of(context).textTheme;
    final profile = _profile;
    final progress = _progress;
    final productCount = _productCount;
    final history = _history;
    final savedCount = _savedCount;
    final appVersion = widget.appVersion;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.paddingOf(context).bottom + 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GlowBackButton(),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: WholeWordsText(p.title, style: text.headlineMedium),
                ),
                const SizedBox(height: 8),
                Text(p.lead, style: text.bodyLarge?.copyWith(fontSize: 15.5)),
                SettingsSectionLabel(p.onThisPhone),
                SettingsCard(
                  children: [
                    SettingsRow(
                      leading: const _FaceAvatar(),
                      title: p.faceProfile,
                      subtitle: profile == null
                          ? p.noFaceProfile
                          : [
                              profile.faceShape.label(s),
                              profile.eyeShape.phrase(s),
                              profile.skinType.phrase(s),
                              profile.undertone.phrase(s),
                            ].join(' · '),
                      trailing: profile == null
                          ? null
                          : _DeleteButton(
                              spoken: p.deleteFaceSpoken,
                              onPressed: _deleteProfile,
                            ),
                      trailingWidth: _DeleteButton.width(context),
                    ),
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.lipstick),
                      title: p.products,
                      subtitle: p.productCount(productCount),
                      trailing: productCount == 0
                          ? null
                          : _DeleteButton(
                              spoken: p.deleteProductsSpoken,
                              onPressed: _deleteProducts,
                            ),
                      trailingWidth: _DeleteButton.width(context),
                    ),
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.bookmark),
                      title: p.progress,
                      subtitle: progress == null
                          ? p.noProgress
                          : p.progressValue(
                              progress.look.name,
                              s.stepsProgress(
                                progress.doneSteps,
                                progress.look.stepCount,
                              ),
                            ),
                      trailing: progress == null
                          ? null
                          : _DeleteButton(
                              spoken: p.deleteProgressSpoken,
                              onPressed: () => _deleteProgress(progress),
                            ),
                      trailingWidth: _DeleteButton.width(context),
                    ),
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.calendar),
                      title: p.history,
                      subtitle: history.isEmpty
                          ? p.noHistory
                          : p.historyValue(
                              {for (final time in history) time.lookId}.length,
                              history.length,
                            ),
                      trailing: history.isEmpty
                          ? null
                          : _DeleteButton(
                              spoken: p.deleteHistorySpoken,
                              onPressed: _deleteHistory,
                            ),
                      trailingWidth: _DeleteButton.width(context),
                    ),
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.heart),
                      title: p.saved,
                      subtitle: p.savedCount(savedCount),
                      trailing: savedCount == 0
                          ? null
                          : _DeleteButton(
                              spoken: p.deleteSavedSpoken,
                              onPressed: _deleteSaved,
                            ),
                      trailingWidth: _DeleteButton.width(context),
                    ),
                  ],
                ),
                SettingsSectionLabel(p.neverKept),
                SettingsCard(
                  children: [
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.cameraOff),
                      title: p.cameraPicture,
                      subtitle: p.cameraPictureText,
                      trailing: const _KeptTick(),
                    ),
                    SettingsRow(
                      leading: const SettingsTile.icon(GlowIconShape.person),
                      title: p.account,
                      subtitle: p.accountText,
                      trailing: const _KeptTick(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                OutlinedButton(
                  onPressed: widget.onDeleteAll == null ? null : _deleteAll,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: GlowColors.danger,
                    minimumSize: const Size.fromHeight(52),
                    textStyle: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: GlowButtonLabel(
                    p.deleteAll,
                    icon: GlowIconShape.trash,
                  ),
                ),
                const SizedBox(height: 8),
                _Links(appVersion: appVersion),
                if (appVersion != null)
                  Text(
                    p.version(appVersion),
                    textAlign: TextAlign.center,
                    style: text.labelMedium,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The bare drawn face in a circle, in front of the face profile row.
class _FaceAvatar extends StatelessWidget {
  const _FaceAvatar();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox.square(
        dimension: 44,
        child: ClipOval(
          child: MannequinFace(viewport: LookPortrait.faceViewport),
        ),
      ),
    );
  }
}

/// "Sil" at the end of a row, in red.
class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.spoken, required this.onPressed});

  /// What a screen reader says for it: "Yüz profilini sil".
  final String spoken;

  final VoidCallback onPressed;

  static const _padding = 12.0;
  static const _least = 44.0;

  static TextStyle _textStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleMedium!
      .copyWith(fontSize: 15, fontWeight: FontWeight.w600);

  /// How wide the button is: with large text, a row puts it under its
  /// words when they would not fit beside it.
  static double width(BuildContext context) => math.max(
        _least,
        lineWidth(
              context,
              GlowStrings.of(context).privacy.delete,
              DefaultTextStyle.of(context).style.merge(_textStyle(context)),
            ) +
            2 * _padding +
            1,
      );

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: GlowColors.danger,
        minimumSize: const Size(_least, _least),
        padding: const EdgeInsets.symmetric(horizontal: _padding),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: _textStyle(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        GlowStrings.of(context).privacy.delete,
        semanticsLabel: spoken,
      ),
    );
  }
}

/// A green tick in a circle: the app keeps none of this.
class _KeptTick extends StatelessWidget {
  const _KeptTick();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox.square(
        dimension: 28,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: GlowColors.successTint,
            shape: BoxShape.circle,
          ),
          child: GlowLineIcon(
            GlowIconShape.check,
            size: 16,
            strokeWidth: 2.4,
            color: GlowColors.successText,
          ),
        ),
      ),
    );
  }
}

/// "Gizlilik metni · Öneriler hakkında · Lisanslar", centred under the
/// delete button.
class _Links extends StatelessWidget {
  const _Links({required this.appVersion});

  final String? appVersion;

  @override
  Widget build(BuildContext context) {
    final p = GlowStrings.of(context).privacy;
    final style = TextButton.styleFrom(
      foregroundColor: GlowColors.inkSoft,
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      textStyle: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600),
    );

    void open(Widget page) => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (context) => page),
        );

    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton(
          onPressed: () => open(const PrivacyNoticeScreen()),
          style: style,
          child: Text(p.privacyLink),
        ),
        TextButton(
          onPressed: () => open(const TipsNoticeScreen()),
          style: style,
          child: Text(p.tipsLink),
        ),
        TextButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: glowAppName,
            applicationVersion: appVersion,
          ),
          style: style,
          child: Text(p.licences),
        ),
      ],
    );
  }
}
