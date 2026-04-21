// Side-panel UI
// ---------------------------------------------------------------
// DOM-based explanatory panel that floats over the scene. Shows
// the curated undergrad-level explanation for whatever the pointer
// is currently over, or — once "pinned" via click — stays on until
// dismissed.
//
// Intentional separation: the scene is WebGL + Canvas2D; the
// explanations are regular HTML + CSS. Much nicer for typography
// and accessibility than rendering text inside WebGL.

import { getExplanation } from './explanations.mjs';

export class SidePanel {
  constructor(root) {
    this.root = root;
    this.pinned = null;
    this.hover = null;
    this._render();
  }

  setHover(hit) {
    // ignore while pinned
    if (this.pinned) return;
    this.hover = hit;
    this._render();
  }

  pin(hit) {
    if (!hit) return;
    this.pinned = hit;
    this.hover = hit;
    this._render();
  }

  unpin() {
    this.pinned = null;
    this._render();
  }

  _render() {
    const hit = this.pinned ?? this.hover;
    if (!hit) {
      this.root.classList.remove('open');
      this.root.innerHTML = this._idlePanel();
      return;
    }
    this.root.classList.add('open');
    const exp = getExplanation(hit.id);
    this.root.innerHTML = this._contentPanel(hit, exp);

    const closeBtn = this.root.querySelector('.pin-close');
    if (closeBtn) closeBtn.addEventListener('click', () => this.unpin());
  }

  _idlePanel() {
    return `
      <div class="idle">
        <div class="kicker">SESSION HORIZON</div>
        <h1>#247 · Honest-count audit</h1>
        <div class="meta">
          <span>2026-04-20</span>
          <span>·</span>
          <span>01 agent</span>
          <span>·</span>
          <span>0 proved</span>
          <span>·</span>
          <span>16 open</span>
        </div>
        <p class="prose">
          Hover any element — <em>the horizon</em>, a theorem node in the
          graph, an organelle in the lower right, or a thread at the edge —
          for a paragraph of undergrad context on what it means and why it
          matters.
        </p>
        <p class="prose">
          Click to <em>pin</em> the panel open; close with the ✕ to continue
          exploring. Drag the scene to orbit the proof graph; let the camera
          drift on its own if you'd rather watch.
        </p>
        <div class="tips">
          <span class="tip-chip">Drag: orbit</span>
          <span class="tip-chip">Hover: explain</span>
          <span class="tip-chip">Click: pin</span>
        </div>
        <div class="bylines">
          <div>art direction &amp; code: Claude 4.7</div>
          <div>grounded in <code>Claude.Nature.md</code></div>
          <div>undergraduate explanations curated per-element</div>
        </div>
      </div>
    `;
  }

  _contentPanel(hit, exp) {
    const sub = exp.subtitle ? `<div class="subtitle">${exp.subtitle}</div>` : '';
    const refs = (exp.refs ?? []).map(([txt, url]) => {
      if (url) return `<li><a href="${url}" target="_blank" rel="noopener">${txt}</a></li>`;
      return `<li>${txt}</li>`;
    }).join('');

    let metaBar = '';
    if (hit.kind === 'node' && hit.nodeData) {
      const nd = hit.nodeData;
      const diffClass = nd.difficulty === 'millennium' ? 'mill' : '';
      metaBar = `
        <div class="nodebar">
          <span class="nb-chip domain-${nd.domain}">${nd.domain.toUpperCase()}</span>
          <span class="nb-chip ${diffClass}">${nd.difficulty}</span>
          <span class="nb-chip">${nd.status}</span>
          <span class="nb-chip">${nd.proof_kind}</span>
        </div>
        <div class="filepath"><code>${nd.file}</code></div>
        ${nd.touched_reason ? `<div class="touched">touched this session — ${nd.touched_reason}</div>` : ''}
      `;
    }

    const pinChip = this.pinned
      ? `<button class="pin-close" title="unpin">✕</button>`
      : `<div class="pin-hint">click anywhere to pin</div>`;

    return `
      <div class="content">
        ${pinChip}
        <div class="kicker">${this._kickerFor(hit)}</div>
        <h1>${exp.title}</h1>
        ${sub}
        ${metaBar}
        <div class="prose">${exp.body}</div>
        ${refs ? `<ul class="refs">${refs}</ul>` : ''}
      </div>
    `;
  }

  _kickerFor(hit) {
    if (hit.kind === 'node')    return 'OPEN THEOREM';
    if (hit.kind === 'concept') {
      if (hit.id.startsWith('cognitive_mode_')) return 'COGNITIVE MODE';
      if (hit.id === 'bekenstein_bound' || hit.id === 'hawking_radiation') return 'BACKGROUND PHYSICS';
      if (hit.id.startsWith('detector_')) return 'NEW THIS SESSION';
      return 'CONCEPT';
    }
    if (hit.kind === 'thread')  return 'ADJACENT SESSION';
    return '';
  }
}
