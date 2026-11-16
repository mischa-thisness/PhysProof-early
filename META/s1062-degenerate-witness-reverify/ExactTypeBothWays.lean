import «META».«s1062-degenerate-witness-reverify».verbatim.«lie-gut».ClassificationRecheck
import «META».«s1062-degenerate-witness-reverify».verbatim.«targets-meta».MetatheoryModels
import «META».«s1062-degenerate-witness-reverify».verbatim.«targets-meta».SheafFalsifiers
import «META».«s1062-degenerate-witness-reverify».ported.«targets-meta».CPWEncodingModels
import «META».«s1062-degenerate-witness-reverify».verbatim.«qft-axioms».ForwardTubeDegenerate
import «META».«s1062-degenerate-witness-reverify».verbatim.«qft-axioms».OSHamiltonianDegenerate
import «META».«s1062-degenerate-witness-reverify».verbatim.«qft-axioms».ThermoLimitCollapse

set_option autoImplicit false

/-!
# s1062: the s919 degenerate witnesses inhabit their axioms' exact types, both ways

META evidence for the open decision `s919-degenerate-restatement-queue` (the owner kept the
nine `DEGENERATE STATEMENT (s919)` axioms of `PhysProof/Axioms/DegenerateStatements.lean`
pending restatement). This file re-runs, on Lean `v4.36.0-rc2` against main's build, the
exact-type checks that the register and the axiom docstrings cite, in both directions. It
imports the s919 witnesses from the byte-identical copies under `verbatim/` (and the one
ported copy under `ported/`), so it checks the witness constants themselves, not restatements.

## What is checked (no new theorem; every item is an `example`, a `run_cmd` or `#print axioms`)

For each pair (axiom `A`, s919 witness `W`) below:

1. `run_cmd` (meta level): `A` is still an `axiom` in the current environment (so the
   register label is not stale through retirement), `A` and `W` have the same number of
   universe parameters, and after renaming `W`'s universe parameters to `A`'s the two
   elaborated types are alpha-equivalent as `Expr`s (`==`, binder names ignored) and
   definitionally equal (`Meta.isDefEq`). A self-test with a deliberately mismatched pair
   must report a difference, so the checker can fail.
2. Term level, direction 1: `example : type_of% @A := @W` (the witness inhabits the axiom's
   type), at explicit universe parameters where `A` is universe-polymorphic.
3. Term level, direction 2: `example : type_of% @W := @A` (the axiom inhabits the witness's
   type), so neither type is a strict weakening of the other.
4. `#print axioms W` for each witness (output recorded in `receipt.json`).

Pairs (the six register entries this job covers, plus three s919 data models):

| register entry / model | s919 witness |
|---|---|
| `compact_simple_classification` | `PhysProof.S919LieGutCSC.compact_simple_classification_as_stated` |
| `Metatheory.typeCheck_sound` | `S919.TargetsMeta.typeCheck_sound_free` |
| `wightman_forward_tube_analyticity_axiom` | `S919QFT.wightman_forward_tube_analyticity_provable` |
| `ReflPos.OSHamiltonian_axiom` (data) | `S919QFT.osHamiltonian_model` |
| `Constructive.mathlib_debt_limit_cluster_decomposition` | `S919QFT.cluster_decomposition_provable` |
| `Constructive.mathlib_debt_limit_temperedness` | `S919QFT.temperedness_provable` |
| `cubitt_perez_wolf_encoding` (data, model) | `S919.TargetsMeta.cpwEncodingModel` |
| `SheafOfSorries.correspondence_falsifier_specified_to_H1` (model) | `S919.TargetsMeta.falsifier1Model` |
| `SheafOfSorries.correspondence_falsifier_axiom_discharged_to_H2` (model) | `S919.TargetsMeta.falsifier2Model` |

Also: the s919 abstractions `IsDefEqTheory` and `AdapterTheory` are checked against the live
axioms in the reverse direction (each conjunct of `IsDefEqTheory IsDefEq` IS the live axiom's
type); s919 checked only that the live axioms inhabit the abstraction.

## What is NOT checked here

* The three register entries excluded from this job: `transferMatrix_spectral_square_root_exists`
  (`TransferSqrtProvable`, its own job), `borchers_wightman_hk_net` and
  `borchers_wightman_hk_gap_transfer` (`HKTrivialNet`, decision `s1060-hasmassgap-yes1-yes2`).
* A data axiom (`OSHamiltonian_axiom`, `cubitt_perez_wolf_encoding`, the two falsifier
  schemas) is only shown inhabited: its type has a model. That says nothing about which
  inhabitant the axiom names, and it is the intended reading of "consistent by construction".
* `typeCheck_sound_free`'s closure contains `PhysProof.Metatheory.IsDefEq`: that axiom is the
  uninterpreted judgement the statement itself mentions (through `HasType`), not a premise
  the proof uses. The register's "no project axiom beyond what the type mentions" is exactly this.
* Nothing here restates, retires or relabels any axiom.
-/

/-- Meta helper: the same expression with every `let` binder's non-dependency flag cleared
    (`have`-style `letE … true` becomes `letE … false`); nothing else changes. Used only to
    say exactly how two types that are not alpha-equivalent still agree (see meta check 1). -/
private partial def clearLetNondep : Lean.Expr → Lean.Expr
  | .letE n t v b _ => .letE n (clearLetNondep t) (clearLetNondep v) (clearLetNondep b) false
  | .app f a => .app (clearLetNondep f) (clearLetNondep a)
  | .lam n t b bi => .lam n (clearLetNondep t) (clearLetNondep b) bi
  | .forallE n t b bi => .forallE n (clearLetNondep t) (clearLetNondep b) bi
  | .mdata m e => .mdata m (clearLetNondep e)
  | .proj s i e => .proj s i (clearLetNondep e)
  | e => e

/-- Meta helper: walk two expressions in parallel and list the `let` binders (by name)
    whose non-dependency flags differ, as `(name, flag in a, flag in b)`. Stops descending
    where the shapes differ. Diagnostic only. -/
private partial def letFlagDiffs : Lean.Expr → Lean.Expr → List (Lean.Name × Bool × Bool)
  | .letE n t v b f, .letE _ t' v' b' f' =>
      (if f != f' then [(n, f, f')] else []) ++ letFlagDiffs t t' ++ letFlagDiffs v v' ++
        letFlagDiffs b b'
  | .app f a, .app f' a' => letFlagDiffs f f' ++ letFlagDiffs a a'
  | .lam _ t b _, .lam _ t' b' _ => letFlagDiffs t t' ++ letFlagDiffs b b'
  | .forallE _ t b _, .forallE _ t' b' _ => letFlagDiffs t t' ++ letFlagDiffs b b'
  | .mdata _ e, .mdata _ e' => letFlagDiffs e e'
  | .proj _ _ e, .proj _ _ e' => letFlagDiffs e e'
  | _, _ => []

-- Meta check 1 (see the module docstring): still an axiom, same universe arity, and
-- definitionally equal elaborated types; it also reports whether they are alpha-equivalent
-- (`==`) or alpha-equivalent only after `clearLetNondep` on both sides. Fails the build if
-- the types are not definitionally equal or differ by more than the `let` flag.
open Lean Meta Elab Command in
run_cmd do
  let pairs : List (Name × Name) := [
    (``PhysProof.compact_simple_classification,
      ``PhysProof.S919LieGutCSC.compact_simple_classification_as_stated),
    (``PhysProof.Metatheory.typeCheck_sound, ``S919.TargetsMeta.typeCheck_sound_free),
    (``PhysProof.wightman_forward_tube_analyticity_axiom,
      ``S919QFT.wightman_forward_tube_analyticity_provable),
    (``PhysProof.ReflPos.OSHamiltonian_axiom, ``S919QFT.osHamiltonian_model),
    (``PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition,
      ``S919QFT.cluster_decomposition_provable),
    (``PhysProof.Constructive.mathlib_debt_limit_temperedness, ``S919QFT.temperedness_provable),
    (``PhysProof.cubitt_perez_wolf_encoding, ``S919.TargetsMeta.cpwEncodingModel),
    (``PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_specified_to_H1,
      ``S919.TargetsMeta.falsifier1Model),
    (``PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_axiom_discharged_to_H2,
      ``S919.TargetsMeta.falsifier2Model)]
  for (a, w) in pairs do
    let ca ← getConstInfo a
    let cw ← getConstInfo w
    unless ca matches .axiomInfo _ do
      throwError "{a} is no longer an axiom: the register label may be stale"
    let wkind : String := match cw with
      | .thmInfo _ => "theorem" | .defnInfo _ => "def" | _ => "other"
    unless ca.levelParams.length == cw.levelParams.length do
      throwError "{a} / {w}: universe parameter counts differ \
        ({ca.levelParams} vs {cw.levelParams})"
    let tw := cw.type.instantiateLevelParams cw.levelParams (ca.levelParams.map Level.param)
    let structural := ca.type == tw
    let modLetFlag := clearLetNondep ca.type == clearLetNondep tw
    let defeq ← liftTermElabM <| Meta.isDefEq ca.type tw
    unless modLetFlag && defeq do
      throwError "{a} / {w}: types differ (alpha-equivalent: {structural}, \
        up to let flag: {modLetFlag}, defeq: {defeq})"
    let how := if structural then "alpha-equivalent"
      else "alpha-equivalent only up to the let/have (nondep) flag"
    logInfo m!"OK {a} [axiom, universes {ca.levelParams}] vs {w} [{wkind}, universes \
      {cw.levelParams}]: {how}; defeq"

-- Checker self-test (negative control): a deliberately mismatched pair, the
-- cluster-decomposition axiom against the temperedness witness, must be reported as
-- different both structurally and definitionally. Fails the build if the checker
-- cannot tell them apart.
open Lean Meta Elab Command in
run_cmd do
  let ca ← getConstInfo ``PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition
  let cw ← getConstInfo ``S919QFT.temperedness_provable
  let structural := ca.type == cw.type
  let modLetFlag := clearLetNondep ca.type == clearLetNondep cw.type
  let defeq ← liftTermElabM <| Meta.isDefEq ca.type cw.type
  if structural || modLetFlag || defeq then
    throwError "checker self-test FAILED: mismatched pair reported equal"
  logInfo m!"self-test OK: mismatched pair reported different \
    (alpha-equivalent: {structural}, up to let flag: {modLetFlag}, defeq: {defeq})"

-- Diagnostic: where exactly the temperedness pair differs. Lists every `let` binder whose
-- non-dependency flag differs between the axiom's stored type and the witness's stored
-- type (the witness's type was produced by `type_of%` from the axiom, so any difference
-- arises when Lean adds the theorem, not in the s919 source text).
open Lean Meta Elab Command in
run_cmd do
  let ca ← getConstInfo ``PhysProof.Constructive.mathlib_debt_limit_temperedness
  let cw ← getConstInfo ``S919QFT.temperedness_provable
  logInfo m!"temperedness let-flag differences (binder, axiom nondep, witness nondep): \
    {letFlagDiffs ca.type cw.type}"
  let ca2 ← getConstInfo ``PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition
  let cw2 ← getConstInfo ``S919QFT.cluster_decomposition_provable
  logInfo m!"cluster-decomposition let-flag differences: {letFlagDiffs ca2.type cw2.type}"

/-! ## Term-level checks, direction 1: the witness inhabits the axiom's type -/

universe u v

example : type_of% @PhysProof.compact_simple_classification.{u} :=
  @PhysProof.S919LieGutCSC.compact_simple_classification_as_stated.{u}
example : type_of% @PhysProof.Metatheory.typeCheck_sound :=
  @S919.TargetsMeta.typeCheck_sound_free
example : type_of% @PhysProof.wightman_forward_tube_analyticity_axiom.{u, v} :=
  @S919QFT.wightman_forward_tube_analyticity_provable.{u, v}
noncomputable example : type_of% @PhysProof.ReflPos.OSHamiltonian_axiom :=
  @S919QFT.osHamiltonian_model
example : type_of% @PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition :=
  @S919QFT.cluster_decomposition_provable
example : type_of% @PhysProof.Constructive.mathlib_debt_limit_temperedness :=
  @S919QFT.temperedness_provable
noncomputable example : type_of% @PhysProof.cubitt_perez_wolf_encoding :=
  @S919.TargetsMeta.cpwEncodingModel
example : type_of% @PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_specified_to_H1 :=
  @S919.TargetsMeta.falsifier1Model
example :
    type_of% @PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_axiom_discharged_to_H2 :=
  @S919.TargetsMeta.falsifier2Model

/-! ## Term-level checks, direction 2: the axiom inhabits the witness's type -/

example : type_of% @PhysProof.S919LieGutCSC.compact_simple_classification_as_stated.{u} :=
  @PhysProof.compact_simple_classification.{u}
example : type_of% @S919.TargetsMeta.typeCheck_sound_free :=
  @PhysProof.Metatheory.typeCheck_sound
example : type_of% @S919QFT.wightman_forward_tube_analyticity_provable.{u, v} :=
  @PhysProof.wightman_forward_tube_analyticity_axiom.{u, v}
noncomputable example : type_of% @S919QFT.osHamiltonian_model :=
  @PhysProof.ReflPos.OSHamiltonian_axiom
example : type_of% @S919QFT.cluster_decomposition_provable :=
  @PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition
example : type_of% @S919QFT.temperedness_provable :=
  @PhysProof.Constructive.mathlib_debt_limit_temperedness
noncomputable example : type_of% @S919.TargetsMeta.cpwEncodingModel :=
  @PhysProof.cubitt_perez_wolf_encoding
example : type_of% @S919.TargetsMeta.falsifier1Model :=
  @PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_specified_to_H1
example : type_of% @S919.TargetsMeta.falsifier2Model :=
  @PhysProof.Metatheory.SheafOfSorries.correspondence_falsifier_axiom_discharged_to_H2

/-! ## Abstraction fidelity, reverse direction

s919 checked `IsDefEqTheory IsDefEq` from the five live axioms. Here each conjunct of the
abstraction, instantiated at the live constant, is shown to BE the corresponding live axiom's
type (the projection inhabits `type_of% @axiom`), so the abstraction neither drops nor adds
a hypothesis. Same for the four adapter axioms. -/

section reverse
open PhysProof.Metatheory PhysProof.Metatheory.Lean4LeanAdapter S919.TargetsMeta
variable (h : IsDefEqTheory IsDefEq)
example : type_of% @IsDefEq.closedN' := h.1
example : type_of% @IsDefEq.weakN := h.2.1
example : type_of% @IsDefEq.isType := h.2.2.1
example : type_of% @IsDefEq.uniq := h.2.2.2.1
example : type_of% @typeCheck_sound := h.2.2.2.2
variable (k : AdapterTheory AgreesWithLean4Lean WFEnv OnCtx)
example : type_of% @uniq_through_adapter := k.1
example : type_of% @closedN'_through_adapter := k.2.1
example : type_of% @weakN_through_adapter := k.2.2.1
example : type_of% @isType_through_adapter := k.2.2.2
end reverse

/-! ## Closures of the witnesses on v4.36.0-rc2 -/

#check @PhysProof.S919LieGutCSC.compact_simple_classification_as_stated
#check @S919.TargetsMeta.typeCheck_sound_free
#check @S919QFT.wightman_forward_tube_analyticity_provable
#check @S919QFT.osHamiltonian_model
#print axioms PhysProof.S919LieGutCSC.compact_simple_classification_as_stated
#print axioms S919.TargetsMeta.typeCheck_sound_free
#print axioms S919QFT.wightman_forward_tube_analyticity_provable
#print axioms S919QFT.osHamiltonian_model
#print axioms S919QFT.cluster_decomposition_provable
#print axioms S919QFT.temperedness_provable
#print axioms S919.TargetsMeta.cpwEncodingModel
#print axioms S919.TargetsMeta.falsifier1Model
#print axioms S919.TargetsMeta.falsifier2Model
