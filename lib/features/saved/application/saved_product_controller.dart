import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/saved_item.dart';
import 'saved_ids_controller.dart';

final savedProductIdsProvider =
    NotifierProvider<SavedProductController, Set<String>>(
      SavedProductController.new,
    );

class SavedProductController extends SavedIdsController {
  @override
  String get storageKey => 'saved_product_ids';

  @override
  SavedKind get kind => SavedKind.product;
}
