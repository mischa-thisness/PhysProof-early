/- @dashboard
id: fockspace_continuity_harness
label: FockSpace Continuity Harness (legacy — content migrated to FockSpace.lean s329)
phase: 0
difficulty: hard
blocks: fockspace_completeness
blockedBy: fockspace
desc: Step 1+2 of the FockSpace refactor (docs/FOCKSPACE-BLUEPRINT.md). The boundedness theorems and CLM upgrades live in FockSpace.lean since session 329 (Commit 2 of prop-2026-04-25-003) so that creationH/annihilationH (Hilbert-completion lifts) can be defined inline. This file is retained for backward compatibility; its contents are now thin aliases.
relevance: All harness names (creationComponent_bounded, annihilationComponent_bounded, creationComponentL, annihilationComponentL, creation_bounded_of_annihilation_bounded, annihilation_bounded_of_creation_bounded) are re-exported from this file as aliases.
diffRationale: Session-329 Commit 2 inlined the harness into FockSpace.lean to break the circular dependency that blocked creationH definition. This file is preserved as a stable URL/citation target.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/UniformSpace/Completion.html
links:
  - FockSpace blueprint | docs/FOCKSPACE-BLUEPRINT.md | doc
  - HilbertTensorProduct module | PhysProof/Mathlib/HilbertTensorProduct.lean | code
  - UniformSpace.Completion.map (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/UniformSpace/Completion.html | doc
  - Lewin 2011: Convergence of Infinite Series in Bosonic Second Quantization | https://arxiv.org/abs/1103.3456 | paper
---
# FockSpace Continuity Harness — Migrated

## Status (session 329)

**Migrated to `PhysProof/Physics/QFT/FreeField/FockSpace.lean`.**

Session 329 (Commit 2 of `prop-2026-04-25-003`) inlined the boundedness
theorems and `creationComponentL` / `annihilationComponentL` upgrades
into `FockSpace.lean`. This was necessary to break the circular
dependency: the new `creationH` / `annihilationH` Hilbert-completion
lifts (in `FockSpace.lean`) need access to the CLM upgrades, but the
harness file imports `FockSpace.lean`, not the other way around.

The original definitions remain accessible by name (now living in
`FockSpace.lean`); this file is preserved as a stable target for
external citations and the `assert_no_sorry` regression guards.

## What lives in FockSpace.lean now

- `BoseFockSpace.creationComponent_bounded`
- `BoseFockSpace.annihilationComponent_bounded`
- `BoseFockSpace.creation_bounded_of_annihilation_bounded`
- `BoseFockSpace.annihilation_bounded_of_creation_bounded`
- `BoseFockSpace.creationComponentL` (CLM upgrade of `creationComponent`)
- `BoseFockSpace.annihilationComponentL` (CLM upgrade of `annihilationComponent`)
- `BoseFockSpace.creationH` (Hilbert-completion lift, NEW)
- `BoseFockSpace.annihilationH` (Hilbert-completion lift, NEW)

## References

- Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II,
  Ch. X.7 (Fock spaces as Hilbert completions of algebraic symmetric
  tensor algebra; standard `√(n+1)` bound on bosonic creation).
- `docs/FOCKSPACE-BLUEPRINT.md` (full plan).
- `PhysProof/Mathlib/HilbertTensorProduct.lean` (the wrapper).
-/

import Mathlib
import PhysProof.Mathlib.HilbertTensorProduct
import PhysProof.Physics.QFT.FreeField.FockSpace
import Mathlib.Util.AssertNoSorry

set_option linter.style.longLine false

noncomputable section

namespace PhysProof
namespace BoseFockSpace

open PhysProof.Mathlib

universe u

variable (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-! ## Sanity tests — definitions live in `FockSpace.lean` since session 329 -/

section Tests

/-- The continuous-linear-map upgrade exists with the right type. -/
example (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpaceAlg h (n + 1) :=
  creationComponentL h f n

example (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h (n + 1) →L[ℂ] BosonNParticleSpaceAlg h n :=
  annihilationComponentL h f n

/-- The Hilbert-completion lift exists with the right type (session 329 NEW). -/
example (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]
    (f : h) (n : ℕ) :
    BosonNParticleSpace h n →L[ℂ] BosonNParticleSpace h (n + 1) :=
  creationH h f n

example (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]
    (f : h) (n : ℕ) :
    BosonNParticleSpace h (n + 1) →L[ℂ] BosonNParticleSpace h n :=
  annihilationH h f n

#check @creationComponent_bounded
#check @annihilationComponent_bounded
#check @creationComponentL
#check @annihilationComponentL
#check @creationH
#check @annihilationH

end Tests

end BoseFockSpace
end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoseFockSpace.annihilationComponent_bounded
assert_no_sorry BoseFockSpace.creationComponent_bounded
end PhysProof
-- ============================================================
