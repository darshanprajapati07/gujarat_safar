import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/region.dart';
import '../../../models/trip.dart';
import '../../trips/presentation/add_to_trip.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../journey/presentation/journey_map_layout.dart';
import '../application/passport_provider.dart';
import '../domain/passport.dart';
import 'passport_card.dart';
import 'passport_holder.dart';
import 'stamp_painters.dart';

/// Ink colour for a region's visa. The map's gold is too light for ink.
Color visaInk(Region r) {
  final Color c = GujaratMapGeometry.marks[r]!.color;
  return c == AppColors.gold ? const Color(0xFF8A6A12) : c;
}

String _stampDate(BuildContext context, DateTime d) {
  final String l = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat('d MMM yy', l).format(d).toUpperCase();
  } catch (_) {
    return DateFormat('d MMM yy').format(d).toUpperCase();
  }
}

class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final Passport p = ref.watch(passportProvider);

    Widget section(String title, {String? trailing, String? sub}) => Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.md,
      ),
      child: Semantics(
        header: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(title, style: AppTextStyles.heritageH2)),
                if (trailing != null)
                  Text(
                    trailing,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
              ],
            ),
            if (sub != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                sub,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    Widget postmarks(List<Stamp> stamps, Color color) => _StampWrap(
      children: <Widget>[
        for (final Stamp s in stamps)
          _StampTile(
            label: s.title.resolve(locale),
            onTap: () => context.push(AppRoutes.cultureItem(s.id)),
            painter: VisitStampPainter(
              color: color,
              date: _stampDate(context, s.earnedOn),
              seed: stampSeed(s.id),
              remembered: !s.checkedIn,
            ),
            tilt: stampTilt(s.id),
            semantics:
                '${s.title.resolve(locale)}, '
                '${_stampDate(context, s.earnedOn)}, '
                '${s.checkedIn ? l10n.stampKindGold : l10n.stampKindMemory}',
          ),
      ],
    );

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.passportTitle),
          actions: <Widget>[
            if (!p.isEmpty)
              IconButton(
                tooltip: l10n.share,
                icon: const Icon(Icons.share_outlined),
                onPressed: () => showPassportCard(context),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
            AppSpacing.screenHorizontal,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            _Cover(passport: p),
            const SizedBox(height: AppSpacing.lg),
            _HowItWorks(empty: p.isEmpty),
            if (p.next.isNotEmpty) ...<Widget>[
              section(l10n.passportNext, sub: l10n.passportNextSub),
              for (final NextStamp n in p.next) _NextRow(next: n),
            ],
            section(
              l10n.passportRegions,
              trailing: '${p.regions.length} / ${Region.values.length}',
              sub: l10n.passportRegionsSub,
            ),
            _Visas(passport: p),
            if (p.collections.isNotEmpty) ...<Widget>[
              section(
                l10n.passportCollections,
                trailing: '${p.completed.length} / ${p.collections.length}',
                sub: l10n.passportCollectionsSub,
              ),
              for (final CollectionProgress c in p.collections)
                _CollectionRow(progress: c),
            ],
            section(
              l10n.passportVisits,
              trailing: l10n.passportStampSplit(
                p.checkedInCount,
                p.stampCount - p.checkedInCount,
              ),
            ),
            if (p.visits.isEmpty)
              Text(
                l10n.passportVisitsEmpty,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.mutedBrown,
                ),
              )
            else ...<Widget>[
              for (final Region r in Region.values)
                if (p.visitsIn(r).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          r.label(l10n),
                          style: AppTextStyles.title.copyWith(
                            color: visaInk(r),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        postmarks(p.visitsIn(r), visaInk(r)),
                      ],
                    ),
                  ),
              if (p.visitsWithoutRegion.isNotEmpty)
                postmarks(p.visitsWithoutRegion, AppColors.green),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.passportNoteStamps,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a stamp is and how to get one. Full when the passport is empty,
/// a short reminder otherwise.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.empty});

  final bool empty;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget step(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: AppColors.maroon, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.passportHowTitle,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          step(Icons.my_location_rounded, l10n.passportHowGold),
          step(Icons.history_edu_rounded, l10n.passportHowMemory),
          if (empty) ...<Widget>[
            step(Icons.workspace_premium_outlined, l10n.passportHowSets),
            const SizedBox(height: AppSpacing.xs),
            FilledButton.icon(
              onPressed: () => context.go(AppRoutes.journey),
              icon: const Icon(Icons.route_outlined),
              label: Text(l10n.passportPlanYatra),
            ),
          ],
        ],
      ),
    );
  }
}

/// A suggested next stamp: the place, the set it helps finish, and "Add to
/// trip".
class _NextRow extends ConsumerWidget {
  const _NextRow({required this.next});

  final NextStamp next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final PassportPlace place = next.place;
    final CollectionProgress c = next.progress;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.cultureItem(place.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: place.image == null
                        ? ColoredBox(
                            color: AppColors.lightMaroon,
                            child: Icon(
                              collectionIcon(c.collection.kind),
                              color: AppColors.maroon,
                            ),
                          )
                        : GSNetworkImage(
                            url: place.image!,
                            fit: BoxFit.cover,
                            decodeWidth: 168,
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        place.title.resolve(locale),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.passportNextFor(
                          collectionName(l10n, c.collection, locale),
                          c.done + 1,
                          c.total,
                        ),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.tripAdd,
                  icon: const Icon(
                    Icons.add_location_alt_outlined,
                    color: AppColors.maroon,
                  ),
                  onPressed: () => showAddToTrip(
                    context,
                    ref,
                    TripStop(
                      kind: TripStopKind.culture,
                      id: place.id,
                      title: place.title,
                      isPlace: true,
                      image: place.image,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One collection: its progress, and a gold seal once it is complete. Opens
/// the list of its places.
class _CollectionRow extends StatelessWidget {
  const _CollectionRow({required this.progress});

  final CollectionProgress progress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final CollectionProgress c = progress;
    final String name = collectionName(l10n, c.collection, locale);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.warmWhite,
        borderRadius: AppRadius.cardBorder,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => _showCollection(context, c),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Icon(
                  c.complete
                      ? Icons.workspace_premium_rounded
                      : collectionIcon(c.collection.kind),
                  color: c.complete ? AppColors.gold : AppColors.maroon,
                  size: 30,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      LinearProgressIndicator(
                        value: c.total == 0 ? 0 : c.done / c.total,
                        minHeight: 5,
                        borderRadius: BorderRadius.circular(3),
                        color: c.complete ? AppColors.gold : AppColors.maroon,
                        backgroundColor: AppColors.lightMaroon,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  c.complete
                      ? l10n.passportEarned
                      : l10n.passportProgress(c.done, c.total),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The places of a collection, stamped ones ticked.
Future<void> _showCollection(BuildContext context, CollectionProgress c) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final Locale locale = Localizations.localeOf(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (BuildContext sheet) => FractionallySizedBox(
      heightFactor: 0.8,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: <Widget>[
          Text(
            collectionName(l10n, c.collection, locale),
            style: AppTextStyles.heritageH3,
          ),
          Text(
            l10n.passportProgress(c.done, c.total),
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final PassportPlace m in c.collection.members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                c.stamped.contains(m.id)
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                color: c.stamped.contains(m.id)
                    ? AppColors.green
                    : AppColors.border,
              ),
              title: Text(m.title.resolve(locale)),
              subtitle: m.region == null ? null : Text(m.region!.label(l10n)),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push(AppRoutes.cultureItem(m.id));
              },
            ),
        ],
      ),
    ),
  );
}

/// The passport's cover: maroon cloth with a gold border, the holder's name
/// and the count of stamps.
class _Cover extends ConsumerWidget {
  const _Cover({required this.passport});

  final Passport passport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = passportHolderName(context, ref);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: AppColors.maroon,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold, width: 1.4),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: <Widget>[
            Text(
              l10n.passportBrand,
              textAlign: TextAlign.center,
              style: AppTextStyles.overline.copyWith(
                color: AppColors.gold,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Icon(Icons.auto_awesome, color: AppColors.gold, size: 36),
            const SizedBox(height: AppSpacing.md),
            Text(
              name,
              textAlign: TextAlign.center,
              style: AppTextStyles.heritageH2.copyWith(color: AppColors.cream),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.passportStamps(passport.stampCount),
              style: AppTextStyles.body.copyWith(color: AppColors.lightGold),
            ),
            if (!passport.isEmpty)
              Text(
                l10n.passportStampSplit(
                  passport.checkedInCount,
                  passport.stampCount - passport.checkedInCount,
                ),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.lightGold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Visas extends StatelessWidget {
  const _Visas({required this.passport});

  final Passport passport;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: scale > 1.4 ? 1 : 2,
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      childAspectRatio: scale > 1.4 ? 2.2 : 1.3,
      children: <Widget>[
        for (final RegionVisa v in passport.visas)
          _Visa(
            region: v.region,
            date: v.firstVisit,
            label: v.region.label(l10n),
            entry: l10n.passportEntry,
            count: v.total == 0
                ? null
                : l10n.passportVisaCount(v.stamped, v.total),
          ),
      ],
    );
  }
}

class _Visa extends StatelessWidget {
  const _Visa({
    required this.region,
    required this.date,
    required this.label,
    required this.entry,
    this.count,
  });

  final Region region;
  final DateTime? date;
  final String label;
  final String entry;

  /// "3 of 22 places", under the visa.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final String? when = date == null ? null : _stampDate(context, date!);
    final double tilt = date == null ? 0 : stampTilt(region.name) * 0.5;
    return Semantics(
      button: true,
      label: <String>[
        label,
        if (when != null) '$entry, $when',
        ?count,
      ].join(', '),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.go(AppRoutes.exploreRegion(region)),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Transform.rotate(
                angle: tilt,
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: VisaPainter(
                      color: visaInk(region),
                      name: label,
                      entryLabel: entry,
                      date: when,
                      seed: stampSeed(region.name),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            if (count != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  count!,
                  style: AppTextStyles.caption.copyWith(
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

class _StampWrap extends StatelessWidget {
  const _StampWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.md,
    children: children,
  );
}

/// A stamp with its name underneath; opens the page it came from.
class _StampTile extends StatelessWidget {
  const _StampTile({
    required this.label,
    required this.onTap,
    required this.painter,
    required this.tilt,
    required this.semantics,
  });

  static const double size = 92;

  final String label;
  final VoidCallback onTap;
  final CustomPainter painter;
  final double tilt;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: size + 8,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              children: <Widget>[
                Transform.rotate(
                  angle: tilt,
                  child: CustomPaint(
                    painter: painter,
                    size: const Size.square(size),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.deepBrown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
