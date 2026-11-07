/-
Bridge from TNLean's square-grid area law to PhysProof's `UniformAreaLaw`.

PhysProof's statement is taken from `PhysProofMirror`, which copies the PhysProof
definitions (commit ba5f0cd1e): `GridState.lean` byte for byte; `GridAreaLaw.lean`
except imports, the removed sorry theorem and the v4.35 `SimpleGraph.symm` field
syntax; the `cut` definition text verbatim. `META/claude-uniform-area-law-2026-10-26`
records the fidelity checks. This is the 2026-11-06 compatibility copy: TNLean at
LionSR/TNLean@ebbd2b5a10c4f687df2df0e46cb9d0d35ac087f5 on PhysProof main's Lean and
Mathlib v4.36.0-rc2; the mirror is copied from origin/main ef1273f89. Its TNLean closure
did not build on that Mathlib (receipts/tnlean-closure-build-436.log).

This package is an investigation receipt. It is not part of PhysProof's library,
build or proof counts.
-/
import PhysProofMirror.GridAreaLaw
import TNLean.PEPS.AreaLaw.AreaLawTheorem
import AreaLawBridge.Support
import AreaLawBridge.Gap
import AreaLawBridge.Entropy
import AreaLawBridge.Boundary
import AreaLawBridge.Edges
import AreaLawBridge.Hamiltonian

open scoped Matrix.Norms.L2Operator

namespace PhysProof.GridAreaLaw

open PhysProof.GridQuantumState

/-- PhysProof's uniform two-dimensional area law, derived from TNLean's
square-grid specialization `TNLean.PEPS.AreaLaw.squareEntropyAreaLaw` of its
Theorem 1.1. The PhysProof constant is TNLean's constant plus one, because
PhysProof asks for a strictly positive constant. -/
theorem uniform_area_law_unconditional : UniformAreaLaw := by
  intro q hq J Δ hJ hΔ
  obtain ⟨C_A, hC0, hC⟩ := TNLean.PEPS.AreaLaw.squareEntropyAreaLaw q hq J Δ hJ hΔ
  refine ⟨C_A + 1, by linarith, ?_⟩
  intro L _hL hv he Ω E₀ hH hU hG A
  have hgs : TNLean.PEPS.Approximation.IsSquareGroundState q J Δ L Ω :=
    ⟨AreaLawBridge.toSquareHamiltonian hv he hH, E₀,
      AreaLawBridge.toSquareHamiltonian_isGappedGroundState hv he hH hU hG⟩
  have hbound := hC L Ω hgs A
  rw [AreaLawBridge.vonNeumannEntropy_eq_finiteProduct, AreaLawBridge.boundary_eq_card]
  have hcard : (0 : ℝ) ≤ (Fintype.card {e : TNLean.PEPS.Edge
      (TNLean.PEPS.squareLatticeGraph L L) //
        TNLean.PEPS.IsRegionBoundaryEdge A e} : ℝ) := Nat.cast_nonneg _
  nlinarith

end PhysProof.GridAreaLaw

#print axioms PhysProof.GridAreaLaw.uniform_area_law_unconditional
