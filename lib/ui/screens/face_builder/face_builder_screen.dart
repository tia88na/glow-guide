import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/look.dart';
import '../../data/face_scan_progress.dart';
import '../../data/labels.dart';
import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/system_bars.dart';
import '../../widgets/eye_close_up.dart';
import '../../widgets/face_outline.dart';
import '../../widgets/glow_button_label.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/text_measure.dart';
import '../../widgets/trait_art.dart';
import 'face_builder_hero.dart';

/// "Yüzünü kur": the four traits picked by hand, on a drawn face that takes
/// on each choice as it is made. Opens from "Kendim seçeyim" on the face
/// scan, with what the scan found already picked, and from "Kamerasız devam
/// et" on the first screen. Design C on the canvas.
///
/// A tab for each trait, its choices in a row under it. "Emin değilim"
/// picks what the app starts with (an oval face, almond eyes, normal skin,
/// a neutral undertone) and says so. The main button goes on to the next
/// trait still to pick, and once all four are picked, "Bitti" hands them
/// over.
class FaceBuilderScreen extends StatefulWidget {
  const FaceBuilderScreen({
    super.key,
    this.found = const FaceScanProgress(),
    this.onDone,
  });

  /// What the scan found before the user chose to pick by hand: those
  /// traits start picked and say the scan found them. Nothing when the
  /// user came without the camera.
  final FaceScanProgress found;

  /// "Bitti", with the four traits. The button is disabled while this is
  /// null.
  final ValueChanged<FaceProfile>? onDone;

  @override
  State<FaceBuilderScreen> createState() => _FaceBuilderScreenState();
}

class _FaceBuilderScreenState extends State<FaceBuilderScreen> {
  late FaceShape? _faceShape = widget.found.faceShape;
  late EyeShape? _eyeShape = widget.found.eyeShape;
  late SkinType? _skinType = widget.found.skinType;
  late Undertone? _undertone = widget.found.undertone;

  /// Traits left to the app with "Emin değilim".
  final _notSure = <FaceTrait>{};

  /// The open tab: at first the first trait the scan did not find.
  late FaceTrait _tab = FaceTrait.values.firstWhere(
    (trait) => !widget.found.has(trait),
    orElse: () => FaceTrait.faceShape,
  );

  bool _picked(FaceTrait trait) => switch (trait) {
        FaceTrait.faceShape => _faceShape != null,
        FaceTrait.eyeShape => _eyeShape != null,
        FaceTrait.skinType => _skinType != null,
        FaceTrait.undertone => _undertone != null,
      };

  /// Where the main button goes: the first trait after the open one that
  /// is still to pick; null when only the open one is, or none.
  FaceTrait? get _nextToPick {
    const traits = FaceTrait.values;
    for (var step = 1; step < traits.length; step++) {
      final trait = traits[(_tab.index + step) % traits.length];
      if (!_picked(trait)) return trait;
    }
    return null;
  }

  void _pick(FaceTrait trait, VoidCallback set) {
    setState(() {
      set();
      _notSure.remove(trait);
    });
  }

  /// "Emin değilim": the app starts with the trait most faces can wear.
  void _leaveToApp(FaceTrait trait) {
    setState(() {
      switch (trait) {
        case FaceTrait.faceShape:
          _faceShape = FaceShape.oval;
        case FaceTrait.eyeShape:
          _eyeShape = EyeShape.almond;
        case FaceTrait.skinType:
          _skinType = SkinType.normal;
        case FaceTrait.undertone:
          _undertone = Undertone.neutral;
      }
      _notSure.add(trait);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final b = s.faceBuilder;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final allPicked = FaceTrait.values.every(_picked);
    final next = _nextToPick;
    final onDone = widget.onDone;
    final VoidCallback? onMain;
    final Widget mainLabel;
    if (allPicked || next == null) {
      onMain = allPicked && onDone != null
          ? () => onDone(
                FaceProfile(
                  faceShape: _faceShape!,
                  eyeShape: _eyeShape!,
                  skinType: _skinType!,
                  undertone: _undertone!,
                ),
              )
          : null;
      mainLabel = GlowButtonLabel(b.done, icon: GlowIconShape.check);
    } else {
      onMain = () => setState(() => _tab = next);
      mainLabel = GlowButtonLabel(
        b.goTo(next),
        icon: GlowIconShape.arrowForward,
        iconFirst: false,
      );
    }

    final hero = FaceBuilderHero(
      tab: _tab,
      faceShape: _faceShape,
      eyeShape: _eyeShape,
      skinType: _skinType,
      undertone: _undertone,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: glowLightSystemBars,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _TopBar(title: b.title),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // As on the canvas, 350 by 344 on a phone 390 wide.
                    final fullHero =
                        _heroTop + (constraints.maxWidth - 40) * 344 / 350;
                    return SingleChildScrollView(
                      child: _HeroAbove(
                        room: constraints.maxHeight,
                        minHeroHeight: math.min(_heroTop + 150, fullHero),
                        maxHeroHeight: fullHero,
                        hero: Padding(
                          padding:
                              const EdgeInsets.fromLTRB(20, _heroTop, 20, 0),
                          child: hero,
                        ),
                        below: _controls(context),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  10,
                  20,
                  math.max(16, bottomInset + 8),
                ),
                child: FilledButton(
                  onPressed: onMain,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: mainLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Room between the top bar and the drawn face.
  static const _heroTop = 10.0;

  /// The tabs, the choices of the open one, what the chosen one means, and
  /// "Emin değilim" or what the scan found. Their height is the same on
  /// every tab, so the drawn face keeps its size from tab to tab.
  Widget _controls(BuildContext context) {
    final s = GlowStrings.of(context);
    final b = s.faceBuilder;
    final faceShape = _faceShape;
    final eyeShape = _eyeShape;
    final skinType = _skinType;
    final undertone = _undertone;

    // What each tab says under its choices; every text is laid out, the
    // open one shown, so the room they take does not change.
    final cues = <Widget>[];
    int add(Widget cue) {
      cues.add(cue);
      return cues.length - 1;
    }

    final faceLook = add(_CueText(b.lookFor(FaceTrait.faceShape)));
    final faceCues = {
      for (final shape in FaceShape.values)
        shape: add(_CueText(b.faceCue(shape), name: shape.label(s))),
    };
    final faceStart = add(_CueText(b.startsWith(FaceTrait.faceShape)));
    final eyeLook = add(_CueText(b.lookFor(FaceTrait.eyeShape)));
    final eyeCues = {
      for (final shape in EyeShape.values)
        shape: add(_CueText(b.eyeCue(shape), name: shape.label(s))),
    };
    final eyeStart = add(_CueText(b.startsWith(FaceTrait.eyeShape)));
    final skinLook = add(_CueText(b.lookFor(FaceTrait.skinType)));
    final skinCues = {
      for (final type in SkinType.values)
        type: add(_CueText(b.skinCue(type), name: type.label(s))),
    };
    final skinStart = add(_CueText(b.startsWith(FaceTrait.skinType)));
    final veinTip = add(_VeinTip(b.veinTip));
    final toneStart = add(_CueText(b.startsWith(FaceTrait.undertone)));

    final shownCue = _notSure.contains(_tab)
        ? switch (_tab) {
            FaceTrait.faceShape => faceStart,
            FaceTrait.eyeShape => eyeStart,
            FaceTrait.skinType => skinStart,
            FaceTrait.undertone => toneStart,
          }
        : switch (_tab) {
            FaceTrait.faceShape =>
              faceShape == null ? faceLook : faceCues[faceShape]!,
            FaceTrait.eyeShape =>
              eyeShape == null ? eyeLook : eyeCues[eyeShape]!,
            FaceTrait.skinType =>
              skinType == null ? skinLook : skinCues[skinType]!,
            FaceTrait.undertone => veinTip,
          };

    final choices = [
      _ChoiceRow(
        active: _tab == FaceTrait.faceShape,
        selected: faceShape?.index,
        choices: [
          for (final shape in FaceShape.values)
            _Choice(
              art: FaceShapeIcon(shape: shape, selected: shape == faceShape),
              label: shape.label(s),
              spoken: '${shape.label(s)}: ${b.faceCue(shape)}',
              selected: shape == faceShape,
              onTap: () => _pick(
                FaceTrait.faceShape,
                () => _faceShape = shape,
              ),
            ),
        ],
      ),
      _ChoiceRow(
        active: _tab == FaceTrait.eyeShape,
        selected: eyeShape?.index,
        choices: [
          for (final shape in EyeShape.values)
            _Choice(
              art: EyeShapeGlyph(
                shape: shape,
                color: shape == eyeShape
                    ? GlowColors.primary
                    : GlowColors.inkSoft,
                size: const Size(52, 28),
              ),
              label: shape.label(s),
              spoken: '${shape.label(s)}: ${b.eyeCue(shape)}',
              selected: shape == eyeShape,
              onTap: () => _pick(
                FaceTrait.eyeShape,
                () => _eyeShape = shape,
              ),
            ),
        ],
      ),
      _ChoiceRow(
        active: _tab == FaceTrait.skinType,
        selected: skinType?.index,
        choices: [
          for (final type in SkinType.values)
            _Choice(
              art: SkinTypeIcon(type: type),
              label: type.label(s),
              spoken: '${type.label(s)}: ${b.skinCue(type)}',
              selected: type == skinType,
              onTap: () => _pick(
                FaceTrait.skinType,
                () => _skinType = type,
              ),
            ),
        ],
      ),
      _ChoiceRow(
        active: _tab == FaceTrait.undertone,
        selected: undertone?.index,
        fillWidth: true,
        choices: [
          for (final tone in Undertone.values)
            _Choice(
              art: UndertoneSwatch(undertone: tone),
              label: tone.label(s),
              detail: b.metal(tone),
              spoken: '${tone.phrase(s)}. ${b.metal(tone)}.',
              selected: tone == undertone,
              onTap: () => _pick(
                FaceTrait.undertone,
                () => _undertone = tone,
              ),
            ),
        ],
      ),
    ];

    // What the scan found on a tab, or "Emin değilim" where it found
    // nothing. Every tab's is laid out, so the row is as tall on each.
    Widget lastRow(FaceTrait trait) {
      final found = widget.found;
      final value = switch (trait) {
        FaceTrait.faceShape => found.faceShape?.label(s),
        FaceTrait.eyeShape => found.eyeShape?.label(s),
        FaceTrait.skinType => found.skinType?.label(s),
        FaceTrait.undertone => found.undertone?.label(s),
      };
      if (value != null) return _ScanFoundNote(b.scanFound(value));
      return TextButton(
        onPressed: () => _leaveToApp(trait),
        style: TextButton.styleFrom(
          foregroundColor: GlowColors.accentDeep,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontSize: 15.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(b.notSure, textAlign: TextAlign.center),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _TraitTabs(
            open: _tab,
            values: {
              FaceTrait.faceShape: faceShape?.label(s),
              FaceTrait.eyeShape: eyeShape?.label(s),
              FaceTrait.skinType: skinType?.label(s),
              FaceTrait.undertone: undertone?.label(s),
            },
            onOpen: (trait) => setState(() => _tab = trait),
          ),
        ),
        const SizedBox(height: 10),
        _EvenRows(index: _tab.index, children: choices),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: IndexedStack(
            index: shownCue,
            alignment: AlignmentDirectional.topStart,
            children: cues,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: IndexedStack(
              index: _tab.index,
              alignment: Alignment.center,
              children: [
                for (final trait in FaceTrait.values) lastRow(trait),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 15,
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        children: [
          const GlowBackButton(),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, textAlign: TextAlign.center, style: style),
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(width: GlowRoundButton.size),
        ],
      ),
    );
  }
}

/// The four tabs in a tinted track; a tick on each trait that is picked.
/// In one row while every word of the names fits a quarter of it, else two
/// by two.
class _TraitTabs extends StatelessWidget {
  const _TraitTabs({
    required this.open,
    required this.values,
    required this.onOpen,
  });

  final FaceTrait open;

  /// The name of what is picked for each trait; null while nothing is.
  final Map<FaceTrait, String?> values;

  final ValueChanged<FaceTrait> onOpen;

  static const _gap = 4.0;
  static const _inset = 4.0;
  static const _track = Color(0xFFEFE6E0);

  static TextStyle? labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(
            height: 1.2,
            fontWeight: FontWeight.w600,
          );

  @override
  Widget build(BuildContext context) {
    final s = GlowStrings.of(context);
    final names = {
      FaceTrait.faceShape: s.scan.faceShape,
      FaceTrait.eyeShape: s.scan.eyeShape,
      FaceTrait.skinType: s.scan.skinType,
      FaceTrait.undertone: s.scan.undertone,
    };
    final style = DefaultTextStyle.of(context).style.merge(labelStyle(context));

    Widget tab(FaceTrait trait) => _TraitTab(
          name: names[trait]!,
          icon: switch (trait) {
            FaceTrait.faceShape => GlowIconShape.faceOval,
            FaceTrait.eyeShape => GlowIconShape.eye,
            FaceTrait.skinType => GlowIconShape.droplet,
            FaceTrait.undertone => GlowIconShape.sun,
          },
          value: values[trait],
          open: trait == open,
          onTap: () => onOpen(trait),
        );

    Widget row(List<FaceTrait> traits) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, trait) in traits.indexed) ...[
                if (index > 0) const SizedBox(width: _gap),
                Expanded(child: tab(trait)),
              ],
            ],
          ),
        );

    return Semantics(
      container: true,
      label: s.faceBuilder.traits,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _track,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final quarter = (constraints.maxWidth - 3 * _gap) / 4;
              final fits = names.values.every(
                (name) =>
                    widestWord(context, name, style) <=
                    quarter - 2 * _TraitTab.padding,
              );
              if (fits) return row(FaceTrait.values);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row(FaceTrait.values.sublist(0, 2)),
                  const SizedBox(height: _gap),
                  row(FaceTrait.values.sublist(2)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TraitTab extends StatelessWidget {
  const _TraitTab({
    required this.name,
    required this.icon,
    required this.value,
    required this.open,
    required this.onTap,
  });

  final String name;
  final GlowIconShape icon;
  final String? value;
  final bool open;
  final VoidCallback onTap;

  static const padding = 4.0;

  @override
  Widget build(BuildContext context) {
    // On the track inkFaint is too pale to read well (4.4 to 1).
    final colour = open ? GlowColors.ink : GlowColors.inkSoft;
    final picked = value != null;

    return Semantics(
      button: true,
      selected: open,
      label: name,
      value: value ?? GlowStrings.of(context).faceBuilder.notPicked,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: open ? GlowColors.surface : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: open ? _shadow : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        GlowLineIcon(
                          icon,
                          size: 19,
                          strokeWidth: 1.9,
                          color: colour,
                        ),
                        if (picked)
                          Positioned(
                            top: -5,
                            right: -8,
                            child: _PickedTick(
                              ring: open
                                  ? GlowColors.surface
                                  : _TraitTabs._track,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: _TraitTabs.labelStyle(context)?.copyWith(
                        color: colour,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _shadow = [
    BoxShadow(color: Color(0x14261D1A), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x14261D1A), blurRadius: 10, offset: Offset(0, 4)),
  ];
}

/// The green tick on a tab whose trait is picked, in a ring of the colour
/// behind it.
class _PickedTick extends StatelessWidget {
  const _PickedTick({required this.ring});

  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(color: ring, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Container(
        width: 12,
        height: 12,
        decoration: const BoxDecoration(
          color: GlowColors.success,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const GlowLineIcon(
          GlowIconShape.check,
          size: 9,
          strokeWidth: 3.4,
          color: GlowColors.surface,
        ),
      ),
    );
  }
}

/// One of a trait's choices: a picture, the name and, for an undertone,
/// the metal that suits it.
class _Choice {
  const _Choice({
    required this.art,
    required this.label,
    this.detail,
    required this.spoken,
    required this.selected,
    required this.onTap,
  });

  final Widget art;
  final String label;
  final String? detail;

  /// What a screen reader says: the name and what marks it.
  final String spoken;

  final bool selected;
  final VoidCallback onTap;
}

/// A trait's choices side by side. Each is [_tileWidth] wide, or wider for
/// a word that would not fit; the row scrolls sideways under the screen's
/// edges, and brings the chosen one into view when its tab opens. With
/// [fillWidth] the choices share the row's width while their words fit.
class _ChoiceRow extends StatefulWidget {
  const _ChoiceRow({
    required this.choices,
    required this.selected,
    required this.active,
    this.fillWidth = false,
  });

  final List<_Choice> choices;

  /// Index of the chosen one.
  final int? selected;

  /// Whether the row's tab is open.
  final bool active;

  final bool fillWidth;

  @override
  State<_ChoiceRow> createState() => _ChoiceRowState();
}

class _ChoiceRowState extends State<_ChoiceRow> {
  final _scroll = ScrollController();

  static const _tileWidth = 96.0;
  static const _gap = 8.0;
  static const _side = 20.0;

  double _width = _tileWidth;

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(_ChoiceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _reveal();
    } else if (widget.active && widget.selected != oldWidget.selected) {
      _showWhole();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls the chosen one to the middle, once the row is laid out.
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selected = widget.selected;
      if (!mounted || selected == null || !_scroll.hasClients) return;
      final position = _scroll.position;
      final centre = _side + selected * (_width + _gap) + _width / 2;
      _scroll.jumpTo(
        (centre - position.viewportDimension / 2)
            .clamp(position.minScrollExtent, position.maxScrollExtent),
      );
    });
  }

  /// Scrolls just enough to show all of the chosen one, as when it was
  /// tapped half under the screen's edge.
  void _showWhole() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selected = widget.selected;
      if (!mounted || selected == null || !_scroll.hasClients) return;
      final still = MediaQuery.disableAnimationsOf(context);
      final position = _scroll.position;
      final start = selected * (_width + _gap);
      final end = start + _width + 2 * _side;
      final double target;
      if (start < position.pixels) {
        target = start;
      } else if (end > position.pixels + position.viewportDimension) {
        target = end - position.viewportDimension;
      } else {
        return;
      }
      final to = target
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      if (still) {
        _scroll.jumpTo(to);
      } else {
        _scroll.animateTo(
          to,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final choices = widget.choices;
    final base = DefaultTextStyle.of(context).style;
    final label = base.merge(_ChoiceTile.labelStyle(context));
    final detail = base.merge(_ChoiceTile.detailStyle(context));
    // The widest word of any choice, which a tile must not break.
    final widest = choices.fold(
      0.0,
      (widest, choice) => math.max(
        widest,
        math.max(
          widestWord(context, choice.label, label),
          choice.detail == null
              ? 0.0
              : widestWord(context, choice.detail!, detail),
        ),
      ),
    );
    final needed = widest.ceilToDouble() + 2 * _ChoiceTile.padding + 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final shared = (constraints.maxWidth -
                2 * _side -
                (choices.length - 1) * _gap) /
            choices.length;
        if (widget.fillWidth && needed <= shared) {
          _width = shared;
          return Padding(
            padding: const EdgeInsets.fromLTRB(_side, 2, _side, 2),
            child: _tiles(),
          );
        }
        _width = math.max(_tileWidth, needed);
        return SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(_side, 2, _side, 2),
          child: _tiles(),
        );
      },
    );
  }

  Widget _tiles() {
    return IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, choice) in widget.choices.indexed) ...[
            if (index > 0) const SizedBox(width: _gap),
            SizedBox(width: _width, child: _ChoiceTile(choice)),
          ],
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile(this.choice);

  final _Choice choice;

  static const padding = 8.0;

  static TextStyle? labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 13.5,
            height: 1.25,
          );

  static TextStyle? detailStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelMedium?.copyWith(
            fontSize: 12,
          );

  static const _selectedTint = Color(0xFFFFF8F4);
  static const _line = Color(0xFFE9DED7);

  @override
  Widget build(BuildContext context) {
    final selected = choice.selected;
    final detail = choice.detail;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: choice.spoken,
      excludeSemantics: true,
      onTap: choice.onTap,
      child: Material(
        color: selected ? _selectedTint : GlowColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: selected
              ? const BorderSide(color: GlowColors.primary, width: 2)
              : const BorderSide(color: _line),
        ),
        child: InkWell(
          onTap: choice.onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: padding,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      choice.art,
                      SizedBox(height: detail == null ? 7 : 6),
                      Text(
                        choice.label,
                        textAlign: TextAlign.center,
                        style: labelStyle(context),
                      ),
                      if (detail != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          detail,
                          textAlign: TextAlign.center,
                          style: detailStyle(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (selected)
                const Positioned(top: 7, right: 7, child: _ChosenBadge()),
            ],
          ),
        ),
      ),
    );
  }
}

/// The tick in the corner of the chosen tile.
class _ChosenBadge extends StatelessWidget {
  const _ChosenBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: const BoxDecoration(
        color: GlowColors.primary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const GlowLineIcon(
        GlowIconShape.check,
        size: 13,
        strokeWidth: 2.8,
        color: GlowColors.surface,
      ),
    );
  }
}

/// A line under the choices: the chosen one's name in bold and what marks
/// it, or a hint with no name.
class _CueText extends StatelessWidget {
  const _CueText(this.text, {this.name});

  final String text;
  final String? name;

  static TextStyle? style(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 13.5,
            height: 1.45,
          );

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    final line = Text.rich(
      TextSpan(
        children: [
          if (name != null)
            TextSpan(
              text: '$name: ',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: GlowColors.ink,
              ),
            ),
          TextSpan(text: text),
        ],
      ),
      style: style(context),
    );
    // What marks a choice is also what its tile says to a screen reader;
    // it is not read out twice.
    return name == null ? line : ExcludeSemantics(child: line);
  }
}

/// How to tell the undertone, beside a wrist with a vein of each colour.
class _VeinTip extends StatelessWidget {
  const _VeinTip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF6EEE8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const WristVeins(undertone: Undertone.neutral),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: _CueText.style(context))),
      ],
    );
  }
}

/// In place of "Emin değilim" on a trait the scan found.
class _ScanFoundNote extends StatelessWidget {
  const _ScanFoundNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: GlowColors.successText,
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: GlowColors.successTint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 6, 12, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlowLineIcon(
              GlowIconShape.check,
              size: 14,
              strokeWidth: 2.8,
              color: GlowColors.successText,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(text, textAlign: TextAlign.center, style: style),
            ),
          ],
        ),
      ),
    );
  }
}

/// [hero] over [below]: the hero takes the room [below] leaves of [room],
/// but no less than [minHeroHeight] and no more than [maxHeroHeight]. Meant
/// for a scroll view [room] high: when [below] needs more than the room
/// left over the smallest hero, as with large text on a small phone, the
/// page scrolls instead.
class _HeroAbove extends MultiChildRenderObjectWidget {
  _HeroAbove({
    required Widget hero,
    required Widget below,
    required this.room,
    required this.minHeroHeight,
    required this.maxHeroHeight,
  }) : super(children: [hero, below]);

  final double room;
  final double minHeroHeight;
  final double maxHeroHeight;

  @override
  _RenderHeroAbove createRenderObject(BuildContext context) =>
      _RenderHeroAbove(room, minHeroHeight, maxHeroHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderHeroAbove renderObject) {
    renderObject
      ..room = room
      ..minHeroHeight = minHeroHeight
      ..maxHeroHeight = maxHeroHeight;
  }
}

class _HeroAboveParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderHeroAbove extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HeroAboveParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HeroAboveParentData> {
  _RenderHeroAbove(this._room, this._minHeroHeight, this._maxHeroHeight);

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  double _minHeroHeight;
  set minHeroHeight(double value) {
    if (value == _minHeroHeight) return;
    _minHeroHeight = value;
    markNeedsLayout();
  }

  double _maxHeroHeight;
  set maxHeroHeight(double value) {
    if (value == _maxHeroHeight) return;
    _maxHeroHeight = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HeroAboveParentData) {
      child.parentData = _HeroAboveParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final hero = firstChild!;
    final below = childAfter(hero)!;
    below.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    final heroHeight = (_room - below.size.height)
        .clamp(_minHeroHeight, math.max(_minHeroHeight, _maxHeroHeight))
        .toDouble();
    hero.layout(BoxConstraints.tightFor(width: width, height: heroHeight));
    (hero.parentData! as _HeroAboveParentData).offset = Offset.zero;
    (below.parentData! as _HeroAboveParentData).offset = Offset(0, heroHeight);
    size = constraints.constrain(Size(width, heroHeight + below.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The choices of every tab, [index]'s shown, as in an IndexedStack; but
/// all are laid out as tall as the tallest, so the tiles keep their height
/// from tab to tab, also with large text, where one trait's names take
/// more lines than another's.
class _EvenRows extends MultiChildRenderObjectWidget {
  const _EvenRows({required this.index, required super.children});

  final int index;

  @override
  MultiChildRenderObjectElement createElement() => _EvenRowsElement(this);

  @override
  _RenderEvenRows createRenderObject(BuildContext context) =>
      _RenderEvenRows(index);

  @override
  void updateRenderObject(BuildContext context, _RenderEvenRows renderObject) {
    renderObject.index = index;
  }
}

/// Shows tests and tools only the row on screen, as an IndexedStack does.
class _EvenRowsElement extends MultiChildRenderObjectElement {
  _EvenRowsElement(_EvenRows super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    final index = (widget as _EvenRows).index;
    if (index < children.length) visitor(children.elementAt(index));
  }
}

class _EvenRowsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEvenRows extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EvenRowsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EvenRowsParentData> {
  _RenderEvenRows(this._index);

  int _index;
  set index(int value) {
    if (value == _index) return;
    _index = value;
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  RenderBox? get _shown {
    var child = firstChild;
    for (var i = 0; child != null && i < _index; i++) {
      child = childAfter(child);
    }
    return child;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EvenRowsParentData) {
      child.parentData = _EvenRowsParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    var tallest = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      tallest = math.max(tallest, child.size.height);
    }
    // A least height rather than a tight one, so that a row whose words
    // change asks for this layout again, and the tallest is measured anew.
    final even = BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: tallest,
    );
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(even, parentUsesSize: true);
      tallest = math.max(tallest, child.size.height);
    }
    size = constraints.constrain(Size(width, tallest));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final shown = _shown;
    if (shown != null) context.paintChild(shown, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _shown?.hitTest(result, position: position) ?? false;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    final shown = _shown;
    if (shown != null) visitor(shown);
  }
}
