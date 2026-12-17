import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/dance_info.dart';
import '../domain/taal.dart';

extension DanceTypePresentation on DanceType {
  String label(AppLocalizations l10n) => switch (this) {
    DanceType.garba => l10n.danceTypeGarba,
    DanceType.raas => l10n.danceTypeRaas,
    DanceType.adivasi => l10n.danceTypeAdivasi,
    DanceType.work => l10n.danceTypeWork,
    DanceType.devotional => l10n.danceTypeDevotional,
    DanceType.theatre => l10n.danceTypeTheatre,
    DanceType.other => l10n.danceTypeOther,
  };
}

extension DanceFormationPresentation on DanceFormation {
  String label(AppLocalizations l10n) => switch (this) {
    DanceFormation.circle => l10n.danceFormCircle,
    DanceFormation.rows => l10n.danceFormRows,
    DanceFormation.pairs => l10n.danceFormPairs,
    DanceFormation.seated => l10n.danceFormSeated,
    DanceFormation.free => l10n.danceFormFree,
  };

  IconData get icon => switch (this) {
    DanceFormation.circle => Icons.trip_origin_rounded,
    DanceFormation.rows => Icons.density_large_rounded,
    DanceFormation.pairs => Icons.people_alt_outlined,
    DanceFormation.seated => Icons.self_improvement_rounded,
    DanceFormation.free => Icons.scatter_plot_outlined,
  };
}

extension DancedByPresentation on DancedBy {
  String label(AppLocalizations l10n) => switch (this) {
    DancedBy.women => l10n.danceByWomen,
    DancedBy.men => l10n.danceByMen,
    DancedBy.everyone => l10n.danceByEveryone,
  };
}

extension DanceHandsPresentation on DanceHands {
  String label(AppLocalizations l10n) => switch (this) {
    DanceHands.claps => l10n.danceHandsClaps,
    DanceHands.sticks => l10n.danceHandsSticks,
    DanceHands.cymbals => l10n.danceHandsCymbals,
    DanceHands.poles => l10n.danceHandsPoles,
    DanceHands.swords => l10n.danceHandsSwords,
    DanceHands.pots => l10n.danceHandsPots,
    DanceHands.scarves => l10n.danceHandsScarves,
    DanceHands.props => l10n.danceHandsProps,
    DanceHands.empty => l10n.danceHandsEmpty,
  };
}

extension DancePacePresentation on DancePace {
  String label(AppLocalizations l10n) => switch (this) {
    DancePace.slow => l10n.dancePaceSlow,
    DancePace.medium => l10n.dancePaceMedium,
    DancePace.fast => l10n.dancePaceFast,
    DancePace.rising => l10n.dancePaceRising,
  };
}

extension TaalSoundPresentation on TaalSound {
  String label(AppLocalizations l10n) => switch (this) {
    TaalSound.clap => l10n.danceHandsClaps,
    TaalSound.sticks => l10n.danceHandsSticks,
    TaalSound.cymbals => l10n.danceHandsCymbals,
  };
}
