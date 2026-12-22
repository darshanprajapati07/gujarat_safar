'use strict';

const CATEGORIES = [
  'crafts', 'folkMusic', 'folkDance', 'food', 'literature',
  'festivals', 'heritage', 'places', 'people', 'localProducts',
];
const AVAILABILITY = ['available', 'madeToOrder', 'unavailable', 'unknown'];
const REGIONS = [
  'kutch', 'northGujarat', 'centralGujarat', 'eastGujarat',
  'saurashtra', 'southGujarat',
];

// The live collection for each kind. "place" has none: there is no place page.
const KIND_COLLECTION = {
  culture: 'culture',
  artisan: 'artisans',
  story: 'stories',
  product: 'products',
  video: 'videos',
  event: 'events',
  route: 'routes',
  singer: 'singers',
  track: 'tracks',
  playlist: 'playlists',
  stall: 'stalls',
};

const EVENT_TYPES = ['festival', 'fair', 'utsav'];

// Kinds of Gujarati music, and when a song is usually heard. The app has a
// label for each (lib/features/music/domain/music.dart): keep them in step.
const MUSIC_TYPES = [
  'garba', 'raas', 'bhajan', 'prabhatiya', 'lagnaGeet', 'halarda', 'dayro',
  'lokgeet', 'duhaChhand', 'sugamSangeet', 'instrumental', 'other',
];
const MUSIC_OCCASIONS = [
  'navratri', 'wedding', 'uttarayan', 'holi', 'janmashtami',
  'morning', 'evening', 'bedtime',
];

// What makes a culture item a dance (lib/models/dance_info.dart): keep the
// names in step.
const DANCE_TYPES = ['garba', 'raas', 'adivasi', 'work', 'devotional', 'theatre', 'other'];
const DANCE_FORMATIONS = ['circle', 'rows', 'pairs', 'seated', 'free'];
const DANCED_BY = ['women', 'men', 'everyone'];
const DANCE_HANDS = ['claps', 'sticks', 'cymbals', 'poles', 'swords', 'pots', 'scarves', 'props', 'empty'];
const DANCE_PACES = ['slow', 'medium', 'fast', 'rising'];
const DANCE_FIELDS = [
  'danceType', 'formation', 'dancedBy', 'inHands', 'pace', 'danceRegion',
  'community', 'whenDanced', 'taalName', 'beats', 'clapBeats', 'tempo',
  'steps', 'womenWear', 'menWear', 'instruments',
];

// What makes a culture item a dish (lib/models/food_info.dart): keep the
// names in step.
const FOOD_TYPES = ['farsan', 'bread', 'shaak', 'dalRice', 'mithai', 'side'];
const FOOD_LOOKS = [
  'flatbread', 'thinBread', 'puffBread', 'crisp', 'cubes', 'rolls', 'pinwheels', 'slab',
  'dumplings', 'sticks', 'strands', 'crumble', 'bun', 'parcel', 'curry', 'mash', 'grains',
  'fudge', 'laddu', 'disc', 'coil', 'pudding', 'leafWrap', 'jar', 'glass', 'matlu',
];
const FOOD_COLOURS = ['yellow', 'golden', 'brown', 'dark', 'green', 'red', 'white', 'orange', 'pink'];
const FOOD_TASTES = ['sweet', 'hot', 'sour', 'salty'];
const FOOD_METHODS = ['steamed', 'fried', 'roasted', 'baked', 'simmered', 'clayPot', 'sunned', 'raw'];
const FOOD_SEASONS = ['winter', 'summer', 'monsoon'];
const FOOD_DIETS = ['veg', 'nonVeg'];
const FOOD_FIELDS = [
  'foodType', 'foodLook', 'foodColour', 'tastes', 'cookMethod', 'foodRegion', 'foodSeason',
  'foodDiet', 'otherNames', 'whenEaten', 'servedWith', 'ingredients', 'serves', 'makes',
  'prepMinutes', 'cookMinutes', 'waitNote', 'cookSteps', 'cookTips', 'recipeFrom',
];
// What makes a culture item literature (lib/models/literature_info.dart):
// keep the names in step.
const LIT_KINDS = ['writer', 'work', 'form', 'era', 'award', 'institution'];
const LIT_ERAS = [
  'pragNarsinh', 'bhakti', 'sudharak', 'pandit', 'gandhi', 'anuGandhi', 'adhunik', 'anuAdhunik',
];
const LIT_FORMS = [
  'pad', 'bhajan', 'prabhatiyu', 'garbi', 'akhyan', 'ras', 'phagu', 'chhappa', 'duho',
  'khandkavya', 'sonnet', 'geet', 'ghazal', 'kavita', 'novel', 'shortStory', 'play', 'bhavai',
  'essay', 'humour', 'autobiography', 'biography', 'criticism', 'children', 'folk', 'travel',
  'dictionary', 'grammar', 'journalism', 'translation',
];
const LIT_FIELDS = [
  'litKind', 'litEra', 'litForms', 'penName', 'bornYear', 'diedYear', 'lifeNote', 'litYear',
  'litAuthor', 'litPeople', 'notableWorks', 'awards', 'firstOf', 'lines', 'readUrl',
];
// What makes a culture item a festival (lib/models/festival_info.dart):
// keep the names in step. Months are amant: the Gujarati year starts on
// Kartak sud 1, the day after Diwali.
const FEST_KINDS = ['parv', 'vrat', 'mela', 'utsav'];
const FEST_CALENDARS = ['lunar', 'solar', 'gregorian', 'hijri', 'parsi'];
const GUJ_MONTHS = [
  'kartak', 'magshar', 'posh', 'maha', 'fagan', 'chaitra',
  'vaishakh', 'jeth', 'ashadh', 'shravan', 'bhadarvo', 'aso',
];
const PAKSHAS = ['sud', 'vad'];
const FAITHS = ['hindu', 'jain', 'muslim', 'parsi', 'christian', 'sikh'];
const FEST_MOTIFS = [
  'kite', 'diya', 'garba', 'colours', 'chariot', 'rakhi', 'moon', 'fair', 'lotus', 'crescent',
  'flame', 'star', 'matki', 'drum', 'sun', 'toran',
];
const FEST_FIELDS = [
  'festKind', 'festCalendar', 'festMonth', 'festPaksha', 'festTithi', 'festDays',
  'festGregMonths', 'festWhen', 'festFaiths', 'festPeople', 'festRegions', 'festAllGujarat',
  'festPlaces', 'festRituals', 'festFoods', 'festLinks', 'festGreeting', 'festWords',
  'festTips', 'festMotif',
];
// Heritage (lib/models/heritage_info.dart): keep in step.
const HER_KINDS = [
  'archaeological', 'stepwell', 'fort', 'palace', 'temple', 'jainTemple', 'mosque', 'tomb',
  'caves', 'lake', 'museum', 'memorial', 'oldCity', 'inscription', 'other',
];
const HER_ERAS = [
  'harappan', 'ancient', 'solanki', 'sultanate', 'mughal', 'maratha', 'princely', 'modern',
];
const HER_STATUSES = ['unesco', 'unescoTentative', 'national', 'state'];
const HER_MOTIFS = [
  'stepwell', 'fort', 'shikhara', 'dome', 'minaret', 'palace', 'caves', 'ruins', 'gate', 'jali',
  'ashram', 'lake',
];
const HER_FIELDS = [
  'herKind', 'herEra', 'herStatus', 'herStatusYear', 'herBuilt', 'herBuiltYear', 'herBuiltBy',
  'herStyle', 'herMaterial', 'herCity', 'herRegion', 'herLat', 'herLng', 'herFeatures', 'herFacts',
  'herStories', 'herTips', 'herLinks', 'herMotif',
];
// Local products (lib/models/local_product_info.dart): keep in step.
const LP_KINDS = [
  'weave', 'embroidery', 'print', 'painting', 'wood', 'stone', 'metal', 'clay', 'beads', 'leather',
  'paper', 'farm', 'spice', 'natural', 'industry',
];
const LP_MOTIFS = [
  'ikat', 'bandhani', 'ajrakh', 'mirror', 'shawl', 'block', 'lacquer', 'agate', 'diamond', 'marble',
  'mango', 'wheat', 'dates', 'chikoo', 'seeds', 'cotton', 'pot', 'horse', 'bell', 'kite', 'beads',
  'mojari', 'clock', 'salt', 'brass',
];
const LP_FIELDS = [
  'lpKind', 'lpGiNo', 'lpGiYear', 'lpGiHolder', 'lpTown', 'lpDistrict', 'lpRegion', 'lpMakers',
  'lpSince', 'lpMaterials', 'lpSteps', 'lpSpot', 'lpUses', 'lpMonths', 'lpFacts', 'lpBuy', 'lpLinks',
  'lpMotif',
];
// Places (lib/models/place_info.dart): keep in step.
const PL_KINDS = [
  'beach', 'island', 'hill', 'waterfall', 'lake', 'dam', 'wildlife', 'birds', 'desert', 'pilgrim',
  'city', 'village', 'museum', 'garden', 'landmark', 'other',
];
const PL_BADGES = [
  'nationalPark', 'sanctuary', 'ramsar', 'blueFlag', 'jyotirlinga', 'shaktiPeeth', 'charDham',
  'conservationReserve',
];
const PL_MOTIFS = [
  'sea', 'island', 'hill', 'waterfall', 'lake', 'dam', 'lion', 'deer', 'flamingo', 'desert', 'temple',
  'city', 'village', 'museum', 'garden', 'landmark',
];
const PL_FIELDS = [
  'plKind', 'plBadges', 'plCity', 'plDistrict', 'plRegion', 'plLat', 'plLng', 'plMonths', 'plHeight',
  'plArea', 'plThings', 'plFacts', 'plStories', 'plTips', 'plReach', 'plLinks', 'plMotif',
];
// People & stories (category 'people'): lib/models/people_info.dart keeps
// the same names.
const PS_KINDS = ['person', 'book'];
const PS_ROLES = [
  'freedom', 'leader', 'saint', 'ruler', 'hero', 'reformer', 'science', 'business', 'arts', 'music',
  'film', 'sports', 'writer',
];
const PS_FIELDS = [
  'psKind', 'psRoles', 'psBorn', 'psDied', 'psYearsNote', 'psBirthplace', 'psRegion', 'psLegend',
  'psFacts', 'psLegends', 'psWorks', 'psLinks', 'psAuthor', 'psYear', 'psParts',
];
// A folk tale's own details (stories collection).
const ST_FIELDS = ['stBook', 'stOrder', 'stChapters', 'stChapterAt', 'stMinutes', 'stPeople', 'stSource'];
// How an ingredient is measured (lib/models/food_info.dart): keep in step.
const UNITS = [
  'cup', 'tbsp', 'tsp', 'g', 'kg', 'ml', 'l', 'piece', 'pinch', 'clove', 'inch', 'handful',
  'sprig', 'leaf',
];

const ref = (...kinds) => ({ ref: kinds });
const refs = (...kinds) => ({ refs: kinds });
const oneOf = (...values) => ({ oneOf: values });
const manyOf = (...values) => ({ manyOf: values });

// Field types: 'text' ({gu, en?}), 'texts', 'str', 'strs', 'url' (https only),
// 'int', 'count' (a whole number from 0), 'ints' (list), 'num' (a positive number, decimals allowed), 'year' (1900 to this year), 'histYear' (500 to this year), 'founded' (a year from 1500), 'bool', 'date' ("YYYY-MM-DD"), 'images' ([{url, description}]),
// 'paras' (texts, up to 3000), 'youtube' ([{url, by, title?}]), 'amounts' ([{gu, en?, qty?, qtyTo?, unit?, part?}]),
// 'steps' ([{when: {gu, en?}, gu, en?}], a timeline), 'districts' ([{gu, en?, hq?, formed?, areaKm2?, people2011?, lat?, lng?}]),
// oneOf, manyOf (a list of choices), ref, refs.
// This is the contract with the Dart mappers (see the Phase 14 table).
const SCHEMAS = {
  regions: {
    kind: null,
    fields: {
      tagline: 'text',
      intro: 'text',
      grouping: 'text',
      land: 'paras',
      rivers: 'texts',
      nature: 'texts',
      history: 'steps',
      speech: 'paras',
      facts: 'texts',
      districts: 'districts',
      references: 'strs',
      places: refs('place'),
      crafts: refs('culture'),
      artisans: refs('artisan'),
      stories: refs('story'),
    },
  },
  culture: {
    kind: 'culture',
    titleField: 'title',
    subtitleField: 'location',
    required: ['title'],
    needsReferences: true,
    searchFields: ['title', 'location', 'tags'],
    mainImage: (d) => d.imageUrl,
    hero: (d) => ({ url: d.imageUrl, description: d.imageDescription }),
    fields: {
      category: oneOf(...CATEGORIES),
      featured: 'bool',
      title: 'text',
      thumbUrl: 'url',
      imageUrl: 'url',
      imageDescription: 'text',
      location: 'text',
      tags: 'texts',
      about: 'text',
      history: 'text',
      howItsMade: 'text',
      significance: 'text',
      videoUrl: 'url',
      // YouTube videos, played in YouTube's own player with the channel named.
      watchVideos: 'youtube',
      // A recorded audio guide, and who narrates it.
      audioUrl: 'url',
      narrator: 'text',
      makers: refs('artisan'),
      products: refs('product'),
      places: refs('place'),
      stories: refs('story'),
      references: 'strs',
      // Visit details, for places (category 'places'). Optional.
      bestTime: 'text',
      timings: 'text',
      entry: 'text',
      howToReach: 'text',
      mapQuery: 'str',
      // Only for dances (category 'folkDance'): DANCE_FIELDS. All optional.
      danceType: oneOf(...DANCE_TYPES),
      formation: oneOf(...DANCE_FORMATIONS),
      dancedBy: oneOf(...DANCED_BY),
      inHands: oneOf(...DANCE_HANDS),
      pace: oneOf(...DANCE_PACES),
      danceRegion: oneOf(...REGIONS),
      community: 'text',
      whenDanced: 'text',
      // The taal: beats in one round (2-16), and which of them are clapped.
      taalName: 'text',
      beats: 'int',
      clapBeats: 'ints',
      tempo: 'int',
      steps: 'texts',
      womenWear: 'text',
      menWear: 'text',
      instruments: 'texts',
      // Only for dishes (category 'food'): FOOD_FIELDS. All optional.
      foodType: oneOf(...FOOD_TYPES),
      foodLook: oneOf(...FOOD_LOOKS),
      foodColour: oneOf(...FOOD_COLOURS),
      tastes: manyOf(...FOOD_TASTES),
      cookMethod: oneOf(...FOOD_METHODS),
      foodRegion: oneOf(...REGIONS),
      foodSeason: oneOf(...FOOD_SEASONS),
      foodDiet: oneOf(...FOOD_DIETS),
      otherNames: 'text',
      whenEaten: 'text',
      servedWith: 'texts',
      ingredients: 'amounts',
      serves: 'int',
      makes: 'text',
      prepMinutes: 'int',
      cookMinutes: 'int',
      waitNote: 'text',
      cookSteps: 'texts',
      cookTips: 'texts',
      // Whose measures these are: "Name - https://...".
      recipeFrom: 'str',
      // Only for literature (category 'literature'): LIT_FIELDS. All optional.
      litKind: oneOf(...LIT_KINDS),
      litEra: oneOf(...LIT_ERAS),
      litForms: manyOf(...LIT_FORMS),
      penName: 'text',
      // Years; old ones are often uncertain, so say so in lifeNote.
      bornYear: 'histYear',
      diedYear: 'histYear',
      lifeNote: 'text',
      // When a work came out, an award began or an institution was founded.
      litYear: 'histYear',
      litAuthor: ref('culture'),
      litPeople: refs('culture'),
      notableWorks: 'texts',
      awards: 'texts',
      firstOf: 'text',
      // Famous lines (gu) and their meaning (en). Only text free to quote.
      lines: 'texts',
      readUrl: 'url',
      // Only for festivals (category 'festivals'): FEST_FIELDS. All optional.
      festKind: oneOf(...FEST_KINDS),
      festCalendar: oneOf(...FEST_CALENDARS),
      // The tithi: month, sud (bright half) or vad (dark half), and day 1 to
      // 15 (sud 15 is the full moon, vad 15 the new moon).
      festMonth: oneOf(...GUJ_MONTHS),
      festPaksha: oneOf(...PAKSHAS),
      festTithi: 'int',
      festDays: 'int',
      // Roughly when it falls in the English calendar: months 1 to 12.
      festGregMonths: 'ints',
      festWhen: 'text',
      festFaiths: manyOf(...FAITHS),
      festPeople: 'text',
      festRegions: manyOf(...REGIONS),
      festAllGujarat: 'bool',
      festPlaces: 'texts',
      festRituals: 'texts',
      festFoods: 'texts',
      // Dishes, dances and other festivals to show with it.
      festLinks: refs('culture'),
      festGreeting: 'text',
      festWords: 'texts',
      festTips: 'texts',
      festMotif: oneOf(...FEST_MOTIFS),
      // Only for heritage (category 'heritage'): HER_FIELDS. All optional.
      herKind: oneOf(...HER_KINDS),
      herEra: oneOf(...HER_ERAS),
      herStatus: oneOf(...HER_STATUSES),
      herStatusYear: 'pastYear',
      herBuilt: 'text',
      herBuiltYear: 'pastYear',
      herBuiltBy: 'text',
      herStyle: 'text',
      herMaterial: 'text',
      herCity: 'text',
      herRegion: oneOf(...REGIONS),
      herLat: 'lat',
      herLng: 'lng',
      herFeatures: 'texts',
      herFacts: 'texts',
      herStories: 'texts',
      herTips: 'texts',
      herLinks: refs('culture'),
      herMotif: oneOf(...HER_MOTIFS),
      // Only for local products (category 'localProducts'): LP_FIELDS. All
      // optional. lpGiNo is the GI Registry application number, lpGiYear the
      // year its certificate was issued.
      lpKind: oneOf(...LP_KINDS),
      lpGiNo: 'int',
      lpGiYear: 'pastYear',
      lpGiHolder: 'text',
      lpTown: 'text',
      lpDistrict: 'text',
      lpRegion: oneOf(...REGIONS),
      lpMakers: 'text',
      lpSince: 'text',
      lpMaterials: 'texts',
      lpSteps: 'texts',
      lpSpot: 'texts',
      lpUses: 'texts',
      lpMonths: 'ints',
      lpFacts: 'texts',
      lpBuy: 'texts',
      lpLinks: refs('culture'),
      lpMotif: oneOf(...LP_MOTIFS),
      // Only for places (category 'places'): PL_FIELDS. All optional.
      plKind: oneOf(...PL_KINDS),
      plBadges: manyOf(...PL_BADGES),
      plCity: 'text',
      plDistrict: 'text',
      plRegion: oneOf(...REGIONS),
      plLat: 'lat',
      plLng: 'lng',
      plMonths: 'ints',
      plHeight: 'int',
      plArea: 'num',
      plThings: 'texts',
      plFacts: 'texts',
      plStories: 'texts',
      plTips: 'texts',
      plReach: 'texts',
      plLinks: refs('culture'),
      plMotif: oneOf(...PL_MOTIFS),
      // Only for People & stories (category 'people'): PS_FIELDS. All optional.
      psKind: oneOf(...PS_KINDS),
      psRoles: manyOf(...PS_ROLES),
      psBorn: 'histYear',
      psDied: 'histYear',
      psYearsNote: 'text',
      psBirthplace: 'text',
      psRegion: oneOf(...REGIONS),
      psLegend: 'bool',
      psFacts: 'texts',
      psLegends: 'texts',
      psWorks: 'texts',
      psLinks: refs('culture'),
      psAuthor: ref('culture'),
      psYear: 'histYear',
      psParts: 'int',
    },
  },
  artisans: {
    kind: 'artisan',
    titleField: 'name',
    subtitleField: 'craft',
    required: ['name'],
    needsReferences: true,
    searchFields: ['name', 'location', 'craft'],
    mainImage: (d) => d.photoUrl,
    hero: (d) => ({ url: d.photoUrl, description: d.photoDescription }),
    fields: {
      featured: 'bool',
      name: 'text',
      thumbUrl: 'url',
      photoUrl: 'url',
      photoDescription: 'text',
      location: 'text',
      craft: 'text',
      region: oneOf(...REGIONS),
      yearsActive: 'int',
      generations: 'int',
      about: 'text',
      story: 'text',
      familyTradition: 'text',
      howTheyLearned: 'text',
      gallery: 'images',
      videoUrl: 'url',
      crafts: refs('culture'),
      products: refs('product'),
      // Ways to support: only what the artisan has agreed to share.
      offersVisits: 'bool',
      takesOrders: 'bool',
      shipsIndia: 'bool',
      languages: 'text',
      visitNote: 'text',
      // Selling through the app's shop (only what the maker agreed to).
      acceptsCod: 'bool',
      shippingInr: 'int',
      references: 'strs',
    },
  },
  products: {
    kind: 'product',
    titleField: 'name',
    subtitleField: 'craftCategory',
    required: ['name'],
    needsReferences: true,
    searchFields: ['name', 'location', 'craftCategory'],
    mainImage: (d) => (d.images && d.images[0] ? d.images[0].url : undefined),
    hero: (d) => ({
      url: d.images && d.images[0] ? d.images[0].url : undefined,
      description: d.images && d.images[0] ? d.images[0].description : undefined,
    }),
    fields: {
      name: 'text',
      thumbUrl: 'url',
      images: 'images',
      craftCategory: 'text',
      location: 'text',
      description: 'text',
      materials: 'texts',
      makingProcess: 'text',
      culturalBackground: 'text',
      price: 'text',
      availability: oneOf(...AVAILABILITY),
      artisan: ref('artisan'),
      craft: ref('culture'),
      // The shop: whole rupees set by the maker, pieces in stock.
      sellable: 'bool',
      priceInr: 'int',
      stock: 'count',
      references: 'strs',
    },
  },
  stories: {
    kind: 'story',
    titleField: 'title',
    subtitleField: 'location',
    required: ['title'],
    needsReferences: true,
    searchFields: ['title', 'location'],
    mainImage: (d) => d.imageUrl,
    hero: (d) => ({ url: d.imageUrl, description: d.imageDescription }),
    fields: {
      featured: 'bool',
      title: 'text',
      thumbUrl: 'url',
      imageUrl: 'url',
      imageDescription: 'text',
      location: 'text',
      summary: 'text',
      // One entry a paragraph. Folk tales are long: up to 3000 paragraphs.
      body: 'paras',
      photos: 'images',
      // Folk tales only (ST_FIELDS): the book, its place in it, chapters
      // (titles, and the paragraph number each one starts at, from 1),
      // reading time, the people it is about, and the page the text was
      // copied from.
      stBook: ref('culture'),
      stOrder: 'int',
      stChapters: 'texts',
      stChapterAt: 'ints',
      stMinutes: 'int',
      stPeople: refs('culture'),
      stSource: 'str',
      // A recorded narration of the story, and who reads it.
      audioUrl: 'url',
      narrator: 'text',
      videos: refs('video'),
      crafts: refs('culture'),
      artisans: refs('artisan'),
      places: refs('place'),
      references: 'strs',
    },
  },
  videos: {
    kind: 'video',
    titleField: 'title',
    subtitleField: null,
    required: ['title'],
    needsReferences: true,
    mainImage: (d) => d.posterUrl,
    fields: {
      title: 'text',
      videoUrl: 'url',
      posterUrl: 'url',
      durationSeconds: 'int',
      description: 'text',
      transcript: 'text',
      related: refs('culture', 'artisan', 'story', 'product', 'place'),
      references: 'strs',
    },
  },
  // One dated occurrence of a festival or fair (e.g. Rann Utsav 2026-27).
  // Lunar festivals move every year: add a new event per year, with the
  // dates from an official source in references.
  events: {
    kind: 'event',
    titleField: 'title',
    subtitleField: 'location',
    required: ['title', 'startDate'],
    needsReferences: true,
    searchFields: ['title', 'location'],
    mainImage: (d) => d.imageUrl,
    hero: (d) => ({ url: d.imageUrl, description: d.imageDescription }),
    fields: {
      featured: 'bool',
      title: 'text',
      eventType: oneOf(...EVENT_TYPES),
      startDate: 'date',
      endDate: 'date',
      region: oneOf(...REGIONS),
      location: 'text',
      about: 'text',
      thumbUrl: 'url',
      imageUrl: 'url',
      imageDescription: 'text',
      mapQuery: 'str',
      culture: refs('culture'),
      references: 'strs',
    },
  },
  // A ready-made trip route written by the team from published items.
  // Up to five days; each day lists its stops in order.
  routes: {
    kind: 'route',
    titleField: 'title',
    subtitleField: 'summary',
    required: ['title', 'region', 'day1'],
    needsReferences: false,
    searchFields: ['title', 'summary'],
    mainImage: (d) => d.imageUrl,
    hero: (d) => ({ url: d.imageUrl, description: d.imageDescription }),
    fields: {
      featured: 'bool',
      title: 'text',
      region: oneOf(...REGIONS),
      summary: 'text',
      bestTime: 'text',
      thumbUrl: 'url',
      imageUrl: 'url',
      imageDescription: 'text',
      day1: refs('culture', 'artisan'),
      day2: refs('culture', 'artisan'),
      day3: refs('culture', 'artisan'),
      day4: refs('culture', 'artisan'),
      day5: refs('culture', 'artisan'),
      tips: 'text',
    },
  },
  // A singer, musician or group (mandali, dayro troupe, garba group).
  singers: {
    kind: 'singer',
    titleField: 'name',
    subtitleField: 'place',
    required: ['name'],
    needsReferences: true,
    searchFields: ['name', 'place'],
    mainImage: (d) => d.photoUrl,
    hero: (d) => ({ url: d.photoUrl, description: d.photoDescription }),
    fields: {
      featured: 'bool',
      name: 'text',
      isGroup: 'bool',
      region: oneOf(...REGIONS),
      place: 'text',
      thumbUrl: 'url',
      photoUrl: 'url',
      photoDescription: 'text',
      about: 'text',
      references: 'strs',
    },
  },
  // One recording. Only recordings we may use: rightsNote says why, and is
  // shown in the app's song credits.
  tracks: {
    kind: 'track',
    titleField: 'title',
    required: ['title', 'musicType'],
    requiredToPublish: ['audioUrl', 'rightsNote'],
    needsReferences: true,
    searchFields: ['title', 'album', 'place', 'instruments'],
    mainImage: (d) => d.imageUrl,
    hero: (d) => ({ url: d.imageUrl, description: d.imageDescription }),
    fields: {
      featured: 'bool',
      title: 'text',
      musicType: oneOf(...MUSIC_TYPES),
      occasion: oneOf(...MUSIC_OCCASIONS),
      singers: refs('singer'),
      lyricist: 'text',
      composer: 'text',
      album: 'text',
      releaseYear: 'year',
      recordingYear: 'year',
      traditional: 'bool',
      live: 'bool',
      region: oneOf(...REGIONS),
      place: 'text',
      language: 'text',
      instruments: 'texts',
      thumbUrl: 'url',
      imageUrl: 'url',
      imageDescription: 'text',
      audioUrl: 'url',
      durationSeconds: 'int',
      lyrics: 'text',
      about: 'text',
      culture: refs('culture'),
      rightsNote: 'str',
      downloadable: 'bool',
      references: 'strs',
    },
  },
  // A shop, stall or eating house known for a dish. The owner is named only
  // when a public source names them; never a private phone number.
  stalls: {
    kind: 'stall',
    titleField: 'name',
    subtitleField: 'city',
    required: ['name', 'city'],
    requiredToPublish: ['famousFor'],
    needsReferences: true,
    searchFields: ['name', 'city', 'famousFor'],
    mainImage: (d) => d.imageUrl,
    hero: (d) => ({ url: d.imageUrl, description: d.imageDescription }),
    fields: {
      featured: 'bool',
      name: 'text',
      city: 'text',
      region: oneOf(...REGIONS),
      famousFor: 'text',
      dishes: refs('culture'),
      address: 'text',
      mapQuery: 'str',
      timings: 'text',
      branches: 'text',
      founder: 'text',
      runBy: 'text',
      since: 'founded',
      about: 'text',
      story: 'text',
      thumbUrl: 'url',
      imageUrl: 'url',
      imageDescription: 'text',
      photos: 'images',
      watchVideos: 'youtube',
      references: 'strs',
    },
  },
  // A playlist made by the team, e.g. for Navratri.
  playlists: {
    kind: 'playlist',
    titleField: 'title',
    required: ['title', 'tracks'],
    needsReferences: false,
    mainImage: (d) => d.imageUrl,
    hero: (d) => ({ url: d.imageUrl, description: d.imageDescription }),
    fields: {
      featured: 'bool',
      title: 'text',
      about: 'text',
      occasion: oneOf(...MUSIC_OCCASIONS),
      event: ref('event'),
      tracks: refs('track'),
      thumbUrl: 'url',
      imageUrl: 'url',
      imageDescription: 'text',
    },
  },
};

function refFields(collection) {
  return Object.entries(SCHEMAS[collection].fields)
    .filter(([, t]) => typeof t === 'object' && (t.ref || t.refs))
    .map(([name, t]) => ({ name, many: !!t.refs, kinds: t.refs || t.ref }));
}

module.exports = {
  SCHEMAS, REGIONS, CATEGORIES, EVENT_TYPES, MUSIC_TYPES, MUSIC_OCCASIONS,
  KIND_COLLECTION, DANCE_FIELDS, FOOD_FIELDS, LIT_FIELDS, FEST_FIELDS, HER_FIELDS, PL_FIELDS, LP_FIELDS, PS_FIELDS, ST_FIELDS, GUJ_MONTHS, UNITS, refFields,
};