import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/theme/app_theme.dart';
import 'package:gujarat_safar/features/auth/application/auth_controller.dart';
import 'package:gujarat_safar/features/profile/domain/user_profile.dart';
import 'package:gujarat_safar/features/profile/presentation/widgets/profile_form_fields.dart';
import 'package:gujarat_safar/features/profile/presentation/widgets/profile_header.dart';
import 'package:gujarat_safar/l10n/app_localizations.dart';
import 'package:gujarat_safar/l10n/app_localizations_gu.dart';
import 'package:gujarat_safar/models/culture_category.dart';

/// Test data only. Names and numbers are placeholders.
void main() {
  group('UserProfile', () {
    test('stores only what was given, cleaned', () {
      const UserProfile p = UserProfile(
        fullName: '  Test User ',
        homeArea: HomeArea.gujarat,
        district: 'kutch',
        place: 'ignored for Gujarat',
        phone: '+91 98000-00000',
        city: '  ',
        interests: <CultureCategory>[CultureCategory.crafts],
        language: 'fr',
      );
      final Map<String, Object> j = p.toJson();
      expect(j['fullName'], 'Test User');
      expect(j['phone'], '+919800000000');
      expect(j['district'], 'kutch');
      expect(j.containsKey('place'), isFalse);
      expect(j.containsKey('city'), isFalse);
      expect(j.containsKey('ageGroup'), isFalse);
      expect(j['interests'], <String>['crafts']);
      expect(j['language'], 'gu');
      expect(j['schema'], 1);
    });

    test('outside Gujarat keeps the place, not a district', () {
      final Map<String, Object> j = const UserProfile(
        fullName: 'Test User',
        homeArea: HomeArea.abroad,
        district: 'kutch',
        place: 'Canada',
      ).toJson();
      expect(j['place'], 'Canada');
      expect(j.containsKey('district'), isFalse);
    });

    test('reads back what it wrote, and ignores junk', () {
      const UserProfile p = UserProfile(
        fullName: 'Test User',
        homeArea: HomeArea.india,
        place: 'Maharashtra',
        city: 'Pune',
        ageGroup: AgeGroup.age25to34,
        interests: <CultureCategory>[
          CultureCategory.food,
          CultureCategory.folkDance,
        ],
        language: 'en',
        about: 'Hello',
      );
      final UserProfile back = UserProfile.tryFrom(<String, dynamic>{
        ...p.toJson(),
        'interests': <Object?>['food', 'nope', 'folkDance', 3],
      })!;
      expect(back.fullName, 'Test User');
      expect(back.homeArea, HomeArea.india);
      expect(back.place, 'Maharashtra');
      expect(back.ageGroup, AgeGroup.age25to34);
      expect(back.interests, <CultureCategory>[
        CultureCategory.food,
        CultureCategory.folkDance,
      ]);
      expect(back.language, 'en');
      expect(UserProfile.tryFrom(<String, dynamic>{'fullName': ' '}), isNull);
      expect(UserProfile.tryFrom(null), isNull);
    });

    test('initials and first name', () {
      const UserProfile p = UserProfile(
        fullName: 'test  user name',
        homeArea: HomeArea.gujarat,
      );
      expect(p.initials, 'tn');
      expect(p.firstName, 'test');
      expect(
        const UserProfile(
          fullName: 'ટેસ્ટ',
          homeArea: HomeArea.gujarat,
        ).initials,
        'ટ',
      );
    });

    test('districts: unique ids the rules accept', () {
      final RegExp rule = RegExp(r'^[a-z_]{2,30}$');
      final Set<String> ids = <String>{};
      for (final GujaratDistrict d in GujaratDistrict.all) {
        expect(rule.hasMatch(d.id), isTrue, reason: d.id);
        expect(ids.add(d.id), isTrue, reason: 'duplicate ${d.id}');
        expect(d.gu.trim(), isNotEmpty);
      }
      expect(GujaratDistrict.byId('kutch')!.en, 'Kutch');
      expect(GujaratDistrict.byId('nowhere'), isNull);
    });
  });

  group('validation', () {
    final AppLocalizations l10n = AppLocalizationsGu();

    test('phone is optional but must be a number', () {
      expect(ProfileValidators.phone('', l10n), isNull);
      expect(ProfileValidators.phone('+91 98000 00000', l10n), isNull);
      expect(ProfileValidators.phone('12345', l10n), isNotNull);
      expect(ProfileValidators.phone('call me', l10n), isNotNull);
    });

    test('name needs two characters', () {
      expect(ProfileValidators.name(' a ', l10n), isNotNull);
      expect(ProfileValidators.name('ab', l10n), isNull);
    });

    test('sign-up passwords: 8+ with letters and digits', () {
      expect(AuthController.isStrongEnough('abc12'), isFalse);
      expect(AuthController.isStrongEnough('abcdefgh'), isFalse);
      expect(AuthController.isStrongEnough('12345678'), isFalse);
      expect(AuthController.isStrongEnough('abcd1234'), isTrue);
      expect(AuthController.strength('abc'), 0);
      expect(AuthController.strength('abcd1234'), 1);
      expect(AuthController.strength('Abcd1234!xyz'), 2);
    });
  });

  testWidgets('details card: every field, with "not added" for blanks', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('gu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: ProfileDetailsCard(
              profile: UserProfile(
                fullName: 'Test User',
                homeArea: HomeArea.gujarat,
                district: 'kutch',
                interests: <CultureCategory>[CultureCategory.crafts],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('કચ્છ, ગુજરાત'), findsOneWidget);
    // Phone, city and age group were left empty.
    expect(find.text('ઉમેર્યું નથી'), findsNWidgets(3));
    expect(find.text('ગુજરાતી'), findsOneWidget);
    expect(find.byType(Chip), findsOneWidget);
  });

  test('location line skips repeats', () {
    final AppLocalizations l10n = AppLocalizationsGu();
    expect(
      profileLocation(
        const UserProfile(
          fullName: 'x y',
          homeArea: HomeArea.gujarat,
          district: 'surat',
          city: 'સુરત',
        ),
        l10n,
        'gu',
      ),
      'સુરત, ગુજરાત',
    );
    expect(
      profileLocation(
        const UserProfile(fullName: 'x y', homeArea: HomeArea.abroad),
        l10n,
        'gu',
      ),
      isNull,
    );
  });
}
