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

For every class-(i) and (i') axiom `A : ∀ xs, C args` the file checks, and the file fails to
compile if any check fails:

1. **Not closed trivially.** The tactic script `intros; exact trivial` does not close the
   goal `A`'s type, and the kernel rejects the term `fun xs => True.intro` at that type
   with a type mismatch (`Environment.addDeclCore`, run without changing the
   environment). This is evidence, not a proof, that `A` is unprovable without itself.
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
the in-tree ledger `PhysProof.Axioms.allLiveAxiomItems`.

## What is proved and what is not

Kernel-checked here: items 1-3 for each class-(i)/(i') axiom; two joint models (the
private `gribov_no_global_gauge_axiom` with `GribovAdmissibleTopology := False`, and the
four `*_through_adapter` axioms with `AgreesWithLean4Lean := False`); a locality check
(no project axiom outside the 68 re-proved ones, and no `native_decide` auxiliary, has a
reinterpreted opaque in its dependency closure); and the controls C1-C4.

NOT kernel-checked, argued at the meta level in `README.md`, and resting on the standard
reading of Lean's kernel (an opaque constant is a typed atom: no typing rule uses its
value, so a model may read it as any element of its type):

* relative consistency: if the 23 remaining project axioms together with the 32
  `native_decide` auxiliaries have such a model, then so do all 91 project axioms (read
  every class-(i) opaque as `True`, `GribovAdmissibleTopology` and `AgreesWithLean4Lean`
  as `False`; the re-proofs above do not inspect anything else);
* conservativity: a statement whose dependency closure contains none of the 65
  reinterpreted opaques holds in every such model of the 23 + 32 whenever it is provable
  from the full environment;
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
  -- cross-check 1: .axiom-stratification.json in the working tree
  let stratNames : Array String ← do
    try
      let raw ← IO.FS.readFile ".axiom-stratification.json"
      match Json.parse raw with
      | .ok j =>
        match (j.getObjValD "axioms").getArr? with
        | .ok arr => pure (arr.filterMap fun a => (a.getObjValAs? String "name").toOption)
        | .error _ => pure #[]
      | .error _ => pure #[]
    catch _ => pure #[]
  let envShort := shapes.map (fun (n, _, _) => shortName n)
  let stratPlaceholders := stratNames.filter (·.endsWith ".placeholder")
  let iShort := classI.map (fun (n, _, _) => shortName n)
  let iPlaceholders := iShort.filter (·.endsWith ".placeholder")
  let envPlaceholders := envShort.filter (·.endsWith ".placeholder")
  let placeholdersOutsideI := envPlaceholders.filter (fun s => !iShort.contains s)
  let stratMissingInEnv := stratNames.filter (fun s => !envShort.contains s)
  let envMissingInStrat := envShort.filter (fun s => !stratNames.contains s)
  let stratPhNotI := stratPlaceholders.filter (fun s => !iShort.contains s)
  let iNotPlaceholder := iShort.filter (fun s => !s.endsWith ".placeholder")
  -- cross-check 2: the in-tree ledger (a List String, compared, not used as the source)
  let ledger := PhysProof.Axioms.allLiveAxiomItems.toArray
  let ledgerMissingInEnv := ledger.filter (fun s => !envShort.contains s)
  let envMissingInLedger := envShort.filter (fun s => !ledger.contains s)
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
    ("check_failures", toJson failures)]).compress)
  unless failures.isEmpty do
    throwError "opaque census: checks failed for {failures}"
  logInfo m!"opaque census: {axs.size} project axioms, {classI.size} class (i), \
    {classIp.size} class (i'), {count "ii-data"} data, {count "iii-other"} other; \
    every class-(i)/(i') check passed"

/-! ## Joint models for the observed opaques

The census reports two opaques that a non-class-(i) axiom observes. For each, the
observing axioms are restated with the opaques replaced as below, and the result is
proved and kernel-checked with no axioms. -/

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
  -- the hypothesis `hτ : False`; it never inspects the connection type, so it goes through
  -- whatever `LieAlgValued1FormIsSmooth` is read as (the README states this parametricity
  -- argument; it is not itself a kernel statement).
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
  let mut rest : Array Name := #[]
  let mut leaks : Array String := #[]
  for (m, w) in projectAxioms env ++ projectAxioms env (native := true) do
    if Q.contains m then continue
    rest := rest.push m
    let cl := depClosure env w.type.getUsedConstants
    let hit := R.filter cl.contains
    unless hit.isEmpty do leaks := leaks.push s!"{m} sees {hit}"
  IO.println ("CENSUS-LOCALITY " ++ (Json.mkObj [
    ("reinterpretedOpaques", toJson R.size), ("reprovedAxioms", toJson Q.size),
    ("remainingAxiomsIncludingNative", toJson rest.size),
    ("remainingProjectAxioms", jstrs (rest.filter (!·.components.contains `_native))),
    ("remainingThatSeeAReinterpretedOpaque", toJson leaks)]).compress)
  unless leaks.isEmpty do throwError "locality check failed: {leaks}"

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
