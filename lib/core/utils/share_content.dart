import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/app_localizations.dart';
import '../../models/localized_text.dart';

/// Builds the text shared from a detail page: title, place, a short excerpt
/// and the app's invitation line. Only published content reaches a detail
/// page, so nothing unverified is shared.
String buildShareText(
  BuildContext context, {
  required LocalizedText title,
  LocalizedText? subtitle,
  LocalizedText? excerpt,
}) {
  final Locale locale = Localizations.localeOf(context);
  final AppLocalizations l10n = AppLocalizations.of(context);
  final StringBuffer text = StringBuffer(title.resolve(locale));
  final String? alt = title.alternate(locale);
  if (alt != null) text.write(' / $alt');
  final String? sub = subtitle?.resolve(locale);
  if (sub != null && sub.trim().isNotEmpty) text.write('\n📍 $sub');
  final String? body = excerpt?.resolve(locale).trim();
  if (body != null && body.isNotEmpty) {
    text.write('\n\n${_shorten(body, 220)}');
  }
  text.write('\n\n${l10n.shareInvite}');
  return text.toString();
}

String _shorten(String value, int max) {
  if (value.length <= max) return value;
  final int cut = value.lastIndexOf(' ', max);
  return '${value.substring(0, cut > max ~/ 2 ? cut : max)}…';
}

/// Opens the system share sheet. [anchor] is the tapped widget's context,
/// used to position the popover on iPad.
Future<void> shareContent(
  BuildContext anchor, {
  required String text,
  required String subject,
}) async {
  final RenderBox? box = anchor.findRenderObject() as RenderBox?;
  final Rect? origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(anchor);
  final String failed = AppLocalizations.of(anchor).shareFailed;
  try {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
    );
  } on PlatformException {
    messenger?.showSnackBar(SnackBar(content: Text(failed)));
  } on MissingPluginException {
    messenger?.showSnackBar(SnackBar(content: Text(failed)));
  }
}
