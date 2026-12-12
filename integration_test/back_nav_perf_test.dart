import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujarat_safar/main.dart' as app;
import 'package:integration_test/integration_test.dart';

/// Measures frames while opening detail pages and going back, on a real
/// device with live content. Run in profile mode:
///   flutter drive --profile --driver=test_driver/perf_driver.dart \
///     --target=integration_test/back_nav_perf_test.dart
Future<void> _settle(WidgetTester tester, [int ms = 1500]) async {
  for (int i = 0; i < ms ~/ 16; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _openAndBack(WidgetTester tester, Finder target) async {
  final Finder scrollable = find
      .byWidgetPredicate(
        (Widget w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;
  await tester.scrollUntilVisible(target, 400, scrollable: scrollable);
  await _settle(tester, 300);
  await tester.tap(target);
  await _settle(tester, 2500);
  await tester.binding.handlePopRoute();
  await _settle(tester, 1500);
}

void main() {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('open detail pages and go back', (WidgetTester tester) async {
    app.main();
    // Splash, Firebase start and the first Home load.
    await _settle(tester, 8000);

    await binding.traceAction(
      () async {
        for (int round = 0; round < 2; round++) {
          await _openAndBack(tester, find.text('કચ્છી ભરતકામ').first);
          await _openAndBack(tester, find.text('વીરાબેન જેમલભાઈ મારવાડા').first);
          await _openAndBack(tester, find.text('કચ્છનું સફેદ રણ').first);
        }
      },
      reportKey: 'back_nav',
    );
  });
}
