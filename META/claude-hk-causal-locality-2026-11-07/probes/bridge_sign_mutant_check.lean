import PhysProof.Physics.QFT.Axioms.CausalMixin
set_option autoImplicit false

/-! check_bridge_controls (2026-11-07, adversarial reviewer probe; NOT a library file).
Independent re-proof of the proposed bridge (no push_neg), plus the controls the
proposal lacks: timelike pair (range-disjoint but not causally separated), null pair
(convention boundary), and a sign mutant (>= 0) under which the iff FAILS. -/

open PhysProof

namespace HKBridgeReview

theorem spacelikeSeparated_iff_lorentz (x y : MinkowskiSpace) :
    SpacelikeSeparated x y ↔ 0 < lorentzInner (x - y) (x - y) := by
  have hc : lorentzInner (y - x) (y - x) = lorentzInner (x - y) (x - y) :=
    (lorentzInner_sub_self_comm x y).symm
  constructor
  · rintro ⟨h1, h2⟩
    refine lt_of_not_ge fun hle => ?_
    rcases le_total (x 0) (y 0) with h | h
    · exact h1 (show MinkowskiPrecedes x y from ⟨h, hc ▸ hle⟩)
    · exact h2 (show MinkowskiPrecedes y x from ⟨h, hle⟩)
  · intro h
    exact ⟨fun hp => absurd (show MinkowskiPrecedes x y from hp).2 (not_le.2 (hc ▸ h)),
           fun hp => absurd (show MinkowskiPrecedes y x from hp).2 (not_le.2 h)⟩

theorem subset_causalComplement_iff (O₁ O₂ : Set MinkowskiSpace) :
    O₂ ⊆ causalComplement O₁ ↔ SpacelikeSeparatedRegions O₁ O₂ := by
  constructor
  · intro h y hy x hx
    exact spacelikeSeparated_symm ((spacelikeSeparated_iff_lorentz x y).2 (h hx y hy))
  · intro h x hx y hy
    exact (spacelikeSeparated_iff_lorentz x y).1 (spacelikeSeparated_symm (h y hy x hx))

/-- Control 1 (timelike pair): range-disjoint ({0} ∩ {e₀} = ∅) yet NOT in the causal
complement — so the bridged relation is not LCQFT.SpacelikeSeparated in disguise. -/
theorem timelike_pair_disjoint_but_not_complement :
    Disjoint ({0} : Set MinkowskiSpace) {![1, 0, 0, 0]} ∧
    ¬ ({![1, 0, 0, 0]} : Set MinkowskiSpace) ⊆ causalComplement {0} := by
  refine ⟨?_, ?_⟩
  · rw [Set.disjoint_singleton]
    intro h; have := congrFun h 0; simp at this
  · intro h
    have := h (Set.mem_singleton _) 0 (Set.mem_singleton _)
    rw [lorentzInner_apply] at this
    norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
      Matrix.head_cons] at this

/-- Control 2 (null pair): the lightlike pair is on NEITHER side — the strict `> 0` of
causalComplement and the closed `≤ 0` of MinkowskiPrecedes agree on the light cone. -/
theorem null_pair_neither :
    ¬ ({![1, 1, 0, 0]} : Set MinkowskiSpace) ⊆ causalComplement {0} ∧
    ¬ SpacelikeSeparatedRegions ({0} : Set MinkowskiSpace) {![1, 1, 0, 0]} := by
  have hq : lorentzInner (![1, 1, 0, 0] - 0 : MinkowskiSpace) (![1, 1, 0, 0] - 0) = 0 := by
    rw [lorentzInner_apply]
    norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons, Matrix.head_cons]
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have := h (Set.mem_singleton _) 0 (Set.mem_singleton _)
    rw [hq] at this; exact lt_irrefl _ this
  · have hs := h 0 (Set.mem_singleton _) ![1, 1, 0, 0] (Set.mem_singleton _)
    have := (spacelikeSeparated_iff_lorentz _ _).1 hs
    rw [lorentzInner_sub_self_comm, hq] at this; exact lt_irrefl _ this

/-- Mutant (sign convention load-bearing): with `≥ 0` in place of `> 0`, the null pair
enters the "complement" while SpacelikeSeparatedRegions still fails, so the iff dies. -/
def causalComplementMutant (O : Set MinkowskiSpace) : Set MinkowskiSpace :=
  { x | ∀ y ∈ O, lorentzInner (x - y) (x - y) ≥ 0 }

theorem mutant_breaks_bridge :
    ¬ ∀ O₁ O₂ : Set MinkowskiSpace,
      (O₂ ⊆ causalComplementMutant O₁ ↔ SpacelikeSeparatedRegions O₁ O₂) := by
  intro hall
  have hin : ({![1, 1, 0, 0]} : Set MinkowskiSpace) ⊆ causalComplementMutant {0} := by
    intro x hx y hy
    rw [Set.mem_singleton_iff] at hx hy; subst hx; subst hy
    rw [lorentzInner_apply]
    norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons, Matrix.head_cons]
  exact null_pair_neither.2 ((hall _ _).1 hin)

/-- HK-shape non-vacuity on the standard double cones (for `0 < a`), transported from
HaagKastler.lean's proved separation. (Comment corrected after the run; proof unchanged.) -/
theorem doubleCones_spacelike {a : ℝ} (ha : 0 < a) :
    (rightDoubleCone a).Nonempty ∧ (leftDoubleCone a).Nonempty ∧
    SpacelikeSeparatedRegions (rightDoubleCone a) (leftDoubleCone a) := by
  obtain ⟨h1, h2, h3, -⟩ := rightDoubleCone_leftDoubleCone_causalCompletion_separated ha
  exact ⟨h1, h2, (subset_causalComplement_iff _ _).1 h3⟩

end HKBridgeReview

#print axioms HKBridgeReview.spacelikeSeparated_iff_lorentz
#print axioms HKBridgeReview.subset_causalComplement_iff
#print axioms HKBridgeReview.timelike_pair_disjoint_but_not_complement
#print axioms HKBridgeReview.null_pair_neither
#print axioms HKBridgeReview.mutant_breaks_bridge
#print axioms HKBridgeReview.doubleCones_spacelike
