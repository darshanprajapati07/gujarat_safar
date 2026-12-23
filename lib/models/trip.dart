import 'localized_text.dart';

/// What a trip stop points at.
enum TripStopKind { culture, artisan, event, stall }

/// One stop in a trip: a snapshot of the item taken when it was added, so a
/// trip shows (and opens Maps) without loading every item again.
class TripStop {
  const TripStop({
    required this.kind,
    required this.id,
    required this.title,
    this.location,
    this.mapQuery,
    this.isPlace = false,
    this.image,
  });

  final TripStopKind kind;
  final String id;
  final LocalizedText title;
  final LocalizedText? location;

  /// The item's own Maps search text, when its editors set one.
  final String? mapQuery;

  /// A culture item in the Places category.
  final bool isPlace;

  /// The item's photo when it was added, for the trip's cover and timeline.
  final String? image;

  String get key => '${kind.name}:$id';

  /// Only https links are kept as photos.
  static String? _https(String? url) =>
      url != null && url.startsWith('https://') && url.length <= 1000
      ? url
      : null;

  /// What to search for in Maps: the editors' text, else name and place
  /// (English when available, as Maps reads it more reliably).
  String get mapsText {
    final String? q = mapQuery?.trim();
    if (q != null && q.isNotEmpty) return q;
    String pick(LocalizedText t) =>
        (t.en != null && t.en!.trim().isNotEmpty) ? t.en!.trim() : t.gu;
    return <String>[
      pick(title),
      if (location != null) pick(location!),
    ].join(', ');
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'k': kind.name,
    'id': id,
    'gu': title.gu,
    if (title.en != null) 'en': title.en,
    if (location != null) 'locGu': location!.gu,
    if (location?.en != null) 'locEn': location!.en,
    if (mapQuery != null) 'map': mapQuery,
    if (isPlace) 'place': true,
    if (image != null) 'img': image,
  };

  static TripStop? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final TripStopKind? kind = TripStopKind.values.asNameMap()[json['k']];
    final Object? id = json['id'];
    final Object? gu = json['gu'];
    if (kind == null || id is! String || id.isEmpty || gu is! String) {
      return null;
    }
    String? str(String k) => json[k] is String ? json[k] as String : null;
    final String? locGu = str('locGu');
    return TripStop(
      kind: kind,
      id: id,
      title: LocalizedText(gu: gu, en: str('en')),
      location: locGu == null
          ? null
          : LocalizedText(gu: locGu, en: str('locEn')),
      mapQuery: str('map'),
      isPlace: json['place'] == true,
      image: _https(str('img')),
    );
  }
}

/// A trip the user plans: a name, an optional start date, and stops
/// arranged in days. Kept on the device and in the account backup.
class Trip {
  const Trip({
    required this.id,
    required this.title,
    required this.days,
    required this.updatedAt,
    this.startDate,
    this.notes = '',
    this.done = const <String>{},
  });

  static const int maxDays = 30;
  static const int maxStops = 60;

  final String id;
  final String title;
  final DateTime? startDate;
  final List<List<TripStop>> days;
  final String notes;
  final DateTime updatedAt;

  /// Keys ([TripStop.key]) of the stops ticked off on the way.
  final Set<String> done;

  bool isDone(TripStop stop) => done.contains(stop.key);

  /// The first stop photo, used as the trip's cover.
  String? get coverImage {
    for (final List<TripStop> d in days) {
      for (final TripStop s in d) {
        if (s.image != null) return s.image;
      }
    }
    return null;
  }

  int get stopCount =>
      days.fold<int>(0, (int n, List<TripStop> d) => n + d.length);

  bool contains(TripStop stop) =>
      days.any((List<TripStop> d) => d.any((TripStop s) => s.key == stop.key));

  /// The trip's dates, when it has a start date.
  DateTime? get lastDate => startDate == null
      ? null
      : DateTime(
          startDate!.year,
          startDate!.month,
          startDate!.day + days.length - 1,
        );

  DateTime? dateOfDay(int day) => startDate == null
      ? null
      : DateTime(startDate!.year, startDate!.month, startDate!.day + day);

  Trip copyWith({
    String? title,
    DateTime? startDate,
    bool clearStartDate = false,
    List<List<TripStop>>? days,
    String? notes,
    DateTime? updatedAt,
    Set<String>? done,
  }) => Trip(
    id: id,
    title: title ?? this.title,
    startDate: clearStartDate ? null : (startDate ?? this.startDate),
    days: days ?? this.days,
    notes: notes ?? this.notes,
    updatedAt: updatedAt ?? this.updatedAt,
    done: done ?? this.done,
  );

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime? _parseDate(Object? v) {
    if (v is! String) return null;
    final RegExpMatch? m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(v);
    if (m == null) return null;
    final DateTime d = DateTime(
      int.parse(m[1]!),
      int.parse(m[2]!),
      int.parse(m[3]!),
    );
    return d.month == int.parse(m[2]!) ? d : null;
  }

  /// 'at' is the update time: the account backup keeps the newer copy.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'at': updatedAt.millisecondsSinceEpoch,
    'title': title,
    if (startDate != null) 'start': _date(startDate!),
    'days': <Object?>[
      for (final List<TripStop> d in days)
        <Object?>[for (final TripStop s in d) s.toJson()],
    ],
    if (notes.isNotEmpty) 'notes': notes,
    if (done.isNotEmpty) 'done': done.toList(),
  };

  static Trip? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final Object? id = json['id'];
    final Object? at = json['at'];
    final Object? title = json['title'];
    final Object? rawDays = json['days'];
    if (id is! String || id.isEmpty || at is! int || title is! String) {
      return null;
    }
    final List<List<TripStop>> days = <List<TripStop>>[
      if (rawDays is List)
        for (final Object? d in rawDays.take(maxDays))
          if (d is List)
            d.map(TripStop.tryFromJson).whereType<TripStop>().toList(),
    ];
    return Trip(
      id: id,
      title: title,
      startDate: _parseDate(json['start']),
      days: days.isEmpty ? <List<TripStop>>[<TripStop>[]] : days,
      notes: json['notes'] is String ? json['notes'] as String : '',
      updatedAt: DateTime.fromMillisecondsSinceEpoch(at),
      done: <String>{
        if (json['done'] is List)
          for (final Object? k in (json['done'] as List).take(maxStops))
            if (k is String && k.length <= 200) k,
      },
    );
  }
}
