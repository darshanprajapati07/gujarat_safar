// Temporary: renders the People screens to PNG for a visual check.
// Delete after use.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/culture/presentation/culture_detail_view.dart';
import 'package:gujarat_safar/features/events/application/events_providers.dart';
import 'package:gujarat_safar/features/people/application/people_providers.dart';
import 'package:gujarat_safar/features/people/data/firestore_people_repository.dart';
import 'package:gujarat_safar/features/people/domain/people.dart';
import 'package:gujarat_safar/features/people/presentation/people_list_screens.dart';
import 'package:gujarat_safar/features/people/presentation/people_quiz_screen.dart';
import 'package:gujarat_safar/features/people/presentation/people_screen.dart';
import 'package:gujarat_safar/features/people/presentation/tale_reader_view.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/culture_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/story_item.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String out =
    'C:/Users/ddpra/AppData/Local/Temp/claude/s/689046741219/scratchpad/ps/shots/';

Future<void> _fonts() async {
  final Map<String, List<String>> fams = <String, List<String>>{
    'NotoSansGujarati': <String>['Regular', 'Medium', 'SemiBold', 'Bold'],
    'NotoSerifGujarati': <String>['Regular', 'Medium', 'SemiBold', 'Bold'],
    'BalooBhai2': <String>['600', '700', '800'],
    'NotoSans': <String>['Regular', 'Medium', 'SemiBold', 'Bold'],
  };
  for (final MapEntry<String, List<String>> f in fams.entries) {
    final FontLoader l = FontLoader(f.key);
    for (final String w in f.value) {
      final List<int> b = File('assets/fonts/${f.key}-$w.ttf').readAsBytesSync();
      l.addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(b))));
    }
    await l.load();
  }
  final FontLoader m = FontLoader('MaterialIcons');
  final String root = File(Platform.resolvedExecutable).parent.parent.path;
  final File icons = File(
    '$root/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    m.addFont(Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())));
    await m.load();
  }
}

Map<String, Object?> _pub(Map<String, dynamic> d, Map<String, String> titles) {
  final Map<String, Object?> m = <String, Object?>{...d, 'status': 'verified'};
  Object? ref(Object? id) => id is String
      ? <String, Object?>{
          'id': id,
          'title': <String, String>{'gu': titles[id] ?? id},
        }
      : id;
  for (final String k in <String>['stories', 'psLinks', 'stPeople']) {
    if (m[k] is List) m[k] = <Object?>[for (final Object? x in m[k]! as List) ref(x)];
  }
  for (final String k in <String>['stBook', 'psAuthor']) {
    if (m[k] != null) m[k] = ref(m[k]);
  }
  return m;
}

void main() {
  final Map<String, dynamic> json =
      jsonDecode(File('tools/admin/drafts/people.json').readAsStringSync())
          as Map<String, dynamic>;
  final List<dynamic> culture = json['culture'] as List<dynamic>;
  final List<dynamic> stories = json['stories'] as List<dynamic>;
  final Map<String, String> titles = <String, String>{
    for (final dynamic d in <dynamic>[...culture, ...stories])
      (d as Map)['id'] as String: ((d['title'] as Map)['gu']) as String,
    'jhaverchand-meghani': 'ઝવેરચંદ મેઘાણી',
  };
  final Map<String, Map<String, dynamic>> tale = <String, Map<String, dynamic>>{
    for (final dynamic s in stories) (s as Map)['id'] as String: s.cast<String, dynamic>(),
  };
  List<PsEntry> entries() => sortPeople(<PsEntry>[
    for (final dynamic d in culture)
      () {
        final Map<String, Object?> m = _pub(d as Map<String, dynamic>, titles);
        final CultureItem item = ContentMappers.culture(d['id'] as String, m)!;
        final bool book = d['psKind'] == 'book';
        return PsEntry(
          item: item,
          featured: d['featured'] == true,
          tales: book
              ? FirestorePeopleRepository.talesOf(
                  item.id,
                  item.title,
                  <Object>[
                    for (final Object? id in d['stories'] as List)
                      <String, Object?>{
                        'id': id,
                        'title': tale[id]!['title'],
                        'minutes': tale[id]!['stMinutes'],
                        'order': tale[id]!['stOrder'],
                      },
                  ],
                )
              : const <TaleRef>[],
        );
      }(),
  ]);

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    double h = 2600,
    Locale locale = const Locale('gu'),
    Future<void> Function()? act,
  }) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tale_progress_v1': jsonEncode(<Object>[
        <String, Object>{
          'id': 'tale-rasdhar-1-03',
          't': <String, String>{'gu': titles['tale-rasdhar-1-03']!},
          'b': <String, String>{'gu': 'સૌરાષ્ટ્રની રસધાર ૧'},
          'f': 0.42,
          'at': 1,
        },
      ]),
    });
    tester.view.physicalSize = Size(412, h);
    tester.view.devicePixelRatio = 1;
    final GlobalKey key = GlobalKey();
    final List<PsEntry> all = entries();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          retry: (_, _) => null,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              await SharedPreferences.getInstance(),
            ),
            peopleRepositoryProvider.overrideWithValue(_Repo(all)),
            todayProvider.overrideWithValue(DateTime(2026, 12, 19)),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: GoRouter(
              routes: <RouteBase>[GoRoute(path: '/', builder: (_, _) => screen)],
            ),
          ),
        ),
      ),
    );
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    if (act != null) {
      await act();
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }
    await tester.runAsync(() async {
      final RenderRepaintBoundary b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 1);
      final ByteData? png = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory(out).createSync(recursive: true);
      File('$out$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  setUpAll(_fonts);

  testWidgets('home', (WidgetTester t) async {
    await shot(t, 'home', const PeopleScreen(), h: 5200);
  });
  testWidgets('home en', (WidgetTester t) async {
    await shot(t, 'home_en', const PeopleScreen(), h: 1800, locale: const Locale('en'));
  });
  testWidgets('tales', (WidgetTester t) async {
    await shot(t, 'tales', const TalesListScreen(book: 'ps-book-rasdhar-1'), h: 1500);
  });
  testWidgets('people', (WidgetTester t) async {
    await shot(t, 'people', const PeopleListScreen(), h: 1500);
  });
  testWidgets('quiz', (WidgetTester t) async {
    await shot(t, 'quiz', const PeopleQuizScreen(seed: 2), h: 1100);
  });
  for (final String id in <String>['ps-sardar-patel', 'ps-ranakdevi', 'ps-book-rasdhar-1']) {
    testWidgets(id, (WidgetTester t) async {
      final Map<String, dynamic> d = culture
          .cast<Map<String, dynamic>>()
          .firstWhere((Map<String, dynamic> e) => e['id'] == id);
      final CultureItem item = ContentMappers.culture(id, _pub(d, titles))!;
      await shot(t, id, Scaffold(body: CultureDetailView(item: item)), h: 3200);
    });
  }
  for (final String id in <String>['tale-rasdhar-1-01', 'tale-puratan-01']) {
    testWidgets(id, (WidgetTester t) async {
      final StoryItem s = ContentMappers.story(id, _pub(tale[id]!, titles))!;
      await shot(t, id, TaleReaderView(item: s), h: 2400);
    });
  }
}

class _Repo implements PeopleRepository {
  const _Repo(this.all);
  final List<PsEntry> all;
  @override
  Future<List<PsEntry>> loadAll() async => all;
}

// Keeps an unused import from being flagged while this file exists.
const LocalizedText _unused = LocalizedText(gu: '');
