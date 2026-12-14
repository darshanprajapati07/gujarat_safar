import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/saved_item.dart';
import 'saved_ids_controller.dart';

final savedVideoIdsProvider =
    NotifierProvider<SavedVideoController, Set<String>>(
      SavedVideoController.new,
    );

class SavedVideoController extends SavedIdsController {
  @override
  String get storageKey => 'saved_video_ids';

  @override
  SavedKind get kind => SavedKind.video;
}
