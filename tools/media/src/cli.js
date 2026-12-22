import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, rmSync } from 'node:fs';
import { mkdir, readFile, rename } from 'node:fs/promises';
import { basename, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { prepare } from './files.js';
import { isPhoto, shrinkPhoto } from './shrink.js';
import { completeFiles, emptyLibrary, liveLibrary, mergeLibraries, readLibrary, settle, verifyLive, writeLibrary, writeSafely } from './library.js';

const SITE_ID = 'gujarat-safar-media';
const SITE = `https://${SITE_ID}.web.app`;
const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../../..');
const PUBLIC = join(ROOT, 'media/public');
const INBOX = join(ROOT, 'media/inbox');
const ORIGINALS = join(ROOT, 'media/originals');
const mb = (n) => `${(n / 1048576).toFixed(1)} MB`;

function deploy() {
  const r = spawnSync('firebase deploy --only hosting --config firebase.media.json --project gujarat-safar', { cwd: ROOT, stdio: 'inherit', shell: true });
  if (r.status !== 0) throw new Error('Publishing failed. What was live before is still live. Run this again to retry.');
}

/** This computer's list joined with the live one, with every file present. */
async function current() {
  const live = await liveLibrary(SITE);
  const lib = mergeLibraries(await readLibrary(PUBLIC), live || emptyLibrary());
  const back = await completeFiles(PUBLIC, lib, SITE);
  for (const p of back) console.log(`Fetched back from the live site: ${p}`);
  return { lib, live: live || emptyLibrary() };
}

async function publish(lib, live) {
  await writeLibrary(PUBLIC, lib);
  deploy();
  const had = new Set(live.files.map((f) => f.path));
  const fresh = lib.files.map((f) => f.path).filter((p) => !had.has(p));
  console.log('Checking the live site…');
  const problems = await settle(() => verifyLive(lib, fresh, SITE));
  if (problems.length) throw new Error(`Published, but these need a look:\n  ${problems.join('\n  ')}`);
  return fresh;
}

async function add(args) {
  await mkdir(INBOX, { recursive: true });
  const fromInbox = args.length === 0;
  const paths = fromInbox ? readdirSync(INBOX).filter((n) => !n.startsWith('.')).map((n) => join(INBOX, n)) : args.map((a) => resolve(a));
  if (!paths.length) {
    console.log(`Put songs or photos in this folder, then run this again:\n  ${INBOX}`);
    return;
  }
  const ready = [];
  for (const p of paths) {
    try {
      const raw = await readFile(p);
      if (isPhoto(raw)) {
        const small = await shrinkPhoto(raw);
        const name = basename(p).replace(/\.[^.]+$/, '') + '.' + small.ext;
        ready.push({ from: p, note: `${mb(small.before)} -> ${(small.body.length / 1024).toFixed(0)} KB, ${small.width}x${small.height}`, ...prepare(name, small.body) });
      } else {
        ready.push({ from: p, ...prepare(basename(p), raw) });
      }
    } catch (e) {
      console.log(`NOT ADDED  ${basename(p)}: ${e.message}`);
    }
  }
  if (!ready.length) { process.exitCode = 1; return; }
  const { lib, live } = await current();
  const next = { files: [...lib.files], removed: lib.removed };
  for (const r of ready) {
    r.entry.path = next.files.find((f) => f.sha256 === r.entry.sha256)?.path || r.entry.path;
    next.removed = next.removed.filter((p) => p !== r.entry.path);
    if (next.files.some((f) => f.path === r.entry.path)) continue;
    await writeSafely(join(PUBLIC, r.entry.path), r.body);
    next.files.push({ ...r.entry, added: new Date().toISOString().slice(0, 10) });
    if (r.entry.kind === 'audio' && r.entry.bytes > 8 * 1048576) console.log(`Note: ${basename(r.from)} is ${mb(r.entry.bytes)}. Saved at 128 kbps it would load faster and use less of the free limit.`);
  }
  await publish(mergeLibraries(next, emptyLibrary()), live);
  console.log('\nLive and checked. Choose them in the admin panel, or copy a link:');
  await mkdir(ORIGINALS, { recursive: true });
  for (const r of ready) {
    console.log(`  ${basename(r.from)}${r.note ? `  (${r.note})` : ''}\n    ${SITE}/${r.entry.path}`);
    if (fromInbox) await rename(r.from, join(ORIGINALS, `${r.entry.sha256.slice(0, 10)}-${basename(r.from)}`));
  }
}

async function remove(args) {
  const path = (args[0] || '').replace(`${SITE}/`, '');
  const { lib, live } = await current();
  if (!lib.files.some((f) => f.path === path)) throw new Error('No such file. Run "list" to see them.');
  await publish({ files: lib.files.filter((f) => f.path !== path), removed: [...lib.removed, path] }, live);
  rmSync(join(PUBLIC, path), { force: true });
  console.log(`Removed ${path}. Songs that still use its link will not play.`);
}

async function list() {
  const { files } = (await liveLibrary(SITE)) || emptyLibrary();
  for (const f of files) console.log(`${mb(f.bytes).padStart(8)}  ${SITE}/${f.path}`);
  console.log(`${files.length} file(s), ${mb(files.reduce((n, f) => n + f.bytes, 0))} of 10 GB free space.`);
}

async function check() {
  const lib = (await liveLibrary(SITE)) || emptyLibrary();
  const problems = await verifyLive(lib, lib.files.map((f) => f.path), SITE);
  if (problems.length) throw new Error(problems.join('\n'));
  console.log(`All ${lib.files.length} file(s) are live and unchanged.`);
}

const [command = 'add', ...args] = process.argv.slice(2);
const commands = { add, remove, list, check, publish: async () => { const { lib, live } = await current(); await publish(lib, live); console.log('Live and checked.'); } };
try {
  if (!existsSync(join(ROOT, 'firebase.media.json'))) throw new Error('Run this from the Gujarat Safar project.');
  if (!commands[command]) throw new Error(`Use one of: ${Object.keys(commands).join(', ')}`);
  await commands[command](args);
} catch (e) {
  console.error(`\nSTOPPED: ${e.message}`);
  process.exitCode = 1;
}
