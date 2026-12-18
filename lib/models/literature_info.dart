import 'featured_item.dart';
import 'localized_text.dart';

/// What a literature entry is. Names match `litKind` in the database
/// (tools/admin/src/schema.js), as do the other enums here.
enum LitKind { writer, work, form, era, award, institution }

/// The ages of Gujarati literature, oldest first, as literary historians
/// divide them (Dhirubhai Thaker, "Gujarati Sahityani Vikasrekha").
enum LitEra {
  pragNarsinh(1000, 1450),
  bhakti(1450, 1850),
  sudharak(1850, 1885),
  pandit(1885, 1915),
  gandhi(1915, 1945),
  anuGandhi(1940, 1955),
  adhunik(1955, 1985),
  anuAdhunik(1985, null);

  const LitEra(this.from, this.to);

  /// Years in the common era; [to] is null for the age still going on.
  final int from;
  final int? to;
}

/// Kinds of writing. Grouped by [LitFamily] for colour and filters.
enum LitForm {
  pad,
  bhajan,
  prabhatiyu,
  garbi,
  akhyan,
  ras,
  phagu,
  chhappa,
  duho,
  khandkavya,
  sonnet,
  geet,
  ghazal,
  kavita,
  novel,
  shortStory,
  play,
  bhavai,
  essay,
  humour,
  autobiography,
  biography,
  criticism,
  children,
  folk,
  travel,
  dictionary,
  grammar,
  journalism,
  translation;

  LitFamily get family => switch (this) {
    pad ||
    bhajan ||
    prabhatiyu ||
    garbi ||
    akhyan ||
    ras ||
    phagu ||
    chhappa ||
    duho ||
    khandkavya ||
    sonnet ||
    geet ||
    ghazal ||
    kavita => LitFamily.verse,
    novel || shortStory => LitFamily.fiction,
    play || bhavai => LitFamily.stage,
    essay ||
    humour ||
    autobiography ||
    biography ||
    criticism ||
    travel ||
    journalism => LitFamily.prose,
    children || folk => LitFamily.folk,
    dictionary || grammar || translation => LitFamily.scholarship,
  };
}

enum LitFamily { verse, fiction, stage, prose, folk, scholarship }

/// What makes a culture item a piece of literature: a writer, a work, a
/// form, an age, an award or an institution. Everything is optional.
class LiteratureInfo {
  const LiteratureInfo({
    this.kind,
    this.era,
    this.forms = const <LitForm>[],
    this.penName,
    this.born,
    this.died,
    this.lifeNote,
    this.year,
    this.author,
    this.people = const <FeaturedItem>[],
    this.notableWorks = const <LocalizedText>[],
    this.awards = const <LocalizedText>[],
    this.firstOf,
    this.lines = const <LocalizedText>[],
    this.readUrl,
  });

  final LitKind? kind;
  final LitEra? era;

  /// For a writer, what they wrote; for a work, its form first; for a form
  /// page, the form it describes.
  final List<LitForm> forms;

  /// The name a writer is known by, e.g. "કલાપી".
  final LocalizedText? penName;

  /// Years of birth and death. Old dates are often uncertain: then
  /// [lifeNote] says so in words.
  final int? born;
  final int? died;
  final LocalizedText? lifeNote;

  /// When a work came out, an award began, or an institution was founded.
  final int? year;

  /// Who wrote a work.
  final FeaturedItem? author;

  /// Writers linked to an age, form, award or institution.
  final List<FeaturedItem> people;

  /// Works named in words, with years where known.
  final List<LocalizedText> notableWorks;
  final List<LocalizedText> awards;

  /// A "first" in Gujarati literature, e.g. "the first original novel".
  final LocalizedText? firstOf;

  /// Famous lines: [LocalizedText.gu] is the line, `en` what it means.
  final List<LocalizedText> lines;

  /// Where the text can be read free and lawfully.
  final String? readUrl;

  LitForm? get form => forms.firstOrNull;

  bool get isEmpty =>
      kind == null &&
      era == null &&
      forms.isEmpty &&
      penName == null &&
      born == null &&
      died == null &&
      year == null &&
      author == null &&
      notableWorks.isEmpty &&
      lines.isEmpty;
}
