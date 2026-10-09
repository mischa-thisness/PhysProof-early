// Both this observatory and the Atlas read /api/unified-validation. Render data
// as text, never HTML; source names, references and comments are untrusted prose.
const $ = id => document.getElementById(id);
const node = (tag, text, cls) => { const n = document.createElement(tag); if (text !== undefined) n.textContent = text; if (cls) n.className = cls; return n; };
const pretty = s => (s || 'other').replaceAll('_', ' ').replace(/\b\w/g, c => c.toUpperCase());
const sourceURL = a => '/?file=' + encodeURIComponent(a.file) + '#L' + a.line;
const svgNode = (tag, attrs, text) => { const n = document.createElementNS('http://www.w3.org/2000/svg', tag); for (const [k, v] of Object.entries(attrs || {})) n.setAttribute(k, v); if (text !== undefined) n.textContent = text; return n; };
const colors = { registered: '#74dcc6', unregistered: '#efc47b', refutation: '#b6a4eb', unreviewed: '#718591' };
let data, selected, mode = 'registration', points = new Map(), visible = new Set();
const shortNumber = v => typeof v === 'number' ? (v !== 0 && (Math.abs(v) < .0001 || Math.abs(v) > 1e7) ? v.toExponential(4) : String(v)) : String(v ?? '—');

function color(row) { return mode === 'review' ? (row.review_status === 'reviewed_bound' ? colors.registered : colors.unreviewed) : row.registered ? colors.registered : row.claims.length ? colors.refutation : colors.unregistered; }
function sourceLink(anchor, label) { const a = node('a', label || anchor.name); a.href = sourceURL(anchor); return a; }

function drawMap() {
  const svg = $('uv-map');
  const backdrop = svgNode('g', { 'aria-hidden': 'true' });
  for (let x = 20; x < 860; x += 28) for (let y = 10; y < 550; y += 28) backdrop.append(svgNode('circle', { cx: x, cy: y, r: .65, fill: '#a0b2bf', opacity: .12 }));
  for (const r of [88, 156, 240]) backdrop.append(svgNode('ellipse', { cx: 430, cy: 280, rx: r * 1.36, ry: r, fill: 'none', stroke: '#7ea4b4', 'stroke-opacity': .11, 'stroke-dasharray': r === 156 ? '3 9' : 'none' }));
  svg.append(backdrop);
  const domains = Object.keys(data.counts.domains).sort();
  const spokes = svgNode('g', { 'aria-hidden': 'true' }); svg.append(spokes);
  const root = svgNode('g', { 'aria-hidden': 'true' });
  root.append(svgNode('circle', { cx: 430, cy: 280, r: 67, fill: '#12242e', stroke: '#74dcc6', 'stroke-opacity': .6 }), svgNode('circle', { cx: 430, cy: 280, r: 75, fill: 'none', stroke: '#74dcc6', 'stroke-opacity': .17 }), svgNode('text', { x: 430, y: 282, 'text-anchor': 'middle', class: 'uv-core' }, '1'), svgNode('text', { x: 430, y: 307, 'text-anchor': 'middle', class: 'uv-root-label' }, 'SCOPED THEOREM'));
  const selectedPath = svgNode('path', { id: 'uv-selected-path', fill: 'none', stroke: '#74dcc6', 'stroke-width': 1.5, opacity: .7, 'stroke-dasharray': '4 5', 'aria-hidden': 'true' }); svg.append(selectedPath, root);
  domains.forEach((domain, index) => {
    const angle = -Math.PI / 2 + index * 2 * Math.PI / domains.length;
    const cx = 430 + Math.cos(angle) * 290, cy = 280 + Math.sin(angle) * 177;
    const rows = data.rows.filter(r => r.domain === domain);
    spokes.append(svgNode('path', { d: `M430,280 Q${430 + Math.cos(angle + .2) * 130},${280 + Math.sin(angle + .2) * 105} ${cx},${cy}`, fill: 'none', stroke: '#6b8d9b', 'stroke-opacity': .22 }));
    rows.forEach((row, j) => {
      const theta = j * 2.399963, radius = 5.2 * Math.sqrt(j);
      const x = cx + Math.cos(theta) * radius, y = cy + Math.sin(theta) * radius;
      const dot = svgNode('circle', { cx: x, cy: y, r: 3.6, fill: color(row), class: 'uv-dot', 'data-id': row.id });
      dot.append(svgNode('title', {}, row.display_name || row.name));
      dot.addEventListener('click', () => { if (visible.has(row.id)) choose(row.id); });
      svg.append(dot); points.set(row.id, { dot, x, y, cx, cy });
    });
    const labelY = cy + (Math.sin(angle) > .1 ? 1 : -1) * (5.2 * Math.sqrt(rows.length) + 24);
    const label = svgNode('text', { x: cx, y: labelY, 'text-anchor': 'middle' });
    const words = pretty(domain).split(' ');
    const lines = words.join(' ').length > 22 ? [words.slice(0, Math.ceil(words.length / 2)).join(' '), words.slice(Math.ceil(words.length / 2)).join(' ')] : [words.join(' ')];
    lines.forEach((line, k) => label.append(svgNode('tspan', { x: cx, dy: k ? 17 : 0 }, line)));
    svg.append(label);
  });
}

function recolor() {
  for (const row of data.rows) {
    const p = points.get(row.id); p.dot.setAttribute('fill', color(row)); p.dot.setAttribute('opacity', visible.has(row.id) ? 1 : .12);
    p.dot.setAttribute('r', row.id === selected ? 6 : 3.6); p.dot.setAttribute('stroke', row.id === selected ? '#fff' : 'none');
  }
  const entries = mode === 'review' ? [['Reviewed bound trail', ''], ['Needs review / stale', 'unreviewed']] : [['Registered comparison', ''], ['Refutation only', 'out'], ['Unregistered', 'open']];
  $('uv-legend').replaceChildren(...entries.map(([label, cls]) => { const span = node('span'); span.append(node('i', '', 'uv-key ' + cls), document.createTextNode(label)); return span; }));
}

function choose(id, updateURL = true) {
  const row = data.rows.find(r => r.id === id); if (!row) return;
  selected = id;
  if (updateURL) { const url = new URL(location.href); url.searchParams.set('experiment', id); history.replaceState(null, '', url); }
  const el = $('uv-detail'); el.replaceChildren();
  const reviewed = row.review_status === 'reviewed_bound';
  el.append(node('div', pretty(row.domain) + ' / ' + (row.year || 'undated'), 'uv-label'), node('h2', row.display_name || row.name));
  el.append(node('span', reviewed ? 'Reviewed bound trail' : row.review_status === 'stale_review' ? 'Review needs refresh' : 'Derivation trail unreviewed', 'uv-badge' + (reviewed ? '' : ' pending')));
  el.append(node('div', shortNumber(row.value) + ' ± ' + shortNumber(row.uncertainty), 'uv-reading'), node('div', row.unit || 'Unit not recorded', 'uv-dim'));
  el.append(node('p', 'Declared band: ' + (row.theory_bound || 'See the Lean statement'), 'uv-dim'));
  if (row.review) el.append(node('p', row.review.claim, 'uv-dim'));
  else el.append(node('p', 'The formal comparison and the derivation of its physical prediction are separate checks. This row has no current authored derivation review.', 'uv-dim'));
  const ol = node('ol', undefined, 'uv-trail');
  for (const step of row.trail) { const li = node('li'); li.dataset.role = step.role; li.append(node('b', step.label), sourceLink(step)); ol.append(li); }
  el.append(ol, node('p', 'The trail is a reading guide. Its links do not assert that one step logically implies the next.', 'uv-dim'));
  const note = row.review ? row.review.inputs_note : 'Values and uncertainties are encoded inputs. A source reference or metadata pass flag alone does not certify the experiment or derive its prediction.';
  el.append(node('p', note, 'uv-note'));
  if (row.review) {
    const limits = node('details'); limits.append(node('summary', 'Scope and review limits'), node('p', row.review.limits), node('p', 'Source review: ' + row.review.author + ' · ' + row.review.date)); el.append(limits);
  }
  const claims = node('details'); claims.append(node('summary', row.claims.length + ' registered claims · ' + row.source_leads.length + ' source leads'));
  const ul = node('ul');
  for (const claim of row.claims) { const li = node('li'); li.append(document.createTextNode(pretty(claim.kind) + ': '), sourceLink(claim)); ul.append(li); }
  claims.append(ul);
  if (row.source_leads.length) {
    claims.append(node('p', 'These names occur in the same source file. They are leads for review, not evidence that this row’s prediction has been derived.'));
    const leads = node('ul'); for (const lead of row.source_leads) { const li = node('li'); li.append(sourceLink(lead)); leads.append(li); } claims.append(leads);
  }
  el.append(claims);
  const ref = node('p', row.reference || 'No reference recorded.', 'uv-dim');
  if (row.doi) { const doi = node('a', 'Source ↗'); doi.href = 'https://doi.org/' + String(row.doi).replace(/^https?:\/\/(?:dx\.)?doi\.org\//, ''); doi.target = '_blank'; doi.rel = 'noopener noreferrer'; ref.append(document.createTextNode(' '), doi); } el.append(ref);
  const actions = node('div', undefined, 'uv-actions'); const atlas = node('a', 'Trace in Atlas ↗', 'uv-button primary'); atlas.href = '/atlas?validation=' + encodeURIComponent(row.id); actions.append(atlas, sourceLink(row.measurement, 'Lean source')); el.append(actions);
  $('uv-live').textContent = 'Selected ' + (row.display_name || row.name) + '. ' + (reviewed ? 'Reviewed bound trail.' : 'Derivation review pending.');
  const p = points.get(id);
  $('uv-selected-path').setAttribute('d', `M430,280 Q${p.cx},280 ${p.cx},${p.cy} L${p.x},${p.y}`);
  document.querySelectorAll('#uv-rows tr').forEach(tr => tr.dataset.selected = String(tr.dataset.id === selected)); recolor();
}

function filter() {
  const q = $('uv-search').value.toLowerCase().trim(), domain = $('uv-domain').value, status = $('uv-status').value;
  const rows = data.rows.filter(r => (!domain || r.domain === domain) &&
    (!q || [r.display_name, r.name, r.lean_def, r.reference, r.lab].join(' ').toLowerCase().includes(q)) &&
    (!status || (status === 'registered' ? r.registered : status === 'unregistered' ? !r.registered : status === 'reviewed' ? r.review_status === 'reviewed_bound' : r.review_status !== 'reviewed_bound')));
  visible = new Set(rows.map(r => r.id)); $('uv-showing').textContent = rows.length + ' / ' + data.rows.length + ' benchmark rows';
  const body = $('uv-rows'); body.replaceChildren();
  for (const row of rows) {
    const tr = node('tr'); tr.dataset.id = row.id; tr.dataset.selected = String(row.id === selected);
    const name = node('td'), button = node('button', row.display_name || row.name); button.type = 'button'; button.addEventListener('click', () => choose(row.id));
    name.append(button, node('small', (row.lab || row.source_file) + (row.year ? ' · ' + row.year : '')));
    tr.append(name, node('td', pretty(row.domain), 'uv-domain-col uv-dim'), node('td', row.registered ? 'Included' : row.claims.length ? 'Refutation only' : 'Unregistered', 'uv-col-status'), node('td', row.review_status === 'reviewed_bound' ? 'Bound reviewed' : row.review_status === 'stale_review' ? 'Review stale' : 'Needs review', 'uv-col-status'));
    body.append(tr);
  }
  $('uv-empty').hidden = rows.length !== 0; recolor();
}

async function boot() {
  try {
    const response = await fetch('/api/unified-validation'); if (!response.ok) throw new Error('Catalogue request returned ' + response.status);
    data = await response.json(); if (data.schema_version !== 1 || !Array.isArray(data.rows) || !data.rows.length) throw new Error('Catalogue unavailable or incompatible');
    $('uv-total').textContent = data.counts.rows; $('uv-registered').textContent = data.counts.registered; $('uv-reviewed').textContent = data.counts.reviewed;
    $('uv-theorem').href = sourceURL(data.hub);
    $('uv-scope').textContent = data.counts.predictions + ' prediction claims, ' + data.counts.bands + ' bespoke band claims and ' + data.counts.refutations + ' refutations are assembled with the CHSH corpus and its derived bounds. Counts are claims; a measurement may have several.';
    $('uv-receipt').textContent = data.verification.scope + ' Source ' + data.source_fingerprint.slice(0, 12) + (data.verification.checked_at ? ' · checked ' + data.verification.checked_at.slice(0, 10) : '');
    Object.keys(data.counts.domains).sort().forEach(d => { const option = node('option', pretty(d)); option.value = d; $('uv-domain').append(option); });
    drawMap(); filter();
    const requested = new URLSearchParams(location.search).get('experiment');
    choose(data.rows.some(r => r.id === requested) ? requested : (data.rows.find(r => r.review_status === 'reviewed_bound') || data.rows[0]).id, false);
    if (requested && !data.rows.some(r => r.id === requested)) $('uv-live').textContent = 'Requested experiment not found. Showing the first reviewed trail.';
    $('uv-search').addEventListener('input', filter); $('uv-domain').addEventListener('change', filter); $('uv-status').addEventListener('change', filter);
    document.querySelectorAll('[data-mode]').forEach(b => b.addEventListener('click', () => { mode = b.dataset.mode; document.querySelectorAll('[data-mode]').forEach(c => c.setAttribute('aria-pressed', String(c === b))); recolor(); }));
    window.__unifiedValidation = { counts: data.counts, selected: () => selected };
  } catch (error) {
    $('uv-error').hidden = false; $('uv-error').textContent = 'The validation catalogue could not be loaded. Reload to retry. ' + error.message;
    $('uv-detail').replaceChildren(node('p', 'The Lean theorem and methodology remain available through the links above.'));
  }
}
boot();
