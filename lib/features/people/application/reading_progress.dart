import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../models/localized_text.dart';

/// How far one folk tale has been read.
class TaleProgress {
  const TaleProgress({
    required this.id,
    required this.title,
    required this.fraction,
    required this.at,
    this.bookTitle,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText? bookTitle;

  /// 0 (just opened) to 1 (the end).
  final double fraction;

  /// When it was last read, in milliseconds since the epoch.
  final int at;

  /// Read to the end, or near enough.
  bool get finished => fraction >= 0.95;
}

/// Reading progress, kept on this phone only.
class ReadingState {
  const ReadingState({this.tales = const <String, TaleProgress>{}});

  final Map<String, TaleProgress> tales;

  /// The tale read most recently that isn't finished.
  TaleProgress? get current {
    TaleProgress? best;
    for (final TaleProgress p in tales.values) {
      if (p.finished) continue;
      if (best == null || p.at > best.at) best = p;
    }
    return best;
  }

  int get finishedCount =>
      tales.values.where((TaleProgress p) => p.finished).length;

  bool finished(String id) => tales[id]?.finished ?? false;
}

class ReadingProgressController extends Notifier<ReadingState> {
  static const String storageKey = 'tale_progress_v1';

  /// Older tales are forgotten first.
  static const int maxTales = 400;

  /// For tests.
  DateTime Function() clock = DateTime.now;

  @override
  ReadingState build() {
    final String? raw = ref
        .watch(sharedPreferencesProvider)
        .getString(storageKey);
    if (raw == null) return const ReadingState();
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const ReadingState();
      final Map<String, TaleProgress> out = <String, TaleProgress>{};
      for (final Object? r in decoded) {
        if (r is! Map) continue;
        final Object? id = r['id'];
        final Object? f = r['f'];
        final Object? at = r['at'];
        final LocalizedText? title = _text(r['t']);
        if (id is! String || f is! num || at is! int || title == null) {
          continue;
        }
        out[id] = TaleProgress(
          id: id,
          title: title,
          bookTitle: _text(r['b']),
          fraction: f.toDouble().clamp(0, 1),
          at: at,
        );
      }
      return ReadingState(tales: out);
    } on FormatException {
      return const ReadingState();
    }
  }

  static LocalizedText? _text(Object? v) {
    if (v is! Map) return null;
    final Object? gu = v['gu'];
    if (gu is! String || gu.isEmpty) return null;
    final Object? en = v['en'];
    return LocalizedText(gu: gu, en: en is String && en.isNotEmpty ? en : null);
  }

  /// Records that [id] has been read up to [fraction]. Never goes back:
  /// scrolling up to reread a line keeps the furthest point.
  Future<void> update(
    String id, {
    required LocalizedText title,
    LocalizedText? bookTitle,
    required double fraction,
  }) {
    final TaleProgress? old = state.tales[id];
    final double f = fraction.clamp(0, 1).toDouble();
    if (old != null && f <= old.fraction + 0.01 && old.at > 0) {
      // Only the time changes; save it now and then, not on every scroll.
      if (clock().millisecondsSinceEpoch - old.at < 60000) {
        return Future<void>.value();
      }
    }
    final Map<String, TaleProgress> next = Map<String, TaleProgress>.of(
      state.tales,
    );
    next[id] = TaleProgress(
      id: id,
      title: title,
      bookTitle: bookTitle,
      fraction: old == null ? f : (f > old.fraction ? f : old.fraction),
      at: clock().millisecondsSinceEpoch,
    );
    if (next.length > maxTales) {
      final List<TaleProgress> byAge = next.values.toList()
        ..sort((TaleProgress a, TaleProgress b) => a.at.compareTo(b.at));
      for (final TaleProgress p in byAge.take(next.length - maxTales)) {
        next.remove(p.id);
      }
    }
    return _save(ReadingState(tales: next));
  }

  /// Forgets a tale, so it can be read afresh.
  Future<void> forget(String id) {
    final Map<String, TaleProgress> next = Map<String, TaleProgress>.of(
      state.tales,
    )..remove(id);
    return _save(ReadingState(tales: next));
  }

  Future<void> _save(ReadingState next) async {
    state = next;
    Map<String, String> text(LocalizedText t) => <String, String>{
      'gu': t.gu,
      if (t.en != null) 'en': t.en!,
    };
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode(<Object>[
            for (final TaleProgress p in next.tales.values)
              <String, Object>{
                'id': p.id,
                't': text(p.title),
                if (p.bookTitle != null) 'b': text(p.bookTitle!),
                'f': double.parse(p.fraction.toStringAsFixed(3)),
                'at': p.at,
              },
          ]),
        );
  }
}

final readingProgressProvider =
    NotifierProvider<ReadingProgressController, ReadingState>(
      ReadingProgressController.new,
    );

/// The reader's text size, kept on this phone.
class ReaderScaleController extends Notifier<double> {
  static const String storageKey = 'reader_scale_v1';
  static const double min = 0.85;
  static const double max = 1.6;
  static const double step = 0.15;

  @override
  double build() {
    final double? v = ref
        .watch(sharedPreferencesProvider)
        .getDouble(storageKey);
    return v == null ? 1.0 : v.clamp(min, max).toDouble();
  }

  Future<void> bigger() => _set(state + step);
  Future<void> smaller() => _set(state - step);

  Future<void> _set(double v) async {
    state = double.parse(v.clamp(min, max).toStringAsFixed(2));
    await ref.read(sharedPreferencesProvider).setDouble(storageKey, state);
  }
}

final readerScaleProvider = NotifierProvider<ReaderScaleController, double>(
  ReaderScaleController.new,
);
