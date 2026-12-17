import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/featured_item.dart';
import '../../../models/featured_kind.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';
import '../../../services/firebase/doc_parsing.dart';
import '../domain/music.dart';

/// `tracks`, `singers` and `playlists`: published items only.
class FirestoreMusicRepository implements MusicRepository {
  const FirestoreMusicRepository(this._db);

  final FirebaseFirestore _db;
  static const int maxTracks = 1000;

  Future<QuerySnapshot<Map<String, dynamic>>> _all(String name, int max) => _db
      .collection(name)
      .where('status', isEqualTo: 'verified')
      .limit(max)
      .get();

  @override
  Future<MusicCatalog> load() async {
    final List<QuerySnapshot<Map<String, dynamic>>> r =
        await Future.wait(<Future<QuerySnapshot<Map<String, dynamic>>>>[
          _all('tracks', maxTracks),
          _all('singers', 500),
          _all('playlists', 100),
        ]);
    return MusicCatalog(
      tracks: <Track>[
        for (final QueryDocumentSnapshot<Map<String, dynamic>> d in r[0].docs)
          ?MusicMappers.track(d.id, d.data()),
      ],
      singers: <Singer>[
        for (final QueryDocumentSnapshot<Map<String, dynamic>> d in r[1].docs)
          ?MusicMappers.singer(d.id, d.data()),
      ],
      playlists: <TeamPlaylist>[
        for (final QueryDocumentSnapshot<Map<String, dynamic>> d in r[2].docs)
          ?MusicMappers.playlist(d.id, d.data()),
      ],
    );
  }
}

/// Reads documents written by the admin tools. Anything malformed is left
/// out rather than shown wrongly.
abstract final class MusicMappers {
  static Region? _region(Object? v) =>
      v is String ? Region.values.asNameMap()[v] : null;

  static MusicOccasion? _occasion(Object? v) =>
      v is String ? MusicOccasion.values.asNameMap()[v] : null;

  static int? _year(Object? v) =>
      v is int && v >= 1900 && v <= DateTime.now().year ? v : null;

  static List<FeaturedItem> _refs(Object? v, FeaturedKind? kind) =>
      DocParsing.featuredList(v, fallbackKind: kind);

  static Track? track(String id, Map<String, dynamic> d) {
    final LocalizedText? title = DocParsing.text(d['title']);
    final String? audio = DocParsing.audioUrl(d['audioUrl']);
    if (title == null || audio == null) return null;
    return Track(
      id: id,
      title: title,
      audioUrl: audio,
      type:
          MusicType.values.asNameMap()[d['musicType']] ?? MusicType.other,
      rightsNote: DocParsing.str(d['rightsNote']),
      featured: d['featured'] == true,
      occasion: _occasion(d['occasion']),
      singers: _refs(d['singers'], null),
      lyricist: DocParsing.text(d['lyricist']),
      composer: DocParsing.text(d['composer']),
      album: DocParsing.text(d['album']),
      releaseYear: _year(d['releaseYear']),
      recordingYear: _year(d['recordingYear']),
      traditional: d['traditional'] == true,
      live: d['live'] == true,
      region: _region(d['region']),
      place: DocParsing.text(d['place']),
      language: DocParsing.text(d['language']),
      instruments: DocParsing.texts(d['instruments']),
      imageUrl:
          DocParsing.imageUrl(d['imageUrl']) ??
          DocParsing.imageUrl(d['thumbUrl']),
      duration: DocParsing.seconds(d['durationSeconds']),
      lyrics: DocParsing.text(d['lyrics']),
      about: DocParsing.text(d['about']),
      culture: _refs(d['culture'], FeaturedKind.culture),
      downloadable: d['downloadable'] == true,
      references: DocParsing.strings(d['references']),
      addedAt: DocParsing.str(d['publishedAt']),
    );
  }

  static Singer? singer(String id, Map<String, dynamic> d) {
    final LocalizedText? name = DocParsing.text(d['name']);
    if (name == null) return null;
    return Singer(
      id: id,
      name: name,
      isGroup: d['isGroup'] == true,
      featured: d['featured'] == true,
      region: _region(d['region']),
      place: DocParsing.text(d['place']),
      photoUrl:
          DocParsing.imageUrl(d['photoUrl']) ??
          DocParsing.imageUrl(d['thumbUrl']),
      about: DocParsing.text(d['about']),
      references: DocParsing.strings(d['references']),
    );
  }

  static TeamPlaylist? playlist(String id, Map<String, dynamic> d) {
    final LocalizedText? title = DocParsing.text(d['title']);
    if (title == null) return null;
    final Object? event = d['event'];
    return TeamPlaylist(
      id: id,
      title: title,
      trackIds: <String>[
        for (final FeaturedItem t in _refs(d['tracks'], null)) t.id,
      ],
      about: DocParsing.text(d['about']),
      occasion: _occasion(d['occasion']),
      eventId: event is Map ? DocParsing.str(event['id']) : null,
      imageUrl: DocParsing.imageUrl(d['imageUrl']),
      featured: d['featured'] == true,
    );
  }
}
