import 'featured_item.dart';
import 'localized_text.dart';
import 'region.dart';

/// What a "people" culture item is. Names match `psKind` in the database
/// (tools/admin/src/schema.js), as do the other enums here.
enum PsKind {
  /// A real person, or a figure of legend.
  person,

  /// A book of folk tales: its stories live in the `stories` collection.
  book,
}

/// What a person is remembered for.
enum PsRole {
  /// The freedom movement.
  freedom,

  /// Public life: leaders, ministers, diplomats.
  leader,

  /// Saints, bhaktas and spiritual teachers.
  saint,

  /// Kings, queens and ministers of the old kingdoms.
  ruler,

  /// Heroes of folk tales and legends, outlaws of the songs.
  hero,

  /// Social reform: women's rights, education, cooperation.
  reformer,

  /// Science and research.
  science,

  /// Trade and industry.
  business,

  /// Painting, sculpture, dance.
  arts,

  /// Music and folk song.
  music,

  /// Film and theatre.
  film,

  /// Sport.
  sports,

  /// Writers and poets (most of them live in Literature).
  writer,
}

/// The People & stories details of a culture item (category `people`).
class PeopleInfo {
  const PeopleInfo({
    this.kind,
    this.roles = const <PsRole>[],
    this.born,
    this.died,
    this.yearsNote,
    this.birthplace,
    this.region,
    this.legend = false,
    this.facts = const <LocalizedText>[],
    this.legends = const <LocalizedText>[],
    this.works = const <LocalizedText>[],
    this.links = const <FeaturedItem>[],
    this.author,
    this.year,
    this.parts,
  });

  final PsKind? kind;
  final List<PsRole> roles;

  /// Years as the sources give them. Missing when they don't.
  final int? born;
  final int? died;

  /// Says when the years are traditional or disputed.
  final LocalizedText? yearsNote;

  final LocalizedText? birthplace;
  final Region? region;

  /// A figure of legend: the years and deeds come from tradition.
  final bool legend;

  /// Did you know: facts from the sources.
  final List<LocalizedText> facts;

  /// Stories told about them, kept apart and labelled as legends.
  final List<LocalizedText> legends;

  /// What they did or made: each one a line.
  final List<LocalizedText> works;

  /// Related pages: writers in Literature, places, heritage.
  final List<FeaturedItem> links;

  /// Books only: who collected or wrote it, the year it first came out, and
  /// how many parts it has.
  final FeaturedItem? author;
  final int? year;
  final int? parts;

  bool get isBook => kind == PsKind.book;
  bool get isPerson => kind != PsKind.book;

  /// The century a person was born in (21 for 2000-2099), when known.
  int? get century => born == null ? null : (born! ~/ 100) + 1;
}
