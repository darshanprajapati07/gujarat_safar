import { onAuthStateChanged, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import { collection, getDocs, limit, orderBy, query } from 'firebase/firestore';
import { auth, db } from './fb.js';
import { clientStore } from './clientStore.js';
import { h } from './dom.js';
import { buildEditor } from './forms.js';
import { findDraftMedia, promote, replaceUrls, uploadDraft } from './media.js';
import { SCHEMAS } from '../../admin/src/schema.js';
import cmd from '../../admin/src/commands.js';

const root = document.getElementById('app');
const COLLECTIONS = Object.keys(SCHEMAS);
const LABELS = {
  regions: 'Region', culture: 'Culture / craft', artisans: 'Artisan',
  products: 'Product', stories: 'Story', videos: 'Video',
  events: 'Festival / event',
};
const STAGE = { unverified: 'Draft', inReview: 'In review', verified: 'Verified' };
const LIVE = { verified: 'Live in app', unverified: 'Offline' };
const ctx = { store: clientStore, now: () => new Date().toISOString() };
const state = {
  user: null, role: null, selfVerify: false, view: 'items',
  rows: [], selected: new Set(), edit: null, activity: [], msg: null,
};

const by = () => state.user.email;
const draftKey = (col, id) => `${col}__${id}`;
const field = (text, el) => h('div', { class: 'field' }, h('label', {}, text), el);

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
  el.replaceChildren(...(m ? m.lines : []).map((l) => h('div', {}, l)));
}
function setMsg(type, lines) {
  state.msg = { type, lines };
  paintMsg();
}

/* ---------- data ---------- */
const titleOf = (col, data) => {
  const f = SCHEMAS[col].titleField;
  return (f && data && data[f] && data[f].gu) || (col === 'regions' ? '(region)' : '(untitled)');
};

async function loadRows() {
  const [drafts, ...lives] = await Promise.all([
    clientStore.list(cmd.DRAFTS),
    ...COLLECTIONS.map((c) => clientStore.list(c)),
  ]);
  const live = new Map();
  COLLECTIONS.forEach((c, i) => lives[i].forEach((d) => live.set(`${c}/${d.id}`, d.data.status)));
  state.rows = drafts.map(({ data: rec }) => ({
    key: `${rec.collection}/${rec.id}`,
    col: rec.collection,
    id: rec.id,
    title: titleOf(rec.collection, rec.data),
    stage: rec.status,
    live: live.get(`${rec.collection}/${rec.id}`) || '',
    updatedAt: rec.updatedAt || '',
  })).sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));
}

async function refresh() {
  try {
    await loadRows();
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

function act(kind) {
  const keys = selectedKeys();
  if (!keys.length) return setMsg('err', ['Tick at least one item first.']);
  if (kind === 'submit') {
    return run('Submitting', () => cmd.submit(ctx, keys, { apply: true, by: by() }));
  }
  if (kind === 'unpublish') {
    const reason = prompt('Why is this being taken offline?');
    if (!reason) return undefined;
    return run('Unpublishing', () => cmd.unpublish(ctx, keys, { apply: true, by: by(), reason }));
  }
  const note = prompt('How was this checked? (for example: "Compared with the interview recording")');
  if (!note) return undefined;
  return run('Verifying', () => verifyFlow(keys, note));
}

async function openEditor(col, id) {
  try {
    const rec = id ? await clientStore.get(cmd.DRAFTS, draftKey(col, id)) : null;
    state.edit = { col, id, rec };
    state.view = 'edit';
    state.msg = null;
    render();
  } catch (e) {
    setMsg('err', [friendly(e)]);
  }
}

async function go(view) {
  state.view = view;
  state.msg = null;
  if (view === 'activity') {
    try {
      const snap = await getDocs(query(collection(db, 'admin_audit'), orderBy('at', 'desc'), limit(50)));
      state.activity = snap.docs.map((d) => d.data());
    } catch (e) {
      state.msg = { type: 'err', lines: [friendly(e)] };
    }
  }
  if (view === 'items') return refresh();
  return render();
}

/* ---------- views ---------- */
function renderLogin() {
  const email = h('input', { type: 'email', placeholder: 'Email', autocomplete: 'username', required: true });
  const pass = h('input', { type: 'password', placeholder: 'Password', autocomplete: 'current-password', required: true });
  const err = h('div', { class: 'msg hidden' });
  root.replaceChildren(h('form', {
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
  }, h('h1', {}, 'ગુજરાત સફર · Admin'), email, pass, h('button', { class: 'btn', type: 'submit' }, 'Sign in'), err));
}

function renderShell(content) {
  const tabs = [['items', 'Content'], ...(state.role === 'verifier' ? [['contacts', 'Contacts']] : []), ['activity', 'Activity']];
  const active = state.view === 'edit' ? 'items' : state.view;
  root.replaceChildren(
    h('header', {},
      h('strong', {}, 'ગુજરાત સફર · Admin'),
      h('span', { class: 'grow' }),
      h('span', { class: 'badge' }, state.role || 'no role'),
      h('span', {}, state.user.email),
      h('button', { class: 'btn small ghost', onclick: () => signOut(auth) }, 'Sign out')),
    h('nav', {}, ...tabs.map(([k, t]) => h('button', { class: `tab${active === k ? ' on' : ''}`, onclick: () => go(k) }, t))),
    h('main', {}, h('div', { id: 'msg', class: 'msg hidden' }), content));
  paintMsg();
}

function renderItems() {
  const verifier = state.role === 'verifier';
  const toolbar = h('div', { class: 'toolbar' },
    h('select', { id: 'newcol' }, ...COLLECTIONS.map((c) => h('option', { value: c }, LABELS[c]))),
    h('button', { class: 'btn', onclick: () => openEditor(document.getElementById('newcol').value, null) }, '+ New'),
    h('span', { class: 'grow' }),
    h('button', { class: 'btn ghost', onclick: () => act('submit') }, 'Submit for review'),
    verifier && h('button', { class: 'btn', onclick: () => act('verify') }, 'Verify & publish'),
    verifier && h('button', { class: 'btn ghost', onclick: () => act('unpublish') }, 'Unpublish'),
    h('button', { class: 'btn ghost', onclick: refresh }, 'Refresh'));

  const body = state.rows.length
    ? h('div', { class: 'scroll' }, h('table', {},
      h('thead', {}, h('tr', {}, ...['', 'Type', 'Title', 'ID', 'Stage', 'In the app', ''].map((t) => h('th', {}, t)))),
      h('tbody', {}, ...state.rows.map((r) => h('tr', {},
        h('td', {}, h('input', {
          type: 'checkbox',
          checked: state.selected.has(r.key),
          onchange: (e) => { if (e.target.checked) state.selected.add(r.key); else state.selected.delete(r.key); },
        })),
        h('td', {}, LABELS[r.col]),
        h('td', {}, r.title),
        h('td', { class: 'mono' }, r.id),
        h('td', {}, STAGE[r.stage] || r.stage),
        h('td', {}, LIVE[r.live] || '—'),
        h('td', {}, h('button', { class: 'btn small ghost', onclick: () => openEditor(r.col, r.id) }, 'Edit')))))))
    : h('p', { class: 'hint' }, 'Nothing here yet. Choose a type and press "+ New".');

  return h('div', {}, toolbar,
    h('p', { class: 'hint' }, 'Items that link to each other (a craft and its artisan) must be verified together: tick all of them, then press "Verify & publish".'),
    body);
}

function renderEditor() {
  const { col, id, rec } = state.edit;
  const editor = buildEditor(col, rec ? rec.data : null, id, {
    upload: (kind, itemId, progress) => uploadDraft(kind, itemId, progress),
  });
  const save = async () => {
    const { raw, errors } = editor.read();
    if (errors.length) return setMsg('err', errors);
    setMsg('info', ['Saving…']);
    try {
      const res = await cmd.importBundle(ctx, { [col]: [raw] }, { apply: true, by: by() });
      if (res.errors.length) return setMsg('err', res.errors);
      state.view = 'items';
      state.msg = { type: 'ok', lines: [`Saved ${col}/${raw.id} as a draft.`, 'Next: tick it in the list and press "Submit for review".'] };
      return refresh();
    } catch (e) {
      return setMsg('err', [friendly(e)]);
    }
  };
  return h('div', { class: 'card' },
    h('h2', {}, `${id ? 'Edit' : 'New'} · ${LABELS[col]}`),
    rec && rec.status !== 'unverified' && h('p', { class: 'hint' },
      'Saving moves this item back to Draft. Any published version stays live until the new one is verified.'),
    editor.el,
    h('div', { class: 'toolbar' },
      h('button', { class: 'btn', onclick: save }, 'Save draft'),
      h('button', { class: 'btn ghost', onclick: () => go('items') }, 'Cancel')));
}

function renderContacts() {
  const inputs = {};
  const input = (name, placeholder, type = 'text') => (inputs[name] = h('input', { type, placeholder }));
  const method = h('select', {}, ...['written', 'recorded-verbal', 'in-person-form'].map((m) => h('option', { value: m }, m)));

  const saveContact = () => {
    const body = { artisanId: inputs.artisanId.value.trim() };
    for (const k of ['phone', 'whatsapp', 'email', 'website']) {
      if (inputs[k].value.trim()) body[k] = inputs[k].value.trim();
    }
    body.consent = { givenAt: inputs.givenAt.value, method: method.value, givenBy: inputs.givenBy.value.trim() };
    if (inputs.note.value.trim()) body.consent.note = inputs.note.value.trim();
    return run('Saving contact', () => cmd.contactSet(ctx, body, { apply: true, by: by() }));
  };
  const rmId = h('input', { type: 'text', placeholder: 'artisan-id' });
  const rmWhy = h('input', { type: 'text', placeholder: 'Reason (for example: the artisan asked)' });

  return h('div', {},
    h('div', { class: 'card form' },
      h('h2', {}, 'Save contact details with consent'),
      h('p', { class: 'hint' }, 'Only after the artisan has agreed. Phone numbers need the country code (+91…). The contact shows in the app only while the artisan is published.'),
      field('Artisan ID', input('artisanId', 'artisan-id')),
      field('Phone', input('phone', '+91…')),
      field('WhatsApp', input('whatsapp', '+91…')),
      field('Email', input('email', 'name@example.com', 'email')),
      field('Website', input('website', 'https://…', 'url')),
      field('Consent given on', input('givenAt', '', 'date')),
      field('How was consent given?', method),
      field('Given by', input('givenBy', 'The artisan, or the family member who agreed')),
      field('Where the record is kept', input('note', 'Signed form, recording…')),
      h('button', { class: 'btn', onclick: saveContact }, 'Save contact')),
    h('div', { class: 'card form' },
      h('h2', {}, 'Withdraw consent / remove contact'),
      field('Artisan ID', rmId),
      field('Reason', rmWhy),
      h('button', {
        class: 'btn ghost',
        onclick: () => run('Removing contact', () => cmd.contactRemove(ctx, rmId.value.trim(), { apply: true, by: by(), reason: rmWhy.value.trim() })),
      }, 'Remove contact')));
}

function renderActivity() {
  return h('div', { class: 'scroll' }, h('table', {},
    h('thead', {}, h('tr', {}, ...['When', 'Who', 'What', 'Target', 'Note'].map((t) => h('th', {}, t)))),
    h('tbody', {}, ...state.activity.map((a) => h('tr', {},
      h('td', {}, (a.at || '').replace('T', ' ').slice(0, 16)),
      h('td', {}, a.by || ''),
      h('td', {}, a.action || ''),
      h('td', { class: 'mono' }, a.target || ''),
      h('td', {}, a.note || a.reason || a.rights || ''))))));
}

function render() {
  if (!state.user) return renderLogin();
  if (!state.role) {
    return renderShell(h('div', { class: 'card' }, h('h2', {}, 'No role yet'),
      h('p', {}, 'You are signed in, but this account has no role. Ask the project owner to give your email a role, then sign out and in again.')));
  }
  const views = { items: renderItems, edit: renderEditor, contacts: renderContacts, activity: renderActivity };
  return renderShell((views[state.view] || renderItems)());
}

onAuthStateChanged(auth, async (user) => {
  state.user = user;
  state.role = null;
  state.selfVerify = false;
  if (!user) return renderLogin();
  try {
    const token = await user.getIdTokenResult(true);
    state.role = ['editor', 'verifier'].includes(token.claims.role) ? token.claims.role : null;
    state.selfVerify = token.claims.selfVerify === true;
  } catch { /* shown as "no role" */ }
  state.view = 'items';
  return state.role ? refresh() : render();
});