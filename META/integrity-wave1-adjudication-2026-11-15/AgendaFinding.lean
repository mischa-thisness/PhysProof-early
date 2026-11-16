/-
Copyright (c) 2026 PhysProof contributors. Released under CC0 1.0 as described in LICENSE.
Authors: Claude Code worker (Opus 5.5), session 1061 loop, 2026-11-15
-/
import PhysProof.Foundations.Metatheory.SheafOfSorries
import PhysProof.Linter
import PhysProof.Util.AssertPureKernel

/-!
# META evidence: the vacuous-axiom finding `SheafOfSorriesAgenda` of the s1061 cold start

The 2026-11-15 cold start printed `(vacuous axioms failed)`, because
`scripts/vacuous-axiom-audit.py --summary` exits 1 on a high-severity structure. There was one:
`SheafOfSorriesAgenda` (`SheafOfSorries.lean:493`). Its fields `H0_claim`, `H1_claim` and
`H2_claim` are typed `Prop`, each with a default (`H0GlobalSections graph classify`, and so on).
The audit also reported "3 tainted done", which counts every `done` entry in the same file.

This finding is not a detector bug. It is a true finding of the class the detector exists for,
and it is harmless where it stands. The file shows both halves.

What this file proves or checks (kernel, standard axioms only, base `b5e30e24c`):
* The defaults do not bind. `agenda_claim_not_tied` builds a record over the empty DAG with
  `H0_claim := False`, while `H0GlobalSections` holds there (`H0_global_sections_unconditional`).
  `agenda_every_pair_has_all_claims_true` gives every `(graph, classify)` pair a record whose
  three claims are `True`. These two theorems are the audit's complaint ("can be instantiated
  with `True`") stated in the kernel. They confirm the finding and add no mathematics.
* When the defaults are not overridden, they are what the docstring says (`agenda_defaults`, by
  `rfl`).
* A second instrument agrees with the Python audit. `PhysProof.Linter.findBarePropFields` returns
  exactly `[H0_claim, H1_claim, H2_claim]` (gated below). Two negative controls of different
  strength: on `AgendaDerivedModel` (all three claims as derived definitions) it returns `[]`,
  as it must for any structure with no `Prop`-typed field, so that control is weak. On
  `AgendaBoundModel`, whose field `H0_holds : H0GlobalSections graph classify` is a proposition
  tied to the record's own graph, it also returns `[]`. That control shows the instrument tells a
  bound proposition field from a bare `Prop` field. Neither model is the substantive check of
  moving the claims to derived definitions: that is the full scratch copy of `SheafOfSorries.lean`
  recorded in `evidence/vacuous-audit-shapes.out`.
* The "3 tainted done" are file co-location, not dependency. The transitive constant closures of
  `H0_global_sections_unconditional`, `H1_cech_blocked_unconditional` and
  `H2_cech_cornucopia_unconditional` contain no name under `SheafOfSorriesAgenda` (gated below).
  The closure of `agenda_claim_not_tied` does contain it (instrument control).
* The record has five fields, and none is a falsifier (logged). The docstring's "and the two §6
  falsifiers" does not describe the fields. The falsifiers are separate axioms.

What this file does NOT do:
* It changes nothing in `SheafOfSorries.lean`. It adds no `nolint` and renames nothing. Clearing
  the finding (accept it as standing, annotate it, or move the claims to derived definitions) is
  Mischa's decision. `AgendaDerivedModel` is an illustration in META, not a proposed edit.
* It does not touch the two permanent falsifier companions, which stay `sorry` by design.
-/

open Lean Meta Elab Command

namespace PhysProof.IntegrityWave1

open PhysProof.Metatheory.SheafOfSorries

/-! ## The finding is real: the claim fields are unconstrained -/

/-- A record whose `H0_claim` is not `H0GlobalSections` of its own graph and classifier. The
empty DAG with the empty classifier satisfies `H0GlobalSections`, and the record says `False`. -/
theorem agenda_claim_not_tied :
    ∃ A : SheafOfSorriesAgenda, ¬ (A.H0_claim ↔ H0GlobalSections A.graph A.classify) :=
  ⟨{ graph := emptyDAG, classify := fun _ => [], H0_claim := False },
    fun h => h.mpr (H0_global_sections_unconditional _ _)⟩

/-- Every graph and classifier carry a record whose three claims all hold, because they can be
set to `True`. This is the audit's "instantiable with `True`" in kernel form. It certifies the
finding and adds no mathematics. -/
theorem agenda_every_pair_has_all_claims_true (G : ModuleDAG) (c : ClassifierRestriction) :
    ∃ A : SheafOfSorriesAgenda, A.graph = G ∧ A.classify = c ∧
      A.H0_claim ∧ A.H1_claim ∧ A.H2_claim :=
  ⟨{ graph := G, classify := c, H0_claim := True, H1_claim := True, H2_claim := True },
    rfl, rfl, trivial, trivial, trivial⟩

/-- When not overridden, the defaults are the three definitional propositions of paper §6. -/
theorem agenda_defaults (G : ModuleDAG) (c : ClassifierRestriction) :
    ({ graph := G, classify := c } : SheafOfSorriesAgenda).H0_claim = H0GlobalSections G c ∧
    ({ graph := G, classify := c } : SheafOfSorriesAgenda).H1_claim = H1CechBlocked G c ∧
    ({ graph := G, classify := c } : SheafOfSorriesAgenda).H2_claim = H2CechCornucopia G c :=
  ⟨rfl, rfl, rfl⟩

/-! ## A second instrument: `Linter.findBarePropFields` -/

/-- Illustration only, not a proposed edit: the record's data fields, with all three claims
moved to derived definitions (`AgendaDerivedModel.H0_claim`, `.H1_claim`, `.H2_claim` below).
Nothing can override a derived claim. It has no `Prop`-typed field at all, so
`findBarePropFields` returning `[]` on it is expected and is a weak control; `AgendaBoundModel`
is the informative one. -/
structure AgendaDerivedModel where
  /-- The module DAG. -/
  graph : ModuleDAG
  /-- The classifier-restriction. -/
  classify : ClassifierRestriction

/-- The derived H⁰ claim of the illustration (§6 Proposition 6.1). -/
def AgendaDerivedModel.H0_claim (A : AgendaDerivedModel) : Prop :=
  H0GlobalSections A.graph A.classify

/-- The derived Ĥ¹ claim of the illustration (§6 Proposition 6.2). -/
def AgendaDerivedModel.H1_claim (A : AgendaDerivedModel) : Prop :=
  H1CechBlocked A.graph A.classify

/-- The derived Ĥ² claim of the illustration (§6 Proposition 6.3). -/
def AgendaDerivedModel.H2_claim (A : AgendaDerivedModel) : Prop :=
  H2CechCornucopia A.graph A.classify

example (A : AgendaDerivedModel) : A.H0_claim ↔ H0GlobalSections A.graph A.classify := Iff.rfl
example (A : AgendaDerivedModel) : A.H1_claim ↔ H1CechBlocked A.graph A.classify := Iff.rfl
example (A : AgendaDerivedModel) : A.H2_claim ↔ H2CechCornucopia A.graph A.classify := Iff.rfl

/-- Instrument control, not a proposed design: a record with a `Prop`-typed field that binds its
claim to its own graph and classifier. Its field `H0_holds` has type `H0GlobalSections graph
classify`, a proposition, not the bare type `Prop`, so an inhabitant carries a proof of the claim
and cannot set it to `False`. `findBarePropFields` must not flag it. -/
structure AgendaBoundModel where
  /-- The module DAG. -/
  graph : ModuleDAG
  /-- The classifier-restriction. -/
  classify : ClassifierRestriction
  /-- A proof of the H⁰ claim for this graph and classifier. -/
  H0_holds : H0GlobalSections graph classify

/-- The bound record is inhabited, on the same empty DAG as `agenda_claim_not_tied`. -/
example : AgendaBoundModel :=
  { graph := emptyDAG, classify := fun _ => [],
    H0_holds := H0_global_sections_unconditional _ _ }

run_meta do
  let agenda := ``SheafOfSorriesAgenda
  let bare ← PhysProof.Linter.findBarePropFields agenda
  unless bare == #[`H0_claim, `H1_claim, `H2_claim] do
    throwError "findBarePropFields {agenda} = {bare}, expected [H0_claim, H1_claim, H2_claim]"
  let fields := getStructureFieldsFlattened (← getEnv) agenda (includeSubobjectFields := false)
  logInfo m!"{agenda}: fields {fields}; bare Prop fields {bare}"
  let model ← PhysProof.Linter.findBarePropFields ``AgendaDerivedModel
  unless model.isEmpty do throwError "findBarePropFields AgendaDerivedModel = {model}"
  logInfo m!"AgendaDerivedModel (no Prop-typed field; weak control): bare Prop fields {model}"
  let boundFields := getStructureFieldsFlattened (← getEnv) ``AgendaBoundModel
    (includeSubobjectFields := false)
  let bound ← PhysProof.Linter.findBarePropFields ``AgendaBoundModel
  unless bound.isEmpty do throwError "findBarePropFields AgendaBoundModel = {bound}"
  let h0Type ← inferType (mkConst ``AgendaBoundModel.H0_holds)
  logInfo m!"AgendaBoundModel: fields {boundFields}; H0_holds : {h0Type}; bare Prop fields {bound}"

/-! ## The "3 tainted done" do not depend on the record -/

/-- Transitive closure of the constants a declaration's type and value mention (constructors
included for inductives), in the manner of `Lean.CollectAxioms`. -/
partial def collectConsts (n : Name) : StateT NameSet CoreM Unit := do
  if (← get).contains n then return
  modify (·.insert n)
  let some ci := (← getEnv).find? n | return
  for c in ci.type.getUsedConstants do collectConsts c
  match ci with
  | .defnInfo v => for c in v.value.getUsedConstants do collectConsts c
  | .thmInfo v => for c in v.value.getUsedConstants do collectConsts c
  | .opaqueInfo v => for c in v.value.getUsedConstants do collectConsts c
  | .inductInfo v => for c in v.ctors do collectConsts c
  | _ => pure ()

/-- The names in the closure of `n` that lie under `pre`. -/
def closureHits (n pre : Name) : CoreM (Nat × List Name) := do
  let ((), s) ← (collectConsts n).run {}
  return (s.size, s.toList.filter fun m => pre.isPrefixOf m)

run_meta do
  let agenda := ``SheafOfSorriesAgenda
  for n in [``H0_global_sections_unconditional, ``H1_cech_blocked_unconditional,
            ``H2_cech_cornucopia_unconditional] do
    let (size, hits) ← closureHits n agenda
    unless hits.isEmpty do throwError "{n} depends on {hits}"
    logInfo m!"{n}: closure of {size} constants, none under {agenda}"
  -- Instrument control: a declaration that does use the record.
  let (size, hits) ← closureHits ``agenda_claim_not_tied agenda
  if hits.isEmpty then throwError "closure instrument missed {agenda} in agenda_claim_not_tied"
  logInfo m!"control agenda_claim_not_tied: closure of {size} constants, includes {hits.length} names under {agenda}"

/-! ## Kernel evidence -/

#print axioms agenda_claim_not_tied
#print axioms agenda_every_pair_has_all_claims_true
#print axioms agenda_defaults

assert_pure_kernel agenda_claim_not_tied
assert_pure_kernel agenda_every_pair_has_all_claims_true
assert_pure_kernel agenda_defaults

end PhysProof.IntegrityWave1
