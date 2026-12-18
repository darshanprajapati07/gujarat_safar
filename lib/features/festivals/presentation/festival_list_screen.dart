import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../models/festival_info.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/festival_providers.dart';
import '../domain/festival.dart';
import 'festival_presentation.dart';
import 'festival_widgets.dart';

/// Every festival in the order of the Gujarati year, grouped by month, with
/// search and filters by kind, region and faith.
class FestivalListScreen extends ConsumerStatefulWidget {
  const FestivalListScreen({super.key, this.kind});

  /// Starts filtered to this kind.
  final FestKind? kind;

  @override
  ConsumerState<FestivalListScreen> createState() => _FestivalListState();
}

class _FestivalListState extends ConsumerState<FestivalListScreen> {
  late FestKind? _kind = widget.kind;
  Region? _region;
  Faith? _faith;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<FestEntry>> async = ref.watch(festivalsProvider);
    final Map<String, FestivalEvent> dates = ref.watch(festivalDatesProvider);
    final List<FestEntry>? all = async.value;

    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(festivalsProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      final List<FestEntry> shown = <FestEntry>[
        for (final FestEntry e in all)
          if ((_kind == null || e.kind == _kind) &&
              (_region == null || keptIn(e, _region!)) &&
              (_faith == null || e.faiths.contains(_faith)) &&
              festMatches(e, _query))
            e,
      ];
      final List<Widget> rows = <Widget>[];
      for (final GujMonth m in GujMonth.values) {
        final List<FestEntry> of = inMonth(shown, m);
        if (of.isEmpty) continue;
        rows
          ..add(_MonthHeader(month: m))
          ..addAll(<Widget>[
            for (final FestEntry e in of) FestTile(entry: e, next: dates[e.id]),
          ]);
      }
      final List<FestEntry> other = withoutMonth(shown);
      if (other.isNotEmpty) {
        rows
          ..add(_Header(text: l10n.festOtherDates, colour: AppColors.blue))
          ..addAll(<Widget>[
            for (final FestEntry e in other)
              FestTile(entry: e, next: dates[e.id]),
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
            decoration: InputDecoration(
              hintText: l10n.festSearchHint,
              prefixIcon: const Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onChanged: (String v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ChipRow<FestKind?>(
            values: <FestKind?>[null, ...FestKind.values],
            chosen: _kind,
            label: (FestKind? k) => k?.label(l10n) ?? l10n.festFilterAll,
            onChosen: (FestKind? k) => setState(() => _kind = k),
          ),
          _ChipRow<Region?>(
            values: <Region?>[null, ...Region.values],
            chosen: _region,
            label: (Region? r) => r?.label(l10n) ?? l10n.festAllGujarat,
            onChosen: (Region? r) => setState(() => _region = r),
          ),
          _ChipRow<Faith?>(
            values: <Faith?>[null, ...Faith.values],
            chosen: _faith,
            label: (Faith? f) => f?.label(l10n) ?? l10n.festFilterAll,
            onChosen: (Faith? f) => setState(() => _faith = f),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: Text(
                l10n.festNoMatch,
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
      appBar: AppBar(title: Text(_kind?.label(l10n) ?? l10n.festAll)),
      body: body,
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month});

  final GujMonth month;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _Header(
      text: '${month.label(l10n)} · ${month.ritu.label(l10n)}',
      colour: month.ritu.colour,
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
              style: AppTextStyles.heritageH3.copyWith(color: colour),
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
