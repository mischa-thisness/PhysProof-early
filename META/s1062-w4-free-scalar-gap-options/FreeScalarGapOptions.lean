import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWightman
import PhysProof.Util.AssertPureKernel

/-!
# The s919 free-scalar gap options, each as a kernel-checked statement

Session 1062 META evidence (task `claude-w4-free-scalar-gap-options-2026-11-19`) for the open
decision `s919-free-scalar-gap-normalisation`. It changes no in-tree statement, retires nothing
and relabels nothing. The predicate throughout is `WightmanTheory.hasMassGap` (the Borel-grade
`HasMassGapB`, i.e. `BorelPVM.HasGap` of the stored spectral measure of `energyMomentumOp 0`),
not the Haag-Kastler `HKTheory.hasMassGap`.

The decision record (s919) asks which of four statement changes to make, given that in this
library's `2π`-normalised Fourier convention the free scalar `freeScalarField m hm` (`m > 0`) has
its energy threshold at `2πm` while `freeScalarField_massGap` concludes `hasMassGap m`. When the
record was written the threshold was paper-level. It has since been proved in-tree:
`WightmanTie.freeWightman_hasMassGap_iff` gives `hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ 2πm` for
`freeWightman m hm`, which is `freeScalarField m hm` by `rfl` (`WightmanTie.freeWightman_eq`).
This file states each option on `freeScalarField`'s own name, so the choice is between proved
statements.

## Proved here (all pure kernel, `[propext, Classical.choice, Quot.sound]`)

* (a) `isGreatest_hasMassGap`: for `m > 0`, `2πm` is the greatest `Δ` with
  `(freeScalarField m hm).hasMassGap Δ`. Its first half, `hasMassGap (2πm)`, is already in-tree
  (`WightmanTie.freeWightman_hasMassGap`; `FreeScalarCPTWightman.pvm_hasGap` on this name).
* (b) `proj_Ioo_eq_zero_iff`: for `m > 0` and EVERY real `Δ`, the energy projection
  `E((0, Δ))` vanishes iff `Δ ≤ 2πm`. Its contrapositive is the record's sharpness clause
  `E((0, Δ)) ≠ 0` for `Δ > 2πm`. It reuses `FreeScalarCPTWightman.window_proj_ne_zero`.
* (c) `isGreatest_hasMassGap_iff`: for `μ > 0` and any real `m`, the greatest gap of
  `freeScalarField μ hμ` is `m` iff `μ = m / (2π)`, so the parameter value whose gap reads `m`
  exists and is unique. `rescaled_hasMassGap_iff` is the instance: for `m > 0`,
  `(freeScalarField (m / (2π)) _).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ m`.
* (d) `massGap_hypotheses_hold`: for `m > 0` both spectral hypotheses of the conditional theorem
  `freeScalarField_massGap` hold on `freeScalarField m hm`, unpacked from the in-tree
  `freeScalarField_massGap_unconditional`. So leaving the statement as is keeps a true theorem
  whose premises are met.
* `timeOnly_rescaled_shell_exits_cone` (real arithmetic only, about no model): for every
  `m > 0` some `p > 0` has `√(p² + m²) < 2πp`.

## Controls (kernel-checked)

* `mass_parameter_not_sharp`: for `m > 0`, `m` is NOT the greatest gap of `freeScalarField m hm`.
  Option (d) is true but not sharp.
* Examples at the end: the strict variant `E((0, Δ)) = 0 ↔ Δ < 2πm` of (b) is false (it fails at
  `Δ = 2πm`), and the inverted rescaling `μ = 2πm` of (c) does not give gap `m`.

Mutants that must fail, with their observed errors, are in `controls/` and the receipt.

## Not proved here

* The literal option (c), a rescaled `massShellRestrictionFn`. No model with a rescaled shell is
  built. `rescaled_hasMassGap_iff` reparametrises the CURRENT definitions. That uniform rescaling
  of all four shell coordinates by `1/(2π)` is unitarily equivalent to the parameter `m / (2π)`
  (dilation `p ↦ p/(2π)` of `L²(dΩ)`) is paper-level here.
* That rescaling only the energy coordinate breaks the spectral condition is paper-level too:
  in-tree all four joint-spectrum coordinates carry the same factor
  (`ScalarJointSpectralConstruction.frequency m i = 2π · shell m p i`), so the time-only variant
  would put one-particle points at `(ω_p, 2πp)`. `timeOnly_rescaled_shell_exits_cone` checks only
  the arithmetic `ω_p < 2π|p|` at some `p`; no such model is defined or refuted.
* The complete spectrum `{0} ∪ [2πm, ∞)`. In particular `E([Δ, ∞)) ≠ 0` for `Δ > 2πm`
  (unboundedness above) is not proved; no option needs it.
* Anything about the fields. `hasMassGap` reads only the stored spectral measure; the in-tree
  `WightmanTie.free_net_realizes_zero_field` shows the same gap for the theory with every field
  zero. Which option to adopt is Mischa's decision; this file takes none.
-/

noncomputable section

namespace PhysProof.S1062FreeScalarGapOptions

open Set

/-- **(a) The sharp gap is `2πm`.** For `m > 0`, `(freeScalarField m hm).hasMassGap (2πm)` holds
and no larger `Δ` has `hasMassGap Δ`. Transported from `WightmanTie.freeWightman_hasMassGap_iff`
through `WightmanTie.freeWightman_eq` (`rfl`). -/
theorem isGreatest_hasMassGap (m : ℝ) (hm : 0 < m) :
    IsGreatest {Δ : ℝ | (freeScalarField m hm).hasMassGap Δ} (2 * Real.pi * m) := by
  rw [← WightmanTie.freeWightman_eq m hm]
  exact ⟨(WightmanTie.freeWightman_hasMassGap_iff m hm).mpr ⟨by positivity, le_rfl⟩,
    fun _ hΔ => ((WightmanTie.freeWightman_hasMassGap_iff m hm).mp hΔ).2⟩

/-- **(b) The sharpness clause, as an iff.** For `m > 0` and every real `Δ`, the energy
projection of `freeScalarField m hm` on `(0, Δ)` is zero iff `Δ ≤ 2πm` (for `Δ ≤ 0` both sides
hold trivially). The forward direction is the record's clause `E((0, Δ)) ≠ 0` for `Δ > 2πm`,
from `FreeScalarCPTWightman.window_proj_ne_zero` by monotonicity. -/
theorem proj_Ioo_eq_zero_iff (m : ℝ) (hm : 0 < m) (Δ : ℝ) :
    (freeScalarField m hm).spectralMeasureH.pvm.proj (Ioo 0 Δ) measurableSet_Ioo =
      OrthogonalProjection.zero ↔ Δ ≤ 2 * Real.pi * m := by
  constructor
  · intro h0
    by_contra hlt
    have hε : 0 < (Δ - 2 * Real.pi * m) / 2 := by linarith [not_le.mp hlt]
    have hM : 0 < 2 * Real.pi * m := by positivity
    exact FreeScalarCPTWightman.window_proj_ne_zero m hm hε
      (BorelPVM.proj_subset_zero _ measurableSet_Icc measurableSet_Ioo
        (fun x hx => ⟨lt_of_lt_of_le hM hx.1, by linarith [hx.2]⟩) h0)
  · intro hle
    exact (FreeScalarCPTWightman.pvm_hasGap m hm).2.1 _ _
      (fun x hx => ⟨hx.1, lt_of_lt_of_le hx.2 hle⟩)

/-- **(c) The parameter whose gap reads `m` exists and is unique.** For `μ > 0` and any real `m`,
the greatest `Δ` with `(freeScalarField μ hμ).hasMassGap Δ` is `m` iff `μ = m / (2π)`. This
reparametrises the current definitions; it does not rescale the mass shell. -/
theorem isGreatest_hasMassGap_iff (m : ℝ) {μ : ℝ} (hμ : 0 < μ) :
    IsGreatest {Δ : ℝ | (freeScalarField μ hμ).hasMassGap Δ} m ↔ μ = m / (2 * Real.pi) := by
  have hpi : 2 * Real.pi ≠ 0 := by positivity
  constructor
  · intro h
    rw [h.unique (isGreatest_hasMassGap μ hμ)]
    field_simp
  · rintro rfl
    convert isGreatest_hasMassGap _ hμ using 1
    field_simp

/-- **(c), the instance.** For `m > 0` the free scalar at parameter `m / (2π)` has
`hasMassGap Δ` exactly for `0 < Δ ≤ m`. -/
theorem rescaled_hasMassGap_iff (m : ℝ) (hm : 0 < m) {Δ : ℝ} :
    (freeScalarField (m / (2 * Real.pi)) (by positivity)).hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ m := by
  have h := WightmanTie.freeWightman_hasMassGap_iff (m / (2 * Real.pi)) (by positivity) (Δ := Δ)
  rwa [show 2 * Real.pi * (m / (2 * Real.pi)) = m by field_simp] at h

/-- **(d) The conditional theorem's hypotheses hold.** For `m > 0` the two spectral premises of
`freeScalarField_massGap` (no spectral mass in `(0, m)`, nonzero projection on `[m, ∞)`) hold on
`freeScalarField m hm`. Unpacked from `freeScalarField_massGap_unconditional`. -/
theorem massGap_hypotheses_hold (m : ℝ) (hm : 0 < m) :
    (∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Ioo 0 m →
      (freeScalarField m hm).spectralMeasureH.pvm.proj S hS = OrthogonalProjection.zero) ∧
    (freeScalarField m hm).spectralMeasureH.pvm.proj (Ici m) measurableSet_Ici ≠
      OrthogonalProjection.zero := by
  obtain ⟨-, h1, h2⟩ := freeScalarField_massGap_unconditional m hm
  exact ⟨h1, h2⟩

/-- **Control: option (d) is not sharp.** For `m > 0`, `m` is not the greatest gap of
`freeScalarField m hm` (it is `2πm ≠ m`). -/
theorem mass_parameter_not_sharp (m : ℝ) (hm : 0 < m) :
    ¬ IsGreatest {Δ : ℝ | (freeScalarField m hm).hasMassGap Δ} m := by
  intro h
  have h2 := h.unique (isGreatest_hasMassGap m hm)
  nlinarith [Real.pi_gt_three]

/-- **Arithmetic only.** For every `m > 0` some `p > 0` has `√(p² + m²) < 2πp`: a point
`(√(p² + m²), 2πp)` lies outside the forward cone. It concerns no model; see the module doc for
the paper-level reading (rescaling only the energy coordinate). -/
theorem timeOnly_rescaled_shell_exits_cone (m : ℝ) (hm : 0 < m) :
    ∃ p : ℝ, 0 < p ∧ Real.sqrt (p ^ 2 + m ^ 2) < 2 * Real.pi * p := by
  refine ⟨m, hm, ?_⟩
  rw [Real.sqrt_lt' (by positivity)]
  have hm2 : 0 < m ^ 2 := by positivity
  have hpi2 : 9 < Real.pi ^ 2 := by nlinarith [Real.pi_gt_three]
  nlinarith [mul_lt_mul_of_pos_right hpi2 hm2]

/-! ## Instances and controls -/

/-- (d) fires: the conditional theorem, applied to the discharged premises. -/
example (m : ℝ) (hm : 0 < m) : (freeScalarField m hm).hasMassGap m :=
  freeScalarField_massGap m hm (massGap_hypotheses_hold m hm).1 (massGap_hypotheses_hold m hm).2

/-- (b) in the record's form, at `m = 1`, `Δ = 7 > 2π`. -/
example : (freeScalarField 1 one_pos).spectralMeasureH.pvm.proj (Ioo 0 7) measurableSet_Ioo ≠
    OrthogonalProjection.zero := fun h0 =>
  absurd ((proj_Ioo_eq_zero_iff 1 one_pos 7).mp h0) (by nlinarith [Real.pi_lt_d2])

/-- (a) at `m = 1`: the sharp gap is `2π`. -/
example : IsGreatest {Δ : ℝ | (freeScalarField 1 one_pos).hasMassGap Δ} (2 * Real.pi) := by
  simpa only [mul_one] using isGreatest_hasMassGap 1 one_pos

/-- (c) at `m = 1`: parameter `1 / (2π)` has gap exactly `1`, and `hasMassGap 1` holds there. -/
example : (freeScalarField (1 / (2 * Real.pi)) (by positivity)).hasMassGap 1 :=
  (rescaled_hasMassGap_iff 1 one_pos).mpr ⟨one_pos, le_rfl⟩

/-- Control for (b): the strict variant `E((0, Δ)) = 0 ↔ Δ < 2πm` is false at `Δ = 2πm`. -/
example (m : ℝ) (hm : 0 < m) :
    ¬ ∀ Δ : ℝ, ((freeScalarField m hm).spectralMeasureH.pvm.proj (Ioo 0 Δ) measurableSet_Ioo =
      OrthogonalProjection.zero ↔ Δ < 2 * Real.pi * m) := fun h =>
  lt_irrefl _ ((h _).mp ((proj_Ioo_eq_zero_iff m hm _).mpr le_rfl))

/-- Control for (c): the inverted factor, parameter `2πm`, does not give gap `m`. -/
example (m : ℝ) (hm : 0 < m) :
    ¬ IsGreatest {Δ : ℝ | (freeScalarField (2 * Real.pi * m) (by positivity)).hasMassGap Δ} m := by
  rw [isGreatest_hasMassGap_iff]
  intro h
  have hpi : 1 < 2 * Real.pi := by nlinarith [Real.pi_gt_three]
  have h' : 2 * Real.pi * m * (2 * Real.pi) = m := by
    rw [h]; field_simp
  nlinarith [mul_pos hm (by positivity : (0 : ℝ) < 2 * Real.pi)]

#check @isGreatest_hasMassGap
#check @proj_Ioo_eq_zero_iff
#check @isGreatest_hasMassGap_iff
#check @rescaled_hasMassGap_iff
#check @massGap_hypotheses_hold

assert_pure_kernel isGreatest_hasMassGap
assert_pure_kernel proj_Ioo_eq_zero_iff
assert_pure_kernel isGreatest_hasMassGap_iff
assert_pure_kernel rescaled_hasMassGap_iff
assert_pure_kernel massGap_hypotheses_hold
assert_pure_kernel mass_parameter_not_sharp
assert_pure_kernel timeOnly_rescaled_shell_exits_cone

#print axioms isGreatest_hasMassGap
#print axioms proj_Ioo_eq_zero_iff
#print axioms isGreatest_hasMassGap_iff
#print axioms rescaled_hasMassGap_iff
#print axioms massGap_hypotheses_hold
#print axioms mass_parameter_not_sharp
#print axioms timeOnly_rescaled_shell_exits_cone

end PhysProof.S1062FreeScalarGapOptions
