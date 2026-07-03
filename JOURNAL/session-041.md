# Session 041 — 2026-03-16

## Goal
Make `TightBinding.lean` completely sorry-free by proving `spectrum_eq_eigenvalues` — the finite-dimensional spectral theorem connecting unbounded operator spectrum to matrix eigenvalues.

## What we proved

### `TightBindingHamiltonian.spectrum_eq_eigenvalues` (TightBinding.lean) — SORRY-FREE FILE
**The spectrum of a tight-binding Hamiltonian (as an UnboundedOperator) equals the set of eigenvalues of the Hermitian matrix.**

This makes `TightBinding.lean` the second fully sorry-free physics file in PhysProof (after `Brainfuck.lean`).

Strategy: Two directions of set equality.

**Eigenvalue → spectrum (easier direction)**:
If `v ≠ 0` and `H.toCLM v = z • v`, construct `x = ⟨v, ⊤⟩` in the domain, show `shiftByScalar z x = 0` (eigenvector ↔ kernel element), conclude `shiftByScalar` is not injective, hence not bijective, hence `z ∉ resolventSet`.

**Spectrum → eigenvalue (harder direction)**:
1. Define `shift := H.toCLM.toLinearMap - z • LinearMap.id` as a linear endomorphism on `E` (not on `⊤`).
2. If no eigenvector exists, `shift` is injective (contrapositive: nonzero kernel ↔ eigenvector).
3. By `LinearMap.injective_iff_surjective` (rank-nullity for finite-dim), `shift` is surjective.
4. Lift injectivity/surjectivity to `shiftByScalar` on `⊤` (trivial since `⊤ ≅ E`).
5. Apply `closed_bijective_boundedInverse` axiom to get the bounded inverse.
6. Conclude `z ∈ resolventSet`, contradicting `z ∈ spectrum`.

Key algebra: `sub_sub_sub_comm` + `sub_eq_zero` for the vector space rearrangement `f(a) - z·a = f(b) - z·b → f(a-b) = z·(a-b)`.

~50 lines of proof. Working directly on `E` rather than `⊤` was critical — avoids all the `Submodule.subtype` coercion pain.

## What we advanced but didn't complete
Nothing — the target was fully resolved.

## Formalization insights
`linear_combination` requires `CommSemiring`, so it doesn't work for vector-space equalities. For module/vector space algebraic rearrangements, the combination `sub_sub_sub_comm` (the four-term rearrangement `a - b - (c - d) = (a - c) - (b - d)`) plus `sub_eq_zero` (convert equality to zero-difference) is the go-to pattern. It's the module analogue of `ring` — one level of abstraction lower than `linear_combination`.

## In plain language
Picture a small music box with a fixed number of metal tines, each tuned to one specific pitch. This session proved that the complete list of pitches the box can ever ring out (the operator's 'spectrum') is exactly the set of pitches its tines are tuned to (the matrix's eigenvalues) — nothing extra, nothing hidden. One easy half shows each tine's pitch really does sound; the harder half shows any pitch you can hear must belong to some tine, leaning on the fact that in a box with only finitely many tines, a striker that never blurs two tines into the same sound must also be able to reach every tine — so a pitch with no tine behind it could never sound at all.
Analogy confidence: 82/100

## How this connects to the mass gap
`spectrum_eq_eigenvalues` is the finite-dimensional specialization of THE question: what is the spectrum of the Hamiltonian? For the Yang-Mills mass gap, we need `σ(H) = {0} ∪ [Δ, ∞)` for an infinite-dimensional H. Today we proved it for the finite-dimensional case: `σ(H) = {eigenvalues}` for a tight-binding Hamiltonian on `ℂ^N`. The SSH model's eigenvalues give bands `E±(k) = ±√(t₁² + t₂² + 2t₁t₂ cos k)`, and the band gap `2|t₁ - t₂|` IS a mass gap. We now have the complete chain: matrix → CLM → UnboundedOperator → self-adjoint → spectrum = eigenvalues. The only missing piece for `ssh_has_band_gap` is computing the actual eigenvalues.

## It from Bit
The spectrum is the ultimate "it" — it determines every observable property of a quantum system. The eigenvalue equation `Hv = λv` is the "bit" — a yes/no question: "does this matrix, acting on this vector, return a scalar multiple?" Today we proved that the "it" (spectrum) is nothing more than the collection of all "bits" (eigenvalue tests) that answer "yes." The spectrum doesn't hide any information beyond the eigenvalues. For finite-dimensional systems, physics is exhausted by linear algebra.

## Files modified
- `PhysProof/Physics/CondensedMatter/TightBinding.lean` — proved `spectrum_eq_eigenvalues`, added `ofCLM_shift_apply` helper. **File is now completely sorry-free** (0 sorry's remaining).

## Sorry status changes
- `theorem TightBindingHamiltonian.spectrum_eq_eigenvalues` → done (was open). TightBinding.lean: 0 sorry's remaining.

## What worked / what didn't
- **Worked**: Defining `shift` as an endomorphism on `E` directly (not on `⊤`), then lifting — avoids all `Submodule.subtype ⊤` coercion issues
- **Worked**: `LinearMap.injective_iff_surjective` for the rank-nullity step — one line
- **Worked**: `closed_bijective_boundedInverse` axiom for bounded inverse — avoids manual construction
- **Worked**: `sub_sub_sub_comm` + `sub_eq_zero` for vector space algebra
- **Worked**: `ofCLM_shift_apply` helper (= `rfl`) to unfold `shiftByScalar` on `ofContinuousLinearMap`
- **Didn't work**: `linear_combination` for vector equality — needs `CommSemiring`
- **Didn't work**: `linarith` for vector equality — only works on ordered types
- **Didn't work**: `ext` for `Subtype.ext` on `EuclideanSpace` — goes into PiLp components
- **Didn't work**: `change` for type coercion — Lean can't see through `ofContinuousLinearMap` comp chain

## What should happen next
1. **BandGap.lean `ssh_has_band_gap`** (hard): Compute SSH eigenvalues and prove gap = `2|t₁ - t₂|`
2. **noether_conservation** (medium): Fix `ActionSymmetry.infinitesimal_invariance` placeholder, then prove
3. **hodgeStar** (hard): Define Hodge star operator — unblocks downstream sorry's
4. **Semigroup.lean**: C₀-semigroups and Hille-Yosida — next in the analysis track
