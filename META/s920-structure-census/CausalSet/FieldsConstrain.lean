import PhysProof.Foundations.Pregeometry.CausalSet
import Mathlib.Order.Interval.Set.Infinite
import Mathlib.Analysis.Real.Cardinality
import Mathlib.Order.Interval.Finset.Nat

set_option autoImplicit false

open PhysProof.Pregeometry

/-! s920 structure census — CausalSet, probe 2: each advertised field constrains.
* uninhabited exactly where physics says it should be (uncountable carriers);
* local finiteness excludes the dense order on ℚ (a countable partial order that is a
  "continuum", not a causal set);
* countability is independent of local finiteness (ℝ with the discrete order is a locally
  finite partial order, yet carries no CausalSet). -/

namespace S920CausalSetCensus2

/-- (Q1) No causal set on an uncountable carrier: `countable` is a real field. -/
theorem no_causalSet_real : IsEmpty (CausalSet ℝ) :=
  ⟨fun inst => Cardinal.not_countable_real (@Set.countable_univ ℝ inst.countable)⟩

theorem no_causalSet_of_uncountable (α : Type) [Uncountable α] : IsEmpty (CausalSet α) :=
  ⟨fun inst => (not_uncountable_iff.mpr inst.countable) inferInstance⟩

/-- Discrete order (as in probe 1). -/
@[reducible] def discretePO (α : Type) : PartialOrder α where
  le := (· = ·)
  le_refl := fun _ => rfl
  le_trans := fun _ _ _ h₁ h₂ => h₁.trans h₂
  le_antisymm := fun _ _ h _ => h

@[reducible] noncomputable def discreteLFO (α : Type) :
    @LocallyFiniteOrder α (discretePO α).toPreorder := by
  classical
  exact @LocallyFiniteOrder.ofIcc α (discretePO α) _ (fun a b => if a = b then {a} else ∅) (by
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

/-- (Q3: countability not redundant) ℝ carries a locally finite partial order, so the
first two parents of `CausalSet` are satisfiable on ℝ; only `countable` excludes it. -/
theorem real_has_locallyFinite_partialOrder :
    ∃ P : PartialOrder ℝ, Nonempty (@LocallyFiniteOrder ℝ P.toPreorder) :=
  ⟨discretePO ℝ, ⟨discreteLFO ℝ⟩⟩

/-- (Q3: local finiteness not content-free) No CausalSet on ℚ has ℚ's standard order —
ℚ is countable and partially ordered but its interval [0,1] is infinite. -/
theorem no_causalSet_rat_standard :
    ¬ ∃ inst : CausalSet ℚ, ∀ a b : ℚ,
      @LE.le ℚ (@Preorder.toLE ℚ (@PartialOrder.toPreorder ℚ inst.toPartialOrder)) a b ↔ a ≤ b := by
  rintro ⟨inst, h⟩
  let s : Finset ℚ :=
    @Finset.Icc ℚ (@PartialOrder.toPreorder ℚ inst.toPartialOrder) inst.toLocallyFiniteOrder 0 1
  have hs : (s : Set ℚ) = Set.Icc (0 : ℚ) 1 := by
    ext q
    rw [Finset.mem_coe, Set.mem_Icc,
      @Finset.mem_Icc ℚ (@PartialOrder.toPreorder ℚ inst.toPartialOrder) inst.toLocallyFiniteOrder,
      h, h]
  have hinf : (Set.Icc (0 : ℚ) 1).Infinite := Set.Icc_infinite (by norm_num)
  rw [← hs] at hinf
  exact hinf s.finite_toSet

/-- Control: ℚ with the discrete order IS a causal set (so the failure above is about
the dense order, not the carrier). -/
@[reducible] noncomputable def ratDiscrete : CausalSet ℚ where
  toPartialOrder := discretePO ℚ
  toLocallyFiniteOrder := discreteLFO ℚ
  countable := inferInstance

/-- (Q3: antisymmetry not content-free) A 2-cycle preorder (closed causal loop
`0 ≤ 1 ≤ 0`, `0 ≠ 1`) is not the order of any CausalSet. -/
theorem no_causalSet_with_two_cycle (C : Type) (inst : CausalSet C) (x y : C) (hxy : x ≠ y)
    (h1 : @LE.le C (@Preorder.toLE C (@PartialOrder.toPreorder C inst.toPartialOrder)) x y)
    (h2 : @LE.le C (@Preorder.toLE C (@PartialOrder.toPreorder C inst.toPartialOrder)) y x) :
    False :=
  hxy (@le_antisymm C inst.toPartialOrder x y h1 h2)

end S920CausalSetCensus2

#print axioms S920CausalSetCensus2.no_causalSet_real
#print axioms S920CausalSetCensus2.no_causalSet_of_uncountable
#print axioms S920CausalSetCensus2.real_has_locallyFinite_partialOrder
#print axioms S920CausalSetCensus2.no_causalSet_rat_standard
#print axioms S920CausalSetCensus2.ratDiscrete
#print axioms S920CausalSetCensus2.no_causalSet_with_two_cycle
