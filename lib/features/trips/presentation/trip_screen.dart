import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/share_content.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../models/trip.dart';
import '../../events/application/events_providers.dart';
import '../../events/presentation/event_tile.dart';
import '../application/trips_controller.dart';
import '../application/stop_facts_provider.dart';
import '../application/trip_kit_controller.dart';
import 'trip_ai_ui.dart';
import 'trip_extras.dart';
import 'trip_helpers.dart';
import 'trip_memory.dart';
import 'trip_place_picker.dart';
import 'trip_qr.dart';

/// One trip, day by day: reorder and move stops, open each day's route in
/// Maps, see festivals that fall in the trip's dates, keep notes.
class TripScreen extends ConsumerStatefulWidget {
  const TripScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<TripScreen> createState() => _TripScreenState();
}

enum _TripAction {
  rename,
  date,
  clearDate,
  aiRearrange,
  aiNotes,
  qr,
  offline,
  delete,
}

class _TripScreenState extends ConsumerState<TripScreen> {
  late final TextEditingController _notes;

  /// Kept from the start: [dispose] may still need it to save notes, and
  /// providers can't be read once the page is closing.
  late final TripsController _trips;
  Timer? _saveNotes;

  @override
  void initState() {
    super.initState();
    _trips = ref.read(tripsProvider.notifier);
    _notes = TextEditingController(
      text: ref.read(tripProvider(widget.tripId))?.notes ?? '',
    );
  }

  @override
  void dispose() {
    // Keep what was typed even if the user leaves straight away.
    if (_saveNotes?.isActive ?? false) {
      _saveNotes!.cancel();
      _trips.setNotes(widget.tripId, _notes.text);
    }
    _notes.dispose();
    super.dispose();
  }

  void _onNotesChanged(String v) {
    _saveNotes?.cancel();
    _saveNotes = Timer(
      const Duration(milliseconds: 600),
      () => _trips.setNotes(widget.tripId, v),
    );
  }

  Future<void> _pickDate(Trip trip) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: trip.startDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 3, 12, 31),
    );
    if (picked != null) await _trips.setStartDate(trip.id, picked);
  }

  Future<void> _onAction(_TripAction a, Trip trip) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    switch (a) {
      case _TripAction.rename:
        final String? name = await askTripName(context, initial: trip.title);
        if (name != null) await _trips.rename(trip.id, name);
      case _TripAction.date:
        await _pickDate(trip);
      case _TripAction.clearDate:
        await _trips.setStartDate(trip.id, null);
      case _TripAction.aiRearrange:
        await rearrangeTripWithAi(context, ref, trip);
      case _TripAction.aiNotes:
        await writeDayNotesWithAi(context, ref, trip);
      case _TripAction.qr:
        await showTripQr(context, trip);
      case _TripAction.offline:
        await saveTripOffline(context, ref, trip);
      case _TripAction.delete:
        final bool yes = await _confirm(
          l10n.tripDeleteConfirm(trip.title),
          l10n.tripDelete,
        );
        if (!yes || !mounted) return;
        _saveNotes?.cancel();
        final TripKitsController kits = ref.read(tripKitsProvider.notifier);
        final TripBookingsController bookings = ref.read(
          tripBookingsProvider.notifier,
        );
        context.pop();
        await _trips.delete(trip.id);
        await kits.forget(trip.id);
        await bookings.forget(trip.id);
    }
  }

  Future<bool> _confirm(String message, String action) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  Future<void> _removeDay(Trip trip, int day) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (trip.days[day].isNotEmpty &&
        !await _confirm(l10n.tripRemoveDayConfirm, l10n.tripRemove)) {
      return;
    }
    await _trips.removeDay(trip.id, day);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Trip? trip = ref.watch(tripProvider(widget.tripId));

    if (trip == null) {
      return GSTextileBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(),
          body: Center(
            child: GSEmptyState(
              icon: Icons.luggage_outlined,
              title: l10n.tripNotFound,
            ),
          ),
        ),
      );
    }

    final DateTime now = ref.watch(todayProvider);
    final DateTime? first = trip.startDate;
    final DateTime? last = trip.lastDate;
    final List<FestivalEvent> during = first == null || last == null
        ? const <FestivalEvent>[]
        : (ref.watch(upcomingEventsProvider).value ?? const <FestivalEvent>[])
              .where(
                (FestivalEvent e) =>
                    !e.startDate.isAfter(last) && !e.lastDay.isBefore(first),
              )
              .toList();

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          actions: <Widget>[
            Builder(
              builder: (BuildContext anchor) => IconButton(
                tooltip: l10n.share,
                icon: const Icon(Icons.share_outlined),
                onPressed: () => shareContent(
                  anchor,
                  text: tripShareText(context, trip),
                  subject: trip.title,
                ),
              ),
            ),
            PopupMenuButton<_TripAction>(
              tooltip: l10n.tripMore,
              onSelected: (_TripAction a) => _onAction(a, trip),
              itemBuilder: (BuildContext context) =>
                  <PopupMenuEntry<_TripAction>>[
                    PopupMenuItem<_TripAction>(
                      value: _TripAction.rename,
                      child: Text(l10n.tripRename),
                    ),
                    PopupMenuItem<_TripAction>(
                      value: _TripAction.date,
                      child: Text(
                        trip.startDate == null
                            ? l10n.tripSetDate
                            : l10n.tripChangeDate,
                      ),
                    ),
                    if (trip.startDate != null)
                      PopupMenuItem<_TripAction>(
                        value: _TripAction.clearDate,
                        child: Text(l10n.tripClearDate),
                      ),
                    if (trip.stopCount > 0) ...<PopupMenuEntry<_TripAction>>[
                      PopupMenuItem<_TripAction>(
                        value: _TripAction.aiRearrange,
                        child: _AiMenuText(l10n.aiRearrangeMenu),
                      ),
                      PopupMenuItem<_TripAction>(
                        value: _TripAction.aiNotes,
                        child: _AiMenuText(l10n.aiNotesMenu),
                      ),
                      PopupMenuItem<_TripAction>(
                        value: _TripAction.qr,
                        child: Text(l10n.qrShowMenu),
                      ),
                      PopupMenuItem<_TripAction>(
                        value: _TripAction.offline,
                        child: Text(l10n.offlineTripMenu),
                      ),
                    ],
                    PopupMenuItem<_TripAction>(
                      value: _TripAction.delete,
                      child: Text(
                        l10n.tripDelete,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.xs,
            AppSpacing.screenHorizontal,
            AppSpacing.x4l,
          ),
          children: <Widget>[
            _TripHero(
              trip: trip,
              today: now,
              onPickDate: () => _pickDate(trip),
            ),
            if (tripPhase(trip, now).$1 == TripPhase.finished &&
                trip.stopCount > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              TripMemoryCard(trip: trip),
            ] else if (trip.stopCount > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              TripChecksCard(trip: trip, during: during),
            ],
            const SizedBox(height: AppSpacing.md),
            TripToolkitRow(trip: trip),
            for (int d = 0; d < trip.days.length; d++) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              _DaySection(
                trip: trip,
                day: d,
                isToday: tripPhase(trip, now) == (TripPhase.ongoing, d),
                onRemoveDay: trip.days.length > 1
                    ? () => _removeDay(trip, d)
                    : null,
              ),
            ],
            if (trip.days.length < Trip.maxDays) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  // A new day opens straight onto the place picker.
                  onPressed: () async {
                    final int newDay = trip.days.length;
                    await _trips.addDay(trip.id);
                    if (!context.mounted) return;
                    final Trip? now = ref.read(tripProvider(trip.id));
                    if (now == null || now.days.length <= newDay) return;
                    await showTripPlacePicker(
                      context,
                      tripId: trip.id,
                      day: newDay,
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.tripAddDay),
                ),
              ),
            ],
            if (trip.stopCount > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.tripRouteNote,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
            if (during.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxl),
              GSSectionHeader(title: l10n.tripDuring),
              const SizedBox(height: AppSpacing.sm),
              for (final FestivalEvent e in during) ...<Widget>[
                EventTile(event: e, now: now),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
            const SizedBox(height: AppSpacing.xxl),
            GSSectionHeader(title: l10n.tripNotes),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _notes,
              onChanged: _onNotesChanged,
              minLines: 3,
              maxLines: 8,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.tripNotesHint,
                filled: true,
                fillColor: AppColors.warmWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cover photo from the first stop with a photo, the trip's name, dates,
/// a countdown, and how many days and stops.
class _TripHero extends StatelessWidget {
  const _TripHero({
    required this.trip,
    required this.today,
    required this.onPickDate,
  });

  final Trip trip;
  final DateTime today;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? cover = trip.coverImage;
    final String? phase = tripPhaseLabel(l10n, trip, today);
    final (TripPhase kind, _) = tripPhase(trip, today);
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xl)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 190,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (cover != null)
                  GSNetworkImage(url: cover, decodeWidth: 900)
                else
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[AppColors.terracotta, AppColors.maroon],
                      ),
                    ),
                    child: Align(
                      alignment: Alignment(0.8, -0.4),
                      child: Icon(
                        Icons.luggage_outlined,
                        size: 72,
                        color: Color(0x33FFFFFF),
                      ),
                    ),
                  ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Color(0x00000000), Color(0xCC1E120E)],
                      stops: <double>[0.35, 1],
                    ),
                  ),
                ),
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: GSToran(height: 24),
                ),
                if (phase != null)
                  Positioned(
                    top: 34,
                    left: AppSpacing.md,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kind == TripPhase.finished
                            ? AppColors.green
                            : AppColors.gold,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            kind == TripPhase.finished
                                ? Icons.check_circle_outline_rounded
                                : Icons.schedule_rounded,
                            size: 15,
                            color: kind == TripPhase.finished
                                ? AppColors.warmWhite
                                : AppColors.deepBrown,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            phase,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: kind == TripPhase.finished
                                  ? AppColors.warmWhite
                                  : AppColors.deepBrown,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Semantics(
                    header: true,
                    child: Text(
                      trip.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heritageH1.copyWith(
                        color: AppColors.warmWhite,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: AppColors.warmWhite,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: 4,
                    children: <Widget>[
                      _HeroStat(
                        icon: Icons.event_outlined,
                        text: formatTripDates(context, trip),
                      ),
                      _HeroStat(
                        icon: Icons.wb_sunny_outlined,
                        text: l10n.tripDays(trip.days.length),
                      ),
                      _HeroStat(
                        icon: Icons.place_outlined,
                        text: l10n.tripStops(trip.stopCount),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: trip.startDate == null
                      ? l10n.tripSetDate
                      : l10n.tripChangeDate,
                  icon: const Icon(
                    Icons.edit_calendar_outlined,
                    color: AppColors.maroon,
                  ),
                  onPressed: onPickDate,
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 6),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Icon(icon, size: 16, color: AppColors.terracotta),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          maxLines: 2,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.deepBrown,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

class _AiMenuText extends StatelessWidget {
  const _AiMenuText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      const Icon(Icons.auto_awesome, size: 18, color: AppColors.terracotta),
      const SizedBox(width: AppSpacing.sm),
      Flexible(child: Text(text)),
    ],
  );
}

enum _StopAction { seen, maps, up, down, remove }

class _DaySection extends ConsumerWidget {
  const _DaySection({
    required this.trip,
    required this.day,
    required this.onRemoveDay,
    this.isToday = false,
  });

  final Trip trip;
  final int day;
  final bool isToday;
  final VoidCallback? onRemoveDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TripsController trips = ref.read(tripsProvider.notifier);
    final List<TripStop> stops = trip.days[day];
    final DateTime? date = trip.dateOfDay(day);
    final String? km = dayKmText(
      l10n,
      stops,
      ref.watch(stopFactsProvider).value,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? AppColors.gold : AppColors.maroon,
                border: Border.all(color: AppColors.gold, width: 2),
              ),
              child: Text(
                '${day + 1}',
                style: AppTextStyles.title.copyWith(
                  color: isToday ? AppColors.deepBrown : AppColors.warmWhite,
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            l10n.tripDay(day + 1),
                            style: AppTextStyles.heritageH3.copyWith(
                              color: AppColors.maroon,
                            ),
                          ),
                        ),
                        if (isToday) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: AppRadius.pillBorder,
                            ),
                            child: Text(
                              l10n.tripToday,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.deepBrown,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (date != null || km != null)
                      Text(
                        <String>[
                          if (date != null) formatTripDay(context, date),
                          ?km,
                        ].join(' · '),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (stops.isNotEmpty)
              TextButton.icon(
                onPressed: () => openDayRoute(context, stops),
                icon: const Icon(Icons.directions_outlined, size: 20),
                label: Text(l10n.tripRoute),
              ),
            if (onRemoveDay != null)
              IconButton(
                tooltip: l10n.tripRemoveDay,
                icon: const Icon(Icons.delete_outline_rounded),
                color: AppColors.mutedBrown,
                onPressed: onRemoveDay,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        AiDayNote(trip: trip, day: day),
        if (stops.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppDecorations.card(),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.tripDayEmpty,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () =>
                      showTripPlacePicker(context, tripId: trip.id, day: day),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.maroon,
                    foregroundColor: AppColors.warmWhite,
                  ),
                  icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                  label: Text(l10n.tripAddPlaces),
                ),
              ],
            ),
          )
        else
          DecoratedBox(
            decoration: isToday
                ? AppDecorations.card().copyWith(
                    border: Border.all(color: AppColors.gold, width: 2),
                  )
                : AppDecorations.card(),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: stops.length,
              // [to] already accounts for the stop being taken out.
              onReorderItem: (int from, int to) => trips.moveStop(
                trip.id,
                fromDay: day,
                fromIndex: from,
                toDay: day,
                toIndex: to,
              ),
              itemBuilder: (BuildContext context, int i) => _StopTile(
                key: ValueKey<String>(stops[i].key),
                trip: trip,
                day: day,
                index: i,
              ),
            ),
          ),
        if (stops.isNotEmpty)
          Wrap(
            children: <Widget>[
              TextButton.icon(
                onPressed: () =>
                    showTripPlacePicker(context, tripId: trip.id, day: day),
                icon: const Icon(Icons.add_location_alt_outlined, size: 20),
                label: Text(l10n.tripAddPlacesTo(day + 1)),
              ),
              if (stops.length <= 4)
                TextButton.icon(
                  onPressed: () => fillDayWithAi(context, ref, trip, day),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.terracotta,
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: Text(l10n.aiFillButton),
                ),
            ],
          ),
      ],
    );
  }
}

class _StopTile extends ConsumerWidget {
  const _StopTile({
    super.key,
    required this.trip,
    required this.day,
    required this.index,
  });

  final Trip trip;
  final int day;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final TripsController trips = ref.read(tripsProvider.notifier);
    final TripStop stop = trip.days[day][index];
    final int count = trip.days[day].length;
    final String? where = stop.location?.resolve(locale);

    void move(int toDay, int toIndex) => trips.moveStop(
      trip.id,
      fromDay: day,
      fromIndex: index,
      toDay: toDay,
      toIndex: toIndex,
    );

    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 0),
        onTap: () => context.push(tripStopRoute(stop)),
        leading: _StopThumb(
          stop: stop,
          number: index + 1,
          seen: trip.isDone(stop),
        ),
        title: Text(stop.title.resolve(locale), style: AppTextStyles.body),
        subtitle: Text(
          <String>[tripStopKindLabel(l10n, stop), ?where].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PopupMenuButton<Object>(
              tooltip: l10n.tripMore,
              onSelected: (Object a) {
                switch (a) {
                  case _StopAction.seen:
                    setStopSeen(context, ref, trip, stop, !trip.isDone(stop));
                  case _StopAction.maps:
                    openExternal(
                      context,
                      mapsSearchUri(stop.mapsText),
                      failedMessage: l10n.placeMapsFailed,
                    );
                  case _StopAction.up:
                    move(day, index - 1);
                  case _StopAction.down:
                    move(day, index + 1);
                  case _StopAction.remove:
                    trips.removeStop(trip.id, day, index);
                  case int toDay:
                    move(toDay, trip.days[toDay].length);
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<Object>>[
                PopupMenuItem<Object>(
                  value: _StopAction.seen,
                  child: Text(
                    trip.isDone(stop) ? l10n.todayUnsee : l10n.todaySee,
                  ),
                ),
                PopupMenuItem<Object>(
                  value: _StopAction.maps,
                  child: Text(l10n.tripOpenInMaps),
                ),
                if (index > 0)
                  PopupMenuItem<Object>(
                    value: _StopAction.up,
                    child: Text(l10n.tripMoveUp),
                  ),
                if (index < count - 1)
                  PopupMenuItem<Object>(
                    value: _StopAction.down,
                    child: Text(l10n.tripMoveDown),
                  ),
                for (int d = 0; d < trip.days.length; d++)
                  if (d != day)
                    PopupMenuItem<Object>(
                      value: d,
                      child: Text(l10n.tripMoveTo(d + 1)),
                    ),
                PopupMenuItem<Object>(
                  value: _StopAction.remove,
                  child: Text(
                    l10n.tripRemove,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  color: AppColors.mutedBrown,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The stop's photo with its number on a small badge, or just the number.
class _StopThumb extends StatelessWidget {
  const _StopThumb({
    required this.stop,
    required this.number,
    this.seen = false,
  });

  final TripStop stop;
  final int number;
  final bool seen;

  @override
  Widget build(BuildContext context) {
    final Widget badge = Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: seen ? AppColors.green : AppColors.maroon,
        border: Border.all(color: AppColors.warmWhite, width: 1.5),
      ),
      child: seen
          ? const Icon(
              Icons.check_rounded,
              size: 14,
              color: AppColors.warmWhite,
            )
          : Text(
              '$number',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.warmWhite,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
    );
    final String? image = stop.image;
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          ClipRRect(
            borderRadius: AppRadius.smallBorder,
            child: SizedBox(
              width: 52,
              height: 52,
              child: image != null
                  ? GSNetworkImage(url: image, decodeWidth: 160)
                  : ColoredBox(
                      color: AppColors.lightMaroon,
                      child: Icon(tripStopIcon(stop), color: AppColors.maroon),
                    ),
            ),
          ),
          Positioned(right: 0, bottom: 0, child: badge),
        ],
      ),
    );
  }
}
