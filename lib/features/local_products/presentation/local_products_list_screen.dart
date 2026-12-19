import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/local_product_info.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/local_products_providers.dart';
import '../domain/local_products.dart';
import 'lp_presentation.dart';
import 'lp_widgets.dart';

enum LpGrouping { kind, region }

/// Every local product, with search, filters by kind and region, GI only,
/// and grouping by kind or region.
class LocalProductsListScreen extends ConsumerStatefulWidget {
  const LocalProductsListScreen({
    super.key,
    this.kind,
    this.region,
    this.giOnly = false,
    this.focusSearch = false,
  });

  final LpKind? kind;
  final Region? region;
  final bool giOnly;

  /// Opens with the keyboard on the search field.
  final bool focusSearch;

  @override
  ConsumerState<LocalProductsListScreen> createState() => _ListState();
}

class _ListState extends ConsumerState<LocalProductsListScreen> {
  late LpKind? _kind = widget.kind;
  late Region? _region = widget.region;
  late bool _giOnly = widget.giOnly;
  String _query = '';
  late LpGrouping _group = widget.kind != null
      ? LpGrouping.region
      : LpGrouping.kind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final AsyncValue<List<LpEntry>> async = ref.watch(localProductsProvider);
    final List<LpEntry>? all = async.value;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(localProductsProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      final List<LpEntry> shown = <LpEntry>[
        for (final LpEntry e in all)
          if ((_kind == null || e.kind == _kind) &&
              (_region == null || e.region == _region) &&
              (!_giOnly || e.isGi) &&
              lpMatches(e, _query))
            e,
      ];
      final List<Widget> rows = <Widget>[];
      void group<T>(
        List<T> keys,
        T? Function(LpEntry) keyOf,
        String Function(T) name,
        Color Function(T) colour,
      ) {
        for (final T k in keys) {
          final List<LpEntry> of = <LpEntry>[
            for (final LpEntry e in shown)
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
            ..addAll(<Widget>[for (final LpEntry e in of) LpTile(entry: e)]);
        }
        final List<LpEntry> rest = <LpEntry>[
          for (final LpEntry e in shown)
            if (keyOf(e) == null) e,
        ];
        if (rest.isNotEmpty) {
          rows
            ..add(
              _Header(text: l10n.herKindOther, colour: AppColors.mutedBrown),
            )
            ..addAll(<Widget>[for (final LpEntry e in rest) LpTile(entry: e)]);
        }
      }

      switch (_group) {
        case LpGrouping.kind:
          group<LpKind>(
            LpKind.values,
            (LpEntry e) => e.kind,
            (LpKind k) => k.label(l10n),
            (LpKind k) => k.colour,
          );
        case LpGrouping.region:
          group<Region>(
            Region.values,
            (LpEntry e) => e.region,
            (Region r) => r.label(l10n),
            (_) => AppColors.blue,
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
              hintText: l10n.lpSearchHint,
              prefixIcon: const Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onChanged: (String v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ChipRow<LpKind?>(
            values: <LpKind?>[null, ...kindsPresent(all)],
            chosen: _kind,
            label: (LpKind? k) => k?.label(l10n) ?? l10n.herFilterAll,
            onChosen: (LpKind? k) => setState(() => _kind = k),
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
                label: Text(l10n.lpOnlyGi),
                selected: _giOnly,
                onSelected: (bool v) => setState(() => _giOnly = v),
              ),
              PopupMenuButton<LpGrouping>(
                initialValue: _group,
                onSelected: (LpGrouping g) => setState(() => _group = g),
                itemBuilder: (_) => <PopupMenuEntry<LpGrouping>>[
                  PopupMenuItem<LpGrouping>(
                    value: LpGrouping.kind,
                    child: Text(l10n.herGroupKind),
                  ),
                  PopupMenuItem<LpGrouping>(
                    value: LpGrouping.region,
                    child: Text(l10n.herGroupRegion),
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
                          LpGrouping.kind => l10n.herGroupKind,
                          LpGrouping.region => l10n.herGroupRegion,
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
                l10n.lpNoMatch,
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
      appBar: AppBar(
        title: Text(
          _kind?.label(l10n) ?? (_giOnly ? l10n.lpGiTitle : l10n.lpAll),
        ),
      ),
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
