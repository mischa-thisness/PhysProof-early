import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.E8RootSystem
import PhysProof.Util.AssertPureKernel

/-!
# The E₈ root system in the project's `RootSystem` format (RQ-1 evidence)

**Status: META evidence, not in the build.** This file lives in
`META/s1063-rq1-dimension-tie-controls/`. It changes no in-tree statement, retires no axiom
and relabels nothing. It supplies the satisfiability half of the E₈ control in
`DynkinDimensionTie.lean`, which informs the open owner decision
`s919-degenerate-restatement-queue`, item RQ-1.

**What is transported.** The in-tree 240-element Finset `E8FiniteRoots.realRoots` of
`Fin 8 → ℝ` (each root of squared length 2), with its in-tree facts `real_roots_span`,
`real_root_count`, `real_root_square`, `E8RootSystem.all_reflections_closed`,
`E8RootSystem.all_pairings_integral` and `E8RootSystem.invariant_root_membership`, is mapped by
`WithLp.toLp 2` into `EuclideanSpace ℝ (Fin 8)`. There the standard inner product is the dot
product (`inner_emb`), so each field of the project's `RootSystem` structure (from
`PhysProof/Algebra/LieGroup/CompactSimple.lean`, not Mathlib's `RootPairing`) follows:

* the reflection `β - (2⟪β,α⟫/⟪α,α⟫) α` is the in-tree `reflectRoot α β = β - (α ⬝ β) α`,
  because `⟪α, α⟫ = 2` (`reflection_mem`);
* the Cartan integers are the in-tree integral pairings (`cartan_int`);
* `reduced` is generic from equal root lengths (`reduced_of_sq`).

`E8_irreducible` proves the project's irreducibility predicate (no split of the roots into two
nonempty, mutually orthogonal parts) directly: for a split `Φ₁ ⊔ Φ₂`, the span `q` of `Φ₁`
(in coordinates) is stable under the eight simple reflections, because each simple root lies
in `Φ₁` (so in `q`) or in `Φ₂` (so it is orthogonal to `q` and its reflection fixes `q`).
The in-tree orbit lemma `invariant_root_membership` then puts every root in `q`, including a
root of `Φ₂`, which is orthogonal to `q`; its squared length would be `0`, not `2`.

`hasDynkinType_E8`: `HasDynkinType G .E₈` for every `G` with a `CompactSimpleLieGroup`
instance. Like the s919 A₁ witness, this is G-independent. Its role is the existence half of
`TiedE8 .E₈` in the main file.

**What is not claimed.** Nothing here relates these roots to a Cartan subalgebra of the
compact E₈ algebra `E8GeckCompactDual.Compact`; the in-tree Geck construction builds that
algebra from `CartanMatrix.E₈`, but no root decomposition of `Compact` is used here.
-/

noncomputable section
namespace PhysProof.S1063RQ1.E8Roots
open PhysProof E8FiniteRoots E8RootSystem Matrix

/-- `ℝ⁸` with its standard inner product, `EuclideanSpace ℝ (Fin 8)`. -/
abbrev V8 := EuclideanSpace ℝ (Fin 8)

/-- The coordinate embedding `Fin 8 → ℝ ↪ EuclideanSpace ℝ (Fin 8)`, `x ↦ toLp 2 x`. -/
def emb : (Fin 8 → ℝ) ↪ V8 := ⟨WithLp.toLp 2, WithLp.toLp_injective 2⟩

theorem emb_apply (x : Fin 8 → ℝ) : emb x = WithLp.toLp 2 x := rfl

/-- The in-tree 240 E₈ roots, moved into `EuclideanSpace ℝ (Fin 8)`. -/
def rootSet : Finset V8 := realRoots.map emb

/-- On embedded coordinate vectors the inner product is the dot product. -/
theorem inner_emb (x y : Fin 8 → ℝ) : inner ℝ (emb x) (emb y) = x ⬝ᵥ y := by
  rw [emb_apply, emb_apply, EuclideanSpace.inner_toLp_toLp, star_trivial, dotProduct_comm]

theorem mem_rootSet {v : V8} : v ∈ rootSet ↔ WithLp.ofLp v ∈ realRoots := by
  constructor
  · intro h
    obtain ⟨x, hx, rfl⟩ := Finset.mem_map.mp h
    exact hx
  · intro h
    exact Finset.mem_map.mpr ⟨WithLp.ofLp v, h, rfl⟩

theorem root_self {v : V8} (hv : v ∈ rootSet) : inner ℝ v v = 2 := by
  obtain ⟨x, hx, rfl⟩ := Finset.mem_map.mp hv
  rw [inner_emb]; exact real_root_square hx

/-- Two roots of squared length 2 that are proportional differ by a sign. -/
theorem reduced_of_sq {v w : V8} (hv : inner ℝ v v = 2) (hw : inner ℝ w w = 2) (c : ℝ)
    (h : c • v = w) : c = 1 ∨ c = -1 := by
  have hc : inner ℝ (c • v) (c • v) = c * c * 2 := by
    rw [real_inner_smul_left, real_inner_smul_right, hv]; ring
  rw [h, hw] at hc
  have hz : (c - 1) * (c + 1) = 0 := by nlinarith
  rcases mul_eq_zero.mp hz with h1 | h1
  · left; linarith
  · right; linarith

theorem span_rootSet : Submodule.span ℝ (rootSet : Set V8) = ⊤ := by
  have h : (rootSet : Set V8) =
      ((WithLp.linearEquiv 2 ℝ (Fin 8 → ℝ)).symm : (Fin 8 → ℝ) →ₗ[ℝ] V8) '' realRoots := by
    ext v
    simp [rootSet, emb_apply]
  rw [h, Submodule.span_image, real_roots_span, Submodule.map_top]
  exact LinearMap.range_eq_top.mpr (WithLp.linearEquiv 2 ℝ (Fin 8 → ℝ)).symm.surjective

/-- The project's reflection formula agrees with the in-tree `reflectRoot`, hence stays in the roots. -/
theorem reflection_mem {v w : V8} (hv : v ∈ rootSet) (hw : w ∈ rootSet) :
    (w - (2 * inner ℝ w v / inner ℝ v v) • v) ∈ rootSet := by
  obtain ⟨x, hx, rfl⟩ := Finset.mem_map.mp hv
  obtain ⟨y, hy, rfl⟩ := Finset.mem_map.mp hw
  rw [inner_emb, inner_emb, real_root_square hx]
  refine Finset.mem_map.mpr ⟨reflectRoot x y, all_reflections_closed hx hy, ?_⟩
  rw [emb_apply, emb_apply, emb_apply, reflectRoot, WithLp.toLp_sub, WithLp.toLp_smul,
    dotProduct_comm]
  congr 2
  ring

theorem cartan_int {v w : V8} (hv : v ∈ rootSet) (hw : w ∈ rootSet) :
    ∃ n : ℤ, (2 * inner ℝ w v / inner ℝ v v : ℝ) = n := by
  obtain ⟨x, hx, rfl⟩ := Finset.mem_map.mp hv
  obtain ⟨y, hy, rfl⟩ := Finset.mem_map.mp hw
  rw [inner_emb, inner_emb, real_root_square hx]
  obtain ⟨z, hz⟩ := all_pairings_integral hy hx
  exact ⟨z, by rw [hz]; ring⟩

/-- The E₈ root system as a project `RootSystem` on `ℝ⁸`. -/
def E8 : RootSystem V8 where
  roots := rootSet
  roots_nonzero := by
    intro v hv h
    have := root_self hv
    rw [h, inner_zero_left] at this
    norm_num at this
  roots_span := span_rootSet
  reduced := by
    intro v hv c hc
    exact reduced_of_sq (root_self hv) (root_self hc) c rfl
  reflection_stable := fun _ hv _ hw => reflection_mem hv hw
  cartan_integers := fun _ hv _ hw => cartan_int hv hw

/-- Orthogonality to a Finset passes to its span (in `Fin 8 → ℝ` coordinates). -/
theorem dot_span_eq_zero {S : Finset V8} {r : Fin 8 → ℝ}
    (h : ∀ z ∈ S, r ⬝ᵥ WithLp.ofLp z = 0) :
    ∀ x ∈ Submodule.span ℝ (WithLp.ofLp '' (S : Set V8)), r ⬝ᵥ x = 0 := by
  intro x hx
  induction hx using Submodule.span_induction with
  | mem y hy =>
    obtain ⟨z, hz, rfl⟩ := hy
    exact h z hz
  | zero => simp
  | add y z _ _ hy hz => rw [dotProduct_add, hy, hz, add_zero]
  | smul c y _ hy => rw [dotProduct_smul, hy, smul_zero]

/-- Project irreducibility: no split of the 240 roots into two nonempty orthogonal parts. -/
theorem E8_irreducible : E8.IsIrreducible := by
  rintro ⟨Φ₁, Φ₂, ⟨x, hx⟩, ⟨y, hy⟩, hU, -, hO⟩
  have hmem : ∀ v, v ∈ rootSet ↔ v ∈ Φ₁ ∨ v ∈ Φ₂ := by
    intro v
    change v ∈ E8.roots ↔ _
    rw [← hU, Finset.mem_union]
  let q : Submodule ℝ (Fin 8 → ℝ) := Submodule.span ℝ (WithLp.ofLp '' (Φ₁ : Set V8))
  -- orthogonality of Φ₂ to Φ₁, in coordinates
  have horth : ∀ w ∈ Φ₂, ∀ z ∈ Φ₁, WithLp.ofLp w ⬝ᵥ WithLp.ofLp z = 0 := by
    intro w hw z hz
    have := hO z hz w hw
    change inner ℝ (emb (WithLp.ofLp z)) (emb (WithLp.ofLp w)) = 0 at this
    rwa [inner_emb, dotProduct_comm] at this
  have hq : ∀ i x, x ∈ q → E8SimpleRootGeometry.reflection i x ∈ q := by
    intro i u hu
    rw [E8SimpleRootGeometry.reflection_apply]
    have hr : emb (E8SimpleRootGeometry.roots i) ∈ rootSet :=
      Finset.mem_map.mpr ⟨_, simple_real_mem i, rfl⟩
    rcases (hmem _).mp hr with h1 | h2
    · apply q.sub_mem hu
      apply q.smul_mem
      exact Submodule.subset_span ⟨_, h1, rfl⟩
    · have h0 : E8SimpleRootGeometry.roots i ⬝ᵥ u = 0 :=
        dot_span_eq_zero (horth _ h2) u hu
      rw [h0, zero_smul, sub_zero]
      exact hu
  have hxq : WithLp.ofLp x ∈ q := Submodule.subset_span ⟨x, hx, rfl⟩
  have hxr : WithLp.ofLp x ∈ realRoots := mem_rootSet.mp ((hmem x).mpr (Or.inl hx))
  have hyr : WithLp.ofLp y ∈ realRoots := mem_rootSet.mp ((hmem y).mpr (Or.inr hy))
  have h0 := (invariant_root_membership q hq hxr).mp hxq
  have hyq : WithLp.ofLp y ∈ q := (invariant_root_membership q hq hyr).mpr h0
  have hyy : WithLp.ofLp y ⬝ᵥ WithLp.ofLp y = 0 := dot_span_eq_zero (horth y hy) _ hyq
  rw [real_root_square hyr] at hyy
  norm_num at hyy

theorem rootSet_card : rootSet.card = 240 := by
  rw [rootSet, Finset.card_map, real_root_count]

/-- The E₈ root system inhabits `HasDynkinType G E₈` for every `G` (G-independent). -/
theorem hasDynkinType_E8 (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    HasDynkinType G .E₈ :=
  ⟨E8, E8_irreducible, by simp [DynkinType.dim, DynkinType.rank, E8, rootSet_card]⟩


/-! ### Instantiations and guards -/

example : E8.roots.card = DynkinType.E₈.dim - DynkinType.E₈.rank := by
  simp [E8, rootSet_card, DynkinType.dim, DynkinType.rank]
example : emb (E8SimpleRootGeometry.roots 0) ∈ E8.roots :=
  Finset.mem_map.mpr ⟨_, simple_real_mem 0, rfl⟩
example : inner ℝ (emb (E8SimpleRootGeometry.roots 3)) (emb (E8SimpleRootGeometry.roots 3)) = 2 :=
  root_self (Finset.mem_map.mpr ⟨_, simple_real_mem 3, rfl⟩)

#check @E8
#check @E8_irreducible
#check @hasDynkinType_E8

assert_pure_kernel V8
assert_pure_kernel emb
assert_pure_kernel emb_apply
assert_pure_kernel rootSet
assert_pure_kernel inner_emb
assert_pure_kernel mem_rootSet
assert_pure_kernel root_self
assert_pure_kernel reduced_of_sq
assert_pure_kernel span_rootSet
assert_pure_kernel reflection_mem
assert_pure_kernel cartan_int
assert_pure_kernel E8
assert_pure_kernel dot_span_eq_zero
assert_pure_kernel E8_irreducible
assert_pure_kernel rootSet_card
assert_pure_kernel hasDynkinType_E8

#print axioms E8
#print axioms E8_irreducible
#print axioms rootSet_card
#print axioms hasDynkinType_E8

end PhysProof.S1063RQ1.E8Roots
