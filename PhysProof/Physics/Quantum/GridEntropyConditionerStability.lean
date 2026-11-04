import PhysProof.Physics.Quantum.GridEntropyConditional

/-!
# Conditioner changes cost at most twice the changed singleton entropies

For a fixed normalized pure grid vector and arbitrary overlapping regions A, B,
changing C to C' in the four-entropy conditional mutual information expression
costs at most twice the sum of the singleton entropies on C ∆ C', hence at most
2 |C ∆ C'| log q. A single insertion has four membership cases. When the new
site is outside both A and B, conditional-entropy monotonicity gives two
oppositely signed increments; their sum stays within the same
two-singleton bound rather than paying four singleton entropies. Finite insertion induction and
comparison through C ∩ C' then give the general bound.

No disjointness or positive-q premise is assumed. This does not assert that
conditional mutual information is nonnegative for arbitrary overlaps. The
actual Bell state attains the coefficient two and refutes replacing the sum
of singleton entropies by the entropy of the whole changed region. These are
fixed-state region bounds, not state-continuity, circuit or ground-state claims.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators symmDiff
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

private abbrev cmiExpr (Ω : State L q) (A B C : Finset (Vertex L)) : ℝ :=
  vonNeumannEntropy Ω (A ∪ C) + vonNeumannEntropy Ω (B ∪ C) -
    vonNeumannEntropy Ω (A ∪ B ∪ C) - vonNeumannEntropy Ω C

private abbrev increment (Ω : State L q) (x : Vertex L) (R : Finset (Vertex L)) : ℝ :=
  vonNeumannEntropy Ω (insert x R) - vonNeumannEntropy Ω R

private theorem increment_abs (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (x : Vertex L) (R : Finset (Vertex L)) (hx : x ∉ R) :
    |increment Ω x R| ≤ vonNeumannEntropy Ω {x} := by
  have hd : Disjoint ({x} : Finset (Vertex L)) R := by simpa using hx
  simpa only [Finset.singleton_union, Finset.sdiff_eq_self_of_disjoint hd] using
    abs_vonNeumannEntropy_conditional_le_sdiff Ω hΩ {x} R

private theorem increment_antitone (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (x : Vertex L) (R T : Finset (Vertex L)) (hRT : R ⊆ T) (hx : x ∉ T) :
    increment Ω x T ≤ increment Ω x R := by
  have hi : ({x} : Finset (Vertex L)) ∩ T ⊆ R := by
    intro v hv
    have he := Finset.mem_singleton.mp (Finset.mem_inter.mp hv).1
    subst v
    exact False.elim (hx (Finset.mem_inter.mp hv).2)
  simpa only [Finset.singleton_union] using
    vonNeumannEntropy_conditional_antitone Ω hΩ {x} R T hRT hi

private theorem increment_zero (Ω : State L q) (x : Vertex L)
    (R : Finset (Vertex L)) (hx : x ∈ R) : increment Ω x R = 0 := by
  simp only [increment, Finset.insert_eq_of_mem hx, sub_self]

private theorem cmi_insert (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C : Finset (Vertex L)) (x : Vertex L) (hxC : x ∉ C) :
    |cmiExpr Ω A B (insert x C) - cmiExpr Ω A B C| ≤
      2 * vonNeumannEntropy Ω {x} := by
  have hd : cmiExpr Ω A B (insert x C) - cmiExpr Ω A B C =
      increment Ω x (A ∪ C) + increment Ω x (B ∪ C) -
        increment Ω x C - increment Ω x (A ∪ B ∪ C) := by
    simp only [cmiExpr, increment, Finset.union_insert]
    ring
  rw [hd, abs_le]
  have hC := abs_le.mp (increment_abs Ω hΩ x C hxC)
  have hn := vonNeumannEntropy_nonneg Ω hΩ ({x} : Finset (Vertex L))
  by_cases hxA : x ∈ A
  · have hAC := increment_zero Ω x (A ∪ C) (Finset.mem_union_left _ hxA)
    have hABC := increment_zero Ω x (A ∪ B ∪ C)
      (Finset.mem_union_left _ (Finset.mem_union_left _ hxA))
    by_cases hxB : x ∈ B
    · have hBC := increment_zero Ω x (B ∪ C) (Finset.mem_union_left _ hxB)
      constructor <;> linarith
    · have hBC := abs_le.mp (increment_abs Ω hΩ x (B ∪ C) (by simp [hxB, hxC]))
      constructor <;> linarith
  · by_cases hxB : x ∈ B
    · have hBC := increment_zero Ω x (B ∪ C) (Finset.mem_union_left _ hxB)
      have hABC := increment_zero Ω x (A ∪ B ∪ C)
        (Finset.mem_union_left _ (Finset.mem_union_right _ hxB))
      have hAC := abs_le.mp (increment_abs Ω hΩ x (A ∪ C) (by simp [hxA, hxC]))
      constructor <;> linarith
    · have hxAC : x ∉ A ∪ C := by simp [hxA, hxC]
      have hxBC : x ∉ B ∪ C := by simp [hxB, hxC]
      have hxABC : x ∉ A ∪ B ∪ C := by simp [hxA, hxB, hxC]
      have hAC := abs_le.mp (increment_abs Ω hΩ x (A ∪ C) hxAC)
      have hBC := abs_le.mp (increment_abs Ω hΩ x (B ∪ C) hxBC)
      have hABC := abs_le.mp (increment_abs Ω hΩ x (A ∪ B ∪ C) hxABC)
      have hm₁ := increment_antitone Ω hΩ x C (A ∪ C) Finset.subset_union_right hxAC
      have hm₂ := increment_antitone Ω hΩ x (B ∪ C) (A ∪ B ∪ C)
        (by intro v hv; simpa only [Finset.mem_union] using
          (show (v ∈ A ∨ v ∈ B) ∨ v ∈ C from
            (Finset.mem_union.mp hv).elim (fun h => Or.inl (Or.inr h)) Or.inr)) hxABC
      constructor <;> linarith

private theorem cmi_add (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C T : Finset (Vertex L)) (hCT : Disjoint C T) :
    |cmiExpr Ω A B (C ∪ T) - cmiExpr Ω A B C| ≤
      2 * ∑ x ∈ T, vonNeumannEntropy Ω {x} := by
  classical
  induction T using Finset.induction_on with
  | empty => simp
  | @insert x T hx ih =>
    have hxC : x ∉ C := fun hc => Finset.disjoint_left.mp hCT hc (by simp)
    have hCT' : Disjoint C T := hCT.mono_right (Finset.subset_insert _ _)
    have hstep := cmi_insert Ω hΩ A B (C ∪ T) x (by simp [hxC, hx])
    have htri := abs_sub_le (cmiExpr Ω A B (insert x (C ∪ T)))
      (cmiExpr Ω A B (C ∪ T)) (cmiExpr Ω A B C)
    rw [Finset.union_insert, Finset.sum_insert hx]
    have ht := ih hCT'
    linarith

/-- Changing an arbitrary conditioner costs at most twice the singleton entropy
sum on its symmetric difference. All other regions may overlap freely. -/
theorem abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C C' : Finset (Vertex L)) :
    |(vonNeumannEntropy Ω (A ∪ C) + vonNeumannEntropy Ω (B ∪ C) -
        vonNeumannEntropy Ω (A ∪ B ∪ C) - vonNeumannEntropy Ω C) -
      (vonNeumannEntropy Ω (A ∪ C') + vonNeumannEntropy Ω (B ∪ C') -
        vonNeumannEntropy Ω (A ∪ B ∪ C') - vonNeumannEntropy Ω C')| ≤
      2 * ∑ x ∈ C ∆ C', vonNeumannEntropy Ω {x} := by
  classical
  have hleft := cmi_add Ω hΩ A B (C ∩ C') (C \ C')
    (Finset.disjoint_sdiff_inter C C').symm
  have hright := cmi_add Ω hΩ A B (C' ∩ C) (C' \ C)
    (Finset.disjoint_sdiff_inter C' C).symm
  have hu (R T : Finset (Vertex L)) : R ∩ T ∪ (R \ T) = R := by
    rw [Finset.union_comm, Finset.sdiff_union_inter]
  rw [hu] at hleft hright
  rw [Finset.inter_comm C' C] at hright
  have hdisj : Disjoint (C \ C') (C' \ C) := by
    apply Finset.disjoint_left.mpr
    intro x hx hy
    exact (Finset.mem_sdiff.mp hx).2 (Finset.mem_sdiff.mp hy).1
  rw [Finset.symmDiff_def, Finset.sum_union hdisj]
  have htri := abs_sub_le (cmiExpr Ω A B C) (cmiExpr Ω A B (C ∩ C')) (cmiExpr Ω A B C')
  rw [abs_sub_comm (cmiExpr Ω A B (C ∩ C')) (cmiExpr Ω A B C')] at htri
  change |cmiExpr Ω A B C - cmiExpr Ω A B C'| ≤ _
  linarith

/-- In particular the dimension coefficient is two, even with arbitrary overlaps. -/
theorem abs_vonNeumannEntropy_cmi_conditioner_sub_le_card
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C C' : Finset (Vertex L)) :
    |(vonNeumannEntropy Ω (A ∪ C) + vonNeumannEntropy Ω (B ∪ C) -
        vonNeumannEntropy Ω (A ∪ B ∪ C) - vonNeumannEntropy Ω C) -
      (vonNeumannEntropy Ω (A ∪ C') + vonNeumannEntropy Ω (B ∪ C') -
        vonNeumannEntropy Ω (A ∪ B ∪ C') - vonNeumannEntropy Ω C')| ≤
      2 * (C ∆ C').card * Real.log q := by
  have hs : (∑ x ∈ C ∆ C', vonNeumannEntropy Ω {x}) ≤
      (C ∆ C').card * Real.log q := by
    calc
      _ ≤ ∑ _x ∈ C ∆ C', Real.log q := Finset.sum_le_sum (fun x _ => by
        simpa using vonNeumannEntropy_le_volume Ω hΩ ({x} : Finset (Vertex L)))
      _ = _ := by simp
  have h := abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton Ω hΩ A B C C'
  linarith

-- A Bell endpoint added to the conditioner attains both bounds at 2 log 2.
example :
    let A : Finset (Vertex 2) := {(0, 1)}
    |cmiExpr bellGridState A Aᶜ ∅ - cmiExpr bellGridState A Aᶜ A| = 2 * Real.log 2 ∧
      2 * (∑ x ∈ (∅ : Finset (Vertex 2)) ∆ A,
        vonNeumannEntropy bellGridState {x}) = 2 * Real.log 2 ∧
      2 * ((∅ : Finset (Vertex 2)) ∆ A).card * Real.log 2 = 2 * Real.log 2 := by
  dsimp only
  have hp : 0 ≤ Real.log 2 := Real.log_natCast_nonneg 2
  simp [cmiExpr, Finset.symmDiff_def, Finset.union_comm,
    vonNeumannEntropy_empty _ bellGridState_norm, vonNeumannEntropy_univ _ bellGridState_norm,
    vonNeumannEntropy_compl _ bellGridState_norm, bellGridState_entropy,
    abs_of_nonneg (add_nonneg hp hp), two_mul]

-- The entire changed region can have zero entropy while CMI changes by 2 log 2.
example :
    let A : Finset (Vertex 2) := {(0, 1)}
    ¬ |cmiExpr bellGridState A Aᶜ ∅ - cmiExpr bellGridState A Aᶜ Finset.univ| ≤
      2 * vonNeumannEntropy bellGridState ((∅ : Finset (Vertex 2)) ∆ Finset.univ) := by
  dsimp only
  have hp : 0 < Real.log 2 := Real.log_pos (by norm_num)
  simp [cmiExpr, Finset.symmDiff_def, Finset.union_eq_right.mpr (Finset.subset_univ _),
    vonNeumannEntropy_empty _ bellGridState_norm, vonNeumannEntropy_univ _ bellGridState_norm,
    vonNeumannEntropy_compl _ bellGridState_norm, bellGridState_entropy]
  linarith

-- Overlap is allowed, and the underlying expression can genuinely be negative.
example : cmiExpr bellGridState Finset.univ Finset.univ {(0, 1)} = -Real.log 2 := by
  simp [cmiExpr, Finset.union_eq_left.mpr (Finset.subset_univ _),
    vonNeumannEntropy_univ _ bellGridState_norm, bellGridState_entropy]

-- An identical conditioner has exactly zero change for every vector.
example (Ω : State L q) (A B C : Finset (Vertex L)) :
    |cmiExpr Ω A B C - cmiExpr Ω A B C| = 0 := by simp

-- Actual product states have zero change for every choice of overlapping regions.
example (c : Configuration L q) (A B C C' : Finset (Vertex L)) :
    |cmiExpr (productGround c) A B C - cmiExpr (productGround c) A B C'| = 0 := by
  simp [cmiExpr]

#check abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton
#check abs_vonNeumannEntropy_cmi_conditioner_sub_le_card
assert_pure_kernel abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton
assert_pure_kernel abs_vonNeumannEntropy_cmi_conditioner_sub_le_card
#print axioms abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton
#print axioms abs_vonNeumannEntropy_cmi_conditioner_sub_le_card
end PhysProof.GridQuantumState
