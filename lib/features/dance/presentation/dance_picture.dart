import 'package:flutter/material.dart';

import '../../../core/widgets/gs_network_image.dart';
import '../../../core/widgets/video/gs_youtube_player.dart';
import '../../../models/watch_video.dart';
import '../domain/dance.dart';
import 'dance_art.dart';

/// The photo if there is one, else its video's, else the dance drawn from its details.
class DancePicture extends StatelessWidget {
  const DancePicture({
    super.key,
    required this.dance,
    this.large = false,
    this.dancers,
  });

  final Dance dance;
  final bool large;
  final int? dancers;

  @override
  Widget build(BuildContext context) {
    final String? url = large
        ? dance.item.imageUrl ?? dance.thumbUrl
        : dance.image;
    final Widget drawing = GSDanceScene(info: dance.info, dancers: dancers);
    if (url == null) {
      final WatchVideo? video = dance.video;
      // The video itself shows the dance best.
      return video == null
          ? drawing
          : GSVideoThumb(video: video, placeholder: drawing);
    }
    return Semantics(
      image: true,
      label: dance.item.imageDescription?.resolve(
        Localizations.localeOf(context),
      ),
      child: GSNetworkImage(
        url: url,
        decodeWidth: large ? 1000 : 500,
        placeholder: drawing,
      ),
    );
  }
}
