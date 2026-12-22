import '../../models/artisan_contact.dart';
import '../../models/artisan_item.dart';
import '../../models/culture_item.dart';
import '../../models/dance_info.dart';
import '../../models/food_info.dart';
import '../../models/food_stall.dart';
import '../../models/heritage_info.dart';
import '../../models/local_product_info.dart';
import '../../models/place_info.dart';
import '../../models/people_info.dart';
import '../../models/festival_info.dart';
import '../../models/literature_info.dart';
import '../../models/featured_item.dart';
import '../../models/featured_kind.dart';
import '../../models/localized_text.dart';
import '../../models/product_availability.dart';
import '../../models/product_item.dart';
import '../../models/festival_event.dart';
import '../../models/region.dart';
import '../../models/region_info.dart';
import '../../models/story_item.dart';
import '../../models/trip_route.dart';
import '../../models/video_item.dart';
import 'doc_parsing.dart';
import '../../models/culture_category.dart';

typedef Doc = Map<String, Object?>;

abstract final class ContentMappers {
  static const FeaturedKind _culture = FeaturedKind.culture;

  static LocalizedText? _text(Object? v) {
    if (v is String && v.trim().isNotEmpty) {
      return LocalizedText(gu: v.trim(), en: v.trim());
    }
    return DocParsing.text(v);
  }

  static String? _extractImage(Doc d) {
    String? check(Object? v) {
      if (v == null) return null;
      if (v is String) return DocParsing.imageUrl(v);
      if (v is Map) {
        return DocParsing.imageUrl(v['url']) ??
            DocParsing.imageUrl(v['imageUrl']) ??
            DocParsing.imageUrl(v['photoUrl']) ??
            DocParsing.imageUrl(v['src']);
      }
      return null;
    }

    // Direct image fields
    String? url =
        check(d['thumbUrl']) ??
        check(d['imageUrl']) ??
        check(d['photoUrl']) ??
        check(d['coverUrl']) ??
        check(d['image']) ??
        check(d['photo']);

    if (url != null) return url;

    // List/Map fields: images, photos, gallery
    final Object? images = d['images'] ?? d['photos'] ?? d['gallery'];
    if (images is List && images.isNotEmpty) {
      for (final Object? item in images) {
        final String? extracted = check(item);
        if (extracted != null) return extracted;
      }
    } else if (images != null) {
      url = check(images);
      if (url != null) return url;
    }

    return null;
  }

  static FeaturedItem? summary(
    String id,
    Doc d,
    FeaturedKind kind, {
    String titleField = 'title',
    String subtitleField = 'location',
  }) {
    final LocalizedText? title = _text(d[titleField]);
    if (title == null) return null;

    final String? imageUrl = _extractImage(d);

    return FeaturedItem(
      id: id,
      kind: kind,
      title: title,
      subtitle: _text(d[subtitleField]),
      imageUrl: imageUrl,
    );
  }

  static CultureItem? culture(String id, Doc d) {
    final LocalizedText? title = DocParsing.text(d['title']);
    if (title == null) return null;
    return CultureItem(
      id: id,
      title: title,
      status: DocParsing.status(d['status']),
      category: CultureCategory.values.asNameMap()[d['category']],
      imageUrl: DocParsing.imageUrl(d['imageUrl']),
      imageDescription: DocParsing.text(d['imageDescription']),
      location: DocParsing.text(d['location']),
      tags: DocParsing.texts(d['tags']),
      about: DocParsing.text(d['about']),
      history: DocParsing.text(d['history']),
      howItsMade: DocParsing.text(d['howItsMade']),
      significance: DocParsing.text(d['significance']),
      videoUrl: DocParsing.videoUrl(d['videoUrl']),
      watchVideos: DocParsing.watchVideos(d['watchVideos']),
      makers: DocParsing.featuredList(
        d['makers'],
        fallbackKind: FeaturedKind.artisan,
      ),
      products: DocParsing.featuredList(
        d['products'],
        fallbackKind: FeaturedKind.product,
      ),
      places: DocParsing.featuredList(
        d['places'],
        fallbackKind: FeaturedKind.place,
      ),
      stories: DocParsing.featuredList(
        d['stories'],
        fallbackKind: FeaturedKind.story,
      ),
      references: DocParsing.strings(d['references']),
      audioUrl: DocParsing.audioUrl(d['audioUrl']),
      narrator: DocParsing.text(d['narrator']),
      bestTime: DocParsing.text(d['bestTime']),
      timings: DocParsing.text(d['timings']),
      entry: DocParsing.text(d['entry']),
      howToReach: DocParsing.text(d['howToReach']),
      mapQuery: DocParsing.str(d['mapQuery']),
      dance: d['category'] == CultureCategory.folkDance.name ? dance(d) : null,
      food: d['category'] == CultureCategory.food.name ? food(d) : null,
      literature: d['category'] == CultureCategory.literature.name
          ? literature(d)
          : null,
      heritage: d['category'] == CultureCategory.heritage.name
          ? heritage(d)
          : null,
      festival: d['category'] == CultureCategory.festivals.name
          ? festival(d)
          : null,
      place: d['category'] == CultureCategory.places.name ? place(d) : null,
      people: d['category'] == CultureCategory.people.name ? people(d) : null,
      localProduct: d['category'] == CultureCategory.localProducts.name
          ? localProduct(d)
          : null,
    );
  }

  static List<T> _names<T extends Enum>(Object? v, List<T> values) {
    final Map<String, T> byName = values.asNameMap();
    return <T>[
      if (v is List)
        for (final Object? x in v)
          if (byName[x] case final T value) value,
    ];
  }

  static FestivalInfo festival(Doc d) {
    final int? tithi = DocParsing.positiveInt(d['festTithi']);
    final Object? greg = d['festGregMonths'];
    return FestivalInfo(
      kind: FestKind.values.asNameMap()[d['festKind']],
      calendar: FestCalendar.values.asNameMap()[d['festCalendar']],
      month: GujMonth.values.asNameMap()[d['festMonth']],
      paksha: Paksha.values.asNameMap()[d['festPaksha']],
      // A tithi past 15 is a typing slip: better no day than a wrong one.
      tithi: tithi != null && tithi <= 15 ? tithi : null,
      days: DocParsing.positiveInt(d['festDays']),
      gregMonths: <int>[
        if (greg is List)
          for (final Object? m in greg)
            if (m is int && m >= 1 && m <= 12) m,
      ],
      whenNote: DocParsing.text(d['festWhen']),
      faiths: _names(d['festFaiths'], Faith.values),
      people: DocParsing.text(d['festPeople']),
      regions: _names(d['festRegions'], Region.values),
      allGujarat: d['festAllGujarat'] == true,
      places: DocParsing.texts(d['festPlaces']),
      rituals: DocParsing.texts(d['festRituals']),
      foods: DocParsing.texts(d['festFoods']),
      links: DocParsing.featuredList(
        d['festLinks'],
        fallbackKind: FeaturedKind.culture,
      ),
      greeting: DocParsing.text(d['festGreeting']),
      words: DocParsing.texts(d['festWords']),
      tips: DocParsing.texts(d['festTips']),
      motif: FestMotif.values.asNameMap()[d['festMotif']],
    );
  }

  static double? _degrees(Object? v, double limit) =>
      v is num && v.isFinite && v.abs() <= limit ? v.toDouble() : null;

  static HeritageInfo heritage(Doc d) {
    final double? lat = _degrees(d['herLat'], 90);
    final double? lng = _degrees(d['herLng'], 180);
    final int? year = DocParsing.positiveInt(d['herBuiltYear']);
    return HeritageInfo(
      kind: HerKind.values.asNameMap()[d['herKind']],
      era: HerEra.values.asNameMap()[d['herEra']],
      status: HerStatus.values.asNameMap()[d['herStatus']],
      statusYear: DocParsing.positiveInt(d['herStatusYear']),
      built: DocParsing.text(d['herBuilt']),
      // A year in the future is a typing slip.
      builtYear: year != null && year <= DateTime.now().year ? year : null,
      builtBy: DocParsing.text(d['herBuiltBy']),
      style: DocParsing.text(d['herStyle']),
      material: DocParsing.text(d['herMaterial']),
      city: DocParsing.text(d['herCity']),
      region: Region.values.asNameMap()[d['herRegion']],
      // Half a point is no point.
      lat: lng == null ? null : lat,
      lng: lat == null ? null : lng,
      features: DocParsing.texts(d['herFeatures']),
      facts: DocParsing.texts(d['herFacts']),
      stories: DocParsing.texts(d['herStories']),
      tips: DocParsing.texts(d['herTips']),
      links: DocParsing.featuredList(
        d['herLinks'],
        fallbackKind: FeaturedKind.culture,
      ),
      motif: HerMotif.values.asNameMap()[d['herMotif']],
    );
  }

  static LocalProductInfo localProduct(Doc d) {
    final Object? months = d['lpMonths'];
    final int? giNo = DocParsing.positiveInt(d['lpGiNo']);
    final int? giYear = DocParsing.positiveInt(d['lpGiYear']);
    return LocalProductInfo(
      kind: LpKind.values.asNameMap()[d['lpKind']],
      giNo: giNo,
      // A year in the future is a typing slip; a year without a number,
      // half a fact.
      giYear:
          giNo != null &&
              giYear != null &&
              giYear >= 1999 &&
              giYear <= DateTime.now().year
          ? giYear
          : null,
      giHolder: giNo == null ? null : DocParsing.text(d['lpGiHolder']),
      town: DocParsing.text(d['lpTown']),
      district: DocParsing.text(d['lpDistrict']),
      region: Region.values.asNameMap()[d['lpRegion']],
      makers: DocParsing.text(d['lpMakers']),
      since: DocParsing.text(d['lpSince']),
      materials: DocParsing.texts(d['lpMaterials']),
      steps: DocParsing.texts(d['lpSteps']),
      spot: DocParsing.texts(d['lpSpot']),
      uses: DocParsing.texts(d['lpUses']),
      months: <int>{
        if (months is List)
          for (final Object? m in months)
            if (m is int && m >= 1 && m <= 12) m,
      }.toList()..sort(),
      facts: DocParsing.texts(d['lpFacts']),
      buy: DocParsing.texts(d['lpBuy']),
      links: DocParsing.featuredList(
        d['lpLinks'],
        fallbackKind: FeaturedKind.culture,
      ),
      motif: LpMotif.values.asNameMap()[d['lpMotif']],
    );
  }

  static PlaceInfo place(Doc d) {
    final double? lat = _degrees(d['plLat'], 90);
    final double? lng = _degrees(d['plLng'], 180);
    final Object? months = d['plMonths'];
    final Object? area = d['plArea'];
    return PlaceInfo(
      kind: PlKind.values.asNameMap()[d['plKind']],
      badges: _names(d['plBadges'], PlBadge.values),
      city: DocParsing.text(d['plCity']),
      district: DocParsing.text(d['plDistrict']),
      region: Region.values.asNameMap()[d['plRegion']],
      // Half a point is no point.
      lat: lng == null ? null : lat,
      lng: lat == null ? null : lng,
      months: <int>{
        if (months is List)
          for (final Object? m in months)
            if (m is int && m >= 1 && m <= 12) m,
      }.toList()..sort(),
      height: DocParsing.positiveInt(d['plHeight']),
      area: area is num && area.isFinite && area > 0 ? area.toDouble() : null,
      things: DocParsing.texts(d['plThings']),
      facts: DocParsing.texts(d['plFacts']),
      stories: DocParsing.texts(d['plStories']),
      tips: DocParsing.texts(d['plTips']),
      reach: DocParsing.texts(d['plReach']),
      links: DocParsing.featuredList(
        d['plLinks'],
        fallbackKind: FeaturedKind.culture,
      ),
      motif: PlMotif.values.asNameMap()[d['plMotif']],
    );
  }

  static PeopleInfo people(Doc d) {
    final int? born = DocParsing.positiveInt(d['psBorn']);
    final int? died = DocParsing.positiveInt(d['psDied']);
    return PeopleInfo(
      kind: PsKind.values.asNameMap()[d['psKind']],
      roles: _names(d['psRoles'], PsRole.values),
      born: born,
      // A death before the birth is a typing slip: drop it.
      died: born != null && died != null && died < born ? null : died,
      yearsNote: DocParsing.text(d['psYearsNote']),
      birthplace: DocParsing.text(d['psBirthplace']),
      region: Region.values.asNameMap()[d['psRegion']],
      legend: d['psLegend'] == true,
      facts: DocParsing.texts(d['psFacts']),
      legends: DocParsing.texts(d['psLegends']),
      works: DocParsing.texts(d['psWorks']),
      links: DocParsing.featuredList(
        d['psLinks'],
        fallbackKind: FeaturedKind.culture,
      ),
      author: DocParsing.featured(d['psAuthor'], fallbackKind: _culture),
      year: DocParsing.positiveInt(d['psYear']),
      parts: DocParsing.positiveInt(d['psParts']),
    );
  }

  static LiteratureInfo literature(Doc d) {
    final Object? forms = d['litForms'];
    final int? born = DocParsing.positiveInt(d['bornYear']);
    final int? died = DocParsing.positiveInt(d['diedYear']);
    return LiteratureInfo(
      kind: LitKind.values.asNameMap()[d['litKind']],
      era: LitEra.values.asNameMap()[d['litEra']],
      forms: <LitForm>[
        if (forms is List)
          for (final Object? f in forms)
            if (LitForm.values.asNameMap()[f] case final LitForm form) form,
      ],
      penName: DocParsing.text(d['penName']),
      born: born,
      // A death before the birth is a typing slip: show neither as a span.
      died: born != null && died != null && died < born ? null : died,
      lifeNote: DocParsing.text(d['lifeNote']),
      year: DocParsing.positiveInt(d['litYear']),
      author: DocParsing.featured(
        d['litAuthor'],
        fallbackKind: FeaturedKind.culture,
      ),
      people: DocParsing.featuredList(
        d['litPeople'],
        fallbackKind: FeaturedKind.culture,
      ),
      notableWorks: DocParsing.texts(d['notableWorks']),
      awards: DocParsing.texts(d['awards']),
      firstOf: DocParsing.text(d['firstOf']),
      lines: DocParsing.texts(d['lines']),
      readUrl: DocParsing.httpsUrl(d['readUrl']),
    );
  }

  static FoodInfo food(Doc d) {
    final Object? tastes = d['tastes'];
    return FoodInfo(
      type: FoodType.values.asNameMap()[d['foodType']],
      look: FoodLook.values.asNameMap()[d['foodLook']],
      colour: FoodColour.values.asNameMap()[d['foodColour']],
      tastes: <FoodTaste>[
        if (tastes is List)
          for (final FoodTaste t in FoodTaste.values)
            if (tastes.contains(t.name)) t,
      ],
      method: FoodMethod.values.asNameMap()[d['cookMethod']],
      region: Region.values.asNameMap()[d['foodRegion']],
      season: FoodSeason.values.asNameMap()[d['foodSeason']],
      diet: FoodDiet.values.asNameMap()[d['foodDiet']],
      otherNames: DocParsing.text(d['otherNames']),
      whenEaten: DocParsing.text(d['whenEaten']),
      servedWith: DocParsing.texts(d['servedWith']),
      ingredients: DocParsing.ingredients(d['ingredients']),
      serves: DocParsing.positiveInt(d['serves']),
      makes: DocParsing.text(d['makes']),
      prepMinutes: DocParsing.positiveInt(d['prepMinutes']),
      cookMinutes: DocParsing.positiveInt(d['cookMinutes']),
      waitNote: DocParsing.text(d['waitNote']),
      cookSteps: DocParsing.texts(d['cookSteps']),
      cookTips: DocParsing.texts(d['cookTips']),
      recipeFrom: DocParsing.str(d['recipeFrom']),
    );
  }

  static DanceInfo dance(Doc d) {
    final int? beats = DocParsing.positiveInt(d['beats']);
    final int? usable =
        beats != null &&
            beats >= DanceInfo.minBeats &&
            beats <= DanceInfo.maxBeats
        ? beats
        : null;
    final Object? claps = d['clapBeats'];
    return DanceInfo(
      type: DanceType.values.asNameMap()[d['danceType']],
      formation: DanceFormation.values.asNameMap()[d['formation']],
      dancedBy: DancedBy.values.asNameMap()[d['dancedBy']],
      hands: DanceHands.values.asNameMap()[d['inHands']],
      pace: DancePace.values.asNameMap()[d['pace']],
      region: Region.values.asNameMap()[d['danceRegion']],
      community: DocParsing.text(d['community']),
      whenDanced: DocParsing.text(d['whenDanced']),
      taalName: DocParsing.text(d['taalName']),
      beats: usable,
      clapBeats: usable != null && claps is List
          ? (<int>{
              for (final Object? c in claps)
                if (c is int && c >= 1 && c <= usable) c,
            }.toList()..sort())
          : const <int>[],
      tempo: DocParsing.positiveInt(d['tempo']),
      steps: DocParsing.texts(d['steps']),
      womenWear: DocParsing.text(d['womenWear']),
      menWear: DocParsing.text(d['menWear']),
      instruments: DocParsing.texts(d['instruments']),
    );
  }

  static ArtisanItem? artisan(String id, Doc d, {ArtisanContact? contact}) {
    final LocalizedText? name = _text(d['name']);
    if (name == null) return null;
    return ArtisanItem(
      id: id,
      name: name,
      status: DocParsing.status(d['status']),
      photoUrl: _extractImage(d) ?? DocParsing.imageUrl(d['photoUrl']),
      photoDescription: _text(d['photoDescription']),
      location: _text(d['location']),
      craft: _text(d['craft']),
      yearsActive: DocParsing.positiveInt(d['yearsActive']),
      generations: DocParsing.positiveInt(d['generations']),
      about: _text(d['about']),
      story: _text(d['story']),
      familyTradition: _text(d['familyTradition']),
      howTheyLearned: _text(d['howTheyLearned']),
      gallery: DocParsing.images(d['gallery']),
      videoUrl: DocParsing.videoUrl(d['videoUrl']),
      crafts: DocParsing.featuredList(d['crafts'], fallbackKind: _culture),
      products: DocParsing.featuredList(
        d['products'],
        fallbackKind: FeaturedKind.product,
      ),
      contact: contact,
      contactConsent: contact != null,
      references: DocParsing.strings(d['references']),
      region: Region.values.asNameMap()[d['region']],
      offersVisits: d['offersVisits'] == true,
      takesOrders: d['takesOrders'] == true,
      shipsIndia: d['shipsIndia'] == true,
      languages: _text(d['languages']),
      visitNote: _text(d['visitNote']),
      acceptsCod: d['acceptsCod'] == true,
      shippingInr: DocParsing.positiveInt(d['shippingInr']),
    );
  }

  static ProductItem? product(String id, Doc d) {
    final LocalizedText? name = _text(d['name']);
    if (name == null) return null;
    final Object? availability = d['availability'];
    return ProductItem(
      id: id,
      name: name,
      status: DocParsing.status(d['status']),
      images: DocParsing.images(d['images']),
      craftCategory: _text(d['craftCategory']),
      location: _text(d['location']),
      description: _text(d['description']),
      materials: DocParsing.texts(d['materials']),
      makingProcess: _text(d['makingProcess']),
      culturalBackground: _text(d['culturalBackground']),
      price: _text(d['price']),
      availability:
          (availability is String
              ? ProductAvailability.values.asNameMap()[availability]
              : null) ??
          ProductAvailability.unknown,
      artisan: DocParsing.featured(
        d['artisan'],
        fallbackKind: FeaturedKind.artisan,
      ),
      craft: DocParsing.featured(d['craft'], fallbackKind: _culture),
      references: DocParsing.strings(d['references']),
      priceInr: _price(d['priceInr']),
      stock: d['stock'] is int && (d['stock'] as int) >= 0
          ? d['stock'] as int
          : null,
      sellable: d['sellable'] == true,
    );
  }

  /// Whole rupees, 1 to 10 lakh. Anything else is treated as no price.
  static int? _price(Object? v) =>
      (v is int && v > 0 && v <= 1000000) ? v : null;

  static StoryItem? story(String id, Doc d) {
    final LocalizedText? title = _text(d['title']);
    if (title == null) return null;
    return StoryItem(
      id: id,
      title: title,
      status: DocParsing.status(d['status']),
      imageUrl: _extractImage(d) ?? DocParsing.imageUrl(d['imageUrl']),
      imageDescription: _text(d['imageDescription']),
      location: _text(d['location']),
      summary: _text(d['summary']),
      body: DocParsing.texts(d['body']),
      photos: DocParsing.images(d['photos']),
      videos: DocParsing.featuredList(
        d['videos'],
        fallbackKind: FeaturedKind.video,
      ),
      crafts: DocParsing.featuredList(d['crafts'], fallbackKind: _culture),
      artisans: DocParsing.featuredList(
        d['artisans'],
        fallbackKind: FeaturedKind.artisan,
      ),
      places: DocParsing.featuredList(
        d['places'],
        fallbackKind: FeaturedKind.place,
      ),
      references: DocParsing.strings(d['references']),
      audioUrl: DocParsing.audioUrl(d['audioUrl']),
      narrator: DocParsing.text(d['narrator']),
      book: DocParsing.featured(d['stBook'], fallbackKind: _culture),
      order: DocParsing.positiveInt(d['stOrder']),
      chapters: DocParsing.texts(d['stChapters']),
      chapterAt: <int>[
        // Stored from 1 (as an editor counts paragraphs); kept from 0.
        if (d['stChapterAt'] case final List<Object?> at)
          for (final Object? a in at)
            if (a is int && a > 0) a - 1,
      ],
      minutes: DocParsing.positiveInt(d['stMinutes']),
      people: DocParsing.featuredList(d['stPeople'], fallbackKind: _culture),
      sourceUrl: DocParsing.str(d['stSource']),
    );
  }

  static VideoItem? video(String id, Doc d) {
    final LocalizedText? title = _text(d['title']);
    if (title == null) return null;
    return VideoItem(
      id: id,
      title: title,
      status: DocParsing.status(d['status']),
      videoUrl: DocParsing.videoUrl(d['videoUrl']),
      posterUrl: DocParsing.imageUrl(d['posterUrl']),
      duration: DocParsing.seconds(d['durationSeconds']),
      description: _text(d['description']),
      transcript: _text(d['transcript']),
      related: DocParsing.featuredList(d['related']),
      references: DocParsing.strings(d['references']),
    );
  }

  static FestivalEvent? event(String id, Doc d) {
    final LocalizedText? title = DocParsing.text(d['title']);
    final DateTime? start = FestivalEvent.parseDate(d['startDate']);
    if (title == null || start == null) return null;
    final DateTime? end = FestivalEvent.parseDate(d['endDate']);
    return FestivalEvent(
      id: id,
      title: title,
      startDate: start,
      endDate: (end == null || end.isBefore(start)) ? null : end,
      status: DocParsing.status(d['status']),
      type: EventType.values.asNameMap()[d['eventType']],
      region: Region.values.asNameMap()[d['region']],
      location: DocParsing.text(d['location']),
      about: DocParsing.text(d['about']),
      imageUrl: DocParsing.imageUrl(d['imageUrl']),
      thumbUrl: DocParsing.imageUrl(d['thumbUrl']),
      imageDescription: DocParsing.text(d['imageDescription']),
      mapQuery: DocParsing.str(d['mapQuery']),
      featured: d['featured'] == true,
      culture: DocParsing.featuredList(
        d['culture'],
        fallbackKind: FeaturedKind.culture,
      ),
      references: DocParsing.strings(d['references']),
    );
  }

  static FoodStall? stall(String id, Doc d) {
    final LocalizedText? name = DocParsing.text(d['name']);
    if (name == null) return null;
    return FoodStall(
      id: id,
      name: name,
      status: DocParsing.status(d['status']),
      featured: d['featured'] == true,
      city: DocParsing.text(d['city']),
      region: Region.values.asNameMap()[d['region']],
      famousFor: DocParsing.text(d['famousFor']),
      dishes: DocParsing.featuredList(
        d['dishes'],
        fallbackKind: FeaturedKind.culture,
      ),
      address: DocParsing.text(d['address']),
      mapQuery: DocParsing.str(d['mapQuery']),
      timings: DocParsing.text(d['timings']),
      branches: DocParsing.text(d['branches']),
      founder: DocParsing.text(d['founder']),
      runBy: DocParsing.text(d['runBy']),
      since: DocParsing.positiveInt(d['since']),
      about: DocParsing.text(d['about']),
      story: DocParsing.text(d['story']),
      imageUrl: DocParsing.imageUrl(d['imageUrl']),
      thumbUrl: DocParsing.imageUrl(d['thumbUrl']),
      imageDescription: DocParsing.text(d['imageDescription']),
      photos: DocParsing.images(d['photos']),
      watchVideos: DocParsing.watchVideos(d['watchVideos']),
      references: DocParsing.strings(d['references']),
    );
  }

  static TripRoute? route(String id, Doc d) {
    final LocalizedText? title = DocParsing.text(d['title']);
    final Region? region = Region.values.asNameMap()[d['region']];
    if (title == null || region == null) return null;
    final List<List<RouteStop>> days = <List<RouteStop>>[];
    for (int i = 1; i <= TripRoute.maxDays; i++) {
      final Object? raw = d['day$i'];
      if (raw is! List) continue;
      final List<RouteStop> stops = <RouteStop>[
        for (final Object? s in raw)
          if (DocParsing.featured(s, fallbackKind: FeaturedKind.culture)
              case final FeaturedItem item
              when item.kind == FeaturedKind.culture ||
                  item.kind == FeaturedKind.artisan)
            RouteStop(item: item, isPlace: s is Map && s['isPlace'] == true),
      ];
      if (stops.isNotEmpty) days.add(stops);
    }
    if (days.isEmpty) return null;
    return TripRoute(
      id: id,
      title: title,
      region: region,
      days: days,
      summary: DocParsing.text(d['summary']),
      bestTime: DocParsing.text(d['bestTime']),
      tips: DocParsing.text(d['tips']),
      imageUrl: DocParsing.imageUrl(d['imageUrl']),
      thumbUrl: DocParsing.imageUrl(d['thumbUrl']),
      imageDescription: DocParsing.text(d['imageDescription']),
      featured: d['featured'] == true,
    );
  }

  static RegionInfo region(Region region, Doc d) {
    return RegionInfo(
      region: region,
      status: DocParsing.status(d['status']),
      tagline: _text(d['tagline']),
      intro: _text(d['intro']),
      grouping: _text(d['grouping']),
      land: DocParsing.texts(d['land']),
      rivers: DocParsing.texts(d['rivers']),
      nature: DocParsing.texts(d['nature']),
      history: DocParsing.steps(d['history']),
      speech: DocParsing.texts(d['speech']),
      facts: DocParsing.texts(d['facts']),
      districts: DocParsing.districts(d['districts']),
      references: DocParsing.strings(d['references']),
      places: DocParsing.featuredList(
        d['places'],
        fallbackKind: FeaturedKind.place,
      ),
      crafts: DocParsing.featuredList(d['crafts'], fallbackKind: _culture),
      artisans: DocParsing.featuredList(
        d['artisans'],
        fallbackKind: FeaturedKind.artisan,
      ),
      stories: DocParsing.featuredList(
        d['stories'],
        fallbackKind: FeaturedKind.story,
      ),
    );
  }
}
