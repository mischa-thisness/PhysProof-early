# Session 019 — 2026-03-14

## Goal
Close Adjoint.lean, Spectrum.lean resolventSet_isOpen, Semigroup generator.toFun, and expMap. Sweep trivial stubs.

## What we proved
- **Adjoint.lean**: ALL 3 remaining sorrys — FILE IS NOW SORRY-FREE
  - `adjoint.domain_dense` inner sorry: `WithLp` 2 (H×H) double orthogonal complement + `homeomorphProd` for closure transfer
  - `hellinger_toeplitz`: closed graph theorem via `LinearMap.continuous_of_seq_closed_graph`
  - `le_adjoint_adjoint`: T ⊆ T** via inner product duality (also fixed IsExtensionOf direction)
- **Spectrum.lean**: Both sorrys in `resolventSet_isOpen`
  - Degenerate case: ‖R₀‖=0 → R₀=0 → H is Subsingleton → trivial
  - Injectivity: ↑(a-b) = S(↑(a-b)) via map_smul linearity of R₀
- **Semigroup.lean**: `generator.toFun` — maps x ↦ `Classical.choose`(limit), linearity via `tendsto_nhds_unique` + `nhdsGT_neBot`
- **MatrixLieGroup.lean**: `expMap` unitarity half (exp(X)·exp(X)†=1) via `Matrix.exp_conjTranspose` + `exp_add_of_commute`

## What I advanced but didn't complete
- **expMap det**: det(exp X)=1 blocked by Mathlib TODO (det(exp A)=exp(tr A) not yet formalized)
- **Trivial sweep aborted**: creation/annihilation, OS_timeSemigroup, maxwellAction all depend on opaque sorry'd types — can't meaningfully fill

## Files modified
- PhysProof/Analysis/UnboundedOperator/Adjoint.lean (3 sorrys → 0)
- PhysProof/Analysis/UnboundedOperator/Spectrum.lean (2 sorrys → 0 in resolventSet_isOpen)
- PhysProof/Analysis/UnboundedOperator/Semigroup.lean (toFun filled)
- PhysProof/Algebra/LieGroup/MatrixLieGroup.lean (expMap partially filled)
- .sorry-db, JOURNAL/activity.log

## Sorry status changes
- 7 sorrys: open → done (sessions 018+019 combined: 16 resolved)
- 142 open, 37 done (was 152/27 at session 018 start)

## What worked / what didn't
- **Worked**: WithLp 2 (H×H) for product inner product + homeomorphProd to transfer closures — cracked the domain_dense blocker
- **Worked**: LinearMap.continuous_of_seq_closed_graph for Hellinger-Toeplitz (sequential closed graph theorem)
- **Worked**: tendsto_nhds_unique + nhdsGT_neBot for generator limit uniqueness
- **Worked**: Matrix.exp_conjTranspose for exp unitarity
- **Didn't work**: Trivial sweep — opaque types block all FockSpace/OS definitions
- **Blocked**: det(exp A)=exp(tr A) is a Mathlib TODO, can't prove expMap det=1

## Formalization insights
- WithLp 2 (H×H) is the way to get inner product on product spaces in Mathlib
- `homeomorphProd` transfers between `WithLp 2 (H×H)` and `H×H` topologies
- `LinearMap.continuous_of_seq_closed_graph` is the practical version of closed graph theorem
- `set_option maxSynthPendingDepth 8` + `letI IsTopologicalRing` needed for matrix exp instance chain
- `set_option backward.isDefEq.respectTransparency false` follows Mathlib's MatrixExponential.lean pattern

## In plain language
This was less a single discovery than a workshop day finishing several half-built tools for the 'machines' (operators) that quantum states pass through. One check confirms that taking a machine's mirror-image twice lands you back on (and covering) the original machine; another shows that if a machine's input-to-output chart never jumps, it must already be smooth on its own, so you get continuity for free; a third confirms that the dial-settings where the machine can be safely run in reverse form an open zone, so nudging the dial a hair never breaks the reversal; and a last one verifies that exponentiating a pure-rotation instruction always yields a length-preserving rotation. Each was a small bolt tightened so the larger apparatus can be assembled later.
Analogy confidence: 78/100

## What should happen next
1. Fill Semigroup.lean `domain_dense` (needs Bochner integral approximate identities)
2. Close the last sorry in Spectrum.lean `spectrum_eq_union` (closed graph theorem gap)
3. Attack SpectralMeasure.lean (7 sorrys, 50% complete)
4. Consider StonesTheorem.lean (8 sorrys)
5. Build actual FockSpace construction to unblock Phase 4

## Feedback / changes to CLAUDE.md
- Add: WithLp 2 (H×H) for product inner products
- Add: LinearMap.continuous_of_seq_closed_graph for Hellinger-Toeplitz
- Add: set_option maxSynthPendingDepth 8 for matrix exp instance chain
- Add: Opaque sorry'd types (BoseFockSpace, OS_HilbertSpace) block downstream definitions — must build real types first
