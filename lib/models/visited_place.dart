import 'localized_text.dart';

/// A place the user marked "I've been here". Kept on the device only.
///
/// [title] and [location] are snapshots taken when marked, so the Journey
/// tab can list visits without loading every place again.
class VisitedPlace {
  const VisitedPlace({
    required this.id,
    required this.title,
    required this.visitedOn,
    this.location,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText? location;
  final DateTime visitedOn;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'gu': title.gu,
        if (title.en != null) 'en': title.en,
        if (location != null) 'locGu': location!.gu,
        if (location?.en != null) 'locEn': location!.en,
        'on': visitedOn.millisecondsSinceEpoch,
      };

  /// Returns `null` for anything malformed, so bad stored data is dropped.
  static VisitedPlace? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final Object? id = json['id'];
    final Object? gu = json['gu'];
    final Object? on = json['on'];
    if (id is! String || id.isEmpty || gu is! String || on is! int) {
      return null;
    }
    final Object? en = json['en'];
    final Object? locGu = json['locGu'];
    final Object? locEn = json['locEn'];
    return VisitedPlace(
      id: id,
      title: LocalizedText(gu: gu, en: en is String ? en : null),
      location: locGu is String
          ? LocalizedText(gu: locGu, en: locEn is String ? locEn : null)
          : null,
      visitedOn: DateTime.fromMillisecondsSinceEpoch(on),
    );
  }
}
