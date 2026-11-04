import PhysProof.Targets.GridCircuitBoundary
import PhysProof.Physics.Quantum.GridEntropy
import PhysProof.Physics.Quantum.GridEntropySubadditivity
import PhysProof.Physics.Quantum.GridEntropySubmodularity
import PhysProof.Physics.Quantum.GridEntropyRegionDistance
import PhysProof.Physics.Quantum.GridEntropyConditional
import PhysProof.Physics.Quantum.GridEntropyRegionStability
import PhysProof.Physics.Quantum.GridEntropyConditionerStability
import PhysProof.Util.AssertPureKernel

/-!
# Edge isoperimetry on the open grid and a boundary-squared entropy law

This file proves a uniform edge-isoperimetric inequality on the open `L × L`
grid: for every region `A`,

  `2 * min |A| |Aᶜ| ≤ (number of forward edges crossing A)²`,

with no dependence on `L`. Combined with the two volume bounds of
`GridEntropy` (`S(A) ≤ |A| log q` and `S(A) ≤ |Aᶜ| log q`) and the identity
`card_crossingEdge` (crossing edges = `boundary A`), it gives, for every
normalized grid vector `Ω`,

  `vonNeumannEntropy Ω A ≤ (log q / 2) * boundary A ^ 2`.

What this is and is not:

* It is uniform in the lattice size `L`, but it is QUADRATIC in the boundary.
  The open target `uniform_area_law_unconditional`
  (`PhysProof/Targets/GridAreaLaw.lean`) asks for a bound LINEAR in the
  boundary, `S(A) ≤ C * boundary A`.
* No Hamiltonian, ground-state, or spectral-gap hypothesis is used: the law
  holds for every unit vector. The gap premise of `UniformAreaLaw` plays no
  role here.
* This file does not prove or weaken `uniform_area_law_unconditional`; that
  declaration stays an open, admitted target and this file does not edit it.
* Remark (formalized in companion and child modules `GridArbitraryCut`,
  `GridStripSharpness`, `GridMaximalCut`, `GridHalfCut`,
  `GridAllStateAreaObstruction`, `GridQuditAreaObstruction`,
  `GridCircuitDepthLowerBound`, `GridQuditCircuitDepth`,
  `GridEntropyContinuity`, `GridCircuitDepthRobustness`, `GridLayerOrder`,
  `GridCheegerProfile`, and `GridCheeger`): for a law about every unit vector the square
  cannot be removed when `q ≥ 2` and `L ≥ 2`. Every cut `A` and `q > 0` admits
  a normalized state attaining `min |A| |Aᶜ| * log q`
  (`PhysProof.GridQuantumState.exists_state_entropy_eq_min_volume` in
  `GridArbitraryCut`). In particular, for any `0 < k` with `2 * k ≤ L` and
  `q > 0` (including odd `L`), the proper row-prefix strip
  `GridAreaLaw.rowPrefix L k` of the first `k` rows has `k * L` sites, at least
  as many complement sites, and `L` crossing edges
  (`GridAreaLaw.boundary_rowPrefix`), and a single normalized state attains both
  entropy `k * L * log q = (k * log q) * boundary` and complementary mutual
  information `(2 * k * log q) * boundary`
  (`GridAreaLaw.exists_rowPrefix_entropy_mutualInfo_saturation` in
  `GridStripSharpness`; `GridCheegerProfile.profile_cheeger` and
  `GridCheeger.min_card_le_half_mul_boundary` /
  `GridCheeger.all_state_entropy_boundary_iff` prove the exact finite-grid
  Cheeger inequality `min |A| |Aᶜ| ≤ ⌊L/2⌋ * boundary A` and the iff
  characterization `C ≥ ⌊L/2⌋ * log q` of the optimal fixed-`L` all-state
  entropy and disjoint-region mutual-information coefficient).
  For balanced cuts (`|A| = |Aᶜ|`) on even `L = 2n` (`GridHalfCut.halfGrid`),
  `GridMaximalCut.maximalCutState` attains `(log q / 2) * L²`, matching the
  quadratic bound proved here
  (`GridAllStateAreaObstruction.exists_halfGrid_entropy_eq_half_log_boundary_sq`,
  `GridQuditAreaObstruction.exists_halfGrid_qudit_entropy_mutualInfo_saturation`),
  defeating any uniform all-state linear entropy or disjoint-region
  mutual-information bound for any fixed `q ≥ 2`
  (`GridAllStateAreaObstruction.not_uniform_all_state_linear_entropy_bound`,
  `GridQuditAreaObstruction.not_uniform_all_state_qudit_linear_entropy_bound`,
  `GridQuditAreaObstruction.not_uniform_all_state_qudit_linear_mutualInfo_bound`),
  forcing nearest-neighbor disjoint-support circuit preparation depth
  `n ≤ 2 * depth` (`GridCircuitDepthLowerBound.depth_ge_of_prepares_maximalCut`,
  `GridQuditCircuitDepth.depth_ge_of_prepares_maximalCut_qudit`, with
  within-layer schedule invariance in
  `GridLayerOrder.runEdgeLayers_eq_of_layerwise_perm`), and separating a
  hard state on side `4D + 2` by a positive vector-norm gap from every
  depth-`≤ D` circuit output
  (`GridCircuitDepthRobustness.exists_qudit_state_norm_separated_from_bounded_depth`).
  A linear law must therefore restrict which states it covers; `UniformAreaLaw`
  does so through its Hamiltonian, ground-state and gap hypotheses. The checked
  theorem `isoperimetry_equality_two_by_two` below shows the isoperimetric
  constant `2` is attained at `L = 2` (and `GridHalfCut.isoperimetry_equality_halfGrid`
  checks every positive even `L = 2n`).

Proof outline of the isoperimetric inequality:
1. a discrete intermediate-value lemma on `ℕ`;
2. every grid line (row or column) that meets both `A` and `Aᶜ` carries a
   crossing edge lying on that line;
3. row-type and column-type crossing edges are distinguishable and identify
   their line, so (#crossing rows) + (#crossing columns) ≤ #crossing edges;
4. crossing `A` and crossing `Aᶜ` are the same edges;
5. case split: if `A` (or `Aᶜ`) contains no full line it sits inside the
   product of its crossing rows and columns, giving `4|A| ≤ (r + c)²`; if both
   contain full lines, those lines are parallel and every perpendicular line
   crosses, giving `L ≤ #crossing edges` and `2 min ≤ L²`.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-! ## (1) A discrete intermediate-value lemma -/

/-- Auxiliary form: a change of truth value between `a` and `a + n` happens at
some single step inside `[a, a + n]`. -/
theorem exists_flip_aux {P : ℕ → Prop} :
    ∀ n a : ℕ, ¬ (P a ↔ P (a + n)) →
      ∃ k, a ≤ k ∧ k + 1 ≤ a + n ∧ ¬ (P k ↔ P (k + 1))
  | 0, a, h => absurd Iff.rfl h
  | n + 1, a, h => by
    by_cases hn : P (a + n) ↔ P (a + n + 1)
    · obtain ⟨k, hk1, hk2, hk⟩ := exists_flip_aux n a (fun h' => h (h'.trans hn))
      exact ⟨k, hk1, by omega, hk⟩
    · exact ⟨a + n, by omega, by omega, hn⟩

/-- Discrete intermediate-value lemma: if `P a` holds and `P b` fails, the truth
value of `P` flips at some single step between `min a b` and `max a b`. -/
theorem exists_flip {P : ℕ → Prop} {a b : ℕ} (ha : P a) (hb : ¬ P b) :
    ∃ k, min a b ≤ k ∧ k + 1 ≤ max a b ∧ ¬ (P k ↔ P (k + 1)) := by
  rcases le_total a b with hab | hab
  · obtain ⟨k, h1, h2, hk⟩ := exists_flip_aux (P := P) (b - a) a
      (by rw [Nat.add_sub_cancel' hab]; exact fun h => hb (h.mp ha))
    exact ⟨k, by rw [min_eq_left hab]; exact h1, by rw [max_eq_right hab]; omega, hk⟩
  · obtain ⟨k, h1, h2, hk⟩ := exists_flip_aux (P := P) (a - b) b
      (by rw [Nat.add_sub_cancel' hab]; exact fun h => hb (h.mpr ha))
    exact ⟨k, by rw [min_eq_right hab]; exact h1, by rw [max_eq_left hab]; omega, hk⟩

variable {L : ℕ}

/-! ## (2) Every mixed grid line carries a crossing edge -/

/-- A row (fixed first coordinate `i`) meeting both `A` and its complement
carries a crossing edge `((i, k), (i, k + 1))`. -/
theorem exists_rowEdge_crossing (A : Finset (Vertex L)) (i : Fin L) {j j' : Fin L}
    (hj : (i, j) ∈ A) (hj' : (i, j') ∉ A) :
    ∃ (k k' : Fin L) (hk : k.val + 1 = k'.val),
      Crosses (⟨((i, k), (i, k')), Or.inr ⟨rfl, hk⟩⟩ : Edge L) A := by
  let P : ℕ → Prop := fun m => ∃ h : m < L, (i, (⟨m, h⟩ : Fin L)) ∈ A
  have hPj : P j.val := ⟨j.isLt, hj⟩
  have hPj' : ¬ P j'.val := fun ⟨_, hm⟩ => hj' hm
  obtain ⟨m, -, hm, hflip⟩ := exists_flip hPj hPj'
  have hmL : m + 1 < L := lt_of_le_of_lt hm (max_lt j.isLt j'.isLt)
  have hm0 : m < L := by omega
  have e0 : P m ↔ (i, (⟨m, hm0⟩ : Fin L)) ∈ A := ⟨fun ⟨_, h⟩ => h, fun h => ⟨hm0, h⟩⟩
  have e1 : P (m + 1) ↔ (i, (⟨m + 1, hmL⟩ : Fin L)) ∈ A :=
    ⟨fun ⟨_, h⟩ => h, fun h => ⟨hmL, h⟩⟩
  refine ⟨⟨m, hm0⟩, ⟨m + 1, hmL⟩, rfl, ?_⟩
  change ((i, (⟨m, hm0⟩ : Fin L)) ∈ A ∧ (i, (⟨m + 1, hmL⟩ : Fin L)) ∉ A) ∨
    ((i, (⟨m, hm0⟩ : Fin L)) ∉ A ∧ (i, (⟨m + 1, hmL⟩ : Fin L)) ∈ A)
  rw [e0, e1] at hflip
  tauto

/-- A column (fixed second coordinate `j`) meeting both `A` and its complement
carries a crossing edge `((k, j), (k + 1, j))`. -/
theorem exists_colEdge_crossing (A : Finset (Vertex L)) (j : Fin L) {i i' : Fin L}
    (hi : (i, j) ∈ A) (hi' : (i', j) ∉ A) :
    ∃ (k k' : Fin L) (hk : k.val + 1 = k'.val),
      Crosses (⟨((k, j), (k', j)), Or.inl ⟨hk, rfl⟩⟩ : Edge L) A := by
  let P : ℕ → Prop := fun m => ∃ h : m < L, ((⟨m, h⟩ : Fin L), j) ∈ A
  have hPi : P i.val := ⟨i.isLt, hi⟩
  have hPi' : ¬ P i'.val := fun ⟨_, hm⟩ => hi' hm
  obtain ⟨m, -, hm, hflip⟩ := exists_flip hPi hPi'
  have hmL : m + 1 < L := lt_of_le_of_lt hm (max_lt i.isLt i'.isLt)
  have hm0 : m < L := by omega
  have e0 : P m ↔ ((⟨m, hm0⟩ : Fin L), j) ∈ A := ⟨fun ⟨_, h⟩ => h, fun h => ⟨hm0, h⟩⟩
  have e1 : P (m + 1) ↔ ((⟨m + 1, hmL⟩ : Fin L), j) ∈ A :=
    ⟨fun ⟨_, h⟩ => h, fun h => ⟨hmL, h⟩⟩
  refine ⟨⟨m, hm0⟩, ⟨m + 1, hmL⟩, rfl, ?_⟩
  change (((⟨m, hm0⟩ : Fin L), j) ∈ A ∧ ((⟨m + 1, hmL⟩ : Fin L), j) ∉ A) ∨
    (((⟨m, hm0⟩ : Fin L), j) ∉ A ∧ ((⟨m + 1, hmL⟩ : Fin L), j) ∈ A)
  rw [e0, e1] at hflip
  tauto

/-! ## (3) Counting crossing lines against crossing edges -/

/-- Rows (first coordinates) meeting both `A` and `Aᶜ`. -/
def rowsCrossing (A : Finset (Vertex L)) : Finset (Fin L) :=
  Finset.univ.filter (fun i => (∃ j, (i, j) ∈ A) ∧ ∃ j, (i, j) ∉ A)

/-- Columns (second coordinates) meeting both `A` and `Aᶜ`. -/
def colsCrossing (A : Finset (Vertex L)) : Finset (Fin L) :=
  Finset.univ.filter (fun j => (∃ i, (i, j) ∈ A) ∧ ∃ i, (i, j) ∉ A)

/-- A crossing row carries a crossing edge whose two ends both have first coordinate `i`. -/
theorem exists_crossingEdge_of_mem_rowsCrossing {A : Finset (Vertex L)} {i : Fin L}
    (hi : i ∈ rowsCrossing A) :
    ∃ e : CrossingEdge A, e.val.val.1.1 = i ∧ e.val.val.2.1 = i := by
  obtain ⟨-, ⟨j, hj⟩, ⟨j', hj'⟩⟩ := Finset.mem_filter.mp hi
  obtain ⟨k, k', hk, hc⟩ := exists_rowEdge_crossing A i hj hj'
  exact ⟨⟨_, hc⟩, rfl, rfl⟩

/-- A crossing column carries a crossing edge with second coordinate `j` at both ends
and different first coordinates at its two ends. -/
theorem exists_crossingEdge_of_mem_colsCrossing {A : Finset (Vertex L)} {j : Fin L}
    (hj : j ∈ colsCrossing A) :
    ∃ e : CrossingEdge A, e.val.val.1.2 = j ∧ e.val.val.2.2 = j ∧
      e.val.val.1.1 ≠ e.val.val.2.1 := by
  obtain ⟨-, ⟨i, hi⟩, ⟨i', hi'⟩⟩ := Finset.mem_filter.mp hj
  obtain ⟨k, k', hk, hc⟩ := exists_colEdge_crossing A j hi hi'
  refine ⟨⟨_, hc⟩, rfl, rfl, ?_⟩
  change k ≠ k'
  intro h
  subst h
  omega

/-- The grid line an edge lies on: a row edge (equal first coordinates) is sent
to its row, a column edge to its column. -/
def lineOf (e : Edge L) : Fin L ⊕ Fin L :=
  if e.val.1.1 = e.val.2.1 then Sum.inl e.val.1.1 else Sum.inr e.val.1.2

/-- Each crossing line carries its own crossing edge, so crossing lines are at
most crossing edges. -/
theorem card_rowsCrossing_add_card_colsCrossing_le (A : Finset (Vertex L)) :
    (rowsCrossing A).card + (colsCrossing A).card ≤ Fintype.card (CrossingEdge A) := by
  have hsub : (rowsCrossing A).disjSum (colsCrossing A) ⊆
      Finset.univ.image (fun e : CrossingEdge A => lineOf e.val) := by
    intro x hx
    rcases x with i | j
    · rw [Finset.inl_mem_disjSum] at hx
      obtain ⟨e, he1, he2⟩ := exists_crossingEdge_of_mem_rowsCrossing hx
      exact Finset.mem_image.mpr ⟨e, Finset.mem_univ _, by simp [lineOf, he1, he2]⟩
    · rw [Finset.inr_mem_disjSum] at hx
      obtain ⟨e, he1, -, hne⟩ := exists_crossingEdge_of_mem_colsCrossing hx
      exact Finset.mem_image.mpr ⟨e, Finset.mem_univ _, by simp [lineOf, hne, he1]⟩
  calc (rowsCrossing A).card + (colsCrossing A).card
      = ((rowsCrossing A).disjSum (colsCrossing A)).card := (Finset.card_disjSum _ _).symm
    _ ≤ (Finset.univ.image (fun e : CrossingEdge A => lineOf e.val)).card :=
      Finset.card_le_card hsub
    _ ≤ (Finset.univ : Finset (CrossingEdge A)).card := Finset.card_image_le
    _ = Fintype.card (CrossingEdge A) := Finset.card_univ

/-! ## (4) Crossing is symmetric under complement -/

theorem crosses_compl_iff (e : Edge L) (A : Finset (Vertex L)) :
    Crosses e Aᶜ ↔ Crosses e A := by
  unfold Crosses
  simp only [Finset.mem_compl]
  tauto

theorem card_crossingEdge_compl (A : Finset (Vertex L)) :
    Fintype.card (CrossingEdge Aᶜ) = Fintype.card (CrossingEdge A) :=
  Fintype.card_congr (Equiv.subtypeEquivRight (fun e => crosses_compl_iff e A))

/-! ## (5) Uniform edge isoperimetry -/

/-- If `A` contains no full row and no full column, then `4 |A| ≤ cross²`. -/
theorem four_mul_card_le_crossing_sq_of_noFullLine (A : Finset (Vertex L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A) :
    4 * A.card ≤ Fintype.card (CrossingEdge A) ^ 2 := by
  have hsub : A ⊆ rowsCrossing A ×ˢ colsCrossing A := by
    rintro ⟨i, j⟩ hij
    rw [Finset.mem_product]
    exact ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, ⟨j, hij⟩, hrow i⟩,
      Finset.mem_filter.mpr ⟨Finset.mem_univ _, ⟨i, hij⟩, hcol j⟩⟩
  have h1 : A.card ≤ (rowsCrossing A).card * (colsCrossing A).card := by
    rw [← Finset.card_product]
    exact Finset.card_le_card hsub
  have h2 := card_rowsCrossing_add_card_colsCrossing_le A
  have h3 := four_mul_le_sq_add (rowsCrossing A).card (colsCrossing A).card
  have h4 : ((rowsCrossing A).card + (colsCrossing A).card) ^ 2 ≤
      Fintype.card (CrossingEdge A) ^ 2 := Nat.pow_le_pow_left h2 2
  calc 4 * A.card ≤ 4 * ((rowsCrossing A).card * (colsCrossing A).card) :=
        Nat.mul_le_mul_left 4 h1
    _ = 4 * (rowsCrossing A).card * (colsCrossing A).card := by ring
    _ ≤ ((rowsCrossing A).card + (colsCrossing A).card) ^ 2 := h3
    _ ≤ Fintype.card (CrossingEdge A) ^ 2 := h4

/-- A full row inside `A` and a full row inside `Aᶜ` make every column cross. -/
theorem le_card_crossingEdge_of_full_rows (A : Finset (Vertex L)) {i i' : Fin L}
    (hi : ∀ j, (i, j) ∈ A) (hi' : ∀ j, (i', j) ∉ A) :
    L ≤ Fintype.card (CrossingEdge A) := by
  have hc : colsCrossing A = Finset.univ := by
    apply Finset.eq_univ_of_forall
    intro j
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, ⟨i, hi j⟩, ⟨i', hi' j⟩⟩
  have h := card_rowsCrossing_add_card_colsCrossing_le A
  rw [hc, Finset.card_univ, Fintype.card_fin] at h
  omega

/-- A full column inside `A` and a full column inside `Aᶜ` make every row cross. -/
theorem le_card_crossingEdge_of_full_cols (A : Finset (Vertex L)) {j j' : Fin L}
    (hj : ∀ i, (i, j) ∈ A) (hj' : ∀ i, (i, j') ∉ A) :
    L ≤ Fintype.card (CrossingEdge A) := by
  have hr : rowsCrossing A = Finset.univ := by
    apply Finset.eq_univ_of_forall
    intro i
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, ⟨j, hj i⟩, ⟨j', hj' i⟩⟩
  have h := card_rowsCrossing_add_card_colsCrossing_le A
  rw [hr, Finset.card_univ, Fintype.card_fin] at h
  omega

/-- **Uniform edge isoperimetry on the open grid.** For every `L` and every region
`A`, twice the smaller side is at most the square of the number of crossing edges. -/
theorem two_mul_min_card_le_crossing_sq (A : Finset (Vertex L)) :
    2 * min A.card Aᶜ.card ≤ Fintype.card (CrossingEdge A) ^ 2 := by
  have hmA := min_le_left A.card Aᶜ.card
  have hmB := min_le_right A.card Aᶜ.card
  by_cases hA : (∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∉ A)
  · have h := four_mul_card_le_crossing_sq_of_noFullLine A hA.1 hA.2
    omega
  by_cases hB : (∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∈ A)
  · have h := four_mul_card_le_crossing_sq_of_noFullLine Aᶜ
      (fun i => by
        obtain ⟨j, hj⟩ := hB.1 i
        exact ⟨j, fun h => Finset.mem_compl.mp h hj⟩)
      (fun j => by
        obtain ⟨i, hi⟩ := hB.2 j
        exact ⟨i, fun h => Finset.mem_compl.mp h hi⟩)
    rw [card_crossingEdge_compl] at h
    omega
  -- Both `A` and `Aᶜ` contain a full line; they must be parallel.
  have hL : L ≤ Fintype.card (CrossingEdge A) := by
    rw [not_and_or] at hA hB
    simp only [not_forall, not_exists, not_not] at hA hB
    rcases hA with ⟨i, hi⟩ | ⟨j, hj⟩ <;> rcases hB with ⟨i', hi'⟩ | ⟨j', hj'⟩
    · exact le_card_crossingEdge_of_full_rows A hi hi'
    · exact absurd (hi j') (hj' i)
    · exact absurd (hj i') (hi' j)
    · exact le_card_crossingEdge_of_full_cols A hj hj'
  have hsum : A.card + Aᶜ.card = L * L := by
    rw [Finset.card_add_card_compl]
    simp
  have hsq : L * L ≤ Fintype.card (CrossingEdge A) ^ 2 := by
    rw [sq]
    exact Nat.mul_le_mul hL hL
  omega

/-- The isoperimetric inequality in terms of the existing graph-cut `boundary`. -/
theorem two_mul_min_card_le_boundary_sq (A : Finset (Vertex L)) :
    (2 * min A.card Aᶜ.card : ℝ) ≤ boundary A ^ 2 := by
  rw [← card_crossingEdge]
  exact_mod_cast two_mul_min_card_le_crossing_sq A

/-! ## (6) A boundary-squared entropy law for every normalized state -/

/-- **Boundary-squared entropy law.** Every unit vector on the `L × L` grid has
`S(A) ≤ (log q / 2) * boundary A ^ 2`, uniformly in `L`. This is quadratic in the
boundary; it uses no Hamiltonian, ground-state or gap hypothesis and does not
prove the linear `UniformAreaLaw`. -/
theorem vonNeumannEntropy_le_half_log_boundary_sq {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    vonNeumannEntropy Ω A ≤ (Real.log q / 2) * boundary A ^ 2 := by
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hiso := two_mul_min_card_le_boundary_sq A
  rcases le_total A.card Aᶜ.card with h | h
  · rw [min_eq_left h] at hiso
    have hv := vonNeumannEntropy_le_volume Ω hΩ A
    have hp := mul_le_mul_of_nonneg_right hiso hlog
    nlinarith
  · rw [min_eq_right h] at hiso
    have hv := vonNeumannEntropy_le_compl_volume Ω hΩ A
    have hp := mul_le_mul_of_nonneg_right hiso hlog
    nlinarith

/-! ## (7) Cut-connectedness of the open grid and algebraic corollary for capped-perimeter regions -/

/-- The graph-cut boundary of any grid region is nonnegative. -/
theorem boundary_nonneg (A : Finset (Vertex L)) : 0 ≤ boundary A := by
  rw [← card_crossingEdge]
  positivity

/-- The graph-cut boundary is invariant under taking the complement region. -/
theorem boundary_compl (A : Finset (Vertex L)) : boundary Aᶜ = boundary A := by
  rw [← card_crossingEdge, ← card_crossingEdge, card_crossingEdge_compl]

/-- Zero crossing-edge count is equivalent to zero graph-cut boundary. -/
theorem card_crossingEdge_eq_zero_iff (A : Finset (Vertex L)) :
    Fintype.card (CrossingEdge A) = 0 ↔ boundary A = 0 := by
  rw [← card_crossingEdge, Nat.cast_eq_zero]

/-- If `boundary A = 0`, uniform edge isoperimetry forces the smaller of `|A|` and
`|Aᶜ|` to vanish. -/
theorem min_card_eq_zero_of_boundary_eq_zero {A : Finset (Vertex L)}
    (hb : boundary A = 0) : min A.card Aᶜ.card = 0 := by
  have hc : Fintype.card (CrossingEdge A) = 0 :=
    (card_crossingEdge_eq_zero_iff A).mpr hb
  have hiso := two_mul_min_card_le_crossing_sq A
  rw [hc] at hiso
  omega

/-- **Cut-connectedness of the open grid.** Any region `A` on the `L × L` grid
with `boundary A = 0` is either empty or the entire grid `Finset.univ`. -/
theorem eq_empty_or_eq_univ_of_boundary_eq_zero {A : Finset (Vertex L)}
    (hb : boundary A = 0) : A = ∅ ∨ A = Finset.univ := by
  have hmin := min_card_eq_zero_of_boundary_eq_zero hb
  rcases min_cases A.card Aᶜ.card with ⟨h, -⟩ | ⟨h, -⟩
  · rw [h] at hmin
    exact Or.inl (Finset.card_eq_zero.mp hmin)
  · rw [h] at hmin
    have hc : Aᶜ = ∅ := Finset.card_eq_zero.mp hmin
    refine Or.inr ?_
    rw [← compl_compl A, hc, Finset.compl_empty]

/-- Every region with zero boundary has zero von Neumann entanglement entropy
for any normalized state `Ω`. -/
theorem vonNeumannEntropy_eq_zero_of_boundary_eq_zero {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) {A : Finset (Vertex L)} (hb : boundary A = 0) :
    vonNeumannEntropy Ω A = 0 := by
  rcases eq_empty_or_eq_univ_of_boundary_eq_zero hb with rfl | rfl
  · exact vonNeumannEntropy_empty Ω hΩ
  · exact vonNeumannEntropy_univ Ω hΩ

/-- **Trivial algebraic corollary of the boundary-squared bound when `boundary A ≤ B` (not an area law).**
Rewriting `boundary A ^ 2 ≤ B * boundary A` in `vonNeumannEntropy_le_half_log_boundary_sq` gives
`vonNeumannEntropy Ω A ≤ ((log q / 2) * B) * boundary A` for every unit vector `Ω`, with no
Hamiltonian, ground-state, or spectral-gap hypothesis and with a prefactor proportional to the
perimeter cap `B`. -/
theorem vonNeumannEntropy_le_linear_boundary_of_boundary_le {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) {A : Finset (Vertex L)} {B : ℝ} (hB : boundary A ≤ B) :
    vonNeumannEntropy Ω A ≤ (Real.log q / 2 * B) * boundary A := by
  have hb0 : 0 ≤ boundary A := boundary_nonneg A
  have hsq : boundary A ^ 2 ≤ B * boundary A := by
    rw [sq]
    exact mul_le_mul_of_nonneg_right hB hb0
  calc vonNeumannEntropy Ω A
      ≤ (Real.log q / 2) * boundary A ^ 2 :=
        vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ A
    _ ≤ (Real.log q / 2) * (B * boundary A) :=
        mul_le_mul_of_nonneg_left hsq (by positivity)
    _ = (Real.log q / 2 * B) * boundary A := by ring

/-- The empty grid region has zero boundary. -/
@[simp] theorem boundary_empty : boundary (∅ : Finset (Vertex L)) = 0 :=
  Targets.HolographicEntropyCone.cut_empty (grid L)

/-- The full grid `Finset.univ` has zero boundary. -/
@[simp] theorem boundary_univ : boundary (Finset.univ : Finset (Vertex L)) = 0 := by
  rw [← Finset.compl_empty, boundary_compl, boundary_empty]

/-- **Submodularity of the grid boundary.** For any two grid regions `A, B`,
`boundary (A ∪ B) + boundary (A ∩ B) ≤ boundary A + boundary B`. -/
theorem boundary_submodular (A B : Finset (Vertex L)) :
    boundary (A ∪ B) + boundary (A ∩ B) ≤ boundary A + boundary B :=
  Targets.HolographicEntropyCone.cut_submodular (grid L) A B

/-- **Union subadditivity of the grid boundary.** -/
theorem boundary_union_le (A B : Finset (Vertex L)) :
    boundary (A ∪ B) ≤ boundary A + boundary B := by
  linarith [boundary_submodular A B, boundary_nonneg (A ∩ B)]

/-- **Intersection subadditivity of the grid boundary.** -/
theorem boundary_inter_le (A B : Finset (Vertex L)) :
    boundary (A ∩ B) ≤ boundary A + boundary B := by
  linarith [boundary_submodular A B, boundary_nonneg (A ∪ B)]

/-- **Finite indexed-union subadditivity of the grid boundary.** -/
theorem boundary_biUnion_le {ι : Type*} (s : Finset ι)
    (f : ι → Finset (Vertex L)) :
    boundary (s.biUnion f) ≤ ∑ i ∈ s, boundary (f i) := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    simp [boundary_empty]
  | @insert a s ha ih =>
    rw [Finset.biUnion_insert, Finset.sum_insert ha]
    linarith [boundary_union_le (f a) (s.biUnion f), ih]

/-- **Two-region union entropy bound.** The entanglement entropy of `A ∪ B` is bounded by
`(log q / 2) * (boundary A + boundary B)²`. -/
theorem vonNeumannEntropy_union_le_half_log_add_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A ∪ B) ≤ (Real.log q / 2) * (boundary A + boundary B) ^ 2 := by
  have hsub : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have h0 : 0 ≤ boundary (A ∪ B) := boundary_nonneg (A ∪ B)
  have hsq : boundary (A ∪ B) ^ 2 ≤ (boundary A + boundary B) ^ 2 :=
    sq_le_sq' (by linarith [boundary_nonneg A, boundary_nonneg B]) hsub
  exact (vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ (A ∪ B)).trans
    (mul_le_mul_of_nonneg_left hsq (by positivity))

/-- **Multi-region union entropy bound.** For any finite family `f : ι → Finset (Vertex L)`,
`vonNeumannEntropy Ω (s.biUnion f) ≤ (log q / 2) * (∑ i ∈ s, boundary (f i))²`. -/
theorem vonNeumannEntropy_biUnion_le_half_log_sum_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) {ι : Type*} (s : Finset ι)
    (f : ι → Finset (Vertex L)) :
    vonNeumannEntropy Ω (s.biUnion f) ≤ (Real.log q / 2) * (∑ i ∈ s, boundary (f i)) ^ 2 := by
  have hsub : boundary (s.biUnion f) ≤ ∑ i ∈ s, boundary (f i) := boundary_biUnion_le s f
  have h0 : 0 ≤ boundary (s.biUnion f) := boundary_nonneg (s.biUnion f)
  have hsq : boundary (s.biUnion f) ^ 2 ≤ (∑ i ∈ s, boundary (f i)) ^ 2 :=
    sq_le_sq' (by linarith) hsub
  exact (vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ (s.biUnion f)).trans
    (mul_le_mul_of_nonneg_left hsq (by positivity))

/-- **Posimodularity (set-difference submodularity) of the grid boundary.** For any two grid
regions `A, B`, `boundary (A \ B) + boundary (B \ A) ≤ boundary A + boundary B`. -/
theorem boundary_sdiff_add_boundary_sdiff_le (A B : Finset (Vertex L)) :
    boundary (A \ B) + boundary (B \ A) ≤ boundary A + boundary B := by
  have hsub := boundary_submodular A (Bᶜ)
  have hsdiff1 : A ∩ Bᶜ = A \ B := (Finset.sdiff_eq_inter_compl A B).symm
  have hsdiff2 : (A ∪ Bᶜ)ᶜ = B \ A := by
    ext v
    simp [and_comm]
  have hcompl1 : boundary (A ∪ Bᶜ) = boundary (B \ A) := by
    rw [← boundary_compl (A ∪ Bᶜ), hsdiff2]
  have hcompl2 : boundary (Bᶜ) = boundary B := boundary_compl B
  rw [hsdiff1, hcompl1, hcompl2] at hsub
  linarith

/-- **Set-difference subadditivity of the grid boundary.** -/
theorem boundary_sdiff_le (A B : Finset (Vertex L)) :
    boundary (A \ B) ≤ boundary A + boundary B := by
  linarith [boundary_sdiff_add_boundary_sdiff_le A B, boundary_nonneg (B \ A)]

/-- **Symmetric-difference subadditivity of the grid boundary.** Posimodularity tightens the
naive factor-2 bound on `symmDiff A B = (A \ B) ∪ (B \ A)` to `boundary A + boundary B`. -/
theorem boundary_symmDiff_le (A B : Finset (Vertex L)) :
    boundary (symmDiff A B) ≤ boundary A + boundary B := by
  have hdef : symmDiff A B = (A \ B) ∪ (B \ A) := rfl
  rw [hdef]
  linarith [boundary_union_le (A \ B) (B \ A), boundary_sdiff_add_boundary_sdiff_le A B]

/-- **Triangle inequality for the grid boundary with respect to symmetric difference.** -/
theorem boundary_le_add_boundary_symmDiff (A B : Finset (Vertex L)) :
    boundary A ≤ boundary B + boundary (symmDiff A B) := by
  have hid : symmDiff B (symmDiff A B) = A := by
    ext v
    simp only [Finset.mem_symmDiff]
    tauto
  have h := boundary_symmDiff_le B (symmDiff A B)
  rwa [hid] at h

/-- **Reverse triangle inequality (Lipschitz stability) for the grid boundary:**
`|boundary A - boundary B| ≤ boundary (symmDiff A B)`. -/
theorem abs_boundary_sub_boundary_le_boundary_symmDiff (A B : Finset (Vertex L)) :
    |boundary A - boundary B| ≤ boundary (symmDiff A B) := by
  have h1 := boundary_le_add_boundary_symmDiff A B
  have h2 := boundary_le_add_boundary_symmDiff B A
  have hcomm : symmDiff B A = symmDiff A B := by
    ext v
    simp only [Finset.mem_symmDiff]
    tauto
  rw [hcomm] at h2
  exact abs_sub_le_iff.mpr ⟨by linarith, by linarith⟩

/-- **Two-region intersection entropy bound.** The entanglement entropy of `A ∩ B` is bounded by
`(log q / 2) * (boundary A + boundary B)²`. -/
theorem vonNeumannEntropy_inter_le_half_log_add_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A ∩ B) ≤ (Real.log q / 2) * (boundary A + boundary B) ^ 2 := by
  have hsub : boundary (A ∩ B) ≤ boundary A + boundary B := boundary_inter_le A B
  have hsq : boundary (A ∩ B) ^ 2 ≤ (boundary A + boundary B) ^ 2 :=
    sq_le_sq' (by linarith [boundary_nonneg A, boundary_nonneg B, boundary_nonneg (A ∩ B)]) hsub
  exact (vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ (A ∩ B)).trans
    (mul_le_mul_of_nonneg_left hsq (by positivity))

/-- **Set-difference entropy bound.** The entanglement entropy of `A \ B` is bounded by
`(log q / 2) * (boundary A + boundary B)²`. -/
theorem vonNeumannEntropy_sdiff_le_half_log_add_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A \ B) ≤ (Real.log q / 2) * (boundary A + boundary B) ^ 2 := by
  have hsub : boundary (A \ B) ≤ boundary A + boundary B := boundary_sdiff_le A B
  have hsq : boundary (A \ B) ^ 2 ≤ (boundary A + boundary B) ^ 2 :=
    sq_le_sq' (by linarith [boundary_nonneg A, boundary_nonneg B, boundary_nonneg (A \ B)]) hsub
  exact (vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ (A \ B)).trans
    (mul_le_mul_of_nonneg_left hsq (by positivity))

/-- **Symmetric-difference entropy bound.** The entanglement entropy of `symmDiff A B` is bounded by
`(log q / 2) * (boundary A + boundary B)²`. -/
theorem vonNeumannEntropy_symmDiff_le_half_log_add_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (symmDiff A B) ≤ (Real.log q / 2) * (boundary A + boundary B) ^ 2 := by
  have hsub : boundary (symmDiff A B) ≤ boundary A + boundary B := boundary_symmDiff_le A B
  have hsq : boundary (symmDiff A B) ^ 2 ≤ (boundary A + boundary B) ^ 2 :=
    sq_le_sq'
      (by linarith [boundary_nonneg A, boundary_nonneg B, boundary_nonneg (symmDiff A B)]) hsub
  exact (vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ (symmDiff A B)).trans
    (mul_le_mul_of_nonneg_left hsq (by positivity))

/-- Symmetric difference is invariant under simultaneous complementation of both regions. -/
theorem symmDiff_compl_compl (A B : Finset (Vertex L)) :
    symmDiff Aᶜ Bᶜ = symmDiff A B := by
  ext v
  simp only [Finset.mem_symmDiff, Finset.mem_compl]
  tauto

/-- Complementing the left argument complements the symmetric difference. -/
theorem symmDiff_compl_left (A B : Finset (Vertex L)) :
    symmDiff Aᶜ B = (symmDiff A B)ᶜ := by
  ext v
  simp only [Finset.mem_symmDiff, Finset.mem_compl]
  tauto

/-- Complementing the right argument complements the symmetric difference. -/
theorem symmDiff_compl_right (A B : Finset (Vertex L)) :
    symmDiff A Bᶜ = (symmDiff A B)ᶜ := by
  ext v
  simp only [Finset.mem_symmDiff, Finset.mem_compl]
  tauto

/-- The boundary of `symmDiff Aᶜ Bᶜ` equals the boundary of `symmDiff A B`. -/
theorem boundary_symmDiff_compl_compl (A B : Finset (Vertex L)) :
    boundary (symmDiff Aᶜ Bᶜ) = boundary (symmDiff A B) := by
  rw [symmDiff_compl_compl]

/-- Complementing the left region leaves the symmetric-difference boundary invariant. -/
theorem boundary_symmDiff_compl_left (A B : Finset (Vertex L)) :
    boundary (symmDiff Aᶜ B) = boundary (symmDiff A B) := by
  rw [symmDiff_compl_left, boundary_compl]

/-- Complementing the right region leaves the symmetric-difference boundary invariant. -/
theorem boundary_symmDiff_compl_right (A B : Finset (Vertex L)) :
    boundary (symmDiff A Bᶜ) = boundary (symmDiff A B) := by
  rw [symmDiff_compl_right, boundary_compl]

/-- **Pseudometric reflexivity:** `boundary (symmDiff A A) = 0`. -/
@[simp] theorem boundary_symmDiff_self (A : Finset (Vertex L)) :
    boundary (symmDiff A A) = 0 := by
  simp [boundary_empty]

/-- **Pseudometric symmetry:** `boundary (symmDiff A B) = boundary (symmDiff B A)`. -/
theorem boundary_symmDiff_comm (A B : Finset (Vertex L)) :
    boundary (symmDiff A B) = boundary (symmDiff B A) := by
  rw [symmDiff_comm]

/-- **Pseudometric triangle inequality on grid regions:**
`boundary (symmDiff A C) ≤ boundary (symmDiff A B) + boundary (symmDiff B C)`. -/
theorem boundary_symmDiff_triangle (A B C : Finset (Vertex L)) :
    boundary (symmDiff A C) ≤ boundary (symmDiff A B) + boundary (symmDiff B C) := by
  have hid : symmDiff (symmDiff A B) (symmDiff B C) = symmDiff A C := by
    ext v
    simp only [Finset.mem_symmDiff]
    tauto
  have h := boundary_symmDiff_le (symmDiff A B) (symmDiff B C)
  rwa [hid] at h

/-- **Zero-distance rigidity of the symmetric-difference boundary pseudometric:**
On the `L × L` open grid, for every `L`, `boundary (symmDiff A B) = 0` forces
`A = B` or `A = Bᶜ`. Together with `boundary_nonneg`, `boundary_symmDiff_self`,
`boundary_symmDiff_comm`, `boundary_symmDiff_triangle`, `boundary_symmDiff_compl_left` and
`boundary_symmDiff_compl_right`, this means `boundary (symmDiff · ·)` descends to a metric on grid
regions modulo global complementation `{B, Bᶜ}` (informal; no quotient type or metric is
constructed in Lean). -/
theorem eq_or_eq_compl_of_boundary_symmDiff_eq_zero {A B : Finset (Vertex L)}
    (hb : boundary (symmDiff A B) = 0) : A = B ∨ A = Bᶜ := by
  rcases eq_empty_or_eq_univ_of_boundary_eq_zero hb with h0 | huniv
  · left
    ext v
    have hv : v ∉ symmDiff A B := by simp [h0]
    simp only [Finset.mem_symmDiff] at hv
    tauto
  · right
    ext v
    have hv : v ∈ symmDiff A B := by simp [huniv]
    simp only [Finset.mem_symmDiff, Finset.mem_compl] at hv ⊢
    tauto

/-- **Pure-state entanglement entropy is constant on zero-boundary-distance equivalence classes:**
If `boundary (symmDiff A B) = 0`, then `vonNeumannEntropy Ω A = vonNeumannEntropy Ω B` for
every normalized pure state `Ω`. -/
theorem vonNeumannEntropy_eq_of_boundary_symmDiff_eq_zero {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)}
    (hb : boundary (symmDiff A B) = 0) :
    vonNeumannEntropy Ω A = vonNeumannEntropy Ω B := by
  rcases eq_or_eq_compl_of_boundary_symmDiff_eq_zero hb with rfl | rfl
  · rfl
  · exact vonNeumannEntropy_compl Ω hΩ B

/-- **Perturbation stability of the boundary-squared entropy bound:**
For any reference region `B`, the entanglement entropy of `A` is bounded by
`(log q / 2) * (boundary B + boundary (symmDiff A B))²`. -/
theorem vonNeumannEntropy_le_half_log_add_boundary_symmDiff_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω A ≤
      (Real.log q / 2) * (boundary B + boundary (symmDiff A B)) ^ 2 := by
  have hsub : boundary A ≤ boundary B + boundary (symmDiff A B) :=
    boundary_le_add_boundary_symmDiff A B
  have hsq : boundary A ^ 2 ≤ (boundary B + boundary (symmDiff A B)) ^ 2 :=
    sq_le_sq'
      (by linarith [boundary_nonneg A, boundary_nonneg B, boundary_nonneg (symmDiff A B)]) hsub
  exact (vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ A).trans
    (mul_le_mul_of_nonneg_left hsq (by positivity))

@[simp] theorem symmDiff_symmDiff_cancel_left (A B : Finset (Vertex L)) :
    symmDiff A (symmDiff A B) = B :=
  _root_.symmDiff_symmDiff_cancel_left A B

@[simp] theorem symmDiff_symmDiff_cancel_right (A B : Finset (Vertex L)) :
    symmDiff (symmDiff A B) B = A := by
  ext v
  simp only [Finset.mem_symmDiff]
  tauto

theorem symmDiff_assoc (A B C : Finset (Vertex L)) :
    symmDiff (symmDiff A B) C = symmDiff A (symmDiff B C) :=
  _root_.symmDiff_assoc A B C

@[simp] theorem symmDiff_symmDiff_right (A B C : Finset (Vertex L)) :
    symmDiff (symmDiff A C) (symmDiff B C) = symmDiff A B := by
  ext v
  simp only [Finset.mem_symmDiff]
  tauto

@[simp] theorem symmDiff_symmDiff_left (A B C : Finset (Vertex L)) :
    symmDiff (symmDiff C A) (symmDiff C B) = symmDiff A B := by
  ext v
  simp only [Finset.mem_symmDiff]
  tauto

/-- **Translation invariance of the symmetric-difference boundary pseudometric (right):**
perturbing both `A` and `B` by symmetric difference with `C` preserves their boundary distance. -/
@[simp] theorem boundary_symmDiff_symmDiff_right (A B C : Finset (Vertex L)) :
    boundary (symmDiff (symmDiff A C) (symmDiff B C)) = boundary (symmDiff A B) := by
  rw [symmDiff_symmDiff_right]

/-- **Translation invariance of the symmetric-difference boundary pseudometric (left):**
perturbing both `A` and `B` by symmetric difference with `C` preserves their boundary distance. -/
@[simp] theorem boundary_symmDiff_symmDiff_left (A B C : Finset (Vertex L)) :
    boundary (symmDiff (symmDiff C A) (symmDiff C B)) = boundary (symmDiff A B) := by
  rw [symmDiff_symmDiff_left]

/-- **Reverse triangle inequality for the symmetric-difference boundary pseudometric:**
`|boundary (symmDiff A C) - boundary (symmDiff B C)| ≤ boundary (symmDiff A B)`. -/
theorem abs_boundary_symmDiff_sub_boundary_symmDiff_le (A B C : Finset (Vertex L)) :
    |boundary (symmDiff A C) - boundary (symmDiff B C)| ≤ boundary (symmDiff A B) := by
  rw [abs_sub_le_iff]
  refine ⟨?_, ?_⟩
  · linarith [boundary_symmDiff_triangle A B C]
  · linarith [boundary_symmDiff_triangle B A C, boundary_symmDiff_comm A B]

/-- **Four-point Lipschitz inequality for the symmetric-difference boundary pseudometric:**
`|boundary (symmDiff A B) - boundary (symmDiff C D)| ≤
  boundary (symmDiff A C) + boundary (symmDiff B D)`. -/
theorem abs_boundary_symmDiff_sub_boundary_symmDiff_le_add (A B C D : Finset (Vertex L)) :
    |boundary (symmDiff A B) - boundary (symmDiff C D)| ≤
      boundary (symmDiff A C) + boundary (symmDiff B D) := by
  rw [abs_sub_le_iff]
  refine ⟨?_, ?_⟩
  · linarith [boundary_symmDiff_triangle A C B, boundary_symmDiff_triangle C D B,
      boundary_symmDiff_comm B D]
  · linarith [boundary_symmDiff_triangle C A D, boundary_symmDiff_triangle A B D,
      boundary_symmDiff_comm A C]

/-- Zero symmetric-difference boundary distance implies equal perimeter `boundary A = boundary B`. -/
theorem boundary_eq_of_boundary_symmDiff_eq_zero {A B : Finset (Vertex L)}
    (hb : boundary (symmDiff A B) = 0) : boundary A = boundary B := by
  have habs := abs_boundary_sub_boundary_le_boundary_symmDiff A B
  rw [hb] at habs
  exact sub_eq_zero.mp (abs_nonpos_iff.mp habs)

/-- **Capped-perimeter entropy corollary in a symmetric-difference ball (not an area law):**
if `B` has perimeter at most `b` and `A` lies within symmetric-difference boundary distance `c` of
`B`, then `boundary A ≤ b + c` gives `vonNeumannEntropy Ω A ≤ ((log q / 2) * (b + c)) * boundary A`
for every unit vector `Ω`, with prefactor growing with `b + c`. -/
theorem vonNeumannEntropy_le_linear_boundary_of_boundary_symmDiff_le {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} {b c : ℝ}
    (hB : boundary B ≤ b) (hd : boundary (symmDiff A B) ≤ c) :
    vonNeumannEntropy Ω A ≤ ((Real.log q / 2) * (b + c)) * boundary A := by
  apply vonNeumannEntropy_le_linear_boundary_of_boundary_le Ω hΩ
  linarith [boundary_le_add_boundary_symmDiff A B]

/-- **Capped-perimeter entropy corollary across zero-distance equivalence classes (not an area law):**
if `boundary B ≤ b` and `boundary (symmDiff A B) = 0`, then `boundary A ≤ b` gives
`vonNeumannEntropy Ω A ≤ ((log q / 2) * b) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_linear_boundary_of_boundary_symmDiff_eq_zero {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} {b : ℝ}
    (hB : boundary B ≤ b) (hd : boundary (symmDiff A B) = 0) :
    vonNeumannEntropy Ω A ≤ ((Real.log q / 2) * b) * boundary A := by
  simpa using vonNeumannEntropy_le_linear_boundary_of_boundary_symmDiff_le Ω hΩ hB (le_of_eq hd)

/-! ## (8) Bipartite mutual information on the open grid and boundary-squared bounds -/

/-- **Bipartite quantum mutual information on the `L × L` grid:**
`I_Ω(A : B) := S_Ω(A) + S_Ω(B) - S_Ω(A ∪ B)`. -/
def mutualInformation {q : ℕ} (Ω : State L q) (A B : Finset (Vertex L)) : ℝ :=
  vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B)

theorem mutualInformation_comm {q : ℕ} (Ω : State L q) (A B : Finset (Vertex L)) :
    mutualInformation Ω A B = mutualInformation Ω B A := by
  unfold mutualInformation
  rw [Finset.union_comm, add_comm]

@[simp] theorem mutualInformation_empty_left {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    mutualInformation Ω ∅ A = 0 := by
  unfold mutualInformation
  simp [vonNeumannEntropy_empty Ω hΩ]

@[simp] theorem mutualInformation_empty_right {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    mutualInformation Ω A ∅ = 0 := by
  rw [mutualInformation_comm, mutualInformation_empty_left Ω hΩ]

@[simp] theorem mutualInformation_self {q : ℕ} (Ω : State L q)
    (A : Finset (Vertex L)) :
    mutualInformation Ω A A = vonNeumannEntropy Ω A := by
  unfold mutualInformation
  rw [Finset.union_idempotent]
  ring

/-- **Pure-state bipartite mutual information across a complementary cut:**
`I_Ω(A : Aᶜ) = 2 * S_Ω(A)` for any normalized pure state `Ω`. -/
@[simp] theorem mutualInformation_compl_right {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    mutualInformation Ω A Aᶜ = 2 * vonNeumannEntropy Ω A := by
  unfold mutualInformation
  rw [Finset.union_compl, vonNeumannEntropy_univ Ω hΩ, vonNeumannEntropy_compl Ω hΩ A]
  ring

@[simp] theorem mutualInformation_compl_left {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    mutualInformation Ω Aᶜ A = 2 * vonNeumannEntropy Ω A := by
  rw [mutualInformation_comm, mutualInformation_compl_right Ω hΩ]

/-- When `A ⊆ B`, the bipartite mutual information `I_Ω(A : B)` equals `S_Ω(A)`. -/
theorem mutualInformation_subset_right {q : ℕ} (Ω : State L q)
    {A B : Finset (Vertex L)} (hAB : A ⊆ B) :
    mutualInformation Ω A B = vonNeumannEntropy Ω A := by
  unfold mutualInformation
  rw [Finset.union_eq_right.mpr hAB]
  ring

/-- When `B ⊆ A`, the bipartite mutual information `I_Ω(A : B)` equals `S_Ω(B)`. -/
theorem mutualInformation_subset_left {q : ℕ} (Ω : State L q)
    {A B : Finset (Vertex L)} (hBA : B ⊆ A) :
    mutualInformation Ω A B = vonNeumannEntropy Ω B := by
  rw [mutualInformation_comm, mutualInformation_subset_right Ω hBA]

/-- Since `vonNeumannEntropy Ω (A ∪ B) ≥ 0` on normalized states, `I_Ω(A : B)` is bounded above by
`S_Ω(A) + S_Ω(B)`. -/
theorem mutualInformation_le_add_vonNeumannEntropy {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    mutualInformation Ω A B ≤ vonNeumannEntropy Ω A + vonNeumannEntropy Ω B := by
  unfold mutualInformation
  linarith [vonNeumannEntropy_nonneg Ω hΩ (A ∪ B)]

/-- **Uniform boundary-squared upper bound on bipartite mutual information:**
`I_Ω(A : B) ≤ (log q / 2) * (boundary A² + boundary B²)` for every normalized pure state `Ω`. -/
theorem mutualInformation_le_half_log_add_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    mutualInformation Ω A B ≤
      (Real.log q / 2) * (boundary A ^ 2 + boundary B ^ 2) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ A,
    vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ B]

/-- **Rigidity of mutual information at zero symmetric-difference boundary distance (the `[NeZero L]` binder is not used by the proof):**
if `boundary (symmDiff A B) = 0`, then either `A = B` (`I_Ω(A : B) = S_Ω(A)`) or `A = Bᶜ`
(`I_Ω(A : B) = 2 * S_Ω(A)`). -/
theorem mutualInformation_eq_of_boundary_symmDiff_eq_zero [NeZero L] {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)}
    (hb : boundary (symmDiff A B) = 0) :
    mutualInformation Ω A B = vonNeumannEntropy Ω A ∨
      mutualInformation Ω A B = 2 * vonNeumannEntropy Ω A := by
  rcases eq_or_eq_compl_of_boundary_symmDiff_eq_zero hb with rfl | rfl
  · exact Or.inl (mutualInformation_self Ω A)
  · rw [mutualInformation_compl_left Ω hΩ, vonNeumannEntropy_compl Ω hΩ]
    exact Or.inr rfl

/-- **Capped-perimeter mutual-information corollary (for every unit vector, not an area law):**
if `boundary A ≤ bA` and `boundary B ≤ bB`,
then `I_Ω(A : B) ≤ (log q / 2 * bA) * boundary A + (log q / 2 * bB) * boundary B`. -/
theorem mutualInformation_le_linear_boundary_of_boundary_le {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} {bA bB : ℝ}
    (hA : boundary A ≤ bA) (hB : boundary B ≤ bB) :
    mutualInformation Ω A B ≤
      (Real.log q / 2 * bA) * boundary A + (Real.log q / 2 * bB) * boundary B := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_linear_boundary_of_boundary_le Ω hΩ hA,
    vonNeumannEntropy_le_linear_boundary_of_boundary_le Ω hΩ hB]

/-! ## (9) Quantum conditional entropy, chain rules, and two-sided boundary-squared bounds -/

/-- **Quantum conditional von Neumann entropy on the `L × L` grid:**
`S_Ω(A | B) := S_Ω(A ∪ B) - S_Ω(B)`. -/
def conditionalEntropy {q : ℕ} (Ω : State L q) (A B : Finset (Vertex L)) : ℝ :=
  vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω B

@[simp] theorem conditionalEntropy_add_mutualInformation {q : ℕ} (Ω : State L q)
    (A B : Finset (Vertex L)) :
    conditionalEntropy Ω A B + mutualInformation Ω A B = vonNeumannEntropy Ω A := by
  unfold conditionalEntropy mutualInformation
  ring

theorem mutualInformation_eq_vonNeumannEntropy_sub_conditionalEntropy {q : ℕ} (Ω : State L q)
    (A B : Finset (Vertex L)) :
    mutualInformation Ω A B = vonNeumannEntropy Ω A - conditionalEntropy Ω A B := by
  unfold conditionalEntropy mutualInformation
  ring

@[simp] theorem conditionalEntropy_empty_left {q : ℕ} (Ω : State L q)
    (B : Finset (Vertex L)) :
    conditionalEntropy Ω ∅ B = 0 := by
  unfold conditionalEntropy
  simp

@[simp] theorem conditionalEntropy_empty_right {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    conditionalEntropy Ω A ∅ = vonNeumannEntropy Ω A := by
  unfold conditionalEntropy
  simp [vonNeumannEntropy_empty Ω hΩ]

@[simp] theorem conditionalEntropy_self {q : ℕ} (Ω : State L q)
    (A : Finset (Vertex L)) :
    conditionalEntropy Ω A A = 0 := by
  unfold conditionalEntropy
  rw [Finset.union_idempotent, sub_self]

theorem conditionalEntropy_subset {q : ℕ} (Ω : State L q)
    {A B : Finset (Vertex L)} (hAB : A ⊆ B) :
    conditionalEntropy Ω A B = 0 := by
  unfold conditionalEntropy
  rw [Finset.union_eq_right.mpr hAB, sub_self]

/-- **Pure-state conditional entropy across a complementary cut:**
`S_Ω(A | Aᶜ) = -S_Ω(A)` for any normalized pure state `Ω` (negative whenever `A` is entangled
with `Aᶜ`). -/
@[simp] theorem conditionalEntropy_compl_right {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    conditionalEntropy Ω A Aᶜ = -vonNeumannEntropy Ω A := by
  unfold conditionalEntropy
  rw [Finset.union_compl, vonNeumannEntropy_univ Ω hΩ, vonNeumannEntropy_compl Ω hΩ A, zero_sub]

@[simp] theorem conditionalEntropy_compl_left {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    conditionalEntropy Ω Aᶜ A = -vonNeumannEntropy Ω A := by
  unfold conditionalEntropy
  rw [Finset.union_comm, Finset.union_compl, vonNeumannEntropy_univ Ω hΩ, zero_sub]

/-- **Tripartite conditional-entropy chain rule:**
`S_Ω(A ∪ B | C) = S_Ω(A | B ∪ C) + S_Ω(B | C)`. -/
theorem conditionalEntropy_chain_rule {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    conditionalEntropy Ω (A ∪ B) C =
      conditionalEntropy Ω A (B ∪ C) + conditionalEntropy Ω B C := by
  unfold conditionalEntropy
  rw [Finset.union_assoc]
  ring

/-- **Tripartite mutual-information / conditional-entropy chain rule:**
`I_Ω(A : B ∪ C) - I_Ω(A : C) = S_Ω(A | C) - S_Ω(A | B ∪ C)`. -/
theorem mutualInformation_chain_rule {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    mutualInformation Ω A (B ∪ C) - mutualInformation Ω A C =
      conditionalEntropy Ω A C - conditionalEntropy Ω A (B ∪ C) := by
  rw [mutualInformation_eq_vonNeumannEntropy_sub_conditionalEntropy,
    mutualInformation_eq_vonNeumannEntropy_sub_conditionalEntropy]
  ring

theorem conditionalEntropy_le_vonNeumannEntropy_union {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    conditionalEntropy Ω A B ≤ vonNeumannEntropy Ω (A ∪ B) := by
  unfold conditionalEntropy
  linarith [vonNeumannEntropy_nonneg Ω hΩ B]

theorem neg_conditionalEntropy_le_vonNeumannEntropy {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    -conditionalEntropy Ω A B ≤ vonNeumannEntropy Ω B := by
  unfold conditionalEntropy
  linarith [vonNeumannEntropy_nonneg Ω hΩ (A ∪ B)]

/-- **Upper boundary-squared bound on quantum conditional entropy:**
`S_Ω(A | B) ≤ (log q / 2) * (boundary A + boundary B)²`. -/
theorem conditionalEntropy_le_half_log_add_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    conditionalEntropy Ω A B ≤
      (Real.log q / 2) * (boundary A + boundary B) ^ 2 :=
  (conditionalEntropy_le_vonNeumannEntropy_union Ω hΩ A B).trans
    (vonNeumannEntropy_union_le_half_log_add_boundary_sq Ω hΩ A B)

/-- **Two-sided boundary-squared bound on quantum conditional entropy:**
`|S_Ω(A | B)| ≤ (log q / 2) * (boundary A + boundary B)²` for every normalized pure state `Ω`. -/
theorem abs_conditionalEntropy_le_half_log_add_boundary_sq {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    |conditionalEntropy Ω A B| ≤
      (Real.log q / 2) * (boundary A + boundary B) ^ 2 := by
  rw [abs_le]
  refine ⟨?_, conditionalEntropy_le_half_log_add_boundary_sq Ω hΩ A B⟩
  have hlog : 0 ≤ Real.log q / 2 := div_nonneg (Real.log_natCast_nonneg q) (by norm_num)
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hbB : 0 ≤ boundary B := boundary_nonneg B
  have hsq : boundary B ^ 2 ≤ (boundary A + boundary B) ^ 2 := by nlinarith
  have h1 := (neg_conditionalEntropy_le_vonNeumannEntropy Ω hΩ A B).trans
    (vonNeumannEntropy_le_half_log_boundary_sq Ω hΩ B)
  have h2 : (Real.log q / 2) * boundary B ^ 2 ≤
      (Real.log q / 2) * (boundary A + boundary B) ^ 2 :=
    mul_le_mul_of_nonneg_left hsq hlog
  linarith

/-! ## Quantum conditional mutual information and tripartite interaction information

Building on `conditionalEntropy` and `mutualInformation`, we formalize quantum conditional mutual
information `I_Ω(A : B | C) := S_Ω(A | C) - S_Ω(A | B ∪ C)` and tripartite interaction information
`I₃(A : B : C) := I_Ω(A : B) + I_Ω(A : C) - I_Ω(A : B ∪ C)` for arbitrary regions and every unit
vector `Ω` on the open `L × L` grid. We prove the 4-term and 7-term inclusion–exclusion expansions,
full $S_3$ permutation symmetry of `tripartiteInformation`, the pure-state 4-partition vanishing
identity `I₃(A : B : (A ∪ B)ᶜ) = 0` for disjoint `A, B` (from `S_Ω(Xᶜ) = S_Ω(X)`, giving
`I_Ω(A : B | (A ∪ B)ᶜ) = I_Ω(A : B)`), and boundary-squared bounds on `|I_Ω(A : B | C)|`. As above,
these identities hold for every unit vector with no Hamiltonian, ground-state, or spectral-gap
hypothesis and do not contribute to `uniform_area_law_unconditional`. -/

/-- **Quantum conditional mutual information** `I_Ω(A : B | C) := S_Ω(A | C) - S_Ω(A | B ∪ C)`
between regions `A` and `B` conditioned on `C` in a lattice state `Ω`. -/
noncomputable def conditionalMutualInformation {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) : ℝ :=
  conditionalEntropy Ω A C - conditionalEntropy Ω A (B ∪ C)

theorem conditionalMutualInformation_eq_vonNeumannEntropy {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω A B C =
      vonNeumannEntropy Ω (A ∪ C) + vonNeumannEntropy Ω (B ∪ C) -
        vonNeumannEntropy Ω (A ∪ B ∪ C) - vonNeumannEntropy Ω C := by
  unfold conditionalMutualInformation conditionalEntropy
  rw [Finset.union_assoc]
  ring

theorem conditionalMutualInformation_comm {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω A B C = conditionalMutualInformation Ω B A C := by
  rw [conditionalMutualInformation_eq_vonNeumannEntropy,
    conditionalMutualInformation_eq_vonNeumannEntropy,
    Finset.union_comm A B]
  ring

theorem conditionalMutualInformation_eq_mutualInformation_sub {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω A B C =
      mutualInformation Ω A (B ∪ C) - mutualInformation Ω A C := by
  rw [mutualInformation_chain_rule]
  rfl

theorem mutualInformation_union_right_eq_add_conditionalMutualInformation {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    mutualInformation Ω A (B ∪ C) =
      mutualInformation Ω A C + conditionalMutualInformation Ω A B C := by
  rw [conditionalMutualInformation_eq_mutualInformation_sub]
  ring

@[simp] theorem conditionalMutualInformation_empty_left {q : ℕ} (Ω : State L q)
    (B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω ∅ B C = 0 := by
  unfold conditionalMutualInformation
  simp

@[simp] theorem conditionalMutualInformation_empty_right {q : ℕ} (Ω : State L q)
    (A C : Finset (Vertex L)) :
    conditionalMutualInformation Ω A ∅ C = 0 := by
  rw [conditionalMutualInformation_comm, conditionalMutualInformation_empty_left]

@[simp] theorem conditionalMutualInformation_empty_cond {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    conditionalMutualInformation Ω A B ∅ = mutualInformation Ω A B := by
  rw [conditionalMutualInformation_eq_mutualInformation_sub,
    Finset.union_empty, mutualInformation_empty_right Ω hΩ A, sub_zero]

theorem conditionalMutualInformation_subset_left {q : ℕ} (Ω : State L q)
    {A B C : Finset (Vertex L)} (hAC : A ⊆ C) :
    conditionalMutualInformation Ω A B C = 0 := by
  unfold conditionalMutualInformation
  rw [conditionalEntropy_subset Ω hAC,
    conditionalEntropy_subset Ω (hAC.trans Finset.subset_union_right), sub_self]

theorem conditionalMutualInformation_subset_right {q : ℕ} (Ω : State L q)
    {A B C : Finset (Vertex L)} (hBC : B ⊆ C) :
    conditionalMutualInformation Ω A B C = 0 := by
  rw [conditionalMutualInformation_comm]
  exact conditionalMutualInformation_subset_left Ω hBC

@[simp] theorem conditionalMutualInformation_self {q : ℕ} (Ω : State L q)
    (A C : Finset (Vertex L)) :
    conditionalMutualInformation Ω A A C = conditionalEntropy Ω A C := by
  unfold conditionalMutualInformation
  rw [conditionalEntropy_subset Ω (Finset.subset_union_left : A ⊆ A ∪ C), sub_zero]

/-- **Tripartite interaction information**
`I₃(A : B : C) := I_Ω(A : B) + I_Ω(A : C) - I_Ω(A : B ∪ C)` for arbitrary regions `A, B, C` and
state `Ω` (combinatorially the inclusion–exclusion combination of `S_Ω`, with no area-law or
topological-order assumption). -/
noncomputable def tripartiteInformation {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) : ℝ :=
  mutualInformation Ω A B + mutualInformation Ω A C - mutualInformation Ω A (B ∪ C)

theorem tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation
    {q : ℕ} (Ω : State L q) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω A B C =
      mutualInformation Ω A B - conditionalMutualInformation Ω A B C := by
  unfold tripartiteInformation
  rw [conditionalMutualInformation_eq_mutualInformation_sub]
  ring

/-- **Seven-term inclusion–exclusion expansion of `tripartiteInformation`:**
`I₃(A : B : C) = S(A) + S(B) + S(C) - S(A ∪ B) - S(A ∪ C) - S(B ∪ C) + S(A ∪ B ∪ C)`. -/
theorem tripartiteInformation_eq_vonNeumannEntropy {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω A B C =
      vonNeumannEntropy Ω A + vonNeumannEntropy Ω B + vonNeumannEntropy Ω C -
        vonNeumannEntropy Ω (A ∪ B) - vonNeumannEntropy Ω (A ∪ C) -
        vonNeumannEntropy Ω (B ∪ C) + vonNeumannEntropy Ω (A ∪ B ∪ C) := by
  unfold tripartiteInformation mutualInformation
  rw [Finset.union_assoc]
  ring

theorem tripartiteInformation_comm_right {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω A B C = tripartiteInformation Ω A C B := by
  unfold tripartiteInformation
  rw [Finset.union_comm B C]
  ring

theorem tripartiteInformation_comm_left {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω A B C = tripartiteInformation Ω B A C := by
  rw [tripartiteInformation_eq_vonNeumannEntropy,
    tripartiteInformation_eq_vonNeumannEntropy,
    Finset.union_comm A B]
  ring

theorem tripartiteInformation_rotate {q : ℕ} (Ω : State L q)
    (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω A B C = tripartiteInformation Ω B C A := by
  rw [tripartiteInformation_comm_left, tripartiteInformation_comm_right]

@[simp] theorem tripartiteInformation_empty_left {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (B C : Finset (Vertex L)) :
    tripartiteInformation Ω ∅ B C = 0 := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation,
    mutualInformation_empty_left Ω hΩ B, conditionalMutualInformation_empty_left, sub_self]

@[simp] theorem tripartiteInformation_empty_mid {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A C : Finset (Vertex L)) :
    tripartiteInformation Ω A ∅ C = 0 := by
  rw [tripartiteInformation_comm_left, tripartiteInformation_empty_left Ω hΩ]

@[simp] theorem tripartiteInformation_empty_right {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    tripartiteInformation Ω A B ∅ = 0 := by
  rw [tripartiteInformation_comm_right, tripartiteInformation_empty_mid Ω hΩ]

/-- **Pure-state 4-partition vanishing of tripartite interaction information:**
for any normalized pure state `Ω` and disjoint regions `A, B`,
`I₃(A : B : (A ∪ B)ᶜ) = 0`. -/
theorem tripartiteInformation_compl_union_eq_zero {q : ℕ} (Ω : State L q)
    (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} (hAB : Disjoint A B) :
    tripartiteInformation Ω A B (A ∪ B)ᶜ = 0 := by
  have hAC : A ∪ (A ∪ B)ᶜ = Bᶜ := by
    ext v
    simp only [Finset.mem_union, Finset.mem_compl]
    have hd : v ∈ A → v ∉ B := fun hv => Finset.disjoint_left.mp hAB hv
    tauto
  have hBC : B ∪ (A ∪ B)ᶜ = Aᶜ := by
    ext v
    simp only [Finset.mem_union, Finset.mem_compl]
    have hd : v ∈ A → v ∉ B := fun hv => Finset.disjoint_left.mp hAB hv
    tauto
  rw [tripartiteInformation_eq_vonNeumannEntropy, hAC, hBC,
    Finset.union_compl, vonNeumannEntropy_univ Ω hΩ,
    vonNeumannEntropy_compl Ω hΩ (A ∪ B),
    vonNeumannEntropy_compl Ω hΩ B,
    vonNeumannEntropy_compl Ω hΩ A]
  ring

/-- **Pure-state duality between mutual information and conditional mutual information:**
for disjoint regions `A, B` in a normalized pure state `Ω`,
`I_Ω(A : B | (A ∪ B)ᶜ) = I_Ω(A : B)`. -/
theorem conditionalMutualInformation_compl_union_eq_mutualInformation {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} (hAB : Disjoint A B) :
    conditionalMutualInformation Ω A B (A ∪ B)ᶜ = mutualInformation Ω A B := by
  have h := tripartiteInformation_compl_union_eq_zero Ω hΩ hAB
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation] at h
  linarith

/-- **Two-sided boundary-squared bound on quantum conditional mutual information:**
`|I_Ω(A : B | C)| ≤ (log q / 2) * ((∂A + ∂C)² + (∂A + ∂B + ∂C)²)`
for any normalized pure state `Ω` and regions `A, B, C`. -/
theorem abs_conditionalMutualInformation_le_half_log_boundary_sq {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C| ≤
      (Real.log q / 2) *
        ((boundary A + boundary C) ^ 2 +
          (boundary A + boundary B + boundary C) ^ 2) := by
  unfold conditionalMutualInformation
  have hlog : 0 ≤ Real.log q / 2 := div_nonneg (Real.log_natCast_nonneg q) (by norm_num)
  have h1 := abs_conditionalEntropy_le_half_log_add_boundary_sq Ω hΩ A C
  have h2 := abs_conditionalEntropy_le_half_log_add_boundary_sq Ω hΩ A (B ∪ C)
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hbBC : 0 ≤ boundary (B ∪ C) := boundary_nonneg (B ∪ C)
  have hbu : boundary (B ∪ C) ≤ boundary B + boundary C := boundary_union_le B C
  have hsq : (boundary A + boundary (B ∪ C)) ^ 2 ≤
      (boundary A + boundary B + boundary C) ^ 2 := by nlinarith
  have h3 : (Real.log q / 2) * (boundary A + boundary (B ∪ C)) ^ 2 ≤
      (Real.log q / 2) * (boundary A + boundary B + boundary C) ^ 2 :=
    mul_le_mul_of_nonneg_left hsq hlog
  have htri := abs_sub (conditionalEntropy Ω A C) (conditionalEntropy Ω A (B ∪ C))
  linarith

/-! ## (10) Bulk no-full-line sharpening and thin-strip linear perimeter-to-volume bounds

When a region `A` on the `L × L` open grid contains neither a full row nor a full column,
`four_mul_card_le_crossing_sq_of_noFullLine` sharpens the isoperimetric constant from `2` to `4`
(`4 * |A| ≤ boundary A ^ 2`), yielding the factor-of-2 sharper bulk entropy bound
`vonNeumannEntropy Ω A ≤ (log q / 4) * boundary A ^ 2`. Furthermore, if `A` contains no full row
and is supported in a column set `S : Finset (Fin L)`, then `A ⊆ rowsCrossing A ×ˢ S` yields the
linear volume-to-perimeter bound `|A| ≤ |S| * boundary A` and the width-weighted linear-boundary
entropy bound `vonNeumannEntropy Ω A ≤ (|S| * log q) * boundary A` (and dually for row-supported
regions containing no full column). As above, these hold for every unit vector with no Hamiltonian
or spectral-gap hypothesis and do not prove `uniform_area_law_unconditional`. -/

/-- **Bulk no-full-line edge isoperimetry in terms of `boundary`:**
If `A` contains no full row and no full column, then `4 * |A| ≤ boundary A ^ 2` (factor-of-2
sharper than the general `2 * min |A| |Aᶜ| ≤ boundary A ^ 2` bound). -/
theorem four_mul_card_le_boundary_sq_of_noFullLine (A : Finset (Vertex L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A) :
    (4 * A.card : ℝ) ≤ boundary A ^ 2 := by
  rw [← card_crossingEdge]
  exact_mod_cast four_mul_card_le_crossing_sq_of_noFullLine A hrow hcol

/-- **Bulk quarter-log boundary-squared entropy bound (for every unit vector, not an area law):**
If `A` contains no full row and no full column, then `vonNeumannEntropy Ω A ≤ (log q / 4) * boundary A ^ 2`
for every normalized pure state `Ω`. -/
theorem vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A) :
    vonNeumannEntropy Ω A ≤ (Real.log q / 4) * boundary A ^ 2 := by
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hiso := four_mul_card_le_boundary_sq_of_noFullLine A hrow hcol
  have hv := vonNeumannEntropy_le_volume Ω hΩ A
  have hp := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- If `A` contains no full row and its second coordinates lie in `S : Finset (Fin L)`, then
`A ⊆ rowsCrossing A ×ˢ S`, so `A.card ≤ (rowsCrossing A).card * S.card`. -/
theorem card_le_card_rowsCrossing_mul_colSupport_of_noFullRow (A : Finset (Vertex L))
    (S : Finset (Fin L)) (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A)
    (hS : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S) :
    A.card ≤ (rowsCrossing A).card * S.card := by
  have hsub : A ⊆ rowsCrossing A ×ˢ S := by
    rintro ⟨i, j⟩ hij
    rw [Finset.mem_product]
    exact ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, ⟨j, hij⟩, hrow i⟩, hS i j hij⟩
  rw [← Finset.card_product]
  exact Finset.card_le_card hsub

/-- **Thin-strip linear volume-to-boundary bound (column-width form):**
If `A` contains no full row and its second coordinates lie in `S : Finset (Fin L)`, then
`(A.card : ℝ) ≤ S.card * boundary A`. -/
theorem card_le_colSupport_mul_boundary_of_noFullRow (A : Finset (Vertex L))
    (S : Finset (Fin L)) (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A)
    (hS : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S) :
    (A.card : ℝ) ≤ (S.card : ℝ) * boundary A := by
  have h1 := card_le_card_rowsCrossing_mul_colSupport_of_noFullRow A S hrow hS
  have h2 : (rowsCrossing A).card ≤ Fintype.card (CrossingEdge A) := by
    have h := card_rowsCrossing_add_card_colsCrossing_le A
    omega
  have h3 : A.card ≤ S.card * Fintype.card (CrossingEdge A) := by
    calc A.card ≤ (rowsCrossing A).card * S.card := h1
      _ = S.card * (rowsCrossing A).card := Nat.mul_comm _ _
      _ ≤ S.card * Fintype.card (CrossingEdge A) := Nat.mul_le_mul_left S.card h2
  rw [← card_crossingEdge]
  exact_mod_cast h3

/-- **Thin-strip linear-boundary entropy bound (column-width form, not an area law):**
If `A` contains no full row and its second coordinates lie in `S : Finset (Fin L)`, then
`vonNeumannEntropy Ω A ≤ (S.card * log q) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A)
    (hS : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S) :
    vonNeumannEntropy Ω A ≤ ((S.card : ℝ) * Real.log q) * boundary A := by
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hcard := card_le_colSupport_mul_boundary_of_noFullRow A S hrow hS
  have hv := vonNeumannEntropy_le_volume Ω hΩ A
  have hp := mul_le_mul_of_nonneg_right hcard hlog
  nlinarith

/-- If `A` contains no full column and its first coordinates lie in `R : Finset (Fin L)`, then
`A ⊆ R ×ˢ colsCrossing A`, so `A.card ≤ R.card * (colsCrossing A).card`. -/
theorem card_le_rowSupport_mul_card_colsCrossing_of_noFullCol (A : Finset (Vertex L))
    (R : Finset (Fin L)) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A)
    (hR : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    A.card ≤ R.card * (colsCrossing A).card := by
  have hsub : A ⊆ R ×ˢ colsCrossing A := by
    rintro ⟨i, j⟩ hij
    rw [Finset.mem_product]
    exact ⟨hR i j hij, Finset.mem_filter.mpr ⟨Finset.mem_univ _, ⟨i, hij⟩, hcol j⟩⟩
  rw [← Finset.card_product]
  exact Finset.card_le_card hsub

/-- **Thin-strip linear volume-to-boundary bound (row-height form):**
If `A` contains no full column and its first coordinates lie in `R : Finset (Fin L)`, then
`(A.card : ℝ) ≤ R.card * boundary A`. -/
theorem card_le_rowSupport_mul_boundary_of_noFullCol (A : Finset (Vertex L))
    (R : Finset (Fin L)) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A)
    (hR : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    (A.card : ℝ) ≤ (R.card : ℝ) * boundary A := by
  have h1 := card_le_rowSupport_mul_card_colsCrossing_of_noFullCol A R hcol hR
  have h2 : (colsCrossing A).card ≤ Fintype.card (CrossingEdge A) := by
    have h := card_rowsCrossing_add_card_colsCrossing_le A
    omega
  have h3 : A.card ≤ R.card * Fintype.card (CrossingEdge A) :=
    h1.trans (Nat.mul_le_mul_left R.card h2)
  rw [← card_crossingEdge]
  exact_mod_cast h3

/-- **Thin-strip linear-boundary entropy bound (row-height form, not an area law):**
If `A` contains no full column and its first coordinates lie in `R : Finset (Fin L)`, then
`vonNeumannEntropy Ω A ≤ (R.card * log q) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A)
    (hR : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    vonNeumannEntropy Ω A ≤ ((R.card : ℝ) * Real.log q) * boundary A := by
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hcard := card_le_rowSupport_mul_boundary_of_noFullCol A R hcol hR
  have hv := vonNeumannEntropy_le_volume Ω hΩ A
  have hp := mul_le_mul_of_nonneg_right hcard hlog
  nlinarith

/-- **Complement no-full-line edge isoperimetry:**
If `A` meets every row (`∀ i, ∃ j, (i, j) ∈ A`) and every column (`∀ j, ∃ i, (i, j) ∈ A`), then
`Aᶜ` contains no full row and no full column, so `4 * |Aᶜ| ≤ boundary A ^ 2`. -/
theorem four_mul_card_compl_le_boundary_sq_of_everyLine (A : Finset (Vertex L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ A) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ A) :
    (4 * Aᶜ.card : ℝ) ≤ boundary A ^ 2 := by
  have hrow' : ∀ i : Fin L, ∃ j, (i, j) ∉ Aᶜ := by
    intro i
    rcases hrow i with ⟨j, hj⟩
    exact ⟨j, by simpa using hj⟩
  have hcol' : ∀ j : Fin L, ∃ i, (i, j) ∉ Aᶜ := by
    intro j
    rcases hcol j with ⟨i, hi⟩
    exact ⟨i, by simpa using hi⟩
  rw [← boundary_compl A]
  exact four_mul_card_le_boundary_sq_of_noFullLine Aᶜ hrow' hcol'

/-- **Complement quarter-log boundary-squared entropy bound (for every unit vector, not an area
law):** If `A` meets every row and every column, then
`vonNeumannEntropy Ω A ≤ (log q / 4) * boundary A ^ 2` for every normalized pure state `Ω`
(via `S_Ω(A) = S_Ω(Aᶜ)` and `boundary Aᶜ = boundary A`). -/
theorem vonNeumannEntropy_le_quarter_log_boundary_sq_of_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ A) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ A) :
    vonNeumannEntropy Ω A ≤ (Real.log q / 4) * boundary A ^ 2 := by
  have hrow' : ∀ i : Fin L, ∃ j, (i, j) ∉ Aᶜ := by
    intro i
    rcases hrow i with ⟨j, hj⟩
    exact ⟨j, by simpa using hj⟩
  have hcol' : ∀ j : Fin L, ∃ i, (i, j) ∉ Aᶜ := by
    intro j
    rcases hcol j with ⟨i, hi⟩
    exact ⟨i, by simpa using hi⟩
  rw [← vonNeumannEntropy_compl Ω hΩ A, ← boundary_compl A]
  exact vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine Ω hΩ Aᶜ hrow' hcol'

/-- **Two-sided no-full-line / every-line edge isoperimetry:**
Whenever either `A` contains no full row and no full column, or `A` meets every row and every
column, the minimum volume satisfies `4 * min |A| |Aᶜ| ≤ boundary A ^ 2` (factor-of-2 sharper
than `two_mul_min_card_le_boundary_sq`). -/
theorem four_mul_min_card_le_boundary_sq_of_noFullLine_or_everyLine (A : Finset (Vertex L))
    (h : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∉ A)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∈ A))) :
    (4 * min A.card Aᶜ.card : ℝ) ≤ boundary A ^ 2 := by
  rcases h with ⟨hrow, hcol⟩ | ⟨hrow, hcol⟩
  · have hm : ((min A.card Aᶜ.card : ℕ) : ℝ) ≤ A.card := Nat.cast_le.mpr (min_le_left A.card Aᶜ.card)
    linarith [four_mul_card_le_boundary_sq_of_noFullLine A hrow hcol]
  · have hm : ((min A.card Aᶜ.card : ℕ) : ℝ) ≤ Aᶜ.card :=
      Nat.cast_le.mpr (min_le_right A.card Aᶜ.card)
    linarith [four_mul_card_compl_le_boundary_sq_of_everyLine A hrow hcol]

/-- **Two-sided quarter-log boundary-squared entropy bound (for every unit vector, not an area
law):** Whenever either `A` contains no full row and no full column, or `A` meets every row and
every column, `vonNeumannEntropy Ω A ≤ (log q / 4) * boundary A ^ 2` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine_or_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L))
    (h : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∉ A)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∈ A))) :
    vonNeumannEntropy Ω A ≤ (Real.log q / 4) * boundary A ^ 2 := by
  rcases h with ⟨hrow, hcol⟩ | ⟨hrow, hcol⟩
  · exact vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine Ω hΩ A hrow hcol
  · exact vonNeumannEntropy_le_quarter_log_boundary_sq_of_everyLine Ω hΩ A hrow hcol

/-- **Sharpened boundary-squared mutual-information bound for bulk regions:**
If `A` and `B` each contain no full row and no full column, then
`mutualInformation Ω A B ≤ (log q / 4) * (boundary A ^ 2 + boundary B ^ 2)` for every unit
vector `Ω`. -/
theorem mutualInformation_le_quarter_log_add_boundary_sq_of_noFullLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L))
    (hArow : ∀ i : Fin L, ∃ j, (i, j) ∉ A) (hAcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A)
    (hBrow : ∀ i : Fin L, ∃ j, (i, j) ∉ B) (hBcol : ∀ j : Fin L, ∃ i, (i, j) ∉ B) :
    mutualInformation Ω A B ≤
      (Real.log q / 4) * (boundary A ^ 2 + boundary B ^ 2) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine Ω hΩ A hArow hAcol,
    vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine Ω hΩ B hBrow hBcol]

/-- **Sharpened complementary-cut mutual-information bound for a bulk region:**
If `A` contains no full row and no full column, then
`mutualInformation Ω A Aᶜ ≤ (log q / 2) * boundary A ^ 2` for every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_half_log_boundary_sq_of_noFullLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A) :
    mutualInformation Ω A Aᶜ ≤ (Real.log q / 2) * boundary A ^ 2 := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine Ω hΩ A hrow hcol]

/-- **Thin-strip linear-boundary complementary-cut mutual-information bound (column-width form):**
If `A` contains no full row and its second coordinates lie in `S : Finset (Fin L)`, then
`mutualInformation Ω A Aᶜ ≤ (2 * S.card * log q) * boundary A` for every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_two_colSupport_mul_log_boundary_of_noFullRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∉ A)
    (hS : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S) :
    mutualInformation Ω A Aᶜ ≤ (2 * (S.card : ℝ) * Real.log q) * boundary A := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow Ω hΩ A S hrow hS]

/-- **Thin-strip linear-boundary complementary-cut mutual-information bound (row-height form):**
If `A` contains no full column and its first coordinates lie in `R : Finset (Fin L)`, then
`mutualInformation Ω A Aᶜ ≤ (2 * R.card * log q) * boundary A` for every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_two_rowSupport_mul_log_boundary_of_noFullCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (hcol : ∀ j : Fin L, ∃ i, (i, j) ∉ A)
    (hR : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    mutualInformation Ω A Aᶜ ≤ (2 * (R.card : ℝ) * Real.log q) * boundary A := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol Ω hΩ A R hcol hR]

/-- **Complement boundary-squared mutual-information bound for percolating regions:**
If `A` and `B` each meet every row and every column, then
`mutualInformation Ω A B ≤ (log q / 4) * (boundary A ^ 2 + boundary B ^ 2)` for every unit
vector `Ω`. -/
theorem mutualInformation_le_quarter_log_add_boundary_sq_of_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L))
    (hArow : ∀ i : Fin L, ∃ j, (i, j) ∈ A) (hAcol : ∀ j : Fin L, ∃ i, (i, j) ∈ A)
    (hBrow : ∀ i : Fin L, ∃ j, (i, j) ∈ B) (hBcol : ∀ j : Fin L, ∃ i, (i, j) ∈ B) :
    mutualInformation Ω A B ≤
      (Real.log q / 4) * (boundary A ^ 2 + boundary B ^ 2) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_quarter_log_boundary_sq_of_everyLine Ω hΩ A hArow hAcol,
    vonNeumannEntropy_le_quarter_log_boundary_sq_of_everyLine Ω hΩ B hBrow hBcol]

/-- **Two-sided boundary-squared mutual-information bound across droplet and percolating regimes:**
Whenever each of `A` and `B` either contains no full row and no full column or meets every row and
every column, `mutualInformation Ω A B ≤ (log q / 4) * (boundary A ^ 2 + boundary B ^ 2)` for
every unit vector `Ω`. -/
theorem mutualInformation_le_quarter_log_add_boundary_sq_of_noFullLine_or_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∉ A)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∈ A)))
    (hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ j : Fin L, ∃ i, (i, j) ∉ B)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ j : Fin L, ∃ i, (i, j) ∈ B))) :
    mutualInformation Ω A B ≤
      (Real.log q / 4) * (boundary A ^ 2 + boundary B ^ 2) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine_or_everyLine Ω hΩ A hA,
    vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine_or_everyLine Ω hΩ B hB]

/-- **Complement-cut mutual-information bound for a percolating region:**
If `A` meets every row and every column, then
`mutualInformation Ω A Aᶜ ≤ (log q / 2) * boundary A ^ 2` for every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_half_log_boundary_sq_of_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ A) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ A) :
    mutualInformation Ω A Aᶜ ≤ (Real.log q / 2) * boundary A ^ 2 := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_quarter_log_boundary_sq_of_everyLine Ω hΩ A hrow hcol]

/-- **Two-sided complementary-cut mutual-information bound:**
Whenever either `A` contains no full row and no full column, or `A` meets every row and every
column, `mutualInformation Ω A Aᶜ ≤ (log q / 2) * boundary A ^ 2` for every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_half_log_boundary_sq_of_noFullLine_or_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L))
    (h : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∉ A)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ j : Fin L, ∃ i, (i, j) ∈ A))) :
    mutualInformation Ω A Aᶜ ≤ (Real.log q / 2) * boundary A ^ 2 := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine_or_everyLine Ω hΩ A h]

/-- **Complement thin-strip volume bound (column-width form):**
If `A` meets every row and every missing site `(i, j) ∉ A` has column `j ∈ S`, then
`|Aᶜ| ≤ |S| * boundary A`. -/
theorem card_compl_le_colSupport_mul_boundary_of_everyRow (A : Finset (Vertex L))
    (S : Finset (Fin L)) (hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ A)
    (hS : ∀ i j : Fin L, (i, j) ∉ A → j ∈ S) :
    (Aᶜ.card : ℝ) ≤ (S.card : ℝ) * boundary A := by
  have hrow' : ∀ i : Fin L, ∃ j, (i, j) ∉ Aᶜ := by
    intro i
    rcases hrow i with ⟨j, hj⟩
    exact ⟨j, by simpa using hj⟩
  have hS' : ∀ i j : Fin L, (i, j) ∈ Aᶜ → j ∈ S := by
    intro i j hij
    exact hS i j (by simpa using hij)
  rw [← boundary_compl A]
  exact card_le_colSupport_mul_boundary_of_noFullRow Aᶜ S hrow' hS'

/-- **Complement thin-strip linear-boundary entropy bound (column-width form, not an area law):**
If `A` meets every row and every missing site `(i, j) ∉ A` has column `j ∈ S`, then
`vonNeumannEntropy Ω A ≤ (|S| * log q) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ A)
    (hS : ∀ i j : Fin L, (i, j) ∉ A → j ∈ S) :
    vonNeumannEntropy Ω A ≤ ((S.card : ℝ) * Real.log q) * boundary A := by
  have hrow' : ∀ i : Fin L, ∃ j, (i, j) ∉ Aᶜ := by
    intro i
    rcases hrow i with ⟨j, hj⟩
    exact ⟨j, by simpa using hj⟩
  have hS' : ∀ i j : Fin L, (i, j) ∈ Aᶜ → j ∈ S := by
    intro i j hij
    exact hS i j (by simpa using hij)
  rw [← vonNeumannEntropy_compl Ω hΩ A, ← boundary_compl A]
  exact vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow Ω hΩ Aᶜ S hrow' hS'

/-- **Complement thin-strip volume bound (row-height form):**
If `A` meets every column and every missing site `(i, j) ∉ A` has row `i ∈ R`, then
`|Aᶜ| ≤ |R| * boundary A`. -/
theorem card_compl_le_rowSupport_mul_boundary_of_everyCol (A : Finset (Vertex L))
    (R : Finset (Fin L)) (hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ A)
    (hR : ∀ i j : Fin L, (i, j) ∉ A → i ∈ R) :
    (Aᶜ.card : ℝ) ≤ (R.card : ℝ) * boundary A := by
  have hcol' : ∀ j : Fin L, ∃ i, (i, j) ∉ Aᶜ := by
    intro j
    rcases hcol j with ⟨i, hi⟩
    exact ⟨i, by simpa using hi⟩
  have hR' : ∀ i j : Fin L, (i, j) ∈ Aᶜ → i ∈ R := by
    intro i j hij
    exact hR i j (by simpa using hij)
  rw [← boundary_compl A]
  exact card_le_rowSupport_mul_boundary_of_noFullCol Aᶜ R hcol' hR'

/-- **Complement thin-strip linear-boundary entropy bound (row-height form, not an area law):**
If `A` meets every column and every missing site `(i, j) ∉ A` has row `i ∈ R`, then
`vonNeumannEntropy Ω A ≤ (|R| * log q) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ A)
    (hR : ∀ i j : Fin L, (i, j) ∉ A → i ∈ R) :
    vonNeumannEntropy Ω A ≤ ((R.card : ℝ) * Real.log q) * boundary A := by
  have hcol' : ∀ j : Fin L, ∃ i, (i, j) ∉ Aᶜ := by
    intro j
    rcases hcol j with ⟨i, hi⟩
    exact ⟨i, by simpa using hi⟩
  have hR' : ∀ i j : Fin L, (i, j) ∈ Aᶜ → i ∈ R := by
    intro i j hij
    exact hR i j (by simpa using hij)
  rw [← vonNeumannEntropy_compl Ω hΩ A, ← boundary_compl A]
  exact vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol Ω hΩ Aᶜ R hcol' hR'

/-- **Complement thin-strip mutual-information bound (column-width form, not an area law):**
If `A` meets every row and every missing site `(i, j) ∉ A` has column `j ∈ S`, then
`mutualInformation Ω A Aᶜ ≤ (2 * |S| * log q) * boundary A` for every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_two_colSupport_compl_log_boundary_of_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ A)
    (hS : ∀ i j : Fin L, (i, j) ∉ A → j ∈ S) :
    mutualInformation Ω A Aᶜ ≤ (2 * (S.card : ℝ) * Real.log q) * boundary A := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow Ω hΩ A S hrow hS]

/-- **Complement thin-strip mutual-information bound (row-height form, not an area law):**
If `A` meets every column and every missing site `(i, j) ∉ A` has row `i ∈ R`, then
`mutualInformation Ω A Aᶜ ≤ (2 * |R| * log q) * boundary A` for every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_two_rowSupport_compl_log_boundary_of_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ A)
    (hR : ∀ i j : Fin L, (i, j) ∉ A → i ∈ R) :
    mutualInformation Ω A Aᶜ ≤ (2 * (R.card : ℝ) * Real.log q) * boundary A := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol Ω hΩ A R hcol hR]

/-- **Two-sided column-strip minimum-volume bound:**
Whenever either `A` contains no full row and has column support in `S`, or `A` meets every row and
`Aᶜ` has column support in `S`, `min |A| |Aᶜ| ≤ |S| * boundary A`. -/
theorem min_card_le_colSupport_mul_boundary_of_noFullRow_or_everyRow (A : Finset (Vertex L))
    (S : Finset (Fin L))
    (h : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S))) :
    (min A.card Aᶜ.card : ℝ) ≤ (S.card : ℝ) * boundary A := by
  rcases h with ⟨hrow, hS⟩ | ⟨hrow, hS⟩
  · have hle : (min A.card Aᶜ.card : ℝ) ≤ (A.card : ℝ) := by
      exact_mod_cast min_le_left A.card Aᶜ.card
    exact hle.trans (card_le_colSupport_mul_boundary_of_noFullRow A S hrow hS)
  · have hle : (min A.card Aᶜ.card : ℝ) ≤ (Aᶜ.card : ℝ) := by
      exact_mod_cast min_le_right A.card Aᶜ.card
    exact hle.trans (card_compl_le_colSupport_mul_boundary_of_everyRow A S hrow hS)

/-- **Two-sided column-strip linear-boundary entropy bound (not an area law):**
Whenever either `A` contains no full row and has column support in `S`, or `A` meets every row and
`Aᶜ` has column support in `S`, `vonNeumannEntropy Ω A ≤ (|S| * log q) * boundary A` for every unit
vector `Ω`. -/
theorem vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (h : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S))) :
    vonNeumannEntropy Ω A ≤ ((S.card : ℝ) * Real.log q) * boundary A := by
  rcases h with ⟨hrow, hS⟩ | ⟨hrow, hS⟩
  · exact vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow Ω hΩ A S hrow hS
  · exact vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow Ω hΩ A S hrow hS

/-- **Two-sided column-strip mutual-information bound (not an area law):**
Whenever either `A` contains no full row and has column support in `S`, or `A` meets every row and
`Aᶜ` has column support in `S`, `mutualInformation Ω A Aᶜ ≤ (2 * |S| * log q) * boundary A` for
every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_two_colSupport_log_bdry_of_noFullRow_or_everyRow
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (h : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S))) :
    mutualInformation Ω A Aᶜ ≤ (2 * (S.card : ℝ) * Real.log q) * boundary A := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ A S h]

/-- **Two-sided row-strip minimum-volume bound:**
Whenever either `A` contains no full column and has row support in `R`, or `A` meets every column
and `Aᶜ` has row support in `R`, `min |A| |Aᶜ| ≤ |R| * boundary A`. -/
theorem min_card_le_rowSupport_mul_boundary_of_noFullCol_or_everyCol (A : Finset (Vertex L))
    (R : Finset (Fin L))
    (h : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    (min A.card Aᶜ.card : ℝ) ≤ (R.card : ℝ) * boundary A := by
  rcases h with ⟨hcol, hR⟩ | ⟨hcol, hR⟩
  · have hle : (min A.card Aᶜ.card : ℝ) ≤ (A.card : ℝ) := by
      exact_mod_cast min_le_left A.card Aᶜ.card
    exact hle.trans (card_le_rowSupport_mul_boundary_of_noFullCol A R hcol hR)
  · have hle : (min A.card Aᶜ.card : ℝ) ≤ (Aᶜ.card : ℝ) := by
      exact_mod_cast min_le_right A.card Aᶜ.card
    exact hle.trans (card_compl_le_rowSupport_mul_boundary_of_everyCol A R hcol hR)

/-- **Two-sided row-strip linear-boundary entropy bound (not an area law):**
Whenever either `A` contains no full column and has row support in `R`, or `A` meets every column
and `Aᶜ` has row support in `R`, `vonNeumannEntropy Ω A ≤ (|R| * log q) * boundary A` for every unit
vector `Ω`. -/
theorem vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (h : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    vonNeumannEntropy Ω A ≤ ((R.card : ℝ) * Real.log q) * boundary A := by
  rcases h with ⟨hcol, hR⟩ | ⟨hcol, hR⟩
  · exact vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol Ω hΩ A R hcol hR
  · exact vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol Ω hΩ A R hcol hR

/-- **Two-sided row-strip mutual-information bound (not an area law):**
Whenever either `A` contains no full column and has row support in `R`, or `A` meets every column
and `Aᶜ` has row support in `R`, `mutualInformation Ω A Aᶜ ≤ (2 * |R| * log q) * boundary A` for
every unit vector `Ω`. -/
theorem mutualInformation_compl_right_le_two_rowSupport_log_bdry_of_noFullCol_or_everyCol
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (h : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    mutualInformation Ω A Aᶜ ≤ (2 * (R.card : ℝ) * Real.log q) * boundary A := by
  rw [mutualInformation_compl_right Ω hΩ A]
  linarith [vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ A R h]

/-- **Two-region thin-strip mutual-information bound (column-width form, not an area law):**
If `A` and `B` each contain no full row and have column support contained in `S`, then
`mutualInformation Ω A B ≤ (|S| * log q) * (boundary A + boundary B)` for every unit vector
`Ω`. -/
theorem mutualInformation_le_colSupport_mul_log_add_boundary_of_noFullRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hrowA : ∀ i : Fin L, ∃ j, (i, j) ∉ A) (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∉ B) (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S) :
    mutualInformation Ω A B ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow Ω hΩ A S hrowA hSA,
    vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow Ω hΩ B S hrowB hSB]

/-- **Two-region thin-strip mutual-information bound (row-height form, not an area law):**
If `A` and `B` each contain no full column and have row support contained in `R`, then
`mutualInformation Ω A B ≤ (|R| * log q) * (boundary A + boundary B)` for every unit vector
`Ω`. -/
theorem mutualInformation_le_rowSupport_mul_log_add_boundary_of_noFullCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hcolA : ∀ j : Fin L, ∃ i, (i, j) ∉ A) (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∉ B) (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    mutualInformation Ω A B ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol Ω hΩ A R hcolA hRA,
    vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol Ω hΩ B R hcolB hRB]

/-- **Two-region complement-strip mutual-information bound (column-width form, not an area law):**
If `A` and `B` each meet every row and their complements `Aᶜ` and `Bᶜ` have column support in `S`,
then `mutualInformation Ω A B ≤ (|S| * log q) * (boundary A + boundary B)` for every unit vector
`Ω`. -/
theorem mutualInformation_le_colSupport_compl_mul_log_add_boundary_of_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hrowA : ∀ i : Fin L, ∃ j, (i, j) ∈ A) (hSA : ∀ i j : Fin L, (i, j) ∉ A → j ∈ S)
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B) (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S) :
    mutualInformation Ω A B ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow Ω hΩ A S hrowA hSA,
    vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow Ω hΩ B S hrowB hSB]

/-- **Two-region complement-strip mutual-information bound (row-height form, not an area law):**
If `A` and `B` each meet every column and their complements `Aᶜ` and `Bᶜ` have row support in `R`,
then `mutualInformation Ω A B ≤ (|R| * log q) * (boundary A + boundary B)` for every unit vector
`Ω`. -/
theorem mutualInformation_le_rowSupport_compl_mul_log_add_boundary_of_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hcolA : ∀ j : Fin L, ∃ i, (i, j) ∈ A) (hRA : ∀ i j : Fin L, (i, j) ∉ A → i ∈ R)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B) (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    mutualInformation Ω A B ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol Ω hΩ A R hcolA hRA,
    vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol Ω hΩ B R hcolB hRB]

/-- **Two-region two-sided column-strip mutual-information bound (not an area law):**
Whenever `A` and `B` each either contain no full row with column support in `S`, or meet every row
with complement column support in `S`,
`mutualInformation Ω A B ≤ (|S| * log q) * (boundary A + boundary B)` for every unit vector `Ω`. -/
theorem mutualInformation_le_colSupport_mul_log_add_bdry_of_noFullRow_or_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S))) :
    mutualInformation Ω A B ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ A S hA,
    vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ B S hB]

/-- **Two-region two-sided row-strip mutual-information bound (not an area law):**
Whenever `A` and `B` each either contain no full column with row support in `R`, or meet every
column with complement row support in `R`,
`mutualInformation Ω A B ≤ (|R| * log q) * (boundary A + boundary B)` for every unit vector `Ω`. -/
theorem mutualInformation_le_rowSupport_mul_log_add_bdry_of_noFullCol_or_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hB : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    mutualInformation Ω A B ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ A R hA,
    vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ B R hB]

/-- **Asymmetric two-region column-strip dichotomy mutual-information bound (not an area law):**
Whenever `A` satisfies the two-sided column-strip hypothesis for `SA` and `B` satisfies it for
`SB`, `mutualInformation Ω A B ≤ (|SA| * log q) * boundary A + (|SB| * log q) * boundary B` for
every unit vector `Ω`. -/
theorem mutualInformation_le_add_colSupport_mul_log_bdry_of_noFullRow_or_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (SA SB : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB))) :
    mutualInformation Ω A B ≤
      ((SA.card : ℝ) * Real.log q) * boundary A +
        ((SB.card : ℝ) * Real.log q) * boundary B := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ A SA hA,
    vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ B SB hB]

/-- **Asymmetric two-region row-strip dichotomy mutual-information bound (not an area law):**
Whenever `A` satisfies the two-sided row-strip hypothesis for `RA` and `B` satisfies it for
`RB`, `mutualInformation Ω A B ≤ (|RA| * log q) * boundary A + (|RB| * log q) * boundary B` for
every unit vector `Ω`. -/
theorem mutualInformation_le_add_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (RA RB : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hB : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    mutualInformation Ω A B ≤
      ((RA.card : ℝ) * Real.log q) * boundary A +
        ((RB.card : ℝ) * Real.log q) * boundary B := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ A RA hA,
    vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ B RB hB]

/-- **Complementary-cut conditional-entropy strip-dichotomy bound (column-width form):**
Whenever `A` satisfies the two-sided column-strip hypothesis for `S`,
`|conditionalEntropy Ω A Aᶜ| ≤ (|S| * log q) * boundary A` for every unit vector `Ω`. -/
theorem abs_condEntropy_compl_right_le_colSupport_log_bdry_of_noFullRow_or_everyRow
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (h : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S))) :
    |conditionalEntropy Ω A Aᶜ| ≤ ((S.card : ℝ) * Real.log q) * boundary A := by
  rw [conditionalEntropy_compl_right Ω hΩ A, abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ A)]
  exact vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ A S h

/-- **Complementary-cut conditional-entropy strip-dichotomy bound (row-height form):**
Whenever `A` satisfies the two-sided row-strip hypothesis for `R`,
`|conditionalEntropy Ω A Aᶜ| ≤ (|R| * log q) * boundary A` for every unit vector `Ω`. -/
theorem abs_condEntropy_compl_right_le_rowSupport_log_bdry_of_noFullCol_or_everyCol
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (h : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    |conditionalEntropy Ω A Aᶜ| ≤ ((R.card : ℝ) * Real.log q) * boundary A := by
  rw [conditionalEntropy_compl_right Ω hΩ A, abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ A)]
  exact vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ A R h

/-- **Negative conditional-entropy strip-dichotomy bound (column-width form, not an area law):**
For any region `A` and any conditioning region `B` satisfying the two-sided column-strip hypothesis
for `S`, `-conditionalEntropy Ω A B ≤ (|S| * log q) * boundary B` for every unit vector `Ω`. -/
theorem neg_conditionalEntropy_le_colSupport_mul_log_bdry_of_noFullRow_or_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S))) :
    -conditionalEntropy Ω A B ≤ ((S.card : ℝ) * Real.log q) * boundary B :=
  (neg_conditionalEntropy_le_vonNeumannEntropy Ω hΩ A B).trans
    (vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ B S hB)

/-- **Negative conditional-entropy strip-dichotomy bound (row-height form, not an area law):**
For any region `A` and any conditioning region `B` satisfying the two-sided row-strip hypothesis
for `R`, `-conditionalEntropy Ω A B ≤ (|R| * log q) * boundary B` for every unit vector `Ω`. -/
theorem neg_conditionalEntropy_le_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hB : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    -conditionalEntropy Ω A B ≤ ((R.card : ℝ) * Real.log q) * boundary B :=
  (neg_conditionalEntropy_le_vonNeumannEntropy Ω hΩ A B).trans
    (vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ B R hB)

/-- **Union entropy bound from a percolating complement-strip right factor (column-width form):**
If `B` meets every row and `Bᶜ` has column support in `S`, then for *every* region `A` (with no
strip hypothesis on `A`),
`vonNeumannEntropy Ω (A ∪ B) ≤ (|S| * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S) :
    vonNeumannEntropy Ω (A ∪ B) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  have hrowAB : ∀ i : Fin L, ∃ j, (i, j) ∈ A ∪ B := by
    intro i
    rcases hrowB i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_union_right A hj⟩
  have hSAB : ∀ i j : Fin L, (i, j) ∉ A ∪ B → j ∈ S := by
    intro i j hij
    exact hSB i j (fun hB => hij (Finset.mem_union_right A hB))
  have h1 := vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
    Ω hΩ (A ∪ B) S hrowAB hSAB
  have h2 := boundary_union_le A B
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left h2 hnonneg]

/-- **Union entropy bound from a percolating complement-strip right factor (row-height form):**
If `B` meets every column and `Bᶜ` has row support in `R`, then for *every* region `A` (with no
strip hypothesis on `A`),
`vonNeumannEntropy Ω (A ∪ B) ≤ (|R| * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  have hcolAB : ∀ j : Fin L, ∃ i, (i, j) ∈ A ∪ B := by
    intro j
    rcases hcolB j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_union_right A hi⟩
  have hRAB : ∀ i j : Fin L, (i, j) ∉ A ∪ B → i ∈ R := by
    intro i j hij
    exact hRB i j (fun hB => hij (Finset.mem_union_right A hB))
  have h1 := vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol
    Ω hΩ (A ∪ B) R hcolAB hRAB
  have h2 := boundary_union_le A B
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left h2 hnonneg]

/-- **Two-sided conditional-entropy bound from a percolating complement-strip conditioner (cols):**
If the conditioning region `B` meets every row and `Bᶜ` has column support in `S`, then for *every*
region `A` (with no strip hypothesis on `A`),
`|conditionalEntropy Ω A B| ≤ (|S| * log q) * (boundary A + boundary B)` for every unit
vector `Ω`. -/
theorem abs_conditionalEntropy_le_colSupport_compl_mul_log_add_boundary_of_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S) :
    |conditionalEntropy Ω A B| ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rw [abs_le]
  refine ⟨?_, (conditionalEntropy_le_vonNeumannEntropy_union Ω hΩ A B).trans
    (vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
      Ω hΩ A B S hrowB hSB)⟩
  have h1 := (neg_conditionalEntropy_le_vonNeumannEntropy Ω hΩ A B).trans
    (vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow Ω hΩ B S hrowB hSB)
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **Two-sided conditional-entropy bound from a percolating complement-strip conditioner (rows):**
If the conditioning region `B` meets every column and `Bᶜ` has row support in `R`, then for *every*
region `A` (with no strip hypothesis on `A`),
`|conditionalEntropy Ω A B| ≤ (|R| * log q) * (boundary A + boundary B)` for every unit
vector `Ω`. -/
theorem abs_conditionalEntropy_le_rowSupport_compl_mul_log_add_boundary_of_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |conditionalEntropy Ω A B| ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rw [abs_le]
  refine ⟨?_, (conditionalEntropy_le_vonNeumannEntropy_union Ω hΩ A B).trans
    (vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
      Ω hΩ A B R hcolB hRB)⟩
  have h1 := (neg_conditionalEntropy_le_vonNeumannEntropy Ω hΩ A B).trans
    (vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol Ω hΩ B R hcolB hRB)
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **Asymmetric 4-partition conditional-mutual-information strip-dichotomy bound (columns):**
For disjoint regions `A, B` satisfying the two-sided column-strip dichotomy for `SA` and `SB`,
`conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
  (|SA| * log q) * boundary A + (|SB| * log q) * boundary B`. -/
theorem condMutualInfo_compl_union_le_add_colSupport_log_bdry_of_noFullRow_or_everyRow
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} (hAB : Disjoint A B)
    (SA SB : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB))) :
    conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
      ((SA.card : ℝ) * Real.log q) * boundary A +
        ((SB.card : ℝ) * Real.log q) * boundary B := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hAB]
  exact mutualInformation_le_add_colSupport_mul_log_bdry_of_noFullRow_or_everyRow
    Ω hΩ A B SA SB hA hB

/-- **Asymmetric 4-partition conditional-mutual-information strip-dichotomy bound (rows):**
For disjoint regions `A, B` satisfying the two-sided row-strip dichotomy for `RA` and `RB`,
`conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
  (|RA| * log q) * boundary A + (|RB| * log q) * boundary B`. -/
theorem condMutualInfo_compl_union_le_add_rowSupport_log_bdry_of_noFullCol_or_everyCol
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} (hAB : Disjoint A B)
    (RA RB : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hB : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
      ((RA.card : ℝ) * Real.log q) * boundary A +
        ((RB.card : ℝ) * Real.log q) * boundary B := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hAB]
  exact mutualInformation_le_add_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol
    Ω hΩ A B RA RB hA hB

/-- **Proper-column-strip volume-to-boundary bound:**
If `S : Finset (Fin L)` is a proper column strip (`∃ j₀ : Fin L, j₀ ∉ S`) and `A` has column
support in `S` (`∀ i j, (i, j) ∈ A → j ∈ S`), then `A` automatically omits `(i, j₀)` in every
row `i` and satisfies `(A.card : ℝ) ≤ S.card * boundary A`. -/
theorem card_le_colSupport_mul_boundary_of_properColStrip (A : Finset (Vertex L))
    (S : Finset (Fin L)) (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hS : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S) :
    (A.card : ℝ) ≤ (S.card : ℝ) * boundary A := by
  rcases hproper with ⟨j₀, hj₀⟩
  refine card_le_colSupport_mul_boundary_of_noFullRow A S (fun i => ⟨j₀, ?_⟩) hS
  intro hij₀
  exact hj₀ (hS i j₀ hij₀)

/-- **Proper-row-strip volume-to-boundary bound:**
If `R : Finset (Fin L)` is a proper row strip (`∃ i₀ : Fin L, i₀ ∉ R`) and `A` has row
support in `R` (`∀ i j, (i, j) ∈ A → i ∈ R`), then `A` automatically omits `(i₀, j)` in every
column `j` and satisfies `(A.card : ℝ) ≤ R.card * boundary A`. -/
theorem card_le_rowSupport_mul_boundary_of_properRowStrip (A : Finset (Vertex L))
    (R : Finset (Fin L)) (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hR : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    (A.card : ℝ) ≤ (R.card : ℝ) * boundary A := by
  rcases hproper with ⟨i₀, hi₀⟩
  refine card_le_rowSupport_mul_boundary_of_noFullCol A R (fun j => ⟨i₀, ?_⟩) hR
  intro hi₀j
  exact hi₀ (hR i₀ j hi₀j)

/-- **Proper-column-strip linear-boundary entropy bound (not an area law):**
If `S` is a proper column strip (`∃ j₀ : Fin L, j₀ ∉ S`) and `A` has column support in `S`,
then `vonNeumannEntropy Ω A ≤ (|S| * log q) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hS : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S) :
    vonNeumannEntropy Ω A ≤ ((S.card : ℝ) * Real.log q) * boundary A := by
  rcases hproper with ⟨j₀, hj₀⟩
  refine vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow
    Ω hΩ A S (fun i => ⟨j₀, ?_⟩) hS
  intro hij₀
  exact hj₀ (hS i j₀ hij₀)

/-- **Proper-row-strip linear-boundary entropy bound (not an area law):**
If `R` is a proper row strip (`∃ i₀ : Fin L, i₀ ∉ R`) and `A` has row support in `R`,
then `vonNeumannEntropy Ω A ≤ (|R| * log q) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hR : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    vonNeumannEntropy Ω A ≤ ((R.card : ℝ) * Real.log q) * boundary A := by
  rcases hproper with ⟨i₀, hi₀⟩
  refine vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol
    Ω hΩ A R (fun j => ⟨i₀, ?_⟩) hR
  intro hi₀j
  exact hi₀ (hR i₀ j hi₀j)

/-- **Proper-column-strip union-entropy bound:**
If `A` and `B` both have column support in a proper column strip `S` (`∃ j₀ : Fin L, j₀ ∉ S`),
then `A ∪ B` also has column support in `S` (hence contains no full row), so
`vonNeumannEntropy Ω (A ∪ B) ≤ (|S| * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S) :
    vonNeumannEntropy Ω (A ∪ B) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  have hSAB : ∀ i j : Fin L, (i, j) ∈ A ∪ B → j ∈ S := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hA | hB
    · exact hSA i j hA
    · exact hSB i j hB
  have h1 := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
    Ω hΩ (A ∪ B) S hproper hSAB
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **Proper-row-strip union-entropy bound:**
If `A` and `B` both have row support in a proper row strip `R` (`∃ i₀ : Fin L, i₀ ∉ R`),
then `A ∪ B` also has row support in `R` (hence contains no full column), so
`vonNeumannEntropy Ω (A ∪ B) ≤ (|R| * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  have hRAB : ∀ i j : Fin L, (i, j) ∈ A ∪ B → i ∈ R := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hA | hB
    · exact hRA i j hA
    · exact hRB i j hB
  have h1 := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
    Ω hΩ (A ∪ B) R hproper hRAB
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **Proper-column-strip two-sided conditional-entropy bound:**
If `A` and `B` both have column support in a proper column strip `S` (`∃ j₀ : Fin L, j₀ ∉ S`),
then `|conditionalEntropy Ω A B| ≤ (|S| * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_le_colSupport_mul_log_add_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S) :
    |conditionalEntropy Ω A B| ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  refine abs_le.mpr ⟨?_, (conditionalEntropy_le_vonNeumannEntropy_union Ω hΩ A B).trans
    (vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
      Ω hΩ A B S hproper hSA hSB)⟩
  have h1 := (neg_conditionalEntropy_le_vonNeumannEntropy Ω hΩ A B).trans
    (vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
      Ω hΩ B S hproper hSB)
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **Proper-row-strip two-sided conditional-entropy bound:**
If `A` and `B` both have row support in a proper row strip `R` (`∃ i₀ : Fin L, i₀ ∉ R`),
then `|conditionalEntropy Ω A B| ≤ (|R| * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_le_rowSupport_mul_log_add_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |conditionalEntropy Ω A B| ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  refine abs_le.mpr ⟨?_, (conditionalEntropy_le_vonNeumannEntropy_union Ω hΩ A B).trans
    (vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
      Ω hΩ A B R hproper hRA hRB)⟩
  have h1 := (neg_conditionalEntropy_le_vonNeumannEntropy Ω hΩ A B).trans
    (vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
      Ω hΩ B R hproper hRB)
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **Proper-column-strip three-region conditional-mutual-information bound:**
If `A, B, C` all have column support in a proper column strip `S` (`∃ j₀ : Fin L, j₀ ∉ S`),
then `|conditionalMutualInformation Ω A B C| ≤
  (|S| * log q) * (2 * boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_colSupport_mul_log_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S) :
    |conditionalMutualInformation Ω A B C| ≤
      ((S.card : ℝ) * Real.log q) *
        (2 * boundary A + boundary B + 2 * boundary C) := by
  unfold conditionalMutualInformation
  have hSBC : ∀ i j : Fin L, (i, j) ∈ B ∪ C → j ∈ S := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hB | hC
    · exact hSB i j hB
    · exact hSC i j hC
  have h1 := abs_conditionalEntropy_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ A C S hproper hSA hSC
  have h2 := abs_conditionalEntropy_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ A (B ∪ C) S hproper hSA hSBC
  have hbu : boundary (B ∪ C) ≤ boundary B + boundary C := boundary_union_le B C
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h3 : ((S.card : ℝ) * Real.log q) * (boundary A + boundary (B ∪ C)) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
    nlinarith
  have htri := abs_sub (conditionalEntropy Ω A C) (conditionalEntropy Ω A (B ∪ C))
  linarith

/-- **Proper-row-strip three-region conditional-mutual-information bound:**
If `A, B, C` all have row support in a proper row strip `R` (`∃ i₀ : Fin L, i₀ ∉ R`),
then `|conditionalMutualInformation Ω A B C| ≤
  (|R| * log q) * (2 * boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_rowSupport_mul_log_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C| ≤
      ((R.card : ℝ) * Real.log q) *
        (2 * boundary A + boundary B + 2 * boundary C) := by
  unfold conditionalMutualInformation
  have hRBC : ∀ i j : Fin L, (i, j) ∈ B ∪ C → i ∈ R := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hB | hC
    · exact hRB i j hB
    · exact hRC i j hC
  have h1 := abs_conditionalEntropy_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ A C R hproper hRA hRC
  have h2 := abs_conditionalEntropy_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ A (B ∪ C) R hproper hRA hRBC
  have hbu : boundary (B ∪ C) ≤ boundary B + boundary C := boundary_union_le B C
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h3 : ((R.card : ℝ) * Real.log q) * (boundary A + boundary (B ∪ C)) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
    nlinarith
  have htri := abs_sub (conditionalEntropy Ω A C) (conditionalEntropy Ω A (B ∪ C))
  linarith

/-- **Percolating-conditioner three-region conditional-mutual-information bound (columns):**
If the conditioning region `C` meets every row and `Cᶜ` has column support in `S`, then for
*every* `A, B` (with no strip assumption on `A` or `B`), `B ∪ C` also meets every row and
`(B ∪ C)ᶜ ⊆ Cᶜ` has column support in `S`, so
`|conditionalMutualInformation Ω A B C| ≤
  (|S| * log q) * (2 * boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S) :
    |conditionalMutualInformation Ω A B C| ≤
      ((S.card : ℝ) * Real.log q) *
        (2 * boundary A + boundary B + 2 * boundary C) := by
  unfold conditionalMutualInformation
  have hrowBC : ∀ i : Fin L, ∃ j, (i, j) ∈ B ∪ C := by
    intro i
    rcases hrowC i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_union_right B hj⟩
  have hSBC : ∀ i j : Fin L, (i, j) ∉ B ∪ C → j ∈ S := by
    intro i j hij
    exact hSC i j (fun hjC => hij (Finset.mem_union_right B hjC))
  have h1 := abs_conditionalEntropy_le_colSupport_compl_mul_log_add_boundary_of_everyRow
    Ω hΩ A C S hrowC hSC
  have h2 := abs_conditionalEntropy_le_colSupport_compl_mul_log_add_boundary_of_everyRow
    Ω hΩ A (B ∪ C) S hrowBC hSBC
  have hbu : boundary (B ∪ C) ≤ boundary B + boundary C := boundary_union_le B C
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h3 : ((S.card : ℝ) * Real.log q) * (boundary A + boundary (B ∪ C)) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
    nlinarith
  have htri := abs_sub (conditionalEntropy Ω A C) (conditionalEntropy Ω A (B ∪ C))
  linarith

/-- **Percolating-conditioner three-region conditional-mutual-information bound (rows):**
If the conditioning region `C` meets every column and `Cᶜ` has row support in `R`, then for
*every* `A, B` (with no strip assumption on `A` or `B`), `B ∪ C` also meets every column and
`(B ∪ C)ᶜ ⊆ Cᶜ` has row support in `R`, so
`|conditionalMutualInformation Ω A B C| ≤
  (|R| * log q) * (2 * boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_rowSupport_compl_log_bdry_of_everyCol_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C| ≤
      ((R.card : ℝ) * Real.log q) *
        (2 * boundary A + boundary B + 2 * boundary C) := by
  unfold conditionalMutualInformation
  have hcolBC : ∀ j : Fin L, ∃ i, (i, j) ∈ B ∪ C := by
    intro j
    rcases hcolC j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_union_right B hi⟩
  have hRBC : ∀ i j : Fin L, (i, j) ∉ B ∪ C → i ∈ R := by
    intro i j hij
    exact hRC i j (fun hjC => hij (Finset.mem_union_right B hjC))
  have h1 := abs_conditionalEntropy_le_rowSupport_compl_mul_log_add_boundary_of_everyCol
    Ω hΩ A C R hcolC hRC
  have h2 := abs_conditionalEntropy_le_rowSupport_compl_mul_log_add_boundary_of_everyCol
    Ω hΩ A (B ∪ C) R hcolBC hRBC
  have hbu : boundary (B ∪ C) ≤ boundary B + boundary C := boundary_union_le B C
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h3 : ((R.card : ℝ) * Real.log q) * (boundary A + boundary (B ∪ C)) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
    nlinarith
  have htri := abs_sub (conditionalEntropy Ω A C) (conditionalEntropy Ω A (B ∪ C))
  linarith

/-- **Pure-kernel lower bound on mutual information via union entropy:**
Since `vonNeumannEntropy Ω A ≥ 0` and `vonNeumannEntropy Ω B ≥ 0` on normalized states,
`-mutualInformation Ω A B ≤ vonNeumannEntropy Ω (A ∪ B)`. -/
theorem neg_mutualInformation_le_vonNeumannEntropy_union {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) :
    -mutualInformation Ω A B ≤ vonNeumannEntropy Ω (A ∪ B) := by
  unfold mutualInformation
  linarith [vonNeumannEntropy_nonneg Ω hΩ A, vonNeumannEntropy_nonneg Ω hΩ B]

/-- **Proper-column-strip two-sided mutual-information bound:**
If `A` and `B` both have column support in a proper column strip `S` (`∃ j₀ : Fin L, j₀ ∉ S`),
then `|mutualInformation Ω A B| ≤ (|S| * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_le_colSupport_mul_log_add_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S) :
    |mutualInformation Ω A B| ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  refine abs_le.mpr ⟨?_, ?_⟩
  · have h1 := (neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A B).trans
      (vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
        Ω hΩ A B S hproper hSA hSB)
    linarith
  · have hA := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
      Ω hΩ A S hproper hSA
    have hB := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
      Ω hΩ B S hproper hSB
    linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B]

/-- **Proper-row-strip two-sided mutual-information bound:**
If `A` and `B` both have row support in a proper row strip `R` (`∃ i₀ : Fin L, i₀ ∉ R`),
then `|mutualInformation Ω A B| ≤ (|R| * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_le_rowSupport_mul_log_add_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |mutualInformation Ω A B| ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  refine abs_le.mpr ⟨?_, ?_⟩
  · have h1 := (neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A B).trans
      (vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
        Ω hΩ A B R hproper hRA hRB)
    linarith
  · have hA := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
      Ω hΩ A R hproper hRA
    have hB := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
      Ω hΩ B R hproper hRB
    linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B]

/-- **Percolating complement-strip two-sided mutual-information bound (columns):**
If `A` satisfies the two-sided column-strip dichotomy on `S` and `B` meets every row with
`Bᶜ` column-supported in `S`, then
`|mutualInformation Ω A B| ≤ (|S| * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_le_colSupport_compl_log_add_bdry_of_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S) :
    |mutualInformation Ω A B| ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  refine abs_le.mpr ⟨?_, ?_⟩
  · have h1 := (neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A B).trans
      (vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
        Ω hΩ A B S hrowB hSB)
    linarith
  · exact mutualInformation_le_colSupport_mul_log_add_bdry_of_noFullRow_or_everyRow
      Ω hΩ A B S hA (Or.inr ⟨hrowB, hSB⟩)

/-- **Percolating complement-strip two-sided mutual-information bound (rows):**
If `A` satisfies the two-sided row-strip dichotomy on `R` and `B` meets every column with
`Bᶜ` row-supported in `R`, then
`|mutualInformation Ω A B| ≤ (|R| * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_le_rowSupport_compl_log_add_bdry_of_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (R : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |mutualInformation Ω A B| ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  refine abs_le.mpr ⟨?_, ?_⟩
  · have h1 := (neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A B).trans
      (vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
        Ω hΩ A B R hcolB hRB)
    linarith
  · exact mutualInformation_le_rowSupport_mul_log_add_bdry_of_noFullCol_or_everyCol
      Ω hΩ A B R hA (Or.inr ⟨hcolB, hRB⟩)

/-- **Proper-column-strip three-region union mutual-information bound:**
If `A, B, C` all have column support in a proper column strip `S` (`∃ j₀ : Fin L, j₀ ∉ S`),
then `|mutualInformation Ω A (B ∪ C)| ≤ (|S| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_le_colSupport_log_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S) :
    |mutualInformation Ω A (B ∪ C)| ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
  have hSBC : ∀ i j : Fin L, (i, j) ∈ B ∪ C → j ∈ S := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hB | hC
    · exact hSB i j hB
    · exact hSC i j hC
  have h1 := abs_mutualInformation_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ A (B ∪ C) S hproper hSA hSBC
  have hbu : boundary (B ∪ C) ≤ boundary B + boundary C := boundary_union_le B C
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **Proper-row-strip three-region union mutual-information bound:**
If `A, B, C` all have row support in a proper row strip `R` (`∃ i₀ : Fin L, i₀ ∉ R`),
then `|mutualInformation Ω A (B ∪ C)| ≤ (|R| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_le_rowSupport_log_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |mutualInformation Ω A (B ∪ C)| ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
  have hRBC : ∀ i j : Fin L, (i, j) ∈ B ∪ C → i ∈ R := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hB | hC
    · exact hRB i j hB
    · exact hRC i j hC
  have h1 := abs_mutualInformation_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ A (B ∪ C) R hproper hRA hRBC
  have hbu : boundary (B ∪ C) ≤ boundary B + boundary C := boundary_union_le B C
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  nlinarith

/-- **One-sided tripartite-information upper bound under strip dichotomy and percolating `C` (cols):**
If `A` and `B` satisfy the two-sided column-strip dichotomy on `S` and `C` meets every row with
`Cᶜ` column-supported in `S`, then
`tripartiteInformation Ω A B C ≤
  (|S| * log q) * (3 * boundary A + 2 * boundary B + 2 * boundary C)`. -/
theorem tripartiteInfo_le_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S) :
    tripartiteInformation Ω A B C ≤
      ((S.card : ℝ) * Real.log q) *
        (3 * boundary A + 2 * boundary B + 2 * boundary C) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation]
  have hMI := mutualInformation_le_colSupport_mul_log_add_bdry_of_noFullRow_or_everyRow
    Ω hΩ A B S hA hB
  have hCMI := (neg_le_abs (conditionalMutualInformation Ω A B C)).trans
    (abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond
      Ω hΩ A B C S hrowC hSC)
  linarith

/-- **One-sided tripartite-information upper bound under strip dichotomy and percolating `C` (rows):**
If `A` and `B` satisfy the two-sided row-strip dichotomy on `R` and `C` meets every column with
`Cᶜ` row-supported in `R`, then
`tripartiteInformation Ω A B C ≤
  (|R| * log q) * (3 * boundary A + 2 * boundary B + 2 * boundary C)`. -/
theorem tripartiteInfo_le_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hB : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R)))
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    tripartiteInformation Ω A B C ≤
      ((R.card : ℝ) * Real.log q) *
        (3 * boundary A + 2 * boundary B + 2 * boundary C) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation]
  have hMI := mutualInformation_le_rowSupport_mul_log_add_bdry_of_noFullCol_or_everyCol
    Ω hΩ A B R hA hB
  have hCMI := (neg_le_abs (conditionalMutualInformation Ω A B C)).trans
    (abs_condMutualInfo_le_rowSupport_compl_log_bdry_of_everyCol_cond
      Ω hΩ A B C R hcolC hRC)
  linarith

/-- **Proper-column-strip two-sided tripartite-information bound:**
If `A, B, C` all have column support in a proper column strip `S` (`∃ j₀ : Fin L, j₀ ∉ S`),
then `|tripartiteInformation Ω A B C| ≤
  (|S| * log q) * (3 * boundary A + 2 * boundary B + 2 * boundary C)`. -/
theorem abs_tripartiteInfo_le_colSupport_mul_log_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S) :
    |tripartiteInformation Ω A B C| ≤
      ((S.card : ℝ) * Real.log q) *
        (3 * boundary A + 2 * boundary B + 2 * boundary C) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation]
  have hMI := abs_mutualInformation_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ A B S hproper hSA hSB
  have hCMI := abs_condMutualInfo_le_colSupport_mul_log_bdry_of_properColStrip
    Ω hΩ A B C S hproper hSA hSB hSC
  have htri := abs_sub (mutualInformation Ω A B) (conditionalMutualInformation Ω A B C)
  linarith

/-- **Proper-row-strip two-sided tripartite-information bound:**
If `A, B, C` all have row support in a proper row strip `R` (`∃ i₀ : Fin L, i₀ ∉ R`),
then `|tripartiteInformation Ω A B C| ≤
  (|R| * log q) * (3 * boundary A + 2 * boundary B + 2 * boundary C)`. -/
theorem abs_tripartiteInfo_le_rowSupport_mul_log_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |tripartiteInformation Ω A B C| ≤
      ((R.card : ℝ) * Real.log q) *
        (3 * boundary A + 2 * boundary B + 2 * boundary C) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation]
  have hMI := abs_mutualInformation_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ A B R hproper hRA hRB
  have hCMI := abs_condMutualInfo_le_rowSupport_mul_log_bdry_of_properRowStrip
    Ω hΩ A B C R hproper hRA hRB hRC
  have htri := abs_sub (mutualInformation Ω A B) (conditionalMutualInformation Ω A B C)
  linarith

/-- **Percolating complement-strip two-sided tripartite-information bound (columns):**
If `A` satisfies the two-sided column-strip dichotomy on `S`, and `B` and `C` both meet every
row with `Bᶜ, Cᶜ` column-supported in `S`, then
`|tripartiteInformation Ω A B C| ≤
  (|S| * log q) * (3 * boundary A + 2 * boundary B + 2 * boundary C)`. -/
theorem abs_tripartiteInfo_le_colSupport_compl_log_bdry_of_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S) :
    |tripartiteInformation Ω A B C| ≤
      ((S.card : ℝ) * Real.log q) *
        (3 * boundary A + 2 * boundary B + 2 * boundary C) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation]
  have hMI := abs_mutualInformation_le_colSupport_compl_log_add_bdry_of_everyRow
    Ω hΩ A B S hA hrowB hSB
  have hCMI := abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond
    Ω hΩ A B C S hrowC hSC
  have htri := abs_sub (mutualInformation Ω A B) (conditionalMutualInformation Ω A B C)
  linarith

/-- **Percolating complement-strip two-sided tripartite-information bound (rows):**
If `A` satisfies the two-sided row-strip dichotomy on `R`, and `B` and `C` both meet every
column with `Bᶜ, Cᶜ` row-supported in `R`, then
`|tripartiteInformation Ω A B C| ≤
  (|R| * log q) * (3 * boundary A + 2 * boundary B + 2 * boundary C)`. -/
theorem abs_tripartiteInfo_le_rowSupport_compl_log_bdry_of_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |tripartiteInformation Ω A B C| ≤
      ((R.card : ℝ) * Real.log q) *
        (3 * boundary A + 2 * boundary B + 2 * boundary C) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation]
  have hMI := abs_mutualInformation_le_rowSupport_compl_log_add_bdry_of_everyCol
    Ω hΩ A B R hA hcolB hRB
  have hCMI := abs_condMutualInfo_le_rowSupport_compl_log_bdry_of_everyCol_cond
    Ω hΩ A B C R hcolC hRC
  have htri := abs_sub (mutualInformation Ω A B) (conditionalMutualInformation Ω A B C)
  linarith

/-- **Upper bound on `tripartiteInformation` via non-negativity of pairwise union entropies:**
Since `S_Ω(A ∪ B) ≥ 0`, `S_Ω(A ∪ C) ≥ 0`, and `S_Ω(B ∪ C) ≥ 0`, the 7-term inclusion–exclusion
identity `tripartiteInformation_eq_vonNeumannEntropy` gives
`I₃(A : B : C) ≤ S_Ω(A) + S_Ω(B) + S_Ω(C) + S_Ω(A ∪ B ∪ C)` for every normalized state `Ω`. -/
theorem tripartiteInformation_le_add_vonNeumannEntropy_union {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) :
    tripartiteInformation Ω A B C ≤
      vonNeumannEntropy Ω A + vonNeumannEntropy Ω B +
        vonNeumannEntropy Ω C + vonNeumannEntropy Ω (A ∪ B ∪ C) := by
  rw [tripartiteInformation_eq_vonNeumannEntropy]
  have hAB : 0 ≤ vonNeumannEntropy Ω (A ∪ B) := vonNeumannEntropy_nonneg Ω hΩ (A ∪ B)
  have hAC : 0 ≤ vonNeumannEntropy Ω (A ∪ C) := vonNeumannEntropy_nonneg Ω hΩ (A ∪ C)
  have hBC : 0 ≤ vonNeumannEntropy Ω (B ∪ C) := vonNeumannEntropy_nonneg Ω hΩ (B ∪ C)
  linarith

/-- **Lower bound on `tripartiteInformation` via non-negativity of single and triple entropies:**
Since `S_Ω(A) ≥ 0`, `S_Ω(B) ≥ 0`, `S_Ω(C) ≥ 0`, and `S_Ω(A ∪ B ∪ C) ≥ 0`, the 7-term
inclusion–exclusion identity `tripartiteInformation_eq_vonNeumannEntropy` gives
`-I₃(A : B : C) ≤ S_Ω(A ∪ B) + S_Ω(A ∪ C) + S_Ω(B ∪ C)` for every normalized state `Ω`. -/
theorem neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) :
    -tripartiteInformation Ω A B C ≤
      vonNeumannEntropy Ω (A ∪ B) + vonNeumannEntropy Ω (A ∪ C) +
        vonNeumannEntropy Ω (B ∪ C) := by
  rw [tripartiteInformation_eq_vonNeumannEntropy]
  have hA : 0 ≤ vonNeumannEntropy Ω A := vonNeumannEntropy_nonneg Ω hΩ A
  have hB : 0 ≤ vonNeumannEntropy Ω B := vonNeumannEntropy_nonneg Ω hΩ B
  have hC : 0 ≤ vonNeumannEntropy Ω C := vonNeumannEntropy_nonneg Ω hΩ C
  have hABC : 0 ≤ vonNeumannEntropy Ω (A ∪ B ∪ C) := vonNeumannEntropy_nonneg Ω hΩ (A ∪ B ∪ C)
  linarith

/-- **Proper column-strip three-region union-entropy bound:**
If `S` is a proper column strip (`∃ j₀, j₀ ∉ S`) and `A, B, C` are column-supported in `S`, then
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤ (|S| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_le_colSupport_mul_log_add_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S) :
    vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
  have hSAB : ∀ i j : Fin L, (i, j) ∈ A ∪ B → j ∈ S := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hA | hB
    · exact hSA i j hA
    · exact hSB i j hB
  have h1 := vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ (A ∪ B) C S hproper hSAB hSC
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hS0 : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h2 : ((S.card : ℝ) * Real.log q) * (boundary (A ∪ B) + boundary C) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) :=
    mul_le_mul_of_nonneg_left (by linarith) hS0
  linarith

/-- **Proper row-strip three-region union-entropy bound:**
If `R` is a proper row strip (`∃ i₀, i₀ ∉ R`) and `A, B, C` are row-supported in `R`, then
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤ (|R| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_le_rowSupport_mul_log_add_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
  have hRAB : ∀ i j : Fin L, (i, j) ∈ A ∪ B → i ∈ R := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hA | hB
    · exact hRA i j hA
    · exact hRB i j hB
  have h1 := vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ (A ∪ B) C R hproper hRAB hRC
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hR0 : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h2 : ((R.card : ℝ) * Real.log q) * (boundary (A ∪ B) + boundary C) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) :=
    mul_le_mul_of_nonneg_left (by linarith) hR0
  linarith

/-- **Percolating complement-strip three-region union-entropy bound (columns):**
If `C` meets every row (`∀ i, ∃ j, (i, j) ∈ C`) and `Cᶜ` is column-supported in `S`, then for
*any* regions `A, B` (with zero strip hypotheses on `A` or `B`),
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤ (|S| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_le_colSupport_compl_log_add_bdry_of_everyRow_right {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S) :
    vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
  have h1 := vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
    Ω hΩ (A ∪ B) C S hrowC hSC
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hS0 : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h2 : ((S.card : ℝ) * Real.log q) * (boundary (A ∪ B) + boundary C) ≤
      ((S.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) :=
    mul_le_mul_of_nonneg_left (by linarith) hS0
  linarith

/-- **Percolating complement-strip three-region union-entropy bound (rows):**
If `C` meets every column (`∀ j, ∃ i, (i, j) ∈ C`) and `Cᶜ` is row-supported in `R`, then for
*any* regions `A, B` (with zero strip hypotheses on `A` or `B`),
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤ (|R| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_le_rowSupport_compl_log_add_bdry_of_everyCol_right {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) := by
  have h1 := vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
    Ω hΩ (A ∪ B) C R hcolC hRC
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hR0 : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  have h2 : ((R.card : ℝ) * Real.log q) * (boundary (A ∪ B) + boundary C) ≤
      ((R.card : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) :=
    mul_le_mul_of_nonneg_left (by linarith) hR0
  linarith

/-- **Symmetric factor-of-2 one-sided tripartite-information bound under strip dichotomy and
percolating conditioner (columns):**
If `A` and `B` each satisfy the two-sided column-strip dichotomy on `S` and `C` meets every row
with `Cᶜ` column-supported in `S`, then `tripartiteInformation_le_add_vonNeumannEntropy_union`
sharpens the `(3, 2, 2)` bound to the symmetric factor-of-2 bound
`tripartiteInformation Ω A B C ≤ 2 * (|S| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem tripartiteInfo_le_two_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S) :
    tripartiteInformation Ω A B C ≤
      2 * ((S.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hP := tripartiteInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hSA := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow
    Ω hΩ A S hA
  have hSB := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow
    Ω hΩ B S hB
  have hSC' := vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
    Ω hΩ C S hrowC hSC
  have hSABC := vonNeumannEntropy_union₃_le_colSupport_compl_log_add_bdry_of_everyRow_right
    Ω hΩ A B C S hrowC hSC
  linarith

/-- **Symmetric factor-of-2 one-sided tripartite-information bound under strip dichotomy and
percolating conditioner (rows):**
If `A` and `B` each satisfy the two-sided row-strip dichotomy on `R` and `C` meets every column
with `Cᶜ` row-supported in `R`, then
`tripartiteInformation Ω A B C ≤ 2 * (|R| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hB : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R)))
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    tripartiteInformation Ω A B C ≤
      2 * ((R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hP := tripartiteInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hRA := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol
    Ω hΩ A R hA
  have hRB := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol
    Ω hΩ B R hB
  have hRC' := vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol
    Ω hΩ C R hcolC hRC
  have hRABC := vonNeumannEntropy_union₃_le_rowSupport_compl_log_add_bdry_of_everyCol_right
    Ω hΩ A B C R hcolC hRC
  linarith

/-- **Symmetric factor-of-2 proper column-strip two-sided tripartite-information bound:**
If `S` is a proper column strip (`∃ j₀, j₀ ∉ S`) and `A, B, C` are column-supported in `S`, then
splitting `tripartiteInformation_eq_vonNeumannEntropy` into its non-negative 4-term and 3-term
sums sharpens the `(3, 2, 2)` bound to the fully symmetric bound
`|tripartiteInformation Ω A B C| ≤ 2 * (|S| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_le_two_colSupport_mul_log_bdry_of_properColStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S) :
    |tripartiteInformation Ω A B C| ≤
      2 * ((S.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hP := tripartiteInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union Ω hΩ A B C
  have hA := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
    Ω hΩ A S hproper hSA
  have hB := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
    Ω hΩ B S hproper hSB
  have hC := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
    Ω hΩ C S hproper hSC
  have hABC := vonNeumannEntropy_union₃_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ A B C S hproper hSA hSB hSC
  have hAB := vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ A B S hproper hSA hSB
  have hAC := vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ A C S hproper hSA hSC
  have hBC := vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
    Ω hΩ B C S hproper hSB hSC
  rw [abs_le]
  constructor <;> linarith

/-- **Symmetric factor-of-2 proper row-strip two-sided tripartite-information bound:**
If `R` is a proper row strip (`∃ i₀, i₀ ∉ R`) and `A, B, C` are row-supported in `R`, then
`|tripartiteInformation Ω A B C| ≤ 2 * (|R| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_properRowStrip {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |tripartiteInformation Ω A B C| ≤
      2 * ((R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hP := tripartiteInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union Ω hΩ A B C
  have hA := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
    Ω hΩ A R hproper hRA
  have hB := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
    Ω hΩ B R hproper hRB
  have hC := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
    Ω hΩ C R hproper hRC
  have hABC := vonNeumannEntropy_union₃_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ A B C R hproper hRA hRB hRC
  have hAB := vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ A B R hproper hRA hRB
  have hAC := vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ A C R hproper hRA hRC
  have hBC := vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
    Ω hΩ B C R hproper hRB hRC
  rw [abs_le]
  constructor <;> linarith

/-- **Symmetric factor-of-2 percolating complement-strip two-sided tripartite-information bound
(columns):**
If `A` satisfies the two-sided column-strip dichotomy on `S`, and `B` and `C` both meet every
row with `Bᶜ, Cᶜ` column-supported in `S`, then
`|tripartiteInformation Ω A B C| ≤
  2 * (|S| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_le_two_colSupport_compl_log_bdry_of_everyRow {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S : Finset (Fin L))
    (hA : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S) :
    |tripartiteInformation Ω A B C| ≤
      2 * ((S.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hB : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)) :=
    Or.inr ⟨hrowB, hSB⟩
  have hupper := tripartiteInfo_le_two_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond
    Ω hΩ A B C S hA hB hrowC hSC
  have hN := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union Ω hΩ A B C
  have hAB := vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
    Ω hΩ A B S hrowB hSB
  have hAC := vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
    Ω hΩ A C S hrowC hSC
  have hBC := vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
    Ω hΩ B C S hrowC hSC
  rw [abs_le]
  constructor <;> linarith

/-- **Symmetric factor-of-2 percolating complement-strip two-sided tripartite-information bound
(rows):**
If `A` satisfies the two-sided row-strip dichotomy on `R`, and `B` and `C` both meet every
column with `Bᶜ, Cᶜ` row-supported in `R`, then
`|tripartiteInformation Ω A B C| ≤
  2 * (|R| * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_le_two_rowSupport_compl_log_bdry_of_everyCol {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (R : Finset (Fin L))
    (hA : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |tripartiteInformation Ω A B C| ≤
      2 * ((R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hB : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R)) :=
    Or.inr ⟨hcolB, hRB⟩
  have hupper := tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond
    Ω hΩ A B C R hA hB hcolC hRC
  have hN := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union Ω hΩ A B C
  have hAB := vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
    Ω hΩ A B R hcolB hRB
  have hAC := vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
    Ω hΩ A C R hcolC hRC
  have hBC := vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
    Ω hΩ B C R hcolC hRC
  rw [abs_le]
  constructor <;> linarith

/-- **Proper 2D rectangular-box volume bound:**
If `S` is a proper column strip (`∃ j₀, j₀ ∉ S`), `R` is a proper row strip (`∃ i₀, i₀ ∉ R`),
and `A` is supported in the 2D box `R × S`, then
`|A| ≤ min(|S|, |R|) * boundary A`. -/
theorem card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    (A.card : ℝ) ≤ min (S.card : ℝ) (R.card : ℝ) * boundary A := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact card_le_colSupport_mul_boundary_of_properColStrip A S hproperS hSA
  · rw [min_eq_right hRS]
    exact card_le_rowSupport_mul_boundary_of_properRowStrip A R hproperR hRA

/-- **Proper 2D rectangular-box von Neumann entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A` is supported in `R × S`,
then `vonNeumannEntropy Ω A ≤ (min(|S|, |R|) * log q) * boundary A`. -/
theorem vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R) :
    vonNeumannEntropy Ω A ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary A := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
      Ω hΩ A S hproperS hSA
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
      Ω hΩ A R hproperR hRA

/-- **Proper 2D rectangular-box two-region union-entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B` are supported in `R × S`,
then `vonNeumannEntropy Ω (A ∪ B) ≤ (min(|S|, |R|) * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
      Ω hΩ A B S hproperS hSA hSB
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
      Ω hΩ A B R hproperR hRA hRB

/-- **Proper 2D rectangular-box two-sided conditional-entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B` are supported in `R × S`,
then `|conditionalEntropy Ω A B| ≤ (min(|S|, |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |conditionalEntropy Ω A B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_conditionalEntropy_le_colSupport_mul_log_add_bdry_of_properColStrip
      Ω hΩ A B S hproperS hSA hSB
  · rw [min_eq_right hRS]
    exact abs_conditionalEntropy_le_rowSupport_mul_log_add_bdry_of_properRowStrip
      Ω hΩ A B R hproperR hRA hRB

/-- **Proper 2D rectangular-box two-sided mutual-information bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B` are supported in `R × S`,
then `|mutualInformation Ω A B| ≤ (min(|S|, |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |mutualInformation Ω A B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_mutualInformation_le_colSupport_mul_log_add_bdry_of_properColStrip
      Ω hΩ A B S hproperS hSA hSB
  · rw [min_eq_right hRS]
    exact abs_mutualInformation_le_rowSupport_mul_log_add_bdry_of_properRowStrip
      Ω hΩ A B R hproperR hRA hRB

/-- **Proper 2D rectangular-box three-region union-entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B, C` are supported in
`R × S`, then
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_log_add_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_union₃_le_colSupport_mul_log_add_bdry_of_properColStrip
      Ω hΩ A B C S hproperS hSA hSB hSC
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_union₃_le_rowSupport_mul_log_add_bdry_of_properRowStrip
      Ω hΩ A B C R hproperR hRA hRB hRC

/-- **Proper 2D rectangular-box three-region conditional-mutual-information bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B, C` are supported in
`R × S`, then
`|conditionalMutualInformation Ω A B C| ≤
  (min(|S|, |R|) * log q) * (2 * boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_min_colSupport_rowSupport_log_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (2 * boundary A + boundary B + 2 * boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_condMutualInfo_le_colSupport_mul_log_bdry_of_properColStrip
      Ω hΩ A B C S hproperS hSA hSB hSC
  · rw [min_eq_right hRS]
    exact abs_condMutualInfo_le_rowSupport_mul_log_bdry_of_properRowStrip
      Ω hΩ A B C R hproperR hRA hRB hRC

/-- **Symmetric factor-of-2 proper 2D rectangular-box two-sided tripartite-information bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B, C` are supported in
`R × S`, then
`|tripartiteInformation Ω A B C| ≤
  2 * (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S)
    (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |tripartiteInformation Ω A B C| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_tripartiteInfo_le_two_colSupport_mul_log_bdry_of_properColStrip
      Ω hΩ A B C S hproperS hSA hSB hSC
  · rw [min_eq_right hRS]
    exact abs_tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_properRowStrip
      Ω hΩ A B C R hproperR hRA hRB hRC

/-- **Percolating complement-box von Neumann entropy bound:**
If `A` meets every row and every column, and `Aᶜ` is supported in the 2D box `R × S`, then
`vonNeumannEntropy Ω A ≤ (min(|S|, |R|) * log q) * boundary A`. -/
theorem vonNeumannEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (hrowA : ∀ i : Fin L, ∃ j, (i, j) ∈ A)
    (hcolA : ∀ j : Fin L, ∃ i, (i, j) ∈ A)
    (hSA : ∀ i j : Fin L, (i, j) ∉ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∉ A → i ∈ R) :
    vonNeumannEntropy Ω A ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary A := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
      Ω hΩ A S hrowA hSA
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol
      Ω hΩ A R hcolA hRA

/-- **Percolating complement-box two-region union-entropy bound:**
If `B` meets every row and every column, and `Bᶜ` is supported in the 2D box `R × S`, then for
*every* region `A` (with zero strip hypotheses on `A`),
`vonNeumannEntropy Ω (A ∪ B) ≤ (min(|S|, |R|) * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
      Ω hΩ A B S hrowB hSB
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
      Ω hΩ A B R hcolB hRB

/-- **Percolating complement-box two-sided conditional-entropy bound:**
If `B` meets every row and every column, and `Bᶜ` is supported in `R × S`, then for *every*
region `A` (with zero strip hypotheses on `A`),
`|conditionalEntropy Ω A B| ≤ (min(|S|, |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |conditionalEntropy Ω A B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_conditionalEntropy_le_colSupport_compl_mul_log_add_boundary_of_everyRow
      Ω hΩ A B S hrowB hSB
  · rw [min_eq_right hRS]
    exact abs_conditionalEntropy_le_rowSupport_compl_mul_log_add_boundary_of_everyCol
      Ω hΩ A B R hcolB hRB

/-- **Percolating complement-box three-region union-entropy bound:**
If `C` meets every row and every column, and `Cᶜ` is supported in `R × S`, then for *any*
regions `A, B` (with zero strip hypotheses on `A` or `B`),
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_union₃_le_colSupport_compl_log_add_bdry_of_everyRow_right
      Ω hΩ A B C S hrowC hSC
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_union₃_le_rowSupport_compl_log_add_bdry_of_everyCol_right
      Ω hΩ A B C R hcolC hRC

/-- **Percolating complement-box three-region conditional-mutual-information bound:**
If `C` meets every row and every column, and `Cᶜ` is supported in `R × S`, then for *any*
regions `A, B` (with zero strip hypotheses on `A` or `B`),
`|conditionalMutualInformation Ω A B C| ≤
  (min(|S|, |R|) * log q) * (2 * boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine_cond
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (2 * boundary A + boundary B + 2 * boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond
      Ω hΩ A B C S hrowC hSC
  · rw [min_eq_right hRS]
    exact abs_condMutualInfo_le_rowSupport_compl_log_bdry_of_everyCol_cond
      Ω hΩ A B C R hcolC hRC

/-- **Symmetric factor-of-2 percolating complement-box two-sided tripartite-information bound:**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`B` and `C` both meet every row and every column with `Bᶜ, Cᶜ` supported in `R × S`, then
`|tripartiteInformation Ω A B C| ≤
  2 * (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |tripartiteInformation Ω A B C| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_tripartiteInfo_le_two_colSupport_compl_log_bdry_of_everyRow
      Ω hΩ A B C S hAS hrowB hSB hrowC hSC
  · rw [min_eq_right hRS]
    exact abs_tripartiteInfo_le_two_rowSupport_compl_log_bdry_of_everyCol
      Ω hΩ A B C R hAR hcolB hRB hcolC hRC

/-- **Mixed-dichotomy 2D rectangular-box minimum-volume bound:**
Whenever `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`
(independently along each axis), `(min A.card Aᶜ.card : ℝ) ≤ min(|S|, |R|) * boundary A`. -/
theorem min_card_le_min_colSupport_rowSupport_mul_boundary_of_dichotomy (A : Finset (Vertex L))
    (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    (min A.card Aᶜ.card : ℝ) ≤ min (S.card : ℝ) (R.card : ℝ) * boundary A := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact min_card_le_colSupport_mul_boundary_of_noFullRow_or_everyRow A S hAS
  · rw [min_eq_right hRS]
    exact min_card_le_rowSupport_mul_boundary_of_noFullCol_or_everyCol A R hAR

/-- **Mixed-dichotomy 2D rectangular-box single-region entropy bound (not an area law):**
Whenever `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
`vonNeumannEntropy Ω A ≤ (min(|S|, |R|) * log q) * boundary A` for every unit vector `Ω`. -/
theorem vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    vonNeumannEntropy Ω A ≤ (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary A := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow Ω hΩ A S hAS
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol Ω hΩ A R hAR

/-- **Mixed-dichotomy 2D rectangular-box complementary-cut mutual-information bound:**
Whenever `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
`mutualInformation Ω A Aᶜ ≤ (2 * min(|S|, |R|) * log q) * boundary A` for every unit vector `Ω`. -/
theorem mutualInfo_compl_right_le_two_min_colSupport_rowSupport_log_bdry_of_dichotomy {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    mutualInformation Ω A Aᶜ ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary A := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact mutualInformation_compl_right_le_two_colSupport_log_bdry_of_noFullRow_or_everyRow
      Ω hΩ A S hAS
  · rw [min_eq_right hRS]
    exact mutualInformation_compl_right_le_two_rowSupport_log_bdry_of_noFullCol_or_everyCol
      Ω hΩ A R hAR

/-- **Mixed-dichotomy 2D rectangular-box complementary-cut conditional-entropy bound:**
Whenever `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
`|conditionalEntropy Ω A Aᶜ| ≤ (min(|S|, |R|) * log q) * boundary A` for every unit vector `Ω`. -/
theorem abs_condEntropy_compl_right_le_min_colSupport_rowSupport_log_bdry_of_dichotomy {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    |conditionalEntropy Ω A Aᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary A := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_condEntropy_compl_right_le_colSupport_log_bdry_of_noFullRow_or_everyRow Ω hΩ A S hAS
  · rw [min_eq_right hRS]
    exact abs_condEntropy_compl_right_le_rowSupport_log_bdry_of_noFullCol_or_everyCol Ω hΩ A R hAR

/-- **Mixed-dichotomy 2D rectangular-box negative conditional-entropy bound:**
For any region `A` (with zero strip or box hypotheses on `A`) and any conditioning region `B`
satisfying both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
`-conditionalEntropy Ω A B ≤ (min(|S|, |R|) * log q) * boundary B`. -/
theorem neg_conditionalEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    -conditionalEntropy Ω A B ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary B := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact neg_conditionalEntropy_le_colSupport_mul_log_bdry_of_noFullRow_or_everyRow Ω hΩ A B S hBS
  · rw [min_eq_right hRS]
    exact neg_conditionalEntropy_le_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol Ω hΩ A B R hBR

/-- **Two-region shared-box mixed-dichotomy mutual-information bound:**
Whenever `A` and `B` each satisfy both the column-strip dichotomy on `S` and the row-strip
dichotomy on `R`,
`mutualInformation Ω A B ≤ (min(|S|, |R|) * log q) * (boundary A + boundary B)`. -/
theorem mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_dichotomy {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    mutualInformation Ω A B ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact mutualInformation_le_colSupport_mul_log_add_bdry_of_noFullRow_or_everyRow
      Ω hΩ A B S hAS hBS
  · rw [min_eq_right hRS]
    exact mutualInformation_le_rowSupport_mul_log_add_bdry_of_noFullCol_or_everyCol
      Ω hΩ A B R hAR hBR

/-- **Asymmetric two-region 2D-box dichotomy mutual-information bound:**
Whenever `A` satisfies the 2D dichotomy for `(SA, RA)` and `B` satisfies it for `(SB, RB)`
(with independent aspect ratios for `A` and `B`),
`mutualInformation Ω A B ≤
  (min(|SA|, |RA|) * log q) * boundary A + (min(|SB|, |RB|) * log q) * boundary B`. -/
theorem mutualInformation_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L))
    (SA RA SB RB : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    mutualInformation Ω A B ≤
      (min (SA.card : ℝ) (RA.card : ℝ) * Real.log q) * boundary A +
        (min (SB.card : ℝ) (RB.card : ℝ) * Real.log q) * boundary B := by
  linarith [mutualInformation_le_add_vonNeumannEntropy Ω hΩ A B,
    vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
      Ω hΩ A SA RA hAS hAR,
    vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
      Ω hΩ B SB RB hBS hBR]

/-- **Asymmetric 4-partition 2D-box dichotomy conditional-mutual-information bound:**
For disjoint regions `A, B` satisfying the 2D dichotomy for `(SA, RA)` and `(SB, RB)`
respectively,
`conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
  (min(|SA|, |RA|) * log q) * boundary A + (min(|SB|, |RB|) * log q) * boundary B`. -/
theorem condMutualInfo_compl_union_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) {A B : Finset (Vertex L)} (hAB : Disjoint A B)
    (SA RA SB RB : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
      (min (SA.card : ℝ) (RA.card : ℝ) * Real.log q) * boundary A +
        (min (SB.card : ℝ) (RB.card : ℝ) * Real.log q) * boundary B := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hAB]
  exact mutualInformation_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy
    Ω hΩ A B SA RA SB RB hAS hAR hBS hBR

/-- **Percolating complement-box two-sided mutual-information bound (`everyLine` right factor):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`B` meets every row and every column with `Bᶜ` supported in `R × S`, then
`|mutualInformation Ω A B| ≤ (min(|S|, |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |mutualInformation Ω A B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * (boundary A + boundary B) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_mutualInformation_le_colSupport_compl_log_add_bdry_of_everyRow
      Ω hΩ A B S hAS hrowB hSB
  · rw [min_eq_right hRS]
    exact abs_mutualInformation_le_rowSupport_compl_log_add_bdry_of_everyCol
      Ω hΩ A B R hAR hcolB hRB

/-- **Proper 2D rectangular-box three-region union mutual-information bound:**
If `A, B, C` are supported in a proper 2D box `R × S` (`∃ j₀ ∉ S` and `∃ i₀ ∉ R`), then
`|mutualInformation Ω A (B ∪ C)| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |mutualInformation Ω A (B ∪ C)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact abs_mutualInfo_union_right_le_colSupport_log_bdry_of_properColStrip
      Ω hΩ A B C S hproperS hSA hSB hSC
  · rw [min_eq_right hRS]
    exact abs_mutualInfo_union_right_le_rowSupport_log_bdry_of_properRowStrip
      Ω hΩ A B C R hproperR hRA hRB hRC

/-- **One-sided `(3, 2, 2)` 2D-box tripartite-information upper bound under dichotomy and
percolating conditioner:**
If `A` and `B` satisfy both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
and `C` meets every row and every column with `Cᶜ` supported in `R × S`, then
`tripartiteInformation Ω A B C ≤
  (min(|S|, |R|) * log q) * (3 * boundary A + 2 * boundary B + 2 * boundary C)`. -/
theorem tripartiteInfo_le_min_colSupport_rowSupport_log_bdry_of_everyLine_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    tripartiteInformation Ω A B C ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (3 * boundary A + 2 * boundary B + 2 * boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact tripartiteInfo_le_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond
      Ω hΩ A B C S hAS hBS hrowC hSC
  · rw [min_eq_right hRS]
    exact tripartiteInfo_le_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond
      Ω hΩ A B C R hAR hBR hcolC hRC

/-- **Symmetric factor-of-2 one-sided 2D-box tripartite-information upper bound under dichotomy
and percolating conditioner:**
If `A` and `B` satisfy both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
and `C` meets every row and every column with `Cᶜ` supported in `R × S`, then
`tripartiteInformation Ω A B C ≤
  2 * (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_everyLine_cond {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    tripartiteInformation Ω A B C ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact tripartiteInfo_le_two_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond
      Ω hΩ A B C S hAS hBS hrowC hSC
  · rw [min_eq_right hRS]
    exact tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond
      Ω hΩ A B C R hAR hBR hcolC hRC

/-- **Positive-pan upper bound on conditional mutual information:**
Splitting the 4-term identity
`I_Ω(A : B | C) = (S_Ω(A ∪ C) + S_Ω(B ∪ C)) - (S_Ω(A ∪ B ∪ C) + S_Ω(C))`
and using non-negativity of `S_Ω(A ∪ B ∪ C)` and `S_Ω(C)` yields
`I_Ω(A : B | C) ≤ S_Ω(A ∪ C) + S_Ω(B ∪ C)` for every unit vector `Ω`. -/
theorem conditionalMutualInformation_le_add_vonNeumannEntropy_union {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) :
    conditionalMutualInformation Ω A B C ≤
      vonNeumannEntropy Ω (A ∪ C) + vonNeumannEntropy Ω (B ∪ C) := by
  rw [conditionalMutualInformation_eq_vonNeumannEntropy]
  have hABC := vonNeumannEntropy_nonneg Ω hΩ (A ∪ B ∪ C)
  have hC := vonNeumannEntropy_nonneg Ω hΩ C
  linarith

/-- **Negative-pan upper bound on negated conditional mutual information:**
Splitting the 4-term identity
`I_Ω(A : B | C) = (S_Ω(A ∪ C) + S_Ω(B ∪ C)) - (S_Ω(A ∪ B ∪ C) + S_Ω(C))`
and using non-negativity of `S_Ω(A ∪ C)` and `S_Ω(B ∪ C)` yields
`-I_Ω(A : B | C) ≤ S_Ω(A ∪ B ∪ C) + S_Ω(C)` for every unit vector `Ω`. -/
theorem neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃ {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) :
    -conditionalMutualInformation Ω A B C ≤
      vonNeumannEntropy Ω (A ∪ B ∪ C) + vonNeumannEntropy Ω C := by
  rw [conditionalMutualInformation_eq_vonNeumannEntropy]
  have hAC := vonNeumannEntropy_nonneg Ω hΩ (A ∪ C)
  have hBC := vonNeumannEntropy_nonneg Ω hΩ (B ∪ C)
  linarith

/-- **Symmetric `(1, 1, 2)` 2D rectangular-box conditional-mutual-information bound:**
If `S` is a proper column support (`∃ j₀, j₀ ∉ S`), `R` is a proper row support (`∃ i₀, i₀ ∉ R`),
and `A, B, C` are supported in `R × S`, then the 4-term CMI sign split sharpens the `(2, 1, 2)`
weights to the symmetric `(1, 1, 2)` bound
`|conditionalMutualInformation Ω A B C| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox {q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + 2 * boundary C) := by
  have hP := conditionalMutualInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃ Ω hΩ A B C
  have hAC := vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A C S R hproperS hproperR hSA hSC hRA hRC
  have hBC := vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ B C S R hproperS hproperR hSB hSC hRB hRC
  have hABC := vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A B C S R hproperS hproperR hSA hSB hSC hRA hRB hRC
  have hC := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ C S R hproperS hproperR hSC hRC
  rw [abs_le]
  constructor <;> linarith

/-- **Symmetric `(1, 1, 2)` 2D percolating-conditioner conditional-mutual-information bound:**
If `C` meets every row and every column and `Cᶜ` is supported in `R × S`, then for *any* regions
`A, B` (with no box or strip hypotheses on `A` and `B`), the 4-term CMI sign split sharpens the
`(2, 2, 3)` weights to the symmetric `(1, 1, 2)` bound
`|conditionalMutualInformation Ω A B C| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + 2 * boundary C) := by
  have hP := conditionalMutualInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃ Ω hΩ A B C
  have hAC := vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A C S R hrowC hcolC hSC hRC
  have hBC := vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ B C S R hrowC hcolC hSC hRC
  have hABC := vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A B C S R hrowC hcolC hSC hRC
  have hC := vonNeumannEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ C S R hrowC hcolC hSC hRC
  rw [abs_le]
  constructor <;> linarith

/-! ### Bounded-Use Edge-Circuit Linear Area-Law Hierarchy (`2 * D * log q`) -/

/-- **Two-region union entropy bound for a bounded-use edge circuit:**
For any state prepared from `productGround c` by an edge circuit `gs` using each edge at most
`D` times, and any regions `A, B` (with no geometric strip or box hypothesis),
`vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
  (2 * D * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have h1 := entropy_edge_circuit_le_boundary gs (A ∪ B) c D hD
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Indexed finite-union (`biUnion`) entropy bound for a bounded-use edge circuit:**
For any finite family `s` of regions `f i`, a `D`-bounded-use edge circuit state satisfies
`vonNeumannEntropy Ω (s.biUnion f) ≤ (2 * D * log q) * ∑ i ∈ s, boundary (f i)`. -/
theorem vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary {q : ℕ} {ι : Type*}
    (gs : List (EdgeGate L q)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) ≤
      (2 * D * Real.log q) * ∑ i ∈ s, boundary (f i) := by
  classical
  have h1 := entropy_edge_circuit_le_boundary gs (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ i ∈ s, boundary (f i) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Three-region union entropy bound for a bounded-use edge circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state,
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤ (2 * D * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ B ∪ C) ≤
      (2 * D * Real.log q) * (boundary A + boundary B + boundary C) := by
  have h1 := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs (A ∪ B) C c D hD
  have hbu : boundary (A ∪ B) ≤ boundary A + boundary B := boundary_union_le A B
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  have h2 : (2 * (D : ℝ) * Real.log q) * (boundary (A ∪ B) + boundary C) ≤
      (2 * (D : ℝ) * Real.log q) * (boundary A + boundary B + boundary C) :=
    mul_le_mul_of_nonneg_left (by linarith) hnonneg
  exact h1.trans h2

/-- **Complementary-cut mutual-information bound for a bounded-use edge circuit:**
For any region `A` and a `D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω A Aᶜ ≤ (4 * D * log q) * boundary A`. -/
theorem mutualInfo_compl_right_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ ≤
      (4 * D * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ A]
  linarith [entropy_edge_circuit_le_boundary gs A c D hD]

/-- **Complementary-cut two-sided conditional-entropy bound for a bounded-use edge circuit:**
For any region `A` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω A Aᶜ| ≤ (2 * D * log q) * boundary A`. -/
theorem abs_condEntropy_compl_right_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ| ≤
      (2 * D * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ A, abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ A)]
  exact entropy_edge_circuit_le_boundary gs A c D hD

/-- **Negated conditional-entropy bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`-conditionalEntropy Ω A B ≤ (2 * D * log q) * boundary B`. -/
theorem neg_conditionalEntropy_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    -conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (2 * D * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  exact (neg_conditionalEntropy_le_vonNeumannEntropy _ hΩ A B).trans
    (entropy_edge_circuit_le_boundary gs B c D hD)

/-- **Two-sided conditional-entropy bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω A B| ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  refine abs_le.mpr ⟨?_, (conditionalEntropy_le_vonNeumannEntropy_union _ hΩ A B).trans
    (vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD)⟩
  have h1 := neg_conditionalEntropy_edge_circuit_le_boundary gs A B c D hD
  have hbA : 0 ≤ boundary A := boundary_nonneg A
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  nlinarith

/-- **One-sided mutual-information bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω A B ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem mutualInformation_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hA := entropy_edge_circuit_le_boundary gs A c D hD
  have hB := entropy_edge_circuit_le_boundary gs B c D hD
  linarith [mutualInformation_le_add_vonNeumannEntropy _ hΩ A B]

/-- **Two-sided mutual-information bound for a bounded-use edge circuit:**
For any regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`|mutualInformation Ω A B| ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  refine abs_le.mpr ⟨?_, mutualInformation_edge_circuit_le_add_boundary gs A B c D hD⟩
  have h1 := (neg_mutualInformation_le_vonNeumannEntropy_union _ hΩ A B).trans
    (vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD)
  linarith

/-- **Complementary-union conditional-mutual-information bound for a bounded-use edge circuit:**
For any disjoint regions `A, B` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω A B (A ∪ B)ᶜ| ≤ (2 * D * log q) * (boundary A + boundary B)`. -/
theorem abs_condMutualInfo_compl_union_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) {A B : Finset (Vertex L)} (hAB : Disjoint A B)
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (A ∪ B)ᶜ| ≤
      (2 * D * Real.log q) * (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hAB]
  exact abs_mutualInformation_edge_circuit_le_add_boundary gs A B c D hD

/-- **Symmetric `(1, 1, 2)` two-sided conditional-mutual-information bound for a bounded-use
edge circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω A B C| ≤
  (2 * D * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_edge_circuit_le_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (2 * D * Real.log q) * (boundary A + boundary B + 2 * boundary C) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  have hΩ : ‖Ω‖ = 1 := (runLocalGates_norm _ _).trans (productGround_norm c)
  have hP := conditionalMutualInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃ Ω hΩ A B C
  have hAC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A C c D hD
  have hBC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs B C c D hD
  have hABC := vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  have hC := entropy_edge_circuit_le_boundary gs C c D hD
  rw [abs_le]
  constructor <;> linarith

/-- **Symmetric factor-of-2 two-sided tripartite-information bound for a bounded-use edge
circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state `Ω`,
`|tripartiteInformation Ω A B C| ≤
  (4 * D * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (4 * D * Real.log q) * (boundary A + boundary B + boundary C) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  have hΩ : ‖Ω‖ = 1 := (runLocalGates_norm _ _).trans (productGround_norm c)
  have hP := tripartiteInformation_le_add_vonNeumannEntropy_union Ω hΩ A B C
  have hN := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union Ω hΩ A B C
  have hA := entropy_edge_circuit_le_boundary gs A c D hD
  have hB := entropy_edge_circuit_le_boundary gs B c D hD
  have hC := entropy_edge_circuit_le_boundary gs C c D hD
  have hABC := vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  have hAB := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD
  have hAC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A C c D hD
  have hBC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs B C c D hD
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric minimum bound for a bounded-use edge circuit:**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
any `D`-bounded-use edge circuit state satisfies the minimum of the dynamical (`2 * D`) and
geometric (`min(|S|, |R|)`) area-law bounds:
`vonNeumannEntropy Ω A ≤ (min (2 * D) (min |S| |R|) * log q) * boundary A`. -/
theorem vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact entropy_edge_circuit_le_boundary gs A c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
      _ hΩ A S R hAS hAR

/-- **Percolating complement-box three-region union mutual-information bound:**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* region `B`
(with zero geometric hypotheses on `B`),
`|mutualInformation Ω A (B ∪ C)| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |mutualInformation Ω A (B ∪ C)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hP := mutualInformation_le_add_vonNeumannEntropy Ω hΩ A (B ∪ C)
  have hN := neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A (B ∪ C)
  rw [← Finset.union_assoc] at hN
  have hA := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
    Ω hΩ A S R hAS hAR
  have hBC := vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ B C S R hrowC hcolC hSC hRC
  have hABC := vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A B C S R hrowC hcolC hSC hRC
  rw [abs_le]
  constructor <;> linarith

/-- **Three-region union mutual-information bound for a bounded-use edge circuit:**
For any regions `A, B, C` and a `D`-bounded-use edge circuit state `Ω`,
`|mutualInformation Ω A (B ∪ C)| ≤
  (2 * D * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_edge_circuit_le_add_boundary {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (B ∪ C)| ≤
      (2 * D * Real.log q) * (boundary A + boundary B + boundary C) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  have hΩ : ‖Ω‖ = 1 := (runLocalGates_norm _ _).trans (productGround_norm c)
  have hP := mutualInformation_le_add_vonNeumannEntropy Ω hΩ A (B ∪ C)
  have hN := neg_mutualInformation_le_vonNeumannEntropy_union Ω hΩ A (B ∪ C)
  rw [← Finset.union_assoc] at hN
  have hA := entropy_edge_circuit_le_boundary gs A c D hD
  have hBC := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs B C c D hD
  have hABC := vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  rw [abs_le]
  constructor <;> linarith

/-! ### Multi-Region Joint Dynamical-and-Geometric Minimum Hierarchy -/

/-- **Joint dynamical-and-geometric complementary-cut mutual-information bound:**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω A Aᶜ ≤ (2 * min (2 * D) (min |S| |R|) * log q) * boundary A`. -/
theorem mutualInfo_compl_right_edge_circuit_le_two_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ ≤
      (2 * min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_compl_right_edge_circuit_le_boundary gs A c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_compl_right_le_two_min_colSupport_rowSupport_log_bdry_of_dichotomy
      _ hΩ A S R hAS hAR

/-- **Joint dynamical-and-geometric complementary-cut conditional-entropy bound:**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A Aᶜ| ≤ (min (2 * D) (min |S| |R|) * log q) * boundary A`. -/
theorem abs_condEntropy_compl_right_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R))) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A Aᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary A := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_compl_right_edge_circuit_le_boundary gs A c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_compl_right_le_min_colSupport_rowSupport_log_bdry_of_dichotomy
      _ hΩ A S R hAS hAR

/-- **Joint dynamical-and-geometric negated conditional-entropy bound:**
For any region `A` (with zero geometric hypotheses on `A`) and any conditioning region `B`
satisfying both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`,
`-conditionalEntropy Ω A B ≤ (min (2 * D) (min |S| |R|) * log q) * boundary B`. -/
theorem neg_conditionalEntropy_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    -conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact neg_conditionalEntropy_edge_circuit_le_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact neg_conditionalEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
      _ hΩ A B S R hBS hBR

/-- **Joint dynamical-and-geometric shared-box mutual-information upper bound:**
Whenever `A` and `B` satisfy both the column-strip dichotomy on `S` and the row-strip dichotomy
on `R`, any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω A B ≤ (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem mutualInformation_edge_circuit_le_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ S)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ R))) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact mutualInformation_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_dichotomy
      _ hΩ A B S R hAS hAR hBS hBR

/-- **Asymmetric two-region joint dynamical-and-geometric mutual-information bound:**
Whenever `A` satisfies the 2D dichotomy for `(SA, RA)` and `B` satisfies it for `(SB, RB)`
independently, any `D`-bounded-use edge circuit state `Ω` selects the tighter of `2 * D` and
`min(|S|, |R|)` for each region separately:
`mutualInformation Ω A B ≤
  (min (2 * D) (min |SA| |RA|) * log q) * boundary A +
    (min (2 * D) (min |SB| |RB|) * log q) * boundary B`. -/
theorem mutualInformation_edge_circuit_le_add_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (SA RA SB RB : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B ≤
      (min (2 * (D : ℝ)) (min (SA.card : ℝ) (RA.card : ℝ)) * Real.log q) * boundary A +
        (min (2 * (D : ℝ)) (min (SB.card : ℝ) (RB.card : ℝ)) * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  linarith [mutualInformation_le_add_vonNeumannEntropy _ hΩ A B,
    vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy gs A SA RA c D hD hAS hAR,
    vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy gs B SB RB c D hD hBS hBR]

/-- **Asymmetric 4-partition joint dynamical-and-geometric conditional-mutual-information bound:**
For disjoint `A, B` satisfying the 2D dichotomy for `(SA, RA)` and `(SB, RB)` respectively,
any `D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω A B (A ∪ B)ᶜ ≤
  (min (2 * D) (min |SA| |RA|) * log q) * boundary A +
    (min (2 * D) (min |SB| |RB|) * log q) * boundary B`. -/
theorem condMutualInfo_compl_union_edge_circuit_le_add_min_depth_dichotomy {q : ℕ}
    (gs : List (EdgeGate L q)) {A B : Finset (Vertex L)} (hAB : Disjoint A B)
    (SA RA SB RB : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ SA)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ SA)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ RA)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ RA)))
    (hBS : ((∀ i : Fin L, ∃ j, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → j ∈ SB)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → j ∈ SB)))
    (hBR : ((∀ j : Fin L, ∃ i, (i, j) ∉ B) ∧ (∀ i j : Fin L, (i, j) ∈ B → i ∈ RB)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ B) ∧ (∀ i j : Fin L, (i, j) ∉ B → i ∈ RB))) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (A ∪ B)ᶜ ≤
      (min (2 * (D : ℝ)) (min (SA.card : ℝ) (RA.card : ℝ)) * Real.log q) * boundary A +
        (min (2 * (D : ℝ)) (min (SB.card : ℝ) (RB.card : ℝ)) * Real.log q) * boundary B := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hAB]
  exact mutualInformation_edge_circuit_le_add_min_depth_dichotomy
    gs A B SA RA SB RB c D hD hAS hAR hBS hBR

/-- **Joint dynamical-and-geometric two-region union-entropy bound (`properBox`):**
When `A, B` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state `Ω`
satisfies
`vonNeumannEntropy Ω (A ∪ B) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B S R hproperS hproperR hSA hSB hRA hRB

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound (`properBox`):**
When `A, B` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state `Ω`
satisfies
`|conditionalEntropy Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B S R hproperS hproperR hSA hSB hRA hRB

/-- **Joint dynamical-and-geometric two-sided mutual-information bound (`properBox`):**
When `A, B` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state `Ω`
satisfies
`|mutualInformation Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R) :
    |mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInformation_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B S R hproperS hproperR hSA hSB hRA hRB

/-- **Joint dynamical-and-geometric three-region union-entropy bound (`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ B ∪ C) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hSB hSC hRA hRB hRC

/-- **Joint dynamical-and-geometric three-region union mutual-information bound (`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|mutualInformation Ω A (B ∪ C)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_edge_circuit_le_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (B ∪ C)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_union_right_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hRA hSB hRB hSC hRC

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
(`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalMutualInformation Ω A B C| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_edge_circuit_le_symm_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_edge_circuit_le_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hRA hSB hRB hSC hRC

/-- **Symmetric factor-of-2 joint dynamical-and-geometric tripartite-information bound
(`properBox`):**
When `A, B, C` are supported in a proper 2D box `R × S`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|tripartiteInformation Ω A B C| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_edge_circuit_le_two_min_depth_properBox {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hSC : ∀ i j : Fin L, (i, j) ∈ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∈ C → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_edge_circuit_le_add_boundary gs A B C c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox
      _ hΩ A B C S R hproperS hproperR hSA hSB hSC hRA hRB hRC

/-- **Joint dynamical-and-geometric two-region union-entropy bound (`everyLine`):**
If `B` meets every row and every column with `Bᶜ` supported in `R × S`, then for *any* region
`A` (with zero geometric hypotheses on `A`), any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (A ∪ B) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem vonNeumannEntropy_union_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) (A ∪ B) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B S R hrowB hcolB hSB hRB

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound (`everyLine`):**
If `B` meets every row and every column with `Bᶜ` supported in `R × S`, then for *any* region
`A` (with zero geometric hypotheses on `A`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_conditionalEntropy_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |conditionalEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B S R hrowB hcolB hSB hRB

/-- **Joint dynamical-and-geometric two-sided mutual-information bound (`everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`B` meets every row and every column with `Bᶜ` supported in `R × S`, any `D`-bounded-use edge
circuit state `Ω` satisfies
`|mutualInformation Ω A B| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B)`. -/
theorem abs_mutualInformation_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R) :
    |mutualInformation (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInformation_edge_circuit_le_add_boundary gs A B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B S R hAS hAR hrowB hcolB hSB hRB

/-- **Joint dynamical-and-geometric three-region union-entropy bound (`everyLine`):**
If `C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* regions
`A, B` (with zero geometric hypotheses on `A` or `B`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`vonNeumannEntropy Ω (A ∪ B ∪ C) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem vonNeumannEntropy_union₃_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ B ∪ C) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union₃_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hrowC hcolC hSC hRC

/-- **Joint dynamical-and-geometric three-region union mutual-information bound (`everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* region `B`
(with zero geometric hypotheses on `B`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω A (B ∪ C)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_mutualInfo_union_right_edge_circuit_le_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (B ∪ C)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_union_right_edge_circuit_le_add_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hAS hAR hrowC hcolC hSC hRC

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
(`everyLine`):**
If `C` meets every row and every column with `Cᶜ` supported in `R × S`, then for *any* regions
`A, B` (with zero geometric hypotheses on `A` or `B`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalMutualInformation Ω A B C| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * boundary C)`. -/
theorem abs_condMutualInfo_edge_circuit_le_symm_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_edge_circuit_le_boundary gs A B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hrowC hcolC hSC hRC

/-- **Symmetric factor-of-2 joint dynamical-and-geometric tripartite-information bound
(`everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
`B` and `C` both meet every row and every column with `Bᶜ, Cᶜ` supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω A B C| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + boundary C)`. -/
theorem abs_tripartiteInfo_edge_circuit_le_two_min_depth_everyLine {q : ℕ}
    (gs : List (EdgeGate L q)) (A B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    (hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ C)
    (hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ C)
    (hSC : ∀ i j : Fin L, (i, j) ∉ C → j ∈ S)
    (hRC : ∀ i j : Fin L, (i, j) ∉ C → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + boundary C) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_edge_circuit_le_add_boundary gs A B C c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
      _ hΩ A B C S R hAS hAR hrowB hcolB hSB hRB hrowC hcolC hSC hRC

/-! ### Finite-Family Indexed-Union (`s.biUnion f`) Linear Area-Law Hierarchy

We lift the single-region, two-region, and three-region linear-boundary bounds to arbitrary
finite-family indexed unions `s.biUnion f` (`s : Finset ι`, `f : ι → Finset (Vertex L)`) by
combining subadditivity of the grid perimeter (`boundary_biUnion_le s f`:
`boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k)`) with two dual set-theoretic closure mechanisms:
1. **Universal downward box closure (`properColStrip`, `properRowStrip`, `properBox`):** If every
   member `f k` (`k ∈ s`) is supported in `S` (or `R × S`), then `s.biUnion f` is also supported in
   `S` (or `R × S`) for *every* `s : Finset ι` (including `s = ∅`, where `s.biUnion f = ∅`
   satisfies the support condition vacuously).
2. **Existential upward percolating-complement closure (`everyRow`, `everyCol`, `everyLine`):**
   Whereas `s = ∅` cannot percolate (confirming the Heartbeat #828 falsifier), the presence of a
   *single* percolating anchor `k₀ ∈ s` whose region `f k₀` meets every row/column with `(f k₀)ᶜ`
   supported in `S` (or `R × S`) forces `s.biUnion f` (and `A ∪ s.biUnion f`) to percolate with
   complement contained in `(f k₀)ᶜ ⊆ R × S`, while leaving all other regions `f k` (`k ≠ k₀`)
   completely unconstrained. -/

/-- **Proper-column-strip indexed-union (`biUnion`) entropy bound:**
If `S` is a proper column strip (`∃ j₀ : Fin L, j₀ ∉ S`) and every region `f k` (`k ∈ s`) has
column support in `S`, then `s.biUnion f` also has column support in `S`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|S| * log q) * ∑ k ∈ s, boundary (f k)` for every unit
vector `Ω`. -/
theorem vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S : Finset (Fin L))
    (hproper : ∃ j₀ : Fin L, j₀ ∉ S)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((S.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have h1 := vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
    Ω hΩ (s.biUnion f) S hproper hS
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper-row-strip indexed-union (`biUnion`) entropy bound:**
If `R` is a proper row strip (`∃ i₀ : Fin L, i₀ ∉ R`) and every region `f k` (`k ∈ s`) has row
support in `R`, then `s.biUnion f` also has row support in `R`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|R| * log q) * ∑ k ∈ s, boundary (f k)` for every unit
vector `Ω`. -/
theorem vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (R : Finset (Fin L))
    (hproper : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
    Ω hΩ (s.biUnion f) R hproper hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper 2D rectangular-box indexed-union (`biUnion`) entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and every region `f k` (`k ∈ s`) is
supported in `R × S`, then
`vonNeumannEntropy Ω (s.biUnion f) ≤ (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)` for every
unit vector `Ω`. -/
theorem vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
      Ω hΩ s f S hproperS hfS
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
      Ω hΩ s f R hproperR hfR

/-- **Percolating complement-strip indexed-union (`biUnion`) entropy bound (columns):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and `(f k₀)ᶜ` column-supported
in `S` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then `s.biUnion f` also meets
every row with `(s.biUnion f)ᶜ ⊆ (f k₀)ᶜ` column-supported in `S`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|S| * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((S.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
    Ω hΩ (s.biUnion f) S hrow hS
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (S.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-strip indexed-union (`biUnion`) entropy bound (rows):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every column and `(f k₀)ᶜ` row-supported
in `R` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then `s.biUnion f` also meets
every column with `(s.biUnion f)ᶜ ⊆ (f k₀)ᶜ` row-supported in `R`, so
`vonNeumannEntropy Ω (s.biUnion f) ≤ (|R| * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      ((R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  classical
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol
    Ω hΩ (s.biUnion f) R hcol hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ (R.card : ℝ) * Real.log q :=
    mul_nonneg (Nat.cast_nonneg _) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box indexed-union (`biUnion`) entropy bound (`everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then
`vonNeumannEntropy Ω (s.biUnion f) ≤ (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rcases le_total (S.card : ℝ) (R.card : ℝ) with hSR | hRS
  · rw [min_eq_left hSR]
    exact vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
      Ω hΩ s f S hk₀ hrow₀ hS₀
  · rw [min_eq_right hRS]
    exact vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
      Ω hΩ s f R hk₀ hcol₀ hR₀

/-- **Proper 2D rectangular-box union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound:**
If `S` is a proper column strip, `R` is a proper row strip, and `A` and every `f k` (`k ∈ s`) are
supported in `R × S`, then
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A (s.biUnion f) S R hproperS hproperR hSA hS hRA hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound
(`everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S`, then for *any* region `A` and *any* satellite regions `f k`
(`k ≠ k₀`, with zero geometric hypotheses on `A` or `f k`),
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A (s.biUnion f) S R hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound for a bounded-use edge circuit:**
For any region `A` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (2 * D * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ s.biUnion f) ≤
      (2 * D * Real.log q) * (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := vonNeumannEntropy_union_edge_circuit_le_add_boundary gs A (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper 2D rectangular-box two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A` and every `f k` (`k ∈ s`) are
supported in `R × S`, then
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A (s.biUnion f) S R hproperS hproperR hSA hS hRA hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S`, then for *any* region `A` and *any* satellite regions `f k`
(`k ≠ k₀`, with zero geometric hypotheses on `A` or `f k`),
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A (s.biUnion f) S R hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Two-sided conditional-entropy bound conditioned on an indexed union for a bounded-use edge
circuit:**
For any region `A` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (2 * D * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (2 * D * Real.log q) * (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := abs_conditionalEntropy_edge_circuit_le_add_boundary gs A (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Proper 2D rectangular-box two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A` and every `f k` (`k ∈ s`) are
supported in `R × S`, then
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |mutualInformation Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
    Ω hΩ A (s.biUnion f) S R hproperS hproperR hSA hS hRA hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Percolating complement-box two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`, `everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with *zero* geometric hypotheses on `f k` for `k ≠ k₀`), then
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |mutualInformation Ω A (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A (s.biUnion f) S R hAS hAR hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Two-sided mutual-information bound against an indexed union for a bounded-use edge
circuit:**
For any region `A` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit state
`Ω` satisfies
`|mutualInformation Ω A (s.biUnion f)| ≤
  (2 * D * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (2 * D * Real.log q) * (boundary A + ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := abs_mutualInformation_edge_circuit_le_add_boundary gs A (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left hbu hnonneg]

/-- **Symmetric `(1, 1, 2)` 2D rectangular-box conditional-mutual-information bound conditioned on
an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `properBox`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B` and every `f k` (`k ∈ s`)
are supported in `R × S`, then
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalMutualInformation Ω A B (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  classical
  have hS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox
    Ω hΩ A B (s.biUnion f) S R hproperS hproperR hSA hRA hSB hRB hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have h2bu : 2 * boundary (s.biUnion f) ≤ 2 * ∑ k ∈ s, boundary (f k) := by linarith
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left h2bu hnonneg]

/-- **Symmetric `(1, 1, 2)` percolating complement-box conditional-mutual-information bound
conditioned on an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S`, then for *any* regions `A, B` and *any* satellite regions `f k`
(`k ≠ k₀`, with zero geometric hypotheses on `A`, `B`, or `f k`),
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min(|S|, |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalMutualInformation Ω A B (s.biUnion f)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  classical
  have hrow : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcol : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hS : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have hR : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun hmem => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, hmem⟩))
  have h1 := abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A B (s.biUnion f) S R hrow hcol hS hR
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have h2bu : 2 * boundary (s.biUnion f) ≤ 2 * ∑ k ∈ s, boundary (f k) := by linarith
  have hnonneg : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _)) (Real.log_natCast_nonneg q)
  linarith [mul_le_mul_of_nonneg_left h2bu hnonneg]

/-- **Symmetric `(1, 1, 2)` conditional-mutual-information bound conditioned on an indexed union
for a bounded-use edge circuit:**
For any regions `A, B` and finite family `s` of regions `f k`, any `D`-bounded-use edge circuit
state `Ω` satisfies
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (2 * D * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (2 * D * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  classical
  have h1 := abs_condMutualInfo_edge_circuit_le_boundary gs A B (s.biUnion f) c D hD
  have hbu : boundary (s.biUnion f) ≤ ∑ k ∈ s, boundary (f k) := boundary_biUnion_le s f
  have h2bu : 2 * boundary (s.biUnion f) ≤ 2 * ∑ k ∈ s, boundary (f k) := by linarith
  have hnonneg : 0 ≤ 2 * (D : ℝ) * Real.log q := by positivity
  linarith [mul_le_mul_of_nonneg_left h2bu hnonneg]

/-- **Joint dynamical-and-geometric indexed-union (`s.biUnion f`) entropy bound (`properBox`):**
When `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) is
supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
      _ hΩ s f S R hproperS hproperR hfS hfR

/-- **Joint dynamical-and-geometric indexed-union (`s.biUnion f`) entropy bound (`everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
      _ hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Joint dynamical-and-geometric union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound
(`properBox`):**
When `S, R` are proper strips and `A` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ A s f S R hproperS hproperR hSA hRA hfS hfR

/-- **Joint dynamical-and-geometric union-with-indexed-union (`A ∪ s.biUnion f`) entropy bound
(`everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `A` or `f k` for `k ≠ k₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (A ∪ s.biUnion f) ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (A ∪ s.biUnion f) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ A s f S R hproperS hproperR hSA hRA hfS hfR

/-- **Joint dynamical-and-geometric two-sided conditional-entropy bound conditioned on an indexed
union (`|S_Ω(A | s.biUnion f)|`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `A` or `f k` for `k ≠ k₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Joint dynamical-and-geometric two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ A s f S R hproperS hproperR hSA hRA hfS hfR

/-- **Joint dynamical-and-geometric two-sided mutual-information bound against an indexed union
(`|I_Ω(A : s.biUnion f)|`, `everyLine`):**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, and
at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any `D`-bounded-use
edge circuit state `Ω` satisfies
`|mutualInformation Ω A (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary gs A s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A s f S R hAS hAR hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
conditioned on an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A, B` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary gs A B s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
      _ hΩ A B s f S R hproperS hproperR hSA hRA hSB hRB hfS hfR

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric conditional-mutual-information bound
conditioned on an indexed union (`|I_Ω(A : B | s.biUnion f)|`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `A`, `B`, or `f k` for
`k ≠ k₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω A B (s.biUnion f)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k))`. -/
theorem abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + 2 * ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary gs A B s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A B s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-! ### Multi-Family Indexed-Union (`s.biUnion f`, `t.biUnion g`, `u.biUnion h`) and
Indexed-Union Tripartite-Information Linear Area-Law Hierarchy

We complete the indexed-union hierarchy by lifting:
1. **Indexed-union tripartite information** (`|I₃(A : B : s.biUnion f)|`) across `properBox`,
   `everyLine`, `D`-bounded-use edge circuits, and the joint `min(2D, min(|S|, |R|)) * log q`
   prefactor.
2. **Two-family indexed unions** (`s.biUnion f` and `t.biUnion g` over independent index types
   `ι, κ`) for union entropy `S_Ω(s.biUnion f ∪ t.biUnion g)`, conditional entropy
   `|S_Ω(s.biUnion f | t.biUnion g)|`, and mutual information
   `|I_Ω(s.biUnion f : t.biUnion g)|`, including the mixed `properBox`-left / `everyLine`-right
   regime confirming the Heartbeat #829 falsifier.
3. **Three-family indexed unions** (`s.biUnion f`, `t.biUnion g`, `u.biUnion h` over independent
   index types `ι, κ, μ`) for symmetric `(1, 1, 2)` conditional mutual information
   `|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|` and symmetric factor-of-2 tripartite
   information `|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`. -/

/-- **Proper 2D rectangular-box indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and `A, B` together with every `f k`
(`k ∈ s`) are supported in `R × S`, then
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min(|S|, |R|) * log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |tripartiteInformation Ω A B (s.biUnion f)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hCS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hCR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox
    Ω hΩ A B (s.biUnion f) S R hproperS hproperR hSA hSB hCS hRA hRB hCR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`, `everyLine`):**
If `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, `B`
meets every row and every column with `Bᶜ` supported in `R × S`, and at least one anchor index
`k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ` supported in `R × S` (with
zero geometric hypotheses on `f k` for `k ≠ k₀`), then
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min(|S|, |R|) * log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |tripartiteInformation Ω A B (s.biUnion f)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f := by
    intro i
    rcases hrow₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩
  have hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f := by
    intro j
    rcases hcol₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩
  have hSC : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S := by
    intro i j hij
    exact hS₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))
  have hRC : ∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R := by
    intro i j hij
    exact hR₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))
  have h1 := abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
    Ω hΩ A B (s.biUnion f) S R hAS hAR hrowB hcolB hSB hRB hrowC hcolC hSC hRC
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Indexed-union tripartite-information bound for a bounded-use edge circuit
(`|I₃(A : B : s.biUnion f)|`):**
For any regions `A, B`, any finite family `(f k)_{k ∈ s}`, and a `D`-bounded-use edge circuit state
`Ω`,
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  (4 * D * log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      (4 * D * Real.log q) * (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have h1 := abs_tripartiteInfo_edge_circuit_le_add_boundary gs A B (s.biUnion f) c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 4 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`, `properBox`):**
When `S, R` are proper strips and `A, B` and every `f k` (`k ∈ s`) are supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hSA : ∀ i j : Fin L, (i, j) ∈ A → j ∈ S)
    (hRA : ∀ i j : Fin L, (i, j) ∈ A → i ∈ R)
    (hSB : ∀ i j : Fin L, (i, j) ∈ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∈ B → i ∈ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
      gs A B s f c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ A B s f S R hproperS hproperR hSA hRA hSB hRB hfS hfR

/-- **Joint dynamical-and-geometric indexed-union tripartite-information bound
(`|I₃(A : B : s.biUnion f)|`, `everyLine`):**
When `A` satisfies both the column-strip dichotomy on `S` and the row-strip dichotomy on `R`, `B`
meets every row and every column with `Bᶜ` supported in `R × S`, and at least one anchor index
`k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ` supported in `R × S` (with
zero geometric hypotheses on `f k` for `k ≠ k₀`), any `D`-bounded-use edge circuit state `Ω`
satisfies
`|tripartiteInformation Ω A B (s.biUnion f)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (boundary A + boundary B + ∑ k ∈ s, boundary (f k))`. -/
theorem abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (A B : Finset (Vertex L)) (s : Finset ι) (f : ι → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → j ∈ S)))
    (hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ A) ∧ (∀ i j : Fin L, (i, j) ∈ A → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ A) ∧ (∀ i j : Fin L, (i, j) ∉ A → i ∈ R)))
    (hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ B)
    (hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ B)
    (hSB : ∀ i j : Fin L, (i, j) ∉ B → j ∈ S)
    (hRB : ∀ i j : Fin L, (i, j) ∉ B → i ∈ R)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B (s.biUnion f)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary A + boundary B + ∑ k ∈ s, boundary (f k)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
      gs A B s f c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ A B s f S R hAS hAR hrowB hcolB hSB hRB hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) and `g l`
(`l ∈ t`) are supported in `R × S`, then
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) t g S R hproperS hproperR hAS hAR hgS hgR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S`, then for *any* indexed family `s.biUnion f` and *any* satellite
regions `g l` (`l ≠ l₀`) (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-family indexed-union entropy bound for a bounded-use edge circuit
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) t g c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) and `g l`
(`l ∈ t`) are supported in `R × S`, then
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) t g S R hproperS hproperR hAS hAR hgS hgR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S`, then for *any* indexed family `s.biUnion f` and *any* satellite
regions `g l` (`l ≠ l₀`) (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-family indexed-union conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f | t.biUnion g)|`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) t g c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | t.biUnion g)|`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` or `g l` for `l ≠ l₀`),
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) and `g l`
(`l ∈ t`) are supported in `R × S`, then
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have h1 := abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) t g S R hproperS hproperR hAS hAR hgS hgR
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-anchor percolating complement-box two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`, `everyLine`):**
If `s.biUnion f` has a percolating anchor `k₀ ∈ s` (`f k₀` meets every row and column with
`(f k₀)ᶜ` supported in `R × S`) and `t.biUnion g` has a percolating anchor `l₀ ∈ t` (`g l₀`
meets every row and column with `(g l₀)ᶜ` supported in `R × S`), then with **zero** properness
hypotheses on `S, R` and **zero** geometric hypotheses on satellite members `f k` (`k ≠ k₀`) or
`g l` (`l ≠ l₀`),
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inr ⟨fun i => let ⟨j, hj⟩ := hrowf₀ i; ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩,
      fun i j hij => hSf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inr ⟨fun j => let ⟨i, hi⟩ := hcolf₀ j; ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩,
      fun i j hij => hRf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have h1 := abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hAS hAR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Mixed `properBox`-left / `everyLine`-right two-family indexed-union mutual-information bound
(confirming the Heartbeat #829 falsifier):**
When only `t.biUnion g` has a percolating anchor `l₀ ∈ t` while `s.biUnion f` is a bounded
`properBox` family (`∀ k ∈ s, f k ⊆ R × S`), `s.biUnion f` satisfies the `Or.inl` branch of the
2D dichotomy on `S` and `R` via `hproperS : ∃ j₀ ∉ S` and `hproperR : ∃ i₀ ∉ R`, yielding
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rcases hproperS with ⟨j₀, hj₀⟩
  rcases hproperR with ⟨i₀, hi₀⟩
  have hAS₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inl ⟨fun i => ⟨j₀, fun h => hj₀ (hAS₀ i j₀ h)⟩, hAS₀⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inl ⟨fun j => ⟨i₀, fun h => hi₀ (hAR₀ i₀ j h)⟩, hAR₀⟩
  have h1 := abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) t g S R hAS hAR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-family indexed-union mutual-information bound for a bounded-use edge circuit
(`|I_Ω(s.biUnion f : t.biUnion g)|`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have h1 := abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) t g c D hD
  have hbdry : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family indexed-union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g)|`, `everyLine`):**
When `k₀ ∈ s` is a percolating anchor for `s.biUnion f` and `l₀ ∈ t` is a percolating anchor for
`t.biUnion g` (with zero properness hypotheses on `S, R` and zero geometric hypotheses on
satellite regions), any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Symmetric `(1, 1, 2)` proper 2D rectangular-box three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hBS : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgS l hl i j hijl
  have hBR : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgR l hl i j hijl
  have h1 := abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hproperS hproperR hAS hAR hBS hBR hhS hhR
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric `(1, 1, 2)` percolating complement-box three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`,
`everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S`, then for *any* indexed families `s.biUnion f` and `t.biUnion g`
and *any* satellite regions `h m` (`m ≠ m₀`) (with zero geometric hypotheses on `f k`, `g l`,
or `h m` for `m ≠ m₀`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric `(1, 1, 2)` three-family indexed-union conditional-mutual-information bound for
a bounded-use edge circuit (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) (t.biUnion g) u h c D hD
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`,
`properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Symmetric `(1, 1, 2)` joint dynamical-and-geometric three-family indexed-union
conditional-mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`,
`everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k`, `g l`, or `h m` for
`m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + 2 * ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Symmetric factor-of-2 proper 2D rectangular-box three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hBS : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgS l hl i j hijl
  have hBR : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgR l hl i j hijl
  have h1 := abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hproperS hproperR hAS hAR hBS hBR hhS hhR
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric factor-of-2 three-anchor percolating complement-box three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, `everyLine`):**
If `k₀ ∈ s`, `l₀ ∈ t`, and `m₀ ∈ u` are percolating anchors for the three families (`f k₀`,
`g l₀`, `h m₀` each meet every row and every column with complements supported in `R × S`), then
with **zero** properness hypotheses on `S, R` and **zero** geometric hypotheses on satellite
regions,
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inr ⟨fun i => let ⟨j, hj⟩ := hrowf₀ i; ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩,
      fun i j hij => hSf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inr ⟨fun j => let ⟨i, hi⟩ := hcolf₀ j; ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩,
      fun i j hij => hRf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ t.biUnion g := by
    intro i
    rcases hrowg₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hj⟩⟩
  have hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ t.biUnion g := by
    intro j
    rcases hcolg₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hi⟩⟩
  have hSB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → j ∈ S := by
    intro i j hij
    exact hSg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have hRB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → i ∈ R := by
    intro i j hij
    exact hRg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have h1 := abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hAS hAR hrowB hcolB hSB hRB
    hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Three-family indexed-union tripartite-information bound for a bounded-use edge circuit
(`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (4 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (4 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f) (t.biUnion g) u h c D hD
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 4 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Symmetric factor-of-2 joint dynamical-and-geometric three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Symmetric factor-of-2 joint dynamical-and-geometric three-family indexed-union
tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, `everyLine`):**
When `k₀ ∈ s`, `l₀ ∈ t`, and `m₀ ∈ u` are percolating anchors for the three families (with zero
properness hypotheses on `S, R` and zero geometric hypotheses on satellite regions), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
      hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-! ### Three-Family Union Entropy, Union Mutual Information, Mixed-Regime Tripartite Information,
and Complementary-Cut / 4-Partition Indexed-Union Hierarchy -/

/-- **Proper 2D rectangular-box three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hABS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f ∪ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hf | hg
    · rcases Finset.mem_biUnion.mp hf with ⟨k, hk, hijk⟩
      exact hfS k hk i j hijk
    · rcases Finset.mem_biUnion.mp hg with ⟨l, hl, hijl⟩
      exact hgS l hl i j hijl
  have hABR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f ∪ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_union.mp hij with hf | hg
    · rcases Finset.mem_biUnion.mp hf with ⟨k, hk, hijk⟩
      exact hfR k hk i j hijk
    · rcases Finset.mem_biUnion.mp hg with ⟨l, hl, hijl⟩
      exact hgR l hl i j hijl
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ (s.biUnion f ∪ t.biUnion g) u h S R hproperS hproperR hABS hABR hhS hhR
  have hbu : (boundary (s.biUnion f ∪ t.biUnion g) : ℝ) ≤
      boundary (s.biUnion f) + boundary (t.biUnion g) := by
    exact_mod_cast boundary_union_le (s.biUnion f) (t.biUnion g)
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Percolating complement-box three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`, `everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S`, then for *any* indexed families `s.biUnion f` and `t.biUnion g`
and *any* satellite regions `h m` (`m ≠ m₀`) (with zero geometric hypotheses on `f k`, `g l`,
or `h m` for `m ≠ m₀`),
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f ∪ t.biUnion g) u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀
  have hbu : (boundary (s.biUnion f ∪ t.biUnion g) : ℝ) ≤
      boundary (s.biUnion f) + boundary (t.biUnion g) := by
    exact_mod_cast boundary_union_le (s.biUnion f) (t.biUnion g)
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Three-family indexed-union entropy bound for a bounded-use edge circuit
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
    gs (s.biUnion f ∪ t.biUnion g) u h c D hD
  have hbu : (boundary (s.biUnion f ∪ t.biUnion g) : ℝ) ≤
      boundary (s.biUnion f) + boundary (t.biUnion g) := by
    exact_mod_cast boundary_union_le (s.biUnion f) (t.biUnion g)
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family indexed-union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`, `everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k`, `g l`, or `h m` for
`m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`), `g l`
(`l ∈ t`), and `h m` (`m ∈ u`) are supported in `R × S`, then
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hBS : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgS l hl i j hijl
  have hBR : ∀ i j : Fin L, (i, j) ∈ t.biUnion g → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨l, hl, hijl⟩
    exact hgR l hl i j hijl
  have hCS : ∀ i j : Fin L, (i, j) ∈ u.biUnion h → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨m, hm, hijm⟩
    exact hhS m hm i j hijm
  have hCR : ∀ i j : Fin L, (i, j) ∈ u.biUnion h → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨m, hm, hijm⟩
    exact hhR m hm i j hijm
  have h1 := abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h) S R hproperS hproperR hAS hAR hBS hBR hCS hCR
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Two-anchor percolating complement-box three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`, `everyLine`, confirming Part 1 of the
Heartbeat #830 falsifier):**
If `s.biUnion f` has a percolating anchor `k₀ ∈ s` and `u.biUnion h` has a percolating anchor
`m₀ ∈ u` (`f k₀` and `h m₀` each meet every row and column with complements supported in `R × S`),
then with **zero** geometric hypotheses on the middle family `t.biUnion g` and **zero** properness
hypotheses on `S, R`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inr ⟨fun i => let ⟨j, hj⟩ := hrowf₀ i; ⟨j, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hj⟩⟩,
      fun i j hij => hSf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inr ⟨fun j => let ⟨i, hi⟩ := hcolf₀ j; ⟨i, Finset.mem_biUnion.mpr ⟨k₀, hk₀, hi⟩⟩,
      fun i j hij => hRf₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨k₀, hk₀, h0⟩))⟩
  have hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ u.biUnion h := by
    intro i
    rcases hrowh₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hj⟩⟩
  have hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ u.biUnion h := by
    intro j
    rcases hcolh₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hi⟩⟩
  have hSC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → j ∈ S := by
    intro i j hij
    exact hSh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have hRC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → i ∈ R := by
    intro i j hij
    exact hRh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have h1 := abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h) S R hAS hAR hrowC hcolC hSC hRC
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Mixed `properBox`-left / `everyLine`-right three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` is a bounded `properBox` family (`∀ k ∈ s, f k ⊆ R × S`) and `u.biUnion h` has a
percolating anchor `m₀ ∈ u`, then with **zero** geometric hypotheses on the middle family
`t.biUnion g`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rcases hproperS with ⟨j₀, hj₀⟩
  rcases hproperR with ⟨i₀, hi₀⟩
  have hAS₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inl ⟨fun i => ⟨j₀, fun h => hj₀ (hAS₀ i j₀ h)⟩, hAS₀⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inl ⟨fun j => ⟨i₀, fun h => hi₀ (hAR₀ i₀ j h)⟩, hAR₀⟩
  have hrowC : ∀ i : Fin L, ∃ j, (i, j) ∈ u.biUnion h := by
    intro i
    rcases hrowh₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hj⟩⟩
  have hcolC : ∀ j : Fin L, ∃ i, (i, j) ∈ u.biUnion h := by
    intro j
    rcases hcolh₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨m₀, hm₀, hi⟩⟩
  have hSC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → j ∈ S := by
    intro i j hij
    exact hSh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have hRC : ∀ i j : Fin L, (i, j) ∉ u.biUnion h → i ∈ R := by
    intro i j hij
    exact hRh₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨m₀, hm₀, h0⟩))
  have h1 := abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h) S R hAS hAR hrowC hcolC hSC hRC
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ min (S.card : ℝ) (R.card : ℝ) * Real.log q :=
    mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Three-family union mutual-information bound for a bounded-use edge circuit
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have h1 := abs_mutualInfo_union_right_edge_circuit_le_add_boundary
    gs (s.biUnion f) (t.biUnion g) (u.biUnion h) c D hD
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hbdryh : (boundary (u.biUnion h) : ℝ) ≤ ∑ m ∈ u, (boundary (h m) : ℝ) := by
    exact_mod_cast boundary_biUnion_le u h
  have hcoef : 0 ≤ 2 * (D : ℝ) * Real.log q :=
    mul_nonneg (mul_nonneg (by norm_num) (Nat.cast_nonneg D))
      (Real.log_natCast_nonneg q)
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`, `everyLine`):**
When `k₀ ∈ s` is a percolating anchor for `s.biUnion f` and `m₀ ∈ u` is a percolating anchor for
`u.biUnion h` (with zero geometric hypotheses on the middle family `t.biUnion g`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Mixed `properBox`-left / `everyLine`-middle-and-right three-family tripartite-information bound
(`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`, confirming Part 2 of the Heartbeat #830 falsifier):**
Unlike three-family union mutual information `|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|` where
the middle family `t.biUnion g` is unconstrained under `m₀ ∈ u`, in tripartite information
`|I₃(F : G : H)|` the middle family `G = t.biUnion g` also appears inside `S_Ω(G)` and `S_Ω(F ∪ G)`
without `H = u.biUnion h`; when `s.biUnion f` is a bounded `properBox` family (`hproperS, hproperR,
hfS, hfR`) while both `t.biUnion g` (`l₀ ∈ t`) and `u.biUnion h` (`m₀ ∈ u`) have percolating anchors,
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rcases hproperS with ⟨j₀, hj₀⟩
  rcases hproperR with ⟨i₀, hi₀⟩
  have hAS₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfS k hk i j hijk
  have hAR₀ : ∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R := by
    intro i j hij
    rcases Finset.mem_biUnion.mp hij with ⟨k, hk, hijk⟩
    exact hfR k hk i j hijk
  have hAS : ((∀ i : Fin L, ∃ j, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → j ∈ S)) ∨
      ((∀ i : Fin L, ∃ j, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → j ∈ S)) :=
    Or.inl ⟨fun i => ⟨j₀, fun h => hj₀ (hAS₀ i j₀ h)⟩, hAS₀⟩
  have hAR : ((∀ j : Fin L, ∃ i, (i, j) ∉ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∈ s.biUnion f → i ∈ R)) ∨
      ((∀ j : Fin L, ∃ i, (i, j) ∈ s.biUnion f) ∧
        (∀ i j : Fin L, (i, j) ∉ s.biUnion f → i ∈ R)) :=
    Or.inl ⟨fun j => ⟨i₀, fun h => hi₀ (hAR₀ i₀ j h)⟩, hAR₀⟩
  have hrowB : ∀ i : Fin L, ∃ j, (i, j) ∈ t.biUnion g := by
    intro i
    rcases hrowg₀ i with ⟨j, hj⟩
    exact ⟨j, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hj⟩⟩
  have hcolB : ∀ j : Fin L, ∃ i, (i, j) ∈ t.biUnion g := by
    intro j
    rcases hcolg₀ j with ⟨i, hi⟩
    exact ⟨i, Finset.mem_biUnion.mpr ⟨l₀, hl₀, hi⟩⟩
  have hSB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → j ∈ S := by
    intro i j hij
    exact hSg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have hRB : ∀ i j : Fin L, (i, j) ∉ t.biUnion g → i ∈ R := by
    intro i j hij
    exact hRg₀ i j (fun h0 => hij (Finset.mem_biUnion.mpr ⟨l₀, hl₀, h0⟩))
  have h1 := abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ (s.biUnion f) (t.biUnion g) u h S R hAS hAR hrowB hcolB hSB hRB
    hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀
  have hbdryf : (boundary (s.biUnion f) : ℝ) ≤ ∑ k ∈ s, (boundary (f k) : ℝ) := by
    exact_mod_cast boundary_biUnion_le s f
  have hbdryg : (boundary (t.biUnion g) : ℝ) ≤ ∑ l ∈ t, (boundary (g l) : ℝ) := by
    exact_mod_cast boundary_biUnion_le t g
  have hcoef : 0 ≤ 2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) :=
    mul_nonneg (by norm_num)
      (mul_nonneg (le_min (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (Real.log_natCast_nonneg q))
  exact le_trans h1 (mul_le_mul_of_nonneg_left (by linarith) hcoef)

/-- **Joint dynamical-and-geometric mixed `properBox`-left / `everyLine`-middle-and-right
three-family tripartite-information bound (`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
When `s.biUnion f` is supported in a proper box `R × S` while `t.biUnion g` (`l₀ ∈ t`) and
`u.biUnion h` (`m₀ ∈ u`) have percolating anchors, any `D`-bounded-use edge circuit state `Ω`
satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀
      hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Proper 2D rectangular-box complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) is supported
in `R × S`, then for every unit vector `Ω`,
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f)]
  linarith [vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S R hproperS hproperR hfS hfR]

/-- **Percolating complement-box complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), then
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f)]
  linarith [vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀]

/-- **Complementary-cut indexed-union mutual-information bound for a bounded-use edge circuit
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`):**
For any finite family `(f k)_{k ∈ s}` and a `D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  (4 * D * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ ≤
      (4 * D * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ (s.biUnion f)]
  linarith [vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD]

/-- **Joint dynamical-and-geometric complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) is supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
      _ hΩ s f S R hproperS hproperR hfS hfR

/-- **Joint dynamical-and-geometric complementary-cut indexed-union mutual-information bound
(`I_Ω(s.biUnion f : (s.biUnion f)ᶜ)`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (s.biUnion f)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
      _ hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`):**
If `S` is a proper column strip, `R` is a proper row strip, and every `f k` (`k ∈ s`) is supported
in `R × S`, then for every unit vector `Ω`,
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f))]
  exact vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S R hproperS hproperR hfS hfR

/-- **Percolating complement-box complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`, `everyLine`):**
If at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with `(f k₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), then
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min(|S|, |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
    {q : ℕ} {ι : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f))]
  exact vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Complementary-cut indexed-union conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`):**
For any finite family `(f k)_{k ∈ s}` and a `D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (2 * D * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (2 * D * Real.log q) * ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ (s.biUnion f), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ (s.biUnion f))]
  exact vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary gs s f c D hD

/-- **Joint dynamical-and-geometric complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) is supported in `R × S`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
      _ hΩ s f S R hproperS hproperR hfS hfR

/-- **Joint dynamical-and-geometric complementary-cut indexed-union conditional-entropy bound
(`|S_Ω(s.biUnion f | (s.biUnion f)ᶜ)|`, `everyLine`):**
When at least one anchor index `k₀ ∈ s` has `f k₀` meeting every row and every column with
`(f k₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `f k` for `k ≠ k₀`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f) (s.biUnion f)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) * ∑ k ∈ s, boundary (f k)`. -/
theorem abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (s.biUnion f)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary gs s f c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
      _ hΩ s f S R hk₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` supported in a proper box `R × S`,
pure-state 4-partition duality `I_Ω(F : G | (F ∪ G)ᶜ) = I_Ω(F : G)` eliminates the factor-of-2
conditioner penalty, yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Two-anchor percolating complement-box 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`everyLine`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` with percolating anchors
`k₀ ∈ s` and `l₀ ∈ t` (with zero properness hypotheses on `S, R` and zero geometric hypotheses on
satellite members),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **4-Partition complementary-union two-family conditional mutual-information bound for a
bounded-use edge circuit (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` and a `D`-bounded-use edge
circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD

/-- **Joint dynamical-and-geometric 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`properBox`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` supported in a proper box
`R × S` and any `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
      _ hΩ hdisj S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric 4-partition complementary-union two-family conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`everyLine`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g)` with percolating anchors
`k₀ ∈ s` and `l₀ ∈ t` and any `D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ hdisj S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-! ### Narrow-Box Mixed `properBox`-Left / `everyLine`-Right 4-Partition CMI, Multi-Family
Complementary-Cut Bounds, and Three-Family 4-Partition Complementary-Union CMI Hierarchy -/

/-- **Joint dynamical-and-geometric mixed `properBox`-left / `everyLine`-right two-family
indexed-union mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g)|`):**
When `s.biUnion f` is a bounded `properBox` family (`∀ k ∈ s, f k ⊆ R × S` with `∃ j₀ ∉ S` and
`∃ i₀ ∉ R`) and `t.biUnion g` has a percolating anchor `l₀ ∈ t` (`(g l₀)ᶜ ⊆ R × S`), any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ s f t g S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Joint dynamical-and-geometric mixed `properBox`-left / `everyLine`-right three-family union
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` is a bounded `properBox` family (`∀ k ∈ s, f k ⊆ R × S` with `∃ j₀ ∉ S` and
`∃ i₀ ∉ R`) and `u.biUnion h` has a percolating anchor `m₀ ∈ u` (`(h m₀)ᶜ ⊆ R × S`, with zero
geometric hypotheses on the middle family `t.biUnion g`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Narrow-box mixed `properBox`-left / `everyLine`-right 4-partition complementary-union
two-family conditional mutual-information bound (resolving the Heartbeat #831 falsifier):**
Whereas two disjoint `everyLine` anchors `f k₀` and `g l₀` sharing a single complement box `R × S`
force `(f k₀)ᶜ ∪ (g l₀)ᶜ = univ ⊆ R × S` (`R = S = univ`), a bounded `properBox` family
`s.biUnion f ⊆ R × S` and a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R × S` (equivalently
`(R × S)ᶜ = (Rᶜ × univ) ∪ (univ × Sᶜ) ⊆ g l₀`) are completely compatible with
`Disjoint (s.biUnion f) (t.biUnion g)` for strictly narrow boxes `R × S ⊂neq univ`
(`min(|S|, |R|) < L`), yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Joint dynamical-and-geometric narrow-box mixed `properBox`-left / `everyLine`-right
4-partition complementary-union two-family conditional mutual-information bound:**
When `Disjoint (s.biUnion f) (t.biUnion g)`, `s.biUnion f` is a bounded `properBox` family in
`R × S`, and `l₀ ∈ t` is a percolating anchor with `(g l₀)ᶜ ⊆ R × S`, any `D`-bounded-use edge
circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ hdisj S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Proper 2D rectangular-box two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in `R × S`,
then for every unit vector `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g)]
  linarith [vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR]

/-- **Percolating complement-box two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with `(g l₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for `l ≠ l₀`),
then
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g)]
  linarith [vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀]

/-- **Two-family union complementary-cut mutual-information bound for a bounded-use edge circuit
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (4 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (4 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g)]
  linarith [vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
    gs s f t g c D hD]

/-- **Joint dynamical-and-geometric two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g : (s.biUnion f ∪ t.biUnion g)ᶜ)`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for
`l ≠ l₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in `R × S`,
then for every unit vector `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g))]
  exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Percolating complement-box two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `everyLine`):**
If at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with `(g l₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for `l ≠ l₀`),
then
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g))]
  exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Two-family union complementary-cut conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
For any finite families `(f k)_{k ∈ s}` and `(g l)_{l ∈ t}` and a `D`-bounded-use edge circuit
state `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (2 * D * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (2 * D * Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ (s.biUnion f ∪ t.biUnion g))]
  exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
    gs s f t g c D hD

/-- **Joint dynamical-and-geometric two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`) and `g l` (`l ∈ t`) are supported in
`R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g S R hproperS hproperR hfS hfR hgS hgR

/-- **Joint dynamical-and-geometric two-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `everyLine`):**
When at least one anchor index `l₀ ∈ t` has `g l₀` meeting every row and every column with
`(g l₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f` or on `g l` for
`l ≠ l₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g S R hl₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`) are
supported in `R × S`, then for every unit vector `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)]
  linarith [vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR]

/-- **Percolating complement-box three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`,
`everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or `h m` for
`m ≠ m₀`), then
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [mutualInformation_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)]
  linarith [vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀]

/-- **Three-family union complementary-cut mutual-information bound for a bounded-use edge circuit
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  (4 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      (4 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [mutualInformation_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)]
  linarith [vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
    gs s f t g u h c D hD]

/-- **Joint dynamical-and-geometric three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`,
`properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family union complementary-cut mutual-information bound
(`I_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h : (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)`,
`everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or
`h m` for `m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
  2 * (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ≤
      2 * (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    linarith [mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD]
  · rw [min_eq_right hSR_le]
    exact mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`):**
If `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`) are
supported in `R × S`, then for every unit vector `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h))]
  exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Percolating complement-box three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`,
`everyLine`):**
If at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ`
supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or `h m` for
`m ≠ m₀`), then
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L))
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalEntropy_compl_right Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg Ω hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h))]
  exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Three-family union complementary-cut conditional-entropy bound for a bounded-use edge circuit
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`):**
For any finite families `(f k)_{k ∈ s}`, `(g l)_{l ∈ t}`, and `(h m)_{m ∈ u}` and a
`D`-bounded-use edge circuit state `Ω`,
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalEntropy_compl_right _ hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h), abs_neg,
    abs_of_nonneg (vonNeumannEntropy_nonneg _ hΩ (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h))]
  exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
    gs s f t g u h c D hD

/-- **Joint dynamical-and-geometric three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`,
`properBox`):**
When `S, R` are proper strips and every `f k` (`k ∈ s`), `g l` (`l ∈ t`), and `h m` (`m ∈ u`)
are supported in `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
      _ hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family union complementary-cut conditional-entropy bound
(`|S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ)|`,
`everyLine`):**
When at least one anchor index `m₀ ∈ u` has `h m₀` meeting every row and every column with
`(h m₀)ᶜ` supported in `R × S` (with zero geometric hypotheses on `s.biUnion f`, `t.biUnion g`, or
`h m` for `m ≠ m₀`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrow₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcol₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hR₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
      gs s f t g u h c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ s f t g u h S R hm₀ hrow₀ hcol₀ hS₀ hR₀

/-- **Proper 2D rectangular-box three-family 4-partition complementary-union conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h |
(s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` supported in a
proper box `R × S`, pure-state 4-partition duality eliminates the factor-of-2 conditioner penalty,
yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Two-anchor percolating complement-box three-family 4-partition complementary-union
conditional mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h |
(s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`, `everyLine`):**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` with percolating
anchors `k₀ ∈ s` and `m₀ ∈ u` (and zero geometric hypotheses on the middle family `t.biUnion g`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Narrow-box mixed `properBox`-left / `everyLine`-right three-family 4-partition
complementary-union conditional mutual-information bound:**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`, `s.biUnion f` is a bounded `properBox`
family in `R × S`, and `m₀ ∈ u` is a percolating anchor with `(h m₀)ᶜ ⊆ R × S` (with zero
geometric hypotheses on the middle family `t.biUnion g`, compatible with strictly narrow boxes
`R × S ⊂neq univ`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Three-family 4-partition complementary-union conditional mutual-information bound for a
bounded-use edge circuit:**
For disjoint indexed unions `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and a
`D`-bounded-use edge circuit state `Ω`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (2 * D * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (2 * D * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD

/-- **Joint dynamical-and-geometric three-family 4-partition complementary-union conditional
mutual-information bound (`properBox`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and all three families are supported in
a proper box `R × S`, any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    (hgS : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S)
    (hgR : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R)
    (hhS : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S)
    (hhR : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
      _ hΩ hdisj S R hproperS hproperR hfS hfR hgS hgR hhS hhR

/-- **Joint dynamical-and-geometric three-family 4-partition complementary-union conditional
mutual-information bound (`everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` with percolating anchors `k₀ ∈ s` and
`m₀ ∈ u` (and zero geometric hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state
`Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hSf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S)
    (hRf₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
      _ hΩ hdisj S R hk₀ hrowf₀ hcolf₀ hSf₀ hRf₀ hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Joint dynamical-and-geometric narrow-box mixed `properBox`-left / `everyLine`-right
three-family 4-partition complementary-union conditional mutual-information bound:**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`, `s.biUnion f` is a bounded `properBox`
family in `R × S`, and `m₀ ∈ u` is a percolating anchor with `(h m₀)ᶜ ⊆ R × S` (and zero geometric
hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S)
    (hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
      _ hΩ hdisj S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-! ### Hypothesis-Free Left-Family Narrow-Box 4-Partition CMI and Separate-Box (`R₁ × S₁`, `R₂ × S₂`)
Multi-Family Mutual-Information & 4-Partition CMI Hierarchy (Session 1046)

We establish three structural sharpenings of the multi-family geometric area-law hierarchy:
1. **Automatic `properBox` transfer across disjoint 4-partition complementary-union CMI (4 theorems):**
   When `Disjoint (s.biUnion f) (t.biUnion g)` (or `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`)
   holds and `l₀ ∈ t` (or `m₀ ∈ u`) has `(g l₀)ᶜ ⊆ R × S` with proper strips `S, R`, every site of
   `s.biUnion f` is automatically outside `g l₀` and therefore inside `R × S`. Thus the explicit
   left-family coordinate-support hypotheses `hfS` and `hfR` are eliminated completely (`s.biUnion f`
   requires **zero** geometric or support hypotheses).
2. **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` mutual information and 4-partition CMI
   (8 theorems):**
   When `s.biUnion f` is supported in a proper box `R₁ × S₁` and `t.biUnion g` (or
   `t.biUnion g ∪ u.biUnion h`) is supported in an independent proper box `R₂ × S₂`, the one-sided
   mutual information `I_Ω(F : G) ≤ S_Ω(F) + S_Ω(G)` and 4-partition CMI `I_Ω(F : G | (F ∪ G)ᶜ)`
   satisfy the weighted per-family perimeter bound
   `((min |S₁| |R₁| * log q) * ∑ bdry f) + ((min |S₂| |R₂| * log q) * ∑ bdry g)`
   (and its joint `min (2 * D) (min |Sᵢ| |Rᵢ|)` circuit refinements) even when
   `R₁ ∪ R₂ = S₁ ∪ S₂ = univ` (e.g., opposite-corner singletons `{(0, 0)}` and `{(1, 1)}` at `L = 2`).
3. **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right mutual
   information and 4-partition CMI (12 theorems):**
   When `s.biUnion f` is in proper box `R₁ × S₁` and `t.biUnion g` (or `u.biUnion h`) has an
   `everyLine` anchor whose complement lies in `R₂ × S₂`, the positive pan pays `min |S₁| |R₁|`
   on `f` and `min |S₂| |R₂|` on `g`, while the negative pan `-I_Ω(F : G) ≤ S_Ω(F ∪ G)` uses
   `(F ∪ G)ᶜ ⊆ Gᶜ ⊆ (g l₀)ᶜ ⊆ R₂ × S₂` together with complementary entropy and boundary-union
   subadditivity to bound `S_Ω(F ∪ G)` with slope `min |S₂| |R₂| * log q`, yielding the two-sided
   bound with `max (min |S₁| |R₁|) (min |S₂| |R₂|)` on `f` and purely `min |S₂| |R₂|` on `g`. -/

/-- **Hypothesis-free left-family narrow-box 4-partition complementary-union conditional
mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`,
`properStrip` + `everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g)` holds, `S` and `R` are proper strips, and at least one
anchor `l₀ ∈ t` has `g l₀` meeting every row and every column with `(g l₀)ᶜ ⊆ R × S`, disjointness
automatically forces `s.biUnion f ⊆ (t.biUnion g)ᶜ ⊆ (g l₀)ᶜ ⊆ R × S` (so **zero** geometric or
support hypotheses are needed on `s.biUnion f` or `g l` for `l ≠ l₀`), yielding
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min(|S|, |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S := by
    intro k hk i j hij
    apply hSg₀ i j
    intro hgl₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_biUnion.mpr ⟨l₀, hl₀, hgl₀⟩)
  have hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R := by
    intro k hk i j hij
    apply hRg₀ i j
    intro hgl₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_biUnion.mpr ⟨l₀, hl₀, hgl₀⟩)
  exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ hdisj S R hproperS hproperR hfS hfR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Joint dynamical-and-geometric hypothesis-free left-family narrow-box 4-partition CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`, `properStrip` + `everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g)` holds, `S` and `R` are proper strips, and `l₀ ∈ t` has
`g l₀` meeting every row and every column with `(g l₀)ᶜ ⊆ R × S` (with zero geometric hypotheses on
`s.biUnion f`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_strip_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hSg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S)
    (hRg₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
      _ hΩ hdisj S R hproperS hproperR hl₀ hrowg₀ hcolg₀ hSg₀ hRg₀

/-- **Hypothesis-free left- and middle-family narrow-box three-family 4-partition CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`,
`properStrip` + `everyLine`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` holds, `S` and `R` are proper strips, and
`m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ ⊆ R × S`, **neither**
`s.biUnion f` **nor** `t.biUnion g` requires any geometric or coordinate-support hypothesis, and
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min(|S|, |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hfS : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S := by
    intro k hk i j hij
    apply hSh₀ i j
    intro hhm₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_union_right _ (Finset.mem_biUnion.mpr ⟨m₀, hm₀, hhm₀⟩))
  have hfR : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R := by
    intro k hk i j hij
    apply hRh₀ i j
    intro hhm₀
    exact Finset.disjoint_left.mp hdisj
      (Finset.mem_biUnion.mpr ⟨k, hk, hij⟩)
      (Finset.mem_union_right _ (Finset.mem_biUnion.mpr ⟨m₀, hm₀, hhm₀⟩))
  exact abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ hdisj S R hproperS hproperR hfS hfR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Joint dynamical-and-geometric hypothesis-free left- and middle-family narrow-box three-family
4-partition CMI bound:**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` holds, `S` and `R` are proper strips, and
`m₀ ∈ u` has `h m₀` meeting every row and every column with `(h m₀)ᶜ ⊆ R × S` (with zero geometric
hypotheses on `s.biUnion f` or `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_min_depth_strip_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S R : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hSh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S)
    (hRh₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
      gs hdisj c D hD
  · rw [min_eq_right hSR_le]
    exact abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
      _ hΩ hdisj S R hproperS hproperR hm₀ hrowh₀ hcolh₀ hSh₀ hRh₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g)`):**
When `S₁, R₁` are proper strips supporting `s.biUnion f` and `S₂, R₂` are independent proper strips
supporting `t.biUnion g` (without requiring `S₁ ∪ S₂` or `R₁ ∪ R₂` to be proper), every unit vector
`Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ t g S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family
mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g)`):**
Under the hypotheses of `mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs t g S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family 4-partition complementary-union
conditional mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)`):**
When `Disjoint (s.biUnion f) (t.biUnion g)` holds, `S₁, R₁` are proper strips supporting `s.biUnion f`,
and `S₂, R₂` are independent proper strips supporting `t.biUnion g`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` two-family
4-partition CMI bound:**
Under the hypotheses of `condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_union_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` three-family union mutual-information
bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and both `t.biUnion g` and `u.biUnion h` are
supported in an independent proper box `R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ t g u h S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox`
three-family union mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
Under the hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
    gs t g u h S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox` three-family 4-partition
complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` holds, `s.biUnion f` is in proper box
`R₁ × S₁`, and `t.biUnion g, u.biUnion h` are in proper box `R₂ × S₂`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`properBox`
three-family 4-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
two-family mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `t.biUnion g` has a percolating anchor
`l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided two-family mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ (s.biUnion f) (t.biUnion g)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
two-family mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g)|`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `t.biUnion g` has a percolating anchor
`l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`, the negative pan `-I_Ω(F : G) ≤ S_Ω(F ∪ G)` uses
`(F ∪ G)ᶜ ⊆ Gᶜ ⊆ (g l₀)ᶜ ⊆ R₂ × S₂` together with complementary entropy and boundary-union
subadditivity to bound `S_Ω(F ∪ G)` with slope `min(|S₂|, |R₂|) * log q`, so `t.biUnion g` pays
purely `min(|S₂|, |R₂|) * log q` on both pans while `s.biUnion f` pays
`max (min(|S₁|, |R₁|)) (min(|S₂|, |R₂|)) * log q`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hpos := mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := (neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g)).trans
    (vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀)
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ : (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ : (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided two-family mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := (neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g)).trans
    (vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
      gs s f t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀)
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbf
  have hle₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
two-family 4-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided two-family 4-partition CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
two-family 4-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided two-family 4-partition CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_properBox_everyLine
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
    gs s f t g S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
three-family union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `u.biUnion h` has a percolating anchor
`m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on the middle family
`t.biUnion g`),
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ t g u h S₂ R₂ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided three-family union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine` (with zero
geometric hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs t g u h S₂ R₂ c D hD hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `u.biUnion h` has a percolating anchor
`m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on `t.biUnion g`),
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g u h S₂ R₂ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ : (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ : (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided three-family union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine` (with zero
geometric hypotheses on `t.biUnion g`), any `D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    gs s f t g u h S₂ R₂ c D hD hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbf
  have hle₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right one-sided
three-family complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (forming the 3-partition
`{s.biUnion f, t.biUnion g ∪ u.biUnion h, (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ}`, where
`t.biUnion g` and `u.biUnion h` may overlap unless `Disjoint (t.biUnion g) (u.biUnion h)` is also
assumed) and the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine` (with **zero**
geometric hypotheses on the middle family `t.biUnion g`),
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right one-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left / `everyLine`-right two-sided
three-family complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine` (with **zero**
geometric hypotheses on `t.biUnion g`),
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) mixed `properBox`-left /
`everyLine`-right two-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right one-sided
two-family mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g` is
supported in proper box `R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ t g s f S₂ R₂ S₁ R₁ hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right one-sided two-family mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
    gs t g s f S₂ R₂ S₁ R₁ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right two-sided
two-family mutual-information bound (`|I_Ω(s.biUnion f : t.biUnion g)|`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g` is
supported in proper box `R₂ × S₂`, the `everyLine` left family `s.biUnion f` controls the union
complement `(F ∪ G)ᶜ ⊆ (f k₀)ᶜ ⊆ R₁ × S₁` on the negative pan, so `s.biUnion f` pays purely
`min(|S₁|, |R₁|) * log q` on both pans while `t.biUnion g` pays
`max (min(|S₁|, |R₁|)) (min(|S₂|, |R₂|)) * log q`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm, max_comm]
  exact abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    Ω hΩ t g s f S₂ R₂ S₁ R₁ hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right two-sided two-family mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [mutualInformation_comm, add_comm, max_comm]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
    gs t g s f S₂ R₂ S₁ R₁ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right one-sided
two-family 3-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` (forming the 3-partition
`{s.biUnion f, t.biUnion g, (s.biUnion f ∪ t.biUnion g)ᶜ}`) and the hypotheses of
`mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right one-sided two-family 3-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
    gs s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left / `properBox`-right two-sided
two-family 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g | (s.biUnion f ∪ t.biUnion g)ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g)
        (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) symmetric `everyLine`-left /
`properBox`-right two-sided two-family 3-partition complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g)` and the hypotheses of
`abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_everyLine_properBox
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (s.biUnion f ∪ t.biUnion g)ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
    gs s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀ hproperS₂ hproperR₂ hgS₂ hgR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right one-sided
three-family union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and both
`t.biUnion g` and `u.biUnion h` are supported in proper box `R₂ × S₂`,
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
    Ω hΩ t g u h S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right one-sided three-family union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
    gs t g u h S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right two-sided
three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and both
`t.biUnion g` and `u.biUnion h` are supported in proper box `R₂ × S₂`, the negative pan uses
`(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ⊆ (f k₀)ᶜ ⊆ R₁ × S₁` so `s.biUnion f` pays purely
`min(|S₁|, |R₁|) * log q` on both pans while `t.biUnion g ∪ u.biUnion h` pays
`max (min(|S₁|, |R₁|)) (min(|S₂|, |R₂|)) * log q`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ t g u h s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbgh
  have hle₂ :
      (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right two-sided three-family union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    gs t g u h s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbgh
  have hle₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right one-sided
three-family complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (forming the 3-partition
`{s.biUnion f, t.biUnion g ∪ u.biUnion h, (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ}`) and the
hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min(|S₁|, |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min(|S₂|, |R₂|) * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right one-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left / `properBox`-right two-sided
three-family complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) `everyLine`-left /
`properBox`-right two-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_everyLine_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hhS₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₂)
    (hhR₂ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₂) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hhS₂ hhR₂

/-! ### Dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`) union entropy and
three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) union MI, 3-partition CMI, general CMI, and
tripartite-information hierarchy -/

/-- **Dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`) two-family indexed-union
entropy bound (`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g`
has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (with zero geometric hypotheses on
satellite sets `f k` for `k ≠ k₀` or `g l` for `l ≠ l₀`), the union complement satisfies
`(s.biUnion f ∪ t.biUnion g)ᶜ ⊆ (f k₀)ᶜ ∩ (g l₀)ᶜ`, sharpening the entropy slope to the minimum
of the two box widths:
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  rcases le_total (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) with
    h12 | h21
  · rw [min_eq_left h12, Finset.union_comm (s.biUnion f) (t.biUnion g)]
    have h1 := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ t g s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    linarith
  · rw [min_eq_right h21]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Joint dynamical-and-geometric dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`)
two-family indexed-union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l))`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ))
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) with
    hD_le | hbox_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
      gs s f t g c D hD
  · rw [min_eq_right hbox_le]
    exact vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
      _ hΩ s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
      hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀

/-- **Dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`) three-family indexed-union
entropy bound (`S_Ω(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)`):**
When `t.biUnion g` has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₁ × S₁` and `u.biUnion h`
has a percolating anchor `m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on
`s.biUnion f` or satellite sets `g l` for `l ≠ l₀` and `h m` for `m ≠ m₀`),
`(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ⊆ (g l₀)ᶜ ∩ (h m₀)ᶜ`, so
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₁)
    (hR₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rcases le_total (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) with
    h12 | h21
  · rw [min_eq_left h12]
    have hcomm : s.biUnion f ∪ t.biUnion g ∪ u.biUnion h =
        s.biUnion f ∪ u.biUnion h ∪ t.biUnion g := by
      rw [Finset.union_assoc, Finset.union_comm (t.biUnion g) (u.biUnion h), ← Finset.union_assoc]
    rw [hcomm]
    have h1 := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f u h t g S₁ R₁ hl₀ hrowg₀ hcolg₀ hS₁g₀ hR₁g₀
    linarith
  · rw [min_eq_right h21]
    exact vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
      Ω hΩ s f t g u h S₂ R₂ hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Joint dynamical-and-geometric dual-`everyLine` complement-intersection (`R₁ × S₁`, `R₂ × S₂`)
three-family indexed-union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂` (with zero geometric
hypotheses on `s.biUnion f`), any `D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
    (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₁)
    (hR₁g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₁)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₂)
    (hR₂h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₂) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) *
        (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ))
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) with
    hD_le | hbox_le
  · rw [min_eq_left hD_le]
    exact vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary gs s f t g u h c D hD
  · rw [min_eq_right hbox_le]
    exact vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
      _ hΩ s f t g u h S₁ R₁ S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₁g₀ hR₁g₀
      hm₀ hrowh₀ hcolh₀ hS₂h₀ hR₂h₀

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
one-sided three-family union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁`, `t.biUnion g` has a percolating anchor
`l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`, and `u.biUnion h` has a percolating anchor `m₀ ∈ u` with
`(h m₀)ᶜ ⊆ R₃ × S₃`, the right-hand union `t.biUnion g ∪ u.biUnion h` pays the sharpened slope
`min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q`:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hI := mutualInformation_le_add_vonNeumannEntropy Ω hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right one-sided three-family union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI := mutualInformation_le_add_vonNeumannEntropy _ hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
two-sided three-family union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, the negative
pan uses `(s.biUnion f ∪ t.biUnion g ∪ u.biUnion h)ᶜ ⊆ (g l₀)ᶜ ∩ (h m₀)ᶜ`, so
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ))
          (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ :
      (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided three-family union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [← Finset.union_assoc] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs s f t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbf
  have hle₂ :
      (min (2 * (D : ℝ))
          (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
one-sided three-family complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (forming the 3-partition
`{s.biUnion f, t.biUnion g ∪ u.biUnion h, (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ}`) and the
hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`,
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right one-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-right
two-sided three-family complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂`,
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (max (min (S₁.card : ℝ) (R₁.card : ℝ))
          (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided three-family complementary-union CMI bound:**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))) * log q) *
      ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ))
          (max (min (S₁.card : ℝ) (R₁.card : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine` positive-pan three-family conditional
mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g`
has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on
the conditioning family `u.biUnion h`), `I_Ω(F : G | H) ≤ S_Ω(F ∪ H) + S_Ω(G ∪ H)` gives
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    ((min |S₁| |R₁| + min |S₂| |R₂|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := conditionalMutualInformation_le_add_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (u.biUnion h),
    Finset.union_comm (t.biUnion g) (u.biUnion h)] at hpos
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ u h s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ u h t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine`
positive-pan three-family conditional mutual-information bound:**
Under the hypotheses of `condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂`
(with zero geometric hypotheses on `u.biUnion h`), any `D`-bounded-use edge circuit state `Ω`
satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) (min |S₁| |R₁|) + min (2 * D) (min |S₂| |R₂|)) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
            min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := conditionalMutualInformation_le_add_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (u.biUnion h),
    Finset.union_comm (t.biUnion g) (u.biUnion h)] at hpos
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` / `properBox`-conditioner
negative-pan three-family conditional mutual-information bound
(`-I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁`, `t.biUnion g` has a
percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂`, and the conditioning family `u.biUnion h` is
supported in proper box `R₃ × S₃`, `-I_Ω(F : G | H) ≤ S_Ω(F ∪ G ∪ H) + S_Ω(H)` gives
`-conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) *
      (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
    ((min (min |S₁| |R₁|) (min |S₂| |R₂|) + min |S₃| |R₃|) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    -conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
        ((min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hneg := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hcomm : s.biUnion f ∪ t.biUnion g ∪ u.biUnion h =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h), Finset.union_assoc]
  rw [hcomm] at hneg
  have hFGH := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ u h s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ u h S₃ R₃ hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` /
`properBox`-conditioner negative-pan three-family conditional mutual-information bound:**
Under the hypotheses of
`neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`-conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) *
      (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
    ((min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) + min (2 * D) (min |S₃| |R₃|)) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    -conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * (∑ k ∈ s, boundary (f k) + ∑ l ∈ t, boundary (g l)) +
        ((min (2 * (D : ℝ))
              (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
            min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hneg := neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hcomm : s.biUnion f ∪ t.biUnion g ∪ u.biUnion h =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h), Finset.union_assoc]
  rw [hcomm] at hneg
  have hFGH := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs u h s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs u h S₃ R₃ c D hD hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` / `properBox`-conditioner
two-sided three-family conditional mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g | u.biUnion h)|`):**
Under the hypotheses of
`neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox`, since
`min w₁ w₂ ≤ w₁` and `min w₁ w₂ ≤ w₂`, `s.biUnion f` pays purely `w₁ * log q` and `t.biUnion g`
pays purely `w₂ * log q`, while `u.biUnion h` pays `max (w₁ + w₂) (min w₁ w₂ + w₃) * log q`:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (max (min |S₁| |R₁| + min |S₂| |R₂|)
      (min (min |S₁| |R₁|) (min |S₂| |R₂|) + min |S₃| |R₃|) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_left _ _) hlog) hbf
  have hle_g :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) ≤
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_right _ _) hlog) hbg
  have hle_h₁ :
      ((min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbh
  have hle_h₂ :
      ((min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
          min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ) + min (S₂.card : ℝ) (R₂.card : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) dual-`everyLine` /
`properBox`-conditioner two-sided three-family conditional mutual-information bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (max (min (2 * D) (min |S₁| |R₁|) + min (2 * D) (min |S₂| |R₂|))
      (min (2 * D) (min (min |S₁| |R₁|) (min |S₂| |R₂|)) + min (2 * D) (min |S₃| |R₃|)) * log q) *
      ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion₃_edge_circuit_le_max_min_depth_everyLine₂_properBox
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (max (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)))
            (min (2 * (D : ℝ))
                (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg := neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_left _ _)) hlog) hbf
  have hle_g :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ l ∈ t, boundary (g l) ≤
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_right _ _)) hlog) hbg
  have hle_h₁ :
      ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
          min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)))
            (min (2 * (D : ℝ))
                (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbh
  have hle_h₂ :
      ((min (2 * (D : ℝ))
            (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
          min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (max (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)))
            (min (2 * (D : ℝ))
                (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-middle-and-right
one-sided tripartite-information bound
(`I₃(s.biUnion f : t.biUnion g : u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` (`w₁ = min |S₁| |R₁|`), `t.biUnion g` has
a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (`w₂ = min |S₂| |R₂|`), and `u.biUnion h`
has a percolating anchor `m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₃ × S₃` (`w₃ = min |S₃| |R₃|`,
`w₂₃ = min w₂ w₃`), `I₃(F : G : H) ≤ S_Ω(F) + S_Ω(G) + S_Ω(H) + S_Ω(F ∪ G ∪ H)` gives
`tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((w₁ + w₂₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((w₂ + w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((w₃ + w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (S₁.card : ℝ) (R₁.card : ℝ) +
          min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (S₂.card : ℝ) (R₂.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₃.card : ℝ) (R₃.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hI3 := tripartiteInformation_le_add_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ u h S₃ R₃ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hFGH := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-middle-and-right one-sided tripartite-information bound:**
Under the hypotheses of
`tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((min (2 * D) w₁ + min (2 * D) w₂₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((min (2 * D) w₂ + min (2 * D) w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) w₃ + min (2 * D) w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
          min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hI3 := tripartiteInformation_le_add_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hF := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hG := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hH := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h S₃ R₃ c D hD hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hFGH := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs s f t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Non-negativity of mutual information for disjoint grid regions (`0 ≤ I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and disjoint regions `A, B : Finset (Vertex L)`
(`Disjoint A B`), `vonNeumannEntropy_union_le_add` (`S_Ω(A ∪ B) ≤ S_Ω(A) + S_Ω(B)`) implies
`0 ≤ mutualInformation Ω A B`. -/
theorem mutualInformation_nonneg_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (hAB : Disjoint A B) :
    0 ≤ mutualInformation Ω A B := by
  have hsub := vonNeumannEntropy_union_le_add Ω hΩ A B hAB
  linarith [show mutualInformation Ω A B =
    vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B) from rfl]

/-- **Exact absolute-value identity for mutual information of disjoint grid regions
(`|I_Ω(A : B)| = I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and disjoint regions `A, B : Finset (Vertex L)`
(`Disjoint A B`), `|mutualInformation Ω A B| = mutualInformation Ω A B`. -/
theorem abs_mutualInformation_eq_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (hAB : Disjoint A B) :
    |mutualInformation Ω A B| = mutualInformation Ω A B :=
  abs_of_nonneg (mutualInformation_nonneg_of_disjoint Ω hΩ A B hAB)

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) disjoint `properBox`-left /
dual-`everyLine`-right two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
When `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`, `abs_mutualInformation_eq_of_disjoint`
eliminates the `max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))` negative-pan surcharge on
`s.biUnion f`:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [abs_mutualInformation_eq_of_disjoint Ω hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
disjoint `properBox`-left / dual-`everyLine`-right two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq_of_disjoint _ hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under the exact same hypotheses as
`abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂` (where
`Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` is already required for the 3-partition),
disjoint-region subadditivity drops the `max w₁ (min w₂ w₃)` surcharge on `s.biUnion f` to `w₁`:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
    Ω hΩ s f t g u h hdisj S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`properBox`-left / dual-`everyLine`-right two-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
    gs s f t g u h hdisj S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) disjoint dual-`properBox` union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
When `Disjoint (s.biUnion f) (t.biUnion g)`, `s.biUnion f` is supported in proper box `R₁ × S₁`,
and `t.biUnion g` is supported in proper box `R₂ × S₂` (including cases where the union of the two
families spans every row or every column, so no box proper in both coordinate supports contains that
union), `vonNeumannEntropy_union_le_add` gives
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hsub := vonNeumannEntropy_union_le_add Ω hΩ (s.biUnion f) (t.biUnion g) hdisj
  have hf := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ t g S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) disjoint dual-`properBox`
union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hsub := vonNeumannEntropy_union_le_add _ hΩ (s.biUnion f) (t.biUnion g) hdisj
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs t g S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint dual-`properBox`-right
one-sided union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁`, `t.biUnion g` is
supported in proper box `R₂ × S₂`, `u.biUnion h` is supported in proper box `R₃ × S₃`, and
`Disjoint (t.biUnion g) (u.biUnion h)` (including cases where the union of the two families spans
every row or every column, so no box proper in both coordinate supports contains that union), each
family pays solely its own box width:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
    Ω hΩ t g u h hdisj_gh S₂ R₂ S₃ R₃ hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
disjoint dual-`properBox`-right one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
    gs t g u h hdisj_gh S₂ R₂ S₃ R₃ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint dual-`properBox`-right
two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`
(where `s.biUnion f` and `t.biUnion g ∪ u.biUnion h` may overlap), combining the positive pan with
`-I_Ω(F : G ∪ H) ≤ S_Ω(F ∪ G ∪ H)` gives
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (max (min |S₁| |R₁|) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (max (min |S₁| |R₁|) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    Ω hΩ s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ t g u h s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_g₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbg
  have hle_g₂ :
      (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbg
  have hle_h₁ :
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbh
  have hle_h₂ :
      (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) ≤
        (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

set_option linter.style.longLine false in
/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
disjoint dual-`properBox`-right two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₂| |R₂|)) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (max (min |S₁| |R₁|) (min |S₃| |R₃|)) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    gs s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  rw [Finset.union_comm (s.biUnion f) (t.biUnion g ∪ u.biUnion h)] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
    gs t g u h s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hbg : 0 ≤ ∑ l ∈ t, boundary (g l) :=
    Finset.sum_nonneg (fun l _ => boundary_nonneg (g l))
  have hbh : 0 ≤ ∑ m ∈ u, boundary (h m) :=
    Finset.sum_nonneg (fun m _ => boundary_nonneg (h m))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_g₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbg
  have hle_g₂ :
      (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbg
  have hle_h₁ :
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_left _ _)) hlog) hbh
  have hle_h₂ :
      (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) ≤
        (min (2 * (D : ℝ))
            (max (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (le_max_right _ _)) hlog) hbh
  rw [abs_le]
  constructor <;> linarith

set_option linter.style.longLine false in
/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint dual-`properBox`-right
one-sided 3-partition complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and
`Disjoint (t.biUnion g) (u.biUnion h)`, each family pays solely its own box width:
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    Ω hΩ s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

set_option linter.style.longLine false in
/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
disjoint dual-`properBox`-right one-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    gs s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

set_option linter.style.longLine false in
/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / disjoint
dual-`properBox`-right two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` and
`Disjoint (t.biUnion g) (u.biUnion h)`, `abs_mutualInformation_eq_of_disjoint` eliminates the
`max w₁ w₂` and `max w₁ w₃` negative-pan surcharges completely, so the two-sided bound pays
purely `w₁, w₂, w₃`:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj,
    abs_mutualInformation_eq_of_disjoint Ω hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    Ω hΩ s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

set_option linter.style.longLine false in
/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`everyLine`-left / disjoint dual-`properBox`-right two-sided 3-partition complementary-union CMI
bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂`,
any `D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (hdisj_gh : Disjoint (t.biUnion g) (u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj,
    abs_mutualInformation_eq_of_disjoint _ hΩ _ _ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
    gs s f t g u h hdisj_gh S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine` (left-and-middle, unrestricted right)
one-sided union mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁` and `t.biUnion g`
has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (with **zero** geometric hypotheses on
`u.biUnion h`),
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ u h t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  rw [Finset.union_comm (u.biUnion h) (t.biUnion g)] at hgh
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine`
(left-and-middle, unrestricted right) one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs u h t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  rw [Finset.union_comm (u.biUnion h) (t.biUnion g)] at hgh
  linarith

/-- **Surcharge-free separate-box (`R₁ × S₁`, `R₂ × S₂`) dual-`everyLine` (left-and-middle,
unrestricted right) two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂`
(even for overlapping families `s.biUnion f, t.biUnion g, u.biUnion h` and with **zero** geometric
hypotheses on `u.biUnion h`), because the negative pan `-I_Ω(F : G ∪ H) ≤ S_Ω(F ∪ G ∪ H)` is bounded
by `min w₁ w₂ ≤ w₁, w₂` via `vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂`,
the two-sided bound carries **zero** `max` surcharge:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hpos := mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hcomm : s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h) =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [← Finset.union_assoc, Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h),
      Finset.union_assoc]
  rw [hcomm] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ u h s f t g S₁ R₁ S₂ R₂ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_left _ _) hlog) hbf
  have hle_gh :
      (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_right _ _) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric surcharge-free separate-box (`R₁ × S₁`, `R₂ × S₂`)
dual-`everyLine` (left-and-middle, unrestricted right) two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hneg₁ := neg_mutualInformation_le_vonNeumannEntropy_union
    _ hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hcomm : s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h) =
      u.biUnion h ∪ s.biUnion f ∪ t.biUnion g := by
    rw [← Finset.union_assoc, Finset.union_comm (s.biUnion f ∪ t.biUnion g) (u.biUnion h),
      Finset.union_assoc]
  rw [hcomm] at hneg₁
  have hneg₂ := vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
    gs u h s f t g S₁ R₁ S₂ R₂ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hbgh : 0 ≤ ∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m) :=
    add_nonneg (Finset.sum_nonneg (fun l _ => boundary_nonneg (g l)))
      (Finset.sum_nonneg (fun m _ => boundary_nonneg (h m)))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle_f :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_left _ _)) hlog) hbf
  have hle_gh :
      (min (2 * (D : ℝ))
          (min (min (S₁.card : ℝ) (R₁.card : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ))) *
          Real.log q) * (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) ≤
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (min_le_min_left _ (min_le_right _ _)) hlog) hbgh
  rw [abs_le]
  constructor <;> linarith

/-- **Separate-box (`R₂ × S₂`, `R₃ × S₃`) dual-`everyLine`-middle-and-right negative-pan
tripartite-information bound (`-I₃(s.biUnion f : t.biUnion g : u.biUnion h)`):**
When `t.biUnion g` has a percolating anchor `l₀ ∈ t` with `(g l₀)ᶜ ⊆ R₂ × S₂` (`w₂ = min |S₂| |R₂|`)
and `u.biUnion h` has a percolating anchor `m₀ ∈ u` with `(h m₀)ᶜ ⊆ R₃ × S₃` (`w₃ = min |S₃| |R₃|`,
`w₂₃ = min w₂ w₃`), with **zero** geometric hypotheses on `s.biUnion f`,
`-I₃(F : G : H) ≤ S_Ω(F ∪ G) + S_Ω(F ∪ H) + S_Ω(G ∪ H)` gives
`-tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((w₂ + w₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((w₂ + w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((w₃ + w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₂ R₂ S₃ R₃ : Finset (Fin L))
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    -tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        ((min (S₂.card : ℝ) (R₂.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₃.card : ℝ) (R₃.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hneg := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union
    Ω hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hFG := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f t g S₂ R₂ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
    Ω hΩ s f u h S₃ R₃ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₂ × S₂`, `R₃ × S₃`)
dual-`everyLine`-middle-and-right negative-pan tripartite-information bound:**
Under the hypotheses of
`neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`-tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
  ((min (2 * D) w₂ + min (2 * D) w₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((min (2 * D) w₂ + min (2 * D) w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) w₃ + min (2 * D) w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    -tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h) ≤
      ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
          min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hneg := neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union
    _ hΩ (s.biUnion f) (t.biUnion g) (u.biUnion h)
  have hFG := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f t g S₂ R₂ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
  have hFH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f u h S₃ R₃ c D hD hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hGH := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left / dual-`everyLine`-middle-and-right
two-sided tripartite-information bound
(`|I₃(s.biUnion f : t.biUnion g : u.biUnion h)|`):**
Under the hypotheses of `tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`,
both positive and negative pans assign the **exact same** coefficients `(w₂ + w₂₃) * log q` to
`t.biUnion g` and `(w₃ + w₂₃) * log q` to `u.biUnion h` (with zero `max` surcharge on `g` or `h`),
while `s.biUnion f` pays `max (w₁ + w₂₃) (w₂ + w₃) * log q`:
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (max (w₁ + w₂₃) (w₂ + w₃) * log q) * ∑ k ∈ s, boundary (f k) +
    ((w₂ + w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((w₃ + w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (max
          (min (S₁.card : ℝ) (R₁.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))
          (min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (S₂.card : ℝ) (R₂.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (S₃.card : ℝ) (R₃.card : ℝ) +
            min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg := neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
    Ω hΩ s f t g u h S₂ R₂ S₃ R₃ hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      ((min (S₁.card : ℝ) (R₁.card : ℝ) +
          min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (S₁.card : ℝ) (R₁.card : ℝ) +
              min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))
            (min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ :
      ((min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (S₁.card : ℝ) (R₁.card : ℝ) +
              min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))
            (min (S₂.card : ℝ) (R₂.card : ℝ) + min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-middle-and-right two-sided tripartite-information bound:**
Under the hypotheses of
`abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|tripartiteInformation Ω (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
  (max (min (2 * D) w₁ + min (2 * D) w₂₃) (min (2 * D) w₂ + min (2 * D) w₃) * log q) *
      ∑ k ∈ s, boundary (f k) +
    ((min (2 * D) w₂ + min (2 * D) w₂₃) * log q) * ∑ l ∈ t, boundary (g l) +
    ((min (2 * D) w₃ + min (2 * D) w₂₃) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_tripartiteInfo_biUnion₃_edge_circuit_le_max_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g) (u.biUnion h)| ≤
      (max
          (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))))
          (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) +
        ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ l ∈ t, boundary (g l) +
        ((min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) +
            min (2 * (D : ℝ))
              (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
            Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hneg := neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
    gs s f t g u h S₂ R₂ S₃ R₃ c D hD hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀
    hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀
  have hbf : 0 ≤ ∑ k ∈ s, boundary (f k) :=
    Finset.sum_nonneg (fun k _ => boundary_nonneg (f k))
  have hlog : 0 ≤ Real.log (q : ℝ) := Real.log_natCast_nonneg q
  have hle₁ :
      ((min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
          min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)))) *
          Real.log q) * ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ))
                (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))))
            (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_left _ _) hlog) hbf
  have hle₂ :
      ((min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
          min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) * Real.log q) *
          ∑ k ∈ s, boundary (f k) ≤
        (max
            (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) +
              min (2 * (D : ℝ))
                (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))))
            (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) +
              min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) * ∑ k ∈ s, boundary (f k) :=
    mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (le_max_right _ _) hlog) hbf
  rw [abs_le]
  constructor <;> linarith

/-- **Intersection-entropy lower bound on mutual information of arbitrary grid regions
(`S_Ω(A ∩ B) ≤ I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)`, entropy submodularity (`vonNeumannEntropy_submodular`) implies
`vonNeumannEntropy Ω (A ∩ B) ≤ mutualInformation Ω A B`. -/
theorem vonNeumannEntropy_inter_le_mutualInformation
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A ∩ B) ≤ mutualInformation Ω A B := by
  have hsub := vonNeumannEntropy_submodular Ω hΩ A B
  linarith [show mutualInformation Ω A B =
    vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B) from rfl]

/-- **Unrestricted non-negativity of mutual information for arbitrary grid regions
(`0 ≤ I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)` (with **no** disjointness hypothesis),
`0 ≤ mutualInformation Ω A B`. -/
theorem mutualInformation_nonneg
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    0 ≤ mutualInformation Ω A B :=
  (vonNeumannEntropy_nonneg Ω hΩ (A ∩ B)).trans
    (vonNeumannEntropy_inter_le_mutualInformation Ω hΩ A B)

/-- **Exact absolute-value identity for mutual information of arbitrary grid regions
(`|I_Ω(A : B)| = I_Ω(A : B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)` (with **no** disjointness hypothesis),
`|mutualInformation Ω A B| = mutualInformation Ω A B`. -/
theorem abs_mutualInformation_eq
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    |mutualInformation Ω A B| = mutualInformation Ω A B :=
  abs_of_nonneg (mutualInformation_nonneg Ω hΩ A B)

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `properBox`-left /
dual-`everyLine`-right two-sided union mutual-information bound for arbitrary overlapping families
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
By `abs_mutualInformation_eq`, both the `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)`
hypothesis and the `max (min |S₁| |R₁|) (min (min |S₂| |R₂|) (min |S₃| |R₃|))` negative-pan
surcharge are eliminated simultaneously:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min (min |S₂| |R₂|) (min |S₃| |R₃|) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  rw [abs_mutualInformation_eq Ω hΩ]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`properBox`-left / dual-`everyLine`-right two-sided union mutual-information bound for arbitrary
overlapping families:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min (min |S₂| |R₂|) (min |S₃| |R₃|)) * log q) *
      (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m))`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox_everyLine₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    {l₀ : κ} (hl₀ : l₀ ∈ t)
    (hrowg₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ g l₀)
    (hcolg₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ g l₀)
    (hS₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → j ∈ S₂)
    (hR₂g₀ : ∀ i j : Fin L, (i, j) ∉ g l₀ → i ∈ R₂)
    {m₀ : μ} (hm₀ : m₀ ∈ u)
    (hrowh₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ h m₀)
    (hcolh₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ h m₀)
    (hS₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → j ∈ S₃)
    (hR₃h₀ : ∀ i j : Fin L, (i, j) ∉ h m₀ → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ))
            (min (min (S₂.card : ℝ) (R₂.card : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ))) *
            Real.log q) *
          (∑ l ∈ t, boundary (g l) + ∑ m ∈ u, boundary (h m)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq _ hΩ]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hl₀ hrowg₀ hcolg₀ hS₂g₀ hR₂g₀ hm₀ hrowh₀ hcolh₀ hS₃h₀ hR₃h₀

/-- **Separate-box (`R₁ × S₁`, `R₂ × S₂`) arbitrary-overlap dual-`properBox` union entropy bound
(`S_Ω(s.biUnion f ∪ t.biUnion g)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁` and `t.biUnion g` is supported in proper box
`R₂ × S₂` (with **no** disjointness hypothesis, and including cases where the union of the two
families spans every row or every column, so no box proper in both coordinate supports contains that
union), `vonNeumannEntropy_union_le_add_general` gives
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} {ι κ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) := by
  have hsub := vonNeumannEntropy_union_le_add_general Ω hΩ (s.biUnion f) (t.biUnion g)
  have hf := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ t g S₂ R₂ hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Joint dynamical-and-geometric separate-box (`R₁ × S₁`, `R₂ × S₂`) arbitrary-overlap
dual-`properBox` union entropy bound:**
Under the hypotheses of
`vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`vonNeumannEntropy Ω (s.biUnion f ∪ t.biUnion g) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l)`. -/
theorem vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
    {q : ℕ} {ι κ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂) :
    vonNeumannEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f ∪ t.biUnion g) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hsub := vonNeumannEntropy_union_le_add_general _ hΩ (s.biUnion f) (t.biUnion g)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hg := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs t g S₂ R₂ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
  linarith

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / arbitrary-overlap
dual-`properBox`-right one-sided union mutual-information bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` has a percolating anchor `k₀ ∈ s` with `(f k₀)ᶜ ⊆ R₁ × S₁`, `t.biUnion g` is
supported in proper box `R₂ × S₂`, and `u.biUnion h` is supported in proper box `R₃ × S₃` (with
**no** disjointness hypothesis, and including cases where the union of the two right-hand families
spans every row or every column, so no box proper in both coordinate supports contains that union),
each family pays solely its own box width:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
    Ω hΩ s f S₁ R₁ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
    gs s f S₁ R₁ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂` (with **no**
disjointness hypothesis on any of the three families), `abs_mutualInformation_eq` eliminates the
`max (min |S₁| |R₁|) (min |S₂| |R₂|)` and `max (min |S₁| |R₁|) (min |S₃| |R₃|)` negative-pan
surcharges completely:
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [abs_mutualInformation_eq Ω hΩ]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`everyLine`-left / arbitrary-overlap dual-`properBox`-right two-sided union mutual-information
bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq _ hΩ]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left / arbitrary-overlap
dual-`properBox`-right one-sided 3-partition complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), each family pays solely its own box width:
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right one-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) `everyLine`-left /
arbitrary-overlap dual-`properBox`-right two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), `abs_mutualInformation_eq` eliminates the `max w₁ w₂` and
`max w₁ w₃` negative-pan surcharges completely:
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
`everyLine`-left / arbitrary-overlap dual-`properBox`-right two-sided 3-partition
complementary-union CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂`, any
`D`-bounded-use edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    {k₀ : ι} (hk₀ : k₀ ∈ s)
    (hrowf₀ : ∀ i : Fin L, ∃ j, (i, j) ∈ f k₀)
    (hcolf₀ : ∀ j : Fin L, ∃ i, (i, j) ∈ f k₀)
    (hS₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → j ∈ S₁)
    (hR₁f₀ : ∀ i j : Fin L, (i, j) ∉ f k₀ → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hk₀ hrowf₀ hcolf₀ hS₁f₀ hR₁f₀
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`) one-sided
union mutual-information bound (`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)`):**
When `s.biUnion f` is supported in proper box `R₁ × S₁`, `t.biUnion g` is supported in proper box
`R₂ × S₂`, and `u.biUnion h` is supported in proper box `R₃ × S₃` (with **no** disjointness
hypothesis, and including cases where the union of any two or all three families spans every row or
every column, so no box proper in both coordinate supports contains that union), each family pays
solely its own box width:
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    Ω hΩ (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
    Ω hΩ s f S₁ R₁ hproperS₁ hproperR₁ hfS₁ hfR₁
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
    Ω hΩ t g u h S₂ R₂ S₃ R₃ hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox`
(`properBox₃`) one-sided union mutual-information bound:**
Under the hypotheses of
`mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h) ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have hpos := mutualInformation_le_add_vonNeumannEntropy
    (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) hΩ
    (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
  have hf := vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
    gs s f S₁ R₁ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
  have hgh := vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
    gs t g u h S₂ R₂ S₃ R₃ c D hD hproperS₂ hproperR₂ hgS₂ hgR₂
    hproperS₃ hproperR₃ hhS₃ hhR₃
  linarith

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`)
two-sided union mutual-information bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h)|`):**
Under the hypotheses of `mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃`
(with **no** disjointness hypothesis), `abs_mutualInformation_eq` gives the exact same surcharge-free
bound for `|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)|`. -/
theorem abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [abs_mutualInformation_eq Ω hΩ]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
triple-`properBox` (`properBox₃`) two-sided union mutual-information bound:**
Under the hypotheses of
`abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`|mutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    (s : Finset ι) (f : ι → Finset (Vertex L))
    (t : Finset κ) (g : κ → Finset (Vertex L))
    (u : Finset μ) (h : μ → Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [abs_mutualInformation_eq _ hΩ]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`) one-sided
3-partition complementary-union CMI bound
(`I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), each family pays solely its own box width:
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min |S₁| |R₁| * log q) * ∑ k ∈ s, boundary (f k) +
    (min |S₂| |R₂| * log q) * ∑ l ∈ t, boundary (g l) +
    (min |S₃| |R₃| * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox`
(`properBox₃`) one-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`) triple-`properBox` (`properBox₃`)
two-sided 3-partition complementary-union CMI bound
(`|I_Ω(s.biUnion f : t.biUnion g ∪ u.biUnion h | (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ)|`):**
Under `Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h)` (with **no** disjointness requirement
between `t.biUnion g` and `u.biUnion h`), `abs_mutualInformation_eq` gives the exact same
surcharge-free bound for the two-sided magnitude. -/
theorem abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃
    {q : ℕ} {ι κ μ : Type*} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * ∑ k ∈ s, boundary (f k) +
        (min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * ∑ l ∈ t, boundary (g l) +
        (min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * ∑ m ∈ u, boundary (h m) := by
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation Ω hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
    Ω hΩ s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Joint dynamical-and-geometric surcharge-free three-box (`R₁ × S₁`, `R₂ × S₂`, `R₃ × S₃`)
triple-`properBox` (`properBox₃`) two-sided 3-partition complementary-union CMI bound:**
Under the hypotheses of
`abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃`, any `D`-bounded-use
edge circuit state `Ω` satisfies
`|conditionalMutualInformation Ω (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
    (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
  (min (2 * D) (min |S₁| |R₁|) * log q) * ∑ k ∈ s, boundary (f k) +
    (min (2 * D) (min |S₂| |R₂|) * log q) * ∑ l ∈ t, boundary (g l) +
    (min (2 * D) (min |S₃| |R₃|) * log q) * ∑ m ∈ u, boundary (h m)`. -/
theorem abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
    {q : ℕ} {ι κ μ : Type*} (gs : List (EdgeGate L q))
    {s : Finset ι} {f : ι → Finset (Vertex L)}
    {t : Finset κ} {g : κ → Finset (Vertex L)}
    {u : Finset μ} {h : μ → Finset (Vertex L)}
    (hdisj : Disjoint (s.biUnion f) (t.biUnion g ∪ u.biUnion h))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hfS₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → j ∈ S₁)
    (hfR₁ : ∀ k ∈ s, ∀ i j : Fin L, (i, j) ∈ f k → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hgS₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → j ∈ S₂)
    (hgR₂ : ∀ l ∈ t, ∀ i j : Fin L, (i, j) ∈ g l → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hhS₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → j ∈ S₃)
    (hhR₃ : ∀ m ∈ u, ∀ i j : Fin L, (i, j) ∈ h m → i ∈ R₃) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c))
        (s.biUnion f) (t.biUnion g ∪ u.biUnion h)
        (s.biUnion f ∪ (t.biUnion g ∪ u.biUnion h))ᶜ| ≤
      (min (2 * (D : ℝ)) (min (S₁.card : ℝ) (R₁.card : ℝ)) * Real.log q) *
          ∑ k ∈ s, boundary (f k) +
        (min (2 * (D : ℝ)) (min (S₂.card : ℝ) (R₂.card : ℝ)) * Real.log q) *
          ∑ l ∈ t, boundary (g l) +
        (min (2 * (D : ℝ)) (min (S₃.card : ℝ) (R₃.card : ℝ)) * Real.log q) *
          ∑ m ∈ u, boundary (h m) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rw [conditionalMutualInformation_compl_union_eq_mutualInformation _ hΩ hdisj]
  exact abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
    gs s f t g u h S₁ R₁ S₂ R₂ S₃ R₃ c D hD hproperS₁ hproperR₁ hfS₁ hfR₁
    hproperS₂ hproperR₂ hgS₂ hgR₂ hproperS₃ hproperR₃ hhS₃ hhR₃

/-- **Overlap-safe left-difference upper bound on mutual information
(`I_Ω(A : B) ≤ S_Ω(A) + S_Ω(A \ B)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)`, `abs_vonNeumannEntropy_conditional_le_sdiff` implies
`mutualInformation Ω A B ≤ vonNeumannEntropy Ω A + vonNeumannEntropy Ω (A \ B)`. -/
theorem mutualInformation_le_add_vonNeumannEntropy_sdiff_left
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    mutualInformation Ω A B ≤
      vonNeumannEntropy Ω A + vonNeumannEntropy Ω (A \ B) := by
  have hcond := abs_vonNeumannEntropy_conditional_le_sdiff Ω hΩ A B
  rw [abs_le] at hcond
  linarith [show mutualInformation Ω A B =
    vonNeumannEntropy Ω A + vonNeumannEntropy Ω B - vonNeumannEntropy Ω (A ∪ B) from rfl,
    hcond.1]

/-- **Overlap-safe right-difference upper bound on mutual information
(`I_Ω(A : B) ≤ S_Ω(B) + S_Ω(B \ A)`):**
For any normalized state `Ω` (`‖Ω‖ = 1`) and arbitrary (possibly overlapping) regions
`A, B : Finset (Vertex L)`,
`mutualInformation Ω A B ≤ vonNeumannEntropy Ω B + vonNeumannEntropy Ω (B \ A)`. -/
theorem mutualInformation_le_add_vonNeumannEntropy_sdiff_right
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    mutualInformation Ω A B ≤
      vonNeumannEntropy Ω B + vonNeumannEntropy Ω (B \ A) := by
  rw [mutualInformation_comm]
  exact mutualInformation_le_add_vonNeumannEntropy_sdiff_left Ω hΩ B A

/-! ### Symmetric-Difference Region-Perturbation Stability Hierarchy

Lifting `GridEntropyRegionStability` (`abs_vonNeumannEntropy_conditional_region_sub_le` and
`abs_vonNeumannEntropy_mutual_region_sub_le`) to `conditionalEntropy`, `mutualInformation`,
`conditionalMutualInformation`, and `tripartiteInformation`, and combining with the 2D proper-box
isoperimetric inequality and `D`-bounded-use `edge_circuit` dynamical bounds. Because
`(A ∆ A') \ B ⊆ A ∆ A'` and `(A ∆ A') \ (B ∪ C) ⊆ (A ∆ A') \ C ⊆ A ∆ A'`, proper-box confinement
of the unconditioned symmetric difference `symmDiff A A'` (or `symmDiff A A' \ C` for CMI)
automatically confines every relative-complement perturbation term with zero geometric hypotheses
on the unperturbed regions `B, C`. -/

/-- **Conditional-entropy region-perturbation stability (`|S_Ω(A | B) - S_Ω(A' | B)| ≤ S_Ω((A ∆ A') \ B)`):**
Perturbing `A` to `A'` with conditioner `B` fixed changes `conditionalEntropy` by at most the
entropy of the changed sites outside `B`. -/
theorem abs_conditionalEntropy_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ B) :=
  abs_vonNeumannEntropy_conditional_region_sub_le Ω hΩ A A' B

/-- **Conditional-entropy region-perturbation relative-cardinality bound:**
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ |(A ∆ A') \ B| * log q`. -/
theorem abs_conditionalEntropy_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (symmDiff A A' \ B).card * Real.log q :=
  abs_vonNeumannEntropy_conditional_region_sub_le_card Ω hΩ A A' B

/-- **Conditional-entropy region-perturbation symmetric-difference cardinality bound:**
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ |A ∆ A'| * log q`. -/
theorem abs_conditionalEntropy_region_sub_le_card_symmDiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (symmDiff A A').card * Real.log q := by
  refine (abs_conditionalEntropy_region_sub_le_card Ω hΩ A A' B).trans ?_
  have hc : ((symmDiff A A' \ B).card : ℝ) ≤ (symmDiff A A').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff A A' \ B ⊆ symmDiff A A')
  exact mul_le_mul_of_nonneg_right hc (Real.log_natCast_nonneg q)

/-- **Disjoint-perturbation conditional-entropy stability:**
When `Disjoint (symmDiff A A') B`, `|S_Ω(A | B) - S_Ω(A' | B)| ≤ S_Ω(A ∆ A')`. -/
theorem abs_conditionalEntropy_region_sub_le_vonNeumannEntropy_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {A A' B : Finset (Vertex L)} (hD : Disjoint (symmDiff A A') B) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      vonNeumannEntropy Ω (symmDiff A A') := by
  have h := abs_conditionalEntropy_region_sub_le Ω hΩ A A' B
  rwa [Finset.sdiff_eq_self_of_disjoint hD] at h

/-- **Proper-box boundary-area bound on conditional-entropy region perturbation:**
When `symmDiff A A' \ B` is supported in a proper 2D box `R × S`,
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ (min(|S|, |R|) * log q) * boundary ((A ∆ A') \ B)`. -/
theorem abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → i ∈ R) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A' \ B) :=
  (abs_conditionalEntropy_region_sub_le Ω hΩ A A' B).trans
    (vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
      Ω hΩ (symmDiff A A' \ B) S R hproperS hproperR hS hR)

/-- **Bounded-use edge-circuit boundary-area bound on conditional-entropy region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ (2 * D * log q) * boundary ((A ∆ A') \ B)`. -/
theorem abs_conditionalEntropy_region_sub_edge_circuit_le_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (2 * D * Real.log q) * boundary (symmDiff A A' \ B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  exact (abs_conditionalEntropy_region_sub_le _ hΩ A A' B).trans
    (entropy_edge_circuit_le_boundary gs (symmDiff A A' \ B) c D hD)

/-- **Joint dynamical-and-geometric proper-box bound on conditional-entropy region perturbation:**
When `symmDiff A A' \ B` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state
`Ω` satisfies
`|S_Ω(A | B) - S_Ω(A' | B)| ≤ (min (2 * D) (min |S| |R|) * log q) * boundary ((A ∆ A') \ B)`. -/
theorem abs_conditionalEntropy_region_sub_edge_circuit_le_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ B → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        boundary (symmDiff A A' \ B) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_region_sub_edge_circuit_le_boundary gs A A' B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B S R hproperS hproperR hS hR

/-- **Mutual-information left-region perturbation stability
(`|I_Ω(A : B) - I_Ω(A' : B)| ≤ S_Ω(A ∆ A') + S_Ω((A ∆ A') \ B)`):**
Perturbing `A` to `A'` with `B` fixed changes `mutualInformation` by at most the sum of the
entropies of `A ∆ A'` and `(A ∆ A') \ B`. -/
theorem abs_mutualInformation_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      vonNeumannEntropy Ω (symmDiff A A') + vonNeumannEntropy Ω (symmDiff A A' \ B) :=
  abs_vonNeumannEntropy_mutual_region_sub_le Ω hΩ A A' B

/-- **Mutual-information left-region perturbation cardinality bound:**
`|I_Ω(A : B) - I_Ω(A' : B)| ≤ 2 * |A ∆ A'| * log q`. -/
theorem abs_mutualInformation_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      2 * (symmDiff A A').card * Real.log q :=
  abs_vonNeumannEntropy_mutual_region_sub_le_card Ω hΩ A A' B

/-- **Mutual-information right-region perturbation stability
(`|I_Ω(A : B) - I_Ω(A : B')| ≤ S_Ω(B ∆ B') + S_Ω((B ∆ B') \ A)`):** -/
theorem abs_mutualInformation_region_sub_right_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A B'| ≤
      vonNeumannEntropy Ω (symmDiff B B') + vonNeumannEntropy Ω (symmDiff B B' \ A) := by
  rw [mutualInformation_comm Ω A B, mutualInformation_comm Ω A B']
  exact abs_mutualInformation_region_sub_le Ω hΩ B B' A

/-- **Mutual-information right-region perturbation cardinality bound:**
`|I_Ω(A : B) - I_Ω(A : B')| ≤ 2 * |B ∆ B'| * log q`. -/
theorem abs_mutualInformation_region_sub_right_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A B'| ≤
      2 * (symmDiff B B').card * Real.log q := by
  rw [mutualInformation_comm Ω A B, mutualInformation_comm Ω A B']
  exact abs_mutualInformation_region_sub_le_card Ω hΩ B B' A

/-- **Disjoint-perturbation mutual-information stability:**
When `Disjoint (symmDiff A A') B`, `|I_Ω(A : B) - I_Ω(A' : B)| ≤ 2 * S_Ω(A ∆ A')`. -/
theorem abs_mutualInformation_region_sub_le_two_vonNeumannEntropy_of_disjoint
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    {A A' B : Finset (Vertex L)} (hD : Disjoint (symmDiff A A') B) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      2 * vonNeumannEntropy Ω (symmDiff A A') := by
  have h := abs_mutualInformation_region_sub_le Ω hΩ A A' B
  rw [Finset.sdiff_eq_self_of_disjoint hD] at h
  linarith

/-- **Proper-box boundary-area bound on mutual-information region perturbation:**
When `symmDiff A A'` is supported in a proper 2D box `R × S`, `(symmDiff A A') \ B` is
automatically supported in `R × S` as well (with zero geometric hypotheses on `B`), giving
`|I_Ω(A : B) - I_Ω(A' : B)| ≤
  (min(|S|, |R|) * log q) * (boundary (A ∆ A') + boundary ((A ∆ A') \ B))`. -/
theorem abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B)) := by
  have hD := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A') S R hproperS hproperR hS hR
  have hDB := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A' \ B) S R hproperS hproperR
    (fun i j hij => hS i j (Finset.sdiff_subset hij))
    (fun i j hij => hR i j (Finset.sdiff_subset hij))
  linarith [abs_mutualInformation_region_sub_le Ω hΩ A A' B]

/-- **Bounded-use edge-circuit boundary-area bound on mutual-information region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|I_Ω(A : B) - I_Ω(A' : B)| ≤
  (2 * D * log q) * (boundary (A ∆ A') + boundary ((A ∆ A') \ B))`. -/
theorem abs_mutualInformation_region_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have h1 := entropy_edge_circuit_le_boundary gs (symmDiff A A') c D hD
  have h2 := entropy_edge_circuit_le_boundary gs (symmDiff A A' \ B) c D hD
  linarith [abs_mutualInformation_region_sub_le _ hΩ A A' B]

/-- **Joint dynamical-and-geometric proper-box bound on mutual-information region perturbation:**
When `symmDiff A A'` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state `Ω`
satisfies (with zero hypotheses on `B`)
`|I_Ω(A : B) - I_Ω(A' : B)| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary (A ∆ A') + boundary ((A ∆ A') \ B))`. -/
theorem abs_mutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      mutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B)) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_mutualInformation_region_sub_edge_circuit_le_add_boundary gs A A' B c D hD
  · rw [min_eq_right hSR_le]
    exact abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B S R hproperS hproperR hS hR

/-- **Conditional-mutual-information left-region perturbation stability
(`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤ S_Ω((A ∆ A') \ C) + S_Ω((A ∆ A') \ (B ∪ C))`):**
Perturbing `A` to `A'` with `B, C` fixed changes `conditionalMutualInformation` by at most the
sum of the entropies of `(A ∆ A') \ C` and `(A ∆ A') \ (B ∪ C)`. -/
theorem abs_conditionalMutualInformation_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) := by
  have h1 := abs_conditionalEntropy_region_sub_le Ω hΩ A A' C
  have h2 := abs_conditionalEntropy_region_sub_le Ω hΩ A A' (B ∪ C)
  obtain ⟨h1l, h1r⟩ := abs_le.mp h1
  obtain ⟨h2l, h2r⟩ := abs_le.mp h2
  unfold conditionalMutualInformation
  rw [abs_le]
  constructor <;> linarith

/-- **Conditional-mutual-information right-region perturbation stability:**
`|I_Ω(A : B | C) - I_Ω(A : B' | C)| ≤ S_Ω((B ∆ B') \ C) + S_Ω((B ∆ B') \ (A ∪ C))`. -/
theorem abs_conditionalMutualInformation_region_sub_right_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B' C| ≤
      vonNeumannEntropy Ω (symmDiff B B' \ C) +
        vonNeumannEntropy Ω (symmDiff B B' \ (A ∪ C)) := by
  rw [conditionalMutualInformation_comm Ω A B C, conditionalMutualInformation_comm Ω A B' C]
  exact abs_conditionalMutualInformation_region_sub_le Ω hΩ B B' A C

/-- **Conditioner-screened cardinality bound on conditional-mutual-information perturbation:**
Because `(A ∆ A') \ (B ∪ C) ⊆ (A ∆ A') \ C`, sites of `A ∆ A'` inside the conditioner `C`
contribute zero to both terms, giving
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤ 2 * |(A ∆ A') \ C| * log q`. -/
theorem abs_conditionalMutualInformation_region_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      2 * (symmDiff A A' \ C).card * Real.log q := by
  refine (abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C).trans ?_
  have hC := vonNeumannEntropy_le_volume Ω hΩ (symmDiff A A' \ C)
  have hBC := vonNeumannEntropy_le_volume Ω hΩ (symmDiff A A' \ (B ∪ C))
  have hsub : symmDiff A A' \ (B ∪ C) ⊆ symmDiff A A' \ C := by
    intro v hv
    rw [Finset.mem_sdiff, Finset.mem_union] at hv
    exact Finset.mem_sdiff.mpr ⟨hv.1, fun hvC => hv.2 (Or.inr hvC)⟩
  have hc : ((symmDiff A A' \ (B ∪ C)).card : ℝ) ≤ (symmDiff A A' \ C).card := by
    exact_mod_cast Finset.card_le_card hsub
  have hm := mul_le_mul_of_nonneg_right hc (Real.log_natCast_nonneg q)
  nlinarith

/-- **Unconditional symmetric-difference cardinality bound on CMI region perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤ 2 * |A ∆ A'| * log q`. -/
theorem abs_conditionalMutualInformation_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      2 * (symmDiff A A').card * Real.log q := by
  refine (abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ A A' B C).trans ?_
  have hc : ((symmDiff A A' \ C).card : ℝ) ≤ (symmDiff A A').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff A A' \ C ⊆ symmDiff A A')
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  nlinarith

/-- **Proper-box boundary-area bound on CMI region perturbation:**
When `symmDiff A A' \ C` is supported in a proper 2D box `R × S`, `symmDiff A A' \ (B ∪ C)` is
automatically supported in `R × S` as well (with zero geometric hypotheses on `B`), giving
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (min(|S|, |R|) * log q) * (boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hsub : symmDiff A A' \ (B ∪ C) ⊆ symmDiff A A' \ C := by
    intro v hv
    rw [Finset.mem_sdiff, Finset.mem_union] at hv
    exact Finset.mem_sdiff.mpr ⟨hv.1, fun hvC => hv.2 (Or.inr hvC)⟩
  have hDC := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A' \ C) S R hproperS hproperR hS hR
  have hDBC := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff A A' \ (B ∪ C)) S R hproperS hproperR
    (fun i j hij => hS i j (hsub hij))
    (fun i j hij => hR i j (hsub hij))
  linarith [abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C]

/-- **Bounded-use edge-circuit boundary-area bound on CMI region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (2 * D * log q) * (boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have h1 := entropy_edge_circuit_le_boundary gs (symmDiff A A' \ C) c D hD
  have h2 := entropy_edge_circuit_le_boundary gs (symmDiff A A' \ (B ∪ C)) c D hD
  linarith [abs_conditionalMutualInformation_region_sub_le _ hΩ A A' B C]

/-- **Joint dynamical-and-geometric proper-box bound on CMI region perturbation:**
When `symmDiff A A' \ C` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state
`Ω` satisfies (with zero hypotheses on `B`)
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R) :
    |conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      conditionalMutualInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
      gs A A' B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B C S R hproperS hproperR hS hR

/-- **Four-term relative-complement perturbation bound on tripartite interaction information:**
Because `S(B)`, `S(C)`, and `S(B ∪ C)` cancel in `I₃(A : B : C) - I₃(A' : B : C)`, perturbing `A`
to `A'` changes `tripartiteInformation` by at most the sum of the entropies of `A ∆ A'`,
`(A ∆ A') \ B`, `(A ∆ A') \ C`, and `(A ∆ A') \ (B ∪ C)`. -/
theorem abs_tripartiteInformation_region_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      vonNeumannEntropy Ω (symmDiff A A') +
        vonNeumannEntropy Ω (symmDiff A A' \ B) +
        vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_le Ω hΩ A A' B
  have hCMI := abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Four-times-symmetric-difference cardinality bound on tripartite-information perturbation:**
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ 4 * |A ∆ A'| * log q`. -/
theorem abs_tripartiteInformation_region_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      4 * (symmDiff A A').card * Real.log q := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_le_card Ω hΩ A A' B
  have hCMI := abs_conditionalMutualInformation_region_sub_le_card Ω hΩ A A' B C
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Proper-box boundary-area bound on tripartite-information region perturbation:**
When `symmDiff A A'` lies in a proper 2D box `R × S`, all four relative-complement terms lie in
`R × S` automatically (with zero geometric hypotheses on `B` or `C`), giving
`|I₃(A : B : C) - I₃(A' : B : C)| ≤
  (min(|S|, |R|) * log q) *
    (boundary (A ∆ A') + boundary ((A ∆ A') \ B) +
      boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B) +
          boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B S R hproperS hproperR hS hR
  have hCMI := abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B C S R hproperS hproperR
    (fun i j hij => hS i j (Finset.sdiff_subset hij))
    (fun i j hij => hR i j (Finset.sdiff_subset hij))
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Bounded-use edge-circuit boundary-area bound on tripartite-information region perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|I₃(A : B : C) - I₃(A' : B : C)| ≤
  (2 * D * log q) *
    (boundary (A ∆ A') + boundary ((A ∆ A') \ B) +
      boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B) +
          boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  let Ω := runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A' B C]
  have hMI := abs_mutualInformation_region_sub_edge_circuit_le_add_boundary gs A A' B c D hD
  have hCMI := abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
    gs A A' B C c D hD
  obtain ⟨hMIl, hMIr⟩ := abs_le.mp hMI
  obtain ⟨hCMIl, hCMIr⟩ := abs_le.mp hCMI
  rw [abs_le]
  constructor <;> linarith

/-- **Joint dynamical-and-geometric proper-box bound on tripartite-information perturbation:**
When `symmDiff A A'` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state `Ω`
satisfies (with zero hypotheses on `B` or `C`)
`|I₃(A : B : C) - I₃(A' : B : C)| ≤
  (min (2 * D) (min |S| |R|) * log q) *
    (boundary (A ∆ A') + boundary ((A ∆ A') \ B) +
      boundary ((A ∆ A') \ C) + boundary ((A ∆ A') \ (B ∪ C)))`. -/
theorem abs_tripartiteInformation_region_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B C -
      tripartiteInformation
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A' B C| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff A A') + boundary (symmDiff A A' \ B) +
          boundary (symmDiff A A' \ C) + boundary (symmDiff A A' \ (B ∪ C))) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary gs A A' B C c D hD
  · rw [min_eq_right hSR_le]
    exact abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A A' B C S R hproperS hproperR hS hR

/-- **Single-boundary cardinal-routed proper-box bound on mutual-information perturbation:**
Although `S_Ω((A ∆ A') \ B)` is not bounded by `S_Ω(A ∆ A')`, its cardinality satisfies
`|(A ∆ A') \ B| ≤ |A ∆ A'|`, and when `symmDiff A A'` lies in a proper 2D box `R × S`,
`card_le_min_colSupport_rowSupport_mul_boundary_of_properBox` bounds `|A ∆ A'|` by
`min(|S|, |R|) * boundary (A ∆ A')`. Combining with `abs_mutualInformation_region_sub_le_card`
eliminates `boundary ((A ∆ A') \ B)` altogether:
`|I_Ω(A : B) - I_Ω(A' : B)| ≤ (2 * min(|S|, |R|) * log q) * boundary (A ∆ A')`. -/
theorem abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |mutualInformation Ω A B - mutualInformation Ω A' B| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
  have hcard := abs_mutualInformation_region_sub_le_card Ω hΩ A A' B
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Single-boundary cardinal-routed proper-box bound on CMI region perturbation:**
Combining the conditioner-screened cardinality bound
`abs_conditionalMutualInformation_region_sub_le_card_sdiff` (`≤ 2 * |(A ∆ A') \ C| * log q`) with
`card_le_min_colSupport_rowSupport_mul_boundary_of_properBox` on `symmDiff A A' \ C` eliminates
`boundary ((A ∆ A') \ (B ∪ C))` altogether:
`|I_Ω(A : B | C) - I_Ω(A' : B | C)| ≤
  (2 * min(|S|, |R|) * log q) * boundary ((A ∆ A') \ C)`. -/
theorem abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B C| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A' \ C) := by
  have hcard := abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ A A' B C
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A' \ C) S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Single-boundary cardinal-routed proper-box bound on tripartite-information perturbation:**
Combining `abs_tripartiteInformation_region_sub_le_card` (`≤ 4 * |A ∆ A'| * log q`) with
`card_le_min_colSupport_rowSupport_mul_boundary_of_properBox` on `symmDiff A A'` bounds the
tripartite-information shift solely in terms of `boundary (A ∆ A')`:
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ (4 * min(|S|, |R|) * log q) * boundary (A ∆ A')`. -/
theorem abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      (4 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
  have hcard := abs_tripartiteInformation_region_sub_le_card Ω hΩ A A' B C
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-! ## (45) Conditioner-slot perturbation, permutation-conditioner duality for
`tripartiteInformation`, and simultaneous multi-slot region-perturbation stability

Combining `GridEntropyConditionerStability`
(`abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton`
and `abs_vonNeumannEntropy_cmi_conditioner_sub_le_card`) with the left/right region-perturbation
bounds of Section (44) yields:
* **Block A (`7` theorems):** Conditioner-slot perturbation `B → B'` for `conditionalEntropy Ω A B`,
  paying `S_Ω((B ∆ B') \ A) + S_Ω(B ∆ B') ≤ 2 |B ∆ B'| log q`, plus `properBox`, `edge_circuit`,
  and single-boundary `properBox` corollaries.
* **Block B (`10` theorems):** Sharp factor-`2` conditioner-slot perturbation `C → C'` for
  `conditionalMutualInformation Ω A B C` (`≤ 2 ∑_{x ∈ C ∆ C'} S_Ω({x}) ≤ 2 |C ∆ C'| log q`) and
  **permutation-conditioner duality** for `tripartiteInformation Ω A B C`: rotating
  `I₃(A : B : C) = I₃(B : C : A) = I_Ω(B : C) - I_Ω(B : C | A)` makes `I_Ω(B : C)` independent of
  `A` and places `A` in the conditioning slot of `I_Ω(B : C | A)`, halving the Session 1051
  cardinality constant on `tripartiteInformation` from `4` down to the Bell-sharp constant `2` and
  giving an improved factor-`2` single-boundary `properBox` geometric bound across every slot
  (`A → A'`, `C → C'`).
* **Block C (`6` theorems):** Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for
  `conditionalEntropy` and `mutualInformation`, including separate-box `properBox₂` single-boundary
  sums.
* **Block D (`9` theorems):** Simultaneous two-slot `(A, B) → (A', B')` at fixed `C` and three-slot
  `(A, B, C) → (A', B', C')` perturbation stability for `conditionalMutualInformation` and
  `tripartiteInformation`, achieving the uniform sharp factor `2` on all three slots
  (`≤ 2 (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) log q`) and separate-box `properBox₃` single-boundary
  sums. -/

/-- **Conditional-entropy conditioner-perturbation stability
(`|S_Ω(A | B) - S_Ω(A | B')| ≤ S_Ω((B ∆ B') \ A) + S_Ω(B ∆ B')`):**
Because `(S(A ∪ B) - S(B)) - (S(A ∪ B') - S(B')) =
  (S(B ∪ A) - S(A)) - (S(B' ∪ A) - S(A)) - (S(B) - S(B'))`,
perturbing the conditioner `B` to `B'` changes `conditionalEntropy` by at most the sum of the
entropies of `(B ∆ B') \ A` and `B ∆ B'`. -/
theorem abs_conditionalEntropy_conditioner_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      vonNeumannEntropy Ω (symmDiff B B' \ A) + vonNeumannEntropy Ω (symmDiff B B') := by
  have h1 := abs_conditionalEntropy_region_sub_le Ω hΩ B B' A
  have h2 := abs_vonNeumannEntropy_sub_le_symmDiff Ω hΩ B B'
  obtain ⟨h1l, h1r⟩ := abs_le.mp h1
  obtain ⟨h2l, h2r⟩ := abs_le.mp h2
  unfold conditionalEntropy at h1l h1r ⊢
  rw [Finset.union_comm A B, Finset.union_comm A B', abs_le]
  constructor <;> linarith

/-- **Relative-complement cardinality bound on conditional-entropy conditioner perturbation:**
`|S_Ω(A | B) - S_Ω(A | B')| ≤ (|(B ∆ B') \ A| + |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      ((symmDiff B B' \ A).card + (symmDiff B B').card) * Real.log q := by
  refine (abs_conditionalEntropy_conditioner_sub_le Ω hΩ A B B').trans ?_
  have h1 := vonNeumannEntropy_le_volume Ω hΩ (symmDiff B B' \ A)
  have h2 := vonNeumannEntropy_le_volume Ω hΩ (symmDiff B B')
  linarith

/-- **Unconditional cardinality bound on conditional-entropy conditioner perturbation:**
`|S_Ω(A | B) - S_Ω(A | B')| ≤ 2 * |B ∆ B'| * log q`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      2 * (symmDiff B B').card * Real.log q := by
  refine (abs_conditionalEntropy_conditioner_sub_le_card_sdiff Ω hΩ A B B').trans ?_
  have hc : ((symmDiff B B' \ A).card : ℝ) ≤ (symmDiff B B').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff B B' \ A ⊆ symmDiff B B')
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  nlinarith

/-- **Proper-box boundary-area bound on conditional-entropy conditioner perturbation:**
When `symmDiff B B'` is supported in a proper 2D box `R × S`, `(symmDiff B B') \ A` is
automatically supported in `R × S` as well, giving
`|S_Ω(A | B) - S_Ω(A | B')| ≤
  (min(|S|, |R|) * log q) * (boundary ((B ∆ B') \ A) + boundary (B ∆ B'))`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      (min (S.card : ℝ) (R.card : ℝ) * Real.log q) *
        (boundary (symmDiff B B' \ A) + boundary (symmDiff B B')) := by
  have hDA := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff B B' \ A) S R hproperS hproperR
    (fun i j hij => hS i j (Finset.sdiff_subset hij))
    (fun i j hij => hR i j (Finset.sdiff_subset hij))
  have hD := vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
    Ω hΩ (symmDiff B B') S R hproperS hproperR hS hR
  linarith [abs_conditionalEntropy_conditioner_sub_le Ω hΩ A B B']

/-- **Bounded-use edge-circuit boundary-area bound on conditional-entropy conditioner
perturbation:**
For any `D`-bounded-use edge-circuit state `Ω`,
`|S_Ω(A | B) - S_Ω(A | B')| ≤
  (2 * D * log q) * (boundary ((B ∆ B') \ A) + boundary (B ∆ B'))`. -/
theorem abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary
    {q : ℕ} (gs : List (EdgeGate L q))
    (A B B' : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B'| ≤
      (2 * D * Real.log q) *
        (boundary (symmDiff B B' \ A) + boundary (symmDiff B B')) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  have h1 := entropy_edge_circuit_le_boundary gs (symmDiff B B' \ A) c D hD
  have h2 := entropy_edge_circuit_le_boundary gs (symmDiff B B') c D hD
  linarith [abs_conditionalEntropy_conditioner_sub_le _ hΩ A B B']

/-- **Joint dynamical-and-geometric proper-box bound on conditional-entropy conditioner
perturbation:**
When `symmDiff B B'` lies in a proper 2D box `R × S`, any `D`-bounded-use edge-circuit state `Ω`
satisfies
`|S_Ω(A | B) - S_Ω(A | B')| ≤
  (min (2 * D) (min |S| |R|) * log q) * (boundary ((B ∆ B') \ A) + boundary (B ∆ B'))`. -/
theorem abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_min_depth_properBox
    {q : ℕ} (gs : List (EdgeGate L q))
    (A B B' : Finset (Vertex L)) (S R : Finset (Fin L))
    (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D)
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R) :
    |conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B -
      conditionalEntropy
        (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A B'| ≤
      (min (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) * Real.log q) *
        (boundary (symmDiff B B' \ A) + boundary (symmDiff B B')) := by
  have hΩ : ‖runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)‖ = 1 :=
    (runLocalGates_norm _ _).trans (productGround_norm c)
  rcases le_total (2 * (D : ℝ)) (min (S.card : ℝ) (R.card : ℝ)) with hD_le | hSR_le
  · rw [min_eq_left hD_le]
    exact abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary gs A B B' c D hD
  · rw [min_eq_right hSR_le]
    exact abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
      _ hΩ A B B' S R hproperS hproperR hS hR

/-- **Single-boundary cardinal-routed proper-box bound on conditional-entropy conditioner
perturbation:**
`|S_Ω(A | B) - S_Ω(A | B')| ≤ (2 * min(|S|, |R|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B B' : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A B'| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have hcard := abs_conditionalEntropy_conditioner_sub_le_card Ω hΩ A B B'
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff B B') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Conditioner-slot singleton-entropy perturbation bound on `conditionalMutualInformation`:**
Lifting `abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton`
(`GridEntropyConditionerStability.lean`) via `conditionalMutualInformation_eq_vonNeumannEntropy`,
`|I_Ω(A : B | C) - I_Ω(A : B | C')| ≤ 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| ≤
      2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  rw [conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C,
    conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C']
  exact abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton Ω hΩ A B C C'

/-- **Sharp factor-`2` cardinality bound on CMI conditioner perturbation:**
`|I_Ω(A : B | C) - I_Ω(A : B | C')| ≤ 2 * |C ∆ C'| * log q`. -/
theorem abs_conditionalMutualInformation_conditioner_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| ≤
      2 * (symmDiff C C').card * Real.log q := by
  rw [conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C,
    conditionalMutualInformation_eq_vonNeumannEntropy Ω A B C']
  exact abs_vonNeumannEntropy_cmi_conditioner_sub_le_card Ω hΩ A B C C'

/-- **Single-boundary cardinal-routed proper-box bound on CMI conditioner perturbation:**
When `symmDiff C C'` lies in a proper 2D box `R × S`,
`|I_Ω(A : B | C) - I_Ω(A : B | C')| ≤ (2 * min(|S|, |R|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have hcard := abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ A B C C'
  have hiso := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff C C') S R hproperS hproperR hS hR
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm := mul_le_mul_of_nonneg_right hiso hlog
  nlinarith

/-- **Exact third-slot conditioner reduction for `tripartiteInformation`:**
Because `I₃(A : B : C) = I_Ω(A : B) - I_Ω(A : B | C)` and `I_Ω(A : B)` is independent of `C`,
`|I₃(A : B : C) - I₃(A : B : C')| = |I_Ω(A : B | C) - I_Ω(A : B | C')|`. -/
theorem abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
    {q : ℕ} (Ω : State L q) (A B C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A B C'| =
      |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A B C'| := by
  rw [tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C,
    tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation Ω A B C',
    sub_sub_sub_cancel_left, abs_sub_comm]

/-- **Sharp factor-`2` singleton-entropy perturbation bound on the third slot of
`tripartiteInformation`:**
`|I₃(A : B : C) - I₃(A : B : C')| ≤ 2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_tripartiteInformation_third_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A B C'| ≤
      2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  rw [abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton Ω hΩ A B C C'

/-- **Sharp factor-`2` cardinality bound on the third slot of `tripartiteInformation`:**
`|I₃(A : B : C) - I₃(A : B : C')| ≤ 2 * |C ∆ C'| * log q`. -/
theorem abs_tripartiteInformation_third_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A B C'| ≤
      2 * (symmDiff C C').card * Real.log q := by
  rw [abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ A B C C'

/-- **Permutation-conditioner duality for the first slot of `tripartiteInformation`:**
Rotating `I₃(A : B : C) = I₃(B : C : A) = I_Ω(B : C) - I_Ω(B : C | A)` makes `I_Ω(B : C)`
independent of `A` and identifies `|I₃(A : B : C) - I₃(A' : B : C)|` with the conditioner
perturbation `|I_Ω(B : C | A) - I_Ω(B : C | A')|`. -/
theorem abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub
    {q : ℕ} (Ω : State L q) (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| =
      |conditionalMutualInformation Ω B C A - conditionalMutualInformation Ω B C A'| := by
  rw [tripartiteInformation_rotate Ω A B C, tripartiteInformation_rotate Ω A' B C,
    abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]

/-- **Sharp factor-`2` singleton-entropy perturbation bound on the first slot of
`tripartiteInformation`:**
By permutation-conditioner duality,
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ 2 * ∑ x ∈ A ∆ A', S_Ω({x})`. -/
theorem abs_tripartiteInformation_region_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      2 * ∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x} := by
  rw [abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton Ω hΩ B C A A'

/-- **Sharp factor-`2` cardinality bound on `tripartiteInformation` region perturbation:**
Halves Session 1051's `abs_tripartiteInformation_region_sub_le_card` (`≤ 4 * |A ∆ A'| * log q`) to
the Bell-sharp constant `2`:
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ 2 * |A ∆ A'| * log q`. -/
theorem abs_tripartiteInformation_region_sub_le_two_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      2 * (symmDiff A A').card * Real.log q := by
  rw [abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ B C A A'

/-- **Improved factor-`2` single-boundary proper-box bound on `tripartiteInformation`
perturbation:**
Halves Session 1051's
`abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox`
from factor `4` down to `2`: when `symmDiff A A'` lies in a proper 2D box `R × S`,
`|I₃(A : B : C) - I₃(A' : B : C)| ≤ (2 * min(|S|, |R|) * log q) * boundary (A ∆ A')`. -/
theorem abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B C : Finset (Vertex L)) (S R : Finset (Fin L))
    (hproperS : ∃ j₀ : Fin L, j₀ ∉ S) (hproperR : ∃ i₀ : Fin L, i₀ ∉ R)
    (hS : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S)
    (hR : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B C| ≤
      (2 * min (S.card : ℝ) (R.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
  rw [abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
  exact abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ B C A A' S R hproperS hproperR hS hR

/-- **Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for `conditionalEntropy`:**
`|S_Ω(A | B) - S_Ω(A' | B')| ≤ S_Ω((A ∆ A') \ B) + S_Ω((B ∆ B') \ A') + S_Ω(B ∆ B')`. -/
theorem abs_conditionalEntropy_both_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ B) +
        vonNeumannEntropy Ω (symmDiff B B' \ A') +
        vonNeumannEntropy Ω (symmDiff B B') := by
  have htri := abs_sub_le (conditionalEntropy Ω A B)
    (conditionalEntropy Ω A' B) (conditionalEntropy Ω A' B')
  have hA := abs_conditionalEntropy_region_sub_le Ω hΩ A A' B
  have hB := abs_conditionalEntropy_conditioner_sub_le Ω hΩ A' B B'
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` cardinality bound for `conditionalEntropy`:**
`|S_Ω(A | B) - S_Ω(A' | B')| ≤ (|A ∆ A'| + 2 * |B ∆ B'|) * log q`. -/
theorem abs_conditionalEntropy_both_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      ((symmDiff A A').card + 2 * (symmDiff B B').card) * Real.log q := by
  have htri := abs_sub_le (conditionalEntropy Ω A B)
    (conditionalEntropy Ω A' B) (conditionalEntropy Ω A' B')
  have hA := abs_conditionalEntropy_region_sub_le_card_symmDiff Ω hΩ A A' B
  have hB := abs_conditionalEntropy_conditioner_sub_le_card Ω hΩ A' B B'
  linarith

/-- **Separate-box `properBox₂` single-boundary bound on simultaneous `conditionalEntropy`
perturbation:**
When `symmDiff A A'` lies in proper box `R₁ × S₁` and `symmDiff B B'` lies in proper box `R₂ × S₂`,
`|S_Ω(A | B) - S_Ω(A' | B')| ≤
  (min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_conditionalEntropy_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |conditionalEntropy Ω A B - conditionalEntropy Ω A' B'| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have htri := abs_sub_le (conditionalEntropy Ω A B)
    (conditionalEntropy Ω A' B) (conditionalEntropy Ω A' B')
  have hAcard := abs_conditionalEntropy_region_sub_le_card_symmDiff Ω hΩ A A' B
  have hiso₁ := card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
    (symmDiff A A') S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm₁ := mul_le_mul_of_nonneg_right hiso₁ hlog
  have hA : |conditionalEntropy Ω A B - conditionalEntropy Ω A' B| ≤
      (min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') := by
    nlinarith
  have hB := abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A' B B' S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for `mutualInformation`:**
`|I_Ω(A : B) - I_Ω(A' : B')| ≤
  S_Ω(A ∆ A') + S_Ω((A ∆ A') \ B) + S_Ω(B ∆ B') + S_Ω((B ∆ B') \ A')`. -/
theorem abs_mutualInformation_both_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      vonNeumannEntropy Ω (symmDiff A A') +
        vonNeumannEntropy Ω (symmDiff A A' \ B) +
        vonNeumannEntropy Ω (symmDiff B B') +
        vonNeumannEntropy Ω (symmDiff B B' \ A') := by
  have htri := abs_sub_le (mutualInformation Ω A B)
    (mutualInformation Ω A' B) (mutualInformation Ω A' B')
  have hA := abs_mutualInformation_region_sub_le Ω hΩ A A' B
  have hB := abs_mutualInformation_region_sub_right_le Ω hΩ A' B B'
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` cardinality bound for `mutualInformation`:**
`|I_Ω(A : B) - I_Ω(A' : B')| ≤ 2 * (|A ∆ A'| + |B ∆ B'|) * log q`. -/
theorem abs_mutualInformation_both_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L)) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      2 * ((symmDiff A A').card + (symmDiff B B').card) * Real.log q := by
  have htri := abs_sub_le (mutualInformation Ω A B)
    (mutualInformation Ω A' B) (mutualInformation Ω A' B')
  have hA := abs_mutualInformation_region_sub_le_card Ω hΩ A A' B
  have hB := abs_mutualInformation_region_sub_right_le_card Ω hΩ A' B B'
  linarith

/-- **Separate-box `properBox₂` single-boundary bound on simultaneous `mutualInformation`
perturbation:**
When `symmDiff A A'` lies in proper box `R₁ × S₁` and `symmDiff B B'` lies in proper box `R₂ × S₂`,
`|I_Ω(A : B) - I_Ω(A' : B')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B')`. -/
theorem abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂) :
    |mutualInformation Ω A B - mutualInformation Ω A' B'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
  have htri := abs_sub_le (mutualInformation Ω A B)
    (mutualInformation Ω A' B) (mutualInformation Ω A' B')
  have hA := abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hB : |mutualInformation Ω A' B - mutualInformation Ω A' B'| ≤
      (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
    rw [mutualInformation_comm Ω A' B, mutualInformation_comm Ω A' B']
    exact abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ B B' A' S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  linarith

/-- **Simultaneous two-slot `(A, B) → (A', B')` perturbation stability for
`conditionalMutualInformation` at fixed `C`:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C)| ≤
  S_Ω((A ∆ A') \ C) + S_Ω((A ∆ A') \ (B ∪ C)) +
    S_Ω((B ∆ B') \ C) + S_Ω((B ∆ B') \ (A' ∪ C))`. -/
theorem abs_conditionalMutualInformation_both_sub_le
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) +
        vonNeumannEntropy Ω (symmDiff B B' \ C) +
        vonNeumannEntropy Ω (symmDiff B B' \ (A' ∪ C)) := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B C) (conditionalMutualInformation Ω A' B' C)
  have hA := abs_conditionalMutualInformation_region_sub_le Ω hΩ A A' B C
  have hB := abs_conditionalMutualInformation_region_sub_right_le Ω hΩ A' B B' C
  linarith

/-- **Conditioner-screened cardinality bound on simultaneous `(A, B) → (A', B')` CMI perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C)| ≤ 2 * (|(A ∆ A') \ C| + |(B ∆ B') \ C|) * log q`. -/
theorem abs_conditionalMutualInformation_both_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C| ≤
      2 * ((symmDiff A A' \ C).card + (symmDiff B B' \ C).card) * Real.log q := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B C) (conditionalMutualInformation Ω A' B' C)
  have hA := abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ A A' B C
  have hB : |conditionalMutualInformation Ω A' B C - conditionalMutualInformation Ω A' B' C| ≤
      2 * (symmDiff B B' \ C).card * Real.log q := by
    rw [conditionalMutualInformation_comm Ω A' B C, conditionalMutualInformation_comm Ω A' B' C]
    exact abs_conditionalMutualInformation_region_sub_le_card_sdiff Ω hΩ B B' A' C
  linarith

/-- **Simultaneous three-slot `(A, B, C) → (A', B', C')` perturbation stability for
`conditionalMutualInformation`:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤
  S_Ω((A ∆ A') \ C) + S_Ω((A ∆ A') \ (B ∪ C)) +
    S_Ω((B ∆ B') \ C) + S_Ω((B ∆ B') \ (A' ∪ C)) +
    2 * ∑ x ∈ C ∆ C', S_Ω({x})`. -/
theorem abs_conditionalMutualInformation_three_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      vonNeumannEntropy Ω (symmDiff A A' \ C) +
        vonNeumannEntropy Ω (symmDiff A A' \ (B ∪ C)) +
        vonNeumannEntropy Ω (symmDiff B B' \ C) +
        vonNeumannEntropy Ω (symmDiff B B' \ (A' ∪ C)) +
        2 * ∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x} := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B' C) (conditionalMutualInformation Ω A' B' C')
  have hAB := abs_conditionalMutualInformation_both_sub_le Ω hΩ A A' B B' C
  have hC := abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton Ω hΩ A' B' C C'
  linarith

/-- **Conditioner-screened cardinality bound on simultaneous three-slot CMI perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤
  2 * (|(A ∆ A') \ C| + |(B ∆ B') \ C| + |C ∆ C'|) * log q`. -/
theorem abs_conditionalMutualInformation_three_sub_le_card_sdiff
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      2 * ((symmDiff A A' \ C).card + (symmDiff B B' \ C).card +
        (symmDiff C C').card) * Real.log q := by
  have htri := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B' C) (conditionalMutualInformation Ω A' B' C')
  have hAB := abs_conditionalMutualInformation_both_sub_le_card_sdiff Ω hΩ A A' B B' C
  have hC := abs_conditionalMutualInformation_conditioner_sub_le_card Ω hΩ A' B' C C'
  linarith

/-- **Uniform factor-`2` cardinality bound on simultaneous three-slot CMI perturbation:**
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_conditionalMutualInformation_three_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      2 * ((symmDiff A A').card + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q := by
  refine (abs_conditionalMutualInformation_three_sub_le_card_sdiff Ω hΩ A A' B B' C C').trans ?_
  have hcA : ((symmDiff A A' \ C).card : ℝ) ≤ (symmDiff A A').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff A A' \ C ⊆ symmDiff A A')
  have hcB : ((symmDiff B B' \ C).card : ℝ) ≤ (symmDiff B B').card := by
    exact_mod_cast Finset.card_le_card (Finset.sdiff_subset : symmDiff B B' \ C ⊆ symmDiff B B')
  have hlog : 0 ≤ Real.log q := Real.log_natCast_nonneg q
  have hm : ((symmDiff A A' \ C).card + (symmDiff B B' \ C).card + (symmDiff C C').card : ℝ) *
      Real.log q ≤
    ((symmDiff A A').card + (symmDiff B B').card + (symmDiff C C').card : ℝ) * Real.log q :=
    mul_le_mul_of_nonneg_right (by linarith) hlog
  linarith

/-- **Three-box `properBox₃` single-boundary bound on simultaneous three-slot CMI perturbation:**
When `(A ∆ A') \ C ⊆ R₁ × S₁`, `(B ∆ B') \ C ⊆ R₂ × S₂`, and `C ∆ C' ⊆ R₃ × S₃`,
`|I_Ω(A : B | C) - I_Ω(A' : B' | C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary ((A ∆ A') \ C) +
    (2 * min(|S₂|, |R₂|) * log q) * boundary ((B ∆ B') \ C) +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_conditionalMutualInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' \ C → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' \ C → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' \ C → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |conditionalMutualInformation Ω A B C - conditionalMutualInformation Ω A' B' C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A' \ C) +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B' \ C) +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have htri₁ := abs_sub_le (conditionalMutualInformation Ω A B C)
    (conditionalMutualInformation Ω A' B C) (conditionalMutualInformation Ω A' B' C')
  have htri₂ := abs_sub_le (conditionalMutualInformation Ω A' B C)
    (conditionalMutualInformation Ω A' B' C) (conditionalMutualInformation Ω A' B' C')
  have hA := abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B C S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hB : |conditionalMutualInformation Ω A' B C - conditionalMutualInformation Ω A' B' C| ≤
      (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B' \ C) := by
    rw [conditionalMutualInformation_comm Ω A' B C, conditionalMutualInformation_comm Ω A' B' C]
    exact abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ B B' A' C S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  have hC :=
    abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ A' B' C C' S₃ R₃ hproperS₃ hproperR₃ hS₃ hR₃
  linarith

/-- **Uniform factor-`2` singleton-entropy bound on simultaneous three-slot `tripartiteInformation`
perturbation:**
By permutation-conditioner duality on all three slots,
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤
  2 * (∑ x ∈ A ∆ A', S_Ω({x}) + ∑ x ∈ B ∆ B', S_Ω({x}) + ∑ x ∈ C ∆ C', S_Ω({x}))`. -/
theorem abs_tripartiteInformation_three_sub_le_sum_singleton
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      2 * ((∑ x ∈ symmDiff A A', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x}) +
        (∑ x ∈ symmDiff C C', vonNeumannEntropy Ω {x})) := by
  have htri₁ := abs_sub_le (tripartiteInformation Ω A B C)
    (tripartiteInformation Ω A' B C) (tripartiteInformation Ω A' B' C')
  have htri₂ := abs_sub_le (tripartiteInformation Ω A' B C)
    (tripartiteInformation Ω A' B' C) (tripartiteInformation Ω A' B' C')
  have hA := abs_tripartiteInformation_region_sub_le_sum_singleton Ω hΩ A A' B C
  have hB : |tripartiteInformation Ω A' B C - tripartiteInformation Ω A' B' C| ≤
      2 * ∑ x ∈ symmDiff B B', vonNeumannEntropy Ω {x} := by
    rw [tripartiteInformation_comm_left Ω A' B C, tripartiteInformation_comm_left Ω A' B' C]
    exact abs_tripartiteInformation_region_sub_le_sum_singleton Ω hΩ B B' A' C
  have hC := abs_tripartiteInformation_third_sub_le_sum_singleton Ω hΩ A' B' C C'
  linarith

/-- **Uniform factor-`2` cardinality bound on simultaneous three-slot `tripartiteInformation`
perturbation:**
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤ 2 * (|A ∆ A'| + |B ∆ B'| + |C ∆ C'|) * log q`. -/
theorem abs_tripartiteInformation_three_sub_le_card
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L)) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      2 * ((symmDiff A A').card + (symmDiff B B').card +
        (symmDiff C C').card) * Real.log q := by
  have htri₁ := abs_sub_le (tripartiteInformation Ω A B C)
    (tripartiteInformation Ω A' B C) (tripartiteInformation Ω A' B' C')
  have htri₂ := abs_sub_le (tripartiteInformation Ω A' B C)
    (tripartiteInformation Ω A' B' C) (tripartiteInformation Ω A' B' C')
  have hA := abs_tripartiteInformation_region_sub_le_two_card Ω hΩ A A' B C
  have hB : |tripartiteInformation Ω A' B C - tripartiteInformation Ω A' B' C| ≤
      2 * (symmDiff B B').card * Real.log q := by
    rw [tripartiteInformation_comm_left Ω A' B C, tripartiteInformation_comm_left Ω A' B' C]
    exact abs_tripartiteInformation_region_sub_le_two_card Ω hΩ B B' A' C
  have hC := abs_tripartiteInformation_third_sub_le_card Ω hΩ A' B' C C'
  linarith

/-- **Three-box `properBox₃` single-boundary bound on simultaneous three-slot
`tripartiteInformation` perturbation:**
When `A ∆ A' ⊆ R₁ × S₁`, `B ∆ B' ⊆ R₂ × S₂`, and `C ∆ C' ⊆ R₃ × S₃`, every slot carries the
improved geometric factor `2`:
`|I₃(A : B : C) - I₃(A' : B' : C')| ≤
  (2 * min(|S₁|, |R₁|) * log q) * boundary (A ∆ A') +
    (2 * min(|S₂|, |R₂|) * log q) * boundary (B ∆ B') +
    (2 * min(|S₃|, |R₃|) * log q) * boundary (C ∆ C')`. -/
theorem abs_tripartiteInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
    {q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A A' B B' C C' : Finset (Vertex L))
    (S₁ R₁ S₂ R₂ S₃ R₃ : Finset (Fin L))
    (hproperS₁ : ∃ j₀ : Fin L, j₀ ∉ S₁) (hproperR₁ : ∃ i₀ : Fin L, i₀ ∉ R₁)
    (hS₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → j ∈ S₁)
    (hR₁ : ∀ i j : Fin L, (i, j) ∈ symmDiff A A' → i ∈ R₁)
    (hproperS₂ : ∃ j₀ : Fin L, j₀ ∉ S₂) (hproperR₂ : ∃ i₀ : Fin L, i₀ ∉ R₂)
    (hS₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → j ∈ S₂)
    (hR₂ : ∀ i j : Fin L, (i, j) ∈ symmDiff B B' → i ∈ R₂)
    (hproperS₃ : ∃ j₀ : Fin L, j₀ ∉ S₃) (hproperR₃ : ∃ i₀ : Fin L, i₀ ∉ R₃)
    (hS₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → j ∈ S₃)
    (hR₃ : ∀ i j : Fin L, (i, j) ∈ symmDiff C C' → i ∈ R₃) :
    |tripartiteInformation Ω A B C - tripartiteInformation Ω A' B' C'| ≤
      (2 * min (S₁.card : ℝ) (R₁.card : ℝ) * Real.log q) * boundary (symmDiff A A') +
        (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') +
        (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
  have htri₁ := abs_sub_le (tripartiteInformation Ω A B C)
    (tripartiteInformation Ω A' B C) (tripartiteInformation Ω A' B' C')
  have htri₂ := abs_sub_le (tripartiteInformation Ω A' B C)
    (tripartiteInformation Ω A' B' C) (tripartiteInformation Ω A' B' C')
  have hA := abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
    Ω hΩ A A' B C S₁ R₁ hproperS₁ hproperR₁ hS₁ hR₁
  have hB : |tripartiteInformation Ω A' B C - tripartiteInformation Ω A' B' C| ≤
      (2 * min (S₂.card : ℝ) (R₂.card : ℝ) * Real.log q) * boundary (symmDiff B B') := by
    rw [tripartiteInformation_comm_left Ω A' B C, tripartiteInformation_comm_left Ω A' B' C]
    exact abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ B B' A' C S₂ R₂ hproperS₂ hproperR₂ hS₂ hR₂
  have hC : |tripartiteInformation Ω A' B' C - tripartiteInformation Ω A' B' C'| ≤
      (2 * min (S₃.card : ℝ) (R₃.card : ℝ) * Real.log q) * boundary (symmDiff C C') := by
    rw [abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub]
    exact abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
      Ω hΩ A' B' C C' S₃ R₃ hproperS₃ hproperR₃ hS₃ hR₃
  linarith

/-! ## Tests and controls -/

/-- Tightness at `L = 2`: the full row `{(0, 0), (0, 1)}` has boundary `2` and
`2 * min 2 2 = 4 = 2²`, so the constant `2` cannot be raised. -/
theorem isoperimetry_equality_two_by_two :
    boundary ({(0, 0), (0, 1)} : Finset (Vertex 2)) = 2 ∧
      (2 * min ({(0, 0), (0, 1)} : Finset (Vertex 2)).card
        ({(0, 0), (0, 1)} : Finset (Vertex 2))ᶜ.card : ℝ) =
        boundary ({(0, 0), (0, 1)} : Finset (Vertex 2)) ^ 2 := by
  have hb : boundary ({(0, 0), (0, 1)} : Finset (Vertex 2)) = 2 := by
    norm_num [boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent,
      Fintype.sum_prod_type, Fin.sum_univ_two]; norm_cast
  refine ⟨hb, ?_⟩
  rw [hb]
  have h1 : ({(0, 0), (0, 1)} : Finset (Vertex 2)).card = 2 := by decide
  have h2 : ({(0, 0), (0, 1)} : Finset (Vertex 2))ᶜ.card = 2 := by decide
  rw [h1, h2]
  norm_num

-- The law applies to the Bell-pair grid state at `{(0, 1)}` (entropy `log 2`, boundary `2`).
example : vonNeumannEntropy bellGridState ({(0, 1)} : Finset (Vertex 2)) ≤
    (Real.log (2 : ℕ) / 2) * boundary ({(0, 1)} : Finset (Vertex 2)) ^ 2 :=
  vonNeumannEntropy_le_half_log_boundary_sq bellGridState bellGridState_norm _

example : vonNeumannEntropy bellGridState (∅ : Finset (Vertex 2)) = 0 :=
  vonNeumannEntropy_eq_zero_of_boundary_eq_zero bellGridState bellGridState_norm
    (by simp [boundary, Targets.HolographicEntropyCone.cut_empty])

example : boundary (({(0, 0)} : Finset (Vertex 2)) ∪ {(0, 1)}) ≤
    boundary ({(0, 0)} : Finset (Vertex 2)) + boundary ({(0, 1)} : Finset (Vertex 2)) :=
  boundary_union_le _ _

example : boundary (symmDiff ({(0, 0)} : Finset (Vertex 2)) {(0, 1)}) ≤
    boundary ({(0, 0)} : Finset (Vertex 2)) + boundary ({(0, 1)} : Finset (Vertex 2)) :=
  boundary_symmDiff_le _ _

example : |boundary ({(0, 0)} : Finset (Vertex 2)) - boundary ({(0, 1)} : Finset (Vertex 2))| ≤
    boundary (symmDiff ({(0, 0)} : Finset (Vertex 2)) {(0, 1)}) :=
  abs_boundary_sub_boundary_le_boundary_symmDiff _ _

example : boundary (symmDiff ({(0, 0)} : Finset (Vertex 2)) {(1, 1)}) ≤
    boundary (symmDiff ({(0, 0)} : Finset (Vertex 2)) {(0, 1)}) +
      boundary (symmDiff ({(0, 1)} : Finset (Vertex 2)) {(1, 1)}) :=
  boundary_symmDiff_triangle _ _ _

example : |boundary (symmDiff ({(0, 0)} : Finset (Vertex 2)) {(1, 1)}) -
      boundary (symmDiff ({(0, 1)} : Finset (Vertex 2)) {(1, 1)})| ≤
    boundary (symmDiff ({(0, 0)} : Finset (Vertex 2)) {(0, 1)}) :=
  abs_boundary_symmDiff_sub_boundary_symmDiff_le _ _ _

example : vonNeumannEntropy bellGridState ({(0, 1)} : Finset (Vertex 2)) ≤
    (Real.log (2 : ℕ) / 2) *
      (boundary ({(0, 0)} : Finset (Vertex 2)) +
        boundary (symmDiff ({(0, 1)} : Finset (Vertex 2)) {(0, 0)})) ^ 2 :=
  vonNeumannEntropy_le_half_log_add_boundary_symmDiff_sq bellGridState bellGridState_norm _ _

example : mutualInformation bellGridState ({(0, 1)} : Finset (Vertex 2))
    ({(0, 1)} : Finset (Vertex 2))ᶜ =
    2 * vonNeumannEntropy bellGridState ({(0, 1)} : Finset (Vertex 2)) :=
  mutualInformation_compl_right bellGridState bellGridState_norm _

example : mutualInformation bellGridState ({(0, 0)} : Finset (Vertex 2))
    ({(0, 1)} : Finset (Vertex 2)) ≤
    (Real.log (2 : ℕ) / 2) *
      (boundary ({(0, 0)} : Finset (Vertex 2)) ^ 2 +
        boundary ({(0, 1)} : Finset (Vertex 2)) ^ 2) :=
  mutualInformation_le_half_log_add_boundary_sq bellGridState bellGridState_norm _ _

example : |conditionalEntropy bellGridState ({(0, 0)} : Finset (Vertex 2))
    ({(0, 1)} : Finset (Vertex 2))| ≤
    (Real.log (2 : ℕ) / 2) *
      (boundary ({(0, 0)} : Finset (Vertex 2)) +
        boundary ({(0, 1)} : Finset (Vertex 2))) ^ 2 :=
  abs_conditionalEntropy_le_half_log_add_boundary_sq bellGridState bellGridState_norm _ _

example : tripartiteInformation bellGridState ({(0, 0)} : Finset (Vertex 2))
    ({(0, 1)} : Finset (Vertex 2))
    (({(0, 0)} : Finset (Vertex 2)) ∪ {(0, 1)})ᶜ = 0 :=
  tripartiteInformation_compl_union_eq_zero bellGridState bellGridState_norm (by decide)

example : (4 * ({(0, 1)} : Finset (Vertex 2)).card : ℝ) ≤
    boundary ({(0, 1)} : Finset (Vertex 2)) ^ 2 :=
  four_mul_card_le_boundary_sq_of_noFullLine ({(0, 1)} : Finset (Vertex 2))
    (by decide) (by decide)

example : vonNeumannEntropy bellGridState ({(0, 1)} : Finset (Vertex 2)) ≤
    (Real.log (2 : ℕ) / 4) * boundary ({(0, 1)} : Finset (Vertex 2)) ^ 2 :=
  vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine
    bellGridState bellGridState_norm ({(0, 1)} : Finset (Vertex 2))
    (by decide) (by decide)

-- PROBE 1 (verbatim)
set_option linter.style.longLine false in
example (L q : ℕ) (c : Configuration L q) (C : ℝ) (hC : 0 < C) : IsGridHamiltonian 1 (productOnsite c) (fun _ => 0) ∧ UniqueGround (Hamiltonian (productOnsite c) (fun _ => 0)) (productGround c) 0 ∧ FullSystemGap (Hamiltonian (productOnsite c) (fun _ => 0)) (productGround c) 0 1 ∧ ∀ A : Finset (Vertex L), vonNeumannEntropy (productGround c) A ≤ C * boundary A := ⟨productHamiltonian_isGrid c, productHamiltonian_uniqueGround c, productHamiltonian_gap c, fun A => by rw [vonNeumannEntropy_productGround]; exact mul_nonneg hC.le (Targets.HolographicEntropyCone.cut_nonneg _ _)⟩

-- PROBE 2 (verbatim)
set_option linter.style.longLine false in
example (L q : ℕ) (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) (C : ℝ) : vonNeumannEntropy Ω ∅ ≤ C * boundary (∅ : Finset (Vertex L)) ∧ vonNeumannEntropy Ω Finset.univ ≤ C * boundary (Finset.univ : Finset (Vertex L)) ∧ vonNeumannEntropy Ω Aᶜ = vonNeumannEntropy Ω A := by refine ⟨?_, ?_, vonNeumannEntropy_compl Ω hΩ A⟩ <;> [simp [vonNeumannEntropy_empty Ω hΩ, boundary, Targets.HolographicEntropyCone.cut_empty]; simp [vonNeumannEntropy_univ Ω hΩ, boundary, Targets.HolographicEntropyCone.cut]]

-- PROBE 3 (verbatim)
set_option linter.style.longLine false in
example (C : ℝ) (h : ∀ (hv : Vertex 2 → Operator 2 2) (he : Edge 2 → Operator 2 2) (Ω : State 2 2) (E₀ : ℝ), IsGridHamiltonian 2 hv he → UniqueGround (Hamiltonian hv he) Ω E₀ → FullSystemGap (Hamiltonian hv he) Ω E₀ 1 → ∀ A : Finset (Vertex 2), vonNeumannEntropy Ω A ≤ C * boundary A) : Real.log 2 ≤ C * boundary ({(0, 1)} : Finset (Vertex 2)) := by have hg := bellGrid_ground_gap; have hA := h bellOnsite bellInteraction bellGridState 0 hg.1 hg.2.1 hg.2.2 {(0, 1)}; rwa [bellGridState_entropy] at hA

-- PROBE 3 companion (verbatim)
set_option linter.style.longLine false in
example : boundary ({(0, 1)} : Finset (Vertex 2)) = 2 := by norm_num [boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent, Fintype.sum_prod_type, Fin.sum_univ_two]; norm_cast

-- The 2 × 2 grid `UniformAreaLaw` body at q = 2, J = 2, Δ = 1 forces C ≥ log 2 / 2.
set_option linter.style.longLine false in
example (C : ℝ) (h : ∀ (hv : Vertex 2 → Operator 2 2) (he : Edge 2 → Operator 2 2) (Ω : State 2 2) (E₀ : ℝ), IsGridHamiltonian 2 hv he → UniqueGround (Hamiltonian hv he) Ω E₀ → FullSystemGap (Hamiltonian hv he) Ω E₀ 1 → ∀ A : Finset (Vertex 2), vonNeumannEntropy Ω A ≤ C * boundary A) : Real.log 2 / 2 ≤ C := by
  have hg := bellGrid_ground_gap
  have hA := h bellOnsite bellInteraction bellGridState 0 hg.1 hg.2.1 hg.2.2 {(0, 1)}
  have hb : boundary ({(0, 1)} : Finset (Vertex 2)) = 2 := by
    norm_num [boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent, Fintype.sum_prod_type, Fin.sum_univ_two]; norm_cast
  rw [bellGridState_entropy, hb] at hA
  linarith

-- Strict narrow-box mixed `properBox`-left / `everyLine`-right 4-partition CMI witness at `L = 2`:
-- `S = R = {0}` has `min |S| |R| = 1 < 2`, `f 0 = {(0, 0)} ⊆ R × S`, and
-- `g 0 = {(0, 1), (1, 0), (1, 1)}` meets every row and column with `(g 0)ᶜ = {(0, 0)} ⊆ R × S`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))))ᶜ| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))) :=
  abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
    bellGridState bellGridState_norm (by decide) ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide) (l₀ := 0) (by decide)
    (by decide) (by decide) (by decide) (by decide)

-- Hypothesis-free left-family narrow-box 4-partition CMI witness at `L = 2`:
-- Disjointness + `(g 0)ᶜ = {(0, 0)} ⊆ {0} × {0}` automatically supplies `hfS` and `hfR`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))))ᶜ| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))) :=
  abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
    bellGridState bellGridState_norm (by decide) ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (l₀ := 0) (by decide)
    (by decide) (by decide) (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {1}`) opposite-corner dual-`properBox`
-- 4-partition CMI witness at `L = 2`: `R₁ ∪ R₂ = S₁ ∪ S₂ = univ`, yet each family achieves its
-- own strict `min |Sᵢ| |Rᵢ| = 1 < 2` slope.
example :
    conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2)))))ᶜ ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 1)} : Finset (Vertex 2)) :=
  condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
    bellGridState bellGridState_norm (by decide)
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {1} × {1}`, `R₂ × S₂ = {0} × {0}`) mixed `properBox`-left /
-- `everyLine`-right two-sided MI witness at `L = 2`: `f 0 = {(1, 1)} ⊆ {1} × {1}` and
-- `g 0 = {(0, 1), (1, 0), (1, 1)}` has `(g 0)ᶜ = {(0, 0)} ⊆ {0} × {0}`.
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))| ≤
      (max
          (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 1)} : Finset (Vertex 2)) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {1}`) symmetric `everyLine`-left /
-- `properBox`-right two-sided MI witness at `L = 2`: `f 0 = {(0, 1), (1, 0), (1, 1)}` has
-- `(f 0)ᶜ = {(0, 0)} ⊆ {0} × {0}` and `g 0 = {(1, 1)} ⊆ {1} × {1}`.
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 1)} : Finset (Vertex 2))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

-- Separate-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {1}`) `everyLine`-left /
-- `properBox`-right three-family complementary-union CMI witness at `L = 2`:
-- `f 0 = {(0, 1), (1, 0), (1, 1)}` (`(f 0)ᶜ = {(0, 0)} ⊆ {0} × {0}`) and `g 0 = h 0 = ∅ ⊆ {1} × {1}`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))))
        ((({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)))) ∪
          ((({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2)))) ∪
            (({0} : Finset (Fin 1)).biUnion (fun _ => (∅ : Finset (Vertex 2))))))ᶜ| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 1), (1, 0), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)), boundary (∅ : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)), boundary (∅ : Finset (Vertex 2))) :=
  abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
    bellGridState bellGridState_norm (by decide)
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨0, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide) (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- `properBox`-left / dual-`everyLine`-right two-sided union MI witness at `L = 2`:
-- `f 0 = {(0, 0)} ⊆ {0} × {0}`, `g 0 = {(0, 0), (0, 1), (1, 1)}` (`(g 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- and `h 0 = {(0, 0), (1, 0), (1, 1)}` (`(h 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion
            (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))))| ≤
      (max (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min
            (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
            (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      (min
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        (∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
          ∑ _ ∈ ({0} : Finset (Fin 1)),
            boundary ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2))) :=
  abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    (m₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {1} × {0}`, `R₂ × S₂ = {0} × {1}`, `R₃ × S₃ = {0} × {0}`)
-- dual-`everyLine` / `properBox`-conditioner two-sided general CMI witness at `L = 2`:
-- `f 0 = {(0, 0), (0, 1), (1, 1)}` (`(f 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- `g 0 = {(0, 0), (1, 0), (1, 1)}` (`(g 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`),
-- and `h 0 = {(0, 0)} ⊆ {0} × {0}`.
example :
    |conditionalMutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0)} : Finset (Vertex 2))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) +
            min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))
          (min
              (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
              (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) +
            min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) :=
  abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {1} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- `everyLine`-left / disjoint dual-`properBox`-right two-sided union MI witness at `L = 2`:
-- `f 0 = {(0, 0), (0, 1), (1, 1)}` (`(f 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- `g 0 = {(1, 0)} ⊆ {1} × {0}`, and `h 0 = {(0, 1)} ⊆ {0} × {1}` (`Disjoint (g 0) (h 0)`),
-- where `g 0 ∪ h 0 = {(1, 0), (0, 1)}` spans all rows and columns (no single proper box contains it).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2))))
        ((({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 0)} : Finset (Vertex 2)))) ∪
          (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2)))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 0)} : Finset (Vertex 2)) +
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
          (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    (by decide)
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    (k₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Three-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- `properBox`-left / dual-`everyLine`-middle-and-right two-sided tripartite-information witness at `L = 2`:
-- `f 0 = {(0, 0)} ⊆ {0} × {0}`, `g 0 = {(0, 0), (0, 1), (1, 1)}` (`(g 0)ᶜ = {(1, 0)} ⊆ {1} × {0}`),
-- and `h 0 = {(0, 0), (1, 0), (1, 1)}` (`(h 0)ᶜ = {(0, 1)} ⊆ {0} × {1}`).
example :
    |tripartiteInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion
          (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2))))| ≤
      (max
          (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) +
            min
              (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
              (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)))
          (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) +
            min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ)) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      ((min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) +
          min
            (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
            (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)) +
      ((min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) +
          min
            (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ))
            (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ))) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)),
          boundary ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)) :=
  abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (0, 1), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0), (1, 0), (1, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    (l₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)
    (m₀ := 0) (by decide) (by decide) (by decide) (by decide) (by decide)

-- Unrestricted overlap intersection-entropy bound (`S_Ω(A ∩ B) ≤ I_Ω(A : B)`) on `bellGridState`
-- at `L = 2` for overlapping two-vertex regions `A = {(0, 0), (0, 1)}` and `B = {(0, 1), (1, 1)}`
-- sharing vertex `(0, 1)`.
example :
    vonNeumannEntropy bellGridState
        (({(0, 0), (0, 1)} : Finset (Vertex 2)) ∩ ({(0, 1), (1, 1)} : Finset (Vertex 2))) ≤
      mutualInformation bellGridState
        ({(0, 0), (0, 1)} : Finset (Vertex 2))
        ({(0, 1), (1, 1)} : Finset (Vertex 2)) :=
  vonNeumannEntropy_inter_le_mutualInformation
    bellGridState bellGridState_norm
    ({(0, 0), (0, 1)} : Finset (Vertex 2))
    ({(0, 1), (1, 1)} : Finset (Vertex 2))

-- Unrestricted three-box (`R₁ × S₁ = {0} × {0}`, `R₂ × S₂ = {1} × {0}`, `R₃ × S₃ = {0} × {1}`)
-- triple-`properBox` (`properBox₃`) surcharge-free two-sided union mutual-information witness
-- at `L = 2` with ZERO disjointness hypotheses (`f 0 = {(0, 0)}`, `g 0 = {(1, 0)}`, `h 0 = {(0, 1)}`).
example :
    |mutualInformation bellGridState
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 0)} : Finset (Vertex 2))))
        (({0} : Finset (Fin 1)).biUnion (fun _ => ({(1, 0)} : Finset (Vertex 2))) ∪
          ({0} : Finset (Fin 1)).biUnion (fun _ => ({(0, 1)} : Finset (Vertex 2))))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 0)} : Finset (Vertex 2)) +
      (min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(1, 0)} : Finset (Vertex 2)) +
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        ∑ _ ∈ ({0} : Finset (Fin 1)), boundary ({(0, 1)} : Finset (Vertex 2)) :=
  abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
    bellGridState bellGridState_norm
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(1, 0)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 1)) (fun _ => ({(0, 1)} : Finset (Vertex 2)))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Proper-box (`R × S = {0} × {1}`) mutual-information region-perturbation witness at `L = 2`
-- on `bellGridState` with overlapping conditioner `B = {(0, 0), (0, 1)}` (`A = ∅`, `A' = {(0, 1)}`,
-- `symmDiff A A' = {(0, 1)} ⊆ {0} × {1}`, `symmDiff A A' \ B = ∅`).
example :
    |mutualInformation bellGridState
        (∅ : Finset (Vertex 2)) ({(0, 0), (0, 1)} : Finset (Vertex 2)) -
      mutualInformation bellGridState
        ({(0, 1)} : Finset (Vertex 2)) ({(0, 0), (0, 1)} : Finset (Vertex 2))| ≤
      (min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
          boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)) \
            ({(0, 0), (0, 1)} : Finset (Vertex 2)))) :=
  abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    bellGridState bellGridState_norm
    (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)) ({(0, 0), (0, 1)} : Finset (Vertex 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Conditioner-screened proper-box (`R × S = {0} × {0}`) CMI region-perturbation witness at `L = 2`
-- on `bellGridState`: `A = ∅`, `A' = {(0, 0), (1, 1)}`, `B = {(0, 1)}`, `C = {(1, 1)}` where
-- `symmDiff A A' = {(0, 0), (1, 1)}` spans both rows and columns, yet `symmDiff A A' \ C = {(0, 0)} ⊆ {0} × {0}`.
example :
    |conditionalMutualInformation bellGridState
        (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2)) ({(1, 1)} : Finset (Vertex 2)) -
      conditionalMutualInformation bellGridState
        ({(0, 0), (1, 1)} : Finset (Vertex 2))
        ({(0, 1)} : Finset (Vertex 2))
        ({(1, 1)} : Finset (Vertex 2))| ≤
      (min (({0} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        (boundary
            (symmDiff (∅ : Finset (Vertex 2)) ({(0, 0), (1, 1)} : Finset (Vertex 2)) \
              ({(1, 1)} : Finset (Vertex 2))) +
          boundary
            (symmDiff (∅ : Finset (Vertex 2)) ({(0, 0), (1, 1)} : Finset (Vertex 2)) \
              (({(0, 1)} : Finset (Vertex 2)) ∪ ({(1, 1)} : Finset (Vertex 2))))) :=
  abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
    bellGridState bellGridState_norm
    (∅ : Finset (Vertex 2)) ({(0, 0), (1, 1)} : Finset (Vertex 2))
    ({(0, 1)} : Finset (Vertex 2)) ({(1, 1)} : Finset (Vertex 2))
    ({0} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ⟨1, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)

-- Conditioner-slot CMI and permutation-conditioner tripartite-information proper-box
-- (`R × S = {0} × {1}`) witness at `L = 2` on `bellGridState` (`A = {(0, 1)}`, `B = Aᶜ`, `C = ∅`,
-- `C' = A`, `symmDiff C C' = {(0, 1)} ⊆ {0} × {1}`): the cardinality bound
-- `2 * |C ∆ C'| * log 2 = 2 log 2` is attained, while the `properBox` boundary bound has LHS
-- `2 log 2` and RHS `4 log 2`.
example :
    let A : Finset (Vertex 2) := {(0, 1)}
    |tripartiteInformation bellGridState A Aᶜ ∅ - tripartiteInformation bellGridState A Aᶜ A| =
        |conditionalMutualInformation bellGridState A Aᶜ ∅ -
          conditionalMutualInformation bellGridState A Aᶜ A| ∧
      |conditionalMutualInformation bellGridState A Aᶜ ∅ -
          conditionalMutualInformation bellGridState A Aᶜ A| ≤
        (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
            Real.log (2 : ℕ)) *
          boundary (symmDiff (∅ : Finset (Vertex 2)) A) :=
  ⟨abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
      bellGridState ({(0, 1)} : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ ∅ {(0, 1)},
    abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
      bellGridState bellGridState_norm
      ({(0, 1)} : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ
      (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
      ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
      ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)⟩

-- Simultaneous two-slot `properBox₂` mutual-information perturbation witness at `L = 2` on
-- `bellGridState`: `A = ∅`, `A' = {(0, 1)}` (`symmDiff A A' = {(0, 1)} ⊆ {0} × {1}`) and
-- `B = ∅`, `B' = {(1, 0)}` (`symmDiff B B' = {(1, 0)} ⊆ {1} × {0}`).
example :
    |mutualInformation bellGridState (∅ : Finset (Vertex 2)) (∅ : Finset (Vertex 2)) -
      mutualInformation bellGridState
        ({(0, 1)} : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))| ≤
      (2 * min (({1} : Finset (Fin 2)).card : ℝ) (({0} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))) +
      (2 * min (({0} : Finset (Fin 2)).card : ℝ) (({1} : Finset (Fin 2)).card : ℝ) *
          Real.log (2 : ℕ)) *
        boundary (symmDiff (∅ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))) :=
  abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
    bellGridState bellGridState_norm
    (∅ : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))
    (∅ : Finset (Vertex 2)) ({(1, 0)} : Finset (Vertex 2))
    ({1} : Finset (Fin 2)) ({0} : Finset (Fin 2))
    ({0} : Finset (Fin 2)) ({1} : Finset (Fin 2))
    ⟨0, by decide⟩ ⟨1, by decide⟩ (by decide) (by decide)
    ⟨1, by decide⟩ ⟨0, by decide⟩ (by decide) (by decide)

#check @zeroHamiltonian_gap_control
#check vonNeumannEntropy_le_half_log_boundary_sq
#check eq_empty_or_eq_univ_of_boundary_eq_zero
#check vonNeumannEntropy_le_linear_boundary_of_boundary_le
#check boundary_submodular
#check boundary_biUnion_le
#check vonNeumannEntropy_biUnion_le_half_log_sum_boundary_sq
#check boundary_sdiff_add_boundary_sdiff_le
#check boundary_sdiff_le
#check boundary_symmDiff_le
#check boundary_le_add_boundary_symmDiff
#check abs_boundary_sub_boundary_le_boundary_symmDiff
#check vonNeumannEntropy_inter_le_half_log_add_boundary_sq
#check vonNeumannEntropy_sdiff_le_half_log_add_boundary_sq
#check vonNeumannEntropy_symmDiff_le_half_log_add_boundary_sq
#check symmDiff_compl_compl
#check symmDiff_compl_left
#check symmDiff_compl_right
#check boundary_symmDiff_compl_compl
#check boundary_symmDiff_compl_left
#check boundary_symmDiff_compl_right
#check boundary_symmDiff_self
#check boundary_symmDiff_comm
#check boundary_symmDiff_triangle
#check eq_or_eq_compl_of_boundary_symmDiff_eq_zero
#check vonNeumannEntropy_eq_of_boundary_symmDiff_eq_zero
#check vonNeumannEntropy_le_half_log_add_boundary_symmDiff_sq
#check symmDiff_symmDiff_cancel_left
#check symmDiff_symmDiff_cancel_right
#check symmDiff_assoc
#check symmDiff_symmDiff_right
#check symmDiff_symmDiff_left
#check boundary_symmDiff_symmDiff_right
#check boundary_symmDiff_symmDiff_left
#check abs_boundary_symmDiff_sub_boundary_symmDiff_le
#check abs_boundary_symmDiff_sub_boundary_symmDiff_le_add
#check boundary_eq_of_boundary_symmDiff_eq_zero
#check vonNeumannEntropy_le_linear_boundary_of_boundary_symmDiff_le
#check vonNeumannEntropy_le_linear_boundary_of_boundary_symmDiff_eq_zero
#check mutualInformation
#check mutualInformation_comm
#check mutualInformation_compl_right
#check mutualInformation_le_half_log_add_boundary_sq
#check mutualInformation_eq_of_boundary_symmDiff_eq_zero
#check mutualInformation_le_linear_boundary_of_boundary_le
#check conditionalEntropy
#check conditionalEntropy_add_mutualInformation
#check conditionalEntropy_compl_right
#check conditionalEntropy_chain_rule
#check abs_conditionalEntropy_le_half_log_add_boundary_sq
#check conditionalMutualInformation
#check tripartiteInformation
#check tripartiteInformation_compl_union_eq_zero
#check abs_conditionalMutualInformation_le_half_log_boundary_sq
#check four_mul_card_le_boundary_sq_of_noFullLine
#check vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine
#check card_le_card_rowsCrossing_mul_colSupport_of_noFullRow
#check card_le_colSupport_mul_boundary_of_noFullRow
#check vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow
#check card_le_rowSupport_mul_card_colsCrossing_of_noFullCol
#check card_le_rowSupport_mul_boundary_of_noFullCol
#check vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol
#check four_mul_card_compl_le_boundary_sq_of_everyLine
#check vonNeumannEntropy_le_quarter_log_boundary_sq_of_everyLine
#check four_mul_min_card_le_boundary_sq_of_noFullLine_or_everyLine
#check vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine_or_everyLine
#check mutualInformation_le_quarter_log_add_boundary_sq_of_noFullLine
#check mutualInformation_compl_right_le_half_log_boundary_sq_of_noFullLine
#check mutualInformation_compl_right_le_two_colSupport_mul_log_boundary_of_noFullRow
#check mutualInformation_compl_right_le_two_rowSupport_mul_log_boundary_of_noFullCol
#check mutualInformation_le_quarter_log_add_boundary_sq_of_everyLine
#check mutualInformation_le_quarter_log_add_boundary_sq_of_noFullLine_or_everyLine
#check mutualInformation_compl_right_le_half_log_boundary_sq_of_everyLine
#check mutualInformation_compl_right_le_half_log_boundary_sq_of_noFullLine_or_everyLine
#check card_compl_le_colSupport_mul_boundary_of_everyRow
#check vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
#check card_compl_le_rowSupport_mul_boundary_of_everyCol
#check vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol
#check mutualInformation_compl_right_le_two_colSupport_compl_log_boundary_of_everyRow
#check mutualInformation_compl_right_le_two_rowSupport_compl_log_boundary_of_everyCol
#check min_card_le_colSupport_mul_boundary_of_noFullRow_or_everyRow
#check vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow
#check mutualInformation_compl_right_le_two_colSupport_log_bdry_of_noFullRow_or_everyRow
#check min_card_le_rowSupport_mul_boundary_of_noFullCol_or_everyCol
#check vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol
#check mutualInformation_compl_right_le_two_rowSupport_log_bdry_of_noFullCol_or_everyCol
#check mutualInformation_le_colSupport_mul_log_add_boundary_of_noFullRow
#check mutualInformation_le_rowSupport_mul_log_add_boundary_of_noFullCol
#check mutualInformation_le_colSupport_compl_mul_log_add_boundary_of_everyRow
#check mutualInformation_le_rowSupport_compl_mul_log_add_boundary_of_everyCol
#check mutualInformation_le_colSupport_mul_log_add_bdry_of_noFullRow_or_everyRow
#check mutualInformation_le_rowSupport_mul_log_add_bdry_of_noFullCol_or_everyCol
#check mutualInformation_le_add_colSupport_mul_log_bdry_of_noFullRow_or_everyRow
#check mutualInformation_le_add_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol
#check abs_condEntropy_compl_right_le_colSupport_log_bdry_of_noFullRow_or_everyRow
#check abs_condEntropy_compl_right_le_rowSupport_log_bdry_of_noFullCol_or_everyCol
#check neg_conditionalEntropy_le_colSupport_mul_log_bdry_of_noFullRow_or_everyRow
#check neg_conditionalEntropy_le_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol
#check vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
#check vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
#check abs_conditionalEntropy_le_colSupport_compl_mul_log_add_boundary_of_everyRow
#check abs_conditionalEntropy_le_rowSupport_compl_mul_log_add_boundary_of_everyCol
#check condMutualInfo_compl_union_le_add_colSupport_log_bdry_of_noFullRow_or_everyRow
#check condMutualInfo_compl_union_le_add_rowSupport_log_bdry_of_noFullCol_or_everyCol
#check card_le_colSupport_mul_boundary_of_properColStrip
#check card_le_rowSupport_mul_boundary_of_properRowStrip
#check vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
#check vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
#check vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
#check vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
#check abs_conditionalEntropy_le_colSupport_mul_log_add_bdry_of_properColStrip
#check abs_conditionalEntropy_le_rowSupport_mul_log_add_bdry_of_properRowStrip
#check abs_condMutualInfo_le_colSupport_mul_log_bdry_of_properColStrip
#check abs_condMutualInfo_le_rowSupport_mul_log_bdry_of_properRowStrip
#check abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond
#check abs_condMutualInfo_le_rowSupport_compl_log_bdry_of_everyCol_cond
#check neg_mutualInformation_le_vonNeumannEntropy_union
#check abs_mutualInformation_le_colSupport_mul_log_add_bdry_of_properColStrip
#check abs_mutualInformation_le_rowSupport_mul_log_add_bdry_of_properRowStrip
#check abs_mutualInformation_le_colSupport_compl_log_add_bdry_of_everyRow
#check abs_mutualInformation_le_rowSupport_compl_log_add_bdry_of_everyCol
#check abs_mutualInfo_union_right_le_colSupport_log_bdry_of_properColStrip
#check abs_mutualInfo_union_right_le_rowSupport_log_bdry_of_properRowStrip
#check tripartiteInfo_le_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond
#check tripartiteInfo_le_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond
#check abs_tripartiteInfo_le_colSupport_mul_log_bdry_of_properColStrip
#check abs_tripartiteInfo_le_rowSupport_mul_log_bdry_of_properRowStrip
#check abs_tripartiteInfo_le_colSupport_compl_log_bdry_of_everyRow
#check abs_tripartiteInfo_le_rowSupport_compl_log_bdry_of_everyCol
#check tripartiteInformation_le_add_vonNeumannEntropy_union
#check neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union
#check vonNeumannEntropy_union₃_le_colSupport_mul_log_add_bdry_of_properColStrip
#check vonNeumannEntropy_union₃_le_rowSupport_mul_log_add_bdry_of_properRowStrip
#check vonNeumannEntropy_union₃_le_colSupport_compl_log_add_bdry_of_everyRow_right
#check vonNeumannEntropy_union₃_le_rowSupport_compl_log_add_bdry_of_everyCol_right
#check tripartiteInfo_le_two_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond
#check tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond
#check abs_tripartiteInfo_le_two_colSupport_mul_log_bdry_of_properColStrip
#check abs_tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_properRowStrip
#check abs_tripartiteInfo_le_two_colSupport_compl_log_bdry_of_everyRow
#check abs_tripartiteInfo_le_two_rowSupport_compl_log_bdry_of_everyCol
#check card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
#check vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
#check vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
#check abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
#check abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
#check vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
#check abs_condMutualInfo_le_min_colSupport_rowSupport_log_bdry_of_properBox
#check abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox
#check vonNeumannEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
#check abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine_cond
#check abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
#check min_card_le_min_colSupport_rowSupport_mul_boundary_of_dichotomy
#check vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
#check mutualInfo_compl_right_le_two_min_colSupport_rowSupport_log_bdry_of_dichotomy
#check abs_condEntropy_compl_right_le_min_colSupport_rowSupport_log_bdry_of_dichotomy
#check neg_conditionalEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
#check mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_dichotomy
#check mutualInformation_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy
#check condMutualInfo_compl_union_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy
#check abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
#check abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox
#check tripartiteInfo_le_min_colSupport_rowSupport_log_bdry_of_everyLine_cond
#check tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_everyLine_cond
#check conditionalMutualInformation_le_add_vonNeumannEntropy_union
#check neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃
#check abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox
#check abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_union_edge_circuit_le_add_boundary
#check vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary
#check vonNeumannEntropy_union₃_edge_circuit_le_add_boundary
#check mutualInfo_compl_right_edge_circuit_le_boundary
#check abs_condEntropy_compl_right_edge_circuit_le_boundary
#check neg_conditionalEntropy_edge_circuit_le_boundary
#check abs_conditionalEntropy_edge_circuit_le_add_boundary
#check mutualInformation_edge_circuit_le_add_boundary
#check abs_mutualInformation_edge_circuit_le_add_boundary
#check abs_condMutualInfo_compl_union_edge_circuit_le_add_boundary
#check abs_condMutualInfo_edge_circuit_le_boundary
#check abs_tripartiteInfo_edge_circuit_le_add_boundary
#check vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy
#check abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_union_right_edge_circuit_le_add_boundary
#check mutualInfo_compl_right_edge_circuit_le_two_min_depth_dichotomy
#check abs_condEntropy_compl_right_edge_circuit_le_min_depth_dichotomy
#check neg_conditionalEntropy_edge_circuit_le_min_depth_dichotomy
#check mutualInformation_edge_circuit_le_min_depth_dichotomy
#check mutualInformation_edge_circuit_le_add_min_depth_dichotomy
#check condMutualInfo_compl_union_edge_circuit_le_add_min_depth_dichotomy
#check vonNeumannEntropy_union_edge_circuit_le_min_depth_properBox
#check abs_conditionalEntropy_edge_circuit_le_min_depth_properBox
#check abs_mutualInformation_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_union₃_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_union_right_edge_circuit_le_min_depth_properBox
#check abs_condMutualInfo_edge_circuit_le_symm_min_depth_properBox
#check abs_tripartiteInfo_edge_circuit_le_two_min_depth_properBox
#check vonNeumannEntropy_union_edge_circuit_le_min_depth_everyLine
#check abs_conditionalEntropy_edge_circuit_le_min_depth_everyLine
#check abs_mutualInformation_edge_circuit_le_min_depth_everyLine
#check vonNeumannEntropy_union₃_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_union_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_edge_circuit_le_symm_min_depth_everyLine
#check abs_tripartiteInfo_edge_circuit_le_two_min_depth_everyLine
#check vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
#check vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
#check vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
#check vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
#check vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
#check vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
#check vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
#check vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
#check abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
#check abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
#check vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
#check vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_properBox
#check abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine
#check abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
#check abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
#check abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_properBox
#check abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_everyLine
#check vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
#check vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
#check abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_properBox
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_everyLine
#check abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_everyLine
#check vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
#check vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_properBox
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
#check abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_everyLine
#check abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox_everyLine
#check mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
#check mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
#check mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary
#check mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
#check mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
#check abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
#check abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
#check abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary
#check abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_everyLine
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox_everyLine
#check abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox_everyLine
#check mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
#check mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
#check mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
#check mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
#check abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
#check mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
#check mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
#check mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_properBox
#check mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_everyLine
#check abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
#check abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
#check abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_properBox
#check abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
#check abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_everyLine
#check abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
#check abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_strip_everyLine
#check abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_min_depth_strip_everyLine
#check mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
#check condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
#check condMutualInfo_biUnion_compl_union_edge_circuit_le_add_min_depth_properBox
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox
#check mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
#check condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_properBox_everyLine
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine
#check abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine
#check mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
#check abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
#check condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox
#check abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_everyLine_properBox
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox
#check abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_everyLine_properBox
#check vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
#check vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
#check vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine₂
#check condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
#check neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
#check neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
#check abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
#check abs_condMutualInfo_biUnion₃_edge_circuit_le_max_min_depth_everyLine₂_properBox
#check tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check mutualInformation_nonneg_of_disjoint
#check abs_mutualInformation_eq_of_disjoint
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
#check abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_disjoint_properBox₂
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine₂
#check neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
#check neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
#check abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
#check abs_tripartiteInfo_biUnion₃_edge_circuit_le_max_min_depth_properBox_everyLine₂
#check vonNeumannEntropy_inter_le_mutualInformation
#check mutualInformation_nonneg
#check abs_mutualInformation_eq
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox_everyLine₂
#check vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
#check vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
#check mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
#check mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
#check abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
#check abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
#check condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃
#check condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
#check abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃
#check abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
#check mutualInformation_le_add_vonNeumannEntropy_sdiff_left
#check mutualInformation_le_add_vonNeumannEntropy_sdiff_right
#check abs_conditionalEntropy_region_sub_le
#check abs_conditionalEntropy_region_sub_le_card
#check abs_conditionalEntropy_region_sub_le_card_symmDiff
#check abs_conditionalEntropy_region_sub_le_vonNeumannEntropy_of_disjoint
#check abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_region_sub_edge_circuit_le_boundary
#check abs_conditionalEntropy_region_sub_edge_circuit_le_min_depth_properBox
#check abs_mutualInformation_region_sub_le
#check abs_mutualInformation_region_sub_le_card
#check abs_mutualInformation_region_sub_right_le
#check abs_mutualInformation_region_sub_right_le_card
#check abs_mutualInformation_region_sub_le_two_vonNeumannEntropy_of_disjoint
#check abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_mutualInformation_region_sub_edge_circuit_le_add_boundary
#check abs_mutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
#check abs_conditionalMutualInformation_region_sub_le
#check abs_conditionalMutualInformation_region_sub_right_le
#check abs_conditionalMutualInformation_region_sub_le_card_sdiff
#check abs_conditionalMutualInformation_region_sub_le_card
#check abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
#check abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
#check abs_tripartiteInformation_region_sub_le
#check abs_tripartiteInformation_region_sub_le_card
#check abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary
#check abs_tripartiteInformation_region_sub_edge_circuit_le_add_min_depth_properBox
#check abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_conditioner_sub_le
#check abs_conditionalEntropy_conditioner_sub_le_card_sdiff
#check abs_conditionalEntropy_conditioner_sub_le_card
#check abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary
#check abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_min_depth_properBox
#check abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton
#check abs_conditionalMutualInformation_conditioner_sub_le_card
#check abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
#check abs_tripartiteInformation_third_sub_le_sum_singleton
#check abs_tripartiteInformation_third_sub_le_card
#check abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub
#check abs_tripartiteInformation_region_sub_le_sum_singleton
#check abs_tripartiteInformation_region_sub_le_two_card
#check abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
#check abs_conditionalEntropy_both_sub_le
#check abs_conditionalEntropy_both_sub_le_card
#check abs_conditionalEntropy_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
#check abs_mutualInformation_both_sub_le
#check abs_mutualInformation_both_sub_le_card
#check abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
#check abs_conditionalMutualInformation_both_sub_le
#check abs_conditionalMutualInformation_both_sub_le_card_sdiff
#check abs_conditionalMutualInformation_three_sub_le_sum_singleton
#check abs_conditionalMutualInformation_three_sub_le_card_sdiff
#check abs_conditionalMutualInformation_three_sub_le_card
#check abs_conditionalMutualInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
#check abs_tripartiteInformation_three_sub_le_sum_singleton
#check abs_tripartiteInformation_three_sub_le_card
#check abs_tripartiteInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel exists_flip_aux
assert_pure_kernel exists_flip
assert_pure_kernel exists_rowEdge_crossing
assert_pure_kernel exists_colEdge_crossing
assert_pure_kernel exists_crossingEdge_of_mem_rowsCrossing
assert_pure_kernel exists_crossingEdge_of_mem_colsCrossing
assert_pure_kernel card_rowsCrossing_add_card_colsCrossing_le
assert_pure_kernel crosses_compl_iff
assert_pure_kernel card_crossingEdge_compl
assert_pure_kernel four_mul_card_le_crossing_sq_of_noFullLine
assert_pure_kernel le_card_crossingEdge_of_full_rows
assert_pure_kernel le_card_crossingEdge_of_full_cols
assert_pure_kernel two_mul_min_card_le_crossing_sq
assert_pure_kernel two_mul_min_card_le_boundary_sq
assert_pure_kernel vonNeumannEntropy_le_half_log_boundary_sq
assert_pure_kernel boundary_nonneg
assert_pure_kernel boundary_compl
assert_pure_kernel card_crossingEdge_eq_zero_iff
assert_pure_kernel min_card_eq_zero_of_boundary_eq_zero
assert_pure_kernel eq_empty_or_eq_univ_of_boundary_eq_zero
assert_pure_kernel vonNeumannEntropy_eq_zero_of_boundary_eq_zero
assert_pure_kernel vonNeumannEntropy_le_linear_boundary_of_boundary_le
assert_pure_kernel boundary_empty
assert_pure_kernel boundary_univ
assert_pure_kernel boundary_submodular
assert_pure_kernel boundary_union_le
assert_pure_kernel boundary_inter_le
assert_pure_kernel boundary_biUnion_le
assert_pure_kernel vonNeumannEntropy_union_le_half_log_add_boundary_sq
assert_pure_kernel vonNeumannEntropy_biUnion_le_half_log_sum_boundary_sq
assert_pure_kernel boundary_sdiff_add_boundary_sdiff_le
assert_pure_kernel boundary_sdiff_le
assert_pure_kernel boundary_symmDiff_le
assert_pure_kernel boundary_le_add_boundary_symmDiff
assert_pure_kernel abs_boundary_sub_boundary_le_boundary_symmDiff
assert_pure_kernel vonNeumannEntropy_inter_le_half_log_add_boundary_sq
assert_pure_kernel vonNeumannEntropy_sdiff_le_half_log_add_boundary_sq
assert_pure_kernel vonNeumannEntropy_symmDiff_le_half_log_add_boundary_sq
assert_pure_kernel symmDiff_compl_compl
assert_pure_kernel symmDiff_compl_left
assert_pure_kernel symmDiff_compl_right
assert_pure_kernel boundary_symmDiff_compl_compl
assert_pure_kernel boundary_symmDiff_compl_left
assert_pure_kernel boundary_symmDiff_compl_right
assert_pure_kernel boundary_symmDiff_self
assert_pure_kernel boundary_symmDiff_comm
assert_pure_kernel boundary_symmDiff_triangle
assert_pure_kernel eq_or_eq_compl_of_boundary_symmDiff_eq_zero
assert_pure_kernel vonNeumannEntropy_eq_of_boundary_symmDiff_eq_zero
assert_pure_kernel vonNeumannEntropy_le_half_log_add_boundary_symmDiff_sq
assert_pure_kernel symmDiff_symmDiff_cancel_left
assert_pure_kernel symmDiff_symmDiff_cancel_right
assert_pure_kernel symmDiff_assoc
assert_pure_kernel symmDiff_symmDiff_right
assert_pure_kernel symmDiff_symmDiff_left
assert_pure_kernel boundary_symmDiff_symmDiff_right
assert_pure_kernel boundary_symmDiff_symmDiff_left
assert_pure_kernel abs_boundary_symmDiff_sub_boundary_symmDiff_le
assert_pure_kernel abs_boundary_symmDiff_sub_boundary_symmDiff_le_add
assert_pure_kernel boundary_eq_of_boundary_symmDiff_eq_zero
assert_pure_kernel vonNeumannEntropy_le_linear_boundary_of_boundary_symmDiff_le
assert_pure_kernel vonNeumannEntropy_le_linear_boundary_of_boundary_symmDiff_eq_zero
assert_pure_kernel mutualInformation
assert_pure_kernel mutualInformation_comm
assert_pure_kernel mutualInformation_empty_left
assert_pure_kernel mutualInformation_empty_right
assert_pure_kernel mutualInformation_self
assert_pure_kernel mutualInformation_compl_right
assert_pure_kernel mutualInformation_compl_left
assert_pure_kernel mutualInformation_subset_right
assert_pure_kernel mutualInformation_subset_left
assert_pure_kernel mutualInformation_le_add_vonNeumannEntropy
assert_pure_kernel mutualInformation_le_half_log_add_boundary_sq
assert_pure_kernel mutualInformation_eq_of_boundary_symmDiff_eq_zero
assert_pure_kernel mutualInformation_le_linear_boundary_of_boundary_le
assert_pure_kernel conditionalEntropy
assert_pure_kernel conditionalEntropy_add_mutualInformation
assert_pure_kernel mutualInformation_eq_vonNeumannEntropy_sub_conditionalEntropy
assert_pure_kernel conditionalEntropy_empty_left
assert_pure_kernel conditionalEntropy_empty_right
assert_pure_kernel conditionalEntropy_self
assert_pure_kernel conditionalEntropy_subset
assert_pure_kernel conditionalEntropy_compl_right
assert_pure_kernel conditionalEntropy_compl_left
assert_pure_kernel conditionalEntropy_chain_rule
assert_pure_kernel mutualInformation_chain_rule
assert_pure_kernel conditionalEntropy_le_vonNeumannEntropy_union
assert_pure_kernel neg_conditionalEntropy_le_vonNeumannEntropy
assert_pure_kernel conditionalEntropy_le_half_log_add_boundary_sq
assert_pure_kernel abs_conditionalEntropy_le_half_log_add_boundary_sq
assert_pure_kernel conditionalMutualInformation
assert_pure_kernel conditionalMutualInformation_eq_vonNeumannEntropy
assert_pure_kernel conditionalMutualInformation_comm
assert_pure_kernel conditionalMutualInformation_eq_mutualInformation_sub
assert_pure_kernel mutualInformation_union_right_eq_add_conditionalMutualInformation
assert_pure_kernel conditionalMutualInformation_empty_left
assert_pure_kernel conditionalMutualInformation_empty_right
assert_pure_kernel conditionalMutualInformation_empty_cond
assert_pure_kernel conditionalMutualInformation_subset_left
assert_pure_kernel conditionalMutualInformation_subset_right
assert_pure_kernel conditionalMutualInformation_self
assert_pure_kernel tripartiteInformation
assert_pure_kernel tripartiteInformation_eq_mutualInformation_sub_conditionalMutualInformation
assert_pure_kernel tripartiteInformation_eq_vonNeumannEntropy
assert_pure_kernel tripartiteInformation_comm_right
assert_pure_kernel tripartiteInformation_comm_left
assert_pure_kernel tripartiteInformation_rotate
assert_pure_kernel tripartiteInformation_empty_left
assert_pure_kernel tripartiteInformation_empty_mid
assert_pure_kernel tripartiteInformation_empty_right
assert_pure_kernel tripartiteInformation_compl_union_eq_zero
assert_pure_kernel conditionalMutualInformation_compl_union_eq_mutualInformation
assert_pure_kernel abs_conditionalMutualInformation_le_half_log_boundary_sq
assert_pure_kernel four_mul_card_le_boundary_sq_of_noFullLine
assert_pure_kernel vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine
assert_pure_kernel card_le_card_rowsCrossing_mul_colSupport_of_noFullRow
assert_pure_kernel card_le_colSupport_mul_boundary_of_noFullRow
assert_pure_kernel vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow
assert_pure_kernel card_le_rowSupport_mul_card_colsCrossing_of_noFullCol
assert_pure_kernel card_le_rowSupport_mul_boundary_of_noFullCol
assert_pure_kernel vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol
assert_pure_kernel four_mul_card_compl_le_boundary_sq_of_everyLine
assert_pure_kernel vonNeumannEntropy_le_quarter_log_boundary_sq_of_everyLine
assert_pure_kernel four_mul_min_card_le_boundary_sq_of_noFullLine_or_everyLine
assert_pure_kernel vonNeumannEntropy_le_quarter_log_boundary_sq_of_noFullLine_or_everyLine
assert_pure_kernel mutualInformation_le_quarter_log_add_boundary_sq_of_noFullLine
assert_pure_kernel mutualInformation_compl_right_le_half_log_boundary_sq_of_noFullLine
assert_pure_kernel mutualInformation_compl_right_le_two_colSupport_mul_log_boundary_of_noFullRow
assert_pure_kernel mutualInformation_compl_right_le_two_rowSupport_mul_log_boundary_of_noFullCol
assert_pure_kernel mutualInformation_le_quarter_log_add_boundary_sq_of_everyLine
assert_pure_kernel mutualInformation_le_quarter_log_add_boundary_sq_of_noFullLine_or_everyLine
assert_pure_kernel mutualInformation_compl_right_le_half_log_boundary_sq_of_everyLine
assert_pure_kernel mutualInformation_compl_right_le_half_log_boundary_sq_of_noFullLine_or_everyLine
assert_pure_kernel card_compl_le_colSupport_mul_boundary_of_everyRow
assert_pure_kernel vonNeumannEntropy_le_colSupport_compl_mul_log_boundary_of_everyRow
assert_pure_kernel card_compl_le_rowSupport_mul_boundary_of_everyCol
assert_pure_kernel vonNeumannEntropy_le_rowSupport_compl_mul_log_boundary_of_everyCol
assert_pure_kernel mutualInformation_compl_right_le_two_colSupport_compl_log_boundary_of_everyRow
assert_pure_kernel mutualInformation_compl_right_le_two_rowSupport_compl_log_boundary_of_everyCol
assert_pure_kernel min_card_le_colSupport_mul_boundary_of_noFullRow_or_everyRow
assert_pure_kernel vonNeumannEntropy_le_colSupport_mul_log_boundary_of_noFullRow_or_everyRow
assert_pure_kernel mutualInformation_compl_right_le_two_colSupport_log_bdry_of_noFullRow_or_everyRow
assert_pure_kernel min_card_le_rowSupport_mul_boundary_of_noFullCol_or_everyCol
assert_pure_kernel vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_noFullCol_or_everyCol
assert_pure_kernel mutualInformation_compl_right_le_two_rowSupport_log_bdry_of_noFullCol_or_everyCol
assert_pure_kernel mutualInformation_le_colSupport_mul_log_add_boundary_of_noFullRow
assert_pure_kernel mutualInformation_le_rowSupport_mul_log_add_boundary_of_noFullCol
assert_pure_kernel mutualInformation_le_colSupport_compl_mul_log_add_boundary_of_everyRow
assert_pure_kernel mutualInformation_le_rowSupport_compl_mul_log_add_boundary_of_everyCol
assert_pure_kernel mutualInformation_le_colSupport_mul_log_add_bdry_of_noFullRow_or_everyRow
assert_pure_kernel mutualInformation_le_rowSupport_mul_log_add_bdry_of_noFullCol_or_everyCol
assert_pure_kernel mutualInformation_le_add_colSupport_mul_log_bdry_of_noFullRow_or_everyRow
assert_pure_kernel mutualInformation_le_add_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol
assert_pure_kernel abs_condEntropy_compl_right_le_colSupport_log_bdry_of_noFullRow_or_everyRow
assert_pure_kernel abs_condEntropy_compl_right_le_rowSupport_log_bdry_of_noFullCol_or_everyCol
assert_pure_kernel neg_conditionalEntropy_le_colSupport_mul_log_bdry_of_noFullRow_or_everyRow
assert_pure_kernel neg_conditionalEntropy_le_rowSupport_mul_log_bdry_of_noFullCol_or_everyCol
assert_pure_kernel vonNeumannEntropy_union_le_colSupport_compl_log_add_bdry_of_everyRow_right
assert_pure_kernel vonNeumannEntropy_union_le_rowSupport_compl_log_add_bdry_of_everyCol_right
assert_pure_kernel abs_conditionalEntropy_le_colSupport_compl_mul_log_add_boundary_of_everyRow
assert_pure_kernel abs_conditionalEntropy_le_rowSupport_compl_mul_log_add_boundary_of_everyCol
assert_pure_kernel condMutualInfo_compl_union_le_add_colSupport_log_bdry_of_noFullRow_or_everyRow
assert_pure_kernel condMutualInfo_compl_union_le_add_rowSupport_log_bdry_of_noFullCol_or_everyCol
assert_pure_kernel card_le_colSupport_mul_boundary_of_properColStrip
assert_pure_kernel card_le_rowSupport_mul_boundary_of_properRowStrip
assert_pure_kernel vonNeumannEntropy_le_colSupport_mul_log_boundary_of_properColStrip
assert_pure_kernel vonNeumannEntropy_le_rowSupport_mul_log_boundary_of_properRowStrip
assert_pure_kernel vonNeumannEntropy_union_le_colSupport_mul_log_add_bdry_of_properColStrip
assert_pure_kernel vonNeumannEntropy_union_le_rowSupport_mul_log_add_bdry_of_properRowStrip
assert_pure_kernel abs_conditionalEntropy_le_colSupport_mul_log_add_bdry_of_properColStrip
assert_pure_kernel abs_conditionalEntropy_le_rowSupport_mul_log_add_bdry_of_properRowStrip
assert_pure_kernel abs_condMutualInfo_le_colSupport_mul_log_bdry_of_properColStrip
assert_pure_kernel abs_condMutualInfo_le_rowSupport_mul_log_bdry_of_properRowStrip
assert_pure_kernel abs_condMutualInfo_le_colSupport_compl_log_bdry_of_everyRow_cond
assert_pure_kernel abs_condMutualInfo_le_rowSupport_compl_log_bdry_of_everyCol_cond
assert_pure_kernel neg_mutualInformation_le_vonNeumannEntropy_union
assert_pure_kernel abs_mutualInformation_le_colSupport_mul_log_add_bdry_of_properColStrip
assert_pure_kernel abs_mutualInformation_le_rowSupport_mul_log_add_bdry_of_properRowStrip
assert_pure_kernel abs_mutualInformation_le_colSupport_compl_log_add_bdry_of_everyRow
assert_pure_kernel abs_mutualInformation_le_rowSupport_compl_log_add_bdry_of_everyCol
assert_pure_kernel abs_mutualInfo_union_right_le_colSupport_log_bdry_of_properColStrip
assert_pure_kernel abs_mutualInfo_union_right_le_rowSupport_log_bdry_of_properRowStrip
assert_pure_kernel tripartiteInfo_le_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond
assert_pure_kernel tripartiteInfo_le_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond
assert_pure_kernel abs_tripartiteInfo_le_colSupport_mul_log_bdry_of_properColStrip
assert_pure_kernel abs_tripartiteInfo_le_rowSupport_mul_log_bdry_of_properRowStrip
assert_pure_kernel abs_tripartiteInfo_le_colSupport_compl_log_bdry_of_everyRow
assert_pure_kernel abs_tripartiteInfo_le_rowSupport_compl_log_bdry_of_everyCol
assert_pure_kernel tripartiteInformation_le_add_vonNeumannEntropy_union
assert_pure_kernel neg_tripartiteInformation_le_add_vonNeumannEntropy_pairwise_union
assert_pure_kernel vonNeumannEntropy_union₃_le_colSupport_mul_log_add_bdry_of_properColStrip
assert_pure_kernel vonNeumannEntropy_union₃_le_rowSupport_mul_log_add_bdry_of_properRowStrip
assert_pure_kernel vonNeumannEntropy_union₃_le_colSupport_compl_log_add_bdry_of_everyRow_right
assert_pure_kernel vonNeumannEntropy_union₃_le_rowSupport_compl_log_add_bdry_of_everyCol_right
assert_pure_kernel tripartiteInfo_le_two_colSupport_mul_log_bdry_of_dichotomy_and_everyRow_cond
assert_pure_kernel tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_dichotomy_and_everyCol_cond
assert_pure_kernel abs_tripartiteInfo_le_two_colSupport_mul_log_bdry_of_properColStrip
assert_pure_kernel abs_tripartiteInfo_le_two_rowSupport_mul_log_bdry_of_properRowStrip
assert_pure_kernel abs_tripartiteInfo_le_two_colSupport_compl_log_bdry_of_everyRow
assert_pure_kernel abs_tripartiteInfo_le_two_rowSupport_compl_log_bdry_of_everyCol
assert_pure_kernel card_le_min_colSupport_rowSupport_mul_boundary_of_properBox
assert_pure_kernel vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_union_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
assert_pure_kernel abs_mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_log_add_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_le_min_colSupport_rowSupport_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_union_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
assert_pure_kernel abs_conditionalEntropy_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_union₃_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine_cond
assert_pure_kernel abs_tripartiteInfo_le_two_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
assert_pure_kernel min_card_le_min_colSupport_rowSupport_mul_boundary_of_dichotomy
assert_pure_kernel vonNeumannEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
assert_pure_kernel mutualInfo_compl_right_le_two_min_colSupport_rowSupport_log_bdry_of_dichotomy
assert_pure_kernel abs_condEntropy_compl_right_le_min_colSupport_rowSupport_log_bdry_of_dichotomy
assert_pure_kernel neg_conditionalEntropy_le_min_colSupport_rowSupport_mul_log_bdry_of_dichotomy
assert_pure_kernel mutualInformation_le_min_colSupport_rowSupport_log_add_bdry_of_dichotomy
assert_pure_kernel mutualInformation_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy
assert_pure_kernel condMutualInfo_compl_union_le_add_min_colSupport_rowSupport_log_bdry_of_dichotomy
assert_pure_kernel abs_mutualInformation_le_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_union_right_le_min_colSupport_rowSupport_log_bdry_of_properBox
assert_pure_kernel tripartiteInfo_le_min_colSupport_rowSupport_log_bdry_of_everyLine_cond
assert_pure_kernel tripartiteInfo_le_two_min_colSupport_rowSupport_log_bdry_of_everyLine_cond
assert_pure_kernel conditionalMutualInformation_le_add_vonNeumannEntropy_union
assert_pure_kernel neg_conditionalMutualInformation_le_add_vonNeumannEntropy_union₃
assert_pure_kernel abs_condMutualInfo_le_symm_min_colSupport_rowSupport_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_le_symm_min_colSupport_rowSupport_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_union_edge_circuit_le_add_boundary
assert_pure_kernel vonNeumannEntropy_biUnion_edge_circuit_le_sum_boundary
assert_pure_kernel vonNeumannEntropy_union₃_edge_circuit_le_add_boundary
assert_pure_kernel mutualInfo_compl_right_edge_circuit_le_boundary
assert_pure_kernel abs_condEntropy_compl_right_edge_circuit_le_boundary
assert_pure_kernel neg_conditionalEntropy_edge_circuit_le_boundary
assert_pure_kernel abs_conditionalEntropy_edge_circuit_le_add_boundary
assert_pure_kernel mutualInformation_edge_circuit_le_add_boundary
assert_pure_kernel abs_mutualInformation_edge_circuit_le_add_boundary
assert_pure_kernel abs_condMutualInfo_compl_union_edge_circuit_le_add_boundary
assert_pure_kernel abs_condMutualInfo_edge_circuit_le_boundary
assert_pure_kernel abs_tripartiteInfo_edge_circuit_le_add_boundary
assert_pure_kernel vonNeumannEntropy_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel abs_mutualInfo_union_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_union_right_edge_circuit_le_add_boundary
assert_pure_kernel mutualInfo_compl_right_edge_circuit_le_two_min_depth_dichotomy
assert_pure_kernel abs_condEntropy_compl_right_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel neg_conditionalEntropy_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel mutualInformation_edge_circuit_le_min_depth_dichotomy
assert_pure_kernel mutualInformation_edge_circuit_le_add_min_depth_dichotomy
assert_pure_kernel condMutualInfo_compl_union_edge_circuit_le_add_min_depth_dichotomy
assert_pure_kernel vonNeumannEntropy_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_conditionalEntropy_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInformation_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_union₃_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_union_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_edge_circuit_le_symm_min_depth_properBox
assert_pure_kernel abs_tripartiteInfo_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_conditionalEntropy_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInformation_edge_circuit_le_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_union₃_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_union_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_edge_circuit_le_symm_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion_le_colSupport_mul_log_sum_bdry_of_properColStrip
assert_pure_kernel vonNeumannEntropy_biUnion_le_rowSupport_mul_log_sum_bdry_of_properRowStrip
assert_pure_kernel vonNeumannEntropy_biUnion_le_min_colSupport_rowSupport_log_sum_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_le_colSupport_compl_log_sum_bdry_of_everyRow
assert_pure_kernel vonNeumannEntropy_biUnion_le_rowSupport_compl_log_sum_bdry_of_everyCol
assert_pure_kernel vonNeumannEntropy_biUnion_le_min_colRow_compl_log_sum_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_union_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_union_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_mutualInfo_biUnion_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInfo_biUnion_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_cond_le_symm_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_cond_edge_circuit_le_add_sum_boundary
assert_pure_kernel vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_union_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_biUnion_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_cond_edge_circuit_le_symm_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion_right_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion_right_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion₃_le_symm_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_le_symm_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_symm_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_add_sum_boundary
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_two_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_two_min_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_compl_right_le_two_min_colRow_log_sum_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_compl_right_le_two_min_colRow_compl_log_sum_bdry_of_everyLine
assert_pure_kernel mutualInfo_biUnion_compl_right_edge_circuit_le_sum_boundary
assert_pure_kernel mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_compl_right_le_min_colRow_log_sum_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_compl_right_le_min_colRow_compl_log_sum_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_compl_right_edge_circuit_le_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_min_depth_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_right_edge_circuit_le_min_depth_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_union_biUnion_compl_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion_union_biUnion_compl_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_le_two_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion₃_union_compl_right_edge_circuit_le_two_min_depth_everyLine
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condEntropy_biUnion₃_union_compl_right_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_compl_log_bdry_of_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_le_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_add_sum_boundary
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_right_compl_union_edge_circuit_le_min_depth_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_le_min_colRow_log_bdry_of_strip_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_union_edge_circuit_le_min_depth_strip_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_min_colRow_log_bdry_of_strip_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_min_depth_strip_everyLine
assert_pure_kernel mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_union_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_union_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine
assert_pure_kernel mutualInfo_biUnion_biUnion_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel mutualInfo_biUnion_biUnion_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_le_max_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_biUnion_edge_circuit_le_max_min_depth_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_compl_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_le_max_min_colRow_bdry_of_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_compl_edge_circuit_le_max_depth_everyLine_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_everyLine_properBox
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_everyLine_properBox
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_min_box_compl_log_bdry_of_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_min_depth_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_le_min_box_compl_log_bdry_of_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion₃_union_edge_circuit_le_min_depth_everyLine₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_properBox_everyLine₂
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_max_min_colRow_bdry_of_properBox_everyLine₂
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_max_depth_properBox_everyLine₂
assert_pure_kernel condMutualInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel neg_condMutualInfo_biUnion₃_le_add_min_colRow_log_bdry_of_everyLine₂_properBox
assert_pure_kernel neg_condMutualInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_le_max_min_colRow_log_bdry_of_everyLine₂_properBox
assert_pure_kernel abs_condMutualInfo_biUnion₃_edge_circuit_le_max_min_depth_everyLine₂_properBox
assert_pure_kernel tripartiteInfo_biUnion₃_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel mutualInformation_nonneg_of_disjoint
assert_pure_kernel abs_mutualInformation_eq_of_disjoint
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_disjoint_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_disjoint_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_le_max_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_max_min_depth_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_disjoint_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_disjoint_properBox₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel neg_tripartiteInfo_biUnion₃_le_add_min_colRow_compl_log_bdry_of_everyLine₂
assert_pure_kernel neg_tripartiteInfo_biUnion₃_edge_circuit_le_add_min_depth_everyLine₂
assert_pure_kernel abs_tripartiteInfo_biUnion₃_le_max_min_colRow_log_bdry_of_properBox_everyLine₂
assert_pure_kernel abs_tripartiteInfo_biUnion₃_edge_circuit_le_max_min_depth_properBox_everyLine₂
assert_pure_kernel vonNeumannEntropy_inter_le_mutualInformation
assert_pure_kernel mutualInformation_nonneg
assert_pure_kernel abs_mutualInformation_eq
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox_everyLine₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox_everyLine₂
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_le_add_min_colRow_log_bdry_of_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel vonNeumannEntropy_biUnion_union_biUnion_edge_circuit_le_add_min_depth_properBox₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_everyLine_properBox₂
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_everyLine_properBox₂
set_option linter.style.longLine false in
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_everyLine_properBox₂
assert_pure_kernel mutualInfo_biUnion_union_right_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel mutualInfo_biUnion_union_right_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel abs_mutualInfo_biUnion_union_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_mutualInfo_biUnion_union_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel condMutualInfo_biUnion_union_compl_le_add_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_le_add_min_colRow_bdry_of_properBox₃
assert_pure_kernel abs_condMutualInfo_biUnion_union_compl_edge_circuit_le_add_min_depth_properBox₃
assert_pure_kernel mutualInformation_le_add_vonNeumannEntropy_sdiff_left
assert_pure_kernel mutualInformation_le_add_vonNeumannEntropy_sdiff_right
assert_pure_kernel abs_conditionalEntropy_region_sub_le
assert_pure_kernel abs_conditionalEntropy_region_sub_le_card
assert_pure_kernel abs_conditionalEntropy_region_sub_le_card_symmDiff
assert_pure_kernel abs_conditionalEntropy_region_sub_le_vonNeumannEntropy_of_disjoint
assert_pure_kernel abs_conditionalEntropy_region_sub_le_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_region_sub_edge_circuit_le_boundary
assert_pure_kernel abs_conditionalEntropy_region_sub_edge_circuit_le_min_depth_properBox
assert_pure_kernel abs_mutualInformation_region_sub_le
assert_pure_kernel abs_mutualInformation_region_sub_le_card
assert_pure_kernel abs_mutualInformation_region_sub_right_le
assert_pure_kernel abs_mutualInformation_region_sub_right_le_card
assert_pure_kernel abs_mutualInformation_region_sub_le_two_vonNeumannEntropy_of_disjoint
assert_pure_kernel abs_mutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_mutualInformation_region_sub_edge_circuit_le_add_boundary
assert_pure_kernel abs_mutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le
assert_pure_kernel abs_conditionalMutualInformation_region_sub_right_le
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_card_sdiff
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_boundary
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_region_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_tripartiteInformation_region_sub_le
assert_pure_kernel abs_tripartiteInformation_region_sub_le_card
assert_pure_kernel abs_tripartiteInformation_region_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInformation_region_sub_edge_circuit_le_add_boundary
assert_pure_kernel abs_tripartiteInformation_region_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_mutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_tripartiteInformation_region_sub_le_four_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_card_sdiff
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_card
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_add_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_boundary
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_edge_circuit_le_add_min_depth_properBox
assert_pure_kernel abs_conditionalEntropy_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalMutualInformation_conditioner_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_conditioner_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_conditioner_sub_le_two_min_colRow_log_bdry_of_properBox
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_third_sub_eq_abs_conditionalMutualInformation_conditioner_sub
assert_pure_kernel abs_tripartiteInformation_third_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_third_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_region_sub_eq_abs_conditionalMutualInformation_conditioner_sub
assert_pure_kernel abs_tripartiteInformation_region_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_region_sub_le_two_card
assert_pure_kernel abs_tripartiteInformation_region_sub_le_two_min_colRow_log_bdry_of_properBox
assert_pure_kernel abs_conditionalEntropy_both_sub_le
assert_pure_kernel abs_conditionalEntropy_both_sub_le_card
assert_pure_kernel abs_conditionalEntropy_both_sub_le_add_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_mutualInformation_both_sub_le
assert_pure_kernel abs_mutualInformation_both_sub_le_card
assert_pure_kernel abs_mutualInformation_both_sub_le_add_two_min_colRow_log_bdry_of_properBox₂
assert_pure_kernel abs_conditionalMutualInformation_both_sub_le
assert_pure_kernel abs_conditionalMutualInformation_both_sub_le_card_sdiff
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_sum_singleton
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_card_sdiff
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_conditionalMutualInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel abs_tripartiteInformation_three_sub_le_sum_singleton
assert_pure_kernel abs_tripartiteInformation_three_sub_le_card
set_option linter.style.longLine false in
assert_pure_kernel abs_tripartiteInformation_three_sub_le_add_two_min_colRow_log_bdry_of_properBox₃
assert_pure_kernel isoperimetry_equality_two_by_two
end PhysProof.GridAreaLaw
