import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/gs_image_cache.dart';
import '../theme/app_motion.dart';

/// A network image that is cached on disk, decoded at [decodeWidth] pixels
/// instead of full size, and fades in. The fade is skipped when the user
/// turned animations off. Hidden from screen readers: callers describe the
/// image themselves.
class GSNetworkImage extends StatelessWidget {
  const GSNetworkImage({
    super.key,
    required this.url,
    required this.decodeWidth,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.placeholder,
  });

  final String url;
  final int decodeWidth;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;

  /// Shown while loading and if loading fails. Defaults to a plain tint.
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final Widget fallback =
        placeholder ?? const ColoredBox(color: AppColors.lightMaroon);
    final Duration fade = AppMotion.resolve(context, AppMotion.fast);
    return ExcludeSemantics(
      child: CachedNetworkImage(
        imageUrl: url,
        // The app's own long-lived cache, shared with offline region packs.
        cacheManager: GSImageCache.instance,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
        memCacheWidth: decodeWidth,
        fadeInDuration: fade,
        fadeOutDuration: fade,
        placeholder: (BuildContext context, String url) => fallback,
        errorWidget: (BuildContext context, String url, Object error) =>
            fallback,
      ),
    );
  }
}
