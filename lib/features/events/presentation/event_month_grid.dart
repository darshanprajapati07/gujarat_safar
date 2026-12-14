import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../application/events_providers.dart';
import 'event_format.dart';

/// The colour for each kind of event, used for dots and labels.
Color eventTypeColor(EventType? type) => switch (type) {
  EventType.fair => AppColors.terracotta,
  EventType.utsav => AppColors.green,
  _ => AppColors.maroon,
};

/// One month as a calendar page: weeks start on Sunday, event days carry
/// dots in their type's colour, today is ringed, and the chosen day is
/// filled.
class EventMonthGrid extends StatelessWidget {
  const EventMonthGrid({
    super.key,
    required this.month,
    required this.events,
    required this.today,
    required this.selected,
    required this.onSelect,
  });

  final DateTime month;
  final List<FestivalEvent> events;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime first = DateTime(month.year, month.month);
    final int days = DateTime(month.year, month.month + 1, 0).day;
    final int lead = first.weekday % 7; // Sunday = 0
    final DateTime t = FestivalEvent.day(today);

    String weekday(int i) {
      // 2023-01-01 was a Sunday.
      final DateTime d = DateTime(2023, 1, 1 + i);
      try {
        return DateFormat('EEEEE', locale).format(d);
      } catch (_) {
        return DateFormat('EEEEE').format(d);
      }
    }

    final List<Widget> cells = <Widget>[
      for (int i = 0; i < lead; i++) const SizedBox.shrink(),
      for (int d = 1; d <= days; d++)
        _DayCell(
          date: DateTime(month.year, month.month, d),
          events: eventsOnDay(events, DateTime(month.year, month.month, d)),
          isToday: DateTime(month.year, month.month, d) == t,
          isSelected: selected == DateTime(month.year, month.month, d),
          onTap: onSelect,
          l10n: l10n,
          locale: locale,
        ),
    ];

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < 7; i++)
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    weekday(i),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: i == 0 ? AppColors.maroon : AppColors.mutedBrown,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 0.92,
          children: cells,
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.events,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
    required this.l10n,
    required this.locale,
  });

  final DateTime date;
  final List<FestivalEvent> events;
  final bool isToday;
  final bool isSelected;
  final ValueChanged<DateTime> onTap;
  final AppLocalizations l10n;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final bool has = events.isNotEmpty;
    final Color fg = isSelected
        ? AppColors.warmWhite
        : (has ? AppColors.deepBrown : AppColors.mutedBrown);
    String label;
    try {
      label = DateFormat('d MMMM', locale).format(date);
    } catch (_) {
      label = DateFormat('d MMMM').format(date);
    }
    if (has) label = '$label, ${l10n.eventsOnDayCount(events.length)}';
    if (isToday) label = '$label, ${l10n.eventsToday}';
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: isSelected
            ? AppColors.maroon
            : (has ? AppColors.lightGold : Colors.transparent),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: isToday && !isSelected
              ? const BorderSide(color: AppColors.maroon, width: 1.6)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onTap(date),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                '${date.day}',
                style: AppTextStyles.body.copyWith(
                  color: fg,
                  fontWeight: has || isToday
                      ? FontWeight.w700
                      : FontWeight.w400,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 6,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (final FestivalEvent e in events.take(3))
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppColors.gold
                              : eventTypeColor(e.type),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small legend: what each dot colour means.
class EventTypeLegend extends StatelessWidget {
  const EventTypeLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xxs,
      children: <Widget>[
        for (final EventType t in EventType.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: eventTypeColor(t),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                eventTypeLabel(l10n, t),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
