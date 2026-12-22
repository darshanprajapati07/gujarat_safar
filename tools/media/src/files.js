import { createHash } from 'node:crypto';

export const MAX = { audio: 30 * 1024 * 1024, image: 5 * 1024 * 1024 };
export const sha256 = (buf) => createHash('sha256').update(buf).digest('hex');

/** What a file really is, from its first bytes: a wrong name can't fool it. */
export function sniff(buf) {
  const at = (i, n) => buf.subarray(i, i + n).toString('latin1');
  if (at(0, 3) === 'ID3') return { kind: 'audio', ext: 'mp3' };
  // Frame sync with MPEG layer III.
  if (buf[0] === 0xff && (buf[1] & 0xe0) === 0xe0 && (buf[1] & 0x06) === 0x02) return { kind: 'audio', ext: 'mp3' };
  if (at(4, 4) === 'ftyp' && /^M4A|^M4B/.test(at(8, 4))) return { kind: 'audio', ext: 'm4a' };
  // Some recorders write a general brand: accept it only when there is no picture track.
  if (at(4, 4) === 'ftyp' && /^(mp4|iso|3gp)/.test(at(8, 4)) && buf.includes('soun') && !buf.includes('vide')) return { kind: 'audio', ext: 'm4a' };
  if (at(0, 4) === 'OggS') return { kind: 'audio', ext: 'ogg' };
  if (buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) return { kind: 'image', ext: 'jpg' };
  if (at(0, 8) === '\x89PNG\r\n\x1a\n') return { kind: 'image', ext: 'png' };
  return null;
}

/** JPEG without EXIF, XMP and IPTC blocks: they can hold the place a photo was taken. */
function cleanJpeg(buf) {
  const out = [buf.subarray(0, 2)];
  let i = 2;
  while (i + 4 <= buf.length) {
    if (buf[i] !== 0xff) throw new Error('This photo is damaged.');
    const marker = buf[i + 1];
    if (marker === 0xff) { i += 1; continue; }
    if (marker === 0xda) { out.push(buf.subarray(i)); return Buffer.concat(out); }
    const end = i + 2 + buf.readUInt16BE(i + 2);
    if (end > buf.length) throw new Error('This photo is damaged.');
    if (marker === 0xe1) {
      const turn = orientation(buf.subarray(i + 4, end));
      if (turn > 1) throw new Error('This photo is stored sideways. Open it, rotate it, save it and try again.');
    }
    if (marker !== 0xe1 && marker !== 0xed && marker !== 0xfe) out.push(buf.subarray(i, end));
    i = end;
  }
  throw new Error('This photo is damaged.');
}

function orientation(b) {
  if (b.subarray(0, 4).toString('latin1') !== 'Exif') return 1;
  const t = b.subarray(6);
  if (t.length < 8) return 1;
  const le = t[0] === 0x49;
  const u16 = (o) => (o + 2 > t.length ? 0 : le ? t.readUInt16LE(o) : t.readUInt16BE(o));
  const dir = le ? t.readUInt32LE(4) : t.readUInt32BE(4);
  for (let k = 0, n = u16(dir); k < n; k++) {
    if (u16(dir + 2 + k * 12) === 0x0112) return u16(dir + 2 + k * 12 + 8);
  }
  return 1;
}

function cleanPng(buf) {
  const out = [buf.subarray(0, 8)];
  for (let i = 8; i + 12 <= buf.length;) {
    const end = i + 12 + buf.readUInt32BE(i);
    if (end > buf.length) throw new Error('This photo is damaged.');
    if (!['eXIf', 'tEXt', 'iTXt', 'zTXt', 'tIME'].includes(buf.subarray(i + 4, i + 8).toString('latin1'))) out.push(buf.subarray(i, end));
    i = end;
  }
  return Buffer.concat(out);
}

/** Phone recorders can write the GPS position into an .m4a. Blanked in place, so nothing moves. */
function cleanM4a(buf) {
  const out = Buffer.from(buf);
  const tag = Buffer.from([0xa9, 0x78, 0x79, 0x7a]); // "©xyz"
  for (let i = out.indexOf(tag); i > 3; i = out.indexOf(tag, i + 4)) {
    const size = out.readUInt32BE(i - 4);
    const text = out.subarray(i + 8, i - 4 + size).toString('latin1');
    if (size > 12 && size < 256 && /^[+-]\d/.test(text)) {
      out.write('free', i, 'latin1');
      out.fill(0, i + 4, i - 4 + size);
    }
  }
  return out;
}

export const slug = (name, kind) => name
  .replace(/\.[^.]+$/, '').normalize('NFKD').toLowerCase()
  .replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 50).replace(/-$/, '') || (kind === 'audio' ? 'song' : 'photo');

/** Checks a file and gives it a name that can never point at something else later. */
export function prepare(name, buf) {
  const type = sniff(buf);
  if (!type) throw new Error('Use .mp3, .m4a or .ogg for songs, .jpg, .png or .webp for photos.');
  if (buf.length > MAX[type.kind]) throw new Error(`Too big: at most ${MAX[type.kind] / 1048576} MB.`);
  const body = type.ext === 'jpg' ? cleanJpeg(buf) : type.ext === 'png' ? cleanPng(buf) : type.ext === 'm4a' ? cleanM4a(buf) : buf;
  const hash = sha256(body);
  const folder = type.kind === 'audio' ? 'audio' : 'images';
  return {
    body,
    entry: { path: `${folder}/${slug(name, type.kind)}-${hash.slice(0, 10)}.${type.ext}`, kind: type.kind, bytes: body.length, sha256: hash },
  };
}
