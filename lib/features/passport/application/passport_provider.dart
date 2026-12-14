import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../journey/application/journey_controller.dart';
import '../../journey/application/visited_places_controller.dart';
import '../../journey/domain/traveller_level.dart';
import '../domain/passport.dart';

final passportProvider = Provider<Passport>(
  (ref) => Passport.from(
    ref.watch(journeyProvider),
    ref.watch(visitedPlacesProvider),
  ),
);

/// The traveller level shown at the top of the Journey tab.
final travellerProvider = Provider<TravellerProgress>(
  (ref) => TravellerProgress.from(ref.watch(passportProvider)),
);
