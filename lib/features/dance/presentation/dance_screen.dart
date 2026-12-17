import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_section_header.dart';
import '../../../core/widgets/motifs/abhla.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';
import '../../../core/widgets/motifs/motif_colors.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../core/widgets/video/gs_youtube_player.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/dance_info.dart';
import '../../../models/festival_event.dart';
import '../../../models/region.dart';
import '../../crafts/application/crafts_providers.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../music/application/music_providers.dart';
import '../../music/domain/music.dart';
import '../../music/presentation/music_widgets.dart';
import '../../suggestions/domain/suggestion.dart';
import '../application/dance_progress.dart';
import '../application/dance_providers.dart';
import '../domain/dance.dart';
import 'dance_art.dart';
import 'dance_picture.dart';
import 'dance_presentation.dart';
import 'dance_widgets.dart';

const EdgeInsets _side = EdgeInsets.symmetric(
  horizontal: AppSpacing.screenHorizontal,
);

/// Explore → Folk Dance: every published dance, the next festival to dance
/// at, songs to dance to, and the way into practising the taal.
class DanceScreen extends ConsumerStatefulWidget {
  const DanceScreen({super.key});

  @override
  ConsumerState<DanceScreen> createState() => _DanceScreenState();
}

class _DanceScreenState extends ConsumerState<DanceScreen> {
  DanceFilter _filter = const DanceFilter();

  Future<void> _refresh() async {
    ref
      ..invalidate(dancesProvider)
      ..invalidate(musicCatalogProvider);
    await ref.read(dancesProvider.future).catchError((_) => <Dance>[]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<Dance>> async = ref.watch(dancesProvider);
    final List<Dance>? dances = async.value;

    Widget body;
    if (dances == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(dancesProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (dances == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      body = GSKiteRefresh(
        onRefresh: _refresh,
        child: _Body(
          dances: dances,
          filter: _filter,
          onFilter: (DanceFilter f) => setState(() => _filter = f),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(CultureCategory.folkDance.label(l10n))),
      body: body,
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.dances,
    required this.filter,
    required this.onFilter,
  });

  final List<Dance> dances;
  final DanceFilter filter;
  final ValueChanged<DanceFilter> onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<String> seen = ref.watch(discoveredCultureIdsProvider);
    final Set<String> learned = ref
        .watch(danceProgressProvider)
        .learned
        .keys
        .toSet();
    final List<FestivalEvent> events =
        ref.watch(danceEventsProvider).value ?? const <FestivalEvent>[];
    final List<Track> songs =
        ref.watch(danceSongsProvider).value ?? const <Track>[];
    final List<Dance> featured = <Dance>[
      for (final Dance d in dances)
        if (d.featured) d,
    ].take(5).toList();
    final List<Dance> shown = dances.where(filter.matches).toList();

    Widget section(String title, {String? action, VoidCallback? onAction}) =>
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
            AppSpacing.screenHorizontal,
            AppSpacing.xs,
          ),
          child: GSSectionHeader(
            title: title,
            actionLabel: action,
            onAction: onAction,
          ),
        );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: <Widget>[
        _Hero(
          dances: dances.length,
          learned: dances.where((Dance d) => learned.contains(d.id)).length,
        ),
        if (events.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.md,
              AppSpacing.screenHorizontal,
              0,
            ),
            child: DanceEventTile(event: events.first),
          ),
        if (dances.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: GSEmptyState(
              icon: CultureCategory.folkDance.icon,
              title: l10n.danceEmptyTitle,
              message: l10n.danceEmptyBody,
            ),
          )
        else ...<Widget>[
          // A shelf only helps when it picks from a longer list.
          if (featured.isNotEmpty && dances.length > 3) ...<Widget>[
            section(l10n.danceFeatured),
            _FeaturedShelf(dances: featured),
          ],
          section(l10n.danceAll),
          _Filters(dances: dances, filter: filter, onFilter: onFilter),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: _side,
            child: shown.isEmpty
                ? Column(
                    children: <Widget>[
                      Text(
                        l10n.danceNoMatch,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                      TextButton(
                        onPressed: () => onFilter(const DanceFilter()),
                        child: Text(l10n.danceClearFilters),
                      ),
                    ],
                  )
                // A long list is easier to take in kind by kind.
                : filter.isEmpty && dances.length > 6
                ? _Groups(dances: shown, seen: seen, learned: learned)
                : _Grid(dances: shown, seen: seen, learned: learned),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.md,
              AppSpacing.screenHorizontal,
              0,
            ),
            child: _Progress(
              seen: dances.where((Dance d) => seen.contains(d.id)).length,
              total: dances.length,
            ),
          ),
        ],
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
            AppSpacing.screenHorizontal,
            0,
          ),
          child: PracticeCard(),
        ),
        if (songs.isNotEmpty) ...<Widget>[
          section(
            l10n.danceSongsTitle,
            action: l10n.craftsSeeAll,
            onAction: () =>
                context.push(AppRoutes.musicSongs(type: songs.first.type.name)),
          ),
          for (final Track t in songs.take(4))
            TrackTile(track: t, from: songs, source: l10n.danceSongsTitle),
        ],
        if (events.length > 1) ...<Widget>[
          section(l10n.danceEventsTitle),
          for (final FestivalEvent e in events.skip(1).take(3))
            Padding(
              padding: _side.copyWith(bottom: AppSpacing.xs),
              child: DanceEventTile(event: e),
            ),
        ],
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
            AppSpacing.screenHorizontal,
            0,
          ),
          child: _SuggestCard(),
        ),
      ],
    );
  }
}

/// A Navratri chowk at night: a toran, and garba turning around the garbo.
class _Hero extends StatelessWidget {
  const _Hero({required this.dances, required this.learned});

  final int dances;
  final int learned;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String counts = <String>[
      if (dances > 0) l10n.danceStat(dances),
      if (learned > 0) l10n.danceStatLearned(learned),
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xs,
        AppSpacing.screenHorizontal,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        color: const Color(0xFF2B1B33),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(
            height: 218,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GSDanceScene(
                  animate: true,
                  info: DanceInfo(
                    type: DanceType.garba,
                    formation: DanceFormation.circle,
                    dancedBy: DancedBy.everyone,
                    hands: DanceHands.claps,
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: GSToran(height: 26, animate: true),
                ),
              ],
            ),
          ),
          const GSCraftBand(pattern: CraftPattern.bandhani, height: 12),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    l10n.danceHeroTitle,
                    style: AppTextStyles.heritageH1.copyWith(
                      color: AppColors.warmWhite,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.danceHeroBody,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.lightGold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: MotifColors.haldi,
                        foregroundColor: AppColors.deepBrown,
                      ),
                      onPressed: () => context.push(AppRoutes.dancePractice()),
                      icon: const Icon(Icons.graphic_eq_rounded),
                      label: Text(l10n.dancePractise),
                    ),
                    if (counts.isNotEmpty)
                      Text(
                        counts,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.warmWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Large cards to swipe through.
class _FeaturedShelf extends StatelessWidget {
  const _FeaturedShelf({required this.dances});

  final List<Dance> dances;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double width = (MediaQuery.sizeOf(context).width * 0.78).clamp(
      240,
      420,
    );
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 190 + 42 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: _side,
        itemCount: dances.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int i) {
          final Dance d = dances[i];
          final String? place = d.item.location?.resolve(locale);
          return SizedBox(
            width: width,
            child: Material(
              borderRadius: AppRadius.cardBorder,
              clipBehavior: Clip.antiAlias,
              color: AppColors.deepBrown,
              child: InkWell(
                onTap: () => context.push(AppRoutes.cultureItem(d.id)),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    DancePicture(dance: d, large: true),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[Color(0x00000000), Color(0xCC000000)],
                          stops: <double>[0.5, 1],
                        ),
                      ),
                    ),
                    if (d.hasVideo)
                      const Align(
                        alignment: Alignment(0, -0.25),
                        child: GSPlayBadge(size: 52),
                      ),
                    Positioned(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      bottom: AppSpacing.sm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            <String>[
                              if (d.info.type case final DanceType t)
                                t.label(l10n),
                              ?place,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: MotifColors.haldi,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            d.title.resolve(locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.heritageH2.copyWith(
                              color: AppColors.warmWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Only choices that exist among the published dances are offered.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.dances,
    required this.filter,
    required this.onFilter,
  });

  final List<Dance> dances;
  final DanceFilter filter;
  final ValueChanged<DanceFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<DanceType> types = <DanceType>[
      for (final DanceType t in DanceType.values)
        if (dances.any((Dance d) => d.info.type == t)) t,
    ];
    final List<Region> regions = <Region>[
      for (final Region r in Region.values)
        if (dances.any((Dance d) => d.info.region == r)) r,
    ];
    final int videos = dances.where((Dance d) => d.hasVideo).length;
    final bool someVideo = videos > 0 && videos < dances.length;
    final Set<DancedBy> by = <DancedBy>{
      for (final Dance d in dances) ?d.info.dancedBy,
    };
    return Column(
      children: <Widget>[
        if (types.length > 1)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: _side,
              children: <Widget>[
                _Choice(
                  label: l10n.danceAllChip,
                  on: filter.type == null,
                  onTap: () => onFilter(filter.copyWith(type: () => null)),
                ),
                for (final DanceType t in types)
                  _Choice(
                    label: t.label(l10n),
                    on: filter.type == t,
                    onTap: () => onFilter(
                      filter.copyWith(type: () => filter.type == t ? null : t),
                    ),
                  ),
              ],
            ),
          ),
        if (regions.length > 1 || by.length > 1 || someVideo)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: _side,
              children: <Widget>[
                if (someVideo || filter.withVideo)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: FilterChip(
                      avatar: Icon(
                        Icons.play_circle_outline_rounded,
                        size: 18,
                        color: filter.withVideo
                            ? AppColors.warmWhite
                            : AppColors.maroon,
                      ),
                      label: Text(l10n.danceHasVideo),
                      selected: filter.withVideo,
                      showCheckmark: false,
                      selectedColor: AppColors.green,
                      backgroundColor: AppColors.warmWhite,
                      side: BorderSide(
                        color: filter.withVideo
                            ? AppColors.green
                            : AppColors.border,
                      ),
                      labelStyle: AppTextStyles.bodySmall.copyWith(
                        color: filter.withVideo
                            ? AppColors.warmWhite
                            : AppColors.deepBrown,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (bool on) =>
                          onFilter(filter.copyWith(withVideo: on)),
                    ),
                  ),
                if (regions.length > 1)
                  _Menu<Region>(
                    icon: Icons.map_outlined,
                    title: l10n.danceFilterRegion,
                    value: filter.region,
                    options: regions,
                    labelOf: (Region r) => r.label(l10n),
                    onChanged: (Region? r) =>
                        onFilter(filter.copyWith(region: () => r)),
                  ),
                if (by.length > 1)
                  _Menu<DancedBy>(
                    icon: Icons.people_alt_outlined,
                    title: l10n.danceFilterWho,
                    value: filter.dancedBy,
                    options: const <DancedBy>[DancedBy.women, DancedBy.men],
                    labelOf: (DancedBy d) => d.label(l10n),
                    onChanged: (DancedBy? d) =>
                        onFilter(filter.copyWith(dancedBy: () => d)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.xs),
    child: ChoiceChip(
      label: Text(label),
      selected: on,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.maroon,
      backgroundColor: AppColors.warmWhite,
      side: BorderSide(color: on ? AppColors.maroon : AppColors.border),
      labelStyle: AppTextStyles.bodySmall.copyWith(
        color: on ? AppColors.warmWhite : AppColors.deepBrown,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Menu<T extends Object> extends StatelessWidget {
  const _Menu({
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final T? value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final T? v = value;
    final bool on = v != null;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: MenuAnchor(
        menuChildren: <Widget>[
          MenuItemButton(
            onPressed: () => onChanged(null),
            child: Text(AppLocalizations.of(context).danceAllChip),
          ),
          for (final T o in options)
            MenuItemButton(
              onPressed: () => onChanged(o),
              trailingIcon: o == v ? const Icon(Icons.check_rounded) : null,
              child: Text(labelOf(o)),
            ),
        ],
        builder: (BuildContext context, MenuController menu, _) => FilterChip(
          avatar: Icon(
            icon,
            size: 18,
            color: on ? AppColors.warmWhite : AppColors.maroon,
          ),
          label: Text(on ? '$title: ${labelOf(v)}' : title),
          // Says that this one opens a menu.
          deleteIcon: const Icon(Icons.arrow_drop_down_rounded, size: 20),
          deleteIconColor: on ? AppColors.warmWhite : AppColors.deepBrown,
          deleteButtonTooltipMessage: '',
          onDeleted: () => menu.isOpen ? menu.close() : menu.open(),
          selected: on,
          showCheckmark: false,
          selectedColor: AppColors.green,
          backgroundColor: AppColors.warmWhite,
          side: BorderSide(color: on ? AppColors.green : AppColors.border),
          labelStyle: AppTextStyles.bodySmall.copyWith(
            color: on ? AppColors.warmWhite : AppColors.deepBrown,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
        ),
      ),
    );
  }
}

/// Every kind under its own heading: a few dances, and the rest on request.
class _Groups extends StatefulWidget {
  const _Groups({
    required this.dances,
    required this.seen,
    required this.learned,
  });

  final List<Dance> dances;
  final Set<String> seen;
  final Set<String> learned;

  @override
  State<_Groups> createState() => _GroupsState();
}

class _GroupsState extends State<_Groups> {
  static const int _few = 4;
  final Set<DanceType> _open = <DanceType>{};

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final MapEntry<DanceType, List<Dance>> g in groupDances(
          widget.dances,
        ).entries) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                const GSAbhla(size: 16),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      g.key.label(l10n),
                      style: AppTextStyles.heritageH3,
                    ),
                  ),
                ),
                Text(
                  l10n.danceStat(g.value.length),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
          _Grid(
            dances: _open.contains(g.key)
                ? g.value
                : g.value.take(_few).toList(),
            seen: widget.seen,
            learned: widget.learned,
            showType: false,
          ),
          if (g.value.length > _few)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: OutlinedButton(
                onPressed: () => setState(
                  () => _open.contains(g.key)
                      ? _open.remove(g.key)
                      : _open.add(g.key),
                ),
                child: Text(
                  _open.contains(g.key)
                      ? l10n.danceGroupLess
                      : l10n.danceGroupAll(g.value.length),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Two cards per row; one per row on very narrow screens or large text.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.dances,
    required this.seen,
    required this.learned,
    this.showType = true,
  });

  final List<Dance> dances;
  final Set<String> seen;
  final Set<String> learned;

  /// Off under a heading that already names the kind.
  final bool showType;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int cols = c.maxWidth < 320 * scale.clamp(1, 1.6) ? 1 : 2;
        final double w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
        return Column(
          children: <Widget>[
            for (int i = 0; i < dances.length; i += cols)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (int k = i; k < i + cols; k++) ...<Widget>[
                        if (k > i) const SizedBox(width: AppSpacing.sm),
                        SizedBox(
                          width: w,
                          child: k < dances.length
                              ? _DanceCard(
                                  dance: dances[k],
                                  width: w,
                                  seen: seen.contains(dances[k].id),
                                  learned: learned.contains(dances[k].id),
                                  showType: showType,
                                )
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DanceCard extends StatelessWidget {
  const _DanceCard({
    required this.dance,
    required this.width,
    required this.seen,
    required this.learned,
    required this.showType,
  });

  final Dance dance;
  final double width;
  final bool seen;
  final bool learned;
  final bool showType;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final DanceInfo info = dance.info;
    final String? origin =
        info.community?.resolve(locale) ??
        dance.item.location?.resolve(locale) ??
        info.region?.label(l10n);
    return Material(
      color: AppColors.warmWhite,
      borderRadius: AppRadius.cardBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.cultureItem(dance.id)),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: width / 1.2,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    DancePicture(dance: dance, dancers: 6),
                    if (dance.hasVideo)
                      Positioned(
                        left: AppSpacing.xs,
                        bottom: AppSpacing.xs,
                        child: Semantics(
                          label: l10n.danceHasVideo,
                          child: const GSPlayBadge(size: 30),
                        ),
                      ),
                    if (learned || seen)
                      Positioned(
                        top: AppSpacing.xs,
                        right: AppSpacing.xs,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.green,
                          ),
                          child: Icon(
                            learned ? Icons.star_rounded : Icons.check_rounded,
                            size: 14,
                            color: AppColors.warmWhite,
                            semanticLabel: learned
                                ? l10n.danceKnow
                                : l10n.craftsDiscovered,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (info.type case final DanceType t when showType)
                      Text(
                        t.label(l10n),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.terracotta,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      dance.title.resolve(locale),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title,
                    ),
                    if (origin != null)
                      Text(
                        origin,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    if (info.hands case final DanceHands h
                        when h != DanceHands.empty) ...<Widget>[
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          const GSAbhla(size: 11),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              h.label(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "You've discovered 1 of 3 dances", with a link to the passport.
class _Progress extends StatelessWidget {
  const _Progress({required this.seen, required this.total});

  final int seen;
  final int total;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String text = seen == 0
        ? l10n.danceProgressNone
        : seen >= total
        ? l10n.danceProgressAll
        : l10n.danceProgress(total, seen);
    return Material(
      color: AppColors.lightGold,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        borderRadius: AppRadius.cardBorder,
        onTap: () => context.push(AppRoutes.passport),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.workspace_premium_outlined,
                color: AppColors.maroon,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.craftsPassport,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.maroon,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.maroon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestCard extends StatelessWidget {
  const _SuggestCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightMaroon,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.danceSuggestTitle,
            style: AppTextStyles.heritageH3.copyWith(color: AppColors.maroon),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.danceSuggestBody, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                context.push(AppRoutes.suggestKind(SuggestionKind.tradition)),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.danceSuggestButton),
          ),
        ],
      ),
    );
  }
}
