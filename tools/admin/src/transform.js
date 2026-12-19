'use strict';

const { SCHEMAS, refFields } = require('./schema');

const SEPARATORS = /[\s,.;:!?()[\]{}"'“”‘’\/\\|\-–—_]+/u;
const MIN_PREFIX = 2;
const MAX_PREFIX = 12;
const MAX_KEYWORDS = 100;

function stable(v) {
  if (Array.isArray(v)) return v.map(stable);
  if (v && typeof v === 'object') {
    return Object.fromEntries(Object.keys(v).sort().map((k) => [k, stable(v[k])]));
  }
  return v;
}

const words = (text) => text.toLowerCase().split(SEPARATORS).filter(Boolean);

/** Whole words first (so the cap never drops them), then 2-12 letter prefixes. */
function buildKeywords(collection, doc) {
  const fields = SCHEMAS[collection].searchFields;
  if (!fields) return undefined;
  const texts = [];
  for (const f of fields) {
    const v = doc[f];
    for (const t of Array.isArray(v) ? v : [v]) {
      if (!t) continue;
      texts.push(t.gu);
      if (t.en) texts.push(t.en);
    }
  }
  const all = texts.flatMap(words);
  const set = new Set(all);
  for (const w of all) {
    for (let n = MIN_PREFIX; n < Math.min(w.length, MAX_PREFIX + 1); n++) {
      set.add(w.slice(0, n));
    }
  }
  return [...set].slice(0, MAX_KEYWORDS);
}

const imageOf = (collection, doc) => {
  const main = SCHEMAS[collection].mainImage;
  return doc.thumbUrl || (main ? main(doc) : undefined);
};

/** The small copy of an item embedded in other documents. */
function makeSummary(collection, id, doc) {
  const s = SCHEMAS[collection];
  const out = { id, kind: s.kind, title: doc[s.titleField] };
  const sub = s.subtitleField ? doc[s.subtitleField] : undefined;
  if (sub) out.subtitle = sub;
  const img = imageOf(collection, doc);
  if (img) out.imageUrl = img;
  if (collection === 'culture' && doc.category === 'places') out.isPlace = true;
  // A folk tale's card shows its reading time and keeps its place in the book.
  if (collection === 'stories' && doc.stMinutes) out.minutes = doc.stMinutes;
  if (collection === 'stories' && doc.stOrder) out.order = doc.stOrder;
  if (collection === 'culture' && doc.category === 'people') {
    if (doc.psKind) out.psKind = doc.psKind;
    if (doc.psBorn) out.born = doc.psBorn;
    if (doc.psDied) out.died = doc.psDied;
  }
  return out;
}

/** `resolved` holds the reference fields already turned into summaries. */
function buildLiveDoc(collection, clean, resolved, nowIso) {
  const schema = SCHEMAS[collection];
  const doc = { ...clean, ...resolved };
  if (schema.fields.thumbUrl && !doc.thumbUrl && schema.mainImage) {
    const main = schema.mainImage(doc);
    if (main) doc.thumbUrl = main;
  }
  const keywords = buildKeywords(collection, doc);
  if (keywords) doc.searchKeywords = keywords;
  doc.status = 'verified';
  doc.publishedAt = nowIso;
  return doc;
}

module.exports = { stable, buildKeywords, makeSummary, buildLiveDoc, refFields };