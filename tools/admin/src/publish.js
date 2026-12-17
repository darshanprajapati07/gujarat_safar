'use strict';

const { SCHEMAS, KIND_COLLECTION, refFields } = require('./schema');
const { isObj } = require('./validate');
const { makeSummary } = require('./transform');

const STORAGE_URL =
  /^https:\/\/(firebasestorage\.googleapis\.com|storage\.googleapis\.com|[^/]+\.firebasestorage\.app)\//i;
const DRAFT_PATH = /drafts(\/|%2F)/i;
const PLACEHOLDER = /FILL[ -]IN/i;

function walkStrings(v, fn) {
  if (typeof v === 'string') fn(v);
  else if (Array.isArray(v)) v.forEach((x) => walkStrings(x, fn));
  else if (isObj(v)) Object.values(v).forEach((x) => walkStrings(x, fn));
}

/** Content rules that only matter at the moment of publishing. */
function publishErrors(collection, id, clean) {
  const errors = [];
  const at = `${collection}/${id}`;
  const s = SCHEMAS[collection];

  if (/^test([-_]|$)/i.test(id)) errors.push(`${at}: the id looks like test data`);
  const title = s.titleField ? clean[s.titleField] : null;
  if (title && (/\bTEST\b/.test(title.gu) || /\bTEST\b/.test(title.en || ''))) {
    errors.push(`${at}: the title contains TEST, so it looks like test data`);
  }
  if (s.needsReferences && !(clean.references && clean.references.length)) {
    errors.push(`${at}: at least one entry in "references" is required`);
  }
  for (const f of s.requiredToPublish || []) {
    if (!(f in clean)) errors.push(`${at}.${f}: required before publishing`);
  }
  if (s.hero) {
    const h = s.hero(clean);
    if (h.url && !h.description) {
      errors.push(`${at}: the main image needs a description (for screen readers)`);
    }
  }
  walkStrings(clean, (str) => {
    if (PLACEHOLDER.test(str)) errors.push(`${at}: placeholder text left in: "${str.slice(0, 40)}"`);
    if (STORAGE_URL.test(str) && DRAFT_PATH.test(str)) {
      errors.push(`${at}: a media link still points into drafts/ (run media-promote first)`);
    }
  });
  return errors;
}

/**
 * Turns {id, kind} links into embedded summaries. `lookup(kind, id)` returns
 * the target's data if it is published or part of the same batch.
 */
async function resolveRefs(collection, clean, lookup, errors, at) {
  const resolved = {};
  for (const f of refFields(collection)) {
    const value = clean[f.name];
    if (value === undefined) continue;
    const out = [];
    for (const r of f.many ? value : [value]) {
      if (r.kind === 'place') {
        out.push(r);
        continue;
      }
      const target = await lookup(r.kind, r.id);
      if (!target) {
        errors.push(`${at}.${f.name}: ${r.kind} "${r.id}" is not published or in this batch`);
        continue;
      }
      out.push(makeSummary(KIND_COLLECTION[r.kind], r.id, target));
    }
    if (f.many) resolved[f.name] = out;
    else if (out[0]) resolved[f.name] = out[0];
  }
  return resolved;
}

module.exports = { publishErrors, resolveRefs };