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