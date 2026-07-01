# Session 582 — 2026-06-02 ("a lattice, and the time evolution it was always going to have")

## Goal

Continuation iteration of the autonomous loop (the s581 invocation kept going past
its first cycle). The attackable pool is still dry — the auto-ranked #1
(`horizontalLift_exists_unconditional`) is Charter-Layer-7-blocked. Rather than start
the genuinely-next *unbounded* operator build (a ~200–400 LOC multi-session item, no
scaffold yet), I picked the **completable extension** of s581's bounded-class Stone
result: instantiate the general capstone on a concrete, *non-scalar* Hermitian operator
— the tight-binding Hamiltonian. This finishes the bounded-class arc with a real physics
model.

## What we proved

Two new sorry-free theorems in `PhysProof/Physics/CondensedMatter/TightBinding.lean`
(module builds clean; full `lake build`: 0 errors / 8557 jobs / all 6 linters pass):

- `TightBindingHamiltonian.toCLM_isSelfAdjoint` — the bounded operator `H.toCLM` is
  self-adjoint as a *Mathlib* `IsSelfAdjoint` (not just the project's
  `UnboundedOperator.IsSelfAdjoint`), directly from `H.matrix_isHermitian`. This proof
  already existed as a local `have hclm_sa` inside the file's `isSelfAdjoint`; s582 just
  exposes it standalone so the bounded-class capstone can consume it.
- `TightBindingHamiltonian.exists_global_isometry` — **the instance**: a genuine
  multi-eigenvalue Hermitian (tight-binding) Hamiltonian gets an unconditional global
  isometry `U(s) = e^{is·H}` on all of `EuclideanSpace ℂ (Fin N)`, via
  `boundedSelfAdjoint_exists_global_isometry` (s581). The first **non-scalar** concrete
  Stone Stage-4 instance — a bounded generator with a nontrivial multi-point spectrum,
  strictly richer than the s580 `T=0` and s581 identity witnesses.

`TightBinding.lean` now imports `AnalyticVector` (verified acyclic).

## What we advanced but didn't complete

The unbounded case is untouched (by design): the YM Hamiltonian and the position/momentum
operators are unbounded, where the per-vector analytic radius is finite and density is
the real spectral-theorem content. The bounded-class arc (0 → id → general bounded → a
concrete Hermitian model) is now *complete*; the next frontier is the unbounded
diagonal/number operator on `lp 2`/Fock — a build-queue item with no current scaffold.

## What worked / what didn't

- **Worked: harvest an already-proved local fact.** The recon from s581 (agent B) had
  flagged that `IsSelfAdjoint H.toCLM` was proved-but-buried inside `isSelfAdjoint`.
  Exposing it (3 lines) + one delegation gave the whole instance. The hard work
  (Hermiticity ⇒ self-adjoint CLM, the s581 bounded-orbit machinery) was already banked.
- **Worked: defeq tie-through.** `H.toUnboundedOperator` is *definitionally*
  `ofContinuousLinearMap H.toCLM`, so stating the conclusion over the readable
  `H.toUnboundedOperator` and proving it with a theorem about `ofContinuousLinearMap
  H.toCLM` typechecks by `exact` (no `show`/`change` needed).
- **No friction:** `IsSelfAdjoint` resolves to Mathlib's `_root_` version in
  `TightBinding` (it is *not* inside `namespace UnboundedOperator`, unlike `AnalyticVector`
  where the s581 namespace-shadow forced `_root_.IsSelfAdjoint`).

## Proof patterns discovered

- **Expose-then-delegate.** When a capstone is general (`∀ bounded self-adjoint f`) and a
  concrete operator already carries the needed property as an internal `have`, the
  instance is "lift the `have` to a named lemma + apply the capstone." No new mathematics,
  high physics value — a finite Hermitian model's quantum dynamics derived from Stone.

## Difficulty calibration

EASY (~40 LOC, one build cycle, zero proof obstacles) — because s581 did the hard
construction and TightBinding already proved Hermiticity. The *stated* next target
(unbounded diagonal operator) remains HARD/multi-session.

## Literature

- **M. H. Stone, "On One-Parameter Unitary Groups in Hilbert Space", Ann. Math. 33
  (1932), 643–648** — the correspondence between strongly-continuous one-parameter
  unitary groups `U(s)` and their self-adjoint generator `H`, i.e. `U(s) = e^{isH}`;
  the rigorous foundation of quantum time evolution. See
  [Stone's theorem (Wikipedia)](https://en.wikipedia.org/wiki/Stone's_theorem_on_one-parameter_unitary_groups)
  and [Thiang, "Stone's theorem / Time-evolution" lecture notes](http://faculty.bicmr.pku.edu.cn/~guochuanthiang/QT24/Week7.pdf).
- **Tight-binding model** — the standard lattice Hamiltonian (Hermitian hopping +
  on-site energies); the file's `sshModel` is the Su–Schrieffer–Heeger instance. For a
  *bounded* (finite-dimensional) Hamiltonian, Stone's theorem is the elementary
  `NormedSpace.exp` regime — exactly what the s581 bounded-orbit discharge formalizes.
- **E. Nelson, "Analytic vectors", Ann. Math. 70 (1959)** + **Reed–Simon II, X.39** —
  the analytic-vector machinery underneath (carried over from s581); for bounded `H`
  every vector is entire, so the Nelson density hypothesis is met unconditionally.

## Formalization insights

- `H.toCLM = Matrix.toEuclideanCLM (𝕜:=ℂ) H.toMatrix` by `ContinuousLinearMap.ext (fun _
  => rfl)`; then `IsSelfAdjoint` unfolds via `rw [IsSelfAdjoint, ← map_star]; congr 1;
  exact H.matrix_isHermitian` (`star` on `H →L H` ↔ Hermitian conjugate of the matrix).
- `matrix_isHermitian` needs **no** `[Fact (0 < N)]`; `toUnboundedOperator` does (so
  `exists_global_isometry` carries it, and it is genuinely used — no unused-binder lint).

## In plain language
Picture a row of atoms on a lattice, with a table listing how strongly each neighboring pair is linked; because that table is perfectly balanced (the link from A to B mirrors the link from B to A), feeding it into the time-evolution crank turns the whole pattern of electron amplitudes like a rigid rotation of a globe — the arrangement shifts and mixes, but no distance between states is ever stretched or squashed. This session builds the first such crank driven by a genuinely rich lattice sounding many distinct tones at once, rather than a do-nothing or single-note one, proving the general rotation machinery fires on a real physical model.
Analogy confidence: 80/100

## How this connects to the mass gap

Stone reconstruction (Charter Layer 1) is the bridge from a symmetric Hamiltonian to
genuine unitary dynamics + the spectral measure that *defines* the gap. This session
shows the whole Stage-4 chain firing end-to-end on a real (if finite) physical
Hamiltonian — a tight-binding lattice — not just abstract or trivial operators. It is a
concrete proof-of-life for the machinery the unbounded YM case will reuse, and it makes
the bounded/unbounded boundary explicit: the bounded half is *done and physical*, the
unbounded half is the named open work.

## What should happen next

### Previous predictions
- s581 predicted: "the next concrete instance is an unbounded diagonal/number operator;
  consider wiring the bounded theorem to TightBinding." The TightBinding wiring is done
  this session; the unbounded build remains.

### Predictions for next session
- Begin the **unbounded diagonal operator on `lp 2`** (or a Fock number operator): define
  the `UnboundedOperator` with domain = finitely-supported / `Σλₖ²|xₖ|² < ∞`, prove
  `domain_dense`, symmetry from real `λₖ`, and the orbit `seq n = (λₖⁿ xₖ)ₖ` on finite
  combinations (entire). Density of finite-support vectors in `lp 2` is the crux —
  check Mathlib's `lp`/`HilbertBasis` API first. Multi-session; treat as a build, not a
  pool-fish.

## Open questions

- Does Mathlib give "finite-support sequences are dense in `lp 2`" off the shelf
  (`lp.single`, `HilbertBasis.dense`)? That determines whether the unbounded-diagonal
  density step is in-house ~50 LOC or a larger build.
- Worth a `Validation/` entry pinning the tight-binding `U(s)` isometry to a measured
  band-structure benchmark? (Empirical-grounding angle; deferred.)

## Sorry status changes

None. 11 open → 11 open. +2 sorry-free genuine theorems. No new axioms. Declaration
count rose by 2; the proved-from-sorry tally is unchanged — charter-correct construction.

## Session audit (22 dimensions)

Build clean (full `lake build`: 0 errors / 8557 jobs / 6 linters pass). No signature
drift (additions only + one new acyclic import). Honest-count: +2 genuine, 0 specified /
0 axiom-discharged / 0 vacuous; open 11 → 11; no new axioms. Contagion: both new decls
are theorems with no `sorry` (`assert_no_sorry`-guarded). No `permanent-by-design` sorry
touched. SVG `session-582.svg` smoke-clean. One atomic feature commit + db.

## Files modified

- `PhysProof/Physics/CondensedMatter/TightBinding.lean`: import `AnalyticVector` +
  `toCLM_isSelfAdjoint` + `exists_global_isometry` + 2 `assert_no_sorry` guards.
  Commit `643cc8e0d`.
- `JOURNAL/session-582.svg` + this journal.

## Activity log highlights

`strategy` (iteration-2 plan: wire bounded capstone to a concrete Hermitian operator) ·
`milestone` (tight-binding `U(s) = e^{isH}`) · `explain` (deriving lattice-electron time
evolution from Stone, depth 1).
