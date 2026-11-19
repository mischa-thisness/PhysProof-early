import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.SOConnectivity
import PhysProof.Algebra.LieGroup.SpecialUnitaryRealKilling
import PhysProof.Algebra.LieGroup.E8GeckCompactTangent
import «META».«s1063-rq1-dimension-tie-controls».A2RootSystem
import «META».«s1063-rq1-dimension-tie-controls».E8ProjectRootSystem
import PhysProof.Util.AssertPureKernel

/-!
# A dimension tie for `HasDynkinType`, checked at SU(2), SU(3) and E₈ (RQ-1 evidence)

**Status: META evidence, not in the build.** This file lives in
`META/s1063-rq1-dimension-tie-controls/`. It changes no in-tree statement, retires no axiom and
relabels nothing. It informs the open owner decision `s919-degenerate-restatement-queue`
(`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), item RQ-1
(`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5).

**The problem.** `HasDynkinType G τ` (`CompactSimple.lean`) asks only for an irreducible root
system in `EuclideanSpace ℝ (Fin τ.rank)` with `τ.dim - τ.rank` roots. `G` never occurs in the
body, so the A₁ root system in `ℝ¹` proves `HasDynkinType G (A 1)` for every `G` (s918/s919;
re-proved here as `s919_A1_hasDynkinType`), and `compact_simple_classification` is provable as
typed.

**The candidate tie (a worker's probe, not the owner's RQ-1 text).** `CompactSimpleLieGroup`
carries no Lie-algebra datum, so no tie can be stated for a general `G`. At two in-tree
instances a real Lie algebra is available, and the tie adds one conjunct, its real dimension:

* `TiedSU n hn τ := HasDynkinType (SpecialUnitaryGroup n) τ ∧ finrank ℝ (suLie n) = τ.dim`,
  under the in-tree instance `instCompactSimpleLieGroupSU n hn` (`SOConnectivity.lean`; at
  `n = 2, 3` it is the same proof term up to proof irrelevance as `SU2_is_compact_simple` and
  `SU3_is_compact_simple`, see `tiedSU_two_instance`, `tiedSU_three_instance`).
  `suLie n` (`SpecialUnitaryRealKilling.lean`) is the real Lie subalgebra of skew-Hermitian
  trace-zero matrices. It is linked to the group `SpecialUnitaryGroup n` through `toLieAlg`
  (identity carrier into `SpecialUnitaryGroup.LieAlg n`) and the in-tree matrix exponential,
  which maps it onto the group (`su_exp_surjective`, from `SpecialUnitaryGroup.expMap_surjective`).
  It is **not** obtained from `CompactSimpleLieGroup`. No charted-space or Lie-group structure
  on `SpecialUnitaryGroup n` was found in tree (grep at base `1b787c6a0`), so `suLie n` is not
  a Mathlib `GroupLieAlgebra`.
* `TiedE8 τ := HasDynkinType E8GeckCompactSimple.Carrier τ ∧ finrank ℝ Compact = τ.dim`, where
  `Compact = E8GeckCompactDual.Compact` is the constructed compact real E₈ algebra. Here the
  link to the group is stronger: `E8GeckCompactTangent.Tangent` is Mathlib's
  `GroupLieAlgebra 𝓘(ℝ, Model) Carrier`, the tangent space at `1` with the bracket of
  left-invariant vector fields, for the Lie-group structure built in `E8GeckCompactManifold`,
  and `compactEquiv : Tangent ≃ₗ⁅ℝ⁆ Compact` is a Lie isomorphism. `tiedE8_iff_tangent` shows
  the tie reads the same with `Tangent` in place of `Compact`.

## Proved here (sorry-free; closure `[propext, Classical.choice, Quot.sound]`)

* The s919 witness fails the tie: `s919_A1_fails_tie_SU3` (`8 ≠ 3`), `s919_A1_fails_tie_E8`
  (`248 ≠ 3`), and `s919_A1_fails_tie_SU` for every `n ≥ 3`, while `s919_A1_untied_SU3` and
  `s919_A1_untied_E8` show that the untied conjunct alone still holds there. At SU(2) the
  witness is correct and ties (`s919_A1_tied_SU2`).
* Uniqueness by dimension: `eq_A1_of_dim_three`, `eq_A2_of_dim_eight`, `eq_E8_of_dim_248`
  (`τ.dim = 3, 8, 248` force `τ = A₁, A₂, E₈`).
* The tied form picks exactly one type at each of the three instances: `tiedSU_two_iff`,
  `tiedSU_three_iff`, `tiedE8_iff` and the `∃!` forms. Existence uses the s919 A₁ copy, the
  A₂ system of `A2RootSystem.lean` and the transported E₈ system of
  `E8ProjectRootSystem.lean`.
* Killing sub-control: the intended reading of the opaque `KillingFormNegativeDefinite` holds
  for the actual Lie algebras at these instances: `killing_neg_su` (every `n`; vacuous for
  `n ≤ 1`, where `suLie n = 0`), `killing_neg_compactE8`, and `killing_neg_tangentE8` on
  Mathlib's `GroupLieAlgebra` of the E₈ carrier. These do not touch the opaque Prop or its
  axiom; they show only that its intended content is true at in-tree instances.

## Controls (what the dimension tie does not do)

* `rank_tie_not_separate_BC`: for every `n ≥ 3`, `B n` and `C n` share rank **and** dimension,
  so neither a rank tie nor this dimension tie (nor both) separates them.
* `rank_two_not_unique`: rank 2 admits `B₂` and `G₂` besides `A₂`, so a rank-only tie at SU(3)
  cannot single out A₂; the dimension tie can (`eq_A2_of_dim_eight`).
* `dim_120_not_unique` with `finrank_suLie_eleven`, and `dim_528_not_unique` with
  `finrank_suLie_twentythree`: at SU(11) the dimension 120 is also `dim D₈`, at SU(23) the
  dimension 528 is also `dim B₁₆ = dim C₁₆`. `tiedSU_eleven_dim_accepts_A10_D8` and
  `tiedSU_eleven_D8_iff` show that at SU(11) the tied form at `D 8` reduces to the untied
  conjunct, which a D₈ root system in the project format would satisfy (classically true, not
  constructed here). So "dimension determines the type" is a fact about `n = 2, 3` and E₈, not
  about SU(n) in general.
* Mutants that must fail, with twins that compile, are in `controls/` (see the README).

## What is not claimed

* No restatement of `HasDynkinType` or `compact_simple_classification`, and no tie for a
  general `CompactSimpleLieGroup`: the class has no Lie-algebra datum. This is evidence for
  RQ-1, not RQ-1.
* The root systems used for existence are still G-independent; nothing here constructs the root
  system of `suLie n` or of `Compact` from a maximal torus. The tie checks one number of the
  group's actual Lie algebra, not its root decomposition.
* Dimension cannot replace a Cartan-matrix comparison in general (the B/C pairs, the rank-6
  triple `dynkinType_rank6_dim78_triple`, SU(11), SU(23)), as FOLLOWUPS RQ-1 says.
-/

noncomputable section
namespace PhysProof.S1063RQ1
open PhysProof

attribute [local instance 100] LieRing.ofAssociativeRing

/-! ## 1. The s919 A₁ witness

A copy of `META/s919-scope/axiom-sweep/lie-gut/ClassificationRecheck.lean` lines 12-99 (the
proofs unchanged; namespace renamed, `lemma` written `theorem`, `noncomputable def` written
`def` inside the `noncomputable section`, docstrings added, three long lines wrapped), so that
this file imports nothing from another META package. -/

namespace A1Roots

/-- The unit vector of `ℝ¹`. -/
def e1 : EuclideanSpace ℝ (Fin 1) := EuclideanSpace.single 0 1

theorem e1_ne_zero : e1 ≠ 0 := by
  intro h
  have := congrArg (fun v : EuclideanSpace ℝ (Fin 1) => v 0) h
  simp [e1] at this

theorem inner_e1 : @inner ℝ _ _ e1 e1 = (1 : ℝ) := by
  simp [e1]

theorem e1_ne_neg : e1 ≠ -e1 := by
  intro h
  have := congrArg (fun v : EuclideanSpace ℝ (Fin 1) => v 0) h
  simp [e1] at this
  norm_num at this

theorem eq_smul_e1 (v : EuclideanSpace ℝ (Fin 1)) : v = (v 0) • e1 := by
  ext i
  fin_cases i
  simp [e1]

/-- The s919 A₁ root system `{e₁, -e₁}` in `ℝ¹`. -/
def A1 : RootSystem (EuclideanSpace ℝ (Fin 1)) where
  roots := {e1, -e1}
  roots_nonzero := by
    intro α hα
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα
    rcases hα with rfl | rfl
    · exact e1_ne_zero
    · exact neg_ne_zero.mpr e1_ne_zero
  roots_span := by
    rw [eq_top_iff]
    intro v _
    rw [eq_smul_e1 v]
    apply Submodule.smul_mem
    apply Submodule.subset_span
    simp
  reduced := by
    intro α hα c hc
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα hc
    have key : ∀ (a b : ℝ), a • e1 = b • e1 → a = b := by
      intro a b hab
      have := congrArg (fun v : EuclideanSpace ℝ (Fin 1) => v 0) hab
      simpa [e1] using this
    rcases hα with rfl | rfl
    · rcases hc with h | h
      · left; exact key c 1 (by simpa using h)
      · right; exact key c (-1) (by simpa using h)
    · rcases hc with h | h
      · right; have := key (-c) 1 (by rw [neg_smul, ← smul_neg]; simpa using h)
        linarith
      · left
        have := key (-c) (-1) (by rw [neg_smul, ← smul_neg, neg_smul, one_smul]; simpa using h)
        linarith
  reflection_stable := by
    intro α hα β hβ
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα hβ ⊢
    rcases hα with rfl | rfl <;> rcases hβ with rfl | rfl <;>
      simp only [inner_e1, inner_neg_left, inner_neg_right] <;> norm_num <;>
      first
        | module
        | (right; module)
        | (left; module)
  cartan_integers := by
    intro α hα β hβ
    simp only [Finset.mem_insert, Finset.mem_singleton] at hα hβ
    rcases hα with rfl | rfl <;> rcases hβ with rfl | rfl <;>
      simp only [inner_e1, inner_neg_left, inner_neg_right]
    · exact ⟨2, by norm_num⟩
    · exact ⟨-2, by norm_num⟩
    · exact ⟨-2, by norm_num⟩
    · exact ⟨2, by norm_num⟩

theorem A1_irreducible : A1.IsIrreducible := by
  rintro ⟨Φ₁, Φ₂, ⟨x, hx⟩, ⟨y, hy⟩, hU, hD, hO⟩
  have hx' : x ∈ ({e1, -e1} : Finset _) := by
    rw [show ({e1, -e1} : Finset _) = A1.roots from rfl, ← hU]; exact Finset.mem_union_left _ hx
  have hy' : y ∈ ({e1, -e1} : Finset _) := by
    rw [show ({e1, -e1} : Finset _) = A1.roots from rfl, ← hU]; exact Finset.mem_union_right _ hy
  have hxy : x ≠ y := fun h => Finset.disjoint_left.mp hD hx (h ▸ hy)
  have := hO x hx y hy
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx' hy'
  rcases hx' with rfl | rfl <;> rcases hy' with rfl | rfl
  · exact hxy rfl
  · rw [inner_neg_right, inner_e1] at this; norm_num at this
  · rw [inner_neg_left, inner_e1] at this; norm_num at this
  · exact hxy rfl

theorem A1_card : A1.roots.card = 2 := by
  show ({e1, -e1} : Finset _).card = 2
  rw [Finset.card_insert_of_notMem (by simpa using e1_ne_neg)]
  simp

end A1Roots

/-- **The s919 witness.** For every `G` with a `CompactSimpleLieGroup` instance,
`HasDynkinType G (A 1)` holds, because `HasDynkinType` never reads `G`. -/
theorem s919_A1_hasDynkinType (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : HasDynkinType G (.A 1 le_rfl) :=
  ⟨A1Roots.A1, A1Roots.A1_irreducible, by
    simpa [DynkinType.dim, DynkinType.rank] using A1Roots.A1_card⟩

/-! ## 2. The tied predicates and the dimensions they read -/

/-- `dim_ℝ su(2) = 3`. -/
theorem finrank_suLie_two : Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 2) = 3 := by
  rw [SpecialUnitaryRealKilling.finrank_suLie 2 (by norm_num)]; norm_num

/-- `dim_ℝ su(3) = 8`. -/
theorem finrank_suLie_three : Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 3) = 8 := by
  rw [SpecialUnitaryRealKilling.finrank_suLie 3 (by norm_num)]; norm_num

/-- `dim_ℝ su(11) = 120`. -/
theorem finrank_suLie_eleven : Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 11) = 120 := by
  rw [SpecialUnitaryRealKilling.finrank_suLie 11 (by norm_num)]; norm_num

/-- `dim_ℝ su(23) = 528`. -/
theorem finrank_suLie_twentythree :
    Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 23) = 528 := by
  rw [SpecialUnitaryRealKilling.finrank_suLie 23 (by norm_num)]; norm_num

/-- The constructed compact real E₈ algebra has real dimension 248 (in-tree
`E8GeckCompactComplexification.compact_dimension`). -/
theorem finrank_compactE8 : Module.finrank ℝ E8GeckCompactDual.Compact = 248 :=
  E8GeckCompactComplexification.compact_dimension

/-- Mathlib's `GroupLieAlgebra` of the constructed E₈ carrier has real dimension 248 (in-tree
`E8GeckCompactTangent.dimension`). -/
theorem finrank_tangentE8 : Module.finrank ℝ E8GeckCompactTangent.Tangent = 248 :=
  E8GeckCompactTangent.dimension

/-- **The dimension-tied form at SU(n).** The untied `HasDynkinType` conjunct, under the in-tree
instance `instCompactSimpleLieGroupSU n hn`, plus `dim_ℝ su(n) = τ.dim`. -/
def TiedSU (n : ℕ) (hn : 2 ≤ n) (τ : DynkinType) : Prop :=
  @HasDynkinType (SpecialUnitaryGroup n) _ _ (instCompactSimpleLieGroupSU n hn) τ ∧
    Module.finrank ℝ (SpecialUnitaryRealKilling.suLie n) = τ.dim

/-- **The dimension-tied form at E₈.** The untied `HasDynkinType` conjunct on the constructed
carrier, plus `dim_ℝ Compact = τ.dim` for the constructed compact real E₈ algebra. -/
def TiedE8 (τ : DynkinType) : Prop :=
  HasDynkinType E8GeckCompactSimple.Carrier τ ∧
    Module.finrank ℝ E8GeckCompactDual.Compact = τ.dim

/-- The same tie read on Mathlib's `GroupLieAlgebra` of the carrier. -/
def TiedE8Tangent (τ : DynkinType) : Prop :=
  HasDynkinType E8GeckCompactSimple.Carrier τ ∧
    Module.finrank ℝ E8GeckCompactTangent.Tangent = τ.dim

/-- The tie on the compact algebra and the tie on the group's Lie algebra agree, because
`compactEquiv : Tangent ≃ₗ⁅ℝ⁆ Compact` preserves dimension. -/
theorem tiedE8_iff_tangent (τ : DynkinType) : TiedE8 τ ↔ TiedE8Tangent τ := by
  unfold TiedE8 TiedE8Tangent
  rw [finrank_compactE8, finrank_tangentE8]

/-- At `n = 2` the instance is the named `SU2_is_compact_simple` (proof irrelevance). -/
theorem tiedSU_two_instance (τ : DynkinType) :
    TiedSU 2 le_rfl τ ↔
      (@HasDynkinType (SpecialUnitaryGroup 2) _ _ SU2_is_compact_simple τ ∧
        Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 2) = τ.dim) := Iff.rfl

/-- At `n = 3` the instance is the named `SU3_is_compact_simple` (proof irrelevance). -/
theorem tiedSU_three_instance (τ : DynkinType) :
    TiedSU 3 (by norm_num) τ ↔
      (@HasDynkinType (SpecialUnitaryGroup 3) _ _ SU3_is_compact_simple τ ∧
        Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 3) = τ.dim) := Iff.rfl

/-- The tied form at SU(n) forces `τ.dim = n² - 1`. -/
theorem tiedSU_dim {n : ℕ} {hn : 2 ≤ n} {τ : DynkinType} (h : TiedSU n hn τ) :
    τ.dim = n ^ 2 - 1 := by
  rw [← h.2, SpecialUnitaryRealKilling.finrank_suLie n (by omega)]

/-- The link from `suLie n` to the group: `X ↦ exp X` maps `su(n)` onto `SpecialUnitaryGroup n`
(in-tree `SpecialUnitaryGroup.expMap_surjective`, through the identity-carrier `toLieAlg`). -/
theorem su_exp_surjective (n : ℕ) :
    Function.Surjective (fun X : SpecialUnitaryRealKilling.suLie n =>
      SpecialUnitaryGroup.expMap n (SpecialUnitaryRealKilling.toLieAlg X)) := by
  intro U
  obtain ⟨X, hX⟩ := SpecialUnitaryGroup.expMap_surjective n U
  exact ⟨⟨X.1, X.2⟩, hX⟩

/-! ## 3. The s919 witness fails the tie at SU(3) and E₈ -/

/-- The untied conjunct alone still accepts A₁ at SU(3). -/
theorem s919_A1_untied_SU3 :
    @HasDynkinType (SpecialUnitaryGroup 3) _ _ (instCompactSimpleLieGroupSU 3 (by norm_num))
      (.A 1 le_rfl) :=
  @s919_A1_hasDynkinType _ _ _ (instCompactSimpleLieGroupSU 3 (by norm_num))

/-- The untied conjunct alone still accepts A₁ at E₈. -/
theorem s919_A1_untied_E8 : HasDynkinType E8GeckCompactSimple.Carrier (.A 1 le_rfl) :=
  s919_A1_hasDynkinType _

/-- **The s919 witness does not inhabit the tied form at SU(3):** `dim su(3) = 8 ≠ 3`. -/
theorem s919_A1_fails_tie_SU3 : ¬ TiedSU 3 (by norm_num) (.A 1 le_rfl) := by
  rintro ⟨-, h⟩
  rw [finrank_suLie_three] at h
  simp [DynkinType.dim] at h

/-- **The s919 witness does not inhabit the tied form at E₈:** `dim Compact = 248 ≠ 3`. -/
theorem s919_A1_fails_tie_E8 : ¬ TiedE8 (.A 1 le_rfl) := by
  rintro ⟨-, h⟩
  rw [finrank_compactE8] at h
  simp [DynkinType.dim] at h

/-- The s919 witness fails the tie at every SU(n) with `n ≥ 3` (`n² - 1 ≥ 8 > 3`). -/
theorem s919_A1_fails_tie_SU (n : ℕ) (hn : 3 ≤ n) : ¬ TiedSU n (by omega) (.A 1 le_rfl) := by
  intro h
  have hd := tiedSU_dim h
  simp only [DynkinType.dim] at hd
  have : 9 ≤ n ^ 2 := by nlinarith
  omega

/-- At SU(2) the s919 witness is the right answer and does tie. -/
theorem s919_A1_tied_SU2 : TiedSU 2 le_rfl (.A 1 le_rfl) :=
  ⟨@s919_A1_hasDynkinType _ _ _ (instCompactSimpleLieGroupSU 2 le_rfl),
    by rw [finrank_suLie_two]; rfl⟩

/-! ## 4. Uniqueness by dimension

The three proofs run one script, which the controls reuse verbatim at dimension 120. -/

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
/-- `τ.dim = 3` forces `τ = A₁`. -/
theorem eq_A1_of_dim_three (τ : DynkinType) (h : τ.dim = 3) : τ = .A 1 le_rfl := by
  cases τ with
  | A n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | B n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | C n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | D n hn =>
    simp only [DynkinType.dim] at h
    have h2 : n * (n + 3) ≤ n * (2 * n - 1) := Nat.mul_le_mul_left n (by omega)
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | E₆ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₇ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₈ => (try rfl); (try simp [DynkinType.dim] at h)
  | F₄ => (try rfl); (try simp [DynkinType.dim] at h)
  | G₂ => (try rfl); (try simp [DynkinType.dim] at h)

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
/-- `τ.dim = 8` forces `τ = A₂`. -/
theorem eq_A2_of_dim_eight (τ : DynkinType) (h : τ.dim = 8) : τ = .A 2 (by norm_num) := by
  cases τ with
  | A n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | B n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | C n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | D n hn =>
    simp only [DynkinType.dim] at h
    have h2 : n * (n + 3) ≤ n * (2 * n - 1) := Nat.mul_le_mul_left n (by omega)
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | E₆ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₇ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₈ => (try rfl); (try simp [DynkinType.dim] at h)
  | F₄ => (try rfl); (try simp [DynkinType.dim] at h)
  | G₂ => (try rfl); (try simp [DynkinType.dim] at h)

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
/-- `τ.dim = 248` forces `τ = E₈`. -/
theorem eq_E8_of_dim_248 (τ : DynkinType) (h : τ.dim = 248) : τ = .E₈ := by
  cases τ with
  | A n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | B n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | C n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | D n hn =>
    simp only [DynkinType.dim] at h
    have h2 : n * (n + 3) ≤ n * (2 * n - 1) := Nat.mul_le_mul_left n (by omega)
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | E₆ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₇ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₈ => (try rfl); (try simp [DynkinType.dim] at h)
  | F₄ => (try rfl); (try simp [DynkinType.dim] at h)
  | G₂ => (try rfl); (try simp [DynkinType.dim] at h)

/-! ## 5. The tied form picks exactly one type at each instance -/

/-- **SU(2):** the tied form holds exactly at `A₁`. -/
theorem tiedSU_two_iff (τ : DynkinType) : TiedSU 2 le_rfl τ ↔ τ = .A 1 le_rfl := by
  constructor
  · intro h
    exact eq_A1_of_dim_three τ (by rw [← h.2, finrank_suLie_two])
  · rintro rfl
    exact s919_A1_tied_SU2

/-- **SU(3):** the tied form holds exactly at `A₂`. -/
theorem tiedSU_three_iff (τ : DynkinType) :
    TiedSU 3 (by norm_num) τ ↔ τ = .A 2 (by norm_num) := by
  constructor
  · intro h
    exact eq_A2_of_dim_eight τ (by rw [← h.2, finrank_suLie_three])
  · rintro rfl
    exact ⟨@A2Roots.hasDynkinType_A2 _ _ _ (instCompactSimpleLieGroupSU 3 (by norm_num)),
      by rw [finrank_suLie_three]; rfl⟩

/-- **E₈:** the tied form holds exactly at `E₈`. -/
theorem tiedE8_iff (τ : DynkinType) : TiedE8 τ ↔ τ = .E₈ := by
  constructor
  · intro h
    exact eq_E8_of_dim_248 τ (by rw [← h.2, finrank_compactE8])
  · rintro rfl
    exact ⟨E8Roots.hasDynkinType_E8 _, by rw [finrank_compactE8]; rfl⟩

/-- The tied classification statement at SU(2) has exactly one solution. -/
theorem existsUnique_tiedSU_two : ∃! τ, TiedSU 2 le_rfl τ :=
  ⟨.A 1 le_rfl, (tiedSU_two_iff _).mpr rfl, fun τ h => (tiedSU_two_iff τ).mp h⟩

/-- The tied classification statement at SU(3) has exactly one solution. -/
theorem existsUnique_tiedSU_three : ∃! τ, TiedSU 3 (by norm_num) τ :=
  ⟨.A 2 (by norm_num), (tiedSU_three_iff _).mpr rfl, fun τ h => (tiedSU_three_iff τ).mp h⟩

/-- The tied classification statement at E₈ has exactly one solution. -/
theorem existsUnique_tiedE8 : ∃! τ, TiedE8 τ :=
  ⟨.E₈, (tiedE8_iff _).mpr rfl, fun τ h => (tiedE8_iff τ).mp h⟩

/-- The same, with the tie read on Mathlib's `GroupLieAlgebra` of the E₈ carrier. -/
theorem existsUnique_tiedE8Tangent : ∃! τ, TiedE8Tangent τ := by
  simpa only [← tiedE8_iff_tangent] using existsUnique_tiedE8

/-! ## 6. Killing sub-control

The opaque placeholder `KillingFormNegativeDefinite G` is meant to say that the Killing form of
`G`'s Lie algebra is negative definite. It cannot be unfolded, and nothing here touches it or
its axiom. These theorems check only that the intended content is true for the actual Lie
algebras at the instances above. -/

/-- At every SU(n): `κ(X, X) < 0` for nonzero `X ∈ su(n)` (in-tree `killingForm_suLie_neg`;
vacuous for `n ≤ 1`, where `su(n) = 0`). -/
theorem killing_neg_su (n : ℕ) {X : SpecialUnitaryRealKilling.suLie n} (hX : X ≠ 0) :
    killingForm ℝ (SpecialUnitaryRealKilling.suLie n) X X < 0 :=
  SpecialUnitaryRealKilling.killingForm_suLie_neg hX

/-- On the constructed compact E₈ algebra: `κ(x, x) < 0` for `x ≠ 0` (in-tree
`E8GeckCompactDual.killing_negative`). -/
theorem killing_neg_compactE8 {x : E8GeckCompactDual.Compact} (hx : x ≠ 0) :
    killingForm ℝ E8GeckCompactDual.Compact x x < 0 :=
  E8GeckCompactDual.killing_negative hx

/-- On Mathlib's `GroupLieAlgebra` of the E₈ carrier: `κ(v, v) < 0` for `v ≠ 0`, transported
along the Lie isomorphism `compactEquiv` (Killing forms are invariant under Lie isomorphisms,
Mathlib `LieAlgebra.killingForm_of_equiv_apply`). -/
theorem killing_neg_tangentE8 {v : E8GeckCompactTangent.Tangent} (hv : v ≠ 0) :
    killingForm ℝ E8GeckCompactTangent.Tangent v v < 0 := by
  rw [← LieAlgebra.killingForm_of_equiv_apply E8GeckCompactTangent.compactEquiv]
  apply killing_neg_compactE8
  intro h
  exact hv (E8GeckCompactTangent.compactEquiv.injective (h.trans (map_zero _).symm))

/-! ## 7. Controls: what the dimension tie does not do -/

/-- **A rank-only tie cannot separate `B_n` from `C_n`**, and neither can this dimension tie:
for every `n ≥ 3` the two types share rank and dimension and are distinct. -/
theorem rank_tie_not_separate_BC (n : ℕ) (h₁ : 2 ≤ n) (h₂ : 3 ≤ n) :
    (DynkinType.B n h₁).rank = (DynkinType.C n h₂).rank ∧
      (DynkinType.B n h₁).dim = (DynkinType.C n h₂).dim ∧
      DynkinType.B n h₁ ≠ DynkinType.C n h₂ :=
  ⟨rfl, rfl, fun h => DynkinType.noConfusion h⟩

/-- **Rank alone does not pick A₂:** rank 2 also carries `B₂` and `G₂`. -/
theorem rank_two_not_unique :
    ¬ ∀ τ : DynkinType, τ.rank = 2 → τ = .A 2 (by norm_num) := by
  intro h
  exact DynkinType.noConfusion (h .G₂ rfl)

/-- `B₂` is a second rank-2 type distinct from `A₂`. -/
theorem rank_two_B2 : (DynkinType.B 2 le_rfl).rank = 2 ∧
    DynkinType.B 2 le_rfl ≠ DynkinType.A 2 (by norm_num) :=
  ⟨rfl, fun h => DynkinType.noConfusion h⟩

/-- **Dimension alone does not pick the type at SU(11):** `dim A₁₀ = dim D₈ = 120`. -/
theorem dim_120_not_unique :
    (DynkinType.A 10 (by norm_num)).dim = 120 ∧ (DynkinType.D 8 (by norm_num)).dim = 120 ∧
      DynkinType.A 10 (by norm_num) ≠ DynkinType.D 8 (by norm_num) :=
  ⟨rfl, rfl, fun h => DynkinType.noConfusion h⟩

/-- **Dimension alone does not pick the type at SU(23):** `dim A₂₂ = dim B₁₆ = dim C₁₆ = 528`. -/
theorem dim_528_not_unique :
    (DynkinType.A 22 (by norm_num)).dim = 528 ∧ (DynkinType.B 16 (by norm_num)).dim = 528 ∧
      (DynkinType.C 16 (by norm_num)).dim = 528 ∧
      DynkinType.A 22 (by norm_num) ≠ DynkinType.B 16 (by norm_num) ∧
      DynkinType.A 22 (by norm_num) ≠ DynkinType.C 16 (by norm_num) :=
  ⟨rfl, rfl, rfl, fun h => DynkinType.noConfusion h, fun h => DynkinType.noConfusion h⟩

/-- **At SU(11) the dimension conjunct cannot choose between `A₁₀` and `D₈`:** both have
dimension `120 = dim su(11)`. -/
theorem tiedSU_eleven_dim_accepts_A10_D8 :
    Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 11) = (DynkinType.A 10 (by norm_num)).dim ∧
      Module.finrank ℝ (SpecialUnitaryRealKilling.suLie 11) =
        (DynkinType.D 8 (by norm_num)).dim := by
  rw [finrank_suLie_eleven]
  exact ⟨rfl, rfl⟩

/-- Consequently, at SU(11) the tied form at `D₈` is exactly the untied conjunct at `D₈`. A D₈
root system in the project format would make both true (classically true; not constructed
here), so the dimension tie does not determine the type at SU(11). -/
theorem tiedSU_eleven_D8_iff :
    TiedSU 11 (by norm_num) (.D 8 (by norm_num)) ↔
      @HasDynkinType (SpecialUnitaryGroup 11) _ _ (instCompactSimpleLieGroupSU 11 (by norm_num))
        (.D 8 (by norm_num)) :=
  ⟨fun h => h.1, fun h => ⟨h, tiedSU_eleven_dim_accepts_A10_D8.2⟩⟩

/-! ### Instantiations -/

example : TiedSU 2 le_rfl (.A 1 le_rfl) := s919_A1_tied_SU2
example : TiedSU 3 (by norm_num) (.A 2 (by norm_num)) := (tiedSU_three_iff _).mpr rfl
example : TiedE8 .E₈ := (tiedE8_iff _).mpr rfl
example : TiedE8Tangent .E₈ := (tiedE8_iff_tangent _).mp ((tiedE8_iff _).mpr rfl)
example : ¬ TiedSU 3 (by norm_num) .G₂ := fun h => by
  have := (tiedSU_three_iff _).mp h
  exact DynkinType.noConfusion this
example : ¬ TiedE8 .E₇ := fun h => DynkinType.noConfusion ((tiedE8_iff _).mp h)
example : ¬ TiedSU 5 (by norm_num) (.A 1 le_rfl) := s919_A1_fails_tie_SU 5 (by norm_num)
-- The untied form still accepts A₁ at E₈, also under the SOConnectivity name `E₈`.
example : HasDynkinType E₈ (.A 1 le_rfl) := s919_A1_hasDynkinType _
-- A concrete Killing value at SU(2): `κ(H, H) = -8` for `H = diag(i, -i)`.
example : killingForm ℝ (SpecialUnitaryRealKilling.suLie 2) SpecialUnitaryRealKilling.suH
    SpecialUnitaryRealKilling.suH < 0 := by
  rw [SpecialUnitaryRealKilling.killingForm_suH]; norm_num

#check @TiedSU
#check @TiedE8
#check @TiedE8Tangent
#check @s919_A1_fails_tie_SU3
#check @s919_A1_fails_tie_E8
#check @tiedSU_three_iff
#check @tiedE8_iff
#check @killing_neg_tangentE8

/-! ### Guards -/

assert_pure_kernel A1Roots.e1
assert_pure_kernel A1Roots.e1_ne_zero
assert_pure_kernel A1Roots.inner_e1
assert_pure_kernel A1Roots.e1_ne_neg
assert_pure_kernel A1Roots.eq_smul_e1
assert_pure_kernel A1Roots.A1
assert_pure_kernel A1Roots.A1_irreducible
assert_pure_kernel A1Roots.A1_card
assert_pure_kernel s919_A1_hasDynkinType
assert_pure_kernel finrank_suLie_two
assert_pure_kernel finrank_suLie_three
assert_pure_kernel finrank_suLie_eleven
assert_pure_kernel finrank_suLie_twentythree
assert_pure_kernel finrank_compactE8
assert_pure_kernel finrank_tangentE8
assert_pure_kernel TiedSU
assert_pure_kernel TiedE8
assert_pure_kernel TiedE8Tangent
assert_pure_kernel tiedE8_iff_tangent
assert_pure_kernel tiedSU_two_instance
assert_pure_kernel tiedSU_three_instance
assert_pure_kernel tiedSU_dim
assert_pure_kernel su_exp_surjective
assert_pure_kernel s919_A1_untied_SU3
assert_pure_kernel s919_A1_untied_E8
assert_pure_kernel s919_A1_fails_tie_SU3
assert_pure_kernel s919_A1_fails_tie_E8
assert_pure_kernel s919_A1_fails_tie_SU
assert_pure_kernel s919_A1_tied_SU2
assert_pure_kernel eq_A1_of_dim_three
assert_pure_kernel eq_A2_of_dim_eight
assert_pure_kernel eq_E8_of_dim_248
assert_pure_kernel tiedSU_two_iff
assert_pure_kernel tiedSU_three_iff
assert_pure_kernel tiedE8_iff
assert_pure_kernel existsUnique_tiedSU_two
assert_pure_kernel existsUnique_tiedSU_three
assert_pure_kernel existsUnique_tiedE8
assert_pure_kernel existsUnique_tiedE8Tangent
assert_pure_kernel killing_neg_su
assert_pure_kernel killing_neg_compactE8
assert_pure_kernel killing_neg_tangentE8
assert_pure_kernel rank_tie_not_separate_BC
assert_pure_kernel rank_two_not_unique
assert_pure_kernel rank_two_B2
assert_pure_kernel dim_120_not_unique
assert_pure_kernel dim_528_not_unique
assert_pure_kernel tiedSU_eleven_dim_accepts_A10_D8
assert_pure_kernel tiedSU_eleven_D8_iff

#print axioms s919_A1_hasDynkinType
#print axioms tiedE8_iff_tangent
#print axioms tiedSU_dim
#print axioms su_exp_surjective
#print axioms s919_A1_fails_tie_SU3
#print axioms s919_A1_fails_tie_E8
#print axioms s919_A1_fails_tie_SU
#print axioms s919_A1_tied_SU2
#print axioms eq_A1_of_dim_three
#print axioms eq_A2_of_dim_eight
#print axioms eq_E8_of_dim_248
#print axioms tiedSU_two_iff
#print axioms tiedSU_three_iff
#print axioms tiedE8_iff
#print axioms existsUnique_tiedSU_two
#print axioms existsUnique_tiedSU_three
#print axioms existsUnique_tiedE8
#print axioms existsUnique_tiedE8Tangent
#print axioms killing_neg_su
#print axioms killing_neg_compactE8
#print axioms killing_neg_tangentE8
#print axioms rank_tie_not_separate_BC
#print axioms rank_two_not_unique
#print axioms rank_two_B2
#print axioms dim_120_not_unique
#print axioms dim_528_not_unique
#print axioms tiedSU_eleven_dim_accepts_A10_D8
#print axioms tiedSU_eleven_D8_iff

end PhysProof.S1063RQ1
