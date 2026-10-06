/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The clamp-based unbounded functional calculus (ST-A7 path-(b) Stage 2, s731)

The big prize of the ST-A7 path-(b) program
(`META/st-a7-path-b-program-2026-07-23.md`): an unbounded functional
calculus for the identity symbol built ENTIRELY on the axiom-free
continuous route, as an ADDITIVE parallel construction — the measurable
`integralBounded` / `integralUnbounded` / `Represents` (the last deleted s905) chain is never
touched, redefined, or referenced by any statement in this file.

**The clamp symbol.** `clampId N : t ↦ max (−N) (min N t)` (real-cast to
ℂ) is bounded by `N`, globally CONTINUOUS — so the axiom-free
`integralBoundedContinuous` applies — and exactly the identity on
`[−N, N]`. Where the measurable calculus truncates (`truncFun idℂ n`,
discontinuous at `±n`), the clamp calculus saturates; continuity is what
buys freedom from BOTH projection-valued-measure axioms (both kernel-refuted; .refuted-axioms.json):

* `weighted_stepFun_L2_convergence` (the measurable-symbol L² step-
  convergence axiom) — avoided because every bounded integral formed here
  is `integralBoundedContinuous`, whose convergence is Heine–Cantor.
* `integralBounded_indicatorBdd_tendsto_axiom` (PVM σ-additivity for the
  indicator density leg; deleted s905) — avoided because the dense-domain argument is
  replaced by window projections: `tendsto_proj_Ico_to_id` (σ-additivity,
  proved in-house) + the s730 windowed uniform bound.

**What breaks vs the truncation route, and what replaces it** (the bank's
break/survive table, verified at land time):

* Exact Pythagoras (`conj_truncFun_mul_eq`) FAILS for clamps:
  `clamp_n · clamp_m ≠ clamp_n²` on `|t| > n`. It SURVIVES AS INEQUALITY —
  pointwise `clamp_n · (clamp_m − clamp_n) ≥ 0` for `n ≤ m` (same sign,
  `|clamp_m| ≥ |clamp_n|`), so by the s730 positivity lemma
  `Re⟪T_n x, T_m x⟫ ≥ ‖T_n x‖²`, hence
  `‖T_m x − T_n x‖² ≤ ‖T_m x‖² − ‖T_n x‖²`: the norm-squares are monotone,
  bounded on the domain, therefore Cauchy (`cauchySeq_clampIntegrals`).
* The indicatorBdd density leg DIES (`_comp` needs both factors
  continuous; the indicator is not). REPLACEMENT: for any `x` and window
  `N`, the projected vector `E([−N,N)) x` lies in the clamp domain
  because on the window every `clampId n` is uniformly bounded by `N + 1`
  INDEPENDENT of `n` (`‖clampId n t‖ ≤ |t|`), and
  `E([−N,N)) x → x` by `tendsto_proj_Ico_to_id`. No indicator symbol, no
  σ-additivity axiom.
* The `integralLinearMap` limit algebra and the s726 characterization-
  lemma pattern survive verbatim (`clampLinearMap`, `mem_clampDomain_iff`,
  `clampedIntegralUnbounded_apply_eq_of_tendsto`).

**Certificates.** Every declaration in this file is pinned free of BOTH
axioms in `PVMIntegrationAxiomAudit.lean` — the second via the
suffix-matching pin (the axiom is `private` in PVMIntegration, invisible
to cross-module name resolution) with a positive-control line so the pins
cannot rot silently.

Charter Layer 1 — unbounded-operator spectral theory, in-house QFT
construction (Yang-Mills charter §1). No axiom introduced, no sorry.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics I*, VIII.3 —
  the unbounded functional calculus via bounded approximants (the
  classical treatment uses truncations; clamps are the continuous
  variant with the same monotone-norm skeleton).
* Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
  Thm 5.9 — construction of `∫ f dE` for unbounded `f` from its bounded
  cutoffs; Prop 4.23 for the bounded-transform (Cayley/clamp) idea.
* Conway, *A Course in Functional Analysis*, X.4.
-/

/- @dashboard
id: clamped_integral
label: Clamp-based unbounded calculus (ClampedIntegral)
phase: 1
difficulty: hard
blocks:
blockedBy:
desc: Builds an unbounded functional calculus for the identity symbol entirely on the axiom-free continuous route — clamp symbols clampId N (continuous saturation, not discontinuous truncation), clamped integrals, a monotone-inequality Cauchy leg (cauchySeq_clampIntegrals), a dense clamp domain via window projections, and the operator clampedIntegralUnbounded — plus the RepresentsC predicate. Since s771 (approved prop-2026-07-27-001) also the home of the repaired two-field SpectralMeasure and JointSpectralMeasure (represents : PVMRepresentsC ties pvm to the operator; per-component marginalPVM ties for the joint) plus HasMassGap, moved here from PVMIntegration because the tie needs clampedIntegralUnbounded in scope. s797 (2026-08-06 audit P0): SpectralMeasure/JointSpectralMeasure/HasMassGap are now the LEGACY all-sets grade — CH-unsatisfiable at continuous spectrum (s733 Banach-Kuratowski) — retained for the clamp-road witnesses; the flagship Clay predicate and WightmanTheory ride the Borel-grade successors SpectralMeasureB/JointSpectralMeasureB/HasMassGapB (BorelSpectralMeasure.lean).
relevance: ST-A7 path-(b) Stage 2 (s731) + Stage 3 predicate (s732) of the general-case spectral program: because clampId N is globally continuous, every bounded approximant rides integralBoundedContinuous (Heine-Cantor), avoiding BOTH PVM axioms, both kernel-refuted (.refuted-axioms.json) — weighted_stepFun_L2_convergence (live; migration road-001) and the indicator σ-additivity axiom (deleted s905), whose density leg is replaced by window projections E([-N,N))x with a level-uniform bound. Exact Pythagoras fails for clamps and survives as an inequality, which is all the Cauchy argument needs. Every public declaration is pinned axiom-free in PVMIntegrationAxiomAudit.lean (the one private arithmetic helper is inaccessible cross-module and rides its pinned consumers).
ref: PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean, PhysProof/Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean, PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean, META/st-a7-path-b-program-2026-07-23.md
integrity: 100
findings: 0
contagion: 0
links:
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Thm 5.8 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Westerbaan 2020: The Functional Calculus Approach to the Spectral Theorem | https://arxiv.org/abs/2003.06130 | paper
  - Unbounded operator (Wikipedia) | https://en.wikipedia.org/wiki/Unbounded_operator | wiki
---
# The clamp-based unbounded functional calculus

An additive parallel to the measurable `integralUnbounded` chain (deleted s905): `∫ t dE` built from the
continuous clamp symbols `clampId N = max(-N, min(N, t))`, whose bounded integrals are
Heine-Cantor convergent — no measurable-symbol axiom, no indicator σ-additivity axiom.
Headline results: the surviving Pythagoras inequality, the axiom-free Cauchy leg, density
of the clamp domain via window projections, and the `RepresentsC` spectral-representation
predicate. Sorry-free; declares no axiom; every public declaration certified free of both PVM
axioms (kernel-refuted; .refuted-axioms.json) in PVMIntegrationAxiomAudit.lean.
-/
/- PLAIN
To measure an unlimited quantity with a family of limited gauges, each gauge here **saturates** - pegs its needle at its maximum - rather than snapping to zero when overloaded, and that smooth pegging is what lets the whole construction run on machinery with nothing unproven inside. Readings from successively larger gauges only grow, and wherever they stay bounded they settle to a definite value: that limit is the unbounded measurement.
confidence: 80
breaks: the readings that grow are norms of vector-valued approximants, and settling is Cauchy convergence in a Hilbert space, not a needle coming to rest
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="66" x2="74" y2="66" stroke="var(--text3)"/>
  <path d="M10 62 h8 v-8 h8 v-8 h8 v-8 h8 v-8 h8" stroke="var(--text2)"/>
  <line x1="8" y1="30" x2="74" y2="30" stroke="var(--amber)" stroke-width="2"/>
  <path d="M50 30 h20" stroke="var(--green)" stroke-width="2.4"/>
  <text x="10" y="24" font-size="7" fill="var(--amber)" stroke="none">clamp height n</text>
  <text x="10" y="76" font-size="7" fill="var(--text3)" stroke="none">stairs stop rising, integral stays finite</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open Filter MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace ProjectionValuedMeasure

/-! ### Leg 1: the clamp symbol `clampId` and its pointwise facts -/

/-- **The clamp symbol at level `N`**: `t ↦ max (−N) (min N t)`, real-cast
to ℂ. Bounded by `N` (`norm_clampId_le`), continuous (`clampId_continuous`),
and exactly the identity on `[−N, N]` (`clampId_of_abs_le`). The
continuous replacement for the measurable truncation `truncFun idℂ N`:
where the truncation cuts to `0` outside the window (discontinuously, at
`±N`), the clamp saturates at `±N` (continuously). -/
def clampId (N : ℕ) : ℝ → ℂ :=
  fun t => ((max (-(N : ℝ)) (min (N : ℝ) t) : ℝ) : ℂ)

/-- The clamp symbol is continuous — `max`/`min` of continuous functions,
composed with the real-to-complex embedding. This is the property that
routes every `clampIntegral` through the axiom-free
`integralBoundedContinuous`. -/
theorem clampId_continuous (N : ℕ) : Continuous (clampId N) := by
  unfold clampId
  exact Complex.continuous_ofReal.comp
    (continuous_const.max (continuous_const.min continuous_id))

/-- The clamp symbol is bounded by its level: `‖clampId N t‖ ≤ N`.
(At `N = 0` the clamp is identically `0` and the bound is an equality.) -/
theorem norm_clampId_le (N : ℕ) (t : ℝ) : ‖clampId N t‖ ≤ (N : ℝ) := by
  unfold clampId
  rw [Complex.norm_real, Real.norm_eq_abs, abs_le]
  exact ⟨le_max_left _ _,
    max_le (neg_le_self (Nat.cast_nonneg N)) (min_le_left _ _)⟩

/-- Packaged boundedness witness for `clampId N`, in the exact shape
`integralBoundedContinuous` consumes. Named (rather than inlined as
`⟨N, norm_clampId_le N⟩` at every use site) so that all occurrences of
the witness are syntactically identical — `rw` against the continuous
*-algebra lemmas then never depends on proof-irrelevance unification. -/
theorem clampId_bdd (N : ℕ) : ∃ (C : ℝ), ∀ (t : ℝ), ‖clampId N t‖ ≤ C :=
  ⟨(N : ℝ), norm_clampId_le N⟩

/-- The clamp never increases magnitude: `‖clampId N t‖ ≤ |t|`. This is
the uniformity engine of the replacement density leg: on a window
`[−N, N)` EVERY clamp level `n` obeys the same bound `N`, independent
of `n`. -/
theorem norm_clampId_le_abs (N : ℕ) (t : ℝ) : ‖clampId N t‖ ≤ |t| := by
  unfold clampId
  rw [Complex.norm_real, Real.norm_eq_abs, abs_le]
  constructor
  · rcases le_or_gt 0 t with ht | ht
    · exact le_trans (neg_nonpos.mpr (abs_nonneg t))
        (le_trans (le_min (Nat.cast_nonneg N) ht) (le_max_right _ _))
    · have habs : -|t| = t := by rw [abs_of_neg ht, neg_neg]
      rw [habs]
      exact le_trans (le_min (le_trans ht.le (Nat.cast_nonneg N)) le_rfl)
        (le_max_right _ _)
  · exact max_le (le_trans (neg_nonpos.mpr (Nat.cast_nonneg N)) (abs_nonneg t))
      (le_trans (min_le_right _ _) (le_abs_self t))

/-- On the window `|t| ≤ N` the clamp IS the identity symbol:
`clampId N t = t`. The exactness that makes the clamp calculus recover
the identity symbol in the limit (Stage 3's `RepresentsC` leg). -/
theorem clampId_of_abs_le (N : ℕ) {t : ℝ} (ht : |t| ≤ (N : ℝ)) :
    clampId N t = (t : ℂ) := by
  obtain ⟨h1, h2⟩ := abs_le.mp ht
  unfold clampId
  rw [min_eq_right h2, max_eq_right h1]

/-- **The clamp deficit never exceeds the symbol**: `‖t − clampId N t‖ ≤ |t|`.
The clamp moves `t` toward zero without overshooting — for `t ≥ 0` the
deficit `t − min N t` lies in `[0, t]`; for `t < 0` the deficit
`t − max (−N) t` lies in `[t, 0]`. This is the boundedness engine of the
Stage-3 division-form deficit symbol
`(t − clampId N t)/t` (`DiagonalRepresents.lean`): the quotient is bounded
by `1` wherever it is nonzero. -/
theorem norm_sub_clampId_le_abs (N : ℕ) (t : ℝ) :
    ‖(t : ℂ) - clampId N t‖ ≤ |t| := by
  unfold clampId
  rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs, abs_le]
  rcases le_or_gt 0 t with ht | ht
  · have hcl : max (-(N : ℝ)) (min (N : ℝ) t) = min (N : ℝ) t :=
      max_eq_right (le_min (neg_le_self (Nat.cast_nonneg N))
        (le_trans (neg_nonpos.mpr (Nat.cast_nonneg N)) ht))
    rw [hcl, abs_of_nonneg ht]
    have h1 : min (N : ℝ) t ≤ t := min_le_right _ _
    have h2 : (0 : ℝ) ≤ min (N : ℝ) t := le_min (Nat.cast_nonneg N) ht
    constructor <;> linarith
  · have hmin : min (N : ℝ) t = t :=
      min_eq_right (le_trans ht.le (Nat.cast_nonneg N))
    rw [hmin, abs_of_neg ht]
    have h1 : t ≤ max (-(N : ℝ)) t := le_max_right _ _
    have h2 : max (-(N : ℝ)) t ≤ 0 :=
      max_le (neg_nonpos.mpr (Nat.cast_nonneg N)) ht.le
    constructor <;> linarith

/-- Real-side core of the clamp ordering facts, both branches of the
break/survive table's sign analysis in one place: for `n ≤ m` the two
clamp values have the same sign with `|clamp_n| ≤ |clamp_m|`, so their
product is nonnegative and dominates `clamp_n²`.

Case `t ≥ 0`: both clamps are `min · t ∈ [0, t]`, monotone in the level.
Case `t < 0`: both clamps are `max (−·) t ∈ [t, 0]`, antitone in the
level; the product of two nonpositives is nonnegative. -/
private theorem clamp_core_facts (n m : ℕ) (hnm : n ≤ m) (t : ℝ) :
    0 ≤ max (-(n : ℝ)) (min (n : ℝ) t) * max (-(m : ℝ)) (min (m : ℝ) t) ∧
      max (-(n : ℝ)) (min (n : ℝ) t) * max (-(n : ℝ)) (min (n : ℝ) t) ≤
        max (-(n : ℝ)) (min (n : ℝ) t) * max (-(m : ℝ)) (min (m : ℝ) t) := by
  rcases le_or_gt 0 t with ht | ht
  · -- t ≥ 0: clamps are `min k t ≥ 0`, monotone in the level k.
    have hn : max (-(n : ℝ)) (min (n : ℝ) t) = min (n : ℝ) t :=
      max_eq_right (le_min (neg_le_self (Nat.cast_nonneg n))
        (le_trans (neg_nonpos.mpr (Nat.cast_nonneg n)) ht))
    have hm : max (-(m : ℝ)) (min (m : ℝ) t) = min (m : ℝ) t :=
      max_eq_right (le_min (neg_le_self (Nat.cast_nonneg m))
        (le_trans (neg_nonpos.mpr (Nat.cast_nonneg m)) ht))
    rw [hn, hm]
    have h0n : 0 ≤ min (n : ℝ) t := le_min (Nat.cast_nonneg n) ht
    have h0m : 0 ≤ min (m : ℝ) t := le_min (Nat.cast_nonneg m) ht
    have hmono : min (n : ℝ) t ≤ min (m : ℝ) t :=
      min_le_min (Nat.cast_le.mpr hnm) le_rfl
    exact ⟨mul_nonneg h0n h0m, mul_le_mul_of_nonneg_left hmono h0n⟩
  · -- t < 0: clamps are `max (−k) t ≤ 0`, antitone in the level k.
    have hn : min (n : ℝ) t = t := min_eq_right (le_trans ht.le (Nat.cast_nonneg n))
    have hm : min (m : ℝ) t = t := min_eq_right (le_trans ht.le (Nat.cast_nonneg m))
    rw [hn, hm]
    have h0n : max (-(n : ℝ)) t ≤ 0 :=
      max_le (neg_nonpos.mpr (Nat.cast_nonneg n)) ht.le
    have h0m : max (-(m : ℝ)) t ≤ 0 :=
      max_le (neg_nonpos.mpr (Nat.cast_nonneg m)) ht.le
    have hmono : max (-(m : ℝ)) t ≤ max (-(n : ℝ)) t :=
      max_le_max (neg_le_neg (Nat.cast_le.mpr hnm)) le_rfl
    exact ⟨by nlinarith, by nlinarith⟩

/-- **Break/survive fact 1 (product symbol, real part nonneg).** For
`n ≤ m`, the product symbol `conj (clampId n) · clampId m` has pointwise
nonnegative real part: both factors are the same real cast up to
saturation level, with matching sign. This is what survives of the
truncation route's exact `conj_truncFun_mul_eq` Pythagoras. -/
theorem clampId_conj_mul_re_nonneg (n m : ℕ) (hnm : n ≤ m) (t : ℝ) :
    0 ≤ (starRingEnd ℂ (clampId n t) * clampId m t).re := by
  simp only [clampId, Complex.conj_ofReal, ← Complex.ofReal_mul,
    Complex.ofReal_re]
  exact (clamp_core_facts n m hnm t).1

/-- **Break/survive fact 2 (product dominates the square).** For `n ≤ m`,
`|clampId n t|² ≤ Re (conj (clampId n t) · clampId m t)` — the pointwise
inequality behind `Re⟪T_n x, T_m x⟫ ≥ ‖T_n x‖²`. Stated on the real and
imaginary parts so the left side is literally the norm-square of the
complex value. -/
theorem clampId_normSq_le_conj_mul_re (n m : ℕ) (hnm : n ≤ m) (t : ℝ) :
    (clampId n t).re ^ 2 + (clampId n t).im ^ 2 ≤
      (starRingEnd ℂ (clampId n t) * clampId m t).re := by
  simp only [clampId, Complex.conj_ofReal, ← Complex.ofReal_mul,
    Complex.ofReal_re, Complex.ofReal_im]
  have h := (clamp_core_facts n m hnm t).2
  nlinarith [h]

/-- **The difference-symbol positivity fact** — the exact pointwise
hypothesis the s730 positivity lemma consumes in the Cauchy leg: the
symbol `conj (clampId n) · (clampId m − clampId n)` has pointwise
nonnegative real part for `n ≤ m`. (Stated on the Pi-product/Pi-sub
symbol so it plugs into `integralBoundedContinuous_re_inner_nonneg`
without reshaping.) -/
theorem clampId_conj_mul_sub_re_nonneg (n m : ℕ) (hnm : n ≤ m) (t : ℝ) :
    0 ≤ (((fun s => starRingEnd ℂ (clampId n s)) *
      (clampId m - clampId n)) t).re := by
  simp only [Pi.mul_apply, Pi.sub_apply, clampId, Complex.conj_ofReal,
    ← Complex.ofReal_sub, ← Complex.ofReal_mul, Complex.ofReal_re]
  have h := clamp_core_facts n m hnm t
  nlinarith [h.1, h.2]

/-! ### Leg 2: the clamped bounded integrals `clampIntegral` -/

/-- **The level-`N` clamped integral** `∫ clampId N dE : H →L[ℂ] H`,
built through the axiom-free continuous route
(`integralBoundedContinuous`, Heine–Cantor convergence — NOT the
measurable `integralBounded`, whose definition rides
`weighted_stepFun_L2_convergence`). The bounded approximants of the
clamp-based unbounded calculus. -/
noncomputable def clampIntegral (E : ProjectionValuedMeasure H) (N : ℕ) :
    H →L[ℂ] H :=
  integralBoundedContinuous E (clampId N) (clampId_bdd N) (clampId_continuous N)

/-! ### Leg 3: the Cauchy leg — monotone-inequality replacement for the
truncation route's exact Pythagoras

The measurable route's `inner_truncIntegrals_eq` is an EQUALITY
(`⟪T_n x, T_m x⟫ = ‖T_n x‖²`) because `conj (truncFun n) · truncFun m =
|truncFun n|²` exactly. For clamps that identity fails on `|t| > n`
(`clamp_n · clamp_m ≠ clamp_n²` there) — but the INEQUALITY direction
survives pointwise (`clampId_conj_mul_sub_re_nonneg`), and an inequality
is all the Cauchy argument needs: `‖T_m x − T_n x‖² ≤ ‖T_m x‖² − ‖T_n x‖²`
with the norm-squares monotone and bounded, hence Cauchy. -/

/-- **The surviving Pythagoras inequality**: for `n ≤ m`,
`‖T_n x‖² ≤ Re⟪T_n x, T_m x⟫` where `T_k := clampIntegral E k`.

**Route** (all axiom-free): `integralBoundedContinuous_adjoint` moves
`T_n` across the inner product; `_sub` and `_comp` fuse the result into
a single integral of the difference symbol
`conj (clampId n) · (clampId m − clampId n)`; the s730 positivity lemma
`integralBoundedContinuous_re_inner_nonneg` applies through the pointwise
sign fact `clampId_conj_mul_sub_re_nonneg`. -/
theorem norm_sq_le_re_inner_clampIntegral (E : ProjectionValuedMeasure H)
    {n m : ℕ} (hnm : n ≤ m) (x : H) :
    ‖clampIntegral E n x‖ ^ 2 ≤
      RCLike.re (@inner ℂ H _ (clampIntegral E n x) (clampIntegral E m x)) := by
  simp only [clampIntegral]
  -- The difference vector T_m x − T_n x is the integral of the difference
  -- symbol clampId m − clampId n.
  have hsub_pt : (integralBoundedContinuous E (clampId m) (clampId_bdd m)
        (clampId_continuous m)) x
      - (integralBoundedContinuous E (clampId n) (clampId_bdd n)
        (clampId_continuous n)) x
      = (integralBoundedContinuous E (clampId m - clampId n)
          (sub_bdd (clampId_bdd m) (clampId_bdd n))
          ((clampId_continuous m).sub (clampId_continuous n))) x := by
    rw [integralBoundedContinuous_sub E (clampId m) (clampId n) (clampId_bdd m)
      (clampId_bdd n) (clampId_continuous m) (clampId_continuous n)]
    simp only [ContinuousLinearMap.sub_apply]
  -- Adjoint identity at the difference vector: ⟪T_n x, w⟫ = ⟪x, (∫ conj gₙ dE) w⟫.
  have hadj := integralBoundedContinuous_adjoint E (clampId n) (clampId_bdd n)
    (clampId_continuous n) x
    ((integralBoundedContinuous E (clampId m - clampId n)
      (sub_bdd (clampId_bdd m) (clampId_bdd n))
      ((clampId_continuous m).sub (clampId_continuous n))) x)
  -- Composition: (∫ conj gₙ dE) ∘ (∫ (gₘ − gₙ) dE) = ∫ conj gₙ · (gₘ − gₙ) dE.
  have hcomp_pt :
      (integralBoundedContinuous E (fun t => starRingEnd ℂ (clampId n t))
        (conj_bdd (clampId_bdd n)) (continuous_star.comp (clampId_continuous n)))
        ((integralBoundedContinuous E (clampId m - clampId n)
          (sub_bdd (clampId_bdd m) (clampId_bdd n))
          ((clampId_continuous m).sub (clampId_continuous n))) x)
      = (integralBoundedContinuous E
          ((fun t => starRingEnd ℂ (clampId n t)) * (clampId m - clampId n))
          (mul_bdd (conj_bdd (clampId_bdd n))
            (sub_bdd (clampId_bdd m) (clampId_bdd n)))
          ((continuous_star.comp (clampId_continuous n)).mul
            ((clampId_continuous m).sub (clampId_continuous n)))) x :=
    ContinuousLinearMap.ext_iff.mp
      (integralBoundedContinuous_comp E (fun t => starRingEnd ℂ (clampId n t))
        (clampId m - clampId n) (conj_bdd (clampId_bdd n))
        (sub_bdd (clampId_bdd m) (clampId_bdd n))
        (continuous_star.comp (clampId_continuous n))
        ((clampId_continuous m).sub (clampId_continuous n))) x
  -- s730 positivity on the difference symbol.
  have hpos := integralBoundedContinuous_re_inner_nonneg E
    ((fun t => starRingEnd ℂ (clampId n t)) * (clampId m - clampId n))
    (mul_bdd (conj_bdd (clampId_bdd n)) (sub_bdd (clampId_bdd m) (clampId_bdd n)))
    ((continuous_star.comp (clampId_continuous n)).mul
      ((clampId_continuous m).sub (clampId_continuous n)))
    (clampId_conj_mul_sub_re_nonneg n m hnm) x
  -- Assemble: ⟪T_n x, T_m x⟫ − ⟪T_n x, T_n x⟫ = ⟪x, (∫ diff-symbol dE) x⟫.
  have hkey : @inner ℂ H _
        ((integralBoundedContinuous E (clampId n) (clampId_bdd n)
          (clampId_continuous n)) x)
        ((integralBoundedContinuous E (clampId m) (clampId_bdd m)
          (clampId_continuous m)) x)
      - @inner ℂ H _
        ((integralBoundedContinuous E (clampId n) (clampId_bdd n)
          (clampId_continuous n)) x)
        ((integralBoundedContinuous E (clampId n) (clampId_bdd n)
          (clampId_continuous n)) x)
      = @inner ℂ H _ x ((integralBoundedContinuous E
          ((fun t => starRingEnd ℂ (clampId n t)) * (clampId m - clampId n))
          (mul_bdd (conj_bdd (clampId_bdd n))
            (sub_bdd (clampId_bdd m) (clampId_bdd n)))
          ((continuous_star.comp (clampId_continuous n)).mul
            ((clampId_continuous m).sub (clampId_continuous n)))) x) := by
    rw [← inner_sub_right, hsub_pt, hadj, hcomp_pt]
  have hself : RCLike.re (@inner ℂ H _
      ((integralBoundedContinuous E (clampId n) (clampId_bdd n)
        (clampId_continuous n)) x)
      ((integralBoundedContinuous E (clampId n) (clampId_bdd n)
        (clampId_continuous n)) x))
      = ‖(integralBoundedContinuous E (clampId n) (clampId_bdd n)
        (clampId_continuous n)) x‖ ^ 2 :=
    inner_self_eq_norm_sq (𝕜 := ℂ) _
  have hre := congrArg RCLike.re hkey
  rw [map_sub] at hre
  linarith [hpos, hre, hself]

/-- The clamped-integral norms are monotone in the level: from the
surviving Pythagoras inequality + Cauchy–Schwarz,
`‖T_n x‖² ≤ Re⟪T_n x, T_m x⟫ ≤ ‖T_n x‖ ‖T_m x‖`, and cancelling one
factor (`‖T_n x‖ = 0` is trivial) gives `‖T_n x‖ ≤ ‖T_m x‖`. -/
theorem norm_clampIntegral_mono (E : ProjectionValuedMeasure H)
    {n m : ℕ} (hnm : n ≤ m) (x : H) :
    ‖clampIntegral E n x‖ ≤ ‖clampIntegral E m x‖ := by
  have h := norm_sq_le_re_inner_clampIntegral E hnm x
  have hcs : RCLike.re (@inner ℂ H _ (clampIntegral E n x) (clampIntegral E m x))
      ≤ ‖clampIntegral E n x‖ * ‖clampIntegral E m x‖ :=
    re_inner_le_norm (𝕜 := ℂ) _ _
  rcases eq_or_lt_of_le (norm_nonneg (clampIntegral E n x)) with h0 | h0
  · rw [← h0]
    exact norm_nonneg _
  · have h2 : ‖clampIntegral E n x‖ * ‖clampIntegral E n x‖
        ≤ ‖clampIntegral E n x‖ * ‖clampIntegral E m x‖ := by
      calc ‖clampIntegral E n x‖ * ‖clampIntegral E n x‖
          = ‖clampIntegral E n x‖ ^ 2 := (pow_two _).symm
        _ ≤ RCLike.re (@inner ℂ H _ (clampIntegral E n x)
              (clampIntegral E m x)) := h
        _ ≤ ‖clampIntegral E n x‖ * ‖clampIntegral E m x‖ := hcs
    exact le_of_mul_le_mul_left h2 h0

/-- **The Cauchy leg** (the session's core): at any `x` where the clamped
integrals stay norm-bounded, they form a Cauchy sequence.

Mirrors the shape of the measurable route's `cauchySeq_truncIntegrals` (deleted
s905) with the exact-Pythagoras step replaced by its surviving inequality:
`a_N := ‖T_N x‖²` is monotone (`norm_clampIntegral_mono`) and bounded
(hypothesis), hence Cauchy in ℝ; and
`‖T_m x − T_n x‖² = a_m − 2 Re⟪T_m x, T_n x⟫ + a_n ≤ a_m − a_n`
(`norm_sub_sq` + `norm_sq_le_re_inner_clampIntegral`) transfers the ℝ-Cauchy
estimate to `H`. Entirely axiom-free — this is the leg the measurable
route can only prove through `weighted_stepFun_L2_convergence`. -/
theorem cauchySeq_clampIntegrals (E : ProjectionValuedMeasure H) (x : H)
    (hx : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))) :
    CauchySeq (fun N : ℕ => clampIntegral E N x) := by
  set T := fun N : ℕ => clampIntegral E N x with hT
  set a := fun N : ℕ => ‖T N‖ ^ 2 with ha
  -- Step 1: a is monotone.
  have ha_mono : Monotone a := fun n m hnm =>
    pow_le_pow_left₀ (norm_nonneg _) (norm_clampIntegral_mono E hnm x) 2
  -- Step 2: a is bounded above.
  have ha_bdd : BddAbove (Set.range a) := by
    obtain ⟨B, hB⟩ := hx
    refine ⟨B ^ 2, ?_⟩
    rintro r ⟨n, rfl⟩
    exact pow_le_pow_left₀ (norm_nonneg _) (hB ⟨n, rfl⟩) 2
  -- Step 3: the surviving Pythagoras estimate, inequality form.
  have hdiff_le : ∀ n m : ℕ, n ≤ m → ‖T m - T n‖ ^ 2 ≤ a m - a n := by
    intro n m hnm
    have hexp := norm_sub_sq (𝕜 := ℂ) (x := T m) (y := T n)
    have hre : ‖T n‖ ^ 2 ≤ RCLike.re (@inner ℂ H _ (T m) (T n)) := by
      rw [inner_re_symm]
      exact norm_sq_le_re_inner_clampIntegral E hnm x
    simp only [ha]
    linarith [hexp, hre]
  -- Step 4: monotone + bounded → convergent → Cauchy in ℝ.
  have hL := tendsto_atTop_ciSup ha_mono ha_bdd
  have ha_cauchy : CauchySeq a := hL.cauchySeq
  -- Step 5: transfer to H.
  rw [Metric.cauchySeq_iff]
  intro ε hε
  rw [Metric.cauchySeq_iff] at ha_cauchy
  obtain ⟨N, hN⟩ := ha_cauchy (ε ^ 2) (sq_pos_of_pos hε)
  refine ⟨N, fun m hm n hn => ?_⟩
  rw [dist_eq_norm]
  rcases le_total n m with hnm | hmn
  · have hd := hdiff_le n m hnm
    have hab := hN m hm n hn
    rw [Real.dist_eq] at hab
    have hge : 0 ≤ a m - a n := by linarith [ha_mono hnm]
    have hsq_lt : ‖T m - T n‖ ^ 2 < ε ^ 2 := by
      rw [abs_of_nonneg hge] at hab
      linarith
    exact lt_of_pow_lt_pow_left₀ 2 hε.le hsq_lt
  · rw [norm_sub_rev]
    have hd := hdiff_le m n hmn
    have hab := hN n hn m hm
    rw [Real.dist_eq] at hab
    have hge : 0 ≤ a n - a m := by linarith [ha_mono hmn]
    have hsq_lt : ‖T n - T m‖ ^ 2 < ε ^ 2 := by
      rw [abs_of_nonneg hge] at hab
      linarith
    exact lt_of_pow_lt_pow_left₀ 2 hε.le hsq_lt

/-! ### Leg 4: the clamp domain and the replacement density leg

The measurable route proves density of its domain through the indicator
symbols `indicatorBdd f N` — discontinuous level-set indicators whose
convergence to the identity is exactly the content of the σ-additivity
axiom `integralBounded_indicatorBdd_tendsto_axiom` (kernel-refuted s803, deleted s905). The clamp
route replaces the indicators with window PROJECTIONS `E([−N, N))`
directly: `‖clampId n t‖ ≤ |t| ≤ N` on the window makes every clamp level
uniformly bounded there (the s730 windowed bound, `Cw := N + 1`,
independent of `n`), and `E([−N,N)) x → x` is `tendsto_proj_Ico_to_id` —
σ-additivity proved in-house, not assumed. This replacement is what drops
the SECOND axiom. -/

/-- **The clamp domain**: vectors where the clamped integrals stay
norm-bounded. Mirrors the measurable route's `integralDomain` submodule (deleted
s905) proofs verbatim (triangle inequality / zero / scalar homogeneity carry
over with `clampIntegral` in place of the truncated `integralBounded`) —
but is PUBLIC where `integralDomain` was private, so downstream files can
reason about membership directly (`mem_clampDomain_iff`). -/
noncomputable def clampDomain (E : ProjectionValuedMeasure H) : Submodule ℂ H where
  carrier := {x : H | BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))}
  add_mem' := by
    intro x y hx hy
    simp only [Set.mem_setOf_eq] at *
    obtain ⟨Bx, hBx⟩ := hx
    obtain ⟨By, hBy⟩ := hy
    refine ⟨Bx + By, ?_⟩
    rintro r ⟨n, rfl⟩
    calc ‖clampIntegral E n (x + y)‖
        = ‖clampIntegral E n x + clampIntegral E n y‖ := by rw [map_add]
      _ ≤ ‖clampIntegral E n x‖ + ‖clampIntegral E n y‖ := norm_add_le _ _
      _ ≤ Bx + By := add_le_add (hBx ⟨n, rfl⟩) (hBy ⟨n, rfl⟩)
  zero_mem' := by
    simp only [Set.mem_setOf_eq]
    refine ⟨0, ?_⟩
    rintro r ⟨n, rfl⟩
    simp [map_zero]
  smul_mem' := by
    intro c x hx
    simp only [Set.mem_setOf_eq] at *
    obtain ⟨B, hB⟩ := hx
    refine ⟨‖c‖ * B, ?_⟩
    rintro r ⟨n, rfl⟩
    simp only [map_smul, norm_smul]
    exact mul_le_mul_of_nonneg_left (hB ⟨n, rfl⟩) (norm_nonneg c)

/-- **The replacement density witness**: every window projection
`E([−N, N)) x` lies in the clamp domain, with the UNIFORM bound
`‖clampIntegral E n (E([−N,N)) x)‖ ≤ (N+1) · ‖E([−N,N)) x‖` for every
clamp level `n` — the level never enters the estimate because
`‖clampId n t‖ ≤ |t| ≤ N < N + 1` on the window
(`norm_clampId_le_abs`), which is exactly the hypothesis shape of the
s730 banked corollary `norm_integralBoundedContinuous_window_clamp_le`. -/
theorem proj_window_mem_clampDomain (E : ProjectionValuedMeasure H)
    (N : ℕ) (x : H) :
    (E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm x ∈ clampDomain E := by
  refine ⟨((N : ℝ) + 1) * ‖(E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm x‖, ?_⟩
  rintro r ⟨n, rfl⟩
  have hwin : ∀ t ∈ Ico (-(N : ℝ)) (N : ℝ), ‖clampId n t‖ ≤ (N : ℝ) + 1 := by
    intro t ht
    obtain ⟨h1, h2⟩ := mem_Ico.mp ht
    have habs : |t| ≤ (N : ℝ) := abs_le.mpr ⟨h1, h2.le⟩
    calc ‖clampId n t‖ ≤ |t| := norm_clampId_le_abs n t
      _ ≤ (N : ℝ) := habs
      _ ≤ (N : ℝ) + 1 := by linarith
  exact norm_integralBoundedContinuous_window_clamp_le E (clampId n)
    (clampId_bdd n) (clampId_continuous n) N hwin x

/-- **Density of the clamp domain** — WITHOUT the indicator σ-additivity
axiom: the window projections `E([−N,N)) x` lie in the domain
(`proj_window_mem_clampDomain`) and converge to `x`
(`tendsto_proj_Ico_to_id`, proved in-house from PVM σ-additivity). This
is the leg where the measurable route paid
`integralBounded_indicatorBdd_tendsto_axiom` (deleted s905) and the clamp route pays
nothing. -/
theorem clampDomain_dense (E : ProjectionValuedMeasure H) :
    Dense ((clampDomain E : Submodule ℂ H) : Set H) := by
  rw [dense_iff_closure_eq]
  ext x
  simp only [Set.mem_univ, iff_true]
  rw [Metric.mem_closure_iff]
  intro ε hε
  have htend := tendsto_proj_Ico_to_id E x
  rw [Metric.tendsto_atTop] at htend
  obtain ⟨N₀, hN₀⟩ := htend ε hε
  exact ⟨(E.proj (Ico (-(N₀ : ℝ)) (N₀ : ℝ))).toClm x,
    proj_window_mem_clampDomain E N₀ x,
    by rw [dist_comm]; exact hN₀ N₀ le_rfl⟩

/-! ### Leg 5: the unbounded operator and its public characterizations

The `integralLinearMap` limit algebra (deleted s905) survives verbatim (bank's
break/survive table): `map_add'` / `map_smul'` are limit-uniqueness
arguments over the Cauchy sequences, with `cauchySeq_clampIntegrals`
supplying the convergence where the measurable route used
`cauchySeq_truncIntegrals` (deleted s905). -/

/-- The clamp calculus as a linear map on its domain: the value at `x`
is the limit of the clamped integrals `clampIntegral E N x`. Mirrors
`integralLinearMap` (deleted s905) verbatim. -/
noncomputable def clampLinearMap (E : ProjectionValuedMeasure H) :
    (clampDomain E) →ₗ[ℂ] H where
  toFun x := limUnder Filter.atTop (fun N : ℕ => clampIntegral E N (x : H))
  map_add' x y := by
    have hx_cauchy := cauchySeq_clampIntegrals E (x : H) x.property
    have hy_cauchy := cauchySeq_clampIntegrals E (y : H) y.property
    have hxy_cauchy := cauchySeq_clampIntegrals E (↑(x + y) : H) (x + y).property
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete hx_cauchy
    obtain ⟨ly, hly⟩ := cauchySeq_tendsto_of_complete hy_cauchy
    obtain ⟨lxy, hlxy⟩ := cauchySeq_tendsto_of_complete hxy_cauchy
    have hlin : ∀ N : ℕ, clampIntegral E N (↑(x + y) : H)
        = clampIntegral E N (x : H) + clampIntegral E N (y : H) := by
      intro N
      show clampIntegral E N ((x : H) + (y : H)) = _
      rw [map_add]
    have hconv_sum : Filter.Tendsto
        (fun N : ℕ => clampIntegral E N (↑(x + y) : H))
        Filter.atTop (nhds (lx + ly)) := by
      simp_rw [hlin]
      exact hlx.add hly
    have hlxy_eq : lxy = lx + ly := tendsto_nhds_unique hlxy hconv_sum
    rw [hlx.limUnder_eq, hly.limUnder_eq, hlxy.limUnder_eq, hlxy_eq]
  map_smul' c x := by
    have hx_cauchy := cauchySeq_clampIntegrals E (x : H) x.property
    have hcx_cauchy := cauchySeq_clampIntegrals E (↑(c • x) : H) (c • x).property
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete hx_cauchy
    obtain ⟨lcx, hlcx⟩ := cauchySeq_tendsto_of_complete hcx_cauchy
    have hlin : ∀ N : ℕ, clampIntegral E N (↑(c • x) : H)
        = c • clampIntegral E N (x : H) := by
      intro N
      show clampIntegral E N (c • (x : H)) = _
      rw [map_smul]
    have hconv_smul : Filter.Tendsto
        (fun N : ℕ => clampIntegral E N (↑(c • x) : H))
        Filter.atTop (nhds (c • lx)) := by
      simp_rw [hlin]
      exact hlx.const_smul c
    have hlcx_eq : lcx = c • lx := tendsto_nhds_unique hlcx hconv_smul
    rw [hlx.limUnder_eq, hlcx.limUnder_eq, hlcx_eq]
    rfl

/-- **The clamp-based unbounded functional calculus** for the identity
symbol: `∫ t dE` on the dense domain where the clamped integrals stay
bounded, with value the limit of `∫ clampId N dE`. The additive parallel
to the measurable `integralUnbounded E idℂ` (deleted s905) — same UnboundedOperator
shape, but every ingredient (bounded approximants, Cauchy leg, dense
domain) rides the axiom-free continuous route. Certified free of BOTH
PVM axioms (both kernel-refuted) in `PVMIntegrationAxiomAudit.lean`. -/
noncomputable def clampedIntegralUnbounded (E : ProjectionValuedMeasure H) :
    UnboundedOperator H where
  domain := clampDomain E
  domain_dense := clampDomain_dense E
  toFun := clampLinearMap E

/-- **Public domain characterization** (s726 idiom): a vector lies in the
domain of the clamp calculus iff the clamped integrals stay norm-bounded
at it. Definitional. -/
theorem mem_clampDomain_iff (E : ProjectionValuedMeasure H) (x : H) :
    x ∈ (clampedIntegralUnbounded E).domain ↔
      BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖)) :=
  Iff.rfl

/-- **Public value characterization** (s726 idiom): on its domain, the
clamp calculus takes the value of any exhibited limit of the clamped
integrals. Wraps the `limUnder` definition via limit uniqueness. -/
theorem clampedIntegralUnbounded_apply_eq_of_tendsto
    (E : ProjectionValuedMeasure H) (x : H)
    (hx : x ∈ (clampedIntegralUnbounded E).domain) {l : H}
    (hl : Filter.Tendsto (fun N : ℕ => clampIntegral E N x)
      Filter.atTop (nhds l)) :
    (clampedIntegralUnbounded E).toFun ⟨x, hx⟩ = l :=
  hl.limUnder_eq

#check @clampId
#check @clampId_continuous
#check @norm_clampId_le
#check @norm_clampId_le_abs
#check @clampId_of_abs_le
#check @norm_sub_clampId_le_abs
#check @clampId_conj_mul_re_nonneg
#check @clampId_normSq_le_conj_mul_re
#check @clampId_conj_mul_sub_re_nonneg
#check @clampIntegral
#check @norm_sq_le_re_inner_clampIntegral
#check @norm_clampIntegral_mono
#check @cauchySeq_clampIntegrals
#check @clampDomain
#check @proj_window_mem_clampDomain
#check @clampDomain_dense
#check @clampLinearMap
#check @clampedIntegralUnbounded
#check @mem_clampDomain_iff
#check @clampedIntegralUnbounded_apply_eq_of_tendsto

-- The zero vector is always in the clamp domain.
example (E : ProjectionValuedMeasure H) : (0 : H) ∈ clampDomain E :=
  (clampDomain E).zero_mem

-- The domain characterization is definitional in both directions.
example (E : ProjectionValuedMeasure H) (x : H)
    (h : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))) :
    x ∈ (clampedIntegralUnbounded E).domain :=
  (mem_clampDomain_iff E x).mpr h

-- The operator's value at 0 is 0 (linear map), through the tendsto
-- characterization: clampIntegral E N 0 = 0 for every N.
example (E : ProjectionValuedMeasure H) :
    (clampedIntegralUnbounded E).toFun
      ⟨0, (clampedIntegralUnbounded E).domain.zero_mem⟩ = 0 :=
  clampedIntegralUnbounded_apply_eq_of_tendsto E 0 _
    (by simpa [map_zero] using
      (tendsto_const_nhds :
        Filter.Tendsto (fun _ : ℕ => (0 : H)) Filter.atTop (nhds 0)))

-- The clamp is exactly the identity inside its window: `clampId 2 1 = 1`.
example : clampId 2 (1 : ℝ) = (1 : ℂ) := by
  have h := clampId_of_abs_le 2 (t := 1) (by norm_num)
  simpa using h

-- At level 0 the clamp is identically zero.
example (t : ℝ) : clampId 0 t = 0 := by
  have h := norm_clampId_le 0 t
  simpa [norm_le_zero_iff] using h

end ProjectionValuedMeasure

/-! ### `SpectralMeasure` — moved here from `PVMIntegration.lean` (s771)

Executing approved `prop-2026-07-27-001`: the structure gains a clamp-grade
`represents` field tying `pvm` to `T`, which requires
`clampedIntegralUnbounded` in scope — hence the move downstream. The s739
decorative-parameter defect this repairs, and its kernel-checked exhibits,
are documented below; the exhibits in `SpectralGeneralCaseAudit.lean` §11
are updated in the same change to document the repair rather than the
defect. -/

open ProjectionValuedMeasure in
/-- **The raw-pair clamp-representation predicate**: `pvm` represents `T`
when `T`'s domain is exactly the clamp domain of `pvm` and the two
operators agree there in weak (inner-product) form. This is the predicate
the `SpectralMeasure.represents` field carries (s771); the wrapper
`SpectralMeasure.RepresentsC` below restates it over a packaged
`SpectralMeasure`. The measurable-grade sibling was `PVMRepresents`
(`SpectralTheorem.lean`, deleted s905); that one kept an `hsa` argument for
statement-compatibility with its s726 mk-form ancestors, while this
predicate omits it — the tie itself never consumes self-adjointness. -/
def PVMRepresentsC (T : UnboundedOperator H)
    (pvm : ProjectionValuedMeasure H) : Prop :=
  (T.domain : Set H) = ((clampedIntegralUnbounded pvm).domain : Set H) ∧
  ∀ (x : H) (hxT : x ∈ T.domain)
    (hxE : x ∈ (clampedIntegralUnbounded pvm).domain) (y : H),
    @inner ℂ H _ (T.toFun ⟨x, hxT⟩) y
      = @inner ℂ H _ ((clampedIntegralUnbounded pvm).toFun ⟨x, hxE⟩) y

open ProjectionValuedMeasure in
/-- **The spectral measure of a self-adjoint operator** — now genuinely *of*
the operator.

**HISTORY (s739 audit → s771 repair).** Until session 771 this structure's
`T` and `hsa` parameters occurred in *no field type*: a
`SpectralMeasure T hsa` was the same data as a bare
`ProjectionValuedMeasure H` and transported freely between arbitrary
self-adjoint operators (kernel-checked exhibits then lived in
`SpectralGeneralCaseAudit.lean` §11). Consequently `HasMassGap` was a
property of the carried PVM rather than of `T`'s spectrum, and
`constructive_yang_mills_existence_axiom` asserted less than the Clay
statement it is named for. Approved `prop-2026-07-27-001` (2026-07-30)
executes the fix recorded in that audit note: a `represents` field tying
`pvm` to `T`.

**Grade choice (load-bearing).** The field states the CLAMP-grade tie —
the body of `SpectralMeasure.RepresentsC` below, inlined over `pvm` — not
the measurable-grade `Represents` (`SpectralTheorem.lean`, deleted s905), whose statement
names `integralUnbounded` and would therefore bake both kernel-refuted PVM
axioms into every construction site. The clamp route is axiom-free; the
diagonal witness discharges it via `diagPVM_representsC_diagOpMax`
(`DiagonalRepresents.lean`), closure = kernel set only (kernel set + Nelson at s732,
through a vestigial `hsa` argument dropped in s771; Nelson itself is a theorem since s918).

**s797 (2026-08-06 audit P0): LEGACY GRADE — no longer the flagship.**
The `pvm` field is an ALL-SETS `ProjectionValuedMeasure`; by the s733
finding (Banach–Kuratowski 1929) a representing all-sets PVM cannot exist
under CH at continuous-spectrum operators, so at the physical Yang–Mills
Hamiltonian this structure is CH-uninstantiable. The successor is
`SpectralMeasureB` (`BorelSpectralMeasure.lean`): Borel-grade pvm +
`RepresentsBW` tie, existence and uniqueness THEOREMS via
`spectral_theoremB`. `WightmanTheory` and the Clay predicate ride the
successor since s797; this structure remains for the clamp-road
construction witnesses (diagonal, Stone, condensed matter), which are
genuine at bounded/diagonal instances where all-sets PVMs do exist. -/
structure SpectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
  /-- The projection-valued measure. -/
  pvm : ProjectionValuedMeasure H
  /-- The clamp-grade tie: `T`'s domain is the clamp integral's domain, and
  the two operators agree there via inner products (`PVMRepresentsC`). -/
  represents : PVMRepresentsC T pvm

/-- **Mass gap predicate.** A self-adjoint operator `T` with spectral measure `E` has a
mass gap of size `Δ > 0` when its spectrum has no point in the open interval `(0, Δ)`
yet does meet `[Δ, ∞)`.

Three genuine (non-vacuous) conjuncts:
* `0 < Δ` — the gap is positive;
* `∀ S ⊆ Ioo 0 Δ, E.pvm.proj S = 0` — empty spectrum strictly between `0` and `Δ`;
* `E.pvm.proj (Ici Δ) ≠ 0` — spectral mass at or above `Δ` is present (this conjunct
  rules out the trivial all-zero PVM, so the predicate is not vacuously satisfiable).

Since s771 the structure's `represents` field ties `E.pvm` to `T`, so this
predicate now speaks about `T`'s spectrum, not merely about whichever PVM
the value happens to carry — the repair the s739 audit note called for.

**s797 (2026-08-06 audit P0): LEGACY GRADE.** This predicate rides the
all-sets `SpectralMeasure`, which is CH-unsatisfiable at continuous
spectrum (s733, Banach–Kuratowski) — at the physical Yang–Mills
Hamiltonian no value of type `SpectralMeasure T hsa` can exist under CH,
so this predicate cannot be the Clay statement. The flagship target is
now `HasMassGapB` (`BorelSpectralMeasure.lean`), the same three conjuncts
over the Borel grade, where the spectral measure provably exists and is
unique; `WightmanTheory.hasMassGap` delegates there since s797. This
legacy form remains for the constructed bounded/diagonal witnesses
(`DiagonalMassGap.lean`, `BandGap.lean`), where all-sets PVMs do exist. -/
def HasMassGap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  (∀ (S : Set ℝ), S ⊆ Set.Ioo 0 Δ → E.pvm.proj S = OrthogonalProjection.zero) ∧
  (E.pvm.proj (Set.Ici Δ) ≠ OrthogonalProjection.zero)

open ProjectionValuedMeasure in
/-- **The joint spectral measure of four commuting self-adjoint operators**
— moved here from `PVMIntegration.lean` in s771 (executing approved
`prop-2026-07-27-001`) with the same decorative-parameter repair as
`SpectralMeasure` above: until s771 `P` and `hsa` occurred in no field
type, so a `JointSpectralMeasure P hsa` was the same data as a bare
`ProjectionValuedMeasure4 H` for every choice of `P` (kernel-checked
exhibit, now retired: `jointSpectralMeasure_param_decorative`,
`SpectralGeneralCaseAudit.lean` §11).

The tie is stated PER COMPONENT through `marginalPVM`
(`PVMIntegration.lean`, s771): the `μ`-marginal of the joint measure —
pull back `S ⊆ ℝ` to the slab `{p | p μ ∈ S}` — is a 1-D PVM, and the
field demands that it clamp-represent `P μ`. This is the standard
content of the joint spectral theorem (Reed & Simon Vol. I, Thm VIII.6:
`P μ = ∫ p_μ dE(p)`), stated at the clamp grade so the field adds no
axiom debt to construction sites. What the field does NOT state (honest
scope): joint-support properties tying the components to each OTHER
(commutation is a hypothesis elsewhere, not a field here).

**s797 (2026-08-06 audit P0): LEGACY GRADE** — same CH-unsatisfiability
as `SpectralMeasure` above, at the 4-component level. Successor:
`JointSpectralMeasureB` (`BorelSpectralMeasure.lean`); `WightmanTheory`
rides the successor since s797. -/
structure JointSpectralMeasure (P : Fin 4 → UnboundedOperator H)
    (hsa : ∀ μ, (P μ).IsSelfAdjoint) where
  /-- The joint (4-component) projection-valued measure. -/
  pvm : ProjectionValuedMeasure4 H
  /-- The clamp-grade tie, per component: each operator `P μ` is
  represented by the `μ`-marginal of the joint measure. -/
  represents : ∀ μ : Fin 4, PVMRepresentsC (P μ) (pvm.marginalPVM μ)

/-! ### `RepresentsC`: the spectral-representation predicate over the clamp
calculus (ST-A7 path-(b) Stage 3, s732)

The sibling of `SpectralMeasure.Represents` (`SpectralTheorem.lean`; deleted
s905, road-001 step A), restated over `clampedIntegralUnbounded`. The measurable
predicate's statement named `integralUnbounded idℂ idℂ_measurable`, whose definition
rides BOTH kernel-refuted PVM axioms — so every `Represents` instance
statement-inherited them regardless of how it was proved. `RepresentsC`
names only the clamp calculus, certified free of both axioms; an instance
of `RepresentsC` carries exactly the axioms of its own proof.

**No symbol argument.** Where `Represents` passed the identity symbol
explicitly (`integralUnbounded idℂ idℂ_measurable` — the measurable
calculus is generic in `f`), the clamp calculus is monolithically ABOUT
the identity: `clampId N` IS the clamped identity symbol, and
`clampedIntegralUnbounded E` is `∫ t dE` with no symbol parameter. The
two predicates state the same representation `T = ∫ λ dE(λ)`; they differ
only in which construction of the right-hand side they name. -/

open ProjectionValuedMeasure in
/-- **The clamp-calculus spectral-representation predicate**: `E` represents
`T` when the domain of `T` is exactly the clamp domain of `E.pvm` and the
two operators agree there in weak (inner-product) form. Mirrors
`SpectralMeasure.Represents` (deleted s905) binder-for-binder — domain-set equality plus
weak-form agreement with explicit membership binders on both sides
(avoiding dependent-type coercion between the two domain submodules) —
with `clampedIntegralUnbounded E.pvm` in place of
`E.pvm.integralUnbounded idℂ idℂ_measurable`.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VIII.6; Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert
Space*, Thm 5.8. -/
def SpectralMeasure.RepresentsC (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) : Prop :=
  -- since s771: the raw-pair predicate over the packaged pvm
  PVMRepresentsC T E.pvm

#check @SpectralMeasure.RepresentsC

/-- **Every `SpectralMeasure` satisfies `RepresentsC` — by construction,
since s771.** Before the s771 repair (approved prop-2026-07-27-001) this
predicate was a certificate a `SpectralMeasure` value could LACK: the
structure was a bare `pvm` wrapper, and `RepresentsC` had to be proved
(or withheld) instance by instance. The `represents` field is exactly
this predicate's body over the raw `pvm`, so the certificate is now
carried inside every value and the predicate holds definitionally. The
predicate stays: downstream statements quantify over it, and raw-PVM
forms (`diagPVM_representsC_diagOpMax`) still use its body shape. -/
theorem SpectralMeasure.representsC_of_mk {T : UnboundedOperator H}
    {hsa : T.IsSelfAdjoint} (E : SpectralMeasure T hsa) :
    SpectralMeasure.RepresentsC T hsa E :=
  E.represents

/-! ### The migrated uniqueness base (session 828)

`prop-2026-08-12-009` names the `weighted_stepFun_L2_convergence` migration
for what it is: a **predicate swap**, not a proof reroute. `PVMRepresents`
(`SpectralTheorem.lean`; deleted s905) was a *definition used as a hypothesis*, and its body
named `integralUnbounded` (deleted s905); so every theorem quantifying over it carried both
refuted axioms **through its type**, no matter how its proof is written.
s815 set out to re-route those proofs onto the axiom-free bounded integral
and measured that it would have moved nothing.

`PVMRepresentsC` above is the same tie at the clamp grade, and
`#print axioms` reports it `[propext, Classical.choice, Quot.sound]`. The
theorem below is the foot of the migrated chain: the clamp-grade twin of
`integralUnbounded_idℂ_eq_of_represents`.

**What the probe found, and it is the reason this brick is four lines.** The
measurable original's proof does not use a single property of
`integralUnbounded`. It uses only the predicate's *second component* — "T and
the integral agree on the domain in weak form" — twice, and concludes by
`ext_inner_right`. The integral appears in the statement and nowhere in the
argument. So the swap is a retype, and the mathematics that looked like it
had to move was never there. -/

open ProjectionValuedMeasure in
/-- **Two PVMs representing the same operator agree at the clamp grade.**
The foot of the axiom-free uniqueness chain: if `E₁` and `E₂` both represent
`T` through `clampedIntegralUnbounded`, their clamped integrals send each
domain element to the same vector.

The clamp-grade twin of the former `SpectralTheorem.integralUnbounded_idℂ_eq_of_represents`
(deleted s839, `prop-2026-08-13-001`),
which states the same fact over `integralUnbounded` and therefore carries the
REFUTED `weighted_stepFun_L2_convergence` in its *type*. This one is pure
kernel (`assert_pure_kernel` below).

Proof: both sides equal `T x` in weak form by the respective hypotheses, so
they are equal by inner-product extensionality. Nothing about the integral is
used — which is exactly why the predicate swap of `prop-2026-08-12-009` is a
retype rather than a reconstruction. -/
theorem clampedIntegralUnbounded_eq_of_representsC
    (T : UnboundedOperator H) (E₁ E₂ : ProjectionValuedMeasure H)
    (hE₁ : PVMRepresentsC T E₁) (hE₂ : PVMRepresentsC T E₂)
    (x : H) (hxT : x ∈ T.domain)
    (hxE₁ : x ∈ (clampedIntegralUnbounded E₁).domain)
    (hxE₂ : x ∈ (clampedIntegralUnbounded E₂).domain) :
    (clampedIntegralUnbounded E₁).toFun ⟨x, hxE₁⟩
      = (clampedIntegralUnbounded E₂).toFun ⟨x, hxE₂⟩ := by
  apply @ext_inner_right ℂ
  intro y
  rw [← hE₁.2 x hxT hxE₁ y, ← hE₂.2 x hxT hxE₂ y]

#check @clampedIntegralUnbounded_eq_of_representsC

open ProjectionValuedMeasure in
/-- **Domain agreement at the clamp grade.** Two PVMs representing the same
operator have the same clamped-integral domain — immediately from the first
component of each hypothesis, via `T`'s domain as the common value.

The companion to `clampedIntegralUnbounded_eq_of_representsC`: together they
say the two clamped integrals are the *same unbounded operator*, which is the
uniqueness statement the migrated chain needs. -/
theorem clampedIntegralUnbounded_domain_eq_of_representsC
    (T : UnboundedOperator H) (E₁ E₂ : ProjectionValuedMeasure H)
    (hE₁ : PVMRepresentsC T E₁) (hE₂ : PVMRepresentsC T E₂) :
    ((clampedIntegralUnbounded E₁).domain : Set H)
      = ((clampedIntegralUnbounded E₂).domain : Set H) := by
  rw [← hE₁.1, ← hE₂.1]

#check @clampedIntegralUnbounded_domain_eq_of_representsC

-- s828: the foot of the migrated chain is pure kernel. These are what make
-- `prop-2026-08-12-009`'s claim — that the clamp grade carries the same
-- uniqueness content with none of the refuted axiom — a build invariant
-- rather than a proposal's assertion.
assert_pure_kernel clampedIntegralUnbounded_eq_of_representsC
assert_pure_kernel clampedIntegralUnbounded_domain_eq_of_representsC

end PhysProof

-- ============================================================
-- Sorry regression guards: the clamp calculus is entirely sorry-free.
namespace PhysProof
assert_no_sorry ProjectionValuedMeasure.clampId_continuous
assert_no_sorry ProjectionValuedMeasure.norm_clampId_le
assert_no_sorry ProjectionValuedMeasure.clampId_bdd
assert_no_sorry ProjectionValuedMeasure.norm_clampId_le_abs
assert_no_sorry ProjectionValuedMeasure.clampId_of_abs_le
assert_no_sorry ProjectionValuedMeasure.norm_sub_clampId_le_abs
assert_no_sorry SpectralMeasure.RepresentsC
assert_no_sorry ProjectionValuedMeasure.clampId_conj_mul_re_nonneg
assert_no_sorry ProjectionValuedMeasure.clampId_normSq_le_conj_mul_re
assert_no_sorry ProjectionValuedMeasure.clampId_conj_mul_sub_re_nonneg
assert_no_sorry ProjectionValuedMeasure.clampIntegral
assert_no_sorry ProjectionValuedMeasure.norm_sq_le_re_inner_clampIntegral
assert_no_sorry ProjectionValuedMeasure.norm_clampIntegral_mono
assert_no_sorry ProjectionValuedMeasure.cauchySeq_clampIntegrals
assert_no_sorry ProjectionValuedMeasure.clampDomain
assert_no_sorry ProjectionValuedMeasure.proj_window_mem_clampDomain
assert_no_sorry ProjectionValuedMeasure.clampDomain_dense
assert_no_sorry ProjectionValuedMeasure.clampLinearMap
assert_no_sorry ProjectionValuedMeasure.clampedIntegralUnbounded
assert_no_sorry ProjectionValuedMeasure.mem_clampDomain_iff
assert_no_sorry ProjectionValuedMeasure.clampedIntegralUnbounded_apply_eq_of_tendsto
end PhysProof
-- ============================================================
