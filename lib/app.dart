import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/journey/application/reminders.dart';
import 'features/profile/application/locale_controller.dart';
import 'core/router/app_router.dart';
import 'features/sync/application/library_sync_controller.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

class GujaratSafarApp extends ConsumerWidget {
  const GujaratSafarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps account backup running for the life of the app, without
    // rebuilding the app when its status changes.
    ref.listen<SyncStatus>(
      librarySyncProvider,
      (SyncStatus? _, SyncStatus _) {},
    );
    // Keeps trip and fair reminders on the phone up to date.
    ref.listen<void>(reminderSyncProvider, (_, _) {});
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appName,
      theme: AppTheme.light,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
