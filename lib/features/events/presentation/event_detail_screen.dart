import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_cultural_divider.dart';
import '../../../core/widgets/gs_detail_loader.dart';
import '../../../core/widgets/gs_detail_scaffold.dart';
import '../../../core/widgets/gs_featured_section.dart';
import '../../../core/widgets/gs_medallion.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_references.dart';
import '../../../core/widgets/gs_text_section.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../models/localized_text.dart';
import '../application/events_providers.dart';
import 'event_format.dart';

import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import 'event_tile.dart';
import 'event_month_grid.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../../models/region.dart';
import '../../trips/presentation/add_to_trip.dart';
import '../../../models/trip.dart';
import '../../suggestions/domain/suggestion.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GSDetailLoader<FestivalEvent>(
      value: ref.watch(eventProvider(id)),
      statusOf: (FestivalEvent e) => e.status,
      onRetry: () => ref.invalidate(eventProvider(id)),
      skeletonHeight: 220,
      builder: (FestivalEvent e) => EventDetailView(event: e),
    );
  }
}

class EventDetailView extends ConsumerWidget {
  const EventDetailView({super.key, required this.event});

  final FestivalEvent event;

  static const int _heroDecodeWidth = 1080;

  /// For Maps: the content team's query, else title and place in English
  /// when known.
  String _mapQuery() {
    String pick(LocalizedText t) =>
        (t.en != null && t.en!.trim().isNotEmpty) ? t.en! : t.gu;
    final String? q = event.mapQuery?.trim();
    if (q != null && q.isNotEmpty) return q;
    return <String>[
      pick(event.title),
      if (event.location != null) pick(event.location!),
    ].join(', ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final DateTime now = ref.watch(todayProvider);
    final double heroHeight = (MediaQuery.sizeOf(context).width * 0.62).clamp(
      200.0,
      340.0,
    );
    final String title = event.title.resolve(locale);
    final String? location = event.location?.resolve(locale);
    final String? about = event.about?.resolve(locale);
    final String? alternate = event.title.alternate(locale);
    final String dates = formatEventDates(context, event);
    final EventType? type = event.type;
    final bool past = event.isPast(now);
    final String? image = event.imageUrl;
    final String? imageDescription = event.imageDescription?.resolve(locale);

    Widget hero = image == null
        ? const ColoredBox(
            color: AppColors.lightMaroon,
            child: Center(
              child: GSMedallion(icon: Icons.celebration_outlined, size: 96),
            ),
          )
        : GSNetworkImage(
            url: image,
            width: double.infinity,
            decodeWidth: _heroDecodeWidth,
          );
    if (imageDescription != null) {
      hero = Semantics(image: true, label: imageDescription, child: hero);
    }

    return GSDetailScaffold(
      suggestTarget: SuggestionTarget(
        collection: 'events',
        id: event.id,
        title: event.title.resolve(Localizations.localeOf(context)),
      ),
      hero: hero,
      heroHeight: heroHeight,
      onAddToTrip: () => showAddToTrip(
        context,
        ref,
        TripStop(
          kind: TripStopKind.event,
          id: event.id,
          title: event.title,
          location: event.location,
          mapQuery: event.mapQuery,
          image: event.imageUrl,
        ),
      ),
      shareText: buildShareText(
        context,
        title: event.title,
        subtitle: LocalizedText(gu: <String>[dates, ?location].join(' · ')),
        excerpt: event.about,
      ),
      shareSubject: title,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xl,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (type != null)
              Text(
                eventTypeLabel(l10n, type).toUpperCase(),
                style: AppTextStyles.overline.copyWith(
                  color: eventTypeColor(type),
                ),
              ),
            Semantics(
              header: true,
              child: Text(title, style: AppTextStyles.heritageDisplay),
            ),
            if (alternate != null)
              Text(
                alternate,
                style: AppTextStyles.title.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            _InfoRow(
              icon: Icons.event_outlined,
              text: event.dayCount > 1
                  ? '$dates · ${l10n.eventsDays(event.dayCount)}'
                  : dates,
            ),
            if (location != null)
              _InfoRow(icon: Icons.place_outlined, text: location),
            if (event.region case final Region region)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ActionChip(
                    avatar: const Icon(Icons.map_outlined, size: 18),
                    label: Text(region.label(l10n)),
                    onPressed: () =>
                        context.go(AppRoutes.exploreRegion(region)),
                  ),
                ),
              ),
            if (!past)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  eventCountdown(l10n, event, now),
                  style: AppTextStyles.body.copyWith(
                    color: event.isOngoing(now)
                        ? AppColors.green
                        : AppColors.maroon,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                if (!past)
                  FilledButton.icon(
                    onPressed: () => openExternal(
                      context,
                      calendarEventUri(
                        title: title,
                        firstDay: event.startDate,
                        lastDay: event.lastDay,
                        location: location,
                        details: l10n.eventsDatesNote,
                      ),
                      failedMessage: l10n.eventsOpenFailed,
                    ),
                    icon: const Icon(Icons.event_available_outlined),
                    label: Text(l10n.eventsAddToCalendar),
                  ),
                OutlinedButton.icon(
                  onPressed: () => openExternal(
                    context,
                    mapsSearchUri(_mapQuery()),
                    failedMessage: l10n.placeMapsFailed,
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.placeOpenMaps),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.eventsDatesNote,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
            if (about != null && about.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              const GSCulturalDivider(),
              const SizedBox(height: AppSpacing.xl),
              GSTextSection(title: l10n.cultureSectionAbout, body: about),
            ],
            if (event.culture.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSFeaturedSection(
                title: l10n.eventsRelated,
                items: event.culture,
              ),
            ],
            _MoreThisMonth(event: event),
            if (event.references.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSReferences(references: event.references),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: AppColors.maroon),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(color: AppColors.deepBrown),
            ),
          ),
        ],
      ),
    );
  }
}

/// Other events in the same month, so one festival leads to the next.
class _MoreThisMonth extends ConsumerWidget {
  const _MoreThisMonth({required this.event});

  final FestivalEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = ref.watch(todayProvider);
    final List<FestivalEvent> others =
        eventsInMonth(
              ref.watch(allEventsProvider).value ?? const <FestivalEvent>[],
              event.startDate,
            )
            .where((FestivalEvent e) => e.id != event.id && !e.isPast(now))
            .take(4)
            .toList();
    if (others.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GSSectionHeader(title: l10n.eventsMoreThisMonth),
          const SizedBox(height: AppSpacing.sm),
          for (final FestivalEvent e in others)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: EventTile(event: e, now: now),
            ),
        ],
      ),
    );
  }
}
