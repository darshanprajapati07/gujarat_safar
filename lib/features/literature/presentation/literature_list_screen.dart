import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_filter_chips.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/literature_info.dart';
import '../application/literature_providers.dart';
import '../domain/literature.dart';
import 'literature_presentation.dart';
import 'literature_widgets.dart';

/// Every writer, or every work: search, ages, forms and a Gujarati letter
/// index; grouped by age when nothing narrows it.
class LiteratureListScreen extends ConsumerStatefulWidget {
  const LiteratureListScreen({super.key, required this.kind});

  final LitKind kind;

  @override
  ConsumerState<LiteratureListScreen> createState() =>
      _LiteratureListScreenState();
}

class _LiteratureListScreenState extends ConsumerState<LiteratureListScreen> {
  final TextEditingController _words = TextEditingController();
  late LitFilter _filter = LitFilter(kind: widget.kind);

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  void _set(LitFilter f) {
    if (f.words != _words.text) _words.text = f.words;
    setState(() => _filter = f);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<LitEntry>> async = ref.watch(literatureProvider);
    final List<LitEntry>? all = async.value;
    final String title = widget.kind == LitKind.work
        ? l10n.litAllWorks
        : l10n.litAllWriters;
    Widget body;
    if (all == null && async.hasError) {
      body = Center(
        child: GSEmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.homeLoadError,
          action: OutlinedButton(
            onPressed: () => ref.invalidate(literatureProvider),
            child: Text(l10n.homeRetry),
          ),
        ),
      );
    } else if (all == null) {
      body = Center(child: GSGarbaLoader(semanticsLabel: l10n.commonLoading));
    } else {
      body = _list(all);
    }
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );
  }

  Widget _list(List<LitEntry> all) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<LitEntry> ofThisKind = ofKind(all, widget.kind);
    final List<LitEntry> shown = ofThisKind.where(_filter.matches).toList();
    final Set<String> letters = <String>{
      for (final LitEntry e in ofThisKind) ?initialOf(e.title.gu),
    };
    final List<LitEra> eras = <LitEra>[
      for (final LitEra e in LitEra.values)
        if (ofThisKind.any((LitEntry x) => x.era == e)) e,
    ];
    final List<LitFamily> families = <LitFamily>[
      for (final LitFamily f in LitFamily.values)
        if (ofThisKind.any(
          (LitEntry x) => x.info.forms.any((LitForm y) => y.family == f),
        ))
          f,
    ];
    const EdgeInsets side = EdgeInsets.symmetric(
      horizontal: AppSpacing.screenHorizontal,
    );
    final bool grouped = _filter.isEmpty;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(
        top: AppSpacing.sm,
        bottom: AppSpacing.xxl,
      ),
      children: <Widget>[
        Padding(
          padding: side,
          child: TextField(
            controller: _words,
            textInputAction: TextInputAction.search,
            onChanged: (String v) =>
                setState(() => _filter = _filter.copyWith(words: v)),
            decoration: InputDecoration(
              hintText: l10n.litSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _filter.words.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.litSearchClear,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => _set(_filter.copyWith(words: '')),
                    ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: side,
          child: Row(
            children: <Widget>[
              if (eras.length > 1)
                GSMenuChip<LitEra>(
                  icon: Icons.timeline_rounded,
                  title: l10n.litFilterAge,
                  value: _filter.era,
                  options: eras,
                  labelOf: (LitEra e) => e.title(l10n),
                  onChanged: (LitEra? e) =>
                      _set(_filter.copyWith(era: () => e)),
                ),
              const SizedBox(width: AppSpacing.xs),
              if (families.length > 1)
                GSMenuChip<LitFamily>(
                  icon: Icons.category_outlined,
                  title: l10n.litFilterForm,
                  value: _filter.family,
                  options: families,
                  labelOf: (LitFamily f) => f.label(l10n),
                  onChanged: (LitFamily? f) =>
                      _set(_filter.copyWith(family: () => f)),
                ),
            ],
          ),
        ),
        if (letters.length > 3) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          _LetterIndex(
            letters: letters,
            chosen: _filter.letter,
            onChosen: (String? l) => _set(_filter.copyWith(letter: () => l)),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        if (shown.isEmpty)
          Padding(
            padding: side,
            child: Column(
              children: <Widget>[
                Text(
                  l10n.litNoMatch,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
                TextButton(
                  onPressed: () => _set(LitFilter(kind: widget.kind)),
                  child: Text(l10n.danceClearFilters),
                ),
              ],
            ),
          )
        else if (grouped)
          for (final MapEntry<LitEra?, List<LitEntry>> g in groupByEra(
            shown,
          ).entries) ...<Widget>[
            Padding(
              padding: side.copyWith(top: AppSpacing.md, bottom: AppSpacing.xs),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 26,
                    decoration: BoxDecoration(
                      color: g.key?.ink ?? AppColors.mutedBrown,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        g.key == null
                            ? l10n.litUndated
                            : '${g.key!.title(l10n)}  ·  ${g.key!.years(l10n)}',
                        style: AppTextStyles.heritageH3.copyWith(
                          color: g.key?.ink ?? AppColors.mutedBrown,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    '${g.value.length}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
            for (final LitEntry e in g.value)
              Padding(
                padding: side,
                child: LitTile(entry: e),
              ),
          ]
        else
          for (final LitEntry e in shown)
            Padding(
              padding: side,
              child: LitTile(entry: e),
            ),
      ],
    );
  }
}

/// A row of Gujarati letters; only those that begin a name are offered.
class _LetterIndex extends StatelessWidget {
  const _LetterIndex({
    required this.letters,
    required this.chosen,
    required this.onChosen,
  });

  final Set<String> letters;
  final String? chosen;
  final ValueChanged<String?> onChosen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        children: <Widget>[
          for (final String l in gujaratiLetters)
            if (letters.contains(l))
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Semantics(
                  button: true,
                  selected: chosen == l,
                  label: l10n.litIndexLetter(l),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => onChosen(chosen == l ? null : l),
                    child: ExcludeSemantics(
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: chosen == l
                              ? AppColors.maroon
                              : AppColors.warmWhite,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          l,
                          style: TextStyle(
                            fontFamily: AppFontFamilies.serifGujarati,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: chosen == l
                                ? AppColors.warmWhite
                                : AppColors.deepBrown,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
