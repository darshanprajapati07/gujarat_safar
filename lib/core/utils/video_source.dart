import 'media_url.dart';

/// Validates video links before any player is created.
abstract final class VideoSource {
  /// Only https links to a video file (or Firebase Storage). Web pages and
  /// anything else yield `null`.
  static Uri? parse(String? raw) => MediaUrl.video(raw);
}

/// "3:07" style time, used by the player and the duration chip.
String formatDuration(Duration d) {
  final String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '${d.inMinutes}:$seconds';
}
