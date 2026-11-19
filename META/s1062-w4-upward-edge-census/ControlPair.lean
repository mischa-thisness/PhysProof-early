import «META».«s1062-w4-upward-edge-census».EdgeScanner
import «META».«s1062-w4-upward-edge-census».controls.CtrlLower
import PhysProof.Util.AssertPureKernel

/-!
# s1062 upward-edge census: the synthetic control pair

META evidence (not in the build). Runs the census instrument (`EdgeScanner.lean`) on the
synthetic chain `CtrlLower → CtrlUpper → CtrlTop` (`controls/`), read here as layers 2, 3 and 4,
where the right answer is known by reading the three files:

* modules `CtrlLower` loses without its import: `CtrlUpper` and `CtrlTop`;
* constants its kernel terms name there: `upPred`, `upDep` (statement of `lowA`), `upFact`
  (proof of `lowB` only), `topConst` (body of `lowC`, declared two modules up);
* source references there: the same four in declarations, plus `upUnused` in an `example` and
  `topUnused` in a `#check`, which add no constant;
* move set (closure through layers above 2): the four, plus `upHelper`, which `CtrlLower` never
  names but `upDep`'s body does; `upUnused` and `topUnused` are not in it.

The pinned output below is compared by `#guard_msgs`, so the file fails if the instrument gives
any other answer. Three mutant instruments run on the same pair, each pinned to its (wrong)
answer, to show that the part of the instrument it removes is load-bearing:

* M1, types only (`typesOnly := true`): misses `upFact` (used only in a proof) and `topConst`
  (used only in a body);
* M2, declared in the target only (`targetOnly`): misses `topConst`, which crosses the edge
  without being declared in `CtrlUpper`;
* M3, no closure (the crossing set taken as the move set): misses `upHelper`.

What this checks is the instrument's code on one small case; it is not a proof that the
instrument is correct on every module. The three toy theorems of the controls (`upFact`, `lowA`,
`lowB`) are `rfl` proofs with no mathematical content; their axiom sets are pinned below.
-/

open Lean Elab Command PhysProofMeta.UpwardEdgeCensus

/-- info: upward edges: CtrlLower -> CtrlUpper, CtrlUpper -> CtrlTop
verdict: upward-constants-cross
removed modules: CtrlTop, CtrlUpper
kernel crossing: topConst, upDep, upFact, upPred
source refs in declarations: topConst, upDep, upFact, upPred
source refs in commands only: topUnused [check], upUnused [example]
move set: topConst, upDep, upFact, upHelper, upPred (5 declarations, 10 lines)
M1 types only, kernel crossing: upDep, upPred
M2 target only, kernel crossing: upDep, upFact, upPred
M3 no closure, move set: topConst, upDep, upFact, upPred -/
#guard_msgs in
run_cmd liftCoreM do
  let env ← getEnv
  let g := importGraph env
  let synth : Name → Option Nat := fun m =>
    match m.components.getLast? with
    | some s => [("CtrlTop", 4), ("CtrlUpper", 3), ("CtrlLower", 2)].lookup s.toString
    | none => none
  let pre := `META.«s1062-w4-upward-edge-census».controls
  let a := pre ++ `CtrlLower
  let b := pre ++ `CtrlUpper
  let last (s : String) : String := (s.splitOn ".").getLast!
  let names (xs : Array Name) : String :=
    String.intercalate ", " ((sortedStrings xs).toList.map last)
  let edges := (upwardEdges g synth).toList.map fun (x, y) =>
    s!"{last (toString x)} -> {last (toString y)}"
  let r ← edgeReport g synth a b
  let arr (k : String) : List Json :=
    (((r.getObjVal? k).toOption.bind (·.getArr?.toOption)).getD #[]).toList
  let str (j : Json) (k : String) : String := ((j.getObjValAs? String k).toOption).getD ""
  let ctxs (j : Json) : String :=
    String.intercalate "," (((j.getObjValAs? (Array String) "contexts").toOption).getD #[]).toList
  let cmdOnly := (arr "sourceRefsInCommandsOnly").map fun j =>
    s!"{last (str j "const")} [{ctxs j}]"
  let mv := (r.getObjVal? "moveSet").toOption.getD Json.null
  let mvDecls := (((mv.getObjValAs? (Array String) "decls").toOption).getD #[]).toList.map last
  let excl := exclusiveModules g a b
  let m1 := crossings env true none a excl
  let m2 := crossings env false (some b) a excl
  let m3 ← roots ((crossings env false none a excl).map (·.used))
  let s := String.intercalate
  logInfo (s "\n"
    [s!"upward edges: {s ", " edges}",
     s!"verdict: {str r "verdict"}",
     s!"removed modules: {names (excl.foldl (init := #[]) fun acc m => acc.push m)}",
     s!"kernel crossing: {s ", " ((arr "crossingDecls").map fun j => last (str j "decl"))}",
     s!"source refs in declarations: \
      {s ", " ((arr "sourceRefsInDeclarations").map fun j => last (str j "const"))}",
     s!"source refs in commands only: {s ", " cmdOnly}",
     s!"move set: {s ", " mvDecls} ({((mv.getObjValAs? Nat "declCount").toOption).getD 0} \
      declarations, {((mv.getObjValAs? Nat "lines").toOption).getD 0} lines)",
     s!"M1 types only, kernel crossing: {names (m1.map (·.used))}",
     s!"M2 target only, kernel crossing: {names (m2.map (·.used))}",
     s!"M3 no closure, move set: {names m3}"])

/-! ## Axioms of the control theorems (toy `rfl` proofs) -/

assert_pure_kernel PhysProofMeta.UpwardEdgeCensus.Ctrl.upFact
assert_pure_kernel PhysProofMeta.UpwardEdgeCensus.Ctrl.lowA
assert_pure_kernel PhysProofMeta.UpwardEdgeCensus.Ctrl.lowB

/-- info: 'PhysProofMeta.UpwardEdgeCensus.Ctrl.upFact' does not depend on any axioms -/
#guard_msgs in #print axioms PhysProofMeta.UpwardEdgeCensus.Ctrl.upFact

/-- info: 'PhysProofMeta.UpwardEdgeCensus.Ctrl.lowA' does not depend on any axioms -/
#guard_msgs in #print axioms PhysProofMeta.UpwardEdgeCensus.Ctrl.lowA

/-- info: 'PhysProofMeta.UpwardEdgeCensus.Ctrl.lowB' does not depend on any axioms -/
#guard_msgs in #print axioms PhysProofMeta.UpwardEdgeCensus.Ctrl.lowB
