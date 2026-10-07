import PhysProof.Physics.QFT.Constructive.RenormalizationGroup
import PhysProof.Physics.QFT.Constructive.RenormalizationGroupStatementAudit

set_option autoImplicit false

/-! s920 wall re-verify: `PhysProof.Constructive.uv_stability`.

Goals:
* (A) transcribe the LIVE type exactly (checked by `rfl` against `type_of%`);
* (B) prove the live type sorry-free, twice (self-contained, and via the s852 audit term);
* (C) exact characterisation: live statement ↔ True;
* (D) sharper: the `RGStep 4` chain existential ↔ "a strictly decreasing real sequence from g
      that preserves positivity" — the RGStep/BlockSpin layer contributes ONLY positivity
      preservation, and that existential holds for EVERY real g (so `g₀` and `0 < g < g₀`
      are slack too);
* (E) the hypotheses are opaque (not closable by automation) — and unused;
* (F) a pinned (rung-3 shaped) variant over a FIXED map is falsifiable: false for `id`,
      true for halving — so pinning, not more numeric clauses, is what gives the statement
      content; and the map must be a DEFINED Wilson-action map, not an ∃. -/

namespace S920UV

open PhysProof.Constructive

/-- The conclusion of `uv_stability`, verbatim. -/
def UVConcl : Prop :=
  ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in

/-- (A) The live type is exactly `∀ N, 2 ≤ N → BalabanStructuralPackage 4 N → UVConcl`,
and `UVConcl` mentions neither `N` nor the package (it is a closed `Prop`). -/
theorem live_type_transcribed :
    (type_of% @PhysProof.Constructive.uv_stability) =
      (∀ (N : ℕ) (_hN : 2 ≤ N) (_bsp : BalabanStructuralPackage 4 N), UVConcl) := rfl

/-- The inner existential at a fixed seed `g`. -/
def Inner (g : ℝ) : Prop :=
  ∃ (rg_steps : ℕ → RGStep 4),
    (rg_steps 0).coupling_in = g ∧
    (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
    ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in

/-- The bare-real-sequence form the inner existential reduces to. -/
def SeqForm (g : ℝ) : Prop :=
  ∃ s : ℕ → ℝ, s 0 = g ∧ (∀ k, s (k + 1) < s k) ∧ (∀ k, 0 < s k → 0 < s (k + 1))

/-- Any positivity-preserving real sequence is an `RGStep 4` chain: step `k` gets its own
block-spin map that sends `s k ↦ s (k+1)` and fixes everything else. -/
noncomputable def seqStep (s : ℕ → ℝ) (hpos : ∀ k, 0 < s k → 0 < s (k + 1)) (k : ℕ) :
    RGStep 4 where
  blocking :=
    { blockFactor := 1
      blockFactor_pos := Nat.one_pos
      effectiveCoupling := fun x => if x = s k then s (k + 1) else x
      effectiveCoupling_pos := fun x hx => by
        show 0 < (if x = s k then s (k + 1) else x)
        split_ifs with h
        · exact hpos k (by rw [← h]; exact hx)
        · exact hx }
  coupling_in := s k
  coupling_out := s (k + 1)
  flow := by
    show s (k + 1) = if s k = s k then s (k + 1) else s k
    rw [if_pos rfl]

/-- (D) Exact reduction of the RGStep layer. -/
theorem inner_iff_seqForm (g : ℝ) : Inner g ↔ SeqForm g := by
  constructor
  · rintro ⟨rs, h0, hchain, hdec⟩
    refine ⟨fun k => (rs k).coupling_in, h0, fun k => ?_, fun k hk => ?_⟩
    · show (rs (k + 1)).coupling_in < (rs k).coupling_in
      rw [hchain k]; exact hdec k
    · show 0 < (rs (k + 1)).coupling_in
      rw [hchain k, (rs k).flow]
      exact (rs k).blocking.effectiveCoupling_pos _ hk
  · rintro ⟨s, h0, hdec, hpos⟩
    exact ⟨seqStep s hpos, h0, fun k => rfl, fun k => hdec k⟩

/-- (D) The sequence form holds for EVERY real seed. -/
theorem seqForm_all (g : ℝ) : SeqForm g := by
  by_cases hg : 0 < g
  · refine ⟨fun k => g / 2 ^ k, by simp, fun k => ?_, fun k _ => ?_⟩
    · have hp : 0 < g / 2 ^ k := by positivity
      show g / 2 ^ (k + 1) < g / 2 ^ k
      calc g / 2 ^ (k + 1) = (g / 2 ^ k) / 2 := by rw [pow_succ]; ring
        _ < g / 2 ^ k := half_lt_self hp
    · show 0 < g / 2 ^ (k + 1)
      positivity
  · have hg : g ≤ 0 := not_lt.mp hg
    refine ⟨fun k => g - k, by simp, fun k => ?_, fun k hk => ?_⟩
    · show g - ((k + 1 : ℕ) : ℝ) < g - (k : ℝ)
      push_cast; linarith
    · have hk' : 0 < g - (k : ℝ) := hk
      have hk0 : (0 : ℝ) ≤ k := Nat.cast_nonneg k
      exact absurd hk' (by linarith)

/-- (D) The inner existential holds for every real `g` — the `0 < g < g₀` window is slack. -/
theorem inner_all (g : ℝ) : Inner g := (inner_iff_seqForm g).2 (seqForm_all g)

/-- (C) Exact characterisation of the conclusion. -/
theorem uv_concl_iff_true : UVConcl ↔ True :=
  ⟨fun _ => trivial, fun _ => ⟨1, one_pos, fun g _ _ => inner_all g⟩⟩

/-- (C) Exact characterisation of the full live statement. -/
theorem uv_live_iff_true :
    (∀ (N : ℕ) (_hN : 2 ≤ N) (_bsp : BalabanStructuralPackage 4 N), UVConcl) ↔ True :=
  ⟨fun _ => trivial, fun _ _ _ _ => uv_concl_iff_true.2 trivial⟩

/-- (B) The live statement, proved sorry-free, self-contained (hypotheses unused). -/
theorem uv_stability_provable_as_stated :
    type_of% @PhysProof.Constructive.uv_stability :=
  fun _ _ _ => uv_concl_iff_true.2 trivial

/-- (B) Same, via the s852 audit's gaming term (re-confirms the registered witness). -/
theorem uv_stability_provable_via_audit :
    type_of% @PhysProof.Constructive.uv_stability :=
  fun _ _ _ => RenormalizationGroupStatementAudit.uv_stability_conclusion_is_gameable

/-! (E) The package fields are opaque: automation cannot inhabit them. -/
#print BalabanPolymerRepresentation
#print BalabanOscillationBound
#print BalabanLargeFieldSuppression

example : True := by
  fail_if_success
    (have _h : BalabanPolymerRepresentation 4 2 := by
      first | trivial | rfl | decide | simp | exact ⟨⟩)
  fail_if_success
    (have _h : BalabanOscillationBound 4 2 := by
      first | trivial | rfl | decide | simp | exact ⟨⟩)
  fail_if_success
    (have _h : BalabanLargeFieldSuppression 4 2 := by
      first | trivial | rfl | decide | simp | exact ⟨⟩)
  trivial

/-! (F) A pinned variant over a FIXED map is falsifiable. -/

/-- The rung-3 shape: the flow is the iterate of ONE given map; nothing is ∃-quantified. -/
def Pinned (B : BlockSpinTransformation 4) : Prop :=
  ∃ g₀ : ℝ, 0 < g₀ ∧ ∀ g, 0 < g → g < g₀ →
    ∀ k : ℕ, B.effectiveCoupling^[k + 1] g < B.effectiveCoupling^[k] g

/-- The identity block-spin map (satisfies every `BlockSpinTransformation` law). -/
def idBlockSpin : BlockSpinTransformation 4 where
  blockFactor := 1
  blockFactor_pos := Nat.one_pos
  effectiveCoupling := id
  effectiveCoupling_pos := fun _ h => h

theorem pinned_id_false : ¬ Pinned idBlockSpin := by
  rintro ⟨g₀, hg₀, h⟩
  have := h (g₀ / 2) (by positivity) (by linarith) 0
  simp [idBlockSpin] at this

theorem halving_iter (g : ℝ) (k : ℕ) :
    (RenormalizationGroupStatementAudit.halvingBlockSpin.effectiveCoupling)^[k] g
      = g / 2 ^ k := by
  induction k with
  | zero => simp
  | succ n ih =>
    rw [Function.iterate_succ_apply', ih]
    show g / 2 ^ n / 2 = g / 2 ^ (n + 1)
    rw [pow_succ]; ring

theorem pinned_halving_true :
    Pinned RenormalizationGroupStatementAudit.halvingBlockSpin := by
  refine ⟨1, one_pos, fun g hg _ k => ?_⟩
  rw [halving_iter, halving_iter]
  have hp : 0 < g / 2 ^ k := by positivity
  calc g / 2 ^ (k + 1) = (g / 2 ^ k) / 2 := by rw [pow_succ]; ring
    _ < g / 2 ^ k := half_lt_self hp

/-- So `∃ B, Pinned B` is again trivially true: the map must be a DEFINED object. -/
theorem exists_pinned : ∃ B : BlockSpinTransformation 4, Pinned B :=
  ⟨_, pinned_halving_true⟩

end S920UV

#print axioms S920UV.live_type_transcribed
#print axioms S920UV.inner_iff_seqForm
#print axioms S920UV.seqForm_all
#print axioms S920UV.inner_all
#print axioms S920UV.uv_concl_iff_true
#print axioms S920UV.uv_live_iff_true
#print axioms S920UV.uv_stability_provable_as_stated
#print axioms S920UV.uv_stability_provable_via_audit
#print axioms S920UV.pinned_id_false
#print axioms S920UV.halving_iter
#print axioms S920UV.pinned_halving_true
#print axioms S920UV.exists_pinned
#print axioms PhysProof.Constructive.uv_stability
