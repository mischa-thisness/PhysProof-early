import Lean
/-!
# ExprHonesty — Expr-level conditional-form and exfalso-vacuity scan (probe, measurement only)

For every Prop-typed theorem/def `c : ∀ xs, C := v` (xs opened NON-reducingly, so `¬ P`,
`a ≠ b` and user `def`s stay closed):

**CF (conditional form / repackaging).**  `v.beta xs` is walked along its ROOT.  It is
*trivial* when it is built only from
  * stated Prop hypotheses `xs` (leaves; after `Expr.eta`, so `fun x => h x` is `h`),
  * constructor applications (`Exists.intro`, `And.intro`, anonymous constructors,
    `Subtype.mk`, class/structure `mk`, …) whose PROOF arguments are trivial
    (data/type arguments are not inspected),
  * transparent wrappers: mdata, `letE`/`have`, `id`, `letFun`, `Eq.mpr/Eq.mp/cast` by `rfl`,
  * auxiliary declarations of the same declaration (`where`, `_proof_N`), unfolded,
  * closed reflexivity constructors (`rfl`, `Eq.refl`, `Iff.rfl`, `True.intro`, `trivial`),
and additionally (weaker tiers, reported separately)
  * projections of stated hypotheses (`h.1`, `h.left`, `h.gap_pos`, `inst.out`)  → PROJ,
  * single-constructor destructuring of a stated hypothesis (`obtain ⟨x, hx, _⟩ := h`) → DESTRUCT,
  * a stated hypothesis applied to variables the proof itself introduced (`fun x => ⟨_, h x⟩`) → POINTWISE.
Any other constant at the head (a library or project lemma, a recursor doing case analysis,
`decide`, `omega` certificates, `simp` lemmas, `Eq.trans`, `Eq.symm`, …) means real work → not CF.
Flag only when at least one stated Prop hypothesis is a leaf.
Tier IDENTITY: the whole body is one stated hypothesis.

**EXF (exfalso vacuity).**  Search the WHOLE proof term for a *stated-only False witness*: a
subterm whose free variables are all stated binders (plus fields obtained by single-constructor
destructuring of stated-only terms, plus `have`s with stated-only values) and which is
  * the major premise(s) of an empty-type eliminator (`False.elim`, `absurd`, `Not.elim`,
    `False.rec/casesOn`, `Empty.*`, `PEmpty.*`, `Fin.elim0`, `isEmptyElim`, `IsEmpty.elim`,
    `*.noConfusion`, `casesOn`/`rec` of a 0-constructor inductive, a 0-alternative matcher), or
  * an application of a hypothesis or of a constant whose codomain is `False` (`hn hp`,
    `Nat.lt_irrefl 0 h`, `omega`'s `_proof_N n h`) whose type is `False`, or
  * an exhaustive case split (multi-alt matcher, multi-ctor `casesOn`, `dite`, `Or.elim`)
    on a stated-only discriminant in which EVERY arm contains such a witness.
`fun x => …` intros made by the proof itself (e.g. the `h` of a `¬ P` conclusion, the
negated goal of `byContradiction`) are NOT stated, so honest refutations are not flagged.
Such a witness proves `∀ xs, False`: the stated hypotheses are jointly unsatisfiable.
Conclusion `False` (after whnfR) is skipped: that theorem states the inconsistency.
Source: HYP-FALSE (major premise is a stated hypothesis of type False / an empty type),
HYP-CONTRA (two stated hypotheses applied to each other: `absurd hp hn`, `hn hp`),
DERIVED (a lemma, `decide`, `noConfusion`, `simp`, `omega` … derives the contradiction).
Spine: ROOT if the witness is on the root path (through lambdas, lets, constructor proof
arguments, case-split arms, wrappers); DEEP otherwise.
-/

open Lean Meta Elab Command

namespace ExprHonesty

/-! ## shared helpers -/

def numSuffix (s pre : String) : Bool :=
  s.startsWith pre && (s.drop pre.length).length > 0 && (s.drop pre.length).all Char.isDigit

def internalName (n : Name) : Bool :=
  let n := (privateToUserName? n).getD n
  n.components.any fun c =>
    let s := c.toString
    numSuffix s "match_" || numSuffix s "proof_" || numSuffix s "_proof_" || numSuffix s "eq_" ||
      s == "eq_def" || s.startsWith "_" || s == "inj" || s == "injEq" || s == "noConfusionType" ||
      s == "sizeOf_spec" || s == "ext_iff" || s == "brecOn" || s == "below" || s == "binductionOn"

def statedOnly (allowed : FVarIdSet) (e : Expr) : Bool :=
  !e.hasAnyFVar fun f => !allowed.contains f

/-- strip mdata / head beta / lets (instantiated) / `id` / `letFun` / `Eq.mpr rfl`-style casts -/
partial def peel (e : Expr) : MetaM Expr := do
  let e := e.consumeMData.headBeta
  match e with
  | .letE _ _ v b _ => peel (b.instantiate1 v)
  | .app .. =>
    let args := e.getAppArgs
    match e.getAppFn with
    | .const n _ =>
      if n == ``id && args.size ≥ 2 then
        peel (mkAppN args[1]! (args.extract 2 args.size))
      else if n == ``letFun && args.size ≥ 4 then
        peel (mkAppN (args[3]!.beta #[args[2]!]) (args.extract 4 args.size))
      else if (n == ``Eq.mpr || n == ``Eq.mp || n == ``cast) && args.size ≥ 4 then
        let h ← peel args[2]!
        if h.isAppOf ``Eq.refl || h.isAppOf ``rfl then
          peel (mkAppN args[3]! (args.extract 4 args.size))
        else return e
      else return e
    | _ => return e
  | _ => return e

/-! ## CF -/

structure CFAcc where
  outerUsed : Bool := false
  derivedData : Array FVarId := #[]
  proj : Bool := false
  destruct : Bool := false
  pointwise : Bool := false
  closed : Nat := 0
  ctors : Array Name := #[]
  leaves : Array Name := #[]
  deriving Inhabited

abbrev CFM := StateT CFAcc MetaM

def trivialClosers : List Name :=
  [``rfl, ``Eq.refl, ``HEq.refl, ``HEq.rfl, ``Iff.rfl, ``Iff.refl, ``True.intro, ``trivial]

/-- Leaf that is a stated hypothesis or a projection chain of one. -/
partial def cfProjLeaf (outer inner : Array FVarId) (e : Expr) (mark : Bool := true) : CFM Bool := do
  let e ← peel e
  match e with
  | .fvar fv =>
    if outer.contains fv then
      let un ← fv.getUserName
      if mark then modify fun s => { s with outerUsed := true, leaves := s.leaves.push un }
      return true
    return inner.contains fv
  | .proj _ _ s => modify ({· with proj := true}); cfProjLeaf outer inner s mark
  | _ =>
    match e.getAppFn with
    | .const n _ =>
      if let some info ← getProjectionFnInfo? n then
        if e.getAppNumArgs == info.numParams + 1 then
          modify ({· with proj := true}); return ← cfProjLeaf outer inner e.appArg!
      return false
    | _ => return false

initialize laterData : IO.Ref (Std.HashMap FVarId (Array FVarId)) ← IO.mkRef {}

partial def cfTrivial (declName : Name) (outer inner : Array FVarId) (e : Expr) (fuel : Nat) :
    CFM Bool := do
  if fuel == 0 then return false
  let e ← peel e
  let e := e.eta
  match e with
  | .fvar fv =>
    if outer.contains fv then
      let un ← fv.getUserName
      modify fun s => { s with outerUsed := true, leaves := s.leaves.push un }
    return true
  | .lam .. =>
    lambdaTelescope e fun ys b => cfTrivial declName outer (inner ++ ys.map (·.fvarId!)) b (fuel - 1)
  | .proj .. => cfProjLeaf outer inner e
  | .app .. | .const .. =>
    let fn := e.getAppFn
    let args := e.getAppArgs
    match fn with
    | .fvar fv =>
      -- hypothesis applied only to variables the proof introduced, or to DATA binders stated
      -- after it (i.e. the conclusion's own ∀-variables): pointwise repackaging
      let later ← laterData.get
      let okArg := fun (a : Expr) => a.isFVar && (inner.contains a.fvarId! ||
        (later.get? fv |>.getD #[]).contains a.fvarId!)
      if outer.contains fv && args.all okArg then
        modify fun s => { s with outerUsed := true, pointwise := true,
                                 leaves := s.leaves.push (Name.mkSimple "pointwise") }
        return true
      return false
    | .const n lvls =>
      let env ← getEnv
      if let some info ← getProjectionFnInfo? n then
        if args.size == info.numParams + 1 then
          modify ({· with proj := true}); return ← cfProjLeaf outer inner args.back!
        return false
      if trivialClosers.contains n then
        modify fun s => { s with closed := s.closed + 1 }; return true
      if let some (.ctorInfo _) := env.find? n then
        modify fun s => { s with ctors := s.ctors.push n }
        for a in args do
          if (← isProof a) then
            unless (← cfTrivial declName outer inner a (fuel - 1)) do return false
          else
            let a' := (← peel a).eta
            if a'.isFVar && (← get).derivedData.contains a'.fvarId! then
              modify fun s => { s with outerUsed := true, leaves := s.leaves.push `derivedData }
        return true
      -- auxiliary declaration of this declaration (`where`, `_proof_N`): unfold
      if declName.isPrefixOf n && n != declName then
        if let some ci := env.find? n then
          if let some v := ci.value? (allowOpaque := true) then
            return ← cfTrivial declName outer inner
              ((v.instantiateLevelParams ci.levelParams lvls).beta args) (fuel - 1)
        return false
      -- single-alternative matcher on stated hypotheses: destructure
      if let some info ← getMatcherInfo? n then
        if info.numAlts != 1 || args.size < info.arity then return false
        let discrs := args.extract info.getFirstDiscrPos (info.getFirstDiscrPos + info.numDiscrs)
        for d in discrs do
          if !(← isProof d) then
            unless (← peel d).isFVar do return false
          else unless (← cfProjLeaf outer inner d (mark := false)) do return false
        let alt := args[info.getFirstAltPos]!
        let extra := args.extract info.arity args.size
        modify ({· with destruct := true})
        return ← lambdaBoundedTelescope alt (info.altNumParams[0]?.getD 0) fun ys b => do
          let mut o := outer
          for y in ys do
            if (← isProof y) then o := o.push y.fvarId!
            else modify fun s => { s with derivedData := s.derivedData.push y.fvarId! }
          cfTrivial declName o inner (mkAppN b extra).headBeta (fuel - 1)
      -- casesOn of a single-constructor inductive on a stated hypothesis: destructure
      if isCasesOnRecursor env n then
        let some (.inductInfo iv) := env.find? n.getPrefix | return false
        if iv.numCtors != 1 then return false
        let majorIdx := iv.numParams + 1 + iv.numIndices
        if args.size ≤ majorIdx + 1 then return false
        unless (← cfProjLeaf outer inner args[majorIdx]! (mark := false)) do return false
        let some (.ctorInfo cv) := env.find? iv.ctors[0]! | return false
        let minor := args[majorIdx + 1]!
        let extra := args.extract (majorIdx + 2) args.size
        modify ({· with destruct := true})
        return ← lambdaBoundedTelescope minor cv.numFields fun ys b => do
          let mut o := outer
          for y in ys do
            if (← isProof y) then o := o.push y.fvarId!
            else modify fun s => { s with derivedData := s.derivedData.push y.fvarId! }
          cfTrivial declName o inner (mkAppN b extra).headBeta (fuel - 1)
      return false
    | _ => return false
  | _ => return false

structure CFHit where
  tier : String
  detail : String

def cfCheck (ci : ConstantInfo) : MetaM (Option CFHit) := do
  let some v := ci.value? (allowOpaque := true) | return none
  unless (← isProp ci.type) do return none
  forallTelescope ci.type fun xs concl => do
    let mut outer := #[]
    for x in xs do
      if (← isProof x) then outer := outer.push x.fvarId!
    if outer.isEmpty then return none
    let body := v.beta xs
    -- data binders stated after each hypothesis (conclusion ∀-variables)
    let mut later : Std.HashMap FVarId (Array FVarId) := {}
    for i in [0:xs.size] do
      if outer.contains xs[i]!.fvarId! then
        let mut ds := #[]
        for j in [i+1:xs.size] do
          unless (← isProof xs[j]!) do ds := ds.push xs[j]!.fvarId!
        later := later.insert xs[i]!.fvarId! ds
    laterData.set later
    -- eta-suffix identity: body = h x_{k+1} … x_n with the x's the binders after h, in order
    let pb := (← peel body).eta
    let mut etaId := false
    if let .fvar hf := pb.getAppFn then
      if outer.contains hf && pb.getAppNumArgs > 0 then
        let n := pb.getAppNumArgs
        if n ≤ xs.size then
          let suffix := xs.extract (xs.size - n) xs.size
          let pos := xs.findIdx? (· == .fvar hf)
          if pb.getAppArgs == suffix && (pos.getD xs.size) < xs.size - n then etaId := true
    if etaId then
      let un ← (pb.getAppFn.fvarId!).getUserName
      let headC := (← whnfR concl).getAppFn
      let hc : Name := if headC.isConst then headC.constName! else `other
      let d := s!"leaves=[{un}] eta-suffix={pb.getAppNumArgs} concl-match=eta concl-head={hc}"
      let hit : CFHit := { tier := "IDENTITY", detail := d }
      return some hit
    let (ok, acc) ← (cfTrivial ci.name outer #[] body 400).run {}
    unless ok && acc.outerUsed do return none
    let identity := pb.isFVar && outer.contains pb.fvarId!
    let tier :=
      if identity then "IDENTITY"
      else if acc.destruct then "DESTRUCT"
      else if acc.proj then "PROJ"
      else if acc.pointwise then "POINTWISE"
      else "REPACK"
    let mut detail := s!"leaves={acc.leaves.toList} ctors={(acc.ctors.toList.eraseDups)} closed={acc.closed}"
    if identity then
      let ht ← inferType pb
      let m ← if (← instantiateMVars ht) == concl then pure "syntactic"
        else if (← withReducible (isDefEq ht concl)) then pure "reducible-defeq"
        else pure "default-defeq"
      detail := detail ++ s!" concl-match={m}"
    let headC := (← whnfR concl).getAppFn
    detail := detail ++ s!" concl-head={if headC.isConst then headC.constName! else `other}"
    return some { tier, detail }

/-! ## STMT: is the conclusion closable from the stated hypotheses by assumption + constructors?

Independent of the proof term (catches detours: `byContradiction`, helper lemmas, `Exists.elim`).
`assumption` uses reducible transparency; constructors are tried only for inductive Props with
no indices (And, Exists, Or, Iff is NOT one, custom Prop structures, Nonempty, True); data
witnesses must be fixed by unification with a hypothesis. At least one hypothesis must be used. -/

partial def closeByRepack (g : MVarId) (hyps : Array Expr) (depth : Nat) (used : IO.Ref (Array Expr))
    (tr : TransparencyMode) : MetaM Bool := do
  if depth == 0 then return false
  let t ← whnfR (← instantiateMVars (← g.getType))
  for h in hyps do
    let s ← saveState
    let ok ← (try withTransparency tr (isDefEq (← inferType h) t) catch _ => pure false)
    if ok then
      g.assign h; used.modify (·.push h); return true
    s.restore
  let .const I _ := t.getAppFn | return false
  let some (.inductInfo iv) := (← getEnv).find? I | return false
  if iv.numIndices > 0 || iv.isRec then return false
  unless (← isProp t) do return false
  for c in iv.ctors do
    let s ← saveState
    let u ← used.get
    let ok ← (try
      let gs ← g.apply (← mkConstWithFreshMVarLevels c)
      let mut ok := true
      for g' in gs do
        if (← g'.isAssigned) then continue
        if (← isProp (← g'.getType)) then
          unless (← closeByRepack g' hyps (depth - 1) used tr) do ok := false; break
      if ok then
        for g' in gs do
          unless (← g'.isAssigned) do ok := false
      pure ok
      catch _ => pure false)
    if ok then return true
    s.restore; used.set u
  return false

/-- Split stated hypotheses of single-constructor, index-free inductive Prop types (And, Exists,
custom Prop structures) into their components: projections, and `Exists.choose_spec` for `∃`.
Only for the DESTRUCT tier (the components are not proofs the theorem could have stated). -/
partial def expandHyp (h : Expr) (depth : Nat) : MetaM (Array Expr) := do
  if depth == 0 then return #[h]
  let t ← whnfR (← inferType h)
  if t.isAppOfArity ``Exists 2 then
    let spec ← (try mkAppM ``Exists.choose_spec #[h] catch _ => pure h)
    if spec == h then return #[h]
    return #[h] ++ (← expandHyp spec (depth - 1))
  let .const I _ := t.getAppFn | return #[h]
  let some (.inductInfo iv) := (← getEnv).find? I | return #[h]
  if iv.numCtors != 1 || iv.numIndices > 0 || iv.isRec then return #[h]
  unless isStructure (← getEnv) I do return #[h]
  let fields := getStructureFields (← getEnv) I
  let mut out := #[h]
  for i in [0:fields.size] do
    let pr := mkProj I i h
    let ok ← (try isProof pr catch _ => pure false)
    if ok then out := out ++ (← expandHyp pr (depth - 1))
  return out

def stmtCheck (ci : ConstantInfo) : MetaM (Option String) := do
  unless (← isProp ci.type) do return none
  let v := ci.value? (allowOpaque := true)
  forallTelescope ci.type fun xs concl => do
    let mut hyps := #[]
    for x in xs do
      if (← isProof x) then hyps := hyps.push x
    if hyps.isEmpty then return none
    let body := v.map (·.beta xs)
    let usedBy (hs : Array Expr) : Bool :=
      match body with
      | some b => hs.any fun h => h.isFVar && b.containsFVar h.fvarId!
      | none => true
    -- tier 1: reducible assumption + constructors
    let attempt (hs : Array Expr) (tr : TransparencyMode) : MetaM (Option (Bool × Array Expr)) := do
      let g ← mkFreshExprMVar concl
      let used ← IO.mkRef #[]
      let ok ← closeByRepack g.mvarId! hs 6 used tr
      let u ← used.get
      if ok && u.size > 0 then
        return some ((← instantiateMVars g).isFVar, u)
      return none
    if let some (ident, u) ← attempt hyps .reducible then
      let base := if ident then "STMT-IDENTITY" else "STMT-REPACK"
      return some (if usedBy (u.filter (·.isFVar)) then base else base ++ "-UNUSED")
    if hyps.size ≤ 12 then
     if let some (_, u) ← attempt hyps .default then
      return some (if usedBy (u.filter (·.isFVar)) then "STMT-DEFEQ" else "STMT-DEFEQ-UNUSED")
    let mut ex := #[]
    for h in hyps do ex := ex ++ (← expandHyp h 4)
    if ex.size > hyps.size then
      if let some _ ← attempt ex .reducible then
        return some (if usedBy hyps then "STMT-DESTRUCT" else "STMT-DESTRUCT-UNUSED")
    return none

/-! ## EXF -/

def emptyElimNames : List Name :=
  [``False.elim, ``False.rec, ``False.casesOn, ``absurd, ``Not.elim, ``Empty.elim, ``Empty.rec,
   ``Empty.casesOn, ``PEmpty.elim, ``PEmpty.rec, ``PEmpty.casesOn, `Fin.elim0, `Fin.elim0',
   `isEmptyElim, `IsEmpty.elim, `IsEmpty.elim', `IsEmpty.false, `Empty.elim', `PEmpty.elim',
   `False.elim']

def isEmptyElimName (env : Environment) (n : Name) : Bool :=
  emptyElimNames.contains n ||
  ((isCasesOnRecursor env n || isRecCore env n) &&
    (match env.find? n.getPrefix with
     | some (.inductInfo iv) => iv.numCtors == 0
     | _ => false))

/-- arguments that are not types / motives / type-valued functions -/
def termArgs (args : Array Expr) : MetaM (Array Expr) := do
  let mut out := #[]
  for a in args do
    let t ← inferType a
    let isMotive ← forallTelescopeReducing t fun _ b => return b.isSort
    unless isMotive do out := out.push a
  return out

structure ExfHit where
  how : String
  src : String
  spine : Bool
  uses : String := ""
  deriving Inhabited

def fvNames (es : Array Expr) : MetaM String := do
  let mut st : CollectFVars.State := {}
  for e in es do st := collectFVars st e
  let mut out := #[]
  for f in st.fvarIds do
    out := out.push (toString (← f.getUserName))
  return ",".intercalate out.toList

/-- leaf = stated fvar or projection chain of one -/
partial def isLeaf (allowed : FVarIdSet) (e : Expr) : MetaM Bool := do
  let e := (← peel e).eta
  match e with
  | .fvar fv => return allowed.contains fv
  | .proj _ _ s => isLeaf allowed s
  | _ =>
    match e.getAppFn with
    | .const n _ =>
      if let some info ← getProjectionFnInfo? n then
        if e.getAppNumArgs == info.numParams + 1 then return ← isLeaf allowed e.appArg!
      return false
    | _ => return false

def classifyMajor (allowed : FVarIdSet) (ta : Array Expr) : MetaM String := do
  if ta.size == 1 then
    let m := (← peel ta[0]!).eta
    if (← isLeaf allowed m) then return "HYP-FALSE"
    if let .fvar fv := m.getAppFn then
      if allowed.contains fv then
        let mut allLeaf := true
        for a in m.getAppArgs do
          unless (← isLeaf allowed a) do allLeaf := false
        if allLeaf then return "HYP-CONTRA"
    return "DERIVED"
  else
    let mut allLeaf := true
    let mut negLeaf := false
    for a in ta do
      if (← isLeaf allowed a) then
        let ty ← whnfR (← inferType a)
        if ty.isConstOf ``False || ty.isAppOfArity ``Not 1 ||
           (ty.isForall && ty.bindingBody!.isConstOf ``False) then negLeaf := true
      else allLeaf := false
    return if allLeaf then "HYP-CONTRA" else if negLeaf then "HYP-NEG+DERIVED" else "DERIVED"

structure ExfCtx where
  declName : Name
  fuel : IO.Ref Nat
  falseCod : IO.Ref (Std.HashMap Name Nat)
  seen : IO.Ref (Std.HashSet (Expr × Nat × Bool))

/-- candidate heads for a False-typed application: codomain `False`, or a polymorphic codomain
(a bound type variable) when the application is OVER-applied (e.g. `of_decide_eq_true h' h`). -/
def constCodFalse (cx : ExfCtx) (n : Name) (nargs : Nat) : MetaM Bool := do
  let code ← match (← cx.falseCod.get)[n]? with
    | some c => pure c
    | none => do
      let env ← getEnv
      let c ← match env.find? n with
        | some ci => (try forallTelescope ci.type fun xs b => do
                        if b.isConstOf ``False then return 0
                        if b.getAppFn.isFVar && xs.contains b.getAppFn then return xs.size + 1
                        let b' ← whnfR b
                        if b'.isConstOf ``False then return 0
                        return 1000000
                      catch _ => pure 1000000)
        | none => pure 1000000
      cx.falseCod.modify (·.insert n c)
      pure c
  return code == 0 || (code < 1000000 && nargs > code - 1)

mutual
partial def exfVisit (cx : ExfCtx) (allowed : FVarIdSet) (e : Expr) (spine : Bool) :
    MetaM (Option ExfHit) := do
  -- closed subterms cannot witness the inconsistency of the stated binders
  if !e.hasFVar then return none
  let key := (e, allowed.size, spine)
  if (← cx.seen.get).contains key then return none
  let f ← cx.fuel.get
  if f == 0 then return none
  cx.fuel.set (f - 1)
  let r ← exfVisitCore cx allowed e spine
  if r.isNone then cx.seen.modify (·.insert key)
  return r

partial def exfVisitCore (cx : ExfCtx) (allowed : FVarIdSet) (e : Expr) (spine : Bool) :
    MetaM (Option ExfHit) := do
  let e := e.consumeMData.headBeta
  match e with
  | .lam .. =>
    lambdaTelescope e fun _ b => exfVisit cx allowed b spine
  | .letE n t v b _ =>
    if let some h ← exfVisit cx allowed v false then return some h
    withLetDecl n t v fun x => do
      let allowed' := if statedOnly allowed v then allowed.insert x.fvarId! else allowed
      exfVisit cx allowed' (b.instantiate1 x) spine
  | .mdata _ b => exfVisit cx allowed b spine
  | .proj _ _ s => exfVisit cx allowed s false
  | .app .. => exfApp cx allowed e spine
  | _ => return none

partial def exfArms (cx : ExfCtx) (allowed : FVarIdSet) (alts : Array Expr) (nFields : Array Nat)
    (spine : Bool) (extra : Array Expr := #[]) : MetaM (Option ExfHit) := do
  -- all-arms check with arm binders allowed
  let mut first : Option ExfHit := none
  let mut all := true
  for i in [0:alts.size] do
    let alt := alts[i]!
    let r ← lambdaBoundedTelescope alt (nFields[i]?.getD 0) fun ys b => do
      let a' := ys.foldl (fun s y => s.insert y.fvarId!) allowed
      exfVisit cx a' (mkAppN b extra).headBeta spine
    match r with
    | none => all := false; break
    | some h => if first.isNone then first := some h
  if all && alts.size > 0 then
    if let some h := first then
      return some { h with how := s!"all-{alts.size}-arms:{h.how}" }
  -- otherwise look inside arms with binders NOT allowed
  for alt in alts do
    if let some h ← exfVisit cx allowed alt spine then return some h
  return none

partial def exfApp (cx : ExfCtx) (allowed : FVarIdSet) (e : Expr) (spine : Bool) :
    MetaM (Option ExfHit) := do
  let env ← getEnv
  let fn := e.getAppFn
  let args := e.getAppArgs
  -- (A) application whose type is False, stated-only: `hn hp`, `Nat.lt_irrefl 0 h`, `_proof_N n h`
  let headCandidate ← match fn with
    | .fvar fv =>
      if statedOnly allowed e then
        (try do
          let t ← fv.getType
          forallTelescopeReducing t fun ys b => return b.isConstOf ``False && args.size ≥ ys.size
         catch _ => pure false)
      else pure false
    | .const n _ => constCodFalse cx n args.size
    | _ => pure false
  if headCandidate && statedOnly allowed e then
    let ty ← whnfR (← inferType e)
    if ty.isConstOf ``False then
      let src ← match fn with
        | .fvar fv =>
          if allowed.contains fv then do
            let mut allLeaf := true
            for a in args do
              unless (← isLeaf allowed a) do allLeaf := false
            pure (if allLeaf then "HYP-CONTRA" else "DERIVED")
          else pure "DERIVED"
        | _ => pure "DERIVED"
      let how := match fn with
        | .const n _ => s!"False-typed app of {n}"
        | _ => "False-typed app of hypothesis"
      return some { how, src, spine, uses := (← fvNames #[e]) }
  match fn with
  | .const n lvls =>
    -- (B0) `T.noConfusion h` with `h : C₁ … = C₂ …`, distinct constructors (per-constructor
    -- `T.C.noConfusion` is injectivity, never vacuity)
    if let .str pre "noConfusion" := n then
      if let some (.inductInfo _) := env.find? pre then
        let mut eqArg : Option Expr := none
        for a in args do
          let t ← (try whnfR (← inferType a) catch _ => pure (mkConst ``True))
          if t.isAppOfArity ``Eq 3 || t.isAppOfArity ``HEq 4 then eqArg := some a
        if let some h := eqArg then
          if statedOnly allowed h then
            let t ← whnfR (← inferType h)
            let (l, r) := if t.isAppOfArity ``Eq 3 then (t.appFn!.appArg!, t.appArg!)
                          else (t.appFn!.appFn!.appArg!, t.appArg!)
            let cl ← (try isConstructorApp? l catch _ => pure none)
            let cr ← (try isConstructorApp? r catch _ => pure none)
            if let (some c1, some c2) := (cl, cr) then
              if c1.name != c2.name then
                return some { how := s!"{n} ({c1.name} ≠ {c2.name})",
                              src := (← classifyMajor allowed #[h]), spine, uses := (← fvNames #[h]) }
    -- (B) empty-type eliminators
    if isEmptyElimName env n then
      let ta ← termArgs args
      if !ta.isEmpty && ta.all (statedOnly allowed) then
        return some { how := n.toString, src := (← classifyMajor allowed ta), spine, uses := (← fvNames ta) }
    -- matchers
    if let some info ← getMatcherInfo? n then
      if args.size ≥ info.arity then
        let discrs := args.extract info.getFirstDiscrPos (info.getFirstDiscrPos + info.numDiscrs)
        let alts := args.extract info.getFirstAltPos (info.getFirstAltPos + info.numAlts)
        let extraM := args.extract info.arity args.size
        let discrOk := discrs.all (statedOnly allowed) && extraM.all (statedOnly allowed)
        if info.numAlts == 0 then
          let ta ← termArgs discrs
          if discrOk && !ta.isEmpty then
            return some { how := s!"nomatch {n}", src := (← classifyMajor allowed ta), spine, uses := (← fvNames ta) }
        else if discrOk then
          let nf := info.altNumParams
          if info.numAlts == 1 then
            -- destructuring: binders allowed
            let alt := alts[0]!
            let r ← lambdaBoundedTelescope alt (nf[0]?.getD 0) fun ys b => do
              let a' := ys.foldl (fun s y => s.insert y.fvarId!) allowed
              exfVisit cx a' (mkAppN b extraM).headBeta spine
            if r.isSome then return r
          else
            if let some h ← exfArms cx allowed (alts.map fun a => a) nf spine extraM then return some h
          for d in discrs do
            if let some h ← exfVisit cx allowed d false then return some h
          return none
    -- casesOn / rec of nonempty inductives on stated-only major
    if isCasesOnRecursor env n then
      if let some (.inductInfo iv) := env.find? n.getPrefix then
        let majorIdx := iv.numParams + 1 + iv.numIndices
        if iv.numCtors > 0 && args.size > majorIdx + iv.numCtors then
          let major := args[majorIdx]!
          if statedOnly allowed major then
            let minors := args.extract (majorIdx + 1) (majorIdx + 1 + iv.numCtors)
            let extra := args.extract (majorIdx + 1 + iv.numCtors) args.size
            let mut nf := #[]
            for c in iv.ctors do
              if let some (.ctorInfo cv) := env.find? c then nf := nf.push cv.numFields
              else nf := nf.push 0
            let minors' := minors.map fun m => m  -- extra args handled by visiting bodies
            if iv.numCtors == 1 then
              let r ← lambdaBoundedTelescope minors'[0]! (nf[0]?.getD 0) fun ys b => do
                let a' := ys.foldl (fun s y => s.insert y.fvarId!) allowed
                exfVisit cx a' (mkAppN b extra).headBeta spine
              if r.isSome then return r
            else
              if extra.all (statedOnly allowed) then
                if let some h ← exfArms cx allowed minors' nf spine extra then return some h
              else
                for m in minors' do
                  if let some h ← exfVisit cx allowed m spine then return some h
            if let some h ← exfVisit cx allowed major false then return some h
            return none
    -- dite / Or.elim / Decidable.byCases style splits
    if (n == ``dite || n == ``Or.elim || n == ``Decidable.byCases || n == `Or.by_cases ||
        n == `Classical.byCases) then
      let tas ← termArgs args
      let branches := tas.filter (·.isLambda)
      let others := tas.filter (!·.isLambda)
      if branches.size ≥ 2 && others.all (statedOnly allowed) then
        if let some h ← exfArms cx allowed branches (branches.map fun _ => 1) spine then
          return some h
        for o in others do
          if let some h ← exfVisit cx allowed o false then return some h
        return none
    -- aux declaration of the same declaration: unfold (keeps `where` / `_proof_N` honest)
    if cx.declName.isPrefixOf n && n != cx.declName then
      if let some ci := env.find? n then
        if let some v := ci.value? (allowOpaque := true) then
          return ← exfVisit cx allowed ((v.instantiateLevelParams ci.levelParams lvls).beta args) spine
    -- wrappers keep the spine
    let keepSpine := (n == ``id || n == ``Eq.mpr || n == ``Eq.mp || n == ``cast ||
       n == ``letFun || n == ``Classical.byContradiction || n == ``Decidable.byContradiction ||
       n == `Classical.by_contradiction || n == ``Not.intro ||
       (env.find? n matches some (.ctorInfo _)))
    for a in args do
      if let some h ← exfVisit cx allowed a (spine && keepSpine) then return some h
    return none
  | _ =>
    if let some h ← exfVisit cx allowed fn false then return some h
    for a in args do
      if let some h ← exfVisit cx allowed a false then return some h
    return none
end

def exfCheck (ci : ConstantInfo) (falseCod : IO.Ref (Std.HashMap Name Nat)) (fuel : Nat) :
    MetaM (Option ExfHit × Bool) := do
  let some v := ci.value? (allowOpaque := true) | return (none, false)
  unless (← isProp ci.type) do return (none, false)
  forallTelescope ci.type fun xs concl => do
    if (← whnfR concl).isConstOf ``False then return (none, false)
    let allowed := xs.foldl (fun s x => s.insert x.fvarId!) ({} : FVarIdSet)
    let fuelRef ← IO.mkRef fuel
    let seen ← IO.mkRef {}
    let cx : ExfCtx := { declName := ci.name, fuel := fuelRef, falseCod, seen }
    let r ← exfVisit cx allowed (v.beta xs) true
    let exhausted := (← fuelRef.get) == 0
    return (r, exhausted)

/-! ## driver -/

def eligible (env : Environment) (n : Name) (ci : ConstantInfo) : Bool :=
  !internalName n && !((privateToUserName? n).getD n).isInternalDetail &&
  (match ci with | .thmInfo _ | .defnInfo _ | .opaqueInfo _ => true | _ => false) &&
  (env.getProjectionFnInfo? n).isNone && !isAuxRecursor env n && !isNoConfusion env n

def modOf (env : Environment) (n : Name) : Name :=
  match env.getModuleIdxFor? n with
  | some idx => env.header.moduleNames[idx.toNat]!
  | none => `_local

/-- JSON string body. Every control character is escaped, so a name holding a
tab or a line break cannot split or forge a row. -/
def jsonEsc (s : String) : String :=
  s.foldl (fun acc c =>
    if c == '"' then acc ++ "\\\"" else if c == '\\' then acc ++ "\\\\"
    else if c.val < 0x20 || c.val == 0x7f || c.val == 0x85 || c.val == 0x2028 || c.val == 0x2029 then
      let h := (Nat.toDigits 16 c.val.toNat).asString
      acc ++ "\\u" ++ "".pushn '0' (4 - h.length) ++ h
    else acc.push c) ""

def scan (sel : Name → Name → Bool) (out : System.FilePath) (fuel : Nat := 20000) :
    CommandElabM Unit := do
  let env ← getEnv
  let mut names : Array Name := #[]
  for (n, ci) in env.constants.map₁.toList do
    if sel n (modOf env n) && eligible env n ci then names := names.push n
  for (n, ci) in env.constants.map₂.toList do
    if sel n `_local && eligible env n ci then names := names.push n
  let falseCod ← IO.mkRef ({} : Std.HashMap Name Nat)
  let h ← IO.FS.Handle.mk out .write
  let t0 ← IO.monoMsNow
  let mut nProp := 0
  let mut nCF := 0
  let mut nEX := 0
  let mut nErr := 0
  let mut nExh := 0
  let mut nST := 0
  let mut nCFUnknown := 0
  let mut nSTUnknown := 0
  let mut idx := 0
  for n in names do
    idx := idx + 1
    if idx % 1000 == 0 then
      h.putStrLn s!"\{\"kind\":\"PROGRESS\",\"i\":{idx},\"ms\":{(← IO.monoMsNow) - t0}}"
      h.flush
    let some ci := env.find? n | continue
    let td0 ← IO.monoMsNow
    -- A check that runs out of budget or throws is recorded as unknown, not as
    -- clean (2026-11-09: the conditional-form and statement checks used to
    -- return `none` on a timeout, which read as "not flagged").
    let body : TermElabM (Nat × Option CFHit × Option ExfHit × Bool × Bool × Option String × Bool × Bool) := do
      unless (← isProp ci.type) do return (0, none, none, false, false, none, false, false)
      let budget (k : Nat) {β} (x : TermElabM β) : TermElabM β :=
        withTheReader Core.Context (fun c => { c with maxHeartbeats := k * 1000 }) (withCurrHeartbeats x)
      let (cf, cfUnknown) ← tryCatchRuntimeEx (do pure ((← budget 2000 (cfCheck ci)), false))
        (fun _ => pure (none, true))
      let (ex, exh) ← tryCatchRuntimeEx (budget 10000 (exfCheck ci falseCod fuel))
        (fun _ => pure (none, true))
      let (st, stUnknown) ← tryCatchRuntimeEx (do pure ((← budget 5000 (stmtCheck ci)), false))
        (fun _ => pure (none, true))
      return (1, cf, ex, exh, false, st, cfUnknown, stUnknown)
    let handler : Exception → TermElabM (Nat × Option CFHit × Option ExfHit × Bool × Bool × Option String × Bool × Bool) :=
      fun _ => pure (1, none, none, false, true, none, true, true)
    let r ← liftTermElabM do
      withTheReader Core.Context (fun c => { c with maxHeartbeats := 50000 * 1000 }) do
        withCurrHeartbeats (tryCatchRuntimeEx body handler)
    let (isP, cf, ex, exh, err, st, cfUnknown, stUnknown) := r
    let dt := (← IO.monoMsNow) - td0
    if dt > 2000 then
      h.putStrLn s!"\{\"kind\":\"SLOW\",\"name\":\"{jsonEsc n.toString}\",\"ms\":{dt}}"
    if let some t := st then
      nST := nST + 1
      h.putStrLn s!"\{\"kind\":\"STMT\",\"name\":\"{jsonEsc n.toString}\",\"module\":\"{jsonEsc (modOf env n).toString}\",\"tier\":\"{t}\"}"
    nProp := nProp + isP
    if err then nErr := nErr + 1
    if exh then nExh := nExh + 1
    let m := modOf env n
    if let some c := cf then
      nCF := nCF + 1
      h.putStrLn s!"\{\"kind\":\"CF\",\"name\":\"{jsonEsc n.toString}\",\"module\":\"{jsonEsc m.toString}\",\"tier\":\"{c.tier}\",\"detail\":\"{jsonEsc c.detail}\"}"
    if let some x := ex then
      nEX := nEX + 1
      h.putStrLn s!"\{\"kind\":\"EXF\",\"name\":\"{jsonEsc n.toString}\",\"module\":\"{jsonEsc m.toString}\",\"src\":\"{x.src}\",\"spine\":{x.spine},\"how\":\"{jsonEsc x.how}\",\"uses\":\"{jsonEsc x.uses}\"}"
    if err then
      h.putStrLn s!"\{\"kind\":\"ERR\",\"name\":\"{jsonEsc n.toString}\",\"module\":\"{jsonEsc m.toString}\"}"
    if exh then
      h.putStrLn s!"\{\"kind\":\"FUEL\",\"name\":\"{jsonEsc n.toString}\",\"module\":\"{jsonEsc m.toString}\"}"
    if cfUnknown then
      nCFUnknown := nCFUnknown + 1
      h.putStrLn s!"\{\"kind\":\"CF_UNKNOWN\",\"name\":\"{jsonEsc n.toString}\",\"module\":\"{jsonEsc m.toString}\"}"
    if stUnknown then
      nSTUnknown := nSTUnknown + 1
      h.putStrLn s!"\{\"kind\":\"STMT_UNKNOWN\",\"name\":\"{jsonEsc n.toString}\",\"module\":\"{jsonEsc m.toString}\"}"
  let t1 ← IO.monoMsNow
  h.putStrLn s!"\{\"kind\":\"SUMMARY\",\"candidates\":{names.size},\"prop\":{nProp},\"cf\":{nCF},\"exf\":{nEX},\"stmt\":{nST},\"errors\":{nErr},\"fuel_exhausted\":{nExh},\"cf_unknown\":{nCFUnknown},\"stmt_unknown\":{nSTUnknown},\"ms\":{t1 - t0}}"
  h.flush
  logInfo m!"ExprHonesty: candidates={names.size} prop={nProp} cf={nCF} exf={nEX} stmt={nST} err={nErr} fuel={nExh} ms={t1 - t0}"

/-- `#expr_honesty_local "out.jsonl"` : scan constants declared in the current file
(excluding this scanner's namespace). -/
elab "#expr_honesty_local " s:str : command => do
  scan (fun n m => m == `_local && !(`ExprHonesty).isPrefixOf n) s.getString

/-- `#expr_honesty_modules PhysProof "out.jsonl"` : scan constants from imported modules whose
module name starts with the given prefix. -/
elab "#expr_honesty_modules " p:ident s:str : command => do
  let pre := p.getId
  scan (fun _ m => pre.isPrefixOf m) s.getString

end ExprHonesty
