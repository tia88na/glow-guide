import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/glow_strings.dart';
import '../../theme/glow_colors.dart';
import '../../theme/glow_theme.dart';
import '../../theme/system_bars.dart';
import '../../widgets/glow_line_icon.dart';
import '../../widgets/glow_round_button.dart';
import '../../widgets/whole_words_text.dart';
import 'settings_list.dart';

/// "Gizlilik": what the app does with the camera, the face, the products,
/// the history and the saved looks, in seven short topics. Opened from
/// "Verilerin".
class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = GlowStrings.of(context).privacy;
    return _NoticePage(
      title: p.privacyTitle,
      lead: p.privacyLead,
      topics: [
        (GlowIconShape.camera, p.cameraTopic, p.cameraTopicText),
        (GlowIconShape.faceOval, p.faceTopic, p.faceTopicText),
        (GlowIconShape.lipstick, p.productsTopic, p.productsTopicText),
        (GlowIconShape.calendar, p.historyTopic, p.historyTopicText),
        (GlowIconShape.heart, p.savedTopic, p.savedTopicText),
        (GlowIconShape.person, p.accountTopic, p.accountTopicText),
        (GlowIconShape.eyeOff, p.trackingTopic, p.trackingTopicText),
      ],
    );
  }
}

/// "Öneriler hakkında": the tips are general information, not medical
/// advice. Opened from "Verilerin".
class TipsNoticeScreen extends StatelessWidget {
  const TipsNoticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = GlowStrings.of(context).privacy;
    return _NoticePage(
      title: p.tipsTitle,
      lead: p.tipsLead,
      topics: [
        (GlowIconShape.faceOval, p.tipsFaceTopic, p.tipsFaceTopicText),
        (GlowIconShape.droplet, p.tipsSkinTopic, p.tipsSkinTopicText),
        (GlowIconShape.info, p.tipsPackTopic, p.tipsPackTopicText),
      ],
    );
  }
}

/// A page to read: a title, a lead, and topics in a white card, each with
/// a tile, a title and a few lines.
class _NoticePage extends StatelessWidget {
  const _NoticePage({
    required this.title,
    required this.lead,
    required this.topics,
  });

  final String title;
  final String lead;
  final List<(GlowIconShape, String, String)> topics;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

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
              MediaQuery.paddingOf(context).bottom + 24,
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
                  child: WholeWordsText(title, style: text.headlineMedium),
                ),
                const SizedBox(height: 8),
                Text(lead, style: text.bodyLarge?.copyWith(fontSize: 15.5)),
                const SizedBox(height: 18),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: GlowColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: glowCardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, (icon, head, body)) in topics.indexed)
                        ...[
                        if (index > 0)
                          const Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: SettingsRow.textStart,
                            ),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: GlowColors.divider,
                            ),
                          ),
                        _Topic(icon: icon, title: head, body: body),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Topic extends StatelessWidget {
  const _Topic({required this.icon, required this.title, required this.body});

  final GlowIconShape icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 16, 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsTile.icon(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    const SizedBox(height: 3),
                    Text(body, style: text.bodyMedium?.copyWith(height: 1.5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
