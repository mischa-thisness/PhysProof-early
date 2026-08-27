// Proof Atlas — detail callouts A–H and the detail-plate strip.
//
// A drawing points at the parts that carry the design: a circled letter on the
// object, a leader line, and a detail plate that says what it is. Here the
// letters land on the landmark declarations — milestone capstones and the
// endpoints of the curated pathways — and the plate strip along the bottom
// carries each one's plain name, its honesty in a sentence, and the statement
// itself, clipped to two lines. Click a plate to fly there and select it.
//
// The data is OPTIONAL. `manifest.callouts` is written by the pipeline as
// [{letter, name, module, statement, status}]; without it this module renders
// nothing at all and the strip stays hidden. Names, not indices, are the join
// key: an index is meaningless across a rebuild, a declaration's full name is
// not — so every callout is resolved through atlas.byName at boot and any that
// no longer exists is dropped rather than pointed at the wrong statement.
import { STATUS_PLAIN } from '../palette.js';
import { humanise, shortDeclName } from '../labels.js';

const LETTERS = 'ABCDEFGHI';   // nine since s888: the validation continent gets a plate

// Resolve manifest.callouts against the live atlas. Returns [] when the field
// is missing, malformed, or resolves to nothing.
export function resolveCallouts(atlas) {
  const raw = atlas.manifest && atlas.manifest.callouts;
  if (!Array.isArray(raw) || !raw.length) return [];
  const out = [];
  const seen = new Set();
  for (const c of raw) {
    if (!c || typeof c.name !== 'string') continue;
    const idx = atlas.byName.get(c.name);
    if (idx === undefined || seen.has(idx)) continue;
    seen.add(idx);
    const letter = (typeof c.letter === 'string' && /^[A-I]$/.test(c.letter)) ? c.letter : LETTERS[out.length];
    if (!letter) continue;
    out.push({
      letter,
      idx,
      name: c.name,
      plain: humanise(shortDeclName(c.name)),
      module: typeof c.module === 'string' ? c.module : '',
      statement: typeof c.statement === 'string' ? c.statement : '',
      status: typeof c.status === 'string' ? c.status : '',
    });
    if (out.length >= LETTERS.length) break;
  }
  out.sort((a, b) => (a.letter < b.letter ? -1 : a.letter > b.letter ? 1 : 0));
  return out;
}

export function createCallouts(el, atlas, opts) {
  opts = opts || {};
  const app = opts.app || {};
  let items = resolveCallouts(atlas);
  let names = opts.names || 'plain';

  function statusSentence(c) {
    if (!c.status) return '';
    return STATUS_PLAIN[c.status] || String(c.status).toLowerCase().replace(/_/g, ' ');
  }

  function render() {
    if (!el) return;
    if (!items.length) { el.hidden = true; el.innerHTML = ''; return; }
    el.hidden = false;
    el.innerHTML = '';
    for (const c of items) {
      const b = document.createElement('button');
      b.type = 'button'; b.className = 'a-plate';
      b.title = c.name + (c.module ? '  ·  ' + c.module : '');
      const h = document.createElement('span'); h.className = 'a-plate-h';
      h.textContent = 'Detail ' + c.letter + ' — ' + (names === 'lean' ? shortDeclName(c.name) : c.plain);
      const s = document.createElement('span'); s.className = 'a-plate-s';
      s.textContent = statusSentence(c);
      const body = document.createElement('span'); body.className = 'a-plate-b';
      body.textContent = c.statement || c.name;
      b.append(h, s, body);
      b.addEventListener('click', () => { if (app.focusNode) app.focusNode(c.idx); });
      el.appendChild(b);
    }
  }
  render();

  return {
    render,
    items: () => items,
    count: () => items.length,
    setNames(m) { names = m; render(); },
    // A rebuilt atlas hands over a fresh resolution; nothing here is cached
    // across a data change.
    refresh() { items = resolveCallouts(atlas); render(); },
  };
}
