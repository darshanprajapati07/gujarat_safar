import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'gs_network_image.dart';

/// Generic image + title + subtitle card for horizontal lists. Superseded by
/// GSCulturalCard / GSArtisanCard / GSPlaceCard as those screens are built.
class GSSummaryCard extends StatelessWidget {
  const GSSummaryCard({
    super.key,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.onTap,
  });

  static const double width = 200;
  static const double imageHeight = 132;
  static const double _textAreaHeight = 96;

  /// Thumbnails are decoded at this width, not at original size.
  static const int _decodeWidth = 400;

  /// Total card height, growing with the user's text-size setting so text
  /// never overflows.
  static double heightOf(BuildContext context) {
    return imageHeight +
        MediaQuery.textScalerOf(context).scale(_textAreaHeight);
  }

  final String title;
  final String? subtitle;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String? sub = subtitle;
    return SizedBox(
      width: width,
      height: heightOf(context),
      child: DecoratedBox(
        decoration: AppDecorations.card(),
        child: ClipRRect(
          borderRadius: AppRadius.cardBorder,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(height: imageHeight, child: _image()),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (sub != null) ...<Widget>[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _image() {
    final String? url = imageUrl;
    if (url == null) return const _ImagePlaceholder();

    return GSNetworkImage(
      url: url,
      decodeWidth: _decodeWidth,
      placeholder: const _ImagePlaceholder(),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.lightMaroon,
      child: Center(
        child: Icon(Icons.image_outlined, color: AppColors.mutedBrown),
      ),
    );
  }
}
