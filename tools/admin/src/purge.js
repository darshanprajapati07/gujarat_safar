'use strict';

const { DRAFTS, syncSummaries, audit, parseKey } = require('./commands');

/** Deletes drafts and live copies for good (unlike unpublish, which hides). */
async function purge(ctx, keys, { apply, by, reason }) {
  const errors = [];
  if (!reason) errors.push('--reason is required');
  if (apply && !by) errors.push('--by is required');
  const plan = [];
  for (const key of keys) {
    const k = parseKey(key);
    if (!k) errors.push(`${key}: not a key like culture/my-craft`);
    else plan.push({ key, ...k });
  }
  if (errors.length) return { errors, notes: [] };

  const notes = plan.map(
    (p) => `${p.key}: delete draft and live copy${p.collection === 'artisans' ? ' and contact' : ''}`,
  );
  if (!apply) return { errors: [], notes };

  for (const p of plan) {
    await ctx.store.delete(p.collection, p.id);
    await ctx.store.delete(DRAFTS, `${p.collection}__${p.id}`);
    if (p.collection === 'artisans') await ctx.store.delete('artisan_contacts', p.id);
    await audit(ctx, 'purge', p.key, by, { reason });
  }
  const sync = await syncSummaries(ctx, { apply: true, by });
  return { errors: [], notes: [...notes, ...sync.notes] };
}

module.exports = { purge };