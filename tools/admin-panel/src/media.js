import {
  deleteObject, getBytes, getMetadata, ref, uploadBytes, uploadBytesResumable,
} from 'firebase/storage';
import { bucket, storage } from './fb.js';

const MAX = { image: 10 * 1024 * 1024, video: 100 * 1024 * 1024, audio: 30 * 1024 * 1024 };
/**
 * File storage needs Firebase's paid plan, which this project does not use.
 * Songs and photos come from the media library instead (tools/media).
 * If Storage is ever switched on, set this to true: upload buttons return.
 */
export const STORAGE_ON = false;
export const LIBRARY = 'https://gujarat-safar-media.web.app';

/** The files in the media library, newest first. kind: 'audio' or 'image'. */
export async function libraryFiles(kind) {
  let r;
  try {
    r = await fetch(`${LIBRARY}/library.json`, { cache: 'no-store' });
  } catch {
    throw new Error('Could not reach the media library. Check the internet and try again.');
  }
  if (r.status === 404) return [];
  if (!r.ok) throw new Error(`The media library answered ${r.status}. Try again later.`);
  const { files } = await r.json();
  return files.filter((f) => f.kind === kind)
    .sort((a, b) => (b.added || '').localeCompare(a.added || '') || a.path.localeCompare(b.path))
    .map((f) => ({ ...f, url: `${LIBRARY}/${f.path}`, name: f.path.split('/').pop() }));
}

const DRAFT_URL =
  /^https:\/\/firebasestorage\.googleapis\.com\/v0\/b\/([^/]+)\/o\/(drafts(?:%2F|\/)[^?]+)\?alt=media$/i;

export const mediaUrl = (path) =>
  `https://firebasestorage.googleapis.com/v0/b/${bucket}/o/${encodeURIComponent(path)}?alt=media`;

const slug = (s) =>
  (s || 'item').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 40) || 'item';

/** Shrinks to 1600 px and re-encodes as JPEG, which also drops GPS/camera data. */
async function resizeImage(file, maxEdge = 1600) {
  const bmp = await createImageBitmap(file);
  const scale = Math.min(1, maxEdge / Math.max(bmp.width, bmp.height));
  const canvas = document.createElement('canvas');
  canvas.width = Math.round(bmp.width * scale);
  canvas.height = Math.round(bmp.height * scale);
  canvas.getContext('2d').drawImage(bmp, 0, 0, canvas.width, canvas.height);
  return new Promise((resolve, reject) =>
    canvas.toBlob((b) => (b ? resolve(b) : reject(new Error('Could not convert the image'))), 'image/jpeg', 0.85));
}

function pickFile(accept) {
  return new Promise((resolve) => {
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = accept;
    input.onchange = () => resolve(input.files[0] || null);
    input.oncancel = () => resolve(null);
    input.click();
  });
}

/** Uploads to the private drafts/ area. Returns its link, or null if cancelled. */
export async function uploadDraft(kind, itemId, onProgress) {
  const file = await pickFile(kind === 'video' ? 'video/mp4' : kind === 'audio' ? '.mp3,.m4a,.ogg' : 'image/jpeg,image/png,image/webp');
  if (!file) return null;
  let body = file;
  let ext = 'mp4';
  let type = 'video/mp4';
  if (kind === 'video') {
    if (file.type !== 'video/mp4') throw new Error('Videos must be .mp4 files');
  } else if (kind === 'audio') {
    ext = (/\.([a-z0-9]+)$/i.exec(file.name) || [])[1]?.toLowerCase();
    type = { mp3: 'audio/mpeg', m4a: 'audio/mp4', ogg: 'audio/ogg' }[ext];
    if (!type) throw new Error('Audio must be an .mp3, .m4a or .ogg file');
  } else {
    body = await resizeImage(file);
    ext = 'jpg';
    type = 'image/jpeg';
  }
  if (body.size > MAX[kind]) throw new Error(`File too large (max ${MAX[kind] / 1048576} MB)`);

  const path = `drafts/${kind}s/${slug(itemId)}-${Date.now()}.${ext}`;
  const task = uploadBytesResumable(ref(storage, path), body, {
    contentType: type,
    cacheControl: 'public, max-age=86400',
  });
  await new Promise((resolve, reject) =>
    task.on('state_changed',
      (s) => onProgress && onProgress(Math.round((100 * s.bytesTransferred) / s.totalBytes)),
      reject, resolve));
  return mediaUrl(path);
}

export function draftPathOf(url) {
  const m = typeof url === 'string' ? DRAFT_URL.exec(url) : null;
  return m && m[1] === bucket ? decodeURIComponent(m[2]) : null;
}

/** Collects every private-upload link found anywhere inside [value]. */
export function findDraftMedia(value, out = new Set()) {
  if (typeof value === 'string') {
    if (draftPathOf(value)) out.add(value);
  } else if (Array.isArray(value)) {
    value.forEach((v) => findDraftMedia(v, out));
  } else if (value && typeof value === 'object') {
    Object.values(value).forEach((v) => findDraftMedia(v, out));
  }
  return out;
}

export function replaceUrls(value, map) {
  if (typeof value === 'string') return map.get(value) || value;
  if (Array.isArray(value)) return value.map((v) => replaceUrls(v, map));
  if (value && typeof value === 'object') {
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, replaceUrls(v, map)]));
  }
  return value;
}

/** drafts/x -> x: copies to the public path, then deletes the private file. */
export async function promote(url) {
  const path = draftPathOf(url);
  if (!path) throw new Error(`Not a private upload: ${url}`);
  const dest = path.replace(/^drafts\//, '');
  const src = ref(storage, path);
  const out = ref(storage, dest);
  try {
    try {
      await getMetadata(out);
      throw new Error(`${dest} already exists`);
    } catch (e) {
      if (e.code !== 'storage/object-not-found') throw e;
    }
    const meta = await getMetadata(src);
    const bytes = await getBytes(src);
    await uploadBytes(out, bytes, {
      contentType: meta.contentType,
      cacheControl: 'public, max-age=86400',
    });
    await deleteObject(src);
  } catch (e) {
    throw new Error(
      `Could not publish ${path}: ${e.message}. If this mentions CORS or a network error, do the one-time CORS step.`);
  }
  return { url: mediaUrl(dest), dest };
}