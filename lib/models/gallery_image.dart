import 'localized_text.dart';

/// One photograph in a gallery.
class GalleryImage {
  const GalleryImage({this.url, this.description});

  /// An optimised rendition, never the original (spec section 34).
  /// `null` renders a placeholder (used only by the debug preview).
  final String? url;

  /// Describes the photo for screen readers.
  final LocalizedText? description;
}
