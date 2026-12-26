import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/storage/shared_preferences_provider.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/artisans/application/artisan_providers.dart';
import 'package:gujarat_safar/features/artisans/domain/artisan_repository.dart';
import 'package:gujarat_safar/features/artisans/domain/contact_links.dart';
import 'package:gujarat_safar/features/artisans/presentation/artisan_detail_view.dart';
import 'package:gujarat_safar/features/artisans/presentation/artisans_screen.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/models/artisan_contact.dart';
import 'package:gujarat_safar/models/artisan_item.dart';
import 'package:gujarat_safar/models/localized_text.dart';
import 'package:gujarat_safar/models/region.dart';
import 'package:gujarat_safar/models/verification_status.dart';
import 'package:gujarat_safar/services/firebase/content_mappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Test data only: invented people and numbers.
class _Repo implements ArtisanRepository {
  const _Repo(this.items);
  final List<ArtisanItem> items;
  @override
  Future<ArtisanItem?> load(String id) async => null;
  @override
  Future<List<ArtisanItem>> loadAll() async => items;
}

ArtisanItem _a(
  String id, {
  Region? region,
  bool visits = false,
  bool orders = false,
  VerificationStatus status = VerificationStatus.verified,
  ArtisanContact? contact,
}) => ArtisanItem(
  id: id,
  name: LocalizedText(gu: 'કારીગર $id'),
  status: status,
  craft: const LocalizedText(gu: 'ટેસ્ટ કળા'),
  region: region,
  offersVisits: visits,
  takesOrders: orders,
  shipsIndia: visits,
  languages: visits ? const LocalizedText(gu: 'ગુજરાતી') : null,
  visitNote: visits ? const LocalizedText(gu: 'એક દિવસ પહેલાં ફોન કરો') : null,
  contact: contact,
  contactConsent: contact != null,
);

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  List<ArtisanItem> items = const <ArtisanItem>[],
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        artisanRepositoryProvider.overrideWithValue(_Repo(items)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('pre-filled WhatsApp and email messages', () {
    final Uri wa = ContactLinks.whatsApp(
      '+00 00000 00000',
      message: 'નમસ્તે, a & b',
    )!;
    expect(wa.host, 'wa.me');
    expect(wa.queryParameters['text'], 'નમસ્તે, a & b');
    expect(
      ContactLinks.whatsApp('+00 00000 00000').toString(),
      'https://wa.me/000000000000',
    );

    final Uri mail = ContactLinks.email(
      'services@example.invalid',
      subject: 'Hi there',
      body: 'Line one',
    )!;
    expect(mail.toString(), contains('subject=Hi%20there'));
    expect(mail.toString(), contains('body=Line%20one'));
    expect(mail.toString(), isNot(contains('+')));
  });

  test('mapper reads region and ways to support; missing means off', () {
    final ArtisanItem a = ContentMappers.artisan('a', <String, Object?>{
      'name': <String, Object?>{'gu': 'ન'},
      'region': 'kutch',
      'offersVisits': true,
      'takesOrders': 'yes', // not a real true
      'languages': <String, Object?>{'gu': 'ગુજરાતી'},
    })!;
    expect(a.region, Region.kutch);
    expect(a.offersVisits, isTrue);
    expect(a.takesOrders, isFalse);
    expect(a.shipsIndia, isFalse);
    expect(a.languages!.gu, 'ગુજરાતી');
    expect(a.hasSupportInfo, isTrue);
    expect(
      ContentMappers.artisan('b', <String, Object?>{
        'name': <String, Object?>{'gu': 'ન'},
      })!.hasSupportInfo,
      isFalse,
    );
  });

  testWidgets('support card: on verified profiles, with a visit button', (
    tester,
  ) async {
    await _pump(
      tester,
      ArtisanDetailView(
        item: _a(
          'x',
          visits: true,
          contact: const ArtisanContact(whatsapp: '+00 00000 00000'),
        ),
      ),
    );
    await tester.scrollUntilVisible(find.text('સહયોગ કરવાની રીતો'), 300);
    expect(find.text('સહયોગ કરવાની રીતો'), findsOneWidget);
    expect(find.text('કાર્યશાળાની મુલાકાત આવકાર્ય'), findsOneWidget);
    expect(find.text('આખા ભારતમાં મોકલે છે'), findsOneWidget);
    expect(find.text('બોલે છે: ગુજરાતી'), findsOneWidget);
    expect(find.text('એક દિવસ પહેલાં ફોન કરો'), findsOneWidget);
    expect(find.text('મુલાકાતનું આયોજન'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('કમિશન લેતું નથી'),
      300,
    );
    expect(find.text('ઓર્ડર પર બનાવી આપે છે'), findsNothing);
    // The app says it sells nothing, next to the contact buttons.
    expect(find.textContaining('કમિશન લેતું નથી'), findsOneWidget);
  });

  testWidgets('support card: hidden on an unverified profile', (tester) async {
    await _pump(
      tester,
      ArtisanDetailView(
        item: _a('x', visits: true, status: VerificationStatus.unverified),
      ),
    );
    expect(find.text('સહયોગ કરવાની રીતો'), findsNothing);
  });

  testWidgets('directory: empty state', (tester) async {
    await _pump(tester, const ArtisansScreen());
    expect(find.text('કારીગરોની માહિતી ઉમેરાઈ રહી છે'), findsOneWidget);
  });

  testWidgets('directory: region and visit filters narrow the list', (
    tester,
  ) async {
    await _pump(
      tester,
      const ArtisansScreen(),
      items: <ArtisanItem>[
        _a('1', region: Region.kutch, visits: true),
        _a('2', region: Region.kutch, orders: true),
        _a('3', region: Region.saurashtra),
      ],
    );
    expect(find.text('3 કારીગર'), findsOneWidget);
    // Only regions that have artisans get a chip.
    expect(find.widgetWithText(ChoiceChip, 'કચ્છ'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'દક્ષિણ ગુજરાત'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'કચ્છ'));
    await tester.pumpAndSettle();
    expect(find.text('2 કારીગર'), findsOneWidget);
    expect(find.text('કારીગર 3'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'મુલાકાત આવકાર્ય'));
    await tester.pumpAndSettle();
    expect(find.text('1 કારીગર'), findsOneWidget);
    expect(find.text('કારીગર 1'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'ઓર્ડર લે છે'));
    await tester.pumpAndSettle();
    expect(find.text('આ પસંદગી સાથે કોઈ કારીગર નથી.'), findsOneWidget);
  });

  testWidgets('directory: search, craft tiles and clearing filters', (
    tester,
  ) async {
    await _pump(
      tester,
      const ArtisansScreen(),
      items: <ArtisanItem>[
        _a('1', region: Region.kutch),
        _a('2', region: Region.kutch),
        const ArtisanItem(
          id: '3',
          name: LocalizedText(gu: 'વણકર ત્રણ'),
          craft: LocalizedText(gu: 'વણાટ', en: 'Weaving'),
          location: LocalizedText(gu: 'ટેસ્ટ ગામ'),
          generations: 4,
        ),
      ],
    );
    // Counts in the hero, and a tile for each craft with its makers.
    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel('ટેસ્ટ કળા, કારીગર: 2'), findsOneWidget);
    expect(find.text('4 પેઢીથી'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('વણાટ, કારીગર: 1'));
    await tester.pumpAndSettle();
    expect(find.text('1 કારીગર'), findsOneWidget);
    expect(find.text('કારીગર 1'), findsNothing);
    expect(find.text('વણકર ત્રણ'), findsOneWidget);

    await tester.tap(find.text('સાફ કરો'));
    await tester.pumpAndSettle();
    expect(find.text('3 કારીગર'), findsOneWidget);

    // Search matches the village too.
    await tester.enterText(find.byType(TextField), 'ટેસ્ટ ગામ');
    await tester.pumpAndSettle();
    expect(find.text('વણકર ત્રણ'), findsOneWidget);
    expect(find.text('કારીગર 2'), findsNothing);

    // Visiting tips and the way to add a maker are always there.
    await tester.scrollUntilVisible(
      find.text('કારીગર સૂચવો'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('કારીગર સૂચવો'), findsOneWidget);
  });
}
