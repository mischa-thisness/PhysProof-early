import PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization
import PhysProof.Physics.QFT.Axioms.SchwartzYukawaControl
import PhysProof.Physics.QFT.FreeField.FockAntiunitaryTranslations
import PhysProof.Physics.QFT.FreeField.FockWeakMixing
import PhysProof.Physics.QFT.FreeField.FreeScalarTranslationSpectrum
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import PhysProof.Util.AssertPureKernel

/-!
# The free massive scalar realizes the Euclidean Yukawa two-point function at mass `2πm`

`SchwartzMassiveControl.lean` states the repaired OS-to-Wightman specification
`SchwartzOSReconstructionWithMassGapSpec`, whose conclusion asks for a nontrivial
`WightmanTheory` with a mass gap and a `SchwartzTwoPointTie T qft` to the Euclidean input `T`.
`SchwartzYukawaControl.lean` built the Euclidean input `yukawaSchwartzTwoPoint M` (momentum
multiplier `((2π)²‖ξ‖² + M²)⁻¹`) and proved `SchwartzOSMassGapHypotheses` for it, but no tie
had been realized against any `WightmanTheory`. This module realizes one, on the repo's own
free scalar theory `WightmanTie.freeWightman m hm` (pure kernel, no project axiom):

* `freeScalar_schwartzTwoPointTie`:
  `SchwartzTwoPointTie (yukawaSchwartzTwoPoint (2πm) _) (freeWightman m hm)`.
* `freeWightman_euclidean_massGap`: `∃ T, SchwartzOSMassGapHypotheses T (2πm) ∧
  SchwartzTwoPointTie T (freeWightman m hm)`.
* `freeWightman_reconstruction_instance`: at `T = yukawaSchwartzTwoPoint (2πm) _` the hypotheses
  of `SchwartzOSReconstructionWithMassGapSpec Unit` hold and its conclusion holds, witnessed by
  `freeWightman m hm` itself (`isNontrivial`, `hasMassGap (2πm)`, the tie).
* `zeroFieldTheory_schwartzTwoPointTie`, `zeroFieldTheory_euclidean_massGap` (scope control): the
  same tie, and the same existential mass-gap form, hold for the theory with every field zero,
  which is not nontrivial. The tie fixes the vacuum and the Hamiltonian, not the fields.
* `not_schwartzTwoPointTie_yukawa_of_lt` (negative control): for `0 < M < 2πm` no map `R` at
  all ties `yukawaSchwartzTwoPoint M` to `freeWightman m hm`. In particular the mass parameter
  fails (`not_schwartzTwoPointTie_yukawa_mass_parameter`). A tie vector is orthogonal to the
  vacuum, so its energy lies in `[2πm, ∞)` and its heat matrix element decays at least at rate
  `2πm` (`heat_re_le`); the Yukawa function at mass `M` keeps weight `e^{-M'τ}` on the momenta
  with `ω_M < M'` (`yukawaForm_heat_ge`).

## The three hinges

1. **One-particle energy distribution** (`scalarPVMMeasureB_oneParticle`). For `w ∈ L²(dΩ_m)` the
   scalar spectral measure of the theory's energy PVM at the one-particle vector `Ψ_w` is
   `|w|² dΩ_m` pushed forward along `p ↦ 2π ω_p`. The proof never opens the direct-sum and
   compression construction of the PVM. It compares characteristic functions: the spectral
   exponential is already the second-quantized phase (`coordinate_expOp_eq_translation`), so
   `⟨Ψ_w, e^{itH} Ψ_w⟩ = ∫ e^{2πi t ω_p} |w|² dΩ_m`, and `Measure.ext_of_charFun` identifies the
   two finite measures. Polarization gives every off-diagonal spectral integral between
   one-particle vectors (`offDiagIntegralB_oneParticle`).
2. **The mass is `2πm`** (`yukawaDispersion_two_pi_mul`). `ω_{2πm}(ξ) = 2π ω_m(ξ)`, the Fock
   one-particle energy. Mathlib's `2π` Fourier normalization puts the free theory's sharp gap at
   `2πm` (`freeWightman_hasMassGap_iff`), and the Yukawa mass that matches it is `2πm`, not `m`.
3. **The Gram integral is real** (`laplacePairing_eq_ofReal_yukawaForm`). For real test
   functions `ℒ f (-ξ) = conj (ℒ f ξ)` (`yukawaLaplaceMode_neg`), so the imaginary part of the
   complex Laplace pairing cancels under `ξ ↦ -ξ`.

The tie's map is `R f = Ψ[(2π)^{-1/2} ℒ_{2πm} f]` (`yukawaFockVector`), with
`ℒ_M f (ξ) = ∫ e^{-ω_M(ξ)|t|} ψ_f(ξ, t) dt` the spatial-momentum Laplace mode of
`SchwartzYukawaControl.lean`.

## Scope (read before citing)

* `SchwartzTwoPointTie T qft` constrains only `qft.vacuum` and `qft.spectralMeasureH` and an
  existentially chosen map `R`. It does not mention `qft.fieldMap`. The map `R` here is built
  from the Laplace modes of the test functions, not from the theory's fields, so this module
  ties the **vacuum and the Hamiltonian** of `freeWightman` to the Yukawa input. It does not show
  that the Wightman fields of `freeWightman`, Wick-rotated, give `yukawaSchwartzTwoPoint`.
  The blind spot is compiled here, not only stated: `zeroFieldTheory_schwartzTwoPointTie` ties
  the same Yukawa input, with the same map, to `WightmanTie.zeroFieldTheory (freeWightman m hm)`,
  whose fields are all zero and which is proved not nontrivial; `zeroFieldTheory_euclidean_massGap`
  does the same for the existential form. `WightmanTie.free_net_realizes_zero_field` shows the
  same blind spot for net realizations. Only `freeWightman_reconstruction_instance` reaches the
  fields, through its separate `isNontrivial` conjunct, and that conjunct is not tied to `T`.
* The Yukawa mass is pinned only from below: masses `M < 2πm` are refuted, `M = 2πm` is
  realized, and masses `M > 2πm` are neither realized nor refuted here.
* Only the two-point sector (`S₁ = 0`, `S₂`) is tied. Higher Schwinger functions and the
  Wick/Gaussian structure are not constructed or tied.
* `yukawaOneParticle m hm f` is the Laplace-mode vector whenever that mode is square-integrable
  on the mass shell. This is proved for positive-time `f` (`memLp_yukawaLaplaceMode`), the only
  case the tie uses. For other `f` the definition returns `0` by convention when
  square-integrability fails; square-integrability for all Schwartz `f` is not proved here.
* `Reconstruction.lean`'s `Wightman_massGap_implies_OS_massGap` is untouched: its conclusion
  lives in the legacy `OSTheory`, which collapses. No Schwartz-domain restatement of that
  Wightman-to-OS theorem is stated anywhere in the tree. What this module gives is narrower and
  is about one theory, the repo's free scalar theory `freeWightman` (proved `isNontrivial`):
  `freeWightman_reconstruction_instance` is one instance of the OS-to-Wightman specification
  `SchwartzOSReconstructionWithMassGapSpec`, and `freeWightman_euclidean_massGap` has the form a
  Schwartz-domain restatement of `Wightman_massGap_implies_OS_massGap` would conclude for this one
  theory. Neither is a general Wightman-to-OS theorem.
-/

noncomputable section

open MeasureTheory

namespace PhysProof.FreeScalarSchwartzTie

open BoseFockSpace PhysProof.Physics.QFT.Axioms

local notation "𝓢₄" => PhysProof.Physics.QFT.Axioms.SchwartzSpace4

variable (m : ℝ) (hm : 0 < m)

-- Use the underlying L² representative only within this file.
local instance (m : ℝ) (hm : 0 < m) :
    CoeFun (OneParticleSpace m hm) (fun _ => EuclideanSpace ℝ (Fin 3) → ℂ) :=
  Lp.instCoeFun

/-! ## 1. The energy distribution of a one-particle Fock vector -/

/-- The free one-particle energy `2π ω_p`, with `ω_p = √(‖p‖² + m²)`. -/
def oneParticleEnergy (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  2 * Real.pi * onShellEnergy m hm p

theorem continuous_oneParticleEnergy : Continuous (oneParticleEnergy m hm) :=
  continuous_const.mul (onShellEnergy_contDiff m hm).continuous

theorem measurable_oneParticleEnergy : Measurable (oneParticleEnergy m hm) :=
  (continuous_oneParticleEnergy m hm).measurable

theorem oneParticleEnergy_nonneg (p : EuclideanSpace ℝ (Fin 3)) :
    0 ≤ oneParticleEnergy m hm p :=
  mul_nonneg (by positivity) (onShellEnergy_pos m hm p).le

/-- The time-coordinate frequency of the joint momentum PVM is the one-particle energy. -/
theorem frequency_zero_eq :
    ScalarJointSpectralConstruction.frequency m 0 = oneParticleEnergy m hm := by
  funext p
  rw [ScalarJointSpectralConstruction.frequency,
    ← FreeScalarTranslationSpectrum.massShellEmbed_eq m hm]
  rfl

/-- The energy PVM of the free theory's time translations, typed on `ScalarFockSpace`. It is
`(freeWightman m hm).spectralMeasureH.pvm` (`freeWightman_pvm_eq'`). -/
abbrev freeEnergyPVM : BorelPVM (ScalarFockSpace m hm) :=
  (FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0

/-- The free theory's stored energy measure is `freeEnergyPVM`. -/
theorem freeWightman_pvm_eq' :
    (WightmanTie.freeWightman m hm).spectralMeasureH.pvm = freeEnergyPVM m hm :=
  WightmanTie.freeWightman_pvm_eq m hm

/-- The one-particle Fock vector `Ψ_w` of `w ∈ L²(dΩ_m)`. -/
def oneParticleVector (w : OneParticleSpace m hm) : ScalarFockSpace m hm :=
  oneParticleEmbedding (OneParticleSpace m hm) w

theorem inner_oneParticleVector (u v : OneParticleSpace m hm) :
    inner ℂ (oneParticleVector m hm u) (oneParticleVector m hm v) = inner ℂ u v :=
  LinearIsometry.inner_map_map (oneParticleEmbedding (OneParticleSpace m hm)) u v

/-- One-particle vectors are orthogonal to the Fock vacuum. -/
theorem inner_vacuum_oneParticleVector (w : OneParticleSpace m hm) :
    inner ℂ ((WightmanTie.freeWightman m hm).vacuum) (oneParticleVector m hm w) = 0 := by
  have h := FockWeakMixing.vacuum_inner_pureFock_succ (OneParticleSpace m hm) 0 (fun _ => w)
  rw [← oneParticleEmbeddingCLM_apply] at h
  exact h

/-- Pure `L²` computation: the phase expectation is the Fourier transform of `|v|² dΩ_m`. -/
theorem inner_phaseL2_self (v : Lp ℂ 2 (massShellMeasure m hm)) (t : ℝ) :
    inner ℂ v (UnboundedOperator.phaseL2 (μ := massShellMeasure m hm)
      (ScalarJointSpectralConstruction.frequency m 0)
      (ScalarJointSpectralConstruction.measurable_frequency m 0) t v) =
      ∫ p, Complex.exp (Complex.I * ((t * oneParticleEnergy m hm p : ℝ) : ℂ)) *
        ((‖v p‖ ^ 2 : ℝ) : ℂ) ∂(massShellMeasure m hm) := by
  rw [L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [UnboundedOperator.phaseL2_coeFn (μ := massShellMeasure m hm)
    (ScalarJointSpectralConstruction.frequency m 0)
    (ScalarJointSpectralConstruction.measurable_frequency m 0) t v] with p hp
  rw [hp, frequency_zero_eq m hm]
  simp only [UnboundedOperator.phaseSymbol, RCLike.inner_apply]
  rw [mul_assoc, Complex.mul_conj, Complex.normSq_eq_norm_sq, Complex.ofReal_pow]

/-- The spectral exponential on a one-particle vector:
`⟨Ψ_w, e^{itH} Ψ_w⟩ = ∫ e^{2πi t ω_p} |w(p)|² dΩ_m(p)`. -/
theorem inner_oneParticle_expOp (w : OneParticleSpace m hm) (t : ℝ) :
    inner ℂ (oneParticleVector m hm w)
      ((freeEnergyPVM m hm).expOp t (oneParticleVector m hm w)) =
      ∫ p, Complex.exp (Complex.I * ((t * oneParticleEnergy m hm p : ℝ) : ℂ)) *
        ((‖w p‖ ^ 2 : ℝ) : ℂ) ∂(massShellMeasure m hm) := by
  rw [FreeScalarTranslationSpectrum.coordinate_expOp_eq_translation, oneParticleVector,
    FockAntiunitary.translation_oneParticle]
  refine (LinearIsometry.inner_map_map (oneParticleEmbedding (OneParticleSpace m hm)) w
    _).trans ?_
  rw [FreeScalarTranslationSpectrum.oneParticle_coordinate_eq_phase]
  exact inner_phaseL2_self m hm w t

/-- The model energy distribution of a one-particle vector: `|w|² dΩ_m` pushed forward
along `p ↦ 2π ω_p`. -/
def oneParticleSpectralMeasure (w : OneParticleSpace m hm) : Measure ℝ :=
  ((massShellMeasure m hm).withDensity (fun p => ENNReal.ofReal (‖w p‖ ^ 2))).map
    (oneParticleEnergy m hm)

theorem integrable_norm_sq (w : OneParticleSpace m hm) :
    Integrable (fun p => ‖w p‖ ^ 2) (massShellMeasure m hm) := by
  simpa only [real_inner_self_eq_norm_sq] using
    L2.integrable_inner (𝕜 := ℝ) (w : Lp ℂ 2 (massShellMeasure m hm)) w

theorem measurable_toNNReal_norm_sq (w : OneParticleSpace m hm) :
    Measurable (fun p => Real.toNNReal (‖w p‖ ^ 2)) :=
  ((Lp.stronglyMeasurable (w : Lp ℂ 2 (massShellMeasure m hm))).measurable.norm.pow_const
    2).real_toNNReal

/-- The model energy distribution has total mass `‖w‖² < ∞`. -/
instance isFiniteMeasure_oneParticleSpectralMeasure (w : OneParticleSpace m hm) :
    IsFiniteMeasure (oneParticleSpectralMeasure m hm w) := by
  have := isFiniteMeasure_withDensity_ofReal (integrable_norm_sq m hm w).hasFiniteIntegral
  unfold oneParticleSpectralMeasure
  infer_instance

theorem integral_oneParticleSpectralMeasure (w : OneParticleSpace m hm) (φ : ℝ → ℂ)
    (hφ : AEStronglyMeasurable φ (oneParticleSpectralMeasure m hm w)) :
    ∫ s, φ s ∂(oneParticleSpectralMeasure m hm w) =
      ∫ p, ((‖w p‖ ^ 2 : ℝ) : ℂ) * φ (oneParticleEnergy m hm p) ∂(massShellMeasure m hm) := by
  unfold oneParticleSpectralMeasure at hφ ⊢
  rw [integral_map (measurable_oneParticleEnergy m hm).aemeasurable hφ]
  rw [show (fun p => ENNReal.ofReal (‖w p‖ ^ 2)) =
      (fun p => ((Real.toNNReal (‖w p‖ ^ 2) : NNReal) : ENNReal)) from rfl,
    integral_withDensity_eq_integral_smul (measurable_toNNReal_norm_sq m hm w)]
  congr 1 with p
  rw [NNReal.smul_def, Real.coe_toNNReal _ (sq_nonneg _), Complex.real_smul]

theorem charFun_oneParticleSpectralMeasure (w : OneParticleSpace m hm) (t : ℝ) :
    charFun (oneParticleSpectralMeasure m hm w) t =
      ∫ p, Complex.exp (Complex.I * ((t * oneParticleEnergy m hm p : ℝ) : ℂ)) *
        ((‖w p‖ ^ 2 : ℝ) : ℂ) ∂(massShellMeasure m hm) := by
  rw [charFun_apply_real, integral_oneParticleSpectralMeasure m hm w _
    (Continuous.aestronglyMeasurable (by fun_prop))]
  congr 1 with p
  rw [mul_comm]
  congr 2
  push_cast
  ring

theorem charFun_scalarPVMMeasureB_oneParticle (w : OneParticleSpace m hm) (t : ℝ) :
    charFun ((freeEnergyPVM m hm).scalarPVMMeasureB (oneParticleVector m hm w)) t =
      ∫ p, Complex.exp (Complex.I * ((t * oneParticleEnergy m hm p : ℝ) : ℂ)) *
        ((‖w p‖ ^ 2 : ℝ) : ℂ) ∂(massShellMeasure m hm) := by
  have h := BorelPVM.inner_offDiagOpB_self (freeEnergyPVM m hm) (expFun t)
    (expFun_measurable t) (fun s => (BorelPVM.expFun_norm t s).le) (oneParticleVector m hm w)
  rw [charFun_apply_real, ← inner_oneParticle_expOp m hm w t]
  refine Eq.trans ?_ h.symm
  congr 1 with s
  simp only [expFun]
  congr 1
  ring

/-- **The energy distribution of a one-particle Fock vector.** The scalar spectral measure of
the free theory's energy PVM at `Ψ_w` is `|w|² dΩ_m` pushed forward along `p ↦ 2π ω_p`.
Proved by equality of characteristic functions (`Measure.ext_of_charFun`). -/
theorem scalarPVMMeasureB_oneParticle (w : OneParticleSpace m hm) :
    (freeEnergyPVM m hm).scalarPVMMeasureB (oneParticleVector m hm w) =
      oneParticleSpectralMeasure m hm w :=
  Measure.ext_of_charFun (funext fun t => by
    rw [charFun_scalarPVMMeasureB_oneParticle, charFun_oneParticleSpectralMeasure])

theorem integral_scalarPVMMeasureB_oneParticle (w : OneParticleSpace m hm) (φ : ℝ → ℂ)
    (hφ : Measurable φ) :
    ∫ s, φ s ∂((freeEnergyPVM m hm).scalarPVMMeasureB (oneParticleVector m hm w)) =
      ∫ p, ((‖w p‖ ^ 2 : ℝ) : ℂ) * φ (oneParticleEnergy m hm p) ∂(massShellMeasure m hm) := by
  rw [scalarPVMMeasureB_oneParticle]
  exact integral_oneParticleSpectralMeasure m hm w φ hφ.aestronglyMeasurable

/-- Pointwise complex polarization. -/
theorem polarization_pointwise (a b c : ℂ) :
    (((‖a + b‖ ^ 2 : ℝ) : ℂ) * c - ((‖a - b‖ ^ 2 : ℝ) : ℂ) * c +
      (((‖a - Complex.I * b‖ ^ 2 : ℝ) : ℂ) * c - ((‖a + Complex.I * b‖ ^ 2 : ℝ) : ℂ) * c) *
        Complex.I) / 4 = c * (starRingEnd ℂ a * b) := by
  simp only [Complex.sq_norm, Complex.normSq_apply]
  apply Complex.ext <;>
    simp only [Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im, Complex.mul_re,
      Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im,
      Complex.conj_re, Complex.conj_im, Complex.div_ofNat_re, Complex.div_ofNat_im] <;> ring

section PureL2

variable {α : Type*} [MeasurableSpace α] {μ : Measure α}

theorem integrable_norm_sq_mul_bdd (w : Lp ℂ 2 μ) {ψ : α → ℂ} (hψ : Measurable ψ) {C : ℝ}
    (hC : ∀ p, ‖ψ p‖ ≤ C) :
    Integrable (fun p => ((‖w p‖ ^ 2 : ℝ) : ℂ) * ψ p) μ := by
  have hw : Integrable (fun p => ‖w p‖ ^ 2) μ := by
    simpa only [real_inner_self_eq_norm_sq] using L2.integrable_inner (𝕜 := ℝ) w w
  refine (hw.mul_const C).mono' ?_ (Filter.Eventually.of_forall fun p => ?_)
  · exact ((Complex.continuous_ofReal.comp_aestronglyMeasurable
      ((Lp.aestronglyMeasurable w).norm.pow 2))).mul hψ.aestronglyMeasurable
  · rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (sq_nonneg _)]
    exact mul_le_mul_of_nonneg_left (hC p) (sq_nonneg _)

/-- Integrated complex polarization on `L²(μ)` against a bounded measurable weight. -/
theorem integral_polarization (u v : Lp ℂ 2 μ) {ψ : α → ℂ} (hψ : Measurable ψ) {C : ℝ}
    (hC : ∀ p, ‖ψ p‖ ≤ C) :
    (((∫ p, ((‖(u + v) p‖ ^ 2 : ℝ) : ℂ) * ψ p ∂μ) -
        (∫ p, ((‖(u - v) p‖ ^ 2 : ℝ) : ℂ) * ψ p ∂μ)) +
      ((∫ p, ((‖(u - Complex.I • v) p‖ ^ 2 : ℝ) : ℂ) * ψ p ∂μ) -
        (∫ p, ((‖(u + Complex.I • v) p‖ ^ 2 : ℝ) : ℂ) * ψ p ∂μ)) * Complex.I) / 4 =
      ∫ p, ψ p * (starRingEnd ℂ (u p) * v p) ∂μ := by
  have hi := fun w : Lp ℂ 2 μ => integrable_norm_sq_mul_bdd w hψ hC
  have key : (fun p => ψ p * (starRingEnd ℂ (u p) * v p)) =ᵐ[μ] fun p =>
      ((((‖(u + v) p‖ ^ 2 : ℝ) : ℂ) * ψ p - ((‖(u - v) p‖ ^ 2 : ℝ) : ℂ) * ψ p) +
        (((‖(u - Complex.I • v) p‖ ^ 2 : ℝ) : ℂ) * ψ p -
          ((‖(u + Complex.I • v) p‖ ^ 2 : ℝ) : ℂ) * ψ p) * Complex.I) / 4 := by
    filter_upwards [Lp.coeFn_add u v, Lp.coeFn_sub u v, Lp.coeFn_sub u (Complex.I • v),
      Lp.coeFn_add u (Complex.I • v), Lp.coeFn_smul Complex.I v] with p h1 h2 h3 h4 h5
    simp only [h1, h2, h3, h4, Pi.add_apply, Pi.sub_apply, h5, Pi.smul_apply, smul_eq_mul]
    exact (polarization_pointwise (u p) (v p) (ψ p)).symm
  rw [integral_congr_ae key, integral_div,
    integral_add (by exact (hi _).sub (hi _)) (by exact ((hi _).sub (hi _)).mul_const _),
    integral_sub (hi _) (hi _), integral_mul_const, integral_sub (hi _) (hi _)]

end PureL2

/-- **Off-diagonal spectral integral between one-particle vectors.** For a measurable symbol
bounded on the one-particle energies,
`∫ φ dμ_{Ψ_u, Ψ_v} = ∫ φ(2π ω_p) conj(u p) v p dΩ_m(p)`. -/
theorem offDiagIntegralB_oneParticle (u v : OneParticleSpace m hm) (φ : ℝ → ℂ)
    (hφ : Measurable φ) {C : ℝ} (hC : ∀ p, ‖φ (oneParticleEnergy m hm p)‖ ≤ C) :
    BorelPVM.offDiagIntegralB (freeEnergyPVM m hm) φ (oneParticleVector m hm u)
        (oneParticleVector m hm v) =
      ∫ p, φ (oneParticleEnergy m hm p) * (starRingEnd ℂ (u p) * v p)
        ∂(massShellMeasure m hm) := by
  have hadd : oneParticleVector m hm u + oneParticleVector m hm v =
      oneParticleVector m hm (u + v) := (map_add _ _ _).symm
  have hsub : oneParticleVector m hm u - oneParticleVector m hm v =
      oneParticleVector m hm (u - v) := (map_sub _ _ _).symm
  have hsubI : oneParticleVector m hm u - Complex.I • oneParticleVector m hm v =
      oneParticleVector m hm (u - Complex.I • v) := by
    change oneParticleEmbedding (OneParticleSpace m hm) u -
        Complex.I • oneParticleEmbedding (OneParticleSpace m hm) v =
      oneParticleEmbedding (OneParticleSpace m hm) (u - Complex.I • v)
    rw [map_sub, map_smul]
  have haddI : oneParticleVector m hm u + Complex.I • oneParticleVector m hm v =
      oneParticleVector m hm (u + Complex.I • v) := by
    change oneParticleEmbedding (OneParticleSpace m hm) u +
        Complex.I • oneParticleEmbedding (OneParticleSpace m hm) v =
      oneParticleEmbedding (OneParticleSpace m hm) (u + Complex.I • v)
    rw [map_add, map_smul]
  unfold BorelPVM.offDiagIntegralB
  rw [hadd, hsub, hsubI, haddI,
    integral_scalarPVMMeasureB_oneParticle m hm _ φ hφ,
    integral_scalarPVMMeasureB_oneParticle m hm _ φ hφ,
    integral_scalarPVMMeasureB_oneParticle m hm _ φ hφ,
    integral_scalarPVMMeasureB_oneParticle m hm _ φ hφ]
  exact integral_polarization (μ := massShellMeasure m hm) u v
    (hφ.comp (measurable_oneParticleEnergy m hm)) hC

/-! ## 2. The Yukawa side at mass `2πm` -/

include hm in
/-- The Yukawa mass `2πm` is positive. -/
theorem yukawaMass_pos : 0 < 2 * Real.pi * m := by positivity

/-- **The Yukawa mass that matches the Fock energy is `2πm`:**
`ω_{2πm}(ξ) = √((2π)²‖ξ‖² + (2πm)²) = 2π ω_m(ξ)`. -/
theorem yukawaDispersion_two_pi_mul (ξ : EuclideanSpace3) :
    yukawaDispersion (2 * Real.pi * m) ξ = oneParticleEnergy m hm ξ := by
  rw [yukawaDispersion, oneParticleEnergy, onShellEnergy,
    show (2 * Real.pi) ^ 2 * ‖ξ‖ ^ 2 + (2 * Real.pi * m) ^ 2 =
      (2 * Real.pi) ^ 2 * (‖ξ‖ ^ 2 + m ^ 2) by ring,
    Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (by positivity)]

theorem yukawaDispersion_neg (M : ℝ) (ξ : EuclideanSpace3) :
    yukawaDispersion M (-ξ) = yukawaDispersion M ξ := by
  rw [yukawaDispersion, yukawaDispersion, norm_neg]

theorem spatialSliceFourier_neg (f : 𝓢₄) (ξ : EuclideanSpace3) (t : ℝ) :
    spatialSliceFourier f (-ξ) t = starRingEnd ℂ (spatialSliceFourier f ξ t) := by
  unfold spatialSliceFourier
  rw [← integral_conj]
  congr 1 with y
  rw [Circle.smul_def, Circle.smul_def, smul_eq_mul, smul_eq_mul, map_mul,
    Complex.conj_ofReal, ← Circle.coe_inv_eq_conj, ← AddChar.map_neg_eq_inv, inner_neg_right]

/-- **Reality of the test function:** `ℒ_M f (-ξ) = conj (ℒ_M f ξ)`. -/
theorem yukawaLaplaceMode_neg (M : ℝ) (f : 𝓢₄) (ξ : EuclideanSpace3) :
    yukawaLaplaceMode M f (-ξ) = starRingEnd ℂ (yukawaLaplaceMode M f ξ) := by
  unfold yukawaLaplaceMode
  rw [← integral_conj]
  congr 1 with t
  rw [yukawaDispersion_neg, spatialSliceFourier_neg, map_mul, Complex.conj_ofReal]

/-- **The Gram integral is real.** For positive-time `f, g` the complex spatial-momentum
Laplace pairing equals the real Yukawa reflection form. The imaginary part cancels under
`ξ ↦ -ξ` because `f, g` are real-valued (`yukawaLaplaceMode_neg`). -/
theorem laplacePairing_eq_ofReal_yukawaForm {M : ℝ} (hM : 0 < M) {f g : 𝓢₄}
    (hf : PositiveTimeSupported f) (hg : PositiveTimeSupported g) :
    ∫ ξ : EuclideanSpace3, (((2 * yukawaDispersion M ξ)⁻¹ : ℝ) : ℂ) *
        starRingEnd ℂ (yukawaLaplaceMode M f ξ) * yukawaLaplaceMode M g ξ =
      ((yukawaFormGeneral M hM (timeReflect f) g : ℝ) : ℂ) := by
  set F : EuclideanSpace3 → ℂ := fun ξ => (((2 * yukawaDispersion M ξ)⁻¹ : ℝ) : ℂ) *
    starRingEnd ℂ (yukawaLaplaceMode M f ξ) * yukawaLaplaceMode M g ξ with hF
  have hconj : starRingEnd ℂ (∫ ξ, F ξ) = ∫ ξ, F ξ := by
    rw [← integral_conj, ← integral_neg_eq_self F volume]
    congr 1 with ξ
    simp only [hF, yukawaDispersion_neg, yukawaLaplaceMode_neg, map_mul, Complex.conj_ofReal,
      Complex.conj_conj]
  rw [← Complex.conj_eq_iff_re.mp hconj, yukawaForm_timeReflect_eq_laplace hM hf hg]
  congr 1
  rw [← RCLike.re_to_complex, ← integral_re (integrable_yukawaLaplaceFiber hM hf hg)]
  congr 1 with ξ
  rw [RCLike.re_to_complex, mul_assoc, Complex.re_ofReal_mul]

theorem massShellMeasure_eq_withDensity :
    massShellMeasure m hm = volume.withDensity
      (fun p => ((Real.toNNReal (1 / (2 * onShellEnergy m hm p)) : NNReal) : ENNReal)) := rfl

theorem measurable_massShellDensity :
    Measurable (fun p => Real.toNNReal (1 / (2 * onShellEnergy m hm p))) :=
  (measurable_const.div (measurable_const.mul
    (onShellEnergy_contDiff m hm).continuous.measurable)).real_toNNReal

theorem inv_two_yukawaDispersion_two_pi_mul (ξ : EuclideanSpace3) :
    (2 * yukawaDispersion (2 * Real.pi * m) ξ)⁻¹ =
      (2 * Real.pi)⁻¹ * (1 / (2 * onShellEnergy m hm ξ)) := by
  rw [yukawaDispersion_two_pi_mul m hm, oneParticleEnergy]
  have h1 : onShellEnergy m hm ξ ≠ 0 := (onShellEnergy_pos m hm ξ).ne'
  field_simp

/-- For positive-time `f`, the Laplace mode at Yukawa mass `2πm` is square-integrable on the
mass shell `dΩ_m = dξ / (2 ω_m)`. -/
theorem memLp_yukawaLaplaceMode {f : 𝓢₄} (hf : PositiveTimeSupported f) :
    MemLp (yukawaLaplaceMode (2 * Real.pi * m) f) 2 (massShellMeasure m hm) := by
  have hM : 0 < 2 * Real.pi * m := yukawaMass_pos m hm
  refine (memLp_two_iff_integrable_sq_norm
    (continuous_yukawaLaplaceMode _ f).aestronglyMeasurable).mpr ?_
  rw [massShellMeasure_eq_withDensity,
    integrable_withDensity_iff_integrable_smul (measurable_massShellDensity m hm)]
  refine ((integrable_yukawaLaplaceNormSq hM hf).const_mul (2 * Real.pi)).congr
    (Filter.Eventually.of_forall fun ξ => ?_)
  simp only [NNReal.smul_def, smul_eq_mul,
    Real.coe_toNNReal _ (massShellDensity_pos m hm ξ).le]
  rw [inv_two_yukawaDispersion_two_pi_mul m hm ξ, ← mul_assoc, ← mul_assoc,
    mul_inv_cancel₀ (by positivity), one_mul]

/-- The normalisation `(2π)^{-1/2}` as a complex scalar. -/
def yukawaNorm : ℂ := (((Real.sqrt (2 * Real.pi))⁻¹ : ℝ) : ℂ)

theorem conj_yukawaNorm_mul_self :
    starRingEnd ℂ yukawaNorm * yukawaNorm = (((2 * Real.pi)⁻¹ : ℝ) : ℂ) := by
  rw [yukawaNorm, Complex.conj_ofReal, ← Complex.ofReal_mul, ← mul_inv,
    Real.mul_self_sqrt (by positivity)]

open Classical in
/-- **The one-particle vector of a test function:** `u_f = (2π)^{-1/2} ℒ_{2πm} f` in
`L²(dΩ_m)` whenever the Laplace mode is square-integrable there, which holds for every
positive-time `f` (`memLp_yukawaLaplaceMode`). Otherwise `0`, by convention; the tie never
evaluates `R` outside positive time. -/
def yukawaOneParticle (f : 𝓢₄) : OneParticleSpace m hm :=
  if h : MemLp (yukawaLaplaceMode (2 * Real.pi * m) f) 2 (massShellMeasure m hm) then
    yukawaNorm • h.toLp _
  else 0

theorem yukawaOneParticle_coeFn {f : 𝓢₄} (hf : PositiveTimeSupported f) :
    (yukawaOneParticle m hm f : Lp ℂ 2 (massShellMeasure m hm)) =ᵐ[massShellMeasure m hm]
      fun ξ => yukawaNorm * yukawaLaplaceMode (2 * Real.pi * m) f ξ := by
  have h := memLp_yukawaLaplaceMode m hm hf
  simp only [yukawaOneParticle, h, ↓reduceDIte]
  filter_upwards [Lp.coeFn_smul yukawaNorm ((memLp_yukawaLaplaceMode m hm hf).toLp _),
    (memLp_yukawaLaplaceMode m hm hf).coeFn_toLp] with ξ h1 h2
  rw [h1, Pi.smul_apply, h2, smul_eq_mul]

/-- The mass-shell integral against `dΩ_m = dξ / (2 ω_m)` with the factor `(2π)⁻¹` is the
Lebesgue integral with the Yukawa weight `(2 ω_{2πm})⁻¹`. -/
theorem integral_massShell_eq_yukawaWeight (G : EuclideanSpace3 → ℂ) :
    ∫ ξ, (((2 * Real.pi)⁻¹ : ℝ) : ℂ) * G ξ ∂(massShellMeasure m hm) =
      ∫ ξ, (((2 * yukawaDispersion (2 * Real.pi * m) ξ)⁻¹ : ℝ) : ℂ) * G ξ := by
  rw [massShellMeasure_eq_withDensity,
    integral_withDensity_eq_integral_smul (measurable_massShellDensity m hm)]
  congr 1 with ξ
  rw [NNReal.smul_def, Real.coe_toNNReal _ (massShellDensity_pos m hm ξ).le, Complex.real_smul,
    inv_two_yukawaDispersion_two_pi_mul m hm ξ]
  push_cast
  ring

/-- **The Gram tie on the one-particle space.** For positive-time `f, g`,
`⟨u_f, u_g⟩_{L²(dΩ_m)} = S_{2,2πm}(θf, g)`. -/
theorem inner_yukawaOneParticle {f g : 𝓢₄} (hf : PositiveTimeSupported f)
    (hg : PositiveTimeSupported g) :
    inner ℂ (yukawaOneParticle m hm f) (yukawaOneParticle m hm g) =
      ((yukawaForm (2 * Real.pi * m) (yukawaMass_pos m hm) (timeReflect f) g : ℝ) : ℂ) := by
  have hM : 0 < 2 * Real.pi * m := yukawaMass_pos m hm
  refine (L2.inner_def (𝕜 := ℂ) (yukawaOneParticle m hm f : Lp ℂ 2 (massShellMeasure m hm))
    (yukawaOneParticle m hm g : Lp ℂ 2 (massShellMeasure m hm))).trans ?_
  have hae : (fun ξ => inner ℂ ((yukawaOneParticle m hm f : Lp ℂ 2 (massShellMeasure m hm)) ξ)
      ((yukawaOneParticle m hm g : Lp ℂ 2 (massShellMeasure m hm)) ξ)) =ᵐ[massShellMeasure m hm]
      fun ξ => (((2 * Real.pi)⁻¹ : ℝ) : ℂ) *
        (starRingEnd ℂ (yukawaLaplaceMode (2 * Real.pi * m) f ξ) *
          yukawaLaplaceMode (2 * Real.pi * m) g ξ) := by
    filter_upwards [yukawaOneParticle_coeFn m hm hf, yukawaOneParticle_coeFn m hm hg]
      with ξ h1 h2
    rw [h1, h2, RCLike.inner_apply, map_mul, ← conj_yukawaNorm_mul_self]
    ring
  rw [integral_congr_ae hae, integral_massShell_eq_yukawaWeight m hm]
  refine Eq.trans ?_ (laplacePairing_eq_ofReal_yukawaForm hM hf hg)
  congr 1 with ξ
  ring

/-- **Euclidean time shift is the Fock energy.** For positive-time `g` and `τ ≥ 0`,
`u_{timeShift τ g} = e^{-τ 2π ω} u_g` almost everywhere on the mass shell. -/
theorem yukawaOneParticle_timeShift_coeFn {g : 𝓢₄} (hg : PositiveTimeSupported g) {τ : ℝ}
    (hτ : 0 ≤ τ) :
    (yukawaOneParticle m hm (timeShift τ g) : Lp ℂ 2 (massShellMeasure m hm))
      =ᵐ[massShellMeasure m hm] fun ξ =>
        ((Real.exp (-(τ * oneParticleEnergy m hm ξ)) : ℝ) : ℂ) *
          (yukawaOneParticle m hm g : Lp ℂ 2 (massShellMeasure m hm)) ξ := by
  filter_upwards [yukawaOneParticle_coeFn m hm (hg.timeShift hτ),
    yukawaOneParticle_coeFn m hm hg] with ξ h1 h2
  rw [h1, h2, yukawaLaplaceMode_timeShift _ hg hτ, yukawaDispersion_two_pi_mul m hm,
    neg_mul, mul_comm (oneParticleEnergy m hm ξ) τ]
  ring

/-! ## 3. The tie -/

/-- **The tie's map `R`:** `R f = Ψ[(2π)^{-1/2} ℒ_{2πm} f]`, a one-particle Fock vector.
It is built from the test function's Laplace modes, not from `freeWightman`'s `fieldMap`. -/
def yukawaFockVector (f : 𝓢₄) : ScalarFockSpace m hm :=
  oneParticleVector m hm (yukawaOneParticle m hm f)

theorem inner_vacuum_yukawaFockVector (f : 𝓢₄) :
    inner ℂ ((WightmanTie.freeWightman m hm).vacuum) (yukawaFockVector m hm f) = 0 :=
  inner_vacuum_oneParticleVector m hm _

theorem inner_yukawaFockVector {f g : 𝓢₄} (hf : PositiveTimeSupported f)
    (hg : PositiveTimeSupported g) :
    inner ℂ (yukawaFockVector m hm f) (yukawaFockVector m hm g) =
      ((yukawaForm (2 * Real.pi * m) (yukawaMass_pos m hm) (timeReflect f) g : ℝ) : ℂ) := by
  rw [yukawaFockVector, yukawaFockVector, inner_oneParticleVector]
  exact inner_yukawaOneParticle m hm hf hg

/-- **The heat-semigroup tie.** For positive-time `f, g` and `τ ≥ 0`,
`⟨R f, e^{-τ H} R g⟩ = S_{2,2πm}(θf, timeShift τ g)`, with `e^{-τH}` the spectral integral of
`λ ↦ e^{-τλ}` against the free theory's energy PVM. -/
theorem offDiagIntegralB_heat_yukawaFockVector {f g : 𝓢₄} (hf : PositiveTimeSupported f)
    (hg : PositiveTimeSupported g) {τ : ℝ} (hτ : 0 ≤ τ) :
    BorelPVM.offDiagIntegralB (freeEnergyPVM m hm)
        (fun lam => ((Real.exp (-(τ * lam)) : ℝ) : ℂ))
        (yukawaFockVector m hm f) (yukawaFockVector m hm g) =
      ((yukawaForm (2 * Real.pi * m) (yukawaMass_pos m hm) (timeReflect f)
        (timeShift τ g) : ℝ) : ℂ) := by
  have hmeas : Measurable (fun lam : ℝ => ((Real.exp (-(τ * lam)) : ℝ) : ℂ)) :=
    (Complex.continuous_ofReal.comp
      (Real.continuous_exp.comp (continuous_const.mul continuous_id).neg)).measurable
  have hbound : ∀ p, ‖((Real.exp (-(τ * oneParticleEnergy m hm p)) : ℝ) : ℂ)‖ ≤ 1 := by
    intro p
    rw [Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff,
      neg_nonpos]
    exact mul_nonneg hτ (oneParticleEnergy_nonneg m hm p)
  rw [yukawaFockVector, yukawaFockVector,
    offDiagIntegralB_oneParticle m hm _ _ _ hmeas hbound,
    ← inner_yukawaOneParticle m hm hf (hg.timeShift hτ)]
  refine Eq.trans ?_ (L2.inner_def (𝕜 := ℂ)
    (yukawaOneParticle m hm f : Lp ℂ 2 (massShellMeasure m hm))
    (yukawaOneParticle m hm (timeShift τ g) : Lp ℂ 2 (massShellMeasure m hm))).symm
  refine integral_congr_ae ?_
  filter_upwards [yukawaOneParticle_timeShift_coeFn m hm hg hτ] with ξ h
  rw [h, RCLike.inner_apply]
  ring

/-- **Free-field instance of `SchwartzTwoPointTie`.** The free massive scalar theory
`freeWightman m hm` realizes the Euclidean Yukawa two-point function at mass `2πm`: there is a
map `R` with vacuum, Gram, heat-semigroup and nonzero-excitation ties. It ties the vacuum and
the Hamiltonian, not the fields (`SchwartzTwoPointTie` does not mention `fieldMap`); the same
proof term ties the zero-field theory too (`zeroFieldTheory_schwartzTwoPointTie`). -/
theorem freeScalar_schwartzTwoPointTie :
    SchwartzTwoPointTie (yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm))
      (WightmanTie.freeWightman m hm) := by
  have h1 : ∀ f : 𝓢₄, PositiveTimeSupported f →
      inner ℂ (WightmanTie.freeWightman m hm).vacuum (yukawaFockVector m hm f) =
        (((yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm)).S₁ f : ℝ) : ℂ) := by
    intro f _
    rw [yukawaSchwartzTwoPoint_S₁_apply, Complex.ofReal_zero]
    exact inner_vacuum_yukawaFockVector m hm f
  have h2 : ∀ f g : 𝓢₄, PositiveTimeSupported f → PositiveTimeSupported g →
      inner ℂ (yukawaFockVector m hm f) (yukawaFockVector m hm g) =
        (((yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm)).S₂
          (timeReflect f) g : ℝ) : ℂ) := by
    intro f g hf hg
    rw [yukawaSchwartzTwoPoint_S₂_apply]
    exact inner_yukawaFockVector m hm hf hg
  refine ⟨yukawaFockVector m hm, h1, h2, ?_, ?_⟩
  · intro τ hτ f g hf hg
    rw [freeWightman_pvm_eq', yukawaSchwartzTwoPoint_S₂_apply]
    exact offDiagIntegralB_heat_yukawaFockVector m hm hf hg hτ
  · refine ⟨positiveTimeWitness, positiveTimeWitness_supported, fun hzero => ?_⟩
    have hsq := vacuum_perp_norm_sq_eq_connected_variance
      (WightmanTie.freeWightman m hm).vacuum_norm
      (h1 positiveTimeWitness positiveTimeWitness_supported)
      (h2 positiveTimeWitness positiveTimeWitness positiveTimeWitness_supported
        positiveTimeWitness_supported)
    rw [hzero, norm_zero] at hsq
    have hpos := yukawa_connected_variance_pos (yukawaMass_pos m hm)
    nlinarith

/-- **Euclidean mass gap of the free Wightman theory (vacuum and Hamiltonian only).** Some
Euclidean two-point input `T` satisfies `SchwartzOSMassGapHypotheses T (2πm)` and is tied to
`freeWightman m hm`; the rate is the theory's sharp gap (`WightmanTie.freeWightman_hasMassGap_iff`).
The tie sees only the vacuum and the Hamiltonian: the same statement holds verbatim for
`WightmanTie.zeroFieldTheory (freeWightman m hm)`, whose fields are all zero
(`zeroFieldTheory_euclidean_massGap`). It says nothing about the Wick-rotated fields. -/
theorem freeWightman_euclidean_massGap :
    ∃ T : SchwartzEuclideanTwoPoint, SchwartzOSMassGapHypotheses T (2 * Real.pi * m) ∧
      SchwartzTwoPointTie T (WightmanTie.freeWightman m hm) :=
  ⟨yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm),
    yukawa_satisfies_massGapHypotheses (yukawaMass_pos m hm),
    freeScalar_schwartzTwoPointTie m hm⟩

/-- **A non-degenerate instance of `SchwartzOSReconstructionWithMassGapSpec Unit`.** At
`T = yukawaSchwartzTwoPoint (2πm)` and gap `2πm`, the specification's hypotheses hold, and its
conclusion holds with the repo's free scalar theory as the witness. This is one instance of the
specification, not the specification itself (which quantifies over every `T`). -/
theorem freeWightman_reconstruction_instance :
    SchwartzOSMassGapHypotheses
        (yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm)) (2 * Real.pi * m) ∧
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
        (_ : CompleteSpace H) (qft : PhysProof.WightmanTheory Unit H),
        qft.isNontrivial ∧ qft.hasMassGap (2 * Real.pi * m) ∧
          SchwartzTwoPointTie
            (yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm)) qft :=
  ⟨yukawa_satisfies_massGapHypotheses (yukawaMass_pos m hm),
    ScalarFockSpace m hm, inferInstance, inferInstance, inferInstance,
    WightmanTie.freeWightman m hm, WightmanTie.freeWightman_isNontrivial m hm,
    WightmanTie.freeWightman_hasMassGap m hm, freeScalar_schwartzTwoPointTie m hm⟩

/-! ### Scope control, compiled: the tie does not see the fields

`WightmanTie.zeroFieldTheory qft` keeps the vacuum, the Poincaré representation and the stored
spectral measure of `qft` and sets every field to zero. The tie above is about the vacuum and
the Hamiltonian only, so it transfers to that theory unchanged, and that theory is not
nontrivial. These two theorems record the blind spot in the kernel. -/

/-- **The Yukawa tie holds for a theory with every field zero.** The same map `R` ties
`yukawaSchwartzTwoPoint (2πm)` to `zeroFieldTheory (freeWightman m hm)`, which is proved not
nontrivial (`WightmanTie.zeroFieldTheory_not_isNontrivial`). So `freeScalar_schwartzTwoPointTie`
says nothing about the fields of `freeWightman`. -/
theorem zeroFieldTheory_schwartzTwoPointTie :
    SchwartzTwoPointTie (yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm))
        (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman m hm)) ∧
      ¬ (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman m hm)).isNontrivial :=
  ⟨freeScalar_schwartzTwoPointTie m hm, WightmanTie.zeroFieldTheory_not_isNontrivial _⟩

/-- **The existential Euclidean mass gap holds for the zero-field theory too.** The conclusion of
`freeWightman_euclidean_massGap` is satisfied by a theory that is not nontrivial, so that
theorem, read alone, does not certify anything about the fields. -/
theorem zeroFieldTheory_euclidean_massGap :
    (∃ T : SchwartzEuclideanTwoPoint, SchwartzOSMassGapHypotheses T (2 * Real.pi * m) ∧
        SchwartzTwoPointTie T (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman m hm))) ∧
      ¬ (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman m hm)).isNontrivial :=
  ⟨⟨yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm),
      yukawa_satisfies_massGapHypotheses (yukawaMass_pos m hm),
      (zeroFieldTheory_schwartzTwoPointTie m hm).1⟩,
    WightmanTie.zeroFieldTheory_not_isNontrivial _⟩

/-! ## 4. Negative control: the Yukawa mass cannot be below `2πm`

A tie forces exponential decay at the theory's gap `2πm` (`heat_re_le`), while the Yukawa
function at mass `M < 2πm` decays no faster than `e^{-M'τ}` for any `M < M'`
(`yukawaForm_heat_ge`). So no map `R` at all ties `yukawaSchwartzTwoPoint M` to
`freeWightman m hm` when `M < 2πm`; in particular the mass parameter `m` itself fails. -/

/-- `(1 - |Ω⟩⟨Ω|) x = x` for `x ⊥ Ω`. -/
theorem id_sub_rankOne_apply_of_inner_eq_zero {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℂ E] (Ω x : E) (hx : inner ℂ Ω x = 0) :
    (ContinuousLinearMap.id ℂ E - InnerProductSpace.rankOne ℂ Ω Ω) x = x := by
  change x - InnerProductSpace.rankOne ℂ Ω Ω x = x
  rw [InnerProductSpace.rankOne_apply, hx, zero_smul, sub_zero]

/-- Vectors orthogonal to the vacuum carry no energy below `2πm`. -/
theorem proj_Iio_apply_eq_zero (x : ScalarFockSpace m hm)
    (hx : inner ℂ ((WightmanTie.freeWightman m hm).vacuum) x = 0) :
    ((freeEnergyPVM m hm).proj (Set.Iio (2 * Real.pi * m)) measurableSet_Iio).toClm x = 0 := by
  have habove : ((freeEnergyPVM m hm).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici).toClm x = x := by
    have h := DFunLike.congr_fun
      (FreeScalarVacuumSpectralProjection.above_threshold_eq_id_sub_rankOne m hm) x
    exact h.trans (id_sub_rankOne_apply_of_inner_eq_zero _ x hx)
  have hcongr : (freeEnergyPVM m hm).proj (Set.Iio (2 * Real.pi * m)) measurableSet_Iio =
      (freeEnergyPVM m hm).proj (Set.Ici (2 * Real.pi * m))ᶜ measurableSet_Ici.compl :=
    (freeEnergyPVM m hm).proj_congr Set.compl_Ici.symm _ _
  rw [hcongr, BorelPVM.proj_compl _ measurableSet_Ici x, habove, sub_self]

theorem scalarPVMMeasureB_Iio_eq_zero (x : ScalarFockSpace m hm)
    (hx : inner ℂ ((WightmanTie.freeWightman m hm).vacuum) x = 0) :
    (freeEnergyPVM m hm).scalarPVMMeasureB x (Set.Iio (2 * Real.pi * m)) = 0 := by
  rw [BorelPVM.scalarPVMMeasureB_apply _ x _ measurableSet_Iio,
    proj_Iio_apply_eq_zero m hm x hx, norm_zero, mul_zero, ENNReal.ofReal_zero]

/-- **Vacuum-orthogonal vectors decay at the gap.** For `x ⊥ Ω` and `τ ≥ 0`,
`Re ⟨x, e^{-τH} x⟩ ≤ e^{-2πm τ} ‖x‖²`. -/
theorem heat_re_le (x : ScalarFockSpace m hm)
    (hx : inner ℂ ((WightmanTie.freeWightman m hm).vacuum) x = 0) {τ : ℝ} (hτ : 0 ≤ τ) :
    (BorelPVM.offDiagIntegralB (freeEnergyPVM m hm)
        (fun lam => ((Real.exp (-(τ * lam)) : ℝ) : ℂ)) x x).re ≤
      Real.exp (-(τ * (2 * Real.pi * m))) * ‖x‖ ^ 2 := by
  rw [BorelPVM.offDiagIntegralB_self, integral_complex_ofReal, Complex.ofReal_re]
  set μ := (freeEnergyPVM m hm).scalarPVMMeasureB x with hμ
  have hae : ∀ᵐ lam ∂μ, 2 * Real.pi * m ≤ lam := by
    rw [ae_iff]
    have h := scalarPVMMeasureB_Iio_eq_zero m hm x hx
    simp only [not_le]
    exact h
  have hbd : ∀ᵐ lam ∂μ, Real.exp (-(τ * lam)) ≤ Real.exp (-(τ * (2 * Real.pi * m))) :=
    hae.mono fun lam h => Real.exp_le_exp.mpr (by nlinarith)
  have hint : Integrable (fun lam => Real.exp (-(τ * lam))) μ :=
    (integrable_const (Real.exp (-(τ * (2 * Real.pi * m))))).mono'
      (Continuous.aestronglyMeasurable (by fun_prop))
      (hbd.mono fun lam h => by rwa [Real.norm_of_nonneg (Real.exp_pos _).le])
  calc ∫ lam, Real.exp (-(τ * lam)) ∂μ
      ≤ ∫ _lam, Real.exp (-(τ * (2 * Real.pi * m))) ∂μ :=
        integral_mono_ae hint (integrable_const _) hbd
    _ = Real.exp (-(τ * (2 * Real.pi * m))) * ‖x‖ ^ 2 := by
        rw [integral_const, smul_eq_mul, measureReal_def, hμ,
          BorelPVM.scalarPVMMeasureB_univ, ENNReal.toReal_ofReal (by positivity)]
        ring

/-- The Euclidean heat matrix element of the Yukawa function as a mode integral. -/
theorem yukawaForm_heat_eq_integral {M : ℝ} (hM : 0 < M) {f : 𝓢₄}
    (hf : PositiveTimeSupported f) {τ : ℝ} (hτ : 0 ≤ τ) :
    yukawaForm M hM (timeReflect f) (timeShift τ f) =
      ∫ ξ, Real.exp (-yukawaDispersion M ξ * τ) *
        ((2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M f ξ‖ ^ 2) := by
  change yukawaFormGeneral M hM (timeReflect f) (timeShift τ f) = _
  rw [yukawaForm_timeReflect_eq_laplace hM hf (hf.timeShift hτ)]
  congr 1 with ξ
  rw [yukawaLaplaceMode_timeShift M hf hτ ξ]
  have hcomm : starRingEnd ℂ (yukawaLaplaceMode M f ξ) *
      (Complex.ofReal (Real.exp (-yukawaDispersion M ξ * τ)) * yukawaLaplaceMode M f ξ) =
      Complex.ofReal (Real.exp (-yukawaDispersion M ξ * τ)) *
        (yukawaLaplaceMode M f ξ * starRingEnd ℂ (yukawaLaplaceMode M f ξ)) := by ring
  rw [hcomm, Complex.mul_conj, Complex.normSq_eq_norm_sq, ← Complex.ofReal_mul,
    Complex.ofReal_re]
  ring

theorem continuous_yukawaNormSqWeight {M : ℝ} (hM : 0 < M) (f : 𝓢₄) :
    Continuous (fun ξ : EuclideanSpace3 =>
      (2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M f ξ‖ ^ 2) :=
  (Continuous.inv₀ (continuous_const.mul (yukawaDispersion_continuous M))
    fun ξ => (mul_pos (by norm_num) (yukawaDispersion_pos hM ξ)).ne').mul
    ((continuous_norm.comp (continuous_yukawaLaplaceMode M f)).pow 2)

/-- **Lower bound below a dispersion level.** On the momenta with `ω_M(ξ) < M'`,
the heat factor is at least `e^{-M'τ}`. -/
theorem yukawaForm_heat_ge {M : ℝ} (hM : 0 < M) {f : 𝓢₄} (hf : PositiveTimeSupported f)
    {τ : ℝ} (hτ : 0 ≤ τ) (M' : ℝ) :
    Real.exp (-(M' * τ)) * ∫ ξ in {ξ | yukawaDispersion M ξ < M'},
        (2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M f ξ‖ ^ 2 ≤
      yukawaForm M hM (timeReflect f) (timeShift τ f) := by
  set h : EuclideanSpace3 → ℝ := fun ξ =>
    (2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M f ξ‖ ^ 2 with hh
  have hnn : ∀ ξ, 0 ≤ h ξ := fun ξ => mul_nonneg
    (inv_nonneg.mpr (mul_nonneg (by norm_num) (yukawaDispersion_pos hM ξ).le)) (sq_nonneg _)
  have hint : Integrable h := integrable_yukawaLaplaceNormSq hM hf
  have hU : MeasurableSet {ξ : EuclideanSpace3 | yukawaDispersion M ξ < M'} :=
    (yukawaDispersion_continuous M).measurable measurableSet_Iio
  have hint2 : Integrable (fun ξ => Real.exp (-yukawaDispersion M ξ * τ) * h ξ) := by
    refine hint.mono' ((Continuous.aestronglyMeasurable (by
      exact Real.continuous_exp.comp ((yukawaDispersion_continuous M).neg.mul
        continuous_const))).mul hint.aestronglyMeasurable) (Filter.Eventually.of_forall
          fun ξ => ?_)
    rw [norm_mul, Real.norm_of_nonneg (Real.exp_pos _).le, Real.norm_of_nonneg (hnn ξ)]
    refine mul_le_of_le_one_left (hnn ξ) (Real.exp_le_one_iff.mpr ?_)
    nlinarith [(yukawaDispersion_pos hM ξ).le]
  rw [yukawaForm_heat_eq_integral hM hf hτ, ← integral_const_mul]
  calc ∫ ξ in {ξ | yukawaDispersion M ξ < M'}, Real.exp (-(M' * τ)) * h ξ
      ≤ ∫ ξ in {ξ | yukawaDispersion M ξ < M'}, Real.exp (-yukawaDispersion M ξ * τ) * h ξ := by
        refine setIntegral_mono_on (hint.const_mul _).integrableOn hint2.integrableOn hU
          fun ξ hξ => mul_le_mul_of_nonneg_right (Real.exp_le_exp.mpr ?_) (hnn ξ)
        have hξ' : yukawaDispersion M ξ < M' := hξ
        nlinarith
    _ ≤ ∫ ξ, Real.exp (-yukawaDispersion M ξ * τ) * h ξ :=
        setIntegral_le_integral hint2 (Filter.Eventually.of_forall fun ξ =>
          mul_nonneg (Real.exp_pos _).le (hnn ξ))

theorem yukawaDispersion_zero {M : ℝ} (hM : 0 < M) : yukawaDispersion M 0 = M := by
  rw [yukawaDispersion, norm_zero]
  simp [Real.sqrt_sq hM.le]

/-- The witness has positive spectral weight below every level above `M`. -/
theorem witness_setIntegral_pos {M : ℝ} (hM : 0 < M) {M' : ℝ} (hMM' : M < M') :
    0 < ∫ ξ in {ξ | yukawaDispersion M ξ < M'},
      (2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M positiveTimeWitness ξ‖ ^ 2 := by
  have hcont := continuous_yukawaNormSqWeight hM positiveTimeWitness
  rw [setIntegral_pos_iff_support_of_nonneg_ae
    (Filter.Eventually.of_forall fun ξ => mul_nonneg
      (inv_nonneg.mpr (mul_nonneg (by norm_num) (yukawaDispersion_pos hM ξ).le)) (sq_nonneg _))
    (integrable_yukawaLaplaceNormSq hM positiveTimeWitness_supported).integrableOn]
  refine IsOpen.measure_pos volume ((isOpen_ne_fun hcont continuous_const).inter
    (isOpen_lt (yukawaDispersion_continuous M) continuous_const)) ⟨0, ?_, ?_⟩
  · exact mul_ne_zero (inv_ne_zero (mul_pos (by norm_num) (yukawaDispersion_pos hM 0)).ne')
      (pow_ne_zero 2 (norm_ne_zero_iff.mpr (yukawaLaplaceMode_positiveTimeWitness_zero_ne_zero hM)))
  · change yukawaDispersion M 0 < M'
    rw [yukawaDispersion_zero hM]
    exact hMM'

/-- **Negative control: a Yukawa mass below the gap cannot be tied.** For `0 < M < 2πm` there is
no map `R` at all realizing `SchwartzTwoPointTie (yukawaSchwartzTwoPoint M) (freeWightman m hm)`. -/
theorem not_schwartzTwoPointTie_yukawa_of_lt {M : ℝ} (hM : 0 < M) (hlt : M < 2 * Real.pi * m) :
    ¬ SchwartzTwoPointTie (yukawaSchwartzTwoPoint M hM) (WightmanTie.freeWightman m hm) := by
  rintro ⟨R, h1, h2, h3, -⟩
  have hf := positiveTimeWitness_supported
  have hx : inner ℂ (WightmanTie.freeWightman m hm).vacuum (R positiveTimeWitness) = 0 := by
    rw [h1 _ hf, yukawaSchwartzTwoPoint_S₁_apply, Complex.ofReal_zero]
  have hnorm : ‖R positiveTimeWitness‖ ^ 2 =
      yukawaForm M hM (timeReflect positiveTimeWitness) positiveTimeWitness := by
    have h := h2 _ _ hf hf
    rw [yukawaSchwartzTwoPoint_S₂_apply] at h
    refine (@norm_sq_eq_re_inner ℂ (ScalarFockSpace m hm) _ _ _ _).trans ?_
    exact (congrArg Complex.re h).trans (Complex.ofReal_re _)
  have hdecay : ∀ τ : ℝ, 0 ≤ τ →
      yukawaForm M hM (timeReflect positiveTimeWitness) (timeShift τ positiveTimeWitness) ≤
        Real.exp (-(τ * (2 * Real.pi * m))) *
          yukawaForm M hM (timeReflect positiveTimeWitness) positiveTimeWitness := by
    intro τ hτ
    have h := h3 τ hτ _ _ hf hf
    rw [freeWightman_pvm_eq', yukawaSchwartzTwoPoint_S₂_apply] at h
    have hb := heat_re_le m hm _ hx hτ
    rw [h, Complex.ofReal_re, hnorm] at hb
    exact hb
  set M' : ℝ := (M + 2 * Real.pi * m) / 2 with hM'
  have hMM' : M < M' := by rw [hM']; linarith
  have hM'2 : 0 < 2 * Real.pi * m - M' := by rw [hM']; linarith
  set c := ∫ ξ in {ξ | yukawaDispersion M ξ < M'},
      (2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M positiveTimeWitness ξ‖ ^ 2 with hc
  have hcpos : 0 < c := witness_setIntegral_pos hM hMM'
  set S := yukawaForm M hM (timeReflect positiveTimeWitness) positiveTimeWitness with hS
  have key : ∀ τ : ℝ, 0 ≤ τ → c ≤ Real.exp (-((2 * Real.pi * m - M') * τ)) * S := by
    intro τ hτ
    have hboth := (yukawaForm_heat_ge hM hf hτ M').trans (hdecay τ hτ)
    calc c = Real.exp (M' * τ) * (Real.exp (-(M' * τ)) * c) := by
          rw [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul]
      _ ≤ Real.exp (M' * τ) * (Real.exp (-(τ * (2 * Real.pi * m))) * S) :=
          mul_le_mul_of_nonneg_left hboth (Real.exp_pos _).le
      _ = Real.exp (-((2 * Real.pi * m - M') * τ)) * S := by
          rw [← mul_assoc, ← Real.exp_add]
          congr 2
          ring
  have htend : Filter.Tendsto (fun τ : ℝ => Real.exp (-((2 * Real.pi * m - M') * τ)) * S)
      Filter.atTop (nhds 0) := by
    have h := (Real.tendsto_exp_neg_atTop_nhds_zero.comp
      (Filter.tendsto_id.const_mul_atTop hM'2)).mul_const S
    simpa only [zero_mul, Function.comp_def, id] using h
  obtain ⟨τ, hτ1, hτ2⟩ :=
    ((htend.eventually (gt_mem_nhds hcpos)).and (Filter.eventually_ge_atTop 0)).exists
  exact absurd (key τ hτ2) (not_le.mpr hτ1)

/-- **The mass parameter `m` is the wrong Yukawa mass.** The free theory of mass parameter `m`
does not realize `yukawaSchwartzTwoPoint m`: its gap is `2πm > m`. -/
theorem not_schwartzTwoPointTie_yukawa_mass_parameter :
    ¬ SchwartzTwoPointTie (yukawaSchwartzTwoPoint m hm) (WightmanTie.freeWightman m hm) :=
  not_schwartzTwoPointTie_yukawa_of_lt m hm hm (by nlinarith [Real.pi_gt_three])

/-! ## 5. Inline verification -/

#check @scalarPVMMeasureB_oneParticle
#check @offDiagIntegralB_oneParticle
#check @yukawaDispersion_two_pi_mul
#check @laplacePairing_eq_ofReal_yukawaForm
#check @yukawaOneParticle
#check @inner_yukawaOneParticle
#check @offDiagIntegralB_heat_yukawaFockVector
#check @freeScalar_schwartzTwoPointTie
#check @freeWightman_euclidean_massGap
#check @freeWightman_reconstruction_instance
#check @zeroFieldTheory_schwartzTwoPointTie
#check @zeroFieldTheory_euclidean_massGap
#check @heat_re_le
#check @not_schwartzTwoPointTie_yukawa_of_lt
#check @not_schwartzTwoPointTie_yukawa_mass_parameter

/-- Concrete instance at `m = 1`: the free scalar of mass parameter `1` realizes the Yukawa
two-point function at mass `2π`. -/
example : SchwartzTwoPointTie (yukawaSchwartzTwoPoint (2 * Real.pi * 1) (yukawaMass_pos 1 one_pos))
    (WightmanTie.freeWightman 1 one_pos) :=
  freeScalar_schwartzTwoPointTie 1 one_pos

/-- Concrete instance at `m = 1`: the energy distribution of `Ψ_w` is the pushed-forward
mass-shell density. -/
example (w : OneParticleSpace 1 one_pos) :
    (freeEnergyPVM 1 one_pos).scalarPVMMeasureB (oneParticleVector 1 one_pos w) =
      oneParticleSpectralMeasure 1 one_pos w :=
  scalarPVMMeasureB_oneParticle 1 one_pos w

#print axioms scalarPVMMeasureB_oneParticle
#print axioms offDiagIntegralB_oneParticle
#print axioms laplacePairing_eq_ofReal_yukawaForm
#print axioms inner_yukawaOneParticle
#print axioms offDiagIntegralB_heat_yukawaFockVector
#print axioms freeScalar_schwartzTwoPointTie
#print axioms freeWightman_euclidean_massGap
#print axioms freeWightman_reconstruction_instance
#print axioms zeroFieldTheory_schwartzTwoPointTie
#print axioms zeroFieldTheory_euclidean_massGap
#print axioms heat_re_le
#print axioms not_schwartzTwoPointTie_yukawa_of_lt
#print axioms not_schwartzTwoPointTie_yukawa_mass_parameter

/-- Negative control at `m = 1`: the Yukawa function at mass `1` (the mass parameter) is not
realized by the free theory of mass parameter `1`, whose gap is `2π`. -/
example : ¬ SchwartzTwoPointTie (yukawaSchwartzTwoPoint 1 one_pos)
    (WightmanTie.freeWightman 1 one_pos) :=
  not_schwartzTwoPointTie_yukawa_mass_parameter 1 one_pos

assert_pure_kernel oneParticleEnergy
assert_pure_kernel continuous_oneParticleEnergy
assert_pure_kernel measurable_oneParticleEnergy
assert_pure_kernel oneParticleEnergy_nonneg
assert_pure_kernel frequency_zero_eq
assert_pure_kernel freeEnergyPVM
assert_pure_kernel freeWightman_pvm_eq'
assert_pure_kernel oneParticleVector
assert_pure_kernel inner_oneParticleVector
assert_pure_kernel inner_vacuum_oneParticleVector
assert_pure_kernel inner_phaseL2_self
assert_pure_kernel inner_oneParticle_expOp
assert_pure_kernel oneParticleSpectralMeasure
assert_pure_kernel integrable_norm_sq
assert_pure_kernel measurable_toNNReal_norm_sq
assert_pure_kernel isFiniteMeasure_oneParticleSpectralMeasure
assert_pure_kernel integral_oneParticleSpectralMeasure
assert_pure_kernel charFun_oneParticleSpectralMeasure
assert_pure_kernel charFun_scalarPVMMeasureB_oneParticle
assert_pure_kernel scalarPVMMeasureB_oneParticle
assert_pure_kernel integral_scalarPVMMeasureB_oneParticle
assert_pure_kernel polarization_pointwise
assert_pure_kernel integrable_norm_sq_mul_bdd
assert_pure_kernel integral_polarization
assert_pure_kernel offDiagIntegralB_oneParticle
assert_pure_kernel yukawaMass_pos
assert_pure_kernel yukawaDispersion_two_pi_mul
assert_pure_kernel yukawaDispersion_neg
assert_pure_kernel spatialSliceFourier_neg
assert_pure_kernel yukawaLaplaceMode_neg
assert_pure_kernel laplacePairing_eq_ofReal_yukawaForm
assert_pure_kernel massShellMeasure_eq_withDensity
assert_pure_kernel measurable_massShellDensity
assert_pure_kernel inv_two_yukawaDispersion_two_pi_mul
assert_pure_kernel memLp_yukawaLaplaceMode
assert_pure_kernel yukawaNorm
assert_pure_kernel conj_yukawaNorm_mul_self
assert_pure_kernel yukawaOneParticle
assert_pure_kernel yukawaOneParticle_coeFn
assert_pure_kernel integral_massShell_eq_yukawaWeight
assert_pure_kernel inner_yukawaOneParticle
assert_pure_kernel yukawaOneParticle_timeShift_coeFn
assert_pure_kernel yukawaFockVector
assert_pure_kernel inner_vacuum_yukawaFockVector
assert_pure_kernel inner_yukawaFockVector
assert_pure_kernel offDiagIntegralB_heat_yukawaFockVector
assert_pure_kernel freeScalar_schwartzTwoPointTie
assert_pure_kernel freeWightman_euclidean_massGap
assert_pure_kernel freeWightman_reconstruction_instance
assert_pure_kernel zeroFieldTheory_schwartzTwoPointTie
assert_pure_kernel zeroFieldTheory_euclidean_massGap
assert_pure_kernel id_sub_rankOne_apply_of_inner_eq_zero
assert_pure_kernel proj_Iio_apply_eq_zero
assert_pure_kernel scalarPVMMeasureB_Iio_eq_zero
assert_pure_kernel heat_re_le
assert_pure_kernel yukawaForm_heat_eq_integral
assert_pure_kernel continuous_yukawaNormSqWeight
assert_pure_kernel yukawaForm_heat_ge
assert_pure_kernel yukawaDispersion_zero
assert_pure_kernel witness_setIntegral_pos
assert_pure_kernel not_schwartzTwoPointTie_yukawa_of_lt
assert_pure_kernel not_schwartzTwoPointTie_yukawa_mass_parameter

end PhysProof.FreeScalarSchwartzTie
