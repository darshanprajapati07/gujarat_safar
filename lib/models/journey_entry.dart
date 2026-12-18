import 'localized_text.dart';

/// What kind of page the user opened.
enum JourneyKind { region, culture, artisan, story, video }

/// One thing the user opened, kept on the device only.
///
/// [title] is a snapshot taken when the page was opened, so the Journey tab
/// can list it without loading the item again. Regions have no title because
/// their names come from localization.
class JourneyEntry {
  const JourneyEntry({
    required this.kind,
    required this.id,
    required this.visitedAt,
    this.title,
    this.isPlace = false,
    this.category,
    DateTime? firstAt,
  }) : firstAt = firstAt ?? visitedAt;

  final JourneyKind kind;
  final String id;
  final DateTime visitedAt;
  final LocalizedText? title;

  /// A culture entry that is a place (category `places`), labelled as such.
  final bool isPlace;

  /// Culture entries: the Explore category's name (e.g. "crafts"), for the
  /// passport. Missing on entries recorded before it was kept.
  final String? category;

  /// When it was first opened (reopening only moves [visitedAt]).
  final DateTime firstAt;

  Map<String, Object?> toJson() {
    final LocalizedText? t = title;
    return <String, Object?>{
      'kind': kind.name,
      'id': id,
      'at': visitedAt.millisecondsSinceEpoch,
      if (t != null) 'gu': t.gu,
      if (t?.en != null) 'en': t!.en,
      if (isPlace) 'place': true,
      if (category != null) 'cat': category,
      if (firstAt != visitedAt) 'first': firstAt.millisecondsSinceEpoch,
    };
  }

  /// Returns `null` for anything malformed, so bad stored data is dropped.
  static JourneyEntry? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final Object? kindName = json['kind'];
    final Object? id = json['id'];
    final Object? at = json['at'];
    if (kindName is! String || id is! String || id.isEmpty || at is! int) {
      return null;
    }
    final JourneyKind? kind = JourneyKind.values.asNameMap()[kindName];
    if (kind == null) return null;
    final Object? gu = json['gu'];
    final Object? en = json['en'];
    return JourneyEntry(
      kind: kind,
      id: id,
      visitedAt: DateTime.fromMillisecondsSinceEpoch(at),
      title: gu is String
          ? LocalizedText(gu: gu, en: en is String ? en : null)
          : null,
      isPlace: json['place'] == true,
      category: json['cat'] is String ? json['cat'] as String : null,
      firstAt: json['first'] is int
          ? DateTime.fromMillisecondsSinceEpoch(json['first'] as int)
          : null,
    );
  }
}
