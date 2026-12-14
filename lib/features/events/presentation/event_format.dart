import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';

String eventTypeLabel(AppLocalizations l10n, EventType type) => switch (type) {
  EventType.festival => l10n.eventsTypeFestival,
  EventType.fair => l10n.eventsTypeFair,
  EventType.utsav => l10n.eventsTypeUtsav,
};

String _tag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

String _fmt(String pattern, String locale, DateTime d) {
  try {
    return DateFormat(pattern, locale).format(d);
  } catch (_) {
    return DateFormat(pattern).format(d);
  }
}

/// "12 Dec 2026", "12 – 15 Dec 2026" or "28 Dec 2026 – 2 Jan 2027".
String formatEventDates(BuildContext context, FestivalEvent e) {
  final String l = _tag(context);
  final DateTime a = e.startDate;
  final DateTime b = e.lastDay;
  if (a == b) return _fmt('d MMM y', l, a);
  if (a.year == b.year && a.month == b.month) {
    return '${_fmt('d', l, a)} – ${_fmt('d MMM y', l, b)}';
  }
  if (a.year == b.year) {
    return '${_fmt('d MMM', l, a)} – ${_fmt('d MMM y', l, b)}';
  }
  return '${_fmt('d MMM y', l, a)} – ${_fmt('d MMM y', l, b)}';
}

/// "Monday, 14 December", for a chosen day.
String formatEventDay(BuildContext context, DateTime d) =>
    _fmt('EEEE, d MMMM', _tag(context), d);

/// "December 2026", for month headings.
String formatEventMonth(BuildContext context, DateTime d) =>
    _fmt('MMMM y', _tag(context), d);

/// "Starts tomorrow", "Ends in 3 days", ...
String eventCountdown(AppLocalizations l10n, FestivalEvent e, DateTime now) =>
    e.isOngoing(now)
    ? l10n.eventsEndsIn(e.daysUntilEnd(now))
    : l10n.eventsStartsIn(e.daysUntilStart(now));

/// A calendar-page block: day number over the short month.
class EventDateBlock extends StatelessWidget {
  const EventDateBlock({super.key, required this.event, this.size = 56});

  final FestivalEvent event;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String l = _tag(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.maroon,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      // Scales down for long month names and large text settings.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              _fmt('d', l, event.startDate),
              style: AppTextStyles.h3.copyWith(
                color: AppColors.cream,
                height: 1.1,
              ),
            ),
            Text(
              _fmt('MMM', l, event.startDate),
              style: AppTextStyles.caption.copyWith(color: AppColors.gold),
            ),
          ],
        ),
      ),
    );
  }
}
