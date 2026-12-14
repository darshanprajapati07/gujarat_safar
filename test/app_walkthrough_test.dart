import 'package:flutter/widgets.dart' show Scrollable;
import 'package:gujarat_safar/features/profile/presentation/profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/core/widgets/gs_textile_background.dart';
import 'package:gujarat_safar/features/profile/presentation/settings_screen.dart';

import 'support/app_walk.dart';

void main() {
  testWidgets('a first-time user can walk through the whole app', walkTheApp);

  testWidgets('a page inside a tab is opaque while it slides in', (
    tester,
  ) async {
    await pumpRealApp(tester);
    await tester.tap(find.text('છોડો'));
    await tester.pumpAndSettle();
    await tester.tap(tab('પ્રોફાઇલ'));
    await tester.pumpAndSettle();

    // Further down the Profile list since "Offline regions" was added.
    await tester.scrollUntilVisible(
      find.text('સેટિંગ્સ'),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(ProfileScreen.listKey),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('સેટિંગ્સ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150)); // mid-slide

    // Its own cloth, on top of the tab's: the Profile page below can't
    // show through the moving page.
    expect(
      find.ancestor(
        of: find.byType(SettingsScreen),
        matching: find.byType(GSTextileBackground),
      ),
      findsNWidgets(2),
    );
    await tester.pumpAndSettle();
  });
}
