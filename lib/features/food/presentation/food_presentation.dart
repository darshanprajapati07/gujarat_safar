import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/food_info.dart';
import '../domain/thali.dart';

extension FoodTypePresentation on FoodType {
  String label(AppLocalizations l10n) => switch (this) {
    FoodType.farsan => l10n.foodTypeFarsan,
    FoodType.bread => l10n.foodTypeBread,
    FoodType.shaak => l10n.foodTypeShaak,
    FoodType.dalRice => l10n.foodTypeDalRice,
    FoodType.mithai => l10n.foodTypeMithai,
    FoodType.side => l10n.foodTypeSide,
  };
}

extension ThaliSlotPresentation on ThaliSlot {
  /// Short enough to read on the thali itself.
  String label(AppLocalizations l10n) => switch (this) {
    ThaliSlot.bread => l10n.foodSlotBread,
    ThaliSlot.farsan => l10n.foodSlotFarsan,
    ThaliSlot.shaak => l10n.foodSlotShaak,
    ThaliSlot.dalRice => l10n.foodSlotDalRice,
    ThaliSlot.mithai => l10n.foodSlotMithai,
    ThaliSlot.side => l10n.foodSlotSide,
  };
}

extension FoodTastePresentation on FoodTaste {
  String label(AppLocalizations l10n) => switch (this) {
    FoodTaste.sweet => l10n.foodTasteSweet,
    FoodTaste.hot => l10n.foodTasteHot,
    FoodTaste.sour => l10n.foodTasteSour,
    FoodTaste.salty => l10n.foodTasteSalty,
  };
}

extension FoodMethodPresentation on FoodMethod {
  String label(AppLocalizations l10n) => switch (this) {
    FoodMethod.steamed => l10n.foodMethodSteamed,
    FoodMethod.fried => l10n.foodMethodFried,
    FoodMethod.roasted => l10n.foodMethodRoasted,
    FoodMethod.baked => l10n.foodMethodBaked,
    FoodMethod.simmered => l10n.foodMethodSimmered,
    FoodMethod.clayPot => l10n.foodMethodClayPot,
    FoodMethod.sunned => l10n.foodMethodSunned,
    FoodMethod.raw => l10n.foodMethodRaw,
  };
}

extension FoodSeasonPresentation on FoodSeason {
  String label(AppLocalizations l10n) => switch (this) {
    FoodSeason.winter => l10n.foodWinter,
    FoodSeason.summer => l10n.foodSummer,
    FoodSeason.monsoon => l10n.foodMonsoon,
  };

  String title(AppLocalizations l10n) => switch (this) {
    FoodSeason.winter => l10n.foodSeasonWinter,
    FoodSeason.summer => l10n.foodSeasonSummer,
    FoodSeason.monsoon => l10n.foodSeasonMonsoon,
  };

  IconData get icon => switch (this) {
    FoodSeason.winter => Icons.ac_unit_rounded,
    FoodSeason.summer => Icons.wb_sunny_outlined,
    FoodSeason.monsoon => Icons.umbrella_outlined,
  };
}

extension ThaliTipPresentation on ThaliTip {
  String text(AppLocalizations l10n) => switch (this) {
    ThaliTip.kadhiMilkSweet => l10n.foodTipKadhi,
    ThaliTip.dalWheatSweet => l10n.foodTipDal,
    ThaliTip.outOfSeason => l10n.foodTipSeason,
    ThaliTip.complete => l10n.foodTipComplete,
  };
}

/// The green or brown mark every food packet in India carries.
class GSDietMark extends StatelessWidget {
  const GSDietMark({super.key, required this.diet, this.size = 16});

  final FoodDiet diet;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool veg = diet == FoodDiet.veg;
    final Color colour = veg
        ? const Color(0xFF1B7A3D)
        : const Color(0xFF8A3B1C);
    return Semantics(
      label: veg ? l10n.foodVeg : l10n.foodNonVeg,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.16),
          border: Border.all(color: colour, width: size * 0.11),
        ),
        child: veg
            ? Container(
                width: size * 0.48,
                height: size * 0.48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colour,
                ),
              )
            : Icon(
                Icons.change_history_rounded,
                size: size * 0.66,
                color: colour,
              ),
      ),
    );
  }
}
