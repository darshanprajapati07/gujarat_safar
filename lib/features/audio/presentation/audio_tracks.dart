import 'package:flutter/widgets.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/story_item.dart';
import '../domain/audio_track.dart';

/// Read aloud speaks one language at a time: English only when the page
/// has English text, else Gujarati.
bool _useEnglish(Locale locale, LocalizedText title) =>
    locale.languageCode == 'en' && (title.en?.trim().isNotEmpty ?? false);

String? _pick(LocalizedText? t, bool english) {
  final String? v = english ? t?.en : t?.gu;
  return (v == null || v.trim().isEmpty) ? null : v.trim();
}

/// What a page offers to listen to: its recorded narration when there is
/// one, else its text read aloud. Null when there is nothing to say.
AudioTrack? cultureTrack(BuildContext context, CultureItem item) {
  final String route = AppRoutes.cultureItem(item.id);
  final Locale locale = Localizations.localeOf(context);
  final String key = 'culture:${item.id}';
  if (item.audioUrl != null) {
    return AudioTrack.narration(
      key: key,
      title: item.title.resolve(locale),
      route: route,
      url: item.audioUrl!,
      narrator: item.narrator?.resolve(locale),
    );
  }
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool en = _useEnglish(locale, item.title);
  // Section names are read in the page's language; skip them when reading
  // English on a Gujarati screen (and the other way round).
  final bool headings = en == (locale.languageCode == 'en');
  final List<String> parts = <String>[
    _pick(item.title, en)!,
    for (final (String heading, LocalizedText? body)
        in <(String, LocalizedText?)>[
          (l10n.cultureSectionAbout, item.about),
          (l10n.cultureSectionHistory, item.history),
          (
            item.isPlace
                ? l10n.placeSectionHighlights
                : l10n.cultureSectionHowMade,
            item.howItsMade,
          ),
          (l10n.cultureSectionSignificance, item.significance),
        ])
      if (_pick(body, en) != null) ...<String>[
        if (headings) heading,
        _pick(body, en)!,
      ],
  ];
  if (parts.length < 2) return null;
  return AudioTrack.readAloud(
    key: key,
    title: item.title.resolve(locale),
    route: route,
    text: parts.join('.\n'),
    languageTag: en ? 'en-IN' : 'gu-IN',
  );
}

AudioTrack? storyTrack(BuildContext context, StoryItem item) {
  final String route = AppRoutes.storyItem(item.id);
  final Locale locale = Localizations.localeOf(context);
  final String key = 'story:${item.id}';
  if (item.audioUrl != null) {
    return AudioTrack.narration(
      key: key,
      title: item.title.resolve(locale),
      route: route,
      url: item.audioUrl!,
      narrator: item.narrator?.resolve(locale),
    );
  }
  final bool en = _useEnglish(locale, item.title);
  final List<String> parts = <String>[
    _pick(item.title, en)!,
    ?_pick(item.summary, en),
    for (final LocalizedText p in item.body) ?_pick(p, en),
  ];
  if (parts.length < 2) return null;
  return AudioTrack.readAloud(
    key: key,
    title: item.title.resolve(locale),
    route: route,
    text: parts.join('.\n'),
    languageTag: en ? 'en-IN' : 'gu-IN',
  );
}
