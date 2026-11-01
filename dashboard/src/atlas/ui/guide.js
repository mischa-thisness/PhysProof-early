// Proof Atlas — the band-aware "What am I looking at?" card. The copy is
// authored (PLG voice: analogy + where it breaks) and count-free; the names
// toggle swaps a few jargon words for plain ones across the UI.
export const GUIDE_COPY = {
  0: {
    text: 'You are looking at a sun. The bright core is mathematics the project takes as given (Mathlib and Lean’s core). Every dot outside is a PhysProof statement; the farther out, the more steps of reasoning stand between it and the core. Coloured continents group related physics.',
    breaks: 'Where this breaks: distance counts steps, not difficulty; a far dot is not automatically ‘deeper’.',
  },
  1: {
    text: 'Each cluster is one Lean file, a chapter. Faint threads are proofs leaning on other proofs; they run inward, toward the bedrock. Warm-white dots are proved from the bedrock alone; amber and red dots rest on assumptions the project chose.',
    breaks: 'Where this breaks: threads show what a proof mentions, not every fact the checker used.',
  },
  2: {
    text: 'Now you see single statements. Discs are theorems, squares are definitions, stars are axioms, hollow rings are gaps left open on purpose, embers are gaps still being worked. Click one to trace exactly what it rests on.',
    breaks: 'Where this breaks: size means how much leans on it, not importance to physics.',
  },
};
export const TIMELAPSE_CAPTION = 'Session {t} · files appear at their first commit; statements share their file’s birth.';
// One line per lens, shown under the band paragraph so the card always says
// what the current colouring is answering. The frontier line is the one this
// atlas exists to motivate: it names the work that is genuinely next.
export const LENS_COPY = {
  purity: 'Colour is honesty: warm white-gold is proved from the bedrock alone; amber and red rest on assumptions the project chose. Shapes carry the special cases — a hollow ring is a gap left open on purpose, a four-pointed star is an axiom; the inspect panel shows each node\u2019s own mark.',
  kind: 'Colour is what kind of declaration it is — a theorem, a definition, an instance, an axiom.',
  region: 'Colour is the continent: which part of physics the statement belongs to.',
  age: 'Colour is age: the session the file it lives in was first committed.',
  frontier: 'Cyan marks review candidates whose recorded direct internal dependencies have kernel-pure axiom closures. The reference graph may omit logical prerequisites; this does not establish that a statement is correct or feasible to prove.',
  // the empirical lens (s888): PLG voice — the analogy, then where it breaks
  empirical: 'Colour is accuracy: think of each statement as an arrow shot at a cited measurement. One sea-green, bright where the target was small and the arrow could have missed (the test could have failed), dim where the target was a barn door (decades of room), grey-green where the statement could not have missed by construction. Purple marks a claim proved OUTSIDE a band, red the project’s own prediction proved outside its band, grey a planted error the check caught. Cyan reticles are the data records themselves. Where this breaks: a dim dot passed with room to spare — read the decades, not the tick — and colour never says a datum is right, only how tightly a statement was tested against it.',
};

// plain-word swaps used by the names toggle (plain | lean)
export const PLAIN_WORDS = {
  theorem: 'statement', lemma: 'statement', def: 'definition', abbrev: 'shorthand', structure: 'structure', class: 'class',
  instance: 'instance', axiom: 'assumption', inductive: 'type', opaque: 'opaque constant', other: 'other', star: 'bedrock constant', plate: 'bedrock library',
  sorry: 'gap', 'kernel-pure': 'proved from the bedrock alone', 'fan-in': 'how much leans on it', depth: 'steps above the bedrock', module: 'file', continent: 'continent',
};
export function word(term, mode) { return mode === 'lean' ? term : (PLAIN_WORDS[term] || term); }

export function createGuide(el, opts) {
  opts = opts || {};
  let band = -1, names = opts.names || 'plain', hidden = false, lens = opts.lens || 'purity';
  function render(b) {
    if (b !== undefined) band = b;
    const c = GUIDE_COPY[Math.max(0, Math.min(2, band))] || GUIDE_COPY[0];
    el.innerHTML = '';
    const head = document.createElement('div'); head.className = 'a-panel-head';
    const h = document.createElement('h3'); h.textContent = 'What am I looking at?';
    const x = document.createElement('button'); x.className = 'a-x'; x.type = 'button'; x.setAttribute('aria-label', 'Close guide'); x.innerHTML = '&times;';
    x.addEventListener('click', () => { if (opts.onClose) opts.onClose(); });
    head.append(h, x);
    const body = document.createElement('div'); body.className = 'a-panel-body';
    const p = document.createElement('p'); p.style.margin = '0'; p.textContent = c.text;
    const br = document.createElement('p'); br.className = 'a-break'; br.style.margin = '6px 0 0'; br.textContent = c.breaks;
    const ln = document.createElement('p'); ln.style.margin = '6px 0 0'; ln.textContent = LENS_COPY[lens] || LENS_COPY.purity;
    if (lens === 'frontier') ln.style.color = 'var(--cyan)';
    const tools = document.createElement('div'); tools.className = 'a-guide-tools';
    const mk = (label, title, fn) => { const bt = document.createElement('button'); bt.className = 'a-btn a-small'; bt.type = 'button'; bt.textContent = label; bt.title = title; bt.addEventListener('click', fn); return bt; };
    tools.appendChild(mk('Fit', 'Fit the whole atlas (0)', () => opts.onFit && opts.onFit()));
    tools.appendChild(mk('Tallest tower', 'Fly to the statement with the most steps above the bedrock', () => opts.onTower && opts.onTower()));
    tools.appendChild(mk('Brightest bedrock', 'Fly to the most-cited Mathlib constant', () => opts.onBedrock && opts.onBedrock()));
    tools.appendChild(mk(names === 'lean' ? 'Names: Lean' : 'Names: plain', 'Toggle plain words and Lean names (N)', () => opts.onNames && opts.onNames()));
    const zoom = document.createElement('p'); zoom.className = 'a-break'; zoom.style.margin = '8px 0 0';
    zoom.innerHTML = 'Scroll or pinch to zoom, drag to pan, click a dot to inspect. Press <kbd>?</kbd> for every shortcut, or read the <a href="/glossary#proof-atlas" target="_blank" rel="noopener">glossary entry</a>.';
    body.append(p, br, ln, tools, zoom);
    el.append(head, body);
  }
  render(0);
  return {
    setBand(b) { if (b !== band) render(b); },
    setLens(l) { if (l !== lens) { lens = l; render(); } },
    setNames(m) { names = m; render(); },
    show() { hidden = false; el.hidden = false; },
    hide() { hidden = true; el.hidden = true; },
    toggle() { hidden ? this.show() : this.hide(); return !hidden; },
    get hidden() { return hidden; },
  };
}
