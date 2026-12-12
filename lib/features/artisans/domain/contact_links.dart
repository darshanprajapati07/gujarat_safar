import '../../../models/artisan_contact.dart';

enum ContactKind { call, whatsApp, email, website }

class ContactAction {
  const ContactAction(this.kind, this.uri);

  final ContactKind kind;
  final Uri uri;
}

/// Turns raw contact strings into safe links. Anything malformed becomes
/// `null`, so it can never become a button.
abstract final class ContactLinks {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? _digits(String? raw) {
    if (raw == null) return null;
    final String digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    return (digits.length >= 7 && digits.length <= 15) ? digits : null;
  }

  static Uri? phone(String? raw) {
    final String? digits = _digits(raw);
    if (digits == null) return null;
    final bool plus = raw!.trim().startsWith('+');
    return Uri(scheme: 'tel', path: plus ? '+$digits' : digits);
  }

  /// WhatsApp links need the country code and digits only.
  static Uri? whatsApp(String? raw) {
    final String? digits = _digits(raw);
    return digits == null ? null : Uri.https('wa.me', '/$digits');
  }

  static Uri? email(String? raw) {
    final String? value = raw?.trim();
    if (value == null || !_email.hasMatch(value)) return null;
    return Uri(scheme: 'mailto', path: value);
  }

  /// Only http and https links with a host.
  static Uri? website(String? raw) {
    final String? value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final Uri? uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty) return null;
    return (uri.scheme == 'https' || uri.scheme == 'http') ? uri : null;
  }

  static List<ContactAction> actionsFor(ArtisanContact contact) {
    final Uri? call = phone(contact.phone);
    final Uri? whatsApp = ContactLinks.whatsApp(contact.whatsapp);
    final Uri? mail = email(contact.email);
    final Uri? site = website(contact.website);
    return <ContactAction>[
      if (call != null) ContactAction(ContactKind.call, call),
      if (whatsApp != null) ContactAction(ContactKind.whatsApp, whatsApp),
      if (mail != null) ContactAction(ContactKind.email, mail),
      if (site != null) ContactAction(ContactKind.website, site),
    ];
  }
}