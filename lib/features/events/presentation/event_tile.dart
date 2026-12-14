import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../core/widgets/gs_network_image.dart';
import 'event_format.dart';
import 'event_month_grid.dart';

/// An event in a list: date block, title, place, and how soon.
class EventTile extends StatelessWidget {
  const EventTile({super.key, required this.event, required this.now});

  final FestivalEvent event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? location = event.location?.resolve(locale);
    final EventType? type = event.type;
    final bool ongoing = event.isOngoing(now);
    final String? thumb = event.thumbUrl ?? event.imageUrl;
    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.eventItem(event.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                EventDateBlock(event: event),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (type != null)
                        Text(
                          eventTypeLabel(l10n, type).toUpperCase(),
                          style: AppTextStyles.overline.copyWith(
                            color: eventTypeColor(type),
                          ),
                        ),
                      Text(
                        event.title.resolve(locale),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        <String>[
                          formatEventDates(context, event),
                          ?location,
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        eventCountdown(l10n, event, now),
                        style: AppTextStyles.caption.copyWith(
                          color: ongoing ? AppColors.green : AppColors.maroon,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (thumb != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: AppRadius.smallBorder,
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: GSNetworkImage(url: thumb, decodeWidth: 200),
                    ),
                  ),
                ] else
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
