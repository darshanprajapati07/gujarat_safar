import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_loading.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../application/events_providers.dart';
import 'event_format.dart';
import 'event_tile.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';

/// The festival calendar: what's on now, then everything coming up,
/// grouped by month.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<FestivalEvent>> events = ref.watch(
      upcomingEventsProvider,
    );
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
                  GSLoading(height: 80),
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
                onPressed: () => ref.invalidate(upcomingEventsProvider),
                child: Text(l10n.homeRetry),
              ),
            ),
          ),
          data: (List<FestivalEvent> list) => GSKiteRefresh(
            semanticsLabel: l10n.commonLoading,
            onRefresh: () => ref.refresh(upcomingEventsProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                AppSpacing.xxl,
              ),
              children: <Widget>[
                Text(
                  l10n.eventsSubtitle,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxl),
                    child: GSEmptyState(
                      icon: Icons.event_outlined,
                      title: l10n.eventsEmptyTitle,
                      message: l10n.eventsEmptyBody,
                    ),
                  )
                else
                  ..._sections(context, l10n, list, now),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static List<Widget> _sections(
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

    void group(String title, List<FestivalEvent> events) {
      out
        ..add(const SizedBox(height: AppSpacing.xl))
        ..add(GSSectionHeader(title: title))
        ..add(const SizedBox(height: AppSpacing.sm));
      for (final FestivalEvent e in events) {
        out.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: EventTile(event: e, now: now),
          ),
        );
      }
    }

    if (ongoing.isNotEmpty) group(l10n.eventsNow, ongoing);
    DateTime? month;
    List<FestivalEvent> inMonth = <FestivalEvent>[];
    for (final FestivalEvent e in later) {
      final DateTime m = DateTime(e.startDate.year, e.startDate.month);
      if (month != null && m != month) {
        group(formatEventMonth(context, month), inMonth);
        inMonth = <FestivalEvent>[];
      }
      month = m;
      inMonth.add(e);
    }
    if (month != null) group(formatEventMonth(context, month), inMonth);
    return out;
  }
}
