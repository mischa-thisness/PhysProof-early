/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Analysis.UnboundedOperator.BorelPVM
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Util.AssertNoSorry

/-!
# BorelPVM Consolidation Bridges, Diagonal Spectral Inequalities & Semigroup Bounds

This module provides pure-kernel consolidation lemmas bridging the legacy
all-sets `ProjectionValuedMeasure` interface to `BorelPVM` and establishing
the core diagonal spectral calculus inequalities used by bounded and
semibounded self-adjoint operators:

1. **Borel-restriction functoriality (`ProjectionValuedMeasure → BorelPVM`)**:
   Every legacy `E : ProjectionValuedMeasure H` restricts canonically via
   `E.toBorelPVM` with identical `scalarPVMMeasureB = scalarPVMMeasure` (as
   measures on `ℝ`), identical `offDiagComplexMeasureB = offDiagComplexMeasure`
   on every measurable set (and as `MeasureTheory.ComplexMeasure ℝ`), identical
   `offDiagIntegralB = offDiagIntegral` for every symbol `f : ℝ → ℂ`, and
   definitional `stepApprox` compatibility, plus identity/composition laws for
   `BorelPVM.pushforward`.

2. **Diagonal reduction alias (`offDiagIntegralB_diag`)**:
   Delegates directly to `BorelPVM.offDiagIntegralB_self`
   (`PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean`) and adds
   real/imaginary extraction lemmas (`offDiagIntegralB_ofReal_diag`,
   `re_offDiagIntegralB_ofReal_diag`, `im_offDiagIntegralB_ofReal_diag`).

3. **Real Borel spectral positivity, monotonicity & norm bounds**:
   Real-valued symbols yield real diagonal spectral expectations (`im = 0`),
   preserve non-negativity and pointwise order almost everywhere with respect to
   `scalarPVMMeasureB E ψ`, and satisfy `‖offDiagIntegralB E f ψ ψ‖ ≤ C * ‖ψ‖ ^ 2`
   whenever `‖f λ‖ ≤ C` almost everywhere.

4. **Laplace-symbol contraction and positive-sector decay**:
   For `BorelPVM`s supported on `[0, ∞)` (`E(Iio 0) = 0`) and `0 ≤ t`,
   `‖offDiagIntegralB E (fun λ => (Real.exp (-t * λ) : ℂ)) ψ ψ‖ ≤ ‖ψ‖ ^ 2`,
   refining on `[Δ, ∞)`-supported `BorelPVM`s to exponential decay
   `≤ Real.exp (-t * Δ) * ‖ψ‖ ^ 2`. When `0 < Δ`, `SupportedOnIci E Δ` applies
   to spectral resolutions restricted to a vacuum-subtracted / positive-energy
   sector `(Ω)⊥`, since any zero-energy vacuum state carries spectral support at `0`.
-/

set_option autoImplicit false
/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* `offDiagIntegralB_diag` has the same statement as the existing
  `BorelPVM.offDiagIntegralB_self` (`BorelGradeCalculus.lean`); it is a second name for a
  known fact, not a new result.
* The "heat-kernel contraction and mass-gap decay" bound is an inequality on
  `offDiagIntegralB E (exp(-t·)) ψ ψ`. No operator `H` and no `exp(-tH)` is constructed
  here, and the hypothesis `SupportedOnIci E Δ` with `Δ > 0` excludes a zero-energy vacuum.
* Update (2026-11-12): Replaced the duplicate bodies of `offDiagIntegralB_diag` and
  `diracBorelPVM` with 1-line delegations to `BorelPVM.offDiagIntegralB_self`
  (`BorelGradeCalculus.lean`) and `BorelPVM.dirac` (`SpectralUniqueness.lean`), and made the
  vacuum-subtracted / positive-energy sector scope explicit in the `SupportedOnIci` and
  Laplace-decay docstrings.
-/

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## Part I: Borel-Restriction Functoriality (`ProjectionValuedMeasure → BorelPVM`) -/

/-- Restricting an all-sets `ProjectionValuedMeasure` to `BorelPVM` produces the
exact same diagonal Borel measure `scalarPVMMeasure` on `ℝ`. -/
theorem ProjectionValuedMeasure.toBorelPVM_scalarPVMMeasureB
    (E : ProjectionValuedMeasure H) (x : H) :
    BorelPVM.scalarPVMMeasureB E.toBorelPVM x =
      ProjectionValuedMeasure.scalarPVMMeasure E x := by
  refine MeasureTheory.Measure.ext fun S hS => ?_
  rw [BorelPVM.scalarPVMMeasureB_apply _ x S hS,
    ProjectionValuedMeasure.scalarPVMMeasure_apply E x S hS]
  rfl

/-- On every measurable set `S`, the Borel off-diagonal complex measure of
`E.toBorelPVM` agrees with `ProjectionValuedMeasure.offDiagComplexMeasure E`. -/
theorem ProjectionValuedMeasure.toBorelPVM_offDiagComplexMeasureB_apply
    (E : ProjectionValuedMeasure H) (x y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    BorelPVM.offDiagComplexMeasureB E.toBorelPVM x y S =
      ProjectionValuedMeasure.offDiagComplexMeasure E x y S := by
  rw [BorelPVM.offDiagComplexMeasureB_apply _ x y hS,
    ProjectionValuedMeasure.offDiagComplexMeasure_apply E x y hS]
  rfl

/-- Restricting an all-sets `ProjectionValuedMeasure` to `BorelPVM` produces the
exact same `MeasureTheory.ComplexMeasure ℝ` globally (`VectorMeasure.ext`). -/
theorem ProjectionValuedMeasure.toBorelPVM_offDiagComplexMeasureB
    (E : ProjectionValuedMeasure H) (x y : H) :
    BorelPVM.offDiagComplexMeasureB E.toBorelPVM x y =
      ProjectionValuedMeasure.offDiagComplexMeasure E x y := by
  ext S hS
  exact E.toBorelPVM_offDiagComplexMeasureB_apply x y hS

/-- Restricting an all-sets `ProjectionValuedMeasure` to `BorelPVM` preserves
the polarized off-diagonal spectral integral for every symbol `f : ℝ → ℂ`. -/
theorem ProjectionValuedMeasure.toBorelPVM_offDiagIntegralB
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    BorelPVM.offDiagIntegralB E.toBorelPVM f x y =
      ProjectionValuedMeasure.offDiagIntegral E f x y := by
  simp only [BorelPVM.offDiagIntegralB, ProjectionValuedMeasure.offDiagIntegral,
    E.toBorelPVM_scalarPVMMeasureB]

/-- Restricting an all-sets `ProjectionValuedMeasure` to `BorelPVM` preserves
the dyadic step approximation `stepApprox` definitionally. -/
@[simp]
theorem ProjectionValuedMeasure.toBorelPVM_stepApprox
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n : ℕ) :
    BorelPVM.stepApprox E.toBorelPVM f n =
      ProjectionValuedMeasure.stepApprox E f n := rfl

namespace BorelPVM

/-- Pushing forward a `BorelPVM` along the identity map is the identity. -/
@[simp]
theorem pushforward_id (E : BorelPVM H) :
    E.pushforward id measurable_id = E := by
  cases E
  rfl

/-- Contravariant preimage composition law for `BorelPVM.pushforward`: pushing
forward along `f` and then along `g` equals pushing forward along `g ∘ f`. -/
theorem pushforward_comp (E : BorelPVM H) {f g : ℝ → ℝ}
    (hf : Measurable f) (hg : Measurable g) :
    (E.pushforward f hf).pushforward g hg =
      E.pushforward (g ∘ f) (hg.comp hf) := rfl

/-! ## Part II: Diagonal Reduction of `offDiagIntegralB` -/

/-- **Diagonal collapse of `offDiagIntegralB`** (alias delegating directly to
`BorelPVM.offDiagIntegralB_self` in `BorelGradeCalculus.lean`): on `(ψ, ψ)`, the
four-term polarization formula equals the single diagonal Bochner integral against
`scalarPVMMeasureB E ψ`, with no integrability hypothesis on `f`. -/
theorem offDiagIntegralB_diag (E : BorelPVM H) (f : ℝ → ℂ) (ψ : H) :
    offDiagIntegralB E f ψ ψ = ∫ t, f t ∂(scalarPVMMeasureB E ψ) :=
  offDiagIntegralB_self E f ψ

/-- Real-valued symbols integrate to real diagonal matrix elements in `ℂ`. -/
theorem offDiagIntegralB_ofReal_diag (E : BorelPVM H) (f : ℝ → ℝ) (ψ : H) :
    offDiagIntegralB E (fun t => (f t : ℂ)) ψ ψ =
      ((∫ t, f t ∂(scalarPVMMeasureB E ψ) : ℝ) : ℂ) := by
  rw [offDiagIntegralB_diag, integral_complex_ofReal]

/-- The real part of a real-symbol diagonal spectral integral is the real Bochner
integral against `scalarPVMMeasureB E ψ`. -/
theorem re_offDiagIntegralB_ofReal_diag (E : BorelPVM H) (f : ℝ → ℝ) (ψ : H) :
    (offDiagIntegralB E (fun t => (f t : ℂ)) ψ ψ).re =
      ∫ t, f t ∂(scalarPVMMeasureB E ψ) := by
  rw [offDiagIntegralB_ofReal_diag, Complex.ofReal_re]

/-- The imaginary part of a real-symbol diagonal spectral integral vanishes. -/
theorem im_offDiagIntegralB_ofReal_diag (E : BorelPVM H) (f : ℝ → ℝ) (ψ : H) :
    (offDiagIntegralB E (fun t => (f t : ℂ)) ψ ψ).im = 0 := by
  rw [offDiagIntegralB_ofReal_diag, Complex.ofReal_im]

/-! ## Part III: Real Borel Spectral Positivity, Monotonicity & Norm Bounds -/

/-- Almost-everywhere non-negative real Borel symbols yield non-negative diagonal
spectral expectations. -/
theorem re_offDiagIntegralB_nonneg_of_ae (E : BorelPVM H) {f : ℝ → ℝ} (ψ : H)
    (hf : ∀ᵐ t ∂(scalarPVMMeasureB E ψ), 0 ≤ f t) :
    0 ≤ (offDiagIntegralB E (fun t => (f t : ℂ)) ψ ψ).re := by
  rw [re_offDiagIntegralB_ofReal_diag]
  exact integral_nonneg_of_ae hf

/-- Pointwise non-negative real symbols yield non-negative diagonal spectral expectations. -/
theorem re_offDiagIntegralB_nonneg (E : BorelPVM H) {f : ℝ → ℝ} (ψ : H)
    (hf : ∀ t, 0 ≤ f t) :
    0 ≤ (offDiagIntegralB E (fun t => (f t : ℂ)) ψ ψ).re :=
  re_offDiagIntegralB_nonneg_of_ae E ψ (Filter.Eventually.of_forall hf)

/-- **Monotonicity of real Borel spectral integrals**: if `f ≤ g` almost
everywhere with respect to `scalarPVMMeasureB E ψ`, their diagonal spectral
expectations preserve the inequality. -/
theorem re_offDiagIntegralB_mono_ae (E : BorelPVM H) {f g : ℝ → ℝ} (ψ : H)
    (hf : Integrable f (scalarPVMMeasureB E ψ))
    (hg : Integrable g (scalarPVMMeasureB E ψ))
    (hfg : f ≤ᵐ[scalarPVMMeasureB E ψ] g) :
    (offDiagIntegralB E (fun t => (f t : ℂ)) ψ ψ).re ≤
      (offDiagIntegralB E (fun t => (g t : ℂ)) ψ ψ).re := by
  rw [re_offDiagIntegralB_ofReal_diag, re_offDiagIntegralB_ofReal_diag]
  exact integral_mono_ae hf hg hfg

/-- Bounded-measurable real Borel monotonicity without explicit integrability premises. -/
theorem re_offDiagIntegralB_mono_of_bounded (E : BorelPVM H) {f g : ℝ → ℝ}
    {Cf Cg : ℝ} (ψ : H)
    (hf_meas : Measurable f) (hg_meas : Measurable g)
    (hf_bdd : ∀ t, |f t| ≤ Cf) (hg_bdd : ∀ t, |g t| ≤ Cg)
    (hfg : ∀ᵐ t ∂(scalarPVMMeasureB E ψ), f t ≤ g t) :
    (offDiagIntegralB E (fun t => (f t : ℂ)) ψ ψ).re ≤
      (offDiagIntegralB E (fun t => (g t : ℂ)) ψ ψ).re := by
  have hf_int : Integrable f (scalarPVMMeasureB E ψ) :=
    (integrable_const Cf).mono' hf_meas.aestronglyMeasurable
      (Filter.Eventually.of_forall hf_bdd)
  have hg_int : Integrable g (scalarPVMMeasureB E ψ) :=
    (integrable_const Cg).mono' hg_meas.aestronglyMeasurable
      (Filter.Eventually.of_forall hg_bdd)
  exact re_offDiagIntegralB_mono_ae E ψ hf_int hg_int hfg

-- `scalarPVMMeasureB_real_univ` (real mass of `scalarPVMMeasureB E ψ` on `Set.univ` is
-- `‖ψ‖ ^ 2`) is `BorelPVM.scalarPVMMeasureB_real_univ` from `BorelGradeCalculus`. This
-- file carried a second declaration of the same name and statement; it was removed at
-- integration (2026-11-12) because the proof atlas requires unique declaration names.

/-- **Diagonal norm bound under essential spectral bound**: if `‖f λ‖ ≤ C` almost
everywhere with respect to `scalarPVMMeasureB E ψ`, then
`‖offDiagIntegralB E f ψ ψ‖ ≤ C * ‖ψ‖ ^ 2`. -/
theorem norm_offDiagIntegralB_diag_le_of_ae (E : BorelPVM H) {f : ℝ → ℂ}
    {C : ℝ} (ψ : H)
    (hC : ∀ᵐ t ∂(scalarPVMMeasureB E ψ), ‖f t‖ ≤ C) :
    ‖offDiagIntegralB E f ψ ψ‖ ≤ C * ‖ψ‖ ^ 2 := by
  rw [offDiagIntegralB_diag, ← scalarPVMMeasureB_real_univ E ψ]
  exact norm_integral_le_of_norm_le_const hC

/-- Uniform bounded-symbol diagonal contraction bound: if `‖f λ‖ ≤ C` on all of `ℝ`,
then `‖offDiagIntegralB E f ψ ψ‖ ≤ C * ‖ψ‖ ^ 2`. -/
theorem norm_offDiagIntegralB_diag_le (E : BorelPVM H) {f : ℝ → ℂ}
    {C : ℝ} (ψ : H) (hC : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagIntegralB E f ψ ψ‖ ≤ C * ‖ψ‖ ^ 2 :=
  norm_offDiagIntegralB_diag_le_of_ae E ψ (Filter.Eventually.of_forall hC)

/-! ## Part IV: Semibounded Support `[c, ∞)` and Laplace-Symbol Bounds -/

/-- A `BorelPVM` is spectrally supported in `[c, ∞)` when its projection onto
`(-∞, c)` vanishes. Note: for `0 < c`, `SupportedOnIci E c` holds on a
vacuum-subtracted / positive-energy subspace `(Ω)⊥` rather than on a full QFT
Hilbert space carrying a zero-energy vacuum state (which has spectral weight at `0`). -/
def SupportedOnIci (E : BorelPVM H) (c : ℝ) : Prop :=
  E.proj (Set.Iio c) measurableSet_Iio = OrthogonalProjection.zero

/-- Non-negative spectral support `[0, ∞)` (`E((-∞, 0)) = 0`), the spectral
positivity condition of a physical Hamiltonian `H ≥ 0` (admitting zero-energy states). -/
def SupportedOnNonneg (E : BorelPVM H) : Prop :=
  SupportedOnIci E 0

theorem scalarPVMMeasureB_Iio_eq_zero {E : BorelPVM H} {c : ℝ}
    (hE : SupportedOnIci E c) (ψ : H) :
    scalarPVMMeasureB E ψ (Set.Iio c) = 0 := by
  rw [scalarPVMMeasureB_apply E ψ (Set.Iio c) measurableSet_Iio, hE]
  simp [OrthogonalProjection.zero]

/-- Under `SupportedOnIci E c`, `c ≤ λ` holds almost everywhere with respect to
every state's scalar spectral measure `scalarPVMMeasureB E ψ`. -/
theorem ae_le_of_supportedOnIci {E : BorelPVM H} {c : ℝ}
    (hE : SupportedOnIci E c) (ψ : H) :
    ∀ᵐ t ∂(scalarPVMMeasureB E ψ), c ≤ t := by
  rw [ae_iff]
  have hset : {t : ℝ | ¬ c ≤ t} = Set.Iio c := by
    ext t
    simp [not_le]
  rw [hset]
  exact scalarPVMMeasureB_Iio_eq_zero hE ψ

/-- **Positive-sector Laplace-symbol decay bound**: for a `BorelPVM` supported in
`[Δ, ∞)` (for `0 < Δ`, a spectral resolution on a vacuum-subtracted / positive-energy
sector, since any zero-energy vacuum state sits at `0 ∉ [Δ, ∞)`) and Euclidean time
`0 ≤ t`,
`‖offDiagIntegralB E (fun λ => (Real.exp (-t * λ) : ℂ)) ψ ψ‖ ≤ Real.exp (-t * Δ) * ‖ψ‖ ^ 2`. -/
theorem norm_offDiagIntegralB_laplace_le_of_supportedOnIci
    {E : BorelPVM H} {Δ t : ℝ} (hE : SupportedOnIci E Δ) (ht : 0 ≤ t) (ψ : H) :
    ‖offDiagIntegralB E (fun s => (Real.exp (-t * s) : ℂ)) ψ ψ‖ ≤
      Real.exp (-t * Δ) * ‖ψ‖ ^ 2 := by
  apply norm_offDiagIntegralB_diag_le_of_ae E ψ
  filter_upwards [ae_le_of_supportedOnIci hE ψ] with s hs
  rw [Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le]
  exact Real.exp_le_exp.mpr (by nlinarith)

/-- Alias for `norm_offDiagIntegralB_laplace_le_of_supportedOnIci` naming the
symbol `exp (-t * ·)` explicitly; for `0 < Δ`, `SupportedOnIci E Δ` applies to
vectors in a vacuum-subtracted / positive-energy sector. -/
theorem norm_offDiagIntegralB_exp_neg_mul_le
    {E : BorelPVM H} {Δ t : ℝ} (hE : SupportedOnIci E Δ) (ht : 0 ≤ t) (ψ : H) :
    ‖offDiagIntegralB E (fun s => (Real.exp (-t * s) : ℂ)) ψ ψ‖ ≤
      Real.exp (-t * Δ) * ‖ψ‖ ^ 2 :=
  norm_offDiagIntegralB_laplace_le_of_supportedOnIci hE ht ψ

/-- **Laplace-symbol contraction bound on `[0, ∞)`**: for a non-negatively
supported `BorelPVM` (`SupportedOnNonneg E`) and `0 ≤ t`,
`‖offDiagIntegralB E (fun λ => (Real.exp (-t * λ) : ℂ)) ψ ψ‖ ≤ ‖ψ‖ ^ 2`. -/
theorem norm_offDiagIntegralB_laplace_le
    {E : BorelPVM H} {t : ℝ} (hE : SupportedOnNonneg E) (ht : 0 ≤ t) (ψ : H) :
    ‖offDiagIntegralB E (fun s => (Real.exp (-t * s) : ℂ)) ψ ψ‖ ≤ ‖ψ‖ ^ 2 := by
  simpa using norm_offDiagIntegralB_laplace_le_of_supportedOnIci hE ht ψ

/-- Two-sided real expectation bounds for `offDiagIntegralB E (exp (-t ·)) ψ ψ` on
`[0, ∞)`-supported `BorelPVM`s at `0 ≤ t`. -/
theorem re_offDiagIntegralB_laplace_bounds
    {E : BorelPVM H} {t : ℝ} (hE : SupportedOnNonneg E) (ht : 0 ≤ t) (ψ : H) :
    0 ≤ (offDiagIntegralB E (fun s => (Real.exp (-t * s) : ℂ)) ψ ψ).re ∧
      (offDiagIntegralB E (fun s => (Real.exp (-t * s) : ℂ)) ψ ψ).re ≤ ‖ψ‖ ^ 2 := by
  refine ⟨re_offDiagIntegralB_nonneg E ψ (fun s => (Real.exp_pos _).le), ?_⟩
  exact (Complex.re_le_norm _).trans (norm_offDiagIntegralB_laplace_le hE ht ψ)

/-! ## Part V: Concrete Point-Spectrum `BorelPVM` Witness & Non-Vacuity Probes -/

/-- Atomic / point-spectrum `BorelPVM` concentrated at a single eigenvalue `s₀ : ℝ`,
delegating directly to the canonical `BorelPVM.dirac` in
`PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean`. -/
def diracBorelPVM (s₀ : ℝ) : BorelPVM H :=
  BorelPVM.dirac s₀

theorem diracBorelPVM_supportedOnIci {c s₀ : ℝ} (hc : c ≤ s₀) :
    SupportedOnIci (diracBorelPVM (H := H) s₀) c := by
  unfold SupportedOnIci diracBorelPVM BorelPVM.dirac
  have hnot : s₀ ∉ Set.Iio c := not_lt.mpr hc
  simp [hnot]

theorem diracBorelPVM_supportedOnNonneg {s₀ : ℝ} (hs₀ : 0 ≤ s₀) :
    SupportedOnNonneg (diracBorelPVM (H := H) s₀) :=
  diracBorelPVM_supportedOnIci hs₀

-- Concrete inhabited witness on H = ℂ at energy s₀ = 1, Euclidean time t = 2:
example :
    SupportedOnNonneg (diracBorelPVM (H := ℂ) 1) ∧
    ‖offDiagIntegralB (diracBorelPVM (H := ℂ) 1)
      (fun s => (Real.exp (-2 * s) : ℂ)) (1 : ℂ) (1 : ℂ)‖ ≤ ‖(1 : ℂ)‖ ^ 2 ∧
    ‖offDiagIntegralB (diracBorelPVM (H := ℂ) 1)
      (fun s => (Real.exp (-2 * s) : ℂ)) (1 : ℂ) (1 : ℂ)‖ ≤
        Real.exp (-2 * 1) * ‖(1 : ℂ)‖ ^ 2 := by
  refine ⟨diracBorelPVM_supportedOnNonneg (by norm_num),
    norm_offDiagIntegralB_laplace_le
      (diracBorelPVM_supportedOnNonneg (by norm_num)) (by norm_num) (1 : ℂ),
    norm_offDiagIntegralB_laplace_le_of_supportedOnIci
      (diracBorelPVM_supportedOnIci (le_refl 1)) (by norm_num) (1 : ℂ)⟩

end BorelPVM

#check @ProjectionValuedMeasure.toBorelPVM_scalarPVMMeasureB
#check @ProjectionValuedMeasure.toBorelPVM_offDiagComplexMeasureB
#check @ProjectionValuedMeasure.toBorelPVM_offDiagIntegralB
#check @ProjectionValuedMeasure.toBorelPVM_stepApprox
#check @BorelPVM.offDiagIntegralB_diag
#check @BorelPVM.re_offDiagIntegralB_mono_of_bounded
#check @BorelPVM.norm_offDiagIntegralB_diag_le
#check @BorelPVM.norm_offDiagIntegralB_laplace_le
#check @BorelPVM.norm_offDiagIntegralB_laplace_le_of_supportedOnIci
#check @BorelPVM.diracBorelPVM

assert_no_sorry ProjectionValuedMeasure.toBorelPVM_scalarPVMMeasureB
assert_pure_kernel ProjectionValuedMeasure.toBorelPVM_scalarPVMMeasureB
assert_no_sorry ProjectionValuedMeasure.toBorelPVM_offDiagComplexMeasureB_apply
assert_pure_kernel ProjectionValuedMeasure.toBorelPVM_offDiagComplexMeasureB_apply
assert_no_sorry ProjectionValuedMeasure.toBorelPVM_offDiagComplexMeasureB
assert_pure_kernel ProjectionValuedMeasure.toBorelPVM_offDiagComplexMeasureB
assert_no_sorry ProjectionValuedMeasure.toBorelPVM_offDiagIntegralB
assert_pure_kernel ProjectionValuedMeasure.toBorelPVM_offDiagIntegralB
assert_no_sorry ProjectionValuedMeasure.toBorelPVM_stepApprox
assert_pure_kernel ProjectionValuedMeasure.toBorelPVM_stepApprox
assert_no_sorry BorelPVM.pushforward_id
assert_pure_kernel BorelPVM.pushforward_id
assert_no_sorry BorelPVM.pushforward_comp
assert_pure_kernel BorelPVM.pushforward_comp
assert_no_sorry BorelPVM.offDiagIntegralB_diag
assert_pure_kernel BorelPVM.offDiagIntegralB_diag
assert_no_sorry BorelPVM.offDiagIntegralB_ofReal_diag
assert_pure_kernel BorelPVM.offDiagIntegralB_ofReal_diag
assert_no_sorry BorelPVM.re_offDiagIntegralB_ofReal_diag
assert_pure_kernel BorelPVM.re_offDiagIntegralB_ofReal_diag
assert_no_sorry BorelPVM.im_offDiagIntegralB_ofReal_diag
assert_pure_kernel BorelPVM.im_offDiagIntegralB_ofReal_diag
assert_no_sorry BorelPVM.re_offDiagIntegralB_nonneg_of_ae
assert_pure_kernel BorelPVM.re_offDiagIntegralB_nonneg_of_ae
assert_no_sorry BorelPVM.re_offDiagIntegralB_nonneg
assert_pure_kernel BorelPVM.re_offDiagIntegralB_nonneg
assert_no_sorry BorelPVM.re_offDiagIntegralB_mono_ae
assert_pure_kernel BorelPVM.re_offDiagIntegralB_mono_ae
assert_no_sorry BorelPVM.re_offDiagIntegralB_mono_of_bounded
assert_pure_kernel BorelPVM.re_offDiagIntegralB_mono_of_bounded
assert_no_sorry BorelPVM.norm_offDiagIntegralB_diag_le_of_ae
assert_pure_kernel BorelPVM.norm_offDiagIntegralB_diag_le_of_ae
assert_no_sorry BorelPVM.norm_offDiagIntegralB_diag_le
assert_pure_kernel BorelPVM.norm_offDiagIntegralB_diag_le
assert_no_sorry BorelPVM.scalarPVMMeasureB_Iio_eq_zero
assert_pure_kernel BorelPVM.scalarPVMMeasureB_Iio_eq_zero
assert_no_sorry BorelPVM.ae_le_of_supportedOnIci
assert_pure_kernel BorelPVM.ae_le_of_supportedOnIci
assert_no_sorry BorelPVM.norm_offDiagIntegralB_laplace_le_of_supportedOnIci
assert_pure_kernel BorelPVM.norm_offDiagIntegralB_laplace_le_of_supportedOnIci
assert_no_sorry BorelPVM.norm_offDiagIntegralB_exp_neg_mul_le
assert_pure_kernel BorelPVM.norm_offDiagIntegralB_exp_neg_mul_le
assert_no_sorry BorelPVM.norm_offDiagIntegralB_laplace_le
assert_pure_kernel BorelPVM.norm_offDiagIntegralB_laplace_le
assert_no_sorry BorelPVM.re_offDiagIntegralB_laplace_bounds
assert_pure_kernel BorelPVM.re_offDiagIntegralB_laplace_bounds
assert_no_sorry BorelPVM.diracBorelPVM
assert_pure_kernel BorelPVM.diracBorelPVM
assert_no_sorry BorelPVM.diracBorelPVM_supportedOnIci
assert_pure_kernel BorelPVM.diracBorelPVM_supportedOnIci
assert_no_sorry BorelPVM.diracBorelPVM_supportedOnNonneg
assert_pure_kernel BorelPVM.diracBorelPVM_supportedOnNonneg

end PhysProof
end
