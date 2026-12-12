'use strict';

const { audit } = require('./commands');

const ROLES = ['editor', 'verifier'];

/** Gives an existing Firebase Auth account a role. Replaces any earlier claims. */
async function setRole(ctx, auth, email, { role, selfVerify, apply, by }) {
  const errors = [];
  if (!email || !email.includes('@')) errors.push('give the account email');
  if (!ROLES.includes(role)) errors.push(`--role must be one of ${ROLES.join(', ')}`);
  if (selfVerify && role !== 'verifier') errors.push('--self-verify only applies to verifiers');
  if (apply && !by) errors.push('--by is required');
  if (errors.length) return { errors, notes: [] };

  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch {
    return {
      errors: [`${email}: no such account. Create it in Firebase console > Authentication first.`],
      notes: [],
    };
  }
  const claims = { role, ...(selfVerify ? { selfVerify: true } : {}) };
  if (apply) {
    await auth.setCustomUserClaims(user.uid, claims);
    await audit(ctx, 'set-role', email, by, { role, selfVerify: !!selfVerify });
  }
  return {
    errors: [],
    notes: [
      `${email}: ${role}${selfVerify ? ' (may verify their own submissions)' : ''}`,
      'Takes effect after the person signs out and back in.',
    ],
  };
}

async function removeRole(ctx, auth, email, { apply, by }) {
  if (apply && !by) return { errors: ['--by is required'], notes: [] };
  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch {
    return { errors: [`${email}: no such account`], notes: [] };
  }
  if (apply) {
    await auth.setCustomUserClaims(user.uid, null);
    await audit(ctx, 'remove-role', email, by);
  }
  return { errors: [], notes: [`${email}: role removed`] };
}

module.exports = { setRole, removeRole };