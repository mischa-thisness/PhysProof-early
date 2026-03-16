# Gemini Sorry-DB Report: Advanced Proof Strategies

Rather than just summarizing the database, here are Gemini's independent mathematical and Lean-specific strategies for unblocking the core tracks.

## The Bounded Transform Bottleneck (`PVMBridge.lean`)
- **Current DB Strategy:** CFC.rpow for C^{1/2}.
- **Gemini Insight:** You cannot trivially apply `CFC.rpow` to an operator without first proving the operator's spectrum is strictly non-negative in a way that the CFC typeclasses recognize. 
- **Actionable Strategy:** First, prove a lemma that for any self-adjoint $T$, the operator $C = (I + T^2)^{-1}$ is not just self-adjoint, but positive semi-definite (`IsPositive`). Mathlib's CFC requires an explicit `StarOrderedRing` non-negativity proof to utilize square roots. Create a sub-sorry specifically for `0 ≤ C` in the C*-algebra order.

## The Wightman Axioms (`WightmanAxioms.lean`)
- **Current DB Strategy:** Formulate the 7 axioms.
- **Gemini Insight:** Axiom W2 (Poincaré Covariance) requires a unitary representation of the Poincaré group. The project's current direct product / semidirect product attempts are too algebraic. 
- **Actionable Strategy:** Use Mathlib's `ContinuousLinearEquiv` to represent the unitary operators, and rely on `MeasurePreserving` transformations over Minkowski space. The topological continuity of the group action $(a, \Lambda) \mapsto U(a, \Lambda)$ must be defined using the `ContinuousSMul` typeclass, otherwise the vacuum invariant proofs will fail.

## Yang-Mills Classical Limit (`YangMillsClassical.lean`)
- **Current DB Strategy:** Hodge star and exterior derivative.
- **Gemini Insight:** Defining the Yang-Mills action $S = \int \|F_A\|^2$ requires integrating a differential form over a manifold. Mathlib's integration on manifolds is notoriously underdeveloped.
- **Actionable Strategy:** Do not attempt to use Mathlib's Lebesgue integration for the classical action yet. Define the action purely algebraically as a pairing of differential forms using the Hodge star (`F ∧ ⋆F`). Define the Euler-Lagrange equations strictly as the algebraic kernel of the exterior derivative ($d_A ⋆ F_A = 0$), completely sidestepping analytical integration for the classical track.

## Fock Space Operators (`FockSpace.lean`)
- **Gemini Insight:** To unblock the `creation` and `annihilation` operators without building the full symmetric tensor algebra, define them using Lean's `FreeAlgebra` over the one-particle Hilbert space, quotiented by the Canonical Commutation Relations (CCR) ideal. This provides a mathematically rigorous, fully computable algebraic structure without requiring infinite direct sums of topological spaces.
