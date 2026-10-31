import PhysProof.Physics.QFT.FreeField.FreeScalarTranslationSpectrum

/-!
# The actual free-scalar vacuum spectral projection

The zero-energy projection of the momentum PVM that generates the public
translations is exactly the rank-one projection onto the normalized vacuum.
Completion adds no new zero-particle directions, and strict positive mass puts
every positive-particle configuration above zero energy. The proof uses the
actual sector indicator projections, compression and Hilbert direct sum.
-/

noncomputable section
open MeasureTheory

namespace PhysProof.FreeScalarVacuumSpectralProjection
open BoseFockSpace ScalarJointSpectralConstruction SymmetricL2Realization

/-- The completed zero-particle sector still consists of the vacuum line. -/
theorem zero_sector_eq_inner_smul (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] (x : BosonNParticleSpace H 0) :
    x = inner ℂ (pureTensor H 0 Fin.elim0) x • pureTensor H 0 Fin.elim0 := by
  let C : BosonNParticleSpaceAlg H 0 →L[ℂ]
      UniformSpace.Completion (BosonNParticleSpaceAlg H 0) := UniformSpace.Completion.toComplL
  let v : UniformSpace.Completion (BosonNParticleSpaceAlg H 0) := C (vacuumAlg H)
  have hv : inner ℂ v v = 1 := by
    change inner ℂ (pureTensor H 0 Fin.elim0) (pureTensor H 0 Fin.elim0) = 1
    rw [inner_pureTensor]
    simp
  have he (y : UniformSpace.Completion (BosonNParticleSpaceAlg H 0)) :
      y = inner ℂ v y • v := by
    have hcont : Continuous (fun a : UniformSpace.Completion (BosonNParticleSpaceAlg H 0) =>
        inner ℂ v a • v) :=
      (Continuous.inner (𝕜 := ℂ) continuous_const continuous_id).smul continuous_const
    refine UniformSpace.Completion.induction_on y
      (isClosed_eq continuous_id hcont) ?_
    intro a
    obtain ⟨c, ha⟩ := sym_zero_pure_form H a
    have hc : C a = c • v := by
      rw [ha]
      exact C.map_smul c _
    change C a = inner ℂ v (C a) • v
    rw [hc, inner_smul_right, hv, mul_one]
  exact he x

/-- Compression of the actual zero-energy indicator fixes the zero sector. -/
theorem sector_zero_energy_vacuum (m : ℝ) (x : Sector m 0) :
    (((sectorPVM m 0).marginalPVMB 0).proj ({0} : Set ℝ)
      (measurableSet_singleton 0)).toClm x = x := by
  let S : Set (Fin 4 → ℝ) := (fun q => q 0) ⁻¹' ({0} : Set ℝ)
  have hS : MeasurableSet S := (measurableSet_singleton 0).preimage (measurable_pi_apply 0)
  have hpre : MassShellSpectrum.totalMomentum m 0 ⁻¹' S = Set.univ := by
    ext p
    simp [S, MassShellSpectrum.totalMomentum_vacuum]
  apply (realizationLinearIsometry (MassShellLorentz.measure m) 0).injective
  have hi := BorelPVMIsometricCompression.compress_intertwine
    (ambientPVM m 0) (realizationLinearIsometry (MassShellLorentz.measure m) 0)
    (ambient_preserves_realization m 0) S hS x
  refine hi.trans ?_
  change MeasurableMapPVMOnL2.indicatorOp
    (MassShellSpectrum.totalMomentum m 0 ⁻¹' S)
    (hS.preimage (MassShellSpectrum.measurable_totalMomentum m 0))
    (realizationLinearIsometry (MassShellLorentz.measure m) 0 x) = _
  rw [MeasurableMapPVMOnL2.indicatorOp_congr hpre _ MeasurableSet.univ,
    MeasurableMapPVMOnL2.indicatorOp_univ]
  rfl

/-- Strictly positive mass excludes zero energy in every positive sector. -/
theorem sector_zero_energy_positive (m : ℝ) (hm : 0 < m) (n : ℕ) (hn : 0 < n) :
    ((sectorPVM m n).marginalPVMB 0).proj ({0} : Set ℝ)
      (measurableSet_singleton 0) = OrthogonalProjection.zero := by
  apply BorelPVMIsometricCompression.compress_proj_eq_zero
    (ambientPVM m n) (realizationLinearIsometry (MassShellLorentz.measure m) n)
    (ambient_preserves_realization m n)
  apply MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_preimage_empty
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro p hp
  change MassShellSpectrum.totalMomentum m n p 0 ∈ ({0} : Set ℝ) at hp
  have hzero := Set.mem_singleton_iff.mp hp
  have hbound := MassShellSpectrum.positive_sector_energy_gap m hm n hn p
  have hpos : 0 < 2 * Real.pi * m := by positivity
  rw [hzero] at hbound
  exact (not_le_of_gt hpos) hbound

variable (m : ℝ) (hm : 0 < m)

/-- The actual spectral zero-energy operator, on all completed Fock vectors. -/
theorem zero_energy_eq_rankOne :
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      ({0} : Set ℝ) (measurableSet_singleton 0)).toClm =
      InnerProductSpace.rankOne ℂ (vacuum (OneParticleSpace m hm))
        (vacuum (OneParticleSpace m hm)) := by
  apply ContinuousLinearMap.ext
  intro Ψ
  let Φ : BoseFockSpace (OneParticleSpace m hm) := Ψ
  apply Subtype.ext
  funext n
  let x : Sector m n := Φ.1 n
  change ((((sectorPVM m n).marginalPVMB 0).proj ({0} : Set ℝ)
    (measurableSet_singleton 0)).toClm x) =
    (@inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ (vacuum (OneParticleSpace m hm)) Φ •
      vacuum (OneParticleSpace m hm)).1 n
  have hi : @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ (vacuum (OneParticleSpace m hm)) Φ =
      inner ℂ (pureTensor (OneParticleSpace m hm) 0 Fin.elim0) (Φ.1 0) :=
    lp.inner_single_left 0 _ _
  cases n with
  | zero =>
    refine (sector_zero_energy_vacuum m x).trans ?_
    change Φ.1 0 = @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _
      (vacuum (OneParticleSpace m hm)) Φ •
      (pureTensor (OneParticleSpace m hm) 0 Fin.elim0)
    rw [hi]
    exact zero_sector_eq_inner_smul (OneParticleSpace m hm) (Φ.1 0)
  | succ n =>
    rw [sector_zero_energy_positive m hm (n + 1) (by omega)]
    change (0 : BosonNParticleSpace (OneParticleSpace m hm) (n + 1)) =
      @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ (vacuum (OneParticleSpace m hm)) Φ •
        (vacuum (OneParticleSpace m hm)).1 (n + 1)
    have hz : (vacuum (OneParticleSpace m hm)).1 (n + 1) = 0 :=
      lp.single_apply_ne 2 0 _ (by omega)
    rw [hz, smul_zero]

/-- The same energy-zero projection fixes the actual normalized vacuum. -/
theorem vacuum_control :
    ‖vacuum (OneParticleSpace m hm)‖ = 1 ∧
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      ({0} : Set ℝ) (measurableSet_singleton 0)).toClm
        (vacuum (OneParticleSpace m hm)) = vacuum (OneParticleSpace m hm) := by
  refine ⟨vacuum_norm _, ?_⟩
  rw [zero_energy_eq_rankOne]
  change inner ℂ (vacuum (OneParticleSpace m hm)) (vacuum (OneParticleSpace m hm)) •
    vacuum (OneParticleSpace m hm) = vacuum (OneParticleSpace m hm)
  rw [vacuum_inner_self, one_smul]

/-- The actual above-threshold spectral subspace is the vacuum orthogonal complement. -/
theorem above_threshold_eq_id_sub_rankOne :
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      (Set.Ici (2 * Real.pi * m)) measurableSet_Ici).toClm =
      ContinuousLinearMap.id ℂ (BoseFockSpace (OneParticleSpace m hm)) -
        InnerProductSpace.rankOne ℂ (vacuum (OneParticleSpace m hm))
          (vacuum (OneParticleSpace m hm)) := by
  apply eq_sub_iff_add_eq.mpr
  rw [← zero_energy_eq_rankOne]
  apply ContinuousLinearMap.ext
  intro Ψ
  let Φ : BoseFockSpace (OneParticleSpace m hm) := Ψ
  apply Subtype.ext
  funext n
  let x : Sector m n := Φ.1 n
  change (((sectorPVM m n).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
    measurableSet_Ici).toClm x +
      (((sectorPVM m n).marginalPVMB 0).proj ({0} : Set ℝ)
        (measurableSet_singleton 0)).toClm x = x
  cases n with
  | zero =>
    rw [ScalarJointSpectralGap.vacuum_sector_above_threshold_zero m hm,
      sector_zero_energy_vacuum m x]
    exact zero_add _
  | succ n =>
    rw [ScalarJointSpectralGap.sector_above_threshold_apply m hm (n + 1) (by omega) x,
      sector_zero_energy_positive m hm (n + 1) (by omega)]
    exact add_zero _

/-- Every actual embedded one-particle vector is killed by the zero-energy projection. -/
theorem zero_energy_oneParticle (f : OneParticleSpace m hm) :
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      ({0} : Set ℝ) (measurableSet_singleton 0)).toClm
        (oneParticleEmbedding (OneParticleSpace m hm) f) = 0 := by
  let x : Sector m 1 := (pureTensor (OneParticleSpace m hm) 1).toMultilinearMap (Fin.snoc 0 f)
  change ((DirectSumBorelPVM.directSum (sectorPVM m)).proj
    ((fun q : Fin 4 → ℝ => q 0) ⁻¹' ({0} : Set ℝ)) _).toClm (lp.single 2 1 x) = 0
  rw [DirectSumBorelPVM.directSum_single]
  change lp.single 2 1 ((((sectorPVM m 1).marginalPVMB 0).proj ({0} : Set ℝ)
    (measurableSet_singleton 0)).toClm x) = 0
  rw [sector_zero_energy_positive m hm 1 one_pos]
  simp [OrthogonalProjection.zero]

/-- A real spacetime test supplies an actual nonzero one-particle excitation,
killed at zero energy and fixed above the massive threshold. -/
theorem oneParticle_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧
      (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
        ({0} : Set ℝ) (measurableSet_singleton 0)).toClm Ψ = 0 ∧
      (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
        (Set.Ici (2 * Real.pi * m)) measurableSet_Ici).toClm Ψ = Ψ := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
  have hΨ : Ψ ≠ 0 := by
    intro hz
    exact hf ((oneParticleEmbedding (OneParticleSpace m hm)).injective
      (hz.trans (map_zero _).symm))
  refine ⟨f, hf, hΨ, pureFock_mem_finiteParticle _ _ _, zero_energy_oneParticle m hm _, ?_⟩
  rw [above_threshold_eq_id_sub_rankOne, ← zero_energy_eq_rankOne]
  change Ψ - _ = Ψ
  exact (congrArg (fun z : BoseFockSpace (OneParticleSpace m hm) => Ψ - z)
    (zero_energy_oneParticle m hm (massShellRestriction m hm f))).trans (sub_zero Ψ)

/-- The vacuum spectral projection is nonzero and is not the identity operator. -/
theorem projection_nondegenerate_control :
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      ({0} : Set ℝ) (measurableSet_singleton 0)).toClm ≠ 0 ∧
    (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).proj
      ({0} : Set ℝ) (measurableSet_singleton 0)).toClm ≠
        ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  constructor
  · intro hz
    have hfix := (vacuum_control m hm).2
    rw [hz] at hfix
    exact ScalarJointSpectralGap.vacuum_control_nonzero m hfix.symm
  · intro hid
    obtain ⟨f, _, hn, _, hz, _⟩ := oneParticle_control m hm
    rw [hid] at hz
    exact hn hz

example : (((FreeScalarTranslationSpectrum.momentumPVM 1 one_pos).marginalPVMB 0).proj
    ({0} : Set ℝ) (measurableSet_singleton 0)).toClm =
      InnerProductSpace.rankOne ℂ (vacuum (OneParticleSpace 1 one_pos))
        (vacuum (OneParticleSpace 1 one_pos)) := zero_energy_eq_rankOne 1 one_pos

#check zero_sector_eq_inner_smul
#check zero_energy_eq_rankOne
#check above_threshold_eq_id_sub_rankOne
#check oneParticle_control
assert_pure_kernel zero_sector_eq_inner_smul
assert_pure_kernel sector_zero_energy_vacuum
assert_pure_kernel sector_zero_energy_positive
assert_pure_kernel zero_energy_eq_rankOne
assert_pure_kernel vacuum_control
assert_pure_kernel above_threshold_eq_id_sub_rankOne
assert_pure_kernel zero_energy_oneParticle
assert_pure_kernel oneParticle_control
assert_pure_kernel projection_nondegenerate_control
#print axioms zero_sector_eq_inner_smul
#print axioms zero_energy_eq_rankOne
#print axioms above_threshold_eq_id_sub_rankOne
#print axioms oneParticle_control
#print axioms projection_nondegenerate_control

end PhysProof.FreeScalarVacuumSpectralProjection
