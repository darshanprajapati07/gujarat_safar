import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';

final musicLibraryProvider =
    NotifierProvider<MusicLibraryController, MusicLibrary>(
      MusicLibraryController.new,
    );

/// A playlist made by the user.
class MyPlaylist {
  const MyPlaylist({
    required this.id,
    required this.title,
    required this.trackIds,
    required this.at,
  });

  final String id;
  final String title;
  final List<String> trackIds;
  final int at;
}

/// What the user keeps: liked songs, followed singers, own playlists and
/// recently played. All newest first.
class MusicLibrary {
  const MusicLibrary({
    this.liked = const <String, int>{},
    this.followed = const <String, int>{},
    this.playlists = const <MyPlaylist>[],
    this.recent = const <String, int>{},
  });

  /// id -> when (milliseconds).
  final Map<String, int> liked;
  final Map<String, int> followed;
  final List<MyPlaylist> playlists;
  final Map<String, int> recent;

  List<String> get likedIds => _newestFirst(liked);
  List<String> get recentIds => _newestFirst(recent);
  List<String> get followedIds => _newestFirst(followed);

  static List<String> _newestFirst(Map<String, int> m) =>
      m.keys.toList()..sort((String a, String b) => m[b]!.compareTo(m[a]!));

  MyPlaylist? playlist(String id) {
    for (final MyPlaylist p in playlists) {
      if (p.id == id) return p;
    }
    return null;
  }

  MusicLibrary copyWith({
    Map<String, int>? liked,
    Map<String, int>? followed,
    List<MyPlaylist>? playlists,
    Map<String, int>? recent,
  }) => MusicLibrary(
    liked: liked ?? this.liked,
    followed: followed ?? this.followed,
    playlists: playlists ?? this.playlists,
    recent: recent ?? this.recent,
  );
}

enum AddToPlaylistResult { added, alreadyThere, full }

/// Stored as one list of records, so the account backup can merge two
/// phones record by record.
class MusicLibraryController extends Notifier<MusicLibrary> {
  static const String storageKey = 'music_library_v1';
  static const int maxRecent = 50;
  static const int maxPlaylists = 50;
  static const int maxSongs = 500;

  /// For tests.
  DateTime Function() clock = DateTime.now;
  int get _now => clock().millisecondsSinceEpoch;

  @override
  MusicLibrary build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const MusicLibrary();
    final Map<String, int> liked = <String, int>{};
    final Map<String, int> followed = <String, int>{};
    final Map<String, int> recent = <String, int>{};
    final List<MyPlaylist> playlists = <MyPlaylist>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const MusicLibrary();
      for (final Object? r in decoded) {
        if (r is! Map) continue;
        final Object? id = r['id'];
        final Object? at = r['at'];
        if (id is! String || at is! int) continue;
        switch (r['kind']) {
          case 'like':
            liked[id] = at;
          case 'singer':
            followed[id] = at;
          case 'recent':
            recent[id] = at;
          case 'playlist':
            final Object? title = r['title'];
            final Object? tracks = r['tracks'];
            if (title is! String || tracks is! List) continue;
            playlists.add(
              MyPlaylist(
                id: id,
                title: title,
                trackIds: tracks.whereType<String>().toList(),
                at: at,
              ),
            );
        }
      }
    } catch (_) {
      return const MusicLibrary();
    }
    playlists.sort((MyPlaylist a, MyPlaylist b) => b.at.compareTo(a.at));
    return MusicLibrary(
      liked: liked,
      followed: followed,
      playlists: playlists,
      recent: recent,
    );
  }

  Future<void> _save(MusicLibrary next) async {
    state = next;
    Iterable<Map<String, Object>> simple(String kind, Map<String, int> m) =>
        m.entries.map(
          (MapEntry<String, int> e) => <String, Object>{
            'kind': kind,
            'id': e.key,
            'at': e.value,
          },
        );
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object>[
            ...simple('like', next.liked),
            ...simple('singer', next.followed),
            for (final MyPlaylist p in next.playlists)
              <String, Object>{
                'kind': 'playlist',
                'id': p.id,
                'title': p.title,
                'tracks': p.trackIds,
                'at': p.at,
              },
            ...simple('recent', next.recent),
          ]),
        );
  }

  Map<String, int> _toggled(Map<String, int> m, String id) =>
      m.containsKey(id)
      ? (Map<String, int>.of(m)..remove(id))
      : <String, int>{...m, id: _now};

  /// Returns whether the song is liked now.
  Future<bool> toggleLike(String trackId) async {
    await _save(state.copyWith(liked: _toggled(state.liked, trackId)));
    return state.liked.containsKey(trackId);
  }

  Future<void> toggleFollow(String singerId) =>
      _save(state.copyWith(followed: _toggled(state.followed, singerId)));

  Future<void> played(String trackId) async {
    final Map<String, int> recent = <String, int>{
      ...state.recent,
      trackId: _now,
    };
    final List<String> order = MusicLibrary._newestFirst(recent);
    order.skip(maxRecent).forEach(recent.remove);
    await _save(state.copyWith(recent: recent));
  }

  Future<void> clearRecent() =>
      _save(state.copyWith(recent: const <String, int>{}));

  /// Returns the new playlist's id, or null when there are too many.
  Future<String?> createPlaylist(
    String title, {
    List<String> trackIds = const <String>[],
  }) async {
    if (state.playlists.length >= maxPlaylists) return null;
    final DateTime now = clock();
    final String id = 'p${now.microsecondsSinceEpoch.toRadixString(36)}';
    await _save(
      state.copyWith(
        playlists: <MyPlaylist>[
          MyPlaylist(
            id: id,
            title: title.trim(),
            trackIds: trackIds.take(maxSongs).toList(),
            at: now.millisecondsSinceEpoch,
          ),
          ...state.playlists,
        ],
      ),
    );
    return id;
  }

  Future<void> _change(
    String id, {
    String? title,
    List<String>? trackIds,
  }) async {
    final MyPlaylist? p = state.playlist(id);
    if (p == null) return;
    await _save(
      state.copyWith(
        playlists: <MyPlaylist>[
          MyPlaylist(
            id: id,
            title: title?.trim() ?? p.title,
            trackIds: trackIds ?? p.trackIds,
            at: _now,
          ),
          for (final MyPlaylist o in state.playlists)
            if (o.id != id) o,
        ],
      ),
    );
  }

  Future<void> renamePlaylist(String id, String title) =>
      _change(id, title: title);

  Future<void> deletePlaylist(String id) => _save(
    state.copyWith(
      playlists: <MyPlaylist>[
        for (final MyPlaylist p in state.playlists)
          if (p.id != id) p,
      ],
    ),
  );

  Future<AddToPlaylistResult> addToPlaylist(String id, String trackId) async {
    final List<String> ids = state.playlist(id)?.trackIds ?? const <String>[];
    if (ids.contains(trackId)) return AddToPlaylistResult.alreadyThere;
    if (ids.length >= maxSongs) return AddToPlaylistResult.full;
    await _change(id, trackIds: <String>[...ids, trackId]);
    return AddToPlaylistResult.added;
  }

  List<String> _without(String id, String trackId) => <String>[
    for (final String t in state.playlist(id)?.trackIds ?? const <String>[])
      if (t != trackId) t,
  ];

  Future<void> removeFromPlaylist(String id, String trackId) =>
      _change(id, trackIds: _without(id, trackId));

  /// Moves [trackId] to sit just before [beforeId], or last when null.
  /// By id, not position: songs no longer published are hidden in the list.
  Future<void> moveInPlaylist(String id, String trackId, String? beforeId) {
    final List<String> ids = _without(id, trackId);
    final int at = beforeId == null ? -1 : ids.indexOf(beforeId);
    ids.insert(at < 0 ? ids.length : at, trackId);
    return _change(id, trackIds: ids);
  }
}
