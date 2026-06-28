/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof
-/

/- @dashboard
id: ulift_inner_product
label: Inner Product on ULift
phase: 0
difficulty: medium
blocks:
blockedBy:
desc: Missing InnerProductSpace instance on ULift E. Mathlib has ULift.module and ULift.normedSpace but not the inner-product lift.
relevance: Required for universe-polymorphic use of inner-product constructions, notably the iterated tensor product in PhysProofs Fock space bridge. Trivial universe bookkeeping.
ref: Mathlib.Analysis.InnerProductSpace.Basic
integrity: 100
findings: 0
contagion: 0
---
# Inner Product on ULift

Mathlib-gap backport required by PhysProof downstream. See narrative for context.
-/

/- NARRATIVE
This file provides the InnerProductSpace instance on Lean's universe-lift type ULift E, which Mathlib v4.30 curiously omits even though it supplies ULift.module, ULift.normedSpace, and ULift.seminormedAddCommGroup. The missing instance blocks universe-polymorphic inner-product constructions in PhysProof, most visibly the iterated tensor power in IteratedTensor.lean, which needs to traverse universe levels to stack Hilbert spaces recursively. The construction is trivial (the inner product on ULift E is literally <x.down, y.down>, and conjugate-symmetry and positivity follow from the underlying E's instance) but the absence from Mathlib is a hard stop without this shim. The instance is scoped to the PhysProof namespace to avoid shadowing a future upstream Mathlib version.
-/

/- PLAIN
Lean's `ULift` is like a labelled shipping crate that lets a small parcel ride the same conveyor belt as bigger ones, without altering the parcel inside. The library already knew how to add and rescale these crated parcels, but not how to measure the **angle and length** between two of them — the **inner product**. This file simply says: to compare two crates, reach in, take out the parcels, and measure between them — so all the geometry carries over unchanged.
confidence: 80
breaks: the 'bigger crate' image suggests the wrapper adds size or content, whereas ULift only relabels the type's universe level and changes nothing whatsoever about the inner-product geometry.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="68" x2="74" y2="68" stroke="var(--text2)"/>
  <circle cx="11" cy="71" r="2.2" stroke="var(--text2)"/>
  <circle cx="69" cy="71" r="2.2" stroke="var(--text2)"/>
  <rect x="14" y="40" width="20" height="26" rx="1.5" stroke="var(--text2)"/>
  <rect x="46" y="40" width="20" height="26" rx="1.5" stroke="var(--text2)"/>
  <line x1="20" y1="60" x2="28" y2="46" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="60" y1="60" x2="52" y2="46" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="28" y1="44" x2="28" y2="32" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <line x1="52" y1="44" x2="52" y2="32" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <line x1="40" y1="10" x2="28" y2="30" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="10" x2="52" y2="30" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="10" r="2" fill="var(--green)" stroke="var(--green)"/>
  <path d="M 34.8 18.6 Q 40 22 45.2 18.6" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Lean Mathlib, Analysis.InnerProductSpace.Basic (module)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html
  "Base InnerProductSpace typeclass this file instantiates on ULift"

PAPER: Lean Mathlib, Data.ULift (module)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/ULift.html
  "ULift.module, ULift.normedSpace, and the other partial instances this file completes"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics I, Ch. II (Hilbert Spaces), Academic Press (1980)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  "Reference for the inner-product structure being lifted"
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Normed.Module.Basic

/-!
# Inner product space structure on `ULift`

Mathlib v4.30 provides `ULift.module`, `ULift.normedSpace`, and
`ULift.seminormedAddCommGroup`, but omits `InnerProductSpace (ULift E)`.
This is the missing piece that blocks universe-polymorphic use of inner
product constructions (notably the iterated tensor product in PhysProof's
Fock space bridge).

We provide:
- `ULift.instInner`: the inner product `⟨x, y⟩ := ⟨x.down, y.down⟩`
- `ULift.instInnerProductSpace`: the full `InnerProductSpace` instance

## Design note
The instance is placed in the `PhysProof` namespace (not global) to avoid
accidentally shadowing future upstream Mathlib instances.
-/

namespace PhysProof

variable {𝕜 : Type*} {E : Type*}

/-- Inner product on `ULift E`: `⟨x, y⟩ := ⟨x.down, y.down⟩`. -/
noncomputable instance ULift.instInner [Inner 𝕜 E] : Inner 𝕜 (ULift E) where
  inner x y := inner 𝕜 x.down y.down

@[simp]
lemma ULift.inner_def [Inner 𝕜 E] (x y : ULift E) :
    inner 𝕜 x y = inner 𝕜 x.down y.down := rfl

@[simp]
lemma ULift.inner_up [Inner 𝕜 E] (x y : E) :
    inner 𝕜 (ULift.up x) (ULift.up y) = inner 𝕜 x y := rfl

/-- `ULift E` inherits the inner product space structure from `E`. -/
noncomputable instance ULift.instInnerProductSpace [RCLike 𝕜]
    [SeminormedAddCommGroup E] [InnerProductSpace 𝕜 E] :
    InnerProductSpace 𝕜 (ULift E) where
  norm_sq_eq_re_inner x := by
    change ‖x.down‖ ^ 2 = RCLike.re (inner 𝕜 x.down x.down)
    exact InnerProductSpace.norm_sq_eq_re_inner x.down
  conj_inner_symm x y := InnerProductSpace.conj_inner_symm x.down y.down
  add_left x y z := InnerProductSpace.add_left x.down y.down z.down
  smul_left x y r := InnerProductSpace.smul_left x.down y.down r

section SanityCheck
universe u_E u_𝕜

-- At mixed universes: 𝕜 : Type u_𝕜, E : Type u_E, ULift.{u_E} 𝕜 : Type (max u_𝕜 u_E)
noncomputable example (𝕜 : Type u_𝕜) [RCLike 𝕜] :
    InnerProductSpace 𝕜 (ULift.{u_E} 𝕜) := inferInstance

-- The ULift-wrapped scalar field lives at max universe, tensor-friendly.
noncomputable example (𝕜 : Type u_𝕜) [RCLike 𝕜] (E : Type u_E)
    [NormedAddCommGroup E] [InnerProductSpace 𝕜 E] :
    InnerProductSpace 𝕜 (ULift.{u_E} 𝕜) := inferInstance

end SanityCheck

end PhysProof
