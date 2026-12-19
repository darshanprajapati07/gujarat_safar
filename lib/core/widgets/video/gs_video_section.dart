import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'gs_video_player.dart';

/// A serif heading followed by a video player ("Watch the process").
class GSVideoSection extends StatelessWidget {
  const GSVideoSection({
    super.key,
    required this.title,
    required this.videoUrl,
    required this.label,
    this.posterUrl,
    this.learning = false,
  });

  final String title;
  final String videoUrl;
  final String label;
  final String? posterUrl;

  /// See [GSVideoPlayer.learning].
  final bool learning;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(title, style: AppTextStyles.heritageH3),
        ),
        const SizedBox(height: AppSpacing.sm),
        GSVideoPlayer(
          videoUrl: videoUrl,
          label: label,
          posterUrl: posterUrl,
          learning: learning,
        ),
      ],
    );
  }
}
