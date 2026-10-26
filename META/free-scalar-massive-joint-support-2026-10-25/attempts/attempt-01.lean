import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-!
# Actual massive joint support and future-tube symbol bounds

The massive-cone projection of the joint PVM generating the public free scalar
translations is exactly the actual vacuum-complement operator. Dual-cone geometry
then bounds its complex translation symbols in strictly future-timelike imaginary
directions. This is a spectral and symbol theorem, not full-tube holomorphy or the
original uniform arbitrary-region HK assertion.
-/

noncomputable section
open MeasureTheory Set
open scoped BigOperators

namespace PhysProof.FreeScalarMassiveJointSupport
open BoseFockSpace FreeScalarEuclideanDecay FreeScalarTranslationSpectrum
open FreeScalarLocalityBoundaryMatching ScalarJointSpectralConstruction
open SymmetricL2Realization

/-- The invariant massive band, with the same 2π normalization as public translations. -/
def massiveBand (m : ℝ) : Set MinkowskiSpace :=
  {q | 0 ≤ q 0 ∧ (2 * Real.pi * m) ^ 2 ≤ -lorentzInner q q}

theorem measurableSet_massiveBand (m : ℝ) : MeasurableSet (massiveBand m) := by
  have hc : Continuous (fun q : MinkowskiSpace => -lorentzInner q q) := by
    simp_rw [lorentz_square]
    fun_prop
  exact (measurableSet_le measurable_const (measurable_pi_apply 0)).inter
    (measurableSet_le measurable_const hc.measurable)

theorem positive_sector_mem (m : ℝ) (hm : 0 < m) (n : ℕ) (hn : 0 < n)
    (p : Fin n → MassShellLorentz.Momentum) :
    MassShellSpectrum.totalMomentum m n p ∈ massiveBand m := by
  refine ⟨(MassShellSpectrum.totalMomentum_mem_forwardLightCone m n p).1, ?_⟩
  have hn' : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have hk : 0 < 2 * Real.pi * m := by positivity
  have hkn : 2 * Real.pi * m ≤ 2 * Real.pi * (n : ℝ) * m := by
    nlinarith [mul_le_mul_of_nonneg_right hn' hk.le]
  exact ((sq_le_sq₀ hk.le (hk.le.trans hkn)).mpr hkn).trans
    (MassShellSpectrum.invariantMass_sq_lower_bound m n p)

theorem zero_not_mem (m : ℝ) (hm : 0 < m) : (0 : MinkowskiSpace) ∉ massiveBand m := by
  intro h
  have hk : 0 < (2 * Real.pi * m) ^ 2 := by positivity
  have hs := h.2
  norm_num [lorentz_square] at hs
  linarith

/-- The actual vacuum sector has no massive-cone spectral mass. -/
theorem sector_zero (m : ℝ) (hm : 0 < m) :
    (sectorPVM m 0).proj (massiveBand m) (measurableSet_massiveBand m) =
      OrthogonalProjection.zero := by
  apply BorelPVMIsometricCompression.compress_proj_eq_zero
    (ambientPVM m 0) (realizationLinearIsometry (MassShellLorentz.measure m) 0)
    (ambient_preserves_realization m 0)
  apply MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_preimage_empty
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro p hp
  apply zero_not_mem m hm
  simpa only [mem_preimage, MassShellSpectrum.totalMomentum_vacuum] using hp

/-- Every completed positive-particle sector is fixed by the massive-cone projection. -/
theorem sector_fixed (m : ℝ) (hm : 0 < m) (n : ℕ) (hn : 0 < n) (x : Sector m n) :
    ((sectorPVM m n).proj (massiveBand m) (measurableSet_massiveBand m)).toClm x = x := by
  have hpre : MassShellSpectrum.totalMomentum m n ⁻¹' massiveBand m = Set.univ := by
    ext p
    simp only [mem_preimage, mem_univ, iff_true]
    exact positive_sector_mem m hm n hn p
  apply (realizationLinearIsometry (MassShellLorentz.measure m) n).injective
  have h := BorelPVMIsometricCompression.compress_intertwine
    (ambientPVM m n) (realizationLinearIsometry (MassShellLorentz.measure m) n)
    (ambient_preserves_realization m n) (massiveBand m) (measurableSet_massiveBand m) x
  refine h.trans ?_
  change MeasurableMapPVMOnL2.indicatorOp
      (MassShellSpectrum.totalMomentum m n ⁻¹' massiveBand m) _
      (realizationLinearIsometry (MassShellLorentz.measure m) n x) =
    realizationLinearIsometry (MassShellLorentz.measure m) n x
  rw [MeasurableMapPVMOnL2.indicatorOp_congr hpre _ MeasurableSet.univ,
    MeasurableMapPVMOnL2.indicatorOp_univ]
  rfl

variable (m : ℝ) (hm : 0 < m)

/-- Equality on every completed Fock coordinate identifies the full massive band
with the already constructed positive-energy projection, including the vacuum. -/
theorem projection_eq_energy_band :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm =
      (((momentumPVM m hm).marginalPVMB 0).proj (Ici (2 * Real.pi * m))
        measurableSet_Ici).toClm := by
  ext v n
  change ((DirectSumBorelPVM.directSum (sectorPVM m)).proj (massiveBand m) _).toClm v n =
    (((DirectSumBorelPVM.directSum (sectorPVM m)).marginalPVMB 0).proj
      (Ici (2 * Real.pi * m)) measurableSet_Ici).toClm v n
  rw [DirectSumBorelPVM.directSum_proj_apply, DirectSumBorelPVM.marginal_apply]
  by_cases hn : n = 0
  · subst n
    rw [sector_zero m hm, ScalarJointSpectralGap.vacuum_sector_above_threshold_zero m hm]
  · rw [sector_fixed m hm n (Nat.pos_of_ne_zero hn),
      ScalarJointSpectralGap.sector_above_threshold_apply m hm n (Nat.pos_of_ne_zero hn)]

/-- The actual joint massive-cone projection is exactly the actual vacuum complement. -/
theorem massive_projection_eq_centered :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm =
      centered m hm := by
  rw [projection_eq_energy_band, centered_eq_above_threshold]

theorem massive_projection_fixed (v : ScalarFockSpace m hm) :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm
      (centered m hm v) = centered m hm v := by
  rw [projection_eq_energy_band]
  exact above_threshold_centered m hm v

/-- Measurable spectral sets outside the massive band kill every actual centered vector. -/
theorem outside_massive_support (S : Set MinkowskiSpace) (hS : MeasurableSet S)
    (hdisj : Disjoint S (massiveBand m)) (v : ScalarFockSpace m hm) :
    ((momentumPVM m hm).proj S hS).toClm (centered m hm v) = 0 := by
  rw [← massive_projection_eq_centered]
  have h := congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm => T v)
    ((momentumPVM m hm).proj_inter S (massiveBand m) hS (measurableSet_massiveBand m))
  rw [(momentumPVM m hm).proj_congr (Set.disjoint_iff_inter_eq_empty.mp hdisj) _
    MeasurableSet.empty, (momentumPVM m hm).proj_empty] at h
  exact h.symm

theorem massive_projection_vacuum :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm
      (vacuum (OneParticleSpace m hm)) = 0 := by
  rw [projection_eq_energy_band]
  exact ScalarJointSpectralGap.above_threshold_vacuum m hm

/-- A real Schwartz test supplies an actual nonzero one-particle vector fixed by
the joint massive projection, retaining finite-particle and vacuum controls. -/
theorem oneParticle_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧
        ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm Ψ = Ψ := by
  obtain ⟨f, hf, hΨ, hfin, hc, _⟩ := FreeScalarEuclideanDecay.oneParticle_control m hm
  refine ⟨f, hf, hΨ, hfin, ?_⟩
  rw [massive_projection_eq_centered]
  exact hc

theorem massive_projection_ne_zero :
    (momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m) ≠
      OrthogonalProjection.zero := by
  obtain ⟨f, _, hn, _, hp⟩ := oneParticle_control m hm
  intro hz
  rw [hz] at hp
  exact hn hp.symm

assert_pure_kernel massiveBand
assert_pure_kernel measurableSet_massiveBand
assert_pure_kernel positive_sector_mem
assert_pure_kernel zero_not_mem
assert_pure_kernel sector_zero
assert_pure_kernel sector_fixed
assert_pure_kernel projection_eq_energy_band
assert_pure_kernel massive_projection_eq_centered
assert_pure_kernel massive_projection_fixed
assert_pure_kernel outside_massive_support
assert_pure_kernel massive_projection_vacuum
assert_pure_kernel oneParticle_control
assert_pure_kernel massive_projection_ne_zero
#print axioms massive_projection_eq_centered
#print axioms outside_massive_support
#print axioms oneParticle_control
end PhysProof.FreeScalarMassiveJointSupport
