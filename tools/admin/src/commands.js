'use strict';

const { SCHEMAS, REGIONS, KIND_COLLECTION, refFields } = require('./schema');
const {
  ID_RE, parseBundle, validateDoc, httpsUrl, phoneOk, emailOk, isObj,
} = require('./validate');
const { buildLiveDoc, makeSummary, stable } = require('./transform');
const { publishErrors, resolveRefs } = require('./publish');

const DRAFTS = 'admin_drafts';
const AUDIT = 'admin_audit';
const CONSENTS = 'admin_consents';
const CONTACTS = 'artisan_contacts';
const LIVE = ['regions', 'culture', 'artisans', 'products', 'stories', 'videos', 'events', 'routes',
  'singers', 'tracks', 'playlists', 'stalls'];
const CONSENT_METHODS = ['written', 'recorded-verbal', 'in-person-form'];

const draftId = (collection, id) => `${collection}__${id}`;

function parseKey(key) {
  const m = /^([a-z]+)\/([A-Za-z0-9-]+)$/.exec(key);
  if (!m || !SCHEMAS[m[1]]) return null;
  // Region documents use the app's own ids (northGujarat …); others are lowercase.
  const ok = m[1] === 'regions' ? REGIONS.includes(m[2]) : /^[a-z0-9-]+$/.test(m[2]);
  return ok ? { collection: m[1], id: m[2] } : null;
}

async function loadDraft(ctx, key) {
  const k = parseKey(key);
  return k ? ctx.store.get(DRAFTS, draftId(k.collection, k.id)) : null;
}

async function audit(ctx, action, target, by, extra = {}) {
  await ctx.store.add(AUDIT, { action, target, by, at: ctx.now(), ...extra });
}

const same = (a, b) => JSON.stringify(stable(a)) === JSON.stringify(stable(b));

/** Validate a bundle and write each item as an unverified draft. */
async function importBundle(ctx, bundle, { apply, by }) {
  const { errors, items } = parseBundle(bundle);
  if (apply && !by) errors.push('--by is required');
  if (errors.length) return { errors, notes: [] };
  const notes = [];
  for (const it of items) {
    const existing = await ctx.store.get(DRAFTS, draftId(it.collection, it.id));
    const live = await ctx.store.get(it.collection, it.id);
    const stays = live && live.status === 'verified'
      ? ' (the published version stays live until the new one is verified)'
      : '';
    notes.push(`${it.key}: ${existing ? 'update draft' : 'new draft'}${stays}`);
    if (apply) {
      await ctx.store.set(DRAFTS, draftId(it.collection, it.id), {
        collection: it.collection,
        id: it.id,
        status: 'unverified',
        data: it.clean,
        updatedAt: ctx.now(),
        updatedBy: by,
      });
    }
  }
  if (apply) await audit(ctx, 'import', `${items.length} item(s)`, by);
  return { errors: [], notes };
}

/** unverified -> inReview. */
async function submit(ctx, keys, { apply, by }) {
  const errors = [];
  if (apply && !by) errors.push('--by is required');
  const plan = [];
  for (const key of keys) {
    const d = await loadDraft(ctx, key);
    if (!d) { errors.push(`${key}: no draft (import it first)`); continue; }
    if (d.status !== 'unverified') {
      errors.push(`${key}: status is "${d.status}", expected "unverified"`);
      continue;
    }
    const re = validateDoc(d.collection, d.id, d.data);
    if (re.errors.length) { errors.push(...re.errors); continue; }
    plan.push({ key, d });
  }
  if (errors.length) return { errors, notes: [] };
  for (const { key, d } of plan) {
    if (apply) {
      await ctx.store.set(DRAFTS, draftId(d.collection, d.id), {
        ...d, status: 'inReview', submittedBy: by, submittedAt: ctx.now(),
      });
      await audit(ctx, 'submit', key, by);
    }
  }
  return { errors: [], notes: plan.map((p) => `${p.key}: unverified -> inReview`) };
}

/**
 * inReview -> published. All-or-nothing: if any item fails the gate, nothing
 * is written. Links may point at published items or at items in this batch.
 */
async function verify(ctx, keys, { apply, by, note, selfVerify }) {
  const errors = [];
  if (!by) errors.push('--by is required');
  if (!note) errors.push('--note is required (say how the content was checked)');

  const drafts = new Map();
  for (const key of keys) {
    const d = await loadDraft(ctx, key);
    if (!d) { errors.push(`${key}: no draft`); continue; }
    if (d.status !== 'inReview') {
      errors.push(`${key}: status is "${d.status}", expected "inReview" (run submit first)`);
      continue;
    }
    if (d.submittedBy && d.submittedBy === by && !selfVerify) {
      errors.push(`${key}: submitted by ${by}; a second person must verify (or pass --self-verify)`);
      continue;
    }
    drafts.set(key, d);
  }

  const lookup = async (kind, id) => {
    const col = KIND_COLLECTION[kind];
    const inBatch = drafts.get(`${col}/${id}`);
    if (inBatch) return inBatch.data;
    const live = await ctx.store.get(col, id);
    return live && live.status === 'verified' ? live : null;
  };

  const built = [];
  for (const [key, d] of drafts) {
    const re = validateDoc(d.collection, d.id, d.data);
    errors.push(...re.errors);
    if (re.errors.length) continue;
    errors.push(...publishErrors(d.collection, d.id, re.clean));
    const resolved = await resolveRefs(d.collection, re.clean, lookup, errors, key);
    built.push({ key, d, live: buildLiveDoc(d.collection, re.clean, resolved, ctx.now()) });
  }
  if (errors.length) return { errors, notes: [] };

  const notes = built.map((b) => `${b.key}: passes the gate -> ${apply ? 'published' : 'ready to publish'}`);
  if (!apply) return { errors: [], notes };

  for (const { key, d, live } of built) {
    await ctx.store.set(d.collection, d.id, live);
    await ctx.store.set(DRAFTS, draftId(d.collection, d.id), {
      ...d, status: 'verified', verifiedBy: by, verifiedAt: ctx.now(),
    });
    await audit(ctx, 'verify', key, by, { note });
  }
  const sync = await syncSummaries(ctx, { apply: true, by });
  return { errors: [], notes: [...notes, ...sync.notes] };
}

/** Takes published items offline (kept, but the rules no longer serve them). */
async function unpublish(ctx, keys, { apply, by, reason }) {
  const errors = [];
  if (!reason) errors.push('--reason is required');
  if (apply && !by) errors.push('--by is required');
  const plan = [];
  for (const key of keys) {
    const k = parseKey(key);
    const live = k ? await ctx.store.get(k.collection, k.id) : null;
    if (!live || live.status !== 'verified') {
      errors.push(`${key}: not currently published`);
      continue;
    }
    plan.push({ key, k, live });
  }
  if (errors.length) return { errors, notes: [] };
  const notes = plan.map((p) => `${p.key}: published -> offline`);
  if (!apply) return { errors: [], notes };

  for (const { key, k, live } of plan) {
    await ctx.store.set(k.collection, k.id, { ...live, status: 'unverified' });
    const d = await ctx.store.get(DRAFTS, draftId(k.collection, k.id));
    if (d) await ctx.store.set(DRAFTS, draftId(k.collection, k.id), { ...d, status: 'unverified' });
    await audit(ctx, 'unpublish', key, by, { reason });
  }
  const sync = await syncSummaries(ctx, { apply: true, by });
  return { errors: [], notes: [...notes, ...sync.notes] };
}

/**
 * Refreshes embedded summaries on published documents and removes links to
 * anything that is no longer published, so titles never outlive their page.
 */
async function syncSummaries(ctx, { apply, by }) {
  const notes = [];
  const cache = new Map();
  const target = async (kind, id) => {
    const col = KIND_COLLECTION[kind];
    const k = `${col}/${id}`;
    if (!cache.has(k)) cache.set(k, await ctx.store.get(col, id));
    const d = cache.get(k);
    return d && d.status === 'verified' ? d : null;
  };

  let changed = 0;
  for (const collection of LIVE) {
    for (const { id, data } of await ctx.store.list(collection)) {
      if (data.status !== 'verified') continue;
      const next = { ...data };
      for (const f of refFields(collection)) {
        const value = data[f.name];
        if (value === undefined) continue;
        const out = [];
        for (const r of f.many ? value : [value]) {
          if (!r) continue;
          if (r.kind === 'place') { out.push(r); continue; }
          const t = await target(r.kind, r.id);
          if (!t) {
            notes.push(`${collection}/${id}.${f.name}: removed ${r.kind} "${r.id}" (not published)`);
            continue;
          }
          out.push(makeSummary(KIND_COLLECTION[r.kind], r.id, t));
        }
        if (f.many) next[f.name] = out;
        else if (out[0]) next[f.name] = out[0];
        else delete next[f.name];
      }
      if (!same(next, data)) {
        changed += 1;
        notes.push(`${collection}/${id}: summaries updated`);
        if (apply) await ctx.store.set(collection, id, next);
      }
    }
  }
  if (apply && changed) await audit(ctx, 'sync', `${changed} document(s)`, by || 'system');
  return { errors: [], notes };
}

/** Writes a contact only together with a recorded consent. */
async function contactSet(ctx, input, { apply, by }) {
  const errors = [];
  if (apply && !by) errors.push('--by is required');
  if (!isObj(input)) return { errors: [...errors, 'the file must contain a JSON object'], notes: [] };

  const allowed = new Set(['artisanId', 'phone', 'whatsapp', 'email', 'website', 'upi', 'address', 'consent']);
  for (const k of Object.keys(input)) {
    if (!allowed.has(k) && !k.startsWith('_')) errors.push(`${k}: unknown field`);
  }
  const id = input.artisanId;
  if (typeof id !== 'string' || !ID_RE.test(id)) errors.push('artisanId: required');

  const contact = {};
  if (input.phone !== undefined) {
    if (phoneOk(input.phone)) contact.phone = input.phone.trim();
    else errors.push('phone: needs the country code, e.g. "+91 ..."');
  }
  if (input.whatsapp !== undefined) {
    if (phoneOk(input.whatsapp)) contact.whatsapp = input.whatsapp.trim();
    else errors.push('whatsapp: needs the country code, e.g. "+91 ..."');
  }
  if (input.email !== undefined) {
    if (emailOk(input.email)) contact.email = input.email.trim();
    else errors.push('email: not a valid address');
  }
  if (input.website !== undefined) {
    const u = httpsUrl(input.website);
    if (u) contact.website = u;
    else errors.push('website: must be an https link');
  }
  if (input.upi !== undefined) {
    // The maker's own UPI ID, for buyers to pay their orders (shop).
    const u = typeof input.upi === 'string' ? input.upi.trim() : '';
    if (/^[A-Za-z0-9._-]{2,256}@[A-Za-z]{2,64}$/.test(u)) contact.upi = u;
    else errors.push('upi: a UPI ID such as "name@okbank"');
  }
  if (input.address !== undefined) {
    const a = typeof input.address === 'string' ? input.address.trim() : '';
    if (a.length >= 5 && a.length <= 300) contact.address = a;
    else errors.push('address: the workshop address, 5 to 300 characters');
  }
  if (!Object.keys(contact).length) errors.push('give at least one of phone, whatsapp, email, website, upi, address');

  const c = input.consent;
  if (!isObj(c)) {
    errors.push('consent: required {"givenAt": "YYYY-MM-DD", "method": "...", "givenBy": "..."}');
  } else {
    const today = ctx.now().slice(0, 10);
    if (!/^\d{4}-\d{2}-\d{2}$/.test(c.givenAt || '') || Number.isNaN(Date.parse(c.givenAt))) {
      errors.push('consent.givenAt: must be a real date like 2025-01-31');
    } else if (c.givenAt > today) {
      errors.push('consent.givenAt: cannot be in the future');
    }
    if (!CONSENT_METHODS.includes(c.method)) {
      errors.push(`consent.method: must be one of ${CONSENT_METHODS.join(', ')}`);
    }
    if (typeof c.givenBy !== 'string' || !c.givenBy.trim()) {
      errors.push('consent.givenBy: who gave the consent');
    }
  }
  if (errors.length) return { errors, notes: [] };

  const exists =
    (await ctx.store.get(DRAFTS, draftId('artisans', id))) ||
    (await ctx.store.get('artisans', id));
  if (!exists) return { errors: [`artisans/${id}: no such artisan (import it first)`], notes: [] };

  if (apply) {
    await ctx.store.set(CONTACTS, id, { consent: true, ...contact });
    await ctx.store.set(CONSENTS, id, {
      artisanId: id,
      givenAt: c.givenAt,
      method: c.method,
      givenBy: c.givenBy.trim(),
      ...(c.note ? { note: String(c.note) } : {}),
      recordedBy: by,
      recordedAt: ctx.now(),
    });
    await audit(ctx, 'contact-set', `artisans/${id}`, by);
  }
  return {
    errors: [],
    notes: [
      `artisans/${id}: contact (${Object.keys(contact).join(', ')}) with consent recorded`,
      'it becomes visible in the app only while the artisan is published',
    ],
  };
}

/** Withdraws consent: deletes the contact and keeps a record of the withdrawal. */
async function contactRemove(ctx, id, { apply, by, reason }) {
  const errors = [];
  if (!reason) errors.push('--reason is required');
  if (apply && !by) errors.push('--by is required');
  const existing = await ctx.store.get(CONTACTS, id);
  if (!existing) errors.push(`artisans/${id}: no contact record`);
  if (errors.length) return { errors, notes: [] };
  if (apply) {
    await ctx.store.delete(CONTACTS, id);
    const rec = await ctx.store.get(CONSENTS, id);
    await ctx.store.set(CONSENTS, id, {
      ...(rec || { artisanId: id }),
      withdrawnAt: ctx.now(),
      withdrawnBy: by,
      withdrawalReason: reason,
    });
    await audit(ctx, 'contact-remove', `artisans/${id}`, by, { reason });
  }
  return { errors: [], notes: [`artisans/${id}: contact deleted, consent marked withdrawn`] };
}

async function statusReport(ctx) {
  const drafts = await ctx.store.list(DRAFTS);
  const lines = [];
  for (const col of LIVE) {
    const counts = { unverified: 0, inReview: 0, verified: 0 };
    for (const d of drafts.filter((x) => x.data.collection === col)) {
      counts[d.data.status] = (counts[d.data.status] || 0) + 1;
    }
    const live = (await ctx.store.list(col)).filter((d) => d.data.status === 'verified').length;
    lines.push(
      `${col.padEnd(10)} drafts: ${counts.unverified} unverified, ${counts.inReview} in review, ` +
        `${counts.verified} published | public now: ${live}`,
    );
  }
  return { errors: [], notes: lines };
}

module.exports = {
  DRAFTS, importBundle, submit, verify, unpublish, syncSummaries,
  contactSet, contactRemove, statusReport, audit, parseKey,
};