import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/local_product_info.dart';
import '../domain/local_products.dart';

export '../../festivals/presentation/festival_presentation.dart'
    show localDigits;
export '../../places/presentation/places_presentation.dart' show monthShort;

void openProduct(BuildContext context, String id) =>
    context.push(AppRoutes.cultureItem(id));

extension LpKindLabel on LpKind {
  String label(AppLocalizations l10n) => switch (this) {
    LpKind.weave => l10n.lpKindWeave,
    LpKind.embroidery => l10n.lpKindEmbroidery,
    LpKind.print => l10n.lpKindPrint,
    LpKind.painting => l10n.lpKindPainting,
    LpKind.wood => l10n.lpKindWood,
    LpKind.stone => l10n.lpKindStone,
    LpKind.metal => l10n.lpKindMetal,
    LpKind.clay => l10n.lpKindClay,
    LpKind.beads => l10n.lpKindBeads,
    LpKind.leather => l10n.lpKindLeather,
    LpKind.paper => l10n.lpKindPaper,
    LpKind.farm => l10n.lpKindFarm,
    LpKind.spice => l10n.lpKindSpice,
    LpKind.natural => l10n.lpKindNatural,
    LpKind.industry => l10n.lpKindIndustry,
  };

  /// Each kind's colour, taken from the thing itself: patola red,
  /// indigo thread, madder print, ochre wall paint, teak, agate grey,
  /// copper, terracotta, glass-bead green, tanned hide, kite pink, a
  /// green field, cumin, salt-pan blue, machine slate.
  Color get colour => switch (this) {
    LpKind.weave => const Color(0xFF9B2D20),
    LpKind.embroidery => const Color(0xFF2E4A7D),
    LpKind.print => const Color(0xFF7A2E3A),
    LpKind.painting => const Color(0xFFB5651D),
    LpKind.wood => const Color(0xFF7A4A21),
    LpKind.stone => const Color(0xFF5B5F6B),
    LpKind.metal => const Color(0xFFA8642A),
    LpKind.clay => const Color(0xFFA0522D),
    LpKind.beads => const Color(0xFF2F7A57),
    LpKind.leather => const Color(0xFF6B3E26),
    LpKind.paper => const Color(0xFFC2185B),
    LpKind.farm => const Color(0xFF4E7D2A),
    LpKind.spice => const Color(0xFF8E7A2E),
    LpKind.natural => const Color(0xFF3F7686),
    LpKind.industry => const Color(0xFF455A64),
  };

  /// The picture a kind is drawn with when a product names none.
  LpMotif get motif => switch (this) {
    LpKind.weave => LpMotif.ikat,
    LpKind.embroidery => LpMotif.mirror,
    LpKind.print => LpMotif.ajrakh,
    LpKind.painting => LpMotif.horse,
    LpKind.wood => LpMotif.lacquer,
    LpKind.stone => LpMotif.agate,
    LpKind.metal => LpMotif.bell,
    LpKind.clay => LpMotif.pot,
    LpKind.beads => LpMotif.beads,
    LpKind.leather => LpMotif.mojari,
    LpKind.paper => LpMotif.kite,
    LpKind.farm => LpMotif.mango,
    LpKind.spice => LpMotif.seeds,
    LpKind.natural => LpMotif.salt,
    LpKind.industry => LpMotif.clock,
  };
}

/// The colour a product is drawn in: its kind's.
Color lpInk(LpEntry e) => e.kind?.colour ?? const Color(0xFF8B1E2D);

/// The picture for a product: its own, else its kind's.
LpMotif lpMotif(LpEntry e) => e.info.motif ?? e.kind?.motif ?? LpMotif.bandhani;

/// The line under a product's name: where it is from.
String? lpLine(LpEntry e, Locale locale) {
  final List<String> parts = <String>[
    if ((e.info.town ?? e.item.location) case final t?) t.resolve(locale),
    if (e.info.district case final d? when e.info.town != null)
      d.resolve(locale),
  ];
  return parts.isEmpty ? null : parts.join(', ');
}
