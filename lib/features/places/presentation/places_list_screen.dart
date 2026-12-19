import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/place_info.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/places_providers.dart';
import '../domain/places.dart';
import 'places_presentation.dart';
import 'places_widgets.dart';

enum PlGrouping { kind, region, name }

/// Every place, with search, filters by kind, region, badge and month,
/// and grouping by kind, by region or A to Z.
class PlacesListScreen extends ConsumerStatefulWidget {
  const PlacesListScreen({
    super.key,
    this.kind,
    this.badge,
    this.month,
    this.focusSearch = false,
  });

  final PlKind? kind;
  final PlBadge? badge;
  final int? month;

  /// Opens with the keyboard on the search field.
  final bool focusSearch;

  @override
  ConsumerState<PlacesListScreen> createState() => _ListState();
}

class _ListState extends ConsumerState<PlacesListScreen> {
  late PlKind? _kind = widget.kind;
  late PlBadge? _badge = widget.badge;
  late int? _month = widget.month;
  Region? _region;
  String _query = '';
  late PlGrouping _group = widget.kind != null
      ? PlGrouping.region
      : PlGrouping.kind;

  String _title(AppLocalizations l10n) =>
      _kind?.label(l10n) ??
      _badge?.label(l10n) ??
      (_month == null
          ? l10n.plAll
          : l10n.plGoodInTitle(monthShort(l10n, _month!)));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final AsyncValue<List<PlEntry>> async = ref.watch(placesProvider);
    final List<PlEntry>? all = async.value;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(placesProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      final List<PlEntry> shown = <PlEntry>[
        for (final PlEntry e in all)
          if ((_kind == null || e.kind == _kind) &&
              (_badge == null || e.has(_badge!)) &&
              (_month == null || e.info.goodIn(_month!)) &&
              (_region == null || e.region == _region) &&
              plMatches(e, _query))
            e,
      ];
      final List<Widget> rows = <Widget>[];
      void group<T>(
        List<T> keys,
        T? Function(PlEntry) keyOf,
        String Function(T) name,
        Color Function(T) colour,
      ) {
        for (final T k in keys) {
          final List<PlEntry> of = <PlEntry>[
            for (final PlEntry e in shown)
              if (keyOf(e) == k) e,
          ];
          if (of.isEmpty) continue;
          rows
            ..add(
              _Header(
                text: '${name(k)} · ${localDigits(of.length, locale)}',
                colour: colour(k),
              ),
            )
            ..addAll(<Widget>[for (final PlEntry e in of) PlTile(entry: e)]);
        }
        final List<PlEntry> rest = <PlEntry>[
          for (final PlEntry e in shown)
            if (keyOf(e) == null) e,
        ];
        if (rest.isNotEmpty) {
          rows
            ..add(_Header(text: l10n.plKindOther, colour: AppColors.mutedBrown))
            ..addAll(<Widget>[for (final PlEntry e in rest) PlTile(entry: e)]);
        }
      }

      switch (_group) {
        case PlGrouping.kind:
          group<PlKind>(
            PlKind.values,
            (PlEntry e) => e.kind,
            (PlKind k) => k.label(l10n),
            (PlKind k) => k.colour,
          );
        case PlGrouping.region:
          group<Region>(
            Region.values,
            (PlEntry e) => e.region,
            (Region r) => r.label(l10n),
            (_) => AppColors.blue,
          );
        case PlGrouping.name:
          rows.addAll(<Widget>[
            for (final PlEntry e
                in List<PlEntry>.of(shown)..sort(
                  (PlEntry a, PlEntry b) => a.title
                      .resolve(locale)
                      .compareTo(b.title.resolve(locale)),
                ))
              PlTile(entry: e),
          ]);
      }

      body = ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xs,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          TextField(
            autofocus: widget.focusSearch,
            decoration: InputDecoration(
              hintText: l10n.plSearchHint,
              prefixIcon: const Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onChanged: (String v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ChipRow<PlKind?>(
            values: <PlKind?>[null, ...kindsPresent(all)],
            chosen: _kind,
            label: (PlKind? k) => k?.label(l10n) ?? l10n.plFilterAll,
            onChosen: (PlKind? k) => setState(() => _kind = k),
          ),
          _ChipRow<Region?>(
            values: <Region?>[null, ...Region.values],
            chosen: _region,
            label: (Region? r) => r?.label(l10n) ?? l10n.plFilterAll,
            onChosen: (Region? r) => setState(() => _region = r),
          ),
          if (badgesPresent(all).isNotEmpty)
            _ChipRow<PlBadge?>(
              values: <PlBadge?>[null, ...badgesPresent(all)],
              chosen: _badge,
              label: (PlBadge? b) => b?.label(l10n) ?? l10n.plFilterAll,
              onChosen: (PlBadge? b) => setState(() => _badge = b),
            ),
          _ChipRow<int?>(
            values: <int?>[null, for (int m = 1; m <= 12; m++) m],
            chosen: _month,
            label: (int? m) =>
                m == null ? l10n.plFilterAnyMonth : monthShort(l10n, m),
            onChosen: (int? m) => setState(() => _month = m),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: PopupMenuButton<PlGrouping>(
              initialValue: _group,
              onSelected: (PlGrouping g) => setState(() => _group = g),
              itemBuilder: (_) => <PopupMenuEntry<PlGrouping>>[
                PopupMenuItem<PlGrouping>(
                  value: PlGrouping.kind,
                  child: Text(l10n.plGroupKind),
                ),
                PopupMenuItem<PlGrouping>(
                  value: PlGrouping.region,
                  child: Text(l10n.plGroupRegion),
                ),
                PopupMenuItem<PlGrouping>(
                  value: PlGrouping.name,
                  child: Text(l10n.plGroupName),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.sort, color: AppColors.maroon),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      switch (_group) {
                        PlGrouping.kind => l10n.plGroupKind,
                        PlGrouping.region => l10n.plGroupRegion,
                        PlGrouping.name => l10n.plGroupName,
                      },
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.maroon,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: Text(
                l10n.plNoMatch,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.mutedBrown),
              ),
            )
          else
            ...rows,
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(_title(l10n))),
      body: body,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.text, required this.colour});

  final String text;
  final Color colour;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
    child: Semantics(
      header: true,
      child: Row(
        children: <Widget>[
          Container(width: 6, height: 22, color: colour),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.title.copyWith(color: colour),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ChipRow<T> extends StatelessWidget {
  const _ChipRow({
    required this.values,
    required this.chosen,
    required this.label,
    required this.onChosen,
  });

  final List<T> values;
  final T chosen;
  final String Function(T) label;
  final ValueChanged<T> onChosen;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: <Widget>[
        for (final T v in values)
          Padding(
            padding: const EdgeInsets.only(
              right: AppSpacing.xs,
              bottom: AppSpacing.xxs,
            ),
            child: ChoiceChip(
              label: Text(label(v)),
              selected: v == chosen,
              onSelected: (_) => onChosen(v),
            ),
          ),
      ],
    ),
  );
}
