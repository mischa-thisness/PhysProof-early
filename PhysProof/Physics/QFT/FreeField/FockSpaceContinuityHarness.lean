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

/- NARRATIVE
This file is the continuity harness for bosonic Fock space, the Hilbert-space arena where free quantum fields live: creation and annihilation operators add or remove a particle, and to make the free-field theory rigorous one must show these operators are bounded continuous linear maps so they extend cleanly from the algebraic symmetric tensor algebra to its Hilbert completion. The formalization follows Reed and Simon's Methods of Modern Mathematical Physics Vol. II, Ch. X.7, with the standard square-root-of-(n+1) growth bound on the bosonic creation operator, and uses Mathlib's UniformSpace.Completion infrastructure together with the project's in-house HilbertTensorProduct wrapper. Crucially, this is a legacy compatibility shim: as the @dashboard block and session-329 docstring record, the actual content (creationComponent_bounded, annihilationComponent_bounded, the continuous-linear-map upgrades creationComponentL and annihilationComponentL, the equivalence lemmas creation_bounded_of_annihilation_bounded and annihilation_bounded_of_creation_bounded, and the new Hilbert-completion lifts creationH and annihilationH) was inlined into FockSpace.lean to break a circular dependency, and this file now re-exports those names. Empirically, these bounds underwrite the second-quantized free field that anchors every measurable QFT prediction downstream. As to status, the file contains zero proof-term sorrys and zero axiom declarations; its body is only typed example/#check sanity tests against the migrated definitions plus two assert_no_sorry regression guards. The word "sorry" appears solely inside prose and the guard tactic names, never as an admitted proof.
-/

/- PLAIN
Picture a stack of identical marbles: one machine drops a marble on top and another lifts one off. This file certifies that those add-one and remove-one machines never jolt the stack by more than a predictable, **bounded** amount — the gauge alongside the stack measures that guaranteed limit — so they keep working smoothly even as the stack grows toward infinity rather than only on small finite piles. That controlled behavior is exactly what lets the **creation and annihilation operators** of a quantum field be defined cleanly on the full, completed space.
confidence: 70
breaks: Marbles capture the add-one/remove-one and bounded-growth picture but lose the complex-inner-product Hilbert completion and symmetric-tensor structure, and hide that this file is now a thin alias re-exporting proofs that live in FockSpace.lean.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="26" y1="64" x2="46" y2="64" stroke="var(--text2)"/>
  <circle cx="36" cy="58" r="5" stroke="var(--text2)"/>
  <circle cx="36" cy="49" r="5" stroke="var(--text2)"/>
  <circle cx="36" cy="40" r="5" stroke="var(--text2)"/>
  <circle cx="36" cy="31" r="5" fill="var(--green)" stroke="var(--green)"/>
  <line x1="36" y1="9" x2="36" y2="22" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="32,18 36,23 40,18" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="44" y1="44" x2="58" y2="30" stroke="var(--text2)"/>
  <polyline points="53,31 58,30 57,35" stroke="var(--text2)"/>
  <circle cx="61" cy="27" r="4" stroke="var(--text2)"/>
  <line x1="24" y1="31" x2="24" y2="58" stroke="var(--green)"/>
  <line x1="24" y1="31" x2="29" y2="31" stroke="var(--green)"/>
  <line x1="24" y1="58" x2="29" y2="58" stroke="var(--green)"/>
</svg>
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
