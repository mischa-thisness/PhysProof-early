// A lazy, URL-addressable reading guide. Routes are authored catalogue links,
// not dependency edges, and missing declarations stay visible as missing.
const el = (tag, text, cls) => { const n = document.createElement(tag); if (text !== undefined) n.textContent = text; if (cls) n.className = cls; return n; };
export function createValidationPanel(panel, opts) {
  let data = null, pending = null, row = null, openID = null, generation = 0;
  const app = opts.app || {}, button = opts.button;
  const sourceURL = s => '/?file=' + encodeURIComponent(s.file) + '#L' + s.line;
  function clearMap() { if (app.draw) app.draw([], -1, false); }
  function close() { openID = null; generation++; panel.hidden = true; opts.host.classList.remove('has-validation'); if (button) button.setAttribute('aria-pressed', 'false'); clearMap(); }
  function redraw(fly = true, active = -1) {
    if (!row || panel.hidden) return;
    const result = app.draw ? app.draw(row.trail, active, fly) : null;
    const status = panel.querySelector('[data-validation-status]');
    if (status) status.textContent = result ? result.found + ' / ' + row.trail.length + ' steps located in this Atlas. Dashed lines are a reading guide, not logical implications.' : 'Map unavailable or still loading. The source links and full dashboard remain usable.';
  }
  function render(id) {
    row = data.rows.find(r => r.id === id) || (id === 'all' ? data.rows.find(r => r.review_status === 'reviewed_bound') || data.rows[0] : null);
    panel.replaceChildren();
    const header = el('div', undefined, 'a-v-head');
    const heading = el('div'); heading.append(el('div', 'ONE PROOF / EXPERIMENT TRAILS', 'a-v-eyebrow'), el('h2', 'Unified Validation'));
    const x = el('button', '×', 'a-btn'); x.type = 'button'; x.setAttribute('aria-label', 'Close validation trails'); x.addEventListener('click', () => { opts.change(null); button?.focus(); }); header.append(heading, x); panel.append(header);
    const scroll = el('div', undefined, 'a-v-scroll'); panel.append(scroll);
    scroll.append(el('p', data.counts.registered + ' / ' + data.counts.rows + ' rows have a registered comparison. ' + data.counts.reviewed + ' have reviewed bound trails.', 'a-v-scope'));
    const label = el('label', 'Choose an experiment', 'a-v-label'); label.htmlFor = 'atlas-validation-select';
    const select = el('select'); select.id = 'atlas-validation-select';
    const sorted = [...data.rows].sort((a, b) => Number(b.review_status === 'reviewed_bound') - Number(a.review_status === 'reviewed_bound') || (a.display_name || a.name).localeCompare(b.display_name || b.name));
    for (const r of sorted) { const o = el('option', (r.review_status === 'reviewed_bound' ? '◈ ' : '') + (r.display_name || r.name)); o.value = r.id; select.append(o); }
    select.value = row?.id || ''; select.addEventListener('change', () => opts.change(select.value)); scroll.append(label, select);
    const full = el('a', 'Open the specialty dashboard ↗', 'a-v-dashboard'); full.href = '/validation' + (row ? '?experiment=' + encodeURIComponent(row.id) : '');
    if (!row) { scroll.append(el('p', 'That benchmark row is not present in this catalogue. Choose an experiment above.'), full); clearMap(); return; }
    scroll.append(el('h3', row.display_name || row.name), el('span', row.review_status === 'reviewed_bound' ? 'BOUND TRAIL REVIEWED' : row.review_status === 'stale_review' ? 'REVIEW NEEDS REFRESH' : 'DERIVATION TRAIL UNREVIEWED', 'a-v-grade'));
    scroll.append(el('p', row.review ? row.review.claim : 'A registered comparison does not by itself derive the prediction. This row needs an authored review.', 'a-v-scope'));
    const list = el('ol', undefined, 'a-v-steps');
    row.trail.forEach((step, i) => {
      const li = el('li'); li.dataset.role = step.role;
      const b = el('button', step.label); b.type = 'button'; b.title = step.name;
      b.addEventListener('click', () => {
        const ok = app.focus ? app.focus(step) : false;
        redraw(false, i);
        if (!ok) { const s = panel.querySelector('[data-validation-status]'); if (s) s.textContent = 'This declaration is not located in the current Atlas. Open its source below.'; }
      });
      const src = el('a', step.name); src.href = sourceURL(step);
      li.append(b, src); list.append(li);
    });
    scroll.append(list);
    const status = el('p', '', 'a-v-status'); status.dataset.validationStatus = ''; status.setAttribute('role', 'status'); scroll.append(status);
    scroll.append(el('p', row.review ? row.review.inputs_note : 'Measured values and uncertainties remain external inputs. Formal consistency is a statement about the encoded record.', 'a-v-limit'));
    if (row.review) { const d = el('details'); d.append(el('summary', 'Review scope'), el('p', row.review.limits)); scroll.append(d); }
    scroll.append(full, el('p', 'Universal physical derivation remains open.', 'a-v-scope')); redraw();
  }
  async function open(id) {
    if (!id) { close(); return; }
    openID = id; const token = ++generation;
    panel.hidden = false; opts.host.classList.add('has-validation'); button?.setAttribute('aria-pressed', 'true');
    if (data) { render(id); return; }
    panel.replaceChildren(el('p', 'Loading experiment trails…', 'a-v-scroll'));
    try {
      if (!pending) pending = fetch('/api/unified-validation').then(async r => {
        if (!r.ok) throw new Error('Catalogue request failed');
        const d = await r.json(); if (d.schema_version !== 1 || !Array.isArray(d.rows)) throw new Error('Catalogue format unavailable'); return d;
      }).catch(e => { pending = null; throw e; });
      data = await pending; if (token === generation && openID) render(openID);
    } catch (e) {
      if (token !== generation) return;
      const box = el('div', undefined, 'a-v-scroll'); box.append(el('h2', 'Trails unavailable'), el('p', 'The catalogue could not be loaded. The map remains usable.'));
      const retry = el('button', 'Retry', 'a-btn'); retry.addEventListener('click', () => open(openID));
      const x = el('button', 'Close', 'a-btn'); x.addEventListener('click', () => opts.change(null));
      const link = el('a', 'Open Unified Validation'); link.href = '/validation'; box.append(retry, x, link); panel.replaceChildren(box);
    }
  }
  panel.addEventListener('keydown', ev => { if (ev.key === 'Escape') { ev.stopPropagation(); opts.change(null); button?.focus(); } });
  button?.addEventListener('click', () => opts.change(openID ? null : 'all'));
  return { open, close, redraw, current: () => ({ id: openID, row: row?.id || null, steps: row?.trail.length || 0 }) };
}

export const VALIDATION_CSS = String.raw`
#atlas-validation{position:absolute;right:16px;top:68px;bottom:64px;width:350px;z-index:19;display:flex;flex-direction:column;min-height:0;border:1px solid var(--a-mg-line);border-radius:8px;background:var(--a-mg-bg);color:var(--a-mg-fg);box-shadow:0 15px 50px #0005;backdrop-filter:blur(14px);font-family:'Source Sans 3',sans-serif;font-size:14px;line-height:1.45}
.a-v-head{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:18px 20px;border-bottom:1px solid var(--a-mg-line)}.a-v-head h2{font:400 28px 'Crimson Pro',Georgia,serif;margin:4px 0 0;color:var(--a-mg-strong)}.a-v-eyebrow{font:10px 'JetBrains Mono',monospace;letter-spacing:.09em;color:var(--a-mg-dim)}.a-v-scroll{overflow:auto;min-height:0;padding:18px 20px;overscroll-behavior:contain}.a-v-scroll h3{font-size:18px;font-weight:500;color:var(--a-mg-strong);margin:20px 0 10px}.a-v-scope{font-size:13px;color:var(--a-mg-dim);margin:0 0 16px}.a-v-label{display:block;font-size:12px;margin-bottom:7px}.a-v-scroll select{max-width:100%;width:100%;min-height:42px;background:var(--a-mg-bg);color:var(--a-mg-strong);border:1px solid var(--a-mg-line);border-radius:4px;padding:7px;font:13px 'Source Sans 3',sans-serif}.a-v-scroll option{background:var(--bg1);color:var(--text)}.a-v-grade{display:inline-block;font:10px 'JetBrains Mono',monospace;letter-spacing:.05em;padding:5px 7px;border:1px solid var(--a-mg-line);color:var(--a-mg-strong);margin-bottom:12px}.a-v-steps{padding:0;list-style:none;counter-reset:validation-step;margin:14px 0}.a-v-steps li{counter-increment:validation-step;position:relative;padding:0 0 20px 33px;border-left:1px dashed #66c7b7;margin-left:11px}.a-v-steps li:last-child{border-color:transparent}.a-v-steps li:before{content:counter(validation-step);position:absolute;left:-12px;top:0;background:#113932;color:#a4f1dd;border:1px solid #74dcc6;border-radius:50%;width:23px;height:23px;text-align:center;font:11px/21px 'JetBrains Mono',monospace}.a-v-steps li[data-role=observation]:before{border-color:#efc47b;background:#3b3020;color:#f9d794}.a-v-steps li[data-role=assembly]:before{border-color:#b6a4eb;background:#332d43;color:#d3c6fc}.a-v-steps button{display:block;padding:0;border:0;color:var(--a-mg-strong);background:none;cursor:pointer;text-align:left;font:500 14px 'Source Sans 3',sans-serif;min-height:25px}.a-v-steps a{display:block;font:11px/1.6 'JetBrains Mono',monospace;color:var(--a-mg-dim);overflow-wrap:anywhere;margin-top:4px}.a-v-status,.a-v-limit{font-size:12px;color:var(--a-mg-dim);padding-left:10px;border-left:2px solid #efc47b}.a-v-dashboard{display:block;margin:18px 0;padding:10px;border:1px solid var(--a-mg-line);text-align:center;border-radius:4px;color:var(--a-mg-strong);text-decoration:none}.a-v-scroll details{font-size:12px;color:var(--a-mg-dim);margin:12px 0}.a-v-scroll summary{cursor:pointer;min-height:30px}.has-validation #atlas-inspect,.has-validation #atlas-explorer,.has-validation #atlas-tour{display:none!important}
@media(max-width:1023px){#atlas-validation{right:10px;width:320px;top:64px}.a-v-eyebrow,.a-v-grade{font-size:11px}}
@media(max-width:599px){#atlas-validation{left:0;right:0;top:auto;bottom:0;width:100%;height:57%;border-radius:12px 12px 0 0}.a-v-head{padding:12px 17px}.a-v-scroll{padding:14px 17px}.a-v-steps button{min-height:38px}.a-v-steps a{font-size:12px}.a-v-head button{min-height:44px;min-width:44px}}
@media(max-height:500px) and (orientation:landscape){#atlas-validation{top:6px;bottom:8px;width:300px}.a-v-head{padding:10px 16px}.a-v-scroll{padding:12px 16px}}
`;
