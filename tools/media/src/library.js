import { access, mkdir, readFile, rename, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { sha256 } from './files.js';

const PATH_RE = /^(audio|images)\/[a-z0-9-]+\.(mp3|m4a|ogg|jpg|png)$/;
export const emptyLibrary = () => ({ files: [], removed: [] });

export function checkLibrary(lib) {
  if (!lib || !Array.isArray(lib.files) || !Array.isArray(lib.removed)) throw new Error('The song list is damaged.');
  for (const f of lib.files) {
    if (!PATH_RE.test(f.path) || !/^[0-9a-f]{64}$/.test(f.sha256) || !(f.bytes > 0)) throw new Error(`The song list is damaged at ${f.path}.`);
  }
  for (const p of lib.removed) if (!PATH_RE.test(p)) throw new Error('The song list is damaged.');
  return lib;
}

/** Everything either list knows, less what was removed on purpose. */
export function mergeLibraries(a, b) {
  const removed = [...new Set([...a.removed, ...b.removed])].sort();
  const files = new Map();
  for (const f of [...b.files, ...a.files]) if (!removed.includes(f.path)) files.set(f.path, f);
  return { files: [...files.values()].sort((x, y) => x.path.localeCompare(y.path)), removed };
}

/** Writes beside the target and then swaps, so a power cut can't leave half a file. */
export async function writeSafely(path, data) {
  await mkdir(dirname(path), { recursive: true });
  await writeFile(`${path}.part`, data);
  await rename(`${path}.part`, path);
}

export async function readLibrary(dir) {
  let text;
  try {
    text = await readFile(join(dir, 'library.json'), 'utf8');
  } catch (e) {
    if (e.code === 'ENOENT') return emptyLibrary();
    throw e;
  }
  return checkLibrary(JSON.parse(text));
}

export const writeLibrary = (dir, lib) => writeSafely(join(dir, 'library.json'), `${JSON.stringify(lib, null, 1)}\n`);

/**
 * The list that is live now. Null only when nothing was ever published.
 * Any other trouble stops the work: publishing blind could take songs away.
 */
export async function liveLibrary(site, fetcher = fetch) {
  const r = await fetcher(`${site}/library.json?t=${Date.now()}`, { cache: 'no-store' });
  if (r.status === 404) return null;
  if (!r.ok) throw new Error(`The live site answered ${r.status}. Nothing was changed. Try again later.`);
  return checkLibrary(await r.json());
}

/** Makes sure every listed file is here and unchanged; fetches missing ones back from the live site. */
export async function completeFiles(dir, lib, site, fetcher = fetch) {
  const restored = [];
  for (const f of lib.files) {
    const at = join(dir, f.path);
    let here = null;
    try { await access(at); here = await readFile(at); } catch { /* fetched below */ }
    if (here && sha256(here) === f.sha256) continue;
    const r = await fetcher(`${site}/${f.path}`);
    const body = r.ok ? Buffer.from(await r.arrayBuffer()) : null;
    if (!body || sha256(body) !== f.sha256) throw new Error(`${f.path} is missing on this computer and could not be fetched back. Nothing was changed.`);
    await writeSafely(at, body);
    restored.push(f.path);
  }
  return restored;
}

/** Checks again for a while: a new version takes some seconds to reach every Firebase server. */
export async function settle(check, { tries = 8, wait = 4000 } = {}) {
  let problems = [];
  for (let i = 0; i < tries; i++) {
    if (i) await new Promise((r) => setTimeout(r, wait));
    try { problems = await check(); } catch (e) { problems = [e.message]; }
    if (!problems.length) break;
  }
  return problems;
}

/** Reads each file back from the live site, whole and in part (the player needs parts to skip ahead). */
export async function verifyLive(lib, paths, site, fetcher = fetch) {
  const problems = [];
  const list = await fetcher(`${site}/library.json`);
  if (list.headers.get('access-control-allow-origin') !== '*') problems.push('the admin panel is not allowed to read the list');
  for (const f of lib.files.filter((x) => paths.includes(x.path))) {
    const r = await fetcher(`${site}/${f.path}`);
    if (!r.ok) { problems.push(`${f.path}: the site answered ${r.status}`); continue; }
    if (!/immutable/.test(r.headers.get('cache-control') || '')) problems.push(`${f.path}: phones are not told to keep it`);
    if (sha256(Buffer.from(await r.arrayBuffer())) !== f.sha256) problems.push(`${f.path}: not the same file`);
    if (f.kind === 'audio') {
      const part = await fetcher(`${site}/${f.path}`, { headers: { Range: 'bytes=10-19' } });
      const got = await part.arrayBuffer();
      if (part.status !== 206 || got.byteLength !== 10) problems.push(`${f.path}: skipping ahead does not work`);
    }
  }
  return problems;
}
