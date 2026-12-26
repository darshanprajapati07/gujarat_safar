import '../../../models/heritage_info.dart';
import '../../../models/place_info.dart';
import '../../../models/trip_route.dart';
import '../../heritage/domain/heritage.dart';
import '../../places/domain/places.dart';
import 'passport.dart';

/// Every stampable page: published places and heritage sites. A page in
/// both lists counts once.
List<PassportPlace> passportPlaces(
  List<PlEntry> places,
  List<HerEntry> heritage,
) {
  final Map<String, PassportPlace> out = <String, PassportPlace>{};
  for (final HerEntry h in heritage) {
    out[h.id] = PassportPlace(
      id: h.id,
      title: h.title,
      region: h.region,
      lat: h.info.lat,
      lng: h.info.lng,
      image: h.image,
    );
  }
  for (final PlEntry p in places) {
    out[p.id] = PassportPlace(
      id: p.id,
      title: p.title,
      region: p.region,
      lat: p.info.lat,
      lng: p.info.lng,
      image: p.image,
    );
  }
  return out.values.toList();
}

/// The sets a passport can complete, all from published data: heritage on
/// UNESCO's World Heritage List, stepwells, forts, temples (heritage temples,
/// Jain temples and pilgrim places), wildlife and bird sanctuaries, beaches
/// and islands, and the place stops of each published yatra. Sets with fewer
/// than two places are left out.
List<PassportCollection> passportCollections({
  required List<PlEntry> places,
  required List<HerEntry> heritage,
  List<TripRoute> routes = const <TripRoute>[],
}) {
  final Map<String, PassportPlace> all = <String, PassportPlace>{
    for (final PassportPlace p in passportPlaces(places, heritage)) p.id: p,
  };
  List<PassportPlace> pick(Iterable<String> ids) {
    final Set<String> seen = <String>{};
    return <PassportPlace>[
      for (final String id in ids)
        if (all[id] != null && seen.add(id)) all[id]!,
    ];
  }

  PassportCollection set(CollectionKind k, Iterable<String> ids) =>
      PassportCollection(kind: k, id: k.name, members: pick(ids));

  final List<PassportCollection> out = <PassportCollection>[
    set(CollectionKind.unesco, <String>[
      for (final HerEntry h in heritage)
        if (h.isUnesco) h.id,
    ]),
    set(CollectionKind.stepwells, <String>[
      for (final HerEntry h in heritage)
        if (h.kind == HerKind.stepwell) h.id,
    ]),
    set(CollectionKind.forts, <String>[
      for (final HerEntry h in heritage)
        if (h.kind == HerKind.fort) h.id,
    ]),
    set(CollectionKind.temples, <String>[
      for (final HerEntry h in heritage)
        if (h.kind == HerKind.temple || h.kind == HerKind.jainTemple) h.id,
      for (final PlEntry p in places)
        if (p.kind == PlKind.pilgrim) p.id,
    ]),
    set(CollectionKind.wildlife, <String>[
      for (final PlEntry p in places)
        if (p.kind == PlKind.wildlife || p.kind == PlKind.birds) p.id,
    ]),
    set(CollectionKind.beaches, <String>[
      for (final PlEntry p in places)
        if (p.kind == PlKind.beach || p.kind == PlKind.island) p.id,
    ]),
    for (final TripRoute r in routes)
      PassportCollection(
        kind: CollectionKind.route,
        id: 'route:${r.id}',
        title: r.title,
        region: r.region,
        members: pick(<String>[
          for (final List<RouteStop> d in r.days)
            for (final RouteStop s in d) s.item.id,
        ]),
      ),
  ];
  return out.where((PassportCollection c) => c.members.length >= 2).toList();
}
