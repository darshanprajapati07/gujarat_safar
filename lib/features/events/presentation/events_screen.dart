import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_loading.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/events_providers.dart';
import 'event_format.dart';
import 'event_month_grid.dart';
import 'event_tile.dart';

enum _View { list, month }

/// The festival calendar: a summary of this month, then the events as a
/// list grouped by month or as a month page, filtered by type and region.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  _View _view = _View.list;
  EventType? _type;
  Region? _region;
  DateTime? _month;
  DateTime? _day;

  List<FestivalEvent> _filtered(List<FestivalEvent> all) => all
      .where(
        (FestivalEvent e) =>
            (_type == null || e.type == _type) &&
            (_region == null || e.region == _region),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<FestivalEvent>> events = ref.watch(allEventsProvider);
    final DateTime now = ref.watch(todayProvider);

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.eventsTitle)),
        body: events.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: Semantics(
              container: true,
              label: l10n.commonLoading,
              child: const Column(
                children: <Widget>[
                  GSLoading(height: 140),
                  SizedBox(height: AppSpacing.sm),
                  GSLoading(height: 80),
                  SizedBox(height: AppSpacing.sm),
                  GSLoading(height: 80),
                ],
              ),
            ),
          ),
          error: (Object e, StackTrace st) => Center(
            child: GSEmptyState(
              icon: Icons.cloud_off_outlined,
              title: l10n.homeLoadError,
              action: OutlinedButton(
                onPressed: () => ref.invalidate(allEventsProvider),
                child: Text(l10n.homeRetry),
              ),
            ),
          ),
          data: (List<FestivalEvent> all) => _body(context, l10n, all, now),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    List<FestivalEvent> all,
    DateTime now,
  ) {
    final List<FestivalEvent> upcoming = all
        .where((FestivalEvent e) => !e.isPast(now))
        .toList();
    final List<FestivalEvent> shown = _filtered(
      _view == _View.month ? all : upcoming,
    );
    final Set<EventType> types = <EventType>{
      for (final FestivalEvent e in upcoming) ?e.type,
    };
    final List<Region> regions = <Region>[
      for (final Region r in Region.values)
        if (upcoming.any((FestivalEvent e) => e.region == r)) r,
    ];

    return GSKiteRefresh(
      semanticsLabel: l10n.commonLoading,
      onRefresh: () => ref.refresh(allEventsProvider.future),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          _SummaryCard(all: all, now: now),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<_View>(
            segments: <ButtonSegment<_View>>[
              ButtonSegment<_View>(
                value: _View.list,
                icon: const Icon(Icons.view_agenda_outlined),
                label: Text(l10n.eventsViewList),
              ),
              ButtonSegment<_View>(
                value: _View.month,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(l10n.eventsViewMonth),
              ),
            ],
            selected: <_View>{_view},
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: AppColors.maroon,
              selectedForegroundColor: AppColors.warmWhite,
              foregroundColor: AppColors.maroon,
            ),
            onSelectionChanged: (Set<_View> v) =>
                setState(() => _view = v.first),
          ),
          if (types.length > 1 || regions.length > 1) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _Filters(
              types: types,
              regions: regions,
              type: _type,
              region: _region,
              onType: (EventType? t) => setState(() => _type = t),
              onRegion: (Region? r) => setState(() => _region = r),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (_view == _View.month)
            ..._monthView(context, l10n, shown, now)
          else if (upcoming.isEmpty)
            const _EmptyCalendar()
          else if (shown.isEmpty)
            _NoMatch(
              onClear: () => setState(() {
                _type = null;
                _region = null;
              }),
            )
          else
            ..._listView(context, l10n, shown, now),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.verified_outlined,
                size: 16,
                color: AppColors.mutedBrown,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.eventsDatesNote,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _listView(
    BuildContext context,
    AppLocalizations l10n,
    List<FestivalEvent> list,
    DateTime now,
  ) {
    final List<FestivalEvent> ongoing = list
        .where((FestivalEvent e) => e.isOngoing(now))
        .toList();
    final List<FestivalEvent> later = list
        .where((FestivalEvent e) => !e.isOngoing(now))
        .toList();
    final List<Widget> out = <Widget>[];

    if (ongoing.isNotEmpty) {
      out
        ..add(GSSectionHeader(title: l10n.eventsNow))
        ..add(const SizedBox(height: AppSpacing.sm));
      for (final FestivalEvent e in ongoing) {
        out.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _NowCard(event: e, now: now),
          ),
        );
      }
    }
    DateTime? month;
    for (final FestivalEvent e in later) {
      final DateTime m = DateTime(e.startDate.year, e.startDate.month);
      if (m != month) {
        month = m;
        out
          ..add(SizedBox(height: out.isEmpty ? 0 : AppSpacing.md))
          ..add(GSSectionHeader(title: formatEventMonth(context, m)))
          ..add(const SizedBox(height: AppSpacing.sm));
      }
      out.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: EventTile(event: e, now: now),
        ),
      );
    }
    return out;
  }

  List<Widget> _monthView(
    BuildContext context,
    AppLocalizations l10n,
    List<FestivalEvent> events,
    DateTime now,
  ) {
    final DateTime thisMonth = DateTime(now.year, now.month);
    final DateTime month = _month ?? thisMonth;
    // From this month to 12 months on, or to the last event if later.
    final DateTime lastEvent = events.isEmpty
        ? thisMonth
        : DateTime(events.last.lastDay.year, events.last.lastDay.month);
    final DateTime maxMonth =
        DateTime(now.year, now.month + 12).isAfter(lastEvent)
        ? DateTime(now.year, now.month + 12)
        : lastEvent;
    final DateTime minMonth = DateTime(now.year, now.month - 12);
    final bool canBack = month.isAfter(minMonth);
    final bool canNext = month.isBefore(maxMonth);
    final List<FestivalEvent> inMonth = eventsInMonth(events, month);
    final DateTime? day =
        _day != null && _day!.year == month.year && _day!.month == month.month
        ? _day
        : null;
    final List<FestivalEvent> listed = day == null
        ? inMonth
        : eventsOnDay(events, day);

    void go(int delta) => setState(() {
      _month = DateTime(month.year, month.month + delta);
      _day = null;
    });

    return <Widget>[
      Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.md,
        ),
        decoration: AppDecorations.card(),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  tooltip: l10n.eventsPrevMonth,
                  onPressed: canBack ? () => go(-1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      formatEventMonth(context, month),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.heritageH3,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.eventsNextMonth,
                  onPressed: canNext ? () => go(1) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            if (month != thisMonth)
              TextButton(
                onPressed: () => setState(() {
                  _month = thisMonth;
                  _day = null;
                }),
                child: Text(l10n.eventsBackToToday),
              ),
            const SizedBox(height: AppSpacing.xs),
            EventMonthGrid(
              month: month,
              events: events,
              today: now,
              selected: day,
              onSelect: (DateTime d) =>
                  setState(() => _day = d == _day ? null : d),
            ),
            const SizedBox(height: AppSpacing.sm),
            const EventTypeLegend(),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      GSSectionHeader(
        title: day == null
            ? l10n.eventsInMonth(formatEventMonth(context, month))
            : formatEventDay(context, day),
      ),
      const SizedBox(height: AppSpacing.sm),
      if (listed.isEmpty)
        Text(
          day == null ? l10n.eventsNoneInMonth : l10n.eventsNoneOnDay,
          style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
        )
      else
        for (final FestivalEvent e in listed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: EventTile(event: e, now: now),
          ),
    ];
  }
}

/// The top card: this month at a glance and the next thing coming up.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.all, required this.now});

  final List<FestivalEvent> all;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final int thisMonth = eventsInMonth(
      all.where((FestivalEvent e) => !e.isPast(now)).toList(),
      now,
    ).length;
    final FestivalEvent? ongoing = all
        .where((FestivalEvent e) => e.isOngoing(now))
        .firstOrNull;
    final FestivalEvent? next = all
        .where((FestivalEvent e) => e.daysUntilStart(now) > 0)
        .firstOrNull;
    final FestivalEvent? lead = ongoing ?? next;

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
                Text(
                  '${l10n.eventsToday} · ${formatEventDay(context, now)}'
                      .toUpperCase(),
                  style: AppTextStyles.overline.copyWith(color: AppColors.gold),
                ),
                const SizedBox(height: 2),
                Text(
                  thisMonth == 0
                      ? l10n.eventsSubtitle
                      : l10n.eventsThisMonth(thisMonth),
                  style: AppTextStyles.heritageH2.copyWith(
                    color: AppColors.warmWhite,
                    height: 1.25,
                  ),
                ),
                if (lead != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Material(
                    color: AppColors.warmWhite.withValues(alpha: 0.12),
                    borderRadius: AppRadius.cardBorder,
                    child: InkWell(
                      borderRadius: AppRadius.cardBorder,
                      onTap: () => context.push(AppRoutes.eventItem(lead.id)),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          children: <Widget>[
                            EventDateBlock(event: lead, size: 48),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    ongoing != null
                                        ? l10n.eventsNow
                                        : l10n.eventsNextUp,
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.gold,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    lead.title.resolve(locale),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.title.copyWith(
                                      color: AppColors.warmWhite,
                                    ),
                                  ),
                                  Text(
                                    eventCountdown(l10n, lead, now),
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.lightGold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.lightGold,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Type and region chips; only the ones that have events are offered.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.types,
    required this.regions,
    required this.type,
    required this.region,
    required this.onType,
    required this.onRegion,
  });

  final Set<EventType> types;
  final List<Region> regions;
  final EventType? type;
  final Region? region;
  final ValueChanged<EventType?> onType;
  final ValueChanged<Region?> onRegion;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget chip(String label, bool on, VoidCallback tap, {Color? dot}) =>
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
          child: FilterChip(
            avatar: dot == null
                ? null
                : CircleAvatar(
                    radius: 5,
                    backgroundColor: on ? AppColors.gold : dot,
                  ),
            label: Text(label),
            labelStyle: AppTextStyles.body.copyWith(
              color: on ? AppColors.warmWhite : AppColors.deepBrown,
              fontWeight: on ? FontWeight.w700 : FontWeight.w500,
            ),
            selected: on,
            showCheckmark: false,
            selectedColor: AppColors.maroon,
            backgroundColor: AppColors.warmWhite,
            side: BorderSide(color: on ? AppColors.maroon : AppColors.border),
            onSelected: (_) => tap(),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (types.length > 1)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                chip(l10n.eventsFilterAll, type == null, () => onType(null)),
                for (final EventType t in EventType.values)
                  if (types.contains(t))
                    chip(
                      eventTypeLabel(l10n, t),
                      type == t,
                      () => onType(type == t ? null : t),
                      dot: eventTypeColor(t),
                    ),
              ],
            ),
          ),
        if (regions.length > 1)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                chip(
                  l10n.eventsAllRegions,
                  region == null,
                  () => onRegion(null),
                ),
                for (final Region r in regions)
                  chip(
                    r.label(l10n),
                    region == r,
                    () => onRegion(region == r ? null : r),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// An event on right now: a photo card.
class _NowCard extends StatelessWidget {
  const _NowCard({required this.event, required this.now});

  final FestivalEvent event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? image = event.imageUrl ?? event.thumbUrl;
    final String? location = event.location?.resolve(locale);
    return ClipRRect(
      borderRadius: AppRadius.cardBorder,
      child: Material(
        color: AppColors.darkMaroon,
        child: InkWell(
          onTap: () => context.push(AppRoutes.eventItem(event.id)),
          child: SizedBox(
            height: 170,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (image != null)
                  GSNetworkImage(url: image, decodeWidth: 900)
                else
                  const Align(
                    alignment: Alignment(0.85, -0.2),
                    child: Icon(
                      Icons.celebration_outlined,
                      size: 96,
                      color: Color(0x33FFD27A),
                    ),
                  ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Color(0x10000000), Color(0xDD1E120E)],
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 3,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.green,
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Text(
                      eventCountdown(l10n, event, now),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.warmWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        event.title.resolve(locale),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.heritageH3.copyWith(
                          color: AppColors.warmWhite,
                        ),
                      ),
                      Text(
                        <String>[
                          formatEventDates(context, event),
                          ?location,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.lightGold,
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
    );
  }
}

/// Nothing published yet: say why, and how to help.
class _EmptyCalendar extends StatelessWidget {
  const _EmptyCalendar();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(color: AppColors.lightGold),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.celebration_outlined,
            size: 44,
            color: AppColors.terracotta,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.eventsEmptyTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.heritageH3,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.eventsEmptyBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.suggest),
            icon: const Icon(Icons.add_comment_outlined, size: 18),
            label: Text(l10n.eventsSuggest),
          ),
        ],
      ),
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.eventsNoMatch,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
        ),
        TextButton(onPressed: onClear, child: Text(l10n.eventsClearFilters)),
      ],
    );
  }
}
