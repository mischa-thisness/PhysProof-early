/-
Copyright (c) 2026 PhysProof contributors. Released under CC0 1.0 as described in LICENSE.
-/
import PhysProof.Physics.QFT.FreeField.ScalarJointSpectralConstruction

/-!
# A genuine gap for the constructed scalar momentum measure

The positive-particle sectors are entirely above the threshold `2πm`. An actual
nonzero one-particle vector therefore witnesses nonzero spectral mass there,
while the previously constructed projection vanishes on the open gap interval.
This module proves `BorelPVM.HasGap (2πm)` only; it does not prove sharpness or
give an exact spectrum description. No locality, Wightman structure, or
spectral-gap hypothesis is used here.

Sharpness, for this same marginal and this same `BorelPVM.HasGap`, is proved
downstream, not here: `WightmanTie.freeWightman_hasMassGap_iff`
(`PhysProof/Physics/QFT/HKClustering/WightmanFreeRealization.lean`) gives, for
`0 < m`, `hasMassGap Δ ↔ 0 < Δ ∧ Δ ≤ 2πm` for `WightmanTie.freeWightman m hm`.
There `hasMassGap Δ` is `HasGap Δ` of the theory's energy PVM, which
`WightmanTie.freeWightman_pvm_eq` identifies with `FredenhagenFreeNet.energyPVM`,
defined as `(pvm m).marginalPVMB 0` through
`FreeScalarTranslationSpectrum.momentumPVM`. That proof uses more than this
module: `HasGap Δ` for `Δ > 2πm` is excluded through Fredenhagen's theorem on the
free net's local algebras and the collar-clustering rate cap
(`FredenhagenSharp.free_gappedVacuum_iff`), not through a spectral computation.
It does not describe the rest of the spectrum either.
-/

noncomputable section
open MeasureTheory
namespace PhysProof.ScalarJointSpectralGap
open ScalarJointSpectralConstruction SymmetricL2Realization

/-- Every positive-particle sector is fixed by the above-threshold projection. -/
theorem sector_above_threshold_apply (m : ℝ) (hm : 0 < m) (n : ℕ) (hn : 0 < n)
    (x : Sector m n) :
    (((sectorPVM m n).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici).toClm x = x := by
  let S : Set (Fin 4 → ℝ) := (fun q => q 0) ⁻¹' Set.Ici (2 * Real.pi * m)
  have hS : MeasurableSet S := measurableSet_Ici.preimage (measurable_pi_apply 0)
  have hpre : MassShellSpectrum.totalMomentum m n ⁻¹' S = Set.univ := by
    ext p
    simp only [Set.mem_preimage, Set.mem_univ, iff_true]
    exact MassShellSpectrum.positive_sector_energy_gap m hm n hn p
  apply (realizationLinearIsometry (MassShellLorentz.measure m) n).injective
  have h := BorelPVMIsometricCompression.compress_intertwine
    (ambientPVM m n) (realizationLinearIsometry (MassShellLorentz.measure m) n)
    (ambient_preserves_realization m n) S hS x
  change realizationLinearIsometry (MassShellLorentz.measure m) n
      ((((sectorPVM m n).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
        measurableSet_Ici).toClm x) =
    ((ambientPVM m n).proj S hS).toClm
      (realizationLinearIsometry (MassShellLorentz.measure m) n x) at h
  refine h.trans ?_
  change MeasurableMapPVMOnL2.indicatorOp
      (MassShellSpectrum.totalMomentum m n ⁻¹' S)
      (hS.preimage (MassShellSpectrum.measurable_totalMomentum m n))
      (realizationLinearIsometry (MassShellLorentz.measure m) n x) =
    realizationLinearIsometry (MassShellLorentz.measure m) n x
  rw [MeasurableMapPVMOnL2.indicatorOp_congr hpre _ MeasurableSet.univ,
    MeasurableMapPVMOnL2.indicatorOp_univ]
  rfl

/-- The completed one-particle pure tensor retains the original Hilbert norm. -/
theorem inner_oneParticle (m : ℝ) (f g : OneParticle m) :
    inner ℂ (BoseFockSpace.pureTensor (OneParticle m) 1 (fun _ => f))
      (BoseFockSpace.pureTensor (OneParticle m) 1 (fun _ => g)) = inner ℂ f g := by
  simpa only [Fin.prod_univ_one, Finset.sum_const, Finset.card_univ,
    Fintype.card_unique, one_nsmul] using
    BoseFockSpace.inner_pureTensor (OneParticle m) 1 (fun _ => f) (fun _ => g)

/-- The independent one-particle premise produces a genuine nonzero sector state. -/
theorem oneParticle_ne_zero (m : ℝ) (f : OneParticle m) (hf : f ≠ 0) :
    BoseFockSpace.pureTensor (OneParticle m) 1 (fun _ => f) ≠ 0 := by
  intro hz
  apply hf
  apply (inner_self_eq_zero (𝕜 := ℂ)).mp
  rw [← inner_oneParticle m f f, hz, inner_zero_left]

/-- A retained nonzero one-particle vector makes the full spectral projection nonzero. -/
theorem above_threshold_ne_zero (m : ℝ) (hm : 0 < m)
    (f : OneParticle m) (hf : f ≠ 0) :
    ((pvm m).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici ≠ OrthogonalProjection.zero := by
  let v := BoseFockSpace.pureTensor (OneParticle m) 1 (fun _ => f)
  have hv : v ≠ 0 := oneParticle_ne_zero m f hf
  let S : Set (Fin 4 → ℝ) := (fun q => q 0) ⁻¹' Set.Ici (2 * Real.pi * m)
  have hS : MeasurableSet S := measurableSet_Ici.preimage (measurable_pi_apply 0)
  have hsector : ((sectorPVM m 1).proj S hS).toClm v ≠ 0 := by
    change (((sectorPVM m 1).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici).toClm v ≠ 0
    rwa [sector_above_threshold_apply m hm 1 zero_lt_one]
  have hfull := DirectSumBorelPVM.directSum_single_ne_zero (sectorPVM m) S hS 1 v hsector
  intro hz
  apply hfull
  change (((pvm m).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
    measurableSet_Ici).toClm (lp.single 2 1 v) = 0
  rw [hz]
  rfl

/-- The actual constructed marginal has a gap, with a genuine above-gap witness.
    The hypothesis is only a nonzero vector in the independently defined L² space. -/
theorem hasGap_of_oneParticle_ne_zero (m : ℝ) (hm : 0 < m)
    (f : OneParticle m) (hf : f ≠ 0) :
    ((pvm m).marginalPVMB 0).HasGap (2 * Real.pi * m) := by
  refine ⟨by positivity, ?_, above_threshold_ne_zero m hm f hf⟩
  intro S hS hsub
  exact BorelPVM.proj_subset_zero _ hS measurableSet_Ioo hsub (pvm_energy_gap m hm)

/-- The zero-particle sector lies below the positive threshold. -/
theorem vacuum_sector_above_threshold_zero (m : ℝ) (hm : 0 < m) :
    ((sectorPVM m 0).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici = OrthogonalProjection.zero := by
  apply BorelPVMIsometricCompression.compress_proj_eq_zero
    (ambientPVM m 0) (realizationLinearIsometry (MassShellLorentz.measure m) 0)
    (ambient_preserves_realization m 0)
  apply MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_preimage_empty
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro p hp
  change 2 * Real.pi * m ≤ MassShellSpectrum.totalMomentum m 0 p 0 at hp
  simp only [MassShellSpectrum.totalMomentum, Finset.univ_eq_empty, Finset.sum_empty] at hp
  have hpos : 0 < 2 * Real.pi * m := by positivity
  exact (not_le_of_gt hpos) hp

/-- The above-threshold projection kills the actual vacuum, so it is not the identity. -/
theorem above_threshold_vacuum (m : ℝ) (hm : 0 < m) :
    (((pvm m).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici).toClm (BoseFockSpace.vacuum (OneParticle m)) = 0 := by
  change ((DirectSumBorelPVM.directSum (sectorPVM m)).proj
    ((fun q : Fin 4 → ℝ => q 0) ⁻¹' Set.Ici (2 * Real.pi * m)) _).toClm
    (lp.single 2 0 _) = 0
  refine (DirectSumBorelPVM.directSum_single (sectorPVM m) _ _ 0 _).trans ?_
  change lp.single 2 0
    ((((sectorPVM m 0).marginalPVMB 0).proj (Set.Ici (2 * Real.pi * m))
      measurableSet_Ici).toClm _) = 0
  rw [vacuum_sector_above_threshold_zero m hm]
  change lp.single (E := Sector m) 2 0 0 = 0
  exact lp.single_zero 2 0

/-- The vacuum used in the preceding control is normalized, not a zero witness. -/
theorem vacuum_control_nonzero (m : ℝ) : BoseFockSpace.vacuum (OneParticle m) ≠ 0 := by
  intro hz
  have h := BoseFockSpace.vacuum_norm (OneParticle m)
  rw [hz, norm_zero] at h
  exact zero_ne_one h

example (f : OneParticle 1) (hf : f ≠ 0) :
    ((pvm 1).marginalPVMB 0).HasGap (2 * Real.pi) := by
  simpa using hasGap_of_oneParticle_ne_zero 1 zero_lt_one f hf

#check @sector_above_threshold_apply
#check @hasGap_of_oneParticle_ne_zero
assert_pure_kernel sector_above_threshold_apply
assert_pure_kernel inner_oneParticle
assert_pure_kernel oneParticle_ne_zero
assert_pure_kernel above_threshold_ne_zero
assert_pure_kernel hasGap_of_oneParticle_ne_zero
assert_pure_kernel vacuum_sector_above_threshold_zero
assert_pure_kernel above_threshold_vacuum
assert_pure_kernel vacuum_control_nonzero
#print axioms hasGap_of_oneParticle_ne_zero

end PhysProof.ScalarJointSpectralGap
