/// Personal contact details. Shown only with the artisan's consent and only
/// on verified records (see ContentPolicy.canShowContact).
///
/// Store phone and WhatsApp numbers WITH the country code, e.g. "+91…".
/// Values are validated again before any button is built.
class ArtisanContact {
  const ArtisanContact({this.phone, this.whatsapp, this.email, this.website});

  final String? phone;
  final String? whatsapp;
  final String? email;
  final String? website;

  bool get hasAny => <String?>[
    phone,
    whatsapp,
    email,
    website,
  ].any((String? v) => v != null && v.trim().isNotEmpty);
}
