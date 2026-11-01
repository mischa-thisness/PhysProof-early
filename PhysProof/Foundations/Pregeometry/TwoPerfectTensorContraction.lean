import PhysProof.Foundations.Pregeometry.FourQutritPerfectTensor
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Lattice.Fold

/-!
# Two actual perfect tensors joined along one qutrit bond

The raw bond sum is unnormalized. Its norm squared is one third; multiplying
by sqrt3 produces the six-qutrit boundary ket. Entropy is computed from actual
partial traces, independently of graph cuts. Only the two specified boundary
regions are compared; no arbitrary network statement is claimed.
-/

noncomputable section
open BigOperators ComplexConjugate Braket
namespace PhysProof.TwoPerfectTensorContraction
open FourQutritPerfectTensor

abbrev Triple := Qutrit × Pair
abbrev Boundary := Triple × Triple

/-- The ordinary bilinear index contraction, before state normalization. -/
def raw (x : Boundary) : ℂ := ∑ a : Qutrit,
  permutationKet abCD ((a, x.1.1), x.1.2) *
    permutationKet abCD ((a, x.2.1), x.2.2)

/-- The three dependent output coordinates of the actual bond sum. -/
def supportCondition (x : Boundary) : Prop :=
  x.1.2.2 = x.1.2.1 - x.1.1 + 2 * x.1.1 ∧
  x.2.2.1 = x.1.2.1 - x.1.1 + x.2.1 ∧
  x.2.2.2 = x.1.2.1 - x.1.1 + 2 * x.2.1

instance supportConditionDecidable (x : Boundary) : Decidable (supportCondition x) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

theorem raw_formula (x : Boundary) : raw x =
    if supportCondition x then (1 / 9 : ℂ) else 0 := by
  rcases x with ⟨⟨b, c, e⟩, ⟨d, f, g⟩⟩
  simp only [raw, state_amplitude, supportCondition]
  rw [Finset.sum_eq_single (c - b)]
  · simp only [sub_add_cancel, true_and]
    split_ifs <;> norm_num <;> tauto
  · intro a _ ha
    have hn : c ≠ a + b := by
      intro h
      apply ha
      rw [h, add_sub_cancel_right]
    simp only [hn, false_and, ↓reduceIte, zero_mul]
  · simp

/-- Actual squared norm of the unnormalized contraction. -/
theorem raw_norm_sq : ∑ x : Boundary, ‖raw x‖ ^ 2 = (1 / 3 : ℝ) := by
  norm_num [raw_formula, supportCondition, Fintype.sum_prod_type, apply_ite, ite_and]

/-- The normalized boundary state, built from the actual bond contraction. -/
def boundaryKet : Ket Boundary where
  vec x := (Real.sqrt 3 : ℂ) * raw x
  normalized' := by
    simp only [norm_mul, mul_pow, ← Finset.mul_sum, raw_norm_sq,
      Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _),
      Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)]
    norm_num

@[simp]
theorem boundaryKet_apply (x : Boundary) :
    boundaryKet x = if supportCondition x then (Real.sqrt 3 : ℂ) / 9 else 0 := by
  simp only [Ket.apply, boundaryKet, raw_formula]
  split_ifs <;> ring

def boundaryState : MState Boundary := MState.pure boundaryKet

/-- Coordinates (b,c,d)|(e,f,g), mapped to the actual left/right triples. -/
def mixedCut : Boundary ≃ Boundary where
  toFun x := ((x.1.1, (x.1.2.1, x.2.1)), (x.1.2.2, x.2.2))
  invFun x := ((x.1.1, (x.1.2.1, x.2.1)), (x.1.2.2, x.2.2))
  left_inv _ := rfl
  right_inv _ := rfl

def mixedMap : Triple ≃ Triple := Equiv.ofBijective
  (fun x => (x.1 + x.2.1, (x.2.1 - x.1 + x.2.2, x.2.1 - x.1 + 2 * x.2.2)))
  (by decide)

theorem mixed_support (x : Boundary) :
    supportCondition (mixedCut x) ↔ mixedMap x.1 = x.2 := by
  have h (a b : Qutrit) : b - a + 2 * a = a + b := by ring
  simp [supportCondition, mixedCut, mixedMap, Prod.ext_iff, h, eq_comm]

theorem mixed_amplitude (i j : Triple) :
    boundaryKet (mixedCut (i, j)) =
      if mixedMap i = j then (Real.sqrt 3 : ℂ) / 9 else 0 := by
  simp only [boundaryKet_apply, mixed_support]

/-- Relabel local triples by (a,b,z) to expose the one shared Schmidt index. -/
def localCoordinates : Triple ≃ Triple where
  toFun x := (x.2.1, (x.1 + x.2.1, x.1 + 2 * x.2.1 + x.2.2))
  invFun x := (x.2.1 - x.1, (x.1, x.2.2 - x.2.1 - x.1))
  left_inv := by intro x; ext <;> ring
  right_inv := by intro x; ext <;> ring

/-- Adding an actual pure tensor factor does not change spectral entropy. -/
theorem entropy_product_pure {a b : Type*} [Fintype a] [Fintype b]
    [DecidableEq a] [DecidableEq b] (ρ : MState a) (ψ : Ket b) :
    Sᵥₙ (ρ.prod (MState.pure ψ)) = Sᵥₙ ρ := by
  obtain ⟨e, he⟩ := MState.spectrum_prod ρ (MState.pure ψ)
  obtain ⟨j, hj⟩ := MState.spectrum_pure_eq_constant ψ
  unfold Sᵥₙ Hₛ
  rw [← e.sum_comp, Fintype.sum_prod_type]
  simp only [he, hj, ProbDistribution.constant]
  simp [H₁, apply_ite]

theorem amplitude_sq :
    ((Real.sqrt 3 : ℂ) / 9) * conj ((Real.sqrt 3 : ℂ) / 9) = (1 / 27 : ℂ) := by
  have hs : (Real.sqrt 3 : ℂ) ^ 2 = 3 := by
    exact_mod_cast Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  simp only [map_div₀, map_ofNat, Complex.conj_ofReal]
  calc
    _ = (Real.sqrt 3 : ℂ) ^ 2 / 81 := by ring
    _ = _ := by rw [hs]; norm_num

theorem mixed_marginals :
    (boundaryState.relabel mixedCut).traceRight = MState.uniform ∧
    (boundaryState.relabel mixedCut).traceLeft = MState.uniform := by
  constructor <;> apply MState.ext_m <;> ext i j <;> rw [uniform_matrix]
  · change (∑ k : Triple, boundaryKet (mixedCut (i, k)) *
      conj (boundaryKet (mixedCut (j, k)))) = _
    simp only [mixed_amplitude, ite_mul, zero_mul, Finset.sum_ite_eq,
      Finset.mem_univ, ↓reduceIte]
    by_cases hij : i = j
    · subst j
      simp only [↓reduceIte]
      rw [amplitude_sq]
      norm_num
    · have hne : mixedMap j ≠ mixedMap i := fun h => hij (mixedMap.injective h).symm
      simp [hne, hij]
  · change (∑ k : Triple, boundaryKet (mixedCut (k, i)) *
      conj (boundaryKet (mixedCut (k, j)))) = _
    rw [← mixedMap.symm.sum_comp]
    simp only [mixed_amplitude, Equiv.apply_symm_apply, ite_mul, zero_mul,
      Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
    by_cases hij : i = j
    · subst j
      simp only [↓reduceIte]
      rw [amplitude_sq]
      norm_num
    · simp [hij]

theorem mixed_entropies :
    Sᵥₙ (boundaryState.relabel mixedCut).traceRight = 3 * Real.log 3 ∧
    Sᵥₙ (boundaryState.relabel mixedCut).traceLeft = 3 * Real.log 3 := by
  rw [mixed_marginals.1, mixed_marginals.2, uniform_entropy]
  norm_num
  rw [show (27 : ℝ) = 3 ^ 3 by norm_num, Real.log_pow]
  norm_num

theorem local_amplitude (i j : Triple) :
    boundaryKet (localCoordinates i, j) =
      if i.2.2 = 0 ∧ j.2.1 = i.1 + j.1 ∧ j.2.2 = i.1 + 2 * j.1
      then (Real.sqrt 3 : ℂ) / 9 else 0 := by
  simp [boundaryKet_apply, supportCondition, localCoordinates]

/-- Actual matrix entries of the left triple marginal in local Schmidt coordinates. -/
theorem left_marginal_matrix (i j : Triple) :
    (boundaryState.traceRight.relabel localCoordinates).m i j =
      if i.1 = j.1 ∧ i.2.2 = 0 ∧ j.2.2 = 0 then (1 / 9 : ℂ) else 0 := by
  change (∑ k : Triple, boundaryKet (localCoordinates i, k) *
    conj (boundaryKet (localCoordinates j, k))) = _
  simp only [local_amplitude]
  by_cases hi : i.2.2 = 0
  · by_cases hj : j.2.2 = 0
    · by_cases hij : i.1 = j.1
      · simp only [hi, hj, hij, true_and, ↓reduceIte]
        have ha : ((Real.sqrt 3 : ℂ) / 9) * ((Real.sqrt 3 : ℂ) / 9) = 1 / 27 := by
          simpa only [map_div₀, map_ofNat, Complex.conj_ofReal] using amplitude_sq
        calc
          _ = 3 * (((Real.sqrt 3 : ℂ) / 9) * ((Real.sqrt 3 : ℂ) / 9)) := by
            simp [Fintype.sum_prod_type, ite_and, ite_mul, map_ofNat]
          _ = _ := by rw [ha]; norm_num
      · have hne (d : Qutrit) : i.1 + d ≠ j.1 + d := by simpa using hij
        simp [hi, hj, hij, Fintype.sum_prod_type, ite_and,
          ite_mul, hne]
    · simp [hj]
  · simp [hi]

/-- A genuine pure ancillary pair: uniform b and a fixed zero constraint coordinate. -/
def localAncilla : Ket Pair where
  vec x := if x.2 = 0 then ((Real.sqrt 3 : ℂ)⁻¹) else 0
  normalized' := by
    norm_num [Fintype.sum_prod_type, apply_ite]

@[simp]
theorem localAncilla_apply (x : Pair) : localAncilla x =
    if x.2 = 0 then ((Real.sqrt 3 : ℂ)⁻¹) else 0 := rfl

theorem left_marginal_product : boundaryState.traceRight.relabel localCoordinates =
    (MState.uniform : MState Qutrit).prod (MState.pure localAncilla) := by
  apply MState.ext_m
  ext i j
  rw [left_marginal_matrix]
  change _ = (MState.uniform : MState Qutrit).m i.1 j.1 *
    (MState.pure localAncilla).m i.2 j.2
  rw [uniform_matrix, MState.pure_apply]
  simp only [localAncilla_apply]
  have hs : (Real.sqrt 3 : ℂ) ^ 2 = 3 := by
    exact_mod_cast Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)
  by_cases ha : i.1 = j.1 <;> by_cases hb : i.2.2 = 0 <;> by_cases hc : j.2.2 = 0
  all_goals norm_num [ha, hb, hc, map_inv₀, Complex.conj_ofReal, ← mul_inv, ← pow_two, hs]

theorem left_entropy : Sᵥₙ boundaryState.traceRight = Real.log 3 := by
  rw [← Sᵥₙ_relabel boundaryState.traceRight localCoordinates, left_marginal_product,
    entropy_product_pure, uniform_entropy]
  norm_num

theorem right_entropy : Sᵥₙ boundaryState.traceLeft = Real.log 3 := by
  rw [boundaryState, Sᵥₙ_of_partial_eq]
  exact left_entropy

/-- Seven unoriented edges represented once, in increasing vertex order.
Vertices0,1 carry the two tensors;2,3,4 are b,c,e and5,6,7 are d,f,g. -/
def edges : Finset (Fin 8 × Fin 8) :=
  {(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (1, 6), (1, 7)}

def network : SimpleGraph (Fin 8) where
  Adj u v := (u, v) ∈ edges ∨ (v, u) ∈ edges
  symm := ⟨by intro u v h; exact h.symm⟩
  loopless := ⟨by decide⟩

instance networkDecidable : DecidableRel network.Adj :=
  fun u v => inferInstanceAs (Decidable ((u, v) ∈ edges ∨ (v, u) ∈ edges))

/-- No repeated or reversed edge enters the crossing-edge count. -/
theorem edges_control : edges.card = 7 ∧
    ∀ u v : Fin 8, (u, v) ∈ edges ↔ u < v ∧ network.Adj u v := by decide

/-- The boundary vertices have fixed membership; only the two interior labels vary. -/
def cutAssignment (region : Finset (Fin 8)) (placement : Bool × Bool) (v : Fin 8) : Bool :=
  if v = 0 then placement.1 else if v = 1 then placement.2 else decide (v ∈ region)

def capacity (region : Finset (Fin 8)) (placement : Bool × Bool) : ℕ :=
  (edges.filter (fun e => cutAssignment region placement e.1 ≠
    cutAssignment region placement e.2)).card

/-- Minimum of the actual graph's crossing-edge cardinalities over every interior placement. -/
def minCut (region : Finset (Fin 8)) : ℕ :=
  Finset.univ.inf' Finset.univ_nonempty (capacity region)

theorem minCut_le_capacity (region : Finset (Fin 8)) (placement : Bool × Bool) :
    minCut region ≤ capacity region placement :=
  Finset.inf'_le (capacity region) (Finset.mem_univ placement)

theorem boundary_assignment (region : Finset (Fin 8)) (placement : Bool × Bool)
    (v : Fin 8) (h0 : v ≠ 0) (h1 : v ≠ 1) :
    cutAssignment region placement v = decide (v ∈ region) := by
  simp [cutAssignment, h0, h1]

def leftRegion : Finset (Fin 8) := {2, 3, 4}
def mixedRegion : Finset (Fin 8) := {2, 3, 5}

/-- Finite computation: the kernel evaluates crossing-edge counts for all four interior
placements of each explicitly listed boundary region. -/
theorem capacities_control :
    (capacity leftRegion (false, false), capacity leftRegion (false, true),
      capacity leftRegion (true, false), capacity leftRegion (true, true)) = (3, 7, 1, 3) ∧
    (capacity mixedRegion (false, false), capacity mixedRegion (false, true),
      capacity mixedRegion (true, false), capacity mixedRegion (true, true)) = (3, 5, 3, 3) := by
  decide

/-- Finite computation: the kernel evaluates the minimum over all interior placements,
with the boundary regions fixed by their explicitly listed vertices. -/
theorem minCuts_control : minCut leftRegion = 1 ∧ minCut mixedRegion = 3 := by decide

/-- Entropy/cut agreement is derived from the actual density operators and graph separately. -/
theorem two_cut_entropy_identity :
    Sᵥₙ boundaryState.traceRight = (minCut leftRegion : ℝ) * Real.log 3 ∧
    Sᵥₙ (boundaryState.relabel mixedCut).traceRight =
      (minCut mixedRegion : ℝ) * Real.log 3 := by
  rw [left_entropy, mixed_entropies.1, minCuts_control.1, minCuts_control.2]
  norm_num

/-- The same six boundary sites can instead carry an actual normalized product state. -/
def productBoundary : MState Boundary := MState.pure
  ((Ket.basis (0, (0, 0)) : Ket Triple).prod (Ket.basis (0, (0, 0))))

theorem product_boundary_entropy : Sᵥₙ productBoundary.traceRight = 0 := by
  rw [productBoundary, MState.pure_prod_pure, MState.traceRight_prod_eq, Sᵥₙ_of_pure_zero]

/-- Graph geometry and bond dimension alone cannot supply an entropy equality. -/
theorem product_boundary_not_cut_entropy :
    Sᵥₙ productBoundary.traceRight ≠ (minCut leftRegion : ℝ) * Real.log 3 := by
  rw [product_boundary_entropy, minCuts_control.1]
  norm_num
  exact (Real.log_pos (by norm_num : (1 : ℝ) < 3)).ne

#check two_cut_entropy_identity
example : minCut leftRegion = 1 := minCuts_control.1
example : Sᵥₙ boundaryState.traceRight = Real.log 3 := left_entropy
#check boundaryKet
#check entropy_product_pure
assert_pure_kernel Triple
assert_pure_kernel Boundary
assert_pure_kernel raw
assert_pure_kernel supportCondition
assert_pure_kernel supportConditionDecidable
assert_pure_kernel raw_formula
assert_pure_kernel raw_norm_sq
assert_pure_kernel boundaryKet
assert_pure_kernel boundaryKet_apply
assert_pure_kernel boundaryState
assert_pure_kernel mixedCut
assert_pure_kernel mixedMap
assert_pure_kernel mixed_support
assert_pure_kernel mixed_amplitude
assert_pure_kernel localCoordinates
assert_pure_kernel entropy_product_pure
assert_pure_kernel amplitude_sq
assert_pure_kernel mixed_marginals
assert_pure_kernel mixed_entropies
assert_pure_kernel local_amplitude
assert_pure_kernel left_marginal_matrix
assert_pure_kernel localAncilla
assert_pure_kernel localAncilla_apply
assert_pure_kernel left_marginal_product
assert_pure_kernel left_entropy
assert_pure_kernel right_entropy
assert_pure_kernel edges
assert_pure_kernel network
assert_pure_kernel networkDecidable
assert_pure_kernel edges_control
assert_pure_kernel cutAssignment
assert_pure_kernel capacity
assert_pure_kernel minCut
assert_pure_kernel minCut_le_capacity
assert_pure_kernel boundary_assignment
assert_pure_kernel leftRegion
assert_pure_kernel mixedRegion
assert_pure_kernel capacities_control
assert_pure_kernel minCuts_control
assert_pure_kernel two_cut_entropy_identity
assert_pure_kernel productBoundary
assert_pure_kernel product_boundary_entropy
assert_pure_kernel product_boundary_not_cut_entropy
#print axioms two_cut_entropy_identity
#print axioms product_boundary_not_cut_entropy
#print axioms mixed_entropies
#print axioms left_entropy
#print axioms right_entropy
#print axioms mixed_marginals
#print axioms left_marginal_product
#print axioms minCuts_control
#print axioms edges_control
#print axioms raw_norm_sq
#print axioms entropy_product_pure
end PhysProof.TwoPerfectTensorContraction
