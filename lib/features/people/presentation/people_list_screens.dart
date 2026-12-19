import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/people_info.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/people_providers.dart';
import '../application/reading_progress.dart';
import '../domain/people.dart';
import 'people_presentation.dart';
import 'people_widgets.dart';

/// Shows the loading, error or empty states around [builder].
Widget _loaded(
  BuildContext context,
  WidgetRef ref,
  Widget Function(List<PsEntry>) builder,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final AsyncValue<List<PsEntry>> async = ref.watch(peopleProvider);
  final List<PsEntry>? all = async.value;
  if (all == null && async.hasError) {
    return Center(
      child: GSEmptyState(
        icon: Icons.cloud_off_outlined,
        title: l10n.homeLoadError,
        action: OutlinedButton(
          onPressed: () => ref.invalidate(peopleProvider),
          child: Text(l10n.homeRetry),
        ),
      ),
    );
  }
  if (all == null) {
    return Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
  }
  return builder(all);
}

enum TaleSort { book, shortest }

/// Every tale, with search, a filter by book, unread only, and book order
/// or shortest first.
class TalesListScreen extends ConsumerStatefulWidget {
  const TalesListScreen({super.key, this.book, this.focusSearch = false});

  /// Opens on one book's tales.
  final String? book;

  /// Opens with the keyboard on the search field.
  final bool focusSearch;

  @override
  ConsumerState<TalesListScreen> createState() => _TalesState();
}

class _TalesState extends ConsumerState<TalesListScreen> {
  late String? _book = widget.book;
  String _query = '';
  bool _unread = false;
  TaleSort _sort = TaleSort.book;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final ReadingState reading = ref.watch(readingProgressProvider);
    final List<PsEntry>? all = ref.watch(peopleProvider).value;
    final PsEntry? chosen = all == null
        ? null
        : books(all).where((PsEntry b) => b.id == _book).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(chosen?.title.resolve(locale) ?? l10n.psAllTales),
      ),
      body: _loaded(context, ref, (List<PsEntry> all) {
        final List<PsEntry> shelf = books(all);
        List<TaleRef> shown = searchTales(<TaleRef>[
          for (final TaleRef t in allTales(all))
            if ((_book == null || t.bookId == _book) &&
                (!_unread || !reading.finished(t.id)))
              t,
        ], _query);
        if (_sort == TaleSort.shortest) {
          shown = List<TaleRef>.of(shown)
            ..sort(
              (TaleRef a, TaleRef b) =>
                  (a.minutes ?? 999).compareTo(b.minutes ?? 999),
            );
        }
        final int total = totalMinutes(shown);
        return ListView(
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
                hintText: l10n.psTalesSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              textInputAction: TextInputAction.search,
              onChanged: (String v) => setState(() => _query = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (shelf.length > 1)
              _ChipRow<String?>(
                values: <String?>[null, for (final PsEntry b in shelf) b.id],
                chosen: _book,
                label: (String? id) => id == null
                    ? l10n.psFilterAllBooks
                    : shelf
                          .firstWhere((PsEntry b) => b.id == id)
                          .title
                          .resolve(locale),
                onChosen: (String? id) => setState(() => _book = id),
              ),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                FilterChip(
                  label: Text(l10n.psUnreadOnly),
                  selected: _unread,
                  onSelected: (bool v) => setState(() => _unread = v),
                ),
                SegmentedButton<TaleSort>(
                  showSelectedIcon: false,
                  segments: <ButtonSegment<TaleSort>>[
                    ButtonSegment<TaleSort>(
                      value: TaleSort.book,
                      label: Text(l10n.psSortBook),
                    ),
                    ButtonSegment<TaleSort>(
                      value: TaleSort.shortest,
                      label: Text(l10n.psSortShort),
                    ),
                  ],
                  selected: <TaleSort>{_sort},
                  onSelectionChanged: (Set<TaleSort> s) =>
                      setState(() => _sort = s.first),
                ),
              ],
            ),
            if (shown.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Text(
                  <String>[
                    l10n.psStatTales(shown.length),
                    if (total > 0) l10n.psMinutes(total),
                  ].join(' · '),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xl),
                child: Text(
                  l10n.psNoTaleMatch,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              )
            else
              for (final TaleRef t in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: TaleTile(tale: t, showBook: _book == null),
                ),
          ],
        );
      }),
    );
  }
}

/// Every person, with search and filters by role, century and region.
class PeopleListScreen extends ConsumerStatefulWidget {
  const PeopleListScreen({
    super.key,
    this.role,
    this.century,
    this.focusSearch = false,
  });

  final PsRole? role;
  final int? century;
  final bool focusSearch;

  @override
  ConsumerState<PeopleListScreen> createState() => _PeopleState();
}

class _PeopleState extends ConsumerState<PeopleListScreen> {
  late PsRole? _role = widget.role;
  late int? _century = widget.century;
  Region? _region;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title =
        _role?.label(l10n) ??
        (_century == null
            ? l10n.psAllPeople
            : centuryLabel(context, _century!));
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _loaded(context, ref, (List<PsEntry> all) {
        final List<PsEntry> shown = searchPeople(<PsEntry>[
          for (final PsEntry e in persons(all))
            if ((_role == null || e.has(_role!)) &&
                (_century == null || e.info.century == _century) &&
                (_region == null || e.region == _region))
              e,
        ], _query);
        return ListView(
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
                hintText: l10n.psPeopleSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              textInputAction: TextInputAction.search,
              onChanged: (String v) => setState(() => _query = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            _ChipRow<PsRole?>(
              values: <PsRole?>[null, ...rolesPresent(all)],
              chosen: _role,
              label: (PsRole? r) => r?.label(l10n) ?? l10n.psFilterAll,
              onChosen: (PsRole? r) => setState(() => _role = r),
            ),
            _ChipRow<int?>(
              values: <int?>[null, ...centuriesPresent(all)],
              chosen: _century,
              label: (int? c) =>
                  c == null ? l10n.psFilterAll : centuryLabel(context, c),
              onChosen: (int? c) => setState(() => _century = c),
            ),
            _ChipRow<Region?>(
              values: <Region?>[
                null,
                for (final Region r in Region.values)
                  if (inRegion(all, r).isNotEmpty) r,
              ],
              chosen: _region,
              label: (Region? r) => r?.label(l10n) ?? l10n.psFilterAll,
              onChosen: (Region? r) => setState(() => _region = r),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xl),
                child: Text(
                  l10n.psNoPersonMatch,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              )
            else
              for (final PsEntry e in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: PersonTile(entry: e),
                ),
          ],
        );
      }),
    );
  }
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
