import PhysProof.Physics.QFT.Constructive.LatticeLimit
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Targets.MassGapFromLattice
set_option autoImplicit false

/-!
# s920 wall re-verify, probe 1: the LIVE statement of
`PhysProof.latticeGapSurvivesContinuumLimit_unconditional`

(1) provable as stated (constant witness) -- statement identity via `type_of%`;
(2) exact characterisation of the whole live Prop (group binder included);
(3) the s855 audit's `TargetConclusion` is the live conclusion (rfl), so its
    iff is about the live statement and not a drifted transcription;
(4) the constants the live TYPE mentions (meta check: no OSTheory, no transfer
    operator, no Wilson action -- so the s919 `S₂ ≡ 0` finding cannot reach it);
(5) axiom status of the referents the in-file NOTEs cite.
-/

namespace S920LGSCL

universe u

/-- (1) The live statement is provable as typed, by the refused constant witness.
Statement identity: the type is `type_of%` of the live declaration. -/
theorem live_provable :
    type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u} :=
  fun _G _ _ _ => ⟨1, one_pos, fun _ => 1, fun _ _ => le_refl 1, fun _ _ => one_pos⟩

/-- (3) The s855 audit's transcription is definitionally the live conclusion. -/
theorem audit_transcription_is_live (G : Type u) [Group G] [TopologicalSpace G]
    [CompactSpace G] :
    PhysProof.Constructive.LatticeLimitStatementAudit.TargetConclusion =
      (∃ (gapBound : ℝ), 0 < gapBound ∧
        ∃ (latticeGap : ℝ → ℝ),
          (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) ∧
          (∀ (a : ℝ), 0 < a → 0 < latticeGap a)) := rfl

/-- The live conclusion at any group, checked against the live theorem's type by
application (so a drift in either would break this). -/
theorem live_conclusion_iff (G : Type u) [Group G] [TopologicalSpace G] [CompactSpace G] :
    PhysProof.Constructive.LatticeLimitStatementAudit.TargetConclusion ↔ ∃ x : ℝ, 0 < x :=
  PhysProof.Constructive.LatticeLimitStatementAudit.targetConclusion_iff_exists_pos

/-- (2) EXACT characterisation of the whole live Prop, group binder included:
it is equivalent to `∃ x : ℝ, 0 < x` (hence to `True`). Forward instantiates the
binder at `PUnit` (every instance on it is inert). -/
theorem live_iff_exists_pos :
    (type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u}) ↔
      ∃ x : ℝ, 0 < x := by
  constructor
  · intro h
    obtain ⟨g, hg, _⟩ := h PUnit.{u+1}
    exact ⟨g, hg⟩
  · rintro ⟨x, hx⟩ _G _ _ _
    exact ⟨x, hx, fun _ => x, fun _ _ => le_refl x, fun _ _ => hx⟩

theorem live_iff_true :
    (type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u}) ↔ True :=
  ⟨fun _ => trivial, fun _ => live_iff_exists_pos.mpr ⟨1, one_pos⟩⟩

end S920LGSCL

-- (4) constants used in the live TYPE
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let some ci := env.find? `PhysProof.latticeGapSurvivesContinuumLimit_unconditional
    | throwError "not found"
  let cs := ci.type.getUsedConstants
  logInfo m!"constants in live type: {cs.toList}"
  let osHit := cs.any (fun n => (n.toString.splitOn "OSTheory").length > 1
    || (n.toString.splitOn "transfer").length > 1 || (n.toString.splitOn "Wilson").length > 1
    || (n.toString.splitOn "Schwinger").length > 1)
  logInfo m!"mentions OSTheory/transfer/Wilson/Schwinger: {osHit}"

-- (5) referents
#print axioms PhysProof.latticeGapSurvivesContinuumLimit_unconditional
#print axioms PhysProof.latticeGapSurvivesContinuumLimit
#print axioms PhysProof.transferMatrix_largestEigenvalue
#print axioms PhysProof.transferMatrix_secondEigenvalue
#print axioms PhysProof.latticeMassGap
#print axioms PhysProof.lattice_massGap_uniform_hbound_unsatisfiable
#print axioms PhysProof.Constructive.latticeGapSurvives_2D_SUN_export
#check @PhysProof.Constructive.transferMatrix_spectral_square_root_exists
#print axioms PhysProof.Constructive.transferMatrix_spectral_square_root_exists

-- claimed theorems
#print axioms S920LGSCL.live_provable
#print axioms S920LGSCL.audit_transcription_is_live
#print axioms S920LGSCL.live_conclusion_iff
#print axioms S920LGSCL.live_iff_exists_pos
#print axioms S920LGSCL.live_iff_true
