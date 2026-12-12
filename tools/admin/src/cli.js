#!/usr/bin/env node
'use strict';

const fs = require('node:fs');
const { parseArgs } = require('node:util');
const { parseBundle } = require('./validate');
const cmd = require('./commands');
const roles = require('./roles');
const { purge } = require('./purge');

const HELP = `Gujarat Safar admin toolkit (everything is a dry run unless you add --apply)

  validate <file.json>                       check a bundle offline
  import <file.json>                         write unverified drafts
  submit <col/id ...> | --bundle f.json      unverified -> inReview
  verify <col/id ...> | --bundle f.json      inReview -> published (needs --note)
  unpublish <col/id ...> --reason "..."      take published items offline
  sync                                       refresh/clean embedded summaries
  status                                     counts per collection
  contact-set <file.json>                    save a contact WITH a consent record
  contact-remove <artisanId> --reason "..."  withdraw consent, delete contact
  media-upload <local file> <drafts/...>     upload to the private area
  media-promote <drafts/...> --rights "..."  make a file public
  set-role <uid> --role <role>              assign custom claim role to user
  remove-role <uid>                          remove custom claim role from user
  purge <col/id ...> | --bundle f.json       permanently remove items

Options: --project <id> (required except validate)  --apply  --by "<name>"
         --note "..."  --reason "..."  --rights "..."  --bundle <file>
         --bucket <name>  --self-verify`;

const MUTATING = new Set([
  'import', 'submit', 'verify', 'unpublish', 'sync', 'contact-set',
  'contact-remove', 'media-upload', 'media-promote', 'set-role', 'remove-role', 'purge',
]);

const fail = (msg) => {
  console.error(msg);
  process.exit(1);
};
const readJson = (file) => {
  try {
    return JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch (e) {
    return fail(`Cannot read ${file}: ${e.message}`);
  }
};

function print(res, apply) {
  (res.notes || []).forEach((n) => console.log('  ' + n));
  (res.errors || []).forEach((e) => console.error('  ERROR ' + e));
  if (res.errors && res.errors.length) {
    console.error(`\n${res.errors.length} problem(s). Nothing was written.`);
    process.exitCode = 1;
    return;
  }
  console.log(apply ? '\nDone.' : '\nDRY RUN: nothing was written. Add --apply to do it for real.');
}

function keysFrom(args, bundlePath) {
  const keys = [...args];
  if (bundlePath) {
    const { errors, items } = parseBundle(readJson(bundlePath));
    if (errors.length) fail(errors.join('\n'));
    keys.push(...items.map((i) => i.key));
  }
  if (!keys.length) fail('give keys like culture/my-craft, or --bundle file.json');
  return keys;
}

async function main() {
  const { positionals, values: v } = parseArgs({
    allowPositionals: true,
    options: {
      project: { type: 'string' }, apply: { type: 'boolean' },
      by: { type: 'string' }, note: { type: 'string' },
      reason: { type: 'string' }, rights: { type: 'string' },
      bundle: { type: 'string' }, bucket: { type: 'string' },
      'self-verify': { type: 'boolean' }, role: { type: 'string' },
    },
  });
  const [command, ...args] = positionals;
  if (!command || command === 'help') return console.log(HELP);

  if (command === 'validate') {
    if (!args[0]) fail('usage: validate <file.json>');
    const { errors, items } = parseBundle(readJson(args[0]));
    items.forEach((i) => console.log(`  ${i.key}`));
    errors.forEach((e) => console.error('  ERROR ' + e));
    if (errors.length) process.exitCode = 1;
    else console.log(`\n${items.length} item(s) are valid.`);
    return;
  }

  if (!v.project) fail('--project <id> is required');
  const apply = !!v.apply;
  if (apply && MUTATING.has(command) && !v.by) fail('--by "<your name>" is required with --apply');

  const { connect } = require('./firebase');
  const fb = connect(v.project, v.bucket);
  console.log(fb.describe + (apply ? '  [APPLY]' : '  [dry run]') + '\n');
  const ctx = { store: fb.store, now: () => new Date().toISOString() };
  const o = { apply, by: v.by, note: v.note, reason: v.reason, selfVerify: !!v['self-verify'] };

  switch (command) {
    case 'set-role':
      return print(await roles.setRole(ctx, fb.auth(), args[0], { ...o, role: v.role }), apply);
    case 'remove-role':
      return print(await roles.removeRole(ctx, fb.auth(), args[0], o), apply);
    case 'purge':
      return print(await purge(ctx, keysFrom(args, v.bundle), o), apply);

    case 'import':
      return print(await cmd.importBundle(ctx, readJson(args[0]), o), apply);
    case 'submit':
      return print(await cmd.submit(ctx, keysFrom(args, v.bundle), o), apply);
    case 'verify':
      return print(await cmd.verify(ctx, keysFrom(args, v.bundle), o), apply);
    case 'unpublish':
      return print(await cmd.unpublish(ctx, keysFrom(args, v.bundle), o), apply);
    case 'sync':
      return print(await cmd.syncSummaries(ctx, o), apply);
    case 'status':
      return print(await cmd.statusReport(ctx), true);
    case 'contact-set':
      return print(await cmd.contactSet(ctx, readJson(args[0]), o), apply);
    case 'contact-remove':
      return print(await cmd.contactRemove(ctx, args[0], o), apply);
    case 'media-upload': {
      const media = require('./media');
      return print(await media.uploadDraft(fb.bucket(), args[0], args[1], o), apply);
    }
    case 'media-promote': {
      const media = require('./media');
      return print(
        await media.promote(ctx, fb.bucket(), args[0], { ...o, rights: v.rights }),
        apply,
      );
    }
    default:
      return fail(`Unknown command "${command}".\n\n${HELP}`);
  }
}

main().catch((e) => fail(`Failed: ${e.message}`));