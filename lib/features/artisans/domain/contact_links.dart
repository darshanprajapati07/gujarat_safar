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

  /// WhatsApp links need the country code and digits only. [message]
  /// pre-fills the chat; the user can change it before sending.
  static Uri? whatsApp(String? raw, {String? message}) {
    final String? digits = _digits(raw);
    if (digits == null) return null;
    return Uri.https(
      'wa.me',
      '/$digits',
      message == null || message.isEmpty
          ? null
          : <String, String>{'text': message},
    );
  }

  /// [subject] and [body] pre-fill the email (spaces stay spaces: mail
  /// apps don't all read '+' as a space).
  static Uri? email(String? raw, {String? subject, String? body}) {
    final String? value = raw?.trim();
    if (value == null || !_email.hasMatch(value)) return null;
    final String query = <String>[
      if (subject != null && subject.isNotEmpty)
        'subject=${Uri.encodeComponent(subject)}',
      if (body != null && body.isNotEmpty) 'body=${Uri.encodeComponent(body)}',
    ].join('&');
    return Uri(
      scheme: 'mailto',
      path: value,
      query: query.isEmpty ? null : query,
    );
  }

  /// Only http and https links with a host.
  static Uri? website(String? raw) {
    final String? value = raw?.trim();
    if (value == null || value.isEmpty) return null;
    final Uri? uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty) return null;
    return (uri.scheme == 'https' || uri.scheme == 'http') ? uri : null;
  }

  /// [message] pre-fills WhatsApp and the email body; [subject] the email.
  static List<ContactAction> actionsFor(
    ArtisanContact contact, {
    String? message,
    String? subject,
  }) {
    final Uri? call = phone(contact.phone);
    final Uri? whatsApp = ContactLinks.whatsApp(
      contact.whatsapp,
      message: message,
    );
    final Uri? mail = email(contact.email, subject: subject, body: message);
    final Uri? site = website(contact.website);
    return <ContactAction>[
      if (call != null) ContactAction(ContactKind.call, call),
      if (whatsApp != null) ContactAction(ContactKind.whatsApp, whatsApp),
      if (mail != null) ContactAction(ContactKind.email, mail),
      if (site != null) ContactAction(ContactKind.website, site),
    ];
  }
}
