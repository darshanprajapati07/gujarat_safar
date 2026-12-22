import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/motifs/craft_bands.dart';
import '../../../models/local_product_info.dart';
import '../../../models/product_item.dart';
import '../../local_products/application/local_products_providers.dart';
import '../../local_products/domain/local_products.dart';
import '../../local_products/presentation/lp_art.dart';
import '../../local_products/presentation/lp_presentation.dart';

/// Drawn in place of a photo: the item's craft motif on a cloth of the
/// craft's colour, edged with a matching textile band. Made for the app, so
/// no one's photo is used without permission.
class ProductArt extends ConsumerWidget {
  const ProductArt({super.key, required this.product, this.bands = true});

  final ProductItem product;

  /// Small thumbnails (cart, checkout) leave out the bands.
  final bool bands;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? craftId = product.craft?.id;
    final LpEntry? craft = craftId == null
        ? null
        : ref
              .watch(localProductsProvider)
              .value
              ?.where((LpEntry e) => e.id == craftId)
              .firstOrNull;
    final (LpMotif motif, Color ink) = craft != null
        ? (lpMotif(craft), lpInk(craft))
        : _guess(product);
    final CraftPattern band = bandFor(motif);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final double side = c.biggest.shortestSide.isFinite
              ? c.biggest.shortestSide
              : 120;
          final double bandH = (side * 0.09).clamp(6, 18);
          final double disc = side * (bands ? 0.62 : 0.84);
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[
                  Color.alphaBlend(
                    ink.withValues(alpha: 0.10),
                    AppColors.cream,
                  ),
                  Color.alphaBlend(
                    ink.withValues(alpha: 0.24),
                    AppColors.cream,
                  ),
                ],
              ),
            ),
            child: Stack(
              children: <Widget>[
                if (bands) ...<Widget>[
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: GSCraftBand(pattern: band, height: bandH),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: GSCraftBand(pattern: band, height: bandH),
                  ),
                ],
                Center(
                  child: Container(
                    width: disc,
                    height: disc,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.warmWhite,
                      border: Border.all(
                        color: AppColors.gold,
                        width: (side * 0.018).clamp(1.5, 3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: GSLpMotif(motif: motif, ink: ink, size: disc * 0.7),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The textile band that suits a motif.
CraftPattern bandFor(LpMotif m) => switch (m) {
  LpMotif.ikat || LpMotif.shawl || LpMotif.cotton => CraftPattern.patola,
  LpMotif.bandhani || LpMotif.beads => CraftPattern.bandhani,
  LpMotif.ajrakh || LpMotif.block => CraftPattern.ajrakh,
  LpMotif.lacquer || LpMotif.kite => CraftPattern.sankheda,
  LpMotif.mirror || LpMotif.pot || LpMotif.horse => CraftPattern.lippan,
  _ => CraftPattern.kairi,
};

/// For an item with no craft page: a motif from what it is called.
(LpMotif, Color) _guess(ProductItem p) {
  final String s = '${p.name.en ?? ''} ${p.craftCategory?.en ?? ''}'
      .toLowerCase();
  if (s.contains('patola') || s.contains('ikat')) {
    return (LpMotif.ikat, LpKind.weave.colour);
  }
  if (s.contains('bead')) return (LpMotif.beads, LpKind.beads.colour);
  if (s.contains('bandhani') || s.contains('bandhej')) {
    return (LpMotif.bandhani, LpKind.print.colour);
  }
  return (LpMotif.bandhani, AppColors.maroon);
}
