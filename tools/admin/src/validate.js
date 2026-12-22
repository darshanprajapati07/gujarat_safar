'use strict';

const { SCHEMAS, REGIONS, DANCE_FIELDS, FOOD_FIELDS, LIT_FIELDS, FEST_FIELDS, HER_FIELDS, PL_FIELDS, LP_FIELDS, PS_FIELDS, ST_FIELDS, UNITS } = require('./schema');

const ID_RE = /^[a-z0-9][a-z0-9-]{0,79}$/;
const MAX_TEXT = 20000;
const MAX_LIST = 100;
const MAX_PARAS = 3000;
const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

const isObj = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);

// Media links must be files, not web pages: reference pages pasted into
// videoUrl / thumbUrl made the app spin forever (mirrors lib/core/utils/media_url.dart).
const VIDEO_EXT = new Set(['mp4', 'm4v', 'mov', 'webm', 'm3u8', 'mpd']);
const AUDIO_EXT = new Set(['mp3', 'm4a', 'aac', 'ogg', 'oga', 'opus', 'wav', 'flac']);
const PAGE_EXT = new Set(['html', 'htm', 'php', 'asp', 'aspx', 'jsp', 'pdf']);
const isStorageHost = (h) =>
  h === 'firebasestorage.googleapis.com' || h === 'storage.googleapis.com' || h.endsWith('.firebasestorage.app');
function extOf(u) {
  let p;
  try { p = decodeURIComponent(u.pathname).toLowerCase(); } catch { p = u.pathname.toLowerCase(); }
  const last = p.slice(p.lastIndexOf('/') + 1);
  const dot = last.lastIndexOf('.');
  return dot < 0 ? null : last.slice(dot + 1);
}
function mediaProblem(s, kind) {
  const u = new URL(s);
  if (isStorageHost(u.hostname)) return null;
  const ext = extOf(u);
  if (kind === 'audio') {
    return AUDIO_EXT.has(ext)
      ? null
      : 'must link to an audio file (.mp3, .m4a etc.) or a Firebase Storage upload, not a web page';
  }
  if (kind === 'video') {
    return VIDEO_EXT.has(ext)
      ? null
      : 'must link to a video file (.mp4 etc.) or a Firebase Storage upload, not a web page';
  }
  if (u.pathname === '' || u.pathname.endsWith('/') || PAGE_EXT.has(ext) || VIDEO_EXT.has(ext) || AUDIO_EXT.has(ext)) {
    return 'must link to an image file, not a web page or document';
  }
  return null;
}

function httpsUrl(v) {
  if (typeof v !== 'string') return null;
  const s = v.trim();
  try {
    const u = new URL(s);
    return u.protocol === 'https:' && u.hostname ? s : null;
  } catch {
    return null;
  }
}

/** Phone numbers must carry the country code ("+..."), 7-15 digits. */
function phoneOk(v) {
  if (typeof v !== 'string') return false;
  const t = v.trim();
  if (!/^\+[\d\s\-()]+$/.test(t)) return false;
  const digits = t.replace(/\D/g, '').length;
  return digits >= 7 && digits <= 15;
}

const emailOk = (v) => typeof v === 'string' && EMAIL_RE.test(v.trim());

function checkText(v, path, errors) {
  if (!isObj(v)) {
    errors.push(`${path}: must look like {"gu": "...", "en": "..."}`);
    return undefined;
  }
  const extra = Object.keys(v).filter((k) => k !== 'gu' && k !== 'en');
  if (extra.length) errors.push(`${path}: unknown key(s) ${extra.join(', ')}`);
  const gu = typeof v.gu === 'string' ? v.gu.trim() : '';
  if (!gu) {
    errors.push(`${path}.gu: Gujarati text is required`);
    return undefined;
  }
  if (gu.length > MAX_TEXT) {
    errors.push(`${path}.gu: longer than ${MAX_TEXT} characters`);
    return undefined;
  }
  const out = { gu };
  if (v.en !== undefined) {
    if (typeof v.en !== 'string') errors.push(`${path}.en: must be text`);
    else if (v.en.length > MAX_TEXT) errors.push(`${path}.en: too long`);
    else if (v.en.trim()) out.en = v.en.trim();
  }
  return out;
}

function checkList(v, path, errors, item, max = MAX_LIST) {
  if (!Array.isArray(v)) {
    errors.push(`${path}: must be a list`);
    return undefined;
  }
  if (v.length > max) {
    errors.push(`${path}: more than ${max} entries`);
    return undefined;
  }
  return v.map((x, i) => item(x, `${path}[${i}]`)).filter((x) => x !== undefined);
}

function checkRef(v, kinds, path, errors) {
  let id;
  let kind;
  if (typeof v === 'string') {
    if (kinds.length !== 1) {
      errors.push(`${path}: write {"id": "...", "kind": "${kinds.join('|')}"}`);
      return undefined;
    }
    id = v;
    kind = kinds[0];
  } else if (isObj(v)) {
    id = v.id;
    kind = v.kind !== undefined ? v.kind : kinds.length === 1 ? kinds[0] : undefined;
  } else {
    errors.push(`${path}: must be an id string or an object`);
    return undefined;
  }
  if (typeof id !== 'string' || !ID_RE.test(id)) {
    errors.push(`${path}: bad id (lowercase letters, digits and hyphens only)`);
    return undefined;
  }
  if (!kinds.includes(kind)) {
    errors.push(`${path}: kind must be one of ${kinds.join(', ')}`);
    return undefined;
  }
  if (kind === 'place') {
    if (typeof v === 'string') {
      return { id: v.trim(), kind: 'place' };
    }
    if (isObj(v)) {
      const allowed = new Set(['id', 'kind', 'title', 'subtitle', 'imageUrl']);
      const extra = Object.keys(v).filter((k) => !allowed.has(k));
      if (extra.length) errors.push(`${path}: unknown key(s) ${extra.join(', ')}`);
      const out = { id, kind: 'place' };
      if (v.title !== undefined) {
        const title = checkText(v.title, `${path}.title`, errors);
        if (title) out.title = title;
      }
      if (v.subtitle !== undefined) {
        const s = checkText(v.subtitle, `${path}.subtitle`, errors);
        if (s) out.subtitle = s;
      }
      if (v.imageUrl !== undefined) {
        const u = httpsUrl(v.imageUrl);
        if (u) out.imageUrl = u;
        else errors.push(`${path}.imageUrl: must be an https link`);
      }
      return out;
    }
    return { id, kind: 'place' };
  }
  if (isObj(v)) {
    const extra = Object.keys(v).filter((k) => k !== 'id' && k !== 'kind');
    if (extra.length) {
      errors.push(`${path}: unknown key(s) ${extra.join(', ')} (titles are filled in automatically)`);
    }
  }
  return { id, kind };
}

function checkImage(v, path, errors) {
  if (!isObj(v)) {
    errors.push(`${path}: must look like {"url": "https://...", "description": {...}}`);
    return undefined;
  }
  const extra = Object.keys(v).filter((k) => k !== 'url' && k !== 'description');
  if (extra.length) errors.push(`${path}: unknown key(s) ${extra.join(', ')}`);
  const url = httpsUrl(v.url);
  if (!url) {
    errors.push(`${path}.url: must be an https link`);
    return undefined;
  }
  const problem = mediaProblem(url, 'image');
  if (problem) {
    errors.push(`${path}.url: ${problem}`);
    return undefined;
  }
  const out = { url };
  if (v.description !== undefined) {
    const d = checkText(v.description, `${path}.description`, errors);
    if (d) out.description = d;
  }
  return out;
}

/** The video id in any usual YouTube link (mirrors WatchVideo.idFrom in the app). */
function youtubeId(v) {
  const s = httpsUrl(v);
  if (!s) return null;
  const u = new URL(s);
  const host = u.hostname.replace(/^(www|m)\./, '');
  const path = u.pathname.split('/').filter(Boolean);
  let id = null;
  if (host === 'youtu.be') id = path[0];
  else if (host === 'youtube.com' || host === 'youtube-nocookie.com') {
    if (path[0] === 'watch') id = u.searchParams.get('v');
    else if (['shorts', 'embed', 'live'].includes(path[0])) id = path[1];
  }
  return id && /^[A-Za-z0-9_-]{11}$/.test(id) ? id : null;
}

function checkYoutube(v, path, errors) {
  if (!isObj(v)) {
    errors.push(`${path}: must look like {"url": "https://www.youtube.com/watch?v=...", "by": "channel name"}`);
    return undefined;
  }
  const extra = Object.keys(v).filter((k) => !['url', 'by', 'title'].includes(k));
  if (extra.length) errors.push(`${path}: unknown key(s) ${extra.join(', ')}`);
  const id = youtubeId(v.url);
  if (!id) errors.push(`${path}.url: must be a link to one YouTube video`);
  const by = typeof v.by === 'string' ? v.by.trim() : '';
  if (!by || by.length > 200) errors.push(`${path}.by: the name of the YouTube channel is required`);
  const out = { url: `https://www.youtube.com/watch?v=${id}`, by };
  if (v.title !== undefined) {
    const t = checkText(v.title, `${path}.title`, errors);
    if (t) out.title = t;
  }
  return id && by ? out : undefined;
}

const isAmount = (x) => typeof x === 'number' && Number.isFinite(x) && x > 0 && x < 10000;

/** One ingredient: its name, and how much when a source says. */
function checkAmount(v, path, errors) {
  if (!isObj(v)) {
    errors.push(`${path}: must look like {"gu": "...", "en": "...", "qty": 1, "unit": "cup"}`);
    return undefined;
  }
  const { qty, qtyTo, unit, part, ...name } = v;
  const out = checkText(name, path, errors);
  if (!out) return undefined;
  if (qty !== undefined) {
    if (isAmount(qty)) out.qty = qty;
    else errors.push(`${path}.qty: must be a number above 0`);
  }
  if (qtyTo !== undefined) {
    if (isAmount(qtyTo) && isAmount(qty) && qtyTo > qty) out.qtyTo = qtyTo;
    else errors.push(`${path}.qtyTo: must be more than qty`);
  }
  if (unit !== undefined) {
    if (!UNITS.includes(unit)) errors.push(`${path}.unit: must be one of ${UNITS.join(', ')}`);
    else if (qty === undefined) errors.push(`${path}.unit: needs qty`);
    else out.unit = unit;
  }
  if (part !== undefined) {
    const p = checkText(part, `${path}.part`, errors);
    if (p) out.part = p;
  }
  return out;
}

/** One step of a timeline: when, and what happened. */
function checkStep(v, path, errors) {
  if (!isObj(v)) {
    errors.push(`${path}: must look like {"when": {"gu": "...", "en": "..."}, "gu": "...", "en": "..."}`);
    return undefined;
  }
  const { when, ...text } = v;
  const out = checkText(text, path, errors);
  const w = checkText(when, `${path}.when`, errors);
  if (!out || !w) return undefined;
  out.when = w;
  return out;
}

const isCount = (x) => Number.isInteger(x) && x >= 0 && x < 1e9;

/** One district: its name, headquarters, when it was formed, its size. */
function checkDistrict(v, path, errors) {
  if (!isObj(v)) {
    errors.push(`${path}: must look like {"gu": "કચ્છ", "en": "Kutch", "hq": {"gu": "ભુજ", "en": "Bhuj"}}`);
    return undefined;
  }
  const { hq, formed, areaKm2, people2011, lat, lng, ...name } = v;
  const out = checkText(name, path, errors);
  if (!out) return undefined;
  if (hq !== undefined) {
    const t = checkText(hq, `${path}.hq`, errors);
    if (t) out.hq = t;
  }
  if (formed !== undefined) {
    const m = typeof formed === 'string' && /^(\d{4})-(\d{2})-(\d{2})$/.exec(formed);
    const d = m && new Date(Date.UTC(+m[1], +m[2] - 1, +m[3]));
    if (d && d.getUTCMonth() === +m[2] - 1 && +m[1] >= 1900 && d <= new Date()) out.formed = formed;
    else errors.push(`${path}.formed: must be a past date written YYYY-MM-DD`);
  }
  for (const [k, x] of [['areaKm2', areaKm2], ['people2011', people2011]]) {
    if (x === undefined) continue;
    if (isCount(x) && x > 0) out[k] = x;
    else errors.push(`${path}.${k}: must be a whole number above 0`);
  }
  if ((lat === undefined) !== (lng === undefined)) errors.push(`${path}: give both lat and lng, or neither`);
  else if (lat !== undefined) {
    if (typeof lat === 'number' && lat >= 20 && lat <= 25 && typeof lng === 'number' && lng >= 68 && lng <= 75) {
      out.lat = lat;
      out.lng = lng;
    } else errors.push(`${path}: lat and lng must be inside Gujarat`);
  }
  return out;
}

function checkField(type, v, path, errors) {
  if (typeof type === 'string') {
    switch (type) {
      case 'text':
        return checkText(v, path, errors);
      case 'texts':
        return checkList(v, path, errors, (x, p) => checkText(x, p, errors));
      case 'paras':
        return checkList(v, path, errors, (x, p) => checkText(x, p, errors), MAX_PARAS);
      case 'str':
      case 'strs': {
        const one = (x, p) => {
          if (typeof x === 'string' && x.trim() && x.length <= MAX_TEXT) return x.trim();
          errors.push(`${p}: must be non-empty text`);
          return undefined;
        };
        return type === 'str' ? one(v, path) : checkList(v, path, errors, one);
      }
      case 'url': {
        const u = httpsUrl(v);
        if (!u) {
          errors.push(`${path}: must be an https link`);
          return undefined;
        }
        const kind = /videoUrl$/.test(path) ? 'video' : /audioUrl$/.test(path) ? 'audio' : 'image';
        const problem = mediaProblem(u, kind);
        if (problem) {
          errors.push(`${path}: ${problem}`);
          return undefined;
        }
        return u;
      }
      case 'int':
        if (Number.isInteger(v) && v > 0 && v < 1e7) return v;
        errors.push(`${path}: must be a positive whole number`);
        return undefined;
      case 'count':
        if (Number.isInteger(v) && v >= 0 && v < 1e7) return v;
        errors.push(`${path}: must be a whole number (0 or more)`);
        return undefined;
      case 'num':
        if (typeof v === 'number' && Number.isFinite(v) && v > 0 && v < 1e7) return v;
        errors.push(`${path}: must be a positive number`);
        return undefined;
      case 'ints':
        return checkList(v, path, errors, (x, p) => {
          if (Number.isInteger(x) && x > 0 && x < 1e7) return x;
          errors.push(`${p}: must be a positive whole number`);
          return undefined;
        });
      case 'year': {
        const now = new Date().getUTCFullYear();
        if (Number.isInteger(v) && v >= 1900 && v <= now) return v;
        errors.push(`${path}: must be a year from 1900 to ${now}`);
        return undefined;
      }
      case 'histYear': {
        const now = new Date().getUTCFullYear();
        if (Number.isInteger(v) && v >= 500 && v <= now) return v;
        errors.push(`${path}: must be a year from 500 to ${now}`);
        return undefined;
      }
      case 'founded': {
        const now = new Date().getUTCFullYear();
        if (Number.isInteger(v) && v >= 1500 && v <= now) return v;
        errors.push(`${path}: must be a year from 1500 to ${now}`);
        return undefined;
      }
      case 'pastYear': {
        const now = new Date().getUTCFullYear();
        if (Number.isInteger(v) && v >= 1 && v <= now) return v;
        errors.push(`${path}: must be a year (CE) from 1 to ${now}`);
        return undefined;
      }
      case 'lat':
      case 'lng': {
        const limit = type === 'lat' ? 90 : 180;
        if (typeof v === 'number' && Number.isFinite(v) && Math.abs(v) <= limit) return v;
        errors.push(`${path}: must be degrees, -${limit} to ${limit}`);
        return undefined;
      }
      case 'bool':
        if (typeof v === 'boolean') return v;
        errors.push(`${path}: must be true or false`);
        return undefined;
      case 'date': {
        const m = typeof v === 'string' && /^(\d{4})-(\d{2})-(\d{2})$/.exec(v);
        const d = m && new Date(Date.UTC(+m[1], +m[2] - 1, +m[3]));
        if (d && d.getUTCMonth() === +m[2] - 1 && d.getUTCDate() === +m[3]
            && +m[1] >= 2000 && +m[1] <= 2100) return v;
        errors.push(`${path}: must be a real date written YYYY-MM-DD`);
        return undefined;
      }
      case 'images':
        return checkList(v, path, errors, (x, p) => checkImage(x, p, errors));
      case 'youtube':
        return checkList(v, path, errors, (x, p) => checkYoutube(x, p, errors));
      case 'amounts':
        return checkList(v, path, errors, (x, p) => checkAmount(x, p, errors));
      case 'steps':
        return checkList(v, path, errors, (x, p) => checkStep(x, p, errors));
      case 'districts':
        return checkList(v, path, errors, (x, p) => checkDistrict(x, p, errors));
      default:
        throw new Error(`schema bug: unknown type ${type}`);
    }
  }
  if (type.oneOf) {
    if (type.oneOf.includes(v)) return v;
    errors.push(`${path}: must be one of ${type.oneOf.join(', ')}`);
    return undefined;
  }
  if (type.manyOf) {
    return checkList(v, path, errors, (x, p) => {
      if (type.manyOf.includes(x) && v.indexOf(x) === v.lastIndexOf(x)) return x;
      errors.push(`${p}: must be one of ${type.manyOf.join(', ')}, each only once`);
      return undefined;
    });
  }
  if (type.ref) return checkRef(v, type.ref, path, errors);
  return checkList(v, path, errors, (x, p) => checkRef(x, type.refs, p, errors));
}

/** A dish's extra details belong only on food. */
function checkFood(clean, at, errors) {
  if (clean.category === 'food') return;
  const stray = FOOD_FIELDS.filter((f) => f in clean);
  if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "food"`);
}

/** Literature details: only on literature, with years in order. */
function checkLit(clean, at, errors) {
  if (clean.category !== 'literature') {
    const stray = LIT_FIELDS.filter((f) => f in clean);
    if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "literature"`);
    return;
  }
  if (clean.bornYear && clean.diedYear && clean.diedYear < clean.bornYear) {
    errors.push(`${at}.diedYear: must not be before bornYear`);
  }
  if (clean.diedYear && clean.bornYear && clean.diedYear - clean.bornYear > 120) {
    errors.push(`${at}.diedYear: more than 120 years after bornYear`);
  }
  if (clean.litAuthor && clean.litKind !== 'work') {
    errors.push(`${at}.litAuthor: only for works (litKind "work")`);
  }
}

/** Festival details: only on festivals, with a tithi that exists. */
function checkFest(clean, at, errors) {
  if (clean.category !== 'festivals') {
    const stray = FEST_FIELDS.filter((f) => f in clean);
    if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "festivals"`);
    return;
  }
  if (clean.festTithi !== undefined && (clean.festTithi < 1 || clean.festTithi > 15)) {
    errors.push(`${at}.festTithi: must be 1 to 15`);
  }
  if (clean.festTithi !== undefined && !(clean.festMonth && clean.festPaksha)) {
    errors.push(`${at}.festTithi: needs festMonth and festPaksha`);
  }
  if (clean.festPaksha && !clean.festMonth) errors.push(`${at}.festPaksha: needs festMonth`);
  if (clean.festDays !== undefined && (clean.festDays < 1 || clean.festDays > 160)) {
    errors.push(`${at}.festDays: must be 1 to 160`);
  }
  if ((clean.festGregMonths || []).some((m) => m < 1 || m > 12)) {
    errors.push(`${at}.festGregMonths: months are 1 to 12`);
  }
  if (clean.festMonth && ['gregorian', 'hijri', 'parsi'].includes(clean.festCalendar)) {
    errors.push(`${at}.festMonth: only for the Gujarati calendar (festCalendar "lunar")`);
  }
  if (clean.festAllGujarat && (clean.festRegions || []).length) {
    errors.push(`${at}.festRegions: leave empty when festAllGujarat is true`);
  }
}

/** Heritage details: only on heritage, a whole point inside Gujarat. */
function checkHer(clean, at, errors) {
  if (clean.category !== 'heritage') {
    const stray = HER_FIELDS.filter((f) => f in clean);
    if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "heritage"`);
    return;
  }
  if ((clean.herLat === undefined) !== (clean.herLng === undefined)) {
    errors.push(`${at}.herLat: give both herLat and herLng, or neither`);
  } else if (clean.herLat !== undefined
      && !(clean.herLat > 20 && clean.herLat < 24.8 && clean.herLng > 68 && clean.herLng < 74.6)) {
    errors.push(`${at}.herLat: the point is outside Gujarat (latitude 20-24.8, longitude 68-74.6)`);
  }
  if (clean.herStatusYear !== undefined && !clean.herStatus) {
    errors.push(`${at}.herStatusYear: needs herStatus`);
  }
  if (clean.herStatus === 'unesco' && clean.herStatusYear !== undefined
      && clean.herStatusYear < 1978) {
    errors.push(`${at}.herStatusYear: the World Heritage List began in 1978`);
  }
}

/** Place details: only on places, a whole point inside Gujarat, months 1-12. */
function checkPl(clean, at, errors) {
  if (clean.category !== 'places') {
    const stray = PL_FIELDS.filter((f) => f in clean);
    if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "places"`);
    return;
  }
  if ((clean.plLat === undefined) !== (clean.plLng === undefined)) {
    errors.push(`${at}.plLat: give both plLat and plLng, or neither`);
  } else if (clean.plLat !== undefined
      && !(clean.plLat > 20 && clean.plLat < 24.8 && clean.plLng > 68 && clean.plLng < 74.6)) {
    errors.push(`${at}.plLat: the point is outside Gujarat (latitude 20-24.8, longitude 68-74.6)`);
  }
  if (clean.plMonths && clean.plMonths.some((m) => m > 12)) {
    errors.push(`${at}.plMonths: months are 1 (January) to 12 (December)`);
  }
}

/** Local product details: only on local products; a GI year needs its number. */
// The shop (lib/features/shop): the app and the database rules treat a
// price above 10 lakh as no price, so the limits match.
function checkShop(collection, clean, at, errors) {
  if (collection === 'products') {
    if (clean.priceInr !== undefined && clean.priceInr > 1000000) {
      errors.push(`${at}.priceInr: at most 10,00,000 rupees`);
    }
    if (clean.sellable) {
      if (clean.priceInr === undefined) errors.push(`${at}.priceInr: an item for sale needs its price (whole rupees)`);
      if (!clean.artisan) errors.push(`${at}.artisan: an item for sale needs its maker`);
    }
  } else if (clean.shippingInr !== undefined && clean.shippingInr > 5000) {
    errors.push(`${at}.shippingInr: at most 5,000 rupees per order`);
  }
}

function checkLp(clean, at, errors) {
  if (clean.category !== 'localProducts') {
    const stray = LP_FIELDS.filter((f) => f in clean);
    if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "localProducts"`);
    return;
  }
  if (clean.lpGiNo !== undefined && !(clean.lpGiNo > 0)) {
    errors.push(`${at}.lpGiNo: the GI application number is a positive number`);
  }
  if ((clean.lpGiYear !== undefined || clean.lpGiHolder !== undefined) && clean.lpGiNo === undefined) {
    errors.push(`${at}.lpGiYear: give lpGiNo, the GI application number, too`);
  }
  // India's GI Act came into force in 2003; the registry's first
  // certificates are from 2004.
  if (clean.lpGiYear !== undefined && clean.lpGiYear < 2004) {
    errors.push(`${at}.lpGiYear: GI certificates in India start in 2004`);
  }
  if (clean.lpMonths && clean.lpMonths.some((m) => m < 1 || m > 12)) {
    errors.push(`${at}.lpMonths: months are 1 (January) to 12 (December)`);
  }
}

/** People & stories details belong to category "people"; a book has no years of life. */
function checkPs(clean, at, errors) {
  if (clean.category !== 'people') {
    const stray = PS_FIELDS.filter((f) => f in clean);
    if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "people"`);
    return;
  }
  if (clean.psBorn !== undefined && clean.psDied !== undefined && clean.psDied < clean.psBorn) {
    errors.push(`${at}.psDied: before psBorn`);
  }
  const thisYear = new Date().getUTCFullYear();
  for (const f of ['psBorn', 'psDied', 'psYear']) {
    if (clean[f] !== undefined && clean[f] > thisYear) errors.push(`${at}.${f}: in the future`);
  }
  if (clean.psKind === 'book') {
    const life = ['psBorn', 'psDied', 'psRoles', 'psBirthplace'].filter((f) => f in clean);
    if (life.length) errors.push(`${at}: ${life.join(', ')} are for people, not books`);
  } else {
    const bookOnly = ['psAuthor', 'psYear', 'psParts'].filter((f) => f in clean);
    if (bookOnly.length) errors.push(`${at}: ${bookOnly.join(', ')} are for books`);
  }
}

/**
 * A folk tale: chapters start at a real paragraph, in order, one start per
 * title; the source is an https page.
 */
function checkTale(clean, at, errors) {
  const n = (clean.body || []).length;
  const titles = clean.stChapters || [];
  const starts = clean.stChapterAt || [];
  if (titles.length !== starts.length) {
    errors.push(`${at}.stChapterAt: one start for each chapter title (${titles.length} titles, ${starts.length} starts)`);
  }
  starts.forEach((s, i) => {
    if (s > n) errors.push(`${at}.stChapterAt[${i}]: paragraph ${s}, but the story has ${n}`);
    if (i > 0 && s <= starts[i - 1]) errors.push(`${at}.stChapterAt[${i}]: chapters must start in order`);
  });
  if (clean.stSource !== undefined && !/^https:\/\/\S+$/.test(clean.stSource)) {
    errors.push(`${at}.stSource: must be an https link`);
  }
  if (clean.stBook && !clean.body) errors.push(`${at}.body: a folk tale needs its text`);
}

/** A dance's extra details: only on dances, and a taal that adds up. */
function checkDance(clean, at, errors) {
  if (clean.category !== 'folkDance') {
    const stray = DANCE_FIELDS.filter((f) => f in clean);
    if (stray.length) errors.push(`${at}: ${stray.join(', ')} only for category "folkDance"`);
    return;
  }
  if (clean.beats !== undefined && (clean.beats < 2 || clean.beats > 16)) {
    errors.push(`${at}.beats: must be 2 to 16`);
  }
  if (clean.tempo !== undefined && (clean.tempo < 40 || clean.tempo > 240)) {
    errors.push(`${at}.tempo: must be 40 to 240 beats a minute`);
  }
  if (clean.clapBeats) {
    if (clean.beats === undefined) errors.push(`${at}.clapBeats: needs beats`);
    else if (clean.clapBeats.some((c) => c > clean.beats)) {
      errors.push(`${at}.clapBeats: no beat can be above ${clean.beats}`);
    }
    if (new Set(clean.clapBeats).size !== clean.clapBeats.length) {
      errors.push(`${at}.clapBeats: lists a beat twice`);
    }
  }
}

/** Checks one document. `clean` is the normalised copy that gets stored. */
function validateDoc(collection, id, raw) {
  const schema = SCHEMAS[collection];
  if (!schema) return { errors: [`unknown collection "${collection}"`], clean: {} };
  const errors = [];
  const at = `${collection}/${id}`;
  if (collection === 'regions') {
    if (!REGIONS.includes(id)) errors.push(`${at}: id must be one of ${REGIONS.join(', ')}`);
  } else if (!ID_RE.test(id)) {
    errors.push(`${at}: id must be lowercase letters, digits and hyphens`);
  }
  if (!isObj(raw)) return { errors: [...errors, `${at}: must be an object`], clean: {} };

  const clean = {};
  for (const [key, value] of Object.entries(raw)) {
    if (key === 'id' || key.startsWith('_')) continue;
    const type = schema.fields[key];
    if (!type) {
      errors.push(`${at}.${key}: unknown field`);
      continue;
    }
    const v = checkField(type, value, `${at}.${key}`, errors);
    if (v !== undefined) clean[key] = v;
  }
  for (const r of schema.required || []) {
    if (!(r in clean)) errors.push(`${at}.${r}: required`);
  }
  if (clean.startDate && clean.endDate && clean.endDate < clean.startDate) {
    errors.push(`${at}.endDate: must not be before startDate`);
  }
  if (collection === 'culture') checkDance(clean, at, errors);
  if (collection === 'culture') checkFood(clean, at, errors);
  if (collection === 'culture') checkLit(clean, at, errors);
  if (collection === 'culture') checkFest(clean, at, errors);
  if (collection === 'culture') checkHer(clean, at, errors);
  if (collection === 'culture') checkPl(clean, at, errors);
  if (collection === 'culture') checkLp(clean, at, errors);
  if (collection === 'culture') checkPs(clean, at, errors);
  if (collection === 'stories') checkTale(clean, at, errors);
  if (collection === 'products' || collection === 'artisans') checkShop(collection, clean, at, errors);
  return { errors, clean };
}

/** A bundle is {"culture": [...], "artisans": [...], ...}. */
function parseBundle(bundle) {
  const errors = [];
  const items = [];
  if (!isObj(bundle)) return { errors: ['the file must contain a JSON object'], items };
  const seen = new Set();
  for (const [collection, list] of Object.entries(bundle)) {
    if (collection.startsWith('_')) continue;
    if (!SCHEMAS[collection]) {
      errors.push(`unknown top-level key "${collection}"`);
      continue;
    }
    if (!Array.isArray(list)) {
      errors.push(`${collection}: must be a list`);
      continue;
    }
    list.forEach((raw, i) => {
      const id = isObj(raw) ? raw.id : undefined;
      if (typeof id !== 'string') {
        errors.push(`${collection}[${i}]: "id" is required`);
        return;
      }
      const key = `${collection}/${id}`;
      if (seen.has(key)) {
        errors.push(`${key}: listed twice`);
        return;
      }
      seen.add(key);
      const r = validateDoc(collection, id, raw);
      errors.push(...r.errors);
      items.push({ collection, id, key, clean: r.clean });
    });
  }
  return { errors, items };
}

module.exports = {
  ID_RE, httpsUrl, mediaProblem, phoneOk, emailOk, isObj, validateDoc, parseBundle,
};