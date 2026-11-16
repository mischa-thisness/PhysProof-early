/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTemporalTransfer
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2Strict
import PhysProof.Physics.QFT.Constructive.WilsonFiniteTorusSign
import PhysProof.Physics.QFT.Constructive.WilsonTorusGaugeMeasure
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2Real
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.LinearAlgebra.Eigenspace.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# When the constant state is an eigenvector of the temporal slice transfer operator

`WilsonTemporalTransfer` builds the temporal-gauge one-step slice operator
`T_β = temporalTransfer N ds L hβ` on complex `L²` of the spatial slices `U : Edge ds L → SU(N)`
of the periodic torus `(ZMod L)^ds`, with kernel

$$K_\beta(U, V) = a_\beta(U)\, w_\beta(U, V)\, a_\beta(V), \qquad
  a_\beta = e^{-\frac{\beta}{2} S_{\mathrm{sp}}}, \qquad
  w_\beta(U, V) = \exp\Big(\beta \sum_e \big(\operatorname{ntr}(U_e V_e^{-1}) - 1\big)\Big).$$

Its scope list leaves one clause open: whether `T_β` maps the constant state `unitState` into its
own span at `β > 0` (only `T_β 1 ≠ 1`, for `SU(2)` and `ds ≠ 0`, is proved there, as
`temporalTransfer_unitState_ne`). This module decides that clause for `2 ≤ N`, `2 ≤ L`, `0 < β`:
the constant state is an eigenvector exactly when the spatial slice has no plaquettes, `ds < 2`.

## What is proved

1. **The kinetic mass does not depend on the slice** (`integral_temporalKernel_kinetic_indep`,
   every `N`, `ds`, `L ≠ 0`, every real `β`):
   `∫ w_β(U, V) dV = kineticMass N ds L β := ∫ exp(β Σ_e (ntr V_e - 1)) dV` for every `U`.
   The substitution `V ↦ V * U` preserves product Haar (right invariance,
   `WilsonTorusGaugeMeasure.suHaar_right_invariant` and `Measure.pi.isMulRightInvariant`), and
   `U_e (V_e U_e)⁻¹ = V_e⁻¹` has the normalized trace of `V_e` (`normalizedTrace_inv`). The mass
   factorizes edge by edge: `kineticMass N ds L β = (∫_{SU(N)} exp(β (ntr g - 1)) dg)^(ds·L^ds)`
   (`kineticMass_eq_pow`, from `card_edge`). It lies in `(0, 1]` for `0 ≤ β`
   (`kineticMass_pos`, `kineticMass_le_one`).
2. **Constant spatial action gives an eigenvector**: if `S_sp ≡ s` then
   `T_β 1 = (e^{-β s} · kineticMass) • 1`, every `N`, every `0 ≤ β`
   (`temporalTransfer_unitState_eq_smul_of_spatialAction_eq`). For `ds < 2` the slice has no plaquettes
   (`WilsonFiniteTorusSign.torusPlaquettes_empty_of_lt_two`), `S_sp ≡ 0`, and
   `T_β 1 = kineticMass • 1` (`temporalTransfer_unitState_eq_smul_of_lt_two`).
3. **A slice with positive spatial action** (`exists_spatialAction_pos`, `2 ≤ N`, `2 ≤ ds`,
   `2 ≤ L`): the origin plaquette in the `(0, 1)` plane uses its first link exactly once
   (`WilsonFiniteTorusSign.first_isolated`), so updating that one link
   (`WilsonTransferL2Strict.exists_update_plaqHolonomy`) gives the plaquette the holonomy
   `diag(-1, -1, 1, …, 1)` (`WilsonTransferL2Strict.flipTwo`), whose contribution is positive.
4. **Positive action somewhere moves the constant state off its line**
   (`temporalTransfer_unitState_ne_smul`, `temporalTransfer_unitState_not_mem_span`): for
   `0 < N`, `0 < β` and some slice with `S_sp > 0`, `T_β 1 ≠ c • 1` for every `c : ℂ`. The
   continuous representative of `T_β 1` is `unitResponse β U = a(U) ∫ w(U, V) a(V) dV`
   (`applyFn_unitState`). At every slice it is at most `a(U) · kineticMass`
   (`unitResponse_le_halfWeight_mul`); this is used at a maximizer `U*` of `S_sp`, which exists
   because the slice space is compact. At the identity slice, where `a = 1` (this uses `0 < N`),
   it is strictly larger than `a(U*) · kineticMass`, because `a - a(U*) ≥ 0` is positive at the
   identity, `w > 0`, and product Haar charges open sets (`lt_unitResponse_one`). A continuous function equal almost everywhere to a constant is
   that constant everywhere, so `T_β 1` is not a multiple of `1`.
5. **The decision** (`temporalTransfer_unitState_eigen_iff`): for `2 ≤ N`, `2 ≤ L`, `0 < β`,
   `(∃ c, T_β 1 = c • 1) ↔ ds < 2`, and in eigenvector form
   (`temporalTransfer_hasEigenvector_unitState_iff`, Mathlib's `Module.End.HasEigenvector`).
6. **Controls.** The hypotheses `0 < β` and `2 ≤ N` of the decision, and `0 < N` of step 4,
   are shown to do work by kernel-checked counterexamples. The hypothesis `2 ≤ L` is not: the
   case `L = 1` is left undecided (see the scope list).
   * `β = 0`: `T_0 1 = 1` at every `ds` (`temporalTransfer_zero_unitState`), so the iff fails at
     `β = 0` (`eigen_iff_fails_at_zero_coupling`, at `N = L = ds = 2`).
   * `N ≤ 1`: `SU(0)` and `SU(1)` are one-point groups
     (`WilsonTransferL2Real.gaugeGroup_zero_subsingleton`, `…_one_subsingleton`, used as local
     instances only), the spatial action is constant, and the constant state is an eigenvector at
     every `ds` and every `0 ≤ β` (`temporalTransfer_unitState_eigen_of_subsingleton`); so the iff
     fails at `N = 1` (`eigen_iff_fails_at_N_one`).
   * `N = 0` is also the control for the hypothesis `0 < N` of step 4: there `S_sp` is the
     plaquette count (`spatialAction_N_zero`); at `ds = L = 2`, `β = 1` it is positive and still
     `T_β 1` is a multiple of `1` (`not_mem_span_fails_at_N_zero`).
   * Cross-check against `temporalTransfer_unitState_ne`: at `N = 2`, `ds = 1`, `β > 0` the
     eigenvalue `kineticMass` is not `1` (`kineticMass_two_one_ne_one`).

The guards at the end of the file pin the main declarations to `assert_no_sorry` and
`assert_pure_kernel` (only `propext`, `Classical.choice`, `Quot.sound`).

## What is not proved (scope)

* **Side `L = 1` is not decided.** At `L = 1` plaquette links repeat
  (`WilsonFiniteTorusSign.side_one_repeated_links`), so the isolated-link witness of step 3 does
  not apply. Step 4 still applies to any slice with positive action, but no such slice is
  constructed at `L = 1` here.
* **The `ds < 2` case is the exactly solvable one.** With no spatial plaquettes the kernel is the
  product over links of single-link kernels `exp(β (ntr(U_e V_e⁻¹) - 1))`; this module uses that
  only through the mass (`kineticMass_eq_pow`). *Motivation, not a theorem here:* at `ds = 1`
  the slice is a circle of `L` links and the operator is the one-step temporal-gauge operator of
  a `(1 + 1)`-dimensional lattice; no statement below mentions a `(1 + 1)`-dimensional lattice.
  The eigenvalue `kineticMass` is the stated Haar integral, not evaluated in closed form.
* **The constant state is not called the vacuum here**, and no claim is made that it is the top
  eigenvector or the Perron vector of `T_β` at `ds < 2`: that would need a spectral comparison
  this module does not make. At `ds ≥ 2` nothing is said about the top eigenvector either.
* All caveats of `WilsonTemporalTransfer` remain: temporal links are fixed to `1` (no Gauss-law
  projection), the kernel is unnormalized, the coupling isotropic, the volume finite, and no
  spectral gap, Hamiltonian or continuum statement is made. The module concerns
  `WilsonTemporalTransfer.temporalTransfer` only; it does not decide the same question for the
  link-reflection operator `WilsonTransferL2.transfer` (left open in `WilsonTransferL2Strict`).
* This module does not record the answer on the decision `s967`; that is a separate step.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTemporalConstantState

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTemporalTransfer
open scoped InnerProductSpace

/-! ## Part 1: The kinetic weight and its slice-independent mass -/

section Kinetic

variable {N ds L : ℕ} [NeZero L]

/-- The kinetic weight `w_β(U, V) = exp(β Σ_e (ntr(U_e V_e⁻¹) - 1))`, the middle factor of
`temporalKernel`. -/
def kineticWeight (β : ℝ) (U V : Slice N ds L) : ℝ :=
  Real.exp (β * ∑ e : Edge ds L, (normalizedTrace (U e * (V e)⁻¹) - 1))

/-- The spatial half-weight `a_β(U) = exp(-(β/2) S_sp(U))`, the outer factors of
`temporalKernel`. -/
def halfWeight (β : ℝ) (U : Slice N ds L) : ℝ :=
  Real.exp (-(β / 2) * spatialAction U)

/-- The kernel is `a_β(U) · w_β(U, V) · a_β(V)`, by definition. -/
theorem temporalKernel_eq_halfWeight_mul (β : ℝ) (U V : Slice N ds L) :
    temporalKernel β U V = halfWeight β U * kineticWeight β U V * halfWeight β V :=
  rfl

variable (N ds L) in
/-- **The kinetic mass** `∫ exp(β Σ_e (ntr V_e - 1)) dV` under normalized product Haar: the total
mass of the kinetic weight seen from the identity slice. -/
def kineticMass (β : ℝ) : ℝ :=
  ∫ V, Real.exp (β * ∑ e : Edge ds L, (normalizedTrace (V e) - 1)) ∂configMeasure N (Edge ds L)

/-- **Right Haar invariance makes the kinetic mass independent of the slice**: for every `U`,
`∫ w_β(U, V) dV = kineticMass`. Substituting `V ↦ V * U` turns `U_e V_e⁻¹` into `V_e⁻¹`, whose
normalized trace is that of `V_e`. Every real `β`, every `N`. -/
theorem integral_kineticWeight (β : ℝ) (U : Slice N ds L) :
    ∫ V, kineticWeight β U V ∂configMeasure N (Edge ds L) = kineticMass N ds L β := by
  have := WilsonTorusGaugeMeasure.suHaar_right_invariant N
  rw [← integral_mul_right_eq_self (μ := configMeasure N (Edge ds L))
    (fun V => kineticWeight β U V) U]
  unfold kineticMass kineticWeight
  refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
  simp only
  congr 2
  refine Finset.sum_congr rfl fun e _ => ?_
  rw [Pi.mul_apply, mul_inv_rev, mul_inv_cancel_left, normalizedTrace_inv]

/-- `integral_kineticWeight` with the kinetic weight written out. -/
theorem integral_temporalKernel_kinetic_indep (β : ℝ) (U : Slice N ds L) :
    ∫ V, Real.exp (β * ∑ e : Edge ds L, (normalizedTrace (U e * (V e)⁻¹) - 1))
      ∂configMeasure N (Edge ds L) = kineticMass N ds L β :=
  integral_kineticWeight β U

/-- **Edge-by-edge factorization**: the kinetic mass is the single-link integral
`∫_{SU(N)} exp(β (ntr g - 1)) dg` to the power of the number `ds · L^ds` of links. -/
theorem kineticMass_eq_pow (β : ℝ) :
    kineticMass N ds L β =
      (∫ g, Real.exp (β * (normalizedTrace g - 1)) ∂suHaar N) ^ (ds * L ^ ds) := by
  unfold kineticMass
  rw [← card_edge ds L, ← integral_fintype_prod_eq_pow]
  refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
  simp only
  rw [Finset.mul_sum, Real.exp_sum]

/-- The kinetic mass is positive, for every real `β`. -/
theorem kineticMass_pos (β : ℝ) : 0 < kineticMass N ds L β := by
  unfold kineticMass
  refine integral_exp_pos (Integrable.of_bound ?_ (Real.exp (|β| * Fintype.card (Edge ds L) * 2))
    (Filter.Eventually.of_forall fun V => ?_))
  · refine (Real.continuous_exp.comp (continuous_const.mul
      (continuous_finsetSum _ fun e _ => ?_))).aestronglyMeasurable
    exact (continuous_normalizedTrace.comp (continuous_apply e)).sub continuous_const
  · rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
    apply Real.exp_le_exp.mpr
    have hsum : |∑ e : Edge ds L, (normalizedTrace (V e) - 1)| ≤
        Fintype.card (Edge ds L) * 2 := by
      calc |∑ e : Edge ds L, (normalizedTrace (V e) - 1)|
          ≤ ∑ e : Edge ds L, |normalizedTrace (V e) - 1| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ _e : Edge ds L, (2 : ℝ) := by
          refine Finset.sum_le_sum fun e _ => ?_
          have h1 := normalizedTrace_le_one (V e)
          have h2 : -1 ≤ normalizedTrace (V e) := by
            unfold normalizedTrace
            rcases Nat.eq_zero_or_pos N with hN | hN
            · subst hN
              simp
            · have hN' : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN
              have h := (abs_le.mp (abs_re_trace_le (V e))).1
              rw [one_div, ← div_eq_inv_mul, le_div_iff₀ hN']
              linarith
          rw [abs_le]
          constructor <;> linarith
        _ = Fintype.card (Edge ds L) * 2 := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
    calc β * ∑ e : Edge ds L, (normalizedTrace (V e) - 1)
        ≤ |β * ∑ e : Edge ds L, (normalizedTrace (V e) - 1)| := le_abs_self _
      _ = |β| * |∑ e : Edge ds L, (normalizedTrace (V e) - 1)| := abs_mul _ _
      _ ≤ |β| * (Fintype.card (Edge ds L) * 2) :=
          mul_le_mul_of_nonneg_left hsum (abs_nonneg β)
      _ = |β| * Fintype.card (Edge ds L) * 2 := by ring

/-- The kinetic mass is at most one at nonnegative coupling. -/
theorem kineticMass_le_one {β : ℝ} (hβ : 0 ≤ β) : kineticMass N ds L β ≤ 1 := by
  have h := integral_kineticWeight (N := N) (ds := ds) (L := L) β 1
  rw [← h]
  have hle : ∀ V : Slice N ds L, kineticWeight β 1 V ≤ 1 := fun V => by
    unfold kineticWeight
    apply Real.exp_le_one_iff.mpr
    exact mul_nonpos_of_nonneg_of_nonpos hβ
      (Finset.sum_nonpos fun e _ => sub_nonpos.mpr (normalizedTrace_le_one _))
  calc ∫ V, kineticWeight β 1 V ∂configMeasure N (Edge ds L)
      ≤ ∫ _V, (1 : ℝ) ∂configMeasure N (Edge ds L) :=
        integral_mono_of_nonneg (Filter.Eventually.of_forall fun V => (Real.exp_pos _).le)
          (integrable_const 1) (Filter.Eventually.of_forall hle)
    _ = 1 := by simp

end Kinetic

/-! ## Part 2: The continuous representative of `T_β 1` -/

section Response

variable {N ds L : ℕ} [NeZero L]

variable (N ds L) in
/-- The row mass `∫ K_β(U, V) dV`: the continuous representative of `T_β 1`
(`applyFn_unitState`, `temporalTransfer_unitState_coeFn`). -/
def unitResponse (β : ℝ) (U : Slice N ds L) : ℝ :=
  ∫ V, temporalKernel β U V ∂configMeasure N (Edge ds L)

/-- The integral representative of `T_β 1` is the row mass. -/
theorem applyFn_unitState {β : ℝ} (hβ : 0 ≤ β) (U : Slice N ds L) :
    applyFn N ds L hβ (unitState N ds L) U = (unitResponse N ds L β U : ℂ) := by
  rw [applyFn_eq_integral, unitResponse, ← integral_complex_ofReal]
  apply integral_congr_ae
  filter_upwards [(Lp.coeFn_const (μ := configMeasure N (Edge ds L)) (p := 2) (c := (1 : ℂ)))]
    with V hV
  change unitState N ds L V = 1 at hV
  rw [hV, mul_one]

/-- `T_β 1` is almost everywhere the row mass. -/
theorem temporalTransfer_unitState_coeFn {β : ℝ} (hβ : 0 ≤ β) :
    temporalTransfer N ds L hβ (unitState N ds L) =ᵐ[configMeasure N (Edge ds L)]
      fun U => (unitResponse N ds L β U : ℂ) := by
  filter_upwards [temporalTransfer_coeFn N ds L hβ (unitState N ds L)] with U hU
  rw [hU, applyFn_unitState]

/-- The row mass is the real part of the integral representative. -/
theorem unitResponse_eq_re_applyFn {β : ℝ} (hβ : 0 ≤ β) :
    unitResponse N ds L β = fun U => (applyFn N ds L hβ (unitState N ds L) U).re := by
  funext U
  rw [applyFn_unitState, Complex.ofReal_re]

/-- The row mass is continuous in the slice. -/
theorem continuous_unitResponse {β : ℝ} (hβ : 0 ≤ β) :
    Continuous (unitResponse N ds L β) := by
  rw [unitResponse_eq_re_applyFn hβ]
  exact Complex.continuous_re.comp (continuous_applyFn N ds L hβ _)

end Response

/-! ## Part 3: Constant spatial action, and `ds < 2` -/

section Constant

variable {N ds L : ℕ} [NeZero L]

/-- If the spatial action is constant, `s`, the row mass is `e^{-β s} · kineticMass` at every
slice. -/
theorem unitResponse_of_spatialAction_eq {s : ℝ}
    (hs : ∀ U : Slice N ds L, spatialAction U = s) (β : ℝ) (U : Slice N ds L) :
    unitResponse N ds L β U = Real.exp (-β * s) * kineticMass N ds L β := by
  have hpt : ∀ V, temporalKernel β U V = Real.exp (-β * s) * kineticWeight β U V := by
    intro V
    rw [temporalKernel_eq_halfWeight_mul]
    unfold halfWeight
    rw [hs U, hs V]
    calc Real.exp (-(β / 2) * s) * kineticWeight β U V * Real.exp (-(β / 2) * s)
        = Real.exp (-(β / 2) * s + -(β / 2) * s) * kineticWeight β U V := by
          rw [Real.exp_add]; ring
      _ = Real.exp (-β * s) * kineticWeight β U V := by congr 2; ring
  unfold unitResponse
  simp_rw [hpt]
  rw [integral_const_mul, integral_kineticWeight]

/-- **Constant spatial action makes the constant state an eigenvector**, with eigenvalue
`e^{-β s} · kineticMass`. Every `N`, every `0 ≤ β`. -/
theorem temporalTransfer_unitState_eq_smul_of_spatialAction_eq {β : ℝ} (hβ : 0 ≤ β) {s : ℝ}
    (hs : ∀ U : Slice N ds L, spatialAction U = s) :
    temporalTransfer N ds L hβ (unitState N ds L) =
      ((Real.exp (-β * s) * kineticMass N ds L β : ℝ) : ℂ) • unitState N ds L := by
  apply Lp.ext
  filter_upwards [temporalTransfer_unitState_coeFn (N := N) (ds := ds) (L := L) hβ,
    Lp.coeFn_smul (((Real.exp (-β * s) * kineticMass N ds L β : ℝ) : ℂ)) (unitState N ds L),
    (Lp.coeFn_const (μ := configMeasure N (Edge ds L)) (p := 2) (c := (1 : ℂ)))]
    with U hT hsm hu
  rw [hT, hsm, Pi.smul_apply]
  change unitState N ds L U = 1 at hu
  rw [hu, unitResponse_of_spatialAction_eq hs, smul_eq_mul, mul_one]

/-- Below spatial dimension two the slice has no plaquettes, so its action vanishes. -/
theorem spatialAction_eq_zero_of_lt_two (hds : ds < 2) (U : Slice N ds L) :
    spatialAction U = 0 := by
  unfold spatialAction
  rw [WilsonFiniteTorusSign.torusPlaquettes_empty_of_lt_two hds]
  simp [wilsonGibbsAction]

/-- **`ds < 2`: the constant state is an eigenvector**, `T_β 1 = kineticMass • 1`, for every
`N`, every side `L ≠ 0` and every `0 ≤ β`. -/
theorem temporalTransfer_unitState_eq_smul_of_lt_two (hds : ds < 2) {β : ℝ} (hβ : 0 ≤ β) :
    temporalTransfer N ds L hβ (unitState N ds L) =
      (kineticMass N ds L β : ℂ) • unitState N ds L := by
  rw [temporalTransfer_unitState_eq_smul_of_spatialAction_eq hβ
    (spatialAction_eq_zero_of_lt_two hds)]
  simp

end Constant

/-! ## Part 4: A slice with positive spatial action -/

section Witness

variable {N ds L : ℕ} [NeZero L]

/-- **For `2 ≤ N`, `2 ≤ ds`, `2 ≤ L` some slice has positive spatial action.** The origin
plaquette in the `(0, 1)` plane uses its first link once, so updating that link alone gives it
the holonomy `diag(-1, -1, 1, …, 1)`, whose contribution `1 - ntr` is positive. -/
theorem exists_spatialAction_pos (hN : 2 ≤ N) (hds : 2 ≤ ds) (hL : 2 ≤ L) :
    ∃ U₀ : Slice N ds L, 0 < spatialAction U₀ := by
  let p : TorusPlaq ds L := WilsonFiniteTorusSign.originPlaquette hds
  obtain ⟨h1, h2, h3⟩ := WilsonFiniteTorusSign.first_isolated hL p
  have hne : ∀ j, j ≠ (0 : Fin 4) → (plaqTuple p j).1 ≠ (plaqTuple p 0).1 := by
    intro j hj
    fin_cases j
    · exact absurd rfl hj
    · exact h1
    · exact h2
    · exact h3
  obtain ⟨V, hV⟩ := WilsonTransferL2Strict.exists_update_plaqHolonomy (1 : Slice N ds L)
    (plaqTuple p) 0 hne (WilsonTransferL2Strict.flipTwo hN)
  refine ⟨Function.update 1 (plaqTuple p 0).1 V, ?_⟩
  unfold spatialAction
  refine WilsonTransferL2Strict.wilsonGibbsAction_pos_of_mem _ _ _
    (WilsonTransferL2Strict.plaqTuple_mem_torusPlaquettes p) ?_
  unfold plaqAction plaqObservable
  rw [hV]
  exact WilsonTransferL2Strict.one_sub_normalized_flipTwo_pos hN

/-- The identity slice has spatial action zero (`0 < N`). -/
theorem spatialAction_one (hN : 0 < N) : spatialAction (1 : Slice N ds L) = 0 := by
  unfold spatialAction
  rw [wilsonGibbsAction_eq_sum_plaqAction]
  exact Finset.sum_eq_zero fun t _ => plaqAction_one hN t

end Witness

/-! ## Part 5: Positive action moves the constant state off its line -/

section NotInSpan

variable {N ds L : ℕ} [NeZero L]

/-- The spatial half-weight is positive. -/
theorem halfWeight_pos (β : ℝ) (U : Slice N ds L) : 0 < halfWeight β U := Real.exp_pos _

/-- The kinetic weight is positive. -/
theorem kineticWeight_pos (β : ℝ) (U V : Slice N ds L) : 0 < kineticWeight β U V :=
  Real.exp_pos _

/-- The spatial half-weight is at most one at nonnegative coupling. -/
theorem halfWeight_le_one {β : ℝ} (hβ : 0 ≤ β) (U : Slice N ds L) : halfWeight β U ≤ 1 :=
  exp_neg_half_spatialAction_le_one hβ U

/-- The spatial half-weight is continuous in the slice. -/
theorem continuous_halfWeight (β : ℝ) :
    Continuous (halfWeight (N := N) (ds := ds) (L := L) β) :=
  Real.continuous_exp.comp (continuous_const.mul continuous_spatialAction)

/-- The kinetic weight is continuous in its second slice. -/
theorem continuous_kineticWeight (β : ℝ) (U : Slice N ds L) :
    Continuous (kineticWeight β U) := by
  unfold kineticWeight
  refine Real.continuous_exp.comp (continuous_const.mul (continuous_finsetSum _ fun e _ => ?_))
  exact (continuous_normalizedTrace.comp (continuous_const.mul
    (continuous_apply e).inv)).sub continuous_const

/-- A continuous real function on the compact slice space is integrable. -/
theorem integrable_of_continuous {f : Slice N ds L → ℝ} (hf : Continuous f) :
    Integrable f (configMeasure N (Edge ds L)) := by
  obtain ⟨C, hC⟩ := isCompact_univ.exists_bound_of_continuousOn hf.continuousOn
  exact Integrable.of_bound hf.aestronglyMeasurable C
    (Filter.Eventually.of_forall fun x => hC x (Set.mem_univ x))

/-- A kernel row `V ↦ K_β(U, V)` is continuous. -/
theorem continuous_temporalKernel_right (β : ℝ) (U : Slice N ds L) :
    Continuous (fun V => temporalKernel β U V) := by
  have h := (continuous_temporalKernel (N := N) (ds := ds) (L := L) β).comp
    ((continuous_const (y := U)).prodMk (continuous_id (X := Slice N ds L)))
  exact h

/-- A kernel row is integrable. -/
theorem integrable_temporalKernel_right (β : ℝ) (U : Slice N ds L) :
    Integrable (fun V => temporalKernel β U V) (configMeasure N (Edge ds L)) :=
  integrable_of_continuous (continuous_temporalKernel_right β U)

/-- A multiple of a kinetic-weight row is integrable. -/
theorem integrable_const_mul_kineticWeight (β c : ℝ) (U : Slice N ds L) :
    Integrable (fun V => c * kineticWeight β U V) (configMeasure N (Edge ds L)) :=
  integrable_of_continuous (continuous_const.mul (continuous_kineticWeight β U))

/-- Upper bound on the row mass at every slice: `unitResponse β U ≤ a_β(U) · kineticMass`
(`0 ≤ β`), from `a_β ≤ 1` on the right factor and `integral_kineticWeight`. The proof of
`temporalTransfer_unitState_ne_smul` uses it at a maximizer of the spatial action. -/
theorem unitResponse_le_halfWeight_mul {β : ℝ} (hβ : 0 ≤ β) (U : Slice N ds L) :
    unitResponse N ds L β U ≤ halfWeight β U * kineticMass N ds L β := by
  unfold unitResponse
  rw [← integral_kineticWeight β U, ← integral_const_mul]
  refine integral_mono (integrable_temporalKernel_right β U)
    (integrable_const_mul_kineticWeight β _ U) ?_
  intro V
  rw [temporalKernel_eq_halfWeight_mul]
  have h1 := halfWeight_le_one hβ V
  have h2 := (mul_pos (halfWeight_pos β U) (kineticWeight_pos β U V)).le
  calc halfWeight β U * kineticWeight β U V * halfWeight β V
      ≤ halfWeight β U * kineticWeight β U V * 1 := mul_le_mul_of_nonneg_left h1 h2
    _ = halfWeight β U * kineticWeight β U V := mul_one _

/-- Strict lower bound at the identity slice: if `amin ≤ a_β` everywhere and `amin < 1`, then
`amin · kineticMass < unitResponse β 1` (`0 < N`). The identity slice has `a_β = 1`, the
integrand `w_β(1, V) (a_β(V) - amin)` is continuous, nonnegative and positive at `V = 1`, and
product Haar charges every nonempty open set. -/
theorem lt_unitResponse_one (hN : 0 < N) {β : ℝ} {amin : ℝ}
    (hmin : ∀ V : Slice N ds L, amin ≤ halfWeight β V) (hlt : amin < 1) :
    amin * kineticMass N ds L β < unitResponse N ds L β 1 := by
  have hopen : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
  have hone : halfWeight β (1 : Slice N ds L) = 1 := by
    unfold halfWeight
    rw [spatialAction_one hN, mul_zero, Real.exp_zero]
  set g : Slice N ds L → ℝ := fun V => kineticWeight β 1 V * (halfWeight β V - amin) with hg
  have hgc : Continuous g :=
    (continuous_kineticWeight β 1).mul ((continuous_halfWeight β).sub continuous_const)
  have hgpos : 0 < ∫ V, g V ∂configMeasure N (Edge ds L) := by
    refine integral_pos_of_integrable_nonneg_ne_zero (x := (1 : Slice N ds L)) hgc
      (integrable_of_continuous hgc) (fun V => ?_) ?_
    · exact mul_nonneg (kineticWeight_pos β 1 V).le (sub_nonneg.mpr (hmin V))
    · simp only [hg, hone]
      exact (mul_pos (kineticWeight_pos β 1 1) (sub_pos.mpr hlt)).ne'
  have hsplit : ∫ V, g V ∂configMeasure N (Edge ds L) =
      unitResponse N ds L β 1 - amin * kineticMass N ds L β := by
    rw [← integral_kineticWeight β (1 : Slice N ds L), ← integral_const_mul, unitResponse,
      ← integral_sub (integrable_temporalKernel_right β 1)
        (integrable_const_mul_kineticWeight β amin 1)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
    simp only [hg, temporalKernel_eq_halfWeight_mul, hone]
    ring
  linarith

/-- **Positive spatial action somewhere moves the constant state off its line**: for `0 < N`,
`0 < β` and some slice with `S_sp > 0`, `T_β 1 ≠ c • 1` for every `c : ℂ`. The hypothesis
`0 < N` is used (`not_mem_span_fails_at_N_zero`). -/
theorem temporalTransfer_unitState_ne_smul (hN : 0 < N) {β : ℝ} (hβ : 0 < β)
    (hpos : ∃ U₀ : Slice N ds L, 0 < spatialAction U₀) (c : ℂ) :
    temporalTransfer N ds L hβ.le (unitState N ds L) ≠ c • unitState N ds L := by
  intro h
  obtain ⟨U₀, hU₀⟩ := hpos
  have hopen : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
  obtain ⟨Ustar, -, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty
    (continuous_spatialAction (N := N) (ds := ds) (L := L)).continuousOn
  have hSle : ∀ V : Slice N ds L, spatialAction V ≤ spatialAction Ustar :=
    fun V => hmax (Set.mem_univ V)
  have hmin : ∀ V : Slice N ds L, halfWeight β Ustar ≤ halfWeight β V := by
    intro V
    unfold halfWeight
    apply Real.exp_le_exp.mpr
    have := hSle V
    nlinarith
  have hlt : halfWeight β Ustar < 1 := by
    unfold halfWeight
    apply Real.exp_lt_one_iff.mpr
    have := lt_of_lt_of_le hU₀ (hSle U₀)
    nlinarith
  have hup := unitResponse_le_halfWeight_mul hβ.le Ustar
  have hlow := lt_unitResponse_one hN hmin hlt
  have hae : (fun U => (unitResponse N ds L β U : ℂ)) =ᵐ[configMeasure N (Edge ds L)]
      fun _ => c := by
    filter_upwards [temporalTransfer_unitState_coeFn (N := N) (ds := ds) (L := L) hβ.le,
      Lp.coeFn_smul c (unitState N ds L),
      (Lp.coeFn_const (μ := configMeasure N (Edge ds L)) (p := 2) (c := (1 : ℂ)))]
      with U hT hs hu
    rw [← hT, h, hs, Pi.smul_apply]
    change unitState N ds L U = 1 at hu
    rw [hu, smul_eq_mul, mul_one]
  have hc : Continuous (fun U => (unitResponse N ds L β U : ℂ)) :=
    Complex.continuous_ofReal.comp (continuous_unitResponse hβ.le)
  have heq := (hc.ae_eq_iff_eq (configMeasure N (Edge ds L)) continuous_const).mp hae
  have h1 : (unitResponse N ds L β 1 : ℂ) = c := congrFun heq 1
  have h2 : (unitResponse N ds L β Ustar : ℂ) = c := congrFun heq Ustar
  have h12 : unitResponse N ds L β 1 = unitResponse N ds L β Ustar :=
    Complex.ofReal_injective (h1.trans h2.symm)
  linarith

/-- The same statement as non-membership in the complex line through the constant state. -/
theorem temporalTransfer_unitState_not_mem_span (hN : 0 < N) {β : ℝ} (hβ : 0 < β)
    (hpos : ∃ U₀ : Slice N ds L, 0 < spatialAction U₀) :
    temporalTransfer N ds L hβ.le (unitState N ds L) ∉ ℂ ∙ unitState N ds L := by
  rw [Submodule.mem_span_singleton]
  rintro ⟨c, hc⟩
  exact temporalTransfer_unitState_ne_smul hN hβ hpos c hc.symm

end NotInSpan

/-! ## Part 6: The decision -/

section Decision

variable {N ds L : ℕ} [NeZero L]

/-- The constant state is not the zero vector. -/
theorem unitState_ne_zero : unitState N ds L ≠ 0 := by
  intro h
  have hn := norm_unitState N ds L
  rw [h, norm_zero] at hn
  norm_num at hn

/-- **The decision**: for `2 ≤ N`, `2 ≤ L` and `0 < β`, the temporal slice operator maps the
constant state into its own complex line exactly when the spatial slice has no plaquettes,
`ds < 2`. -/
theorem temporalTransfer_unitState_eigen_iff (hN : 2 ≤ N) (hL : 2 ≤ L) {β : ℝ} (hβ : 0 < β) :
    (∃ c : ℂ, temporalTransfer N ds L hβ.le (unitState N ds L) = c • unitState N ds L) ↔
      ds < 2 := by
  constructor
  · rintro ⟨c, hc⟩
    by_contra hds
    exact temporalTransfer_unitState_ne_smul (by omega) hβ
      (exists_spatialAction_pos hN (not_lt.mp hds) hL) c hc
  · intro hds
    exact ⟨_, temporalTransfer_unitState_eq_smul_of_lt_two hds hβ.le⟩

/-- **The decision in eigenvector form**, with Mathlib's `Module.End.HasEigenvector` (which
requires the vector to be nonzero). -/
theorem temporalTransfer_hasEigenvector_unitState_iff (hN : 2 ≤ N) (hL : 2 ≤ L) {β : ℝ}
    (hβ : 0 < β) :
    (∃ μ : ℂ, Module.End.HasEigenvector (temporalTransfer N ds L hβ.le).toLinearMap μ
      (unitState N ds L)) ↔ ds < 2 := by
  rw [← temporalTransfer_unitState_eigen_iff hN hL hβ]
  constructor
  · rintro ⟨μ, hμ⟩
    exact ⟨μ, Module.End.mem_eigenspace_iff.mp (Module.End.hasEigenvector_iff.mp hμ).1⟩
  · rintro ⟨μ, hμ⟩
    exact ⟨μ, Module.End.hasEigenvector_iff.mpr
      ⟨Module.End.mem_eigenspace_iff.mpr hμ, unitState_ne_zero⟩⟩

end Decision

/-! ## Part 7: Controls -/

section Controls

variable {N ds L : ℕ} [NeZero L]

/-- At zero coupling the operator is the rank-one projection onto constants, so it fixes the
constant state at every `ds`. -/
theorem temporalTransfer_zero_unitState :
    temporalTransfer N ds L (le_refl (0 : ℝ)) (unitState N ds L) = unitState N ds L := by
  rw [temporalTransfer_zero_eq_rankOne, InnerProductSpace.rankOne_apply,
    inner_self_eq_norm_sq_to_K, norm_unitState]
  simp

/-- **Control for `0 < β`**: at `β = 0`, `N = L = ds = 2`, the constant state is fixed although
`ds < 2` fails, so the iff of `temporalTransfer_unitState_eigen_iff` is false at `β = 0`. -/
theorem eigen_iff_fails_at_zero_coupling :
    ¬ ((∃ c : ℂ, temporalTransfer 2 2 2 (le_refl (0 : ℝ)) (unitState 2 2 2) =
        c • unitState 2 2 2) ↔ 2 < 2) := by
  intro h
  have hlt := h.mp ⟨1, by rw [one_smul, temporalTransfer_zero_unitState]⟩
  omega

/-- With a one-point gauge group the spatial action is constant. -/
theorem spatialAction_const_of_subsingleton [Subsingleton (GaugeGroup N)]
    (U : Slice N ds L) : spatialAction U = spatialAction (1 : Slice N ds L) := by
  congr 1
  funext e
  exact Subsingleton.elim _ _

/-- **With a one-point gauge group (`N = 0` or `N = 1`) the constant state is an eigenvector**
at every `ds` and every `0 ≤ β`. -/
theorem temporalTransfer_unitState_eigen_of_subsingleton [Subsingleton (GaugeGroup N)]
    {β : ℝ} (hβ : 0 ≤ β) :
    ∃ c : ℂ, temporalTransfer N ds L hβ (unitState N ds L) = c • unitState N ds L :=
  ⟨_, temporalTransfer_unitState_eq_smul_of_spatialAction_eq hβ
    (spatialAction_const_of_subsingleton (N := N) (ds := ds) (L := L))⟩

/-- **Control for `2 ≤ N`**: at `N = 1`, `L = ds = 2`, `β = 1` the constant state is an
eigenvector although `ds < 2` fails, so the iff is false at `N = 1`. -/
theorem eigen_iff_fails_at_N_one :
    ¬ ((∃ c : ℂ, temporalTransfer 1 2 2 (show (0 : ℝ) ≤ 1 by norm_num) (unitState 1 2 2) =
        c • unitState 1 2 2) ↔ 2 < 2) := by
  have := WilsonTransferL2Real.gaugeGroup_one_subsingleton
  intro h
  have hlt := h.mp (temporalTransfer_unitState_eigen_of_subsingleton _)
  omega

/-- At `N = 0` every plaquette contributes `1`, so the spatial action is the plaquette count. -/
theorem spatialAction_N_zero (U : Slice 0 ds L) :
    spatialAction U = ((torusPlaquettes ds L).card : ℝ) := by
  unfold spatialAction
  rw [wilsonGibbsAction_eq_sum_plaqAction]
  simp only [plaqAction_N_zero, Finset.sum_const, nsmul_eq_mul, mul_one]

/-- **Control for `0 < N` in `temporalTransfer_unitState_ne_smul`**: at `N = 0`, `ds = L = 2`,
`β = 1` some slice has positive spatial action, yet `T_β 1` is a multiple of `1`. -/
theorem not_mem_span_fails_at_N_zero :
    (∃ U₀ : Slice 0 2 2, 0 < spatialAction U₀) ∧
      ∃ c : ℂ, temporalTransfer 0 2 2 (show (0 : ℝ) ≤ 1 by norm_num) (unitState 0 2 2) =
        c • unitState 0 2 2 := by
  have := WilsonTransferL2Real.gaugeGroup_zero_subsingleton
  refine ⟨⟨1, ?_⟩, temporalTransfer_unitState_eigen_of_subsingleton _⟩
  rw [spatialAction_N_zero]
  have hmem := WilsonTransferL2Strict.plaqTuple_mem_torusPlaquettes
    (WilsonFiniteTorusSign.originPlaquette (d := 2) (L := 2) le_rfl)
  exact_mod_cast Finset.card_pos.mpr ⟨_, hmem⟩

/-- **Cross-check with `temporalTransfer_unitState_ne`**: for `SU(2)` at `ds = 1` and `β > 0`
the eigenvalue `kineticMass` is not `1`, since otherwise `T_β 1 = 1`. -/
theorem kineticMass_two_one_ne_one {β : ℝ} (hβ : 0 < β) : kineticMass 2 1 L β ≠ 1 := by
  intro h
  have hT := temporalTransfer_unitState_eq_smul_of_lt_two (N := 2) (L := L)
    (by norm_num : (1 : ℕ) < 2) hβ.le
  rw [h, Complex.ofReal_one, one_smul] at hT
  exact temporalTransfer_unitState_ne 1 L hβ hT

end Controls

/-! ## Concrete instances, type checks and kernel guards -/

#check @kineticMass
#check @integral_temporalKernel_kinetic_indep
#check @temporalTransfer_unitState_eq_smul_of_lt_two
#check @exists_spatialAction_pos
#check @temporalTransfer_unitState_ne_smul
#check @temporalTransfer_unitState_eigen_iff

-- `SU(2)` on the circle `ZMod 3` (`ds = 1`), `β = 1`: an eigenvector, with eigenvalue the
-- kinetic mass, which is `(∫_{SU(2)} exp(ntr g - 1) dg)^3`.
example : temporalTransfer 2 1 3 (show (0 : ℝ) ≤ 1 by norm_num) (unitState 2 1 3) =
    (kineticMass 2 1 3 1 : ℂ) • unitState 2 1 3 :=
  temporalTransfer_unitState_eq_smul_of_lt_two (by norm_num) _

example : kineticMass 2 1 3 1 =
    (∫ g, Real.exp (1 * (normalizedTrace g - 1)) ∂suHaar 2) ^ 3 := by
  rw [kineticMass_eq_pow]
  norm_num

-- `ds = 0`: no links, the kinetic mass is `1`, and `T_β 1 = 1`.
example (β : ℝ) : kineticMass 3 0 2 β = 1 := by
  rw [kineticMass_eq_pow]
  simp

example : temporalTransfer 3 0 2 (show (0 : ℝ) ≤ 5 by norm_num) (unitState 3 0 2) =
    unitState 3 0 2 := by
  rw [temporalTransfer_unitState_eq_smul_of_lt_two (by norm_num), kineticMass_eq_pow]
  simp

-- At `ds = 1` no slice has positive action, so `exists_spatialAction_pos` needs `2 ≤ ds`.
example : ¬ ∃ U₀ : Slice 2 1 2, 0 < spatialAction U₀ := by
  rintro ⟨U₀, hU₀⟩
  rw [spatialAction_eq_zero_of_lt_two (by norm_num)] at hU₀
  exact lt_irrefl 0 hU₀

-- `SU(2)` on the square torus `(ZMod 2)^2`, `β = 1`: not an eigenvector.
example (c : ℂ) : temporalTransfer 2 2 2 (show (0 : ℝ) ≤ 1 by norm_num) (unitState 2 2 2) ≠
    c • unitState 2 2 2 :=
  temporalTransfer_unitState_ne_smul (by norm_num) (by norm_num)
    (exists_spatialAction_pos le_rfl le_rfl le_rfl) c

-- `SU(3)` on `(ZMod 4)^3`, `β = 1/2`: the decision reads `false`.
example : ¬ ∃ c : ℂ, temporalTransfer 3 3 4 (show (0 : ℝ) ≤ 1 / 2 by norm_num)
    (unitState 3 3 4) = c • unitState 3 3 4 := by
  rw [temporalTransfer_unitState_eigen_iff (by norm_num) (by norm_num) (by norm_num :
    (0 : ℝ) < 1 / 2)]
  omega

assert_no_sorry integral_kineticWeight
assert_no_sorry kineticMass_eq_pow
assert_no_sorry kineticMass_pos
assert_no_sorry kineticMass_le_one
assert_no_sorry temporalTransfer_unitState_eq_smul_of_spatialAction_eq
assert_no_sorry temporalTransfer_unitState_eq_smul_of_lt_two
assert_no_sorry exists_spatialAction_pos
assert_no_sorry temporalTransfer_unitState_ne_smul
assert_no_sorry temporalTransfer_unitState_not_mem_span
assert_no_sorry temporalTransfer_unitState_eigen_iff
assert_no_sorry temporalTransfer_hasEigenvector_unitState_iff
assert_no_sorry eigen_iff_fails_at_zero_coupling
assert_no_sorry eigen_iff_fails_at_N_one
assert_no_sorry not_mem_span_fails_at_N_zero
assert_no_sorry kineticMass_two_one_ne_one

assert_pure_kernel kineticWeight
assert_pure_kernel halfWeight
assert_pure_kernel kineticMass
assert_pure_kernel unitResponse
assert_pure_kernel unitResponse_eq_re_applyFn
assert_pure_kernel halfWeight_pos
assert_pure_kernel kineticWeight_pos
assert_pure_kernel halfWeight_le_one
assert_pure_kernel continuous_halfWeight
assert_pure_kernel continuous_kineticWeight
assert_pure_kernel integrable_of_continuous
assert_pure_kernel continuous_temporalKernel_right
assert_pure_kernel integrable_temporalKernel_right
assert_pure_kernel integrable_const_mul_kineticWeight
assert_pure_kernel spatialAction_const_of_subsingleton
assert_pure_kernel temporalKernel_eq_halfWeight_mul
assert_pure_kernel integral_kineticWeight
assert_pure_kernel integral_temporalKernel_kinetic_indep
assert_pure_kernel kineticMass_eq_pow
assert_pure_kernel kineticMass_pos
assert_pure_kernel kineticMass_le_one
assert_pure_kernel applyFn_unitState
assert_pure_kernel temporalTransfer_unitState_coeFn
assert_pure_kernel continuous_unitResponse
assert_pure_kernel unitResponse_of_spatialAction_eq
assert_pure_kernel temporalTransfer_unitState_eq_smul_of_spatialAction_eq
assert_pure_kernel spatialAction_eq_zero_of_lt_two
assert_pure_kernel temporalTransfer_unitState_eq_smul_of_lt_two
assert_pure_kernel exists_spatialAction_pos
assert_pure_kernel spatialAction_one
assert_pure_kernel unitResponse_le_halfWeight_mul
assert_pure_kernel lt_unitResponse_one
assert_pure_kernel temporalTransfer_unitState_ne_smul
assert_pure_kernel temporalTransfer_unitState_not_mem_span
assert_pure_kernel unitState_ne_zero
assert_pure_kernel temporalTransfer_unitState_eigen_iff
assert_pure_kernel temporalTransfer_hasEigenvector_unitState_iff
assert_pure_kernel temporalTransfer_zero_unitState
assert_pure_kernel eigen_iff_fails_at_zero_coupling
assert_pure_kernel temporalTransfer_unitState_eigen_of_subsingleton
assert_pure_kernel eigen_iff_fails_at_N_one
assert_pure_kernel spatialAction_N_zero
assert_pure_kernel not_mem_span_fails_at_N_zero
assert_pure_kernel kineticMass_two_one_ne_one

#print axioms integral_temporalKernel_kinetic_indep
#print axioms kineticMass_eq_pow
#print axioms temporalTransfer_unitState_eq_smul_of_lt_two
#print axioms exists_spatialAction_pos
#print axioms temporalTransfer_unitState_ne_smul
#print axioms temporalTransfer_unitState_not_mem_span
#print axioms temporalTransfer_unitState_eigen_iff
#print axioms temporalTransfer_hasEigenvector_unitState_iff
#print axioms eigen_iff_fails_at_zero_coupling
#print axioms eigen_iff_fails_at_N_one
#print axioms not_mem_span_fails_at_N_zero
#print axioms kineticMass_two_one_ne_one

end PhysProof.WilsonTemporalConstantState
