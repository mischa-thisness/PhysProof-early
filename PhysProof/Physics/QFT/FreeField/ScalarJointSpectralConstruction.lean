/-
Copyright (c) 2026 PhysProof contributors. Released under CC0 1.0 as described in LICENSE.
-/
import PhysProof.Physics.QFT.FreeField.MassShellSpectrum
import PhysProof.Physics.QFT.FreeField.SymmetricL2Realization
import PhysProof.Analysis.UnboundedOperator.MeasurableMapPVMOnL2
import PhysProof.Analysis.UnboundedOperator.BorelPVMInvariantSubspace
import PhysProof.Analysis.SpectralTheory.BorelPVMIsometricCompression
import PhysProof.Analysis.SpectralTheory.BorelPVM4SubspaceInvariance
import PhysProof.Analysis.SpectralTheory.DirectSumBorelCalculus

/-!
# The actual joint momentum PVM of the free bosonic scalar field

On each n-particle configuration space the total positive mass-shell momentum
is a measurable map. Its indicator projections preserve the closed isometric
realization of the completed symmetric sector: all coordinate evolutions
preserve that range, which implies marginal and then joint Borel invariance.
Compression and the complete Hilbert direct sum therefore construct the PVM.
Its coordinate exponentials are exactly second-quantized one-particle phases,
and its support lies in the forward light cone by pointwise mass-shell geometry.
-/

noncomputable section
open MeasureTheory

namespace PhysProof.ScalarJointSpectralConstruction
open SymmetricL2Realization

abbrev OneParticle (m : ℝ) := Lp ℂ 2 (MassShellLorentz.measure m)
abbrev Sector (m : ℝ) (n : ℕ) := BosonNParticleSpace (OneParticle m) n
abbrev Fock (m : ℝ) := BoseFockSpace (OneParticle m)

/-- The actual one-particle translation frequency, including Fourier normalization. -/
def frequency (m : ℝ) (i : Fin 4) (p : MassShellLorentz.Momentum) : ℝ :=
  2 * Real.pi * MassShellLorentz.shell m p i

theorem measurable_frequency (m : ℝ) (i : Fin 4) : Measurable (frequency m i) := by
  have h := (measurable_pi_apply i).comp (MassShellSpectrum.measurable_totalMomentum m 1)
  have h' := h.comp (show Measurable (fun p : MassShellLorentz.Momentum =>
    (fun _ : Fin 1 => p)) from measurable_pi_iff.mpr (fun _ => measurable_id))
  change Measurable (fun p : MassShellLorentz.Momentum =>
    ∑ _j : Fin 1, 2 * Real.pi * MassShellLorentz.shell m p i) at h'
  change Measurable (fun p : MassShellLorentz.Momentum =>
    2 * Real.pi * MassShellLorentz.shell m p i)
  simpa only [Fin.sum_univ_one] using h'

/-- Coordinate n-particle frequencies are sums of the actual one-particle frequency. -/
theorem totalMomentum_coordinate (m : ℝ) (n : ℕ) (i : Fin 4) :
    (fun p => MassShellSpectrum.totalMomentum m n p i) = totalFrequency n (frequency m i) := rfl

/-- Indicator projections of the total momentum on the full configuration L² space. -/
def ambientPVM (m : ℝ) (n : ℕ) :
    BorelPVM4 (ProductL2 (MassShellLorentz.measure m) n) :=
  MeasurableMapPVMOnL2.borelPVM4 (MassShellSpectrum.totalMomentum m n)
    (MassShellSpectrum.measurable_totalMomentum m n)

/-- Exact ambient coordinate evolution, with the same positive phase as translations. -/
theorem ambient_expOp (m : ℝ) (n : ℕ) (i : Fin 4) (t : ℝ) :
    ((ambientPVM m n).marginalPVMB i).expOp t =
      UnboundedOperator.phaseL2 (totalFrequency n (frequency m i))
        (measurable_totalFrequency n _ (measurable_frequency m i)) t := by
  unfold ambientPVM
  rw [MeasurableMapPVMOnL2.borelPVM4_marginal,
    MeasurableMapPVMOnL2.expOp_eq_phaseL2]
  rfl

/-- The realized completed symmetric sector is an actual closed linear subspace. -/
def realizedSector (m : ℝ) (n : ℕ) :
    Submodule ℂ (ProductL2 (MassShellLorentz.measure m) n) :=
  (realization (MassShellLorentz.measure m) n).toLinearMap.range

theorem realizedSector_closed (m : ℝ) (n : ℕ) :
    IsClosed (realizedSector m n : Set (ProductL2 (MassShellLorentz.measure m) n)) :=
  isClosed_range_realization (MassShellLorentz.measure m) n

/-- Marginal invariance is proved from actual all-time second quantization. -/
theorem marginal_preserves_realizedSector (m : ℝ) (n : ℕ) (i : Fin 4)
    (S : Set ℝ) (hS : MeasurableSet S)
    (x : ProductL2 (MassShellLorentz.measure m) n) (hx : x ∈ realizedSector m n) :
    (((ambientPVM m n).marginalPVMB i).proj S hS).toClm x ∈ realizedSector m n := by
  apply BorelPVMInvariantSubspace.projection_mem_of_expOp_invariant
    ((ambientPVM m n).marginalPVMB i) (realizedSector m n) (realizedSector_closed m n)
    (fun t y hy => ?_) S hS x hx
  rw [ambient_expOp]
  exact phase_mem_range_realization (MassShellLorentz.measure m) n
    (frequency m i) (measurable_frequency m i) t hy

/-- Every joint Borel projection preserves the range; no projection premise is assumed. -/
theorem ambient_preserves_realization (m : ℝ) (n : ℕ)
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (x : Sector m n) :
    ((ambientPVM m n).proj S hS).toClm
      (realizationLinearIsometry (MassShellLorentz.measure m) n x) ∈
        Set.range (realizationLinearIsometry (MassShellLorentz.measure m) n) := by
  exact BorelPVM4SubspaceInvariance.proj_mem_of_marginals
    (ambientPVM m n) (realizedSector m n) (realizedSector_closed m n)
    (marginal_preserves_realizedSector m n) S hS _ ⟨x, rfl⟩

/-- The concrete PVM on the completed bosonic n-particle Hilbert space. -/
def sectorPVM (m : ℝ) (n : ℕ) : BorelPVM4 (Sector m n) :=
  BorelPVMIsometricCompression.compress (ambientPVM m n)
    (realizationLinearIsometry (MassShellLorentz.measure m) n)
    (ambient_preserves_realization m n)

/-- Pointwise positive mass-shell geometry gives actual sector spectral support. -/
theorem sectorPVM_support (m : ℝ) (n : ℕ) (S : Set (Fin 4 → ℝ))
    (hS : MeasurableSet S) (hcone : S ⊆ forwardLightConeᶜ) :
    (sectorPVM m n).proj S hS = OrthogonalProjection.zero := by
  apply BorelPVMIsometricCompression.compress_proj_eq_zero
  apply MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_preimage_empty
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro p hp
  exact hcone hp (MassShellSpectrum.totalMomentum_mem_forwardLightCone m n p)

/-- On each completed sector, the marginal exponential is the existing Γ phase. -/
theorem sector_expOp (m : ℝ) (n : ℕ) (i : Fin 4) (t : ℝ) (x : Sector m n) :
    ((sectorPVM m n).marginalPVMB i).expOp t x =
      BoseFockSpace.secondQuantizationSector (OneParticle m)
        (phaseIsometry (MassShellLorentz.measure m) (frequency m i)
          (measurable_frequency m i) t) n x := by
  apply (realizationLinearIsometry (MassShellLorentz.measure m) n).injective
  have h := BorelPVMIsometricCompression.map_expOp_marginal
    (ambientPVM m n) (realizationLinearIsometry (MassShellLorentz.measure m) n)
    (ambient_preserves_realization m n) i t x
  change realization (MassShellLorentz.measure m) n
      (((sectorPVM m n).marginalPVMB i).expOp t x) =
    ((ambientPVM m n).marginalPVMB i).expOp t
      (realization (MassShellLorentz.measure m) n x) at h
  rw [ambient_expOp] at h
  exact h.trans (realization_secondQuantizationSector_phase
    (MassShellLorentz.measure m) n (frequency m i) (measurable_frequency m i) t x).symm

/-- The joint PVM of the full Fock Hilbert direct sum, including infinite-sector states. -/
def pvm (m : ℝ) : BorelPVM4 (Fock m) := DirectSumBorelPVM.directSum (sectorPVM m)

/-- The complete field momentum is supported in the forward light cone. -/
theorem pvm_support (m : ℝ) (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S)
    (hcone : S ⊆ forwardLightConeᶜ) :
    (pvm m).proj S hS = OrthogonalProjection.zero :=
  DirectSumBorelPVM.directSum_proj_eq_zero (sectorPVM m) S hS
    (fun n => sectorPVM_support m n S hS hcone)

/-- Exact full-Fock coordinate evolution identifies the actual Stone generators. -/
theorem expOp_eq_secondQuantization (m : ℝ) (i : Fin 4) (t : ℝ) :
    ((pvm m).marginalPVMB i).expOp t =
      BoseFockSpace.secondQuantization (OneParticle m)
        (phaseIsometry (MassShellLorentz.measure m) (frequency m i)
          (measurable_frequency m i) t) := by
  apply ContinuousLinearMap.ext
  intro x
  apply Subtype.ext
  funext n
  rw [BoseFockSpace.secondQuantization_apply]
  exact (DirectSumBorelCalculus.expOp_apply (sectorPVM m) i t x n).trans
    (sector_expOp m n i t (x.1 n))

/-- The same construction has no energy in the open vacuum-to-particle interval. -/
theorem pvm_energy_gap (m : ℝ) (hm : 0 < m) :
    ((pvm m).marginalPVMB 0).proj (Set.Ioo 0 (2 * Real.pi * m))
      measurableSet_Ioo = OrthogonalProjection.zero := by
  apply DirectSumBorelPVM.directSum_proj_eq_zero
  intro n
  apply BorelPVMIsometricCompression.compress_proj_eq_zero
  apply MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_preimage_empty
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro p hp
  exact MassShellSpectrum.totalMomentum_energy_not_mem_Ioo m hm n p hp

/-- The full projection is nonzero: it keeps the actual normalized Fock vacuum. -/
theorem pvm_univ_ne_zero (m : ℝ) :
    (pvm m).proj Set.univ MeasurableSet.univ ≠ OrthogonalProjection.zero := by
  intro hzero
  have h := congrArg (fun P : OrthogonalProjection (Fock m) =>
    P.toClm (BoseFockSpace.vacuum (OneParticle m))) hzero
  rw [(pvm m).proj_univ] at h
  change BoseFockSpace.vacuum (OneParticle m) = 0 at h
  have hn := BoseFockSpace.vacuum_norm (OneParticle m)
  rw [h, norm_zero] at hn
  exact zero_ne_one hn

example :
    ((pvm 1).marginalPVMB 0).proj (Set.Ioo 0 (2 * Real.pi))
      measurableSet_Ioo = OrthogonalProjection.zero := by
  simpa using pvm_energy_gap 1 zero_lt_one

assert_pure_kernel pvm_energy_gap
assert_pure_kernel pvm_univ_ne_zero

/-- Zero-time evolution fixes every state, without any spectral assumption. -/
example (m : ℝ) (x : Fock m) : ((pvm m).marginalPVMB 0).expOp 0 x = x := by
  rw [BorelPVM.expOp_zero]
  rfl

#check @pvm
#check @expOp_eq_secondQuantization
assert_pure_kernel ambientPVM
assert_pure_kernel marginal_preserves_realizedSector
assert_pure_kernel ambient_preserves_realization
assert_pure_kernel sectorPVM
assert_pure_kernel sectorPVM_support
assert_pure_kernel sector_expOp
assert_pure_kernel pvm
assert_pure_kernel pvm_support
assert_pure_kernel expOp_eq_secondQuantization

end PhysProof.ScalarJointSpectralConstruction
