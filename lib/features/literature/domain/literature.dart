import 'dart:math' as math;

import '../../../models/culture_item.dart';
import '../../../models/literature_info.dart';
import '../../../models/localized_text.dart';

/// Loads every published literature entry.
abstract interface class LiteratureRepository {
  Future<List<LitEntry>> loadAll();
}

class EmptyLiteratureRepository implements LiteratureRepository {
  const EmptyLiteratureRepository();

  @override
  Future<List<LitEntry>> loadAll() async => const <LitEntry>[];
}

/// A published literature entry, with the list-only details.
class LitEntry {
  const LitEntry({required this.item, this.featured = false, this.thumbUrl});

  final CultureItem item;
  final bool featured;
  final String? thumbUrl;

  String get id => item.id;
  LocalizedText get title => item.title;
  LiteratureInfo get info => item.literature ?? const LiteratureInfo();
  LitKind? get kind => info.kind;
  LitEra? get era => info.era;
  String? get image => thumbUrl ?? item.imageUrl;

  /// The year to place it on a timeline: a work's year, else a writer's
  /// birth.
  int? get when => info.year ?? info.born;

  /// "1833–1886", "b. 1947" style spans are built by the UI from these.
  bool get hasLife => info.born != null || info.died != null;
}

/// Everything sorted for showing: featured first, then oldest first, then
/// by Gujarati name.
List<LitEntry> sortLit(List<LitEntry> all) =>
    List<LitEntry>.of(all)..sort((LitEntry a, LitEntry b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      final int byEra = (a.era?.index ?? LitEra.values.length).compareTo(
        b.era?.index ?? LitEra.values.length,
      );
      if (byEra != 0) return byEra;
      final int byYear = (a.when ?? 9999).compareTo(b.when ?? 9999);
      return byYear != 0 ? byYear : a.title.gu.compareTo(b.title.gu);
    });

List<LitEntry> ofKind(List<LitEntry> all, LitKind kind) => <LitEntry>[
  for (final LitEntry e in all)
    if (e.kind == kind) e,
];

/// Gujarati letters in the order of the varnamala, for the index.
const List<String> gujaratiLetters = <String>[
  'અ', 'આ', 'ઇ', 'ઈ', 'ઉ', 'ઊ', 'ઋ', 'એ', 'ઐ', 'ઓ', 'ઔ', //
  'ક', 'ખ', 'ગ', 'ઘ', 'ચ', 'છ', 'જ', 'ઝ', 'ટ', 'ઠ', 'ડ', 'ઢ', 'ણ', //
  'ત', 'થ', 'દ', 'ધ', 'ન', 'પ', 'ફ', 'બ', 'ભ', 'મ', 'ય', 'ર', 'લ', //
  'વ', 'શ', 'ષ', 'સ', 'હ', 'ળ',
];

/// The letter a Gujarati name is filed under: its first letter, or null
/// when it does not start with one.
String? initialOf(String name) {
  final String t = name.trim();
  if (t.isEmpty) return null;
  final String first = String.fromCharCode(t.runes.first);
  return gujaratiLetters.contains(first) ? first : null;
}

/// What a list is narrowed to. Every choice combines.
class LitFilter {
  const LitFilter({
    this.kind,
    this.era,
    this.family,
    this.letter,
    this.words = '',
  });

  final LitKind? kind;
  final LitEra? era;
  final LitFamily? family;
  final String? letter;
  final String words;

  bool get isEmpty =>
      era == null && family == null && letter == null && words.trim().isEmpty;

  LitFilter copyWith({
    LitKind? Function()? kind,
    LitEra? Function()? era,
    LitFamily? Function()? family,
    String? Function()? letter,
    String? words,
  }) => LitFilter(
    kind: kind == null ? this.kind : kind(),
    era: era == null ? this.era : era(),
    family: family == null ? this.family : family(),
    letter: letter == null ? this.letter : letter(),
    words: words ?? this.words,
  );

  bool matches(LitEntry e) {
    if (kind != null && e.kind != kind) return false;
    if (era != null && e.era != era) return false;
    if (family != null &&
        !e.info.forms.any((LitForm f) => f.family == family)) {
      return false;
    }
    if (letter != null && initialOf(e.title.gu) != letter) return false;
    final String q = words.trim().toLowerCase();
    if (q.isEmpty) return true;
    final LiteratureInfo i = e.info;
    final List<String?> hay = <String?>[
      e.title.gu,
      e.title.en,
      i.penName?.gu,
      i.penName?.en,
      i.author?.title.gu,
      i.author?.title.en,
      e.item.location?.gu,
      e.item.location?.en,
      for (final LocalizedText w in i.notableWorks) ...<String?>[w.gu, w.en],
    ];
    return hay.any((String? s) => s != null && s.toLowerCase().contains(q));
  }
}

/// Entries grouped by age, oldest first; undated ones last.
Map<LitEra?, List<LitEntry>> groupByEra(List<LitEntry> all) {
  final Map<LitEra?, List<LitEntry>> out = <LitEra?, List<LitEntry>>{};
  for (final LitEra? era in <LitEra?>[...LitEra.values, null]) {
    final List<LitEntry> here = <LitEntry>[
      for (final LitEntry e in all)
        if (e.era == era) e,
    ];
    if (here.isNotEmpty) out[era] = here;
  }
  return out;
}

/// The works a writer wrote, by the writer's page id, oldest first.
List<LitEntry> worksBy(List<LitEntry> all, String writerId) {
  final List<LitEntry> works = <LitEntry>[
    for (final LitEntry e in all)
      if (e.kind == LitKind.work && e.info.author?.id == writerId) e,
  ];
  return works..sort(
    (LitEntry a, LitEntry b) =>
        (a.info.year ?? 9999).compareTo(b.info.year ?? 9999),
  );
}

/// Writers, works and forms that belong to one age.
List<LitEntry> inEra(List<LitEntry> all, LitEra era) => <LitEntry>[
  for (final LitEntry e in all)
    if (e.era == era && e.kind != LitKind.era) e,
];

/// The page that describes an age, if the team wrote one.
LitEntry? eraPage(List<LitEntry> all, LitEra era) {
  for (final LitEntry e in all) {
    if (e.kind == LitKind.era && e.era == era) return e;
  }
  return null;
}

/// Entries written in, or about, one form.
List<LitEntry> ofForm(List<LitEntry> all, LitForm form) => <LitEntry>[
  for (final LitEntry e in all)
    if (e.kind != LitKind.form && e.info.forms.contains(form)) e,
];

/// The "firsts" of Gujarati literature, in the order they happened.
List<LitEntry> firsts(List<LitEntry> all) {
  final List<LitEntry> out = <LitEntry>[
    for (final LitEntry e in all)
      if (e.info.firstOf != null) e,
  ];
  return out..sort(
    (LitEntry a, LitEntry b) => (a.when ?? 9999).compareTo(b.when ?? 9999),
  );
}

/// A famous line, with whose it is.
class LitQuote {
  const LitQuote({required this.line, required this.writer});

  final LocalizedText line;
  final LitEntry writer;
}

List<LitQuote> allQuotes(List<LitEntry> all) => <LitQuote>[
  for (final LitEntry e in all)
    for (final LocalizedText l in e.info.lines) LitQuote(line: l, writer: e),
];

/// The same line all day, a different one the next.
LitQuote? quoteOfDay(List<LitEntry> all, DateTime day) {
  final List<LitQuote> quotes = allQuotes(all);
  if (quotes.isEmpty) return null;
  final int n = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2024)).inDays;
  return quotes[n % quotes.length];
}

/// One moment in a writer's life, for the life line.
class LifeEvent {
  const LifeEvent({required this.year, this.work, this.born = false});

  final int year;

  /// A work that came out that year; null for birth and death.
  final LitEntry? work;

  /// True for birth, false for death when [work] is null.
  final bool born;
}

/// Birth, dated works, death; in order. Empty when nothing is dated.
List<LifeEvent> lifeLine(LitEntry writer, List<LitEntry> all) {
  final LiteratureInfo i = writer.info;
  final List<LifeEvent> out = <LifeEvent>[
    if (i.born != null) LifeEvent(year: i.born!, born: true),
    for (final LitEntry w in worksBy(all, writer.id))
      if (w.info.year != null) LifeEvent(year: w.info.year!, work: w),
    if (i.died != null) LifeEvent(year: i.died!),
  ];
  return out.length < 2 ? const <LifeEvent>[] : out;
}

/// What a quiz question asks.
enum QuizAsk { wroteWork, saidLine, penName }

/// "Who wrote X?" with four writers to choose from.
class QuizQuestion {
  const QuizQuestion({
    required this.ask,
    required this.subject,
    required this.choices,
    required this.answer,
    this.work,
  });

  final QuizAsk ask;

  /// The work's title, the line, or the pen name.
  final LocalizedText subject;
  final List<LitEntry> choices;
  final LitEntry answer;

  /// The work asked about, to open after answering.
  final LitEntry? work;
}

/// Up to [count] questions built only from what the team has published.
/// Wrong choices come from the same age when there are enough.
List<QuizQuestion> buildQuiz(
  List<LitEntry> all, {
  required math.Random random,
  int count = 8,
}) {
  final List<LitEntry> writers = ofKind(all, LitKind.writer);
  if (writers.length < 4) return const <QuizQuestion>[];
  final Map<String, LitEntry> byId = <String, LitEntry>{
    for (final LitEntry w in writers) w.id: w,
  };
  final List<(QuizAsk, LocalizedText, LitEntry, LitEntry?)> pool =
      <(QuizAsk, LocalizedText, LitEntry, LitEntry?)>[
        for (final LitEntry w in ofKind(all, LitKind.work))
          if (byId[w.info.author?.id] case final LitEntry a)
            (QuizAsk.wroteWork, w.title, a, w),
        for (final LitEntry w in writers)
          for (final LocalizedText l in w.info.lines)
            (QuizAsk.saidLine, l, w, null),
        for (final LitEntry w in writers)
          // Only a pen name that differs from the name asked is a question.
          if (w.info.penName case final LocalizedText p when p.gu != w.title.gu)
            (QuizAsk.penName, p, w, null),
      ]..shuffle(random);
  final List<QuizQuestion> out = <QuizQuestion>[];
  final Set<String> used = <String>{};
  for (final (
        QuizAsk ask,
        LocalizedText subject,
        LitEntry answer,
        LitEntry? work,
      )
      in pool) {
    if (out.length >= count) break;
    // Don't ask the same thing twice in one round.
    if (!used.add('${ask.name}:${subject.gu}')) continue;
    final List<LitEntry> same = <LitEntry>[
      for (final LitEntry w in writers)
        if (w.id != answer.id && w.era == answer.era) w,
    ]..shuffle(random);
    final List<LitEntry> other = <LitEntry>[
      for (final LitEntry w in writers)
        if (w.id != answer.id && w.era != answer.era) w,
    ]..shuffle(random);
    final List<LitEntry> wrong = <LitEntry>[...same, ...other].take(3).toList();
    out.add(
      QuizQuestion(
        ask: ask,
        subject: subject,
        choices: <LitEntry>[answer, ...wrong]..shuffle(random),
        answer: answer,
        work: work,
      ),
    );
  }
  return out;
}
