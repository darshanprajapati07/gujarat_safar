import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/motifs/garba_loader.dart';
import '../../../core/widgets/motifs/toran.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/localized_text.dart';
import '../../../models/trip.dart';
import '../../journey/domain/yatra_finder.dart';
import '../../journey/presentation/yatra_finder_screen.dart'
    show finderPlacesProvider;
import '../application/stop_facts_provider.dart';
import '../application/trip_ai.dart';
import '../application/trips_controller.dart';
import '../domain/ai_plan.dart';
import '../domain/trip_checks.dart';

AiLang aiLangOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'en'
    ? AiLang.en
    : AiLang.gu;

String _english(LocalizedText t) =>
    (t.en?.trim().isNotEmpty ?? false) ? t.en! : t.gu;

AiPlace aiPlaceOfStop(TripStop s, StopFacts f) =>
    AiPlace(id: s.id, name: _english(s.title), facts: f);

AiPlace aiPlaceOfFinder(FinderPlace p) =>
    AiPlace(id: p.id, name: _english(p.title), facts: p.facts);

/// What the app does when the AI doesn't answer.
enum AiFallback { planned, unchanged, nearest }

/// Why the AI didn't answer, and what the app did instead.
String aiMissText(
  AppLocalizations l10n,
  AiMiss miss, [
  AiFallback then = AiFallback.planned,
]) {
  if (then == AiFallback.planned) {
    return switch (miss) {
      AiMiss.off => l10n.aiOff,
      AiMiss.limit => l10n.aiLimit(aiCallsPerDay),
      AiMiss.failed => l10n.aiFailed,
    };
  }
  final String why = switch (miss) {
    AiMiss.off => l10n.aiWhyOff,
    AiMiss.limit => l10n.aiWhyLimit(aiCallsPerDay),
    AiMiss.failed => l10n.aiWhyFailed,
  };
  final String next = then == AiFallback.unchanged
      ? l10n.aiThenUnchanged
      : l10n.aiThenNearest;
  return '$why $next';
}

/// Shows the garba loader while [work] runs.
Future<T> withAiProgress<T>(BuildContext context, Future<T> work) async {
  final NavigatorState nav = Navigator.of(context, rootNavigator: true);
  bool open = true;
  // Not awaited: closed below once the work is done.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => const _AiThinking(),
  ).then((_) => open = false);
  try {
    return await work;
  } finally {
    if (open && nav.mounted) nav.pop();
  }
}

class _AiThinking extends StatelessWidget {
  const _AiThinking();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: AppColors.warmWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const GSToran(height: 24),
              const SizedBox(height: AppSpacing.md),
              GSGarbaLoader(size: 84, semanticsLabel: l10n.aiThinking),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.aiThinking,
                textAlign: TextAlign.center,
                style: AppTextStyles.h3.copyWith(color: AppColors.maroon),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.aiThinkingSub,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small "AI" mark next to AI-written text.
class AiBadge extends StatelessWidget {
  const AiBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.gold.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(Icons.auto_awesome, size: 12, color: AppColors.terracotta),
        const SizedBox(width: 3),
        Text(
          AppLocalizations.of(context).aiMark,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.terracotta,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// The AI's note for one day, if there is one for the day as it is now.
class AiDayNote extends ConsumerWidget {
  const AiDayNote({super.key, required this.trip, required this.day});

  final Trip trip;
  final int day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(aiDayNotesProvider);
    final String? note = ref.read(aiDayNotesProvider.notifier).noteFor(
      trip.id,
      <String>[for (final TripStop s in trip.days[day]) s.id],
    );
    if (note == null || note.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const AiBadge(),
          const SizedBox(height: 4),
          Text(
            note,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.deepBrown),
          ),
        ],
      ),
    );
  }
}

Widget _skippedList(
  AppLocalizations l10n,
  Map<String, String> skipped,
  String Function(String id) name,
) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: <Widget>[
    const SizedBox(height: AppSpacing.sm),
    Text(
      l10n.aiLeftOut,
      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
    ),
    for (final MapEntry<String, String> e in skipped.entries)
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          e.value.isEmpty ? '• ${name(e.key)}' : '• ${name(e.key)}: ${e.value}',
          style: AppTextStyles.bodySmall,
        ),
      ),
  ],
);

/// Makes a trip from the finder's picked places: the AI plans it, or the
/// app's own planner when the AI can't. Returns the plan used, as stops.
Future<({List<List<TripStop>> days, AiPlan? ai, AiMiss? miss})> planFinderTrip(
  BuildContext context,
  WidgetRef ref, {
  required List<FinderPlace> picked,
  required int days,
  required int month,
  ({double lat, double lng})? from,
  String? fromName,
}) async {
  final AiLang lang = aiLangOf(context);
  final AiResult<AiPlan> r = await withAiProgress(
    context,
    ref
        .read(tripAiProvider)
        .plan(
          places: <AiPlace>[
            for (final FinderPlace p in picked) aiPlaceOfFinder(p),
          ],
          days: days,
          month: month,
          from: from == null
              ? null
              : (lat: from.lat, lng: from.lng, name: fromName ?? ''),
          lang: lang,
        ),
  );
  final AiPlan? plan = r.value;
  if (plan == null) {
    return (
      days: planDays(picked, days: days, from: from),
      ai: null,
      miss: r.miss,
    );
  }
  final Map<String, FinderPlace> byId = <String, FinderPlace>{
    for (final FinderPlace p in picked) p.id: p,
  };
  return (
    days: <List<TripStop>>[
      for (final List<String> d in plan.days)
        <TripStop>[for (final String id in d) byId[id]!.toStop()],
    ],
    ai: plan,
    miss: null,
  );
}

/// After a trip is made: says the AI planned it (with its summary and the
/// places it left out) or that the app's planner was used.
Future<void> showPlanOutcome(
  BuildContext context, {
  required AiPlan? ai,
  required AiMiss? miss,
  required String Function(String id) name,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (ai == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(aiMissText(l10n, miss ?? AiMiss.failed))),
    );
    return;
  }
  if (ai.summary.isEmpty && ai.skipped.isEmpty) return;
  await showDialog<void>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      backgroundColor: AppColors.warmWhite,
      title: Row(
        children: <Widget>[
          Expanded(child: Text(l10n.aiReadyTitle)),
          const AiBadge(),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (ai.summary.isNotEmpty) Text(ai.summary),
            if (ai.skipped.isNotEmpty) _skippedList(l10n, ai.skipped, name),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.aiCheckNote,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        FilledButton(
          onPressed: () => Navigator.pop(context),
          style: FilledButton.styleFrom(backgroundColor: AppColors.maroon),
          child: Text(l10n.aiOpenTrip),
        ),
      ],
    ),
  );
}

/// The trip's stops that the AI can plan (they have map facts), and the
/// rest, which keep their day.
({List<AiPlace> places, Map<String, TripStop> stops, List<List<TripStop>> rest})
_splitTrip(Trip trip, Map<String, StopFacts> facts) {
  final List<AiPlace> places = <AiPlace>[];
  final Map<String, TripStop> stops = <String, TripStop>{};
  final List<List<TripStop>> rest = <List<TripStop>>[];
  for (final List<TripStop> d in trip.days) {
    final List<TripStop> other = <TripStop>[];
    for (final TripStop s in d) {
      final StopFacts? f = facts[s.id];
      if (s.kind == TripStopKind.culture &&
          f != null &&
          f.hasPoint &&
          !stops.containsKey(s.id)) {
        places.add(aiPlaceOfStop(s, f));
        stops[s.id] = s;
      } else {
        other.add(s);
      }
    }
    rest.add(other);
  }
  return (places: places, stops: stops, rest: rest);
}

/// "Rearrange with AI": the AI reorders and rebalances the trip's places;
/// the user sees the new plan and accepts it or keeps theirs.
Future<void> rearrangeTripWithAi(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final AiLang lang = aiLangOf(context);
  final Map<String, StopFacts> facts = await ref.read(stopFactsProvider.future);
  if (!context.mounted) return;
  final ({
    List<AiPlace> places,
    Map<String, TripStop> stops,
    List<List<TripStop>> rest,
  })
  split = _splitTrip(trip, facts);
  if (split.places.length < 2) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.aiNeedPlaces)));
    return;
  }
  final AiResult<AiPlan> r = await withAiProgress(
    context,
    ref
        .read(tripAiProvider)
        .plan(
          places: split.places,
          days: trip.days.length,
          month: trip.startDate?.month,
          lang: lang,
          rearrange: true,
          currentDays: <List<String>>[
            for (final List<TripStop> d in trip.days)
              <String>[
                for (final TripStop s in d)
                  if (split.stops.containsKey(s.id)) s.id,
              ],
          ],
          fixedStops: <AiFixedStop>[
            for (int d = 0; d < split.rest.length; d++)
              for (final TripStop s in split.rest[d])
                (
                  day: d,
                  name: _english(s.title),
                  location: s.location == null ? null : _english(s.location!),
                ),
          ],
        ),
  );
  final AiPlan? plan = r.value;
  if (!context.mounted) return;
  if (plan == null) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          aiMissText(l10n, r.miss ?? AiMiss.failed, AiFallback.unchanged),
        ),
      ),
    );
    return;
  }
  // Stops the AI doesn't plan (food, stalls…) stay on their day.
  final int n = trip.days.length;
  final List<List<TripStop>> next = <List<TripStop>>[
    for (int d = 0; d < n; d++)
      <TripStop>[
        if (d < plan.days.length)
          for (final String id in plan.days[d]) split.stops[id]!,
        ...split.rest[d],
      ],
  ];
  String name(String id) =>
      split.stops[id]?.title.resolve(Localizations.localeOf(context)) ?? id;
  List<List<String>> ids(List<List<TripStop>> days) => <List<String>>[
    for (final List<TripStop> d in days)
      <String>[for (final TripStop s in d) s.id],
  ];
  final List<List<String>> before = ids(trip.days);
  final List<List<String>> after = ids(next);
  bool sameDay(int d) =>
      d < before.length && before[d].join(',') == after[d].join(',');
  final bool unchanged = <int>[for (int d = 0; d < after.length; d++) d]
      .every(sameDay);
  final double? kmBefore = planKm(before, facts);
  final double? kmAfter = planKm(after, facts);
  final int saved = kmBefore == null || kmAfter == null
      ? 0
      : (kmBefore - kmAfter).round();
  // What really changed, worked out by the app (the AI's own summary can
  // describe changes it didn't make).
  int? dayOf(List<List<String>> days, String id) {
    for (int d = 0; d < days.length; d++) {
      if (days[d].contains(id)) return d;
    }
    return null;
  }

  final List<String> changes = <String>[
    for (final String id in split.stops.keys)
      if (dayOf(before, id) != null &&
          dayOf(after, id) != null &&
          dayOf(before, id) != dayOf(after, id))
        l10n.aiMoved(name(id), dayOf(before, id)! + 1, dayOf(after, id)! + 1),
    for (int d = 0; d < after.length; d++)
      if (!sameDay(d) &&
          d < before.length &&
          (List<String>.of(before[d])..sort()).join(',') ==
              (List<String>.of(after[d])..sort()).join(','))
        l10n.aiReordered(d + 1),
  ];
  final String verdict = unchanged
      ? l10n.aiRearrangeSame
      : saved >= 5
      ? l10n.aiRearrangeSaves(saved)
      : l10n.aiRearrangeBetterOrder;
  final bool yes =
      await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          backgroundColor: AppColors.warmWhite,
          title: Row(
            children: <Widget>[
              Expanded(child: Text(l10n.aiRearrangeTitle)),
              const AiBadge(),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: (unchanged ? AppColors.green : AppColors.gold)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        unchanged
                            ? Icons.verified_outlined
                            : Icons.alt_route_outlined,
                        color: unchanged
                            ? AppColors.green
                            : AppColors.terracotta,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          verdict,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (changes.isNotEmpty) ...<Widget>[
                  Text(
                    l10n.aiWhatChanged,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (final String c in changes)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('• $c', style: AppTextStyles.bodySmall),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                ] else if (unchanged && plan.summary.isNotEmpty) ...<Widget>[
                  // Nothing changed: the AI's reason why the plan is good.
                  Text(plan.summary),
                  const SizedBox(height: AppSpacing.sm),
                ],
                for (int d = 0; d < next.length; d++)
                  if (next[d].isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                l10n.tripDay(d + 1),
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.maroon,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (!unchanged && !sameDay(d)) ...<Widget>[
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  l10n.aiChanged,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.terracotta,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            <String>[
                              for (final TripStop s in next[d])
                                s.title.resolve(
                                  Localizations.localeOf(context),
                                ),
                            ].join(' → '),
                            style: AppTextStyles.bodySmall,
                          ),
                          if (d < plan.notes.length && plan.notes[d].isNotEmpty)
                            Text(
                              plan.notes[d],
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                        ],
                      ),
                    ),
                if (plan.skipped.isNotEmpty)
                  _skippedList(l10n, plan.skipped, name),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.aiCheckNote,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.aiKeepMine),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.maroon),
              child: Text(l10n.aiUseThis),
            ),
          ],
        ),
      ) ??
      false;
  if (!yes) return;
  await ref.read(tripsProvider.notifier).setDays(trip.id, next);
  await ref.read(aiDayNotesProvider.notifier).setAll(trip.id, <List<String>>[
    for (final List<TripStop> d in next)
      <String>[for (final TripStop s in d) s.id],
  ], plan.notes);
}

/// "Day notes with AI": a short note for each day, keeping the plan.
Future<void> writeDayNotesWithAi(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final AiLang lang = aiLangOf(context);
  final Map<String, StopFacts> facts = await ref.read(stopFactsProvider.future);
  if (!context.mounted) return;
  final List<List<AiPlace>> days = <List<AiPlace>>[
    for (final List<TripStop> d in trip.days)
      <AiPlace>[
        for (final TripStop s in d)
          aiPlaceOfStop(s, facts[s.id] ?? const StopFacts()),
      ],
  ];
  if (days.every((List<AiPlace> d) => d.isEmpty)) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.aiNeedPlaces)));
    return;
  }
  final AiResult<List<String>> r = await withAiProgress(
    context,
    ref
        .read(tripAiProvider)
        .notes(days: days, month: trip.startDate?.month, lang: lang),
  );
  final List<String>? notes = r.value;
  if (notes == null) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          aiMissText(l10n, r.miss ?? AiMiss.failed, AiFallback.unchanged),
        ),
      ),
    );
    return;
  }
  await ref.read(aiDayNotesProvider.notifier).setAll(trip.id, <List<String>>[
    for (final List<TripStop> d in trip.days)
      <String>[for (final TripStop s in d) s.id],
  ], notes);
  messenger.showSnackBar(SnackBar(content: Text(l10n.aiNotesDone)));
}

/// "Ideas for free time": 1-3 nearby places for a day, from the app's own
/// places, each with an Add button.
Future<void> fillDayWithAi(
  BuildContext context,
  WidgetRef ref,
  Trip trip,
  int day,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final AiLang lang = aiLangOf(context);
  final Map<String, StopFacts> facts = await ref.read(stopFactsProvider.future);
  final List<FinderPlace> all = await ref.read(finderPlacesProvider.future);
  if (!context.mounted) return;
  final int? month = trip.startDate?.add(Duration(days: day)).month;
  final List<AiPlace> dayPlaces = <AiPlace>[
    for (final TripStop s in trip.days[day])
      if (facts[s.id]?.hasPoint ?? false) aiPlaceOfStop(s, facts[s.id]!),
  ];
  final Map<String, FinderPlace> byId = <String, FinderPlace>{
    for (final FinderPlace p in all) p.id: p,
  };
  final List<AiPlace> candidates = nearbyCandidates(
    day: dayPlaces,
    all: <AiPlace>[for (final FinderPlace p in all) aiPlaceOfFinder(p)],
    inTrip: <String>{
      for (final List<TripStop> d in trip.days)
        for (final TripStop s in d) s.id,
    },
    month: month,
  );
  if (candidates.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.aiNoNearby)));
    return;
  }
  final AiResult<Map<String, String>> r = await withAiProgress(
    context,
    ref
        .read(tripAiProvider)
        .fill(day: dayPlaces, candidates: candidates, month: month, lang: lang),
  );
  if (!context.mounted) return;
  Map<String, String>? picks = r.value;
  final AiMiss? miss = r.miss;
  // Without the AI, the app's own pick: the nearest three.
  picks ??= <String, String>{
    for (final AiPlace c in candidates.take(3)) c.id: '',
  };
  final Map<String, String> shown = picks;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.warmWhite,
    showDragHandle: true,
    builder: (BuildContext context) => _FillSheet(
      trip: trip,
      day: day,
      picks: shown,
      byId: byId,
      note: miss == null ? null : aiMissText(l10n, miss, AiFallback.nearest),
    ),
  );
}

class _FillSheet extends ConsumerStatefulWidget {
  const _FillSheet({
    required this.trip,
    required this.day,
    required this.picks,
    required this.byId,
    this.note,
  });

  final Trip trip;
  final int day;
  final Map<String, String> picks;
  final Map<String, FinderPlace> byId;
  final String? note;

  @override
  ConsumerState<_FillSheet> createState() => _FillSheetState();
}

class _FillSheetState extends ConsumerState<_FillSheet> {
  final Set<String> _added = <String>{};

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.aiFillTitle(widget.day + 1),
                    style: AppTextStyles.h3,
                  ),
                ),
                if (widget.note == null) const AiBadge(),
              ],
            ),
            if (widget.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  widget.note!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            for (final MapEntry<String, String> e in widget.picks.entries)
              if (widget.byId[e.key] != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.place_outlined,
                    color: AppColors.terracotta,
                  ),
                  title: Text(widget.byId[e.key]!.title.resolve(locale)),
                  subtitle: e.value.isEmpty ? null : Text(e.value),
                  trailing: _added.contains(e.key)
                      ? const Icon(Icons.check_circle, color: AppColors.green)
                      : TextButton(
                          onPressed: () async {
                            await ref
                                .read(tripsProvider.notifier)
                                .addStop(
                                  widget.trip.id,
                                  widget.byId[e.key]!.toStop(),
                                  day: widget.day,
                                );
                            setState(() => _added.add(e.key));
                          },
                          child: Text(l10n.aiAdd),
                        ),
                ),
          ],
        ),
      ),
    );
  }
}
