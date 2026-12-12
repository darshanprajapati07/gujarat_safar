import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/router/app_router.dart';
import 'package:gujarat_safar/features/onboarding/onboarding_constants.dart';

import '../support/app_walk.dart';

void main() {
  final Map<String, Object> returning = <String, Object>{
    OnboardingConstants.completeKey: true,
  };

  testWidgets('an unknown category link falls back to Explore',
          (WidgetTester tester) async {
        final c = await pumpRealApp(tester, stored: returning);
        c.read(appRouterProvider).go('/explore/category/not-a-category');
        await tester.pumpAndSettle();
        expect(find.text('શ્રેણીઓ'), findsOneWidget);
      });

  testWidgets('an unknown region link falls back to Explore',
          (WidgetTester tester) async {
        final c = await pumpRealApp(tester, stored: returning);
        c.read(appRouterProvider).go('/explore/region/atlantis');
        await tester.pumpAndSettle();
        expect(find.text('શ્રેણીઓ'), findsOneWidget);
      });

  testWidgets('system back from another tab returns to Home',
          (WidgetTester tester) async {
        await pumpRealApp(tester, stored: returning);
        await tester.tap(tab('સાચવેલું'));
        await tester.pumpAndSettle();
        expect(find.text('હજી કંઈ સાચવ્યું નથી'), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('ગુજરાતને ફરીથી શોધો'), findsOneWidget);
      });
}