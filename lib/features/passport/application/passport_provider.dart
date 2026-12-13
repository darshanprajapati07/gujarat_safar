import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../journey/application/journey_controller.dart';
import '../../journey/application/visited_places_controller.dart';
import '../domain/passport.dart';

final passportProvider = Provider<Passport>(
  (ref) => Passport.from(
    ref.watch(journeyProvider),
    ref.watch(visitedPlacesProvider),
  ),
);
