import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/featured_item.dart';
import '../router/app_routes.dart';
import '../theme/app_spacing.dart';
import 'gs_section_header.dart';
import 'gs_summary_card.dart';

/// A titled horizontal row of summary cards with optional action button.
class GSFeaturedSection extends StatelessWidget {
  const GSFeaturedSection({
    super.key,
    required this.title,
    required this.items,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final List<FeaturedItem> items;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: GSSummaryCard.heightOf(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final FeaturedItem item = items[index];
              final String? route = AppRoutes.featuredItem(item);
              return GSSummaryCard(
                title: item.title.resolve(locale),
                subtitle: item.subtitle?.resolve(locale),
                imageUrl: item.imageUrl,
                onTap: route == null ? null : () => context.push(route),
              );
            },
          ),
        ),
      ],
    );
  }
}
