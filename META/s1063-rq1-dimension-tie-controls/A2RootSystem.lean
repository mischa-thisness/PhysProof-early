import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Util.AssertPureKernel

/-!
# The A₂ root system in the project's `RootSystem` format (RQ-1 evidence)

**Status: META evidence, not in the build.** This file lives in
`META/s1063-rq1-dimension-tie-controls/`. It changes no in-tree statement, retires no axiom
and relabels nothing. It supplies the satisfiability half of the SU(3) control in
`DynkinDimensionTie.lean`, which informs the open owner decision
`s919-degenerate-restatement-queue`, item RQ-1.

**What is built.** `A2 : RootSystem (EuclideanSpace ℝ (Fin 2))`, the project's own structure
from `PhysProof/Algebra/LieGroup/CompactSimple.lean` (not Mathlib's `RootPairing`), with the
six roots `±a, ±b, ±(a + b)` for `a = (2, 0)` and `b = (-1, √3)` in the standard inner
product. Every root has `⟪α, α⟫ = 4`; the mixed products are `⟪a, b⟫ = -2`,
`⟪a, a + b⟫ = ⟪b, a + b⟫ = 2`. The coordinates use `√3` (an equal-length 120° pair in the
standard plane has no rational coordinates; classical, not proved here).

* `A2_irreducible`: `A2.IsIrreducible` in the project's sense (no split of the roots into two
  nonempty, mutually orthogonal parts). It holds because no two roots are orthogonal
  (`root_inner_ne_zero`, all 36 ordered pairs), so the orthogonality clause of any split
  already fails on one pair; the disjointness clause is not used.
* `rootSet_card`: six roots, which is `(A 2).dim - (A 2).rank = 8 - 2`.
* `hasDynkinType_A2`: `HasDynkinType G (.A 2 _)` for every `G` with a `CompactSimpleLieGroup`
  instance. Like the s919 A₁ witness, this is G-independent, because `HasDynkinType` never
  reads `G`. Its role is the existence half of `TiedSU 3 _ (.A 2 _)` in the main file.

**What is not claimed.** Nothing here relates `A2` to the Lie algebra of SU(3) (no Cartan
subalgebra, no root decomposition of `su(3)`). The `reduced` field is proved generically from
equal root lengths (`reduced_of_sq`: `c • α = β` with `⟪α,α⟫ = ⟪β,β⟫ = 4` forces `c = ±1`).
-/

noncomputable section
namespace PhysProof.S1063RQ1.A2Roots
open PhysProof

/-- The plane `ℝ²` with its standard inner product, `EuclideanSpace ℝ (Fin 2)`. -/
abbrev V := EuclideanSpace ℝ (Fin 2)

/-- `√3`, the second coordinate of `b`. -/
def s3 : ℝ := Real.sqrt 3
theorem s3_pos : 0 < s3 := Real.sqrt_pos.mpr (by norm_num)
theorem s3_mul : s3 * s3 = 3 := Real.mul_self_sqrt (by norm_num)

/-- The root `a = (2, 0)`. -/
def a : V := WithLp.toLp 2 ![2, 0]
/-- The root `b = (-1, √3)`, at 120° to `a`. -/
def b : V := WithLp.toLp 2 ![-1, s3]

theorem inner_aa : inner ℝ a a = 4 := by
  rw [a, EuclideanSpace.inner_toLp_toLp]; simp [dotProduct, Fin.sum_univ_two]; norm_num
theorem inner_bb : inner ℝ b b = 4 := by
  rw [b, EuclideanSpace.inner_toLp_toLp]; simp [dotProduct, Fin.sum_univ_two, s3_mul]; norm_num
theorem inner_ab : inner ℝ a b = -2 := by
  rw [a, b, EuclideanSpace.inner_toLp_toLp]; simp [dotProduct, Fin.sum_univ_two]
theorem inner_ba : inner ℝ b a = -2 := by
  rw [real_inner_comm]; exact inner_ab

/-- Every vector of `ℝ²` is an explicit combination of `a` and `b`. -/
theorem span_ab (v : V) : v = ((v 0 + v 1 / s3) / 2) • a + (v 1 / s3) • b := by
  have hs := s3_pos.ne'
  ext i
  fin_cases i
  · simp [a, b]
  · simp [a, b]; field_simp

/-- The six roots `±a, ±b, ±(a + b)`. -/
def rootSet : Finset V := {a, -a, b, -b, a + b, -(a + b)}

theorem mem_rootSet {v : V} :
    v ∈ rootSet ↔ v = a ∨ v = -a ∨ v = b ∨ v = -b ∨ v = a + b ∨ v = -(a + b) := by
  simp [rootSet]

theorem root_self {v : V} (hv : v ∈ rootSet) : inner ℝ v v = 4 := by
  rcases mem_rootSet.mp hv with rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [inner_add_left, inner_add_right, inner_neg_left, inner_neg_right,
      inner_aa, inner_ab, inner_ba, inner_bb] <;> norm_num

/-- No two roots are orthogonal (all 36 ordered pairs). -/
theorem root_inner_ne_zero {v w : V} (hv : v ∈ rootSet) (hw : w ∈ rootSet) :
    inner ℝ v w ≠ 0 := by
  rcases mem_rootSet.mp hv with rfl | rfl | rfl | rfl | rfl | rfl <;>
  rcases mem_rootSet.mp hw with rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [inner_add_left, inner_add_right, inner_neg_left, inner_neg_right,
      inner_aa, inner_ab, inner_ba, inner_bb] <;> norm_num

/-- Two roots of squared length 4 that are proportional differ by a sign. -/
theorem reduced_of_sq {v w : V} (hv : inner ℝ v v = 4) (hw : inner ℝ w w = 4) (c : ℝ)
    (h : c • v = w) : c = 1 ∨ c = -1 := by
  have hc : inner ℝ (c • v) (c • v) = c * c * 4 := by
    rw [real_inner_smul_left, real_inner_smul_right, hv]; ring
  rw [h, hw] at hc
  have hz : (c - 1) * (c + 1) = 0 := by nlinarith
  rcases mul_eq_zero.mp hz with h1 | h1
  · left; linarith
  · right; linarith

theorem reflection_mem {v w : V} (hv : v ∈ rootSet) (hw : w ∈ rootSet) :
    (w - (2 * inner ℝ w v / inner ℝ v v) • v) ∈ rootSet := by
  rw [mem_rootSet]
  rcases mem_rootSet.mp hv with rfl | rfl | rfl | rfl | rfl | rfl <;>
  rcases mem_rootSet.mp hw with rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [inner_add_left, inner_add_right, inner_neg_left, inner_neg_right,
      inner_aa, inner_ab, inner_ba, inner_bb] <;>
    first
      | (left; module)
      | (right; left; module)
      | (right; right; left; module)
      | (right; right; right; left; module)
      | (right; right; right; right; left; module)
      | (right; right; right; right; right; module)

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
theorem cartan_int {v w : V} (hv : v ∈ rootSet) (hw : w ∈ rootSet) :
    ∃ n : ℤ, (2 * inner ℝ w v / inner ℝ v v : ℝ) = n := by
  rcases mem_rootSet.mp hv with rfl | rfl | rfl | rfl | rfl | rfl <;>
  rcases mem_rootSet.mp hw with rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp only [inner_add_left, inner_add_right, inner_neg_left, inner_neg_right,
      inner_aa, inner_ab, inner_ba, inner_bb] <;>
    first
      | (refine ⟨2, ?_⟩; norm_num <;> fail)
      | (refine ⟨-2, ?_⟩; norm_num <;> fail)
      | (refine ⟨1, ?_⟩; norm_num <;> fail)
      | (refine ⟨-1, ?_⟩; norm_num <;> fail)


/-- The A₂ root system as a project `RootSystem` on `ℝ²`. -/
def A2 : RootSystem V where
  roots := rootSet
  roots_nonzero := by
    intro v hv h
    have := root_self hv
    rw [h, inner_zero_left] at this
    norm_num at this
  roots_span := by
    rw [eq_top_iff]
    intro v _
    rw [span_ab v]
    apply Submodule.add_mem
    · exact Submodule.smul_mem _ _ (Submodule.subset_span (by simp [rootSet]))
    · exact Submodule.smul_mem _ _ (Submodule.subset_span (by simp [rootSet]))
  reduced := by
    intro v hv c hc
    exact reduced_of_sq (root_self hv) (root_self hc) c rfl
  reflection_stable := fun _ hv _ hw => reflection_mem hv hw
  cartan_integers := fun _ hv _ hw => cartan_int hv hw

theorem A2_irreducible : A2.IsIrreducible := by
  rintro ⟨Φ₁, Φ₂, ⟨x, hx⟩, ⟨y, hy⟩, hU, -, hO⟩
  have hx' : x ∈ rootSet := by
    change x ∈ A2.roots; rw [← hU]; exact Finset.mem_union_left _ hx
  have hy' : y ∈ rootSet := by
    change y ∈ A2.roots; rw [← hU]; exact Finset.mem_union_right _ hy
  exact root_inner_ne_zero hx' hy' (hO x hx y hy)

theorem ne_of_pairing {x y : V}
    (h : ¬ (inner ℝ x a = inner ℝ y a ∧ inner ℝ x b = inner ℝ y b)) : x ≠ y := by
  rintro rfl
  exact h ⟨rfl, rfl⟩

/-- The six roots are pairwise distinct (their pairings with `a` and `b` differ). -/
theorem rootSet_card : rootSet.card = 6 := by
  rw [rootSet, Finset.card_insert_of_notMem, Finset.card_insert_of_notMem,
    Finset.card_insert_of_notMem, Finset.card_insert_of_notMem, Finset.card_pair]
  all_goals try simp only [Finset.mem_insert, Finset.mem_singleton, not_or]
  all_goals try repeat' apply And.intro
  all_goals
    apply ne_of_pairing
    simp only [inner_add_left, inner_neg_left, inner_aa, inner_ab, inner_ba, inner_bb]
    norm_num

/-- The A₂ root system inhabits `HasDynkinType G (A 2)` for every `G` (G-independent). -/
theorem hasDynkinType_A2 (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    HasDynkinType G (.A 2 (by norm_num)) :=
  ⟨A2, A2_irreducible, by simp [DynkinType.dim, DynkinType.rank, A2, rootSet_card]⟩


/-! ### Instantiations and guards -/

example : inner ℝ a (a + b) = 2 := by
  rw [inner_add_right, inner_aa, inner_ab]; norm_num
example : (a + b) ∈ A2.roots := by simp [A2, rootSet]
example : A2.roots.card = (DynkinType.A 2 (by norm_num)).dim -
    (DynkinType.A 2 (by norm_num)).rank := by
  simp [A2, rootSet_card, DynkinType.dim, DynkinType.rank]

#check @A2
#check @A2_irreducible
#check @hasDynkinType_A2

assert_pure_kernel V
assert_pure_kernel s3
assert_pure_kernel a
assert_pure_kernel b
assert_pure_kernel rootSet
assert_pure_kernel s3_pos
assert_pure_kernel s3_mul
assert_pure_kernel inner_aa
assert_pure_kernel inner_bb
assert_pure_kernel inner_ab
assert_pure_kernel inner_ba
assert_pure_kernel span_ab
assert_pure_kernel mem_rootSet
assert_pure_kernel root_self
assert_pure_kernel root_inner_ne_zero
assert_pure_kernel reduced_of_sq
assert_pure_kernel reflection_mem
assert_pure_kernel cartan_int
assert_pure_kernel A2
assert_pure_kernel A2_irreducible
assert_pure_kernel ne_of_pairing
assert_pure_kernel rootSet_card
assert_pure_kernel hasDynkinType_A2

#print axioms A2
#print axioms A2_irreducible
#print axioms rootSet_card
#print axioms hasDynkinType_A2

end PhysProof.S1063RQ1.A2Roots
