import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../models/trip.dart';
import '../../explore/application/explore_providers.dart';
import '../../explore/domain/search_index.dart';
import '../application/trips_controller.dart';

/// The kinds of published content a trip stop can be.
const List<SearchFilter> pickerFilters = <SearchFilter>[
  SearchFilter.places,
  SearchFilter.culture,
  SearchFilter.artisans,
];

/// The trip stop for a search entry, or null for kinds a trip can't hold.
TripStop? tripStopFor(SearchEntry e) {
  final FeaturedItem item = e.item;
  final bool place = e.isPlace || item.kind == FeaturedKind.place;
  final TripStopKind? kind = switch (item.kind) {
    FeaturedKind.culture || FeaturedKind.place => TripStopKind.culture,
    FeaturedKind.artisan => TripStopKind.artisan,
    _ => null,
  };
  if (kind == null) return null;
  return TripStop(
    kind: kind,
    id: item.id,
    title: item.title,
    location: item.subtitle,
    isPlace: place,
    image: item.imageUrl,
  );
}

/// What the picker lists: search results when there's a query, otherwise
/// everything of the chosen kind, by name.
List<SearchEntry> pickerEntries(
  SearchIndex index,
  String query,
  SearchFilter filter,
) {
  if (query.trim().isNotEmpty) {
    return index
        .search(query, filter: filter)
        .where((SearchEntry e) => tripStopFor(e) != null)
        .toList();
  }
  return index.entries
      .where((SearchEntry e) => e.passes(filter) && tripStopFor(e) != null)
      .toList()
    ..sort(
      (SearchEntry a, SearchEntry b) =>
          a.item.title.gu.compareTo(b.item.title.gu),
    );
}

/// Opens a sheet to add published places, traditions and artisans to one
/// day of [tripId], without leaving the trip. Stays open so several can be
/// added in a row.
Future<void> showTripPlacePicker(
  BuildContext context, {
  required String tripId,
  required int day,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: AppColors.warmWhite,
    builder: (BuildContext _) => FractionallySizedBox(
      heightFactor: 0.92,
      child: TripPlacePicker(tripId: tripId, day: day),
    ),
  );
}

class TripPlacePicker extends ConsumerStatefulWidget {
  const TripPlacePicker({super.key, required this.tripId, required this.day});

  final String tripId;
  final int day;

  @override
  ConsumerState<TripPlacePicker> createState() => _TripPlacePickerState();
}

class _TripPlacePickerState extends ConsumerState<TripPlacePicker> {
  final TextEditingController _query = TextEditingController();
  SearchFilter _filter = SearchFilter.places;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String _filterLabel(AppLocalizations l10n, SearchFilter f) => switch (f) {
    SearchFilter.places => l10n.searchFilterPlaces,
    SearchFilter.culture => l10n.searchFilterCulture,
    SearchFilter.artisans => l10n.searchFilterArtisans,
    _ => l10n.searchFilterAll,
  };

  Future<void> _toggle(Trip trip, TripStop stop) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TripsController trips = ref.read(tripsProvider.notifier);
    final List<TripStop> today = trip.days[widget.day];
    final int here = today.indexWhere((TripStop s) => s.key == stop.key);
    if (here >= 0) {
      // Tapping an item already in this day takes it out again.
      await trips.removeStop(trip.id, widget.day, here);
      return;
    }
    final AddStopResult r = await trips.addStop(trip.id, stop, day: widget.day);
    if (!mounted || r == AddStopResult.added) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (r) {
          AddStopResult.alreadyThere => l10n.tripPickerOtherDay,
          AddStopResult.full => l10n.tripFull(Trip.maxStops),
          _ => l10n.tripNotFound,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Trip? trip = ref.watch(tripProvider(widget.tripId));
    if (trip == null || widget.day >= trip.days.length) {
      return Center(child: Text(l10n.tripNotFound));
    }
    final AsyncValue<SearchIndex> index = ref.watch(searchIndexProvider);
    final int inDay = trip.days[widget.day].length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.tripPickerTitle(widget.day + 1),
                        style: AppTextStyles.heritageH3,
                      ),
                    ),
                    Text(
                      l10n.tripStops(inDay),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.maroon,
                  foregroundColor: AppColors.warmWhite,
                ),
                child: Text(l10n.tripPickerDone),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.tripPickerSearch,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .deleteButtonTooltip,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(_query.clear),
                    ),
              filled: true,
              fillColor: AppColors.cream,
              border: const OutlineInputBorder(
                borderRadius: AppRadius.pillBorder,
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            children: <Widget>[
              for (final SearchFilter f in pickerFilters)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text(_filterLabel(l10n, f)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                    selectedColor: AppColors.lightMaroon,
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: AppSpacing.md),
        Expanded(
          child: index.when(
            loading: () => const Center(child: GSGarbaLoader(size: 72)),
            error: (Object _, StackTrace _) => _Message(
              icon: Icons.cloud_off_rounded,
              text: l10n.tripPickerError,
              action: TextButton(
                onPressed: () => ref.invalidate(searchIndexProvider),
                child: Text(l10n.tripPickerRetry),
              ),
            ),
            data: (SearchIndex idx) {
              final List<SearchEntry> list = pickerEntries(
                idx,
                _query.text,
                _filter,
              );
              if (list.isEmpty) {
                return _Message(
                  icon: Icons.search_off_rounded,
                  text: _query.text.trim().isEmpty
                      ? l10n.tripPickerNone
                      : l10n.tripPickerNoMatch,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                itemCount: list.length,
                itemBuilder: (BuildContext context, int i) {
                  final TripStop stop = tripStopFor(list[i])!;
                  final bool here = trip.days[widget.day].any(
                    (TripStop s) => s.key == stop.key,
                  );
                  final bool elsewhere = !here && trip.contains(stop);
                  final String? sub = stop.location?.resolve(locale);
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 2,
                    ),
                    onTap: elsewhere ? null : () => _toggle(trip, stop),
                    leading: ClipRRect(
                      borderRadius: AppRadius.smallBorder,
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child: stop.image != null
                            ? GSNetworkImage(url: stop.image!, decodeWidth: 160)
                            : const ColoredBox(
                                color: AppColors.lightMaroon,
                                child: Icon(
                                  Icons.place_outlined,
                                  color: AppColors.maroon,
                                ),
                              ),
                      ),
                    ),
                    title: Text(
                      stop.title.resolve(locale),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      elsewhere ? l10n.tripPickerInOtherDay : (sub ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedBrown,
                      ),
                    ),
                    trailing: elsewhere
                        ? const Icon(
                            Icons.event_available_outlined,
                            color: AppColors.mutedBrown,
                          )
                        : Semantics(
                            label: here
                                ? l10n.tripPickerAdded
                                : l10n.tripPickerAdd,
                            excludeSemantics: true,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: here
                                  ? const Icon(
                                      Icons.check_circle_rounded,
                                      key: ValueKey<bool>(true),
                                      color: AppColors.green,
                                      size: 30,
                                    )
                                  : const Icon(
                                      Icons.add_circle_outline_rounded,
                                      key: ValueKey<bool>(false),
                                      color: AppColors.maroon,
                                      size: 30,
                                    ),
                            ),
                          ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 40, color: AppColors.mutedBrown),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
          ),
          ?action,
        ],
      ),
    ),
  );
}
