import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

/// Writes build/back_nav.timeline_summary.json with frame build/raster
/// times for the traced back-navigation run.
Future<void> main() {
  return integrationDriver(
    responseDataCallback: (Map<String, dynamic>? data) async {
      if (data == null) return;
      final driver.Timeline timeline =
          driver.Timeline.fromJson(data['back_nav'] as Map<String, dynamic>);
      final driver.TimelineSummary summary =
          driver.TimelineSummary.summarize(timeline);
      await summary.writeTimelineToFile(
        'back_nav',
        pretty: true,
        includeSummary: true,
      );
    },
  );
}
