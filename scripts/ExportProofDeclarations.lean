import Lean
open Lean Meta

/-! Adapted from the sealed RC2 audit ExportDeclarations.lean (2026-10-31).
Audit format v2: elaborated kernel expression DAGs, not pretty-printed statements.
Bound-variable indices are retained; binder display names and Expr.mdata are omitted.
Universe parameters are renamed by position in each declaration's levelParams.
Constant names, binder info, universe operations and all expression constructors remain.
The Python consumer hashes canonical nodes with SHA-256 (no Lean/hash64 dependency).
All constants belonging to PhysProof modules are emitted, including private/generated ones.
Imported compiled axiom metadata is reported by Lean.collectAxioms; this instrument does
not itself recheck imported proofs. The accompanying build/source receipt supplies provenance.
-/

def arr (xs : Array Json) : Json := Json.arr xs
def str (s : String) : Json := toJson s
def num (n : Nat) : Json := toJson n

def paramIndex (n : Name) : List Name → Nat → Option Nat
  | [], _ => none
  | x :: xs, i => if n == x then some i else paramIndex n xs (i+1)

partial def levelJSON (ps : List Name) : Level → Json
  | .zero => arr #[str "zero"]
  | .succ l => arr #[str "succ", levelJSON ps l]
  | .max a b => arr #[str "max", levelJSON ps a, levelJSON ps b]
  | .imax a b => arr #[str "imax", levelJSON ps a, levelJSON ps b]
  | .param n => match paramIndex n ps 0 with
      | some i => arr #[str "param", num i]
      | none => arr #[str "freeParam", str n.toString]
  | .mvar id => arr #[str "levelMVar", str id.name.toString]

def binderJSON : BinderInfo → Json
  | .default => str "explicit"
  | .implicit => str "implicit"
  | .strictImplicit => str "strictImplicit"
  | .instImplicit => str "instance"

structure DagState where
  cache : Std.HashMap USize Nat := {}
  nodes : Array Json := #[]

unsafe def expressionDAG (ps : List Name) (e : Expr) : Nat × Array Json :=
  let (i, s) := (go e).run {}
  (i, s.nodes)
where
  go (e : Expr) : StateM DagState Nat := do
    let key := ptrAddrUnsafe e
    if let some i := (← get).cache[key]? then return i
    if let .mdata _ b := e then return ← go b
    let node ← match e with
      | .bvar i => pure <| arr #[str "bvar", num i]
      | .fvar id => pure <| arr #[str "fvar", str id.name.toString]
      | .mvar id => pure <| arr #[str "mvar", str id.name.toString]
      | .sort l => pure <| arr #[str "sort", levelJSON ps l]
      | .const n ls => pure <| arr #[str "const", str n.toString, toJson (ls.map (levelJSON ps))]
      | .app f a => do pure <| arr #[str "app", num (← go f), num (← go a)]
      | .lam _ t b bi => do pure <| arr #[str "lam", binderJSON bi, num (← go t), num (← go b)]
      | .forallE _ t b bi => do pure <| arr #[str "forall", binderJSON bi, num (← go t), num (← go b)]
      | .letE _ t v b _ => do pure <| arr #[str "let", num (← go t), num (← go v), num (← go b)]
      | .lit (.natVal n) => pure <| arr #[str "nat", num n]
      | .lit (.strVal s) => pure <| arr #[str "string", str s]
      | .mdata _ b => do pure <| num (← go b) -- unreachable: handled above
      | .proj n i b => do pure <| arr #[str "proj", str n.toString, num i, num (← go b)]
    let i := (← get).nodes.size
    modify fun s => { s with cache := s.cache.insert key i, nodes := s.nodes.push node }
    return i

def kindOf : ConstantInfo → String
  | .axiomInfo _ => "axiom" | .defnInfo _ => "definition" | .thmInfo _ => "theorem"
  | .opaqueInfo _ => "opaque" | .quotInfo _ => "quotient" | .inductInfo _ => "inductive"
  | .ctorInfo _ => "constructor" | .recInfo _ => "recursor"

def eraseProofs (e : Expr) : MetaM Expr :=
  Meta.transform e (pre := fun x => do
    if ← Meta.isProof x then return .done (mkConst `STATEMENT_AUDIT_ERASED_PROOF)
    return .continue)

unsafe def declarationMetadata (ci : ConstantInfo) : Json :=
  match ci with
  | .defnInfo v => Json.mkObj [("hints", match v.hints with
      | .abbrev => str "abbrev" | .opaque => str "opaque" | .regular n => arr #[str "regular", num n.toNat]),
      ("safety", str (reprStr v.safety)), ("mutual", toJson (v.all.map Name.toString))]
  | .thmInfo v => Json.mkObj [("mutual", toJson (v.all.map Name.toString))]
  | .opaqueInfo v => Json.mkObj [("mutual", toJson (v.all.map Name.toString))]
  | .inductInfo v => Json.mkObj [("numParams", num v.numParams), ("numIndices", num v.numIndices),
      ("mutual", toJson (v.all.map Name.toString)), ("constructors", toJson (v.ctors.map Name.toString)),
      ("numNested", num v.numNested), ("isRec", toJson v.isRec), ("isReflexive", toJson v.isReflexive)]
  | .ctorInfo v => Json.mkObj [("inductive", str v.induct.toString), ("constructorIndex", num v.cidx),
      ("numParams", num v.numParams), ("numFields", num v.numFields)]
  | .recInfo v =>
      let rules := v.rules.map fun r =>
        let (root, nodes) := expressionDAG ci.levelParams r.rhs
        Json.mkObj [("constructor", str r.ctor.toString), ("numFields", num r.nfields),
          ("rhsRoot", num root), ("rhsNodes", toJson nodes)]
      Json.mkObj [("mutual", toJson (v.all.map Name.toString)), ("numParams", num v.numParams),
        ("numIndices", num v.numIndices), ("numMotives", num v.numMotives), ("numMinors", num v.numMinors),
        ("kReduction", toJson v.k), ("rules", toJson rules)]
  | .quotInfo v => Json.mkObj [("quotientKind", str (match v.kind with
      | .type => "type" | .ctor => "constructor" | .lift => "lift" | .ind => "induction"))]
  | .axiomInfo _ => Json.mkObj []

unsafe def writeControls (outPath : String) : IO UInt32 := do
  let out ← IO.FS.Handle.mk outPath .write
  let a := Expr.forallE `x (.sort (.param `u)) (.bvar 0) .default
  let b := Expr.forallE `y (.sort (.param `v)) (.bvar 0) .default
  let cases : Array (String × List Name × Expr) := #[
    ("alpha_u_x", [`u], a), ("alpha_v_y", [`v], b),
    ("metadata", [`u], .mdata {} a),
    ("binder_implicit", [`u], .forallE `x (.sort (.param `u)) (.bvar 0) .implicit),
    ("changed_bound_variable", [`u], .forallE `x (.sort (.param `u)) (.bvar 1) .default),
    ("true", [], mkConst `True), ("false", [], mkConst `False),
    ("new_hypothesis", [], .forallE `h (mkConst `True) (mkConst `True) .default),
    ("prop", [], .sort .zero), ("type", [], .sort (.succ .zero)),
    ("bound5", [], .lit (.natVal 5)), ("bound6", [], .lit (.natVal 6)),
    ("private0", [], mkConst "_private.PhysProof.Test.0.helper".toName),
    ("private1", [], mkConst "_private.PhysProof.Test.1.helper".toName)]
  for (name, ps, e) in cases do
    let (root, nodes) := expressionDAG ps e
    out.putStrLn <| (Json.mkObj [("case", str name), ("root", num root), ("nodes", toJson nodes)]).compress
  out.flush
  return 0

unsafe def mainImpl (args : List String) : IO UInt32 := do
  if let ["--controls", outPath] := args then return ← writeControls outPath
  let outPath :: importNames := args | IO.eprintln "usage: OUTPUT.jsonl IMPORT..."; return 2
  if importNames.isEmpty then IO.eprintln "at least one import is required"; return 2
  Lean.initSearchPath (← Lean.findSysroot)
  enableInitializersExecution
  let env ← importModules (importNames.toArray.map fun n => {module := n.toName}) {}
    (trustLevel := 1024) (loadExts := true) (level := .private)
  let ctx : Core.Context := {fileName := "<exhaustive-statement-audit>", fileMap := default, maxHeartbeats := 0, options := {}}
  let st : Core.State := {env := env}
  let out ← IO.FS.Handle.mk outPath .write
  let modules := env.header.moduleNames.filter fun n => n == `PhysProof || (`PhysProof).isPrefixOf n
  out.putStrLn <| (Json.mkObj [("record", str "header"), ("schema", str "physproof-declarations-v2"),
    ("leanVersion", str Lean.versionString), ("imports", toJson importNames),
    ("projectModules", toJson (modules.map Name.toString))]).compress
  let mut count := 0
  let all := env.constants.map₁.toList.toArray.qsort (fun a b => Name.lt a.1 b.1)
  for (n, ci) in all do
    let some idx := env.getModuleIdxFor? n | continue
    let modName := env.header.moduleNames[idx.toNat]!
    unless modName == `PhysProof || (`PhysProof).isPrefixOf modName do continue
    let user := (privateToUserName? n).getD n
    let (isP, _) ← (MetaM.run' (isProp ci.type)).toIO ctx st
    let (axs, _) ← (collectAxioms (m := CoreM) n).toIO ctx st
    let (prio, _) ← (getInstancePriority? n).toIO ctx st
    let (typeRoot, typeNodes) := expressionDAG ci.levelParams ci.type
    let value := ci.value? (allowOpaque := true)
    let directType := ci.type.getUsedConstants.toList.map Name.toString
    let directValue := value.map (fun v => v.getUsedConstants.toList.map Name.toString) |>.getD []
    let (valueRoot, valueNodes) := if isP then (0, #[]) else
      match value with | some v => expressionDAG ci.levelParams v | none => (0, #[])
    let (dataRoot, dataNodes, dataError) ← if isP then pure (0, #[], none) else
      match value with
      | none => pure (0, #[], none)
      | some v => do
        try
          let (erased, _) ← (MetaM.run' (eraseProofs v)).toIO ctx st
          let (root, nodes) := expressionDAG ci.levelParams erased
          pure (root, nodes, none)
        catch e => pure (0, #[], some e.toString)
    out.putStrLn <| (Json.mkObj [
      ("record", str "declaration"), ("module", str modName.toString),
      ("name", str n.toString), ("userName", str user.toString),
      ("private", toJson ((privateToUserName? n).isSome)), ("internal", toJson user.isInternal),
      ("kind", str (kindOf ci)), ("isProp", toJson isP),
      ("declarationMetadata", declarationMetadata ci),
      ("reducibility", str (reprStr (getReducibilityStatusCore env n))),
      ("unsafe", toJson ci.isUnsafe), ("partial", toJson ci.isPartial),
      ("universeCount", num ci.levelParams.length),
      ("universeNames", toJson (ci.levelParams.map Name.toString)),
      ("typeRoot", num typeRoot), ("typeNodes", toJson typeNodes),
      ("valueRoot", num valueRoot), ("valueNodes", toJson valueNodes),
      ("dataRoot", num dataRoot), ("dataNodes", toJson dataNodes),
      ("dataError", toJson dataError),
      ("typeConstants", toJson directType), ("valueConstants", toJson directValue),
      ("typeHasSorry", toJson ci.type.hasSorry),
      ("valueHasSorry", toJson ((value.map Expr.hasSorry).getD false)),
      ("axioms", toJson (axs.map Name.toString)),
      ("isInstance", toJson (isInstanceCore env n)), ("instancePriority", toJson (prio.map toString))]).compress
    count := count + 1
    if count % 2000 == 0 then IO.eprintln s!"EXPORT_PROGRESS {count}"
  out.putStrLn <| (Json.mkObj [("record", str "footer"), ("declarations", num count)]).compress
  out.flush
  IO.eprintln s!"EXPORT_COMPLETE {count} declarations from {modules.size} project modules"
  return 0

def main (args : List String) : IO UInt32 := unsafe mainImpl args
