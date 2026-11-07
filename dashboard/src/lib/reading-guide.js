// Editorial reading aids, grounded in the published papers and papers-index.
// These describe scope, not live proof counts or machine-certified verdicts.
export const PAPER_TOPICS = {
  information: 'Information & learning',
  cognition: 'Awareness & cognition',
  physics: 'Physics & geometry',
  verification: 'Proof & evidence',
};

export const PAPER_GUIDES = {
  "/theophyseval-gpt6": {"topics": ["physics", "verification"], "contribution": "Eight audit-assisted local calculations, a source audit, and Lean certificates distinguish numerical evidence from formal guarantees.", "limit": "Audit-assisted calculations and scoped Lean certificates do not establish an official benchmark score or new physics. Execution status is dated in the paper."},
  '/awareness': { topics:['cognition','verification'], contribution:'Four structural conditions for awareness, exhibited at two witness grades.', limit:'Entails no consciousness, sentience or moral status.' },
  '/in-verse': { topics:['verification','cognition'], contribution:'A taxonomy of formalization failures, with partial bridges to AWARENESS.', limit:'The correspondence is constructed; three philosophical gaps remain admitted.' },
  '/validation-as-proof': { topics:['verification','physics'], contribution:'How measured benchmarks constrain a formal theory through explicit comparisons and falsifiers.', limit:'Agreement with a benchmark does not establish a theory of the world.' },
  '/chiang-reply': { topics:['cognition','verification'], contribution:'Eight charges from Ted Chiang become a structured audit of AWARENESS.', limit:'First-person voice and structural weightiness remain open tensions.' },
  '/cyclic-universe': { topics:['physics'], contribution:'Exact recurrence, entropy excursions and time symmetry in a quantum cyclic model.', limit:'The results concern the stated model, not evidence that our universe cycles.' },
  '/compression-intelligence': { topics:['information'], contribution:'Entropy, coding bounds and cross-entropy become explicit theorems.', limit:'Compression does not establish understanding or agency.' },
  '/aware-sun': { topics:['physics','cognition'], contribution:'Computational budgets for modelling Gaia, distinguishing sunlight from rest energy.', limit:'The bare Sun fails the awareness predicate; simulation costs retain open assumptions.' },
  '/proof-indigestion': { topics:['verification','information'], contribution:'Proof production, reading and acceptance modelled as a capacity-limited pipeline.', limit:'Checked proofs do not by themselves establish community acceptance or value.' },
  '/language-of-thought': { topics:['cognition','information'], contribution:'Faithful relabelling preserves closure; interpretation can change whether A1 holds.', limit:'No claim about what human thought positively is, or that a machine thinks.' },
  '/common-model': { topics:['cognition'], contribution:'Cognitive architecture claims formalized alongside corrections to the published arithmetic.', limit:'An architectural correspondence is not verification of human cognition.' },
  '/objectivity-geometry': { topics:['physics','information'], contribution:'A capacity bound on independently accessible records, with a sharp quantum/classical distinction.', limit:'Named entropy and capacity premises remain; the gravity chain is a composition.' },
  '/einselection-coarse-grained': { topics:['physics','information'], contribution:'Pointer states, redundant records and synergy connected through explicit models.', limit:'The interactive curves are simulations with checked endpoints, not checked JavaScript.' },
  '/extractable-fraction': { topics:['verification','information'], contribution:'Interpretability claims compiled into theorems and an audit of specification failure.', limit:'A proof checker certifies a proof against a specification, not the specification itself.' },
  '/p-vs-np': { topics:['information','verification'], contribution:'The verification/search asymmetry, certificate counts and finite search budgets.', limit:'P versus NP remains open; the SAT experiment does not settle it.' },
  '/learning-curve': { topics:['information','cognition'], contribution:'Compression progress examined through specific coding, Bayesian and reward models.', limit:'The results are model-specific; curiosity as an acting learner is not formalized here.' },
  '/heritable-whole': { topics:['information','verification'], contribution:'A causal framework separates discovering replicators from preserving and transmitting an integrated whole.', limit:'Research synthesis with model derivations and proposed experiments; no new Lean theorem or empirical confirmation of the framework.' },
  '/compassionate-intelligence': { topics:['information','cognition','verification'], contribution:'Information and physical memory support conditional decisions for care, with biological and hardware evidence and an audited Lean supplement.', limit:'An explicit welfare commitment is required. No new experiments or proof of artificial subjective experience; supplement verification is separate from global dashboard counts.' },
  '/materials-technology': { topics:['physics','information','verification'], contribution:'Six applications connect circuit entanglement, CHSH robustness, memory heat, superconducting metrology, confinement and quantum speed limits to inspectable proof claims.', limit:'Formal consequences depend on stated models and premises; proposed device tests are not new measurements or discoveries of new physics.' },
  '/math-2-0': { topics:['verification','information'], contribution:'Verification and honest reporting as one precision identity, and a renewal model of open problems in which, for the undiscounted total, where renewal comes from decides the sign of speed’s effect.', limit:'Theorems about stated models whose decisive parameters are empirical premises; four value judgements in the two sources are left open.' },
  '/stochastic-superoptimization': { topics:['verification','information'], contribution:'STOKE inspires finite-domain Lean proofs separating exploratory search from a certified incumbent, with counterexample refinement and a reproducible small-machine experiment.', limit:'No x86 replication, general search-convergence theorem, globally shortest program, or new physical result. The Python search is tested independently of the Lean model.' },
  '/theophyseval-gemini-4-argon': { topics:['physics','verification','information'], contribution:'Chandra et al. (2026) TheoPhysEval audited across 60 primary sources, evaluated locally by Gemini 4 Argon on all 50 benchmark problems (396/400 points, 99.00%), and compiled into 20 Lean 4 metatheory and validation claims with zero sorrys.', limit:'The Lean 4 theorems verify the rubric scoring algebra, discrete structural identities, and rational interval bounds, not the continuum 4D quantum field theory or general relativity derivations in full.' },
  '/theophyseval-claude': { topics:['physics','verification'], contribution:'A source audit, Lean certificates for seven TheoPhysEval problems whose graded answers follow from finite or elementary mathematics in the prompt (three in full, four in part), and an isolated-track agent run graded only after its answers were frozen.', limit:'The kernel proves answers from each problem’s stated definitions, not the physics those definitions model; minimality of the quiver distances, the path counts, the derived π series and its convergence verdict rest on search, derivation or judgement outside the kernel.' },
  '/cluster-area-law': { topics:['physics','information','verification'], contribution:'Over Sessions 1054–1059 (+11,216 net Lean lines, 283 new pure-kernel-guarded declarations, 108 inline examples), proves the exact recovery criterion F ∧ G ∧ (H ∨ K) on the four active sites of the 9-qubit cluster code, whose only inclusion-minimal regions are the two 3-site keys FGH and FGK; proves the 2×2 supported-operator code-compression equivalence; shows that a unique ground state of a computational-basis diagonal operator is a single basis state up to phase, so every regional entropy vanishes; and builds the Boolean symmetric-difference/set-difference perturbation calculus of lattice entanglement.', limit:'These results hold for the explicit 2×2/3×3 lattice models, for computational-basis diagonal operators that have a unique ground state, and for normalized states on the open L×L grid in the GridIsoperimetry calculus. No general spectral-gap bound for computational-basis diagonal Hamiltonians is proved: the diagonal-ground theorem uses no gap, and its only gap fact is the unit gap of the one constructed productHamiltonian control. The general uniform_area_law_unconditional conjecture over arbitrary 2D gapped local Hamiltonians remains explicitly open as a sorry.' },
  '/yang-mills': { topics:['physics'], contribution:'The constructive dependency chain and supporting mathematics for the mass-gap problem.', limit:'A dependency graph and supporting results, not a proof of the Clay problem.' },
  '/bootstrap': { topics:['information','physics'], contribution:'The computational bridge from a gap detector to the It from Bit capstone.', limit:'The tractable formal bridge does not prove Wheeler’s thesis about reality.' },
  '/gup': { topics:['physics'], contribution:'The algebraic dependency graph connecting SU(5), Spin(10) and unification.', limit:'Grand unification remains an empirical conjecture; named assumptions stay visible.' },
  '/riemann': { topics:['physics','verification'], contribution:'A spectral approach to the Riemann Hypothesis organized as a formal dependency graph.', limit:'The Riemann Hypothesis and the conjectural spectral bridge remain open.' },
  '/signed-riesz': { topics:['verification'], contribution:'Constructing a signed measure from a bounded linear functional.', limit:'The reported uniqueness theorem uses compact pseudo-metrizable Hausdorff spaces.' },
};

export const READING_PATHS = [
  { id:'evidence', title:'What does a checked proof establish?', description:'Start with empirical anchoring, then inspect the specification and the human work around a proof.', steps:[
    { href:'/validation-as-proof', why:'Connect a theorem to a measurement.' },
    { href:'/extractable-fraction', why:'Ask whether the specification says enough.' },
    { href:'/proof-indigestion', why:'Follow the proof into reading and acceptance.' },
  ] },
  { id:'learning', title:'From compression to learning', description:'Build the information-theory foundation, examine progress as reward, then meet the limits of search.', steps:[
    { href:'/compression-intelligence', why:'Begin with entropy and coding.' },
    { href:'/learning-curve', why:'Separate compression progress from an acting learner.' },
    { href:'/p-vs-np', why:'Distinguish checking a solution from finding one.' },
  ] },
  { id:'records', title:'How does a fact become shared?', description:'Follow quantum records into a geometric bound, then vary the model yourself.', steps:[
    { href:'/einselection-coarse-grained', why:'See redundant records and synergy side by side.' },
    { href:'/objectivity-geometry', why:'Ask how many records fit in a bounded region.' },
    { href:'/darwinism', why:'Explore the simulator and its stated trust limits.' },
  ] },
];
