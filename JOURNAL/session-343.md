# Session 343 — 2026-04-28

## Goal

Mischa override of LAND regime: *"make session && construct, eval, prove the
last remaining Mathlib blockers."* The session 342 work (proof of
`stepFun_tendsto_continuous_of_finite_borel_measure`, the continuous-f variant
of the s342-discovered-false `stepFun_tendsto_ae_of_finite_borel_measure`
axiom) had laid the measure-theoretic groundwork. The natural next step:
extract its sectoral consequence at the Hilbert-space level — a
**continuous-f variant of `weighted_stepFun_L2_convergence`** that retires the
continuous slice of that axiom directly (no measure-theoretic plumbing
needed, purely Heine-Cantor + Pythagorean orthogonality + Bessel).

**Outcome:** `weighted_stepFun_L2_convergence_continuous` proved (213-line
body, 32-line docstring; `#print axioms` shows pure kernel deps
`[propext, Classical.choice, Quot.sound]`). The axiom-discharge audit
confirms genuine work — the new theorem does NOT depend on
`weighted_stepFun_L2_convergence` or `stepFun_tendsto_ae_of_finite_borel_measure`.

## What we proved

**`weighted_stepFun_L2_convergence_continuous`** (PVMIntegration.lean:1893,
session 343) — for any continuous bounded `f : ℝ → ℂ` and PVM `E` with
`y = E([-N, N))y`:

```
∀ ε > 0, ∃ K : ℕ, ∀ n ≥ K, ∀ m ≥ n, N ≤ n →
Σ_k ‖f(val_k) - stepFun(f,n)(val_k)‖² · ‖proj(I_m(val_k))y‖² < ε
```

Same conclusion as the existing axiom `weighted_stepFun_L2_convergence`
(session 253), but `(hfc : Continuous f)` replaces `(hf_meas : Measurable f)`.

**Proof strategy.** Mirrors the m≥n branch of `cauchySeq_stepApprox_fixed`
(PVMIntegration.lean:1428–1652). Heine-Cantor uniform continuity on
`Icc(-N, N)` gives `δ` for `√ε / (‖y‖ + 1)`; pick `K` with `1/2^K < δ`.
For `n ≥ K`, every active dyadic cell `I_k^m ⊆ [-N, N]`, its left endpoint
`val` is within `1/2^n` of the snapped `val₂ = ⌊val·2^n⌋/2^n`, so
`‖f(val) - f(val₂)‖ < √ε/(‖y‖ + 1)`. Bessel:
`Σ_k ‖proj(I_k^m)y‖² ≤ ‖y‖²`. Combine:
`Σ ≤ (√ε/(‖y‖+1))² · ‖y‖² = ε · ‖y‖² / (‖y‖+1)² < ε`.

## What this retires (and what it doesn't)

**Retires.** The continuous-f slice of `weighted_stepFun_L2_convergence`'s
intended content. Any caller passing a `Continuous f` can now route through
the proved theorem instead of the axiom. The structural refactor of
downstream callers (`cauchySeq_stepApprox_measurable*`,
`stepApprox_convergence`, `norm_integralBounded_le`) from `Measurable f`
to `Continuous f` is s342-noted future work, but the *theorem* enabling
that refactor is now available.

**Doesn't retire.** The axiom itself remains, because the spectral
cluster's product structure (`prodInd f g n` = indicator of
`{‖f t‖ ≤ n ∧ ‖g t‖ ≤ n}`) genuinely requires the measurable case.
`prodInd` is a non-continuous indicator built from `f`, `g`. So Heine-Cantor
cannot discharge the full axiom; the measurable-f path is structurally
load-bearing for SpectralTheorem's product factorization.

## What we advanced but didn't complete

**Hermitian smallest-eigenvalue continuity** (`hermitian_eigenvalues₀_continuous`).
Statement Verification (parallel agent, ×8 use sites) confirmed ATTACKABLE
for the smallest case `k = ⟨n - 1, _⟩` (antitone-sorted). Strategy: prove
`eigenvalues₀_last = ⨅ rayleigh` (bridge lemma, no Mathlib equivalent),
combine with Berge-style continuity of parametric inf over compact unit
sphere. Worktree-isolated agent dispatched, ran ~28 minutes (238k tokens).

**Outcome: structural decomposition produced, sub-proofs are next-session
targets.** The agent landed a `hermitian_smallest_eigenvalue_continuous`
main theorem whose body is sorry-free and compositional, but routed to
THREE named sub-lemmas each containing a `sorry` with explicit Mathlib
referents. NOT integrated — adding three sorrys (with sub-200k-token
per-target effort each) would violate the Effort Protocol's per-target
minimum. The decomposition itself is valuable as research:

- **Lemma A** (`hermitian_eigenvalues₀_last_eq_iInf_rayleigh`):
  the smallest matrix eigenvalue equals `iInf` of the Rayleigh quotient
  over the unit sphere. The agent attempted the proof, made progress on
  the `≤` direction (via antitonicity + `exists_eigenvalues_eq`), then
  hit the `≥` direction obstacle: connecting `Matrix.IsHermitian.eigenvalues₀`
  to `LinearMap.IsSymmetric.eigenvalues` via the matrix-side
  `eigenvectorBasis` (which is reindexed through `Fintype.equivOfCardEq`).
  Mathlib v4.30.0-rc1 lacks `Matrix.IsHermitian.apply_eigenvectorBasis`
  in `EuclideanSpace`-friendly form. Estimated 80-150 LOC if Mathlib's
  matrix-eigenvector-basis lemmas were in the right form; ~200+ LOC as
  currently stated.

- **Lemma B** (`continuous_iInf_sphere_of_jointly_continuous`):
  Berge's maximum theorem on the unit sphere. Mathlib has
  `IsCompact.exists_isMinOn` (`Topology/Order/Compact.lean:228`) but
  no parametric version for jointly-continuous functions over a
  compact set. ~80-150 LOC. **Named Mathlib gap.**

- **Lemma C** (`iInf_sphere_eq_iInf_nonzero_rayleigh`):
  bridge from `iInf rayleigh` over the sphere to `iInf rayleigh` over
  `{x ≠ 0}` via `iInf_rayleigh_eq_iInf_rayleigh_sphere` (Rayleigh.lean:105).
  Requires converting `Matrix.toEuclideanLin A : LinearMap` to
  `ContinuousLinearMap` (the Mathlib lemma is for `E →L[ℝ] E`).
  ~30-50 LOC, mostly mechanical.

**The 40-line joint-continuity sub-proof** (proving
`Continuous (Function.uncurry f)` for `f p x = re ⟨(toEuclideanLin p.1) x, x⟩`)
WAS proved fully — composing matrix entry continuity, `Continuous.matrix_mulVec`,
and `continuous_inner`. This piece is reusable.

**Second-smallest case** (`k = ⟨n-2, _⟩`, the other index
`spectralGapMatrix_continuous` consumes) genuinely Mathlib-blocked —
requires Courant-Fischer min-max with subspace constraints, not yet
wired in Mathlib v4.30. So even with Lemmas A+B+C closed, the original
axiom would need to be split into "smallest" (provable) and
"second-smallest" (still axiom).

## What worked / what didn't

**What worked.** Statement Verification BEFORE proof attempt (s342 lesson)
caught two over-eager candidates: `multivariate_UAT_relu_mlp_certified`
(true but Stone-Weierstrass-deep, multi-session) and `jost_cpt_theorem`
(Clay-class). The agent's verdict on `TruncationEigenvalueUpperBoundHolds.placeholder`
("opaque target — no defining equation, vacuously closeable in spirit")
prevented attacking it as written; the right move is restatement first.

**What worked technically.** The continuous-f variant proof was extracted
cleanly from `cauchySeq_stepApprox_fixed`'s m≥n branch — same Pythagorean
+ Bessel + uniform-continuity skeleton. The choice `δ = √ε/(‖y‖+1)` (versus
the original `ε/(‖y‖+1)`) gave the L²-form bound directly, no
post-Pythagorean conversion.

**What didn't.** The structural-fraud worry: I initially feared the axiom
might be FALSE in general (analogous to s342's discovery that the
underlying `_ae_` axiom is false). Counterexample analysis showed the
Riemann sum form is *less fragile* than the pointwise form — the dyadic
sampling artifact that breaks pointwise convergence (f = 1_{ℚ_2}) doesn't
break the Riemann sum (which evaluates at dyadic points where f and
stepFun agree). But for atomic PVMs with f = 1_{0}, the Riemann sum
*can* fail to converge to 0. So the measurable-f axiom remains genuinely
suspect — but the continuous case is unconditionally provable, which is
the work this session lands.

## Proof patterns discovered

**Pattern: continuous-variant extraction from CauchySeq proofs.** The
existing `cauchySeq_stepApprox_fixed` proves `‖Σ coeff_k • pv_k‖ < ε` for
continuous f. The intermediate Pythagorean bound
`Σ ‖coeff_k‖² · ‖pv_k‖² ≤ (ε/(‖y‖+1))² · ‖y‖²` IS the L²-form claim of
`weighted_stepFun_L2_convergence`. So:

> A CauchySeq proof for inner-product-space sums is a *more general
> theorem than it states*. The Pythagorean bound is the L² convergence
> rate; the norm bound is its square root. Continuous-variant axioms
> claiming the Pythagorean form can be discharged by the same proof
> with rescaled δ (use `√ε/(‖y‖+1)` instead of `ε/(‖y‖+1)`).

This pattern likely applies to other PhysProof Mathlib-debt axioms whose
content is "L² convergence of a Riemann sum approximation" — surface-level
Cauchy proofs may already contain the L² rate.

## Difficulty calibration

- `weighted_stepFun_L2_convergence_continuous`: rated MEDIUM (~150 LOC), actual MEDIUM (213 LOC + 32-line docstring, ~12 minutes agent execution
  including build). Calibration accurate.
- `hermitian_eigenvalues₀_continuous` (smallest case): rated HARD
  (~300-450 LOC, bridge lemma + Berge), pending agent results.
- The Statement Verification phase: rated EASY (5 axioms, 5 minutes each), actual EASY (parallel agent, ~77 seconds total). Calibration accurate.

## Literature

- **Reed & Simon Vol. I**, Theorem VII.2 (spectral integral convergence) —
  the moral content of `weighted_stepFun_L2_convergence`'s conclusion.
- **Rudin, *Real & Complex Analysis*, 3rd ed., §6** (dominated convergence) —
  the proof technique the measurable-f case would need.
- **Bogachev, *Measure Theory* Vol. II §5.8** (differentiation of measures
  and convergence along refining partitions) — the Mathlib-debt for the
  measurable case.
- **Heine 1872 / Cantor 1880** (uniform continuity on compact sets) — the
  PROVEN technique for the continuous case.

The continuous-f variant uses ONLY 19th-century real analysis. The
measurable-f case requires 20th-century measure theory infrastructure
(martingales, Vitali families, Doob's theorem) that Mathlib doesn't fully
host yet — and even when it does, the original axiom may need restating
to avoid the s342-found counterexample.

## In plain language
Imagine tracing a smooth, gently-curving ramp with a staircase built of ever-narrower steps. Because the ramp never jumps and only runs across a fenced-in stretch, you can always pick a single step-width small enough that every step-top hugs the ramp to within a hair — the same tightness holds everywhere at once, not just in patches. This session proves that when you square each little step-vs-ramp gap and add them all up, weighting each by how much 'stuff' rests on that step (with the total stuff capped), the whole mismatch drops below any tolerance you name once the steps get fine enough — and it does so using only 19th-century calculus, no heavier measure-theory machinery. The catch (left open) is that the trick relies on the ramp being smooth; a curve with a sudden jump would still need the heavier tools.
Analogy confidence: 83/100

## What should happen next

If the eigenvalue agent succeeds, integrate + commit. Otherwise, document
the obstruction (specific Lean errors, Mathlib gaps) and route into next
session's planning. Other candidates surveyed but deferred:
`multivariate_UAT_relu_mlp_certified` (Stone-Weierstrass chain, multi-session),
`jost_cpt_theorem` (Clay-class, edge-of-the-wedge),
`TruncationEigenvalueUpperBoundHolds.placeholder` (needs opaque-target
restatement first — current form is vacuously closeable).
