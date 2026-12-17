import 'localized_text.dart';

/// A video on YouTube that plays inside the app, in YouTube's own player. It
/// is never copied, so its owner keeps the credit, the views and the say.
class WatchVideo {
  const WatchVideo({required this.youtubeId, required this.by, this.title});

  final String youtubeId;

  /// The channel it belongs to, always shown.
  final String by;
  final LocalizedText? title;

  /// Where the video lives on YouTube.
  Uri get page =>
      Uri.https('www.youtube.com', '/watch', <String, String>{'v': youtubeId});

  /// A picture that exists for every video: 480 x 360, with the 16:9 picture
  /// between black bars (see GSVideoThumb).
  String get thumb => 'https://i.ytimg.com/vi/$youtubeId/hqdefault.jpg';

  static final RegExp _id = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// The video id in any usual YouTube link, or null. The same rules as
  /// `youtubeId` in tools/admin/src/validate.js.
  static String? idFrom(String? raw) {
    final Uri? uri = Uri.tryParse(raw?.trim() ?? '');
    if (uri == null || uri.scheme != 'https') return null;
    final String host = uri.host.replaceFirst(RegExp(r'^(www|m)\.'), '');
    final List<String> path = uri.pathSegments;
    String? id;
    if (host == 'youtu.be') {
      id = path.firstOrNull;
    } else if (host == 'youtube.com' || host == 'youtube-nocookie.com') {
      if (path.firstOrNull == 'watch') {
        id = uri.queryParameters['v'];
      } else if (path.length > 1 &&
          const <String>{'shorts', 'embed', 'live'}.contains(path.first)) {
        id = path[1];
      }
    }
    return id != null && _id.hasMatch(id) ? id : null;
  }
}
