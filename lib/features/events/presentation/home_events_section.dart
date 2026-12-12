import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../application/events_providers.dart';
import 'event_format.dart';

/// "This season in Gujarat" on Home: events on now or in the next 60 days.
/// Hidden while loading, on error, and when there are none.
class HomeEventsSection extends ConsumerWidget {
  const HomeEventsSection({super.key});

  static const int horizonDays = 60;
  static const int maxShown = 8;
  static const double _cardWidth = 240;
  static const double _cardHeight = 112;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final DateTime now = ref.watch(todayProvider);
    final List<FestivalEvent> soon = (ref.watch(upcomingEventsProvider).value ??
            const <FestivalEvent>[])
        .where((FestivalEvent e) => e.daysUntilStart(now) <= horizonDays)
        .take(maxShown)
        .toList();
    if (soon.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSSectionHeader(
            title: l10n.homeEventsTitle,
            actionLabel: l10n.homeSeeAll,
            onAction: () => context.push(AppRoutes.events),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            // Taller when the phone uses larger text, so titles never clip.
            height: MediaQuery.textScalerOf(context).scale(_cardHeight),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: soon.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (BuildContext context, int i) {
                final FestivalEvent e = soon[i];
                return SizedBox(
                  width: _cardWidth,
                  child: DecoratedBox(
                    decoration: AppDecorations.card(),
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: AppRadius.cardBorder,
                        onTap: () => context.push(AppRoutes.eventItem(e.id)),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Row(
                            children: <Widget>[
                              EventDateBlock(event: e, size: 52),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      e.title.resolve(locale),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.body.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      eventCountdown(l10n, e, now),
                                      style: AppTextStyles.caption.copyWith(
                                        color: e.isOngoing(now)
                                            ? AppColors.green
                                            : AppColors.maroon,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Explore's way into the calendar; always shown.
class EventsEntryCard extends StatelessWidget {
  const EventsEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.events),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.lightMaroon,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.celebration_outlined,
                    color: AppColors.maroon,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.eventsTitle, style: AppTextStyles.title),
                      Text(
                        l10n.eventsSubtitle,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.mutedBrown),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.mutedBrown,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
