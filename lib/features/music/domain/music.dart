import '../../../models/featured_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/region.dart';

/// Kinds of Gujarati music. Names match `musicType` in the database
/// (tools/admin/src/schema.js).
enum MusicType {
  garba,
  raas,
  bhajan,
  prabhatiya,
  lagnaGeet,
  halarda,
  dayro,
  lokgeet,
  duhaChhand,
  sugamSangeet,
  instrumental,
  other;

  /// Prayer music gets a quieter player, without festive movement.
  bool get isDevotional => this == bhajan || this == prabhatiya;
}

/// When a song is usually heard. Names match `occasion` in the database.
enum MusicOccasion {
  navratri,
  wedding,
  uttarayan,
  holi,
  janmashtami,
  morning,
  evening,
  bedtime,
}

class Singer {
  const Singer({
    required this.id,
    required this.name,
    this.isGroup = false,
    this.featured = false,
    this.region,
    this.place,
    this.photoUrl,
    this.about,
    this.references = const <String>[],
  });

  final String id;
  final LocalizedText name;
  final bool isGroup;
  final bool featured;
  final Region? region;
  final LocalizedText? place;
  final String? photoUrl;
  final LocalizedText? about;
  final List<String> references;
}

/// One recording. Everything but the title, type and audio is optional:
/// the app shows only what the team could confirm.
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.type,
    required this.audioUrl,
    this.rightsNote,
    this.featured = false,
    this.occasion,
    this.singers = const <FeaturedItem>[],
    this.lyricist,
    this.composer,
    this.album,
    this.releaseYear,
    this.recordingYear,
    this.traditional = false,
    this.live = false,
    this.region,
    this.place,
    this.language,
    this.instruments = const <LocalizedText>[],
    this.imageUrl,
    this.duration,
    this.lyrics,
    this.about,
    this.culture = const <FeaturedItem>[],
    this.downloadable = false,
    this.references = const <String>[],
    this.addedAt,
  });

  final String id;
  final LocalizedText title;
  final MusicType type;
  final String audioUrl;

  /// Why we may play this recording; shown in the credits.
  final String? rightsNote;
  final bool featured;
  final MusicOccasion? occasion;
  final List<FeaturedItem> singers;
  final LocalizedText? lyricist;
  final LocalizedText? composer;
  final LocalizedText? album;
  final int? releaseYear;
  final int? recordingYear;
  final bool traditional;
  final bool live;
  final Region? region;
  final LocalizedText? place;
  final LocalizedText? language;
  final List<LocalizedText> instruments;
  final String? imageUrl;
  final Duration? duration;

  /// Plain text, or timed lines ("[01:15.20] ...") that follow the song.
  final LocalizedText? lyrics;
  final LocalizedText? about;
  final List<FeaturedItem> culture;
  final bool downloadable;
  final List<String> references;

  /// ISO time of publishing; sorts as text.
  final String? addedAt;

  /// 1998 -> 1990. From the release, or the recording if that is all we know.
  int? get decade {
    final int? y = releaseYear ?? recordingYear;
    return y == null ? null : y - y % 10;
  }
}

/// A playlist made by the team, already matched to published songs.
class TeamPlaylist {
  const TeamPlaylist({
    required this.id,
    required this.title,
    required this.trackIds,
    this.about,
    this.occasion,
    this.eventId,
    this.imageUrl,
    this.featured = false,
  });

  final String id;
  final LocalizedText title;
  final List<String> trackIds;
  final LocalizedText? about;
  final MusicOccasion? occasion;
  final String? eventId;
  final String? imageUrl;
  final bool featured;
}

abstract interface class MusicRepository {
  Future<MusicCatalog> load();
}

class EmptyMusicRepository implements MusicRepository {
  const EmptyMusicRepository();

  @override
  Future<MusicCatalog> load() async => MusicCatalog();
}

/// Everything published, with the lookups the screens need.
class MusicCatalog {
  MusicCatalog({
    this.tracks = const <Track>[],
    this.singers = const <Singer>[],
    this.playlists = const <TeamPlaylist>[],
  }) : _tracks = <String, Track>{for (final Track t in tracks) t.id: t},
       _singers = <String, Singer>{for (final Singer s in singers) s.id: s};

  final List<Track> tracks;
  final List<Singer> singers;
  final List<TeamPlaylist> playlists;
  final Map<String, Track> _tracks;
  final Map<String, Singer> _singers;

  bool get isEmpty => tracks.isEmpty;

  Track? track(String id) => _tracks[id];
  Singer? singer(String id) => _singers[id];

  TeamPlaylist? playlist(String id) {
    for (final TeamPlaylist p in playlists) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Keeps the order of [ids]; songs no longer published are left out.
  List<Track> resolve(Iterable<String> ids) => <Track>[
    for (final String id in ids) ?_tracks[id],
  ];

  List<Track> bySinger(String singerId) => <Track>[
    for (final Track t in tracks)
      if (t.singers.any((FeaturedItem s) => s.id == singerId)) t,
  ];

  List<Track> byRegion(Region r) => <Track>[
    for (final Track t in tracks)
      if (t.region == r) t,
  ];

  List<MusicType> get types => <MusicType>[
    for (final MusicType m in MusicType.values)
      if (tracks.any((Track t) => t.type == m)) m,
  ];

  List<Region> get regions => <Region>[
    for (final Region r in Region.values)
      if (tracks.any((Track t) => t.region == r)) r,
  ];

  /// Oldest first.
  List<int> get decades =>
      <int>{for (final Track t in tracks) ?t.decade}.toList()..sort();

  /// Each instrument once (by its Gujarati name), most used first.
  List<LocalizedText> get instruments {
    final Map<String, int> count = <String, int>{};
    final Map<String, LocalizedText> text = <String, LocalizedText>{};
    for (final Track t in tracks) {
      for (final LocalizedText i in t.instruments) {
        count[i.gu] = (count[i.gu] ?? 0) + 1;
        text[i.gu] = i;
      }
    }
    final List<String> keys = count.keys.toList()
      ..sort((String a, String b) {
        final int by = count[b]!.compareTo(count[a]!);
        return by != 0 ? by : a.compareTo(b);
      });
    return <LocalizedText>[for (final String k in keys) text[k]!];
  }

  /// Songs like [t]: shared singers count most, then type, region and
  /// occasion. Nothing in common means not listed.
  List<Track> similarTo(Track t, {int max = 10}) {
    final Set<String> singers = <String>{
      for (final FeaturedItem s in t.singers) s.id,
    };
    final Map<String, int> score = <String, int>{};
    for (final Track o in tracks) {
      if (o.id == t.id) continue;
      int n = 0;
      if (o.singers.any((FeaturedItem s) => singers.contains(s.id))) n += 4;
      if (o.type == t.type) n += 3;
      if (t.region != null && o.region == t.region) n += 2;
      if (t.occasion != null && o.occasion == t.occasion) n += 2;
      if (n > 0) score[o.id] = n;
    }
    final List<Track> out = <Track>[
      for (final Track o in tracks)
        if (score.containsKey(o.id)) o,
    ]..sort((Track a, Track b) => score[b.id]!.compareTo(score[a.id]!));
    return out.take(max).toList();
  }
}

enum MusicSort { title, newest, oldest, added }

/// What the song list is narrowed to. Every choice combines.
class MusicFilter {
  const MusicFilter({
    this.text = '',
    this.type,
    this.singerId,
    this.region,
    this.occasion,
    this.instrument,
    this.decade,
    this.sort = MusicSort.title,
  });

  final String text;
  final MusicType? type;
  final String? singerId;
  final Region? region;
  final MusicOccasion? occasion;

  /// Gujarati name.
  final String? instrument;
  final int? decade;
  final MusicSort sort;

  /// Choices made in the filter sheet (the search text is not counted).
  int get count => <Object?>[
    type,
    singerId,
    region,
    occasion,
    instrument,
    decade,
  ].nonNulls.length;

  MusicFilter copyWith({
    String? text,
    MusicType? Function()? type,
    String? Function()? singerId,
    Region? Function()? region,
    MusicOccasion? Function()? occasion,
    String? Function()? instrument,
    int? Function()? decade,
    MusicSort? sort,
  }) => MusicFilter(
    text: text ?? this.text,
    type: type == null ? this.type : type(),
    singerId: singerId == null ? this.singerId : singerId(),
    region: region == null ? this.region : region(),
    occasion: occasion == null ? this.occasion : occasion(),
    instrument: instrument == null ? this.instrument : instrument(),
    decade: decade == null ? this.decade : decade(),
    sort: sort ?? this.sort,
  );

  bool matches(Track t) =>
      (type == null || t.type == type) &&
      (singerId == null ||
          t.singers.any((FeaturedItem s) => s.id == singerId)) &&
      (region == null || t.region == region) &&
      (occasion == null || t.occasion == occasion) &&
      (instrument == null ||
          t.instruments.any((LocalizedText i) => i.gu == instrument)) &&
      (decade == null || t.decade == decade) &&
      _matchesText(t);

  bool _matchesText(Track t) {
    final List<String> words = text
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return true;
    final StringBuffer b = StringBuffer();
    void add(LocalizedText? v) {
      if (v != null) b.write('${v.gu} ${v.en ?? ''} ');
    }

    add(t.title);
    for (final FeaturedItem s in t.singers) {
      add(s.title);
    }
    add(t.album);
    add(t.place);
    add(t.lyricist);
    add(t.composer);
    add(t.lyrics);
    t.instruments.forEach(add);
    final String all = b.toString().toLowerCase();
    return words.every(all.contains);
  }

  List<Track> apply(List<Track> tracks) {
    final List<Track> out = tracks.where(matches).toList();
    int byTitle(Track a, Track b) => a.title.gu.compareTo(b.title.gu);
    int year(Track t) => t.releaseYear ?? t.recordingYear ?? 0;
    switch (sort) {
      case MusicSort.title:
        out.sort(byTitle);
      case MusicSort.newest:
        out.sort((Track a, Track b) {
          final int by = year(b).compareTo(year(a));
          return by != 0 ? by : byTitle(a, b);
        });
      case MusicSort.oldest:
        // Songs without a known year go last, not first.
        int key(Track t) => year(t) == 0 ? 9999 : year(t);
        out.sort((Track a, Track b) {
          final int by = key(a).compareTo(key(b));
          return by != 0 ? by : byTitle(a, b);
        });
      case MusicSort.added:
        out.sort((Track a, Track b) {
          final int by = (b.addedAt ?? '').compareTo(a.addedAt ?? '');
          return by != 0 ? by : byTitle(a, b);
        });
    }
    return out;
  }
}

class LyricLine {
  const LyricLine(this.text, [this.at]);

  final String text;

  /// When the line is sung; null for untimed lyrics.
  final Duration? at;
}

final RegExp _stamp = RegExp(r'\[(\d{1,3}):(\d{2})(?:[.:](\d{1,3}))?\]');
final RegExp _lrcTag = RegExp(r'^\[[a-z]+:.*\]$', caseSensitive: false);

/// Reads lyrics: plain text gives plain lines; if any line has a time the
/// timed lines are used, in order (the common LRC format).
List<LyricLine> parseLyrics(String raw) {
  final List<LyricLine> plain = <LyricLine>[];
  final List<LyricLine> timed = <LyricLine>[];
  for (final String line in raw.replaceAll('\r', '').split('\n')) {
    final String l = line.trim();
    final List<RegExpMatch> stamps = _stamp.allMatches(l).toList();
    if (stamps.isEmpty) {
      if (!_lrcTag.hasMatch(l)) plain.add(LyricLine(l));
      continue;
    }
    final String text = l.replaceAll(_stamp, '').trim();
    for (final RegExpMatch m in stamps) {
      timed.add(
        LyricLine(
          text,
          Duration(
            minutes: int.parse(m[1]!),
            seconds: int.parse(m[2]!),
            milliseconds: int.parse((m[3] ?? '0').padRight(3, '0')),
          ),
        ),
      );
    }
  }
  if (timed.isEmpty) return plain;
  return timed..sort((LyricLine a, LyricLine b) => a.at!.compareTo(b.at!));
}

/// The line being sung at [at], or -1 before the first one.
int lyricIndexAt(List<LyricLine> lines, Duration at) {
  int found = -1;
  for (int i = 0; i < lines.length; i++) {
    final Duration? t = lines[i].at;
    if (t == null) return -1;
    if (t <= at) found = i;
  }
  return found;
}
