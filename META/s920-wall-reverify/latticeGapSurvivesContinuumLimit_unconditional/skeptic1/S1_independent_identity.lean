import PhysProof.Physics.QFT.Constructive.LatticeLimit
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Targets.MassGapFromLattice
set_option autoImplicit false

/-!
# s920 SKEPTIC 1, independent probe S1

Re-derives the verdict's core claim WITHOUT relying on `type_of%` alone:
(a) a hand-written statement `Hand`, tied to the live constant three ways:
    kernel defeq by ascription (`live_closed`), syntactic `Expr` equality after
    level instantiation (meta), and `Meta.isDefEq` (meta);
(b) a NON-constant witness (`1 + a^2`) — degeneracy does not hinge on the one
    refused constant witness;
(c) the exact characterisation `Hand ↔ ∃ x : ℝ, 0 < x`, forward direction
    instantiated at a non-trivial finite group (ULift of Multiplicative (ZMod 2))
    as well as PUnit, to show the binder is inert at a real group too;
(d) meta: universe params of the live decl, binder list, and every env constant
    whose VALUE or TYPE mentions the live constant (consumer scan in this import closure).
-/

namespace S920Skeptic1

universe u

/-- The live statement, written out by hand (binder renamed `G`). -/
def Hand : Prop :=
  ∀ (G : Type u) [Group G] [TopologicalSpace G] [CompactSpace G],
    ∃ (gapBound : ℝ), 0 < gapBound ∧
      ∃ (latticeGap : ℝ → ℝ),
        (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) ∧
        (∀ (a : ℝ), 0 < a → 0 < latticeGap a)

/-- (b) provable with a NON-constant gap function. -/
theorem hand_provable : Hand.{u} := by
  intro G _ _ _
  refine ⟨1, one_pos, fun a => 1 + a ^ 2, fun a _ => ?_, fun a _ => ?_⟩
  · nlinarith [sq_nonneg a]
  · positivity

/-- (a1) kernel-checked statement identity: the hand proof inhabits the LIVE type. -/
theorem live_closed :
    type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u} :=
  hand_provable.{u}

/-- (a1') same, but the expected type written out with the live binder name `_G`,
no `type_of%`; compared against the live decl's type by the meta block below. -/
theorem live_closed_written :
    ∀ (_G : Type u) [Group _G] [TopologicalSpace _G] [CompactSpace _G],
    ∃ (gapBound : ℝ), 0 < gapBound ∧
      ∃ (latticeGap : ℝ → ℝ),
        (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) ∧
        (∀ (a : ℝ), 0 < a → 0 < latticeGap a) :=
  hand_provable.{u}

/-- (c) exact characterisation, forward direction at a non-trivial finite group. -/
theorem hand_iff_exists_pos : Hand.{u} ↔ ∃ x : ℝ, 0 < x := by
  constructor
  · intro h
    -- a genuinely non-trivial compact group at universe u (discrete topology, finite)
    letI : TopologicalSpace (ULift.{u} (Multiplicative (ZMod 2))) := ⊥
    haveI : DiscreteTopology (ULift.{u} (Multiplicative (ZMod 2))) := ⟨rfl⟩
    obtain ⟨g, hg, _⟩ := h (ULift.{u} (Multiplicative (ZMod 2)))
    exact ⟨g, hg⟩
  · rintro ⟨x, hx⟩ G _ _ _
    exact ⟨x, hx, fun _ => x, fun _ _ => le_rfl, fun _ _ => hx⟩

/-- non-triviality of the group used above (so (c) is not a PUnit artefact). -/
example : (⟨Multiplicative.ofAdd (1 : ZMod 2)⟩ : ULift.{u} (Multiplicative (ZMod 2))) ≠ 1 := by
  intro h
  have := congrArg (fun z : ULift.{u} (Multiplicative (ZMod 2)) => Multiplicative.toAdd z.down) h
  simp at this

theorem live_iff_true' :
    (type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u}) ↔ True :=
  ⟨fun _ => trivial, fun _ => hand_provable.{u}⟩

end S920Skeptic1

open Lean Elab Command Meta in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let some live := env.find? `PhysProof.latticeGapSurvivesContinuumLimit_unconditional
    | throwError "live not found"
  logInfo m!"live levelParams: {live.levelParams}"
  logInfo m!"live type: {live.type}"
  let some w := env.find? `S920Skeptic1.live_closed_written | throwError "w not found"
  logInfo m!"written levelParams: {w.levelParams}"
  -- rename the live universe param to `u` and compare syntactically
  let liveTy := live.type.instantiateLevelParams live.levelParams (w.levelParams.map Level.param)
  logInfo m!"Expr == (BEq: alpha-equivalence, binder names ignored): {liveTy == w.type}"
  logInfo m!"Expr.equal (strict: binder names and annotations compared): {liveTy.equal w.type}"
  let dq ← liftTermElabM (isDefEq liveTy w.type)
  logInfo m!"Meta.isDefEq: {dq}"
  -- consumer scan in this import closure: constants whose value or type mentions the live decl
  let tgt := `PhysProof.latticeGapSurvivesContinuumLimit_unconditional
  let mut hits : Array Name := #[]
  for (n, ci) in env.constants.toList do
    if n == tgt then continue
    let inTy := ci.type.getUsedConstants.contains tgt
    let inVal := match ci.value? with
      | some v => v.getUsedConstants.contains tgt
      | none => false
    if inTy || inVal then hits := hits.push n
  logInfo m!"constants mentioning the live decl (type or value): {hits}"

#print axioms S920Skeptic1.hand_provable
#print axioms S920Skeptic1.live_closed
#print axioms S920Skeptic1.live_closed_written
#print axioms S920Skeptic1.hand_iff_exists_pos
#print axioms S920Skeptic1.live_iff_true'
