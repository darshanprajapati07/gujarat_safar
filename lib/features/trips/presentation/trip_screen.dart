import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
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
import 'trip_helpers.dart';

/// One trip, day by day: reorder and move stops, open each day's route in
/// Maps, see festivals that fall in the trip's dates, keep notes.
class TripScreen extends ConsumerStatefulWidget {
  const TripScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<TripScreen> createState() => _TripScreenState();
}

enum _TripAction { rename, date, clearDate, delete }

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
      case _TripAction.delete:
        final bool yes = await _confirm(
          l10n.tripDeleteConfirm(trip.title),
          l10n.tripDelete,
        );
        if (!yes || !mounted) return;
        _saveNotes?.cancel();
        context.pop();
        await _trips.delete(trip.id);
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
            .where((FestivalEvent e) =>
                !e.startDate.isAfter(last) && !e.lastDay.isBefore(first))
            .toList();

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(trip.title),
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
            _DatesRow(trip: trip, onPick: () => _pickDate(trip)),
            for (int d = 0; d < trip.days.length; d++) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              _DaySection(
                trip: trip,
                day: d,
                onRemoveDay:
                    trip.days.length > 1 ? () => _removeDay(trip, d) : null,
              ),
            ],
            if (trip.days.length < Trip.maxDays) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: () => _trips.addDay(trip.id),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.tripAddDay),
                ),
              ),
            ],
            if (trip.stopCount > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.tripRouteNote,
                style:
                    AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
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

class _DatesRow extends StatelessWidget {
  const _DatesRow({required this.trip, required this.onPick});

  final Trip trip;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        const Icon(Icons.event_outlined, size: 20, color: AppColors.maroon),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            <String>[
              formatTripDates(context, trip),
              l10n.tripDays(trip.days.length),
            ].join(' · '),
            style: AppTextStyles.body.copyWith(color: AppColors.deepBrown),
          ),
        ),
        TextButton(
          onPressed: onPick,
          child: Text(
            trip.startDate == null ? l10n.tripSetDate : l10n.tripChangeDate,
          ),
        ),
      ],
    );
  }
}

enum _StopAction { maps, up, down, remove }

class _DaySection extends ConsumerWidget {
  const _DaySection({
    required this.trip,
    required this.day,
    required this.onRemoveDay,
  });

  final Trip trip;
  final int day;
  final VoidCallback? onRemoveDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TripsController trips = ref.read(tripsProvider.notifier);
    final List<TripStop> stops = trip.days[day];
    final DateTime? date = trip.dateOfDay(day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.tripDay(day + 1),
                      style: AppTextStyles.heritageH3
                          .copyWith(color: AppColors.maroon),
                    ),
                    if (date != null)
                      Text(
                        formatTripDay(context, date),
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.mutedBrown),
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
        if (stops.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppDecorations.card(),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.tripDayEmpty,
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.mutedBrown),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.explore),
                  child: Text(l10n.tripExplore),
                ),
              ],
            ),
          )
        else
          DecoratedBox(
            decoration: AppDecorations.card(),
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
        leading: CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.lightMaroon,
          child: Text(
            '${index + 1}',
            style: AppTextStyles.button.copyWith(color: AppColors.maroon),
          ),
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
