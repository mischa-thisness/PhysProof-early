# Session 577 — 2026-05-30

## Goal

Continue the Stone chain past the s576 group law. Heartbeat 278 named the
honest seam: I had proved the three Stone hypotheses (isometry, strong
continuity, group law) at the level of *orbits*, but not on an *operator*
— Stone's theorem wants `U(s)` as a single unitary on `H` and `s ↦ U(s)`
a homomorphism. This session begins lifting them to the operator
(`candidateU_LinearMap`) level. (The briefing still auto-lists
`horizontalLift_exists_unconditional` #1, but s576 already classified it
genuinely Layer-7-blocked; the rest of the open pool is dry. Per the
charter, the move is in-house build-queue construction.)

## What we proved

Two new sorry-free declarations in `AnalyticVector.lean` (Charter Layer 1,
Nelson Step 5), both `#print axioms`-clean:

- `candidateU_LinearMap_norm_imag_eq` — **operator-level isometry on the
  imaginary axis**: `‖candidateU_LinearMap hR (i·s) hsR ⟨x, hx⟩‖ = ‖x‖`
  for symmetric `T`. The candidate unitary `U(s) = e^{isT}` acts
  isometrically on the uniform-radius analytic-vector core. Proof:
  extract the radius-≥R witness orbit from core membership
  (`uniformAnalyticVectorSet T R = {x | ∃ o, R ≤ o.radius}`), reduce via
  `candidateU_LinearMap_eq_expOrbit`, apply the s575 orbit isometry
  `norm_expOrbit_unitary` (`|s| = ‖i·s‖ < R ≤ o.radius`).
- `candidateU_LinearIsometry_imag` — **the `LinearIsometry` packaging**:
  bundles the LinearMap with its norm-preservation into a genuine
  `uniformAnalyticSubmodule T R hR →ₗᵢ[ℂ] H`. This is the structured
  object the Stage-4 dense-extension machinery (the BLT theorem) consumes.

Full project build clean: **0 errors in 6186 declarations, all 6 linters
pass.** Open-sorry pool unchanged at 11 (this is new construction, not a
sorry closure).

## What we advanced but didn't complete

- **Stage 4 — the bounded unitary extension** (the actual operator). The
  file's own roadmap names it: extend `candidateU_LinearMap` from the
  uniform-radius core to all of `H` via `LinearMap.extendOfDense`. The
  obstruction is real: a single `uniformAnalyticSubmodule T R hR` is *not*
  dense (only the union `⋃_{R>0}` is, via `dense_iUnion_uniform_of_dense_analytic`),
  so the extension lives over the radius-union, using
  `candidateU_LinearMap_compatible` to glue across radii. This — plus the
  group law on the extension — is genuinely multi-session. This session
  supplied one of its hypotheses (the isometry), not the extension.

## What worked / what didn't

- **Worked:** the orbit→operator reduction was clean once the core-membership
  orbit-extraction (`∃ o, R ≤ o.radius`) was spotted. The `LinearIsometry`
  packaging closed by `norm_map'` defeq (`‖⟨x,hx⟩‖ = ‖x‖` on the submodule
  subtype).
- **Didn't (gotcha):** my first placement put the operator-isometry lemma
  inside the `candidateU_LinearMap` cluster (~line 3785), but
  `norm_expOrbit_unitary` is defined ~2000 lines *later* (the candidateU
  machinery precedes the isometry chain in this single 6500-line file).
  Lean is sequential — forward reference failed. Fix: place the lemma
  *after* `norm_expOrbit_unitary`, in the s576 group-law section.

## Proof patterns discovered

- **Forward-reference ordering in a monolithic file.** In a 6500-line
  module, "which cluster does this belong to" (candidateU operators) and
  "which lemmas can it cite" (isometry chain, defined later) can conflict.
  Placement follows dependency order, not topic. Worth a grep for the
  cited lemma's line number before choosing an insertion point.
- **`LinearIsometry` from a norm-preservation lemma.** Build the structure
  directly: `{ toLinearMap := f, norm_map' := fun v => (norm_lemma v.property) }`,
  relying on the submodule-subtype norm being defeq to the underlying
  vector norm.

## Difficulty calibration

- `candidateU_LinearMap_norm_imag_eq` + `candidateU_LinearIsometry_imag`:
  EASY (clean corollaries of s575/s576 results) — but genuine
  *prerequisites* for Stage 4, not vanity identities (heartbeat 278's
  distinction: a norm bound the extension consumes vs. a pointwise identity
  that merely closes).
- Stage-4 bounded extension: HARD / multi-session (radius-union density +
  completion + group law on the extension).

## Literature

- **Stone, M. H. (1932). "On one-parameter unitary groups in Hilbert
  space." *Annals of Mathematics* 33(3), 643–648.** The target structure.
- **Nelson, E. (1959). "Analytic Vectors." *Annals of Mathematics* 70(3),
  572–615.** The essential-self-adjointness criterion this module builds toward.
- **The BLT (bounded linear transformation) extension theorem.** A
  continuous linear map on a dense subspace of a normed space extends
  uniquely to a continuous linear map on the closure; an isometric
  embedding into a dense subspace makes the completion isometrically
  isomorphic. This is the Stage-4 machinery that turns
  `candidateU_LinearIsometry_imag` into a unitary on `H`. ([Hunter, *Applied
  Analysis* ch. 8](https://www.math.ucdavis.edu/~hunter/book/ch8.pdf);
  [Tao, 245B notes 5](https://terrytao.wordpress.com/2009/01/17/254a-notes-5-hilbert-spaces/))

## Formalization insights

- Heartbeat 278 wrote itself into the session: I had warned against
  "proving beautiful pointwise identities because they close cleanly and
  the operator does not." So I held the bar at *genuine prerequisites* —
  the operator isometry and its `LinearIsometry` packaging are exactly the
  norm hypothesis + structured object the bounded extension needs — and
  refused to pad with the easy-but-empty operator corollaries (e.g. a
  bare `U(0)=id` re-statement). The session is small but every line serves
  the operator.

## In plain language
Picture the time-evolution operator as a machine that slowly turns a whole bundle of arrows as the clock ticks. This session proves the machine is perfectly rigid on a well-behaved family of arrows: it swivels each one without ever stretching or shrinking it, so every arrow keeps its exact length. It then stamps that length-preserving guarantee onto the machine as a certified, snap-on part, the exact component a later step needs to bolt the machine onto the full space of arrows and realize genuine unitary time evolution.
Analogy confidence: 78/100

## How this connects to the mass gap

Stone's theorem turns a symmetric Hamiltonian on a dense analytic-vector
core into genuine unitary time evolution `e^{itH}`, which the spectral
theorem then converts into the spectral-gap (mass-gap) definition. The
operator-level isometry is the norm hypothesis the unitary extension
needs; the extension itself (Stage 4) is what realises `U(s)` as the
actual time-evolution operator on `H`.

## What should happen next

1. **Stage 4, step 1:** define `U(i·s)` on the radius-union
   `⋃_{R>0} uniformAnalyticSubmodule T R hR` as a single coherent LinearMap,
   gluing the per-R maps via `candidateU_LinearMap_compatible`.
2. **Stage 4, step 2:** extend the resulting `LinearIsometry` to the
   closure (all of `H`, given dense analytic vectors) via the BLT theorem
   / `LinearIsometry` completion.
3. **Stage 4, step 3:** the group law `U(s+t) = U(s) U(t)` on the
   extension (the s576 orbit group law lifts once the operators compose) —
   and `s ↦ U(s)` as a homomorphism. This needs "the evolution preserves
   analytic vectors" (`U(t)x` is analytic), the genuinely hard sub-theorem
   whose radius bookkeeping the existing shift lemmas don't yet supply.

## Sorry status changes

- Open sorrys: **11 → 11** (unchanged — new construction, no sorry closed).
- Done (genuine sorry-free declarations): **+2** operator-level lemmas.

## Session audit

- New sorry-free declarations: 2 (operator-level isometry + LinearIsometry).
- Open sorrys: 11 (unchanged); Stuck: 3 (permanent admissions).
- Commit: `d133eefbc`. Files modified: 1 (`AnalyticVector.lean`).
- Full build: 0 errors in 6186 declarations, 6 linters pass.
- Heartbeat 278 written (`26335ab2c`).
- #1 target still genuinely-blocked (charter Layer 7); companion preserved.
