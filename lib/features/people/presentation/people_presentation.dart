import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/people_info.dart';
import '../domain/people.dart';

extension PsRoleLabel on PsRole {
  String label(AppLocalizations l10n) => switch (this) {
    PsRole.freedom => l10n.psRoleFreedom,
    PsRole.leader => l10n.psRoleLeader,
    PsRole.saint => l10n.psRoleSaint,
    PsRole.ruler => l10n.psRoleRuler,
    PsRole.hero => l10n.psRoleHero,
    PsRole.reformer => l10n.psRoleReformer,
    PsRole.science => l10n.psRoleScience,
    PsRole.business => l10n.psRoleBusiness,
    PsRole.arts => l10n.psRoleArts,
    PsRole.music => l10n.psRoleMusic,
    PsRole.film => l10n.psRoleFilm,
    PsRole.sports => l10n.psRoleSports,
    PsRole.writer => l10n.psRoleWriter,
  };
}

/// Digits in the reader's language: Gujarati numerals in Gujarati.
String psNum(BuildContext context, int n) {
  final String s = '$n';
  if (Localizations.localeOf(context).languageCode != 'gu') return s;
  const String gu = '૦૧૨૩૪૫૬૭૮૯';
  return s.split('').map((String c) {
    final int d = c.codeUnitAt(0) - 48;
    return d >= 0 && d <= 9 ? gu[d] : c;
  }).join();
}

/// "12મી સદી" or "12th century".
String centuryLabel(BuildContext context, int century) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (Localizations.localeOf(context).languageCode == 'gu') {
    return l10n.psCentury(psNum(context, century));
  }
  final int mod100 = century % 100;
  final String suffix = mod100 >= 11 && mod100 <= 13
      ? 'th'
      : switch (century % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        };
  return l10n.psCentury('$century$suffix');
}

/// "1875–1950", "b. 1919", "d. 1210", or null.
String? lifeYears(BuildContext context, PeopleInfo info) {
  final int? b = info.born;
  final int? d = info.died;
  if (b != null && d != null) {
    return '${psNum(context, b)}–${psNum(context, d)}';
  }
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (b != null) return '${l10n.psFactBorn} ${psNum(context, b)}';
  if (d != null) return '${l10n.psFactDied} ${psNum(context, d)}';
  return null;
}

/// The first role and the years, for a card's subtitle.
String personSubtitle(BuildContext context, PsEntry e) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return <String>[
    if (e.info.roles.firstOrNull case final PsRole r) r.label(l10n),
    if (lifeYears(context, e.info) case final String y) y,
  ].join(' · ');
}
