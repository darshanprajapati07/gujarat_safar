import assert from 'node:assert/strict';
import { mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { prepare, sha256 } from '../src/files.js';
import { checkLibrary, completeFiles, emptyLibrary, liveLibrary, mergeLibraries, readLibrary, settle, verifyLive, writeLibrary } from '../src/library.js';

const mp3 = (s = 'a') => Buffer.concat([Buffer.from('ID3'), Buffer.from(s.repeat(50))]);
const entry = (path, body) => ({ path, kind: 'audio', bytes: body.length, sha256: sha256(body), added: '2026-12-17' });
const A = 'audio/a-1.mp3';
const B = 'audio/b-2.mp3';
const reply = (status, body = Buffer.alloc(0)) => ({
  headers: new Headers({ 'access-control-allow-origin': '*', 'cache-control': 'public, immutable' }),
  status, ok: status >= 200 && status < 300, json: async () => JSON.parse(body.toString()), arrayBuffer: async () => new Uint8Array(body).buffer,
});
const tmp = async (t) => { const d = await mkdtemp(join(tmpdir(), 'gs-media-')); t.after(() => rm(d, { recursive: true })); return d; };

test('a name follows the content, so a link never changes meaning', () => {
  const one = prepare('My Song.mp3', mp3('a')).entry.path;
  assert.match(one, /^audio\/my-song-[0-9a-f]{10}\.mp3$/);
  assert.equal(prepare('My Song.mp3', mp3('a')).entry.path, one);
  assert.notEqual(prepare('My Song.mp3', mp3('b')).entry.path, one);
  assert.match(prepare('ગરબો.mp3', mp3()).entry.path, /^audio\/song-[0-9a-f]{10}\.mp3$/);
});

test('the content decides the type, not the file name', () => {
  assert.throws(() => prepare('song.mp3', Buffer.from('<html>not a song</html>')), /Use \.mp3/);
  const video = Buffer.concat([Buffer.from('\0\0\0\x18ftypisom', 'latin1'), Buffer.from('soun vide')]);
  assert.throws(() => prepare('clip.m4a', video), /Use \.mp3/);
  assert.throws(() => prepare('big.mp3', Buffer.concat([mp3(), Buffer.alloc(31 * 1048576)])), /Too big/);
});

test('the place a photo or recording was made is taken out', () => {
  const seg = (m, s) => { const b = Buffer.from(s, 'latin1'); const h = Buffer.from([0xff, m, 0, 0]); h.writeUInt16BE(b.length + 2, 2); return Buffer.concat([h, b]); };
  const jpg = Buffer.concat([Buffer.from([0xff, 0xd8]), seg(0xe0, 'JFIF'), seg(0xe1, 'http://ns.adobe.com GPS 23.0'), Buffer.from([0xff, 0xda, 1, 2, 0xff, 0xd9])]);
  const out = prepare('p.jpg', jpg).body;
  assert.ok(!out.includes('GPS') && out.includes('JFIF') && out.subarray(-2).equals(Buffer.from([0xff, 0xd9])));

  const text = Buffer.from('+23.0225+072.5714/', 'latin1');
  const atom = Buffer.alloc(12 + text.length);
  atom.writeUInt32BE(atom.length, 0);
  atom.set([0xa9, 0x78, 0x79, 0x7a, 0, text.length, 0x15, 0xc7], 4);
  text.copy(atom, 12);
  const m4a = Buffer.concat([Buffer.from('\0\0\0\x18ftypM4A ', 'latin1'), atom, Buffer.from('sound')]);
  const cleaned = prepare('r.m4a', m4a).body;
  assert.equal(cleaned.length, m4a.length);
  assert.ok(!cleaned.includes('+23.0225') && cleaned.includes('sound'));
});

test('merging keeps every song from both lists and honours removals', () => {
  const a = { files: [entry(A, mp3('a'))], removed: [] };
  const b = { files: [entry(B, mp3('b'))], removed: [] };
  assert.deepEqual(mergeLibraries(a, b).files.map((f) => f.path), [A, B]);
  assert.deepEqual(mergeLibraries({ files: [], removed: [A] }, { files: [...a.files, ...b.files], removed: [] }).files.map((f) => f.path), [B]);
});

test('an empty computer gets the live songs back before anything is published', async (t) => {
  const dir = await tmp(t);
  const lib = { files: [entry(A, mp3('a'))], removed: [] };
  assert.deepEqual(await completeFiles(dir, lib, 'x', async () => reply(200, mp3('a'))), [A]);
  assert.deepEqual(await readFile(join(dir, A)), mp3('a'));
  assert.deepEqual(await completeFiles(dir, lib, 'x', async () => { throw new Error('not needed'); }), []);
  await writeFile(join(dir, A), 'damaged');
  await assert.rejects(completeFiles(dir, lib, 'x', async () => reply(200, mp3('z'))), /could not be fetched back/);
});

test('trouble reaching the live list stops the work; only 404 means "new"', async () => {
  assert.equal(await liveLibrary('x', async () => reply(404)), null);
  await assert.rejects(liveLibrary('x', async () => reply(503)), /Nothing was changed/);
  await assert.rejects(liveLibrary('x', async () => { throw new Error('offline'); }), /offline/);
  await assert.rejects(liveLibrary('x', async () => reply(200, Buffer.from('{}'))), /damaged/);
});

test('the list is saved and read back, and bad paths are refused', async (t) => {
  const dir = await tmp(t);
  assert.deepEqual(await readLibrary(dir), emptyLibrary());
  const lib = { files: [entry(A, mp3())], removed: [B] };
  await writeLibrary(dir, lib);
  assert.deepEqual(await readLibrary(dir), lib);
  assert.throws(() => checkLibrary({ files: [entry('../../secret.mp3', mp3())], removed: [] }), /damaged/);
});

test('the live check notices a wrong file and a site that cannot skip ahead', async () => {
  const lib = { files: [entry(A, mp3('a'))], removed: [] };
  const site = (body, partial) => async (_u, o) => (o?.headers?.Range ? (partial ? reply(206, body.subarray(10, 20)) : reply(200, body)) : reply(200, body));
  assert.deepEqual(await verifyLive(lib, [A], 'x', site(mp3('a'), true)), []);
  assert.match((await verifyLive(lib, [A], 'x', site(mp3('b'), true)))[0], /not the same/);
  assert.match((await verifyLive(lib, [A], 'x', site(mp3('a'), false)))[0], /skipping ahead/);
});

test('a slow update is given time; a real fault is still reported', async () => {
  let n = 0;
  assert.deepEqual(await settle(async () => (++n < 3 ? ['not yet'] : []), { wait: 0 }), []);
  assert.equal(n, 3);
  assert.deepEqual(await settle(async () => { throw new Error('offline'); }, { tries: 2, wait: 0 }), ['offline']);
});

test('a camera photo is turned upright, shrunk and stripped of hidden details', async () => {
  const { default: sharp } = await import('sharp');
  const { shrinkPhoto, PHOTO_SIDE } = await import('../src/shrink.js');
  // 4000x3000 noise, stored sideways (EXIF orientation 6) with GPS-like metadata.
  const raw = Buffer.alloc(4000 * 3000 * 3);
  for (let i = 0; i < raw.length; i++) raw[i] = (i * 2654435761) >>> 24;
  const big = await sharp(raw, { raw: { width: 4000, height: 3000, channels: 3 } })
    .withMetadata({ orientation: 6, exif: { IFD0: { Copyright: 'secret place' } } })
    .jpeg({ quality: 95 }).toBuffer();
  const out = await shrinkPhoto(big);
  assert.equal(out.ext, 'jpg');
  // Turned upright: a sideways 4000x3000 becomes portrait.
  assert.equal(out.height, PHOTO_SIDE);
  assert.equal(out.width, 1200);
  assert.ok(out.body.length < big.length);
  const meta = await sharp(out.body).metadata();
  assert.equal(meta.exif, undefined);
  assert.equal(meta.orientation, undefined);
  assert.ok(!out.body.includes('secret place'));
  // And it passes the library's own checks.
  assert.match(prepare('Gir National Park.jpg', out.body).entry.path, /^images\/gir-national-park-[0-9a-f]{10}\.jpg$/);
});

test('a small photo keeps its size; a see-through PNG stays PNG', async () => {
  const { default: sharp } = await import('sharp');
  const { shrinkPhoto } = await import('../src/shrink.js');
  const small = await sharp({ create: { width: 300, height: 200, channels: 3, background: '#a33' } }).jpeg().toBuffer();
  const a = await shrinkPhoto(small);
  assert.deepEqual([a.width, a.height, a.ext], [300, 200, 'jpg']);
  const clear = await sharp({ create: { width: 64, height: 64, channels: 4, background: { r: 0, g: 0, b: 0, alpha: 0 } } }).png().toBuffer();
  assert.equal((await shrinkPhoto(clear)).ext, 'png');
  const webp = await sharp({ create: { width: 50, height: 50, channels: 3, background: '#0a0' } }).webp().toBuffer();
  assert.equal((await shrinkPhoto(webp)).ext, 'jpg');
  await assert.rejects(shrinkPhoto(Buffer.from([0xff, 0xd8, 0xff, 0, 1, 2])), /damaged/);
});
