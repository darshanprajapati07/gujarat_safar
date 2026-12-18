import 'featured_kind.dart';
import 'localized_text.dart';

/// Lightweight summary shown in lists. Full models live with their detail
/// pages.
///
/// All content must be verified before it is published (spec section 35).
class FeaturedItem {
  const FeaturedItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.kind,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText? subtitle;

  /// Use a thumbnail URL here, never the original photo (spec section 34).
  final String? imageUrl;

  /// What this card opens. `null` means it isn't tappable.
  final FeaturedKind? kind;
}
