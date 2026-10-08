import PhysProof.Foundations.Pregeometry.CausalSet
import Mathlib.Order.Interval.Finset.Fin
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Data.Int.Interval

set_option autoImplicit false

open PhysProof.Pregeometry

/-! s920 structure census — CausalSet, probe 1: shape, two distinct inhabitants on one
carrier, and "a CausalSet instance is determined by its order". -/

#print CausalSet
#check @CausalSet.toPartialOrder
#check @CausalSet.toLocallyFiniteOrder
#check @CausalSet.countable

namespace S920CausalSetCensus

/-- The discrete (antichain) partial order: `x ≤ y ↔ x = y`. -/
@[reducible] def discretePO (α : Type) : PartialOrder α where
  le := (· = ·)
  le_refl := fun _ => rfl
  le_trans := fun _ _ _ h₁ h₂ => h₁.trans h₂
  le_antisymm := fun _ _ h _ => h

/-- Local finiteness of the discrete order: `[a,b] = {a}` if `a = b`, else `∅`. -/
@[reducible] def discreteLFO (α : Type) [DecidableEq α] :
    @LocallyFiniteOrder α (discretePO α).toPreorder :=
  @LocallyFiniteOrder.ofIcc α (discretePO α) _ (fun a b => if a = b then {a} else ∅) (by
    intro a b x
    change x ∈ (if a = b then ({a} : Finset α) else ∅) ↔ a = x ∧ x = b
    by_cases h : a = b
    · subst h
      rw [if_pos rfl, Finset.mem_singleton]
      exact ⟨fun hx => ⟨hx.symm, hx⟩, fun hx => hx.2⟩
    · rw [if_neg h]
      simp only [Finset.notMem_empty, false_iff]
      rintro ⟨rfl, rfl⟩
      exact h rfl)

/-- Antichain causal set on any countable type with decidable equality. -/
@[reducible] def antichainCausalSet (α : Type) [DecidableEq α] [Countable α] : CausalSet α where
  toPartialOrder := discretePO α
  toLocallyFiniteOrder := discreteLFO α
  countable := inferInstance

/-- Two-element chain: `Fin 2` with its canonical order. -/
@[reducible] def chain2 : CausalSet (Fin 2) where
  toPartialOrder := inferInstance
  toLocallyFiniteOrder := inferInstance
  countable := inferInstance

/-- Two-element antichain on the same carrier. -/
@[reducible] def anti2 : CausalSet (Fin 2) := antichainCausalSet (Fin 2)

/-- (Q4) The two inhabitants disagree on the causal relation itself. -/
theorem chain2_le : @LE.le (Fin 2) (@Preorder.toLE _ (@PartialOrder.toPreorder _
    (@CausalSet.toPartialOrder _ chain2))) 0 1 := by
  show (0 : Fin 2) ≤ 1
  decide

theorem anti2_not_le : ¬ @LE.le (Fin 2) (@Preorder.toLE _ (@PartialOrder.toPreorder _
    (@CausalSet.toPartialOrder _ anti2))) 0 1 := by
  show ¬ ((0 : Fin 2) = 1)
  decide

/-- (Q2 refuted) `CausalSet (Fin 2)` has at least two distinct inhabitants. -/
theorem chain2_ne_anti2 : chain2 ≠ anti2 := by
  intro h
  apply anti2_not_le
  rw [← h]
  exact chain2_le

theorem not_subsingleton_causalSet_fin2 : ¬ Subsingleton (CausalSet (Fin 2)) := by
  intro hs
  exact chain2_ne_anti2 (Subsingleton.elim _ _)

/-- (Q4) The library's own `causalVolume` separates them: 2 vs 0 on the pair (0,1). -/
theorem chain2_causalVolume : @causalVolume (Fin 2) chain2 0 1 = 2 := by
  unfold causalVolume causalInterval
  rfl

theorem anti2_causalVolume : @causalVolume (Fin 2) anti2 0 1 = 0 := by
  unfold causalVolume causalInterval
  rfl

/-- (Q4) and the library's `IsLink`: (0,1) is a link in the chain, not in the antichain. -/
theorem chain2_isLink : @IsLink (Fin 2) chain2 0 1 :=
  ⟨by show (0 : Fin 2) < 1; decide, chain2_causalVolume⟩

theorem anti2_not_isLink : ¬ @IsLink (Fin 2) anti2 0 1 := by
  intro h
  have := h.2
  have h0 : (@causalInterval (Fin 2) anti2 0 1).card = 0 := anti2_causalVolume
  omega

/-- (Q2 structure) A `CausalSet` instance is *determined by its order*: the
`LocallyFiniteOrder` data carries no freedom beyond `≤`, and `countable` is a Prop.
So `CausalSet C` is exactly {locally finite partial orders on C} when `C` is countable. -/
theorem causalSet_eq_of_le_iff {C : Type} (a b : CausalSet C)
    (h : ∀ x y : C,
      @LE.le C (@Preorder.toLE C (@PartialOrder.toPreorder C a.toPartialOrder)) x y ↔
      @LE.le C (@Preorder.toLE C (@PartialOrder.toPreorder C b.toPartialOrder)) x y) :
    a = b := by
  obtain @⟨pa, la, ca⟩ := a
  obtain @⟨pb, lb, cb⟩ := b
  have hp : pa = pb := PartialOrder.ext h
  subst hp
  have hl : la = lb := Subsingleton.elim _ _
  subst hl
  rfl

/-- A physically meaningful infinite inhabitant: the (1+1)-d light-cone lattice
`ℤ × ℤ` (u = t+x, v = t-x) with the product (causal) order. -/
@[reducible] noncomputable def lightcone2d : CausalSet (ℤ × ℤ) where
  toPartialOrder := inferInstance
  toLocallyFiniteOrder := inferInstance
  countable := inferInstance

/-- Its Alexandrov interval [(0,0),(1,1)] is a causal diamond of 4 elements
(= discrete 2-volume (1+1)(1+1)). -/
theorem lightcone2d_diamond : @causalVolume (ℤ × ℤ) lightcone2d (0, 0) (1, 1) = 4 := by
  unfold causalVolume causalInterval
  decide

/-- And it has a spacelike pair: (1,0), (0,1) are unrelated. -/
theorem lightcone2d_spacelike :
    ¬ @LE.le (ℤ × ℤ) (@Preorder.toLE _ (@PartialOrder.toPreorder _
        (@CausalSet.toPartialOrder _ lightcone2d))) (1, 0) (0, 1) ∧
    ¬ @LE.le (ℤ × ℤ) (@Preorder.toLE _ (@PartialOrder.toPreorder _
        (@CausalSet.toPartialOrder _ lightcone2d))) (0, 1) (1, 0) := by
  constructor
  · show ¬ ((1, 0) : ℤ × ℤ) ≤ (0, 1)
    simp [Prod.le_def]
  · show ¬ ((0, 1) : ℤ × ℤ) ≤ (1, 0)
    simp [Prod.le_def]

end S920CausalSetCensus

#print axioms S920CausalSetCensus.chain2_ne_anti2
#print axioms S920CausalSetCensus.not_subsingleton_causalSet_fin2
#print axioms S920CausalSetCensus.chain2_causalVolume
#print axioms S920CausalSetCensus.anti2_causalVolume
#print axioms S920CausalSetCensus.chain2_isLink
#print axioms S920CausalSetCensus.anti2_not_isLink
#print axioms S920CausalSetCensus.causalSet_eq_of_le_iff
#print axioms S920CausalSetCensus.lightcone2d_diamond
#print axioms S920CausalSetCensus.lightcone2d_spacelike
