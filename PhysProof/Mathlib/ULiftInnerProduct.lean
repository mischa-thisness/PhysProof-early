/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof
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
