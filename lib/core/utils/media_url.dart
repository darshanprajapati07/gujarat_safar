/// Tells real media files apart from web pages pasted into media fields.
///
/// Content entry has put reference pages (e.g. a tourism site) into
/// `videoUrl` and `thumbUrl`. The app must never try to play or draw those:
/// a web page in a video player spins forever.
abstract final class MediaUrl {
  static const Set<String> _videoExtensions = <String>{
    'mp4',
    'm4v',
    'mov',
    'webm',
    'm3u8',
    'mpd',
  };

  static const Set<String> _audioExtensions = <String>{
    'mp3',
    'm4a',
    'aac',
    'ogg',
    'oga',
    'opus',
    'wav',
    'flac',
  };

  static const Set<String> _pageExtensions = <String>{
    'html',
    'htm',
    'php',
    'asp',
    'aspx',
    'jsp',
    'pdf',
  };

  /// Firebase Storage download links hide the file name in an encoded path,
  /// so they are trusted by host.
  static bool _isStorageHost(String host) =>
      host == 'firebasestorage.googleapis.com' ||
      host == 'storage.googleapis.com' ||
      host.endsWith('.firebasestorage.app');

  static String? _extension(Uri uri) {
    final String path = Uri.decodeComponent(uri.path).toLowerCase();
    final int slash = path.lastIndexOf('/');
    final String last = path.substring(slash + 1);
    final int dot = last.lastIndexOf('.');
    return dot < 0 ? null : last.substring(dot + 1);
  }

  static Uri? _https(String? raw) {
    final String? value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final Uri? uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }

  /// A playable video: https, and a video file extension or Firebase Storage.
  static Uri? video(String? raw) {
    final Uri? uri = _https(raw);
    if (uri == null) return null;
    if (_isStorageHost(uri.host)) return uri;
    return _videoExtensions.contains(_extension(uri)) ? uri : null;
  }

  /// A playable audio file: https, and an audio extension or Firebase
  /// Storage.
  static Uri? audio(String? raw) {
    final Uri? uri = _https(raw);
    if (uri == null) return null;
    if (_isStorageHost(uri.host)) return uri;
    return _audioExtensions.contains(_extension(uri)) ? uri : null;
  }

  /// An image: https and not obviously a web page or document. Many image
  /// CDNs have no extension, so only known page types and folder-style links
  /// (ending in "/") are rejected.
  static Uri? image(String? raw) {
    final Uri? uri = _https(raw);
    if (uri == null) return null;
    if (_isStorageHost(uri.host)) return uri;
    if (uri.path.isEmpty || uri.path.endsWith('/')) return null;
    final String? ext = _extension(uri);
    if (ext != null &&
        (_pageExtensions.contains(ext) ||
            _videoExtensions.contains(ext) ||
            _audioExtensions.contains(ext))) {
      return null;
    }
    return uri;
  }
}
