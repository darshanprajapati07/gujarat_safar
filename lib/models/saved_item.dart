import 'localized_text.dart';

/// What kind of page was saved. Places join this list when a place page exists.
enum SavedKind { culture, artisan, product, story, video }

/// One saved item. [title] and [savedAt] come from a snapshot taken when the
/// user saved it. Both are `null` for older saves that only stored an ID.
class SavedItem {
  const SavedItem({
    required this.kind,
    required this.id,
    this.title,
    this.savedAt,
  });

  final SavedKind kind;
  final String id;
  final LocalizedText? title;
  final DateTime? savedAt;

  String get key => '${kind.name}:$id';

  Map<String, Object?> toJson() {
    final LocalizedText? t = title;
    final DateTime? at = savedAt;
    return <String, Object?>{
      'kind': kind.name,
      'id': id,
      if (at != null) 'at': at.millisecondsSinceEpoch,
      if (t != null) 'gu': t.gu,
      if (t?.en != null) 'en': t!.en,
    };
  }

  /// Returns `null` for anything malformed, so bad stored data is dropped.
  static SavedItem? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final Object? kindName = json['kind'];
    final Object? id = json['id'];
    final Object? at = json['at'];
    if (kindName is! String || id is! String || id.isEmpty) return null;
    final SavedKind? kind = SavedKind.values.asNameMap()[kindName];
    if (kind == null) return null;
    final Object? gu = json['gu'];
    final Object? en = json['en'];
    return SavedItem(
      kind: kind,
      id: id,
      savedAt: at is int ? DateTime.fromMillisecondsSinceEpoch(at) : null,
      title: gu is String
          ? LocalizedText(gu: gu, en: en is String ? en : null)
          : null,
    );
  }
}
