/// Personal contact details. Shown only with the artisan's consent and only
/// on verified records (see ContentPolicy.canShowContact).
///
/// Store phone and WhatsApp numbers WITH the country code, e.g. "+91…".
/// Values are validated again before any button is built.
class ArtisanContact {
  const ArtisanContact({
    this.phone,
    this.whatsapp,
    this.email,
    this.website,
    this.upi,
    this.address,
  });

  final String? phone;
  final String? whatsapp;
  final String? email;
  final String? website;

  /// The maker's own UPI ID (e.g. "name@okbank"), for paying an order.
  /// Recorded only with consent, and shown only at checkout.
  final String? upi;

  /// The workshop's address, for visitors. Consent-gated like the rest.
  final String? address;

  bool get hasAny => <String?>[
    phone,
    whatsapp,
    email,
    website,
    upi,
    address,
  ].any((String? v) => v != null && v.trim().isNotEmpty);
}
