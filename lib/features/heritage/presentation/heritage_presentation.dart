import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/heritage_info.dart';
import '../domain/heritage.dart';

export '../../festivals/presentation/festival_presentation.dart'
    show localDigits;

extension HerKindLabel on HerKind {
  String label(AppLocalizations l10n) => switch (this) {
    HerKind.archaeological => l10n.herKindArchaeological,
    HerKind.stepwell => l10n.herKindStepwell,
    HerKind.fort => l10n.herKindFort,
    HerKind.palace => l10n.herKindPalace,
    HerKind.temple => l10n.herKindTemple,
    HerKind.jainTemple => l10n.herKindJainTemple,
    HerKind.mosque => l10n.herKindMosque,
    HerKind.tomb => l10n.herKindTomb,
    HerKind.caves => l10n.herKindCaves,
    HerKind.lake => l10n.herKindLake,
    HerKind.museum => l10n.herKindMuseum,
    HerKind.memorial => l10n.herKindMemorial,
    HerKind.oldCity => l10n.herKindOldCity,
    HerKind.inscription => l10n.herKindInscription,
    HerKind.other => l10n.herKindOther,
  };

  /// The picture a kind is drawn with when a site names none.
  HerMotif get motif => switch (this) {
    HerKind.archaeological => HerMotif.ruins,
    HerKind.stepwell => HerMotif.stepwell,
    HerKind.fort => HerMotif.fort,
    HerKind.palace => HerMotif.palace,
    HerKind.temple || HerKind.jainTemple => HerMotif.shikhara,
    HerKind.mosque => HerMotif.minaret,
    HerKind.tomb => HerMotif.dome,
    HerKind.caves => HerMotif.caves,
    HerKind.lake => HerMotif.lake,
    HerKind.museum => HerMotif.palace,
    HerKind.memorial => HerMotif.ashram,
    HerKind.oldCity => HerMotif.gate,
    HerKind.inscription => HerMotif.ruins,
    HerKind.other => HerMotif.gate,
  };
}

extension HerEraLabel on HerEra {
  String label(AppLocalizations l10n) => switch (this) {
    HerEra.harappan => l10n.herEraHarappan,
    HerEra.ancient => l10n.herEraAncient,
    HerEra.solanki => l10n.herEraSolanki,
    HerEra.sultanate => l10n.herEraSultanate,
    HerEra.mughal => l10n.herEraMughal,
    HerEra.maratha => l10n.herEraMaratha,
    HerEra.princely => l10n.herEraPrincely,
    HerEra.modern => l10n.herEraModern,
  };

  String years(AppLocalizations l10n) => switch (this) {
    HerEra.harappan => l10n.herEraYearsHarappan,
    HerEra.ancient => l10n.herEraYearsAncient,
    HerEra.solanki => l10n.herEraYearsSolanki,
    HerEra.sultanate => l10n.herEraYearsSultanate,
    HerEra.mughal => l10n.herEraYearsMughal,
    HerEra.maratha => l10n.herEraYearsMaratha,
    HerEra.princely => l10n.herEraYearsPrincely,
    HerEra.modern => l10n.herEraYearsModern,
  };

  /// Each age's stone: Harappan baked brick, ancient basalt, Solanki
  /// sandstone gold, Sultanate yellow stone, Mughal red, Maratha teak,
  /// princely indigo, modern khadi green.
  Color get colour => switch (this) {
    HerEra.harappan => const Color(0xFFA0522D),
    HerEra.ancient => const Color(0xFF5B5F6B),
    HerEra.solanki => const Color(0xFFB8860B),
    HerEra.sultanate => const Color(0xFF8E7A2E),
    HerEra.mughal => const Color(0xFF9B2D20),
    HerEra.maratha => const Color(0xFF7A4A21),
    HerEra.princely => const Color(0xFF2E4A7D),
    HerEra.modern => const Color(0xFF2F7A57),
  };
}

extension HerStatusLabel on HerStatus {
  String label(AppLocalizations l10n) => switch (this) {
    HerStatus.unesco => l10n.herStatusUnesco,
    HerStatus.unescoTentative => l10n.herStatusUnescoTentative,
    HerStatus.national => l10n.herStatusNational,
    HerStatus.state => l10n.herStatusState,
  };
}

/// The colour a site is drawn in: its age's.
Color herInk(HerEntry e) => e.era?.colour ?? const Color(0xFF8B1E2D);

/// The picture for a site: its own, else its kind's.
HerMotif herMotif(HerEntry e) => e.info.motif ?? e.kind?.motif ?? HerMotif.gate;
