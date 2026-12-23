import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/storage/shared_preferences_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/festival_event.dart';
import '../../../models/trip.dart';
import '../../festivals/application/festival_providers.dart';
import '../../profile/application/locale_controller.dart';
import '../../saved/application/saved_culture_controller.dart';
import '../../trips/application/trips_controller.dart';

/// One reminder to show on the phone at [at].
class Reminder {
  const Reminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// The reminders for [trips] and the saved fairs in [fairs], after [now]:
/// 3 days before a trip (9 in the morning), the evening before it
/// (6 o'clock), and 2 days before a saved fair or festival (9 in the
/// morning). At most [max], soonest first.
List<Reminder> planReminders({
  required List<Trip> trips,
  required List<FestivalEvent> fairs,
  required DateTime now,
  required AppLocalizations l10n,
  int max = 40,
}) {
  final List<Reminder> out = <Reminder>[];
  int id = 1;
  for (final Trip t in trips) {
    final DateTime? s = t.startDate;
    if (s == null) continue;
    final DateTime threeDays = DateTime(s.year, s.month, s.day - 3, 9);
    final DateTime eve = DateTime(s.year, s.month, s.day - 1, 18);
    if (threeDays.isAfter(now)) {
      out.add(
        Reminder(
          id: id,
          at: threeDays,
          title: l10n.remindTripSoonTitle(t.title),
          body: l10n.remindTripSoonBody,
        ),
      );
    }
    if (eve.isAfter(now)) {
      out.add(
        Reminder(
          id: id + 1,
          at: eve,
          title: l10n.remindTripTomorrowTitle(t.title),
          body: l10n.remindTripTomorrowBody,
        ),
      );
    }
    id += 2;
  }
  for (final FestivalEvent e in fairs) {
    final DateTime s = e.startDate;
    final DateTime at = DateTime(s.year, s.month, s.day - 2, 9);
    if (at.isAfter(now)) {
      out.add(
        Reminder(
          id: 1000 + id,
          at: at,
          title: l10n.remindFairTitle(e.title.resolve(Locale(l10n.localeName))),
          body: l10n.remindFairBody,
        ),
      );
    }
    id++;
  }
  out.sort((Reminder a, Reminder b) => a.at.compareTo(b.at));
  return out.take(max).toList();
}

/// Shows reminders on the phone. Replaced in tests.
abstract interface class ReminderService {
  /// Asks to show notifications; true when allowed.
  Future<bool> askPermission();

  /// Replaces every scheduled reminder with [reminders].
  Future<void> replaceAll(List<Reminder> reminders);
}

class LocalReminderService implements ReminderService {
  LocalReminderService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;

  static const AndroidNotificationDetails _android = AndroidNotificationDetails(
    'yatra_reminders',
    'Yatra reminders',
    channelDescription: 'Before your trips and saved fairs',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  Future<bool> _init() => _ready ??= () async {
    tz_data.initializeTimeZones();
    final bool? ok = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    return ok ?? false;
  }();

  @override
  Future<bool> askPermission() async {
    try {
      if (!await _init()) return false;
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true) ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {
    try {
      if (!await _init()) return;
      await _plugin.cancelAllPendingNotifications();
      for (final Reminder r in reminders) {
        await _plugin.zonedSchedule(
          id: r.id,
          // The instant is what matters, so UTC is exact anywhere.
          scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
          notificationDetails: const NotificationDetails(
            android: _android,
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: r.title,
          body: r.body,
        );
      }
    } catch (_) {
      // A phone without notifications still has the app.
    }
  }
}

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => LocalReminderService(),
);

/// Whether the user turned reminders on. Off until they do.
final remindersOnProvider = NotifierProvider<RemindersOnController, bool>(
  RemindersOnController.new,
);

class RemindersOnController extends Notifier<bool> {
  static const String storageKey = 'reminders_on_v1';

  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(storageKey) ?? false;

  /// Turns reminders on (asking the phone first) or off. Returns the new
  /// state: false when the phone refused.
  Future<bool> set(bool on) async {
    final bool allowed =
        on && await ref.read(reminderServiceProvider).askPermission();
    state = allowed;
    await ref.read(sharedPreferencesProvider).setBool(storageKey, allowed);
    if (!allowed) {
      await ref.read(reminderServiceProvider).replaceAll(const <Reminder>[]);
    }
    return allowed;
  }
}

/// Keeps the phone's reminders in step with trips, saved fairs, the
/// language and the switch. Watched for the life of the app.
final reminderSyncProvider = Provider<void>((ref) {
  final bool on = ref.watch(remindersOnProvider);
  final ReminderService service = ref.watch(reminderServiceProvider);
  // Off: nothing to do (turning it off already cleared the phone).
  if (!on) return;
  final List<Trip> trips = ref.watch(tripsProvider);
  final Set<String> saved = ref.watch(savedCultureIdsProvider);
  final Map<String, FestivalEvent> dates = ref.watch(festivalDatesProvider);
  final Locale locale = ref.watch(localeProvider);
  final List<FestivalEvent> fairs = <FestivalEvent>[
    for (final MapEntry<String, FestivalEvent> e in dates.entries)
      if (saved.contains(e.key)) e.value,
  ];
  // Wait a moment so quick edits schedule once.
  final Timer timer = Timer(const Duration(seconds: 2), () {
    unawaited(
      service.replaceAll(
        planReminders(
          trips: trips,
          fairs: fairs,
          now: DateTime.now(),
          l10n: lookupAppLocalizations(locale),
        ),
      ),
    );
  });
  ref.onDispose(timer.cancel);
});
