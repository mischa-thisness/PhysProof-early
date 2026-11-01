import PhysProof.Physics.QFT.FreeField.SegalFieldLocalSeries
import PhysProof.Physics.QFT.FreeField.FockStrongContinuity
import Mathlib.Analysis.Normed.Group.FunctionSeries

/-!
# Strong continuity of the actual Segal group in its smearing vector

The field is bounded on each fixed particle cutoff. Its actual local Stone
series then has a uniform summable majorant on bounded smearing sets. Density
and isometry extend continuity to every Fock vector; the actual group law
extends the small-time result to every real time. No operator-norm continuity
of the Stone unitaries is asserted.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.SegalSmearingStrongContinuity

open BoseFockSpace
variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

-- Bind the existing operator-norm instance explicitly across the cutoff subtype.
local instance cutoffOperatorNormedGroup (N : ℕ) :
    NormedAddCommGroup (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ContinuousLinearMap.toNormedAddCommGroup

local instance cutoffOperatorRealModule (N : ℕ) :
    Module ℝ (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ContinuousLinearMap.module

local instance cutoffOperatorRealNormedSpace (N : ℕ) :
    NormedSpace ℝ (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ContinuousLinearMap.toNormedSpace

/-- A cutoff vector is in the original finite-particle domain. -/
theorem cutoff_finite (N : ℕ) (Ψ : particleCutoff h N) :
    (Ψ : BoseFockSpace h) ∈ finiteParticle h :=
  ⟨N + 1, fun k hk => Ψ.property k (by omega)⟩

/-- The actual Segal field, restricted to an existing closed particle cutoff. -/
def cutoffOperator (N : ℕ) (f : h) : particleCutoff h N →L[ℂ] BoseFockSpace h :=
  ({ toFun := fun Ψ => segalField f Ψ
     map_add' := fun Ψ Φ => segalField_map_add f (cutoff_finite N Ψ) (cutoff_finite N Φ)
     map_smul' := fun c Ψ => segalField_map_smul f c (cutoff_finite N Ψ) } :
    particleCutoff h N →ₗ[ℂ] BoseFockSpace h).mkContinuous
      (2 * Real.sqrt ((N + 1 : ℕ) : ℝ) * ‖f‖)
      (fun Ψ => segalField_norm_le_cutoff f (N + 1)
        (fun k hk => Ψ.property k (by omega)))

theorem cutoffOperator_apply (N : ℕ) (f : h) (Ψ : particleCutoff h N) :
    cutoffOperator N f Ψ = segalField f Ψ := rfl

theorem cutoffOperator_norm (N : ℕ) (f : h) :
    ‖cutoffOperator N f‖ ≤ 2 * Real.sqrt ((N + 1 : ℕ) : ℝ) * ‖f‖ := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by positivity)
  intro Ψ
  exact segalField_norm_le_cutoff f (N + 1) (fun k hk => Ψ.property k (by omega))

/-- Smearing is real-linear, and bounded in operator norm on a fixed cutoff. -/
def cutoffFamily (N : ℕ) : h →L[ℝ] (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ({ toFun := cutoffOperator N
     map_add' := fun f g => by
       ext Ψ
       exact segalField_add_left f g (cutoff_finite N Ψ)
     map_smul' := fun r f => by
       ext Ψ
       simpa only [RCLike.real_smul_eq_coe_smul (K := ℂ)] using
         segalField_smul_real r f (cutoff_finite N Ψ) } :
    h →ₗ[ℝ] (particleCutoff h N →L[ℂ] BoseFockSpace h)).mkContinuous
      (2 * Real.sqrt ((N + 1 : ℕ) : ℝ)) (cutoffOperator_norm N)

theorem cutoffFamily_apply (N : ℕ) (f : h) (Ψ : particleCutoff h N) :
    cutoffFamily N f Ψ = segalField f Ψ := rfl

set_option backward.isDefEq.respectTransparency false in
/-- Each actual field iterate is continuous in the smearing vector. -/
theorem continuous_iterated {Ψ : BoseFockSpace h} (hΨ : Ψ ∈ finiteParticle h) (n : ℕ) :
    Continuous (fun f : h => iteratedSegalField f Ψ n) := by
  obtain ⟨N, hN⟩ := hΨ
  induction n with
  | zero => exact continuous_const
  | succ n ih =>
    have hc : ∀ f : h, iteratedSegalField f Ψ n ∈ particleCutoff h (N + n) :=
      fun f k hk => iteratedSegalField_cutoff f N hN n k (by omega)
    have hf : Continuous (fun f : h => cutoffOperator (N + n) f) :=
      (cutoffFamily (N + n)).continuous
    have hv : Continuous (fun f : h =>
        (⟨iteratedSegalField f Ψ n, hc f⟩ : particleCutoff h (N + n))) :=
      ih.subtype_mk hc
    have he := hf.clm_apply hv
    exact he.congr (fun _ => rfl)

assert_pure_kernel cutoff_finite
assert_pure_kernel cutoffOperatorNormedGroup
assert_pure_kernel cutoffOperatorRealModule
assert_pure_kernel cutoffOperatorRealNormedSpace
assert_pure_kernel cutoffOperator
assert_pure_kernel cutoffOperator_apply
assert_pure_kernel cutoffOperator_norm
assert_pure_kernel cutoffFamily
assert_pure_kernel cutoffFamily_apply
assert_pure_kernel continuous_iterated
#print axioms continuous_iterated

end PhysProof.SegalSmearingStrongContinuity
