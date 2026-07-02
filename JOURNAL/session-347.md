# Session 347 — 2026-04-29

## Goal

Attack the cold-start ATTACKABLE pool from the briefing (5 targets, 0
attempts logged each). Pick the highest-impact tractable target,
ladder it under the Effort Protocol, commit atomically. Secondary
goal: discharge the CLAUDE.md "Next Priority" #1 (NeuralGapDetection
migration to `spectralGapMatrix_continuous_split` — TRIVIAL ~30 LOC,
shrinks the live `hermitian_eigenvalues₀_continuous` axiom dependency
to the mid-index slice only).

**Outcome:** 1 major closure (`GaussianCharFunctionHolds.placeholder_unconditional`,
~250 LOC across iters 2–4, 5/5 sorry-free decomposition); 1 axiom-
surface shrinkage migration; 1 small partial retirement
(`relu_squaring_of_yarotsky_k2`, ~110 LOC); 3 stage-0 verification
findings logged on Kraft (false hypothesis), truncation (vacuous
existential), Clebsch (opaque-type architecture-blocked). Open 8→7
(4 attackable + 3 permanent). Done 777→778.

## What we proved

- **`GaussianCharFunctionHolds.placeholder_unconditional`** (CLOSED) — for
  any finite-dimensional real Hilbert space `H` with PSD-self-adjoint
  covariance operator, there exists a Gaussian probability measure
  realising the closed-form characteristic function
  `charFun μ ξ = exp(⟪ξ, m⟫_H · I − ⟪ξ, C ξ⟫_H / 2)`. Decomposition
  across 5 sorry-free building blocks — the bridge from `(mean, cov)`
  data on `H` to the matrix `(μ, S)` data consumed by Mathlib's
  `multivariateGaussian`, plus the pullback + charFun naturality.
- **`covarianceMatrix b cov : Matrix ι ι ℝ`** with entries
  `⟪b i, cov (b j)⟫` for any orthonormal basis `b` and continuous
  endomorphism `cov`.
- **`covarianceMatrix_isHermitian`** — IsHermitian under operator
  self-adjointness; 7 LOC via `Matrix.IsHermitian.ext` +
  `real_inner_comm`.
- **`covarianceMatrix_posSemidef`** — PosSemidef under operator
  positivity; lifted-vector `v := ∑ x_i • b_i ∈ H` reducing matrix
  quadratic form to operator quadratic form. ~30 LOC.
- **`covarianceMatrix_quadratic_eq`** — the matrix-quadratic =
  operator-quadratic identity at the lifted vector. Extracted from
  the PSD proof; reusable for any operator-to-matrix translation.
- **`gaussianMeasureOnH b m S`** — the pullback Gaussian measure on
  `H` from `multivariateGaussian m S` via `b.repr.symm`.
- **`gaussianMeasureOnH_isProbabilityMeasure`** — instance, via
  `Measure.isProbabilityMeasure_map` + `Continuous.aemeasurable`.
- **`relu_squaring_of_yarotsky_k2`** (partial retirement) — the
  k=2 case of the main `relu_squaring_of_yarotsky` target; 4-hidden-
  unit 2-layer ReLU MLP encoding `M/2 · |x| + M · relu(|x| − M/2) =
  M² · g(|x|/M)` where `g` is a piecewise-linear approximation of
  `y²` with knot at `1/2`. Error ≤ `M²/16` via two-piece AM-GM.

## What we advanced but didn't complete

* **`relu_squaring_of_yarotsky`** (the general case): partial
  retirement `_k2` landed; pattern continues to `_k3, _k4, …` with
  doubling hidden-unit count per `k`. The general 2-layer form
  requires the **width-blowup PL-to-2-layer encoding** (any
  continuous PL function with `n` breakpoints in `[a, b]` is exactly
  representable as a 2-layer ReLU MLP with `O(n)` hidden units). Each
  `_kN` retirement is one named instance of this pattern; the general
  lemma would close the main target in one stroke. Estimated ~200 LOC
  for the general PL-to-2-layer encoding.

* **`KraftInequalityHolds.placeholder_unconditional`** (false
  statement): hypothesis bundles only `∃ _f : programs → S, True`
  with no length-preservation or injectivity. Concrete counterexample:
  `programs = {0, 1}, length ≡ 0, α = Bool, S = {[true], [false]}`,
  any function `f` satisfies the hypothesis but the conclusion fails
  (`(½)⁰ + (½)⁰ = 2 > 1`). Statement needs strengthened hypothesis
  (length-preserving equivalence between `programs` and `S`).

* **`truncation_eigenvalue_upper_bound_unconditional`** (vacuous
  statement): conclusion `∃ (lam : ℝ), lam = (specific inf-sup
  expression)` is trivially provable by `⟨expression, rfl⟩` for any
  real expression. Per CLAUDE.md anti-fraud rule "NEVER replace sorry
  with trivial on a vacuous statement", should not be closed via
  trivial witness. Statement needs reformulation: bind `lam` to the
  k-th eigenvalue spectrum value (e.g., from
  `LinearMap.IsSymmetric.eigenvectorBasis`), not just assert
  existence of a real equal to the expression.

* **`clebschGordanDecomp_unconditional`** (architecture-blocked):
  target asks for `Nonempty (ClebschGordanEquivariantIso j1 j2)`
  where `ClebschGordanEquivariantIso` is `opaque ... : Type` (no
  body). Cannot inhabit an opaque type without providing its
  definition or an axiom witness. Honest discharge requires SU(2)-rep
  infrastructure (Wigner D-matrices, Clebsch-Gordan coefficient
  construction) currently absent from Mathlib v4.30. Reference:
  Hall, *Lie Groups* Thm 4.18; estimated ~500–1000 LOC if
  implemented in PhysProof.

## What worked / what didn't

**Worked:** the wire-before-prove decomposition pattern (heartbeat
100, sessions 314–320). Iter 2 wrote 3 sorry-free helpers
(`covarianceMatrix` def + `_isHermitian` + `_posSemidef`), iter 3
wrote 2 more (pullback def + `IsProbabilityMeasure` instance), iter
4 wrote one more (`covarianceMatrix_quadratic_eq`) and only THEN
attempted the closure. The closure itself was ~80 LOC of `rw` chains
through the named helpers. The pattern: build the bridge surface
first, drop the closure into the bridge.

**Didn't work first try:** closure attempts had three Lean-syntactic
issues:

1. `open Matrix in /-- doc -/` doesn't parse — docstrings need to
   immediately precede a declaration; `open … in` is itself a
   prefix that takes the place of the declaration. Solution: put
   `open Matrix in` BEFORE the docstring.
2. `*ᵥ` (Matrix.mulVec) is a scoped notation in the `Matrix`
   namespace; my proof of placeholder_unconditional wasn't inside
   `open Matrix`. Solution: `open Matrix in theorem …`.
3. `le_or_lt` was renamed to `le_or_gt` in current Mathlib.
   Solution: update the name.

**Worked:** the lifted-vector quadratic-form pattern. For any
orthonormal basis `b : OrthonormalBasis ι ℝ H` and operator
`cov : H →L[ℝ] H`, the matrix quadratic form on `x : ι → ℝ` equals
the operator quadratic form on the lifted vector `v := ∑ x_i • b_i`.
This single identity unlocked both `covarianceMatrix_posSemidef`
(PSD ↔ operator-PSD) and the closure step (matrix-quadratic in the
charFun_multivariateGaussian = operator-quadratic in our target).

## Proof patterns discovered

**Pattern: matrix-of-operator IsHermitian + PosSemidef bridge.** For
any operator `cov : H →L[ℝ] H` with structural data
`(_hpos, _hsym)` and any orthonormal basis `b`, the matrix
`M i j = ⟪b i, cov (b j)⟫` is Hermitian (uses `_hsym + real_inner_comm
+ Matrix.IsHermitian.ext`) and PosSemidef (uses
`PosSemidef.of_dotProduct_mulVec_nonneg` + lifted vector
`v = ∑ x_i • b_i`). The lifted-vector reduction also extracts the
quadratic-equality lemma `covarianceMatrix_quadratic_eq`. This pattern
generalises any operator-to-matrix translation in finite-dim Hilbert
space.

**Pattern: pullback Gaussian via orthonormal-basis isometry.** Given
a finite-dim Hilbert `H` with `[BorelSpace H]` and an orthonormal
basis `b`, the pullback
`(multivariateGaussian m S).map b.repr.symm : Measure H` realises a
Gaussian on `H` with prescribed mean (translated through `b.repr`)
and covariance (translated to a PSD matrix via the matrix bridge
above). `IsProbabilityMeasure` follows from
`Measure.isProbabilityMeasure_map` (basis isometry is continuous,
hence ae-measurable).

**Pattern: charFun closure via integral_map + isometry inner-product
flip.** `charFun ((μ.map L) ξ) = charFun μ (L.symm ξ)` for a
LinearIsometryEquiv `L`, computed via `MeasureTheory.integral_map`
plus `LinearIsometryEquiv.inner_map_eq_flip` (the integrand inner
product flips through the isometry to the symmetric position). Applied
to our setup: `charFun μ_H ξ = charFun (multivariateGaussian m S)
(b.repr ξ)`, which closes via the Mathlib closed form
`charFun_multivariateGaussian` plus inner-product translations
(`LinearIsometryEquiv.inner_map_map`).

**Pattern: PL approximation of `y²` via knot-pair ReLU encoding.**
Each knot pair `relu(x − cM) + relu(−x − cM) = relu(|x| − cM)`
collapses to a single piecewise-linear segment. `_k1` uses one knot
(the origin → `M·|x|`); `_k2` adds one more (at `M/2` → 4 hidden
units, error `M²/16`); `_k3` would add two more (at `M/4` and `3M/4`
→ 8 units, error `M²/64`); etc. The error on each segment of length
`h` is bounded by the AM-GM identity `a · b ≤ ((a+b)/2)²` applied to
the per-segment factorisation `(M/2 · |x| − x²) = |x|·(M/2 − |x|)` or
`((|x| − M/2)·(M − |x|))`. This pattern generalises but each `_kN`
is bespoke-bounded; the GENERAL 2-layer encoding requires a Mathlib-
side PL-to-MLP lemma not yet present.

## Difficulty calibration

* `theorem GaussianCharFunctionHolds.placeholder_unconditional`:
  briefing rated unknown, actually MEDIUM-HARD (~250 LOC, 4
  iterations). Mathlib infrastructure (`multivariateGaussian` +
  `charFun_multivariateGaussian` + `OrthonormalBasis` + `Measure.map`
  + `LinearIsometryEquiv.inner_map_*`) made the bridge mechanical
  once the decomposition was identified. The hard part was
  identifying the decomposition; the closure itself was ~80 LOC of
  rewrite chains.
* `theorem KraftInequalityHolds.placeholder_unconditional`: rated unknown, actually FALSE STATEMENT — the hypothesis is too weak
  to derive the conclusion. Verified by counterexample at iter 1.
* `theorem truncation_eigenvalue_upper_bound_unconditional`: rated hard, actually VACUOUS — `∃ lam, lam = X` is trivially provable.
  Statement needs reformulation, not proof effort.
* `theorem clebschGordanDecomp_unconditional`: rated unknown, actually ARCHITECTURE-BLOCKED — opaque type cannot be inhabited
  without SU(2)-rep infrastructure.
* `theorem relu_squaring_of_yarotsky`: rated unknown for general case, actually MEDIUM (~150–300 LOC) for general; partial
  retirements `_kN` are each ~100–200 LOC.

## Literature

* Yarotsky, *Neural Networks* 94 (2017) 103–114, Proposition 2 —
  the deep ReLU approximation of `y²`. Already closed in PhysProof
  as `relu_squaring_of_yarotsky_deep`; iter 6's `_k2` is the
  partial-retirement of the 2-layer (single-hidden-layer) form for
  `k = 2`.
* Bogachev, *Gaussian Measures* (AMS Surveys, 1998) — Ch. 2
  characteristic-function identity for Gaussian measures on Hilbert
  space. Closure via Mathlib's
  `ProbabilityTheory.charFun_multivariateGaussian` (the finite-dim
  multivariate analogue) plus the orthonormal-basis bridge.
* Reed & Simon Vol IV, Thm XIII.1; Bhatia *Matrix Analysis* Thm
  III.1.2 — Courant-Fischer min-max for general `k`. Mathlib has the
  smallest- and largest-eigenvalue cases but not arbitrary-`k`.
  Relevant for `truncation_eigenvalue_upper_bound_unconditional` if
  the statement gets reformulated.
* Hall, *Lie Groups, Lie Algebras, and Representations* Thm 4.18 —
  SU(2) Clebsch-Gordan decomposition. The opaque-type
  `ClebschGordanEquivariantIso` keys the gap to this Mathlib-absent
  infrastructure.

## Formalization insights

**(a) What Lean forced us to be more precise about:** the
inner-product flip identity for `LinearIsometryEquiv`. In math
prose, "by isometry" or "by orthogonality" suffices; in Lean we need
the named lemma `LinearIsometryEquiv.inner_map_eq_flip` or
`.inner_map_map` and care about the *direction* of the flip
(`⟪f x, y⟫ = ⟪x, f.symm y⟫` versus `⟪f x, f y⟫ = ⟪x, y⟫`). The
charFun closure used both — the FLIP variant for the integrand
substitution (`y` becomes `b.repr ξ`), the SELF variant for the
mean inner-product translation (`⟪b.repr ξ, b.repr mean⟫ =
⟪ξ, mean⟫`). The two are dual but not interchangeable.

**(b) Surprising / revealing:** the matrix-quadratic = operator-
quadratic identity (`covarianceMatrix_quadratic_eq`) is one
identity that lives at the bridge between two notational worlds —
"Mathlib matrix world" with `star x ⬝ᵥ M *ᵥ x` versus "operator
world" with `⟪v, cov v⟫`. Once extracted as a named lemma, it gets
re-used for both PSD (with `x : ι → ℝ` arbitrary) and the closure
(with `x = b.repr ξ` so that `b.sum_repr` collapses the lifted `v`
back to `ξ`). This kind of *bridge lemma reuse* is one of the
quieter wins of the structural decomposition pattern — write the
bridge once, use it twice.

**(c) Stage-0 verification findings**: 3 of 4 remaining attackable
targets had **statement-level issues** that need reformulation, not
proof effort. The KraftIneq hypothesis is too weak (provably false
statement); the truncation_eigenvalue conclusion is vacuous (`∃ lam,
lam = X`); the Clebsch target is keyed to an opaque type that
cannot be inhabited. Per CLAUDE.md anti-fraud rules, none of these
should be closed via trivial witnesses or vacuous proofs. The
pattern is consistent with the Statement Verification Protocol's
12 % rate observation (sessions 148–153) — when 3/4 of a sample of
"attackable" sorrys turn out to be statement-level issues, the
pool's effective attackable rate is ~25 %, not 100 %. This is data
for future briefing prioritisation.

## In plain language
This session builds a bell-shaped cloud of probability (a Gaussian) sitting in a many-directioned space, pinned down by its center point and by how it stretches and tilts along each direction. The catch: the off-the-shelf cloud-builder only accepts that stretch-and-tilt shape written out as a spreadsheet grid of numbers, but here it arrives as an abstract stretching machine. The work is laying down a set of perpendicular measuring rulers (an orthonormal basis), reading the machine's stretch along each pair of rulers to fill in the spreadsheet, building the cloud from that grid, and then confirming the cloud's numerical fingerprint (its characteristic function) matches the expected closed-form formula — the same rulers get read once to build and once to check.
Analogy confidence: 80/100

## How this connects to the mass gap

GaussianCharFunctionHolds is on the constructive QFT path. The
Yang-Mills Euclidean path integral is formally a Gaussian measure
`exp(−S_0[φ]) Dφ` with covariance `(−Δ + m²)⁻¹` perturbed by the
interaction term. Making this rigorous on infinite-dimensional
function spaces requires Bogachev's Kolmogorov-extension Thm
2.2.4 + the characteristic-function uniqueness lemma; this session's
finite-dim closure is the BASE CASE of that ladder. The Cameron-
Martin theorem (`cameron_martin_withDensity`, still open, the only
remaining open sorry on this file's spec) keys to the next rung.

The neural-approximation work (`relu_squaring_of_yarotsky_k2`) plays
into the IT-FROM-BIT side: a verified ReLU MLP that approximates
`y²` to controllable error is the building block for `IBP` (interval
bound propagation) on continuous Hamiltonian spectral gaps via the
NeuralGapDetection theorem (`neural_extends_bf_gap_detection`). The
deep form is closed; the 2-layer partial retirements are the
explicit-architecture instances showing the same content in a
narrower-but-wider MLP. They aren't on the YM critical path but
they ARE on the "discrete BF gap detection extends to continuous
spectral gap detection" reasoning chain.

The NeuralGapDetection migration (iter 1) shrunk the live
`hermitian_eigenvalues₀_continuous` axiom dependency from the full
`∀ k` form to the single `n − 2` mid-index slice. This is the s345
Stream B carry-forward: the smallest-eigenvalue continuity (s344)
is now PROVEN sorry-free, so consumers shouldn't depend on the
axiom for that slice. The active-surface shrinkage matches the
session-346-iter-13 small-`n` case-split programme — same axiom,
smaller dependency graph.

## What should happen next

Iter 7+ candidates after this session ends:

1. **`relu_squaring_of_yarotsky_k3`** — natural next partial
   retirement, 8-hidden-unit MLP, error `M²/64`. Following the same
   template as `_k2` with 2 more knot pairs. ~200 LOC.

2. **General PL-to-2-layer encoding lemma** — a Mathlib-targeted
   utility theorem: any continuous piecewise-linear function on
   `[a, b]` with `n` breakpoints can be exactly represented as a
   2-layer ReLU MLP with `O(n)` hidden units. This unlocks
   `relu_squaring_of_yarotsky` (the main target) in one stroke, plus
   any future PL-encoding need. ~200–300 LOC.

3. **Statement reformulation pass** for the 3 stage-0 findings
   (KraftIneq false hypothesis, truncation vacuous existential,
   Clebsch opaque type). Each requires editing the theorem statement
   to bind/strengthen the open variable; PR-grade work, not
   autonomous-loop work.

4. **Mathlib PR draft** for the matrix-of-operator IsHermitian +
   PosSemidef bridge (the iter-2 covarianceMatrix triple). Reusable
   utility; not PhysProof-specific.

5. **Cosmology_gravity benchmark extension** (Play 2 from briefing):
   smallest non-`other` domain at 20 experiments. Adding 3–5 more
   would balance the empirical-grounding heatmap.
