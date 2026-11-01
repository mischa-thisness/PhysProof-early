// Proof Atlas — glossary rollovers: the PLAIN gloss, where the jargon is.
//
// Any element carrying data-gloss="<id>" (set via the exported gloss() helper
// — explicit, curated, never regex auto-linking) gets a dotted underline. The
// shared glossary reader (/glossary-tooltips.js, which the Worker adds to
// every /atlas page) opens it on hover, keyboard focus or touch tap with the
// entry's complete definition and a link to the full entry, the same popup
// every other page uses.
//
// TERMS is every id the Atlas marks, legend.js's hard-coded links included.
// dashboard/esbuild.config.mjs fails the build when one has no definition in
// the shared glossary; tests/atlas-gloss-terms.mjs fails when a literal mark,
// or a quoted glossary id in a module that calls gloss(), is missing from the
// list, or when a listed id goes unused.
export const TERMS = new Set([
  'kernel-pure', 'axiom-closure', 'honest-count', 'proof-kind',
  'conditional-form', 'trust-level', 'fan-in', 'dependency-depth',
  'bedrock', 'bedrock-star', 'proof-atlas', 'atlas-frontier',
  'blueprint-stage', 'atlas-continent', 'axiom-discharge', 'native-decide',
  'sorry-db',
  // the empirical layer (s888)
  'testable-prediction', 'falsifier', 'experimental-tension', 'measurement-struct',
  'mutation-testing', 'validation-as-proof', 'empirical-lens', 'band-dot',
  'evidence-flood',
]);

// Where a STATUS pill should point: the nearest glossary entry that explains
// the word on the pill. Shared by inspect and the Book so the two agree.
export const STATUS_GLOSS = {
  KERNEL_PURE: 'kernel-pure', CARRIES_AXIOM: 'axiom-closure', AXIOM: 'axiom-closure',
  AXIOM_DISCHARGED: 'axiom-discharge', CONDITIONAL_FORM: 'conditional-form',
  VACUOUS: 'proof-kind', SORRY_OPEN: 'sorry-db', SORRY_PERMANENT: 'sorry-db',
  SORRY_TAINTED: 'sorry-db', COMPILER_TRUSTED: 'native-decide',
  UNCENSUSED: 'honest-count', BEDROCK_STAR: 'bedrock-star', BEDROCK_PLATE: 'bedrock',
};

export function gloss(el, id) {
  if (!TERMS.has(id)) return el;          // unknown id: mark nothing, never throw
  el.dataset.gloss = id;
  el.classList.add('a-glossable');
  if (el.tabIndex < 0 && el.tagName !== 'A' && el.tagName !== 'BUTTON') el.tabIndex = 0;
  return el;
}
