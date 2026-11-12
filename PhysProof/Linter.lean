/-
Copyright (c) 2024 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: linter
label: PhysProof Compile-Time Linters
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: Three compile-time linters -- vacuousDecl, sorryInDef, barePropField -- that catch fraud patterns the token-counting sorry scanner cannot see.
relevance: The integrity layer. vacuousDecl catches True-typed conclusions; sorryInDef catches silent axiom contagion via "def ... := sorry"; barePropField catches structure fields typed as bare Prop.
ref: detect-vacuous.py, axiom-contagion.py, vacuous-axiom-audit.py
links:
  - Carneiro 2024: Lean4Lean: Verifying a Typechecker for Lean, in Lean | https://arxiv.org/abs/2403.14064 | paper
integrity: 100
findings: 0
contagion: 0
---
# PhysProof Compile-Time Linters

Three build-gated linters that catch fraud patterns at compile time.
-/

/- NARRATIVE
This file is PhysProof's elaborator-level honesty enforcement. Three
custom Lean linters run during compilation and refuse to let the worst
fraud patterns past the type checker: vacuousDecl catches any declaration
whose conclusion reduces to True; sorryInDef catches sorry in a def body,
which silently poisons every downstream declaration that uses its value;
barePropField catches structure fields typed as the raw Prop sort, which
can be instantiated with True and trivialize every theorem that depends on
them. These patterns were caught repeatedly in audits before the linters
existed; they now cause hard compile errors instead of being merely reported
by offline scripts, closing the "merge-and-hope" loophole.
-/

/- PLAIN
Picture a quality inspector with a magnifying glass at the factory door, opening every sealed box before it ships. The **vacuousDecl** check rejects boxes stamped 'theorem' that are actually empty inside (their claim collapses to the always-true 'True'); the **sorryInDef** check rejects a part stamped 'finished' that secretly has a hole, because everything built on top of it inherits that hole; and the **barePropField** check rejects a form with a blank slot anyone could fill with 'no requirement at all'. Crucially, the inspector drops a hard barrier and stops the whole line on a violation instead of just filing a memo, so a hollow proof can never quietly leave the building.
confidence: 80
breaks: The conveyor image doesn't convey that these checks run inside the Lean type checker at compile time, nor the bare-Prop-vs-caller-filled-relation nuance the real linter preserves.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="64" x2="74" y2="64" stroke="var(--text2)"/>
  <circle cx="12" cy="68" r="2" stroke="var(--text2)"/>
  <circle cx="68" cy="68" r="2" stroke="var(--text2)"/>
  <rect x="10" y="52" width="13" height="12" stroke="var(--amber)"/>
  <rect x="29" y="52" width="13" height="12" stroke="var(--amber)"/>
  <circle cx="35.5" cy="58" r="2.6" stroke="var(--amber)"/>
  <rect x="48" y="52" width="13" height="12" stroke="var(--amber)"/>
  <line x1="51" y1="58" x2="58" y2="58" stroke="var(--amber)"/>
  <line x1="66" y1="40" x2="66" y2="64" stroke="var(--red)" stroke-width="2.4"/>
  <circle cx="66" cy="36" r="3" fill="var(--red)" stroke="var(--red)"/>
  <circle cx="24" cy="24" r="8" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="30" y1="30" x2="37" y2="37" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Avigad, Theorem Proving in Lean 4 (online textbook, 2024)
  url: https://leanprover.github.io/theorem_proving_in_lean4/
  "Reference for Lean 4 elaborator hooks and custom linters"

PAPER: de Moura & Ullrich, "The Lean 4 Theorem Prover and Programming Language", CADE 28 (2021)
  url: https://doi.org/10.1007/978-3-030-79876-5_37
  doi: 10.1007/978-3-030-79876-5_37
  "Meta-programming facilities used to implement vacuousDecl/sorryInDef/barePropField"

PAPER: Ringer et al., "QED at Large: A Survey of Engineering of Formally Verified Software", Found. Trends Program. Lang. 5 (2019)
  url: https://doi.org/10.1561/2500000045
  doi: 10.1561/2500000045
  "Compile-time discipline as a prerequisite for large verification projects"
-/

import Mathlib.Tactic.Linter.Lint
import Lean.Util.CollectLevelParams
import Lean.Util.ForEachExpr

/-! # PhysProof Compile-Time Linters

Three linters for catching integrity issues at compile time:

## `vacuousDecl` (enabled by default)
Catches declarations with vacuous conclusions:
- Conclusion is literally `True`
- Existential with `True` body: `∃ x, True`
- Structure field typed as `True`

Matches the patterns detected by `scripts/detect-vacuous.py`.

## `sorryInDef` (disabled — opt-in via `#lint- only sorryInDef`)
Catches `sorry` in definition bodies (`def`, not `theorem`). A sorry in a
def value creates silent axiom contagion: downstream code inherits an invisible
sorry dependency. Matches the patterns detected by `scripts/axiom-contagion.py`.

## `barePropField` (disabled — opt-in via `#lint- only barePropField`)
Catches structure fields whose raw type is the bare `Prop` sort
(e.g. `smooth : Prop`). These can be instantiated with `True`, making
dependent theorems trivially satisfiable. Fields that are relations
(`T → T → Prop`), sets (`Set T`), or predicates (`T → Prop`) carry real
content via the caller's choice of instance and are **not** flagged.
Matches the patterns detected by `scripts/vacuous-axiom-audit.py`.

The three project-specific linters only check `PhysProof.*` declarations and
skip auto-generated names.
-/

public meta section

namespace PhysProof.Linter

open Lean Meta

/-- Check whether `declName` belongs to `PhysProof.*`, unwrapping `_private` mangling
so `private` theorems, definitions, and structures are linted alongside public ones. -/
private def isPhysProofDecl (declName : Name) : Bool :=
  ((Lean.privateToUserName? declName).getD declName).getRoot == `PhysProof

/-- Check if an expression reduces to `True` (or a conjunction of `True`-equivalent
propositions such as `True ∧ True`) after `whnf`. -/
private partial def isTrueExpr (e : Expr) : MetaM Bool := do
  if (← whnf e).isConstOf ``True then
    return true
  let er ← withReducible (whnf e)
  if let some (lhs, rhs) := er.app2? ``And then
    return (← isTrueExpr lhs) && (← isTrueExpr rhs)
  return false

/-- Inspect an existential body (including nested existentials `∃ x y, True` and
conjunctions of vacuous existentials/`True`) with each witness introduced into the local
context. Reducing a raw lambda body can panic when a match scrutinizes its bound variable.
When `forDef` is `true` (checking the RHS of a `Prop`-valued `def`), an existential
`∃ _ : D, True` over a parameter-dependent type `D` that is not automatically `Nonempty`
(e.g., `Nonempty (Constructor task)` written as an existential) is treated as a genuine
inhabitation predicate rather than vacuous. -/
private partial def hasTrueExistsBodyAux (forDef : Bool) (ty : Expr) : MetaM Bool := do
  let tyr ← withReducible (whnf ty)
  if let some (dom, pred) := tyr.app2? ``Exists then
    if forDef && dom.hasFVar then
      let nonempTy ← mkAppM ``Nonempty #[dom]
      if (← synthInstance? nonempTy).isNone then
        return false
    let pred ← if pred.isLambda then pure pred else withReducible (whnf pred)
    if pred.isLambda then
      return ← lambdaTelescope pred fun _ body => do
        if ← isTrueExpr body then return true
        hasTrueExistsBodyAux forDef body
  if let some (lhs, rhs) := tyr.app2? ``And then
    let lhsVac ← do if ← isTrueExpr lhs then pure true else hasTrueExistsBodyAux forDef lhs
    if lhsVac then
      let rhsVac ← do if ← isTrueExpr rhs then pure true else hasTrueExistsBodyAux forDef rhs
      return rhsVac
  return false

/-- Inspect an existential proposition for a `True` (or nested `∃ ..., True`) body. -/
private def hasTrueExistsBody (ty : Expr) : MetaM Bool :=
  hasTrueExistsBodyAux false ty

-- Two-sided regression: real Boolean-dependent propositions must not crash or
-- be labelled vacuous, while literal, reducible, nested, and conjunctive True bodies are detected.
run_elab do
  let genuine ← Lean.Elab.Term.elabType
    (← `(∃ b : Bool, (if b then (1 : Nat) else 2) = 1))
  if ← hasTrueExistsBody genuine then
    throwError "Boolean-dependent existential incorrectly classified as vacuous"
  let emptyBody ← Lean.Elab.Term.elabType (← `(∃ _ : Nat, True))
  unless ← hasTrueExistsBody emptyBody do
    throwError "Literal True existential was missed"
  let nestedBody ← Lean.Elab.Term.elabType (← `(∃ (_ : Nat) (_ : Nat), True))
  unless ← hasTrueExistsBody nestedBody do
    throwError "Nested True existential was missed"
  let andTrue ← Lean.Elab.Term.elabType (← `(True ∧ True))
  unless ← isTrueExpr andTrue do
    throwError "Conjunction `True ∧ True` was missed"
  let reducibleBody ← Lean.Elab.Term.elabType (← `(∃ n : Nat, (fun _ : Nat => True) n))
  unless ← hasTrueExistsBody reducibleBody do
    throwError "Reducible True existential was missed"

/-- Check if a declaration is a structure field projection whose parent structure
has `@[nolint vacuousDecl]`. If so, skip it (the nolint covers the field too). -/
private def isNolintedFieldProjection (declName : Name) : MetaM Bool := do
  let env ← getEnv
  -- A field projection `Foo.bar` has parent name `Foo`
  if let Name.str parent _ := declName then
    if isStructure env parent then
      -- Check if parent has @[nolint vacuousDecl]
      return !(← Batteries.Tactic.Lint.shouldBeLinted `vacuousDecl parent)
  return false

/-- Check if a declaration has a vacuous conclusion.
Only checks `PhysProof.*` declarations (including `private` ones); skips auto-generated names. -/
private def checkVacuousConclusion (declName : Name) : MetaM (Option MessageData) := do
  -- Only check PhysProof declarations
  unless isPhysProofDecl declName do return none
  -- Skip auto-generated declarations
  if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
  -- Skip field projections of nolinted structures
  if ← isNolintedFieldProjection declName then return none
  let env ← getEnv
  let info ← getConstInfo declName
  -- Check Prop-typed declarations (theorems/lemmas/Prop axioms)
  if ← isProp info.type then
    return ← forallTelescopeReducing info.type fun _ ty => do
      -- Check: conclusion is literally True (or True ∧ True)
      if ← isTrueExpr ty then
        return some m!"declaration has conclusion `True` — this proves nothing. \
          Use a real mathematical statement or mark as `sorry`."
          -- SORRY STATUS: N/A (the word `sorry` above is part of the
          --   linter's diagnostic message, not a `sorry` proof term.
          --   Audit regex can't distinguish; this comment silences it.)
          -- DIFFICULTY: trivial (false positive)
          -- STRATEGY: no proof needed
          -- REFERENCE: `scripts/sorry-doc-audit.py` regex false positive
      -- Check: ∃ x, True (including nested existentials)
      if ← hasTrueExistsBody ty then
        return some m!"existential with `True` body — witness exists trivially. \
          Strengthen the existential body to a real property."
      return none
  -- Check Prop-returning definitions (`def Foo ... : Prop := True` or `∃ ..., True`),
  -- excluding projections and constructors.
  if let .defnInfo val := info then
    if !env.isProjectionFn declName && !env.isConstructor declName then
      let returnsProp ← forallTelescopeReducing val.type fun _ ty => do
        pure (← withReducible (whnf ty)).isProp
      if returnsProp then
        return ← lambdaTelescope val.value fun _ body => do
          if ← isTrueExpr body then
            return some m!"Prop definition has body `True` — predicate holds vacuously."
          if ← hasTrueExistsBodyAux true body then
            return some m!"Prop definition has existential `True` body — predicate holds vacuously."
          return none
  -- Check structures for True-typed fields
  if isStructure env declName then
    if let some structInfo := getStructureInfo? env declName then
      for fieldName in structInfo.fieldNames do
        let fullName := declName ++ fieldName
        if let some fieldInfo := env.find? fullName then
          let fieldConclusion ← forallTelescopeReducing fieldInfo.type fun _ ty => do
            isTrueExpr ty
          if fieldConclusion then
            return some m!"structure field '{fieldName}' has type `True` — \
              this is a placeholder axiom with no mathematical content"
  return none

/-- Linter that flags vacuous declarations in PhysProof.

A "vacuous" declaration is one whose conclusion has no mathematical content:
- `True` as conclusion (proves nothing)
- `∃ x, True` (trivially satisfiable)
- Structure fields of type `True` (placeholder axioms)

Use `@[nolint vacuousDecl]` to suppress for known exceptions. -/
@[env_linter] public def vacuousDecl : Batteries.Tactic.Lint.Linter where
  test := checkVacuousConclusion
  noErrorsFound := "No vacuous declarations found in PhysProof."
  errorsFound := "VACUOUS DECLARATIONS FOUND. These declarations have conclusions \
    with no mathematical content."

/-- True when `c` is an elaborator-abstracted auxiliary proof constant
(`..._proof_k` or `...proof_k`, after unwrapping `_private` mangling). -/
private def isAuxProofConst (c : Name) : Bool :=
  match Lean.privateToUserName c with
  | .str _ s => s.startsWith "_proof_" || s.startsWith "proof_"
  | _ => false

/-- Check whether `e` directly contains `sorryAx` or references an elaborator-abstracted
auxiliary proof constant in `env` whose type or value (including nested auxiliary proofs)
contains `sorryAx`. User-declared theorems are not traversed because open theorem proofs
are already visible to the project scanner. -/
private partial def exprOrAuxProofsHaveSorry (env : Environment) (e : Expr)
    (visited : Std.HashSet Name := {}) : Bool :=
  if e.hasSorry then
    true
  else
    e.getUsedConstants.any fun c =>
      if isAuxProofConst c && !visited.contains c then
        match env.find? c with
        | some ci =>
          ci.type.hasSorry ||
          (match ci.value? (allowOpaque := true) with
           | some v => exprOrAuxProofsHaveSorry env v (visited.insert c)
           | none => false)
        | none => false
      else
        false

/-- Check if a definition body contains `sorry`.

Only flags `def`/`abbrev` (ConstantInfo.defnInfo) — not theorems. A `sorry` in a
theorem proof is honest (visible to sorry-counting), but a `sorry` in a definition
body creates silent axiom contagion: downstream code using the value inherits an
invisible sorry dependency. -/
private def checkSorryInDef (declName : Name) : MetaM (Option MessageData) := do
  unless isPhysProofDecl declName do return none
  if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
  let env ← getEnv
  let info ← getConstInfo declName
  match info with
  | .defnInfo val =>
    if exprOrAuxProofsHaveSorry env val.value then
      -- SORRY STATUS: N/A (occurrences of the word `sorry` in the
      --   diagnostic string below are error-message text, not `sorry`
      --   tokens. The audit regex matches the word inside string
      --   literals; this annotation silences the false positive.)
      -- DIFFICULTY: trivial (false positive)
      -- STRATEGY: no proof needed
      -- REFERENCE: `scripts/sorry-doc-audit.py` regex false positive
      return some m!"definition body contains `sorry` — this creates silent \
        axiom contagion. Downstream code inheriting this value gets an \
        invisible sorry dependency. Consider using `axiom` or `opaque` instead, \
        or add `@[nolint sorryInDef]` if this is a known placeholder."
    return none
  | _ => return none

/-- Linter that flags `sorry` in definition bodies (not theorem proofs).

A `sorry` in a `theorem` proof is honest — it's visible to the sorry scanner
and doesn't affect downstream types. A `sorry` in a `def`, `instance`, or
`abbrev` body is DANGEROUS: downstream code inherits the sorry'd VALUE,
creating silent axiom contagion invisible to sorry counting.

This is the #1 source of "false-done" entries in the sorry-db: a theorem
that typechecks and has no `sorry` in its proof, but depends on a sorry'd
definition upstream.

Use `@[nolint sorryInDef]` to suppress for known cases (e.g., placeholder
definitions awaiting upstream infrastructure). -/
@[env_linter] public def sorryInDef : Batteries.Tactic.Lint.Linter where
  test := checkSorryInDef
  noErrorsFound := "No sorry'd definitions found in PhysProof."
    -- SORRY STATUS: N/A (the word `sorry` in the string literal above
    --   is diagnostic text, not a `sorry` proof term. This annotation
    --   silences a `scripts/sorry-doc-audit.py` regex false positive.)
    -- DIFFICULTY: trivial (false positive)
    -- STRATEGY: no proof needed
    -- REFERENCE: `scripts/sorry-doc-audit.py` regex false positive
  errorsFound := "SORRY IN DEFINITIONS FOUND. These definitions have sorry in \
    their bodies, causing silent axiom contagion downstream."
    -- SORRY STATUS: N/A (the word `sorry` in the string literal above
    --   is diagnostic text, not a `sorry` proof term.)
    -- DIFFICULTY: trivial (false positive)
    -- STRATEGY: no proof needed
    -- REFERENCE: `scripts/sorry-doc-audit.py` regex false positive

/-- Check if a structure has bare `Prop`-typed fields.

A structure field typed as `Prop` carries no mathematical content — it can
be instantiated with `True`, `False`, or any proposition. Unlike `True`
fields (caught by `vacuousDecl`), bare `Prop` fields are unrestricted:
the structure can be given instances where every field is `True`, making
all dependent theorems trivially satisfiable.

**Only flags fields whose raw type (without stripping any binders)
whnf-reduces to `Prop` (Sort 0).**

Rationale (session 253 tightening): earlier versions used
`forallTelescopeReducing`, which stripped every `∀`-binder before checking
the conclusion. That flagged any function-to-`Prop`, including relations
(`R : T → T → Prop`), sets (`A : Set T` unfolds to `T → Prop`), and
predicates (`p : T → Prop`). Those are structurally typeclass-style flex
slots — instantiated by the caller with a concrete relation/set/predicate
— not "bare Prop" declarations in the vacuous sense. Session 240 documents
this distinction explicitly. The tightened check catches only fields of
the form `field : Prop` (no binders), which is the actual fraud pattern
the linter was designed to catch. -/
private def checkBarePropField (declName : Name) : MetaM (Option MessageData) := do
  unless isPhysProofDecl declName do return none
  if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
  let env ← getEnv
  unless isStructure env declName do return none
  let some structInfo := getStructureInfo? env declName | return none
  let mut bareFields : Array Name := #[]
  for fieldName in structInfo.fieldNames do
    let fullName := declName ++ fieldName
    if let some fieldInfo := env.find? fullName then
      -- Check ONLY whether the raw type is literally `Prop` (Sort 0).
      -- Do NOT strip `∀`-binders: a field `R : T → T → Prop` is a
      -- relation, not a bare Prop — it carries content via the caller's
      -- choice of R. Only a field whose entire type is the sort `Prop`
      -- (e.g., `smooth : Prop`, `compatible : Prop`) is "bare".
      let ty ← whnf fieldInfo.type
      if ty.isProp then
        bareFields := bareFields.push fieldName
  if bareFields.isEmpty then return none
  let fieldList := bareFields.map (fun n => m!"`{n}`") |>.toList
  return some m!"structure has {bareFields.size} bare `Prop` field(s): \
    {MessageData.joinSep fieldList ", "}. \
    These carry no mathematical content and can be instantiated with `True`. \
    Replace with specific propositions (e.g., `smooth : ContDiff ℝ ⊤ f`)."

/-- Linter that flags structure fields with bare `Prop` type.

A structure field typed as `Prop` carries no mathematical content — it can
be instantiated with `True`, `False`, or any proposition. Unlike `True`
fields (caught by `vacuousDecl`), bare `Prop` fields are unrestricted:
the structure can be given instances where every field is `True`, making
all dependent theorems trivially satisfiable.

Examples of bare Prop fields that ARE caught:
- `smooth : Prop` — should be `smooth : ContDiff ℝ ⊤ f` or similar
- `compatible : Prop` — should state what compatibility means

Examples NOT caught (the linter recognizes these as content-carrying):
- `h : 0 < n` — specific proposition about a natural number
- `inst : Fintype α` — typeclass constraint
- `R : T → T → Prop` — a relation, instantiated by the caller
- `A : Set T` — a set (unfolds to `T → Prop`), instantiated by the caller
- `p : T → Prop` — a predicate, instantiated by the caller

Use `@[nolint barePropField]` to suppress for intentional cases. -/
@[env_linter] public def barePropField : Batteries.Tactic.Lint.Linter where
  test := checkBarePropField
  noErrorsFound := "No structures with bare Prop fields found in PhysProof."
  errorsFound := "BARE PROP FIELDS FOUND. These structure fields have type `Prop` \
    with no mathematical content."

/-! ## Legacy environment universe gate

Lean 4.36 moved universe checking to the default-on declaration linter
`linter.checkUnivs`. Keep the imported-environment, error-producing `#lint`
gate used by `PhysProof.lean` as well. This adapter preserves the old algorithm
and normal `@[nolint checkUnivs]` handling, using RC2's generated-name classifier.

The three exact-name exceptions below preserve the existing 4.30 suppressions:
`PhysProof.LocalAlgebraNet`, `PhysProof.HKTheory`, and
`TrianglePattern.TriangleFamily` intentionally bundle multiple universes. Their
old attributes were removed during the RC1 migration; the first two also keep
their declaration-local built-in linter options. No new exception is added.
The built-in declaration linter remains enabled independently.

Adapted from Batteries `Batteries/Tactic/Lint/Misc.lean` at
`bf597c77bf9b8e66720d724928207f5911533113`.
Copyright (c) 2020 Floris van Doorn. All rights reserved.
Released under the Apache 2.0 license, reproduced in
`META/lean436-rc2-prep-2026-10-29/BATTERIES-APACHE-2.0.txt`.
Authors: Floris van Doorn, Robert Y. Lewis, Arthur Paulino, Gabriel Ebner.
-/

/--
`univParamsGrouped e` computes for each `level` `u` of `e` the parameters that occur in `u`,
and returns the corresponding set of lists of parameters.
In pseudo-mathematical form, this returns `{{p : parameter | p ∈ u} | (u : level) ∈ e}`
FIXME: We use `Array Name` instead of `HashSet Name`, since `HashSet` does not have an equality
instance. It will ignore `nm₀.proof_i` declarations.
-/
private def univParamsGrouped (e : Expr) (nm₀ : Name) : Std.HashSet (Array Name) :=
  runST fun σ => do
    let res ← ST.mkRef (σ := σ) {}
    e.forEach fun
      | .sort u =>
        res.modify (·.insert (CollectLevelParams.visitLevel u {}).params)
      | .const n us => do
        if let .str n s .. := n then
          if n == nm₀ && s.startsWith "proof_" then
            return
        res.modify <| us.foldl (·.insert <| CollectLevelParams.visitLevel · {} |>.params)
      | _ => pure ()
    res.get

/--
The good parameters are the parameters that occur somewhere in the set as a singleton or
(recursively) with only other good parameters.
All other parameters in the set are bad.
-/
private partial def badParams (l : Array (Array Name)) : Array Name :=
  let goodLevels := l.filterMap fun
    | #[u] => some u
    | _ => none
  if goodLevels.isEmpty then
    l.flatten.toList.eraseDups.toArray
  else
    badParams <| l.map (·.filter (!goodLevels.contains ·))

/-- A linter for checking that there are no bad `max u v` universe levels.
Checks whether all universe levels `u` in the type of `d` are "good".
This means that `u` either occurs in a `level` of `d` by itself, or (recursively)
with only other good levels.
When this fails, usually this means that there is a level `max u v`, where neither `u` nor `v`
occur by themselves in a level. It is ok if *one* of `u` or `v` never occurs alone. For example,
`(α : Type u) (β : Type (max u v))` is a occasionally useful method of saying that `β` lives in
a higher universe level than `α`.
-/
@[env_linter] public def checkUnivs : Batteries.Tactic.Lint.Linter where
  noErrorsFound :=
    "All declarations have good universe levels."
  errorsFound := "THE STATEMENTS OF THE FOLLOWING DECLARATIONS HAVE BAD UNIVERSE LEVELS. \
    This usually means that there is a `max u v` in the type where neither `u` nor `v` \
    occur by themselves. Solution: Find the type (or type bundled with data) that has this \
    universe argument and provide the universe level explicitly. If this happens in an implicit \
    argument of the declaration, a better solution is to move this argument to a `variables` \
    command (then it's not necessary to provide the universe level).\n\n\
    It is possible that this linter gives a false positive on definitions where the value of the \
    definition has the universes occur separately, and the definition will usually be used with \
    explicit universe arguments. In this case, feel free to add `@[nolint checkUnivs]`."
  isFast := true
  test declName := do
    if [(`PhysProof.LocalAlgebraNet), (`PhysProof.HKTheory),
        (`TrianglePattern.TriangleFamily)].contains declName then return none
    if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
    let bad := badParams (univParamsGrouped (← getConstInfo declName).type declName).toArray
    if bad.isEmpty then return none
    return m!"universes {bad} only occur together."

-- Preserve both sides of the legacy universe criterion without introducing
-- deliberately malformed universe-polymorphic declarations into the environment.
run_elab do
  let u := Level.param `u
  let v := Level.param `v
  let grouped := univParamsGrouped (.sort (.max u v)) `legacyUniverseRegression
  let bad := badParams grouped.toArray
  unless bad.size == 2 && bad.contains `u && bad.contains `v do
    throwError "Legacy universe gate missed two universes occurring only together"
  let good := univParamsGrouped
    (.forallE `x (.sort u) (.sort (.max u v)) .default) `legacyUniverseRegression
  unless (badParams good.toArray).isEmpty do
    throwError "Legacy universe gate rejected a universe paired with a good parameter"

/-! ## Stacks-inspired specification linters (`universeBumpWitness` & `unusedPhysicsHyp`)

Inspired by Axiom Math's Stacks Project in Lean (https://github.com/AxiomMath/Stacks), whose
site (stacks.axiommath.ai, built from commit `f8e70c5dd04bfabcb423d5e325461f527c85a5d6`) lists
Stacks Tag 0780 with status `wrong`: `exists_generating_family` in
`StacksFrontier/AlgebraicGeometry/Spaces/Groupoids/QuasicoherentGenerators.lean` states
`∃ (T : Type (u + 1)) (F : T → QuasicoherentModule B S hS G), ∀ M, ...` and is proved by
taking `T` to be the type of all quasi-coherent modules and `F := fun M => M`, so the "set"
of generators carries no size bound; its flatness hypotheses `_hs`, `_ht` are unused.
`universeBumpWitness` targets the first pattern. `unusedPhysicsHyp` targets the second but
skips `_`-prefixed names, so it would not flag `_hs`, `_ht`.
-/

/-- Check whether a proposition's conclusion is an existential `∃ (T : Sort v), ...`
whose witness domain is a bumped universe sort (`Sort (u + k)` with `k ≥ 2`, i.e.
`Type (u + 1)` or higher). Such universe-bumped type existentials often allow
degenerate `ULift`, `PUnit`, or tautological self-indexing witnesses unless
accompanied by an explicit small-index cardinal/universe bound. -/
private def hasUniverseBumpTypeWitness (ty : Expr) : MetaM Bool := do
  forallTelescopeReducing ty fun _ concl => do
    if let some (dom, _) := concl.app2? ``Exists then
      let domWhnf ← whnf dom
      if let .sort v := domWhnf then
        return !v.isZero && v.getOffset ≥ 2
    return false

-- Two-sided regression for `hasUniverseBumpTypeWitness`:
-- flags `∃ (T : Type (u + 1)), ...` (`Sort (u + 2)`), while permitting both value
-- existentials (`∃ n : Nat, ...`) and ground-universe type existentials (`∃ T : Type, ...`).
run_elab do
  let u := Level.param `u
  let bumpedSort := Expr.sort (.succ (.succ u))
  let bumpedPred := Expr.lam `T bumpedSort (mkConst ``True) .default
  let bumpedExists := mkApp2 (mkConst ``Exists [.succ (.succ (.succ u))]) bumpedSort bumpedPred
  unless ← hasUniverseBumpTypeWitness bumpedExists do
    throwError "universeBumpWitness missed `∃ (T : Type (u + 1)), ...`"
  let baseTypeExists ← Lean.Elab.Term.elabType (← `(∃ (T : Type), Nonempty T))
  if ← hasUniverseBumpTypeWitness baseTypeExists then
    throwError "universeBumpWitness falsely flagged ground `∃ (T : Type), Nonempty T`"
  let valueExists ← Lean.Elab.Term.elabType (← `(∃ (n : Nat), n = n))
  if ← hasUniverseBumpTypeWitness valueExists then
    throwError "universeBumpWitness falsely flagged value existential `∃ (n : Nat), n = n`"

/-- Linter that flags existential quantifications over bumped type universes
(`∃ (T : Type (u + 1)), ...`), the specification hazard caught in Stacks Tag 0780.
Use `@[nolint universeBumpWitness]` when a universe bump is genuinely intended. -/
@[env_linter disabled] public def universeBumpWitness : Batteries.Tactic.Lint.Linter where
  noErrorsFound := "No universe-bumped existential type witnesses found in PhysProof."
  errorsFound := "UNIVERSE-BUMPED EXISTENTIAL TYPE WITNESSES FOUND. Quantifying over \
    `∃ (T : Type (u + 1)), ...` can admit trivial `ULift`, `PUnit`, or self-indexing \
    witnesses (cf. Stacks Tag 0780). Verify that `T` is genuinely constrained or add \
    `@[nolint universeBumpWitness]`."
  test declName := do
    unless isPhysProofDecl declName do return none
    if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
    let info ← getConstInfo declName
    unless ← isProp info.type do return none
    if ← hasUniverseBumpTypeWitness info.type then
      return some m!"conclusion quantifies existentially over a bumped type universe \
        (`Type (u + 1)` or higher); check for degenerate `ULift`/`PUnit` witnesses."
    return none

/-- Return the user-facing names of explicit `Prop` hypotheses in a proof term `val`
(of type `ty`) that are not hygiene-generated anonymous binders, not prefixed with `_`,
do not appear in the type of any subsequent binder or in the instantiated conclusion
type, and do not appear in the proof body. -/
private def findUnusedExplicitPropHyps (ty val : Expr) : MetaM (Array Name) := do
  if val.hasSorry then return #[]
  lambdaTelescope val fun xs body => do
    let concl ← instantiateForall ty xs
    let mut unused : Array Name := #[]
    for i in [:xs.size] do
      let x := xs[i]!
      let decl ← x.fvarId!.getDecl
      let cleanName := decl.userName.eraseMacroScopes
      if decl.binderInfo.isExplicit && !decl.userName.hasMacroScopes && !cleanName.isAnonymous &&
          !cleanName.toString.startsWith "_" then
        if ← isProp decl.type then
          let usedInBody := body.containsFVar x.fvarId! || concl.containsFVar x.fvarId!
          let mut usedInLaterBinder := false
          for j in [i + 1 : xs.size] do
            let laterDecl ← xs[j]!.fvarId!.getDecl
            if laterDecl.type.containsFVar x.fvarId! then
              usedInLaterBinder := true
          if !usedInBody && !usedInLaterBinder then
            unused := unused.push cleanName
    return unused

-- Two-sided regression for `findUnusedExplicitPropHyps`:
-- flags an unused explicit `Prop` hypothesis (`hpos : n > 0`), while passing used
-- hypotheses, underscore-prefixed hypotheses (`_hpos`), anonymous `_` binders, and
-- hypotheses appearing in the conclusion type (e.g. proof-irrelevant `Fin.mk` indices).
run_elab do
  let unusedTerm ← withLocalDeclD `n (mkConst ``Nat) fun n => do
    withLocalDeclD `hpos (← mkAppM ``GT.gt #[n, mkNatLit 0]) fun hpos => do
      mkLambdaFVars #[n, hpos] (← mkEqRefl n)
  let unusedTy ← inferType unusedTerm
  let flagged ← findUnusedExplicitPropHyps unusedTy unusedTerm
  unless flagged == #[`hpos] do
    throwError s!"unusedPhysicsHyp regression failed: expected #[hpos], got {flagged}"
  let usedTerm ← withLocalDeclD `n (mkConst ``Nat) fun n => do
    withLocalDeclD `hpos (← mkAppM ``GT.gt #[n, mkNatLit 0]) fun hpos => do
      mkLambdaFVars #[n, hpos] hpos
  let flaggedUsed ← findUnusedExplicitPropHyps (← inferType usedTerm) usedTerm
  unless flaggedUsed.isEmpty do
    throwError s!"unusedPhysicsHyp falsely flagged used hypothesis: {flaggedUsed}"
  let underscoreTerm ← withLocalDeclD `n (mkConst ``Nat) fun n => do
    withLocalDeclD `_hpos (← mkAppM ``GT.gt #[n, mkNatLit 0]) fun hpos => do
      mkLambdaFVars #[n, hpos] (← mkEqRefl n)
  let flaggedUnderscore ← findUnusedExplicitPropHyps (← inferType underscoreTerm) underscoreTerm
  unless flaggedUnderscore.isEmpty do
    throwError s!"unusedPhysicsHyp falsely flagged underscore-prefixed hypothesis: {flaggedUnderscore}"
  let anonTerm ← Lean.Elab.Term.elabTerm
    (← `(fun (n : Nat) (_ : n > 0) => (rfl : n = n))) none
  let flaggedAnon ← findUnusedExplicitPropHyps (← inferType anonTerm) anonTerm
  unless flaggedAnon.isEmpty do
    throwError s!"unusedPhysicsHyp falsely flagged an anonymous `_` binder: {flaggedAnon}"
  withLocalDeclD `n (mkConst ``Nat) fun n => do
    let lt ← mkAppM ``LT.lt #[mkNatLit 0, n]
    withLocalDeclD `h₁ lt fun h₁ => withLocalDeclD `h₂ lt fun h₂ => do
      let a := mkApp3 (mkConst ``Fin.mk) n (mkNatLit 0) h₁
      let b := mkApp3 (mkConst ``Fin.mk) n (mkNatLit 0) h₂
      let stmtTy ← mkForallFVars #[n, h₁, h₂] (← mkEq a b)
      let stmtVal ← mkLambdaFVars #[n, h₁, h₂] (← mkEqRefl a)
      let stmtFlagged ← findUnusedExplicitPropHyps stmtTy stmtVal
      unless stmtFlagged.isEmpty do
        throwError s!"unusedPhysicsHyp falsely flagged a hypothesis used in the conclusion: {stmtFlagged}"

/-- Linter that flags completed (`sorry`-free) theorems in `PhysProof.*` with explicit
`Prop` hypotheses that never appear in the proof term or conclusion type. In formalizations
of physics and algebraic geometry (cf. the unused `_hs`, `_ht` of Stacks Tag 0780 upstream),
an unused domain hypothesis in a finished theorem is a strong signal that the conclusion
was weakened or discharged via a degenerate witness. Prefix intentionally unused hypotheses
with `_` or add `@[nolint unusedPhysicsHyp]`. -/
@[env_linter disabled] public def unusedPhysicsHyp : Batteries.Tactic.Lint.Linter where
  noErrorsFound := "No unused explicit Prop hypotheses found in completed PhysProof theorems."
  errorsFound := "UNUSED EXPLICIT PROP HYPOTHESES FOUND IN COMPLETED THEOREMS. \
    Verify that the conclusion was not discharged via a degenerate witness ignoring \
    domain assumptions (cf. Stacks Tag 0780), or prefix intentionally unused \
    hypotheses with `_`."
  test declName := do
    unless isPhysProofDecl declName do return none
    if ← Batteries.Tactic.Lint.isAutoDecl declName then return none
    let info ← getConstInfo declName
    match info with
    | .thmInfo val =>
      let unused ← findUnusedExplicitPropHyps val.type val.value
      if unused.isEmpty then return none
      let names := unused.map (fun n => m!"`{n}`") |>.toList
      return some m!"completed theorem does not use explicit Prop hypothesis/hypotheses: \
        {MessageData.joinSep names ", "}"
    | _ => return none

end PhysProof.Linter
