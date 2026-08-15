# Session 841 — 2026-08-14

## Goal

Mischa's direct request: use PhysProof to generate an original, surprising
theorem — "use the fundamentals of quantum Darwinism to reconcile relativity
and gravity; solve quantum gravity." Executed under the honest reframing the
project's own roadmap mandates (`docs/QUANTUM-GRAVITY-ROADMAP.md` §0: quantum
gravity is not solved, here or anywhere; SR+gravity is GR; the open problem is
QM+gravity, and quantum Darwinism attacks its quantum→classical edge). The
plan (approved, `~/.claude/plans/how-do-we-use-scalable-meerkat.md`): compose
the existing QD stack with the existing Bekenstein bound into the
**Objectivity Bound** — a genuinely new, kernel-pure theorem family — plus the
first QD experimental anchor in `Validation/`. This session deliberately
supersedes the auto-ranked #1 (`horizontalLift_exists`), which the briefing's
own narrative flagged as a stale-freshness artifact of the s840 collapse item;
that collapse stays queued as the arc's fallback.

**Outcome:** 13/13 new theorems + 2 defs landed genuine, both modules green
(`8341` then `8346` jobs), 17 `assert_no_sorry` + 5 `assert_pure_kernel`
guards passing, zero new axioms, zero new sorrys, zero detector findings
expected (close-out verifies).

## What we proved

New module `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean`
(~560 lines) — the first bridge between the QD stack (Phase 6D) and the
gravity-side information bounds:

- `system_entropy_le_bekenstein` — S(ρ_S) ≤ 2πRE when the system's Hilbert
  dimension fits the region's state count exp(2πRE). Warm-up; via the
  in-house Jensen bound `vonNeumannEntropy_le_log_finrank` +
  `Real.log_le_iff_le_exp`.
- `minSufficientFraction_ge_inv_card` / `minSufficientFraction_pos` /
  `redundancy_le_card_env` — the R_δ ≤ N ceiling, extracted from the inline
  csInf technique that existed twice inside `Redundancy.lean` proofs but was
  never named.
- `sufficient_fragment_card_lower_bound` — a δ-sufficient fragment obeys
  (1−δ)·H_S ≤ 2·|F|·L (Araki–Lieb premise `hAL` + capacity coupling `hcap`).
- **`redundancy_le_of_capacity`** (capacity form): R_δ · (1−δ) · H_S ≤ 2NL.
- **`objectivity_geometrically_bounded`** (geometric form): under the
  confinement premise N·L ≤ bekensteinBound R E,
  R_δ · (1−δ) · H_S ≤ 2·bekensteinBound R E. **Kernel-pure** — the chain
  deliberately routes AROUND the axiom-discharged `strongSubadditivity` by
  taking the Araki–Lieb direction as an explicit named hypothesis (the
  sessions-204–207 convention of the file it extends).
- **`objectivity_finite_in_bounded_region`** (closed form):
  **R_δ ≤ 4πRE / ((1−δ)·H_S)** — only finitely many observers can
  independently learn a fact inside a bounded region, and the ceiling
  TIGHTENS as the fact's entropy grows. Objectivity is a
  spacetime-extensive resource.
- **The probe (load-bearing):** `broadcastQubitSetup` is the **first
  `QDarwinismSetup` instance anywhere in the tree** — before this file, the
  joint satisfiability of the Redundancy module's hypothesis set was
  unwitnessed (600+ sessions). GHZ profile, realizable, Schmidt-consistent
  (`broadcastQubitPure : PureGlobalState`), with the textbook plateau
  `broadcastQubit_plateau : I(S:{0}) = H_S` and quantum ceiling
  `broadcastQubit_full_env_ceiling : I(S:univ) = 2·H_S` as exact theorems,
  and `broadcastQubit_objectivity_bound` exercising every hypothesis of the
  headline nondegenerately. `mixedQubit` (ρ = I/2) with entropy positivity
  proved via NON-PURITY (trace argument, `1/2 = 1` contradiction) — no
  eigenvalue is ever computed.

New module `PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean` — the
first QD experimental anchor in Validation/ (the plateau had none):

- `qdPhotonicBranchingFidelityA/B` — the six-photon branching-state
  fidelities 0.859±0.002 and 0.703±0.004 (Chen et al., Science Bulletin 64,
  580 (2019), DOI 10.1016/j.scib.2019.03.032 — verbatim-sourced, WebSearch
  verified) with `TestablePrediction` instances against the GHZ-class
  biseparability window [1/2, 1], consistency theorems, and the Popper
  falsifier `qd_photonic_falsifies_biseparability`.
- Cross-references `ghz_model_plateau_ratio_one` (= 1) and
  `ghz_model_ceiling_ratio_two` (= 2) — the exact model ratios whose
  experimental counterparts the 2019/2025 papers plot.

## What we advanced but didn't complete

- **Iteration B queue (per plan):** `CausalRecords.lean` (antichain of
  record-holders ≤ |causal future| — the discrete twin) and
  `EmergenceChain.lean` (composition structure to Jacobson) — designed,
  statement-verified in the plan, not yet authored.
- **Iteration C:** the "Objectivity Costs Geometry" companion paper draft
  (Mischa approved drafting; publication stays level-4 gated).
- `pexp-838-01` (overdue manual metric) not recorded — the metric's
  operationalization wasn't derivable from the ledger line alone and
  fabricating a value would defeat the instrument; left for a session that
  re-reads the s838 definition.

## What worked / what didn't

- **Worked: adversarial pre-flight with per-risk fallbacks.** The Plan-agent
  pass predicted ~450-550 LOC, one iteration, three risk points each with a
  stated fallback. Actual: ~560 LOC, one iteration, fallbacks consumed at
  exactly two of the three predicted spots. Every verified-in-advance Mathlib
  lemma name was correct; the two failures were the two spots where no
  verification was possible in advance (display forms of coercions).
- **Worked: realizability review of the probe oracle.** The pre-flight's
  suggested oracle (`S_SF := if F = ∅ then S else 0`) was structure-valid but
  physically unrealizable (S_SF({1}) = 0 forces S∪E1 purity, contradicting
  the same oracle's S:E2 correlation). Asking "which STATE has these
  marginals?" — a question no detector asks — produced the corrected GHZ
  profile, which then satisfied `PureGlobalState` exactly and made the
  plateau/ceiling theorems free.
- **Didn't (2 cycles): `norm_cast` on mixed coercion flavors.**
  `RCLike.ofReal` and `Complex.ofReal` print identically and never unify
  syntactically; `norm_cast` normalizes each internally but cannot merge
  them under `.re`. Abandoned for the `show`-bridge (below).
- **Didn't (1 cycle): unqualified name + defeq `rw`.** `fragmentMutualInfo`
  needed its namespace in the validation file; `div_self` needed its
  argument ASCRIBED at the projection type before `rw` would match.

## Proof patterns discovered

- **RCLike show-bridge** (candidate for `docs/COERCION-DISPLAY-PATTERNS.md`
  as pattern 6): when a goal mixes `Complex.re`/`.ofReal` display with
  RCLike-stated lemmas, a `show` into FULLY RCLike vocabulary
  (`RCLike.re` + `RCLike.ofReal (K := ℂ)`) crosses the defeq bridge that
  `rw` cannot; the RCLike lemmas (`re_ofReal_mul`, verified at
  `Mathlib/Analysis/RCLike/Basic.lean:222`) then fire. In-tree precedent:
  `pureStateDensity.pos`.
- **Non-purity beats eigenvalues**: `0 < vonNeumannEntropy ρ` via
  `vonNeumannEntropy_zero_iff_pure` + a trace contradiction costs ~10 lines
  and never touches the irreducible `IsSymmetric.eigenvalues`; computing
  S(I/2) = ln 2 would have cost ~50.
- **Projection-typed ascription for `rw`**: `have h : setup.field ≠ 0 :=
  ne_of_gt lemma_at_defeq_type` converts a defeq fact into the syntactic
  form `rw` needs. (`exact` crosses defeq; `rw` never does.)

## Difficulty calibration

- Rated medium in the dashboard header; actual: the six-theorem ladder was
  EASY (first compile), the concrete probe was MEDIUM (6 build cycles total
  across 4 error sites). Pre-flight cost estimate held; the internal
  distribution inverted (expected the ladder to be the hard half).
- s841 prediction for iteration B: `CausalRecords.lean` antichain bound
  lands in ≤ 2 cycles (pure Finset order reasoning, no coercions).

## Literature

- Zurek, "Quantum Darwinism," Nature Physics 5, 181 (2009),
  doi:10.1038/nphys1202 — R_δ, plateau, objectivity-as-redundancy.
- Bekenstein, "Universal upper bound on the entropy-to-energy ratio for
  bounded systems," Phys. Rev. D 23, 287 (1981) — the 2πRE bound.
- Araki & Lieb, "Entropy inequalities," Commun. Math. Phys. 18, 160 (1970) —
  the triangle inequality taken as the `hAL` premise.
- Blume-Kohout & Zurek, Phys. Rev. A 73, 062310 (2006) — redundancy scaling.
- M.-C. Chen et al., "Emergence of classical objectivity of quantum
  Darwinism in a photonic quantum simulator," Science Bulletin 64, 580-585
  (2019), doi:10.1016/j.scib.2019.03.032 — the two fidelities encoded as
  Measurements (verbatim: "the quantum state fidelity is 0.859±0.002").
- Touil et al., "Observation of quantum Darwinism and the origin of
  classicality with superconducting circuits," Science Advances 11, eadx6857
  (2025), doi:10.1126/sciadv.adx6857, arXiv:2504.00781 — plateau at m = 1;
  full-environment I(S:F)/H_S "about 1.83" vs the ceiling 2 (prose-cited
  only: the paper states no numeric uncertainty, and inventing one to fill a
  Measurement field would violate Core Principle 5).
- Gühne & Tóth, "Entanglement detection," Physics Reports 474, 1 (2009) —
  the GHZ-class fidelity witness threshold F > 1/2 (the validation bound).

## Formalization insights

- Lean forced the honesty structure of the theorem: `QDarwinismSetup`'s
  entropy oracles are deliberately decoupled from Hilbert dimensions, so the
  capacity bound CANNOT be stated unconditionally — the two physical premises
  (`hAL`, `hcap`) surface in the binder list where every reader sees them.
  The type system turned "what does this composition assume?" into syntax.
- The `redundancy = 1/sInf` junk-value hazard (`sInf ∅ = 0`, `1/0 = 0`) is
  real: without the non-vacuity premise `hne`, the product-form bound is
  provable VACUOUSLY in the degenerate case. `hne` ("at least one observer
  can learn the state") keeps every proof branch physical — the exact
  failure mode the s579 audit flagged on
  `casini_bekenstein_from_relative_entropy_unconditional`, designed out in
  advance this time.
- A structure can be honest and still unwitnessed: `QDarwinismSetup` carried
  perfectly true theorems for 600+ sessions with zero instances. The first
  instance nearly shipped unphysical — realizability is semantic and no
  scanner sees it (same family as `docs/WITNESS-DEPTH.md`'s declared-vs-
  intended gap, one level down: satisfiable-vs-realizable).

## In plain language

A fact becomes "objective" the way a rumor becomes common knowledge: enough
independent bystanders each overheard the whole story from their own corner
of the room. Quantum Darwinism counts those bystanders (redundancy). The
Bekenstein bound is the fire marshal's capacity sign for the room itself —
size and energy cap how much information fits inside. Today's theorem proves
the two limits compose: the marshal's sign caps the bystander count, at
R_δ ≤ 4πRE/((1−δ)·H_S) — and the richer the story, the FEWER people can
each independently hold all of it. We also built one actual room (three
qubits in a GHZ state — the first concrete instance the framework has ever
had) and verified the rule inside it, and filed the 2019 photonic
experiment's signed, error-barred receipts as the first lab anchor.

Analogy confidence: 80/100
Breaks down where: the analogy hides the quantum factor 2 (a fragment can
carry up to TWICE the story's classical size in total correlations when the
global state is pure — that is `broadcastQubit_full_env_ceiling`), and
"independent corners of the room" quietly does the work the formal
disjoint-fragment structure does loudly.

## How this connects to the mass gap

Not directly — and the modules say so in AWARENESS-§4-style non-claims
blocks. The connection is infrastructural: (1) the bound lands on
`bekensteinBound`, whose import cone includes `it_from_bit` and
`FiniteSpectrum` — the same capacity language the gap detector's physical
realizability discussion uses; (2) the chain's honesty pattern (explicit
premises instead of the axiom-discharged SSA) keeps the QD subtree's
kernel-purity record intact, which is the discipline the YM road depends on;
(3) `HasQuantumDarwinism` — the repo's formal "objectivity" — now has both a
geometric ceiling and a first concrete witness, which is the quantum→classical
edge of the quantum-gravity roadmap PhysProof maintains honestly
(`docs/QUANTUM-GRAVITY-ROADMAP.md` — its §0 "No" is unchanged by this
session, by design).

## What should happen next

1. **Iteration B (this loop, next):** `CausalRecords.lean` —
   `antichain_records_le_causalFuture_card` (spacelike record-holders of an
   event are bounded by its causal future's cardinality; the discrete twin
   of today's bound) + `spacelike_records_common_cause`; then
   `EmergenceChain.lean` — the `ClassicalityToGravityChain` composition
   structure to `jacobson_einstein_from_thermodynamics`, honest
   projection-grade, non-claims block mandatory.
2. **Iteration C:** draft `Papers/objectivity-geometry/` from the landed
   anchors (papers-index skill first; local + dashboard only; arXiv
   level-4 gated).
3. **Housekeeping ride-alongs done this session:** `QuantumInfoBridge.lean`
   stale SSA prose fixed (claimed "still sorry'd"; it has been
   axiom-discharged since s204); Bekenstein wish-list bullet updated to
   point at the landed theorem.
4. **Standing queue (fallback if the arc exhausts):** the s840
   `horizontalLift_exists` collapse (TRIVIAL, ~20 lines) remains the
   ranked-#1 discharge; untouched today by design, per plan.
5. Consider promoting the RCLike show-bridge to
   `docs/COERCION-DISPLAY-PATTERNS.md` pattern 6 (two independent uses
   would meet the doc's bar; today is use one).

## Open questions

- Should hypothesis-bearing structures be required to carry at least one
  realizable instance in-tree? `QDarwinismSetup` went 600+ sessions without
  one, and the first candidate was unphysical. A "witness census" detector
  (structures quantified over in ≥ N theorems with zero in-tree instances)
  would have surfaced this years earlier — but heartbeat 556's lesson cuts
  the other way: lessons don't prevent, tripwires do, and a tripwire for
  realizability may not be statable syntactically.
- The factor 2 in the bound is the quantum excess (total vs classical
  correlations). The classical-plateau regime satisfies the bound with
  factor 1 — is the sharp constant for δ-sufficient fragments 1 + δ-terms?
  A tightening theorem is a natural iteration-D candidate.

## Sorry status changes

- None. Zero new sorrys, zero discharged; the 13 new theorems enter
  `.sorry-db` as done/genuine at the close-out scan. Open count stays 9
  (8 ready) + 26 permanent.

## Session audit

- Build: clean at every landing (`8341` → `8346` jobs, full-tree pass at
  close-out).
- Guards added: 17 `assert_no_sorry`, 5 `assert_pure_kernel` (headline chain
  measured pure: propext, Classical.choice, Quot.sound only).
- New axioms: 0. New sorrys: 0. Conditional-form: 0 expected (no
  conclusion-as-hypothesis anywhere; `hne`/`hAL`/`hcap`/`hBek` are premises
  materially different from the conclusion). Detector sweep at close-out.

## Files modified

- NEW `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean` (~560)
- NEW `PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean` (~250)
- `PhysProof.lean` (+2 imports)
- `PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean` (stale
  prose fix, s204-era "still sorry'd" claim corrected)
- `JOURNAL/session-841.md`, `JOURNAL/session-841.svg` (+ mobile twin),
  `heartbeats.md` (#557)

## Activity log highlights

- `strategy` — session objective: Mischa-directed QD→gravity composition,
  ranked #1 queued as fallback.
- `discovery` — pre-flight probe oracle unrealizable; corrected to the GHZ
  profile (Schmidt-consistent, plateau exact).
- `proved` ×5 — the headline chain + probe + validation anchors.
- `surprise` — the ladder/probe cost inversion.
- `deadend` — norm_cast vs mixed coercion flavors.
- `pattern` — the RCLike show-bridge.
- `calibration` — pre-flight estimate vs actual (held; fallbacks consumed at
  predicted spots).
- `milestone` — ObjectivityBound.lean green with all guards.
