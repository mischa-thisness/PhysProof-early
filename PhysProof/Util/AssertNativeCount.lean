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

/-- `ax`, `ax_1`, `ax_1_1`, …: the last component `mkAuxDeclName` gives. -/
def isAxSuffix (c : Name) : Bool :=
  match c with
  | .str .anonymous s =>
    let parts := s.splitOn "_"
    parts.head? == some "ax" && parts.tail.all (fun p => !p.isEmpty && p.all Char.isDigit)
  | _ => false

/-- The shape `Lean.Meta.nativeEqTrue` gives the axiom it adds for
`native_decide`, `decide +native` or `bv_decide`:

* the name is `<decl>._native.<tactic>.ax_…` with `<tactic>` one of
  `native_decide`, `decide`, `bv_decide`, and `<decl>` a declaration of the
  same module (a private one under its mangled name);
* the type is `@Eq Bool e Bool.true` with `e` closed.

This is a test of SHAPE, not of provenance: Lean records no provenance for
these axioms, so a hand-written axiom of exactly this shape over a closed
Boolean that is in fact `false` would pass. Anything else carrying a `_native`
component (an `axiom foo._native.x : False`, say) is NOT counted as generated,
and so counts as a non-standard axiom (adversarial review, 2026-11-09: the
first version tested the `_native` component alone). -/
def isGeneratedNativeAxiom (env : Environment) (n : Name) : Bool :=
  match n.components.reverse with
  | ax :: tactic :: native :: rest =>
    native == `_native && isAxSuffix ax &&
    (tactic == `native_decide || tactic == `decide || tactic == `bv_decide) &&
    !rest.isEmpty &&
    (let decl := rest.reverse.foldl (fun acc c => acc ++ c) Name.anonymous
     match env.getModuleIdxFor? n with
     | some idx =>
       let mod := env.header.moduleNames[idx.toNat]!
       (env.getModuleIdxFor? decl == some idx && env.contains decl) ||
         env.contains (mkPrivateNameCore mod decl)
     | none => env.contains decl || env.contains (mkPrivateName env decl)) &&
    (match env.find? n with
     | some (.axiomInfo v) =>
       v.type.isAppOfArity ``Eq 3 && v.type.appFn!.appFn!.appArg!.isConstOf ``Bool &&
         v.type.appArg!.isConstOf ``Bool.true && !v.type.appFn!.appArg!.hasLooseBVars &&
         !v.type.hasFVar && !v.type.hasMVar
     | _ => false)
  | _ => false

end PhysProof.NativeCount

/-- `assert_native_axiom_count foo = N` fails the build unless `foo` rests on
exactly `N` axioms of the generated native-evaluation shape (see
`PhysProof.NativeCount.isGeneratedNativeAxiom`) and on no other axiom beyond
Lean's three standard ones (`propext`, `Classical.choice`, `Quot.sound`).

Place it beside any sentence that states a compiler-trust grade. A changed
count, a `sorry`, a project axiom, or an axiom that only borrows the `_native`
name each fail with the measured value. Two limits: the shape test cannot tell
a real generated axiom from a hand-written one of the same shape, and the count
comes from `collectAxioms`, which reads imported axiom tables that can drop an
axiom (leanprover/lean4#15226). The census's table-free cross-check
(`scripts/axiom-closure-census.py`) is what audits those tables. -/
elab "assert_native_axiom_count " n:ident " = " k:num : command => do
  let name ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
  let axs ← collectAxioms name
  let standard : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let env ← getEnv
  let native := axs.toList.filter (PhysProof.NativeCount.isGeneratedNativeAxiom env)
  let other := axs.toList.filter fun a =>
    !standard.contains a && !PhysProof.NativeCount.isGeneratedNativeAxiom env a
  unless other.isEmpty do
    throwError
      "assert_native_axiom_count failed: '{name}' also depends on {other}, \
       which is neither standard nor a generated native axiom."
  unless native.length == k.getNat do
    throwError
      "assert_native_axiom_count failed: '{name}' has {native.length} generated \
       native axiom(s), pinned {k.getNat}."
