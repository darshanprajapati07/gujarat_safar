'use strict';

const fs = require('node:fs');
const path = require('node:path');
const { audit } = require('./commands');

const EXT = { images: ['.jpg', '.jpeg', '.png', '.webp'], videos: ['.mp4'] };
const PATH_RE = /^drafts\/(images|videos)\/[a-z0-9][a-z0-9._\/-]*$/;

/** Both upload and promote work on a drafts/ path. Returns an error or null. */
function checkMediaPath(p) {
  if (!PATH_RE.test(p) || p.includes('..') || p.includes('//')) {
    return 'path must start with drafts/, e.g. drafts/images/name.jpg or drafts/videos/name.mp4 (lowercase)';
  }
  const area = p.replace(/^drafts\//, '').split('/')[0];
  if (!EXT[area].includes(path.extname(p).toLowerCase())) {
    return `${area} must be ${EXT[area].join(', ')}`;
  }
  return null;
}

const publicUrl = (bucketName, p) =>
  `https://firebasestorage.googleapis.com/v0/b/${bucketName}/o/${encodeURIComponent(p)}?alt=media`;

async function uploadDraft(bucket, local, dest, { apply }) {
  const err = checkMediaPath(dest);
  if (err) return { errors: [err], notes: [] };
  if (!fs.existsSync(local)) return { errors: [`file not found: ${local}`], notes: [] };
  if (apply) {
    await bucket.upload(local, {
      destination: dest,
      metadata: { cacheControl: 'public, max-age=86400' },
    });
  }
  return { errors: [], notes: [`${local} -> ${dest} (private until promoted)`] };
}

async function promote(ctx, bucket, src, { apply, by, rights }) {
  const errors = [];
  const err = checkMediaPath(src);
  if (err) errors.push(err);
  if (!rights) errors.push('--rights is required (who owns it / permission to publish it)');
  if (apply && !by) errors.push('--by is required');
  if (errors.length) return { errors, notes: [] };

  const dest = src.replace(/^drafts\//, '');
  const [srcExists] = await bucket.file(src).exists();
  if (!srcExists) return { errors: [`${src}: not found`], notes: [] };
  const [destExists] = await bucket.file(dest).exists();
  if (destExists) return { errors: [`${dest}: already exists; use a new file name`], notes: [] };

  const url = publicUrl(bucket.name, dest);
  if (apply) {
    await bucket.file(src).move(dest);
    await audit(ctx, 'media-promote', dest, by, { rights });
  }
  return { errors: [], notes: [`${src} -> ${dest}`, `public link: ${url}`] };
}

module.exports = { checkMediaPath, publicUrl, uploadDraft, promote };