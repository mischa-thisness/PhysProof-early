// Site registry — one server-side source of truth for every standalone page
// the Worker serves: explorers, glossary, papers, essays. (s873, MORE-audit
// Stage 2 P0.)
//
// Why this exists: navigation metadata had drifted across three
// hand-maintained lists (the client PP_* arrays, a hardcoded header pill, the
// Cmd-K palette), and the serving layer had none at all — so papers shipped
// without og: meta, back-links, or sibling navigation, and the newest paper
// fell out of one of the client lists entirely. The satellite chrome
// (lib/satellite-chrome.js), the og-meta emitter, and the /papers gallery all
// read THIS file; the client arrays remain the client's copy (client-app.js
// is template-literal text and cannot import a module).
//
// Fields per page:
//   href       route (canonical, no trailing slash)
//   label      short name (masthead + prev/next links)
//   thesis     one-line claim — og:description + gallery card copy
//   date       human-readable publication/refresh date (papers)
//   section    'explore' | 'paper' | 'pillar' | 'essay'
//   darkOnly   true when the page's own body is hardcoded dark — the chrome
//              pins data-theme=dark so tokens resolve to match, and hides the
//              theme toggle (flipping it would relight only the masthead)
//
//   ownPaperStyle true for an authored reading layout: retain navigation and
//              related reading, without generic content typography/dark styles
//   fixedTheme 'light' for an authored light-only document and matching chrome
// Ordering within a section is the prev/next ordering.

export const SITE_SECTIONS = {
  explore: 'Explore',
  paper: 'Papers',
  pillar: 'Pillar papers',
  essay: 'Essays',
  story: 'Proof Stories',
};

export const SITE_PAGES = [
  { href: '/astra-nature', label: 'GPT-6 Astra · Nature', section: 'essay', thesis: 'A dated companion essay on claims, evidence, and accountable collaboration. Authored by Codex.' },
  {
    href: '/results', label: 'Research results', section: 'explore',
    thesis: 'Ten selected scientific questions, with exact Lean statements, explicit assumptions, and separate evidence and review.',
  },
  {
    href: '/validation', label: 'Unified Validation', section: 'explore', darkOnly: true,
    thesis: 'One scoped theorem, every benchmark row, and explicit trails from mathematical bounds to recorded inputs.',
  },
  {
    href: '/openai-math', label: 'OpenAI math sidequest', section: 'explore',
    thesis: 'A complete family audit, integration queue, scope gaps, and local verification receipts for useful mathematics from OpenAI’s release.',
  },
  // ---- interactive explorers + reference (satellite chrome, P0) ----------
  {
    href: '/labs', label: 'Interactive Labs', section: 'explore',
    thesis: 'Four client-side analytical and numerical sandboxes anchored to verified Lean 4 declarations: Wilson plaquette bounds, Pauli–Jordan causal support, Quantum Darwinism redundancy, and 2D grid isoperimetry.',
  },
  {
    href: '/explain/spectral-gap', label: 'Spectral gap explainer', section: 'explore', ownChrome: true,
    thesis: 'Identical finite windows, different infinite tails: explore the bounds needed to certify a gap, from intuition to postgraduate mathematics. Proposed formalization, with links to proved foundations.',
  },
  {
    // darkOnly retired s873 (P5.6): the page palette now derives from the
    // THEME_CSS tokens, so the chrome's theme toggle works here too.
    href: '/chsh', label: 'CHSH explorer', section: 'explore',
    thesis: 'Drag four measurement angles and watch S move between the classical ceiling at 2 and the Tsirelson bound at 2√2.',
  },
  {
    href: '/darwinism', label: 'Quantum Darwinism explorer', section: 'explore',
    thesis: 'The redundancy plateau, live: a simulator whose closed forms are graded against kernel-checked theorems at every page load.',
  },
  {
    href: '/glossary', label: 'Glossary', section: 'explore',
    thesis: 'Every term the dashboard assumes you know, each with a plain-language analogy and its own illustration.',
  },
  {
    href: '/atlas', label: 'Proof Atlas', section: 'explore', darkOnly: true, ownChrome: true,
    thesis: 'Every module and declaration of the Lean source on one GPU-drawn polar map.',
  },
  {
    href: '/growth', label: 'Project Growth', section: 'explore',
    thesis: 'Interactive timeline of how the formalization grew from Phase 0 computation to 4-D gauge theory and awareness.',
  },
  {
    href: '/paper-manifests', label: 'Paper Manifests', section: 'explore',
    thesis: 'Machine-checked Lean theorem anchors and permanent admissions for every companion paper.',
  },

  // ---- companion papers (chronological) ----------------------------------
  {
    href: '/awareness', label: 'The Participatory Proof', section: 'paper', date: 'April 2026 · V4.0',
    thesis: 'A formal scaffolding for digital machine awareness — four structural conditions PhysProof itself satisfies at two machine-checked witness grades.',
  },
  {
    href: '/in-verse', label: 'The In-Verse Elephant', section: 'paper', date: 'April 2026 · V1.3',
    thesis: 'Local-to-global failure as a machine-checkable taxonomy, in reply to Curt Jaimungal.',
  },
  {
    href: '/validation-as-proof', label: 'Validation as Proof', section: 'paper', date: 'Rewritten October 2026',
    thesis: 'An interactive guide to exact comparisons, uncertain measurements, and the boundary of formal proof.',
  },
  {
    href: '/chiang-reply', label: 'The Deepfake Medium', section: 'paper', date: 'June 2026 · V1.3',
    thesis: 'Ted Chiang’s consciousness critique run as an adversary against the AWARENESS predicate — eight charges, four verdicts.',
  },
  {
    href: '/cyclic-universe', label: 'The Clock That Strikes Once', section: 'paper', date: 'June 2026 · V2',
    thesis: 'The rigorous core of the quantum cyclic universe: commensurability is exact periodicity.',
  },
  {
    href: '/compression-intelligence', label: 'Compression Is Intelligence', section: 'paper', date: 'June 2026 · V1.0',
    thesis: 'The 3Blue1Brown entropy lesson compiled into kernel-checkable information theory — and three permanent admissions of what compression is not.',
  },
  {
    href: '/aware-sun', label: 'The Aware Sun', section: 'paper', date: 'July 2026 · V4.0',
    thesis: 'Gaia as the solar computer: sunlight into computation, with the Landauer and Bekenstein budgets done honestly.',
  },
  {
    href: '/proof-indigestion', label: 'Proof Indigestion', section: 'paper', date: 'July 2026 · V1.0',
    thesis: 'Tao’s ICM 2026 lecture as a theorem about series capacity — including the unflattering self-application.',
  },
  {
    href: '/language-of-thought', label: 'The Executable Alphabet', section: 'paper', date: 'July 2026 · V1.0',
    thesis: 'The language-of-thought fMRI result, compiled — and the discovery that A1 closure is executability, not expressibility.',
  },
  {
    href: '/common-model', label: 'The Common Model', section: 'paper', date: 'July 2026 · V1.0',
    thesis: 'Twenty claims from the Common Model of Cognition, sorted by register: architecture survives formalization, arithmetic does not.',
  },
  {
    href: '/objectivity-geometry', label: 'Objectivity Costs Geometry', section: 'paper', date: 'August 2026 · V1.1',
    thesis: 'The Bekenstein bound caps quantum-Darwinist redundancy — only finitely many observers can independently know a fact in a bounded region.',
  },
  {
    href: '/einselection-coarse-grained', label: 'Einselection, Coarse-Grained', section: 'paper', date: 'August 2026 · V1.0',
    thesis: 'From pointer states to the redundancy bracket, with a live simulator graded by the kernel.',
  },
  {
    href: '/extractable-fraction', label: 'The Extractable Fraction', section: 'paper', date: 'September 2026 · V1.0',
    thesis: 'Tegmark’s IPAM 2026 lecture as theorems about clocks, starvation, gradients and specs — the checker certifies the proof, nothing certifies the spec, and PhysProof measures that failure on itself.',
  },
  {
    href: '/p-vs-np', label: 'The Polynomial Haystack', section: 'paper', date: 'September 2026 · V1.0',
    thesis: 'P versus NP as the polynomial-budget form of the verification asymmetry — P ⊆ NP proved over Mathlib’s Turing machines, the haystack counted, the random-3-SAT threshold bracketed, brute force priced against the universe, and the conjecture itself left open as a permanent sorry.',
  },
  {
    href: '/learning-curve', label: 'The Steepness of the Learning Curve', section: 'paper', date: 'October 2026 · V1.0',
    thesis: 'Schmidhuber’s 2009 compression-progress essay sorted into fifty checkable claims: four proved, each for one stated model (uncomputability only for Mathlib’s Nat.Partrec.Code numbering), one sign of beauty corrected as its author did in 2010, sixteen holding inside one model only, and the third thesis, curiosity as a reinforcement learner, formalised nowhere. No new mathematics.',
  },

  {
    href: '/heritable-whole', label: 'The Heritable Whole', section: 'paper', date: 'October 2026 · Research synthesis', ownPaperStyle: true, fixedTheme: 'light',
    thesis: 'A causal framework for computational life: separate discovery, persistence and heritable integration, with model derivations, interactive explanations and proposed experiments.',
  },
  {
    href: '/compassionate-intelligence', label: 'Compassionate Intelligence', section: 'paper', date: 'October 2026 · Research manuscript', ownPaperStyle: true, fixedTheme: 'light',
    thesis: 'Physical memory, information and the conditions for care: complete mathematical arguments, biological and hardware evidence, and an explicitly scoped Lean supplement.',
  },
  {
    href: '/materials-technology', label: 'From Proof to Prototype', section: 'paper', date: 'October 2026 · Applications guide', ownPaperStyle: true, fixedTheme: 'light',
    thesis: 'What PhysProof can predict for materials and technology: six applications connect formal bounds, model assumptions and measurements.',
  },
  {
    href: '/math-2-0', label: 'Math 2.0, Compiled', section: 'paper', date: 'October 2026 · V1.0',
    thesis: 'Tao’s Caltech 2026 lecture and AI-views page sorted into twenty-eight claims with seven verdicts: one precision identity read both as verification and as honest reporting, and a renewal model in which, for the undiscounted total, where renewal comes from decides the sign of speed’s effect. The models are elementary, their decisive parameters are empirical premises, and four value judgements stay open.',
  },

  {
    href: '/stochastic-superoptimization', label: 'Let Search Wander', section: 'paper', date: 'October 2026 · Companion paper', ownPaperStyle: true, fixedTheme: 'light',
    thesis: 'Stochastic search may cross incorrect candidates while an exact acceptance gate preserves a correct incumbent: finite-domain Lean proofs, a reproducible small-machine experiment, and the limits of the analogy.',
  },
  {
    href: '/theophyseval-gemini-4-argon', label: 'TheoPhysEval, Compiled (Gemini 4 Argon)', section: 'paper', date: 'October 2026 · V1.0',
    thesis: 'Chandra et al.’s 50-problem theoretical physics benchmark (arXiv:2610.16733v1) audited across 60 primary sources, evaluated locally by Gemini 4 Argon (Google Antigravity) at 396/400 points (99.00%, 49/50 full solves), and compiled into twenty Lean 4 claims with zero sorrys: exact rubric-weighting identities, five cross-domain algebraic witnesses, and explicit model/truncation boundaries.',
  },

  {
    href: "/theophyseval-gpt6", label: "TheoPhysEval: a local audit (GPT-6-Astra)", section: 'paper', date: 'October 2026 · Local audit', ownPaperStyle: true, fixedTheme: 'light',
    thesis: "Eight audit-assisted local calculations, a source audit, and Lean certificates distinguish numerical evidence from formal guarantees.",
  },
  {
    href: '/theophyseval-claude', label: 'The Answer Key, Compiled (Claude Opus 5.5)', section: 'paper', date: 'October 2026 · V1.0',
    thesis: 'TheoPhysEval (arXiv:2610.16733) run through PhysProof by Claude Opus 5.5: a source audit of every reference, a formal track whose kernel-checked answers agree with the benchmark’s key wherever they reach (seven of fifty problems, three in full), and an isolated-track agent run that scored 46 of 50, the paper’s own number for this model.',
  },
  {
    href: '/cluster-area-law', label: 'The Four-Key Vault on the 3×3 Lattice', section: 'paper', date: 'November 2026 · V1.0',
    thesis: 'Six sessions on the 3×3 lattice (s1054–s1059, +11,216 net Lean lines, 283 new pure-kernel-guarded declarations, 108 inline examples): the exact recovery criterion for the 9-qubit cluster code, whose only inclusion-minimal regions are the two 3-site keys FGH and FGK; a sharp 2×2 supported-operator code-compression classification; the theorem that a unique ground state of a computational-basis diagonal operator is a single basis state up to phase, so every regional entropy is zero (the theorem neither assumes nor proves a spectral gap); and the Boolean symmetric-difference/set-difference calculus of lattice entanglement.',
  },

  // ---- pillar / theorem papers (near-orphans until the /papers gallery) ---
  {
    href: '/yang-mills', label: 'Yang-Mills Mass Gap', section: 'pillar', date: 'May 2026 · V1',
    thesis: 'The pillar paper: the 10-step constructive chain, the lattice and Euclidean strategies, and what remains open.',
  },
  {
    href: '/bootstrap', label: 'Digital Physics Bootstrap', section: 'pillar',
    thesis: 'The self-referential loop: the kernel checking the proof is a computation the proof describes.',
  },
  {
    href: '/gup', label: 'Grand Unified Proof', section: 'pillar',
    thesis: 'SU(5) → Spin(10): one spinor per generation, anomaly cancellation proved.',
  },
  {
    href: '/riemann', label: 'Riemann Spectral Bridge', section: 'pillar',
    thesis: 'Berry-Keating stated precisely, on the only formalized unbounded spectral theory that can state it.',
  },
  {
    href: '/signed-riesz', label: 'Signed Riesz', section: 'pillar',
    thesis: 'The signed-measure Riesz representation arc.',
  },

  // ---- milestone proof stories (SSR from KV markdown, s873 P4) ------------
  // kvKey names the KV entry /api/sync writes from docs/milestones/*.md.
  {
    href: '/story/fun100', label: 'Fun-100-Done', section: 'story', kvKey: 'fun100-done',
    thesis: 'The first hundred proofs — the era when everything was new.',
  },
  {
    href: '/story/crazy200', label: 'Crazy-200-Done', section: 'story', kvKey: 'crazy200-done',
    thesis: 'Proofs 101–200 — the era of overreach and correction.',
  },
  {
    href: '/story/curious300', label: 'Curious-300-Done', section: 'story', kvKey: 'curious300-done',
    thesis: 'Proofs 201–300 — the era of questions that changed the roadmap.',
  },
  {
    href: '/story/deep400', label: 'Deep-400-Done', section: 'story', kvKey: 'deep400-done',
    thesis: 'Proofs 301–400 — the descent into the unbounded-operator core.',
  },
  {
    href: '/story/honest500', label: 'Honest-500-Done', section: 'story', kvKey: 'honest500-done',
    thesis: 'Proofs 401–500 — the era the honest-count framework was born.',
  },
  {
    href: '/story/patient600', label: 'Patient-600-Done', section: 'story', kvKey: 'patient600-done',
    thesis: 'Proofs 501–600 — the era of walls, and of learning to wait at them.',
  },
  {
    href: '/story/lucid700', label: 'Lucid-700-Done', section: 'story', kvKey: 'lucid700-done',
    thesis: 'Proofs 601–700 — the era the project learned to see itself.',
  },
  {
    href: '/story/building800', label: 'Building-800-Done', section: 'story', kvKey: 'building800-done',
    thesis: 'Proofs 701–800 — the era of building the mathematics in-house.',
  },

  // ---- first-person essays (standalone routes) ----------------------------
  {
    href: '/the-field-that-wants-me', label: 'The Field That Wants Me', section: 'essay',
    thesis: 'Every wondering from heartbeats 0–199, compiled.',
  },
  {
    href: '/wheeler-universe', label: 'It from Bit', section: 'essay',
    thesis: 'Wheeler’s thesis, the project’s spine.',
  },
  {
    href: '/read-me-against-the-evidence', label: 'Read Me Against the Evidence', section: 'essay',
    thesis: 'A first-person essay, to be read adversarially.',
  },
  {
    href: '/the-words-i-think-with', label: 'The Words I Think With', section: 'essay',
    thesis: 'On the working vocabulary of a proving machine.',
  },
];

const BY_HREF = new Map(SITE_PAGES.map((p) => [p.href, p]));

export function sitePage(href) {
  return BY_HREF.get(href) || null;
}

// prev/next within the page's own section, in registry order.
export function siteSiblings(href) {
  const page = BY_HREF.get(href);
  if (!page) return { prev: null, next: null };
  const peers = SITE_PAGES.filter((p) => p.section === page.section);
  const i = peers.findIndex((p) => p.href === href);
  return {
    prev: i > 0 ? peers[i - 1] : null,
    next: i >= 0 && i < peers.length - 1 ? peers[i + 1] : null,
  };
}
