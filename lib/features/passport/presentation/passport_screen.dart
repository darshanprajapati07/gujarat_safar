import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/presentation/category_presentation.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/culture_category.dart';
import '../../../models/region.dart';
import '../../auth/application/auth_controller.dart';
import '../../explore/presentation/region_presentation.dart';
import '../../journey/presentation/journey_map_layout.dart';
import '../../profile/application/profile_name_controller.dart';
import '../../profile/application/user_profile_providers.dart';
import '../application/passport_provider.dart';
import '../domain/passport.dart';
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

    void share() => SharePlus.instance.share(
      ShareParams(
        text: l10n.passportShare(
          p.stampCount,
          p.regions.length,
          p.traditions.length,
          p.visits.length,
        ),
      ),
    );

    Widget section(String title, {String? trailing}) => Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.md,
      ),
      child: Semantics(
        header: true,
        child: Row(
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
      ),
    );

    final List<CultureCategory> stamped = <CultureCategory>[
      for (final CultureCategory c in stampCategories)
        if (p.traditionsIn(c).isNotEmpty) c,
    ];
    final List<CultureCategory> toFind = <CultureCategory>[
      for (final CultureCategory c in stampCategories)
        if (p.traditionsIn(c).isEmpty) c,
    ];
    final List<Widget> traditionGroups = <Widget>[
      for (final CultureCategory c in stamped)
        _TraditionGroup(
          label: c.label(l10n),
          color: c.accent,
          icon: c.icon,
          stamps: p.traditionsIn(c),
        ),
      if (p.otherTraditions.isNotEmpty)
        _TraditionGroup(
          label: l10n.passportOther,
          color: AppColors.maroon,
          icon: Icons.auto_awesome_outlined,
          stamps: p.otherTraditions,
        ),
      // Categories with no stamp yet, together: each opens its category.
      if (toFind.isNotEmpty) ...<Widget>[
        Text(
          l10n.passportStillToFind,
          style: AppTextStyles.title.copyWith(color: AppColors.mutedBrown),
        ),
        const SizedBox(height: AppSpacing.sm),
        _StampWrap(
          children: <Widget>[
            for (final CultureCategory c in toFind)
              _StampTile(
                label: c.label(l10n),
                onTap: () => context.go(AppRoutes.exploreCategory(c)),
                painter: EmptyStampPainter(c.accent),
                tilt: 0,
                semantics: l10n.passportDiscover(c.label(l10n)),
                muted: true,
              ),
          ],
        ),
      ],
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.passportTitle),
        actions: <Widget>[
          if (!p.isEmpty)
            IconButton(
              tooltip: l10n.share,
              icon: const Icon(Icons.share_outlined),
              onPressed: share,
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
          if (p.isEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.passportEmpty, style: AppTextStyles.body),
          ],
          section(
            l10n.passportRegions,
            trailing: '${p.regions.length} / ${Region.values.length}',
          ),
          _Visas(passport: p),
          section(l10n.passportTraditions, trailing: '${p.traditions.length}'),
          ...traditionGroups,
          section(l10n.passportVisits, trailing: '${p.visits.length}'),
          if (p.visits.isEmpty)
            Text(
              l10n.passportVisitsEmpty,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.mutedBrown,
              ),
            )
          else
            _StampWrap(
              children: <Widget>[
                for (final Stamp s in p.visits)
                  _StampTile(
                    label: s.title.resolve(locale),
                    onTap: () => context.push(AppRoutes.cultureItem(s.id)),
                    painter: VisitStampPainter(
                      color: AppColors.green,
                      date: _stampDate(context, s.earnedOn),
                      seed: stampSeed(s.id),
                    ),
                    tilt: stampTilt(s.id),
                    semantics:
                        '${s.title.resolve(locale)}, '
                        '${_stampDate(context, s.earnedOn)}',
                  ),
              ],
            ),
          if (p.artisans.isNotEmpty) ...<Widget>[
            section(l10n.passportArtisans, trailing: '${p.artisans.length}'),
            _StampWrap(
              children: <Widget>[
                for (final Stamp s in p.artisans)
                  _StampTile(
                    label: s.title.resolve(locale),
                    onTap: () => context.push(AppRoutes.artisanItem(s.id)),
                    painter: TraditionStampPainter(
                      color: AppColors.blue,
                      icon: Icons.handyman_outlined,
                      date: _stampDate(context, s.earnedOn),
                      seed: stampSeed(s.id),
                    ),
                    tilt: stampTilt(s.id),
                    semantics:
                        '${s.title.resolve(locale)}, '
                        '${_stampDate(context, s.earnedOn)}',
                  ),
              ],
            ),
          ],
          section(l10n.passportMilestones),
          for (final Milestone m in p.milestones) _MilestoneRow(m: m),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.passportNote,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

/// The passport's cover: maroon cloth with a gold border, the holder's name
/// and the count of stamps.
class _Cover extends ConsumerWidget {
  const _Cover({required this.passport});

  final Passport passport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final User? user = ref.watch(currentUserProvider);
    final String? local = ref.watch(profileNameProvider);
    final String? profileName = ref.watch(userProfileProvider).value?.fullName;
    final String name =
        profileName ??
        (user?.displayName?.isNotEmpty == true
            ? user!.displayName!
            : (local?.isNotEmpty == true ? local! : l10n.passportHolder));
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
      childAspectRatio: scale > 1.4 ? 2.6 : 1.55,
      children: <Widget>[
        for (final Region r in Region.values)
          _Visa(
            region: r,
            date: passport.regions[r],
            label: r.label(l10n),
            entry: l10n.passportEntry,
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
  });

  final Region region;
  final DateTime? date;
  final String label;
  final String entry;

  @override
  Widget build(BuildContext context) {
    final String? when = date == null ? null : _stampDate(context, date!);
    final double tilt = date == null ? 0 : stampTilt(region.name) * 0.5;
    return Semantics(
      button: true,
      label: when == null ? label : '$label, $entry, $when',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.go(AppRoutes.exploreRegion(region)),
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
    );
  }
}

class _TraditionGroup extends StatelessWidget {
  const _TraditionGroup({
    required this.label,
    required this.color,
    required this.icon,
    required this.stamps,
  });

  final String label;
  final Color color;
  final IconData icon;
  final List<Stamp> stamps;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.title.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _StampWrap(
            children: <Widget>[
              for (final Stamp s in stamps)
                _StampTile(
                  label: s.title.resolve(locale),
                  onTap: () => context.push(AppRoutes.cultureItem(s.id)),
                  painter: TraditionStampPainter(
                    color: color,
                    icon: icon,
                    date: _stampDate(context, s.earnedOn),
                    seed: stampSeed(s.id),
                  ),
                  tilt: stampTilt(s.id),
                  semantics:
                      '${s.title.resolve(locale)}, ${_stampDate(context, s.earnedOn)}',
                ),
            ],
          ),
        ],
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
    this.muted = false,
  });

  static const double size = 92;

  final String label;
  final VoidCallback onTap;
  final CustomPainter painter;
  final double tilt;
  final String semantics;
  final bool muted;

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
                    color: muted ? AppColors.mutedBrown : AppColors.deepBrown,
                    fontWeight: muted ? FontWeight.w400 : FontWeight.w600,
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

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({required this.m});

  final Milestone m;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = switch (m.kind) {
      MilestoneKind.firstStamp => l10n.msFirstStamp,
      MilestoneKind.threeRegions => l10n.msThreeRegions,
      MilestoneKind.allRegions => l10n.msAllRegions,
      MilestoneKind.fiveTraditions => l10n.msFiveTraditions,
      MilestoneKind.tenTraditions => l10n.msTenTraditions,
      MilestoneKind.everyCategory => l10n.msEveryCategory,
      MilestoneKind.firstVisit => l10n.msFirstVisit,
      MilestoneKind.fiveVisits => l10n.msFiveVisits,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: AppDecorations.card(),
        child: Row(
          children: <Widget>[
            Icon(
              m.earned
                  ? Icons.workspace_premium
                  : Icons.workspace_premium_outlined,
              color: m.earned ? AppColors.gold : AppColors.border,
              size: 30,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: m.earned
                          ? AppColors.deepBrown
                          : AppColors.mutedBrown,
                    ),
                  ),
                  if (!m.earned) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxs),
                    LinearProgressIndicator(
                      value: m.goal == 0 ? 0 : m.progress / m.goal,
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(2),
                      color: AppColors.maroon,
                      backgroundColor: AppColors.lightMaroon,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              m.earned
                  ? l10n.passportEarned
                  : l10n.passportProgress(m.progress, m.goal),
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
