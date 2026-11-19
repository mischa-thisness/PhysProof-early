import PhysProof.Physics.QFT.Constructive.RenormalizationGroup

set_option autoImplicit false

/-! s920 SKEPTIC 2 independent probe for `PhysProof.Constructive.uv_stability`.
Independent of the first probe: the statement below is extracted MECHANICALLY (sed) from
RenormalizationGroup.lean lines 403-410 with only the name changed, it does NOT import the
s852 audit module, and it uses a different witness: ONE fixed map
`B x := if 0 < x then x / (1 + x) else x - 1` iterated, for every real seed. -/

namespace S920UVSkeptic2

open PhysProof.Constructive

/-- One fixed block-spin map (not halving, not per-step). -/
noncomputable def B : BlockSpinTransformation 4 where
  blockFactor := 2
  blockFactor_pos := by norm_num
  effectiveCoupling := fun x => if 0 < x then x / (1 + x) else x - 1
  effectiveCoupling_pos := fun x hx => by
    show 0 < (if 0 < x then x / (1 + x) else x - 1)
    rw [if_pos hx]; positivity

theorem B_lt (y : ℝ) : B.effectiveCoupling y < y := by
  show (if 0 < y then y / (1 + y) else y - 1) < y
  split_ifs with h
  · rw [div_lt_iff₀ (by linarith)]; nlinarith
  · linarith

/-- The chain obtained by iterating `B` from seed `g`. -/
noncomputable def steps (g : ℝ) (k : ℕ) : RGStep 4 where
  blocking := B
  coupling_in := B.effectiveCoupling^[k] g
  coupling_out := B.effectiveCoupling^[k + 1] g
  flow := Function.iterate_succ_apply' _ _ _

/-- The inner existential for EVERY real seed, via one fixed map. -/
theorem inner_every (g : ℝ) :
    ∃ (rg_steps : ℕ → RGStep 4),
      (rg_steps 0).coupling_in = g ∧
      (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
      ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in :=
  ⟨steps g, rfl, fun _ => rfl, fun k => by
    show B.effectiveCoupling^[k + 1] g < B.effectiveCoupling^[k] g
    rw [Function.iterate_succ_apply']
    exact B_lt _⟩

/-- Mechanically extracted live statement (name changed only); binders unused. -/
theorem uv_copy (N : ℕ) (_hN : 2 ≤ N)
    (_bsp : BalabanStructuralPackage 4 N) :
    ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in := by
  exact ⟨1, one_pos, fun g _ _ => inner_every g⟩

/-- The copy has the live declaration's type, definitionally (both directions). -/
theorem copy_type_eq :
    type_of% @uv_copy = type_of% @PhysProof.Constructive.uv_stability := rfl

theorem uv_stability_as_stated_skeptic2 :
    type_of% @PhysProof.Constructive.uv_stability := @uv_copy

/-- Exact characterisation, restated independently: live type ↔ True. -/
theorem live_iff_true : (type_of% @PhysProof.Constructive.uv_stability) ↔ True :=
  ⟨fun _ => trivial, fun _ => @uv_copy⟩

/-- Positivity preservation is the only RGStep-level constraint: any chain's coupling
sequence preserves positivity (forward direction, independent proof). -/
theorem chain_preserves_pos (rs : ℕ → RGStep 4)
    (hchain : ∀ k, (rs (k + 1)).coupling_in = (rs k).coupling_out) (k : ℕ)
    (hk : 0 < (rs k).coupling_in) : 0 < (rs (k + 1)).coupling_in := by
  rw [hchain k, (rs k).flow]; exact (rs k).blocking.effectiveCoupling_pos _ hk

end S920UVSkeptic2

#print PhysProof.Constructive.uv_stability
#print PhysProof.Constructive.RGStep
#print PhysProof.Constructive.BlockSpinTransformation
#print PhysProof.Constructive.BalabanStructuralPackage
#print axioms S920UVSkeptic2.B_lt
#print axioms S920UVSkeptic2.inner_every
#print axioms S920UVSkeptic2.uv_copy
#print axioms S920UVSkeptic2.copy_type_eq
#print axioms S920UVSkeptic2.uv_stability_as_stated_skeptic2
#print axioms S920UVSkeptic2.live_iff_true
#print axioms S920UVSkeptic2.chain_preserves_pos
#print axioms PhysProof.Constructive.uv_stability
