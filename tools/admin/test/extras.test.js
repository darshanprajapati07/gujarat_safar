'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const cmd = require('../src/commands');
const { MemoryStore } = require('../src/stores');
const { purge } = require('../src/purge');
const { setRole } = require('../src/roles');

// Test data only. Nothing here describes a real craft or person.
const ctx = () => ({ store: new MemoryStore(), now: () => '2025-06-01T00:00:00.000Z' });
const t = (gu) => ({ gu });

test('purge deletes drafts and live copies and scrubs links', async () => {
  const c = ctx();
  await cmd.importBundle(c, {
    culture: [{ id: 'craft-one', title: t('Craft One'), makers: ['maker-one'], references: ['S'] }],
    artisans: [{ id: 'maker-one', name: t('Maker One'), crafts: ['craft-one'], references: ['S'] }],
  }, { apply: true, by: 'A' });
  const keys = ['culture/craft-one', 'artisans/maker-one'];
  await cmd.submit(c, keys, { apply: true, by: 'A' });
  assert.deepEqual((await cmd.verify(c, keys, { apply: true, by: 'A', note: 'n', selfVerify: true })).errors, []);

  const r = await purge(c, ['artisans/maker-one'], { apply: true, by: 'A', reason: 'practice' });
  assert.deepEqual(r.errors, []);
  assert.equal(await c.store.get('artisans', 'maker-one'), null);
  assert.equal(await c.store.get('admin_drafts', 'artisans__maker-one'), null);
  assert.deepEqual((await c.store.get('culture', 'craft-one')).makers, []);
});

test('setRole validates and applies claims', async () => {
  const calls = [];
  const auth = {
    getUserByEmail: async () => ({ uid: 'u1' }),
    setCustomUserClaims: async (uid, claims) => calls.push([uid, claims]),
  };
  assert.ok((await setRole(ctx(), auth, 'a@example.invalid', { role: 'boss', apply: true, by: 'A' })).errors.length);
  assert.ok((await setRole(ctx(), auth, 'a@example.invalid', { role: 'editor', selfVerify: true, apply: true, by: 'A' })).errors.length);

  const ok = await setRole(ctx(), auth, 'a@example.invalid', { role: 'verifier', selfVerify: true, apply: true, by: 'A' });
  assert.deepEqual(ok.errors, []);
  assert.deepEqual(calls, [['u1', { role: 'verifier', selfVerify: true }]]);
});
test('dance details are checked, and only dances can have them', () => {
  const { validateDoc } = require('../src/validate');
  const base = { title: { gu: 'x' }, category: 'folkDance' };
  const errs = (o) => validateDoc('culture', 'a', { ...base, ...o }).errors;
  assert.deepEqual(errs({ danceType: 'raas', beats: 8, clapBeats: [1, 3], tempo: 90, steps: [{ gu: 'y' }] }), []);
  assert.ok(errs({ danceType: 'disco' }).length);
  assert.ok(errs({ beats: 17 }).some((e) => e.includes('2 to 16')));
  assert.ok(errs({ beats: 4, clapBeats: [5] }).some((e) => e.includes('above 4')));
  assert.ok(errs({ beats: 4, clapBeats: [1, 1] }).some((e) => e.includes('twice')));
  assert.ok(errs({ clapBeats: [1] }).some((e) => e.includes('needs beats')));
  assert.ok(errs({ tempo: 500 }).length);
  assert.ok(errs({ category: 'crafts', danceType: 'raas' }).some((e) => e.includes('only for category')));
});

test('YouTube videos need a real link and the name of their channel', () => {
  const { validateDoc } = require('../src/validate');
  const run = (watchVideos) =>
    validateDoc('culture', 'a', { title: { gu: 'x' }, category: 'folkDance', watchVideos });
  const ok = run([{ url: 'https://youtu.be/AAAAAAAAAAA?si=z', by: ' Channel ', title: { gu: 'y' } }]);
  assert.deepEqual(ok.errors, []);
  assert.equal(ok.clean.watchVideos[0].url, 'https://www.youtube.com/watch?v=AAAAAAAAAAA');
  assert.equal(ok.clean.watchVideos[0].by, 'Channel');
  assert.ok(run([{ url: 'https://youtu.be/AAAAAAAAAAA' }]).errors.some((e) => e.includes('.by')));
  assert.ok(run([{ url: 'https://example.com/watch?v=AAAAAAAAAAA', by: 'C' }]).errors.some((e) => e.includes('.url')));
  assert.ok(run([{ url: 'https://youtu.be/AAAAAAAAAAA', by: 'C', views: 1 }]).errors.some((e) => e.includes('views')));
  assert.ok(run(['https://youtu.be/AAAAAAAAAAA']).errors.length);
});

test('the drafts in the repository are valid, with a source for each item', () => {
  const fs = require('node:fs');
  const path = require('node:path');
  const { parseBundle } = require('../src/validate');
  const { SCHEMAS } = require('../src/schema');
  const dir = path.join(__dirname, '..', 'drafts');
  for (const f of fs.readdirSync(dir).filter((n) => n.endsWith('.json'))) {
    const r = parseBundle(JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8')));
    assert.deepEqual(r.errors, [], f);
    for (const i of r.items) {
      // Routes are built from published entries, which carry the sources.
      if (SCHEMAS[i.collection].needsReferences === false) continue;
      assert.ok(i.clean.references?.length, `${f}: ${i.key} has no source`);
    }
  }
});

test('recipes carry measures that make sense', () => {
  const { validateDoc } = require('../src/validate');
  const run = (ingredients) => validateDoc('culture', 'a', { title: { gu: 'x' }, category: 'food', serves: 4, ingredients });
  const ok = run([
    { gu: 'લોટ', en: 'Flour', qty: 1.5, unit: 'cup' },
    { gu: 'મરચાં', qty: 2, qtyTo: 3 },
    { gu: 'મીઠું', part: { gu: 'વઘાર માટે' } },
  ]);
  assert.deepEqual(ok.errors, []);
  assert.deepEqual(ok.clean.ingredients[0], { gu: 'લોટ', en: 'Flour', qty: 1.5, unit: 'cup' });
  const bad = (x) => assert.ok(run([x]).errors.length, JSON.stringify(x));
  bad({ gu: 'લોટ', qty: 0 });
  bad({ gu: 'લોટ', qty: '2 cup' });
  bad({ gu: 'લોટ', qty: 2, qtyTo: 1 });
  bad({ gu: 'લોટ', unit: 'cup' });
  bad({ gu: 'લોટ', qty: 1, unit: 'bucket' });
  bad({ gu: 'લોટ', amount: 1 });
  bad({ qty: 1 });
});

test('a food stall needs a name, a city and, to be published, what it is famous for', async () => {
  const { validateDoc } = require('../src/validate');
  const run = (o) => validateDoc('stalls', 'a', { name: { gu: 'x' }, city: { gu: 'y' }, ...o }).errors;
  assert.deepEqual(run({ since: 1845, dishes: ['khaman'], region: 'saurashtra' }), []);
  assert.ok(run({ since: 1200 }).length);
  assert.ok(run({ phone: '+91 00000 00000' }).some((e) => e.includes('unknown field')));
  assert.ok(validateDoc('stalls', 'a', { name: { gu: 'x' } }).errors.some((e) => e.includes('.city')));
});

test('food details are checked, and only food can have them', () => {
  const { validateDoc } = require('../src/validate');
  const errs = (o) => validateDoc('culture', 'a', { title: { gu: 'x' }, category: 'food', ...o }).errors;
  assert.deepEqual(errs({ foodType: 'farsan', foodLook: 'cubes', tastes: ['sour', 'hot'], cookSteps: [{ gu: 'y' }] }), []);
  assert.ok(errs({ foodType: 'pizza' }).length);
  assert.ok(errs({ tastes: ['sour', 'sour'] }).some((e) => e.includes('only once')));
  assert.ok(errs({ tastes: 'sour' }).length);
  assert.ok(errs({ category: 'crafts', foodType: 'bread' }).some((e) => e.includes('only for category')));
});

test('literature details belong to literature, with sensible years', () => {
  const { validateDoc } = require('../src/validate');
  const run = (o, category = 'literature') =>
    validateDoc('culture', 'a', { title: { gu: 'x' }, category, ...o }).errors;
  assert.deepEqual(run({ litKind: 'writer', litEra: 'bhakti', litForms: ['pad'], bornYear: 1414, diedYear: 1488 }), []);
  assert.deepEqual(run({ litKind: 'work', litAuthor: 'narsinh', litYear: 1866, firstOf: { gu: 'પહેલી' } }), []);
  assert.ok(run({ litKind: 'writer' }, 'crafts').length);
  assert.ok(run({ litKind: 'poet' }).length);
  assert.ok(run({ litEra: 'golden' }).length);
  assert.ok(run({ litForms: ['limerick'] }).length);
  assert.ok(run({ bornYear: 1900, diedYear: 1850 }).length);
  assert.ok(run({ bornYear: 1800, diedYear: 1990 }).length);
  assert.ok(run({ bornYear: 100 }).length);
  assert.ok(run({ litKind: 'writer', litAuthor: 'someone' }).length);
});

test('literature drafts link only to entries in the same file', () => {
  const fs = require('node:fs');
  const path = require('node:path');
  const { culture } = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'drafts', 'literature.json'), 'utf8'));
  const ids = new Set(culture.map((e) => e.id));
  for (const e of culture) {
    for (const r of [e.litAuthor, ...(e.litPeople ?? [])].filter(Boolean)) assert.ok(ids.has(r), `${e.id} -> ${r}`);
    if (e.lines?.length) assert.ok(e.references.some((u) => u.startsWith('https://gu.wikisource.org/')), `${e.id}: lines need a Wikisource source`);
    if (e.diedYear) assert.ok(e.diedYear < 1966 || !e.lines?.length, `${e.id}: quoted lines must be out of copyright`);
  }
  for (const era of ['pragNarsinh', 'bhakti', 'sudharak', 'pandit', 'gandhi', 'anuGandhi', 'adhunik', 'anuAdhunik']) {
    assert.ok(culture.some((e) => e.litKind === 'era' && e.litEra === era), `no page for ${era}`);
  }
});

test('festival details belong to festivals, with a tithi that exists', () => {
  const { validateDoc } = require('../src/validate');
  const run = (o, category = 'festivals') =>
    validateDoc('culture', 'a', { title: { gu: 'x' }, category, ...o }).errors;
  assert.deepEqual(run({ festKind: 'parv', festMonth: 'aso', festPaksha: 'sud', festTithi: 1, festDays: 9, festGregMonths: [9, 10], festAllGujarat: true, festMotif: 'garba' }), []);
  assert.deepEqual(run({ festKind: 'utsav', festCalendar: 'gregorian', festGregMonths: [1], festRegions: ['kutch'] }), []);
  assert.ok(run({ festKind: 'parv' }, 'food').length);
  assert.ok(run({ festKind: 'party' }).length);
  assert.ok(run({ festMonth: 'january' }).length);
  assert.ok(run({ festMonth: 'aso', festPaksha: 'sud', festTithi: 16 }).length);
  assert.ok(run({ festTithi: 5 }).length);
  assert.ok(run({ festPaksha: 'sud' }).length);
  assert.ok(run({ festGregMonths: [13] }).length);
  assert.ok(run({ festCalendar: 'hijri', festMonth: 'aso' }).length);
  assert.ok(run({ festAllGujarat: true, festRegions: ['kutch'] }).length);
  assert.ok(run({ festFaiths: ['pagan'] }).length);
});

test('festival drafts link to dishes, dances and festivals that exist, and cover the whole year', () => {
  const fs = require('node:fs');
  const path = require('node:path');
  const dir = path.join(__dirname, '..', 'drafts');
  const all = new Set();
  for (const f of fs.readdirSync(dir).filter((n) => n.endsWith('.json'))) {
    for (const e of JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8')).culture ?? []) all.add(e.id);
  }
  const { culture } = JSON.parse(fs.readFileSync(path.join(dir, 'festivals.json'), 'utf8'));
  for (const e of culture) {
    assert.equal(e.category, 'festivals', e.id);
    for (const l of e.festLinks ?? []) assert.ok(all.has(l), `${e.id} -> ${l}`);
    assert.ok(e.festMonth || e.festGregMonths?.length || e.festWhen, `${e.id}: no date at all`);
  }
  const { GUJ_MONTHS } = require('../src/schema');
  for (const m of GUJ_MONTHS) {
    if (m === 'magshar' || m === 'posh') continue; // winter is the time of the utsavs
    assert.ok(culture.some((e) => e.festMonth === m), `no festival in ${m}`);
  }
  for (const f of ['hindu', 'jain', 'muslim', 'parsi', 'christian', 'sikh']) {
    assert.ok(culture.some((e) => (e.festFaiths ?? ['hindu']).includes(f)), `no festival for ${f}`);
  }
});

test('heritage details belong to heritage, with a point inside Gujarat', () => {
  const { validateDoc } = require('../src/validate');
  const run = (o, category = 'heritage') =>
    validateDoc('culture', 'a', { title: { gu: 'x' }, category, ...o }).errors;
  assert.deepEqual(run({ herKind: 'stepwell', herEra: 'solanki', herStatus: 'unesco', herStatusYear: 2014, herBuiltYear: 1063, herRegion: 'northGujarat', herLat: 23.85, herLng: 72.1, herMotif: 'stepwell', herLinks: ['x'] }), []);
  assert.ok(run({ herKind: 'fort' }, 'crafts').length);
  assert.ok(run({ herKind: 'castle' }).length);
  assert.ok(run({ herEra: 'roman' }).length);
  assert.ok(run({ herLat: 23.85 }).length, 'half a point');
  assert.ok(run({ herLat: 28.6, herLng: 77.2 }).length, 'Delhi is not in Gujarat');
  assert.ok(run({ herStatusYear: 2014 }).length, 'a year with no status');
  assert.ok(run({ herStatus: 'unesco', herStatusYear: 1950 }).length, 'before the list began');
  assert.ok(run({ herBuiltYear: 3000 }).length);
  assert.ok(run({ herRegion: 'mars' }).length);
});

test('heritage drafts are valid, link only to what exists, and cover every region and age', () => {
  const fs = require('node:fs');
  const path = require('node:path');
  const { validateDoc } = require('../src/validate');
  const dir = path.join(__dirname, '..', 'drafts');
  const { culture } = JSON.parse(fs.readFileSync(path.join(dir, 'heritage.json'), 'utf8'));
  const ids = new Set(culture.map((e) => e.id));
  for (const e of culture) {
    const { id, ...doc } = e;
    assert.deepEqual(validateDoc('culture', id, doc).errors, [], id);
    assert.equal(e.category, 'heritage', id);
    assert.ok(e.references?.length, `${id}: no sources`);
    for (const l of e.herLinks ?? []) assert.ok(ids.has(l) || /^place-0\d\d$/.test(l), `${id} -> ${l}`);
  }
  for (const r of ['kutch', 'northGujarat', 'centralGujarat', 'eastGujarat', 'saurashtra', 'southGujarat']) {
    assert.ok(culture.some((e) => e.herRegion === r), `no site in ${r}`);
  }
  for (const era of ['harappan', 'ancient', 'solanki', 'sultanate', 'mughal', 'maratha', 'princely', 'modern']) {
    assert.ok(culture.some((e) => e.herEra === era), `no site of ${era}`);
  }
  // Gujarat has four World Heritage Sites; their parts (Pavagadh's temple, Champaner's mosque) are not counted again.
  assert.deepEqual(culture.filter((e) => e.herStatus === 'unesco').map((e) => e.id).sort(), ['ahmedabad-old-city', 'champaner-pavagadh', 'dholavira', 'rani-ki-vav']);
});

test('place details belong to places, with a point inside Gujarat and real months', () => {
  const { validateDoc } = require('../src/validate');
  const run = (o, category = 'places') =>
    validateDoc('culture', 'a', { title: { gu: 'x' }, category, ...o }).errors;
  assert.deepEqual(run({ plKind: 'beach', plBadges: ['blueFlag'], plRegion: 'saurashtra', plLat: 22.2, plLng: 68.9, plMonths: [10, 11], plHeight: 462, plArea: 6.05, plMotif: 'sea', plLinks: ['x'] }), []);
  assert.ok(run({ plKind: 'beach' }, 'heritage').length);
  assert.ok(run({ plKind: 'volcano' }).length);
  assert.ok(run({ plBadges: ['moonBase'] }).length);
  assert.ok(run({ plLat: 22.2 }).length, 'half a point');
  assert.ok(run({ plLat: 28.6, plLng: 77.2 }).length, 'Delhi is not in Gujarat');
  assert.ok(run({ plMonths: [13] }).length, 'no thirteenth month');
  assert.ok(run({ plArea: -3 }).length);
  assert.ok(run({ plHeight: 1.5 }).length);
});

test('people details belong to people; years are real and in order; a book is not a person', () => {
  const { validateDoc } = require('../src/validate');
  const run = (o, category = 'people') =>
    validateDoc('culture', 'a', { title: { gu: 'x' }, category, ...o }).errors;
  assert.deepEqual(run({ psKind: 'person', psRoles: ['freedom', 'leader'], psBorn: 1875, psDied: 1950, psBirthplace: { gu: 'નડિયાદ' }, psRegion: 'centralGujarat', psFacts: [{ gu: 'x' }], psLinks: ['b'] }), []);
  assert.deepEqual(run({ psKind: 'book', psAuthor: 'w', psYear: 1923, stories: ['tale-1'] }), []);
  assert.ok(run({ psKind: 'person' }, 'crafts').length);
  assert.ok(run({ psRoles: ['wizard'] }).length);
  assert.ok(run({ psBorn: 1950, psDied: 1875 }).length, 'died before born');
  assert.ok(run({ psBorn: 3000 }).length, 'not born yet');
  assert.ok(run({ psKind: 'book', psBorn: 1900 }).length, 'a book has no birth');
  assert.ok(run({ psKind: 'person', psAuthor: 'w' }).length, 'a person has no author');
});

test('a folk tale keeps every paragraph, and its chapters start inside the text in order', () => {
  const { validateDoc } = require('../src/validate');
  const body = Array.from({ length: 400 }, (_, i) => ({ gu: `ફકરો ${i}` }));
  const run = (o) => validateDoc('stories', 'a', { title: { gu: 'x' }, references: ['S'], body, ...o }).errors;
  assert.deepEqual(run({ stBook: 'b', stOrder: 1, stMinutes: 12, stChapters: [{ gu: 'એક' }, { gu: 'બે' }], stChapterAt: [1, 200], stSource: 'https://gu.wikisource.org/wiki/x' }), []);
  assert.ok(run({ stChapters: [{ gu: 'એક' }], stChapterAt: [1, 5] }).length, 'titles and starts differ');
  assert.ok(run({ stChapters: [{ gu: 'એક' }, { gu: 'બે' }], stChapterAt: [200, 10] }).length, 'out of order');
  assert.ok(run({ stChapters: [{ gu: 'એક' }], stChapterAt: [999] }).length, 'past the end');
  assert.ok(run({ stSource: 'http://example.com' }).length, 'source must be https');
});

test('people & stories drafts are valid, complete, and link only to what exists', () => {
  const fs = require('node:fs');
  const path = require('node:path');
  const { validateDoc } = require('../src/validate');
  const dir = path.join(__dirname, '..', 'drafts');
  const { culture, stories } = JSON.parse(fs.readFileSync(path.join(dir, 'people.json'), 'utf8'));
  const lit = new Set(JSON.parse(fs.readFileSync(path.join(dir, 'literature.json'), 'utf8')).culture.map((e) => e.id));
  const ids = new Set(culture.map((e) => e.id));
  const tales = new Set(stories.map((s) => s.id));
  for (const e of culture) {
    const { id, ...doc } = e;
    assert.deepEqual(validateDoc('culture', id, doc).errors, [], id);
    assert.equal(e.category, 'people', id);
    assert.ok(e.references?.length, `${id}: no sources`);
    for (const l of e.psLinks ?? []) assert.ok(ids.has(l) || lit.has(l), `${id} -> ${l}`);
    for (const s of e.stories ?? []) assert.ok(tales.has(s), `${id} -> ${s}`);
    if (e.psAuthor) assert.ok(lit.has(e.psAuthor), `${id} author ${e.psAuthor}`);
  }
  for (const s of stories) {
    const { id, ...doc } = s;
    assert.deepEqual(validateDoc('stories', id, doc).errors, [], id);
    assert.ok(ids.has(s.stBook), `${id}: book ${s.stBook}`);
    assert.match(s.stSource, /^https:\/\/gu\.wikisource\.org\/wiki\//, id);
    assert.ok(s.body.length >= 2, `${id}: too short to be a whole tale`);
    assert.ok(!s.body.some((p) => p.en), `${id}: tales stay in the original Gujarati`);
    for (const p of s.stPeople ?? []) assert.ok(ids.has(p), `${id} -> ${p}`);
  }
  // Each book lists every one of its tales, in order.
  for (const b of culture.filter((e) => e.psKind === 'book')) {
    const mine = stories.filter((s) => s.stBook === b.id).sort((x, y) => x.stOrder - y.stOrder).map((s) => s.id);
    assert.deepEqual(b.stories, mine, b.id);
  }
});

test('local product details belong to local products; a GI year needs its number', () => {
  const { validateDoc } = require('../src/validate');
  const run = (o, category = 'localProducts') =>
    validateDoc('culture', 'x', { category, title: { gu: 'ક', en: 'x' }, references: ['https://example.org'], ...o }).errors;
  assert.deepEqual(run({ lpKind: 'weave', lpGiNo: 232, lpGiYear: 2013, lpGiHolder: { gu: 'ક', en: 'x' }, lpRegion: 'northGujarat', lpMonths: [4, 5], lpMotif: 'ikat', lpLinks: ['x'] }), []);
  assert.ok(run({ lpKind: 'weave' }, 'heritage').length, 'only on local products');
  assert.ok(run({ lpKind: 'jewel' }).length, 'unknown kind');
  assert.ok(run({ lpGiYear: 2013 }).length, 'a year without a number');
  assert.ok(run({ lpGiNo: 1, lpGiYear: 1999 }).length, 'before GI certificates began');
  assert.ok(run({ lpMonths: [13] }).length, 'month 13');
});

test('local product drafts are valid, sourced, and link only to what exists', () => {
  const fs = require('node:fs');
  const path = require('node:path');
  const { validateDoc } = require('../src/validate');
  const dir = path.join(__dirname, '..', 'drafts');
  const ids = new Set();
  for (const f of fs.readdirSync(dir).filter((n) => n.endsWith('.json'))) {
    const d = JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8'));
    for (const e of d.culture ?? []) ids.add(e.id);
  }
  const { culture } = JSON.parse(fs.readFileSync(path.join(dir, 'local-products.json'), 'utf8'));
  for (const e of culture) {
    const { id, ...doc } = e;
    assert.deepEqual(validateDoc('culture', id, doc).errors, [], id);
    assert.equal(e.category, 'localProducts', id);
    assert.ok(e.references?.length, `${id}: no sources`);
    if (e.lpGiNo) {
      assert.ok(e.references.some((r) => r.includes(`/Application/Details/${e.lpGiNo}`)), `${id}: GI number not backed by the registry`);
    }
    for (const l of e.lpLinks ?? []) assert.ok(ids.has(l), `${id} -> ${l}`);
  }
  assert.ok(culture.filter((e) => e.lpGiNo).length >= 25, 'every Gujarat GI');
});

test('shop: an item for sale needs a price and a maker; stock may be 0', () => {
  const { validateDoc } = require('../src/validate');
  const base = { name: { gu: 'ઘડો' }, references: ['https://example.com/a'] };
  const maker = { id: 'maker-one' };
  assert.deepEqual(validateDoc('products', 'pot-one', { ...base, sellable: true, priceInr: 450, stock: 0, artisan: maker }).errors, []);
  assert.ok(validateDoc('products', 'pot-one', { ...base, sellable: true, artisan: maker }).errors.some((e) => e.includes('priceInr')));
  assert.ok(validateDoc('products', 'pot-one', { ...base, sellable: true, priceInr: 450 }).errors.some((e) => e.includes('artisan')));
  assert.ok(validateDoc('products', 'pot-one', { ...base, priceInr: 2000000 }).errors.some((e) => e.includes('10,00,000')));
  assert.ok(validateDoc('products', 'pot-one', { ...base, stock: -1 }).errors.some((e) => e.includes('stock')));
  const maker1 = { name: { gu: 'કારીગર' }, references: ['https://example.com/a'] };
  assert.deepEqual(validateDoc('artisans', 'maker-one', { ...maker1, takesOrders: true, acceptsCod: true, shippingInr: 80 }).errors, []);
  assert.ok(validateDoc('artisans', 'maker-one', { ...maker1, shippingInr: 9000 }).errors.some((e) => e.includes('shippingInr')));
});

test('shop: a contact may carry the UPI ID and workshop address', async () => {
  const c = ctx();
  await cmd.importBundle(c, { artisans: [{ id: 'maker-one', name: t('કારીગર'), references: ['S'] }] }, { apply: true, by: 'A' });
  const consent = { givenAt: '2025-05-01', method: 'written', givenBy: 'TEST PERSON' };
  const bad = await cmd.contactSet(c, { artisanId: 'maker-one', upi: 'not an id', consent }, { apply: true, by: 'A' });
  assert.ok(bad.errors.some((e) => e.startsWith('upi')));
  const ok = await cmd.contactSet(c, { artisanId: 'maker-one', upi: 'maker@okbank', address: 'Test street, Test village', consent }, { apply: true, by: 'A' });
  assert.deepEqual(ok.errors, []);
  const pub = await c.store.get('artisan_contacts', 'maker-one');
  assert.equal(pub.upi, 'maker@okbank');
  assert.equal(pub.address, 'Test street, Test village');
});

test('regions: a timeline step needs when and text; a district needs a name', () => {
  const { validateDoc } = require('../src/validate');
  const ok = validateDoc('regions', 'kutch', {
    intro: { gu: 'પરિચય' },
    history: [{ when: { gu: '૧૦મી સદી', en: '10th century' }, gu: 'ઘટના', en: 'Event' }],
    districts: [{ gu: 'કચ્છ', en: 'Kutch', hq: { gu: 'ભુજ', en: 'Bhuj' }, formed: '1960-05-01', areaKm2: 45652, people2011: 2090313, lat: 23.25, lng: 69.67 }],
    references: ['https://example.com/a'],
  });
  assert.deepEqual(ok.errors, []);
  assert.equal(ok.clean.districts[0].hq.en, 'Bhuj');
  assert.equal(ok.clean.history[0].when.en, '10th century');
  const bad = validateDoc('regions', 'kutch', {
    history: [{ gu: 'no when' }],
    districts: [{ gu: 'x', formed: '2999-01-01' }, { gu: 'y', lat: 40, lng: 72 }, { gu: 'z', lat: 23 }, { gu: 'w', areaKm2: -3 }],
  }).errors;
  for (const want of ['history[0].when', 'districts[0].formed', 'districts[1]: lat', 'districts[2]: give both', 'districts[3].areaKm2']) {
    assert.ok(bad.some((e) => e.includes(want)), want);
  }
  assert.ok(validateDoc('regions', 'gujarat', {}).errors.some((e) => e.includes('id must be one of')));
});

test('parseKey: region ids keep their capitals; other ids stay lowercase', () => {
  const { parseKey } = require('../src/commands');
  assert.deepEqual(parseKey('regions/northGujarat'), { collection: 'regions', id: 'northGujarat' });
  assert.deepEqual(parseKey('regions/kutch'), { collection: 'regions', id: 'kutch' });
  assert.equal(parseKey('regions/nowhere'), null);
  assert.equal(parseKey('culture/RaniKiVav'), null);
  assert.deepEqual(parseKey('culture/rani-ki-vav'), { collection: 'culture', id: 'rani-ki-vav' });
});
