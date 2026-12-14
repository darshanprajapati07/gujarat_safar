import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/suggestion.dart';

/// How each kind of suggestion looks: its own icon and craft colour.
extension SuggestionKindLook on SuggestionKind {
  IconData get icon => switch (this) {
    SuggestionKind.correction => Icons.edit_note_rounded,
    SuggestionKind.place => Icons.temple_hindu_outlined,
    SuggestionKind.tradition => Icons.palette_outlined,
    SuggestionKind.artisan => Icons.back_hand_outlined,
    SuggestionKind.other => Icons.lightbulb_outline_rounded,
  };

  Color get color => switch (this) {
    SuggestionKind.correction => AppColors.blue,
    SuggestionKind.place => AppColors.terracotta,
    SuggestionKind.tradition => AppColors.maroon,
    SuggestionKind.artisan => MotifColors.peacock,
    SuggestionKind.other => MotifColors.indigo,
  };

  String label(AppLocalizations l10n) => switch (this) {
    SuggestionKind.correction => l10n.suggestCorrectionTitle,
    SuggestionKind.place => l10n.suggestKindPlace,
    SuggestionKind.tradition => l10n.suggestKindTradition,
    SuggestionKind.artisan => l10n.suggestKindArtisan,
    SuggestionKind.other => l10n.suggestKindOther,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    SuggestionKind.correction => l10n.suggestFixHeroBody,
    SuggestionKind.place => l10n.suggestKindPlaceHint,
    SuggestionKind.tradition => l10n.suggestKindTraditionHint,
    SuggestionKind.artisan => l10n.suggestKindArtisanHint,
    SuggestionKind.other => l10n.suggestKindOtherHint,
  };

  String tips(AppLocalizations l10n) => switch (this) {
    SuggestionKind.correction => l10n.suggestTipsCorrection,
    SuggestionKind.place => l10n.suggestTipsPlace,
    SuggestionKind.tradition => l10n.suggestTipsTradition,
    SuggestionKind.artisan => l10n.suggestTipsArtisan,
    SuggestionKind.other => l10n.suggestTipsOther,
  };
}

extension CorrectionIssueLabel on CorrectionIssue {
  String label(AppLocalizations l10n) => switch (this) {
    CorrectionIssue.wrongInfo => l10n.suggestIssueWrongInfo,
    CorrectionIssue.spelling => l10n.suggestIssueSpelling,
    CorrectionIssue.photo => l10n.suggestIssuePhoto,
    CorrectionIssue.missing => l10n.suggestIssueMissing,
    CorrectionIssue.changed => l10n.suggestIssueChanged,
    CorrectionIssue.other => l10n.suggestIssueOther,
  };
}

extension SuggestionBasisLabel on SuggestionBasis {
  String label(AppLocalizations l10n) => switch (this) {
    SuggestionBasis.seen => l10n.suggestBasisSeen,
    SuggestionBasis.local => l10n.suggestBasisLocal,
    SuggestionBasis.online => l10n.suggestBasisOnline,
  };
}

/// The maroon welcome card at the top of the form, with a toran.
class SuggestHero extends StatelessWidget {
  const SuggestHero({
    super.key,
    required this.title,
    required this.body,
    this.subject,
  });

  final String title;
  final String body;

  /// For a correction: the page it is about.
  final String? subject;

  @override
  Widget build(BuildContext context) {
    final String? about = subject;
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xl)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.maroon, AppColors.darkMaroon],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.maroon.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const GSToran(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppTextStyles.heritageH2.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  body,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warmWhite.withValues(alpha: 0.85),
                  ),
                ),
                if (about != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warmWhite.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.bookmark_outline_rounded,
                          size: 16,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Flexible(
                          child: Text(
                            AppLocalizations.of(context).suggestAbout(about),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.warmWhite,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                const SuggestSteps(reached: 0, onDark: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The three steps a suggestion goes through, joined by a running stitch:
/// sent, checked by the team, added to the app. [reached] steps are done.
class SuggestSteps extends StatelessWidget {
  const SuggestSteps({
    super.key,
    required this.reached,
    this.declined = false,
    this.onDark = false,
  });

  /// How many steps are done (0 to 3).
  final int reached;

  /// The team decided not to add it: the last step says so.
  final bool declined;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> labels = <String>[
      l10n.suggestStepSend,
      l10n.suggestStepCheck,
      declined ? l10n.suggestStatusDeclined : l10n.suggestStepAdded,
    ];
    final Color done = onDark ? AppColors.gold : AppColors.green;
    final Color idle = onDark
        ? AppColors.warmWhite.withValues(alpha: 0.45)
        : AppColors.border;
    final Color text = onDark ? AppColors.warmWhite : AppColors.deepBrown;

    Widget node(int i) {
      final bool isDone = i < reached;
      final bool no = declined && i == 2;
      final Color c = no ? AppColors.terracotta : (isDone ? done : idle);
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (isDone || no) ? c : Colors.transparent,
          border: Border.all(color: c, width: 1.6),
        ),
        alignment: Alignment.center,
        child: isDone || no
            ? Icon(
                no ? Icons.close_rounded : Icons.check_rounded,
                size: 16,
                color: onDark ? AppColors.darkMaroon : AppColors.warmWhite,
              )
            : Text(
                '${i + 1}',
                style: AppTextStyles.caption.copyWith(
                  color: text,
                  fontWeight: FontWeight.w700,
                ),
              ),
      );
    }

    Widget line(bool visible, bool lit) => Expanded(
      child: visible
          ? CustomPaint(
              size: const Size(double.infinity, 2),
              painter: _StitchLine(lit ? done : idle),
            )
          : const SizedBox(),
    );

    return Semantics(
      label: labels
          .asMap()
          .entries
          .map(
            (MapEntry<int, String> e) =>
                '${e.value}${e.key < reached ? ' ✓' : ''}',
          )
          .join(', '),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < 3; i++)
            Expanded(
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      line(i > 0, i < reached),
                      node(i),
                      line(i < 2, i + 1 < reached),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: declined && i == 2 ? AppColors.terracotta : text,
                      fontWeight: i < reached
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StitchLine extends CustomPainter {
  const _StitchLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final double y = size.height / 2;
    for (double x = 3; x < size.width - 3; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 4).clamp(0, size.width - 3), y),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_StitchLine old) => old.color != color;
}

/// A white card holding one numbered part of the form.
class SuggestSection extends StatelessWidget {
  const SuggestSection({
    super.key,
    required this.number,
    required this.title,
    required this.child,
    this.optional = false,
  });

  final int number;
  final String title;
  final Widget child;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.maroon,
                ),
                child: Text(
                  '$number',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.warmWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppTextStyles.heritageH3),
                ),
              ),
              if (optional) const GSKairi(size: 14),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

/// A chip that matches the rest of the app: maroon when chosen.
class SuggestChip extends StatelessWidget {
  const SuggestChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final IconData? i = icon;
    return ChoiceChip(
      avatar: i == null
          ? null
          : Icon(
              i,
              size: 16,
              color: selected ? AppColors.gold : AppColors.mutedBrown,
            ),
      label: Text(label),
      labelStyle: AppTextStyles.bodySmall.copyWith(
        color: selected ? AppColors.warmWhite : AppColors.deepBrown,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.maroon,
      backgroundColor: AppColors.cream,
      side: BorderSide(color: selected ? AppColors.maroon : AppColors.border),
      onSelected: onTap == null ? null : (_) => onTap!(),
    );
  }
}
