import { DANCE_FIELDS, FEST_FIELDS, FOOD_FIELDS, HER_FIELDS, LIT_FIELDS, LP_FIELDS, PL_FIELDS, PS_FIELDS, ST_FIELDS, REGIONS, SCHEMAS, UNITS } from '../../admin/src/schema.js';
import { h } from './dom.js';
import { STORAGE_ON, libraryFiles } from './media.js';

const SHORT = new Set(['title', 'name', 'location', 'craft', 'craftCategory', 'price', 'languages', 'narrator',
  'lyricist', 'composer', 'album', 'place', 'language', 'city', 'makes', 'waitNote', 'timings', 'founder', 'runBy']);

/** Friendly names for every field. */
const NAMES = {
  category: 'Explore category', featured: 'Feature on Home', title: 'Title', name: 'Name',
  thumbUrl: 'Thumbnail', imageUrl: 'Main photo', imageDescription: 'Main photo description',
  photoUrl: 'Photo', photoDescription: 'Photo description', posterUrl: 'Poster image',
  location: 'Location', tags: 'Tags', about: 'About', history: 'History', howItsMade: "How it's made",
  significance: 'Cultural significance', videoUrl: 'Video file', watchVideos: 'YouTube videos', audioUrl: 'Audio narration',
  narrator: 'Narrator', makers: 'Artisans who make it', products: 'Products', places: 'Places',
  stories: 'Stories', references: 'Sources', bestTime: 'Best time to go', timings: 'Opening times',
  entry: 'Entry / tickets', howToReach: 'How to reach', mapQuery: 'Maps search text',
  craft: 'Craft', region: 'Region', yearsActive: 'Years practising', generations: 'Generations in the family',
  story: 'Their story', familyTradition: 'Family tradition', howTheyLearned: 'How they learned',
  gallery: 'Photo gallery', crafts: 'Crafts / traditions', offersVisits: 'Welcomes workshop visits',
  takesOrders: 'Takes custom orders', shipsIndia: 'Ships across India', languages: 'Languages spoken',
  visitNote: 'How to visit', images: 'Photos', craftCategory: 'Craft category', description: 'Description',
  materials: 'Materials', makingProcess: 'Making process', culturalBackground: 'Cultural background',
  price: 'Price', availability: 'Availability', sellable: 'For sale in the app', priceInr: 'Price (₹, whole rupees)',
  stock: 'Pieces in stock', acceptsCod: 'Accepts cash on delivery', shippingInr: 'Delivery charge per order (₹)', artisan: 'Artisan', summary: 'Summary', body: 'Paragraphs',
  photos: 'Photos', videos: 'Videos', artisans: 'Artisans', durationSeconds: 'Length (seconds)',
  transcript: 'Transcript', related: 'Related items', eventType: 'Type', startDate: 'Starts',
  endDate: 'Ends', culture: 'Related traditions', intro: 'Introduction', tips: 'Tips from the team',
  musicType: 'Kind of music', occasion: 'When it is heard', singers: 'Singers', lyricist: 'Lyricist',
  composer: 'Composer', album: 'Album', releaseYear: 'Year released', recordingYear: 'Year recorded',
  traditional: 'Traditional song', live: 'Live recording', place: 'Village or town', language: 'Language or dialect',
  instruments: 'Instruments', lyrics: 'Lyrics', rightsNote: 'Permission to play it', downloadable: 'Users may download it',
  isGroup: 'Group, not one person', tracks: 'Songs', event: 'Festival',
  danceType: 'Kind of dance', formation: 'How the dancers stand', dancedBy: 'Who dances',
  inHands: 'In their hands', pace: 'Pace', danceRegion: 'Region it comes from', community: 'Community',
  whenDanced: 'When it is danced', taalName: 'Name of the taal', beats: 'Beats in one round',
  clapBeats: 'Clapped beats', tempo: 'Speed (beats a minute)', steps: 'Steps, in order',
  womenWear: 'What women wear', menWear: 'What men wear',
  foodType: 'Part of the meal', foodLook: 'Shape the app draws', foodColour: 'Colour the app draws',
  tastes: 'Taste', cookMethod: 'How it is cooked', foodRegion: 'Region it comes from', foodSeason: 'Season',
  foodDiet: 'Vegetarian or not', otherNames: 'Other names', whenEaten: 'When it is eaten',
  servedWith: 'Eaten with', ingredients: 'Ingredients', cookSteps: 'How to make it, in order',
  serves: 'Serves (people)', makes: 'Makes', prepMinutes: 'Preparing (minutes)', cookMinutes: 'Cooking (minutes)',
  waitNote: 'Soaking or resting', cookTips: 'Tips', recipeFrom: 'Whose measures',
  litKind: 'What this is', litEra: 'Age of literature', litForms: 'Forms', penName: 'Pen name',
  bornYear: 'Born (year)', diedYear: 'Died (year)', lifeNote: 'About the dates', litYear: 'Year',
  litAuthor: 'Written by', litPeople: 'Writers linked', notableWorks: 'Known works', awards: 'Awards',
  firstOf: 'A first in Gujarati', lines: 'Famous lines', readUrl: 'Read it free online',
  festKind: 'What kind of day', festCalendar: 'Calendar', festMonth: 'Gujarati month', festPaksha: 'Half of the month',
  festTithi: 'Tithi (1 to 15)', festDays: 'How many days', festGregMonths: 'English months (1 to 12)',
  festWhen: 'When, in words', festFaiths: 'Faiths', festPeople: 'Who keeps it', festRegions: 'Regions',
  festAllGujarat: 'Kept all over Gujarat', festPlaces: 'Where to see it', festRituals: 'What people do, in order',
  festFoods: 'Festival food', festLinks: 'Dishes, dances and festivals linked', festGreeting: 'Greeting',
  festWords: 'Words to know', festTips: 'Tips for visitors', festMotif: 'Picture on the card',
  herKind: 'What this is', herEra: 'Age it was built in', herStatus: 'Protected as',
  herStatusYear: 'Listed in (year)', herBuilt: 'When built, in words', herBuiltYear: 'Built in (year, CE)',
  herBuiltBy: 'Built by', herStyle: 'Style', herMaterial: 'Built of', herCity: 'Town or city', herRegion: 'Region',
  herLat: 'Latitude', herLng: 'Longitude', herFeatures: 'What to see', herFacts: 'Did you know',
  herStories: 'Legends and stories', herTips: 'Tips for visitors', herLinks: 'Places, crafts and festivals linked',
  herMotif: 'Picture on the card',
  plKind: 'What kind of place', plBadges: 'Protected or holy as', plCity: 'Town or area', plDistrict: 'District',
  plRegion: 'Region', plLat: 'Latitude', plLng: 'Longitude', plMonths: 'Best months to go',
  plHeight: 'Height (metres)', plArea: 'Area (km²)', plThings: 'What to see and do', plFacts: 'Did you know',
  plStories: 'Legends and stories', plTips: 'Tips for visitors', plReach: 'How to get there',
  plLinks: 'Places, heritage and festivals linked', plMotif: 'Picture on the card',
  lpKind: 'What kind of product', lpGiNo: 'GI application number', lpGiYear: 'GI certificate year',
  lpGiHolder: 'GI held by', lpTown: 'Made or grown in', lpDistrict: 'District', lpRegion: 'Region',
  lpMakers: 'Who makes it', lpSince: 'How old the tradition is, in words', lpMaterials: 'Made of',
  lpSteps: 'How it is made, in order', lpSpot: 'How to tell the real one', lpUses: 'Uses',
  lpMonths: 'Months in season (produce)', lpFacts: 'Did you know', lpBuy: 'Where to buy or see it',
  lpLinks: 'Crafts, places, foods and festivals linked', lpMotif: 'Picture on the card',
  psKind: 'Person or book', psRoles: 'Remembered for', psBorn: 'Born (year)', psDied: 'Died (year)',
  psYearsNote: 'About the years', psBirthplace: 'Born in', psRegion: 'Region', psLegend: 'A figure of legend',
  psFacts: 'Did you know', psLegends: 'Legends told about them', psWorks: 'What they did',
  psLinks: 'Writers, places and heritage linked', psAuthor: 'Collected or written by (Literature page)',
  psYear: 'First published (year)', psParts: 'Number of parts',
  stBook: 'From the book', stOrder: 'Place in the book', stChapters: 'Chapter titles',
  stChapterAt: 'Paragraph each chapter starts at', stMinutes: 'Reading time (minutes)',
  stPeople: 'People the story is about', stSource: 'Copied word for word from (page)',
  city: 'Town or city', famousFor: 'Famous for', dishes: 'Dishes to eat here', address: 'Address', branches: 'Branches',
  founder: 'Who started it', runBy: 'Who runs it today', since: 'Since (year)',
  day1: 'Day 1', day2: 'Day 2', day3: 'Day 3', day4: 'Day 4', day5: 'Day 5',
};

const HINTS = {
  psYearsNote: 'Say so when the years are traditional, disputed or only roughly known.',
  psLegend: 'Tick for heroes of folk tales whose life comes from tradition, not records.',
  stChapterAt: 'One number per line, in order: the paragraph (counting from 1) where each chapter starts.',
  stSource: 'The Wikisource page, so a reader can check the text against the original.',
  body: 'One paragraph a line block. Copy the story whole and word for word; never shorten it.',
  featured: "Tick to show this on the app's Home screen.",
  category: 'Decides which Explore category lists it. Places get a "Plan your visit" card.',
  references: 'One per line. Required to publish: where this information came from.',
  imageDescription: 'Required when there is a main photo (read aloud by screen readers).',
  photoDescription: 'Required when there is a photo (read aloud by screen readers).',
  price: 'Exactly as the artisan states it, or leave empty. For the shop, use "Price (₹)" below.',
  sellable: 'Tick only when the maker has agreed to sell this item through the app and takes orders. It needs a price and the maker.',
  priceInr: 'The price the maker set, in whole rupees. Orders are checked against it.',
  stock: 'Leave empty if made to order or not counted. 0 shows "Sold out". Lower it as pieces sell.',
  acceptsCod: 'Tick only if the maker agreed to take cash when the parcel arrives.',
  shippingInr: 'One flat charge for each order from this maker. Leave empty for free delivery.',
  tags: 'One per line: ગુજરાતી | English (English optional).',
  startDate: 'From an official source for this year; lunar festivals move every year.',
  endDate: 'Leave empty for a one-day event.',
  mapQuery: 'What to search in Maps, e.g. "Dhordo, Kutch, Gujarat". Optional.',
  audioUrl: 'A recorded narration (.mp3 / .m4a), chosen from the library or linked. Use recordings you have the rights to.',
  narrator: 'Who reads it, e.g. the artisan, or a team member.',
  offersVisits: 'Tick only if the artisan agreed to visitors at their workshop.',
  takesOrders: 'Tick only if the artisan agreed to take custom orders.',
  shipsIndia: 'Tick only if the artisan sends pieces across India.',
  languages: 'Languages the artisan speaks, e.g. "ગુજરાતી, હિન્દી".',
  visitNote: 'How to visit, in the artisan\'s words, e.g. "Call a day ahead; mornings only".',
  videoUrl: 'A direct link to a video file (.mp4). Web pages are refused.',
  summary: 'One or two sentences shown on cards.',
  tips: 'Practical advice for the whole route. Optional.',
  day1: 'Stops in visiting order. Only published items (or items verified together with this route).',
  rightsNote: 'Required to publish, and shown in the app. Why may we play this recording? e.g. "Recorded by our team, 12 March 2026, with the singer\'s written permission".',
  downloadable: 'Tick only if the permission covers downloads, not just streaming.',
  lyrics: 'Only if we may show the words. To make lines follow the song, start each with its time: [00:12.50] first line.',
  releaseYear: 'Only if a source says so. Leave empty when unsure.',
  recordingYear: 'When this recording was made.',
  traditional: 'Tick when no single author is known.',
  instruments: 'One per line: ગુજરાતી | English (English optional).',
  durationSeconds: 'Filled in by itself when you choose or link a recording.',
  danceType: 'The app draws the dance from these choices when there is no photo, so choose only what a source says.',
  danceRegion: 'Leave empty for a dance of all Gujarat.',
  community: 'Only as the community is named in your source.',
  beats: 'Matra in one round, 2 to 16. Leave empty when sources disagree.',
  clapBeats: 'Which beats have a clap or a strike: numbers with commas, counted from 1. Leave empty when unsure.',
  tempo: '40 to 240. The practice page starts at this speed.',
  steps: 'One step per line: ગુજરાતી | English (English optional). The app numbers them.',
  foodLook: 'Used only until there is a photo.',
  foodRegion: 'Leave empty for a dish of all Gujarat. Never guess: choose only what a source says.',
  foodSeason: 'Leave empty when it is made all year.',
  otherNames: 'Names used in other places or languages.',
  whenEaten: 'Festival, time of day or occasion, as your source says.',
  servedWith: 'One per line: ગુજરાતી | English (English optional).',
  ingredients: 'Leave the amount empty for "to taste". Give a part (e.g. "For the tempering") to start a new group.',
  serves: 'As the recipe says. The app works out amounts for more or fewer people.',
  makes: 'e.g. "૧૨ નંગ". Use when the recipe gives pieces, not people.',
  waitNote: 'e.g. "Soak 4 hours, ferment overnight". Not counted in the minutes.',
  cookTips: 'One per line: ગુજરાતી | English (English optional).',
  recipeFrom: 'Name and link of the recipe the amounts come from, e.g. "Hebbar\'s Kitchen - https://…". Shown in the app.',
  litKind: 'Writer, work, form, age of literature, award or institution: decides how the app shows it.',
  litForms: 'For a writer, what they wrote. For a work, its form first. For a form page, the form it describes.',
  lifeNote: 'Say in words when dates are uncertain or disputed, e.g. "c. 1414–1481; sources differ".',
  litYear: 'When the work came out, the award began or the institution was founded.',
  litAuthor: 'Only for works: the writer\'s page.',
  litPeople: 'For an age, form, award or institution: the writers it is linked to.',
  herBuilt: 'As sources say it: "1063", "15th century", "c. 2650 BCE".',
  herBuiltYear: 'Only a year the sources give; leave empty for BCE sites and guesses.',
  herLat: 'Degrees north, e.g. 23.8589. Copy from the Wikipedia article or Google Maps.',
  herLng: 'Degrees east, e.g. 72.1016.',
  herStories: 'Tell a legend as a legend, and say who tells it.',
  plBadges: 'Only what an official or cited source says (for example Ramsar, Blue Flag).',
  plMonths: 'Numbers 1 (January) to 12 (December), one per line. Only months a source names.',
  plLat: 'Degrees north, e.g. 22.2367. Copy from the Wikipedia article or Google Maps.',
  plLng: 'Degrees east, e.g. 68.9592.',
  plArea: 'Square kilometres; decimals allowed (1,200 hectares = 12).',
  plStories: 'Tell a legend as a legend, and say who tells it.',
  plReach: 'One way per line: rail, road, air, with the distance the source gives.',
  festMonth: 'Amant months: the Gujarati year starts on Kartak sud 1, the day after Diwali. Leave empty for festivals on English, Hijri or Parsi dates.',
  festTithi: 'Day of the half-month: sud 15 is the full moon (punam), vad 15 the new moon (amas).',
  festGregMonths: 'Roughly when it falls, as month numbers, e.g. "10, 11" for Diwali. Used to sort the year.',
  festWhen: 'Only when the tithi does not say it all, e.g. "third day after Holi" or "1 to 13 January".',
  festAllGujarat: 'On for festivals kept everywhere; then leave Regions empty.',
  festRituals: 'One per line: ગુજરાતી | English. Shown as steps.',
  festLinks: 'Food and dance pages, or other festivals, by their ids.',
  festWords: 'One per line, e.g. "માંજો — દોરી | manjo: kite string".',
  notableWorks: 'One per line, with the year, e.g. "સરસ્વતીચંદ્ર (1887–1901) | Saraswatichandra".',
  firstOf: 'Only if sources call it a first, e.g. "the first original Gujarati novel".',
  lines: 'Gujarati line, then its meaning in English. Only from works free to quote (writer died 60+ years ago).',
  readUrl: 'A free and lawful full text, e.g. Gujarati Wikisource.',
  famousFor: 'Required to publish. One short line, e.g. "Vati dal khaman".',
  dishes: 'The stall then appears on the pages of these dishes.',
  address: 'As a public source gives it.',
  timings: 'Only if a source says. Timings change, and the app says so.',
  founder: 'Only a name that a public source gives. Never a private phone number.',
  runBy: 'Only a name that a public source gives.',
  since: 'Only if a source says. Leave empty when sources disagree, and write it in the story.',
  cookSteps: 'One step per line, in your own words: ગુજરાતી | English (English optional). The app numbers them.',
  event: 'In the three weeks before this festival the playlist moves to the top.',
};

/** Where a field means something different for one kind of item. */
const BY_COL = {
  tracks: {
    names: { featured: 'Recommended by the team', about: 'Meaning and story', audioUrl: 'Recording', imageUrl: 'Cover photo', imageDescription: 'Cover photo description' },
    hints: { audioUrl: 'An .mp3, .m4a or .ogg file. Only recordings we have permission to use.', featured: 'Marks a song the team recommends.' },
  },
  regions: {
    names: {
      tagline: 'One line about the region', grouping: 'Which districts, and why', land: 'The land (paragraphs)',
      rivers: 'Rivers', nature: 'Wildlife and protected areas', history: 'Through the ages (timeline)',
      speech: 'Language and dialects (paragraphs)', facts: 'Did you know', districts: 'Districts',
      places: 'Places to show first', crafts: 'Traditions to show first',
    },
    hints: {
      grouping: 'Gujarat has no official regions. Say which districts this page counts, and that the grouping is customary.',
      history: 'Oldest first. Each step: when (e.g. "c. 940–1244"), then what happened, from a source.',
      districts: 'Name, headquarters, date formed, area (km²) and 2011 Census population, from a source. The map point is the headquarters town.',
      places: 'Optional. The page already lists every published place, heritage site, festival and craft of this region.',
      references: 'One link per line. Every fact on the page must come from one of these.',
    },
  },
  stalls: {
    names: { featured: 'Show first', name: 'Name of the stall or shop', story: 'Its story' },
    hints: { featured: 'Shows this stall before the others.' },
  },
  singers: { names: { featured: 'Show first' }, hints: { featured: 'Shows this singer first on the Music page.' } },
  playlists: {
    names: { featured: 'Show first', imageUrl: 'Cover photo', imageDescription: 'Cover photo description' },
    hints: { featured: 'Shows this playlist before the others.', tracks: 'In playing order. Only published songs (or songs verified together with this playlist).' },
  },
};

/** Which part of the form each field sits in. */
const GROUPS = [
  ['Basics', ['category', 'eventType', 'featured', 'title', 'name', 'region', 'startDate', 'endDate',
    'location', 'craft', 'craftCategory', 'availability', 'price', 'summary', 'yearsActive', 'generations', 'musicType', 'isGroup',
    'singers', 'tracks', 'occasion', 'event', 'city', 'famousFor']],
  ['The stall', ['dishes', 'address', 'mapQuery', 'timings', 'branches', 'founder', 'runBy', 'since'], 'stalls'],
  ['Dance details', DANCE_FIELDS, 'culture'],
  ['Food details', FOOD_FIELDS, 'culture'],
  ['Literature details', LIT_FIELDS, 'culture'],
  ['Festival details', FEST_FIELDS, 'culture'],
  ['Heritage details', HER_FIELDS, 'culture'],
  ['Place details', PL_FIELDS, 'culture'],
  ['Product details', LP_FIELDS, 'culture'],
  ['Person or book', PS_FIELDS, 'culture'],
  ['Folk tale', ST_FIELDS, 'stories'],
  ['About the region', ['tagline', 'intro', 'grouping', 'land', 'rivers', 'nature', 'history', 'speech', 'facts'], 'regions'],
  ['Districts', ['districts'], 'regions'],
  ['Recording and permission', ['audioUrl', 'durationSeconds', 'rightsNote', 'downloadable'], 'tracks'],
  ['Song details', ['album', 'releaseYear', 'recordingYear', 'traditional', 'live', 'lyricist', 'composer',
    'place', 'language', 'instruments', 'lyrics']],
  ['Route', ['day1', 'day2', 'day3', 'day4', 'day5', 'tips']],
  ['Writing', ['intro', 'about', 'description', 'history', 'howItsMade', 'significance', 'story',
    'familyTradition', 'howTheyLearned', 'body', 'materials', 'makingProcess', 'culturalBackground',
    'transcript', 'tags']],
  ['Photos, video and audio', ['imageUrl', 'imageDescription', 'photoUrl', 'photoDescription', 'posterUrl',
    'images', 'gallery', 'photos', 'watchVideos', 'videoUrl', 'durationSeconds', 'audioUrl', 'narrator']],
  ['Selling in the app', ['sellable', 'priceInr', 'stock', 'acceptsCod', 'shippingInr']],
  ['Visiting', ['bestTime', 'timings', 'entry', 'howToReach', 'mapQuery', 'offersVisits', 'takesOrders',
    'shipsIndia', 'languages', 'visitNote']],
  ['Linked items', ['makers', 'artisan', 'craft', 'crafts', 'products', 'places', 'stories', 'videos',
    'artisans', 'culture', 'related']],
  ['Sources', ['references']],
];

const KIND_NAME = {
  culture: 'tradition / place', artisan: 'artisan', product: 'product', story: 'story',
  video: 'video', place: 'place', event: 'festival', route: 'route',
  singer: 'singer', track: 'song', playlist: 'playlist', stall: 'food stall',
};

export const fieldLabel = (n) => NAMES[n] || n.replace(/([A-Z])/g, ' $1').replace(/^./, (c) => c.toUpperCase());
const lines = (s) => s.split('\n').map((x) => x.trim()).filter(Boolean);

function textW(name) {
  const mk = (ph, lang) => {
    const el = SHORT.has(name)
      ? h('input', { type: 'text', placeholder: ph, lang })
      : h('textarea', { rows: 4, placeholder: ph, lang });
    return el;
  };
  const gu = mk('ગુજરાતીમાં લખો (required)', 'gu');
  const en = mk('English (optional)', 'en');
  return {
    el: h('div', { class: 'pair' },
      h('div', { class: 'langbox' }, h('span', { class: 'lang' }, 'ગુજરાતી'), gu),
      h('div', { class: 'langbox' }, h('span', { class: 'lang' }, 'English'), en)),
    get() {
      const g = gu.value.trim();
      const e = en.value.trim();
      if (!g && !e) return undefined;
      const out = { gu: g };
      if (e) out.en = e;
      return out;
    },
    set(v) {
      gu.value = v.gu || '';
      en.value = v.en || '';
    },
  };
}

function linesW(isTexts) {
  const ta = h('textarea', {
    rows: 4,
    placeholder: isTexts ? 'One per line: ગુજરાતી | English' : 'One per line',
  });
  return {
    el: ta,
    get() {
      const items = lines(ta.value);
      if (!items.length) return undefined;
      if (!isTexts) return items;
      return items.map((l) => {
        const [g, ...rest] = l.split('|');
        const out = { gu: g.trim() };
        const e = rest.join('|').trim();
        if (e) out.en = e;
        return out;
      });
    },
    set(v) {
      ta.value = (v || []).map((t) => (isTexts ? (t.en ? `${t.gu} | ${t.en}` : t.gu) : t)).join('\n');
    },
  };
}

/** Lists the media library under the field, to pick from. */
function libraryButton(kind, onUrl, status, list) {
  return h('button', {
    type: 'button',
    class: 'btn small ghost',
    onclick: async () => {
      if (list.childElementCount) { list.replaceChildren(); return; }
      status.className = 'hint';
      status.textContent = 'Opening the library…';
      try {
        const files = await libraryFiles(kind);
        status.textContent = files.length ? '' : 'The library is empty. Put files in media/inbox on the main computer and run "Add songs" in tools/media.';
        list.replaceChildren(...files.map((f) => h('button', {
          type: 'button',
          class: 'libitem',
          onclick: () => { onUrl(f.url); list.replaceChildren(); },
        }, kind === 'image' && h('img', { src: f.url, alt: '', loading: 'lazy' }),
        h('span', {}, f.name), h('small', {}, `${(f.bytes / 1048576).toFixed(1)} MB · ${f.added || ''}`))));
      } catch (e) {
        status.className = 'hint err';
        status.textContent = e.message;
      }
    },
  }, kind === 'audio' ? '♪ Choose a recording' : '▣ Choose a photo');
}

function uploadButton(kind, ctx, onUrl, status) {
  if (!STORAGE_ON) return '';
  return h('button', {
    type: 'button',
    class: 'btn small ghost',
    onclick: async () => {
      status.className = 'hint';
      try {
        status.textContent = 'Choosing…';
        const url = await ctx.upload(kind, (p) => { status.textContent = `Uploading ${p}%`; });
        if (url) {
          onUrl(url);
          status.textContent = 'Uploaded (private until a verifier publishes it).';
        } else {
          status.textContent = '';
        }
      } catch (e) {
        status.className = 'hint err';
        status.textContent = e.message;
      }
    },
  }, kind === 'video' ? '⬆ Upload MP4' : kind === 'audio' ? '⬆ Upload audio' : '⬆ Upload image');
}

const isImageField = (name) => !['videoUrl', 'audioUrl'].includes(name);

/** A photo preview that follows the link typed above it. */
function preview() {
  const img = h('img', { class: 'preview hidden', alt: '' });
  img.onerror = () => img.classList.add('hidden');
  img.onload = () => img.classList.remove('hidden');
  return {
    el: img,
    show(url) {
      if (/^https:\/\//.test(url || '')) img.src = url;
      else { img.removeAttribute('src'); img.classList.add('hidden'); }
    },
  };
}

function urlW(name, ctx) {
  const kind = name === 'videoUrl' ? 'video' : name === 'audioUrl' ? 'audio' : 'image';
  const input = h('input', { type: 'url', placeholder: kind === 'video' && !STORAGE_ON ? 'https://….mp4' : STORAGE_ON ? 'https://… or upload a file' : 'https://… or choose from the library' });
  const list = h('div', { class: 'liblist' });
  const status = h('span', { class: 'hint' });
  const pv = isImageField(name) ? preview() : null;
  const player = kind === 'audio' ? h('audio', { class: 'preview hidden', controls: true, preload: 'metadata' }) : null;
  if (player) {
    player.onerror = () => player.classList.add('hidden');
    player.onloadedmetadata = () => {
      player.classList.remove('hidden');
      if (Number.isFinite(player.duration)) ctx.onLength(Math.round(player.duration));
    };
  }
  const show = (u) => {
    if (pv) pv.show(u);
    if (!player) return;
    if (/^https:\/\//.test(u || '')) player.src = u;
    else { player.removeAttribute('src'); player.classList.add('hidden'); }
  };
  const setUrl = (u) => { input.value = u; show(u); };
  input.addEventListener('change', () => show(input.value.trim()));
  return {
    el: h('div', {},
      h('div', { class: 'row' }, input, kind !== 'video' && libraryButton(kind, setUrl, status, list), uploadButton(kind, ctx, setUrl, status)),
      status, list, pv && pv.el, player),
    get: () => input.value.trim() || undefined,
    set: (v) => setUrl(v || ''),
  };
}

function imagesW(ctx) {
  const box = h('div', { class: 'images' });
  const rows = [];
  const add = (v = {}) => {
    const url = h('input', { type: 'url', placeholder: 'https://… or choose from the library' });
    const dg = h('input', { type: 'text', placeholder: 'વર્ણન ગુજરાતીમાં' });
    const de = h('input', { type: 'text', placeholder: 'Description in English' });
    const status = h('span', { class: 'hint' });
    const list = h('div', { class: 'liblist' });
    const pv = preview();
    url.addEventListener('change', () => pv.show(url.value.trim()));
    const row = { url, dg, de };
    const el = h('div', { class: 'imgrow' },
      pv.el,
      h('div', {},
        url,
        h('div', { class: 'row' }, dg, de),
        h('div', { class: 'row' },
          libraryButton('image', (u) => { url.value = u; pv.show(u); }, status, list),
          uploadButton('image', ctx, (u) => { url.value = u; pv.show(u); }, status),
          h('button', {
            type: 'button',
            class: 'btn small ghost danger',
            onclick: () => { rows.splice(rows.indexOf(row), 1); el.remove(); },
          }, 'Remove'),
          status),
        list));
    url.value = v.url || '';
    pv.show(url.value);
    dg.value = (v.description && v.description.gu) || '';
    de.value = (v.description && v.description.en) || '';
    rows.push(row);
    box.append(el);
  };
  return {
    el: h('div', {}, box, h('button', { type: 'button', class: 'btn small ghost', onclick: () => add() }, '+ Add photo')),
    get() {
      const out = rows.map((r) => {
        const u = r.url.value.trim();
        const g = r.dg.value.trim();
        const e = r.de.value.trim();
        if (!u && !g && !e) return null;
        const o = { url: u };
        if (g || e) {
          o.description = { gu: g };
          if (e) o.description.en = e;
        }
        return o;
      }).filter(Boolean);
      return out.length ? out : undefined;
    },
    set(v) { (v || []).forEach(add); },
  };
}

function intW(isYear, from = 1900) {
  const input = h('input', isYear
    ? { type: 'number', min: String(from), max: String(new Date().getFullYear()), step: '1', placeholder: 'e.g. 1998' }
    : { type: 'number', min: from === 0 ? '0' : '1', step: '1' });
  return {
    el: input,
    get: () => (input.value === '' ? undefined : Number(input.value)),
    set: (v) => { input.value = v ?? ''; },
  };
}

/** Degrees, with decimals. */
function degW() {
  const input = h('input', { type: 'number', step: 'any', placeholder: 'e.g. 23.0225' });
  return {
    el: input,
    get: () => (input.value === '' ? undefined : Number(input.value)),
    set: (v) => { input.value = v ?? ''; },
  };
}

/** YouTube videos: the link, whose channel it is, and an optional title. */
function youtubeW() {
  const box = h('div', { class: 'images' });
  const rows = [];
  const add = (v = {}) => {
    const url = h('input', { type: 'url', placeholder: 'https://www.youtube.com/watch?v=…' });
    const by = h('input', { type: 'text', placeholder: 'Channel name, as on YouTube' });
    const gu = h('input', { type: 'text', placeholder: 'શીર્ષક ગુજરાતીમાં (જરૂર હોય તો)' });
    const en = h('input', { type: 'text', placeholder: 'Title in English' });
    const row = { url, by, gu, en };
    const el = h('div', { class: 'imgrow' }, h('div', {},
      url, by,
      h('div', { class: 'row' }, gu, en),
      h('div', { class: 'row' }, h('button', {
        type: 'button',
        class: 'btn small ghost danger',
        onclick: () => { rows.splice(rows.indexOf(row), 1); el.remove(); },
      }, 'Remove'))));
    url.value = v.url || '';
    by.value = v.by || '';
    gu.value = (v.title && v.title.gu) || '';
    en.value = (v.title && v.title.en) || '';
    rows.push(row);
    box.append(el);
  };
  return {
    el: h('div', {}, box, h('button', { type: 'button', class: 'btn small ghost', onclick: () => add() }, '+ Add a YouTube video')),
    hint: 'Plays in YouTube’s own player. The best video first.',
    get() {
      const out = rows.filter((r) => [r.url, r.by, r.gu, r.en].some((i) => i.value.trim())).map((r) => {
        const v = { url: r.url.value.trim(), by: r.by.value.trim() };
        const gu = r.gu.value.trim();
        const en = r.en.value.trim();
        if (gu || en) v.title = en ? { gu, en } : { gu };
        return v;
      });
      return out.length ? out : undefined;
    },
    set(list) {
      rows.length = 0;
      box.replaceChildren();
      for (const v of list || []) add(v);
    },
  };
}

/** Ingredients: name, how much, and optionally which part of the recipe. */
/** A timeline: when, then what happened, in both languages. */
function stepsW() {
  const box = h('div', { class: 'images' });
  const rows = [];
  const add = (v = {}) => {
    const wg = h('input', { type: 'text', placeholder: 'ક્યારે, દા.ત. ઈ.સ. ૯૪૦–૧૨૪૪' });
    const we = h('input', { type: 'text', placeholder: 'When, e.g. c. 940–1244' });
    const gu = h('textarea', { rows: 2, placeholder: 'શું થયું (ગુજરાતી)' });
    const en = h('textarea', { rows: 2, placeholder: 'What happened (English)' });
    const row = { wg, we, gu, en };
    const el = h('div', { class: 'imgrow' }, h('div', {},
      h('div', { class: 'row' }, wg, we),
      h('div', { class: 'row' }, gu, en, h('button', {
        type: 'button',
        class: 'btn small ghost danger',
        onclick: () => { rows.splice(rows.indexOf(row), 1); el.remove(); },
      }, 'Remove'))));
    wg.value = (v.when && v.when.gu) || '';
    we.value = (v.when && v.when.en) || '';
    gu.value = v.gu || '';
    en.value = v.en || '';
    rows.push(row);
    box.append(el);
  };
  return {
    el: h('div', {}, box, h('button', { type: 'button', class: 'btn small ghost', onclick: () => add() }, '+ Add a step')),
    get() {
      const out = rows.filter((r) => [r.wg, r.we, r.gu, r.en].some((i) => i.value.trim())).map((r) => {
        const v = { gu: r.gu.value.trim(), when: { gu: r.wg.value.trim() } };
        if (r.en.value.trim()) v.en = r.en.value.trim();
        if (r.we.value.trim()) v.when.en = r.we.value.trim();
        return v;
      });
      return out.length ? out : undefined;
    },
    set(v) { box.replaceChildren(); rows.length = 0; (v || []).forEach(add); },
  };
}

/** Districts: name, headquarters, date formed, size and map point. */
function districtsW() {
  const box = h('div', { class: 'images' });
  const rows = [];
  const num = (ph, step = '1') => h('input', { type: 'number', min: '0', step, placeholder: ph });
  const add = (v = {}) => {
    const gu = h('input', { type: 'text', placeholder: 'જિલ્લો, દા.ત. કચ્છ' });
    const en = h('input', { type: 'text', placeholder: 'District, e.g. Kutch' });
    const hg = h('input', { type: 'text', placeholder: 'મુખ્ય મથક, દા.ત. ભુજ' });
    const he = h('input', { type: 'text', placeholder: 'Headquarters, e.g. Bhuj' });
    const formed = h('input', { type: 'date', title: 'Date formed' });
    const area = num('Area, km²');
    const people = num('People, 2011 Census');
    const lat = num('Map: latitude', 'any');
    const lng = num('Map: longitude', 'any');
    const row = { gu, en, hg, he, formed, area, people, lat, lng };
    const el = h('div', { class: 'imgrow' }, h('div', {},
      h('div', { class: 'row' }, gu, en),
      h('div', { class: 'row' }, hg, he, formed),
      h('div', { class: 'row' }, area, people, lat, lng, h('button', {
        type: 'button',
        class: 'btn small ghost danger',
        onclick: () => { rows.splice(rows.indexOf(row), 1); el.remove(); },
      }, 'Remove'))));
    gu.value = v.gu || '';
    en.value = v.en || '';
    hg.value = (v.hq && v.hq.gu) || '';
    he.value = (v.hq && v.hq.en) || '';
    formed.value = v.formed || '';
    area.value = v.areaKm2 ?? '';
    people.value = v.people2011 ?? '';
    lat.value = v.lat ?? '';
    lng.value = v.lng ?? '';
    rows.push(row);
    box.append(el);
  };
  return {
    el: h('div', {}, box, h('button', { type: 'button', class: 'btn small ghost', onclick: () => add() }, '+ Add a district')),
    get() {
      const out = rows.filter((r) => [r.gu, r.en].some((i) => i.value.trim())).map((r) => {
        const v = { gu: r.gu.value.trim() };
        if (r.en.value.trim()) v.en = r.en.value.trim();
        if (r.hg.value.trim()) v.hq = r.he.value.trim() ? { gu: r.hg.value.trim(), en: r.he.value.trim() } : { gu: r.hg.value.trim() };
        if (r.formed.value) v.formed = r.formed.value;
        if (r.area.value !== '') v.areaKm2 = Number(r.area.value);
        if (r.people.value !== '') v.people2011 = Number(r.people.value);
        if (r.lat.value !== '' && r.lng.value !== '') { v.lat = Number(r.lat.value); v.lng = Number(r.lng.value); }
        return v;
      });
      return out.length ? out : undefined;
    },
    set(v) { box.replaceChildren(); rows.length = 0; (v || []).forEach(add); },
  };
}

function amountsW() {
  const box = h('div', { class: 'images' });
  const rows = [];
  const add = (v = {}) => {
    const gu = h('input', { type: 'text', placeholder: 'સામગ્રી ગુજરાતીમાં' });
    const en = h('input', { type: 'text', placeholder: 'Ingredient in English' });
    const qty = h('input', { type: 'number', min: '0', step: 'any', placeholder: 'How much' });
    const qtyTo = h('input', { type: 'number', min: '0', step: 'any', placeholder: 'to (optional)' });
    const unit = h('select', {}, h('option', { value: '' }, '(number only)'), ...UNITS.map((u) => h('option', { value: u }, u)));
    const pg = h('input', { type: 'text', placeholder: 'ભાગ, દા.ત. વઘાર માટે' });
    const pe = h('input', { type: 'text', placeholder: 'Part, e.g. For the tempering' });
    const row = { gu, en, qty, qtyTo, unit, pg, pe };
    const el = h('div', { class: 'imgrow' }, h('div', {},
      h('div', { class: 'row' }, gu, en),
      h('div', { class: 'row' }, qty, qtyTo, unit),
      h('div', { class: 'row' }, pg, pe, h('button', {
        type: 'button',
        class: 'btn small ghost danger',
        onclick: () => { rows.splice(rows.indexOf(row), 1); el.remove(); },
      }, 'Remove'))));
    gu.value = v.gu || '';
    en.value = v.en || '';
    qty.value = v.qty ?? '';
    qtyTo.value = v.qtyTo ?? '';
    unit.value = v.unit || '';
    pg.value = (v.part && v.part.gu) || '';
    pe.value = (v.part && v.part.en) || '';
    rows.push(row);
    box.append(el);
  };
  return {
    el: h('div', {}, box, h('button', { type: 'button', class: 'btn small ghost', onclick: () => add() }, '+ Add an ingredient')),
    get() {
      const out = rows.filter((r) => [r.gu, r.en, r.qty].some((i) => i.value.trim())).map((r) => {
        const v = { gu: r.gu.value.trim() };
        if (r.en.value.trim()) v.en = r.en.value.trim();
        if (r.qty.value !== '') v.qty = Number(r.qty.value);
        if (r.qtyTo.value !== '') v.qtyTo = Number(r.qtyTo.value);
        if (r.unit.value) v.unit = r.unit.value;
        const gu = r.pg.value.trim();
        const en = r.pe.value.trim();
        if (gu || en) v.part = en ? { gu, en } : { gu };
        return v;
      });
      return out.length ? out : undefined;
    },
    set(list) {
      rows.length = 0;
      box.replaceChildren();
      for (const v of list || []) add(v);
    },
  };
}

function intsW() {
  const input = h('input', { type: 'text', inputmode: 'numeric', placeholder: 'Numbers with commas' });
  return {
    el: input,
    get() {
      const parts = input.value.split(/[\s,]+/).filter(Boolean);
      if (!parts.length) return undefined;
      if (parts.some((p) => !/^\d+$/.test(p))) throw new Error('only numbers, with commas between them');
      return parts.map(Number);
    },
    set: (v) => { input.value = (v || []).join(', '); },
  };
}

function dateW() {
  const input = h('input', { type: 'date', min: '2000-01-01', max: '2100-12-31' });
  return {
    el: input,
    get: () => input.value || undefined,
    set: (v) => { input.value = v || ''; },
  };
}

function boolW(name, text) {
  const box = h('input', { type: 'checkbox' });
  return {
    el: h('label', { class: 'switch' }, box, h('span', {}, text || fieldLabel(name))),
    inlineLabel: true,
    get: () => (box.checked ? true : undefined),
    set: (v) => { box.checked = !!v; },
  };
}

const OPTION_NAMES = {
  kutch: 'Kutch · કચ્છ', northGujarat: 'North Gujarat · ઉત્તર ગુજરાત',
  centralGujarat: 'Central Gujarat · મધ્ય ગુજરાત', eastGujarat: 'East Gujarat · પૂર્વ ગુજરાત',
  saurashtra: 'Saurashtra · સૌરાષ્ટ્ર', southGujarat: 'South Gujarat · દક્ષિણ ગુજરાત',
  festival: 'Festival · તહેવાર', fair: 'Fair · મેળો', utsav: 'Utsav · ઉત્સવ',
  crafts: 'Crafts', folkMusic: 'Folk music', folkDance: 'Folk dance', food: 'Food',
  literature: 'Literature', festivals: 'Festivals', heritage: 'Heritage', places: 'Places',
  people: 'People', localProducts: 'Local products',
  archaeological: 'Ancient site · પુરાતત્ત્વ સ્થળ', stepwell: 'Stepwell · વાવ', fort: 'Fort · કિલ્લો',
  palace: 'Palace · મહેલ', temple: 'Temple · મંદિર', jainTemple: 'Jain temple · જિનાલય',
  mosque: 'Mosque · મસ્જિદ', tomb: 'Tomb · રોજો/મકબરો', caves: 'Caves · ગુફાઓ', lake: 'Lake or tank · તળાવ',
  museum: 'Museum · સંગ્રહાલય', memorial: 'Memorial or ashram · સ્મારક', oldCity: 'Old city · જૂનું નગર',
  inscription: 'Inscription · શિલાલેખ',
  harappan: 'Harappan · હડપ્પા', ancient: 'Ancient · પ્રાચીન', solanki: 'Solanki · સોલંકી',
  sultanate: 'Sultanate · સલ્તનત', mughal: 'Mughal · મુઘલ', maratha: 'Maratha & Gaekwad · મરાઠા-ગાયકવાડ',
  princely: 'Princely states · રજવાડાં', modern: 'After 1947 · આઝાદી પછી',
  unesco: 'UNESCO World Heritage', unescoTentative: 'UNESCO tentative list',
  national: 'National monument (ASI)', state: 'State protected',
  shikhara: 'Temple spire', dome: 'Dome', minaret: 'Minaret', ruins: 'Ancient ruins', gate: 'Gateway',
  jali: 'Stone lattice', ashram: 'Ashram',
  parv: 'Festival day · પર્વ', vrat: 'Vow · વ્રત', mela: 'Fair · મેળો',
  lunar: 'Gujarati (tithi) · તિથિ', solar: 'Sun (fixed date) · સૂર્ય', gregorian: 'English date · અંગ્રેજી તારીખ',
  hijri: 'Hijri · હિજરી', parsi: 'Parsi · પારસી',
  kartak: 'Kartak · કારતક', magshar: 'Magshar · માગશર', posh: 'Posh · પોષ', maha: 'Maha · મહા',
  fagan: 'Fagan · ફાગણ', chaitra: 'Chaitra · ચૈત્ર', vaishakh: 'Vaishakh · વૈશાખ', jeth: 'Jeth · જેઠ',
  ashadh: 'Ashadh · અષાઢ', shravan: 'Shravan · શ્રાવણ', bhadarvo: 'Bhadarvo · ભાદરવો', aso: 'Aso · આસો',
  sud: 'Sud (bright half) · સુદ', vad: 'Vad (dark half) · વદ',
  hindu: 'Hindu · હિંદુ', jain: 'Jain · જૈન', muslim: 'Muslim · મુસ્લિમ', christian: 'Christian · ખ્રિસ્તી',
  sikh: 'Sikh · શીખ',
  kite: 'Kite · પતંગ', diya: 'Lamp · દીવો', colours: 'Colours · રંગ', chariot: 'Chariot · રથ',
  rakhi: 'Rakhi · રાખડી', moon: 'Moon · ચંદ્ર', lotus: 'Lotus · કમળ', crescent: 'Crescent · બીજનો ચાંદ',
  flame: 'Flame · જ્યોત', star: 'Star · તારો', matki: 'Pot · મટકી', drum: 'Drum · ઢોલ', sun: 'Sun · સૂર્ય',
  toran: 'Toran · તોરણ',
  available: 'Available', madeToOrder: 'Made to order', unavailable: 'Not available', unknown: 'Unknown',
  garba: 'Garba · ગરબા', raas: 'Raas · રાસ', bhajan: 'Bhajan · ભજન', prabhatiya: 'Prabhatiya · પ્રભાતિયાં',
  lagnaGeet: 'Wedding song · લગ્નગીત', halarda: 'Lullaby · હાલરડાં', dayro: 'Dayro · ડાયરો',
  lokgeet: 'Folk song · લોકગીત', duhaChhand: 'Duha-chhand · દુહા-છંદ',
  sugamSangeet: 'Sugam sangeet · સુગમ સંગીત', instrumental: 'Instrumental · વાદ્ય સંગીત', other: 'Other · અન્ય',
  navratri: 'Navratri · નવરાત્રિ', wedding: 'Wedding · લગ્ન', uttarayan: 'Uttarayan · ઉત્તરાયણ', holi: 'Holi · હોળી',
  janmashtami: 'Janmashtami · જન્માષ્ટમી', morning: 'Morning · સવાર', evening: 'Evening · સાંજ',
  bedtime: 'Bedtime · સૂવાનો સમય',
  adivasi: 'Adivasi dance · આદિવાસી નૃત્ય', work: 'Dance of work · શ્રમનું નૃત્ય',
  devotional: 'Devotional dance · ભક્તિ નૃત્ય', theatre: 'Folk theatre · લોકનાટ્ય',
  circle: 'In a circle · ગોળાકારે', rows: 'In facing rows · સામસામી હરોળ', pairs: 'In pairs · જોડીમાં',
  seated: 'Sitting · બેસીને', free: 'Freely · છૂટથી',
  women: 'Women · સ્ત્રીઓ', men: 'Men · પુરુષો', everyone: 'Women and men · સ્ત્રી-પુરુષ સૌ',
  claps: 'Claps · તાળી', sticks: 'Dandiya sticks · દાંડિયા', cymbals: 'Manjira · મંજીરા',
  poles: 'Tippani rods · ટિપ્પણી', swords: 'Swords · તલવાર', pots: 'Pots · ઘડા',
  scarves: 'Scarves · રૂમાલ', props: 'Other things · અન્ય વસ્તુઓ', empty: 'Nothing · ખાલી હાથ',
  farsan: 'Farsan and snacks · ફરસાણ', bread: 'Rotla and breads · રોટલા-રોટલી', shaak: 'Shaak · શાક',
  dalRice: 'Dal, kadhi and khichdi · દાળ-કઢી-ખીચડી', mithai: 'Sweets · મીઠાઈ', side: 'Pickles, chutneys and drinks · અથાણાં-પીણાં',
  sweet: 'Sweet · ગળ્યું', hot: 'Hot · તીખું', sour: 'Sour · ખાટું', salty: 'Salty · ખારું',
  steamed: 'Steamed · બાફેલું', fried: 'Fried · તળેલું', roasted: 'Roasted · શેકેલું', baked: 'Baked · ભઠ્ઠીમાં',
  simmered: 'Simmered · ચડવેલું', clayPot: 'In a clay pot · માટલામાં', sunned: 'In the sun · તડકે', raw: 'Not cooked · રાંધ્યા વગર',
  winter: 'Winter · શિયાળો', summer: 'Summer · ઉનાળો', monsoon: 'Monsoon · ચોમાસું',
  veg: 'Vegetarian · શાકાહારી', nonVeg: 'With meat or fish · માંસાહારી',
  yellow: 'Yellow', golden: 'Golden', brown: 'Brown', dark: 'Dark', green: 'Green', red: 'Red',
  white: 'White', orange: 'Orange', pink: 'Pink',
  slow: 'Slow · ધીમી', medium: 'Medium · મધ્યમ', fast: 'Fast · ઝડપી', rising: 'Slow, then faster · ધીમેથી ઝડપી',
};

function selectW(values) {
  const sel = h('select', {}, h('option', { value: '' }, '— choose —'),
    ...values.map((v) => h('option', { value: v }, OPTION_NAMES[v] || v)));
  return { el: sel, get: () => sel.value || undefined, set: (v) => { sel.value = v || ''; } };
}

/** Tick any number of choices. */
function manyW(values) {
  const boxes = values.map((v) => [v, h('input', { type: 'checkbox' })]);
  return {
    el: h('div', {}, ...boxes.map(([v, b]) => h('label', { class: 'switch' }, b, h('span', {}, OPTION_NAMES[v] || v)))),
    get() {
      const on = boxes.filter(([, b]) => b.checked).map(([v]) => v);
      return on.length ? on : undefined;
    },
    set(v) { for (const [k, b] of boxes) b.checked = (v || []).includes(k); },
  };
}

let listSeq = 0;

/**
 * Links to other items as removable chips, in order. Typing searches the
 * items the team has (published and drafts) by name or id.
 */
function refW(type, ctx) {
  const kinds = type.ref || type.refs;
  const many = !!type.refs;
  const options = (ctx.options ? ctx.options(kinds) : []);
  const byId = new Map(options.map((o) => [`${o.kind}:${o.id}`, o]));
  const listId = `refs-${++listSeq}`;
  let items = []; // { id, kind, raw? }

  const chips = h('div', { class: 'chips' });
  const input = h('input', {
    type: 'text', list: listId, placeholder: many ? 'Type a name or id, then Enter' : 'Type a name or id',
  });
  const datalist = h('datalist', { id: listId },
    ...options.map((o) => h('option', { value: `${o.kind}:${o.id}` }, `${o.title} · ${KIND_NAME[o.kind] || o.kind}${o.live ? '' : ' (draft)'}`)));

  const resolve = (raw) => {
    const t = raw.trim();
    if (!t) return null;
    const m = /^([a-z]+):(.+)$/.exec(t);
    if (m && kinds.includes(m[1])) return { kind: m[1], id: m[2].trim() };
    const hit = options.find((o) => o.id === t);
    return { kind: hit ? hit.kind : kinds[0], id: t };
  };
  const paint = () => {
    chips.replaceChildren(...items.map((it, i) => {
      const o = byId.get(`${it.kind}:${it.id}`);
      return h('span', { class: `chip${o ? '' : ' unknown'}`, title: o ? '' : 'Not found among your items' },
        many && h('b', {}, `${i + 1}`),
        o ? o.title : it.id,
        kinds.length > 1 && h('small', {}, KIND_NAME[it.kind] || it.kind),
        many && i > 0 && h('button', {
          type: 'button', title: 'Move earlier',
          onclick: () => { [items[i - 1], items[i]] = [items[i], items[i - 1]]; paint(); },
        }, '↑'),
        h('button', {
          type: 'button', title: 'Remove',
          onclick: () => { items.splice(i, 1); paint(); },
        }, '×'));
    }));
  };
  const addFromInput = () => {
    for (const part of input.value.split(',')) {
      const it = resolve(part);
      if (!it) continue;
      if (!many) items = [];
      if (!items.some((x) => x.id === it.id && x.kind === it.kind)) items.push(it);
    }
    input.value = '';
    paint();
  };
  input.addEventListener('keydown', (e) => {
    if (e.key === 'Enter') { e.preventDefault(); addFromInput(); }
  });
  input.addEventListener('change', addFromInput);

  return {
    el: h('div', { class: 'refbox' }, chips, input, datalist),
    hint: `Link ${many ? 'items' : 'an item'}: ${kinds.map((k) => KIND_NAME[k] || k).join(' / ')}.`,
    get() {
      addFromInput();
      if (!items.length) return undefined;
      const out = items.map((it) => it.raw || { id: it.id, kind: it.kind });
      return many ? out : out[0].id;
    },
    set(v) {
      const list = Array.isArray(v) ? v : v ? [v] : [];
      items = list.map((r) => {
        if (typeof r === 'string') return { id: r, kind: kinds[0] };
        const kind = r.kind || kinds[0];
        // Place links carry their own title: keep them whole.
        return { id: r.id, kind, raw: kind === 'place' ? r : undefined };
      }).filter((x) => x.id);
      paint();
    },
  };
}

function make(name, type, ctx) {
  if (typeof type === 'string') {
    if (type === 'text') return textW(name);
    if (type === 'texts' || type === 'paras') return linesW(true);
    if (type === 'strs') return linesW(false);
    if (type === 'str') {
      const input = h('input', { type: 'text' });
      return { el: input, get: () => input.value.trim() || undefined, set: (v) => { input.value = v || ''; } };
    }
    if (type === 'url') return urlW(name, ctx);
    if (type === 'int' || type === 'year') return intW(type === 'year');
    if (type === 'count') return intW(false, 0);
    if (type === 'founded') return intW(true, 1500);
    if (type === 'histYear') return intW(true, 500);
    if (type === 'pastYear') return intW(true, 1);
    if (type === 'lat' || type === 'lng' || type === 'num') return degW();
    if (type === 'amounts') return amountsW();
    if (type === 'steps') return stepsW();
    if (type === 'districts') return districtsW();
    if (type === 'ints') return intsW();
    if (type === 'bool') return boolW(name, ctx.label(name));
    if (type === 'date') return dateW();
    if (type === 'images') return imagesW(ctx);
    if (type === 'youtube') return youtubeW();
  }
  if (type.oneOf) return selectW(type.oneOf);
  if (type.manyOf) return manyW(type.manyOf);
  return refW(type, ctx);
}

/**
 * ctx.upload(kind, itemId, onProgress) uploads a file; ctx.options(kinds)
 * lists the items that links can point at.
 */
export function buildEditor(col, data, id, ctx) {
  const schema = SCHEMAS[col];
  const idEl = col === 'regions'
    ? h('select', {}, ...REGIONS.map((r) => h('option', { value: r }, OPTION_NAMES[r] || r)))
    : h('input', { type: 'text', placeholder: 'e.g. rani-ki-vav', pattern: '[a-z0-9][a-z0-9-]*' });
  if (id) {
    idEl.value = id;
    idEl.disabled = true;
  }
  const own = BY_COL[col] || {};
  const label = (n) => (own.names && own.names[n]) || fieldLabel(n);
  const widgetCtx = {
    label,
    upload: (kind, progress) => ctx.upload(kind, idEl.value || 'item', progress),
    options: ctx.options,
    // A recording says how long it is; never overwrite what someone typed.
    onLength: (seconds) => {
      const length = fields.find(([n]) => n === 'durationSeconds');
      if (length && length[1].get() === undefined) length[1].set(seconds);
    },
  };

  const fields = [];
  const placed = new Set();
  const fieldEl = (name, type) => {
    const w = make(name, type, widgetCtx);
    if (data && data[name] !== undefined) w.set(data[name]);
    fields.push([name, w]);
    placed.add(name);
    const required = (schema.required || []).includes(name)
      || (schema.requiredToPublish || []).includes(name)
      || (name === 'references' && schema.needsReferences);
    const hint = (own.hints && own.hints[name]) || HINTS[name] || w.hint;
    return h('div', { class: 'field' },
      !w.inlineLabel && h('label', {}, label(name), required && h('span', { class: 'req' }, ' *')),
      hint && h('div', { class: 'hint' }, hint),
      w.el);
  };

  const sections = [];
  const only = []; // [section, its fields, the one category it is for]
  sections.push(h('section', { class: 'fsec' }, h('h3', {}, 'Address'),
    h('div', { class: 'field' },
      h('label', {}, 'ID', h('span', { class: 'req' }, ' *')),
      h('div', { class: 'hint' }, 'Becomes the page address. Lowercase letters, digits and hyphens. Cannot be changed later.'),
      idEl)));
  const entries = Object.entries(schema.fields).filter(([n]) => n !== 'thumbUrl');
  for (const [title, names, onlyCol] of GROUPS) {
    if (onlyCol && onlyCol !== col) continue;
    const here = entries.filter(([n]) => names.includes(n) && !placed.has(n));
    if (!here.length) continue;
    const sec = h('section', { class: 'fsec' }, h('h3', {}, title), ...here.map(([n, t]) => fieldEl(n, t)));
    if (names === DANCE_FIELDS) only.push([sec, names, 'folkDance']);
    if (names === FOOD_FIELDS) only.push([sec, names, 'food']);
    if (names === LIT_FIELDS) only.push([sec, names, 'literature']);
    if (names === FEST_FIELDS) only.push([sec, names, 'festivals']);
    if (names === HER_FIELDS) only.push([sec, names, 'heritage']);
    if (names === PL_FIELDS) only.push([sec, names, 'places']);
    if (names === LP_FIELDS) only.push([sec, names, 'localProducts']);
    if (names === PS_FIELDS) only.push([sec, names, 'people']);
    sections.push(sec);
  }
  // Dance details only for dances, food details only for food: hidden ones
  // are not saved.
  const category = fields.find(([n]) => n === 'category');
  const isFor = (cat) => !!category && category[1].get() === cat;
  if (only.length) {
    const show = () => { for (const [sec, , cat] of only) sec.hidden = !isFor(cat); };
    category[1].el.addEventListener('change', show);
    show();
  }
  const rest = entries.filter(([n]) => !placed.has(n));
  if (rest.length) {
    sections.push(h('section', { class: 'fsec' }, h('h3', {}, 'Other'), ...rest.map(([n, t]) => fieldEl(n, t))));
  }

  return {
    el: h('div', { class: 'form' }, ...sections),
    read() {
      const raw = { id: idEl.value.trim() };
      const errors = [];
      for (const [name, w] of fields) {
        if (only.some(([, names, cat]) => names.includes(name) && !isFor(cat))) continue;
        try {
          const v = w.get();
          if (v !== undefined) raw[name] = v;
        } catch (e) {
          errors.push(`${label(name)}: ${e.message}`);
        }
      }
      return { raw, errors };
    },
  };
}
