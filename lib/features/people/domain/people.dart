import '../../../models/culture_item.dart';
import '../../../models/localized_text.dart';
import '../../../models/people_info.dart';
import '../../../models/region.dart';

/// Loads every published People & stories item: people and books.
abstract interface class PeopleRepository {
  Future<List<PsEntry>> loadAll();
}

class EmptyPeopleRepository implements PeopleRepository {
  const EmptyPeopleRepository();

  @override
  Future<List<PsEntry>> loadAll() async => const <PsEntry>[];
}

/// One folk tale as a book lists it: enough for a card, without the text.
class TaleRef {
  const TaleRef({
    required this.id,
    required this.title,
    this.minutes,
    this.order,
    this.bookId,
    this.bookTitle,
  });

  final String id;
  final LocalizedText title;
  final int? minutes;
  final int? order;
  final String? bookId;
  final LocalizedText? bookTitle;

  /// Five minutes or less.
  bool get isShort => minutes != null && minutes! <= 5;
}

/// A published person or book, with the list-only details.
class PsEntry {
  const PsEntry({
    required this.item,
    this.featured = false,
    this.thumbUrl,
    this.tales = const <TaleRef>[],
  });

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  /// Books only: their stories, in book order.
  final List<TaleRef> tales;

  String get id => item.id;
  LocalizedText get title => item.title;
  PeopleInfo get info => item.people ?? const PeopleInfo();
  bool get isBook => info.isBook;
  bool get isPerson => info.isPerson;
  Region? get region => info.region;
  String? get image => thumbUrl ?? item.imageUrl;
  bool has(PsRole r) => info.roles.contains(r);

  /// The first letter of the Gujarati name, for the seal.
  String get initial {
    final String t = title.gu.trim();
    if (t.isEmpty) return '?';
    final List<int> runes = t.runes.toList();
    // Keep a following vowel sign or virama with the letter.
    int n = 1;
    while (n < runes.length && _isCombining(runes[n])) {
      n++;
    }
    return String.fromCharCodes(runes.take(n));
  }

  static bool _isCombining(int r) =>
      (r >= 0x0A81 && r <= 0x0A83) ||
      r == 0x0ABC ||
      (r >= 0x0ABE && r <= 0x0ACD) ||
      (r >= 0x0AE2 && r <= 0x0AE3);
}

/// Featured first, then people by birth year (unknown last), then by name.
List<PsEntry> sortPeople(List<PsEntry> all) =>
    List<PsEntry>.of(all)..sort((PsEntry a, PsEntry b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      final int? ya = a.info.born ?? a.info.year;
      final int? yb = b.info.born ?? b.info.year;
      if (ya != yb) {
        if (ya == null) return 1;
        if (yb == null) return -1;
        return ya.compareTo(yb);
      }
      return a.title.gu.compareTo(b.title.gu);
    });

List<PsEntry> books(List<PsEntry> all) => <PsEntry>[
  for (final PsEntry e in all)
    if (e.isBook) e,
];

List<PsEntry> persons(List<PsEntry> all) => <PsEntry>[
  for (final PsEntry e in all)
    if (e.isPerson) e,
];

/// Every tale of every book, in book order, each once.
List<TaleRef> allTales(List<PsEntry> all) {
  final Set<String> seen = <String>{};
  return <TaleRef>[
    for (final PsEntry b in books(all))
      for (final TaleRef t in b.tales)
        if (seen.add(t.id)) t,
  ];
}

/// The tale for [day]: the same all day, a different one each day, going
/// through every tale before any comes back.
TaleRef? taleOfDay(List<TaleRef> tales, DateTime day) {
  if (tales.isEmpty) return null;
  final int n = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(2024))
      .inDays;
  // Stride through the list so neighbours in a book don't follow each other.
  final int len = tales.length;
  int stride = 7;
  while (_gcd(stride, len) != 1) {
    stride++;
  }
  return tales[(n * stride) % len];
}

/// The person for [day], the same way.
PsEntry? personOfDay(List<PsEntry> people, DateTime day) {
  if (people.isEmpty) return null;
  final int n = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(2024))
      .inDays;
  return people[(n * 5 + 3) % people.length];
}

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

List<TaleRef> shortTales(List<TaleRef> tales) => <TaleRef>[
  for (final TaleRef t in tales)
    if (t.isShort) t,
];

List<PsEntry> withRole(List<PsEntry> all, PsRole r) => <PsEntry>[
  for (final PsEntry e in persons(all))
    if (e.has(r)) e,
];

/// The roles at least one person has, in their order.
List<PsRole> rolesPresent(List<PsEntry> all) => <PsRole>[
  for (final PsRole r in PsRole.values)
    if (persons(all).any((PsEntry e) => e.has(r))) r,
];

/// The centuries people were born in, earliest first.
List<int> centuriesPresent(List<PsEntry> all) =>
    <int>{
      for (final PsEntry e in persons(all))
        if (e.info.century case final int c) c,
    }.toList()
      ..sort();

List<PsEntry> bornInCentury(List<PsEntry> all, int century) => <PsEntry>[
  for (final PsEntry e in persons(all))
    if (e.info.century == century) e,
];

List<PsEntry> inRegion(List<PsEntry> all, Region r) => <PsEntry>[
  for (final PsEntry e in persons(all))
    if (e.region == r) e,
];

/// People whose name, birthplace or roles' words contain [query].
List<PsEntry> searchPeople(List<PsEntry> people, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return people;
  bool hit(LocalizedText? t) =>
      t != null &&
      (t.gu.toLowerCase().contains(q) ||
          (t.en?.toLowerCase().contains(q) ?? false));
  return <PsEntry>[
    for (final PsEntry e in people)
      if (hit(e.title) || hit(e.info.birthplace) || hit(e.item.location)) e,
  ];
}

/// Tales whose title or book contains [query].
List<TaleRef> searchTales(List<TaleRef> tales, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) return tales;
  bool hit(LocalizedText? t) =>
      t != null &&
      (t.gu.toLowerCase().contains(q) ||
          (t.en?.toLowerCase().contains(q) ?? false));
  return <TaleRef>[
    for (final TaleRef t in tales)
      if (hit(t.title) || hit(t.bookTitle)) t,
  ];
}

/// The tales of the book [bookId] around [taleId]: the one before and after.
({TaleRef? previous, TaleRef? next}) neighbours(
  List<PsEntry> all,
  String bookId,
  String taleId,
) {
  for (final PsEntry b in books(all)) {
    if (b.id != bookId) continue;
    final int i = b.tales.indexWhere((TaleRef t) => t.id == taleId);
    if (i < 0) break;
    return (
      previous: i > 0 ? b.tales[i - 1] : null,
      next: i + 1 < b.tales.length ? b.tales[i + 1] : null,
    );
  }
  return (previous: null, next: null);
}

/// Total reading time of [tales], in minutes.
int totalMinutes(Iterable<TaleRef> tales) =>
    tales.fold<int>(0, (int s, TaleRef t) => s + (t.minutes ?? 0));

/// A question for the "Who am I?" quiz: clues about [answer], and four
/// names to pick from, the answer among them.
class PsQuestion {
  const PsQuestion({required this.answer, required this.choices});

  final PsEntry answer;
  final List<PsEntry> choices;
}

/// People with enough clues for a fair question: a role, and a birthplace
/// or a birth year.
List<PsEntry> quizzable(List<PsEntry> all) => <PsEntry>[
  for (final PsEntry e in persons(all))
    if (e.info.roles.isNotEmpty &&
        (e.info.birthplace != null || e.info.born != null))
      e,
];

/// [count] questions from [all], seeded so a round can be replayed in tests.
List<PsQuestion> buildQuiz(List<PsEntry> all, {int count = 8, int seed = 0}) {
  final List<PsEntry> pool = quizzable(all);
  if (pool.length < 4) return const <PsQuestion>[];
  final List<PsEntry> order = List<PsEntry>.of(pool);
  _shuffle(order, seed);
  final List<PsQuestion> out = <PsQuestion>[];
  for (int q = 0; q < count && q < order.length; q++) {
    final PsEntry answer = order[q];
    final List<PsEntry> others = <PsEntry>[
      for (final PsEntry e in pool)
        if (e.id != answer.id) e,
    ];
    // Prefer wrong answers who share a role, so the clue still matters.
    others.sort((PsEntry a, PsEntry b) {
      final bool sa = a.info.roles.any(answer.info.roles.contains);
      final bool sb = b.info.roles.any(answer.info.roles.contains);
      if (sa != sb) return sa ? -1 : 1;
      return 0;
    });
    final List<PsEntry> wrong = others.take(6).toList();
    _shuffle(wrong, seed + q + 1);
    final List<PsEntry> choices = <PsEntry>[answer, ...wrong.take(3)];
    _shuffle(choices, seed * 31 + q);
    out.add(PsQuestion(answer: answer, choices: choices));
  }
  return out;
}

void _shuffle<T>(List<T> list, int seed) {
  int s = (seed * 2654435761 + 12345) & 0x7fffffff;
  for (int i = list.length - 1; i > 0; i--) {
    s = (s * 1103515245 + 12345) & 0x7fffffff;
    final int j = s % (i + 1);
    final T t = list[i];
    list[i] = list[j];
    list[j] = t;
  }
}
