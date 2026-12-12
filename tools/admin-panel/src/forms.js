import { REGIONS, SCHEMAS } from '../../admin/src/schema.js';
import { h } from './dom.js';

const SHORT = new Set(['title', 'name', 'location', 'craft', 'craftCategory', 'price', 'languages', 'narrator']);
const HINTS = {
  featured: "Tick to show this on the app's Home screen.",
  category: 'Decides which Explore category lists it.',
  references: 'One per line. Required to publish: where this information came from.',
  imageDescription: 'Required when there is a main image (read aloud by screen readers).',
  photoDescription: 'Required when there is a photo (read aloud by screen readers).',
  price: 'Exactly as the artisan states it, or leave empty.',
  tags: 'One per line: ગુજરાતી | English (English optional).',
  startDate: 'From an official source for this year; lunar festivals move every year.',
  endDate: 'Leave empty for a one-day event.',
  mapQuery: 'What to search in Maps, e.g. "Dhordo, Kutch, Gujarat". Optional.',
  audioUrl: 'A recorded narration (.mp3 / .m4a, or a Firebase Storage upload). Use recordings you have the rights to.',
  narrator: 'Who reads it, e.g. the artisan, or a team member.',
  offersVisits: 'Tick only if the artisan agreed to visitors at their workshop.',
  takesOrders: 'Tick only if the artisan agreed to take custom orders.',
  shipsIndia: 'Tick only if the artisan sends pieces across India.',
  languages: 'Languages the artisan speaks, e.g. "ગુજરાતી, હિન્દી".',
  visitNote: 'How to visit, in the artisan\'s words, e.g. "Call a day ahead; mornings only".',
};
const label = (n) => n.replace(/([A-Z])/g, ' $1').replace(/^./, (c) => c.toUpperCase());
const lines = (s) => s.split('\n').map((x) => x.trim()).filter(Boolean);

function textW(name) {
  const mk = (ph) => (SHORT.has(name)
    ? h('input', { type: 'text', placeholder: ph })
    : h('textarea', { rows: 4, placeholder: ph }));
  const gu = mk('ગુજરાતી (required)');
  const en = mk('English (optional)');
  return {
    el: h('div', { class: 'pair' }, gu, en),
    get() {
      const g = gu.value.trim();
      const e = en.value.trim();
      if (!g && !e) return undefined;
      const out = { gu: g };
      if (e) out.en = e;
      return out;
    },
    set(v) {
      gu.value = v.gu || '';
      en.value = v.en || '';
    },
  };
}

function linesW(isTexts) {
  const ta = h('textarea', {
    rows: 4,
    placeholder: isTexts ? 'One per line: ગુજરાતી | English' : 'One per line',
  });
  return {
    el: ta,
    get() {
      const items = lines(ta.value);
      if (!items.length) return undefined;
      if (!isTexts) return items;
      return items.map((l) => {
        const [g, ...rest] = l.split('|');
        const out = { gu: g.trim() };
        const e = rest.join('|').trim();
        if (e) out.en = e;
        return out;
      });
    },
    set(v) {
      ta.value = (v || []).map((t) => (isTexts ? (t.en ? `${t.gu} | ${t.en}` : t.gu) : t)).join('\n');
    },
  };
}

function uploadButton(kind, ctx, onUrl, status) {
  return h('button', {
    type: 'button',
    class: 'btn small',
    onclick: async () => {
      status.className = 'hint';
      try {
        status.textContent = 'Choosing…';
        const url = await ctx.upload(kind, (p) => { status.textContent = `Uploading ${p}%`; });
        if (url) {
          onUrl(url);
          status.textContent = 'Uploaded (private until a verifier publishes it).';
        } else {
          status.textContent = '';
        }
      } catch (e) {
        status.className = 'hint err';
        status.textContent = e.message;
      }
    },
  }, kind === 'video' ? 'Upload MP4' : 'Upload image');
}

function urlW(name, ctx) {
  const input = h('input', { type: 'url', placeholder: 'https://… or use Upload' });
  const status = h('span', { class: 'hint' });
  const kind = name === 'videoUrl' ? 'video' : 'image';
  return {
    el: h('div', { class: 'row' }, input, uploadButton(kind, ctx, (u) => { input.value = u; }, status), status),
    get: () => input.value.trim() || undefined,
    set: (v) => { input.value = v || ''; },
  };
}

function imagesW(ctx) {
  const box = h('div', { class: 'images' });
  const rows = [];
  const add = (v = {}) => {
    const url = h('input', { type: 'url', placeholder: 'https://… or use Upload' });
    const dg = h('input', { type: 'text', placeholder: 'Description ગુજરાતી' });
    const de = h('input', { type: 'text', placeholder: 'Description English' });
    const status = h('span', { class: 'hint' });
    const row = { url, dg, de };
    const el = h('div', { class: 'imgrow' },
      url,
      h('div', { class: 'row' }, dg, de),
      h('div', { class: 'row' },
        uploadButton('image', ctx, (u) => { url.value = u; }, status),
        h('button', {
          type: 'button',
          class: 'btn small ghost',
          onclick: () => { rows.splice(rows.indexOf(row), 1); el.remove(); },
        }, 'Remove'),
        status));
    url.value = v.url || '';
    dg.value = (v.description && v.description.gu) || '';
    de.value = (v.description && v.description.en) || '';
    rows.push(row);
    box.append(el);
  };
  return {
    el: h('div', {}, box, h('button', { type: 'button', class: 'btn small', onclick: () => add() }, '+ Add photo')),
    get() {
      const out = rows.map((r) => {
        const u = r.url.value.trim();
        const g = r.dg.value.trim();
        const e = r.de.value.trim();
        if (!u && !g && !e) return null;
        const o = { url: u };
        if (g || e) {
          o.description = { gu: g };
          if (e) o.description.en = e;
        }
        return o;
      }).filter(Boolean);
      return out.length ? out : undefined;
    },
    set(v) { (v || []).forEach(add); },
  };
}

function intW() {
  const input = h('input', { type: 'number', min: '1', step: '1' });
  return {
    el: input,
    get: () => (input.value === '' ? undefined : Number(input.value)),
    set: (v) => { input.value = v ?? ''; },
  };
}

function dateW() {
  const input = h('input', { type: 'date', min: '2000-01-01', max: '2100-12-31' });
  return {
    el: input,
    get: () => input.value || undefined,
    set: (v) => { input.value = v || ''; },
  };
}

function boolW() {
  const box = h('input', { type: 'checkbox' });
  return { el: box, get: () => (box.checked ? true : undefined), set: (v) => { box.checked = !!v; } };
}

function selectW(values) {
  const sel = h('select', {}, h('option', { value: '' }, '—'), ...values.map((v) => h('option', { value: v }, v)));
  return { el: sel, get: () => sel.value || undefined, set: (v) => { sel.value = v || ''; } };
}

function refW(type) {
  const kinds = type.ref || type.refs;
  const many = !!type.refs;
  const input = h('input', { type: 'text', placeholder: many ? 'id-one, id-two' : 'id' });
  return {
    el: input,
    hint: `${many ? 'IDs' : 'ID'} of ${kinds.join(' / ')} items (comma-separated, e.g. kheri_vav, sun_temple_modhera).`,
    get() {
      const raw = input.value.trim();
      if (!raw) return undefined;
      if (raw.startsWith('[') || raw.startsWith('{')) {
        try {
          return JSON.parse(raw);
        } catch (_) {}
      }
      const ids = raw.split(',').map((s) => s.trim()).filter(Boolean);
      if (!ids.length) return undefined;
      return many ? ids.map((id) => ({ id, kind: kinds[0] || 'place' })) : ids[0];
    },
    set(v) {
      if (!v) { input.value = ''; return; }
      if (Array.isArray(v)) {
        input.value = v.map((r) => (typeof r === 'string' ? r : (r.id || JSON.stringify(r)))).join(', ');
      } else if (typeof v === 'object') {
        input.value = v.id || JSON.stringify(v);
      } else {
        input.value = String(v);
      }
    },
  };
}

function make(name, type, ctx) {
  if (typeof type === 'string') {
    if (type === 'text') return textW(name);
    if (type === 'texts') return linesW(true);
    if (type === 'strs') return linesW(false);
    if (type === 'url') return urlW(name, ctx);
    if (type === 'int') return intW();
    if (type === 'bool') return boolW();
    if (type === 'date') return dateW();
    if (type === 'images') return imagesW(ctx);
  }
  if (type.oneOf) return selectW(type.oneOf);
  return refW(type);
}

/** ctx.upload(kind, itemId, onProgress) is supplied by the page. */
export function buildEditor(col, data, id, ctx) {
  const schema = SCHEMAS[col];
  const idEl = col === 'regions'
    ? h('select', {}, ...REGIONS.map((r) => h('option', { value: r }, r)))
    : h('input', { type: 'text', placeholder: 'lowercase-letters-digits-hyphens' });
  if (id) {
    idEl.value = id;
    idEl.disabled = true;
  }
  const widgetCtx = { upload: (kind, progress) => ctx.upload(kind, idEl.value || 'item', progress) };

  const el = h('div', { class: 'form' },
    h('div', { class: 'field' },
      h('label', {}, 'ID *'),
      h('div', { class: 'hint' }, 'Becomes the page address. Lowercase letters, digits and hyphens. Cannot be changed later.'),
      idEl));
  const fields = [];
  for (const [name, type] of Object.entries(schema.fields)) {
    if (name === 'thumbUrl') continue; // made automatically from the main image
    const w = make(name, type, widgetCtx);
    if (data && data[name] !== undefined) w.set(data[name]);
    fields.push([name, w]);
    const required = (schema.required || []).includes(name);
    el.append(h('div', { class: 'field' },
      h('label', {}, label(name) + (required ? ' *' : '')),
      (HINTS[name] || w.hint) && h('div', { class: 'hint' }, HINTS[name] || w.hint),
      w.el));
  }

  return {
    el,
    read() {
      const raw = { id: idEl.value.trim() };
      const errors = [];
      for (const [name, w] of fields) {
        try {
          const v = w.get();
          if (v !== undefined) raw[name] = v;
        } catch (e) {
          errors.push(`${label(name)}: ${e.message}`);
        }
      }
      return { raw, errors };
    },
  };
}