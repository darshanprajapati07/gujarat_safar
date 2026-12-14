import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/saved_item.dart';
import 'saved_ids_controller.dart';

final savedArtisanIdsProvider =
    NotifierProvider<SavedArtisanController, Set<String>>(
      SavedArtisanController.new,
    );

class SavedArtisanController extends SavedIdsController {
  @override
  String get storageKey => 'saved_artisan_ids';

  @override
  SavedKind get kind => SavedKind.artisan;
}
