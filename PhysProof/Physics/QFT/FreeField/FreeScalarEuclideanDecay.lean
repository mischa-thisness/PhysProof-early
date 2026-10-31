import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumSpectralProjection
import PhysProof.Physics.QFT.Constructive.SpectralCorrelationDecay

/-!
# Euclidean decay for the actual free scalar field

The energy marginal of the PVM generating the public translations defines the
Euclidean semigroup. Its zero-energy projection is the actual vacuum rank-one
operator, and the complementary spectral support starts at `2 * π * m`.
Consequently the centered operator and every connected two-state correlation
decay with this rate. These are Euclidean-time estimates, not spacelike
clustering or generic Osterwalder--Schrader reconstruction.
-/

noncomputable section
open MeasureTheory

namespace PhysProof.FreeScalarEuclideanDecay
open BoseFockSpace

variable (m : ℝ) (hm : 0 < m)

/-- The Laplace calculus of the same energy PVM that generates public translations. -/
def evolution (τ : ℝ) (hτ : 0 ≤ τ) :
    BoseFockSpace (OneParticleSpace m hm) →L[ℂ] BoseFockSpace (OneParticleSpace m hm) :=
  SpectralCorrelationDecay.laplaceOp
    ((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0) τ hτ

/-- Projection onto the normalized, actual Fock vacuum. -/
def vacuumProjection :
    BoseFockSpace (OneParticleSpace m hm) →L[ℂ] BoseFockSpace (OneParticleSpace m hm) :=
  InnerProductSpace.rankOne ℂ (vacuum (OneParticleSpace m hm))
    (vacuum (OneParticleSpace m hm))

/-- Remove the actual vacuum component. -/
def centered :
    BoseFockSpace (OneParticleSpace m hm) →L[ℂ] BoseFockSpace (OneParticleSpace m hm) :=
  ContinuousLinearMap.id ℂ (BoseFockSpace (OneParticleSpace m hm)) - vacuumProjection m hm

/-- The connected correlation subtracts the actual normalized vacuum coefficient. -/
def connected (u v : BoseFockSpace (OneParticleSpace m hm)) (τ : ℝ) (hτ : 0 ≤ τ) : ℂ :=
  inner ℂ u (evolution m hm τ hτ v) -
    inner ℂ u (vacuum (OneParticleSpace m hm)) *
      inner ℂ (vacuum (OneParticleSpace m hm)) v

theorem vacuumProjection_eq_zeroProjection : vacuumProjection m hm =
    SpectralCorrelationDecay.zeroProjection
      ((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0) :=
  (FreeScalarVacuumSpectralProjection.zero_energy_eq_rankOne m hm).symm

theorem centered_eq_above_threshold : centered m hm =
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      (Set.Ici (2 * Real.pi * m)) measurableSet_Ici).toClm :=
  (FreeScalarVacuumSpectralProjection.above_threshold_eq_id_sub_rankOne m hm).symm

theorem centered_eq_spectral (v : BoseFockSpace (OneParticleSpace m hm)) : centered m hm v =
    SpectralCorrelationDecay.centered
      ((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0) v := by
  change v - vacuumProjection m hm v = v - _
  rw [vacuumProjection_eq_zeroProjection]
  rfl

theorem above_threshold_centered (v : BoseFockSpace (OneParticleSpace m hm)) :
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      (Set.Ici (2 * Real.pi * m)) measurableSet_Ici).toClm (centered m hm v) =
      centered m hm v := by
  rw [centered_eq_above_threshold]
  exact (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
    (Set.Ici (2 * Real.pi * m)) measurableSet_Ici).apply_apply v

theorem norm_centered_le (v : BoseFockSpace (OneParticleSpace m hm)) : ‖centered m hm v‖ ≤ ‖v‖ := by
  rw [centered_eq_above_threshold]
  exact (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
    (Set.Ici (2 * Real.pi * m)) measurableSet_Ici).norm_apply_le v

/-- The actual evolution begins at the identity. -/
theorem evolution_zero : evolution m hm 0 (le_refl 0) =
    ContinuousLinearMap.id ℂ (BoseFockSpace (OneParticleSpace m hm)) :=
  SpectralCorrelationDecay.laplaceOp_zero _

/-- Composition adds nonnegative Euclidean times. -/
theorem evolution_add {τ₁ τ₂ : ℝ} (hτ₁ : 0 ≤ τ₁) (hτ₂ : 0 ≤ τ₂) :
    (evolution m hm τ₁ hτ₁).comp (evolution m hm τ₂ hτ₂) =
      evolution m hm (τ₁ + τ₂) (add_nonneg hτ₁ hτ₂) :=
  SpectralCorrelationDecay.laplaceOp_add _ hτ₁ hτ₂

theorem evolution_vacuumProjection (τ : ℝ) (hτ : 0 ≤ τ)
    (v : BoseFockSpace (OneParticleSpace m hm)) :
    evolution m hm τ hτ (vacuumProjection m hm v) = vacuumProjection m hm v := by
  rw [vacuumProjection_eq_zeroProjection]
  exact SpectralCorrelationDecay.laplaceOp_zeroProjection _ τ hτ v

/-- The normalized vacuum is fixed at every nonnegative Euclidean time. -/
theorem evolution_vacuum (τ : ℝ) (hτ : 0 ≤ τ) :
    evolution m hm τ hτ (vacuum (OneParticleSpace m hm)) = vacuum (OneParticleSpace m hm) := by
  have hfix : vacuumProjection m hm (vacuum (OneParticleSpace m hm)) =
      vacuum (OneParticleSpace m hm) := by
    change inner ℂ (vacuum (OneParticleSpace m hm)) (vacuum (OneParticleSpace m hm)) •
      vacuum (OneParticleSpace m hm) = _
    rw [vacuum_inner_self, one_smul]
  simpa only [hfix] using evolution_vacuumProjection m hm τ hτ (vacuum (OneParticleSpace m hm))

theorem evolution_centered (τ : ℝ) (hτ : 0 ≤ τ) (v : BoseFockSpace (OneParticleSpace m hm)) :
    evolution m hm τ hτ (centered m hm v) =
      evolution m hm τ hτ v - vacuumProjection m hm v := by
  change evolution m hm τ hτ (v - vacuumProjection m hm v) = _
  rw [map_sub, evolution_vacuumProjection]

/-- Exponential decay of every vector after removing its vacuum component. -/
theorem norm_evolution_centered_le (τ : ℝ) (hτ : 0 ≤ τ)
    (v : BoseFockSpace (OneParticleSpace m hm)) :
    ‖evolution m hm τ hτ (centered m hm v)‖ ≤
      Real.exp (-(2 * Real.pi * m) * τ) * ‖centered m hm v‖ :=
  SpectralCorrelationDecay.norm_laplaceOp_le_of_gapped _ hτ (above_threshold_centered m hm v)

theorem norm_sub_vacuum_le (τ : ℝ) (hτ : 0 ≤ τ) (v : BoseFockSpace (OneParticleSpace m hm)) :
    ‖evolution m hm τ hτ v - vacuumProjection m hm v‖ ≤
      Real.exp (-(2 * Real.pi * m) * τ) * ‖centered m hm v‖ := by
  rw [← evolution_centered]
  exact norm_evolution_centered_le m hm τ hτ v

/-- The actual operator approaches the vacuum projection in operator norm. -/
theorem norm_evolution_sub_vacuumProjection_le (τ : ℝ) (hτ : 0 ≤ τ) :
    ‖evolution m hm τ hτ - vacuumProjection m hm‖ ≤ Real.exp (-(2 * Real.pi * m) * τ) := by
  apply ContinuousLinearMap.opNorm_le_bound _ (Real.exp_pos _).le
  intro v
  exact (norm_sub_vacuum_le m hm τ hτ v).trans
    (mul_le_mul_of_nonneg_left (norm_centered_le m hm v) (Real.exp_pos _).le)

/-- Exact centered-state expression for the connected correlation. -/
theorem connected_eq_centered (u v : BoseFockSpace (OneParticleSpace m hm)) (τ : ℝ) (hτ : 0 ≤ τ) :
    connected m hm u v τ hτ =
      inner ℂ (centered m hm u) (evolution m hm τ hτ (centered m hm v)) := by
  rw [centered_eq_spectral, centered_eq_spectral]
  have h := SpectralCorrelationDecay.sub_zeroEnergy_eq_centered
    ((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0) u v τ hτ
  rw [← vacuumProjection_eq_zeroProjection m hm] at h
  change inner ℂ u (evolution m hm τ hτ v) -
    inner ℂ u (inner ℂ (vacuum (OneParticleSpace m hm)) v •
      vacuum (OneParticleSpace m hm)) = _ at h
  have h1 : connected m hm u v τ hτ =
      inner ℂ u (evolution m hm τ hτ v) -
        inner ℂ u (inner ℂ (vacuum (OneParticleSpace m hm)) v •
          vacuum (OneParticleSpace m hm)) :=
    congrArg (fun z => inner ℂ u (evolution m hm τ hτ v) - z)
      ((mul_comm _ _).trans (inner_smul_right (𝕜 := ℂ)
        (E := BoseFockSpace (OneParticleSpace m hm))
        u (vacuum (OneParticleSpace m hm))
        (inner ℂ (vacuum (OneParticleSpace m hm)) v)).symm)
  exact h1.trans h

/-- Two-state connected decay, with both actual centered norms and prefactor one. -/
theorem norm_connected_le (u v : BoseFockSpace (OneParticleSpace m hm)) (τ : ℝ) (hτ : 0 ≤ τ) :
    ‖connected m hm u v τ hτ‖ ≤ Real.exp (-(2 * Real.pi * m) * τ) *
      ‖centered m hm u‖ * ‖centered m hm v‖ := by
  rw [connected_eq_centered]
  exact SpectralCorrelationDecay.norm_correlation_le_of_gapped _ hτ _
    (above_threshold_centered m hm v)

/-- A real test gives a nonzero excitation with nonzero connected correlation at
zero time and strict norm contraction at every positive Euclidean time. -/
theorem oneParticle_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧ centered m hm Ψ = Ψ ∧
      connected m hm Ψ Ψ 0 (le_refl 0) ≠ 0 ∧
      ∀ τ : ℝ, ∀ hτ : 0 < τ, ‖evolution m hm τ hτ.le Ψ‖ < ‖Ψ‖ := by
  obtain ⟨f, hf, hΨ, hfin, _, habove⟩ :=
    FreeScalarVacuumSpectralProjection.oneParticle_control m hm
  let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
  have hc : centered m hm Ψ = Ψ := by
    rw [centered_eq_above_threshold]
    exact habove
  refine ⟨f, hf, hΨ, hfin, hc, ?_, ?_⟩
  · rw [connected_eq_centered, hc, evolution_zero]
    exact inner_self_ne_zero.mpr hΨ
  · intro τ hτ
    have hb := norm_evolution_centered_le m hm τ hτ.le Ψ
    rw [hc] at hb
    have he : Real.exp (-(2 * Real.pi * m) * τ) < 1 := by
      apply Real.exp_lt_one_iff.mpr
      have : 0 < 2 * Real.pi * m * τ := by positivity
      nlinarith
    exact hb.trans_lt (by simpa only [one_mul] using
      mul_lt_mul_of_pos_right he (norm_pos_iff.mpr hΨ))

example (τ : ℝ) (hτ : 0 ≤ τ) :
    ‖evolution 1 one_pos τ hτ - vacuumProjection 1 one_pos‖ ≤
      Real.exp (-(2 * Real.pi * 1) * τ) :=
  norm_evolution_sub_vacuumProjection_le 1 one_pos τ hτ

#check evolution
#check norm_evolution_sub_vacuumProjection_le
#check norm_connected_le
#check oneParticle_control
assert_pure_kernel evolution
assert_pure_kernel vacuumProjection
assert_pure_kernel centered
assert_pure_kernel connected
assert_pure_kernel vacuumProjection_eq_zeroProjection
assert_pure_kernel centered_eq_above_threshold
assert_pure_kernel centered_eq_spectral
assert_pure_kernel above_threshold_centered
assert_pure_kernel norm_centered_le
assert_pure_kernel evolution_zero
assert_pure_kernel evolution_add
assert_pure_kernel evolution_vacuumProjection
assert_pure_kernel evolution_vacuum
assert_pure_kernel evolution_centered
assert_pure_kernel norm_evolution_centered_le
assert_pure_kernel norm_sub_vacuum_le
assert_pure_kernel norm_evolution_sub_vacuumProjection_le
assert_pure_kernel connected_eq_centered
assert_pure_kernel norm_connected_le
assert_pure_kernel oneParticle_control
#print axioms evolution_vacuum
#print axioms evolution_add
#print axioms norm_evolution_sub_vacuumProjection_le
#print axioms norm_connected_le
#print axioms oneParticle_control

end PhysProof.FreeScalarEuclideanDecay
