import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/saved_item.dart';
import 'saved_ids_controller.dart';

final savedStoryIdsProvider =
    NotifierProvider<SavedStoryController, Set<String>>(
      SavedStoryController.new,
    );

class SavedStoryController extends SavedIdsController {
  @override
  String get storageKey => 'saved_story_ids';

  @override
  SavedKind get kind => SavedKind.story;
}
