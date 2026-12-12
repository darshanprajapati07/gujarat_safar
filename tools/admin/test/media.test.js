'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { validateDoc, mediaProblem } = require('../src/validate');

// Test data only. Nothing here describes a real craft or person.
const t = (gu) => ({ gu });

test('videoUrl must be a video file, not a web page', () => {
  const page = validateDoc('culture', 'a', {
    title: t('T'), videoUrl: 'https://example.org/tourist-place/somewhere/',
  });
  assert.ok(page.errors.some((e) => /videoUrl: must link to a video file/.test(e)));

  const file = validateDoc('culture', 'a', { title: t('T'), videoUrl: 'https://example.org/a.mp4' });
  assert.deepEqual(file.errors, []);

  const storage = validateDoc('culture', 'a', {
    title: t('T'),
    videoUrl: 'https://firebasestorage.googleapis.com/v0/b/x/o/videos%2Fa.mp4?alt=media',
  });
  assert.deepEqual(storage.errors, []);
});

test('image fields reject web pages and documents', () => {
  assert.match(mediaProblem('https://example.org/crafts/page.html', 'image'), /image file/);
  assert.match(mediaProblem('https://example.org/docs/booklet.pdf', 'image'), /image file/);
  assert.match(mediaProblem('https://example.org/folder/', 'image'), /image file/);
  assert.equal(mediaProblem('https://example.org/photo.jpg', 'image'), null);
  // CDNs without an extension are allowed.
  assert.equal(mediaProblem('https://cdn.example.org/images/abc123', 'image'), null);

  const doc = validateDoc('culture', 'a', { title: t('T'), thumbUrl: 'https://example.org/x.html' });
  assert.ok(doc.errors.some((e) => /thumbUrl: must link to an image file/.test(e)));
});

test('gallery image urls are checked too', () => {
  const doc = validateDoc('products', 'p', {
    name: t('P'), images: [{ url: 'https://example.org/page.htm' }],
  });
  assert.ok(doc.errors.some((e) => /images\[0\]\.url: must link to an image file/.test(e)));
});

test('events: dates must be real and in order', () => {
  const base = { title: t('T'), references: ['S'] };
  assert.deepEqual(validateDoc('events', 'e', { ...base, startDate: '2026-12-01', endDate: '2027-02-20' }).errors, []);
  assert.ok(validateDoc('events', 'e', { ...base, startDate: '2026-02-30' }).errors.some((e) => /real date/.test(e)));
  assert.ok(validateDoc('events', 'e', { ...base, startDate: '01/12/2026' }).errors.some((e) => /YYYY-MM-DD/.test(e)));
  assert.ok(validateDoc('events', 'e', { ...base, startDate: '2026-12-05', endDate: '2026-12-01' }).errors.some((e) => /before startDate/.test(e)));
  assert.ok(validateDoc('events', 'e', { title: t('T') }).errors.some((e) => /startDate: required/.test(e)));
  assert.ok(validateDoc('events', 'e', { ...base, startDate: '2026-12-01', eventType: 'party' }).errors.length > 0);
});

test('audioUrl must be an audio file, not a web page', () => {
  const page = validateDoc('stories', 's', {
    title: t('T'), audioUrl: 'https://example.org/podcast/episode-1/',
  });
  assert.ok(page.errors.some((e) => /audioUrl: must link to an audio file/.test(e)));
  assert.deepEqual(
    validateDoc('stories', 's', { title: t('T'), audioUrl: 'https://example.org/a.mp3', narrator: t('N') }).errors,
    [],
  );
  assert.deepEqual(
    validateDoc('culture', 'c', {
      title: t('T'),
      audioUrl: 'https://firebasestorage.googleapis.com/v0/b/x/o/audio%2Fa.m4a?alt=media',
    }).errors,
    [],
  );
  // An audio file is not an image.
  assert.match(mediaProblem('https://example.org/a.mp3', 'image'), /image file/);
});
