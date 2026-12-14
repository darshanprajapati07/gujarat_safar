import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/localized_text.dart';
import '../../../models/saved_item.dart';
import '../application/saved_items_provider.dart';
import '../application/saved_snapshots_controller.dart';

/// If this page was saved before titles were stored, records its title now.
/// Wrap it around a page only once the page has passed the publishing rule.
class SavedBackfill extends ConsumerStatefulWidget {
  const SavedBackfill({
    super.key,
    required this.kind,
    required this.id,
    required this.title,
    required this.child,
  });

  final SavedKind kind;
  final String id;
  final LocalizedText title;
  final Widget child;

  @override
  ConsumerState<SavedBackfill> createState() => _SavedBackfillState();
}

class _SavedBackfillState extends ConsumerState<SavedBackfill> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bool needsTitle = ref
          .read(savedItemsProvider)
          .any(
            (SavedItem i) =>
                i.kind == widget.kind && i.id == widget.id && i.savedAt == null,
          );
      if (needsTitle) {
        ref
            .read(savedSnapshotsProvider.notifier)
            .put(widget.kind, widget.id, widget.title);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
