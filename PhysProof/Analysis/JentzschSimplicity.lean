/- @dashboard
id: jentzsch_simplicity
label: Jentzsch simplicity
phase: 1
difficulty: medium
status: done
blocks: lattice_gap, transfer_positive
blockedBy: perron_frobenius
desc: Jentzsch's theorem on L2(X, mu), real scalars. A positivity-improving bounded operator T has |Tf| <= T|f| a.e.; every eigenvector for the eigenvalue ||T|| is a.e. strictly positive or a.e. strictly negative; the eigenspace for ||T|| is at most one-dimensional (this discharges the assumed hsimple of perronFrobenius_gap); and -||T|| is not an eigenvalue. perronFrobenius_gap_of_positivityImproving composes this with the existing existence and gap theorems. jentzsch_of_positivityImproving drops the quadratic-form positivity hypothesis: a compact, self-adjoint, positivity-improving T, nonzero, has a unit, a.e. strictly positive, simple eigenvector v0 for ||T||, and every eigenvector orthogonal to it has |eigenvalue| < ||T||. jentzsch_uniformGap_of_positivityImproving adds the uniform gap: some delta < ||T|| bounds ||T w|| <= delta ||w|| for every w orthogonal to v0. Finite-volume operator theory only; no lattice transfer operator is shown positivity-improving, compact or self-adjoint here.
relevance: A positivity-improving operator, such as a lattice transfer operator with kernel exp(-beta S) > 0 is expected to be, has at most one ground state, and when it is also compact and self-adjoint exactly one, with an a.e. positive wave function and a uniform gap below it. PerronFrobenius.lean assumed that uniqueness as the hypothesis hsimple; this module proves it from IsPositivityImproving. Connecting IsPositivityImproving to a concrete transfer operator, and compactness of that operator, are separate integration steps.
diffRationale: The mathematics is short (Reed and Simon XIII.43); the work is a.e. bookkeeping in Lp: the Lp lattice order, coeFn rewriting under filter_upwards, and the integral form of the L2 inner product.
ref: Reed & Simon, Methods of Modern Mathematical Physics IV, Thm XIII.43-44; Jentzsch, J. reine angew. Math. 141 (1912)
url: https://en.wikipedia.org/wiki/Perron%E2%80%93Frobenius_theorem
links:
  - Perron-Frobenius theorem (Wikipedia) | https://en.wikipedia.org/wiki/Perron%E2%80%93Frobenius_theorem | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics IV | https://doi.org/10.1016/B978-0-12-585004-9.X5001-1 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-11-15
---
# Jentzsch simplicity: positivity-improving operators have a simple top eigenvalue

`PerronFrobenius.lean` proves that a compact, self-adjoint, quadratic-form-positive
operator `T ≠ 0` on a real Hilbert space has `‖T‖` as an eigenvalue
(`perronFrobenius_simpleLargestEigenvalue`). Its strict gap
(`perronFrobenius_gap`) assumes that eigenvalue is simple, as the hypothesis
`hsimple`. That file also defines `IsPositivityImproving` on `L²(X, μ)` and notes
that no declaration uses it. This module derives `hsimple` from
`IsPositivityImproving`.

## What is proved

All statements are about `L²(X, μ)` with real scalars, for an arbitrary
measurable space `X` and an arbitrary measure `μ`. No finiteness, compactness or
topology is assumed unless stated.

* `IsPositivityImproving.apply_nonneg` — positivity-improving implies
  positivity-preserving (`IsPositivityPreserving`, defined here).
* `IsPositivityPreserving.abs_apply_le_apply_abs` — `|T f| ≤ T |f|` a.e.
* `IsPositivityPreserving.inner_apply_le_inner_apply_abs` —
  `⟪T f, f⟫ ≤ ⟪T |f|, |f|⟫`.
* `Jentzsch.apply_eq_norm_smul_of_rayleigh_eq` — for **any** bounded `T` on a
  real inner product space, `⟪T x, x⟫ = ‖T‖ ‖x‖²` forces `T x = ‖T‖ • x`. Neither
  self-adjointness nor positivity is needed.
* `IsPositivityPreserving.topEigenvector_abs`, `…_posPart`, `…_negPart` — if
  `T w = ‖T‖ • w` then `|w|`, `w⁺` and `w⁻` are eigenvectors for `‖T‖` too.
* `IsPositivityImproving.topEigenvector_ae_pos_or_neg` — a nonzero eigenvector
  for `‖T‖` is a.e. strictly positive or a.e. strictly negative.
* `IsPositivityImproving.topEigenspace_simple` — given one nonzero eigenvector
  `v₀` for `‖T‖`, every eigenvector for `‖T‖` is a multiple of `v₀`. This is
  exactly the `hsimple` hypothesis of `perronFrobenius_gap`. It needs neither
  compactness, self-adjointness, positivity of `T` as a quadratic form, nor
  `T ≠ 0`.
* `perronFrobenius_gap_of_positivityImproving` — composes
  `perronFrobenius_simpleLargestEigenvalue` and `perronFrobenius_gap` with
  `hsimple` discharged. For compact, self-adjoint, quadratic-form-positive,
  positivity-improving `T ≠ 0` it gives a unit eigenvector `v₀` for `‖T‖` that is
  a.e. strictly positive, spans the eigenspace, and has every eigenvalue of an
  eigenvector orthogonal to it strictly below `‖T‖`.
* `IsPositivityImproving.eq_zero_of_apply_eq_neg_norm_smul` — `-‖T‖` is not an
  eigenvalue of a positivity-improving `T`.
* `IsPositivityImproving.abs_eigenvalue_lt_norm_of_orthogonal` — given a nonzero
  eigenvector `v₀` for `‖T‖`, every nonzero eigenvector orthogonal to `v₀` has
  `|eigenvalue| < ‖T‖`. Uses only positivity improvement. This is a strict bound
  on each eigenvalue separately, not a spectral gap: without compactness the
  eigenvalues (or continuous spectrum) on `v₀ᗮ` may accumulate at `±‖T‖`.
* `IsPositivityImproving.exists_topEigenvector` and
  `jentzsch_of_positivityImproving` — the same conclusion as
  `perronFrobenius_gap_of_positivityImproving` **without** quadratic-form
  positivity, and with the strict bound `|ev₁| < ‖T‖` on each eigenvalue
  orthogonal to `v₀`. Existence runs `perronFrobenius_simpleLargestEigenvalue`
  on `T ∘ T` (`‖T ∘ T‖ = ‖T‖²` for self-adjoint `T`,
  `Jentzsch.norm_comp_self_of_selfAdjoint`).
* `IsPositivityImproving.exists_norm_apply_le_of_orthogonal` and
  `jentzsch_uniformGap_of_positivityImproving` — the uniform gap. For compact,
  self-adjoint, positivity-improving `T` with top eigenvector `v₀ ≠ 0` there is
  `δ` with `0 ≤ δ < ‖T‖` and `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`; so the spectrum
  of `T` other than the simple eigenvalue `‖T‖` lies in `[-δ, δ]`. The proof
  restricts `T` to the closed invariant subspace `v₀ᗮ`
  (`Jentzsch.exists_norm_apply_le_of_orthogonal`): the restriction is compact and
  self-adjoint, so its norm is `|ev|` for an eigenvalue `ev`
  (`Jentzsch.exists_eigenvector_abs_eq_norm`), and the strict bound above gives
  `|ev| < ‖T‖`.

## Controls (`JentzschControls`)

All controls live on `Fin 2` with counting measure, except the rank-one one.

* Positive control: the kernel `[[2,1],[1,2]]` (identity plus the rank-one
  averaging operator) is positivity-improving, has `‖T‖ = 3`, and its eigenspace
  for `3` is spanned by the constant function (`twoPoint_topEigenspace`). It meets
  every hypothesis of `perronFrobenius_gap_of_positivityImproving`
  (`twoPoint_satisfies_hypotheses`). So does the rank-one averaging operator on
  any finite measure space with `μ ≠ 0` (`avgOp_satisfies_hypotheses`).
* Positive control without `hpos`: the kernel `[[1,2],[2,1]]` is compact,
  self-adjoint and positivity-improving with `‖T‖ = 3`, but it has the eigenvalue
  `-1` and is not positive as a quadratic form (`signedOp_not_hpos`). It falls
  under `jentzsch_of_positivityImproving` but not under
  `perronFrobenius_gap_of_positivityImproving`; its `-1` eigenvector is orthogonal
  to the constant and `|-1| < 3` (`twoPointSigned_control`). The uniform gap
  for it gives some `δ` with `1 ≤ δ < 3` (`twoPointSigned_uniformGap`).
* Mutants, each refuted in the kernel:
  - the identity is positivity-preserving, not positivity-improving, and has a
    two-dimensional eigenspace for `‖id‖ = 1`. Simplicity with "improving"
    weakened to "preserving" is false, both alone
    (`simplicity_fails_for_positivityPreserving`) and with compactness,
    self-adjointness, quadratic-form positivity and `T ≠ 0` added
    (`jentzsch_fails_for_positivityPreserving`);
  - dropping `v₀ ≠ 0` from `topEigenspace_simple` is false
    (`simplicity_fails_without_ne_zero`);
  - the swap `[[0,1],[1,0]]` is positivity-preserving and has the eigenvalue
    `-‖swap‖ = -1` (`negEigenvalue_fails_for_positivityPreserving`);
  - the uniform gap with "improving" weakened to "preserving" is false for the
    identity, even with compactness and self-adjointness and with `0 ≤ δ`
    dropped (`uniformGap_fails_for_positivityPreserving`).

## What is not proved

* No operator in the repository is shown here to be positivity-improving. In
  particular, nothing here proves that a lattice transfer operator with kernel
  `exp(-βS) > 0` is positivity-improving, compact or self-adjoint on `L²`; that is the
  integration step with the transfer-matrix and continuous-kernel modules.
* `perronFrobenius_gap_of_positivityImproving` inherits from
  `perronFrobenius_simpleLargestEigenvalue` the hypothesis that `T` is positive as
  a quadratic form. Positivity-improving does not imply it (the kernel
  `[[1,2],[2,1]]`). `jentzsch_of_positivityImproving` removes that hypothesis but
  still needs compactness and self-adjointness, which are not derived here.
* The existence of a top eigenvector, and the uniform gap, use compactness and
  self-adjointness. Simplicity, the strict sign, the exclusion of `-‖T‖` and the
  strict bound on each eigenvalue orthogonal to a given top eigenvector do not.
  No counterexample showing that the uniform gap fails without compactness is
  formalized here.
* The size of the gap is not estimated: `δ` is the norm of `T` on `v₀ᗮ`, and
  nothing here bounds `‖T‖ - δ` from below in terms of the kernel.
* The docstring of `perronFrobenius_simpleLargestEigenvalue` in
  `PerronFrobenius.lean` says positivity improvement implies quadratic-form
  positivity. That is false: `JentzschControls.signedOp_isPositivityImproving`
  and `JentzschControls.signedOp_not_hpos` refute it on the kernel
  `[[1,2],[2,1]]`. This module does not edit that file.
* Nothing here asserts a Yang-Mills or Wilson mass gap. The gap is finite-volume
  operator theory.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics IV*, Thm XIII.43-44
* R. Jentzsch, *Über Integralgleichungen mit positivem Kern*, J. reine angew.
  Math. 141 (1912) 235-244
-/

/- PLAIN
Picture a crowd that passes rumours along: everybody tells everybody else something, however faint, so **no group can keep a rumour to itself**. Ask which pattern of opinion survives longest as the rumour-passing repeats. If a long-lived pattern had a "for" camp and an "against" camp, the passing would let each camp reach the other, and the mixed pattern would lose strength to the pattern in which the camps are merged. So the longest-surviving pattern has one sign everywhere, and two such patterns cannot be at right angles to each other. That leaves room for only one of them.
confidence: 74
breaks: The rumour picture is about mixing over time, but the theorem is about one fixed operator. Its key step is an inequality between integrals (the merged pattern scores at least as high, and an equal score forces an eigenvector), not a dynamical process. "At right angles" means the L2 inner product vanishes, which two a.e. strictly positive functions can never do.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="44" x2="72" y2="44" stroke="var(--text2)"/>
  <path d="M10 44 C 22 16, 58 16, 70 44" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M10 44 C 20 30, 30 30, 40 44 C 50 58, 60 58, 70 44" stroke="var(--amber)" stroke-width="1.3"/>
  <path d="M10 44 C 20 30, 30 30, 40 44 C 50 30, 60 30, 70 44" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <line x1="40" y1="14" x2="40" y2="22" stroke="var(--green)"/>
  <polyline points="37,19 40,22 43,19" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon, Vol IV, Thm XIII.43
  url: https://doi.org/10.1016/B978-0-12-585004-9.X5001-1
  doi: 10.1016/B978-0-12-585004-9.X5001-1

PAPER: Reed & Simon, Vol IV, Thm XIII.44
  url: https://doi.org/10.1016/B978-0-12-585004-9.X5001-1
  doi: 10.1016/B978-0-12-585004-9.X5001-1
-/

import PhysProof.Analysis.PerronFrobenius
import Mathlib.MeasureTheory.Function.LpOrder
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Measure.Count
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

noncomputable section

open MeasureTheory

namespace PhysProof.Analysis

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

/-! ### The L² inner product as an integral of a product -/

namespace Jentzsch

/-- On real `L²`, the inner product is the integral of the pointwise product. -/
theorem inner_eq_integral_mul (f g : Lp ℝ 2 μ) :
    @inner ℝ _ _ f g = ∫ x, f x * g x ∂μ := by
  rw [L2.inner_def]; congr 1; funext x; simp [mul_comm]

/-- The pointwise product of two real `L²` functions is integrable. -/
theorem integrable_mul (f g : Lp ℝ 2 μ) : Integrable (fun x => f x * g x) μ := by
  have := L2.integrable_inner (𝕜 := ℝ) f g
  simpa [mul_comm] using this

/-- If `a > 0` a.e., `b ≥ 0` a.e. and `⟪a, b⟫ = 0`, then `b = 0` in `L²`. -/
theorem eq_zero_of_inner_eq_zero_of_ae_pos {a b : Lp ℝ 2 μ} (ha : ∀ᵐ x ∂μ, 0 < a x)
    (hb : ∀ᵐ x ∂μ, 0 ≤ b x) (h : @inner ℝ _ _ a b = 0) : b = 0 := by
  rw [inner_eq_integral_mul] at h
  have hnn : 0 ≤ᵐ[μ] fun x => a x * b x := by
    filter_upwards [ha, hb] with x hax hbx using mul_nonneg hax.le hbx
  have h0 := (integral_eq_zero_iff_of_nonneg_ae hnn (integrable_mul a b)).1 h
  refine Lp.eq_zero_iff_ae_eq_zero.2 ?_
  filter_upwards [h0, ha] with x hx hax
  simp only [Pi.zero_apply] at hx ⊢
  rcases mul_eq_zero.1 hx with h1 | h1
  · exact absurd h1 hax.ne'
  · exact h1

/-- If `a > 0` a.e. and `b ≥ 0` a.e. with `b ≠ 0`, then `⟪a, b⟫ > 0`. In
particular two a.e. strictly positive vectors are never orthogonal. -/
theorem inner_pos_of_ae_pos {a b : Lp ℝ 2 μ} (ha : ∀ᵐ x ∂μ, 0 < a x)
    (hb : ∀ᵐ x ∂μ, 0 ≤ b x) (hb0 : b ≠ 0) : 0 < @inner ℝ _ _ a b := by
  have hnn : 0 ≤ @inner ℝ _ _ a b := by
    rw [inner_eq_integral_mul]
    exact integral_nonneg_of_ae (by
      filter_upwards [ha, hb] with x h1 h2 using mul_nonneg h1.le h2)
  exact lt_of_le_of_ne hnn (fun h => hb0 (eq_zero_of_inner_eq_zero_of_ae_pos ha hb h.symm))

/-- `w⁺ = ½ (|w| + w)` in `L²`. -/
theorem posPart_eq_half_smul (w : Lp ℝ 2 μ) : Lp.posPart w = (2⁻¹ : ℝ) • (|w| + w) := by
  apply Lp.ext
  filter_upwards [Lp.coeFn_posPart w, Lp.coeFn_smul (2⁻¹ : ℝ) (|w| + w),
    Lp.coeFn_add |w| w, Lp.coeFn_abs w] with x hp hs ha habs
  rw [hp, hs, Pi.smul_apply, ha, Pi.add_apply, habs, smul_eq_mul]
  rcases le_total 0 (w x) with h | h
  · rw [max_eq_left h, abs_of_nonneg h]; ring
  · rw [max_eq_right h, abs_of_nonpos h]; ring

/-- `w⁻ = ½ (|w| - w)` in `L²`. -/
theorem negPart_eq_half_smul (w : Lp ℝ 2 μ) : Lp.negPart w = (2⁻¹ : ℝ) • (|w| - w) := by
  apply Lp.ext
  filter_upwards [Lp.coeFn_negPart_eq_max w, Lp.coeFn_smul (2⁻¹ : ℝ) (|w| - w),
    Lp.coeFn_sub |w| w, Lp.coeFn_abs w] with x hp hs ha habs
  rw [hp, hs, Pi.smul_apply, ha, Pi.sub_apply, habs, smul_eq_mul]
  rcases le_total 0 (w x) with h | h
  · rw [max_eq_right (by linarith), abs_of_nonneg h]; ring
  · rw [max_eq_left (by linarith), abs_of_nonpos h]; ring

/-! ### Equality in the Rayleigh bound forces an eigenvector -/

/-- For any bounded operator `T` on a real inner product space,
`‖T‖ ‖x‖² ≤ ⟪T x, x⟫` forces `T x = ‖T‖ • x`.

Proof: `‖T x - ‖T‖ x‖² = ‖T x‖² - 2 ‖T‖ ⟪T x, x⟫ + ‖T‖² ‖x‖²`, and
`‖T x‖ ≤ ‖T‖ ‖x‖` makes the right side `≤ 0`. Neither self-adjointness nor
positivity of `T` is used. -/
theorem apply_eq_norm_smul_of_norm_mul_sq_le_inner {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] (T : H →L[ℝ] H) (x : H)
    (h : ‖T‖ * ‖x‖ ^ 2 ≤ @inner ℝ _ _ (T x) x) : T x = ‖T‖ • x := by
  have hTx : ‖T x‖ ≤ ‖T‖ * ‖x‖ := T.le_opNorm x
  have hT0 : 0 ≤ ‖T‖ := norm_nonneg _
  have key : ‖T x - ‖T‖ • x‖ ^ 2 =
      ‖T x‖ ^ 2 - 2 * (‖T‖ * @inner ℝ _ _ (T x) x) + ‖T‖ ^ 2 * ‖x‖ ^ 2 := by
    rw [norm_sub_sq_real, inner_smul_right, norm_smul, Real.norm_of_nonneg hT0, mul_pow]
  have hsq : ‖T x‖ ^ 2 ≤ ‖T‖ ^ 2 * ‖x‖ ^ 2 := by
    rw [← mul_pow]; exact pow_le_pow_left₀ (norm_nonneg _) hTx 2
  have hprod : ‖T‖ * (‖T‖ * ‖x‖ ^ 2) ≤ ‖T‖ * @inner ℝ _ _ (T x) x :=
    mul_le_mul_of_nonneg_left h hT0
  have hle : ‖T x - ‖T‖ • x‖ ^ 2 ≤ 0 := by
    rw [key]; nlinarith
  have h0 : ‖T x - ‖T‖ • x‖ = 0 := by
    have := sq_nonneg ‖T x - ‖T‖ • x‖
    exact pow_eq_zero_iff (n := 2) (by norm_num) |>.1 (le_antisymm hle this)
  exact sub_eq_zero.1 (norm_eq_zero.1 h0)

/-- **Rayleigh equality gives an eigenvector.** For any bounded operator `T` on a
real inner product space, `⟪T x, x⟫ = ‖T‖ ‖x‖²` implies `T x = ‖T‖ • x`. No
self-adjointness or positivity hypothesis is needed. -/
theorem apply_eq_norm_smul_of_rayleigh_eq {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] (T : H →L[ℝ] H) (x : H)
    (h : @inner ℝ _ _ (T x) x = ‖T‖ * ‖x‖ ^ 2) : T x = ‖T‖ • x :=
  apply_eq_norm_smul_of_norm_mul_sq_le_inner T x h.ge

end Jentzsch

/-! ### Positivity-preserving operators -/

/-- A map `T` on real `L²(X, μ)` is positivity-preserving if it sends a.e.
nonnegative functions to a.e. nonnegative functions. This is the weak companion of
`IsPositivityImproving` (Reed & Simon IV, Sec. XIII.12). -/
def IsPositivityPreserving (μ : Measure X)
    (T : Lp (α := X) ℝ 2 μ → Lp (α := X) ℝ 2 μ) : Prop :=
  ∀ f : Lp (α := X) ℝ 2 μ, (∀ᵐ x ∂μ, 0 ≤ f x) → ∀ᵐ x ∂μ, 0 ≤ T f x

/-- A linear positivity-improving operator is positivity-preserving. The case
`f = 0` uses `T 0 = 0`; the case `f ≠ 0` weakens `> 0` to `≥ 0`. -/
theorem IsPositivityImproving.apply_nonneg {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}
    (hT : IsPositivityImproving μ T) : IsPositivityPreserving μ T := by
  intro f hf
  by_cases h0 : f = 0
  · subst h0
    rw [map_zero]
    filter_upwards [Lp.coeFn_zero ℝ 2 μ] with x hx
    rw [hx]; rfl
  · filter_upwards [hT f hf h0] with x hx using hx.le

/-- **`|T f| ≤ T |f|` a.e.** for a positivity-preserving linear `T`. Both
`|f| - f` and `|f| + f` are a.e. nonnegative, so `T |f| - T f ≥ 0` and
`T |f| + T f ≥ 0` a.e. -/
theorem IsPositivityPreserving.abs_apply_le_apply_abs {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}
    (hT : IsPositivityPreserving μ T) (f : Lp ℝ 2 μ) :
    ∀ᵐ x ∂μ, |T f x| ≤ T |f| x := by
  have h1 : ∀ᵐ x ∂μ, 0 ≤ (|f| - f) x := by
    filter_upwards [Lp.coeFn_sub |f| f, Lp.coeFn_abs f] with x hx habs
    rw [hx, Pi.sub_apply, habs]; exact sub_nonneg.2 (le_abs_self _)
  have h2 : ∀ᵐ x ∂μ, 0 ≤ (|f| + f) x := by
    filter_upwards [Lp.coeFn_add |f| f, Lp.coeFn_abs f] with x hx habs
    rw [hx, Pi.add_apply, habs]
    have := neg_abs_le (f x)
    linarith
  have h1' := hT _ h1
  have h2' := hT _ h2
  rw [map_sub] at h1'
  rw [map_add] at h2'
  filter_upwards [h1', h2', Lp.coeFn_sub (T |f|) (T f), Lp.coeFn_add (T |f|) (T f)]
    with x ha hb hs hadd
  rw [hs, Pi.sub_apply] at ha
  rw [hadd, Pi.add_apply] at hb
  exact abs_le.2 ⟨by linarith, by linarith⟩

/-- **`⟪T f, f⟫ ≤ ⟪T |f|, |f|⟫`** for a positivity-preserving linear `T`:
integrate `T f · f ≤ |T f| |f| ≤ T |f| · |f|`. -/
theorem IsPositivityPreserving.inner_apply_le_inner_apply_abs
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}
    (hT : IsPositivityPreserving μ T) (f : Lp ℝ 2 μ) :
    @inner ℝ _ _ (T f) f ≤ @inner ℝ _ _ (T |f|) |f| := by
  rw [Jentzsch.inner_eq_integral_mul, Jentzsch.inner_eq_integral_mul]
  refine integral_mono_ae (Jentzsch.integrable_mul _ _) (Jentzsch.integrable_mul _ _) ?_
  filter_upwards [hT.abs_apply_le_apply_abs f, Lp.coeFn_abs f] with x hx habs
  rw [habs]
  calc T f x * f x ≤ |T f x * f x| := le_abs_self _
    _ = |T f x| * |f x| := abs_mul _ _
    _ ≤ T |f| x * |f x| := mul_le_mul_of_nonneg_right hx (abs_nonneg _)

/-- If `w` is an eigenvector for `‖T‖` of a positivity-preserving `T`, so is
`|w|`: `⟪T |w|, |w|⟫ ≥ ⟪T w, w⟫ = ‖T‖ ‖w‖² = ‖T‖ ‖|w|‖²`, and equality in the
Rayleigh bound forces an eigenvector. -/
theorem IsPositivityPreserving.topEigenvector_abs {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}
    (hT : IsPositivityPreserving μ T) {w : Lp ℝ 2 μ} (hw : T w = ‖T‖ • w) :
    T |w| = ‖T‖ • |w| := by
  apply Jentzsch.apply_eq_norm_smul_of_norm_mul_sq_le_inner
  have h1 : @inner ℝ _ _ (T w) w = ‖T‖ * ‖w‖ ^ 2 := by
    rw [hw, real_inner_smul_left, real_inner_self_eq_norm_sq]
  rw [norm_abs_eq_norm, ← h1]
  exact hT.inner_apply_le_inner_apply_abs w

/-- The positive part `w⁺` of an eigenvector for `‖T‖` is an eigenvector for `‖T‖`. -/
theorem IsPositivityPreserving.topEigenvector_posPart {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}
    (hT : IsPositivityPreserving μ T) {w : Lp ℝ 2 μ} (hw : T w = ‖T‖ • w) :
    T (Lp.posPart w) = ‖T‖ • Lp.posPart w := by
  rw [Jentzsch.posPart_eq_half_smul, map_smul, map_add, hT.topEigenvector_abs hw, hw,
    ← smul_add, smul_comm]

/-- The negative part `w⁻` of an eigenvector for `‖T‖` is an eigenvector for `‖T‖`. -/
theorem IsPositivityPreserving.topEigenvector_negPart {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}
    (hT : IsPositivityPreserving μ T) {w : Lp ℝ 2 μ} (hw : T w = ‖T‖ • w) :
    T (Lp.negPart w) = ‖T‖ • Lp.negPart w := by
  rw [Jentzsch.negPart_eq_half_smul, map_smul, map_sub, hT.topEigenvector_abs hw, hw,
    ← smul_sub, smul_comm]

/-! ### Positivity-improving operators: sign and simplicity of the top eigenvector -/

/-- A nonzero, a.e. nonnegative eigenvector for `‖T‖` of a positivity-improving
`T` is a.e. strictly positive: `‖T‖ u = T u > 0` a.e. and `‖T‖ ≥ 0`. -/
theorem IsPositivityImproving.topEigenvector_ae_pos_of_nonneg
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    {u : Lp ℝ 2 μ} (hu : T u = ‖T‖ • u) (hu0 : u ≠ 0) (hnn : ∀ᵐ x ∂μ, 0 ≤ u x) :
    ∀ᵐ x ∂μ, 0 < u x := by
  have hpos := hT u hnn hu0
  rw [hu] at hpos
  filter_upwards [hpos, Lp.coeFn_smul ‖T‖ u] with x hx hs
  rw [hs, Pi.smul_apply, smul_eq_mul] at hx
  exact pos_of_mul_pos_right hx (norm_nonneg T)

/-- **Every nonzero top eigenvector has a strict sign.** If `T` is
positivity-improving, `T w = ‖T‖ • w` and `w ≠ 0`, then `w > 0` a.e. or `w < 0`
a.e.

`|w| + w = 2 w⁺` is a nonnegative eigenvector for `‖T‖`. If it is nonzero it is
a.e. strictly positive, which forces `w > 0` a.e. If it is zero then `w ≤ 0`
a.e., and the same argument applied to `-w` gives `w < 0` a.e. -/
theorem IsPositivityImproving.topEigenvector_ae_pos_or_neg
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    {w : Lp ℝ 2 μ} (hw : T w = ‖T‖ • w) (hw0 : w ≠ 0) :
    (∀ᵐ x ∂μ, 0 < w x) ∨ (∀ᵐ x ∂μ, w x < 0) := by
  have habs := hT.apply_nonneg.topEigenvector_abs hw
  have hp : T (|w| + w) = ‖T‖ • (|w| + w) := by
    rw [map_add, habs, hw, smul_add]
  have hpnn : ∀ᵐ x ∂μ, 0 ≤ (|w| + w) x := by
    filter_upwards [Lp.coeFn_add |w| w, Lp.coeFn_abs w] with x hx ha
    rw [hx, Pi.add_apply, ha]
    have := neg_abs_le (w x)
    linarith
  by_cases hp0 : |w| + w = 0
  · -- `w ≤ 0` a.e.; then `-w` is a nonnegative nonzero top eigenvector
    right
    have hneg : T (-w) = ‖T‖ • (-w) := by rw [map_neg, hw, smul_neg]
    have hnn : ∀ᵐ x ∂μ, 0 ≤ (-w) x := by
      have h0 := Lp.eq_zero_iff_ae_eq_zero.1 hp0
      filter_upwards [h0, Lp.coeFn_add |w| w, Lp.coeFn_abs w, Lp.coeFn_neg w]
        with x hx hadd ha hn
      rw [hadd, Pi.add_apply, ha, Pi.zero_apply] at hx
      rw [hn, Pi.neg_apply]
      have := le_abs_self (w x)
      linarith
    have hpos := hT.topEigenvector_ae_pos_of_nonneg hneg (neg_ne_zero.2 hw0) hnn
    filter_upwards [hpos, Lp.coeFn_neg w] with x hx hn
    rw [hn, Pi.neg_apply] at hx
    linarith
  · left
    have hpos := hT.topEigenvector_ae_pos_of_nonneg hp hp0 hpnn
    filter_upwards [hpos, Lp.coeFn_add |w| w, Lp.coeFn_abs w] with x hx hadd ha
    rw [hadd, Pi.add_apply, ha] at hx
    by_contra hle
    rw [abs_of_nonpos (not_lt.1 hle)] at hx
    linarith

/-- Simplicity relative to an a.e. strictly positive top eigenvector `a`: the
component `u = w - c a` of `w` orthogonal to `a` is again a top eigenvector, and a
nonzero top eigenvector has a strict sign, so it cannot be orthogonal to `a`. -/
private theorem IsPositivityImproving.topEigenspace_simple_of_ae_pos
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    {a : Lp ℝ 2 μ} (ha : T a = ‖T‖ • a) (ha0 : a ≠ 0) (hapos : ∀ᵐ x ∂μ, 0 < a x)
    (w : Lp ℝ 2 μ) (hw : T w = ‖T‖ • w) : ∃ c : ℝ, w = c • a := by
  have haa : @inner ℝ _ _ a a ≠ 0 := by
    rw [real_inner_self_eq_norm_sq]; exact pow_ne_zero 2 (norm_ne_zero_iff.2 ha0)
  set c : ℝ := @inner ℝ _ _ a w / @inner ℝ _ _ a a with hc
  refine ⟨c, ?_⟩
  set u := w - c • a with hu_def
  have hu : T u = ‖T‖ • u := by
    rw [hu_def, map_sub, map_smul, hw, ha, smul_sub, smul_comm c ‖T‖ a]
  have horth : @inner ℝ _ _ a u = 0 := by
    rw [hu_def, inner_sub_right, real_inner_smul_right, hc, div_mul_cancel₀ _ haa, sub_self]
  by_contra hne
  have hu0 : u ≠ 0 := fun h => hne (sub_eq_zero.1 h)
  rcases hT.topEigenvector_ae_pos_or_neg hu hu0 with hpos | hneg
  · have := Jentzsch.inner_pos_of_ae_pos hapos (hpos.mono fun x hx => hx.le) hu0
    linarith
  · have hnn : ∀ᵐ x ∂μ, 0 ≤ (-u) x := by
      filter_upwards [hneg, Lp.coeFn_neg u] with x hx hn
      rw [hn, Pi.neg_apply]; linarith
    have := Jentzsch.inner_pos_of_ae_pos hapos hnn (neg_ne_zero.2 hu0)
    rw [inner_neg_right, horth, neg_zero] at this
    exact lt_irrefl _ this

/-- **Jentzsch simplicity: the eigenspace for `‖T‖` is at most one-dimensional.**

If `T` is positivity-improving on real `L²(X, μ)` and `v₀ ≠ 0` satisfies
`T v₀ = ‖T‖ • v₀`, then every `w` with `T w = ‖T‖ • w` is a real multiple of
`v₀`. This is exactly the hypothesis `hsimple` of `perronFrobenius_gap`.

Hypotheses used: linearity and boundedness of `T`, `IsPositivityImproving`,
`v₀ ≠ 0`. Not used: compactness, self-adjointness, positivity of `T` as a
quadratic form, `T ≠ 0`, finiteness of `μ`. The statement does not assert that
such a `v₀` exists; existence is `perronFrobenius_simpleLargestEigenvalue`
(compact, self-adjoint, positive `T ≠ 0`). -/
theorem IsPositivityImproving.topEigenspace_simple
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    {v₀ : Lp ℝ 2 μ} (hv₀ : T v₀ = ‖T‖ • v₀) (hv₀0 : v₀ ≠ 0) :
    ∀ w : Lp ℝ 2 μ, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀ := by
  intro w hw
  rcases hT.topEigenvector_ae_pos_or_neg hv₀ hv₀0 with hpos | hneg
  · exact hT.topEigenspace_simple_of_ae_pos hv₀ hv₀0 hpos w hw
  · have hneg' : T (-v₀) = ‖T‖ • (-v₀) := by rw [map_neg, hv₀, smul_neg]
    have hpos : ∀ᵐ x ∂μ, 0 < (-v₀) x := by
      filter_upwards [hneg, Lp.coeFn_neg v₀] with x hx hn
      rw [hn, Pi.neg_apply]; linarith
    obtain ⟨c, hc⟩ :=
      hT.topEigenspace_simple_of_ae_pos hneg' (neg_ne_zero.2 hv₀0) hpos w hw
    exact ⟨-c, by rw [hc, smul_neg, neg_smul]⟩

/-! ### Perron-Frobenius gap with simplicity discharged -/

/-- **Perron-Frobenius-Jentzsch on `L²(X, μ)`, with `hsimple` discharged.**

Let `T` be a compact, self-adjoint operator on real `L²(X, μ)` that is positive as
a quadratic form, nonzero, and positivity-improving. Then there is a unit vector
`v₀` with

* `T v₀ = ‖T‖ • v₀`;
* `v₀ > 0` μ-a.e.;
* every eigenvector of `T` for `‖T‖` is a real multiple of `v₀` (simplicity);
* every eigenvalue `ev₁` of a unit eigenvector orthogonal to `v₀` satisfies
  `ev₁ < ‖T‖` (the gap of `perronFrobenius_gap`).

Existence comes from `perronFrobenius_simpleLargestEigenvalue`, which is where
compactness, self-adjointness, quadratic-form positivity and `T ≠ 0` are used.
Simplicity and the sign come from `IsPositivityImproving.topEigenspace_simple`;
the gap is `perronFrobenius_gap` with `hsimple` supplied.

Scope: the quadratic-form positivity `hpos` is not implied by positivity
improvement (the kernel `[[1,2],[2,1]]` is positivity-improving with eigenvalue
`-1`). Since `hpos` makes every eigenvalue nonnegative, the bound here also bounds
`|ev₁|`. It is a strict bound on each eigenvalue, not a uniform gap.
`jentzsch_of_positivityImproving` below drops `hpos`, and
`jentzsch_uniformGap_of_positivityImproving` gives the uniform gap. This theorem
does not show that any particular transfer operator satisfies its hypotheses. -/
theorem perronFrobenius_gap_of_positivityImproving
    (T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : Lp ℝ 2 μ, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g))
    (hnonzero : T ≠ 0) (hpos : ∀ x : Lp ℝ 2 μ, 0 ≤ @inner ℝ _ _ (T x) x)
    (hPI : IsPositivityImproving μ T) :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ T v₀ = ‖T‖ • v₀ ∧ (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      (∀ w : Lp ℝ 2 μ, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∀ v₁ : Lp ℝ 2 μ, ‖v₁‖ = 1 → @inner ℝ _ _ v₀ v₁ = 0 →
        ∀ ev₁ : ℝ, T v₁ = ev₁ • v₁ → ev₁ < ‖T‖ := by
  obtain ⟨v, hv1, hvT⟩ := perronFrobenius_simpleLargestEigenvalue T hcompact hsa hnonzero hpos
  have hv0 : v ≠ 0 := by
    intro h; rw [h, norm_zero] at hv1; exact zero_ne_one hv1
  -- choose the sign so that the eigenvector is a.e. strictly positive
  obtain ⟨v₀, hv₀1, hv₀T, hv₀pos⟩ : ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ T v₀ = ‖T‖ • v₀ ∧
      ∀ᵐ x ∂μ, 0 < v₀ x := by
    rcases hPI.topEigenvector_ae_pos_or_neg hvT hv0 with hp | hn
    · exact ⟨v, hv1, hvT, hp⟩
    · refine ⟨-v, by rw [norm_neg, hv1], by rw [map_neg, hvT, smul_neg], ?_⟩
      filter_upwards [hn, Lp.coeFn_neg v] with x hx hneg
      rw [hneg, Pi.neg_apply]; linarith
  have hv₀0 : v₀ ≠ 0 := by
    intro h; rw [h, norm_zero] at hv₀1; exact zero_ne_one hv₀1
  have hsimple := hPI.topEigenspace_simple hv₀T hv₀0
  refine ⟨v₀, hv₀1, hv₀T, hv₀pos, hsimple, ?_⟩
  intro v₁ hv₁1 horth ev₁ hev₁
  exact perronFrobenius_gap T hcompact hsa hnonzero hpos v₀ hv₀1 hv₀T hsimple v₁ hv₁1 horth
    ev₁ hev₁

/-! ### Jentzsch without quadratic-form positivity -/

/-- **`|⟪T f, f⟫| ≤ ⟪T |f|, |f|⟫`** for a positivity-preserving linear `T`:
integrate `|T f · f| ≤ T |f| · |f|`. -/
theorem IsPositivityPreserving.abs_inner_apply_le_inner_apply_abs
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}
    (hT : IsPositivityPreserving μ T) (f : Lp ℝ 2 μ) :
    |@inner ℝ _ _ (T f) f| ≤ @inner ℝ _ _ (T |f|) |f| := by
  rw [Jentzsch.inner_eq_integral_mul, Jentzsch.inner_eq_integral_mul]
  have hpt : ∀ᵐ x ∂μ, |T f x * f x| ≤ T |f| x * |f| x := by
    filter_upwards [hT.abs_apply_le_apply_abs f, Lp.coeFn_abs f] with x hx habs
    rw [habs, abs_mul]
    exact mul_le_mul_of_nonneg_right hx (abs_nonneg _)
  rw [abs_le]
  constructor
  · rw [neg_le, ← integral_neg]
    refine integral_mono_ae (Jentzsch.integrable_mul _ _).neg (Jentzsch.integrable_mul _ _) ?_
    filter_upwards [hpt] with x hx
    have := neg_abs_le (T f x * f x)
    show -(T f x * f x) ≤ T |f| x * |f| x
    linarith
  · refine integral_mono_ae (Jentzsch.integrable_mul _ _) (Jentzsch.integrable_mul _ _) ?_
    filter_upwards [hpt] with x hx
    exact (le_abs_self _).trans hx

/-- If `a ≥ 0` a.e., `T a = ‖T‖ • b`, and `a` vanishes wherever `b > 0`, then `a = 0`. -/
private theorem IsPositivityImproving.eq_zero_of_apply_eq_smul_of_disjoint
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    {a b : Lp ℝ 2 μ} (ha : ∀ᵐ x ∂μ, 0 ≤ a x) (hab : T a = ‖T‖ • b)
    (hdisj : ∀ᵐ x ∂μ, 0 < b x → a x = 0) : a = 0 := by
  by_contra ha0
  have hpos := hT a ha ha0
  rw [hab] at hpos
  refine ha0 (Lp.eq_zero_iff_ae_eq_zero.2 ?_)
  filter_upwards [hpos, Lp.coeFn_smul ‖T‖ b, hdisj] with x hx hs hd
  rw [hs, Pi.smul_apply, smul_eq_mul] at hx
  exact hd (pos_of_mul_pos_right hx (norm_nonneg T))

/-- **`-‖T‖` is not an eigenvalue of a positivity-improving operator.** If `T` is
positivity-improving and `T w = -‖T‖ • w`, then `w = 0`.

From `|⟪T w, w⟫| ≤ ⟪T |w|, |w|⟫` the vector `|w|` is an eigenvector for `‖T‖`.
Then `p = |w| + w` and `n = |w| - w` (twice the positive and negative parts)
satisfy `T p = ‖T‖ n` and `T n = ‖T‖ p`. If `p ≠ 0`, positivity improvement makes
`n > 0` a.e., hence `w < 0` a.e., hence `p = 0` a.e.; so `p = 0`, and likewise
`n = 0`. Thus `2 w = p - n = 0`.

No compactness, self-adjointness or quadratic-form positivity is used. On a
positivity-preserving operator the statement is false (the swap of two points,
`JentzschControls.negEigenvalue_fails_for_positivityPreserving`). -/
theorem IsPositivityImproving.eq_zero_of_apply_eq_neg_norm_smul
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    {w : Lp ℝ 2 μ} (hw : T w = -‖T‖ • w) : w = 0 := by
  -- `|w|` is an eigenvector for `‖T‖`
  have habs : T |w| = ‖T‖ • |w| := by
    apply Jentzsch.apply_eq_norm_smul_of_norm_mul_sq_le_inner
    have h1 : @inner ℝ _ _ (T w) w = -(‖T‖ * ‖w‖ ^ 2) := by
      rw [hw, real_inner_smul_left, real_inner_self_eq_norm_sq, neg_mul]
    have h2 := hT.apply_nonneg.abs_inner_apply_le_inner_apply_abs w
    rw [h1, abs_neg, abs_of_nonneg (by positivity)] at h2
    rw [norm_abs_eq_norm]; exact h2
  have hp : T (|w| + w) = ‖T‖ • (|w| - w) := by
    rw [map_add, habs, hw, neg_smul, smul_sub, sub_eq_add_neg]
  have hn : T (|w| - w) = ‖T‖ • (|w| + w) := by
    rw [map_sub, habs, hw, neg_smul, smul_add, sub_neg_eq_add]
  have hpe : ∀ᵐ x ∂μ, (|w| + w) x = |w x| + w x := by
    filter_upwards [Lp.coeFn_add |w| w, Lp.coeFn_abs w] with x h1 h2
    rw [h1, Pi.add_apply, h2]
  have hne : ∀ᵐ x ∂μ, (|w| - w) x = |w x| - w x := by
    filter_upwards [Lp.coeFn_sub |w| w, Lp.coeFn_abs w] with x h1 h2
    rw [h1, Pi.sub_apply, h2]
  have hp0 : |w| + w = 0 := by
    refine hT.eq_zero_of_apply_eq_smul_of_disjoint ?_ hp ?_
    · filter_upwards [hpe] with x h
      rw [h]; have := neg_abs_le (w x); linarith
    · filter_upwards [hpe, hne] with x h1 h2 hb
      rw [h2] at hb; rw [h1]
      have hw0 : w x < 0 := by
        by_contra hc; rw [abs_of_nonneg (not_lt.1 hc)] at hb; linarith
      rw [abs_of_neg hw0]; ring
  have hn0 : |w| - w = 0 := by
    refine hT.eq_zero_of_apply_eq_smul_of_disjoint ?_ hn ?_
    · filter_upwards [hne] with x h
      rw [h]; have := le_abs_self (w x); linarith
    · filter_upwards [hpe, hne] with x h1 h2 hb
      rw [h1] at hb; rw [h2]
      have hw0 : 0 < w x := by
        by_contra hc; rw [abs_of_nonpos (not_lt.1 hc)] at hb; linarith
      rw [abs_of_pos hw0]; ring
  have h2w : (2 : ℝ) • w = 0 := by
    rw [two_smul]
    calc w + w = (|w| + w) - (|w| - w) := by abel
      _ = 0 := by rw [hp0, hn0, sub_zero]
  exact (smul_eq_zero.1 h2w).resolve_left two_ne_zero

/-- Every eigenvalue of a bounded operator is bounded in absolute value by its
norm. -/
theorem Jentzsch.abs_eigenvalue_le_norm {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] (T : H →L[ℝ] H) {v : H} (hv0 : v ≠ 0) {ev : ℝ}
    (hev : T v = ev • v) : |ev| ≤ ‖T‖ := by
  have h := T.le_opNorm v
  rw [hev, norm_smul, Real.norm_eq_abs] at h
  exact le_of_mul_le_mul_right h (norm_pos_iff.2 hv0)

/-- **Strict bound on each eigenvalue orthogonal to a top eigenvector.** If `T`
is positivity-improving, `v₀ ≠ 0` with `T v₀ = ‖T‖ • v₀`, and `v₁ ≠ 0` is an
eigenvector orthogonal to `v₀` with eigenvalue `ev₁`, then `|ev₁| < ‖T‖`.

`ev₁ = ‖T‖` is excluded by `topEigenspace_simple` and orthogonality;
`ev₁ = -‖T‖` is excluded by `eq_zero_of_apply_eq_neg_norm_smul`. No compactness,
self-adjointness or quadratic-form positivity is used.

This bounds each eigenvalue separately. It is not a spectral gap: without
compactness, eigenvalues or continuous spectrum on `v₀ᗮ` may accumulate at
`±‖T‖`. The uniform bound, which uses compactness and self-adjointness, is
`IsPositivityImproving.exists_norm_apply_le_of_orthogonal`. -/
theorem IsPositivityImproving.abs_eigenvalue_lt_norm_of_orthogonal
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    {v₀ : Lp ℝ 2 μ} (hv₀ : T v₀ = ‖T‖ • v₀) (hv₀0 : v₀ ≠ 0)
    {v₁ : Lp ℝ 2 μ} (hv₁0 : v₁ ≠ 0) (horth : @inner ℝ _ _ v₀ v₁ = 0)
    {ev₁ : ℝ} (hev₁ : T v₁ = ev₁ • v₁) : |ev₁| < ‖T‖ := by
  refine lt_of_le_of_ne (Jentzsch.abs_eigenvalue_le_norm T hv₁0 hev₁) ?_
  intro heq
  rcases abs_eq (norm_nonneg T) |>.1 heq with h | h
  · rw [h] at hev₁
    obtain ⟨c, hc⟩ := hT.topEigenspace_simple hv₀ hv₀0 v₁ hev₁
    have hinner : @inner ℝ _ _ v₀ v₁ = c * ‖v₀‖ ^ 2 := by
      rw [hc, real_inner_smul_right, real_inner_self_eq_norm_sq]
    rw [horth] at hinner
    have hc0 : c = 0 := by
      rcases mul_eq_zero.1 hinner.symm with h' | h'
      · exact h'
      · exact absurd (pow_eq_zero_iff two_ne_zero |>.1 h') (norm_ne_zero_iff.2 hv₀0)
    exact hv₁0 (by rw [hc, hc0, zero_smul])
  · rw [h] at hev₁
    exact hv₁0 (hT.eq_zero_of_apply_eq_neg_norm_smul hev₁)


/-- For self-adjoint `T` on a real inner product space, `‖T ∘ T‖ = ‖T‖²`. -/
theorem Jentzsch.norm_comp_self_of_selfAdjoint {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] (T : H →L[ℝ] H)
    (hsa : ∀ f g : H, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g)) :
    ‖T.comp T‖ = ‖T‖ ^ 2 := by
  apply le_antisymm
  · rw [sq]; exact T.opNorm_comp_le T
  · have hb : ∀ x : H, ‖T x‖ ≤ Real.sqrt ‖T.comp T‖ * ‖x‖ := by
      intro x
      have h1 : ‖T x‖ ^ 2 ≤ ‖T.comp T‖ * ‖x‖ ^ 2 := by
        rw [← real_inner_self_eq_norm_sq, hsa, ← ContinuousLinearMap.comp_apply,
          real_inner_comm]
        calc @inner ℝ _ _ ((T.comp T) x) x ≤ ‖(T.comp T) x‖ * ‖x‖ := real_inner_le_norm _ _
          _ ≤ ‖T.comp T‖ * ‖x‖ * ‖x‖ := by
            gcongr; exact (T.comp T).le_opNorm x
          _ = ‖T.comp T‖ * ‖x‖ ^ 2 := by ring
      rw [← Real.sqrt_sq (norm_nonneg (T x)), ← Real.sqrt_sq (norm_nonneg x),
        ← Real.sqrt_mul (norm_nonneg _)]
      exact Real.sqrt_le_sqrt h1
    have h2 : ‖T‖ ≤ Real.sqrt ‖T.comp T‖ := T.opNorm_le_bound (Real.sqrt_nonneg _) hb
    calc ‖T‖ ^ 2 ≤ Real.sqrt ‖T.comp T‖ ^ 2 := pow_le_pow_left₀ (norm_nonneg _) h2 2
      _ = ‖T.comp T‖ := Real.sq_sqrt (norm_nonneg _)

/-- **Existence of a top eigenvector without quadratic-form positivity.** A
compact, self-adjoint, positivity-improving `T ≠ 0` on real `L²(X, μ)` has a unit
eigenvector for `‖T‖`.

`perronFrobenius_simpleLargestEigenvalue` applies to `S = T ∘ T`, which is
compact, self-adjoint and positive with `‖S‖ = ‖T‖²`. It gives a unit `v` with
`T (T v) = ‖T‖² v`. Then `u = T v + ‖T‖ v` satisfies `T u = ‖T‖ u`, and `u ≠ 0`
because `T v = -‖T‖ v` would force `v = 0`
(`eq_zero_of_apply_eq_neg_norm_smul`). -/
theorem IsPositivityImproving.exists_topEigenvector
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : Lp ℝ 2 μ, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g))
    (hnonzero : T ≠ 0) :
    ∃ v : Lp ℝ 2 μ, ‖v‖ = 1 ∧ T v = ‖T‖ • v := by
  set S := T.comp T with hS
  have hScompact : IsCompactOperator S := by
    rw [hS, ContinuousLinearMap.coe_comp]; exact hcompact.clm_comp T
  have hSsa : ∀ f g : Lp ℝ 2 μ, @inner ℝ _ _ (S f) g = @inner ℝ _ _ f (S g) := by
    intro f g
    simp only [hS, ContinuousLinearMap.comp_apply]
    rw [hsa, hsa]
  have hSpos : ∀ x : Lp ℝ 2 μ, 0 ≤ @inner ℝ _ _ (S x) x := by
    intro x
    simp only [hS, ContinuousLinearMap.comp_apply]
    rw [hsa]; exact real_inner_self_nonneg
  have hSnorm : ‖S‖ = ‖T‖ ^ 2 := Jentzsch.norm_comp_self_of_selfAdjoint T hsa
  have hTpos : 0 < ‖T‖ := norm_pos_iff.2 hnonzero
  have hSnonzero : S ≠ 0 := by
    intro h; rw [h, norm_zero] at hSnorm; nlinarith
  obtain ⟨v, hv1, hvS⟩ :=
    perronFrobenius_simpleLargestEigenvalue S hScompact hSsa hSnonzero hSpos
  rw [hSnorm, hS, ContinuousLinearMap.comp_apply] at hvS
  -- `u = T v + ‖T‖ v` is an eigenvector of `T` for `‖T‖`
  set u := T v + ‖T‖ • v with hu_def
  have hu : T u = ‖T‖ • u := by
    rw [hu_def, map_add, map_smul, hvS, smul_add, smul_smul, ← sq, add_comm]
  have hv0 : v ≠ 0 := by
    intro h; rw [h, norm_zero] at hv1; exact zero_ne_one hv1
  have hu0 : u ≠ 0 := by
    intro h
    have hTv : T v = -‖T‖ • v := by
      rw [neg_smul, eq_neg_iff_add_eq_zero]; exact h
    exact hv0 (hT.eq_zero_of_apply_eq_neg_norm_smul hTv)
  refine ⟨‖u‖⁻¹ • u, ?_, ?_⟩
  · rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 hu0)]
  · rw [map_smul, hu, smul_comm]

/-- **Jentzsch's theorem on `L²(X, μ)`, without quadratic-form positivity.**

Let `T` be a compact, self-adjoint, nonzero, positivity-improving operator on
real `L²(X, μ)`. Then there is a unit vector `v₀` with

* `T v₀ = ‖T‖ • v₀`;
* `v₀ > 0` μ-a.e.;
* every eigenvector for `‖T‖` is a real multiple of `v₀`;
* every eigenvalue `ev₁` of a nonzero eigenvector orthogonal to `v₀` satisfies
  `|ev₁| < ‖T‖`. This is a strict bound on each eigenvalue separately; the
  uniform bound on `v₀ᗮ`, which is what a transfer-matrix gap `-log(δ / ‖T‖) > 0`
  needs, is `jentzsch_uniformGap_of_positivityImproving`.

Compared with `perronFrobenius_gap_of_positivityImproving`, the hypothesis
`hpos` (quadratic-form positivity) is dropped and the bound covers `|ev₁|`, not
only `ev₁`. The two-point kernel `[[1,2],[2,1]]`
(`JentzschControls.twoPointSigned_*`) satisfies these hypotheses but not
`hpos`. -/
theorem jentzsch_of_positivityImproving
    (T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : Lp ℝ 2 μ, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g))
    (hnonzero : T ≠ 0) (hPI : IsPositivityImproving μ T) :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ T v₀ = ‖T‖ • v₀ ∧ (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      (∀ w : Lp ℝ 2 μ, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∀ v₁ : Lp ℝ 2 μ, v₁ ≠ 0 → @inner ℝ _ _ v₀ v₁ = 0 →
        ∀ ev₁ : ℝ, T v₁ = ev₁ • v₁ → |ev₁| < ‖T‖ := by
  obtain ⟨v, hv1, hvT⟩ := hPI.exists_topEigenvector hcompact hsa hnonzero
  have hv0 : v ≠ 0 := by
    intro h; rw [h, norm_zero] at hv1; exact zero_ne_one hv1
  obtain ⟨v₀, hv₀1, hv₀T, hv₀pos⟩ : ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ T v₀ = ‖T‖ • v₀ ∧
      ∀ᵐ x ∂μ, 0 < v₀ x := by
    rcases hPI.topEigenvector_ae_pos_or_neg hvT hv0 with hp | hn
    · exact ⟨v, hv1, hvT, hp⟩
    · refine ⟨-v, by rw [norm_neg, hv1], by rw [map_neg, hvT, smul_neg], ?_⟩
      filter_upwards [hn, Lp.coeFn_neg v] with x hx hneg
      rw [hneg, Pi.neg_apply]; linarith
  have hv₀0 : v₀ ≠ 0 := by
    intro h; rw [h, norm_zero] at hv₀1; exact zero_ne_one hv₀1
  refine ⟨v₀, hv₀1, hv₀T, hv₀pos, hPI.topEigenspace_simple hv₀T hv₀0, ?_⟩
  intro v₁ hv₁0 horth ev₁ hev₁
  exact hPI.abs_eigenvalue_lt_norm_of_orthogonal hv₀T hv₀0 hv₁0 horth hev₁

/-! ### The uniform gap on the orthogonal complement

`abs_eigenvalue_lt_norm_of_orthogonal` bounds each eigenvalue on `v₀ᗮ` strictly
below `‖T‖`, one eigenvalue at a time. For a compact self-adjoint `T` this
becomes a uniform bound: the restriction of `T` to the invariant closed subspace
`v₀ᗮ` is again compact and self-adjoint, so its norm is attained as `|ev|` for
an eigenvalue `ev`, and that eigenvalue obeys the strict bound. -/

/-- A compact, self-adjoint `T ≠ 0` on a real Hilbert space has a nonzero
eigenvector for `‖T‖` or for `-‖T‖`.

`perronFrobenius_simpleLargestEigenvalue` applies to `T ∘ T`, which is compact,
self-adjoint and positive with `‖T ∘ T‖ = ‖T‖²`, and gives a unit `v` with
`T (T v) = ‖T‖² v`. If `u = T v + ‖T‖ v ≠ 0` then `T u = ‖T‖ u`; otherwise
`T v = -‖T‖ v`. -/
theorem Jentzsch.exists_eigenvector_abs_eq_norm {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] (T : H →L[ℝ] H)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : H, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g))
    (hnonzero : T ≠ 0) :
    ∃ v : H, v ≠ 0 ∧ (T v = ‖T‖ • v ∨ T v = -‖T‖ • v) := by
  set S := T.comp T with hS
  have hScompact : IsCompactOperator S := by
    rw [hS, ContinuousLinearMap.coe_comp]; exact hcompact.clm_comp T
  have hSsa : ∀ f g : H, @inner ℝ _ _ (S f) g = @inner ℝ _ _ f (S g) := by
    intro f g
    simp only [hS, ContinuousLinearMap.comp_apply]
    rw [hsa, hsa]
  have hSpos : ∀ x : H, 0 ≤ @inner ℝ _ _ (S x) x := by
    intro x
    simp only [hS, ContinuousLinearMap.comp_apply]
    rw [hsa]; exact real_inner_self_nonneg
  have hSnorm : ‖S‖ = ‖T‖ ^ 2 := Jentzsch.norm_comp_self_of_selfAdjoint T hsa
  have hTpos : 0 < ‖T‖ := norm_pos_iff.2 hnonzero
  have hSnonzero : S ≠ 0 := by
    intro h; rw [h, norm_zero] at hSnorm; nlinarith
  obtain ⟨v, hv1, hvS⟩ :=
    perronFrobenius_simpleLargestEigenvalue S hScompact hSsa hSnonzero hSpos
  rw [hSnorm, hS, ContinuousLinearMap.comp_apply] at hvS
  have hv0 : v ≠ 0 := by
    intro h; rw [h, norm_zero] at hv1; exact zero_ne_one hv1
  set u := T v + ‖T‖ • v with hu_def
  have hu : T u = ‖T‖ • u := by
    rw [hu_def, map_add, map_smul, hvS, smul_add, smul_smul, ← sq, add_comm]
  by_cases hu0 : u = 0
  · refine ⟨v, hv0, Or.inr ?_⟩
    rw [neg_smul, eq_neg_iff_add_eq_zero]; exact hu0
  · exact ⟨u, hu0, Or.inl hu⟩

/-- **From a strict bound on each eigenvalue to a uniform gap.** Let `T ≠ 0` be
compact and self-adjoint on a real Hilbert space, `v₀` an eigenvector of `T`,
and suppose every nonzero eigenvector orthogonal to `v₀` has eigenvalue of
modulus `< ‖T‖`. Then some `δ` with `0 ≤ δ < ‖T‖` satisfies
`‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`.

`δ` is the norm of the restriction `S` of `T` to `K = v₀ᗮ`. `K` is closed and,
by self-adjointness, invariant. `S` is compact (`IsCompactOperator.codRestrict`)
and self-adjoint. If `S ≠ 0`, `Jentzsch.exists_eigenvector_abs_eq_norm` gives an
eigenvector of `S`, hence of `T`, in `K` with eigenvalue `±‖S‖`, and the
hypothesis gives `‖S‖ < ‖T‖`. If `S = 0`, `‖S‖ = 0 < ‖T‖`.

Compactness is where the uniformity comes from; this lemma does not show that it
is necessary. -/
theorem Jentzsch.exists_norm_apply_le_of_orthogonal {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] (T : H →L[ℝ] H)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : H, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g))
    (hnonzero : T ≠ 0) {v₀ : H} {ev₀ : ℝ} (hv₀ : T v₀ = ev₀ • v₀)
    (hstrict : ∀ v : H, v ≠ 0 → @inner ℝ _ _ v₀ v = 0 → ∀ ev : ℝ, T v = ev • v → |ev| < ‖T‖) :
    ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖T‖ ∧
      ∀ w : H, @inner ℝ _ _ v₀ w = 0 → ‖T w‖ ≤ δ * ‖w‖ := by
  set K : Submodule ℝ H := (ℝ ∙ v₀)ᗮ with hK
  have hmem : ∀ w : H, w ∈ K ↔ @inner ℝ _ _ v₀ w = 0 := fun w =>
    Submodule.mem_orthogonal_singleton_iff_inner_right
  have hinv : ∀ x : K, (T.comp K.subtypeL) x ∈ K := by
    intro x
    rw [hmem, ContinuousLinearMap.comp_apply, Submodule.subtypeL_apply, ← hsa, hv₀,
      real_inner_smul_left, (hmem x).1 x.2, mul_zero]
  set S : K →L[ℝ] K := (T.comp K.subtypeL).codRestrict K hinv with hS
  have hSapp : ∀ x : K, (S x : H) = T x := fun x => rfl
  have hScompact : IsCompactOperator S :=
    (hcompact.comp_clm K.subtypeL).codRestrict hinv
      (by rw [hK]; exact Submodule.isClosed_orthogonal _)
  have hSsa : ∀ f g : K, @inner ℝ _ _ (S f) g = @inner ℝ _ _ f (S g) := by
    intro f g
    rw [Submodule.coe_inner, Submodule.coe_inner, hSapp, hSapp, hsa]
  have hSlt : ‖S‖ < ‖T‖ := by
    by_cases hS0 : S = 0
    · rw [hS0, norm_zero]; exact norm_pos_iff.2 hnonzero
    · obtain ⟨u, hu0, hu⟩ := Jentzsch.exists_eigenvector_abs_eq_norm S hScompact hSsa hS0
      have hu0' : (u : H) ≠ 0 := by
        intro h; exact hu0 (Subtype.ext h)
      have horth : @inner ℝ _ _ v₀ (u : H) = 0 := (hmem u).1 u.2
      rcases hu with h | h
      · have hTu : T u = ‖S‖ • (u : H) := by rw [← hSapp, h]; rfl
        have := hstrict u hu0' horth _ hTu
        rwa [abs_of_nonneg (norm_nonneg _)] at this
      · have hTu : T u = (-‖S‖) • (u : H) := by rw [← hSapp, h]; rfl
        have := hstrict u hu0' horth _ hTu
        rwa [abs_neg, abs_of_nonneg (norm_nonneg _)] at this
  refine ⟨‖S‖, norm_nonneg _, hSlt, fun w hw => ?_⟩
  have hwK : w ∈ K := (hmem w).2 hw
  calc ‖T w‖ = ‖S ⟨w, hwK⟩‖ := by rw [← Submodule.norm_coe, hSapp]
    _ ≤ ‖S‖ * ‖(⟨w, hwK⟩ : K)‖ := S.le_opNorm _
    _ = ‖S‖ * ‖w‖ := rfl

/-- **Uniform gap below a top eigenvector of a positivity-improving operator.**
Let `T` be compact, self-adjoint and positivity-improving on real `L²(X, μ)`, and
`v₀ ≠ 0` with `T v₀ = ‖T‖ • v₀`. Then some `δ` with `0 ≤ δ < ‖T‖` satisfies
`‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`. Since `T` is self-adjoint and `v₀ᗮ` is
invariant, the spectrum of `T` other than the simple eigenvalue `‖T‖` lies in
`[-δ, δ]`.

The strict bound on each eigenvalue is
`abs_eigenvalue_lt_norm_of_orthogonal`; `Jentzsch.exists_norm_apply_le_of_orthogonal`
makes it uniform. `T ≠ 0` is not assumed: `T = 0` would make `v₀` an
eigenvector for `-‖T‖ = 0`, which `eq_zero_of_apply_eq_neg_norm_smul` forbids.
Nothing here estimates `‖T‖ - δ`. -/
theorem IsPositivityImproving.exists_norm_apply_le_of_orthogonal
    {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (hT : IsPositivityImproving μ T)
    (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : Lp ℝ 2 μ, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g))
    {v₀ : Lp ℝ 2 μ} (hv₀ : T v₀ = ‖T‖ • v₀) (hv₀0 : v₀ ≠ 0) :
    ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖T‖ ∧
      ∀ w : Lp ℝ 2 μ, @inner ℝ _ _ v₀ w = 0 → ‖T w‖ ≤ δ * ‖w‖ := by
  have hnonzero : T ≠ 0 := by
    intro h0
    apply hv₀0
    apply hT.eq_zero_of_apply_eq_neg_norm_smul
    rw [h0, norm_zero, neg_zero, zero_smul]
    rfl
  exact Jentzsch.exists_norm_apply_le_of_orthogonal T hcompact hsa hnonzero hv₀
    fun v hv0 horth ev hev => hT.abs_eigenvalue_lt_norm_of_orthogonal hv₀ hv₀0 hv0 horth hev

/-- **Jentzsch's theorem on `L²(X, μ)` with a uniform gap.**

Let `T` be a compact, self-adjoint, nonzero, positivity-improving operator on
real `L²(X, μ)`. Then there is a unit vector `v₀` with

* `T v₀ = ‖T‖ • v₀`;
* `v₀ > 0` μ-a.e.;
* every eigenvector for `‖T‖` is a real multiple of `v₀`;
* some `δ` with `0 ≤ δ < ‖T‖` bounds `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`.

The last item is the uniform gap: on a finite lattice with `T` the transfer
operator, a gap `-log(δ / ‖T‖) > 0` would follow. This theorem does not show
that any transfer operator is compact, self-adjoint or positivity-improving, and
does not estimate `‖T‖ - δ`. -/
theorem jentzsch_uniformGap_of_positivityImproving
    (T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) (hcompact : IsCompactOperator T)
    (hsa : ∀ f g : Lp ℝ 2 μ, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g))
    (hnonzero : T ≠ 0) (hPI : IsPositivityImproving μ T) :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ T v₀ = ‖T‖ • v₀ ∧ (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      (∀ w : Lp ℝ 2 μ, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖T‖ ∧
        ∀ w : Lp ℝ 2 μ, @inner ℝ _ _ v₀ w = 0 → ‖T w‖ ≤ δ * ‖w‖ := by
  obtain ⟨v₀, hv₀1, hv₀T, hv₀pos, hsimple, -⟩ :=
    jentzsch_of_positivityImproving T hcompact hsa hnonzero hPI
  have hv₀0 : v₀ ≠ 0 := by
    intro h; rw [h, norm_zero] at hv₀1; exact zero_ne_one hv₀1
  exact ⟨v₀, hv₀1, hv₀T, hv₀pos, hsimple,
    hPI.exists_norm_apply_le_of_orthogonal hcompact hsa hv₀T hv₀0⟩

#check @IsPositivityImproving.topEigenspace_simple
#check @perronFrobenius_gap_of_positivityImproving
#check @IsPositivityImproving.eq_zero_of_apply_eq_neg_norm_smul
#check @jentzsch_of_positivityImproving
#check @IsPositivityImproving.exists_norm_apply_le_of_orthogonal
#check @jentzsch_uniformGap_of_positivityImproving

end PhysProof.Analysis

/-! ### Controls

A positive control (the two-point kernel `[[2,1],[1,2]]`, and the rank-one
averaging operator on any finite measure space) and mutants (the identity, which
is positivity-preserving but not positivity-improving; and dropping `v₀ ≠ 0`). -/

namespace PhysProof.Analysis.JentzschControls

section General

variable {X : Type*} [MeasurableSpace X] (μ : Measure X) [IsFiniteMeasure μ]

/-- The constant function `1` in `L²(X, μ)` for a finite measure. -/
def oneL2 : Lp ℝ 2 μ := Lp.const 2 μ (1 : ℝ)

theorem coeFn_oneL2 : ∀ᵐ x ∂μ, oneL2 μ x = 1 := by
  filter_upwards [Lp.coeFn_const 2 μ (1 : ℝ)] with x hx
  rw [oneL2, hx]; rfl

theorem inner_oneL2 (f : Lp ℝ 2 μ) : @inner ℝ _ _ (oneL2 μ) f = ∫ x, f x ∂μ := by
  rw [L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [coeFn_oneL2 μ] with x hx
  simp [hx]

/-- The rank-one averaging operator `f ↦ ⟪1, f⟫ • 1 = (∫ f dμ) • 1`. -/
def avgOp : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ := (innerSL ℝ (oneL2 μ)).smulRight (oneL2 μ)

theorem avgOp_apply (f : Lp ℝ 2 μ) : avgOp μ f = @inner ℝ _ _ (oneL2 μ) f • oneL2 μ := by
  simp [avgOp]

theorem norm_avgOp : ‖avgOp μ‖ = ‖oneL2 μ‖ * ‖oneL2 μ‖ := by
  rw [avgOp, ContinuousLinearMap.norm_smulRight_apply, innerSL_apply_norm]

theorem isCompactOperator_avgOp : IsCompactOperator (avgOp μ) := by
  have h1 : IsCompactOperator (innerSL ℝ (oneL2 μ)) :=
    isCompactOperator_of_locallyCompactSpace_dom _
  have : avgOp μ =
      (ContinuousLinearMap.toSpanSingleton ℝ (oneL2 μ)).comp (innerSL ℝ (oneL2 μ)) := by
    ext f; simp [avgOp]
  rw [this, ContinuousLinearMap.coe_comp]
  exact h1.clm_comp _

theorem avgOp_selfAdjoint (f g : Lp ℝ 2 μ) :
    @inner ℝ _ _ (avgOp μ f) g = @inner ℝ _ _ f (avgOp μ g) := by
  rw [avgOp_apply, avgOp_apply, real_inner_smul_left, real_inner_smul_right,
    real_inner_comm f (oneL2 μ), mul_comm]

theorem avgOp_inner_self_nonneg (f : Lp ℝ 2 μ) : 0 ≤ @inner ℝ _ _ (avgOp μ f) f := by
  rw [avgOp_apply, real_inner_smul_left, real_inner_comm f (oneL2 μ)]
  exact mul_self_nonneg _

/-- `⟪1, f⟫ > 0` for nonnegative nonzero `f`. -/
theorem inner_oneL2_pos {f : Lp ℝ 2 μ} (hf : ∀ᵐ x ∂μ, 0 ≤ f x) (hf0 : f ≠ 0) :
    0 < @inner ℝ _ _ (oneL2 μ) f :=
  Jentzsch.inner_pos_of_ae_pos ((coeFn_oneL2 μ).mono fun x hx => by rw [hx]; exact one_pos)
    hf hf0

theorem avgOp_isPositivityImproving : IsPositivityImproving μ (avgOp μ) := by
  intro f hf hf0
  have hc := inner_oneL2_pos μ hf hf0
  rw [avgOp_apply]
  filter_upwards [Lp.coeFn_smul (@inner ℝ _ _ (oneL2 μ) f) (oneL2 μ), coeFn_oneL2 μ]
    with x hs h1
  rw [hs, Pi.smul_apply, h1, smul_eq_mul, mul_one]
  exact hc

/-- `id + avgOp`: on `Fin 2` with counting measure its kernel is `[[2,1],[1,2]]`. -/
def idAddAvg : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ := ContinuousLinearMap.id ℝ _ + avgOp μ

theorem idAddAvg_apply_eq_add (f : Lp ℝ 2 μ) : idAddAvg μ f = f + avgOp μ f := rfl

theorem idAddAvg_apply (f : Lp ℝ 2 μ) :
    idAddAvg μ f = f + @inner ℝ _ _ (oneL2 μ) f • oneL2 μ := by
  simp [idAddAvg, avgOp_apply]

theorem idAddAvg_isPositivityImproving : IsPositivityImproving μ (idAddAvg μ) := by
  intro f hf hf0
  have hc := inner_oneL2_pos μ hf hf0
  rw [idAddAvg_apply]
  filter_upwards [Lp.coeFn_add f (@inner ℝ _ _ (oneL2 μ) f • oneL2 μ),
    Lp.coeFn_smul (@inner ℝ _ _ (oneL2 μ) f) (oneL2 μ), coeFn_oneL2 μ, hf]
    with x ha hs h1 hfx
  rw [ha, Pi.add_apply, hs, Pi.smul_apply, h1, smul_eq_mul, mul_one]
  have : (0 : ℝ) ≤ f x := hfx
  linarith

theorem idAddAvg_oneL2 :
    idAddAvg μ (oneL2 μ) = (1 + ‖oneL2 μ‖ ^ 2) • oneL2 μ := by
  rw [idAddAvg_apply, real_inner_self_eq_norm_sq, add_smul, one_smul]

theorem norm_idAddAvg (h1 : oneL2 μ ≠ 0) : ‖idAddAvg μ‖ = 1 + ‖oneL2 μ‖ ^ 2 := by
  apply le_antisymm
  · calc ‖idAddAvg μ‖ ≤ ‖ContinuousLinearMap.id ℝ (Lp ℝ 2 μ)‖ + ‖avgOp μ‖ := norm_add_le _ _
      _ ≤ 1 + ‖oneL2 μ‖ ^ 2 := by
        rw [norm_avgOp, ← sq]; gcongr; exact ContinuousLinearMap.norm_id_le
  · have hpos : 0 < ‖oneL2 μ‖ := norm_pos_iff.2 h1
    have hle := (idAddAvg μ).le_opNorm (oneL2 μ)
    rw [idAddAvg_oneL2, norm_smul, Real.norm_of_nonneg (by positivity)] at hle
    exact le_of_mul_le_mul_right hle hpos

/-- On any finite measure space with `μ ≠ 0` (equivalently `1 ≠ 0` in `L²`), the
rank-one averaging operator satisfies every hypothesis of
`perronFrobenius_gap_of_positivityImproving`, so those hypotheses are jointly
satisfiable. -/
theorem avgOp_satisfies_hypotheses (h1 : oneL2 μ ≠ 0) :
    IsCompactOperator (avgOp μ) ∧
      (∀ f g : Lp ℝ 2 μ, @inner ℝ _ _ (avgOp μ f) g = @inner ℝ _ _ f (avgOp μ g)) ∧
      avgOp μ ≠ 0 ∧ (∀ x : Lp ℝ 2 μ, 0 ≤ @inner ℝ _ _ (avgOp μ x) x) ∧
      IsPositivityImproving μ (avgOp μ) := by
  refine ⟨isCompactOperator_avgOp μ, avgOp_selfAdjoint μ, ?_, avgOp_inner_self_nonneg μ,
    avgOp_isPositivityImproving μ⟩
  intro h0
  have := norm_avgOp μ
  rw [h0, norm_zero] at this
  exact h1 (norm_eq_zero.1 (mul_self_eq_zero.1 this.symm))

end General

/-! ### The two-point space `Fin 2` with counting measure -/

section TwoPoint

local notation "ℓ²₂" => Lp ℝ 2 (Measure.count : Measure (Fin 2))

/-- On the counting measure an a.e. statement holds at every point. -/
theorem ae_apply {p : Fin 2 → Prop} (h : ∀ᵐ x ∂(Measure.count : Measure (Fin 2)), p x)
    (i : Fin 2) : p i :=
  Measure.ae_count_iff.1 h i

theorem two_add_apply (f g : ℓ²₂) (i : Fin 2) : (f + g) i = f i + g i :=
  ae_apply (Lp.coeFn_add f g) i

theorem two_smul_apply (c : ℝ) (f : ℓ²₂) (i : Fin 2) : (c • f) i = c * f i :=
  ae_apply (Lp.coeFn_smul c f) i

theorem two_zero_apply (i : Fin 2) : (0 : ℓ²₂) i = 0 :=
  ae_apply (Lp.coeFn_zero ℝ 2 _) i

theorem two_ext {f g : ℓ²₂} (h : ∀ i, f i = g i) : f = g :=
  Lp.ext (Measure.ae_count_iff.2 h)

theorem oneL2_two_apply (i : Fin 2) : oneL2 (Measure.count : Measure (Fin 2)) i = 1 :=
  ae_apply (coeFn_oneL2 _) i

theorem inner_oneL2_two (f : ℓ²₂) :
    @inner ℝ _ _ (oneL2 (Measure.count : Measure (Fin 2))) f = f 0 + f 1 := by
  rw [inner_oneL2, integral_count, Fin.sum_univ_two]

theorem norm_oneL2_two_sq : ‖oneL2 (Measure.count : Measure (Fin 2))‖ ^ 2 = 2 := by
  rw [← real_inner_self_eq_norm_sq, inner_oneL2_two, oneL2_two_apply, oneL2_two_apply]
  norm_num

theorem oneL2_two_ne_zero : oneL2 (Measure.count : Measure (Fin 2)) ≠ 0 := by
  intro h
  have := norm_oneL2_two_sq
  rw [h, norm_zero] at this
  norm_num at this

/-- The indicator of the point `i`. -/
def e (i : Fin 2) : ℓ²₂ :=
  indicatorConstLp 2 (measurableSet_singleton i) (measure_ne_top _ _) (1 : ℝ)

theorem e_apply (i j : Fin 2) : e i j = if j = i then 1 else 0 := by
  rw [e, ae_apply (indicatorConstLp_coeFn (p := 2) (μ := (Measure.count : Measure (Fin 2)))
    (hs := measurableSet_singleton i) (hμs := measure_ne_top _ _) (c := (1 : ℝ))) j]
  simp [Set.indicator_apply]

theorem e_ne_zero (i : Fin 2) : e i ≠ 0 := by
  intro h
  have h1 := e_apply i i
  rw [h, two_zero_apply] at h1
  simp at h1

theorem eq_e_combination (f : ℓ²₂) : f = f 0 • e 0 + f 1 • e 1 := by
  apply two_ext
  intro i
  rw [two_add_apply, two_smul_apply, two_smul_apply, e_apply, e_apply]
  fin_cases i <;> simp

/-- `L²(Fin 2, count)` is finite-dimensional (spanned by the two point indicators). -/
theorem finiteDimensional_two : FiniteDimensional ℝ ℓ²₂ := by
  classical
  refine ⟨⟨{e 0, e 1}, eq_top_iff.2 fun f _ => ?_⟩⟩
  rw [eq_e_combination f]
  refine Submodule.add_mem _ (Submodule.smul_mem _ _ (Submodule.subset_span ?_))
    (Submodule.smul_mem _ _ (Submodule.subset_span ?_)) <;> simp

/-- Every bounded operator on `L²(Fin 2, count)` is compact. -/
theorem isCompactOperator_two (T : ℓ²₂ →L[ℝ] ℓ²₂) : IsCompactOperator T := by
  have := finiteDimensional_two
  exact isCompactOperator_of_locallyCompactSpace_dom T

/-- The kernel of `idAddAvg` on `Fin 2` with counting measure is `[[2,1],[1,2]]`. -/
theorem idAddAvg_two_kernel (f : ℓ²₂) :
    idAddAvg (Measure.count : Measure (Fin 2)) f 0 = 2 * f 0 + f 1 ∧
      idAddAvg (Measure.count : Measure (Fin 2)) f 1 = f 0 + 2 * f 1 := by
  rw [idAddAvg_apply, two_add_apply, two_add_apply, two_smul_apply, two_smul_apply,
    oneL2_two_apply, oneL2_two_apply, inner_oneL2_two]
  constructor <;> ring

theorem norm_idAddAvg_two : ‖idAddAvg (Measure.count : Measure (Fin 2))‖ = 3 := by
  rw [norm_idAddAvg _ oneL2_two_ne_zero, norm_oneL2_two_sq]; norm_num

/-- **Positive control.** The kernel `[[2,1],[1,2]]` on two points is
positivity-improving; its norm is `3`, the constant function is an eigenvector for
`3`, and by `IsPositivityImproving.topEigenspace_simple` every eigenvector for `3`
is a multiple of the constant function. -/
theorem twoPoint_topEigenspace :
    ‖idAddAvg (Measure.count : Measure (Fin 2))‖ = 3 ∧
      idAddAvg (Measure.count : Measure (Fin 2)) (oneL2 _) = (3 : ℝ) • oneL2 _ ∧
      ∀ w : ℓ²₂, idAddAvg (Measure.count : Measure (Fin 2)) w = (3 : ℝ) • w →
        ∃ c : ℝ, w = c • oneL2 (Measure.count : Measure (Fin 2)) := by
  have hone : idAddAvg (Measure.count : Measure (Fin 2)) (oneL2 _) = (3 : ℝ) • oneL2 _ := by
    rw [idAddAvg_oneL2, norm_oneL2_two_sq]; norm_num
  refine ⟨norm_idAddAvg_two, hone, ?_⟩
  intro w hw
  rw [← norm_idAddAvg_two] at hw hone
  exact (idAddAvg_isPositivityImproving _).topEigenspace_simple hone oneL2_two_ne_zero w hw

/-- **Positive control for the composed theorem.** `idAddAvg` on two points meets
every hypothesis of `perronFrobenius_gap_of_positivityImproving`. -/
theorem twoPoint_satisfies_hypotheses :
    IsCompactOperator (idAddAvg (Measure.count : Measure (Fin 2))) ∧
      (∀ f g : ℓ²₂, @inner ℝ _ _ (idAddAvg _ f) g = @inner ℝ _ _ f (idAddAvg _ g)) ∧
      idAddAvg (Measure.count : Measure (Fin 2)) ≠ 0 ∧
      (∀ x : ℓ²₂, 0 ≤ @inner ℝ _ _ (idAddAvg _ x) x) ∧
      IsPositivityImproving Measure.count (idAddAvg (Measure.count : Measure (Fin 2))) := by
  refine ⟨isCompactOperator_two _, ?_, ?_, ?_, idAddAvg_isPositivityImproving _⟩
  · intro f g
    rw [idAddAvg_apply_eq_add, idAddAvg_apply_eq_add, inner_add_left, inner_add_right,
      avgOp_selfAdjoint]
  · intro h
    have := norm_idAddAvg_two
    rw [h, norm_zero] at this
    norm_num at this
  · intro x
    rw [idAddAvg_apply_eq_add, inner_add_left]
    exact add_nonneg real_inner_self_nonneg (avgOp_inner_self_nonneg _ x)

/-! ### Mutant: the identity is positivity-preserving with a degenerate top eigenvalue -/

theorem id_isPositivityPreserving :
    IsPositivityPreserving Measure.count (ContinuousLinearMap.id ℝ ℓ²₂) :=
  fun _ hf => hf

theorem id_not_isPositivityImproving :
    ¬ IsPositivityImproving Measure.count (ContinuousLinearMap.id ℝ ℓ²₂) := by
  intro h
  have hnn : ∀ᵐ x ∂(Measure.count : Measure (Fin 2)), (e 0 : Fin 2 → ℝ) x ≥ 0 :=
    Measure.ae_count_iff.2 fun j => by rw [e_apply]; split_ifs <;> norm_num
  have h1 := ae_apply (h (e 0) hnn (e_ne_zero 0)) 1
  rw [ContinuousLinearMap.id_apply, e_apply] at h1
  simp at h1

theorem norm_id_two : ‖ContinuousLinearMap.id ℝ ℓ²₂‖ = 1 := by
  apply le_antisymm ContinuousLinearMap.norm_id_le
  have hpos : 0 < ‖e 0‖ := norm_pos_iff.2 (e_ne_zero 0)
  have hle := (ContinuousLinearMap.id ℝ ℓ²₂).le_opNorm (e 0)
  rw [ContinuousLinearMap.id_apply] at hle
  nlinarith

/-- No single vector `v₀` has both point indicators among its multiples. -/
theorem e_not_both_multiples (v₀ : ℓ²₂) :
    ¬ ((∃ c : ℝ, e 0 = c • v₀) ∧ ∃ c : ℝ, e 1 = c • v₀) := by
  rintro ⟨⟨c₀, h₀⟩, ⟨c₁, h₁⟩⟩
  have a0 := congrArg (fun f : ℓ²₂ => f 0) h₀
  have a1 := congrArg (fun f : ℓ²₂ => f 1) h₀
  have b1 := congrArg (fun f : ℓ²₂ => f 1) h₁
  simp only [two_smul_apply, e_apply] at a0 a1 b1
  norm_num at a0 a1 b1
  rcases a1 with h | h
  · rw [h] at a0; norm_num at a0
  · rw [h, mul_zero] at b1; norm_num at b1

/-- **Mutant (simplicity level).** Weakening `IsPositivityImproving` to
`IsPositivityPreserving` makes `topEigenspace_simple` false: the identity on
`L²(Fin 2, count)` is a counterexample. -/
theorem simplicity_fails_for_positivityPreserving :
    ¬ ∀ (T : ℓ²₂ →L[ℝ] ℓ²₂), IsPositivityPreserving Measure.count T →
      ∀ v₀ : ℓ²₂, T v₀ = ‖T‖ • v₀ → v₀ ≠ 0 →
        ∀ w : ℓ²₂, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀ := by
  intro h
  have hid : ∀ f : ℓ²₂, ContinuousLinearMap.id ℝ ℓ²₂ f = ‖ContinuousLinearMap.id ℝ ℓ²₂‖ • f := by
    intro f; rw [norm_id_two, one_smul, ContinuousLinearMap.id_apply]
  have h' := h _ id_isPositivityPreserving (e 0) (hid _) (e_ne_zero 0)
  exact e_not_both_multiples (e 0) ⟨⟨1, by rw [one_smul]⟩, h' (e 1) (hid _)⟩

/-- **Mutant (composed level).** Even with compactness, self-adjointness,
quadratic-form positivity and `T ≠ 0`, positivity-preserving does not give a
simple top eigenvalue: the identity on `L²(Fin 2, count)` is a counterexample. -/
theorem jentzsch_fails_for_positivityPreserving :
    ¬ ∀ (T : ℓ²₂ →L[ℝ] ℓ²₂), IsCompactOperator T →
      (∀ f g : ℓ²₂, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g)) → T ≠ 0 →
      (∀ x : ℓ²₂, 0 ≤ @inner ℝ _ _ (T x) x) → IsPositivityPreserving Measure.count T →
        ∃ v₀ : ℓ²₂, T v₀ = ‖T‖ • v₀ ∧ ∀ w : ℓ²₂, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀ := by
  intro h
  have hid : ∀ f : ℓ²₂, ContinuousLinearMap.id ℝ ℓ²₂ f = ‖ContinuousLinearMap.id ℝ ℓ²₂‖ • f := by
    intro f; rw [norm_id_two, one_smul, ContinuousLinearMap.id_apply]
  have hne : ContinuousLinearMap.id ℝ ℓ²₂ ≠ 0 := by
    intro h0; have := norm_id_two; rw [h0, norm_zero] at this; norm_num at this
  obtain ⟨v₀, -, hsimple⟩ := h _ (isCompactOperator_two _) (fun f g => rfl) hne
    (fun x => real_inner_self_nonneg) id_isPositivityPreserving
  exact e_not_both_multiples v₀ ⟨hsimple (e 0) (hid _), hsimple (e 1) (hid _)⟩

/-- **Mutant (drop `v₀ ≠ 0`).** Without `v₀ ≠ 0`, `topEigenspace_simple` would
say every top eigenvector is `0`; the two-point kernel `[[2,1],[1,2]]` refutes
this with `v₀ = 0` and `w = 1`. -/
theorem simplicity_fails_without_ne_zero :
    ¬ ∀ (T : ℓ²₂ →L[ℝ] ℓ²₂), IsPositivityImproving Measure.count T →
      ∀ v₀ : ℓ²₂, T v₀ = ‖T‖ • v₀ →
        ∀ w : ℓ²₂, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀ := by
  intro h
  obtain ⟨-, hone, -⟩ := twoPoint_topEigenspace
  rw [← norm_idAddAvg_two] at hone
  obtain ⟨c, hc⟩ := h _ (idAddAvg_isPositivityImproving _) 0 (by rw [map_zero, smul_zero])
    (oneL2 _) hone
  rw [smul_zero] at hc
  exact oneL2_two_ne_zero hc

end TwoPoint

section TwoPointSigned

local notation "ℓ²₂" => Lp ℝ 2 (Measure.count : Measure (Fin 2))

/-- The inner product of `L²(Fin 2, count)` is the finite sum. -/
theorem inner_two (f g : ℓ²₂) : @inner ℝ _ _ f g = f 0 * g 0 + f 1 * g 1 := by
  rw [Jentzsch.inner_eq_integral_mul, integral_count, Fin.sum_univ_two]

theorem norm_sq_two (f : ℓ²₂) : ‖f‖ ^ 2 = f 0 ^ 2 + f 1 ^ 2 := by
  rw [← real_inner_self_eq_norm_sq, inner_two]; ring

theorem inner_e (i : Fin 2) (f : ℓ²₂) : @inner ℝ _ _ (e i) f = f i := by
  rw [inner_two, e_apply, e_apply]
  fin_cases i <;> simp

/-! ### The signed kernel `[[1,2],[2,1]]` and the swap `[[0,1],[1,0]]`

The signed kernel is positivity-improving but not positive as a quadratic form
(eigenvalue `-1`). It is covered by `jentzsch_of_positivityImproving` but not by
`perronFrobenius_gap_of_positivityImproving`. The swap is positivity-preserving
with eigenvalue `-‖swap‖ = -1`, so the exclusion of `-‖T‖` needs positivity
improvement. -/

/-- The operator with kernel `[[1,2],[2,1]]` on two points. -/
def signedOp : ℓ²₂ →L[ℝ] ℓ²₂ := (2 : ℝ) • avgOp Measure.count - ContinuousLinearMap.id ℝ ℓ²₂

theorem signedOp_apply (f : ℓ²₂) :
    signedOp f = (2 : ℝ) • avgOp Measure.count f - f := rfl

/-- The kernel of `signedOp` is `[[1,2],[2,1]]`. -/
theorem signedOp_kernel (f : ℓ²₂) : signedOp f 0 = f 0 + 2 * f 1 ∧ signedOp f 1 = 2 * f 0 + f 1 := by
  have h : ∀ i, signedOp f i = 2 * (f 0 + f 1) - f i := by
    intro i
    rw [signedOp_apply, ae_apply (Lp.coeFn_sub _ _) i, Pi.sub_apply, two_smul_apply,
      avgOp_apply, two_smul_apply, oneL2_two_apply, inner_oneL2_two, mul_one]
  rw [h 0, h 1]; constructor <;> ring

theorem signedOp_isPositivityImproving : IsPositivityImproving Measure.count signedOp := by
  intro f hf hf0
  have hc := inner_oneL2_pos Measure.count hf hf0
  rw [inner_oneL2_two] at hc
  have hf' := Measure.ae_count_iff.1 hf
  refine Measure.ae_count_iff.2 fun i => ?_
  obtain ⟨h0, h1⟩ := signedOp_kernel f
  have a0 : (0 : ℝ) ≤ f 0 := hf' 0
  have a1 : (0 : ℝ) ≤ f 1 := hf' 1
  fin_cases i
  · show 0 < signedOp f 0; rw [h0]; linarith
  · show 0 < signedOp f 1; rw [h1]; linarith

theorem signedOp_selfAdjoint (f g : ℓ²₂) :
    @inner ℝ _ _ (signedOp f) g = @inner ℝ _ _ f (signedOp g) := by
  rw [inner_two, inner_two, (signedOp_kernel f).1, (signedOp_kernel f).2,
    (signedOp_kernel g).1, (signedOp_kernel g).2]
  ring

theorem signedOp_oneL2 : signedOp (oneL2 Measure.count) = (3 : ℝ) • oneL2 Measure.count := by
  apply two_ext; intro i
  rw [two_smul_apply, oneL2_two_apply]
  fin_cases i
  · show signedOp _ 0 = _; rw [(signedOp_kernel _).1, oneL2_two_apply, oneL2_two_apply]; norm_num
  · show signedOp _ 1 = _; rw [(signedOp_kernel _).2, oneL2_two_apply, oneL2_two_apply]; norm_num

/-- `e 0 - e 1` is an eigenvector of the signed kernel for `-1`. -/
theorem signedOp_antisymmetric :
    signedOp (e 0 - e 1) = (-1 : ℝ) • (e 0 - e 1) := by
  apply two_ext; intro i
  have hs : ∀ j, (e 0 - e 1 : ℓ²₂) j = e 0 j - e 1 j := fun j => ae_apply (Lp.coeFn_sub _ _) j
  rw [two_smul_apply, hs]
  fin_cases i
  · show signedOp _ 0 = _
    rw [(signedOp_kernel _).1, hs, hs]; simp only [e_apply]; norm_num
  · show signedOp _ 1 = _
    rw [(signedOp_kernel _).2, hs, hs]; simp only [e_apply]; norm_num

theorem norm_signedOp : ‖signedOp‖ = 3 := by
  apply le_antisymm
  · refine signedOp.opNorm_le_bound (by norm_num) fun f => ?_
    have h1 : ‖signedOp f‖ ^ 2 ≤ (3 * ‖f‖) ^ 2 := by
      rw [mul_pow, norm_sq_two, norm_sq_two, (signedOp_kernel f).1, (signedOp_kernel f).2]
      nlinarith [sq_nonneg (f 0 - f 1)]
    exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).1 h1
  · have hpos : 0 < ‖oneL2 (Measure.count : Measure (Fin 2))‖ := norm_pos_iff.2 oneL2_two_ne_zero
    have hle := signedOp.le_opNorm (oneL2 Measure.count)
    rw [signedOp_oneL2, norm_smul, Real.norm_of_nonneg (by norm_num)] at hle
    exact le_of_mul_le_mul_right hle hpos

/-- The signed kernel is not positive as a quadratic form, so
`perronFrobenius_gap_of_positivityImproving` does not apply to it. -/
theorem signedOp_not_hpos : ¬ ∀ x : ℓ²₂, 0 ≤ @inner ℝ _ _ (signedOp x) x := by
  intro h
  have := h (e 0 - e 1)
  rw [signedOp_antisymmetric, real_inner_smul_left, real_inner_self_eq_norm_sq] at this
  have hne : e 0 - e 1 ≠ 0 := by
    intro h0
    have h00 : (e 0 - e 1 : ℓ²₂) 0 = (0 : ℓ²₂) 0 := by rw [h0]
    rw [ae_apply (Lp.coeFn_sub _ _) 0, two_zero_apply, Pi.sub_apply, e_apply, e_apply] at h00
    norm_num at h00
  have : 0 < ‖e 0 - e 1‖ ^ 2 := by positivity
  linarith

/-- **Positive control for `jentzsch_of_positivityImproving`.** The signed kernel
`[[1,2],[2,1]]` on two points is compact, self-adjoint, nonzero and
positivity-improving, has norm `3`, the constant function as its top eigenvector,
and the eigenvalue `-1` (eigenvector `e 0 - e 1`, orthogonal to the constant),
whose modulus is strictly below `3`. -/
theorem twoPointSigned_control :
    IsCompactOperator signedOp ∧
      (∀ f g : ℓ²₂, @inner ℝ _ _ (signedOp f) g = @inner ℝ _ _ f (signedOp g)) ∧
      signedOp ≠ 0 ∧ IsPositivityImproving Measure.count signedOp ∧
      ‖signedOp‖ = 3 ∧ signedOp (oneL2 Measure.count) = (3 : ℝ) • oneL2 Measure.count ∧
      signedOp (e 0 - e 1) = (-1 : ℝ) • (e 0 - e 1) ∧
      @inner ℝ _ _ (oneL2 (Measure.count : Measure (Fin 2))) (e 0 - e 1) = 0 ∧
      |(-1 : ℝ)| < ‖signedOp‖ := by
  refine ⟨isCompactOperator_two _, signedOp_selfAdjoint, ?_, signedOp_isPositivityImproving,
    norm_signedOp, signedOp_oneL2, signedOp_antisymmetric, ?_, ?_⟩
  · intro h; have := norm_signedOp; rw [h, norm_zero] at this; norm_num at this
  · rw [inner_sub_right, inner_oneL2_two, inner_oneL2_two, e_apply, e_apply, e_apply, e_apply]
    norm_num
  · rw [norm_signedOp]; norm_num


/-- The swap of the two points: positivity-preserving, not positivity-improving. -/
def swapOp : ℓ²₂ →L[ℝ] ℓ²₂ :=
  (innerSL ℝ (e 1)).smulRight (e 0) + (innerSL ℝ (e 0)).smulRight (e 1)

theorem swapOp_apply (f : ℓ²₂) (i : Fin 2) : swapOp f i = f (1 - i) := by
  have h : swapOp f = f 1 • e 0 + f 0 • e 1 := by
    simp [swapOp, inner_e]
  rw [h, two_add_apply, two_smul_apply, two_smul_apply, e_apply, e_apply]
  fin_cases i <;> simp

theorem swapOp_isPositivityPreserving : IsPositivityPreserving Measure.count swapOp := by
  intro f hf
  refine Measure.ae_count_iff.2 fun i => ?_
  rw [swapOp_apply]; exact Measure.ae_count_iff.1 hf _

theorem norm_swapOp : ‖swapOp‖ = 1 := by
  apply le_antisymm
  · refine swapOp.opNorm_le_bound (by norm_num) fun f => ?_
    have h1 : ‖swapOp f‖ ^ 2 ≤ (1 * ‖f‖) ^ 2 := by
      rw [one_mul, norm_sq_two, norm_sq_two, swapOp_apply, swapOp_apply]
      norm_num; linarith
    exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).1 h1
  · have hpos : 0 < ‖e 0‖ := norm_pos_iff.2 (e_ne_zero 0)
    have h1 : ‖swapOp (e 0)‖ = ‖e 0‖ := by
      have a : ‖swapOp (e 0)‖ ^ 2 = ‖e 0‖ ^ 2 := by
        rw [norm_sq_two, norm_sq_two, swapOp_apply, swapOp_apply]; norm_num; ring
      exact (pow_left_inj₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).1 a
    have hle := swapOp.le_opNorm (e 0)
    rw [h1] at hle
    nlinarith

/-- **Mutant (`-‖T‖` exclusion needs positivity improvement).** For the swap,
which is positivity-preserving, `e 0 - e 1 ≠ 0` satisfies
`swap (e 0 - e 1) = -‖swap‖ • (e 0 - e 1)`; so
`eq_zero_of_apply_eq_neg_norm_smul` is false with "improving" weakened to
"preserving". -/
theorem negEigenvalue_fails_for_positivityPreserving :
    ¬ ∀ (T : ℓ²₂ →L[ℝ] ℓ²₂), IsPositivityPreserving Measure.count T →
      ∀ w : ℓ²₂, T w = -‖T‖ • w → w = 0 := by
  intro h
  have hw : swapOp (e 0 - e 1) = -‖swapOp‖ • (e 0 - e 1) := by
    rw [norm_swapOp]
    apply two_ext; intro i
    have hs : ∀ j, (e 0 - e 1 : ℓ²₂) j = e 0 j - e 1 j := fun j => ae_apply (Lp.coeFn_sub _ _) j
    rw [swapOp_apply, two_smul_apply, hs, hs]
    fin_cases i <;> simp [e_apply]
  have h0 := h swapOp swapOp_isPositivityPreserving _ hw
  have h00 : (e 0 - e 1 : ℓ²₂) 0 = (0 : ℓ²₂) 0 := by rw [h0]
  rw [ae_apply (Lp.coeFn_sub _ _) 0, two_zero_apply, Pi.sub_apply, e_apply, e_apply] at h00
  norm_num at h00

/-- `e 0 - e 1 ≠ 0` on two points. -/
theorem e_sub_ne_zero : (e 0 - e 1 : ℓ²₂) ≠ 0 := by
  intro h0
  have h00 : (e 0 - e 1 : ℓ²₂) 0 = (0 : ℓ²₂) 0 := by rw [h0]
  rw [ae_apply (Lp.coeFn_sub _ _) 0, two_zero_apply, Pi.sub_apply, e_apply, e_apply] at h00
  norm_num at h00

/-- **Positive control for the uniform gap.** For the signed kernel
`[[1,2],[2,1]]`, `IsPositivityImproving.exists_norm_apply_le_of_orthogonal` with
`v₀ = 1` gives `δ < 3`, and the eigenvalue `-1` on `e 0 - e 1 ⊥ 1` forces
`δ ≥ 1`. So the theorem's `δ` lies in `[1, 3)`, consistent with the spectrum
`{3, -1}`. -/
theorem twoPointSigned_uniformGap :
    ∃ δ : ℝ, 1 ≤ δ ∧ δ < 3 ∧
      ∀ w : ℓ²₂, @inner ℝ _ _ (oneL2 (Measure.count : Measure (Fin 2))) w = 0 →
        ‖signedOp w‖ ≤ δ * ‖w‖ := by
  obtain ⟨hc, hsa, -, hPI, hnorm, hone, hanti, horth, -⟩ := twoPointSigned_control
  have hv₀ : signedOp (oneL2 Measure.count) = ‖signedOp‖ • oneL2 Measure.count := by
    rw [hnorm, hone]
  obtain ⟨δ, -, hδ, hb⟩ :=
    hPI.exists_norm_apply_le_of_orthogonal hc hsa hv₀ oneL2_two_ne_zero
  rw [hnorm] at hδ
  refine ⟨δ, ?_, hδ, hb⟩
  have h := hb _ horth
  rw [hanti, norm_smul, norm_neg, norm_one, one_mul] at h
  have hpos : 0 < ‖(e 0 - e 1 : ℓ²₂)‖ := norm_pos_iff.2 e_sub_ne_zero
  nlinarith

/-- **Mutant (uniform gap needs positivity improvement).** With "improving"
weakened to "preserving", the uniform gap is false even for compact
self-adjoint `T` and even with the bound `0 ≤ δ` dropped: the identity on
`L²(Fin 2, count)` has top eigenvector `e 0`, and `e 1 ⊥ e 0` has
`‖id (e 1)‖ = ‖id‖ ‖e 1‖`. -/
theorem uniformGap_fails_for_positivityPreserving :
    ¬ ∀ (T : ℓ²₂ →L[ℝ] ℓ²₂), IsCompactOperator T →
      (∀ f g : ℓ²₂, @inner ℝ _ _ (T f) g = @inner ℝ _ _ f (T g)) →
      IsPositivityPreserving Measure.count T →
      ∀ v₀ : ℓ²₂, T v₀ = ‖T‖ • v₀ → v₀ ≠ 0 →
        ∃ δ : ℝ, δ < ‖T‖ ∧ ∀ w : ℓ²₂, @inner ℝ _ _ v₀ w = 0 → ‖T w‖ ≤ δ * ‖w‖ := by
  intro h
  have hid : ContinuousLinearMap.id ℝ ℓ²₂ (e 0) = ‖ContinuousLinearMap.id ℝ ℓ²₂‖ • e 0 := by
    rw [norm_id_two, one_smul, ContinuousLinearMap.id_apply]
  obtain ⟨δ, hδ, hb⟩ := h _ (isCompactOperator_two _) (fun f g => rfl)
    id_isPositivityPreserving (e 0) hid (e_ne_zero 0)
  rw [norm_id_two] at hδ
  have horth : @inner ℝ _ _ (e 0) (e 1 : ℓ²₂) = 0 := by
    rw [inner_e, e_apply]; norm_num
  have h1 := hb (e 1) horth
  rw [ContinuousLinearMap.id_apply] at h1
  have hpos : 0 < ‖(e 1 : ℓ²₂)‖ := norm_pos_iff.2 (e_ne_zero 1)
  nlinarith

end TwoPointSigned

end PhysProof.Analysis.JentzschControls

end

-- ============================================================
-- Sorry and kernel-purity guards
namespace PhysProof.Analysis
assert_no_sorry IsPositivityImproving.apply_nonneg
assert_no_sorry IsPositivityPreserving.abs_apply_le_apply_abs
assert_no_sorry IsPositivityPreserving.inner_apply_le_inner_apply_abs
assert_no_sorry Jentzsch.apply_eq_norm_smul_of_rayleigh_eq
assert_no_sorry IsPositivityPreserving.topEigenvector_abs
assert_no_sorry IsPositivityImproving.topEigenvector_ae_pos_or_neg
assert_no_sorry IsPositivityImproving.topEigenspace_simple
assert_no_sorry perronFrobenius_gap_of_positivityImproving
assert_pure_kernel IsPositivityImproving.apply_nonneg
assert_pure_kernel IsPositivityPreserving.abs_apply_le_apply_abs
assert_pure_kernel IsPositivityPreserving.inner_apply_le_inner_apply_abs
assert_pure_kernel Jentzsch.apply_eq_norm_smul_of_norm_mul_sq_le_inner
assert_pure_kernel Jentzsch.apply_eq_norm_smul_of_rayleigh_eq
assert_pure_kernel Jentzsch.inner_pos_of_ae_pos
assert_pure_kernel IsPositivityPreserving.topEigenvector_abs
assert_pure_kernel IsPositivityPreserving.topEigenvector_posPart
assert_pure_kernel IsPositivityPreserving.topEigenvector_negPart
assert_pure_kernel IsPositivityImproving.topEigenvector_ae_pos_of_nonneg
assert_pure_kernel IsPositivityImproving.topEigenvector_ae_pos_or_neg
assert_pure_kernel IsPositivityImproving.topEigenspace_simple
assert_pure_kernel perronFrobenius_gap_of_positivityImproving
assert_no_sorry jentzsch_of_positivityImproving
assert_pure_kernel IsPositivityPreserving.abs_inner_apply_le_inner_apply_abs
assert_pure_kernel IsPositivityImproving.eq_zero_of_apply_eq_neg_norm_smul
assert_pure_kernel Jentzsch.abs_eigenvalue_le_norm
assert_pure_kernel IsPositivityImproving.abs_eigenvalue_lt_norm_of_orthogonal
assert_pure_kernel Jentzsch.norm_comp_self_of_selfAdjoint
assert_pure_kernel IsPositivityImproving.exists_topEigenvector
assert_pure_kernel jentzsch_of_positivityImproving
assert_pure_kernel Jentzsch.exists_eigenvector_abs_eq_norm
assert_pure_kernel Jentzsch.exists_norm_apply_le_of_orthogonal
assert_pure_kernel IsPositivityImproving.exists_norm_apply_le_of_orthogonal
assert_no_sorry jentzsch_uniformGap_of_positivityImproving
assert_pure_kernel jentzsch_uniformGap_of_positivityImproving
end PhysProof.Analysis

namespace PhysProof.Analysis.JentzschControls
assert_pure_kernel avgOp_isPositivityImproving
assert_pure_kernel avgOp_satisfies_hypotheses
assert_pure_kernel idAddAvg_isPositivityImproving
assert_pure_kernel idAddAvg_two_kernel
assert_pure_kernel norm_idAddAvg_two
assert_pure_kernel twoPoint_topEigenspace
assert_pure_kernel twoPoint_satisfies_hypotheses
assert_pure_kernel id_not_isPositivityImproving
assert_pure_kernel simplicity_fails_for_positivityPreserving
assert_pure_kernel jentzsch_fails_for_positivityPreserving
assert_pure_kernel simplicity_fails_without_ne_zero
assert_pure_kernel signedOp_kernel
assert_pure_kernel signedOp_isPositivityImproving
assert_pure_kernel norm_signedOp
assert_pure_kernel signedOp_not_hpos
assert_pure_kernel twoPointSigned_control
assert_pure_kernel negEigenvalue_fails_for_positivityPreserving
assert_pure_kernel e_sub_ne_zero
assert_pure_kernel twoPointSigned_uniformGap
assert_pure_kernel uniformGap_fails_for_positivityPreserving
end PhysProof.Analysis.JentzschControls
-- ============================================================
