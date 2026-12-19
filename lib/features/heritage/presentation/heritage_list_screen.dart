import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/heritage_info.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/heritage_providers.dart';
import '../domain/heritage.dart';
import 'heritage_presentation.dart';
import 'heritage_widgets.dart';

enum HerGrouping { era, region, kind }

/// Every heritage site, with search, filters by kind, age and region,
/// World Heritage only, and grouping by age, region or kind.
class HeritageListScreen extends ConsumerStatefulWidget {
  const HeritageListScreen({
    super.key,
    this.kind,
    this.era,
    this.focusSearch = false,
  });

  final HerKind? kind;
  final HerEra? era;

  /// Opens with the keyboard on the search field.
  final bool focusSearch;

  @override
  ConsumerState<HeritageListScreen> createState() => _ListState();
}

class _ListState extends ConsumerState<HeritageListScreen> {
  late HerKind? _kind = widget.kind;
  late HerEra? _era = widget.era;
  Region? _region;
  bool _unescoOnly = false;
  String _query = '';
  late HerGrouping _group = widget.kind != null
      ? HerGrouping.era
      : HerGrouping.era;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<HerEntry>> async = ref.watch(heritageProvider);
    final List<HerEntry>? all = async.value;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(heritageProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      final List<HerEntry> shown = <HerEntry>[
        for (final HerEntry e in all)
          if ((_kind == null || e.kind == _kind) &&
              (_era == null || e.era == _era) &&
              (_region == null || e.region == _region) &&
              (!_unescoOnly || e.isUnesco) &&
              herMatches(e, _query))
            e,
      ];
      final List<Widget> rows = <Widget>[];
      void group<T>(
        List<T> keys,
        T? Function(HerEntry) keyOf,
        String Function(T) name,
        Color Function(T) colour,
      ) {
        for (final T k in keys) {
          final List<HerEntry> of = <HerEntry>[
            for (final HerEntry e in shown)
              if (keyOf(e) == k) e,
          ];
          if (of.isEmpty) continue;
          rows
            ..add(
              _Header(
                text:
                    '${name(k)} · ${localDigits(of.length, Localizations.localeOf(context))}',
                colour: colour(k),
              ),
            )
            ..addAll(<Widget>[for (final HerEntry e in of) HerTile(entry: e)]);
        }
        final List<HerEntry> rest = <HerEntry>[
          for (final HerEntry e in shown)
            if (keyOf(e) == null) e,
        ];
        if (rest.isNotEmpty) {
          rows
            ..add(
              _Header(text: l10n.herKindOther, colour: AppColors.mutedBrown),
            )
            ..addAll(<Widget>[
              for (final HerEntry e in rest) HerTile(entry: e),
            ]);
        }
      }

      switch (_group) {
        case HerGrouping.era:
          group<HerEra>(
            HerEra.values,
            (HerEntry e) => e.era,
            (HerEra x) => '${x.label(l10n)} (${x.years(l10n)})',
            (HerEra x) => x.colour,
          );
        case HerGrouping.region:
          group<Region>(
            Region.values,
            (HerEntry e) => e.region,
            (Region r) => r.label(l10n),
            (_) => AppColors.blue,
          );
        case HerGrouping.kind:
          group<HerKind>(
            HerKind.values,
            (HerEntry e) => e.kind,
            (HerKind k) => k.label(l10n),
            (_) => AppColors.maroon,
          );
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
              hintText: l10n.herSearchHint,
              prefixIcon: const Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onChanged: (String v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ChipRow<HerKind?>(
            values: <HerKind?>[null, ...kindsPresent(all)],
            chosen: _kind,
            label: (HerKind? k) => k?.label(l10n) ?? l10n.herFilterAll,
            onChosen: (HerKind? k) => setState(() => _kind = k),
          ),
          _ChipRow<HerEra?>(
            values: <HerEra?>[null, ...HerEra.values],
            chosen: _era,
            label: (HerEra? e) => e?.label(l10n) ?? l10n.herFilterAll,
            onChosen: (HerEra? e) => setState(() => _era = e),
          ),
          _ChipRow<Region?>(
            values: <Region?>[null, ...Region.values],
            chosen: _region,
            label: (Region? r) => r?.label(l10n) ?? l10n.herFilterAll,
            onChosen: (Region? r) => setState(() => _region = r),
          ),
          Wrap(
            spacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              FilterChip(
                label: Text(l10n.herOnlyUnesco),
                selected: _unescoOnly,
                onSelected: (bool v) => setState(() => _unescoOnly = v),
              ),
              PopupMenuButton<HerGrouping>(
                initialValue: _group,
                onSelected: (HerGrouping g) => setState(() => _group = g),
                itemBuilder: (_) => <PopupMenuEntry<HerGrouping>>[
                  PopupMenuItem<HerGrouping>(
                    value: HerGrouping.era,
                    child: Text(l10n.herGroupEra),
                  ),
                  PopupMenuItem<HerGrouping>(
                    value: HerGrouping.region,
                    child: Text(l10n.herGroupRegion),
                  ),
                  PopupMenuItem<HerGrouping>(
                    value: HerGrouping.kind,
                    child: Text(l10n.herGroupKind),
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
                          HerGrouping.era => l10n.herGroupEra,
                          HerGrouping.region => l10n.herGroupRegion,
                          HerGrouping.kind => l10n.herGroupKind,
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
            ],
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: Text(
                l10n.herNoMatch,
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
      appBar: AppBar(title: Text(_kind?.label(l10n) ?? l10n.herAll)),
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
