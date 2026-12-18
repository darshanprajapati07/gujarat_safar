import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/festival_info.dart';
import '../../explore/presentation/region_presentation.dart';
import '../domain/festival.dart';

/// Digits as the reader's language writes them: ૧૨ in Gujarati.
String localDigits(Object n, Locale locale) {
  final String s = '$n';
  if (locale.languageCode != 'gu') return s;
  const String gu = '૦૧૨૩૪૫૬૭૮૯';
  return s.replaceAllMapped(RegExp('[0-9]'), (Match m) => gu[int.parse(m[0]!)]);
}

extension FestKindLabel on FestKind {
  String label(AppLocalizations l10n) => switch (this) {
    FestKind.parv => l10n.festKindParv,
    FestKind.vrat => l10n.festKindVrat,
    FestKind.mela => l10n.festKindMela,
    FestKind.utsav => l10n.festKindUtsav,
  };

  IconData get icon => switch (this) {
    FestKind.parv => Icons.celebration_outlined,
    FestKind.vrat => Icons.spa_outlined,
    FestKind.mela => Icons.festival_outlined,
    FestKind.utsav => Icons.theater_comedy_outlined,
  };
}

extension GujMonthLabel on GujMonth {
  String label(AppLocalizations l10n) => switch (this) {
    GujMonth.kartak => l10n.festMonthKartak,
    GujMonth.magshar => l10n.festMonthMagshar,
    GujMonth.posh => l10n.festMonthPosh,
    GujMonth.maha => l10n.festMonthMaha,
    GujMonth.fagan => l10n.festMonthFagan,
    GujMonth.chaitra => l10n.festMonthChaitra,
    GujMonth.vaishakh => l10n.festMonthVaishakh,
    GujMonth.jeth => l10n.festMonthJeth,
    GujMonth.ashadh => l10n.festMonthAshadh,
    GujMonth.shravan => l10n.festMonthShravan,
    GujMonth.bhadarvo => l10n.festMonthBhadarvo,
    GujMonth.aso => l10n.festMonthAso,
  };
}

extension RituLabel on Ritu {
  String label(AppLocalizations l10n) => switch (this) {
    Ritu.vasant => l10n.festRituVasant,
    Ritu.grishma => l10n.festRituGrishma,
    Ritu.varsha => l10n.festRituVarsha,
    Ritu.sharad => l10n.festRituSharad,
    Ritu.hemant => l10n.festRituHemant,
    Ritu.shishir => l10n.festRituShishir,
  };

  /// Each season's colour on the year wheel: spring's mustard, summer's
  /// terracotta, the monsoon's green, autumn's moonlit indigo, early
  /// winter's mauve, late winter's sky.
  Color get colour => switch (this) {
    Ritu.vasant => const Color(0xFFE0B232),
    Ritu.grishma => const Color(0xFFD66A2C),
    Ritu.varsha => const Color(0xFF2F8A5F),
    Ritu.sharad => const Color(0xFF3B3F8C),
    Ritu.hemant => const Color(0xFF8C4F7A),
    Ritu.shishir => const Color(0xFF3F7FA8),
  };
}

extension FaithLabel on Faith {
  String label(AppLocalizations l10n) => switch (this) {
    Faith.hindu => l10n.festFaithHindu,
    Faith.jain => l10n.festFaithJain,
    Faith.muslim => l10n.festFaithMuslim,
    Faith.parsi => l10n.festFaithParsi,
    Faith.christian => l10n.festFaithChristian,
    Faith.sikh => l10n.festFaithSikh,
  };
}

extension FestCalendarLabel on FestCalendar {
  String label(AppLocalizations l10n) => switch (this) {
    FestCalendar.lunar => l10n.festCalLunar,
    FestCalendar.solar => l10n.festCalSolar,
    FestCalendar.gregorian => l10n.festCalGregorian,
    FestCalendar.hijri => l10n.festCalHijri,
    FestCalendar.parsi => l10n.festCalParsi,
  };
}

/// "આસો સુદ ૧", "Aso vad 15 (new moon)", "Kartak": the tithi in words, or
/// null without a month.
String? tithiText(FestivalInfo i, AppLocalizations l10n, Locale locale) {
  final GujMonth? m = i.month;
  if (m == null) return null;
  final StringBuffer b = StringBuffer(m.label(l10n));
  if (i.paksha case final Paksha p) {
    b.write(' ${p == Paksha.sud ? l10n.festSud : l10n.festVad}');
    if (i.tithi case final int t) {
      b.write(' ${localDigits(t, locale)}');
      if (t == 15) {
        b.write(' (${p == Paksha.sud ? l10n.festPunam : l10n.festAmas})');
      }
    }
  }
  return b.toString();
}

/// The colour a festival is drawn in: its season's, else by its motif.
Color festInk(FestEntry e) =>
    e.info.ritu?.colour ??
    switch (e.info.motif) {
      FestMotif.crescent => const Color(0xFF236B55),
      FestMotif.star => const Color(0xFF24527A),
      FestMotif.flame => const Color(0xFF8B1E2D),
      _ => const Color(0xFF8B1E2D),
    };

/// The regions it is kept in, in words.
String? regionsText(FestivalInfo i, AppLocalizations l10n) {
  if (i.allGujarat) return l10n.festAllGujarat;
  if (i.regions.isEmpty) return null;
  return i.regions.map((r) => r.label(l10n)).join(', ');
}

/// English month names for the rough guide, in the reader's language.
String gregMonthsText(List<int> months, Locale locale) {
  const List<String> en = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  const List<String> gu = <String>[
    'જાન્યુઆરી',
    'ફેબ્રુઆરી',
    'માર્ચ',
    'એપ્રિલ',
    'મે',
    'જૂન',
    'જુલાઈ',
    'ઓગસ્ટ',
    'સપ્ટેમ્બર',
    'ઓક્ટોબર',
    'નવેમ્બર',
    'ડિસેમ્બર',
  ];
  final List<String> names = locale.languageCode == 'gu' ? gu : en;
  return months.map((int m) => names[m - 1]).join(' – ');
}
