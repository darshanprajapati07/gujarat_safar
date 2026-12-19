import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/place_info.dart';
import '../../festivals/presentation/festival_presentation.dart'
    show localDigits;
import '../domain/places.dart';

export '../../festivals/presentation/festival_presentation.dart'
    show localDigits;

extension PlKindLabel on PlKind {
  String label(AppLocalizations l10n) => switch (this) {
    PlKind.beach => l10n.plKindBeach,
    PlKind.island => l10n.plKindIsland,
    PlKind.hill => l10n.plKindHill,
    PlKind.waterfall => l10n.plKindWaterfall,
    PlKind.lake => l10n.plKindLake,
    PlKind.dam => l10n.plKindDam,
    PlKind.wildlife => l10n.plKindWildlife,
    PlKind.birds => l10n.plKindBirds,
    PlKind.desert => l10n.plKindDesert,
    PlKind.pilgrim => l10n.plKindPilgrim,
    PlKind.city => l10n.plKindCity,
    PlKind.village => l10n.plKindVillage,
    PlKind.museum => l10n.plKindMuseum,
    PlKind.garden => l10n.plKindGarden,
    PlKind.landmark => l10n.plKindLandmark,
    PlKind.other => l10n.plKindOther,
  };

  /// The picture a kind is drawn with when a place names none.
  PlMotif get motif => switch (this) {
    PlKind.beach => PlMotif.sea,
    PlKind.island => PlMotif.island,
    PlKind.hill => PlMotif.hill,
    PlKind.waterfall => PlMotif.waterfall,
    PlKind.lake => PlMotif.lake,
    PlKind.dam => PlMotif.dam,
    PlKind.wildlife => PlMotif.lion,
    PlKind.birds => PlMotif.flamingo,
    PlKind.desert => PlMotif.desert,
    PlKind.pilgrim => PlMotif.temple,
    PlKind.city => PlMotif.city,
    PlKind.village => PlMotif.village,
    PlKind.museum => PlMotif.museum,
    PlKind.garden => PlMotif.garden,
    PlKind.landmark => PlMotif.landmark,
    PlKind.other => PlMotif.landmark,
  };

  /// Each kind's colour: sea blue, hill green, forest, flamingo pink,
  /// salt grey, temple saffron, city indigo, village clay.
  Color get colour => switch (this) {
    PlKind.beach || PlKind.island => const Color(0xFF1F6F8B),
    PlKind.hill => const Color(0xFF4F6B2E),
    PlKind.waterfall || PlKind.lake || PlKind.dam => const Color(0xFF2E6F73),
    PlKind.wildlife => const Color(0xFF8A5A12),
    PlKind.birds => const Color(0xFFB0476A),
    PlKind.desert => const Color(0xFF6E6A5E),
    PlKind.pilgrim => const Color(0xFFB4501C),
    PlKind.city => const Color(0xFF2E4A7D),
    PlKind.village => const Color(0xFF9B4A2A),
    PlKind.museum => const Color(0xFF6B3E7A),
    PlKind.garden => const Color(0xFF2F7A57),
    PlKind.landmark || PlKind.other => const Color(0xFF8B1E2D),
  };
}

extension PlBadgeLabel on PlBadge {
  String label(AppLocalizations l10n) => switch (this) {
    PlBadge.nationalPark => l10n.plBadgeNationalPark,
    PlBadge.sanctuary => l10n.plBadgeSanctuary,
    PlBadge.ramsar => l10n.plBadgeRamsar,
    PlBadge.blueFlag => l10n.plBadgeBlueFlag,
    PlBadge.jyotirlinga => l10n.plBadgeJyotirlinga,
    PlBadge.shaktiPeeth => l10n.plBadgeShaktiPeeth,
    PlBadge.charDham => l10n.plBadgeCharDham,
    PlBadge.conservationReserve => l10n.plBadgeConservationReserve,
  };

  /// One line on what the badge means.
  String about(AppLocalizations l10n) => switch (this) {
    PlBadge.nationalPark => l10n.plBadgeNationalParkAbout,
    PlBadge.sanctuary => l10n.plBadgeSanctuaryAbout,
    PlBadge.ramsar => l10n.plBadgeRamsarAbout,
    PlBadge.blueFlag => l10n.plBadgeBlueFlagAbout,
    PlBadge.jyotirlinga => l10n.plBadgeJyotirlingaAbout,
    PlBadge.shaktiPeeth => l10n.plBadgeShaktiPeethAbout,
    PlBadge.charDham => l10n.plBadgeCharDhamAbout,
    PlBadge.conservationReserve => l10n.plBadgeConservationReserveAbout,
  };

  IconData get icon => switch (this) {
    PlBadge.nationalPark => Icons.park_outlined,
    PlBadge.sanctuary => Icons.pets_outlined,
    PlBadge.ramsar => Icons.water_outlined,
    PlBadge.blueFlag => Icons.flag_outlined,
    PlBadge.jyotirlinga => Icons.local_fire_department_outlined,
    PlBadge.shaktiPeeth => Icons.brightness_7_outlined,
    PlBadge.charDham => Icons.temple_hindu_outlined,
    PlBadge.conservationReserve => Icons.eco_outlined,
  };
}

/// The month's short name, 1 to 12.
String monthShort(AppLocalizations l10n, int m) => <String>[
  l10n.plMonth1,
  l10n.plMonth2,
  l10n.plMonth3,
  l10n.plMonth4,
  l10n.plMonth5,
  l10n.plMonth6,
  l10n.plMonth7,
  l10n.plMonth8,
  l10n.plMonth9,
  l10n.plMonth10,
  l10n.plMonth11,
  l10n.plMonth12,
][m - 1];

/// The colour a place is drawn in: its kind's.
Color plInk(PlEntry e) => e.kind?.colour ?? const Color(0xFF8B1E2D);

/// The picture for a place: its own, else its kind's.
PlMotif plMotif(PlEntry e) => e.info.motif ?? e.kind?.motif ?? PlMotif.landmark;

/// A distance, in whole km from 10 km up, never 0.
String kmText(AppLocalizations l10n, double km, Locale locale) => l10n.herKm(
  localDigits(
    km < 10 ? (km < 0.1 ? 0.1 : km).toStringAsFixed(1) : km.round(),
    locale,
  ),
);
