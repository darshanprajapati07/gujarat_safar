/// What a suggestion is about.
enum SuggestionKind { correction, place, tradition, artisan, other }

/// For a correction: what kind of problem it is.
enum CorrectionIssue { wrongInfo, spelling, photo, missing, changed, other }

/// How the sender knows: helps the team decide how to check it.
enum SuggestionBasis { seen, local, online }

/// The structured part of a suggestion. Every field is optional.
class SuggestionDetails {
  const SuggestionDetails({
    this.name,
    this.region,
    this.place,
    this.issue,
    this.basis,
  });

  static const int maxName = 120;

  /// The place, tradition or artisan's name.
  final String? name;

  /// A region id, e.g. "kutch".
  final String? region;

  /// Village, town or city.
  final String? place;
  final CorrectionIssue? issue;
  final SuggestionBasis? basis;

  static String? _clean(String? v) {
    final String t = (v ?? '').trim();
    if (t.isEmpty) return null;
    return t.length > maxName ? t.substring(0, maxName) : t;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    if (_clean(name) != null) 'name': _clean(name),
    if (region != null) 'region': region,
    if (_clean(place) != null) 'place': _clean(place),
    if (issue != null) 'issue': issue!.name,
    if (basis != null) 'basis': basis!.name,
  };

  static SuggestionDetails fromJson(Map<String, dynamic> d) =>
      SuggestionDetails(
        name: d['name'] is String ? d['name'] as String : null,
        region: d['region'] is String ? d['region'] as String : null,
        place: d['place'] is String ? d['place'] as String : null,
        issue: CorrectionIssue.values.asNameMap()[d['issue']],
        basis: SuggestionBasis.values.asNameMap()[d['basis']],
      );
}

/// The team's answer so far.
enum SuggestionStatus { newOne, accepted, declined, done }

/// The page a correction is about.
class SuggestionTarget {
  const SuggestionTarget({
    required this.collection,
    required this.id,
    this.title,
  });

  /// A Firestore content collection, e.g. "culture".
  final String collection;
  final String id;
  final String? title;

  Map<String, Object?> toJson() => <String, Object?>{
    'col': collection,
    'id': id,
    if (title != null && title!.isNotEmpty)
      'title': title!.length > 200 ? title!.substring(0, 200) : title,
  };

  static SuggestionTarget? tryFromJson(Object? j) {
    if (j is! Map || j['col'] is! String || j['id'] is! String) return null;
    return SuggestionTarget(
      collection: j['col'] as String,
      id: j['id'] as String,
      title: j['title'] is String ? j['title'] as String : null,
    );
  }
}

class Suggestion {
  const Suggestion({
    required this.id,
    required this.kind,
    required this.text,
    required this.status,
    this.createdAt,
    this.source,
    this.target,
    this.reviewNote,
    this.details = const SuggestionDetails(),
  });

  static const int minText = 10;
  static const int maxText = 2000;

  final String id;
  final SuggestionKind kind;
  final String text;
  final SuggestionStatus status;
  final DateTime? createdAt;
  final String? source;
  final SuggestionTarget? target;

  /// What the team wrote back, if anything.
  final String? reviewNote;
  final SuggestionDetails details;

  static SuggestionStatus statusOf(Object? v) => switch (v) {
    'accepted' => SuggestionStatus.accepted,
    'declined' => SuggestionStatus.declined,
    'done' => SuggestionStatus.done,
    _ => SuggestionStatus.newOne,
  };

  static Suggestion? tryFrom(String id, Map<String, dynamic> d) {
    final SuggestionKind? kind = SuggestionKind.values.asNameMap()[d['kind']];
    final Object? text = d['text'];
    if (kind == null || text is! String) return null;
    final Object? at = d['createdAt'];
    return Suggestion(
      id: id,
      kind: kind,
      text: text,
      status: statusOf(d['status']),
      // The repository turns Firestore timestamps into DateTime first.
      createdAt: at is DateTime ? at : null,
      source: d['source'] is String ? d['source'] as String : null,
      target: SuggestionTarget.tryFromJson(d['target']),
      reviewNote:
          d['reviewNote'] is String && (d['reviewNote'] as String).isNotEmpty
          ? d['reviewNote'] as String
          : null,
      details: SuggestionDetails.fromJson(d),
    );
  }
}

/// True when [raw] is empty or an https link.
bool isValidSourceLink(String raw) {
  final String v = raw.trim();
  if (v.isEmpty) return true;
  final Uri? u = Uri.tryParse(v);
  return u != null &&
      u.scheme == 'https' &&
      u.host.contains('.') &&
      v.length <= 500;
}

abstract interface class SuggestionsRepository {
  Future<void> send({
    required String uid,
    required SuggestionKind kind,
    required String text,
    String? source,
    SuggestionTarget? target,
    SuggestionDetails details = const SuggestionDetails(),
    required String lang,
    String? appVersion,
  });

  Future<List<Suggestion>> mine(String uid);

  Future<void> delete(String id);

  /// Removes all of [uid]'s suggestions (when deleting the account).
  Future<void> deleteAllMine(String uid);
}
