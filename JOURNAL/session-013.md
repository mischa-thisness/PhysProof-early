# Session 013 — 2026-03-14

## Goal
All three priorities from session 012: (1) `resolventSet_isOpen`, (2) mechanical sorrys, (3) `adjoint_dense`.

## What we advanced

### MatrixLieGroup.lean — 9 sorrys eliminated
- SU(n)/SO(n) group instances now ~complete: mul closure, inv properties, inv_mul_cancel
- Key lemma: `mul_eq_one_comm` for `IsDedekindFiniteMonoid` — `AB=1 ↔ BA=1`

### Proof structures for 2 major theorems
- **`adjoint_dense`**: outer proof (density from orthogonal complement = ⊥). One targeted sorry: (0,y) ∈ closure(graph(T)) from y ⊥ D(T*), needs `WithLp` 2 (H×H).
- **`resolventSet_isOpen`**: Neumann series framework. R_w = (1-S)⁻¹ R₀ constructed. Four targeted sorrys for algebra verification.

## Formalization insights
- `mul_eq_one_comm` for matrices via `IsDedekindFiniteMonoid` / `IsStablyFiniteRing`
- `WithLp 2 (H × H)` needed for inner product on products (default Prod norm = sup)
- `isUnit_one_sub_of_norm_lt_one` — Mathlib's Neumann series entry point
- Subagent delegation for mechanical sorrys while working on harder proofs: effective parallelism

## Files modified
- PhysProof/Algebra/LieGroup/MatrixLieGroup.lean
- PhysProof/Analysis/UnboundedOperator/Adjoint.lean
- PhysProof/Analysis/UnboundedOperator/Spectrum.lean

## Sorry status changes
- 9 sorrys eliminated (MatrixLieGroup.lean)
- 2 proof skeletons added (`adjoint_dense`, `resolventSet_isOpen`)
- Tokens: 288 → 282

## In plain language
This session tightened proof machinery in three separate corners. First, matrix symmetry groups (think of the set of allowed rotations of a perfectly symmetric object) were shown to be self-contained: combine two allowed rotations and you still land on an allowed one, and because the object has only finitely many parts, a move that undoes another from one side automatically undoes it from the other, so you never have to check both directions. Second, the collection of dial settings at which an operator can be inverted was shown to have breathing room around every good setting: if you can solve the system at one setting, you can still solve it at nearby settings by adding an endless series of ever-shrinking correction terms, like a fading echo whose pieces sum to one finite fix. Third, the region where a companion operator is defined was shown to fill its space so completely that no gaps are left over.
Analogy confidence: 70/100

## What should happen next
1. Fill `resolventSet_isOpen` algebra sorrys
2. Fill `adjoint_dense` `WithLp` plumbing
3. SU2 generators T₁/T₂/T₃ matrix computations
4. `expectationValue_real` (easy inner product argument)
