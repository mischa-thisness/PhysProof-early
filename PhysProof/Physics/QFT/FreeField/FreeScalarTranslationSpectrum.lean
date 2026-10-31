import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumCyclicity
import PhysProof.Physics.QFT.FreeField.ScalarJointSpectralGap

/-!
# The momentum spectrum of the explicit public free-scalar translations

The actual joint momentum PVM has coordinate exponentials equal to the public
Fock translation operators used by the generated algebra net. The comparison
retains the mass-shell density, positive `exp(i t ω)` phase, `2π` normalization,
and time-first coordinate convention. Its forward-cone support and genuine
`HasGap (2πm)` therefore concern that same evolution.

The vacuum is normalized and fixed; the above-threshold projection is nonzero
and kills the vacuum. An actual compact one-particle wave packet moves at the
explicit positive time `1/(2m)`. No private historical representation is
identified, and no generic reconstruction or local Reeh–Schlieder is claimed.
-/

noncomputable section
open MeasureTheory

namespace PhysProof.FreeScalarTranslationSpectrum

open BoseFockSpace FockAntiunitary

variable (m : ℝ) (hm : 0 < m)

/-- The same constructed joint PVM, on the actual free-scalar Fock space. -/
def momentumPVM : BorelPVM4 (ScalarFockSpace m hm) :=
  ScalarJointSpectralConstruction.pvm m

#check momentumPVM

/-- Both constructions use exactly the same density `1/(2 sqrt(‖p‖²+m²))`. -/
theorem massShellMeasure_eq : massShellMeasure m hm = MassShellLorentz.measure m := rfl

/-- Time is coordinate zero and the three spatial coordinates are unchanged. -/
theorem massShellEmbed_eq (p : PauliJordan.Momentum) :
    massShellEmbed m hm p = MassShellLorentz.shell m p := by
  ext i
  exact Fin.cases rfl (fun _ => rfl) i

/-- Exact positive Fourier frequency equality, including `2π` and every coordinate. -/
theorem frequency_eq (i : Fin 4) :
    ScalarJointSpectralConstruction.frequency m i = massShellCoordinateFrequency m hm i := by
  funext p
  rw [ScalarJointSpectralConstruction.frequency, massShellCoordinateFrequency,
    massShellEmbed_eq]

/-- The public one-particle coordinate translation is the actual spectral phase isometry. -/
theorem oneParticle_coordinate_eq_phase (i : Fin 4) (t : ℝ) :
    oneParticleTranslation m hm (Pi.single i t) =
      SymmetricL2Realization.phaseIsometry (MassShellLorentz.measure m)
        (ScalarJointSpectralConstruction.frequency m i)
        (ScalarJointSpectralConstruction.measurable_frequency m i) t := by
  apply LinearIsometry.ext
  intro u
  change (oneParticleTranslation m hm (Pi.single i t)).toContinuousLinearMap u = _
  rw [oneParticleTranslation_coordinate]
  change UnboundedOperator.phaseL2 (massShellCoordinateFrequency m hm i)
    (massShellCoordinateFrequency_measurable m hm i) t u =
    UnboundedOperator.phaseL2 (ScalarJointSpectralConstruction.frequency m i)
      (ScalarJointSpectralConstruction.measurable_frequency m i) t u
  simp only [frequency_eq m hm i]

/-- The public Poincare family restricts to the public pure-translation family.
Equality is earned on actual real tests and extended by their complex span density. -/
theorem poincareOneParticle_translation (a : MinkowskiSpace) :
    poincareOneParticle m hm (a, (1 : SL2C)) = oneParticleTranslation m hm a := by
  have he : (poincareOneParticle m hm (a, (1 : SL2C))).toContinuousLinearMap =
      (oneParticleTranslation m hm a).toContinuousLinearMap := by
    apply massShellRestriction_ext
    intro f
    exact (poincareOneParticle_restriction m hm (a, (1 : SL2C)) f).trans
      (oneParticleTranslation_restriction m hm a f).symm
  exact LinearIsometry.ext (fun u => DFunLike.congr_fun he u)

/-- The same exact identification holds on the full completed Fock space. -/
theorem poincare_translation (a : MinkowskiSpace) :
    poincare m hm (a, (1 : SL2C)) = translation m hm a := by
  unfold poincare translation
  rw [poincareOneParticle_translation]

/-- The joint PVM's coordinate exponentials are the actual public translations. -/
theorem coordinate_expOp_eq_translation (i : Fin 4) (t : ℝ) :
    ((momentumPVM m hm).marginalPVMB i).expOp t =
      translation m hm (Pi.single i t) := by
  have he := ScalarJointSpectralConstruction.expOp_eq_secondQuantization m i t
  have hq := congrArg (secondQuantization (OneParticleSpace m hm))
    (oneParticle_coordinate_eq_phase m hm i t)
  exact he.trans hq.symm

/-- Exact operator equality with the representation used by the algebra net. -/
theorem coordinate_expOp_eq_poincare (i : Fin 4) (t : ℝ) :
    ((momentumPVM m hm).marginalPVMB i).expOp t =
      poincare m hm ((Pi.single i t : MinkowskiSpace), (1 : SL2C)) := by
  rw [coordinate_expOp_eq_translation, poincare_translation]

/-- The net's isometric equivalence has precisely the same spectral action. -/
theorem coordinate_expOp_eq_net (i : Fin 4) (t : ℝ) (Ψ : ScalarFockSpace m hm) :
    ((momentumPVM m hm).marginalPVMB i).expOp t Ψ =
      FreeScalarLocalAlgebras.poincareFockEquiv m hm
        ((Pi.single i t : MinkowskiSpace), (1 : SL2C)) Ψ := by
  rw [coordinate_expOp_eq_poincare]
  rfl

/-- Antiunitary conjugation reverses the parameter with the same positive phase. -/
theorem conjugate_coordinate_expOp (i : Fin 4) (t : ℝ) (Ψ : ScalarFockSpace m hm) :
    (FockAntiunitary.massShell m hm).toFun
      (((momentumPVM m hm).marginalPVMB i).expOp t Ψ) =
      ((momentumPVM m hm).marginalPVMB i).expOp (-t)
        ((FockAntiunitary.massShell m hm).toFun Ψ) := by
  rw [coordinate_expOp_eq_translation, coordinate_expOp_eq_translation]
  have ha : -(Pi.single i t : MinkowskiSpace) = Pi.single i (-t) := by
    ext j
    by_cases hj : j = i <;> simp [Pi.single_apply, hj]
  simpa only [ha] using massShell_translation m hm (Pi.single i t) Ψ

/-- Genuine joint spectral support for the PVM that generates the public evolution. -/
theorem forwardCone_support (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S)
    (hcone : S ⊆ forwardLightConeᶜ) :
    (momentumPVM m hm).proj S hS = OrthogonalProjection.zero :=
  ScalarJointSpectralConstruction.pvm_support m S hS hcone

/-- A genuine gap, including a nonzero spectral projection above the threshold. -/
theorem energy_hasGap : ((momentumPVM m hm).marginalPVMB 0).HasGap (2 * Real.pi * m) := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  exact ScalarJointSpectralGap.hasGap_of_oneParticle_ne_zero m hm
    (massShellRestriction m hm f) hf

/-- The above-threshold spectral subspace is genuinely nonzero. -/
theorem above_threshold_ne_zero :
    ((momentumPVM m hm).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici ≠ OrthogonalProjection.zero :=
  (energy_hasGap m hm).2.2

/-- The complete joint PVM is nonzero. -/
theorem full_projection_ne_zero :
    (momentumPVM m hm).proj Set.univ MeasurableSet.univ ≠ OrthogonalProjection.zero :=
  ScalarJointSpectralConstruction.pvm_univ_ne_zero m

/-- The actual normalized vacuum is fixed by every coordinate evolution and is
annihilated by the above-threshold projection. -/
theorem vacuum_control :
    ‖vacuum (OneParticleSpace m hm)‖ = 1 ∧
    (∀ (i : Fin 4) (t : ℝ), ((momentumPVM m hm).marginalPVMB i).expOp t
      (vacuum (OneParticleSpace m hm)) = vacuum (OneParticleSpace m hm)) ∧
    (((momentumPVM m hm).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici).toClm (vacuum (OneParticleSpace m hm)) = 0 := by
  refine ⟨vacuum_norm _, ?_, ScalarJointSpectralGap.above_threshold_vacuum m hm⟩
  intro i t
  rw [coordinate_expOp_eq_translation]
  exact secondQuantization_vacuum _ _

/-- A continuous compact wave packet moves at a specific positive time. The
pointwise rest-momentum phase is promoted to an L² distinction using open-positive
measure, not by treating a singleton as having positive measure. -/
theorem temporal_oneParticle_control :
    ∃ h : SchwartzMap PauliJordan.Momentum ℂ,
      HasCompactSupport (h : PauliJordan.Momentum → ℂ) ∧ h 0 = 1 ∧
      let u : OneParticleSpace m hm := (h.memLp 2 (massShellMeasure m hm)).toLp h
      u ≠ 0 ∧ oneParticleTranslation m hm (Pi.single 0 (1 / (2 * m))) u ≠ u := by
  obtain ⟨h, hs, h0, hu, _⟩ := MassShellConjugation.compact_imaginary_control m hm
  let u : OneParticleSpace m hm := (h.memLp 2 (massShellMeasure m hm)).toLp h
  refine ⟨h, hs, h0, hu, ?_⟩
  intro he
  have he' : MassShellConjugation.coordinateTranslation m hm 0 (1 / (2 * m)) u = u := by
    rw [← oneParticleTranslation_coordinate]
    exact he
  have hu' := (h.memLp 2 (massShellMeasure m hm)).coeFn_toLp
  let phase : PauliJordan.Momentum → ℂ := fun p =>
    Complex.exp (Complex.I * (((1 / (2 * m)) *
      (2 * Real.pi * massShellEmbed m hm p 0) : ℝ) : ℂ))
  have hae : (fun p => phase p * h p) =ᵐ[massShellMeasure m hm] h := by
    have hp := MassShellConjugation.coordinateTranslation_coeFn m hm 0 (1 / (2 * m)) u
    rw [he'] at hp
    filter_upwards [hp, hu'] with p hp hu
    rw [hu] at hp
    exact hp.symm
  have hc : Continuous (fun p => phase p * h p) := by
    have hf : Continuous (fun p : PauliJordan.Momentum => massShellEmbed m hm p 0) :=
      (onShellEnergy_contDiff m hm).continuous
    have hp : Continuous phase :=
      Complex.continuous_exp.comp (continuous_const.mul
        (Complex.continuous_ofReal.comp
          (continuous_const.mul (continuous_const.mul hf))))
    exact hp.mul h.continuous
  have hz := congrFun ((Continuous.ae_eq_iff_eq (massShellMeasure m hm)
    hc h.continuous).mp hae) 0
  have he0 : massShellEmbed m hm (0 : PauliJordan.Momentum) 0 = m :=
    onShellEnergy_zero m hm
  have hπ : (1 / (2 * m)) * (2 * Real.pi * m) = Real.pi := by
    field_simp [ne_of_gt hm]
  have hphase : phase 0 = -1 := by
    dsimp [phase]
    rw [he0, hπ, mul_comm Complex.I, Complex.exp_pi_mul_I]
  rw [hphase, h0] at hz
  norm_num at hz

/-- An actual nonzero finite-particle Fock vector moves at time `1/(2m)` under
both the public time translation and the very same spectral exponential. -/
theorem temporal_motion_control :
    0 < 1 / (2 * m) ∧ ∃ Ψ : ScalarFockSpace m hm,
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧
      poincare m hm ((Pi.single 0 (1 / (2 * m)) : MinkowskiSpace), (1 : SL2C)) Ψ ≠ Ψ ∧
      ((momentumPVM m hm).marginalPVMB 0).expOp (1 / (2 * m)) Ψ ≠ Ψ := by
  refine ⟨by positivity, ?_⟩
  obtain ⟨h, _, _, hu, hmove⟩ := temporal_oneParticle_control m hm
  let u : OneParticleSpace m hm := (h.memLp 2 (massShellMeasure m hm)).toLp h
  let Ψ : ScalarFockSpace m hm := oneParticleEmbedding (OneParticleSpace m hm) u
  have hΨ : Ψ ≠ 0 := by
    intro hz
    exact hu ((oneParticleEmbedding (OneParticleSpace m hm)).injective
      (hz.trans (map_zero _).symm))
  have hpublic : poincare m hm
      ((Pi.single 0 (1 / (2 * m)) : MinkowskiSpace), (1 : SL2C)) Ψ ≠ Ψ := by
    rw [poincare_translation]
    intro he
    change translation m hm _ (oneParticleEmbedding _ u) = oneParticleEmbedding _ u at he
    rw [translation_oneParticle] at he
    exact hmove ((oneParticleEmbedding _).injective he)
  refine ⟨Ψ, hΨ, pureFock_mem_finiteParticle _ _ _, hpublic, ?_⟩
  rwa [coordinate_expOp_eq_poincare]

example : ((momentumPVM 1 one_pos).marginalPVMB 0).HasGap (2 * Real.pi) := by
  simpa using energy_hasGap 1 one_pos

#check coordinate_expOp_eq_poincare
#check energy_hasGap
#check temporal_motion_control

assert_pure_kernel momentumPVM
assert_pure_kernel massShellMeasure_eq
assert_pure_kernel massShellEmbed_eq
assert_pure_kernel frequency_eq
assert_pure_kernel oneParticle_coordinate_eq_phase
assert_pure_kernel poincareOneParticle_translation
assert_pure_kernel poincare_translation
assert_pure_kernel coordinate_expOp_eq_translation
assert_pure_kernel coordinate_expOp_eq_poincare
assert_pure_kernel coordinate_expOp_eq_net
assert_pure_kernel conjugate_coordinate_expOp
assert_pure_kernel forwardCone_support
assert_pure_kernel energy_hasGap
assert_pure_kernel above_threshold_ne_zero
assert_pure_kernel full_projection_ne_zero
assert_pure_kernel vacuum_control
assert_pure_kernel temporal_oneParticle_control
assert_pure_kernel temporal_motion_control

#print axioms coordinate_expOp_eq_poincare
#print axioms forwardCone_support
#print axioms energy_hasGap
#print axioms conjugate_coordinate_expOp
#print axioms temporal_motion_control

end PhysProof.FreeScalarTranslationSpectrum
