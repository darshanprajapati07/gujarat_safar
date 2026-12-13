import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/journey_entry.dart';
import '../../../models/localized_text.dart';
import '../application/journey_controller.dart';

/// Records one journey entry after its first frame, then shows [child].
/// Wrap it around a page only once the page has passed the publishing rule,
/// so hidden content is never logged.
class JourneyRecorder extends ConsumerStatefulWidget {
  const JourneyRecorder({
    super.key,
    required this.kind,
    required this.id,
    required this.child,
    this.title,
    this.isPlace = false,
    this.category,
  });

  final JourneyKind kind;
  final String id;
  final LocalizedText? title;
  final bool isPlace;
  final String? category;
  final Widget child;

  @override
  ConsumerState<JourneyRecorder> createState() => _JourneyRecorderState();
}

class _JourneyRecorderState extends ConsumerState<JourneyRecorder> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(journeyProvider.notifier)
          .record(
            widget.kind,
            widget.id,
            title: widget.title,
            isPlace: widget.isPlace,
            category: widget.category,
          );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
