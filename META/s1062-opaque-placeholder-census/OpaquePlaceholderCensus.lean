import PhysProof
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option Elab.async false

/-!
# s1062: machine-checked census of the opaque-placeholder axioms

META evidence (not in the build, not a gate). It informs the open decision
`s918-node-trust-kernel-census` (whether trust levels should be recomputed from the kernel
axiom closure) by saying, axiom by axiom and from the environment rather than from a name
list, which live project axioms are opaque placeholders. It completes the s919 axiom sweep
(`META/s919-scope/axiom-sweep/qd-pregeo/OpaquePropAxioms.lean`, which covered 3 axioms by
hand).

## The instrument

One `run_cmd` walks `env.constants` after `import PhysProof`. A constant counts as a project
axiom when it is `ConstantInfo.axiomInfo`, its declaring module is `PhysProof` or
`PhysProof.*`, and its name has no `_native` component (the `native_decide` auxiliaries are
counted separately). Each project axiom's type is sorted into one class:

* **(i) opaque-own-binders**: the type is a proposition `∀ x₁ … xₙ, C x₁ … xₙ` (n may be 0)
  whose head `C` is an `opaque` constant (`ConstantInfo.opaqueInfo`) applied to exactly the
  axiom's own binders, in order. Read off by `forallTelescope` (no reduction).
* **(i') opaque-other-args**: a proposition whose head is an `opaque` constant applied to
  anything else.
* **(ii) data**: the type is not a proposition (`isProp` fails), so the axiom declares a
  term, function or predicate rather than asserting a fact.
* **(iii) other**: every remaining proposition.

For every class-(i) and (i') axiom `A : ∀ xs, C args` the file runs the checks below, and
the file fails to compile if items 1 or 2 fail (item 3 is printed, not enforced; what checks
what is listed under "What is checked, and by what"):

1. **Not closed trivially.** The tactic script `intros; exact trivial` does not close the
   goal `A`'s type (an elaborator check), and the kernel rejects the term
   `fun xs => True.intro` at that type with a type mismatch (`Environment.addDeclCore`, run
   without changing the environment; a kernel check). This is evidence, not a proof, that
   `A` is unprovable without itself.
2. **Model.** Replace `C` by its own stored kernel value (`opaqueInfo.value`, universe
   instantiated) and beta-reduce. The same script closes the result, the kernel accepts
   `fun xs => True.intro` there, and the closed proof is added as the theorem
   `PhysProofMeta.OpaquePlaceholderCensus.model.<axiom name>`, whose `collectAxioms` may
   contain only `propext`, `Classical.choice` and `Quot.sound` (seven model statements
   mention Mathlib structures whose definitions use them; the proof term uses none).
   Every opaque found stores `fun xs => @default Prop instInhabitedProp`, which is `True`.
3. **Observers.** For every OTHER project axiom (the 32 `native_decide` auxiliaries
   included), the dependency closure of its type is computed: types of all constants,
   values of definitions, the constructors of inductive types, the inductive of a
   constructor or recursor. Opaque and theorem values are not followed (the kernel never
   unfolds an opaque, and a proof's value does not change what a statement says). Only
   project constants are expanded: a Mathlib or core constant cannot mention a project
   one. The axioms whose closure contains `C` are reported.

It also lists every field of a project structure whose type is headed by a class-(i)
opaque, with its default-value function and whether that default uses the placeholder;
every own or inherited default-value function whose value uses a class-(i) axiom; the
project constants whose value uses each class-(i) axiom directly; and the project
constants with a binder (hypothesis) whose type is headed by a class-(i) opaque. It cross-checks the
class-(i) set against `.axiom-stratification.json` (read from the working tree) and against
the in-tree ledger `PhysProof.Axioms.allLiveAxiomItems`, failing closed: a missing,
unparsable or empty JSON, an empty ledger, a size difference or any name in one list and
not the other stops the file. Finally it measures the base of the meta-level argument below
(`CENSUS-BASE`): every axiom of the environment outside the project, with its module and
whether it is `unsafe`, and the project declarations whose value names `sorryAx` directly.
A second pass (`CENSUS-BASE-SORRY`) measures the base's own dependence on `sorryAx`:
`collectAxioms` for every safe axiom other than `sorryAx`, and for every project constant.

## What is checked, and by what

**Kernel-checked** (Lean's kernel accepts or rejects a declaration; the file fails if the
outcome is not the expected one):
* item 1's kernel half, for each of the 64 class-(i)/(i') axioms;
* item 2: the 64 model theorems (added with `addDecl`) and the kernel's acceptance of
  `fun xs => True.intro` at each substituted type;
* the five joint-model theorems below: the private `gribov_no_global_gauge_axiom` with
  `GribovAdmissibleTopology := False` (its axioms are the standard three plus
  `LieAlgValued1FormIsSmooth.placeholder`, which enters through constants in its
  statement), and the four `*_through_adapter` axioms with `AgreesWithLean4Lean := False`
  (no axioms);
* controls C2b and C2d.

**Elaborator-checked** (a tactic run, not the kernel; enforced): item 1's script half,
item 2's script, controls C2a, C2c and C3.

**Computed by this file's own MetaM code** (`classify`, `depClosure`, `shortName`, the
field and default-function scans), so the trust base is that code as written, not the
kernel. `depClosure` does not follow opaque or theorem values, by design; control C4 shows
its constructor edge is load-bearing, and C1 runs `classify` on five mutants. Enforced
(the file fails on a wrong outcome): the locality check (no axiom outside the 68 re-proved
ones, among the project axioms, the 32 `native_decide` auxiliaries and the safe non-project
axioms other than `sorryAx`, has a reinterpreted opaque in its dependency closure); the
cross-checks; the absence of any `unsafe` project axiom; in `CENSUS-BASE-SORRY` (with
Lean's `collectAxioms`), that no project axiom or `native_decide` auxiliary has `sorryAx`
in its closure, that no project constant names directly a non-project constant whose
closure contains `sorryAx`, and that no project constant depends on a safe axiom outside T
(defined below) other than `sorryAx`, i.e. on `sandwichedRenyiEntropy_DPI_ax` (51 project
constants do depend on `sorryAx`, which is outside T; printed, not enforced); controls C1,
C4 and C5. Printed, not enforced: the classification counts, item 3's observer lists, the
field and default-function lists, the user counts and the rest of the `CENSUS-BASE` and
`CENSUS-BASE-SORRY` measurements.

## What is argued, not checked

Argued at the meta level in `README.md`, resting on the standard reading of Lean's kernel
(an opaque constant is a typed atom: no typing rule uses its value, so a model may read it
as any element of its type). Let T be the safe axioms of the environment whose
`collectAxioms` does not contain `sorryAx`: the 91 project axioms, the 32 `native_decide`
auxiliaries, `propext`, `Classical.choice` and `Quot.sound`, as `CENSUS-BASE` and
`CENSUS-BASE-SORRY` measure. Two safe axioms are excluded. One is `sorryAx` itself. The
other is the non-project axiom `sandwichedRenyiEntropy_DPI_ax` (quantumInfo dependency):
its statement depends on `sorryAx` through `SandwichedRelRentropy`, and its
`#print axioms` lists `sorryAx`. quantumInfo's own source records the same
(`QuantumInfo/Finite/Entropy/DPI.lean`, `#guard_msgs` on `#print axioms`). No project
declaration depends on it, or names directly any non-project constant whose closure
contains `sorryAx` (`CENSUS-BASE-SORRY`, enforced). The unsafe compiler axioms of
`Init.Prelude` (`lcProof`, `lcCast`, `lcUnreachable`, ...) cannot occur in a safe
declaration and are not in T. Let T₀ be T without the 68 re-proved axioms: the 23
remaining project axioms, the 32 auxiliaries and the standard three.

* relative consistency of the AXIOMS: if T₀ has such a model, so does T (read every
  class-(i) opaque as `True`, `GribovAdmissibleTopology` and `AgreesWithLean4Lean` as
  `False`; each re-proof is a theorem from T₀ plus, for the Gribov one,
  `LieAlgValued1FormIsSmooth.placeholder`, which holds under that reading by its own model
  theorem, so soundness carries every re-proof into the new model). This is not a claim
  about the library: the 40 project declarations whose values name `sorryAx` directly, and
  everything built on them (11 more, `CENSUS-BASE-SORRY`), are not consequences of T, and 3
  of the 40 have statements that reach a reinterpreted opaque (`CENSUS-BASE`);
* conservativity: if a statement's dependency closure contains none of the 65
  reinterpreted opaques and it is derivable with axioms in T (so without `sorryAx`), it
  holds in every such model of T₀;
* non-provability without the axiom in general (the checks above try two closing scripts
  and one kernel term, not every proof).

Nothing here changes an in-tree statement, label, count or ledger. -/

open Lean Meta Elab Command Term

namespace PhysProofMeta.OpaquePlaceholderCensus

/-- The declaring module of `n` when it is `PhysProof` or `PhysProof.*`. -/
def projModule? (env : Environment) (n : Name) : Option Name :=
  match env.getModuleIdxFor? n with
  | some idx =>
    let m := env.header.moduleNames[idx.toNat]!
    if (`PhysProof).isPrefixOf m then some m else none
  | none => none

/-- The four classes of the census. -/
inductive Shape where
  | opaqueOwnBinders (c : Name)
  | opaqueOtherArgs (c : Name)
  | data
  | other (head : String)
  deriving Inhabited, BEq

def Shape.tag : Shape → String
  | .opaqueOwnBinders _ => "i-opaque-own-binders"
  | .opaqueOtherArgs _ => "i'-opaque-other-args"
  | .data => "ii-data"
  | .other _ => "iii-other"

def Shape.opaque? : Shape → Option Name
  | .opaqueOwnBinders c => some c
  | .opaqueOtherArgs c => some c
  | _ => none

/-- Classify an axiom's type. Syntactic: `forallTelescope` does not reduce. -/
def classify (ty : Expr) : MetaM Shape := do
  unless (← isProp ty) do return .data
  forallTelescope ty fun xs body => do
    match body.getAppFn with
    | .const c _ =>
      match (← getEnv).find? c with
      | some (.opaqueInfo _) =>
        let args := body.getAppArgs
        if args.size == xs.size && (args.zip xs).all (fun (a, x) => a == x) then
          return .opaqueOwnBinders c
        else return .opaqueOtherArgs c
      | _ => return .other (toString c)
    | f => return .other (toString f.ctorName)

/-- Replace every occurrence of the constant `c` in `e` by `val c us` and beta-reduce. -/
def substConst (c : Name) (val : List Level → Expr) (e : Expr) : MetaM Expr := do
  let e' := e.replace fun t =>
    match t with
    | .const n us => if n == c then some (val us) else none
    | _ => none
  Core.betaReduce e'

/-- The stored kernel value of the opaque `c`, universe-instantiated. -/
def opaqueValueAt (c : Name) : MetaM (List Level → Expr) := do
  let some (.opaqueInfo v) := (← getEnv).find? c | throwError "{c} is not an opaque"
  return fun us => v.value.instantiateLevelParams v.levelParams us

/-- Is the stored value of an opaque literally `fun xs => @default Prop instInhabitedProp`? -/
def valueIsDefaultProp (v : OpaqueVal) : MetaM Bool :=
  lambdaTelescope v.value fun _ b =>
    return b.isAppOfArity ``Inhabited.default 2 &&
      (b.getArg! 0).isProp && (b.getArg! 1).isConstOf ``instInhabitedProp

/-- Run `tac` on the goal `goal`; return the proof when it closes the goal with a term that
has no metavariable and no `sorry`. The elaborator state is restored either way. -/
def tryClose (goal : Expr) (tac : TSyntax `tactic) : TermElabM (Option Expr) := do
  let s ← saveState
  let r ← try
      let mv ← mkFreshExprMVar goal
      let rest ← Tactic.run mv.mvarId! (Tactic.evalTactic tac)
      let pf ← instantiateMVars mv
      if rest.isEmpty && !pf.hasMVar && !pf.hasSorry then pure (some pf) else pure none
    catch _ => pure none
  s.restore (restoreInfo := true)
  return r

/-- The census tactic script: `intros; exact trivial`. -/
def trivialScript : TermElabM (TSyntax `tactic) := `(tactic| (intros; exact trivial))

/-- Kernel check of `value : type` as a theorem, WITHOUT changing the environment.
`none` means accepted; `some msg` is the kernel's rejection. -/
def kernelCheck (lps : List Name) (type value : Expr) : CoreM (Option String) := do
  let env ← getEnv
  let decl := Declaration.thmDecl
    { name := `_opaque_census_kernel_test, levelParams := lps, type, value }
  match env.addDeclCore (Core.getMaxHeartbeats (← getOptions)).toUSize 512 decl none with
  | .ok _ => return none
  | .error e =>
    return some (← (Kernel.Exception.toMessageData e (← getOptions)).toString)

/-- `fun xs => True.intro` over the leading binders of `ty`. -/
def trivialTerm (ty : Expr) : MetaM Expr :=
  forallTelescope ty fun xs _ => mkLambdaFVars xs (mkConst ``True.intro)

/-- Dependency closure of `roots`, expanding project constants only: types of all
constants, values of definitions, constructors of inductives, the inductive of a
constructor or recursor. `followCtors := false` is the control that drops the
inductive-to-constructor edge. -/
partial def depClosure (env : Environment) (roots : Array Name)
    (followCtors : Bool := true) : NameSet := Id.run do
  let mut visited : NameSet := {}
  let mut stack : Array Name := roots
  repeat
    match stack.back? with
    | none => break
    | some n =>
      stack := stack.pop
      if visited.contains n then continue
      visited := visited.insert n
      if (projModule? env n).isNone then continue
      let some ci := env.find? n | continue
      let mut deps := ci.type.getUsedConstants
      match ci with
      | .defnInfo v => deps := deps ++ v.value.getUsedConstants
      | .inductInfo v =>
        if followCtors then deps := deps ++ v.ctors.toArray
        deps := deps ++ v.all.toArray
      | .ctorInfo v => deps := deps.push v.induct
      | .recInfo v => deps := deps ++ v.all.toArray
      | _ => pure ()
      for d in deps do
        unless visited.contains d do stack := stack.push d
  return visited

/-- Ledger short name (the convention of `.axiom-stratification.json`). -/
def shortName (n : Name) : String :=
  let u := (privateToUserName? n).getD n
  match u with
  | .str (.str _ p) "placeholder" => s!"{p}.placeholder"
  | .str (.str _ "IsDefEq") c => s!"IsDefEq.{c}"
  | .str _ s => s
  | _ => u.toString

/-- Heads of the binder domains along the leading `∀`/`→` chain (loose bound variables are
harmless for a head check). -/
partial def binderHeads (e : Expr) (acc : Array Name := #[]) : Array Name :=
  match e with
  | .forallE _ d b _ =>
    let acc := match d.getAppFn with | .const c _ => acc.push c | _ => acc
    binderHeads b acc
  | .mdata _ b => binderHeads b acc
  | _ => acc

/-- Head constant of the body under the leading `∀`/`→` chain (syntactic, no reduction). -/
partial def forallBodyHead : Expr → Option Name
  | .forallE _ _ b _ => forallBodyHead b
  | .mdata _ b => forallBodyHead b
  | e => e.getAppFn.constName?

def modelPrefix : Name := `PhysProofMeta.OpaquePlaceholderCensus.model

def jstrs (xs : Array Name) : Json := toJson (xs.map toString)

/-- Up to `k` names, preferring user-facing (non-internal) ones, sorted. -/
def sample (xs : Array Name) (k : Nat := 6) : Array Name :=
  let pub := xs.filter (fun n => !n.isInternalDetail)
  let pool := if pub.isEmpty then xs else pub
  (pool.qsort (fun a b => a.toString < b.toString)).extract 0 k

/-- All project axioms (`_native` auxiliaries excluded), sorted by name. -/
def projectAxioms (env : Environment) (native : Bool := false) : Array (Name × AxiomVal) :=
  let all := env.constants.toList.filterMap fun (n, ci) =>
    match ci with
    | .axiomInfo v =>
      if (projModule? env n).isSome && n.components.contains `_native == native then
        some (n, v) else none
    | _ => none
  all.toArray.qsort (fun a b => a.1.toString < b.1.toString)

/-- The short names listed under `axioms` in a stratification JSON. Fails closed: throws
when the file is missing or unparsable, has no `axioms` array, or lists no name. -/
def readStratNames (path : System.FilePath) : IO (Array String) := do
  let raw ← IO.FS.readFile path
  let j ← match Json.parse raw with
    | .ok j => pure j
    | .error e => throw (IO.userError s!"{path}: not JSON ({e})")
  let arr ← match (j.getObjValD "axioms").getArr? with
    | .ok a => pure a
    | .error e => throw (IO.userError s!"{path}: no axioms array ({e})")
  let names := arr.filterMap fun a => (a.getObjValAs? String "name").toOption
  if names.isEmpty then throw (IO.userError s!"{path}: lists no axiom")
  return names

/-- The cross-check mismatch lists between the environment's project-axiom short names,
the class-(i) short names, the stratification JSON and the in-tree ledger. Every list must
be empty. -/
def crossCheckMismatches (envShort iShort stratNames ledger : Array String) :
    List (String × Array String) :=
  let stratPlaceholders := stratNames.filter (·.endsWith ".placeholder")
  let envPlaceholders := envShort.filter (·.endsWith ".placeholder")
  let sizeNote (k : String) (a b : Nat) : Array String :=
    if a == b then #[] else #[s!"{k}: {a} vs {b}"]
  -- (`id`: without it, a trailing `[` notation imported with PhysProof reads the list as
  -- part of the `let` value above, and parsing fails)
  id [("stratification_missing_in_env", stratNames.filter (fun s => !envShort.contains s)),
   ("env_missing_in_stratification", envShort.filter (fun s => !stratNames.contains s)),
   ("stratification_placeholders_not_class_i",
      stratPlaceholders.filter (fun s => !iShort.contains s)),
   ("placeholder_named_outside_class_i", envPlaceholders.filter (fun s => !iShort.contains s)),
   ("ledger_missing_in_env", ledger.filter (fun s => !envShort.contains s)),
   ("env_missing_in_ledger", envShort.filter (fun s => !ledger.contains s)),
   ("size_mismatch", sizeNote "env/stratification" envShort.size stratNames.size ++
      sizeNote "env/ledger" envShort.size ledger.size),
   ("empty_input", (if envShort.isEmpty then #["env"] else #[]) ++
      (if stratNames.isEmpty then #["stratification"] else #[]) ++
      (if ledger.isEmpty then #["ledger"] else #[]))]

/-- Throw unless every cross-check list is empty. -/
def enforceCrossChecks (m : List (String × Array String)) : CoreM Unit := do
  let bad := m.filter (fun (_, v) => !v.isEmpty)
  unless bad.isEmpty do
    throwError "opaque census: cross-check failed: {bad.map fun (k, v) => s!"{k}={v}"}"

end PhysProofMeta.OpaquePlaceholderCensus

-- The pass walks every constant of the environment once per scan; the command-wide
-- heartbeat budget is raised for this one command (META evidence, not a build file).
set_option maxHeartbeats 4000000 in
open PhysProofMeta.OpaquePlaceholderCensus in
run_cmd liftTermElabM do
  let env ← getEnv
  let axs := projectAxioms env
  let nativeAxs := projectAxioms env (native := true)
  let mut shapes : Array (Name × AxiomVal × Shape) := #[]
  for (n, v) in axs do
    shapes := shapes.push (n, v, ← classify v.type)
  -- every project axiom, one line each
  for (n, v, s) in shapes do
    let nb ← forallTelescope v.type fun xs _ => pure xs.size
    IO.println ("CENSUS-AXIOM " ++ (Json.mkObj [
      ("axiom", toString n), ("short", shortName n),
      ("module", toString ((projModule? env n).getD .anonymous)),
      ("class", s.tag), ("opaque", toJson ((s.opaque?).map toString)),
      ("binders", toJson nb), ("levelParams", toJson v.levelParams.length)]).compress)
  let classI := shapes.filter (fun (_, _, s) => s matches .opaqueOwnBinders _)
  let classIp := shapes.filter (fun (_, _, s) => s matches .opaqueOtherArgs _)
  let opaquesI : Array Name := classI.filterMap (fun (_, _, s) => s.opaque?)
  let axiomsI : Array Name := classI.map (·.1)
  -- one pass over project constants: statements mentioning a class-(i) opaque, hypotheses
  -- headed by one, and direct value-level uses of a class-(i) axiom
  let mut typeMentions : Std.HashMap Name (Array Name) := {}
  let mut hypUsers : Std.HashMap Name (Array Name) := {}
  let mut valueUsers : Std.HashMap Name (Array Name) := {}
  for (n, ci) in env.constants.toList do
    if (projModule? env n).isNone then continue
    if ci matches .axiomInfo _ then continue
    for c in ci.type.getUsedConstants do
      if opaquesI.contains c then
        typeMentions := typeMentions.insert c ((typeMentions.getD c #[]).push n)
    for c in (binderHeads ci.type).toList.eraseDups do
      if opaquesI.contains c then
        hypUsers := hypUsers.insert c ((hypUsers.getD c #[]).push n)
    if let some val := ci.value? (allowOpaque := true) then
      let used := val.getUsedConstants
      for a in used do
        if axiomsI.contains a then
          valueUsers := valueUsers.insert a ((valueUsers.getD a #[]).push n)
      -- default-value functions (own and inherited) whose value is a class-(i) axiom
      match n with
      | .str _ last =>
        if last == "_default" || last == "_inherited_default" then
          for a in used do
            if axiomsI.contains a then
              IO.println ("CENSUS-DEFAULTFN " ++ (Json.mkObj [("defaultFn", toString n),
                ("kind", last), ("axiom", toString a)]).compress)
      | _ => pure ()
  -- structure fields headed by a class-(i) opaque
  let mut fieldsOf : Std.HashMap Name (Array Json) := {}
  let mut nFields := 0
  let mut nDefaulted := 0
  for (sn, ci) in env.constants.toList do
    unless ci matches .inductInfo _ do continue
    if (projModule? env sn).isNone || !isStructure env sn then continue
    for f in getStructureFields env sn do
      let some proj := getProjFnForField? env sn f | continue
      let some pci := env.find? proj | continue
      let some c := (forallBodyHead pci.type) | continue
      unless opaquesI.contains c do continue
      let some (ax, _, _) := classI.find? (fun (_, _, s) => s.opaque? == some c) | continue
      let dflt := getDefaultFnForField? env sn f
      let eff := getEffectiveDefaultFnForField? env sn f
      let dfltUses : Bool := match eff.bind env.find? with
        | some dci => (dci.value?.map (fun e => e.getUsedConstants.contains ax)).getD false
        | none => false
      nFields := nFields + 1
      if dfltUses then nDefaulted := nDefaulted + 1
      let row := Json.mkObj [("structure", toString sn), ("field", toString f),
        ("opaque", toString c), ("axiom", toString ax),
        ("defaultFn", toJson ((dflt <|> eff).map toString)),
        ("defaultIsPlaceholder", toJson dfltUses)]
      IO.println ("CENSUS-FIELD " ++ row.compress)
      fieldsOf := fieldsOf.insert c ((fieldsOf.getD c #[]).push row)
  -- per class-(i)/(i') checks
  let script ← trivialScript
  let mut failures : Array String := #[]
  let mut nDefaultValue := 0
  let mut observedOutside : Array (Name × String × Array Name) := #[]
  for (n, v, s) in classI ++ classIp do
    let some c := s.opaque? | continue
    let some (.opaqueInfo ov) := env.find? c | throwError "{c} is not an opaque"
    let isDflt ← valueIsDefaultProp ov
    if isDflt then nDefaultValue := nDefaultValue + 1
    let tacOpaque ← tryClose v.type script
    let kOpaque ← kernelCheck v.levelParams v.type (← trivialTerm v.type)
    let mty ← substConst c (← opaqueValueAt c) v.type
    let tacModel ← tryClose mty script
    let kModel ← kernelCheck v.levelParams mty (← trivialTerm mty)
    -- the model theorem, added for real and audited
    let mname := modelPrefix ++ n
    let mut modelAxioms : Array Name := #[]
    match tacModel with
    | some pf =>
      addDecl (.thmDecl { name := mname, levelParams := v.levelParams, type := mty, value := pf })
      modelAxioms ← collectAxioms mname
    | none => pure ()
    -- observers
    let mut obsI : Array Name := #[]
    let mut obsOther : Array Name := #[]
    for (m, w, s') in shapes ++ nativeAxs.map (fun (m, w) => (m, w, Shape.other "native")) do
      if m == n then continue
      if (depClosure env w.type.getUsedConstants).contains c then
        if s' matches .opaqueOwnBinders _ then obsI := obsI.push m else obsOther := obsOther.push m
    unless obsOther.isEmpty do observedOutside := observedOutside.push (n, s.tag, obsOther)
    let concluding := shapes.filter (fun (_, _, s') => s'.opaque? == some c) |>.map (·.1)
    let rejectedForType := match kOpaque with
      | some msg => (msg.splitOn "type mismatch").length > 1 | none => false
    -- The model theorem may inherit the standard three from Mathlib constants in its
    -- statement (instances, linear maps); it must carry no other axiom.
    let modelPure := modelAxioms.all ([``propext, ``Classical.choice, ``Quot.sound].contains ·)
    let ok := tacOpaque.isNone && rejectedForType && tacModel.isSome && kModel.isNone &&
      modelPure && !v.type.hasMVar && !mty.hasMVar
    unless ok do failures := failures.push (toString n)
    let tm := typeMentions.getD c #[]
    let hu := hypUsers.getD c #[]
    let vu := valueUsers.getD n #[]
    -- direct users that are theorems whose statement is exactly the (binder-free) opaque
    let restating := vu.filter fun u =>
      match env.find? u with
      | some (.thmInfo t) => t.type.isConstOf c
      | _ => false
    IO.println ("CENSUS-I " ++ (Json.mkObj [
      ("axiom", toString n), ("short", shortName n), ("class", s.tag),
      ("opaque", toString c), ("opaqueValueIsDefaultProp", toJson isDflt),
      ("opaqueUnsafe", toJson ov.isUnsafe),
      ("scriptClosesOpaqueGoal", toJson tacOpaque.isSome),
      ("kernelAcceptsTrivialOnOpaque", toJson kOpaque.isNone),
      ("kernelRejection", toJson ((kOpaque.map (fun m => (m.splitOn "\n").head!)).getD "")),
      ("scriptClosesModel", toJson tacModel.isSome),
      ("kernelAcceptsTrivialOnModel", toJson kModel.isNone),
      ("modelTheorem", toJson (if tacModel.isSome then some (toString mname) else none)),
      ("modelAxioms", jstrs modelAxioms),
      ("axiomsConcludingOpaque", jstrs concluding),
      ("observedByClassI", jstrs obsI), ("observedByOthers", jstrs obsOther),
      ("fields", toJson (fieldsOf.getD c #[])),
      ("directValueUsers", toJson vu.size), ("directValueUsersSample", jstrs (sample vu)),
      ("directUsersRestatingOpaque", jstrs restating),
      ("binders", toJson (← forallTelescope v.type fun xs _ => pure xs.size)),
      ("hypothesisUsers", toJson hu.size), ("hypothesisUsersSample", jstrs (sample hu)),
      ("statementsMentioningOpaque", toJson tm.size)]).compress)
  -- cross-check 1: .axiom-stratification.json in the working tree (fails closed: a
  -- missing, unparsable or empty file throws here)
  let stratNames ← readStratNames ".axiom-stratification.json"
  let envShort := shapes.map (fun (n, _, _) => shortName n)
  let stratPlaceholders := stratNames.filter (·.endsWith ".placeholder")
  let iShort := classI.map (fun (n, _, _) => shortName n)
  let iPlaceholders := iShort.filter (·.endsWith ".placeholder")
  let envPlaceholders := envShort.filter (·.endsWith ".placeholder")
  let iNotPlaceholder := iShort.filter (fun s => !s.endsWith ".placeholder")
  -- cross-check 2: the in-tree ledger (a List String, compared, not used as the source)
  let ledger := PhysProof.Axioms.allLiveAxiomItems.toArray
  let mismatches := crossCheckMismatches envShort iShort stratNames ledger
  let mm (k : String) : Array String := ((mismatches.lookup k).getD #[])
  let placeholdersOutsideI := mm "placeholder_named_outside_class_i"
  let stratMissingInEnv := mm "stratification_missing_in_env"
  let envMissingInStrat := mm "env_missing_in_stratification"
  let stratPhNotI := mm "stratification_placeholders_not_class_i"
  let ledgerMissingInEnv := mm "ledger_missing_in_env"
  let envMissingInLedger := mm "env_missing_in_ledger"
  let count (t : String) := (shapes.filter (fun (_, _, s) => s.tag == t)).size
  IO.println ("CENSUS-SUMMARY " ++ (Json.mkObj [
    ("projectAxioms", toJson axs.size), ("nativeDecideAuxiliaryAxioms", toJson nativeAxs.size),
    ("class_i", toJson (count "i-opaque-own-binders")),
    ("class_i_prime", toJson (count "i'-opaque-other-args")),
    ("class_ii_data", toJson (count "ii-data")), ("class_iii_other", toJson (count "iii-other")),
    ("class_i_named_placeholder", toJson iPlaceholders.size),
    ("class_i_not_named_placeholder", toJson iNotPlaceholder),
    ("env_placeholder_named_axioms", toJson envPlaceholders.size),
    ("placeholder_named_outside_class_i", toJson placeholdersOutsideI),
    ("opaque_values_default_prop", toJson nDefaultValue),
    ("fields_headed_by_class_i_opaque", toJson nFields),
    ("fields_defaulting_to_placeholder", toJson nDefaulted),
    ("opaque_headed_axioms_observed_outside_class_i", toJson (observedOutside.map
        (fun (a, t, b) => Json.mkObj [("axiom", toString a), ("class", t),
          ("observers", jstrs b)]))),
    ("stratification_axioms", toJson stratNames.size),
    ("stratification_placeholders", toJson stratPlaceholders.size),
    ("stratification_missing_in_env", toJson stratMissingInEnv),
    ("env_missing_in_stratification", toJson envMissingInStrat),
    ("stratification_placeholders_not_class_i", toJson stratPhNotI),
    ("ledger_allLiveAxiomItems", toJson ledger.size),
    ("ledger_missing_in_env", toJson ledgerMissingInEnv),
    ("env_missing_in_ledger", toJson envMissingInLedger),
    ("cross_check_size_mismatch", toJson (mm "size_mismatch")),
    ("cross_check_empty_input", toJson (mm "empty_input")),
    ("check_failures", toJson failures)]).compress)
  unless failures.isEmpty do
    throwError "opaque census: checks failed for {failures}"
  enforceCrossChecks mismatches
  logInfo m!"opaque census: {axs.size} project axioms, {classI.size} class (i), \
    {classIp.size} class (i'), {count "ii-data"} data, {count "iii-other"} other; \
    every class-(i)/(i') check passed"

/-! ## Joint models for the observed opaques

The census reports two opaques that a non-class-(i) axiom observes. For each, the
observing axioms are restated with the opaques replaced as below, and each restatement is
proved and kernel-checked. The four adapter models use no axioms. The Gribov model uses
the standard three plus `LieAlgValued1FormIsSmooth.placeholder`, which enters through
constants in its statement (the gauge-slice notion is built from connections whose
smoothness field defaults to it); the Gribov axiom itself does not appear. -/

namespace PhysProofMeta.OpaquePlaceholderCensus

/-- Replace the opaque `c` by the constant-`False` family of its own type. -/
def falseFamily (c : Name) : MetaM (List Level → Expr) := do
  let some ci := (← getEnv).find? c | throwError "{c} not found"
  return fun us =>
    let ty := ci.type.instantiateLevelParams ci.levelParams us
    -- `fun xs => False` over the binders of `ty`
    let rec go : Expr → Expr
      | .forallE n d b bi => .lam n d (go b) bi
      | _ => mkConst ``False
    go ty

/-- Restate the axiom `ax` with each listed opaque replaced, close it with
`intros; contradiction`, add the result as a theorem and return its axioms. -/
def jointModel (ax : Name) (subs : List (Name × (List Level → Expr))) (thmName : Name) :
    TermElabM (Array Name) := do
  let some (.axiomInfo v) := (← getEnv).find? ax | throwError "{ax} is not an axiom"
  let mut ty := v.type
  for (c, val) in subs do ty ← substConst c val ty
  let tac ← `(tactic| (intros; contradiction))
  let some pf ← tryClose ty tac | throwError "joint model for {ax} not closed"
  addDecl (.thmDecl { name := thmName, levelParams := v.levelParams, type := ty, value := pf })
  collectAxioms thmName

end PhysProofMeta.OpaquePlaceholderCensus

open PhysProofMeta.OpaquePlaceholderCensus in
run_cmd liftTermElabM do
  let env ← getEnv
  let some gribov := (projectAxioms env).find? (fun (n, _) =>
      shortName n == "gribov_no_global_gauge_axiom") | throwError "gribov axiom not found"
  -- (a) `gribov_no_global_gauge_axiom` observes `LieAlgValued1FormIsSmooth` only through
  -- `ConnectionForm` (the opaque does not occur in the axiom's type itself). Joint model:
  -- `GribovAdmissibleTopology := False`. The closing proof is `intros; contradiction` on
  -- the hypothesis `hτ : False`. The theorem keeps `LieAlgValued1FormIsSmooth` as it is
  -- and depends on its placeholder axiom; under the joint reading that placeholder holds
  -- by its own model theorem, so soundness carries this theorem over (README, meta level;
  -- not itself a kernel statement).
  let direct := gribov.2.type.getUsedConstants.contains `PhysProof.LieAlgValued1FormIsSmooth
  let axG ← jointModel gribov.1
    [(`PhysProof.GribovAdmissibleTopology, ← falseFamily `PhysProof.GribovAdmissibleTopology)]
    `PhysProofMeta.OpaquePlaceholderCensus.joint.gribov_admissible_false
  IO.println s!"JOINT gribov_no_global_gauge_axiom [GribovAdmissibleTopology := False] axioms={axG} (LieAlgValued1FormIsSmooth occurs syntactically in the axiom type: {direct})"
  -- The statement's own constants (the gauge-slice notion is built from connections
  -- whose smoothness field is the placeholder) carry `LieAlgValued1FormIsSmooth.placeholder`;
  -- the Gribov axiom itself must not appear.
  let allowed := [``propext, ``Classical.choice, ``Quot.sound,
    `PhysProof.LieAlgValued1FormIsSmooth.placeholder]
  unless axG.all (allowed.contains ·) do
    throwError "gribov joint model uses an unexpected axiom: {axG}"
  -- (b) the class-(i') axiom `weakN_through_adapter` and the three other adapter axioms
  -- observe `AgreesWithLean4Lean`. Joint model: `AgreesWithLean4Lean := False` (the s919
  -- `adapterTheory_empty` reading), checked here for all four.
  let agrees := `PhysProof.Metatheory.Lean4LeanAdapter.AgreesWithLean4Lean
  for short in ["uniq_through_adapter", "closedN'_through_adapter", "weakN_through_adapter",
      "isType_through_adapter"] do
    let some (ax, _) := (projectAxioms env).find? (fun (n, _) => shortName n == short)
      | throwError "{short} not found"
    let r ← jointModel ax [(agrees, ← falseFamily agrees)]
      (`PhysProofMeta.OpaquePlaceholderCensus.joint.adapter_false ++ ax)
    IO.println s!"JOINT {short} [AgreesWithLean4Lean := False] axioms={r}"
  -- (c) Locality of the reinterpretation. Let R be the reinterpreted opaques (every
  -- class-(i) opaque, `GribovAdmissibleTopology`, `AgreesWithLean4Lean`) and Q the axioms
  -- that are re-proved under it (the class-(i) axioms, the Gribov axiom, the four adapter
  -- axioms). Every OTHER project axiom, the `native_decide` auxiliaries included, must
  -- have no member of R in its dependency closure.
  let mut shapes : Array (Name × Shape) := #[]
  for (n, v) in projectAxioms env do shapes := shapes.push (n, ← classify v.type)
  let classIOpaques := shapes.filterMap fun (_, s) =>
    match s with | .opaqueOwnBinders c => some c | _ => none
  let R : Array Name := classIOpaques ++ #[`PhysProof.GribovAdmissibleTopology, agrees]
  let adapterShorts := ["uniq_through_adapter", "closedN'_through_adapter",
    "weakN_through_adapter", "isType_through_adapter"]
  let Q : Array Name := (shapes.filter fun (n, s) =>
      (s matches .opaqueOwnBinders _) || n == gribov.1 || adapterShorts.contains (shortName n))
    |>.map (·.1)
  -- (d) The base of the meta-level argument, measured rather than assumed: every axiom of
  -- the environment outside the project, with its module and whether it is `unsafe` (the
  -- kernel refuses an unsafe constant inside a safe declaration).
  let modOf (n : Name) : Name := match env.getModuleIdxFor? n with
    | some idx => env.header.moduleNames[idx.toNat]!
    | none => `_current_file
  let mut nonProject : Array Json := #[]
  let mut safeNonProject : Array Name := #[]
  for (n, ci) in env.constants.toList do
    if let .axiomInfo v := ci then
      if (projModule? env n).isNone then
        nonProject := nonProject.push (Json.mkObj [("axiom", toString n),
          ("module", toString (modOf n)), ("unsafe", toJson v.isUnsafe)])
        unless v.isUnsafe do safeNonProject := safeNonProject.push n
  let unsafeProjectAxioms := (projectAxioms env ++ projectAxioms env (native := true)).filter
    (·.2.isUnsafe) |>.map (·.1)
  let mut rest : Array Name := #[]
  let mut leaks : Array String := #[]
  for (m, w) in projectAxioms env ++ projectAxioms env (native := true) do
    if Q.contains m then continue
    rest := rest.push m
    let cl := depClosure env w.type.getUsedConstants
    let hit := R.filter cl.contains
    unless hit.isEmpty do leaks := leaks.push s!"{m} sees {hit}"
  -- The safe non-project axioms other than `sorryAx` are scanned too. Three of them
  -- (`propext`, `Classical.choice`, `Quot.sound`) are in T₀; `sandwichedRenyiEntropy_DPI_ax`
  -- is outside T and T₀, because its own closure contains `sorryAx` (`CENSUS-BASE-SORRY`
  -- below), and scanning it as well is harmless. Their modules do not import PhysProof, so
  -- this scan only checks the constants their types name directly (no project constant can
  -- occur among them).
  let baseNonProject := safeNonProject.filter (· != ``sorryAx)
  for m in baseNonProject do
    let some ci := env.find? m | continue
    let hit := R.filter (depClosure env ci.type.getUsedConstants).contains
    unless hit.isEmpty do leaks := leaks.push s!"{m} sees {hit}"
  -- Project declarations whose value names `sorryAx` directly, and those among them whose
  -- statement's dependency closure reaches a reinterpreted opaque. They are not
  -- consequences of T; the meta-level argument says nothing about them.
  let mut sorried : Array Name := #[]
  let mut sorriedReach : Array Json := #[]
  for (n, ci) in env.constants.toList do
    if (projModule? env n).isNone then continue
    let some val := ci.value? (allowOpaque := true) | continue
    if val.getUsedConstants.contains ``sorryAx then
      sorried := sorried.push n
      let hit := R.filter (depClosure env ci.type.getUsedConstants).contains
      unless hit.isEmpty do
        sorriedReach := sorriedReach.push (Json.mkObj [("decl", toString n),
          ("reaches", jstrs hit)])
  IO.println ("CENSUS-LOCALITY " ++ (Json.mkObj [
    ("reinterpretedOpaques", toJson R.size), ("reprovedAxioms", toJson Q.size),
    ("remainingAxiomsIncludingNative", toJson rest.size),
    ("remainingProjectAxioms", jstrs (rest.filter (!·.components.contains `_native))),
    ("safeNonProjectAxiomsScanned", jstrs baseNonProject),
    ("remainingThatSeeAReinterpretedOpaque", toJson leaks)]).compress)
  IO.println ("CENSUS-BASE " ++ (Json.mkObj [
    ("nonProjectAxioms", toJson (nonProject.qsort (fun a b => a.compress < b.compress))),
    ("safeNonProjectAxioms", jstrs (safeNonProject.qsort (fun a b => a.toString < b.toString))),
    ("unsafeProjectAxioms", jstrs unsafeProjectAxioms),
    ("projectDeclsNamingSorryAx", toJson sorried.size),
    ("projectDeclsNamingSorryAxList",
      jstrs (sorried.qsort (fun a b => a.toString < b.toString))),
    ("sorriedWhoseStatementReachesR", toJson sorriedReach.size),
    ("sorriedWhoseStatementReachesRList", toJson sorriedReach)]).compress)
  unless leaks.isEmpty do throwError "locality check failed: {leaks}"
  unless unsafeProjectAxioms.isEmpty do
    throwError "an unsafe project axiom breaks the base description: {unsafeProjectAxioms}"

/-! ## The base's own dependence on `sorryAx`, measured (`CENSUS-BASE-SORRY`)

T is meant to exclude `sorryAx`, and an axiom can depend on `sorryAx` through its own
statement. So T is not assumed sorry-free; it is measured here with `collectAxioms` (what
`#print axioms` reports). -/

open PhysProofMeta.OpaquePlaceholderCensus in
set_option maxHeartbeats 0 in
run_cmd liftTermElabM do
  let env ← getEnv
  -- (e) `collectAxioms` for every safe axiom other than `sorryAx`: the 91 project axioms,
  -- the 32 `native_decide` auxiliaries and the safe non-project axioms. An axiom whose
  -- closure contains `sorryAx` is outside T; for each such axiom the constants of its type
  -- whose own closure contains `sorryAx` are listed. Enforced: no project axiom (and no
  -- `native_decide` auxiliary) is outside T this way.
  let projAx := (projectAxioms env ++ projectAxioms env (native := true)).map (·.1)
  let mut safeNonProject : Array Name := #[]
  for (n, ci) in env.constants.toList do
    if let .axiomInfo v := ci then
      if (projModule? env n).isNone && !v.isUnsafe && n != ``sorryAx then
        safeNonProject := safeNonProject.push n
  safeNonProject := safeNonProject.qsort (fun a b => a.toString < b.toString)
  let mut closures : Array Json := #[]
  for n in safeNonProject do
    closures := closures.push (Json.mkObj [("axiom", toString n),
      ("collectAxioms", jstrs (← collectAxioms n))])
  let mut excluded : Array Name := #[]
  let mut excludedVia : Array Json := #[]
  for n in projAx ++ safeNonProject do
    unless (← collectAxioms n).contains ``sorryAx do continue
    excluded := excluded.push n
    let some ci := env.find? n | continue
    let mut via : Array Name := #[]
    for c in ci.type.getUsedConstants do
      if (← collectAxioms c).contains ``sorryAx then via := via.push c
    excludedVia := excludedVia.push (Json.mkObj [("axiom", toString n),
      ("typeConstantsWhoseClosureHasSorryAx", jstrs via)])
  let excludedProject := excluded.filter projAx.contains
  let tNonProject := safeNonProject.filter (!excluded.contains ·)
  -- (f) Project declarations that depend on `sorryAx`. For each project constant,
  -- `collectAxioms`. Those whose closure contains `sorryAx` are split into the ones that
  -- name `sorryAx` directly (in the type or value edges `collectAxioms` follows) and the
  -- rest. For each, the non-project constants it names directly are checked: does any of
  -- them have `sorryAx` in its closure? Separately, does any project constant have an
  -- axiom outside T (other than `sorryAx`) in its closure? Both lists are enforced empty.
  let edges (ci : ConstantInfo) : Array Name :=
    match ci with
    | .defnInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
    | .thmInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
    | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
    | .inductInfo v => v.type.getUsedConstants ++ v.ctors.toArray
    | _ => ci.type.getUsedConstants
  let mut sorryDependent : Array Name := #[]
  let mut directNamers : Array Name := #[]
  let mut usesExcluded : Array Json := #[]
  let mut viaNonProject : Array Json := #[]
  for (n, ci) in env.constants.toList do
    if (projModule? env n).isNone then continue
    let axs ← collectAxioms n
    let ex := excluded.filter axs.contains
    unless ex.isEmpty do
      usesExcluded := usesExcluded.push (Json.mkObj [("decl", toString n), ("axioms", jstrs ex)])
    unless axs.contains ``sorryAx do continue
    sorryDependent := sorryDependent.push n
    let es := edges ci
    if es.contains ``sorryAx then directNamers := directNamers.push n
    let mut bad : Array Name := #[]
    for d in es do
      if d == ``sorryAx || (projModule? env d).isSome then continue
      if (← collectAxioms d).contains ``sorryAx then bad := bad.push d
    unless bad.isEmpty do
      viaNonProject := viaNonProject.push (Json.mkObj [("decl", toString n),
        ("nonProjectConstants", jstrs bad)])
  let builtOn := sorryDependent.filter (!directNamers.contains ·)
  let srt (xs : Array Name) := xs.qsort (fun a b => a.toString < b.toString)
  IO.println ("CENSUS-BASE-SORRY " ++ (Json.mkObj [
    ("safeAxiomsOtherThanSorryAxChecked", toJson (projAx.size + safeNonProject.size)),
    ("safeNonProjectAxiomClosures", toJson closures),
    ("closureContainsSorryAx", toJson excludedVia),
    ("projectAxiomsWithSorryAxInClosure", jstrs excludedProject),
    ("T_projectAxiomsIncludingNative", toJson (projAx.size - excludedProject.size)),
    ("T_nonProjectAxioms", jstrs tNonProject),
    ("projectDeclsWithSorryAxInClosure", toJson sorryDependent.size),
    ("projectDeclsNamingSorryAxInTypeOrValue", toJson directNamers.size),
    ("projectDeclsBuiltOnThem", toJson builtOn.size),
    ("projectDeclsBuiltOnThemList", jstrs (srt builtOn)),
    ("projectDeclsUsingASorryDependentNonProjectConstant", toJson viaNonProject),
    ("projectDeclsDependingOnAnAxiomOutsideTOtherThanSorryAx", toJson usesExcluded)]).compress)
  unless excludedProject.isEmpty do
    throwError "a project axiom depends on sorryAx, so T is not as described: {excludedProject}"
  unless viaNonProject.isEmpty do
    throwError "a project declaration uses a sorry-dependent non-project constant: {viaNonProject.map (·.compress)}"
  unless usesExcluded.isEmpty do
    throwError "a project declaration depends on an axiom outside T other than sorryAx: {usesExcluded.map (·.compress)}"

/-! ## Controls (each must behave as stated, or the file fails) -/

namespace PhysProofMeta.OpaquePlaceholderCensus.Controls

/-- A transparent, content-free twin of `IsGloballyHyperbolicP`: same binders, body `True`. -/
def TransparentTwin (_carrier : Type) (_dim : ℕ) : Prop := True

/-- An opaque whose stored value is `False`, not `default`. -/
opaque FalseValued (n : ℕ) : Prop := False

end PhysProofMeta.OpaquePlaceholderCensus.Controls

open PhysProofMeta.OpaquePlaceholderCensus in
run_cmd liftTermElabM do
  let expect (name : String) (ok : Bool) (observed : String) : TermElabM Unit := do
    IO.println s!"CONTROL {name} | {if ok then "as-expected" else "UNEXPECTED"} | {observed}"
    unless ok do throwError "control {name} did not behave as expected: {observed}"
  -- C1: classifier mutants. Positive: the real shape. Mutants: a non-binder argument,
  -- swapped binder order, a negation, a transparent head, a non-proposition.
  let cls (stx : Term) : TermElabM Shape := do
    let e ← Term.elabTerm stx none
    Term.synthesizeSyntheticMVarsNoPostponing
    classify (← instantiateMVars e)
  let s0 ← cls (← `(∀ (c : Type) (d : ℕ), PhysProof.LCQFT.IsGloballyHyperbolicP c d))
  expect "C1a classify own binders" (s0.tag == "i-opaque-own-binders") s0.tag
  let s1 ← cls (← `(∀ (c : Type) (d : ℕ), PhysProof.LCQFT.IsGloballyHyperbolicP c (d + 1)))
  expect "C1b mutant non-binder argument" (s1.tag == "i'-opaque-other-args") s1.tag
  let s2 ← cls (← `(∀ (d : ℕ) (c : Type), PhysProof.LCQFT.IsGloballyHyperbolicP c d))
  expect "C1c mutant swapped binder order" (s2.tag == "i'-opaque-other-args") s2.tag
  let s3 ← cls (← `(∀ (c : Type) (d : ℕ), ¬ PhysProof.LCQFT.IsGloballyHyperbolicP c d))
  expect "C1d mutant negated" (s3.tag == "iii-other") s3.tag
  let s4 ← cls (← `(∀ (c : Type) (d : ℕ),
    PhysProofMeta.OpaquePlaceholderCensus.Controls.TransparentTwin c d))
  expect "C1e mutant transparent head" (s4.tag == "iii-other") s4.tag
  let s5 ← cls (← `(ℕ → Prop))
  expect "C1f mutant non-proposition" (s5.tag == "ii-data") s5.tag
  -- C2: the census script and the kernel term are able to close a content-free goal when
  -- the head is transparent, so their failure on the opaque goals is due to opacity.
  let closedTerm (stx : Term) : TermElabM Expr := do
    let e ← Term.elabTerm stx none
    Term.synthesizeSyntheticMVarsNoPostponing
    let e ← instantiateMVars e
    if e.hasMVar then throwError "control term still has metavariables: {e}"
    return e
  let twin ← closedTerm (← `(∀ (c : Type) (d : ℕ),
    PhysProofMeta.OpaquePlaceholderCensus.Controls.TransparentTwin c d))
  let script ← trivialScript
  let t1 ← tryClose twin script
  expect "C2a script closes transparent twin" t1.isSome s!"closes={t1.isSome}"
  let k1 ← kernelCheck [] twin (← trivialTerm twin)
  expect "C2b kernel accepts trivial on transparent twin" k1.isNone s!"accepted={k1.isNone}"
  let opq ← closedTerm (← `(∀ (c : Type) (d : ℕ), PhysProof.LCQFT.IsGloballyHyperbolicP c d))
  let t2 ← tryClose opq script
  expect "C2c script fails on the opaque at the same binders" t2.isNone s!"closes={t2.isSome}"
  let k2 ← kernelCheck [] opq (← trivialTerm opq)
  let k2msg := ((k2.getD "").splitOn "\n").head!
  expect "C2d kernel rejects trivial on the opaque, for a type mismatch"
    (k2.isSome && (k2msg.splitOn "type mismatch").length > 1) s!"rejected={k2.isSome}: {k2msg}"
  -- C3: the model step depends on the stored value. An opaque storing `False` gets no
  -- model from the census script.
  let fv ← closedTerm (← `(∀ n : ℕ, PhysProofMeta.OpaquePlaceholderCensus.Controls.FalseValued n))
  let fvM ← substConst `PhysProofMeta.OpaquePlaceholderCensus.Controls.FalseValued
    (← opaqueValueAt `PhysProofMeta.OpaquePlaceholderCensus.Controls.FalseValued) fv
  let t3 ← tryClose fvM script
  expect "C3 no model when the stored value is False" t3.isNone s!"closes={t3.isSome}"
  -- C4: the observer scan reaches through structure fields only via the constructor edge.
  let env ← getEnv
  let some (.axiomInfo cc) := env.find? `PhysProof.LCQFT.CausallyConvexM.placeholder
    | throwError "CausallyConvexM.placeholder not found"
  let withCtors := (depClosure env cc.type.getUsedConstants).contains
    `PhysProof.LCQFT.IsGloballyHyperbolicP
  let noCtors := (depClosure env cc.type.getUsedConstants (followCtors := false)).contains
    `PhysProof.LCQFT.IsGloballyHyperbolicP
  expect "C4 constructor edge is load-bearing" (withCtors && !noCtors)
    s!"with ctor edges: {withCtors}; without: {noCtors}"
  -- C5: the cross-checks fail closed. (a) a missing JSON and (b) a JSON listing no axiom
  -- both throw in `readStratNames` (the old code read both as an empty list and went on);
  -- (c) a ledger mutant (one real name dropped, one bogus name added) makes
  -- `enforceCrossChecks` throw; (d) the unmutated inputs pass.
  let throws (act : TermElabM Unit) : TermElabM (Bool × String) := do
    try act; pure (false, "no error")
    catch e => pure (true, (← e.toMessageData.toString).replace "\n" " ")
  let (t5a, m5a) ← throws (do
    let _ ← readStratNames "META/s1062-opaque-placeholder-census/controls/no-such-file.json")
  expect "C5a missing stratification JSON throws" t5a m5a
  let (t5b, m5b) ← throws (do
    let _ ← readStratNames
      "META/s1062-opaque-placeholder-census/controls/empty-stratification.json")
  expect "C5b stratification JSON listing no axiom throws" t5b m5b
  let envShort := (projectAxioms env).map (fun (n, _) => shortName n)
  let realStrat ← readStratNames ".axiom-stratification.json"
  let realLedger := PhysProof.Axioms.allLiveAxiomItems.toArray
  let mutLedger := (realLedger.extract 1 realLedger.size).push "BogusOpaqueCensus.placeholder"
  -- `iShort := envShort` here: C5 tests the name comparison, not the classification
  let (t5c, m5c) ← throws (enforceCrossChecks
    (crossCheckMismatches envShort envShort realStrat mutLedger))
  expect "C5c ledger mutant makes the cross-check throw" t5c m5c
  let (t5d, m5d) ← throws (enforceCrossChecks
    (crossCheckMismatches envShort envShort realStrat realLedger))
  expect "C5d unmutated inputs pass the name cross-check" (!t5d) m5d

-- Literal kernel audits of a few generated theorems (all of them are audited in the pass).
#print axioms PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.LCQFT.IsGloballyHyperbolicP.placeholder
#print axioms PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.WickTwoPointCompatible.placeholder
#print axioms PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.ConstructorTheory.ConstructorRetainsAbility.placeholder
#print axioms PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.LieGroupRepIsSmooth.placeholder
#print axioms PhysProofMeta.OpaquePlaceholderCensus.joint.gribov_admissible_false
#print axioms PhysProofMeta.OpaquePlaceholderCensus.joint.adapter_false.PhysProof.Metatheory.Lean4LeanAdapter.closedN'_through_adapter
assert_pure_kernel PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.LCQFT.IsGloballyHyperbolicP.placeholder
assert_pure_kernel PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.WickTwoPointCompatible.placeholder
assert_pure_kernel PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.ConstructorTheory.ConstructorRetainsAbility.placeholder
assert_pure_kernel PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.LieGroupRepIsSmooth.placeholder
assert_pure_kernel PhysProofMeta.OpaquePlaceholderCensus.joint.adapter_false.PhysProof.Metatheory.Lean4LeanAdapter.closedN'_through_adapter
assert_pure_kernel PhysProofMeta.OpaquePlaceholderCensus.joint.adapter_false.PhysProof.Metatheory.Lean4LeanAdapter.weakN_through_adapter

#check @PhysProofMeta.OpaquePlaceholderCensus.model.PhysProof.LCQFT.IsGloballyHyperbolicP.placeholder
#check @PhysProofMeta.OpaquePlaceholderCensus.joint.gribov_admissible_false
