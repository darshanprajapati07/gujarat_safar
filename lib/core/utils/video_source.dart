/// Validates video links before any player is created.
abstract final class VideoSource {
  /// Only https links with a host. Anything else yields `null`.
  static Uri? parse(String? raw) {
    final String? value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final Uri? uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty || uri.scheme != 'https') return null;
    return uri;
  }
}

/// "3:07" style time, used by the player and the duration chip.
String formatDuration(Duration d) {
  final String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '${d.inMinutes}:$seconds';
}