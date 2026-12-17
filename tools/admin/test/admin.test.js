'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { parseBundle, validateDoc } = require('../src/validate');
const { buildKeywords } = require('../src/transform');
const cmd = require('../src/commands');
const { MemoryStore } = require('../src/stores');
const { checkMediaPath, publicUrl } = require('../src/media');

// Test data only. Nothing here describes a real craft, person or place.
const NOW = '2025-06-01T00:00:00.000Z';
const t = (gu) => ({ gu });
const ctxOf = () => ({ store: new MemoryStore(), now: () => NOW });

const bundle = () => ({
  culture: [{
    id: 'craft-one',
    title: t('Craft One'),
    makers: ['maker-one'],
    references: ['Source A'],
  }],
  artisans: [{
    id: 'maker-one',
    name: t('Maker One'),
    crafts: ['craft-one'],
    references: ['Source B'],
  }],
});

async function toInReview(ctx, b = bundle()) {
  assert.deepEqual((await cmd.importBundle(ctx, b, { apply: true, by: 'A' })).errors, []);
  const keys = ['culture/craft-one', 'artisans/maker-one'];
  assert.deepEqual((await cmd.submit(ctx, keys, { apply: true, by: 'A' })).errors, []);
  return keys;
}

test('validation rejects typos, http links and missing titles', () => {
  const r = parseBundle({
    culture: [{ id: 'a', titel: t('x'), imageUrl: 'http://x.invalid/a.jpg' }],
  });
  assert.ok(r.errors.some((e) => e.includes('unknown field')));
  assert.ok(r.errors.some((e) => e.includes('imageUrl')));
  assert.ok(r.errors.some((e) => e.includes('title: required')));
});

test('references are normalised; place ids are accepted', () => {
  const ok = validateDoc('culture', 'a', {
    title: t('x'),
    makers: ['b1'],
    places: ['p1'],
  });
  assert.deepEqual(ok.errors, []);
  assert.deepEqual(ok.clean.makers, [{ id: 'b1', kind: 'artisan' }]);
  assert.deepEqual(ok.clean.places, [{ id: 'p1', kind: 'place' }]);
});

test('region ids must be real regions', () => {
  assert.ok(validateDoc('regions', 'atlantis', {}).errors.length > 0);
  assert.deepEqual(validateDoc('regions', 'kutch', {}).errors, []);
});

test('keywords: whole words first, then prefixes', () => {
  const kw = buildKeywords('culture', {
    title: { gu: 'Alpha', en: 'Alpha' },
    location: t('Betaville'),
  });
  assert.ok(kw.includes('alpha') && kw.includes('al') && kw.includes('betaville'));
  assert.ok(kw.indexOf('alpha') < kw.indexOf('al'));
});

test('import is a dry run unless applied', async () => {
  const ctx = ctxOf();
  const r = await cmd.importBundle(ctx, bundle(), { apply: false });
  assert.equal(r.notes.length, 2);
  assert.equal((await ctx.store.list(cmd.DRAFTS)).length, 0);
});

test('a linked pair publishes together, with summaries and keywords', async () => {
  const ctx = ctxOf();
  const keys = await toInReview(ctx);
  const r = await cmd.verify(ctx, keys, { apply: true, by: 'B', note: 'checked' });
  assert.deepEqual(r.errors, []);

  const live = await ctx.store.get('culture', 'craft-one');
  assert.equal(live.status, 'verified');
  assert.equal(live.makers[0].title.gu, 'Maker One');
  assert.equal(live.makers[0].kind, 'artisan');
  assert.ok(live.searchKeywords.includes('craft'));
  assert.ok((await ctx.store.list('admin_audit')).length > 0);
});

test('verifying one half of a link is refused', async () => {
  const ctx = ctxOf();
  await toInReview(ctx);
  const r = await cmd.verify(ctx, ['culture/craft-one'], { apply: true, by: 'B', note: 'n' });
  assert.ok(r.errors.some((e) => e.includes('not published or in this batch')));
  assert.equal(await ctx.store.get('culture', 'craft-one'), null);
});

test('the submitter cannot verify their own work', async () => {
  const ctx = ctxOf();
  const keys = await toInReview(ctx);
  const r = await cmd.verify(ctx, keys, { apply: true, by: 'A', note: 'n' });
  assert.ok(r.errors.some((e) => e.includes('second person')));
  const ok = await cmd.verify(ctx, keys, { apply: true, by: 'A', note: 'n', selfVerify: true });
  assert.deepEqual(ok.errors, []);
});

test('the gate blocks test data, missing sources and placeholders', async () => {
  const ctx = ctxOf();
  const b = {
    culture: [
      { id: 'test-item', title: t('Real Title'), references: ['S'] },
      { id: 'no-source', title: t('Real Title') },
      { id: 'left-over', title: t('FILL IN'), references: ['S'] },
    ],
  };
  await cmd.importBundle(ctx, b, { apply: true, by: 'A' });
  const keys = b.culture.map((c) => `culture/${c.id}`);
  await cmd.submit(ctx, keys, { apply: true, by: 'A' });
  const r = await cmd.verify(ctx, keys, { apply: true, by: 'B', note: 'n' });
  assert.ok(r.errors.some((e) => e.includes('test data')));
  assert.ok(r.errors.some((e) => e.includes('references')));
  assert.ok(r.errors.some((e) => e.includes('placeholder')));
  assert.equal((await ctx.store.list('culture')).length, 0);
});

test('a hero image needs a description; draft media links are refused', async () => {
  const ctx = ctxOf();
  const b = {
    culture: [{
      id: 'pic',
      title: t('Pic'),
      references: ['S'],
      imageUrl: 'https://firebasestorage.googleapis.com/v0/b/x/o/drafts%2Fimages%2Fa.jpg?alt=media',
    }],
  };
  await cmd.importBundle(ctx, b, { apply: true, by: 'A' });
  await cmd.submit(ctx, ['culture/pic'], { apply: true, by: 'A' });
  const r = await cmd.verify(ctx, ['culture/pic'], { apply: true, by: 'B', note: 'n' });
  assert.ok(r.errors.some((e) => e.includes('description')));
  assert.ok(r.errors.some((e) => e.includes('drafts/')));
});

test('unpublishing removes the page and scrubs links to it', async () => {
  const ctx = ctxOf();
  const keys = await toInReview(ctx);
  await cmd.verify(ctx, keys, { apply: true, by: 'B', note: 'n' });

  const r = await cmd.unpublish(ctx, ['artisans/maker-one'], {
    apply: true, by: 'B', reason: 'artisan asked us to',
  });
  assert.deepEqual(r.errors, []);
  assert.equal((await ctx.store.get('artisans', 'maker-one')).status, 'unverified');
  assert.deepEqual((await ctx.store.get('culture', 'craft-one')).makers, []);
});

test('re-importing keeps the live version until re-verified', async () => {
  const ctx = ctxOf();
  const keys = await toInReview(ctx);
  await cmd.verify(ctx, keys, { apply: true, by: 'B', note: 'n' });

  const edited = bundle();
  edited.culture[0].title = t('Craft One Edited');
  const r = await cmd.importBundle(ctx, edited, { apply: true, by: 'A' });
  assert.ok(r.notes[0].includes('stays live'));
  assert.equal((await ctx.store.get('culture', 'craft-one')).title.gu, 'Craft One');
});

test('contact needs a recorded consent and stays out of the public document', async () => {
  const ctx = ctxOf();
  await cmd.importBundle(ctx, bundle(), { apply: true, by: 'A' });

  const noConsent = await cmd.contactSet(ctx, {
    artisanId: 'maker-one', phone: '+910000000000',
  }, { apply: true, by: 'A' });
  assert.ok(noConsent.errors.some((e) => e.startsWith('consent')));

  const ok = await cmd.contactSet(ctx, {
    artisanId: 'maker-one',
    phone: '+910000000000',
    consent: { givenAt: '2025-05-01', method: 'written', givenBy: 'TEST PERSON' },
  }, { apply: true, by: 'A' });
  assert.deepEqual(ok.errors, []);

  const pub = await ctx.store.get('artisan_contacts', 'maker-one');
  assert.deepEqual(Object.keys(pub).sort(), ['consent', 'phone']);
  assert.equal((await ctx.store.get('admin_consents', 'maker-one')).method, 'written');

  const rm = await cmd.contactRemove(ctx, 'maker-one', { apply: true, by: 'A', reason: 'asked' });
  assert.deepEqual(rm.errors, []);
  assert.equal(await ctx.store.get('artisan_contacts', 'maker-one'), null);
  assert.ok((await ctx.store.get('admin_consents', 'maker-one')).withdrawnAt);
});

test('contact rejects bad numbers and future consent dates', async () => {
  const ctx = ctxOf();
  await cmd.importBundle(ctx, bundle(), { apply: true, by: 'A' });
  const r = await cmd.contactSet(ctx, {
    artisanId: 'maker-one',
    phone: '12345',
    consent: { givenAt: '2030-01-01', method: 'written', givenBy: 'TEST PERSON' },
  }, { apply: true, by: 'A' });
  assert.ok(r.errors.some((e) => e.startsWith('phone')));
  assert.ok(r.errors.some((e) => e.includes('future')));
});

test('media paths', () => {
  assert.equal(checkMediaPath('drafts/images/a.jpg'), null);
  assert.equal(checkMediaPath('drafts/videos/a.mp4'), null);
  assert.ok(checkMediaPath('images/a.jpg'));            // must be under drafts/
  assert.ok(checkMediaPath('drafts/images/a.exe'));     // wrong file type
  assert.ok(checkMediaPath('drafts/images/../a.jpg'));  // no path tricks
  assert.ok(publicUrl('b', 'images/a.jpg').endsWith('images%2Fa.jpg?alt=media'));
});
test('a route publishes only once its stops are published, with stop summaries', async () => {
  const ctx = ctxOf();
  const route = {
    routes: [{
      id: 'route-one',
      title: t('Route One'),
      region: 'kutch',
      day1: [{ id: 'craft-one', kind: 'culture' }, { id: 'maker-one', kind: 'artisan' }],
      day2: [{ id: 'craft-one', kind: 'culture' }],
    }],
  };
  // A route needs a region and a first day.
  const bad = validateDoc('routes', 'route-x', { id: 'route-x', title: t('X') });
  assert.ok(bad.errors.some((e) => e.includes('region')));
  assert.ok(bad.errors.some((e) => e.includes('day1')));

  assert.deepEqual((await cmd.importBundle(ctx, route, { apply: true, by: 'A' })).errors, []);
  assert.deepEqual((await cmd.submit(ctx, ['routes/route-one'], { apply: true, by: 'A' })).errors, []);
  let r = await cmd.verify(ctx, ['routes/route-one'], { apply: true, by: 'B', note: 'n' });
  assert.ok(r.errors.length > 0); // the stops are not published yet

  const keys = await toInReview(ctx);
  r = await cmd.verify(ctx, [...keys, 'routes/route-one'], { apply: true, by: 'B', note: 'checked' });
  assert.deepEqual(r.errors, []);
  const live = await ctx.store.get('routes', 'route-one');
  assert.equal(live.day1.length, 2);
  assert.equal(live.day1[1].kind, 'artisan');
  assert.equal(live.day1[1].title.gu, 'Maker One');
  assert.equal(live.day2[0].title.gu, 'Craft One');
});

test('a song needs a recording and a rights note to publish, and links its singer', async () => {
  const ctx = ctxOf();
  const song = {
    id: 'song-one', title: t('Song One'), musicType: 'lokgeet',
    singers: ['singer-one'], references: ['Field notes'], releaseYear: 1998,
  };
  const singer = { id: 'singer-one', name: t('Singer One'), references: ['Interview'] };
  const keys = ['singers/singer-one', 'tracks/song-one'];
  const put = async (s) => {
    assert.deepEqual((await cmd.importBundle(ctx, { singers: [singer], tracks: [s] }, { apply: true, by: 'A' })).errors, []);
    assert.deepEqual((await cmd.submit(ctx, keys, { apply: true, by: 'A' })).errors, []);
    return cmd.verify(ctx, keys, { apply: true, by: 'B', note: 'checked' });
  };
  let r = await put(song);
  assert.ok(r.errors.some((e) => e.includes('audioUrl')));
  assert.ok(r.errors.some((e) => e.includes('rightsNote')));
  r = await put({ ...song, audioUrl: 'https://example.com/a.mp3', rightsNote: 'Recorded by the team' });
  assert.deepEqual(r.errors, []);
  const live = await ctx.store.get('tracks', 'song-one');
  assert.equal(live.singers[0].title.gu, 'Singer One');
});

test('song years are real past years', () => {
  const song = (y) => ({ id: 's', title: t('S'), musicType: 'garba', releaseYear: y });
  const now = new Date().getUTCFullYear();
  assert.deepEqual(validateDoc('tracks', 's', song(now)).errors, []);
  assert.ok(validateDoc('tracks', 's', song(now + 1)).errors.length);
  assert.ok(validateDoc('tracks', 's', song(1800)).errors.length);
  assert.ok(validateDoc('tracks', 's', { id: 's', title: t('S'), musicType: 'rock' }).errors.length);
});
