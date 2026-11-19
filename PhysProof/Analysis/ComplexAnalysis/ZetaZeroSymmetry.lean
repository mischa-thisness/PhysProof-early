import Mathlib.NumberTheory.LSeries.HardyZ
import Mathlib.NumberTheory.LSeries.ZetaZeros
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.LSeries.HurwitzZetaValues
import PhysProof.Analysis.ComplexAnalysis.ZetaRealAxisNegative
import PhysProof.Util.AssertPureKernel

/-!
# Zeros of `riemannZeta` in the critical strip: symmetry, finiteness, and Hardy's `Z` at `0`

One-line answer: for Mathlib's `riemannZeta`, the zeros with `0 < re s < 1` are closed under
`s ↦ 1 - s` and `s ↦ conj s`, there are finitely many with `|im s| ≤ T` for each real `T`, for
an off-line zero (`re s ≠ 1/2`) the four points `s, conj s, 1 - s, 1 - conj s` are pairwise
distinct, Hardy's `Z` satisfies `Z 0 = re ζ(1/2) ≤ -1`, a zero on the critical line exists if
and only if `Z t ≥ 0` for some real `t`, and `ζ σ` is real and negative for every real `σ` in
`(-2, 1)`.

## The mechanism

Mathlib's functional equation (`riemannZeta_one_sub`) reads, for `s ∉ {0, -1, -2, …}` and
`s ≠ 1`,

  `ζ (1 - s) = 2 (2π)^(-s) Γ(s) cos(π s / 2) ζ(s)`.

1. **Reflection.** In the open strip `0 < re s < 1` the prefactor is nonzero: `(2π)^(-s)` is an
   exponential, `Γ(s) ≠ 0` off the non-positive integers (Mathlib's `Complex.Gamma_ne_zero`;
   Lean's `Γ` takes the junk value `0` at the poles), and `cos (π s / 2) = 0` forces `s` to be
   an odd integer, whose real part lies outside `(0, 1)` (`functionalEquation_factor_ne_zero`).
   Hence `ζ (1 - s) = 0 ↔ ζ s = 0` there (`riemannZeta_one_sub_eq_zero_iff`).
2. **Conjugation.** Mathlib's `riemannZeta_conj` gives `ζ (conj s) = conj (ζ s)` for all `s`.
3. **Negativity on `(-2, 0)`.** For real `σ` with `-2 < σ < 0`, put `s = 1 - σ ∈ (1, 3)`. Every
   factor on the right is real with a known sign: `2 (2π)^(-s) > 0`, `Γ(s) > 0`,
   `cos (π s / 2) < 0` because `π s / 2 ∈ (π/2, 3π/2)`, and `ζ(s) > 0`
   (`riemannZeta_pos_of_one_lt`). So `ζ σ < 0`.
4. **Hardy's `Z` at `0`.** `Γℝ(1/2) = π^(-1/4) Γ(1/4)` is a positive real, so
   `Z 0 = re Λ(1/2) / |Γℝ(1/2)| = re ζ(1/2)` (`hardyZ_zero_eq`), and the in-tree bound
   `re ζ(σ) ≤ σ / (σ - 1)` at `σ = 1/2` gives `Z 0 ≤ -1`. Since `Z` is continuous
   (Mathlib's `continuous_hardyZ`), even (`hardyZ_neg`), and vanishes exactly at the heights of
   critical-line zeros (`hardyZ_eq_zero_iff`), the intermediate value theorem on `[0, |t|]`
   turns any `t` with `Z t ≥ 0` into a zero `1/2 + i c` with `0 < c ≤ |t|`.

## Main results

* `criticalZeros`: `{s | 0 < re s ∧ re s < 1 ∧ ζ s = 0}`.
* `riemannZeta_one_sub_eq_zero_iff`: for `0 < re s < 1`, `ζ (1 - s) = 0 ↔ ζ s = 0`.
* `one_sub_mem_iff`, `conj_mem_iff`, `one_sub_conj_mem_iff`: `criticalZeros` is invariant
  under `s ↦ 1 - s`, `s ↦ conj s`, and their composite (stated as iffs).
* `criticalZeros_inter_abs_im_le_finite`: for every real `T`, the set of `s ∈ criticalZeros`
  with `|im s| ≤ T` is finite (from Mathlib's `IsCompact.inter_riemannZetaZeros_finite` on the
  closed ball of radius `1 + T`). No count is given; the Riemann–von Mangoldt asymptotic
  `N(T) ~ (T / 2π) log (T / 2π)` is NOT proved here.
* `offLine_criticalZero_four_distinct`: for `s ∈ criticalZeros` with `re s ≠ 1/2`, the list
  `[s, conj s, 1 - s, 1 - conj s]` has no duplicates. The zero hypothesis does work: it supplies
  `im s ≠ 0` through `ZetaRealAxisNegative.im_ne_zero_of_riemannZeta_eq_zero`. No zero with
  `re s ≠ 1/2` is known; under the Riemann hypothesis the hypotheses are never met and the
  theorem has no instances. It records the shape such a zero would have to take.
* `forall_nodup_iff_not_exists_zero_on_critical_line`: dropping `re s ≠ 1/2` from the previous
  theorem gives a statement equivalent to "`ζ` has no zero on the critical line". The kernel
  proves the equivalence only; the right side is false by Hardy 1914 (cited, not derived).
* `forall_re_eq_half_iff_forall_re_le_half`: by the reflection, "every critical zero has
  `re s = 1/2`" is equivalent to "every critical zero has `re s ≤ 1/2`". Neither side is
  proved; this is a reformulation, not progress on the Riemann hypothesis.
* `hardyZ_zero_eq`, `hardyZ_zero_le_neg_one`, `hardyZ_zero_neg`: `Z 0 = re ζ(1/2) ≤ -1 < 0`.
  These are statements at the single point `t = 0`.
* `exists_zero_of_hardyZ_nonneg`: `Z t ≥ 0` gives a zero `ζ(1/2 + i c) = 0` with
  `0 < c ≤ |t|`.
* `exists_zero_on_critical_line_iff_exists_hardyZ_nonneg`: a zero on the critical line exists
  iff `Z t ≥ 0` for some real `t`. Both sides are true (Hardy 1914 proved that infinitely many
  zeros lie on the line), but that is cited, not derived here; this module proves only the
  equivalence.
* `exists_zero_mem_Ioc_iff_exists_hardyZ_nonneg`: for every real `T`, a zero `1/2 + i c` with
  `0 < c ≤ T` exists iff `Z t ≥ 0` for some `t ∈ [-T, T]`. Which `T` make the two sides true is
  not decided here (by the cited numerics, the smallest positive ordinate is about `14.1347`).
  So one certified evaluation `Z t ≥ 0` would certify a critical-line zero of height at most
  `|t|`, and `Z < 0` on `[-T, T]` would certify that there is none up to height `T`.
* `mem_criticalZeros_of_hardyZ_eq_zero`: a zero of `Z` at `t` gives `1/2 + i t ∈ criticalZeros`.
* `riemannZeta_neg_of_mem_Ioo_neg_two_zero`: for `-2 < σ < 0`, `ζ σ` is real and negative.
  This closes the part `-2 < σ < 0` that the scope section of
  `PhysProof.ZetaRealAxisNegative` lists as not proved there.
  `riemannZeta_neg_of_mem_Ioo_neg_two_one` and
  `riemannZeta_ofReal_lt_zero_of_mem_Ioo_neg_two_one` combine it with that module's `[0, 1)`
  result to cover all of `(-2, 1)`.

## Controls

Each entry says whether the kernel checks the control or a cited fact completes it.

* `reflection_iff_needs_both_bounds` (kernel-checked): the reflection equivalence fails when
  either strip bound is dropped. At `s = -2` (`re s < 1` holds, `0 < re s` fails)
  `ζ (-2) = 0` but `ζ 3 ≠ 0`; at `s = 3` (`0 < re s` holds, `re s < 1` fails)
  `ζ (1 - 3) = ζ (-2) = 0` but `ζ 3 ≠ 0`.
* `one_sub_conj_eq_self_iff` and `not_nodup_of_re_eq_half`: on `re s = 1/2` the quadruple
  collapses (`1 - conj s = s`), for every such `s`, zero or not (kernel-checked).
* `forall_nodup_iff_not_exists_zero_on_critical_line`: the variant of
  `offLine_criticalZero_four_distinct` without `re s ≠ 1/2` holds if and only if `ζ` has no zero
  on the critical line (kernel-checked). So `re s ≠ 1/2` cannot be dropped as soon as one
  critical-line zero exists, which Hardy 1914 gives (cited, not derived here; this module
  exhibits no zero). The kernel does not refute the weakened statement on its own.
* An example at the real point `s = 1/4` (not a zero) shows the zero hypothesis of
  `offLine_criticalZero_four_distinct` cannot be dropped (`conj s = s` there; kernel-checked).
* `negativity_fails_below_neg_two` (kernel-checked): `-2 < σ` cannot be dropped. Mathlib's
  Bernoulli formula gives `ζ (-3) = 1/120 > 0`.
* Instance: Mathlib's value `ζ (-1) = -1/12` (from `bernoulli' 2 = 1/6`) agrees in sign with
  `riemannZeta_neg_of_mem_Ioo_neg_two_zero` at `σ = -1`.

## Scope

* Nothing here bears on the location of zeros inside the strip beyond the two symmetries,
  finiteness below each height, and the exclusion of the real axis (the last is
  `PhysProof.ZetaRealAxisNegative`). No zero of
  `ζ` is exhibited: the critical-line criterion is an equivalence whose sides are not proved.
* `Z 0 ≤ -1` uses the in-tree bound `re ζ(1/2) ≤ -1`; the true value `ζ(1/2) ≈ -1.4604` is
  cited, not derived.
* This module states everything over Mathlib's `riemannZeta`; it imports no module under
  `PhysProof.Targets` and uses no project axiom.
-/

noncomputable section
open Complex Set Filter
open scoped ComplexConjugate Real

namespace PhysProof.ZetaZeroSymmetry

/-- The zeros of Mathlib's `riemannZeta` in the open critical strip `0 < re s < 1`. -/
def criticalZeros : Set ℂ := {s | 0 < s.re ∧ s.re < 1 ∧ riemannZeta s = 0}

theorem mem_criticalZeros {s : ℂ} :
    s ∈ criticalZeros ↔ 0 < s.re ∧ s.re < 1 ∧ riemannZeta s = 0 := Iff.rfl

/-- A point with positive real part is not `0, -1, -2, …`, the side condition of Mathlib's
`riemannZeta_one_sub` and `Complex.Gamma_ne_zero`. -/
private theorem ne_neg_natCast_of_re_pos {s : ℂ} (h0 : 0 < s.re) : ∀ n : ℕ, s ≠ -n := by
  intro n hn
  have h := congrArg re hn
  rw [neg_re, natCast_re] at h
  have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  linarith

/-- **The functional-equation prefactor does not vanish in the open strip.** For
`0 < re s < 1`, `2 (2π)^(-s) Γ(s) cos(π s / 2) ≠ 0`. The cosine vanishes only at odd integers
`s = 2k + 1`, whose real parts lie outside `(0, 1)`. -/
theorem functionalEquation_factor_ne_zero {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    2 * (2 * (π : ℂ)) ^ (-s) * Gamma s * cos (π * s / 2) ≠ 0 := by
  have hpi : (π : ℂ) ≠ 0 := ofReal_ne_zero.mpr Real.pi_ne_zero
  refine mul_ne_zero (mul_ne_zero (mul_ne_zero two_ne_zero ?_)
    (Gamma_ne_zero (ne_neg_natCast_of_re_pos h0))) ?_
  · rw [cpow_def_of_ne_zero (mul_ne_zero two_ne_zero hpi)]
    exact exp_ne_zero _
  · intro hc
    obtain ⟨k, hk⟩ := Complex.cos_eq_zero_iff.mp hc
    have hsk : s = 2 * k + 1 := by
      have h2 : (π : ℂ) * s = π * (2 * k + 1) := by linear_combination 2 * hk
      exact mul_left_cancel₀ hpi h2
    have hre : s.re = 2 * k + 1 := by rw [hsk]; simp
    rw [hre] at h0 h1
    have hk0 : k < 0 := by exact_mod_cast (by linarith : (k : ℝ) < 0)
    have hk1 : k ≤ -1 := by omega
    have : (k : ℝ) ≤ -1 := by exact_mod_cast hk1
    linarith

/-- **Reflection of zeros in the strip.** For `0 < re s < 1`,
`ζ (1 - s) = 0 ↔ ζ s = 0`. Both bounds are needed (`reflection_iff_needs_both_bounds`). -/
theorem riemannZeta_one_sub_eq_zero_iff {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    riemannZeta (1 - s) = 0 ↔ riemannZeta s = 0 := by
  have hs1 : s ≠ 1 := fun h => by rw [h, one_re] at h1; exact lt_irrefl _ h1
  rw [riemannZeta_one_sub (ne_neg_natCast_of_re_pos h0) hs1, mul_eq_zero,
    or_iff_right (functionalEquation_factor_ne_zero h0 h1)]

/-- `criticalZeros` is invariant under `s ↦ 1 - s`. -/
theorem one_sub_mem_iff {s : ℂ} : 1 - s ∈ criticalZeros ↔ s ∈ criticalZeros := by
  simp only [mem_criticalZeros, sub_re, one_re]
  constructor
  · rintro ⟨h0, h1, hz⟩
    have h0' : 0 < s.re := by linarith
    have h1' : s.re < 1 := by linarith
    exact ⟨h0', h1', (riemannZeta_one_sub_eq_zero_iff h0' h1').mp hz⟩
  · rintro ⟨h0, h1, hz⟩
    exact ⟨by linarith, by linarith, (riemannZeta_one_sub_eq_zero_iff h0 h1).mpr hz⟩

/-- `criticalZeros` is invariant under complex conjugation (Mathlib's `riemannZeta_conj`). -/
theorem conj_mem_iff {s : ℂ} : conj s ∈ criticalZeros ↔ s ∈ criticalZeros := by
  simp only [mem_criticalZeros, conj_re, riemannZeta_conj, map_eq_zero]

/-- `criticalZeros` is invariant under `s ↦ 1 - conj s`, the reflection in the critical line. -/
theorem one_sub_conj_mem_iff {s : ℂ} : 1 - conj s ∈ criticalZeros ↔ s ∈ criticalZeros :=
  one_sub_mem_iff.trans conj_mem_iff

/-- **Finitely many critical zeros below each height.** For every real `T`, only finitely
many `s ∈ criticalZeros` have `|im s| ≤ T`. They lie in the closed ball of radius `1 + T`,
which meets Mathlib's discrete zero set `riemannZetaZeros` in a finite set. No bound on the
number is given. -/
theorem criticalZeros_inter_abs_im_le_finite (T : ℝ) :
    {s | s ∈ criticalZeros ∧ |s.im| ≤ T}.Finite := by
  refine ((isCompact_closedBall (0 : ℂ) (1 + T)).inter_riemannZetaZeros_finite).subset ?_
  rintro s ⟨⟨h0, h1, hz⟩, hT⟩
  refine ⟨?_, hz⟩
  rw [Metric.mem_closedBall, dist_zero_right]
  calc ‖s‖ ≤ |s.re| + |s.im| := Complex.norm_le_abs_re_add_abs_im s
    _ ≤ 1 + T := by rw [abs_of_pos h0]; linarith

/-- The reflection in the critical line fixes exactly the points of the line:
`1 - conj s = s ↔ re s = 1/2` (for every `s : ℂ`). -/
theorem one_sub_conj_eq_self_iff (s : ℂ) : 1 - conj s = s ↔ s.re = 1 / 2 := by
  constructor
  · intro h
    have := congrArg re h
    simp only [sub_re, one_re, conj_re] at this
    linarith
  · intro h
    apply Complex.ext
    · simp only [sub_re, one_re, conj_re, h]; norm_num
    · simp

/-- **Off-line zeros come in quadruples.** If `s ∈ criticalZeros` and `re s ≠ 1/2`, then
`s, conj s, 1 - s, 1 - conj s` are pairwise distinct (and all four lie in `criticalZeros`,
by `conj_mem_iff`, `one_sub_mem_iff`, `one_sub_conj_mem_iff`). The real parts separate the pairs
across the line; `im s ≠ 0` (a zero with `re s ≥ 0` is not real) separates the conjugates.

No zero with `re s ≠ 1/2` is known. Under the Riemann hypothesis the hypotheses are never met
and the theorem has no instances; it records the shape such a zero would have to take. -/
theorem offLine_criticalZero_four_distinct {s : ℂ} (hs : s ∈ criticalZeros)
    (hre : s.re ≠ 1 / 2) : [s, conj s, 1 - s, 1 - conj s].Nodup := by
  have him : s.im ≠ 0 :=
    ZetaRealAxisNegative.im_ne_zero_of_riemannZeta_eq_zero hs.2.2 hs.1.le
  have hre' : s.re ≠ 1 - s.re := fun h => hre (by linarith)
  have key : ∀ a b : ℂ, (a.re ≠ b.re ∨ a.im ≠ b.im) → a ≠ b := by
    rintro a b (h | h) rfl <;> exact h rfl
  have h12 : s ≠ conj s :=
    key _ _ (Or.inr (by simp only [conj_im]; intro h; apply him; linarith))
  have h13 : s ≠ 1 - s := key _ _ (Or.inl (by simpa using hre'))
  have h14 : s ≠ 1 - conj s := key _ _ (Or.inl (by simpa using hre'))
  have h23 : conj s ≠ 1 - s := key _ _ (Or.inl (by simpa using hre'))
  have h24 : conj s ≠ 1 - conj s := key _ _ (Or.inl (by simpa using hre'))
  have h34 : 1 - s ≠ 1 - conj s :=
    key _ _ (Or.inr (by simp only [sub_im, one_im, conj_im]; intro h; apply him; linarith))
  simp [List.nodup_cons, h12, h13, h14, h23, h24, h34]

/-- Collapse on the critical line: for every `s` with `re s = 1/2`, zero or not, the list
`[s, conj s, 1 - s, 1 - conj s]` has a duplicate (`1 - conj s = s`). This alone does not refute
`offLine_criticalZero_four_distinct` without `re s ≠ 1/2`: that needs a zero on the line
(see `forall_nodup_iff_not_exists_zero_on_critical_line`). -/
theorem not_nodup_of_re_eq_half {s : ℂ} (hre : s.re = 1 / 2) :
    ¬ [s, conj s, 1 - s, 1 - conj s].Nodup := by
  rw [(one_sub_conj_eq_self_iff s).mpr hre]
  simp

/-- **What dropping `re s ≠ 1/2` would assert.** "Every critical zero gives four distinct points
`s, conj s, 1 - s, 1 - conj s`" holds if and only if `ζ` has no zero on the critical line. By
`exists_zero_on_critical_line_iff_exists_hardyZ_nonneg` the right side is equivalent to
`Z t < 0` for every real `t`.

The kernel proves the equivalence only. The right side is false: Hardy (1914) proved that
infinitely many zeros lie on the line (cited, not derived here; this module exhibits no zero).
Hence the hypothesis `re s ≠ 1/2` of `offLine_criticalZero_four_distinct` cannot be dropped,
with that last step resting on the citation. -/
theorem forall_nodup_iff_not_exists_zero_on_critical_line :
    (∀ s ∈ criticalZeros, [s, conj s, 1 - s, 1 - conj s].Nodup) ↔
      ¬ ∃ t : ℝ, riemannZeta (1 / 2 + t * I) = 0 := by
  constructor
  · rintro h ⟨t, ht⟩
    have hmem : (1 / 2 + t * I) ∈ criticalZeros := by
      refine ⟨?_, ?_, ht⟩ <;> norm_num
    exact not_nodup_of_re_eq_half (by simp) (h _ hmem)
  · intro h s hs
    by_cases hre : s.re = 1 / 2
    · refine absurd ⟨s.im, ?_⟩ h
      have hs' : (1 / 2 + (s.im : ℂ) * I) = s := Complex.ext (by simp [hre]) (by simp)
      rw [hs']
      exact hs.2.2
    · exact offLine_criticalZero_four_distinct hs hre

/-- Control: the zero hypothesis of `offLine_criticalZero_four_distinct` cannot be dropped. At
the real point `s = 1/4` (in the strip, off the line, not a zero) `conj s = s`. -/
example : ¬ [(1 / 4 : ℂ), conj (1 / 4), 1 - 1 / 4, 1 - conj (1 / 4)].Nodup := by
  have : conj (1 / 4 : ℂ) = 1 / 4 := by simp [conj_ofNat]
  rw [this]
  simp

/-- By the reflection `s ↦ 1 - s`, "every critical zero has `re s = 1/2`" is equivalent to
"every critical zero has `re s ≤ 1/2`". Neither side is proved here. -/
theorem forall_re_eq_half_iff_forall_re_le_half :
    (∀ s ∈ criticalZeros, s.re = 1 / 2) ↔ ∀ s ∈ criticalZeros, s.re ≤ 1 / 2 := by
  constructor
  · intro h s hs
    exact (h s hs).le
  · intro h s hs
    have h2 := h (1 - s) (one_sub_mem_iff.mpr hs)
    rw [sub_re, one_re] at h2
    linarith [h s hs]

/-- **Hardy's `Z` at `t = 0` is `re ζ(1/2)`.** `Γℝ(1/2) = π^(-1/4) Γ(1/4)` is a positive real,
so `Z 0 = re (ζ(1/2) Γℝ(1/2)) / |Γℝ(1/2)| = re ζ(1/2)`. This is a statement at `t = 0` only. -/
theorem hardyZ_zero_eq : hardyZ 0 = (riemannZeta (1 / 2)).re := by
  have hG : Gammaℝ (1 / 2) = ((π ^ (-(1 / 4 : ℝ)) * Real.Gamma (1 / 4) : ℝ) : ℂ) := by
    rw [Gammaℝ_def, ofReal_mul, ofReal_cpow Real.pi_pos.le, ← Gamma_ofReal]
    congr 2 <;> push_cast <;> ring
  have hg : 0 < π ^ (-(1 / 4 : ℝ)) * Real.Gamma (1 / 4) :=
    mul_pos (Real.rpow_pos_of_pos Real.pi_pos _) (Real.Gamma_pos_of_pos (by norm_num))
  have hΛ : completedRiemannZeta (1 / 2) = riemannZeta (1 / 2) * Gammaℝ (1 / 2) := by
    rw [riemannZeta_def_of_ne_zero (by norm_num),
      div_mul_cancel₀ _ (Gammaℝ_ne_zero_of_re_pos (by norm_num))]
  simp only [hardyZ, ofReal_zero, zero_mul, add_zero]
  rw [hΛ, hG, norm_real, Real.norm_eq_abs, abs_of_pos hg, re_mul_ofReal,
    mul_div_cancel_right₀ _ hg.ne']

/-- `Z 0 ≤ -1`, from `hardyZ_zero_eq` and the in-tree bound `re ζ(σ) ≤ σ / (σ - 1)` at
`σ = 1/2` (`ZetaRealAxisNegative.riemannZeta_re_le_of_mem_Ioo`). The true value
`Z 0 = ζ(1/2) ≈ -1.4604` is cited, not derived. -/
theorem hardyZ_zero_le_neg_one : hardyZ 0 ≤ -1 := by
  have h := ZetaRealAxisNegative.riemannZeta_re_le_of_mem_Ioo (σ := 1 / 2)
    (by norm_num) (by norm_num)
  rw [hardyZ_zero_eq]
  push_cast at h
  norm_num at h
  exact h

/-- **`Z 0 < 0`.** -/
theorem hardyZ_zero_neg : hardyZ 0 < 0 := by
  linarith [hardyZ_zero_le_neg_one]

/-- **A nonnegative value of `Z` certifies a critical-line zero.** If `Z t ≥ 0` for some real
`t`, then `ζ (1/2 + i c) = 0` for some `c` with `0 < c ≤ |t|`. Proof: `Z |t| = Z t` (evenness),
`Z 0 < 0`, and the intermediate value theorem on `[0, |t|]`; `c ≠ 0` because `Z 0 ≠ 0`. -/
theorem exists_zero_of_hardyZ_nonneg {t : ℝ} (ht : 0 ≤ hardyZ t) :
    ∃ c : ℝ, 0 < c ∧ c ≤ |t| ∧ riemannZeta (1 / 2 + c * I) = 0 := by
  have habs : hardyZ |t| = hardyZ t := by
    rcases abs_cases t with ⟨h, _⟩ | ⟨h, _⟩
    · rw [h]
    · rw [h, hardyZ_neg]
  have h0 := hardyZ_zero_neg
  obtain ⟨c, ⟨hc0, hct⟩, hc⟩ :=
    intermediate_value_Icc (abs_nonneg t) continuous_hardyZ.continuousOn
      (show (0 : ℝ) ∈ Icc (hardyZ 0) (hardyZ |t|) from ⟨h0.le, habs ▸ ht⟩)
  refine ⟨c, ?_, hct, (hardyZ_eq_zero_iff c).mp hc⟩
  rcases hc0.eq_or_lt with rfl | hpos
  · rw [hc] at h0
    exact absurd h0 (lt_irrefl 0)
  · exact hpos

/-- **Hardy-`Z` criterion for a critical-line zero.** `ζ` has a zero on the critical line if and
only if `Z t ≥ 0` for some real `t`. Both sides are true (Hardy 1914; cited, not derived). What
is proved here is the equivalence only. -/
theorem exists_zero_on_critical_line_iff_exists_hardyZ_nonneg :
    (∃ t : ℝ, riemannZeta (1 / 2 + t * I) = 0) ↔ ∃ t : ℝ, 0 ≤ hardyZ t := by
  constructor
  · rintro ⟨t, ht⟩
    exact ⟨t, ((hardyZ_eq_zero_iff t).mpr ht).ge⟩
  · rintro ⟨t, ht⟩
    obtain ⟨c, -, -, hc⟩ := exists_zero_of_hardyZ_nonneg ht
    exact ⟨c, hc⟩

/-- **Height-bounded criterion.** For every real `T`: `ζ` has a zero `1/2 + i c` with
`0 < c ≤ T` if and only if `Z t ≥ 0` for some `t ∈ [-T, T]`. -/
theorem exists_zero_mem_Ioc_iff_exists_hardyZ_nonneg (T : ℝ) :
    (∃ c ∈ Ioc 0 T, riemannZeta (1 / 2 + c * I) = 0) ↔ ∃ t ∈ Icc (-T) T, 0 ≤ hardyZ t := by
  constructor
  · rintro ⟨c, ⟨hc0, hcT⟩, hc⟩
    exact ⟨c, ⟨by linarith, hcT⟩, ((hardyZ_eq_zero_iff c).mpr hc).ge⟩
  · rintro ⟨t, htT, ht⟩
    obtain ⟨c, hc0, hct, hc⟩ := exists_zero_of_hardyZ_nonneg ht
    exact ⟨c, ⟨hc0, hct.trans (abs_le.mpr htT)⟩, hc⟩

/-- A zero of `Z` at height `t` is a critical zero `1/2 + i t`. -/
theorem mem_criticalZeros_of_hardyZ_eq_zero {t : ℝ} (ht : hardyZ t = 0) :
    (1 / 2 + t * I) ∈ criticalZeros := by
  refine ⟨?_, ?_, (hardyZ_eq_zero_iff t).mp ht⟩ <;> norm_num

open scoped ComplexOrder in
/-- **`ζ` is real and negative on `(-2, 0)`.** For real `-2 < σ < 0`, `re ζ(σ) < 0` and
`im ζ(σ) = 0`. Functional equation at `s = 1 - σ ∈ (1, 3)`:
`ζ σ = 2 (2π)^(-s) Γ(s) cos(π s / 2) ζ(s)` with `(2π)^(-s) > 0`, `Γ(s) > 0`,
`cos(π s / 2) < 0`, and `ζ(s) > 0` (Mathlib's `riemannZeta_pos_of_one_lt`). -/
theorem riemannZeta_neg_of_mem_Ioo_neg_two_zero {σ : ℝ} (h2 : -2 < σ) (h0 : σ < 0) :
    (riemannZeta σ).re < 0 ∧ (riemannZeta σ).im = 0 := by
  set s : ℝ := 1 - σ with hs
  have hs1 : 1 < s := by linarith
  have hs3 : s < 3 := by linarith
  have hn : ∀ n : ℕ, (s : ℂ) ≠ -n := ne_neg_natCast_of_re_pos (by simp; linarith)
  have hne1 : (s : ℂ) ≠ 1 := by
    intro h
    have := congrArg re h
    simp at this
    linarith
  have hfe := riemannZeta_one_sub hn hne1
  have hσ : (1 : ℂ) - s = σ := by rw [hs]; push_cast; ring
  rw [hσ] at hfe
  obtain ⟨hζre, hζim⟩ := Complex.pos_iff.mp (riemannZeta_pos_of_one_lt hs1)
  have hζeq : riemannZeta s = ((riemannZeta s).re : ℂ) :=
    Complex.ext (by simp) (by simp [← hζim])
  have hval : riemannZeta σ = ((2 * (2 * π) ^ (-s) * Real.Gamma s *
      Real.cos (π * s / 2) * (riemannZeta s).re : ℝ) : ℂ) := by
    rw [hfe, ofReal_mul, ofReal_mul, ofReal_mul, ofReal_mul, ← hζeq, ← Gamma_ofReal,
      ofReal_cpow (by positivity), ofReal_cos]
    push_cast
    ring_nf
  rw [hval, ofReal_re, ofReal_im]
  refine ⟨?_, rfl⟩
  have hc : Real.cos (π * s / 2) < 0 :=
    Real.cos_neg_of_pi_div_two_lt_of_lt (by nlinarith [Real.pi_pos]) (by nlinarith [Real.pi_pos])
  have ha : 0 < (2 * π) ^ (-s) := Real.rpow_pos_of_pos (by positivity) _
  have hb : 0 < Real.Gamma s := Real.Gamma_pos_of_pos (by linarith)
  have hneg : 2 * (2 * π) ^ (-s) * Real.Gamma s * Real.cos (π * s / 2) < 0 :=
    mul_neg_of_pos_of_neg (mul_pos (mul_pos two_pos ha) hb) hc
  exact mul_neg_of_neg_of_pos hneg hζre

/-- **`ζ` is real and negative on `(-2, 1)`.** The part `(-2, 0)` is
`riemannZeta_neg_of_mem_Ioo_neg_two_zero`; the part `[0, 1)` is
`ZetaRealAxisNegative.riemannZeta_neg_of_mem_Ico`. -/
theorem riemannZeta_neg_of_mem_Ioo_neg_two_one {σ : ℝ} (h2 : -2 < σ) (h1 : σ < 1) :
    (riemannZeta σ).re < 0 ∧ (riemannZeta σ).im = 0 := by
  rcases lt_or_ge σ 0 with h0 | h0
  · exact riemannZeta_neg_of_mem_Ioo_neg_two_zero h2 h0
  · exact ZetaRealAxisNegative.riemannZeta_neg_of_mem_Ico h0 h1

open scoped ComplexOrder in
/-- Negativity on `(-2, 1)` in Mathlib's `ComplexOrder` convention (compare
`riemannZeta_pos_of_one_lt`). -/
theorem riemannZeta_ofReal_lt_zero_of_mem_Ioo_neg_two_one {σ : ℝ} (h2 : -2 < σ)
    (h1 : σ < 1) : riemannZeta σ < 0 :=
  Complex.lt_def.mpr ⟨(riemannZeta_neg_of_mem_Ioo_neg_two_one h2 h1).1,
    (riemannZeta_neg_of_mem_Ioo_neg_two_one h2 h1).2⟩

/-! ## Controls -/

/-- Control: each strip bound in `riemannZeta_one_sub_eq_zero_iff` is needed. Dropping
`0 < re s` fails at `s = -2` (`ζ (-2) = 0`, `ζ 3 ≠ 0`); dropping `re s < 1` fails at `s = 3`
(`ζ (1 - 3) = ζ (-2) = 0`, `ζ 3 ≠ 0`). -/
theorem reflection_iff_needs_both_bounds :
    (¬ ∀ s : ℂ, s.re < 1 → (riemannZeta (1 - s) = 0 ↔ riemannZeta s = 0)) ∧
      ¬ ∀ s : ℂ, 0 < s.re → (riemannZeta (1 - s) = 0 ↔ riemannZeta s = 0) := by
  have hz : riemannZeta (-2) = 0 := by
    have := riemannZeta_neg_two_mul_nat_add_one 0
    norm_num at this
    exact this
  have h3 : riemannZeta 3 ≠ 0 := riemannZeta_ne_zero_of_one_le_re (by norm_num)
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have := (h (-2) (by norm_num)).mpr hz
    norm_num at this
    exact h3 this
  · have := (h 3 (by norm_num)).mp (by norm_num; exact hz)
    exact h3 this

/-- Control: `-2 < σ` cannot be dropped from the negativity theorems. Mathlib's Bernoulli
formula `ζ (-k) = -B'_(k+1) / (k+1)` with `B'_4 = -1/30` gives `ζ (-3) = 1/120 > 0`. -/
theorem negativity_fails_below_neg_two :
    ¬ ∀ σ : ℝ, σ < 0 → (riemannZeta σ).re < 0 := by
  intro h
  have h3 := h (-3) (by norm_num)
  have hv : riemannZeta (-3) = 1 / 120 := by
    have := riemannZeta_neg_nat_eq_bernoulli' 3
    norm_num [bernoulli'_four] at this
    exact this
  push_cast at h3
  rw [hv] at h3
  norm_num at h3

/-- Instance: Mathlib's `ζ (-1) = -1/12` (from `B'_2 = 1/6`) agrees in sign with
`riemannZeta_neg_of_mem_Ioo_neg_two_zero` at `σ = -1`. -/
example : riemannZeta (-1) = -1 / 12 ∧ (riemannZeta ((-1 : ℝ) : ℂ)).re < 0 := by
  refine ⟨?_, (riemannZeta_neg_of_mem_Ioo_neg_two_zero (by norm_num) (by norm_num)).1⟩
  have := riemannZeta_neg_nat_eq_bernoulli' 1
  norm_num [bernoulli'_two] at this
  rw [this]
  norm_num

/-- Instance: the reflection sends a critical zero `s` to `1 - s` and `conj s`. -/
example (s : ℂ) (hs : s ∈ criticalZeros) :
    1 - s ∈ criticalZeros ∧ conj s ∈ criticalZeros ∧ 1 - conj s ∈ criticalZeros :=
  ⟨one_sub_mem_iff.mpr hs, conj_mem_iff.mpr hs, one_sub_conj_mem_iff.mpr hs⟩

#check @riemannZeta_one_sub_eq_zero_iff
#check @criticalZeros_inter_abs_im_le_finite
#check @offLine_criticalZero_four_distinct
#check @hardyZ_zero_neg
#check @exists_zero_on_critical_line_iff_exists_hardyZ_nonneg
#check @riemannZeta_neg_of_mem_Ioo_neg_two_zero

assert_pure_kernel criticalZeros
assert_pure_kernel mem_criticalZeros
assert_pure_kernel functionalEquation_factor_ne_zero
assert_pure_kernel riemannZeta_one_sub_eq_zero_iff
assert_pure_kernel one_sub_mem_iff
assert_pure_kernel conj_mem_iff
assert_pure_kernel one_sub_conj_mem_iff
assert_pure_kernel criticalZeros_inter_abs_im_le_finite
assert_pure_kernel one_sub_conj_eq_self_iff
assert_pure_kernel offLine_criticalZero_four_distinct
assert_pure_kernel not_nodup_of_re_eq_half
assert_pure_kernel forall_nodup_iff_not_exists_zero_on_critical_line
assert_pure_kernel forall_re_eq_half_iff_forall_re_le_half
assert_pure_kernel hardyZ_zero_eq
assert_pure_kernel hardyZ_zero_le_neg_one
assert_pure_kernel hardyZ_zero_neg
assert_pure_kernel exists_zero_of_hardyZ_nonneg
assert_pure_kernel exists_zero_on_critical_line_iff_exists_hardyZ_nonneg
assert_pure_kernel exists_zero_mem_Ioc_iff_exists_hardyZ_nonneg
assert_pure_kernel mem_criticalZeros_of_hardyZ_eq_zero
assert_pure_kernel riemannZeta_neg_of_mem_Ioo_neg_two_zero
assert_pure_kernel riemannZeta_neg_of_mem_Ioo_neg_two_one
assert_pure_kernel riemannZeta_ofReal_lt_zero_of_mem_Ioo_neg_two_one
assert_pure_kernel reflection_iff_needs_both_bounds
assert_pure_kernel negativity_fails_below_neg_two

#print axioms riemannZeta_one_sub_eq_zero_iff
#print axioms criticalZeros_inter_abs_im_le_finite
#print axioms offLine_criticalZero_four_distinct
#print axioms forall_nodup_iff_not_exists_zero_on_critical_line
#print axioms hardyZ_zero_eq
#print axioms hardyZ_zero_neg
#print axioms exists_zero_on_critical_line_iff_exists_hardyZ_nonneg
#print axioms exists_zero_mem_Ioc_iff_exists_hardyZ_nonneg
#print axioms riemannZeta_neg_of_mem_Ioo_neg_two_zero
#print axioms riemannZeta_ofReal_lt_zero_of_mem_Ioo_neg_two_one
#print axioms reflection_iff_needs_both_bounds
#print axioms negativity_fails_below_neg_two

end PhysProof.ZetaZeroSymmetry
