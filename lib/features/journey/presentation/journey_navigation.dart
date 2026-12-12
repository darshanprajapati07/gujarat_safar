import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/journey_entry.dart';
import '../../../models/region.dart';

/// The page a journey entry opens, or `null` if it can't be resolved.
String? journeyRoute(JourneyEntry entry) {
  switch (entry.kind) {
    case JourneyKind.region:
      final Region? region = Region.values.asNameMap()[entry.id];
      return region == null ? null : AppRoutes.exploreRegion(region);
    case JourneyKind.culture:
      return AppRoutes.cultureItem(entry.id);
    case JourneyKind.artisan:
      return AppRoutes.artisanItem(entry.id);
    case JourneyKind.story:
      return AppRoutes.storyItem(entry.id);
    case JourneyKind.video:
      return AppRoutes.videoItem(entry.id);
  }
}

/// Regions live inside the Explore tab, so they use `go`. Everything else is
/// a full-screen page pushed above the tabs.
void openJourneyEntry(BuildContext context, JourneyEntry entry) {
  final String? route = journeyRoute(entry);
  if (route == null) return;
  if (entry.kind == JourneyKind.region) {
    context.go(route);
  } else {
    context.push(route);
  }
}

/// Short label for the kind of page an entry points to.
String journeyKindLabel(
  AppLocalizations l10n,
  JourneyKind kind, {
  bool isPlace = false,
}) =>
    switch (kind) {
      JourneyKind.culture when isPlace => l10n.journeyKindPlace,
      JourneyKind.region => l10n.regionOverline,
      JourneyKind.culture => l10n.journeyKindCulture,
      JourneyKind.artisan => l10n.artisanOverline,
      JourneyKind.story => l10n.storyOverline,
      JourneyKind.video => l10n.videoOverline,
    };
