import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/literature_info.dart';
import '../domain/literature.dart';

/// Ink colours for each age: earth for the Jain manuscripts, saffron for
/// bhakti, maroon for the reformers, indigo for the scholars, khadi green
/// for Gandhi, and cooler tones as the century turns modern.
extension LitEraPresentation on LitEra {
  String title(AppLocalizations l10n) => switch (this) {
    LitEra.pragNarsinh => l10n.litEraPragNarsinh,
    LitEra.bhakti => l10n.litEraBhakti,
    LitEra.sudharak => l10n.litEraSudharak,
    LitEra.pandit => l10n.litEraPandit,
    LitEra.gandhi => l10n.litEraGandhi,
    LitEra.anuGandhi => l10n.litEraAnuGandhi,
    LitEra.adhunik => l10n.litEraAdhunik,
    LitEra.anuAdhunik => l10n.litEraAnuAdhunik,
  };

  /// The other name literary historians use, or the age's mark.
  String also(AppLocalizations l10n) => switch (this) {
    LitEra.pragNarsinh => l10n.litEraAlsoPragNarsinh,
    LitEra.bhakti => l10n.litEraAlsoBhakti,
    LitEra.sudharak => l10n.litEraAlsoSudharak,
    LitEra.pandit => l10n.litEraAlsoPandit,
    LitEra.gandhi => l10n.litEraAlsoGandhi,
    LitEra.anuGandhi => l10n.litEraAlsoAnuGandhi,
    LitEra.adhunik => l10n.litEraAlsoAdhunik,
    LitEra.anuAdhunik => l10n.litEraAlsoAnuAdhunik,
  };

  String years(AppLocalizations l10n) => to == null
      ? l10n.litYearsSince(from)
      : l10n.litYears(from, to!);

  Color get ink => switch (this) {
    LitEra.pragNarsinh => const Color(0xFF8A5530),
    LitEra.bhakti => const Color(0xFFC8641A),
    LitEra.sudharak => const Color(0xFF8B1E2D),
    LitEra.pandit => const Color(0xFF3B3F8C),
    LitEra.gandhi => const Color(0xFF4F7336),
    LitEra.anuGandhi => const Color(0xFF1F6B68),
    LitEra.adhunik => const Color(0xFF24527A),
    LitEra.anuAdhunik => const Color(0xFF74365F),
  };
}

extension LitKindPresentation on LitKind {
  String label(AppLocalizations l10n) => switch (this) {
    LitKind.writer => l10n.litKindWriter,
    LitKind.work => l10n.litKindWork,
    LitKind.form => l10n.litKindForm,
    LitKind.era => l10n.litKindEra,
    LitKind.award => l10n.litKindAward,
    LitKind.institution => l10n.litKindInstitution,
  };

  IconData get icon => switch (this) {
    LitKind.writer => Icons.edit_note_rounded,
    LitKind.work => Icons.menu_book_rounded,
    LitKind.form => Icons.category_outlined,
    LitKind.era => Icons.timeline_rounded,
    LitKind.award => Icons.workspace_premium_outlined,
    LitKind.institution => Icons.account_balance_outlined,
  };
}

extension LitFamilyPresentation on LitFamily {
  String label(AppLocalizations l10n) => switch (this) {
    LitFamily.verse => l10n.litFamilyVerse,
    LitFamily.fiction => l10n.litFamilyFiction,
    LitFamily.stage => l10n.litFamilyStage,
    LitFamily.prose => l10n.litFamilyProse,
    LitFamily.folk => l10n.litFamilyFolk,
    LitFamily.scholarship => l10n.litFamilyScholarship,
  };

  IconData get icon => switch (this) {
    LitFamily.verse => Icons.history_edu_rounded,
    LitFamily.fiction => Icons.auto_stories_rounded,
    LitFamily.stage => Icons.theater_comedy_outlined,
    LitFamily.prose => Icons.article_outlined,
    LitFamily.folk => Icons.record_voice_over_outlined,
    LitFamily.scholarship => Icons.translate_rounded,
  };

  /// Cloth colours for book covers.
  Color get cloth => switch (this) {
    LitFamily.verse => const Color(0xFF7A1F2B),
    LitFamily.fiction => const Color(0xFF24466E),
    LitFamily.stage => const Color(0xFF1F5E4B),
    LitFamily.prose => const Color(0xFF6B4528),
    LitFamily.folk => const Color(0xFFA8551C),
    LitFamily.scholarship => const Color(0xFF3B2922),
  };
}

extension LitFormPresentation on LitForm {
  String label(AppLocalizations l10n) => switch (this) {
    LitForm.pad => l10n.litFormPad,
    LitForm.bhajan => l10n.litFormBhajan,
    LitForm.prabhatiyu => l10n.litFormPrabhatiyu,
    LitForm.garbi => l10n.litFormGarbi,
    LitForm.akhyan => l10n.litFormAkhyan,
    LitForm.ras => l10n.litFormRas,
    LitForm.phagu => l10n.litFormPhagu,
    LitForm.chhappa => l10n.litFormChhappa,
    LitForm.duho => l10n.litFormDuho,
    LitForm.khandkavya => l10n.litFormKhandkavya,
    LitForm.sonnet => l10n.litFormSonnet,
    LitForm.geet => l10n.litFormGeet,
    LitForm.ghazal => l10n.litFormGhazal,
    LitForm.kavita => l10n.litFormKavita,
    LitForm.novel => l10n.litFormNovel,
    LitForm.shortStory => l10n.litFormShortStory,
    LitForm.play => l10n.litFormPlay,
    LitForm.bhavai => l10n.litFormBhavai,
    LitForm.essay => l10n.litFormEssay,
    LitForm.humour => l10n.litFormHumour,
    LitForm.autobiography => l10n.litFormAutobiography,
    LitForm.biography => l10n.litFormBiography,
    LitForm.criticism => l10n.litFormCriticism,
    LitForm.children => l10n.litFormChildren,
    LitForm.folk => l10n.litFormFolk,
    LitForm.travel => l10n.litFormTravel,
    LitForm.dictionary => l10n.litFormDictionary,
    LitForm.grammar => l10n.litFormGrammar,
    LitForm.journalism => l10n.litFormJournalism,
    LitForm.translation => l10n.litFormTranslation,
  };
}

/// "1833–1886", "born 1947", "died 1481", or null.
String? lifeSpan(LitEntry e, AppLocalizations l10n) {
  final int? b = e.info.born;
  final int? d = e.info.died;
  if (b != null && d != null) return l10n.litLifeSpan(b, d);
  if (b != null) return l10n.litLifeBorn(b);
  if (d != null) return l10n.litLifeDied(d);
  return null;
}

/// The ink an entry is drawn in: its age's, else a deep brown.
Color inkOf(LitEntry e) => e.era?.ink ?? const Color(0xFF3B2922);
