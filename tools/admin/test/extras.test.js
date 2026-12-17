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
  const dir = path.join(__dirname, '..', 'drafts');
  for (const f of fs.readdirSync(dir).filter((n) => n.endsWith('.json'))) {
    const r = parseBundle(JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8')));
    assert.deepEqual(r.errors, [], f);
    for (const i of r.items) assert.ok(i.clean.references?.length, `${f}: ${i.key} has no source`);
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
