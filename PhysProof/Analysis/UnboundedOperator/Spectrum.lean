/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import PhysProof.Analysis.UnboundedOperator.Adjoint
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic

/-!
# Spectrum and Resolvent for Unbounded Operators

This file defines the resolvent set, resolvent operator, and spectrum
for unbounded operators on a Hilbert space, along with the decomposition
into point, continuous, and residual spectrum.

## Main definitions

* `PhysProof.UnboundedOperator.resolventSet` — the resolvent set ρ(T).
* `PhysProof.UnboundedOperator.resolvent` — the resolvent operator R(z, T).
* `PhysProof.UnboundedOperator.spectrum` — the spectrum σ(T) = ℂ \ ρ(T).
* `PhysProof.UnboundedOperator.pointSpectrum` — eigenvalues of T.
* `PhysProof.UnboundedOperator.continuousSpectrum` — continuous spectrum.
* `PhysProof.UnboundedOperator.residualSpectrum` — residual spectrum.

## Key results

* `spectrum_real` — the spectrum of a self-adjoint operator is real.
* `resolvent_identity` — the first resolvent identity.
* `residualSpectrum_empty_of_isSelfAdjoint` — self-adjoint operators have
  empty residual spectrum.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. VIII
* Kato, *Perturbation Theory for Linear Operators*, Ch. V
-/

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

variable (T : UnboundedOperator H)

/-- The operator (T - zI) restricted to the domain of T.
This is the operator whose invertibility determines the resolvent set. -/
def shiftByScalar (T : UnboundedOperator H) (z : ℂ) : T.domain →ₗ[ℂ] H where
  toFun x := T.toFun x - z • (↑x : H)
  map_add' := by
    intro x y
    simp only [map_add, Submodule.coe_add, smul_add, sub_add_sub_comm]
  map_smul' := by
    intro c x
    simp only [map_smul, RingHom.id_apply, Submodule.coe_smul, smul_sub]
    congr 1
    rw [smul_comm]

/-- The resolvent set ρ(T) of an unbounded operator T.

A complex number z belongs to the resolvent set if and only if
(T - zI) : D(T) → H is a bijection with bounded inverse. That is:
1. (T - zI) is injective (z is not an eigenvalue)
2. (T - zI) is surjective (Range(T - zI) = H)
3. The inverse (T - zI)⁻¹ is bounded -/
def resolventSet (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ |
    Function.Bijective (T.shiftByScalar z) ∧
    ∃ (R : H →L[ℂ] H), ∀ (y : H),
      ∃ (x : T.domain), T.shiftByScalar z x = y ∧ R y = (↑x : H) }

/-- The spectrum σ(T) = ℂ \ ρ(T). -/
def spectrum (T : UnboundedOperator H) : Set ℂ :=
  (T.resolventSet)ᶜ

/-- The resolvent operator R(z, T) = (T - zI)⁻¹ for z ∈ ρ(T).
This is a bounded linear operator H → H. -/
def resolvent (T : UnboundedOperator H) (z : ℂ) (hz : z ∈ T.resolventSet) : H →L[ℂ] H :=
  hz.2.choose

/-- The point spectrum σ_p(T) consists of eigenvalues of T, i.e.,
those z for which (T - zI)x = 0 has a nonzero solution x ∈ D(T). -/
def pointSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | ∃ (x : T.domain), x ≠ 0 ∧ T.shiftByScalar z x = 0 }

/-- The continuous spectrum consists of z where (T - zI) is injective,
has dense range, but the range is not all of H (so the inverse exists
but is unbounded). -/
def continuousSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | z ∉ T.pointSpectrum ∧
    Dense (Set.range (T.shiftByScalar z)) ∧
    ¬ Function.Surjective (T.shiftByScalar z) }

/-- The residual spectrum consists of z where (T - zI) is injective
but does NOT have dense range. -/
def residualSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | z ∉ T.pointSpectrum ∧ ¬ Dense (Set.range (T.shiftByScalar z)) }

/-- The spectrum decomposes as the disjoint union of point, continuous,
and residual spectrum. -/
theorem spectrum_eq_union :
    T.spectrum = T.pointSpectrum ∪ T.continuousSpectrum ∪ T.residualSpectrum := by
  sorry
  -- SORRY STATUS: Set-theoretic decomposition
  -- DIFFICULTY: Medium
  -- STRATEGY: Case analysis on whether (T - zI) is injective and whether
  --   its range is dense. The resolvent set requires bijectivity + bounded inverse.

/-- For a symmetric operator, ⟨Tx, ↑x⟩ is real: conj(⟨Tx, ↑x⟩) = ⟨Tx, ↑x⟩. -/
theorem IsSymmetric.inner_apply_self_conj {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (x : T.domain) :
    starRingEnd ℂ (@inner ℂ H _ (T.toFun x) (↑x)) = @inner ℂ H _ (T.toFun x) (↑x) := by
  rw [inner_conj_symm]
  exact (hsym x x).symm

/-- For a symmetric operator, Im(⟨Tx, ↑x⟩) = 0. -/
theorem IsSymmetric.inner_apply_self_im {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (x : T.domain) :
    (@inner ℂ H _ (T.toFun x) (↑x)).im = 0 :=
  RCLike.conj_eq_iff_im.mp (hsym.inner_apply_self_conj x)

/-- Key estimate: for symmetric T and any z ∈ ℂ,
    |Im(z)| · ‖x‖ ≤ ‖(T - z)x‖ for all x ∈ D(T).

This follows from: Im(⟨(T-z)x, x⟩) = -Im(z)·‖x‖² (since ⟨Tx, x⟩ is real),
Cauchy-Schwarz gives |⟨(T-z)x, x⟩| ≤ ‖(T-z)x‖·‖x‖, and |Im(c)| ≤ |c|. -/
theorem IsSymmetric.norm_shiftByScalar_le {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (z : ℂ) (x : T.domain) :
    |z.im| * ‖(↑x : H)‖ ≤ ‖T.shiftByScalar z x‖ := by
  sorry
  -- SORRY STATUS: Key norm estimate, proof structure verified but Im computation blocked
  -- DIFFICULTY: Medium (Lean plumbing, not math)
  -- STRATEGY (verified in session 005):
  --   1. Expand: ⟨(T-z)x, ↑x⟩ = ⟨Tx, ↑x⟩ - conj(z)·⟨↑x, ↑x⟩ (inner_sub_left + inner_smul_left)
  --   2. Im step: Im(⟨(T-z)x, ↑x⟩) = -Im(z)·‖x‖² (uses inner_apply_self_im + inner_self_eq_norm_sq)
  --      BLOCKER: Complex.mul_im gives (conj z).re * ⟨x,x⟩.im + (conj z).im * ⟨x,x⟩.re
  --      Need: simp [Complex.conj_re, Complex.conj_im, inner_self_im] then inner_self_eq_norm_sq
  --   3. Cauchy-Schwarz: norm_inner_le_norm gives ‖⟨(T-z)x, ↑x⟩‖ ≤ ‖(T-z)x‖·‖x‖
  --   4. |Im| ≤ ‖·‖: RCLike.abs_im_le_norm (needs exact_mod_cast for .im vs RCLike.im)
  --   5. Chain + divide by ‖x‖ (norm_pos_iff + mul_le_mul_right)
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.3

/-- **The spectrum of a self-adjoint operator is real.**

If T = T*, then σ(T) ⊆ ℝ (viewed as a subset of ℂ). This is because
for z = a + bi with b ≠ 0, ‖(T-z)x‖ ≥ |b| ‖x‖ for all x ∈ D(T),
which implies (T-z) is bounded below and has closed range. Since T = T*,
the range is also dense, hence surjective. -/
theorem spectrum_real {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint) :
    T.spectrum ⊆ { z : ℂ | z.im = 0 } := by
  sorry
  -- SORRY STATUS: Fundamental theorem of spectral theory
  -- DIFFICULTY: Medium-Hard
  -- STRATEGY: For z with Im(z) ≠ 0, show (T - zI) has bounded inverse.
  --   Key estimate: ‖(T - z)x‖² = ‖(T - Re(z))x‖² + (Im(z))²‖x‖²
  --   using the symmetry of T. This gives ‖(T - z)x‖ ≥ |Im(z)| ‖x‖.
  --   Injectivity + closed range + dense range (from SA) → bijective → z ∈ ρ(T).
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.3

/-- **First resolvent identity.**

For z, w ∈ ρ(T):
  R(z, T) - R(w, T) = (w - z) R(z, T) R(w, T)

This algebraic identity is fundamental for studying the analytic
dependence of the resolvent on the spectral parameter. -/
theorem resolvent_identity {T : UnboundedOperator H}
    {z w : ℂ} (hz : z ∈ T.resolventSet) (hw : w ∈ T.resolventSet) :
    (T.resolvent z hz : H →L[ℂ] H) - T.resolvent w hw =
      (w - z) • (T.resolvent z hz).comp (T.resolvent w hw) := by
  sorry
  -- SORRY STATUS: Standard algebraic identity
  -- DIFFICULTY: Medium
  -- STRATEGY: Direct computation. Apply both sides to arbitrary y ∈ H,
  --   use the definition R(z)(T - z)x = x and (T - z)R(z)y = y.
  -- REFERENCE: Reed & Simon Vol I, Theorem VI.5

/-- Self-adjoint operators have empty residual spectrum. -/
theorem residualSpectrum_empty_of_isSelfAdjoint {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.residualSpectrum = ∅ := by
  sorry
  -- SORRY STATUS: Standard result for self-adjoint operators
  -- DIFFICULTY: Medium
  -- STRATEGY: If T = T* and (T-z) is injective, then Ran(T-z)⊥ = Ker(T*-z̄) = {0}
  --   Hence Ran(T-z) is dense.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.3

/-- The resolvent set is open (equivalently, the spectrum is closed). -/
theorem resolventSet_isOpen {T : UnboundedOperator H} :
    IsOpen T.resolventSet := by
  sorry
  -- SORRY STATUS: Resolvent set is open
  -- DIFFICULTY: Medium
  -- STRATEGY: Neumann series argument: if ‖(w-z) R(z)‖ < 1, then
  --   R(w) = Σ (z-w)ⁿ R(z)^{n+1} converges.
  -- REFERENCE: Reed & Simon Vol I, Theorem VI.5

end UnboundedOperator

end PhysProof
