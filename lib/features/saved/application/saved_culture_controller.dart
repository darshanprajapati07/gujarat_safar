import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/saved_item.dart';
import 'saved_ids_controller.dart';

final savedCultureIdsProvider =
    NotifierProvider<SavedCultureController, Set<String>>(
      SavedCultureController.new,
    );

class SavedCultureController extends SavedIdsController {
  @override
  String get storageKey => 'saved_culture_ids';

  @override
  SavedKind get kind => SavedKind.culture;
}
