import 'featured_item.dart';
import 'gallery_image.dart';
import 'localized_text.dart';
import 'verification_status.dart';

/// An editorial story (spec section 24). Everything except [id] and [title]
/// is optional, and the UI hides whatever is missing.
class StoryItem {
  const StoryItem({
    required this.id,
    required this.title,
    this.status = VerificationStatus.unverified,
    this.imageUrl,
    this.imageDescription,
    this.location,
    this.summary,
    this.body = const <LocalizedText>[],
    this.photos = const <GalleryImage>[],
    this.videos = const <FeaturedItem>[],
    this.crafts = const <FeaturedItem>[],
    this.artisans = const <FeaturedItem>[],
    this.places = const <FeaturedItem>[],
    this.references = const <String>[],
    this.audioUrl,
    this.narrator,
    this.book,
    this.order,
    this.chapters = const <LocalizedText>[],
    this.chapterAt = const <int>[],
    this.minutes,
    this.people = const <FeaturedItem>[],
    this.sourceUrl,
  });

  final String id;
  final LocalizedText title;
  final VerificationStatus status;

  /// Hero image: an optimised rendition, not the original.
  final String? imageUrl;
  final LocalizedText? imageDescription;

  final LocalizedText? location;

  /// A short lead paragraph.
  final LocalizedText? summary;

  /// The story text, one entry per paragraph.
  final List<LocalizedText> body;

  final List<GalleryImage> photos;
  final List<FeaturedItem> videos;
  final List<FeaturedItem> crafts;
  final List<FeaturedItem> artisans;
  final List<FeaturedItem> places;

  final List<String> references;

  /// A recorded narration (https audio file), and who reads it.
  final String? audioUrl;
  final LocalizedText? narrator;

  /// Folk tales only: the book it comes from (a `people` culture item of
  /// kind book) and its place in that book.
  final FeaturedItem? book;
  final int? order;

  /// Chapter titles, and the paragraph each chapter starts at.
  final List<LocalizedText> chapters;
  final List<int> chapterAt;

  /// Reading time, counted from the text.
  final int? minutes;

  /// The people the story is about.
  final List<FeaturedItem> people;

  /// Where the text was copied from, word for word.
  final String? sourceUrl;

  /// A folk tale from a book, shown in the reader.
  bool get isTale => book != null;

  /// The chapters as (title, first paragraph, end) ranges, in order. Empty
  /// when the story has no chapters or they don't fit the text.
  List<({LocalizedText title, int start, int end})> get chapterRanges {
    if (chapters.isEmpty || chapters.length != chapterAt.length) {
      return const <({LocalizedText title, int start, int end})>[];
    }
    for (int i = 0; i < chapterAt.length; i++) {
      final int at = chapterAt[i];
      if (at < 0 || at > body.length) {
        return const <({LocalizedText title, int start, int end})>[];
      }
      if (i > 0 && at < chapterAt[i - 1]) {
        return const <({LocalizedText title, int start, int end})>[];
      }
    }
    return <({LocalizedText title, int start, int end})>[
      for (int i = 0; i < chapters.length; i++)
        (
          title: chapters[i],
          // Nothing before the first chapter is ever left unread.
          start: i == 0 ? 0 : chapterAt[i],
          end: i + 1 < chapterAt.length ? chapterAt[i + 1] : body.length,
        ),
    ];
  }
}
