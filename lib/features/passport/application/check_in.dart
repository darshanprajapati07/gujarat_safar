import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../models/heritage_info.dart';
import '../../../models/place_info.dart';
import '../../heritage/domain/heritage.dart';

/// How close the phone must be to a place's map point to check in. A
/// temple or fort is one building; a wildlife park, desert or city covers
/// many kilometres around its point.
double checkInRadiusKm({PlKind? place, HerKind? heritage}) {
  switch (place) {
    case PlKind.wildlife:
    case PlKind.birds:
    case PlKind.desert:
      return 25;
    case PlKind.city:
      return 10;
    case PlKind.hill:
    case PlKind.island:
    case PlKind.lake:
    case PlKind.dam:
    case PlKind.beach:
    case PlKind.waterfall:
    case PlKind.village:
    case PlKind.pilgrim:
      return 5;
    case PlKind.garden:
    case PlKind.museum:
    case PlKind.landmark:
    case PlKind.other:
    case null:
      break;
  }
  if (heritage == HerKind.archaeological) return 3;
  return 1.5;
}

/// Where the phone is, or why it couldn't tell.
sealed class LocationFix {
  const LocationFix();
}

class LocationAt extends LocationFix {
  const LocationAt(this.lat, this.lng);
  final double lat;
  final double lng;
}

enum LocationProblem { serviceOff, denied, deniedForever, failed }

class LocationMissing extends LocationFix {
  const LocationMissing(this.problem);
  final LocationProblem problem;
}

/// Reads the phone's location once. The position is used for one check-in
/// and is never stored or sent anywhere.
abstract class LocationReader {
  Future<LocationFix> read();
  Future<void> openSettings();
}

class GeolocatorReader implements LocationReader {
  const GeolocatorReader();

  @override
  Future<LocationFix> read() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationMissing(LocationProblem.serviceOff);
      }
      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.deniedForever) {
        return const LocationMissing(LocationProblem.deniedForever);
      }
      if (p == LocationPermission.denied ||
          p == LocationPermission.unableToDetermine) {
        return const LocationMissing(LocationProblem.denied);
      }
      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );
      return LocationAt(pos.latitude, pos.longitude);
    } on TimeoutException {
      return const LocationMissing(LocationProblem.failed);
    } catch (_) {
      return const LocationMissing(LocationProblem.failed);
    }
  }

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }
}

final locationReaderProvider = Provider<LocationReader>(
  (ref) => const GeolocatorReader(),
);

/// The answer to "Check in here".
sealed class CheckIn {
  const CheckIn();
}

class CheckedIn extends CheckIn {
  const CheckedIn(this.km);
  final double km;
}

class TooFar extends CheckIn {
  const TooFar(this.km, this.radiusKm);
  final double km;
  final double radiusKm;
}

class NoLocation extends CheckIn {
  const NoLocation(this.problem);
  final LocationProblem problem;
}

/// Whether the phone at [fix] is close enough to the place at
/// [lat],[lng] to check in.
CheckIn judgeCheckIn(
  LocationFix fix, {
  required double lat,
  required double lng,
  required double radiusKm,
}) => switch (fix) {
  LocationMissing(:final LocationProblem problem) => NoLocation(problem),
  LocationAt(lat: final double la, lng: final double ln) => () {
    final double km = kmBetween(la, ln, lat, lng);
    return km <= radiusKm ? CheckedIn(km) : TooFar(km, radiusKm);
  }(),
};
