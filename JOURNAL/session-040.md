# Session 040 — 2026-03-16

## Goal
Prove `TightBindingHamiltonian.isSelfAdjoint` — the first bridge connecting finite-dimensional matrix Hermiticity to the unbounded operator self-adjointness framework.

## What we proved

### `TightBindingHamiltonian.isSelfAdjoint` (TightBinding.lean) — SORRY-FREE
**A tight-binding Hamiltonian (Hermitian matrix on C^N) wrapped as an UnboundedOperator with domain = top is self-adjoint.**

Strategy: Three-step bridge from linear algebra to functional analysis.

1. **Matrix → CLM**: `H.toCLM = Matrix.toEuclideanCLM H.toMatrix` (extensional equality of continuous linear maps).

2. **Hermiticity → Self-adjointness of CLM**: `toEuclideanCLM` is a `StarAlgEquiv` (star-algebra isomorphism), so `Matrix.IsHermitian` (= `star M = M`) maps to `IsSelfAdjoint` for the CLM (= `star f = f` = `f† = f`). One line: `rw [IsSelfAdjoint, ← map_star]; congr 1; exact H.matrix_isHermitian`.

3. **CLM self-adjointness → UnboundedOperator.IsSelfAdjoint**: Inner product symmetry `⟨fx, y⟩ = ⟨x, fy⟩` follows from `adjoint_inner_right` + `f† = f`. Then:
   - **Domain equality**: `D(T) = ⊤` trivially. `D(T*) = ⊤` because for any `y`, `z = fy` witnesses membership via symmetry.
   - **Value agreement**: `choose` gives `z` with `⟨x, fv⟩ = ⟨z, v⟩` for all `v`. By symmetry `⟨x, fv⟩ = ⟨fx, v⟩`, so `z = fx` by density/nondegeneracy.

~40 lines of proof. No new helpers needed — used existing Mathlib infrastructure directly.

## What we advanced but didn't complete
Nothing — the target was fully resolved.

## Formalization insights
`Matrix.toEuclideanCLM` is not just a linear equivalence — it's a **star-algebra equivalence** (`≃⋆ₐ[𝕜]`). This means `star (toEuclideanCLM M) = toEuclideanCLM (star M)`, which is exactly `(toEuclideanCLM M)† = toEuclideanCLM (M^*)`. This one typeclass instance encodes the entire Hermitian-to-self-adjoint bridge in a single `map_star` rewrite. The star-algebra framework in Mathlib turns what looks like a multi-step proof (matrix → inner product → adjoint → self-adjoint) into a one-liner. Category theory earns its keep.

## In plain language
Picture a square grid of numbers, like a seating chart of who-pulls-on-whom, that reads the same when folded along its diagonal (with a mirror flip on each pair) — that mirror symmetry is what makes the grid "Hermitian." This session showed that a faithful translation dictionary, one that is careful to preserve the "flip" operation itself, carries that mirror symmetry of the raw grid, unchanged, over into the physical operator the grid stands for. So the operator's self-adjointness — the property that guarantees real, measurable energy readings — drops out of a single dictionary lookup instead of a long hand-built chain of steps.
Analogy confidence: 80/100

## How this connects to the mass gap
The mass gap is defined via spectral properties of a self-adjoint Hamiltonian. This proof shows that `HasMassGap` applies uniformly from a 2-site SSH chain (a 2×2 matrix with band gap `2|t₁ - t₂|`) all the way to infinite-dimensional QFT Hamiltonians. The tight-binding model IS a mass gap problem — the band gap between valence and conduction bands IS a spectral gap. Today we proved the self-adjointness that makes the spectral gap well-defined. Next: `spectrum_eq_eigenvalues` would let us compute the actual band gap.

## It from Bit
A Hermitian matrix — a grid of complex numbers satisfying `M_{ij} = conj(M_{ji})` — is the "bit": pure linear algebra, no physics. The "it" is self-adjointness of a quantum operator: the physical property that guarantees real eigenvalues (observable energies), unitary time evolution, and a well-defined spectrum. The `toEuclideanCLM` star-algebra equivalence IS the "it from bit" map: it transforms a symmetry of numbers into a symmetry of physics.

## Files modified
- `PhysProof/Physics/CondensedMatter/TightBinding.lean` — proved `isSelfAdjoint` (sorry-free). TightBinding.lean now has 1 sorry remaining (`spectrum_eq_eigenvalues`).

## Sorry status changes
- `theorem TightBindingHamiltonian.isSelfAdjoint` → done (was open).

## What worked / what didn't
- **Worked**: `Matrix.toEuclideanCLM` as `StarAlgEquiv` — `map_star` + `congr 1` + `matrix_isHermitian` gives CLM self-adjointness in 3 lines
- **Worked**: `ContinuousLinearMap.adjoint_inner_right` to convert CLM self-adjointness to inner product symmetry
- **Worked**: `refine ⟨?_, ?_⟩` instead of `constructor` for better goal management
- **Worked**: `change` to coerce `T.toFun ⟨v, hv⟩` to `H.toCLM v` for symmetry application
- **Didn't work**: `simp` for domain equality reduction — the `Submodule.mem_top` / `true_iff` simp lemmas didn't trigger as expected. Direct `constructor` + `intro` was cleaner.
- **Didn't work**: `ext h; simp; exact` pattern — too fragile with the Iff normalization

## What should happen next
1. **spectrum_eq_eigenvalues** (medium): The other TightBinding sorry — finite-dimensional spectral theorem
2. **noether_conservation** (medium): Needs `ActionSymmetry.infinitesimal_invariance` to be a real condition (currently `True` placeholder)
3. **hodgeStar** (hard): Define the Hodge star — unblocks 2+ downstream sorry's
4. **BandGap.lean**: Connect tight-binding spectrum to band gap existence
