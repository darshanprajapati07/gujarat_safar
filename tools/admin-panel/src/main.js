import { onAuthStateChanged, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import {
  collection, doc, getDocs, limit, orderBy, query, serverTimestamp, updateDoc,
} from 'firebase/firestore';
import { auth, db } from './fb.js';
import { clientStore } from './clientStore.js';
import { h } from './dom.js';
import { buildEditor } from './forms.js';
import { icon } from './icons.js';
import { selectionState, setAll } from './select.mjs';
import { findDraftMedia, promote, replaceUrls, uploadDraft } from './media.js';
import { SCHEMAS, REGIONS } from '../../admin/src/schema.js';
import { mediaProblem } from '../../admin/src/validate.js';
import cmd from '../../admin/src/commands.js';

const root = document.getElementById('app');
const COLLECTIONS = Object.keys(SCHEMAS);
const LABELS = {
  regions: 'Region', culture: 'Place / tradition', artisans: 'Artisan',
  products: 'Product', stories: 'Story', videos: 'Video',
  events: 'Festival', routes: 'Trip route',
  singers: 'Singer', tracks: 'Song', playlists: 'Playlist', stalls: 'Food stall',
};
const KIND_OF = {
  culture: 'culture', artisans: 'artisan', products: 'product', stories: 'story',
  videos: 'video', events: 'event', routes: 'route',
  singers: 'singer', tracks: 'track', playlists: 'playlist', stalls: 'stall',
};
const STAGE = { unverified: 'Draft', inReview: 'In review', verified: 'Published' };
const REGION_NAME = {
  kutch: 'Kutch', northGujarat: 'North Gujarat', centralGujarat: 'Central Gujarat',
  eastGujarat: 'East Gujarat', saurashtra: 'Saurashtra', southGujarat: 'South Gujarat',
};
const REGION_GU = {
  kutch: 'કચ્છ', northGujarat: 'ઉત્તર ગુજરાત', centralGujarat: 'મધ્ય ગુજરાત',
  eastGujarat: 'પૂર્વ ગુજરાત', saurashtra: 'સૌરાષ્ટ્ર', southGujarat: 'દક્ષિણ ગુજરાત',
};
const EVENT_TYPE = { festival: 'Festival', fair: 'Fair', utsav: 'Utsav' };
const MUSIC_TYPE = {
  garba: 'Garba', raas: 'Raas', bhajan: 'Bhajan', prabhatiya: 'Prabhatiya', lagnaGeet: 'Wedding song',
  halarda: 'Lullaby', dayro: 'Dayro', lokgeet: 'Folk song', duhaChhand: 'Duha-chhand',
  sugamSangeet: 'Sugam sangeet', instrumental: 'Instrumental', other: 'Other',
};
const ctx = { store: clientStore, now: () => new Date().toISOString() };
const state = {
  user: null, role: null, selfVerify: false, view: 'home',
  rows: [], live: new Map(), selected: new Set(), edit: null, activity: [], msg: null,
  suggestions: [], suggestFilter: 'new', suggestKind: 'all', orders: [], orderFilter: 'open',
  filter: { type: 'all', stage: 'all', q: '' }, calendar: 'upcoming', music: 'tracks', food: 'dishes', loaded: false,
};

const by = () => state.user.email;
const draftKey = (col, id) => `${col}__${id}`;
const field = (text, el) => h('div', { class: 'field' }, h('label', {}, text), el);
const today = () => new Date().toISOString().slice(0, 10);

function friendly(e) {
  if (e && e.code === 'permission-denied') return 'Your role does not allow this action.';
  if (e && typeof e.code === 'string' && e.code.startsWith('auth/')) return 'Sign-in failed. Check the email and password.';
  return (e && e.message) || String(e);
}

/* ---------- messages ---------- */
function paintMsg() {
  const el = document.getElementById('msg');
  if (!el) return;
  const m = state.msg;
  el.className = `msg ${m ? m.type : 'hidden'}`;
  el.replaceChildren(...(m ? m.lines : []).map((l) => h('div', {}, l)),
    m && h('button', { class: 'msg-x', title: 'Close', onclick: () => { state.msg = null; paintMsg(); } }, '×'));
}
function setMsg(type, lines) {
  state.msg = { type, lines };
  paintMsg();
  const el = document.getElementById('msg');
  if (el && el.scrollIntoView) el.scrollIntoView({ block: 'nearest' });
}

/* ---------- data ---------- */
const textOf = (v) => (v && (v.gu || v.en)) || '';
const titleOf = (col, data) => {
  const f = SCHEMAS[col].titleField;
  if (col === 'regions') return REGION_GU[data && data.id] || '(region)';
  return (f && data && textOf(data[f])) || '(untitled)';
};
const imageOf = (d) => (d && (d.thumbUrl || d.imageUrl || d.photoUrl
  || (d.images && d.images[0] && d.images[0].url) || d.posterUrl)) || '';
const daysOf = (d) => [1, 2, 3, 4, 5].map((i) => (d && d[`day${i}`]) || []).filter((x) => x.length);

async function loadAll() {
  const [drafts, ...lives] = await Promise.all([
    clientStore.list(cmd.DRAFTS),
    ...COLLECTIONS.map((c) => clientStore.list(c)),
  ]);
  const live = new Map();
  COLLECTIONS.forEach((c, i) => lives[i].forEach((d) => live.set(`${c}/${d.id}`, d.data)));
  state.live = live;
  state.rows = drafts.map(({ data: rec }) => {
    const l = live.get(`${rec.collection}/${rec.id}`);
    return {
      key: `${rec.collection}/${rec.id}`,
      col: rec.collection,
      id: rec.id,
      data: { id: rec.id, ...rec.data },
      title: titleOf(rec.collection, { id: rec.id, ...rec.data }),
      titleEn: (rec.data && SCHEMAS[rec.collection].titleField && (rec.data[SCHEMAS[rec.collection].titleField] || {}).en) || '',
      stage: rec.status,
      live: !!(l && l.status === 'verified'),
      updatedAt: rec.updatedAt || '',
      updatedBy: rec.updatedBy || '',
    };
  }).sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));
  try {
    const snap = await getDocs(query(collection(db, 'suggestions'), orderBy('createdAt', 'desc'), limit(300)));
    state.suggestions = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
  } catch (_) { /* the inbox shows its own error */ }
  state.loaded = true;
}

/** What link fields can point at: every item the team has, live or draft. */
function options(kinds) {
  const out = [];
  for (const r of state.rows) {
    const kind = KIND_OF[r.col];
    if (kind && kinds.includes(kind)) out.push({ id: r.id, kind, title: r.title, live: r.live });
  }
  return out.sort((a, b) => a.title.localeCompare(b.title));
}

async function refresh() {
  try {
    await loadAll();
  } catch (e) {
    state.msg = { type: 'err', lines: [friendly(e)] };
  }
  render();
}

async function run(title, fn) {
  setMsg('info', [`${title}…`]);
  try {
    const res = await fn();
    state.msg = res.errors.length
      ? { type: 'err', lines: res.errors }
      : { type: 'ok', lines: res.notes.length ? res.notes : ['Done.'] };
    if (!res.errors.length) state.selected.clear();
  } catch (e) {
    state.msg = { type: 'err', lines: [friendly(e)] };
  }
  await refresh();
}

/* ---------- actions ---------- */
const selectedKeys = () => state.rows.filter((r) => state.selected.has(r.key)).map((r) => r.key);

async function verifyFlow(keys, note) {
  // Private uploads become public first, so the gate sees public links.
  const urls = new Set();
  const records = [];
  for (const key of keys) {
    const k = cmd.parseKey(key);
    const rec = k && await clientStore.get(cmd.DRAFTS, draftKey(k.collection, k.id));
    if (rec && rec.status === 'inReview') {
      records.push(rec);
      findDraftMedia(rec.data, urls);
    }
  }
  if (urls.size) {
    const rights = prompt(
      `${urls.size} private file(s) will be made public.\nWho owns them, and what permission do you have to publish them?`);
    if (!rights) return { errors: ['Cancelled: a rights note is required to publish media.'], notes: [] };
    const map = new Map();
    for (const u of urls) {
      const { url, dest } = await promote(u);
      map.set(u, url);
      await cmd.audit(ctx, 'media-promote', dest, by(), { rights });
    }
    for (const rec of records) {
      await clientStore.set(cmd.DRAFTS, draftKey(rec.collection, rec.id), {
        ...rec, data: replaceUrls(rec.data, map), updatedAt: ctx.now(), updatedBy: by(),
      });
    }
  }
  return cmd.verify(ctx, keys, { apply: true, by: by(), note, selfVerify: state.selfVerify });
}

function act(kind, keys = selectedKeys()) {
  if (!keys.length) return setMsg('err', ['Tick at least one item first.']);
  if (kind === 'submit') {
    return run('Submitting', () => cmd.submit(ctx, keys, { apply: true, by: by() }));
  }
  if (kind === 'unpublish') {
    const reason = prompt('Why is this being taken offline?');
    if (!reason) return undefined;
    return run('Unpublishing', () => cmd.unpublish(ctx, keys, { apply: true, by: by(), reason }));
  }
  const note = prompt('How was this checked? (for example: "Compared with the official festival page")');
  if (!note) return undefined;
  return run('Verifying', () => verifyFlow(keys, note));
}

async function openEditor(col, id, prefill = null) {
  try {
    const rec = id ? await clientStore.get(cmd.DRAFTS, draftKey(col, id)) : null;
    state.edit = { col, id, rec, prefill, back: state.view === 'edit' ? 'items' : state.view };
    state.view = 'edit';
    state.msg = null;
    render();
    window.scrollTo(0, 0);
  } catch (e) {
    setMsg('err', [friendly(e)]);
  }
}

async function go(view) {
  state.view = view;
  state.msg = null;
  state.selected.clear();
  if (view === 'orders') {
    try {
      const snap = await getDocs(query(collection(db, 'orders'), orderBy('createdAt', 'desc'), limit(300)));
      state.orders = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    } catch (e) {
      state.msg = { type: 'err', lines: [friendly(e)] };
    }
  }
  if (view === 'activity') {
    try {
      const snap = await getDocs(query(collection(db, 'admin_audit'), orderBy('at', 'desc'), limit(80)));
      state.activity = snap.docs.map((d) => d.data());
    } catch (e) {
      state.msg = { type: 'err', lines: [friendly(e)] };
    }
  }
  window.scrollTo(0, 0);
  if (['home', 'items', 'events', 'routes', 'suggestions'].includes(view)) return refresh();
  return render();
}

/* ---------- small pieces ---------- */
const pill = (text, tone) => h('span', { class: `pill ${tone || ''}` }, text);
const stagePill = (r) => pill(STAGE[r.stage] || r.stage,
  { unverified: 'draft', inReview: 'review', verified: 'ok' }[r.stage]);
const livePill = (r) => (r.live ? pill('● Live in app', 'live') : pill('Not in app', 'muted'));
const thumb = (url) => h('div', { class: 'thumb' }, url ? h('img', { src: url, alt: '', loading: 'lazy' }) : '');
const editBtn = (r) => h('button', { class: 'btn small ghost', onclick: () => openEditor(r.col, r.id) }, 'Edit');
const check = (r) => h('input', {
  type: 'checkbox', 'aria-label': `Select ${r.title}`,
  checked: state.selected.has(r.key),
  onchange: (e) => { if (e.target.checked) state.selected.add(r.key); else state.selected.delete(r.key); paintBulk(); },
});
const head = (title, sub, ...actions) => h('div', { class: 'pagehead' },
  h('div', {}, h('h1', {}, title), sub && h('p', { class: 'sub' }, sub)),
  h('div', { class: 'actions' }, ...actions));

/**
 * "Select all" ticks every item the list is showing now, so filter first
 * (say, to Drafts) and then select them all. Ticking it again clears them.
 */
function selectAllBox(rows, { label = true } = {}) {
  const keys = rows.map((r) => r.key);
  const look = selectionState(state.selected, keys);
  const box = h('input', {
    type: 'checkbox',
    class: 'selall-box',
    'aria-label': `Select all ${keys.length} shown`,
    checked: look.checked,
    disabled: keys.length === 0,
    onchange: (e) => { setAll(state.selected, keys, e.target.checked); render(); },
  });
  box.indeterminate = look.indeterminate;
  box.dataset.keys = JSON.stringify(keys);
  return label ? h('label', { class: 'selall' }, box, ` Select all (${keys.length})`) : box;
}

function bulkBar(rows = []) {
  const verifier = state.role === 'verifier';
  return h('div', { class: 'bulkwrap' },
    rows.length > 0 && h('div', { class: 'selbar' }, selectAllBox(rows),
      h('span', { class: 'hint' }, 'Ticks every item shown below. Use the filters first to narrow it down.')),
    h('div', { class: 'bulk', id: 'bulk' },
      h('span', { id: 'bulkcount' }, ''),
      h('button', { class: 'btn small ghost', onclick: () => { state.selected.clear(); render(); } }, 'Clear'),
      h('span', { class: 'grow' }),
      h('button', { class: 'btn ghost', onclick: () => act('submit') }, 'Submit for review'),
      verifier && h('button', { class: 'btn', onclick: () => act('verify') }, '✓ Verify & publish'),
      verifier && h('button', { class: 'btn ghost danger', onclick: () => act('unpublish') }, 'Unpublish')));
}
function paintBulk() {
  const bar = document.getElementById('bulk');
  if (!bar) return;
  const n = state.selected.size;
  bar.classList.toggle('show', n > 0);
  document.getElementById('bulkcount').textContent = `${n} selected`;
  // Keep each "Select all" box in step with single ticks.
  for (const b of document.querySelectorAll('input.selall-box')) {
    const look = selectionState(state.selected, JSON.parse(b.dataset.keys || '[]'));
    b.checked = look.checked;
    b.indeterminate = look.indeterminate;
  }
}

/* ---------- login ---------- */
function renderLogin() {
  const email = h('input', { type: 'email', placeholder: 'Email', autocomplete: 'username', required: true });
  const pass = h('input', { type: 'password', placeholder: 'Password', autocomplete: 'current-password', required: true });
  const err = h('div', { class: 'msg hidden' });
  root.replaceChildren(h('div', { class: 'loginwrap' }, h('form', {
    class: 'card login',
    onsubmit: async (ev) => {
      ev.preventDefault();
      err.className = 'msg hidden';
      try {
        await signInWithEmailAndPassword(auth, email.value.trim(), pass.value);
      } catch (e) {
        err.className = 'msg err';
        err.textContent = friendly(e);
      }
    },
  }, h('div', { class: 'toran' }), h('div', { class: 'logo' }, 'ગુજરાત સફર'),
  h('p', { class: 'sub' }, 'Content team · Admin panel'),
  email, pass, h('button', { class: 'btn big', type: 'submit' }, 'Sign in'), err,
  h('p', { class: 'hint' }, 'For the Gujarat Safar team only. Ask the project owner for access.'))));
}

/* ---------- shell ---------- */
function renderShell(content) {
  const waiting = state.suggestions.filter((x) => (x.status || 'new') === 'new').length;
  const review = state.rows.filter((r) => r.stage === 'inReview').length;
  const nav = [
    ['home', 'Overview', 'dashboard'],
    ['items', 'All content', 'list', review],
    ['events', 'Festival calendar', 'calendar'],
    ['routes', 'Trip routes', 'route'],
    ['music', 'Music', 'music'],
    ['food', 'Food and stalls', 'food'],
    ['suggestions', 'Suggestions', 'chat', waiting],
    ['orders', 'Shop orders', 'check'],
    ...(state.role === 'verifier' ? [['contacts', 'Artisan contacts', 'person']] : []),
    ['activity', 'Activity log', 'history'],
  ];
  const active = state.view === 'edit' ? (state.edit && state.edit.back) || 'items' : state.view;
  root.replaceChildren(h('div', { class: 'layout' },
    h('aside', { class: 'side' },
      h('div', { class: 'toran' }),
      h('div', { class: 'brand' }, h('div', { class: 'logo' }, 'ગુજરાત સફર'), h('div', { class: 'tag' }, 'Content admin')),
      h('nav', {}, ...nav.map(([k, t, ic, n]) => h('button', {
        class: `navitem${active === k ? ' on' : ''}`, onclick: () => go(k),
      }, icon(ic), h('span', {}, t), n ? h('span', { class: 'count' }, String(n)) : ''))),
      h('div', { class: 'me' },
        h('div', { class: 'avatar' }, (state.user.email || '?')[0].toUpperCase()),
        h('div', { class: 'who' }, h('div', { class: 'email' }, state.user.email),
          h('div', { class: 'role' }, state.role === 'verifier' ? 'Verifier' : state.role === 'editor' ? 'Editor' : 'No role')),
        h('button', { class: 'iconbtn', title: 'Sign out', onclick: () => signOut(auth) }, icon('logout')))),
    h('main', {}, h('div', { id: 'msg', class: 'msg hidden' }), content)));
  paintMsg();
  paintBulk();
}

/* ---------- overview ---------- */
function healthIssues() {
  const out = [];
  const add = (r, text) => out.push({ r, text });
  for (const r of state.rows) {
    const d = r.data;
    for (const f of ['imageUrl', 'photoUrl', 'thumbUrl']) {
      const u = d[f];
      if (u && !/firebasestorage\.googleapis\.com|storage\.googleapis\.com|\/\/gujarat-safar-media\.web\.app\//.test(u)) {
        add(r, 'Photo is linked from another website: it may break, and rights are unclear. Move it to our media library.');
        break;
      }
    }
    for (const f of ['videoUrl', 'audioUrl']) {
      if (d[f]) {
        try {
          const p = mediaProblem(d[f], f === 'videoUrl' ? 'video' : 'audio');
          if (p) add(r, `${f === 'videoUrl' ? 'Video' : 'Audio'} link: ${p}`);
        } catch (_) { /* a broken link shows when saving */ }
      }
    }
    if (r.col === 'culture' && d.category === 'places' && !d.imageUrl) add(r, 'Place has no main photo.');
    if (r.col === 'artisans' && !d.region) add(r, 'Artisan has no region, so the region filter skips them.');
    if (r.col === 'tracks') {
      if (!d.rightsNote) add(r, 'Song has no permission note: it can\'t be published.');
      if (!(d.singers || []).length) add(r, 'Song has no singer, so nobody finds it by singer.');
    }
    if (r.col === 'stalls') {
      if (!d.address && !d.mapQuery) add(r, 'Food stall has no address, so people can\'t find it.');
      if (!(d.dishes || []).length) add(r, 'Food stall is not linked to a dish, so no dish page shows it.');
    }
    if (r.col === 'events' && r.live && (d.endDate || d.startDate) < today()) add(r, 'Festival is over but still published: add next year\'s dates.');
  }
  return out;
}

function renderHome() {
  const rows = state.rows;
  const count = (f) => rows.filter(f).length;
  const live = count((r) => r.live);
  const drafts = count((r) => r.stage === 'unverified');
  const review = count((r) => r.stage === 'inReview');
  const newSug = state.suggestions.filter((x) => (x.status || 'new') === 'new').length;
  const soon = rows.filter((r) => r.col === 'events' && r.live
    && (r.data.endDate || r.data.startDate) >= today()
    && r.data.startDate <= new Date(Date.now() + 60 * 864e5).toISOString().slice(0, 10));
  const routesLive = count((r) => r.col === 'routes' && r.live);
  const tile = (n, label, tone, go_) => h('button', { class: `tile ${tone}`, onclick: go_ },
    h('div', { class: 'n' }, String(n)), h('div', { class: 'l' }, label));

  const todo = [];
  if (review) todo.push(h('li', {}, icon('check'), h('span', {}, `${review} item(s) waiting for a verifier.`),
    h('button', { class: 'btn small', onclick: () => { state.filter.stage = 'inReview'; go('items'); } }, 'Review')));
  if (drafts) todo.push(h('li', {}, icon('edit'), h('span', {}, `${drafts} draft(s) not yet submitted.`),
    h('button', { class: 'btn small ghost', onclick: () => { state.filter.stage = 'unverified'; go('items'); } }, 'Open')));
  if (newSug) todo.push(h('li', {}, icon('chat'), h('span', {}, `${newSug} new suggestion(s) from app users.`),
    h('button', { class: 'btn small ghost', onclick: () => go('suggestions') }, 'Read')));
  if (!soon.length) todo.push(h('li', {}, icon('calendar'), h('span', {}, 'No festival in the app for the next 60 days.'),
    h('button', { class: 'btn small ghost', onclick: () => go('events') }, 'Calendar')));
  if (!routesLive) todo.push(h('li', {}, icon('route'), h('span', {}, 'No trip routes yet. Users see none on region pages.'),
    h('button', { class: 'btn small ghost', onclick: () => openEditor('routes', null) }, 'New route')));

  const issues = healthIssues();
  const cover = REGIONS.map((reg) => {
    const regDoc = state.live.get(`regions/${reg}`) || {};
    return {
      reg,
      onPage: ((regDoc.places || []).length + (regDoc.crafts || []).length),
      artisans: count((r) => r.col === 'artisans' && r.live && r.data.region === reg),
      events: count((r) => r.col === 'events' && r.live && r.data.region === reg),
      routes: count((r) => r.col === 'routes' && r.live && r.data.region === reg),
    };
  });
  const maxCover = Math.max(1, ...cover.map((c) => c.onPage));

  return h('div', {},
    head(`નમસ્તે 🙏`, 'What needs doing in Gujarat Safar today.',
      h('button', { class: 'btn', onclick: () => openEditor('culture', null, { category: 'places' }) }, '+ Place'),
      h('button', { class: 'btn ghost', onclick: () => openEditor('events', null) }, '+ Festival'),
      h('button', { class: 'btn ghost', onclick: () => openEditor('routes', null) }, '+ Route')),
    h('div', { class: 'tiles' },
      tile(live, 'Live in the app', 'green', () => go('items')),
      tile(review, 'Waiting for review', 'gold', () => { state.filter.stage = 'inReview'; go('items'); }),
      tile(drafts, 'Drafts', 'muted', () => { state.filter.stage = 'unverified'; go('items'); }),
      tile(newSug, 'New suggestions', 'maroon', () => go('suggestions')),
      tile(soon.length, 'Festivals in next 60 days', 'terracotta', () => go('events')),
      tile(routesLive, 'Trip routes live', 'indigo', () => go('routes'))),
    h('div', { class: 'grid2' },
      h('div', { class: 'card' }, h('h2', {}, 'To do'),
        todo.length ? h('ul', { class: 'todo' }, ...todo) : h('p', { class: 'hint' }, 'All clear. 🎉')),
      h('div', { class: 'card' }, h('h2', {}, 'Coverage by region'),
        h('p', { class: 'hint' }, 'Published content each region page shows.'),
        h('table', { class: 'cover' },
          h('thead', {}, h('tr', {}, ...['Region', 'Places & crafts', 'Artisans', 'Festivals', 'Routes'].map((t) => h('th', {}, t)))),
          h('tbody', {}, ...cover.map((c) => h('tr', {},
            h('td', {}, h('div', {}, REGION_GU[c.reg]), h('small', {}, REGION_NAME[c.reg])),
            h('td', {}, h('div', { class: 'bar' }, h('i', { style: `width:${(c.onPage / maxCover) * 100}%` })), String(c.onPage)),
            h('td', {}, String(c.artisans)), h('td', {}, String(c.events)), h('td', {}, String(c.routes)))))))),
    h('div', { class: 'card' },
      h('h2', {}, `Content health ${issues.length ? `· ${issues.length}` : ''}`),
      issues.length
        ? h('ul', { class: 'issues' }, ...issues.slice(0, 40).map(({ r, text }) => h('li', {},
          thumb(imageOf(r.data)),
          h('div', { class: 'grow' }, h('strong', {}, r.title), h('small', {}, ` · ${LABELS[r.col]}`), h('div', { class: 'hint' }, text)),
          editBtn(r))))
        : h('p', { class: 'hint' }, 'No problems found.')));
}

/* ---------- all content ---------- */
function renderItems() {
  const f = state.filter;
  const counts = {};
  for (const r of state.rows) counts[r.col] = (counts[r.col] || 0) + 1;
  const q = f.q.trim().toLowerCase();
  const list = state.rows.filter((r) => (f.type === 'all' || r.col === f.type)
    && (f.stage === 'all' || r.stage === f.stage || (f.stage === 'live' && r.live))
    && (!q || r.title.toLowerCase().includes(q) || r.titleEn.toLowerCase().includes(q) || r.id.includes(q)));
  const chip = (k, t, n) => h('button', {
    class: `fchip${f.type === k ? ' on' : ''}`, onclick: () => { f.type = k; render(); },
  }, t, n != null && h('span', {}, String(n)));
  const search = h('input', {
    type: 'search', placeholder: 'Search by name or id…', value: f.q, class: 'search',
    oninput: (e) => { f.q = e.target.value; const pos = e.target.selectionStart; render(); const s = document.querySelector('.search'); if (s) { s.focus(); s.setSelectionRange(pos, pos); } },
  });
  const stage = h('select', { onchange: (e) => { f.stage = e.target.value; render(); } },
    ...[['all', 'Any stage'], ['unverified', 'Drafts'], ['inReview', 'In review'], ['verified', 'Published'], ['live', 'Live in app']]
      .map(([v, t]) => h('option', { value: v, selected: f.stage === v }, t)));
  const newSel = h('select', { id: 'newcol' }, ...COLLECTIONS.map((c) => h('option', { value: c }, LABELS[c])));

  return h('div', {},
    head('All content', 'Every item, from first draft to live in the app.',
      newSel, h('button', { class: 'btn', onclick: () => openEditor(newSel.value, null) }, '+ New')),
    h('div', { class: 'filters' },
      chip('all', 'All', state.rows.length),
      ...COLLECTIONS.filter((c) => counts[c]).map((c) => chip(c, LABELS[c], counts[c]))),
    h('div', { class: 'toolbar' }, search, stage, h('span', { class: 'grow' }),
      h('button', { class: 'btn ghost', onclick: refresh }, '↻ Refresh')),
    bulkBar(list),
    list.length
      ? h('div', { class: 'scroll' }, h('table', { class: 'items' },
        h('thead', {}, h('tr', {}, h('th', {}, selectAllBox(list, { label: false })), ...['', 'Title', 'Type', 'Stage', 'In the app', 'Updated', ''].map((t) => h('th', {}, t)))),
        h('tbody', {}, ...list.map((r) => h('tr', {},
          h('td', {}, check(r)),
          h('td', {}, thumb(imageOf(r.data))),
          h('td', {}, h('div', { class: 'ttl' }, r.title), h('div', { class: 'mono hint' }, r.titleEn ? `${r.titleEn} · ${r.id}` : r.id)),
          h('td', {}, pill(LABELS[r.col], 'type')),
          h('td', {}, stagePill(r)),
          h('td', {}, livePill(r)),
          h('td', { class: 'hint' }, (r.updatedAt || '').slice(0, 10)),
          h('td', {}, editBtn(r)))))))
      : h('div', { class: 'empty' }, 'Nothing matches. Clear the filters, or press "+ New".'),
    h('p', { class: 'hint' }, 'Linked items (a craft and its artisan, a route and its stops) must be verified together: tick all of them, then press "Verify & publish".'));
}

/* ---------- festival calendar ---------- */
const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const monthName = (ym) => `${MONTHS[Number(ym.slice(5, 7)) - 1]} ${ym.slice(0, 4)}`;

function renderEvents() {
  const t = today();
  const all = state.rows.filter((r) => r.col === 'events' && r.data.startDate)
    .sort((a, b) => a.data.startDate.localeCompare(b.data.startDate));
  const ends = (r) => r.data.endDate || r.data.startDate;
  const list = all.filter((r) => (state.calendar === 'all' ? true
    : state.calendar === 'past' ? ends(r) < t : ends(r) >= t));
  const groups = new Map();
  for (const r of list) {
    const ym = r.data.startDate.slice(0, 7);
    if (!groups.has(ym)) groups.set(ym, []);
    groups.get(ym).push(r);
  }
  // Show empty months in the year ahead, so gaps are easy to spot.
  if (state.calendar === 'upcoming') {
    const d = new Date();
    for (let i = 0; i < 12; i++) {
      const ym = new Date(d.getFullYear(), d.getMonth() + i, 15).toISOString().slice(0, 7);
      if (!groups.has(ym)) groups.set(ym, []);
    }
  }
  const months = [...groups.keys()].sort();
  const seg = (k, label) => h('button', { class: `seg${state.calendar === k ? ' on' : ''}`, onclick: () => { state.calendar = k; render(); } }, label);
  const fmt = (s) => { const [y, m, dd] = s.split('-'); return `${Number(dd)} ${MONTHS[Number(m) - 1].slice(0, 3)}`; };

  return h('div', {},
    head('Festival calendar', 'Fairs, festivals and utsavs shown in the app. Lunar festivals move every year: add each year from an official source.',
      h('button', { class: 'btn', onclick: () => openEditor('events', null) }, '+ New festival')),
    h('div', { class: 'toolbar' }, h('div', { class: 'segs' }, seg('upcoming', 'Upcoming'), seg('past', 'Past'), seg('all', 'All')),
      h('span', { class: 'grow' }), h('span', { class: 'hint' }, `${all.filter((r) => r.live).length} live · ${all.filter((r) => !r.live).length} not yet in the app`)),
    bulkBar(list),
    ...months.map((ym) => h('section', { class: 'month' },
      h('h2', {}, monthName(ym)),
      groups.get(ym).length
        ? h('div', { class: 'evlist' }, ...groups.get(ym).map((r) => {
          const d = r.data;
          const [, m, day] = d.startDate.split('-');
          return h('div', { class: `ev ${d.eventType || ''}` },
            check(r),
            h('div', { class: 'date' }, h('b', {}, String(Number(day))), h('span', {}, MONTHS[Number(m) - 1].slice(0, 3))),
            h('div', { class: 'grow' },
              h('div', { class: 'ttl' }, r.title),
              h('div', { class: 'hint' }, [
                d.endDate ? `${fmt(d.startDate)} – ${fmt(d.endDate)}` : fmt(d.startDate),
                EVENT_TYPE[d.eventType], d.region && REGION_NAME[d.region], textOf(d.location),
              ].filter(Boolean).join(' · '))),
            stagePill(r), livePill(r), editBtn(r));
        }))
        : h('div', { class: 'gap' }, 'Nothing yet this month.'))));
}

/* ---------- trip routes ---------- */
function renderRoutes() {
  const list = state.rows.filter((r) => r.col === 'routes');
  return h('div', {},
    head('Trip routes', 'Ready-made routes users can copy into My trips. Build them from published places, traditions and artisans.',
      h('button', { class: 'btn', onclick: () => openEditor('routes', null) }, '+ New route')),
    h('div', { class: 'card tip' },
      h('strong', {}, 'How routes work'),
      h('ol', {},
        h('li', {}, 'Pick a region and give the route a clear name, e.g. "કચ્છની હસ્તકલા · 3 દિવસ".'),
        h('li', {}, 'Add stops to Day 1, Day 2… in visiting order (up to 5 days). Start typing a name to find it.'),
        h('li', {}, 'Submit, then a verifier publishes it. Its stops must already be published, or be verified in the same batch.'),
        h('li', {}, 'It appears on that region\'s page and in My trips. Users get their own copy to change.'))),
    bulkBar(list),
    list.length
      ? h('div', { class: 'routegrid' }, ...list.map((r) => {
        const days = daysOf(r.data);
        const stops = days.reduce((n, d) => n + d.length, 0);
        return h('div', { class: 'routecard' },
          h('div', { class: 'cover' }, imageOf(r.data) ? h('img', { src: imageOf(r.data), alt: '' }) : h('div', { class: 'ph' }, icon('route')),
            h('div', { class: 'over' }, check(r))),
          h('div', { class: 'body' },
            h('div', { class: 'hint' }, `${REGION_NAME[r.data.region] || 'No region'} · ${days.length} day(s) · ${stops} stop(s)`),
            h('div', { class: 'ttl' }, r.title),
            h('div', { class: 'row' }, stagePill(r), livePill(r), h('span', { class: 'grow' }), editBtn(r))));
      }))
      : h('div', { class: 'empty' }, 'No routes yet. Press "+ New route" to plan the first one.'));
}

/* ---------- music ---------- */
function renderMusic() {
  const tabs = { tracks: 'Songs', singers: 'Singers', playlists: 'Playlists' };
  const col = state.music;
  const of = (c) => state.rows.filter((r) => r.col === c);
  const list = of(col);
  const refId = (x) => (typeof x === 'string' ? x : x.id);
  const nameOf = new Map(of('singers').map((r) => [r.id, r.title]));
  const line = (r) => {
    const d = r.data;
    if (r.col === 'tracks') {
      return [MUSIC_TYPE[d.musicType], (d.singers || []).map((s) => nameOf.get(refId(s)) || refId(s)).join(', '),
        d.releaseYear, REGION_NAME[d.region]];
    }
    if (r.col === 'singers') {
      const songs = of('tracks').filter((t) => (t.data.singers || []).some((s) => refId(s) === r.id)).length;
      return [d.isGroup && 'Group', REGION_NAME[d.region], `${songs} song(s)`];
    }
    return [`${(d.tracks || []).length} song(s)`];
  };
  return h('div', {},
    head('Music', 'Songs, singers and playlists for the Music page.',
      h('button', { class: 'btn', onclick: () => openEditor('tracks', null) }, '+ Song'),
      h('button', { class: 'btn ghost', onclick: () => openEditor('singers', null) }, '+ Singer'),
      h('button', { class: 'btn ghost', onclick: () => openEditor('playlists', null) }, '+ Playlist')),
    h('div', { class: 'card tip' },
      h('strong', {}, 'Adding a song'),
      h('ol', {},
        h('li', {}, 'Get permission first: our own recording, the singer\'s written yes, or an open licence that allows it. Film songs and label recordings need the label\'s licence.'),
        h('li', {}, 'Put the recording in the media library: on the main computer, copy it to media/inbox and run "Add songs" in tools/media.'),
        h('li', {}, 'Add the singer, then the song. Choose the recording and write why we may play it.'),
        h('li', {}, 'Fill in only what a source confirms. An empty year is better than a wrong one.'),
        h('li', {}, 'Submit both together; a verifier publishes them.'))),
    h('div', { class: 'filters' }, ...Object.entries(tabs).map(([c, t]) => h('button', {
      class: `fchip${col === c ? ' on' : ''}`,
      onclick: () => { state.music = c; render(); },
    }, t, h('span', {}, String(of(c).length))))),
    bulkBar(list),
    list.length
      ? h('div', { class: 'routegrid' }, ...list.map((r) => h('div', { class: 'routecard' },
        h('div', { class: 'cover' }, imageOf(r.data) ? h('img', { src: imageOf(r.data), alt: '' }) : h('div', { class: 'ph' }, icon(r.col === 'singers' ? 'person' : 'music')),
          h('div', { class: 'over' }, check(r))),
        h('div', { class: 'body' },
          h('div', { class: 'hint' }, line(r).filter(Boolean).join(' · ')),
          h('div', { class: 'ttl' }, r.title),
          h('div', { class: 'row' }, stagePill(r), livePill(r), h('span', { class: 'grow' }), editBtn(r))))))
      : h('div', { class: 'empty' }, `No ${tabs[col].toLowerCase()} yet.`));
}

/* ---------- food ---------- */
function renderFood() {
  const tabs = { dishes: 'Dishes', stalls: 'Food stalls' };
  const tab = state.food;
  const dishes = state.rows.filter((r) => r.col === 'culture' && r.data.category === 'food');
  const stalls = state.rows.filter((r) => r.col === 'stalls');
  const list = tab === 'dishes' ? dishes : stalls;
  const refId = (x) => (typeof x === 'string' ? x : x.id);
  const nameOf = new Map(dishes.map((r) => [r.id, r.title]));
  const line = (r) => {
    const d = r.data;
    if (r.col === 'stalls') {
      return [textOf(d.city), d.since && `since ${d.since}`,
        (d.dishes || []).map((x) => nameOf.get(refId(x)) || refId(x)).join(', ')];
    }
    const measured = (d.ingredients || []).some((i) => i.qty !== undefined);
    const at = stalls.filter((s) => (s.data.dishes || []).some((x) => refId(x) === r.id)).length;
    return [measured && (d.cookSteps || []).length ? 'Full recipe' : 'Recipe not complete',
      (d.watchVideos || []).length ? 'Video' : 'No video', `${at} stall(s)`];
  };
  return h('div', {},
    head('Food and stalls', 'Dishes with their recipes, and the stalls and shops known for them.',
      h('button', { class: 'btn', onclick: () => openEditor('culture', null, { category: 'food' }) }, '+ Dish'),
      h('button', { class: 'btn ghost', onclick: () => openEditor('stalls', null) }, '+ Food stall')),
    h('div', { class: 'card tip' },
      h('strong', {}, 'Adding a food stall'),
      h('ol', {},
        h('li', {}, 'Use a public source: a newspaper, the shop\'s own website, or a visit by our team. Link it under Sources.'),
        h('li', {}, 'Name the owner only when that source does. Never add a private phone number.'),
        h('li', {}, 'Link the dishes to eat there. The stall then shows on those dishes\' pages.'),
        h('li', {}, 'Check that the stall is still open before you publish it.'))),
    h('div', { class: 'filters' }, ...Object.entries(tabs).map(([c, t]) => h('button', {
      class: `fchip${tab === c ? ' on' : ''}`,
      onclick: () => { state.food = c; render(); },
    }, t, h('span', {}, String((c === 'dishes' ? dishes : stalls).length))))),
    bulkBar(list),
    list.length
      ? h('div', { class: 'routegrid' }, ...list.map((r) => h('div', { class: 'routecard' },
        h('div', { class: 'cover' }, imageOf(r.data) ? h('img', { src: imageOf(r.data), alt: '' }) : h('div', { class: 'ph' }, icon('food')),
          h('div', { class: 'over' }, check(r))),
        h('div', { class: 'body' },
          h('div', { class: 'hint' }, line(r).filter(Boolean).join(' · ')),
          h('div', { class: 'ttl' }, r.title),
          h('div', { class: 'row' }, stagePill(r), livePill(r), h('span', { class: 'grow' }), editBtn(r))))))
      : h('div', { class: 'empty' }, `No ${tabs[tab].toLowerCase()} yet.`));
}

/* ---------- suggestions ---------- */
const SUGGEST_KIND = {
  correction: 'Correction', place: 'New place', tradition: 'New craft / tradition',
  artisan: 'New artisan', other: 'Idea',
};
const SUGGEST_STATUS = {
  new: 'New', accepted: 'Accepted (checking)', declined: 'Declined', done: 'Done (in the app)',
};
const SUGGEST_ISSUE = {
  wrongInfo: 'Wrong information', spelling: 'Spelling or language', photo: 'Photo',
  missing: 'Something missing', changed: 'Timings or details changed', other: 'Something else',
};
const SUGGEST_BASIS = { seen: 'Has seen it themselves', local: 'Local knowledge', online: 'An online source' };
const COL_OF_TARGET = new Set(COLLECTIONS);

async function reviewSuggestion(s, status, note) {
  setMsg('info', ['Saving…']);
  try {
    await updateDoc(doc(db, 'suggestions', s.id), {
      status, reviewNote: note.trim(), reviewedBy: by(), reviewedAt: serverTimestamp(),
    });
    await cmd.audit(ctx, 'suggestion-review', `suggestions/${s.id}`, by(), { note: `${status}${note.trim() ? `: ${note.trim()}` : ''}` });
    Object.assign(s, { status, reviewNote: note.trim(), reviewedBy: by() });
    state.msg = { type: 'ok', lines: ['Saved. The person who sent it sees the new status in the app.'] };
  } catch (e) {
    state.msg = { type: 'err', lines: [friendly(e)] };
  }
  render();
}

/** A new draft filled in from a suggestion: never published without checking. */
function draftFromSuggestion(s) {
  const name = s.name ? { gu: s.name } : undefined;
  const loc = s.place ? { gu: s.place } : undefined;
  const refs = s.source ? [s.source] : undefined;
  if (s.kind === 'artisan') return openEditor('artisans', null, { name, location: loc, region: s.region, references: refs });
  return openEditor('culture', null, {
    category: s.kind === 'place' ? 'places' : undefined, title: name, location: loc, references: refs,
  });
}

function renderSuggestions() {
  const f = state.suggestFilter;
  const k = state.suggestKind;
  const list = state.suggestions.filter((x) => (f === 'all' || (x.status || 'new') === f) && (k === 'all' || x.kind === k));
  const counts = {};
  for (const s of state.suggestions) counts[s.status || 'new'] = (counts[s.status || 'new'] || 0) + 1;
  const when = (t) => (t && t.toDate ? t.toDate().toISOString().replace('T', ' ').slice(0, 16) : '');
  const seg = (v, t) => h('button', { class: `seg${f === v ? ' on' : ''}`, onclick: () => { state.suggestFilter = v; render(); } },
    t, v !== 'all' && counts[v] ? ` (${counts[v]})` : '');
  const kindSel = h('select', { onchange: (e) => { state.suggestKind = e.target.value; render(); } },
    h('option', { value: 'all' }, 'Every kind'),
    ...Object.entries(SUGGEST_KIND).map(([v, t]) => h('option', { value: v, selected: v === k }, t)));

  const card = (s) => {
    const status = h('select', {}, ...Object.entries(SUGGEST_STATUS)
      .map(([v, t]) => h('option', { value: v, selected: v === (s.status || 'new') }, t)));
    const note = h('input', { type: 'text', placeholder: 'Reply to the sender (optional, shown in their app)', value: s.reviewNote || '', maxlength: 1000 });
    const t = s.target;
    const canEdit = t && COL_OF_TARGET.has(t.col);
    const details = [
      s.name && ['Name', s.name],
      s.issue && ['Problem', SUGGEST_ISSUE[s.issue] || s.issue],
      s.place && ['Place', s.place],
      s.region && ['Region', REGION_NAME[s.region] || s.region],
      s.basis && ['They know from', SUGGEST_BASIS[s.basis] || s.basis],
    ].filter(Boolean);
    return h('div', { class: `card sug ${s.kind}` },
      h('div', { class: 'sughead' },
        pill(SUGGEST_KIND[s.kind] || s.kind, `k-${s.kind}`),
        h('span', { class: 'hint' }, `${when(s.createdAt)} · ${s.lang === 'en' ? 'English' : 'ગુજરાતી'}${s.app ? ` · app ${s.app}` : ''}`),
        h('span', { class: 'grow' }),
        pill(SUGGEST_STATUS[s.status || 'new'], { new: 'review', accepted: 'draft', declined: 'muted', done: 'ok' }[s.status || 'new'])),
      t && h('p', {}, 'About: ', h('strong', {}, t.title || t.id), ' ', h('span', { class: 'mono hint' }, `(${t.col}/${t.id})`)),
      details.length && h('dl', { class: 'facts' }, ...details.flatMap(([a, b]) => [h('dt', {}, a), h('dd', {}, b)])),
      h('blockquote', {}, s.text || ''),
      s.source && h('p', {}, 'Source: ', h('a', { href: s.source, target: '_blank', rel: 'noopener noreferrer' }, s.source)),
      h('div', { class: 'row' },
        canEdit && h('button', { class: 'btn small ghost', onclick: () => openEditor(t.col, t.id) }, 'Open its draft'),
        ['place', 'tradition', 'artisan'].includes(s.kind) && h('button', { class: 'btn small ghost', onclick: () => draftFromSuggestion(s) }, '+ Start a draft from this')),
      h('p', { class: 'hint' }, 'Check it against a reliable source before changing content. Accepting publishes nothing.'),
      h('div', { class: 'toolbar' }, status, note,
        h('button', { class: 'btn', onclick: () => reviewSuggestion(s, status.value, note.value) }, 'Save')),
      s.reviewedBy && h('p', { class: 'hint' }, `Last reviewed by ${s.reviewedBy}`));
  };

  return h('div', {},
    head('Suggestions', 'Sent by app users. Never published automatically: add or fix content through a draft, then verify as usual.',
      h('button', { class: 'btn ghost', onclick: () => go('suggestions') }, '↻ Refresh')),
    h('div', { class: 'toolbar' },
      h('div', { class: 'segs' }, seg('new', 'New'), seg('accepted', 'Accepted'), seg('declined', 'Declined'), seg('done', 'Done'), seg('all', 'All')),
      kindSel),
    list.length ? list.map(card) : h('div', { class: 'empty' }, 'Nothing here.'));
}

/* ---------- shop orders ---------- */
const ORDER_STATUS = {
  placed: 'New', confirmed: 'Confirmed', packed: 'Packed', shipped: 'Shipped', delivered: 'Delivered', cancelled: 'Cancelled',
};
const PAYMENT = { pending: 'Not paid yet', claimed: 'Buyer says paid (check UTR)', paid: 'Paid', refunded: 'Refunded' };
const rs = (n) => `₹${Number(n || 0).toLocaleString('en-IN')}`;

async function saveOrder(o, changes) {
  try {
    await updateDoc(doc(db, 'orders', o.id), { ...changes, updatedBy: by(), updatedAt: serverTimestamp() });
    Object.assign(o, changes);
    setMsg('ok', [`Order GS-${o.id.slice(0, 6).toUpperCase()} saved.`,
      changes.status === 'confirmed' ? 'Remember to lower the stock of its items (edit the item, then publish).' : '']
      .filter(Boolean));
    render();
  } catch (e) {
    setMsg('err', [friendly(e)]);
  }
}

function renderOrders() {
  const f = state.orderFilter;
  const open = (o) => !['delivered', 'cancelled'].includes(o.status);
  const list = state.orders.filter((o) => (f === 'all' ? true : f === 'open' ? open(o) : o.status === f));
  const when = (t) => (t && t.toDate ? t.toDate().toISOString().replace('T', ' ').slice(0, 16) : '');
  const seg = (v, t) => h('button', { class: `seg${f === v ? ' on' : ''}`, onclick: () => { state.orderFilter = v; render(); } },
    t, ` (${state.orders.filter((o) => (v === 'all' ? true : v === 'open' ? open(o) : o.status === v)).length})`);
  const card = (o) => {
    const status = h('select', {}, ...Object.entries(ORDER_STATUS).map(([v, t]) => h('option', { value: v, selected: v === o.status }, t)));
    const payment = h('select', {}, ...Object.entries(PAYMENT).map(([v, t]) => h('option', { value: v, selected: v === o.payment }, t)));
    const courier = h('input', { type: 'text', placeholder: 'Courier, e.g. India Post', value: o.courier || '', maxlength: 80 });
    const tracking = h('input', { type: 'text', placeholder: 'Tracking number', value: o.tracking || '', maxlength: 80 });
    const note = h('input', { type: 'text', placeholder: 'Note to the buyer (shown in their app)', value: o.sellerNote || '', maxlength: 500 });
    const a = o.address || {};
    const sum = (o.lines || []).reduce((s, l) => s + l.price * l.qty, 0);
    return h('div', { class: `card sug ${o.status}` },
      h('div', { class: 'sughead' },
        h('strong', {}, `GS-${o.id.slice(0, 6).toUpperCase()}`),
        h('span', { class: 'hint' }, `${when(o.createdAt)} · ${o.lang === 'en' ? 'English' : 'ગુજરાતી'}`),
        h('span', { class: 'grow' }),
        pill(ORDER_STATUS[o.status] || o.status, { placed: 'review', delivered: 'ok', cancelled: 'muted' }[o.status] || 'draft'),
        pill(PAYMENT[o.payment] || o.payment, o.payment === 'paid' ? 'ok' : o.payment === 'claimed' ? 'review' : 'muted')),
      h('p', {}, 'Maker: ', h('strong', {}, o.sellerName || o.sellerId), ' ', h('span', { class: 'mono hint' }, `(artisans/${o.sellerId})`)),
      h('table', { class: 'items' },
        h('tbody', {}, ...(o.lines || []).map((l) => h('tr', {},
          h('td', {}, l.name), h('td', { class: 'mono hint' }, l.pid), h('td', {}, `${l.qty} × ${rs(l.price)}`), h('td', {}, rs(l.price * l.qty)))),
          h('tr', {}, h('td', {}, 'Delivery'), h('td', {}), h('td', {}), h('td', {}, rs(o.shipping))),
          h('tr', {}, h('td', {}, h('strong', {}, 'Total')), h('td', {}), h('td', {}), h('td', {}, h('strong', {}, rs(o.total)))))),
      sum + (o.shipping || 0) !== o.total && h('div', { class: 'msg err' }, 'The total does not add up. Do not ship; check with the buyer.'),
      h('dl', { class: 'facts' },
        h('dt', {}, 'Payment'), h('dd', {}, `${o.method === 'cod' ? 'Cash on delivery' : 'UPI to the maker'}${o.utr ? ` · UTR ${o.utr}` : ''}`),
        h('dt', {}, 'Deliver to'), h('dd', {}, `${a.name || ''}, ${[a.line1, a.line2, a.city, a.district, a.state, a.pin].filter(Boolean).join(', ')}`),
        h('dt', {}, 'Phone'), h('dd', {}, a.phone || ''),
        o.note && h('dt', {}, 'Buyer\'s note'), o.note && h('dd', {}, o.note),
        o.cancelReason && h('dt', {}, 'Why cancelled'), o.cancelReason && h('dd', {}, o.cancelReason)),
      h('p', { class: 'hint' }, 'The buyer\'s address and phone are only for this delivery. Share them with the maker, and no one else.'),
      h('div', { class: 'toolbar' }, status, payment),
      h('div', { class: 'toolbar' }, courier, tracking),
      h('div', { class: 'toolbar' }, note,
        h('button', {
          class: 'btn',
          onclick: () => saveOrder(o, {
            status: status.value, payment: payment.value,
            courier: courier.value.trim(), tracking: tracking.value.trim(), sellerNote: note.value.trim(),
          }),
        }, 'Save')),
      o.updatedBy && h('p', { class: 'hint' }, `Last changed by ${o.updatedBy}`));
  };
  return h('div', {},
    head('Shop orders', 'Orders placed in the app. Check a UPI payment with the maker (match the UTR) before marking it paid.',
      h('button', { class: 'btn ghost', onclick: () => go('orders') }, '↻ Refresh')),
    h('div', { class: 'toolbar' },
      h('div', { class: 'segs' }, seg('open', 'Open'), seg('placed', 'New'), seg('shipped', 'Shipped'), seg('delivered', 'Delivered'),
        seg('cancelled', 'Cancelled'), seg('all', 'All'))),
    list.length ? list.map(card) : h('div', { class: 'empty' }, 'No orders here.'));
}

/* ---------- editor ---------- */
function renderEditor() {
  const { col, id, rec, prefill, back } = state.edit;
  const editor = buildEditor(col, rec ? rec.data : prefill, id, {
    upload: (kind, itemId, progress) => uploadDraft(kind, itemId, progress),
    options,
  });
  const save = async () => {
    const { raw, errors } = editor.read();
    if (errors.length) return setMsg('err', errors);
    setMsg('info', ['Saving…']);
    try {
      const res = await cmd.importBundle(ctx, { [col]: [raw] }, { apply: true, by: by() });
      if (res.errors.length) return setMsg('err', res.errors);
      state.view = back || 'items';
      state.msg = { type: 'ok', lines: [`Saved "${titleOf(col, raw)}" as a draft.`, 'Next: tick it and press "Submit for review".'] };
      return refresh();
    } catch (e) {
      return setMsg('err', [friendly(e)]);
    }
  };
  const row = id && state.rows.find((r) => r.key === `${col}/${id}`);
  return h('div', { class: 'editor' },
    head(`${id ? 'Edit' : 'New'} ${LABELS[col].toLowerCase()}`, row ? `${row.title} · ${STAGE[row.stage]}${row.live ? ' · live in the app' : ''}` : 'Fill in Gujarati first; English is optional.',
      h('button', { class: 'btn ghost', onclick: () => go(back || 'items') }, '← Back')),
    rec && rec.status !== 'unverified' && h('div', { class: 'msg info' },
      'Saving moves this item back to Draft. Any published version stays live until the new one is verified.'),
    prefill && h('div', { class: 'msg info' }, 'Started from a user suggestion. Check every detail against a reliable source and add it under Sources.'),
    editor.el,
    h('div', { class: 'savebar' },
      h('span', { class: 'hint' }, 'Saved as a draft. Nothing reaches the app until a verifier publishes it.'),
      h('span', { class: 'grow' }),
      h('button', { class: 'btn ghost', onclick: () => go(back || 'items') }, 'Cancel'),
      h('button', { class: 'btn', onclick: save }, 'Save draft')));
}

/* ---------- contacts ---------- */
function renderContacts() {
  const inputs = {};
  const input = (name, placeholder, type = 'text') => (inputs[name] = h('input', { type, placeholder }));
  const method = h('select', {}, ...[['written', 'Written consent'], ['recorded-verbal', 'Recorded verbal consent'], ['in-person-form', 'In-person form']].map(([v, t]) => h('option', { value: v }, t)));
  const artisans = options(['artisan']);
  const pick = (name) => (inputs[name] = h('select', {}, h('option', { value: '' }, '— choose an artisan —'),
    ...artisans.map((a) => h('option', { value: a.id }, `${a.title} (${a.id})`))));

  const saveContact = () => {
    const body = { artisanId: inputs.artisanId.value.trim() };
    for (const k of ['phone', 'whatsapp', 'email', 'website', 'upi', 'address']) {
      if (inputs[k].value.trim()) body[k] = inputs[k].value.trim();
    }
    body.consent = { givenAt: inputs.givenAt.value, method: method.value, givenBy: inputs.givenBy.value.trim() };
    if (inputs.note.value.trim()) body.consent.note = inputs.note.value.trim();
    return run('Saving contact', () => cmd.contactSet(ctx, body, { apply: true, by: by() }));
  };
  const rmWhy = h('input', { type: 'text', placeholder: 'Reason (for example: the artisan asked)' });

  return h('div', {},
    head('Artisan contacts', 'Shown in the app only with recorded consent, and only while the artisan is published.'),
    h('div', { class: 'grid2' },
      h('div', { class: 'card form' },
        h('h2', {}, 'Save contact with consent'),
        h('p', { class: 'hint' }, 'Only after the artisan has agreed. Phone numbers need the country code (+91…).'),
        field('Artisan', pick('artisanId')),
        h('div', { class: 'pair' }, field('Phone', input('phone', '+91…')), field('WhatsApp', input('whatsapp', '+91…'))),
        h('div', { class: 'pair' }, field('Email', input('email', 'name@example.com', 'email')), field('Website', input('website', 'https://…', 'url'))),
        h('div', { class: 'pair' }, field('UPI ID (for shop orders)', input('upi', 'name@okbank')), field('Workshop address (for visitors)', input('address', 'Street, village, district'))),
        h('p', { class: 'hint' }, 'The UPI ID is shown only to a buyer paying an order. A UPI business ID works best: some UPI apps limit payments to personal IDs.'),
        h('div', { class: 'pair' }, field('Consent given on', input('givenAt', '', 'date')), field('How', method)),
        field('Given by', input('givenBy', 'The artisan, or the family member who agreed')),
        field('Where the record is kept', input('note', 'Signed form, recording…')),
        h('button', { class: 'btn', onclick: saveContact }, 'Save contact')),
      h('div', { class: 'card form' },
        h('h2', {}, 'Withdraw consent'),
        h('p', { class: 'hint' }, 'Deletes the contact at once. The artisan page stays.'),
        field('Artisan', pick('rmId')),
        field('Reason', rmWhy),
        h('button', {
          class: 'btn ghost danger',
          onclick: () => run('Removing contact', () => cmd.contactRemove(ctx, inputs.rmId.value.trim(), { apply: true, by: by(), reason: rmWhy.value.trim() })),
        }, 'Remove contact'))));
}

/* ---------- activity ---------- */
function renderActivity() {
  const tone = (a) => ({ verify: 'ok', 'suggestion-review': 'type', unpublish: 'danger', submit: 'review', import: 'draft' }[a] || 'muted');
  return h('div', {},
    head('Activity log', 'The last 80 actions by the team. Every publish, unpublish and contact change is recorded.'),
    h('div', { class: 'scroll' }, h('table', { class: 'items' },
      h('thead', {}, h('tr', {}, ...['When', 'Who', 'What', 'Item', 'Note'].map((t) => h('th', {}, t)))),
      h('tbody', {}, ...state.activity.map((a) => h('tr', {},
        h('td', { class: 'hint' }, (a.at || '').replace('T', ' ').slice(0, 16)),
        h('td', {}, a.by || ''),
        h('td', {}, pill(a.action || '', tone(a.action))),
        h('td', { class: 'mono' }, a.target || ''),
        h('td', {}, a.note || a.reason || a.rights || '')))))));
}

function render() {
  if (!state.user) return renderLogin();
  if (!state.role) {
    return renderShell(h('div', { class: 'card' }, h('h2', {}, 'No role yet'),
      h('p', {}, 'You are signed in, but this account has no role. Ask the project owner to give your email a role, then sign out and in again.')));
  }
  if (!state.loaded) return renderShell(h('div', { class: 'loading' }, h('div', { class: 'garba' }), 'Loading…'));
  const views = {
    home: renderHome, items: renderItems, orders: renderOrders, edit: renderEditor, events: renderEvents, routes: renderRoutes, music: renderMusic, food: renderFood,
    suggestions: renderSuggestions, contacts: renderContacts, activity: renderActivity,
  };
  return renderShell((views[state.view] || renderHome)());
}

onAuthStateChanged(auth, async (user) => {
  state.user = user;
  state.role = null;
  state.selfVerify = false;
  state.loaded = false;
  if (!user) return renderLogin();
  try {
    const token = await user.getIdTokenResult(true);
    state.role = ['editor', 'verifier'].includes(token.claims.role) ? token.claims.role : null;
    state.selfVerify = token.claims.selfVerify === true;
  } catch { /* shown as "no role" */ }
  state.view = 'home';
  render();
  return state.role ? refresh() : undefined;
});
