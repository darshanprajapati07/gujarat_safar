import 'artisan_contact.dart';
import 'featured_item.dart';
import 'gallery_image.dart';
import 'localized_text.dart';
import 'region.dart';
import 'verification_status.dart';

/// One artisan or family of practitioners (spec section 22). Everything
/// except [id] and [name] is optional, and the UI hides whatever is missing.
///
/// Never invent values, and never publish personal details without consent
/// (spec section 35).
class ArtisanItem {
  const ArtisanItem({
    required this.id,
    required this.name,
    this.status = VerificationStatus.unverified,
    this.photoUrl,
    this.photoDescription,
    this.location,
    this.craft,
    this.yearsActive,
    this.generations,
    this.about,
    this.story,
    this.familyTradition,
    this.howTheyLearned,
    this.gallery = const <GalleryImage>[],
    this.videoUrl,
    this.crafts = const <FeaturedItem>[],
    this.products = const <FeaturedItem>[],
    this.contact,
    this.contactConsent = false,
    this.references = const <String>[],
    this.region,
    this.offersVisits = false,
    this.takesOrders = false,
    this.shipsIndia = false,
    this.languages,
    this.visitNote,
    this.acceptsCod = false,
    this.shippingInr,
  });

  final String id;
  final LocalizedText name;
  final VerificationStatus status;

  /// Portrait. An optimised rendition, not the original.
  final String? photoUrl;
  final LocalizedText? photoDescription;

  final LocalizedText? location;

  /// Short label for the craft, e.g. shown under the name.
  final LocalizedText? craft;

  final int? yearsActive;
  final int? generations;

  final LocalizedText? about;
  final LocalizedText? story;
  final LocalizedText? familyTradition;
  final LocalizedText? howTheyLearned;

  final List<GalleryImage> gallery;

  /// Rendered in Phase 10.
  final String? videoUrl;

  /// Links to the culture pages for their craft.
  final List<FeaturedItem> crafts;

  /// Their creations (product pages arrive in Phase 9).
  final List<FeaturedItem> products;

  final ArtisanContact? contact;

  /// `true` only when the artisan has agreed to show [contact]. Defaults to
  /// `false`: without consent the app never displays contact details.
  final bool contactConsent;

  /// Where the information came from, e.g. an interview (spec section 36).
  final List<String> references;

  /// For browsing artisans by region.
  final Region? region;

  // Ways to support. Recorded only with the artisan's agreement.
  final bool offersVisits;
  final bool takesOrders;
  final bool shipsIndia;

  /// Languages the artisan speaks, as the team wrote them.
  final LocalizedText? languages;

  /// How to visit, in the artisan's words.
  final LocalizedText? visitNote;

  /// The maker accepts cash on delivery.
  final bool acceptsCod;

  /// Flat shipping charge per order, in rupees. Null or 0 means free.
  final int? shippingInr;

  bool get hasSupportInfo =>
      offersVisits ||
      takesOrders ||
      shipsIndia ||
      languages != null ||
      visitNote != null;
}
