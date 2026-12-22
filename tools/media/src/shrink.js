import sharp from 'sharp';

/** Longest side of a published photo: sharp on a big phone screen, small to download. */
export const PHOTO_SIDE = 1600;
/** What a photo straight from a camera may weigh before it is shrunk. */
export const MAX_ORIGINAL = 40 * 1024 * 1024;

const isWebp = (buf) => buf.subarray(0, 4).toString('latin1') === 'RIFF' && buf.subarray(8, 12).toString('latin1') === 'WEBP';
const isJpeg = (buf) => buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff;
const isPng = (buf) => buf.subarray(0, 8).toString('latin1') === '\x89PNG\r\n\x1a\n';
export const isPhoto = (buf) => isJpeg(buf) || isPng(buf) || isWebp(buf);

/**
 * A photo ready for the app: turned the right way up, at most PHOTO_SIDE pixels
 * on its longest side, as JPEG (PNG only when it has see-through parts), with
 * every hidden detail (place, camera, date) left out. A small enough photo that
 * needs no turning is still re-saved, so nothing hidden can stay in it.
 */
export async function shrinkPhoto(buf) {
  if (buf.length > MAX_ORIGINAL) throw new Error(`Too big: at most ${MAX_ORIGINAL / 1048576} MB.`);
  let img;
  let meta;
  try {
    img = sharp(buf, { failOn: 'error' });
    meta = await img.metadata();
  } catch {
    throw new Error('This photo is damaged.');
  }
  const pipeline = img.rotate().resize({ width: PHOTO_SIDE, height: PHOTO_SIDE, fit: 'inside', withoutEnlargement: true });
  const seeThrough = meta.hasAlpha && meta.format !== 'jpeg';
  const out = seeThrough
    ? await pipeline.png({ compressionLevel: 9, palette: true }).toBuffer()
    : await pipeline.flatten({ background: '#ffffff' }).jpeg({ quality: 80, mozjpeg: true }).toBuffer();
  const ext = seeThrough ? 'png' : 'jpg';
  const done = await sharp(out).metadata();
  return { body: out, ext, width: done.width, height: done.height, before: buf.length };
}
