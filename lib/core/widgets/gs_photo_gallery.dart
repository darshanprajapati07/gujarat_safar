import 'package:flutter/material.dart';

import '../../models/gallery_image.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import 'gs_network_image.dart';
import 'gs_section_header.dart';

/// A titled horizontal row of photographs. Callers hide it when empty.
class GSPhotoGallery extends StatelessWidget {
  const GSPhotoGallery({super.key, required this.title, required this.images});

  static const double _tileWidth = 240;
  static const double _tileHeight = 180;
  static const int _decodeWidth = 600;

  final String title;
  final List<GalleryImage> images;

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GSSectionHeader(title: title),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: _tileHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: images.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final GalleryImage image = images[index];
              final String? description = image.description?.resolve(locale);
              final Widget tile = _Tile(url: image.url);
              if (description == null) return tile;
              return Semantics(image: true, label: description, child: tile);
            },
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const Widget placeholder = ColoredBox(
      color: AppColors.lightMaroon,
      child: Center(
        child: Icon(Icons.image_outlined, color: AppColors.mutedBrown),
      ),
    );
    final String? source = url;
    return ClipRRect(
      borderRadius: AppRadius.imageBorder,
      child: SizedBox(
        width: GSPhotoGallery._tileWidth,
        height: GSPhotoGallery._tileHeight,
        child: source == null
            ? placeholder
            : GSNetworkImage(
                url: source,
                decodeWidth: GSPhotoGallery._decodeWidth,
                placeholder: placeholder,
              ),
      ),
    );
  }
}
