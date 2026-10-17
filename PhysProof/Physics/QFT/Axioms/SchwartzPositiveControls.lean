/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Axioms.SchwartzTestFunctions
import PhysProof.Util.AssertPureKernel

/-!
# Controls for the Schwartz OS prototype

`SchwartzTestFunctions.lean` builds, for one order `n` and one bilinear form `B`, a
reflection-twisted pairing, its null quotient `OSPreHilbert B hB` and a time-translation
semigroup on it. Its only reflection-positive example is the factorized form
`reflectedProductForm L`, `B(f, g) = L(θ f) · L g`. Its only theorem that such a quotient
is nontrivial is at `n = 0` (`osPreHilbert_reflectedProductForm_integral_zero_nontrivial`);
at every `n` it shows only that the form is nonzero on `Test n`, using `unitBump n`, which
is not supported in positive time for `n ≥ 1`. A read-only review on 2026-10-17
(`META/claude-project/schwartz-layer-review-2026-10-17.md`) found the Lean sound but
nothing in it exercised on a model with nontrivial dynamics. Mischa approved the review's
recommendations the same day (DIRECTIVES.md, "Schwartz OS prototype: controls before more
generic lemmas"): further generic lemmas on `OSPreHilbert` / `osTimeTranslate` for an
arbitrary `B` are paused until the reflection-positivity specification review, and a model
with real dynamics comes first. This file supplies controls toward that. It does not lift
the pause, and it changes no statement of the prototype.

* §1 A positive-time witness at every `n`: the unit bump shifted forward in Euclidean
  time by `2` (the default bump's outer radius). The quotient of
  `reflectedProductForm (integral n)` is nontrivial at every `n`, of rank exactly `1`.
* §2 Degeneracy of the factorized family: for every continuous `L` the quotient of
  `reflectedProductForm L` has rank at most `1`, and the form is block-translation
  invariant iff `L` is. In that case the time translation is the identity, so no
  member of this family that admits `osTimeTranslate` shows decay.
* §3 Decay controls. *Failing control:* for `reflectedProductForm (integral n)` no bound
  `⟪x, T(t) x⟫ ≤ C e^{-m t} ⟪x, x⟫` with `m > 0` holds, at any `n`. *Satisfying
  control:* the time kernel `B(u, v) = ∫∫ u(x) v(y) e^{-|x₀ - y₀|}` on `Test 1` is
  reflection positive (in the single-order sense of `IsOSReflectionPositive`) and
  block-translation invariant, its quotient has rank exactly `1`, and
  `T(t) = e^{-t} • id`.
* §4 Not a control: a composition lemma recording that `permute` is a right action.

**Scope.** None of this is a Schwinger family, an OS model in the sense of acceptance
item 2 of `docs/STATEMENT-REPAIRS.md`, or a mass-gap definition. The §3 failing and
satisfying controls test the single bound `⟪x, T(t) x⟫ ≤ C e^{-m t} ⟪x, x⟫` at one order;
they are not the mass-gap controls that item 2 asks for. Both concrete quotients here are
one-dimensional, so every operator on them is a scalar: there is no vacuum vector and no
second eigenvalue, the time-kernel decay is uniform decay of every vector rather than a gap
above a ground state, and every Cauchy–Schwarz and log-convexity inequality of
`SchwartzTestFunctions.lean` §9–11 holds with equality on them. So these controls do not
test those lemmas where they could fail. The time kernel is constant in the spatial
coordinates, so the form sees only the spatial integrals of its arguments; its rate `1` is
the kernel's parameter, not a spectral gap. It is a toy whose only job is to be a model on
which a decay statement is not vacuous. The reflection-positivity specification itself is
still open (decision `s920-ostheory-test-function-restatement`).
-/
set_option autoImplicit false
noncomputable section
open MeasureTheory

namespace PhysProof.OSSchwartz

/-! ## 1. A positive-time witness at every `n` -/

/-- `unitBump n` vanishes off the open ball of radius `2` (Mathlib's default
`ContDiffBump` has `rIn = 1`, `rOut = 2`). -/
theorem unitBump_eq_zero_of_two_le_norm {n : ℕ} (y : Configuration n) (hy : 2 ≤ ‖y‖) :
    unitBump n y = 0 := by
  let b : ContDiffBump (0 : Configuration n) := default
  change b.normed MeasureTheory.volume y = 0
  rw [← Function.notMem_support, b.support_normed_eq]
  simp only [Metric.mem_ball, dist_zero_right, not_lt]
  exact hy

/-- `unitBump n` is strictly positive at the origin. -/
theorem unitBump_pos_at_zero (n : ℕ) : 0 < unitBump n 0 := by
  let b : ContDiffBump (0 : Configuration n) := default
  change 0 < b.normed MeasureTheory.volume 0
  rw [b.normed_def]
  exact div_pos (b.pos_of_mem_ball (Metric.mem_ball_self b.rOut_pos)) b.integral_pos

/-- For `n ≥ 1` the unshifted `unitBump n` is *not* supported in positive time: it is
positive at the origin, whose block times are `0`. So `unitBump n` cannot witness a
nonzero quotient class for `n ≥ 1`; the prototype's quotient witness `zeroPointUnitBump`
is at `n = 0` only. -/
theorem unitBump_not_supportedInPositiveTime {n : ℕ} (hn : 0 < n) :
    ¬ SupportedInPositiveTime (unitBump n) := by
  intro h
  have h0 : unitBump n 0 = 0 := h 0 ⟨⟨0, hn⟩, by simp⟩
  exact (unitBump_pos_at_zero n).ne' h0

/-- The unit bump shifted forward in every block time by `2`. -/
def shiftedBump (n : ℕ) : Test n :=
  blockTranslate (timeSpacetime 2) (unitBump n)

theorem shiftedBump_supportedInPositiveTime (n : ℕ) :
    SupportedInPositiveTime (shiftedBump n) := by
  intro x ⟨k, hk⟩
  rw [shiftedBump, blockTranslate_apply]
  apply unitBump_eq_zero_of_two_le_norm
  let i : Fin (4 * n) := ⟨4 * (k : ℕ), by omega⟩
  have hsub : WithLp.equiv 2 (Fin (4 * n) → ℝ) (x - blockDisp n (timeSpacetime 2)) i =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x i -
        WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockDisp n (timeSpacetime 2)) i := rfl
  have hmod : (⟨(i : ℕ) % 4, by omega⟩ : Fin 4) = 0 := by
    ext
    change (4 * (k : ℕ)) % 4 = 0
    omega
  have hd : WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockDisp n (timeSpacetime 2)) i = 2 := by
    rw [blockDisp_coord, hmod, timeSpacetime_coord]
    simp
  have h1 : |WithLp.equiv 2 (Fin (4 * n) → ℝ) (x - blockDisp n (timeSpacetime 2)) i| ≤
      ‖x - blockDisp n (timeSpacetime 2)‖ := by
    simpa [Real.norm_eq_abs] using PiLp.norm_apply_le (x - blockDisp n (timeSpacetime 2)) i
  rw [hsub, hd] at h1
  have hk' : WithLp.equiv 2 (Fin (4 * n) → ℝ) x i ≤ 0 := hk
  rw [abs_of_neg (by linarith)] at h1
  linarith

/-- The shifted bump as an element of the positive-time submodule. -/
def shiftedBumpPT (n : ℕ) : positiveTimeSubmodule n :=
  ⟨shiftedBump n, shiftedBump_supportedInPositiveTime n⟩

theorem integral_shiftedBump (n : ℕ) : integral n (shiftedBump n) = 1 := by
  rw [shiftedBump, integral_blockTranslate, integral_unitBump]

/-- The class of the shifted bump has OS norm `1`, at every `n`. -/
theorem osInnerProduct_shiftedBump_self (n : ℕ) :
    osInnerProduct (reflectedProductForm (integral n))
      (isOSReflectionPositive_reflectedProductForm (integral n))
      (osQuotientMk _ _ (shiftedBumpPT n)) (osQuotientMk _ _ (shiftedBumpPT n)) = 1 := by
  rw [osInnerProduct_mk_mk, positiveTimeReflectionPairing_reflectedProductForm_apply]
  change integral n (shiftedBump n) * integral n (shiftedBump n) = 1
  rw [integral_shiftedBump, mul_one]

/-- **The OS quotient of `reflectedProductForm (integral n)` is nontrivial at every `n`**,
witnessed by a genuinely positive-time test function (not only at `n = 0`). -/
theorem osPreHilbert_reflectedProductForm_integral_nontrivial (n : ℕ) :
    Nontrivial (OSPreHilbert (reflectedProductForm (integral n))
      (isOSReflectionPositive_reflectedProductForm (integral n))) :=
  ⟨⟨osQuotientMk _ _ (shiftedBumpPT n), 0, by
    rw [Ne, osQuotientMk_reflectedProductForm_eq_zero_iff]
    change integral n (shiftedBump n) ≠ 0
    rw [integral_shiftedBump]
    exact one_ne_zero⟩⟩

/-! ## 2. Degeneracy of the factorized family `reflectedProductForm L` -/

/-- The OS quotient of `reflectedProductForm L` maps linearly into `ℝ` by `[f] ↦ L f`. -/
def reflectedProductFormQuotientEval {n : ℕ} (L : Functional n) :
    OSPreHilbert (reflectedProductForm L) (isOSReflectionPositive_reflectedProductForm L)
      →ₗ[ℝ] ℝ :=
  (osNullSubmodule (reflectedProductForm L) (isOSReflectionPositive_reflectedProductForm L)).liftQ
    (L.toLinearMap.comp (positiveTimeSubmodule n).subtype)
    (by
      intro f hf
      rw [LinearMap.mem_ker]
      have h := (mem_osNullSubmodule_iff _ _ f).mp hf
      rw [positiveTimeReflectionPairing_reflectedProductForm_apply] at h
      simpa using mul_self_eq_zero.mp h)

theorem reflectedProductFormQuotientEval_injective {n : ℕ} (L : Functional n) :
    Function.Injective (reflectedProductFormQuotientEval L) := by
  rw [← LinearMap.ker_eq_bot, LinearMap.ker_eq_bot']
  intro x hx
  obtain ⟨f, rfl⟩ := osQuotientMk_surjective _ _ x
  rw [osQuotientMk_reflectedProductForm_eq_zero_iff]
  simpa [reflectedProductFormQuotientEval, osQuotientMk] using hx

/-- **Rank at most one.** For every continuous `L` and every `n`, the OS quotient of the
factorized form `reflectedProductForm L` has rank at most `1`. -/
theorem rank_osPreHilbert_reflectedProductForm_le_one {n : ℕ} (L : Functional n) :
    Module.rank ℝ (OSPreHilbert (reflectedProductForm L)
      (isOSReflectionPositive_reflectedProductForm L)) ≤ 1 := by
  simpa using LinearMap.rank_le_of_injective (reflectedProductFormQuotientEval L)
    (reflectedProductFormQuotientEval_injective L)

/-- **Rank exactly one** for `L = integral n`, at every `n`. -/
theorem rank_osPreHilbert_reflectedProductForm_integral (n : ℕ) :
    Module.rank ℝ (OSPreHilbert (reflectedProductForm (integral n))
      (isOSReflectionPositive_reflectedProductForm (integral n))) = 1 := by
  haveI := osPreHilbert_reflectedProductForm_integral_nontrivial n
  apply le_antisymm (rank_osPreHilbert_reflectedProductForm_le_one (integral n))
  exact Cardinal.one_le_iff_pos.mpr (rank_pos_iff_nontrivial.mpr inferInstance)

/-- Positivity of the factorized form holds for *every* test function: the positive-time
support condition is not used. -/
theorem reflectedProductForm_reflect_self_nonneg {n : ℕ} (L : Functional n) (f : Test n) :
    0 ≤ reflectedProductForm L (timeReflect f) f := by
  rw [reflectedProductForm_apply, timeReflect_involutive]
  exact mul_self_nonneg (L f)

theorem isBlockTranslateInvariant_reflectedProductForm_of_invariant {n : ℕ} {L : Functional n}
    (hL : ∀ (a : Spacetime) (f : Test n), L (blockTranslate a f) = L f) :
    IsBlockTranslateInvariant (reflectedProductForm L) := by
  intro a f g
  simp only [reflectedProductForm_apply, timeReflect_blockTranslate, hL]

/-- A translation-invariant `L` gives the identity time translation on the quotient. -/
theorem osTimeTranslate_reflectedProductForm_eq_id_of_invariant {n : ℕ} (L : Functional n)
    (hL : ∀ (a : Spacetime) (f : Test n), L (blockTranslate a f) = L f)
    (hT : IsBlockTranslateInvariant (reflectedProductForm L)) (t : ℝ) (ht : 0 ≤ t) :
    osTimeTranslate (reflectedProductForm L) (isOSReflectionPositive_reflectedProductForm L)
      hT t ht = LinearMap.id := by
  apply LinearMap.ext
  intro x
  obtain ⟨f, rfl⟩ := osQuotientMk_surjective _ _ x
  rw [osTimeTranslate_mk, LinearMap.id_apply, osQuotientMk_eq_iff,
    positiveTimeReflectionPairing_reflectedProductForm_apply]
  have : L ((positiveTimeBlockTranslate (timeSpacetime t)
      (by simpa [timeSpacetime_coord] using ht) f - f : positiveTimeSubmodule n) : Test n) = 0 := by
    rw [Submodule.coe_sub, coe_positiveTimeBlockTranslate, map_sub, hL, sub_self]
  rw [this, mul_zero]

/-- Algebraic step: block-translation invariance of the factorized form makes `L ∘ τ_a` a
scalar multiple of `L`. -/
theorem blockTranslate_eq_scalar_mul_of_isBlockTranslateInvariant {n : ℕ} {L : Functional n}
    (hT : IsBlockTranslateInvariant (reflectedProductForm L))
    {g0 : Test n} (hg0 : L g0 ≠ 0) (a : Spacetime) (g : Test n) :
    L (blockTranslate a g) = L (blockTranslate a g0) / L g0 * L g := by
  have h1 := hT a (timeReflect g0) g0
  have h2 := hT a (timeReflect g0) g
  simp only [reflectedProductForm_apply, timeReflect_involutive] at h1 h2
  set A := L (timeReflect (blockTranslate a (timeReflect g0)))
  have hA : A ≠ 0 := by
    intro h
    rw [h, zero_mul] at h1
    exact hg0 (mul_self_eq_zero.mp h1.symm)
  rw [div_mul_eq_mul_div, eq_div_iff hg0]
  apply mul_left_cancel₀ hA
  linear_combination (L g0) * h2 - (L g) * h1

/-- Analytic step: continuity of `L` on Schwartz space bounds `L` on translates of a fixed
test function polynomially in the displacement. -/
theorem functional_translate_growth {n : ℕ} (L : Functional n) (g : Test n) :
    ∃ C : ℝ, ∃ K : ℕ, 0 ≤ C ∧
      ∀ d : Configuration n, |L (translate d g)| ≤ C * (1 + ‖d‖) ^ K := by
  let q : Seminorm ℝ (Test n) := (normSeminorm ℝ ℝ).comp L.toLinearMap
  have hq : Continuous q := continuous_norm.comp L.continuous
  obtain ⟨s, C, -, hle⟩ :=
    Seminorm.bound_of_continuous (schwartz_withSeminorms ℝ (Configuration n) ℝ) q hq
  let K := s.sup Prod.fst
  let J := s.sup Prod.snd
  let S := (Finset.Iic (K, J)).sup (fun m => SchwartzMap.seminorm ℝ m.1 m.2) g
  have hS : 0 ≤ S := apply_nonneg _ _
  refine ⟨(C : ℝ) * (2 ^ K * S), K, by positivity, fun d => ?_⟩
  have hsemi : ∀ i ∈ s, schwartzSeminormFamily ℝ (Configuration n) ℝ i (translate d g) ≤
      (1 + ‖d‖) ^ K * (2 ^ K * S) := by
    rintro ⟨k, j⟩ hi
    have hk : k ≤ K := Finset.le_sup (f := Prod.fst) hi
    have hj : j ≤ J := Finset.le_sup (f := Prod.snd) hi
    refine SchwartzMap.seminorm_le_bound ℝ k j _ (by positivity) (fun x => ?_)
    have hD : iteratedFDeriv ℝ j (translate d g) x = iteratedFDeriv ℝ j g (x - d) := by
      have : (translate d g : Configuration n → ℝ) = fun z => g (z - d) := rfl
      rw [this, iteratedFDeriv_comp_sub]
    rw [hD]
    have h1 : ‖x‖ ^ k ≤ (1 + ‖x‖) ^ K :=
      (pow_le_pow_left₀ (norm_nonneg _) (by linarith) k).trans
        (pow_le_pow_right₀ (by linarith [norm_nonneg x]) hk)
    have h2 : 1 + ‖x‖ ≤ (1 + ‖x - d‖) * (1 + ‖d‖) := by
      have := norm_le_norm_sub_add x d
      nlinarith [norm_nonneg (x - d), norm_nonneg d]
    have h3 := SchwartzMap.one_add_le_sup_seminorm_apply (𝕜 := ℝ) (m := (K, J)) (k := K)
      (n := j) le_rfl hj g (x - d)
    calc ‖x‖ ^ k * ‖iteratedFDeriv ℝ j g (x - d)‖
        ≤ (1 + ‖x‖) ^ K * ‖iteratedFDeriv ℝ j g (x - d)‖ := by gcongr
      _ ≤ ((1 + ‖x - d‖) * (1 + ‖d‖)) ^ K * ‖iteratedFDeriv ℝ j g (x - d)‖ := by gcongr
      _ = (1 + ‖d‖) ^ K * ((1 + ‖x - d‖) ^ K * ‖iteratedFDeriv ℝ j g (x - d)‖) := by
        rw [mul_pow]; ring
      _ ≤ (1 + ‖d‖) ^ K * (2 ^ K * S) := by gcongr
  have hsup := Seminorm.finset_sup_apply_le (by positivity) hsemi
  have hq' := Seminorm.le_def.mp hle (translate d g)
  have hqd : q (translate d g) = |L (translate d g)| := rfl
  rw [hqd, Seminorm.smul_apply, NNReal.smul_def, smul_eq_mul] at hq'
  calc |L (translate d g)| ≤ (C : ℝ) * (s.sup (schwartzSeminormFamily ℝ (Configuration n) ℝ))
        (translate d g) := hq'
    _ ≤ (C : ℝ) * ((1 + ‖d‖) ^ K * (2 ^ K * S)) := by gcongr
    _ = (C : ℝ) * (2 ^ K * S) * (1 + ‖d‖) ^ K := by ring

/-- Exponential growth `|r|^k` cannot be bounded by a polynomial in `k` unless `|r| ≤ 1`. -/
theorem abs_le_one_of_pow_le_poly {r A M D : ℝ} {K : ℕ} (hA : 0 < A) (hM : 0 ≤ M)
    (hD : 0 ≤ D) (h : ∀ k : ℕ, |r| ^ k * A ≤ M * (1 + k * D) ^ K) : |r| ≤ 1 := by
  by_contra hr
  push Not at hr
  set M' := M * (1 + D) ^ K + 1 with hM'
  have hM'pos : 0 < M' := by positivity
  have ht := tendsto_pow_const_div_const_pow_of_one_lt K hr
  have hev := ht.eventually (gt_mem_nhds (div_pos hA hM'pos))
  obtain ⟨k, hk, hk1⟩ := (hev.and (Filter.eventually_ge_atTop 1)).exists
  have hrk : 0 < |r| ^ k := pow_pos (by linarith) k
  rw [div_lt_div_iff₀ hrk hM'pos] at hk
  have hkr : (1 : ℝ) ≤ k := by exact_mod_cast hk1
  have hpoly : (1 + k * D) ^ K ≤ (1 + D) ^ K * (k : ℝ) ^ K := by
    rw [← mul_pow]
    apply pow_le_pow_left₀ (by positivity)
    nlinarith
  have := h k
  have hkK : 0 ≤ (k : ℝ) ^ K := by positivity
  nlinarith [mul_le_mul_of_nonneg_left hpoly hM]

/-- **Block-translation invariance of the factorized form forces invariance of `L`.**
The algebraic step (`blockTranslate_eq_scalar_mul_of_isBlockTranslateInvariant`) gives
`L ∘ τ_a = c(a) · L` for a multiplicative character `c ≥ 0`, and that step alone does not
exclude `c(a) = e^{-m a₀}`. This proof excludes it with the polynomial growth bound
`functional_translate_growth`, which uses the continuity of `L`. That is the route taken
here; continuity is not claimed to be necessary. -/
theorem invariant_of_isBlockTranslateInvariant_reflectedProductForm {n : ℕ} (L : Functional n)
    (hT : IsBlockTranslateInvariant (reflectedProductForm L)) :
    ∀ (a : Spacetime) (f : Test n), L (blockTranslate a f) = L f := by
  by_cases hL : ∀ g, L g = 0
  · intro a f
    rw [hL, hL]
  push Not at hL
  obtain ⟨g0, hg0⟩ := hL
  let c : Spacetime → ℝ := fun a => L (blockTranslate a g0) / L g0
  have hc : ∀ a g, L (blockTranslate a g) = c a * L g := fun a g =>
    blockTranslate_eq_scalar_mul_of_isBlockTranslateInvariant hT hg0 a g
  have hc0 : c 0 = 1 := by
    change L (blockTranslate 0 g0) / L g0 = 1
    rw [blockTranslate_zero, div_self hg0]
  have hmul : ∀ a b, c (a + b) = c a * c b := by
    intro a b
    have h := hc (a + b) g0
    rw [blockTranslate_add, hc a, hc b] at h
    apply mul_right_cancel₀ hg0
    linear_combination -h
  have hpow : ∀ (a : Spacetime) (k : ℕ),
      L (translate (k • blockDisp n a) g0) = c a ^ k * L g0 := by
    intro a k
    induction k with
    | zero =>
      have : translate (0 • blockDisp n a) g0 = g0 := by
        ext x
        simp [translate_apply]
      rw [this, pow_zero, one_mul]
    | succ k ih =>
      have : translate ((k + 1) • blockDisp n a) g0 =
          blockTranslate a (translate (k • blockDisp n a) g0) := by
        ext x
        simp only [blockTranslate_apply, translate_apply, succ_nsmul]
        congr 1
        abel
      rw [this, hc, ih, pow_succ]
      ring
  obtain ⟨C, K, hC, hgrowth⟩ := functional_translate_growth L g0
  have hle1 : ∀ a, |c a| ≤ 1 := by
    intro a
    refine abs_le_one_of_pow_le_poly (K := K) (abs_pos.mpr hg0) hC
      (norm_nonneg (blockDisp n a)) (fun k => ?_)
    have h := hgrowth (k • blockDisp n a)
    rw [hpow, abs_mul, abs_pow] at h
    calc |c a| ^ k * |L g0| ≤ C * (1 + ‖k • blockDisp n a‖) ^ K := h
      _ ≤ C * (1 + k * ‖blockDisp n a‖) ^ K := by
        gcongr
        exact norm_nsmul_le
  have hnonneg : ∀ a, 0 ≤ c a := by
    intro a
    have : a = (2⁻¹ : ℝ) • a + (2⁻¹ : ℝ) • a := by
      rw [← add_smul]
      norm_num
    rw [this, hmul]
    exact mul_self_nonneg _
  have hone : ∀ a, c a = 1 := by
    intro a
    have hprod : c a * c (-a) = 1 := by rw [← hmul, add_neg_cancel, hc0]
    have ha := hle1 a
    have hb := hle1 (-a)
    rw [abs_of_nonneg (hnonneg a)] at ha
    rw [abs_of_nonneg (hnonneg (-a))] at hb
    nlinarith [hnonneg a, hnonneg (-a)]
  intro a f
  rw [hc, hone, one_mul]

theorem isBlockTranslateInvariant_reflectedProductForm_iff {n : ℕ} (L : Functional n) :
    IsBlockTranslateInvariant (reflectedProductForm L) ↔
      ∀ (a : Spacetime) (f : Test n), L (blockTranslate a f) = L f :=
  ⟨invariant_of_isBlockTranslateInvariant_reflectedProductForm L,
    isBlockTranslateInvariant_reflectedProductForm_of_invariant⟩

/-- **Every factorized witness that admits `osTimeTranslate` has trivial time evolution.**
So no decay or gap statement can be tested on the family `reflectedProductForm L`. -/
theorem osTimeTranslate_reflectedProductForm_eq_id {n : ℕ} (L : Functional n)
    (hT : IsBlockTranslateInvariant (reflectedProductForm L)) (t : ℝ) (ht : 0 ≤ t) :
    osTimeTranslate (reflectedProductForm L) (isOSReflectionPositive_reflectedProductForm L)
      hT t ht = LinearMap.id :=
  osTimeTranslate_reflectedProductForm_eq_id_of_invariant L
    (invariant_of_isBlockTranslateInvariant_reflectedProductForm L hT) hT t ht

/-! ## 3. Decay controls -/

/-- **Failing control.** For the prototype's own witness `reflectedProductForm (integral n)`
no exponential decay bound holds, at any `n` and with any prefactor `C`: the time
translation is the identity and the shifted bump has OS norm `1`. -/
theorem reflectedProductForm_integral_not_exponential_decay (n : ℕ) :
    ¬ ∃ m > 0, ∃ C : ℝ, ∀ (t : ℝ) (ht : 0 ≤ t)
      (x : OSPreHilbert (reflectedProductForm (integral n))
        (isOSReflectionPositive_reflectedProductForm (integral n))),
      osInnerProduct _ _ x (osTimeTranslate _ _
          (isBlockTranslateInvariant_reflectedProductForm_integral n) t ht x) ≤
        C * Real.exp (-m * t) * osInnerProduct _ _ x x := by
  rintro ⟨m, hm, C, hdecay⟩
  set t : ℝ := (|C| + 1) / m with ht_def
  have ht : 0 ≤ t := by positivity
  have h1 := hdecay t ht (osQuotientMk _ _ (shiftedBumpPT n))
  rw [osTimeTranslate_reflectedProductForm_eq_id, LinearMap.id_apply,
    osInnerProduct_shiftedBump_self, mul_one] at h1
  have hmt : m * t = |C| + 1 := by
    rw [ht_def]
    field_simp
  have hexp : Real.exp (-m * t) ≤ 1 / (|C| + 2) := by
    rw [neg_mul, hmt, Real.exp_neg, ← one_div]
    apply one_div_le_one_div_of_le (by positivity)
    have := Real.add_one_le_exp (|C| + 1)
    linarith
  have hC : C * Real.exp (-m * t) ≤ |C| * (1 / (|C| + 2)) := by
    calc C * Real.exp (-m * t) ≤ |C| * Real.exp (-m * t) := by
          gcongr
          exact le_abs_self C
      _ ≤ |C| * (1 / (|C| + 2)) := by gcongr
  have hlt : |C| * (1 / (|C| + 2)) < 1 := by
    rw [mul_one_div, div_lt_one (by positivity)]
    linarith
  linarith

/-! ### Satisfying control: the time kernel `e^{-|x₀ - y₀|}` on `Test 1` -/

/-- The Euclidean time coordinate of a one-point configuration. -/
def timeCoord₁ : Configuration 1 →L[ℝ] ℝ := EuclideanSpace.proj (0 : Fin (4 * 1))

theorem timeCoord₁_eq (x : Configuration 1) :
    timeCoord₁ x = WithLp.equiv 2 (Fin (4 * 1) → ℝ) x ⟨4 * ((0 : Fin 1) : ℕ), by omega⟩ :=
  rfl

/-- The time kernel `K(x, y) = e^{-|x₀ - y₀|}`, constant in the spatial coordinates. -/
def timeKernel (p : Configuration 1 × Configuration 1) : ℝ :=
  Real.exp (-|timeCoord₁ p.1 - timeCoord₁ p.2|)

theorem timeKernel_continuous : Continuous timeKernel := by
  unfold timeKernel
  exact Real.continuous_exp.comp ((continuous_abs.comp
    ((timeCoord₁.continuous.comp continuous_fst).sub
      (timeCoord₁.continuous.comp continuous_snd))).neg)

theorem norm_timeKernel_le (p : Configuration 1 × Configuration 1) : ‖timeKernel p‖ ≤ 1 := by
  unfold timeKernel
  rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
  exact Real.exp_le_one_iff.mpr (neg_nonpos.mpr (abs_nonneg _))

theorem integrable_timeKernel_mul (f g : Test 1) :
    Integrable (fun p : Configuration 1 × Configuration 1 => f p.1 * g p.2 * timeKernel p) :=
  (f.integrable.mul_prod g.integrable).mul_bdd (c := 1)
    timeKernel_continuous.aestronglyMeasurable (ae_of_all _ norm_timeKernel_le)

/-- The value `∫∫ f(x) g(y) e^{-|x₀ - y₀|} dx dy`. -/
def timeKernelPairing (f g : Test 1) : ℝ :=
  ∫ p : Configuration 1 × Configuration 1, f p.1 * g p.2 * timeKernel p

/-- The time-kernel bilinear form on `Test 1`. -/
def timeKernelForm : Test 1 →ₗ[ℝ] Test 1 →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ timeKernelPairing
    (fun f1 f2 g => by
      unfold timeKernelPairing
      rw [← integral_add (integrable_timeKernel_mul f1 g) (integrable_timeKernel_mul f2 g)]
      congr 1; ext p; simp [add_mul])
    (fun c f g => by
      unfold timeKernelPairing
      rw [smul_eq_mul, ← integral_const_mul]
      congr 1; ext p; simp [mul_assoc])
    (fun f g1 g2 => by
      unfold timeKernelPairing
      rw [← integral_add (integrable_timeKernel_mul f g1) (integrable_timeKernel_mul f g2)]
      congr 1; ext p; simp [mul_add, add_mul])
    (fun c f g => by
      unfold timeKernelPairing
      rw [smul_eq_mul, ← integral_const_mul]
      congr 1; ext p; simp only [SchwartzMap.smul_apply, smul_eq_mul]; ring)

theorem timeKernelForm_apply (f g : Test 1) : timeKernelForm f g = timeKernelPairing f g := rfl

/-- Block time reflection on `Configuration 1` as a linear isometry. -/
def timeReflectIsometry₁ : Configuration 1 ≃ₗᵢ[ℝ] Configuration 1 :=
  { timeReflectLinearEquiv 1 with
    norm_map' := by
      intro x
      change ‖timeReflectConfig 1 x‖ = ‖x‖
      rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq]
      congr 1
      refine Finset.sum_congr rfl fun i _ => ?_
      have h := timeReflectConfig_coord 1 x i
      change (timeReflectConfig 1 x).ofLp i = _ at h
      change ‖(timeReflectConfig 1 x).ofLp i‖ ^ 2 = ‖x.ofLp i‖ ^ 2
      rw [h]
      split_ifs <;> simp }

theorem timeCoord₁_timeReflect (x : Configuration 1) :
    timeCoord₁ (timeReflectConfig 1 x) = -timeCoord₁ x := by
  rw [timeCoord₁_eq, timeCoord₁_eq, timeReflectConfig_coord]
  rw [if_pos (by norm_num)]

/-- The Laplace-type integral `ℓ f = ∫ f(x) e^{-x₀} dx`. It is a plain function
`Test 1 → ℝ`, not a `Functional 1`: for a Schwartz `f` that decays slowly as `x₀ → -∞` the
integrand is not integrable and the Bochner integral is `0`, so `ℓ` is not linear on all of
`Test 1`. On positive-time test functions it factorizes the reflected time-kernel pairing
(`timeKernelForm_timeReflect_eq`). -/
def timeKernelLaplace (f : Test 1) : ℝ :=
  ∫ x : Configuration 1, f x * Real.exp (-timeCoord₁ x)

theorem eq_zero_of_supportedInPositiveTime_of_timeCoord₁_nonpos {f : Test 1}
    (hf : SupportedInPositiveTime f) {x : Configuration 1} (hx : timeCoord₁ x ≤ 0) :
    f x = 0 :=
  hf x ⟨0, by rw [← timeCoord₁_eq]; exact hx⟩

/-- On positive-time test functions the reflected pairing factorizes:
`B(θ f, g) = ℓ f · ℓ g`. The positive-time hypotheses are used. -/
theorem timeKernelForm_timeReflect_eq {f g : Test 1} (hf : SupportedInPositiveTime f)
    (hg : SupportedInPositiveTime g) :
    timeKernelForm (timeReflect f) g = timeKernelLaplace f * timeKernelLaplace g := by
  rw [timeKernelForm_apply]
  unfold timeKernelPairing
  have hpt : ∀ p : Configuration 1 × Configuration 1,
      (timeReflect f) p.1 * g p.2 * timeKernel p =
        (f (timeReflectConfig 1 p.1) * Real.exp (timeCoord₁ p.1)) *
          (g p.2 * Real.exp (-timeCoord₁ p.2)) := by
    intro p
    rw [timeReflect_apply]
    by_cases hx : 0 ≤ timeCoord₁ p.1
    · have : f (timeReflectConfig 1 p.1) = 0 :=
        eq_zero_of_supportedInPositiveTime_of_timeCoord₁_nonpos hf
          (by rw [timeCoord₁_timeReflect]; linarith)
      simp [this]
    by_cases hy : timeCoord₁ p.2 ≤ 0
    · have : g p.2 = 0 := eq_zero_of_supportedInPositiveTime_of_timeCoord₁_nonpos hg hy
      simp [this]
    push Not at hx hy
    unfold timeKernel
    rw [abs_of_neg (by linarith), neg_neg,
      show timeCoord₁ p.1 - timeCoord₁ p.2 = timeCoord₁ p.1 + -timeCoord₁ p.2 by ring,
      Real.exp_add]
    ring
  simp_rw [hpt]
  rw [show (volume : Measure (Configuration 1 × Configuration 1)) = volume.prod volume from rfl,
    integral_prod_mul (fun x : Configuration 1 => f (timeReflectConfig 1 x) *
        Real.exp (timeCoord₁ x))
      (fun y : Configuration 1 => g y * Real.exp (-timeCoord₁ y))]
  congr 1
  unfold timeKernelLaplace
  have h := MeasureTheory.integral_comp timeReflectIsometry₁
    (fun y : Configuration 1 => f y * Real.exp (-timeCoord₁ y))
  rw [← h]
  congr 1
  ext x
  change f (timeReflectConfig 1 x) * Real.exp (timeCoord₁ x) =
    f (timeReflectConfig 1 x) * Real.exp (-timeCoord₁ (timeReflectConfig 1 x))
  rw [timeCoord₁_timeReflect, neg_neg]

theorem isOSReflectionPositive_timeKernelForm : IsOSReflectionPositive timeKernelForm where
  symm f g hf hg := by
    rw [timeKernelForm_timeReflect_eq hf hg, timeKernelForm_timeReflect_eq hg hf, mul_comm]
  nonneg f hf := by
    rw [timeKernelForm_timeReflect_eq hf hf]
    exact mul_self_nonneg _

theorem isBlockTranslateInvariant_timeKernelForm : IsBlockTranslateInvariant timeKernelForm := by
  intro a f g
  rw [timeKernelForm_apply, timeKernelForm_apply]
  unfold timeKernelPairing
  have hK : ∀ p : Configuration 1 × Configuration 1,
      timeKernel (p - (blockDisp 1 a, blockDisp 1 a)) = timeKernel p := by
    intro p
    unfold timeKernel
    simp only [Prod.fst_sub, Prod.snd_sub, map_sub]
    ring_nf
  rw [show (volume : Measure (Configuration 1 × Configuration 1)) =
    (volume : Measure (Configuration 1)).prod (volume : Measure (Configuration 1)) from rfl]
  have := integral_sub_right_eq_self
    (μ := (volume : Measure (Configuration 1)).prod (volume : Measure (Configuration 1)))
    (fun p : Configuration 1 × Configuration 1 => f p.1 * g p.2 * timeKernel p)
    (blockDisp 1 a, blockDisp 1 a)
  rw [← this]
  congr 1
  ext p
  simp only [blockTranslate_apply]
  rw [hK p]
  simp [Prod.fst_sub, Prod.snd_sub]

theorem positiveTimeReflectionPairing_timeKernelForm (u v : positiveTimeSubmodule 1) :
    positiveTimeReflectionPairing timeKernelForm u v =
      timeKernelLaplace u * timeKernelLaplace v :=
  timeKernelForm_timeReflect_eq u.2 v.2

theorem positiveTimeReflectionPairing_timeKernelForm_sub_smul (u v : positiveTimeSubmodule 1)
    (c : ℝ) :
    positiveTimeReflectionPairing timeKernelForm (u - c • v) (u - c • v) =
      (timeKernelLaplace u - c * timeKernelLaplace v) ^ 2 := by
  simp only [map_sub, map_smul, LinearMap.sub_apply, LinearMap.smul_apply, smul_eq_mul,
    positiveTimeReflectionPairing_timeKernelForm]
  ring

theorem timeKernelLaplace_blockTranslate_time (t : ℝ) (f : Test 1) :
    timeKernelLaplace (blockTranslate (timeSpacetime t) f) =
      Real.exp (-t) * timeKernelLaplace f := by
  unfold timeKernelLaplace
  have hd : timeCoord₁ (blockDisp 1 (timeSpacetime t)) = t := by
    rw [timeCoord₁_eq]
    rw [blockDisp_coord, timeSpacetime_coord]
    simp
  have := integral_add_right_eq_self (μ := (volume : Measure (Configuration 1)))
    (fun x : Configuration 1 => (blockTranslate (timeSpacetime t) f) x *
      Real.exp (-timeCoord₁ x))
    (blockDisp 1 (timeSpacetime t))
  rw [← this, ← integral_const_mul]
  congr 1
  ext x
  simp only [blockTranslate_apply, add_sub_cancel_right, map_add, hd]
  rw [show -(timeCoord₁ x + t) = -t + -timeCoord₁ x by ring, Real.exp_add]
  ring

/-- **The time evolution of the time-kernel form is `T(t) = e^{-t} • id`.** -/
theorem osTimeTranslate_timeKernelForm (t : ℝ) (ht : 0 ≤ t) :
    osTimeTranslate timeKernelForm isOSReflectionPositive_timeKernelForm
      isBlockTranslateInvariant_timeKernelForm t ht = Real.exp (-t) • LinearMap.id := by
  apply LinearMap.ext
  intro x
  obtain ⟨f, rfl⟩ := osQuotientMk_surjective _ _ x
  rw [osTimeTranslate_mk, LinearMap.smul_apply, LinearMap.id_apply, ← map_smul,
    osQuotientMk_eq_iff]
  have h := positiveTimeReflectionPairing_timeKernelForm_sub_smul
    (positiveTimeBlockTranslate (timeSpacetime t)
      (by simpa [timeSpacetime_coord] using ht) f) f (Real.exp (-t))
  rw [h]
  change (timeKernelLaplace (blockTranslate (timeSpacetime t) (f : Test 1)) -
    Real.exp (-t) * timeKernelLaplace f) ^ 2 = 0
  rw [timeKernelLaplace_blockTranslate_time]
  ring

theorem timeKernelLaplace_shiftedBump_pos : 0 < timeKernelLaplace (shiftedBump 1) := by
  unfold timeKernelLaplace
  have hd : blockDisp 1 (timeSpacetime 2) ∈ Function.support
      (fun x : Configuration 1 => (shiftedBump 1) x * Real.exp (-timeCoord₁ x)) := by
    rw [Function.mem_support, shiftedBump, blockTranslate_apply, sub_self]
    exact mul_ne_zero (unitBump_pos_at_zero 1).ne' (Real.exp_pos _).ne'
  refine Continuous.integral_pos_of_hasCompactSupport_nonneg_nonzero
    (x := blockDisp 1 (timeSpacetime 2)) ?_ ?_ ?_ hd
  · exact (SchwartzMap.continuous _).mul (Real.continuous_exp.comp timeCoord₁.continuous.neg)
  · have hc : HasCompactSupport (fun x : Configuration 1 => (shiftedBump 1) x) :=
      ((default : ContDiffBump (0 : Configuration 1)).hasCompactSupport_normed
        (μ := volume)).comp_homeomorph (Homeomorph.subRight (blockDisp 1 (timeSpacetime 2)))
    exact hc.mul_right (f' := fun x : Configuration 1 => Real.exp (-timeCoord₁ x))
  · intro x
    refine mul_nonneg ?_ (Real.exp_pos _).le
    rw [shiftedBump, blockTranslate_apply]
    exact (default : ContDiffBump (0 : Configuration 1)).nonneg_normed _

theorem osQuotientMk_timeKernelForm_shiftedBump_ne_zero :
    osQuotientMk timeKernelForm isOSReflectionPositive_timeKernelForm (shiftedBumpPT 1) ≠ 0 := by
  rw [Ne, osQuotientMk_eq_zero_iff, positiveTimeReflectionPairing_timeKernelForm]
  exact (mul_pos timeKernelLaplace_shiftedBump_pos timeKernelLaplace_shiftedBump_pos).ne'

theorem osPreHilbert_timeKernelForm_nontrivial :
    Nontrivial (OSPreHilbert timeKernelForm isOSReflectionPositive_timeKernelForm) :=
  ⟨⟨_, 0, osQuotientMk_timeKernelForm_shiftedBump_ne_zero⟩⟩

/-- Every class is a multiple of the shifted bump's class (so, with nontriviality, the
quotient is one-dimensional; see `rank_osPreHilbert_timeKernelForm`). -/
theorem osPreHilbert_timeKernelForm_eq_smul (x : OSPreHilbert timeKernelForm
    isOSReflectionPositive_timeKernelForm) :
    ∃ c : ℝ, x = c • osQuotientMk timeKernelForm isOSReflectionPositive_timeKernelForm
      (shiftedBumpPT 1) := by
  obtain ⟨f, rfl⟩ := osQuotientMk_surjective _ _ x
  refine ⟨timeKernelLaplace (f : Test 1) / timeKernelLaplace (shiftedBump 1), ?_⟩
  rw [← map_smul, osQuotientMk_eq_iff, positiveTimeReflectionPairing_timeKernelForm_sub_smul]
  change (timeKernelLaplace (f : Test 1) -
    timeKernelLaplace (f : Test 1) / timeKernelLaplace (shiftedBump 1) *
      timeKernelLaplace (shiftedBump 1)) ^ 2 = 0
  rw [div_mul_cancel₀ _ timeKernelLaplace_shiftedBump_pos.ne', sub_self]
  ring

/-- **Satisfying decay control:** `⟪x, T(t) x⟫ = e^{-t} ⟪x, x⟫` for every class `x`. -/
theorem osInnerProduct_osTimeTranslate_timeKernelForm (t : ℝ) (ht : 0 ≤ t)
    (x : OSPreHilbert timeKernelForm isOSReflectionPositive_timeKernelForm) :
    osInnerProduct timeKernelForm isOSReflectionPositive_timeKernelForm x
        (osTimeTranslate timeKernelForm isOSReflectionPositive_timeKernelForm
          isBlockTranslateInvariant_timeKernelForm t ht x) =
      Real.exp (-t) * osInnerProduct timeKernelForm isOSReflectionPositive_timeKernelForm x x := by
  rw [osTimeTranslate_timeKernelForm, LinearMap.smul_apply, LinearMap.id_apply, map_smul,
    smul_eq_mul]

/-- **Satisfying decay control, in the failing control's shape:** the bound
`⟪x, T(t) x⟫ ≤ C e^{-m t} ⟪x, x⟫` holds with `m = 1`, `C = 1`. -/
theorem timeKernelForm_exponential_decay :
    ∃ m > 0, ∃ C : ℝ, ∀ (t : ℝ) (ht : 0 ≤ t)
      (x : OSPreHilbert timeKernelForm isOSReflectionPositive_timeKernelForm),
      osInnerProduct timeKernelForm isOSReflectionPositive_timeKernelForm x
          (osTimeTranslate timeKernelForm isOSReflectionPositive_timeKernelForm
            isBlockTranslateInvariant_timeKernelForm t ht x) ≤
        C * Real.exp (-m * t) *
          osInnerProduct timeKernelForm isOSReflectionPositive_timeKernelForm x x := by
  refine ⟨1, one_pos, 1, fun t ht x => ?_⟩
  rw [osInnerProduct_osTimeTranslate_timeKernelForm, one_mul, neg_one_mul]

/-- The time-kernel quotient has rank exactly `1`. -/
theorem rank_osPreHilbert_timeKernelForm :
    Module.rank ℝ (OSPreHilbert timeKernelForm isOSReflectionPositive_timeKernelForm) = 1 := by
  haveI := osPreHilbert_timeKernelForm_nontrivial
  apply le_antisymm
  · rw [rank_le_one_iff]
    refine ⟨osQuotientMk timeKernelForm isOSReflectionPositive_timeKernelForm
      (shiftedBumpPT 1), fun x => ?_⟩
    obtain ⟨c, hc⟩ := osPreHilbert_timeKernelForm_eq_smul x
    exact ⟨c, hc.symm⟩
  · exact Cardinal.one_le_iff_pos.mpr (rank_pos_iff_nontrivial.mpr inferInstance)

/-- The time evolution of the time-kernel form is not the identity for `t > 0`. -/
theorem osTimeTranslate_timeKernelForm_ne_id (t : ℝ) (ht : 0 < t) :
    osTimeTranslate timeKernelForm isOSReflectionPositive_timeKernelForm
      isBlockTranslateInvariant_timeKernelForm t ht.le ≠ LinearMap.id := by
  intro h
  have h1 := congrArg (fun T => osInnerProduct timeKernelForm
    isOSReflectionPositive_timeKernelForm
    (osQuotientMk _ _ (shiftedBumpPT 1)) (T (osQuotientMk _ _ (shiftedBumpPT 1)))) h
  simp only [osTimeTranslate_timeKernelForm, LinearMap.smul_apply, LinearMap.id_apply,
    map_smul, smul_eq_mul] at h1
  have hpos : 0 < osInnerProduct timeKernelForm isOSReflectionPositive_timeKernelForm
      (osQuotientMk _ _ (shiftedBumpPT 1)) (osQuotientMk _ _ (shiftedBumpPT 1)) :=
    (osInnerProduct_self_pos_iff _ _ _).mpr osQuotientMk_timeKernelForm_shiftedBump_ne_zero
  have hlt : Real.exp (-t) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  nlinarith

/-- The time-kernel form is not of the factorized shape `reflectedProductForm L` for any
continuous `L`: if it were, that factorized form would be block-translation invariant, so
`L` would be translation invariant and the pairing could not decay under a forward time
shift. -/
theorem timeKernelForm_ne_reflectedProductForm (L : Functional 1) :
    timeKernelForm ≠ reflectedProductForm L := by
  intro h
  have hT : IsBlockTranslateInvariant (reflectedProductForm L) :=
    h ▸ isBlockTranslateInvariant_timeKernelForm
  have hL := invariant_of_isBlockTranslateInvariant_reflectedProductForm L hT
  have hpos := timeKernelLaplace_shiftedBump_pos
  have hg := shiftedBump_supportedInPositiveTime 1
  have hg1 : SupportedInPositiveTime (blockTranslate (timeSpacetime 1) (shiftedBump 1)) :=
    hg.blockTranslate_of_time_nonneg (by simp [timeSpacetime_coord])
  have e1 : timeKernelForm (timeReflect (shiftedBump 1))
      (blockTranslate (timeSpacetime 1) (shiftedBump 1)) =
      timeKernelForm (timeReflect (shiftedBump 1)) (shiftedBump 1) := by
    rw [h, reflectedProductForm_apply, reflectedProductForm_apply, hL]
  rw [timeKernelForm_timeReflect_eq hg hg1, timeKernelForm_timeReflect_eq hg hg,
    timeKernelLaplace_blockTranslate_time] at e1
  have hlt : Real.exp (-1) < 1 := Real.exp_lt_one_iff.mpr (by norm_num)
  nlinarith [mul_pos hpos hpos]

/-! ## 4. `permute` is a right action -/

theorem blockPermConfig_mul (n : ℕ) (σ τ : Equiv.Perm (Fin n)) (x : Configuration n) :
    blockPermConfig n (σ * τ) x = blockPermConfig n σ (blockPermConfig n τ x) := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [blockPermConfig_coord, blockPermConfig_coord, blockPermConfig_coord]
  apply congrArg (WithLp.equiv 2 (Fin (4 * n) → ℝ) x)
  have hdiv : (4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) / 4 =
      (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) := by omega
  have hmod : (4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) % 4 =
      (i : ℕ) % 4 := by omega
  have hblk : (⟨(4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) / 4,
      by omega⟩ : Fin n) = σ.symm ⟨(i : ℕ) / 4, by omega⟩ := by
    ext
    exact hdiv
  ext
  simp only [hblk, hmod, Equiv.Perm.mul_def, Equiv.symm_trans_apply]

/-- `permute (σ * τ) = permute τ ∘ permute σ`: the pullback reverses composition. -/
theorem permute_mul {n : ℕ} (σ τ : Equiv.Perm (Fin n)) (f : Test n) :
    permute (σ * τ) f = permute τ (permute σ f) := by
  ext x
  simp only [permute_apply, blockPermConfig_mul]

/-! ## Checks -/

example : SupportedInPositiveTime (shiftedBump 1) := shiftedBump_supportedInPositiveTime 1
example : ¬ SupportedInPositiveTime (unitBump 1) := unitBump_not_supportedInPositiveTime one_pos
example : Nontrivial (OSPreHilbert (reflectedProductForm (integral 2))
    (isOSReflectionPositive_reflectedProductForm (integral 2))) :=
  osPreHilbert_reflectedProductForm_integral_nontrivial 2
example : Module.rank ℝ (OSPreHilbert (reflectedProductForm (integral 3))
    (isOSReflectionPositive_reflectedProductForm (integral 3))) = 1 :=
  rank_osPreHilbert_reflectedProductForm_integral 3
example : Nontrivial (OSPreHilbert timeKernelForm isOSReflectionPositive_timeKernelForm) :=
  osPreHilbert_timeKernelForm_nontrivial
example : osTimeTranslate timeKernelForm isOSReflectionPositive_timeKernelForm
    isBlockTranslateInvariant_timeKernelForm 2 (by norm_num) ≠ LinearMap.id :=
  osTimeTranslate_timeKernelForm_ne_id 2 (by norm_num)

#check @osPreHilbert_reflectedProductForm_integral_nontrivial
#check @rank_osPreHilbert_reflectedProductForm_le_one
#check @isBlockTranslateInvariant_reflectedProductForm_iff
#check @reflectedProductForm_integral_not_exponential_decay
#check @osTimeTranslate_timeKernelForm
#check @permute_mul

assert_pure_kernel unitBump_eq_zero_of_two_le_norm
assert_pure_kernel unitBump_pos_at_zero
assert_pure_kernel unitBump_not_supportedInPositiveTime
assert_pure_kernel shiftedBump
assert_pure_kernel shiftedBump_supportedInPositiveTime
assert_pure_kernel shiftedBumpPT
assert_pure_kernel integral_shiftedBump
assert_pure_kernel osInnerProduct_shiftedBump_self
assert_pure_kernel osPreHilbert_reflectedProductForm_integral_nontrivial
assert_pure_kernel reflectedProductFormQuotientEval
assert_pure_kernel reflectedProductFormQuotientEval_injective
assert_pure_kernel rank_osPreHilbert_reflectedProductForm_le_one
assert_pure_kernel rank_osPreHilbert_reflectedProductForm_integral
assert_pure_kernel reflectedProductForm_reflect_self_nonneg
assert_pure_kernel isBlockTranslateInvariant_reflectedProductForm_of_invariant
assert_pure_kernel osTimeTranslate_reflectedProductForm_eq_id_of_invariant
assert_pure_kernel blockTranslate_eq_scalar_mul_of_isBlockTranslateInvariant
assert_pure_kernel functional_translate_growth
assert_pure_kernel abs_le_one_of_pow_le_poly
assert_pure_kernel invariant_of_isBlockTranslateInvariant_reflectedProductForm
assert_pure_kernel isBlockTranslateInvariant_reflectedProductForm_iff
assert_pure_kernel osTimeTranslate_reflectedProductForm_eq_id
assert_pure_kernel reflectedProductForm_integral_not_exponential_decay
assert_pure_kernel timeCoord₁
assert_pure_kernel timeKernel
assert_pure_kernel timeKernel_continuous
assert_pure_kernel norm_timeKernel_le
assert_pure_kernel integrable_timeKernel_mul
assert_pure_kernel timeKernelPairing
assert_pure_kernel timeKernelForm
assert_pure_kernel timeReflectIsometry₁
assert_pure_kernel timeCoord₁_timeReflect
assert_pure_kernel timeKernelLaplace
assert_pure_kernel eq_zero_of_supportedInPositiveTime_of_timeCoord₁_nonpos
assert_pure_kernel timeKernelForm_timeReflect_eq
assert_pure_kernel isOSReflectionPositive_timeKernelForm
assert_pure_kernel isBlockTranslateInvariant_timeKernelForm
assert_pure_kernel positiveTimeReflectionPairing_timeKernelForm
assert_pure_kernel positiveTimeReflectionPairing_timeKernelForm_sub_smul
assert_pure_kernel timeKernelLaplace_blockTranslate_time
assert_pure_kernel osTimeTranslate_timeKernelForm
assert_pure_kernel timeKernelLaplace_shiftedBump_pos
assert_pure_kernel osQuotientMk_timeKernelForm_shiftedBump_ne_zero
assert_pure_kernel osPreHilbert_timeKernelForm_nontrivial
assert_pure_kernel osPreHilbert_timeKernelForm_eq_smul
assert_pure_kernel timeKernelForm_exponential_decay
assert_pure_kernel rank_osPreHilbert_timeKernelForm
assert_pure_kernel osInnerProduct_osTimeTranslate_timeKernelForm
assert_pure_kernel osTimeTranslate_timeKernelForm_ne_id
assert_pure_kernel timeKernelForm_ne_reflectedProductForm
assert_pure_kernel blockPermConfig_mul
assert_pure_kernel permute_mul

end PhysProof.OSSchwartz
