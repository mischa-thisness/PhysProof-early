/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: assert_native_axiom_count
label: assert_native_axiom_count command
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: A build-gated command that pins how many compiler-generated native-evaluation axioms a declaration rests on, so a sentence such as "this theorem carries N native_decide axioms" fails the build when the number drifts.
relevance: Compiler-trusted results disclose their trust grade in prose, and on 2026-11-01 the prose for gapDetectorBitmap_correct said 23 where the kernel measured 18. A pin placed beside the sentence makes the number a build invariant instead of a docstring.
ref: PhysProof/Util/AssertPureKernel.lean, Lean.Meta.nativeEqTrue, Lean.collectAxioms
links:
integrity: 100
findings: 0
contagion: 0
---
# assert_native_axiom_count

A build-gated pin on the number of generated native-evaluation axioms in a
declaration's closure.
-/

import Lean.Elab.Command
import Lean.Util.CollectAxioms

open Lean Elab Command

namespace PhysProof.NativeCount

/-- True for an axiom that `Lean.Meta.nativeEqTrue` generated. `native_decide`,
`decide +native` and `bv_decide` all go through it, and it names each axiom
`<declaration>._native.<tactic>.ax…`, so the `_native` component marks every
one of them whatever the tactic. -/
def isGeneratedNativeAxiom (n : Name) : Bool :=
  n.components.any (· == `_native)

end PhysProof.NativeCount

/-- `assert_native_axiom_count foo = N` fails the build unless `foo` rests on
exactly `N` generated native-evaluation axioms and on no other axiom beyond
Lean's three standard ones (`propext`, `Classical.choice`, `Quot.sound`).

Place it beside any sentence that states a compiler-trust grade. A changed
count, a `sorry`, or a project axiom entering the closure each fail with the
measured value. The count comes from `collectAxioms`, so it inherits that
function's reading of imported axiom tables; the census's table-free
cross-check (`scripts/axiom-closure-census.py`) is what audits those. -/
elab "assert_native_axiom_count " n:ident " = " k:num : command => do
  let name ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
  let axs ← collectAxioms name
  let standard : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let native := axs.toList.filter PhysProof.NativeCount.isGeneratedNativeAxiom
  let other := axs.toList.filter fun a =>
    !standard.contains a && !PhysProof.NativeCount.isGeneratedNativeAxiom a
  unless other.isEmpty do
    throwError
      "assert_native_axiom_count failed: '{name}' also depends on {other}, \
       which is neither standard nor a generated native axiom."
  unless native.length == k.getNat do
    throwError
      "assert_native_axiom_count failed: '{name}' has {native.length} generated \
       native axiom(s), pinned {k.getNat}."
