import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gs_empty_state.dart';
import '../../../core/widgets/gs_loading.dart';
import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/gs_textile_background.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/artisan_item.dart';
import '../../../models/region.dart';
import '../../explore/presentation/region_presentation.dart';
import '../application/artisan_providers.dart';
import '../../../core/widgets/motifs/kite_refresh.dart';

/// "Meet the artisans": every published artisan, filtered by region and by
/// who welcomes visits or takes orders.
class ArtisansScreen extends ConsumerStatefulWidget {
  const ArtisansScreen({super.key});

  @override
  ConsumerState<ArtisansScreen> createState() => _ArtisansScreenState();
}

class _ArtisansScreenState extends ConsumerState<ArtisansScreen> {
  Region? _region;
  bool _visits = false;
  bool _orders = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<ArtisanItem>> all = ref.watch(
      artisanDirectoryProvider,
    );

    return GSTextileBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.artisansTitle)),
        body: all.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: Semantics(
              container: true,
              label: l10n.commonLoading,
              child: const Column(
                children: <Widget>[
                  GSLoading(height: 96),
                  SizedBox(height: AppSpacing.sm),
                  GSLoading(height: 96),
                ],
              ),
            ),
          ),
          error: (Object e, StackTrace st) => Center(
            child: GSEmptyState(
              icon: Icons.cloud_off_outlined,
              title: l10n.homeLoadError,
              action: OutlinedButton(
                onPressed: () => ref.invalidate(artisanDirectoryProvider),
                child: Text(l10n.homeRetry),
              ),
            ),
          ),
          data: (List<ArtisanItem> artisans) {
            if (artisans.isEmpty) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: GSEmptyState(
                    icon: Icons.handyman_outlined,
                    title: l10n.artisansEmptyTitle,
                    message: l10n.artisansEmptyBody,
                  ),
                ),
              );
            }
            final Set<Region> regions = <Region>{
              for (final ArtisanItem a in artisans)
                if (a.region != null) a.region!,
            };
            final List<ArtisanItem> shown = artisans
                .where(
                  (ArtisanItem a) =>
                      (_region == null || a.region == _region) &&
                      (!_visits || a.offersVisits) &&
                      (!_orders || a.takesOrders),
                )
                .toList();
            return GSKiteRefresh(
              semanticsLabel: l10n.commonLoading,
              onRefresh: () => ref.refresh(artisanDirectoryProvider.future),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  Text(
                    l10n.artisansSubtitle,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBrown,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        _chip(
                          l10n.artisansFilterAll,
                          _region == null,
                          () => setState(() => _region = null),
                        ),
                        for (final Region r in Region.values)
                          if (regions.contains(r))
                            _chip(
                              r.label(l10n),
                              _region == r,
                              () => setState(() => _region = r),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: <Widget>[
                      FilterChip(
                        avatar: const Icon(Icons.storefront_outlined, size: 18),
                        label: Text(l10n.artisansFilterVisits),
                        selected: _visits,
                        onSelected: (bool v) => setState(() => _visits = v),
                      ),
                      FilterChip(
                        avatar: const Icon(
                          Icons.design_services_outlined,
                          size: 18,
                        ),
                        label: Text(l10n.artisansFilterOrders),
                        selected: _orders,
                        onSelected: (bool v) => setState(() => _orders = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.artisansCount(shown.length),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.maroon,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xl,
                      ),
                      child: Text(
                        l10n.artisansNoMatch,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ),
                  for (final ArtisanItem a in shown) ...<Widget>[
                    ArtisanCard(item: a),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

/// An artisan in a list: photo, name, craft, place and what they offer.
class ArtisanCard extends StatelessWidget {
  const ArtisanCard({super.key, required this.item});

  final ArtisanItem item;

  static const double _photo = 72;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String? craft = item.craft?.resolve(locale);
    final String? place = item.location?.resolve(locale);
    final String? photo = item.photoUrl;
    final int dpr = MediaQuery.devicePixelRatioOf(context).ceil();
    final List<(IconData, String)> offers = <(IconData, String)>[
      if (item.offersVisits) (Icons.storefront_outlined, l10n.supportVisits),
      if (item.takesOrders)
        (Icons.design_services_outlined, l10n.supportOrders),
      if (item.shipsIndia) (Icons.local_shipping_outlined, l10n.supportShips),
    ];

    return DecoratedBox(
      decoration: AppDecorations.card(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.cardBorder,
          onTap: () => context.push(AppRoutes.artisanItem(item.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: _photo,
                    child: photo == null
                        ? const ColoredBox(
                            color: AppColors.lightMaroon,
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.maroon,
                              size: 32,
                            ),
                          )
                        : GSNetworkImage(
                            url: photo,
                            decodeWidth: (_photo * dpr).round(),
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.name.resolve(locale),
                        style: AppTextStyles.title,
                      ),
                      if (craft != null)
                        Text(
                          craft,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.maroon,
                          ),
                        ),
                      if (place != null)
                        Text(
                          place,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      if (offers.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.xxs),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xxs,
                          children: <Widget>[
                            for (final (IconData icon, String label) in offers)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(icon, size: 14, color: AppColors.green),
                                  const SizedBox(width: 4),
                                  Text(
                                    label,
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.green,
                                    ),
                                  ),
                                ],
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
      ),
    );
  }
}
