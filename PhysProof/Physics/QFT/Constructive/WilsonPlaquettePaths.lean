import PhysProof.Physics.QFT.Constructive.WilsonPlaquetteGraph
import Mathlib.Combinatorics.SimpleGraph.Walk.Counting
import Mathlib.Analysis.SpecificLimits.Basic

set_option autoImplicit false

/-!
# Counts and weighted tails of actual plaquette paths

This is the combinatorial part of M2 road unit U5. Walks are Mathlib walks
on the proved periodic plaquette graph, and paths are precisely the walks
whose vertex support has no repetitions. At most `D^n` walks of length `n`
start at one plaquette when the graph degree is at most `D`. Summing the
corresponding simple-path weights gives the geometric tail
`q * (D*q)^m / (1-D*q)` when `q >= 0` and `D*q < 1`.

A simple path of length `n` contains `n+1` distinct plaquettes. This is why
its weight is `q^(n+1)`. Repeated vertices of a general walk cannot be
charged as independent activations. The walk count is only an upper bound
on the number of simple paths.

The specialized degree is the existing proved `4*(2*(d-1)-1)`, hence 20
in four dimensions, uniformly over torus side length. The doubled scalar
weight `1-exp(-4*beta)` is at most `4*beta`, giving the sufficient interval
`0 <= beta < 1/80` in four dimensions. This file proves no activation-law
domination, connection-event probability, covariance comparison, correlation
decay, continuum limit, or mass gap. Those require the other M2 units.
-/

noncomputable section

namespace PhysProof.WilsonPlaquettePaths

open scoped BigOperators
open WilsonPlaquetteGraph

section FiniteGraph

variable {V : Type*} [Fintype V] [DecidableEq V]
variable (G : SimpleGraph V) [DecidableRel G.Adj]

/-- Number of actual length-`n` walks from `u`, summed over their endpoints. -/
def walkCount (u : V) (n : ℕ) : ℕ :=
  ∑ v : V, (G.finsetWalkLength n u v).card

/-- Number of actual simple paths of length `n` from `u`, with arbitrary endpoint. -/
def pathCount (u : V) (n : ℕ) : ℕ :=
  ∑ v : V, ((G.finsetWalkLength n u v).filter (fun w => w.IsPath)).card

#check @walkCount
#check @pathCount

/-- The length-zero walk is the single stationary walk at the starting vertex. -/
@[simp] theorem walkCount_zero (u : V) : walkCount G u 0 = 1 := by
  rw [walkCount, Finset.sum_eq_single u]
  · simp [SimpleGraph.finsetWalkLength]
  · intro v _ hv
    simp [SimpleGraph.finsetWalkLength, Ne.symm hv]
  · simp

/-- A stationary walk is also a simple path. -/
@[simp] theorem pathCount_zero (u : V) : pathCount G u 0 = 1 := by
  rw [pathCount, Finset.sum_eq_single u]
  · simp only [SimpleGraph.finsetWalkLength]
    rw [Finset.filter_true_of_mem (by
      intro w hw
      have hw' := Finset.mem_singleton.mp hw
      subst w
      exact SimpleGraph.Walk.IsPath.nil)]
    simp
  · intro v _ hv
    simp [SimpleGraph.finsetWalkLength, Ne.symm hv]
  · simp

/-- Every next step chooses an actual neighbor; this bounds the recursive count. -/
theorem walkCount_succ_le (u : V) (n : ℕ) :
    walkCount G u (n + 1) ≤ ∑ w : G.neighborSet u, walkCount G w n := by
  unfold walkCount
  calc
    (∑ v : V, (G.finsetWalkLength (n + 1) u v).card)
        ≤ ∑ v : V, ∑ w : G.neighborSet u, (G.finsetWalkLength n w v).card := by
      apply Finset.sum_le_sum
      intro v _
      simp only [SimpleGraph.finsetWalkLength]
      exact (Finset.card_biUnion_le).trans_eq (by simp)
    _ = ∑ w : G.neighborSet u, ∑ v : V, (G.finsetWalkLength n w v).card :=
      Finset.sum_comm

/-- A degree bound gives an exponential bound for walks from every starting vertex. -/
theorem walkCount_le_pow (D : ℕ) (hD : ∀ v : V, G.degree v ≤ D)
    (u : V) (n : ℕ) : walkCount G u n ≤ D ^ n := by
  induction n generalizing u with
  | zero => simp
  | succ n ih =>
    calc
      walkCount G u (n + 1) ≤ ∑ w : G.neighborSet u, walkCount G w n :=
        walkCount_succ_le G u n
      _ ≤ ∑ _w : G.neighborSet u, D ^ n := Finset.sum_le_sum fun w _ => ih w
      _ = G.degree u * D ^ n := by
        simp only [Finset.sum_const, Finset.card_univ,
          SimpleGraph.card_neighborSet_eq_degree, nsmul_eq_mul, Nat.cast_id]
      _ ≤ D * D ^ n := Nat.mul_le_mul_right _ (hD u)
      _ = D ^ (n + 1) := by rw [pow_succ, Nat.mul_comm]

/-- Filtering out repeated vertices cannot increase the number of walks. -/
theorem pathCount_le_walkCount (u : V) (n : ℕ) :
    pathCount G u n ≤ walkCount G u n :=
  Finset.sum_le_sum fun _ _ => Finset.card_filter_le _ _

/-- The path count inherits the degree bound without assuming path independence. -/
theorem pathCount_le_pow (D : ℕ) (hD : ∀ v : V, G.degree v ≤ D)
    (u : V) (n : ℕ) : pathCount G u n ≤ D ^ n :=
  (pathCount_le_walkCount G u n).trans (walkCount_le_pow G D hD u n)

omit [Fintype V] [DecidableRel G.Adj] in
/-- A simple path uses exactly one more distinct vertex than its length. -/
theorem path_support_card {u v : V} (w : G.Walk u v) (hw : w.IsPath) :
    w.support.toFinset.card = w.length + 1 := by
  rw [List.toFinset_card_of_nodup hw.support_nodup, w.length_support]

omit [Fintype V] [DecidableEq V] [DecidableRel G.Adj] in
/-- Returning immediately along an edge repeats a vertex and is not a simple path. -/
theorem backtrack_not_isPath {u v : V} (h : G.Adj u v) :
    ¬ (SimpleGraph.Walk.cons h (SimpleGraph.Walk.cons h.symm .nil)).IsPath := by
  simp

/-- There are no simple paths with as many edges as there are vertices. -/
theorem pathCount_eq_zero_of_card_le (u : V) {n : ℕ} (hn : Fintype.card V ≤ n) :
    pathCount G u n = 0 := by
  apply Finset.sum_eq_zero
  intro v _
  apply Finset.card_eq_zero.mpr
  apply Finset.eq_empty_iff_forall_notMem.mpr
  intro w hw
  obtain ⟨hwn, hpath⟩ := Finset.mem_filter.mp hw
  have hlen := SimpleGraph.mem_finsetWalkLength_iff.mp hwn
  have hlt := hpath.length_lt
  omega

/-- The combinatorial weight of all simple paths of one specified length. -/
def pathWeight (u : V) (q : ℝ) (n : ℕ) : ℝ :=
  (pathCount G u n : ℝ) * q ^ (n + 1)

/-- The degree majorant charges one weight for each of the `n+1` distinct vertices. -/
theorem pathWeight_le (D : ℕ) (hD : ∀ v : V, G.degree v ≤ D)
    (u : V) {q : ℝ} (hq : 0 ≤ q) (n : ℕ) :
    pathWeight G u q n ≤ q * ((D : ℝ) * q) ^ n := by
  have hc : (pathCount G u n : ℝ) ≤ (D : ℝ) ^ n := by
    exact_mod_cast pathCount_le_pow G D hD u n
  calc
    pathWeight G u q n ≤ (D : ℝ) ^ n * q ^ (n + 1) :=
      mul_le_mul_of_nonneg_right hc (pow_nonneg hq _)
    _ = q * ((D : ℝ) * q) ^ n := by rw [mul_pow, pow_succ]; ring

/-- Explicit summability precedes use of the infinite-sum comparison. -/
theorem summable_pathWeight_tail (D : ℕ) (hD : ∀ v : V, G.degree v ≤ D)
    (u : V) {q : ℝ} (hq : 0 ≤ q) (hsmall : (D : ℝ) * q < 1) (m : ℕ) :
    Summable (fun k : ℕ => pathWeight G u q (m + k)) := by
  have hgeo := (summable_geometric_of_lt_one
    (mul_nonneg (Nat.cast_nonneg D) hq) hsmall).mul_left
      (q * ((D : ℝ) * q) ^ m)
  apply Summable.of_nonneg_of_le
    (fun k => mul_nonneg (Nat.cast_nonneg _) (pow_nonneg hq _))
    (fun k => ?_) hgeo
  change pathWeight G u q (m + k) ≤ _
  simpa only [pow_add, mul_assoc] using pathWeight_le G D hD u hq (m + k)

/-- Weighted simple paths of length at least `m` have a geometric tail.
This is a combinatorial sum, with no probability-law assumption or conclusion. -/
theorem pathWeight_tail_le (D : ℕ) (hD : ∀ v : V, G.degree v ≤ D)
    (u : V) {q : ℝ} (hq : 0 ≤ q) (hsmall : (D : ℝ) * q < 1) (m : ℕ) :
    (∑' k : ℕ, pathWeight G u q (m + k)) ≤
      q * ((D : ℝ) * q) ^ m / (1 - (D : ℝ) * q) := by
  have hgeo := (summable_geometric_of_lt_one
    (mul_nonneg (Nat.cast_nonneg D) hq) hsmall).mul_left
      (q * ((D : ℝ) * q) ^ m)
  calc
    (∑' k : ℕ, pathWeight G u q (m + k))
        ≤ ∑' k : ℕ, (q * ((D : ℝ) * q) ^ m) * ((D : ℝ) * q) ^ k :=
      (summable_pathWeight_tail G D hD u hq hsmall m).tsum_le_tsum
        (fun k => by simpa only [pow_add, mul_assoc] using
          pathWeight_le G D hD u hq (m + k)) hgeo
    _ = q * ((D : ℝ) * q) ^ m / (1 - (D : ℝ) * q) := by
      rw [tsum_mul_left, tsum_geometric_of_lt_one
        (mul_nonneg (Nat.cast_nonneg D) hq) hsmall, div_eq_mul_inv]

/-- A cutoff beyond the largest possible simple-path length leaves an empty tail. -/
theorem pathWeight_tail_eq_zero_of_card_le (u : V) (q : ℝ) {m : ℕ}
    (hm : Fintype.card V ≤ m) : (∑' k : ℕ, pathWeight G u q (m + k)) = 0 := by
  have hz (k : ℕ) : pathWeight G u q (m + k) = 0 := by
    simp [pathWeight, pathCount_eq_zero_of_card_le G u (hm.trans (Nat.le_add_right m k))]
  simp only [hz, tsum_zero]

/-- At zero weight every path has zero weight, including the stationary path. -/
@[simp] theorem pathWeight_zero (u : V) (n : ℕ) : pathWeight G u 0 n = 0 := by
  simp [pathWeight]

/-- The stationary path contains one plaquette and therefore carries one weight. -/
@[simp] theorem pathWeight_length_zero (u : V) (q : ℝ) : pathWeight G u q 0 = q := by
  simp [pathWeight]

end FiniteGraph

section Torus

variable {d L : ℕ} [NeZero L]

/-- The actual periodic plaquette graph supplies the degree bound uniformly in volume. -/
theorem torus_pathCount_le (p : TorusPlaq d L) (n : ℕ) :
    pathCount (plaqGraph d L) p n ≤ (4 * (2 * (d - 1) - 1)) ^ n :=
  pathCount_le_pow _ _ degree_le p n

omit [NeZero L] in
/-- Distinct path vertices remain distinct actual oriented plaquette tuples. -/
theorem torus_path_tuple_card {p r : TorusPlaq d L} (w : (plaqGraph d L).Walk p r)
    (hw : w.IsPath) :
    (w.support.toFinset.image plaqTuple).card = w.length + 1 := by
  rw [Finset.card_image_of_injective _ (plaqTuple_injective d L)]
  exact path_support_card _ w hw

/-- Scalar union weight used by a later two-copy activation comparison. -/
def doubledActivation (β : ℝ) : ℝ := 1 - Real.exp (-4 * β)

/-- The doubled scalar is the union formula for two copies of the uniform single-copy weight. -/
theorem doubledActivation_eq_union (β : ℝ) :
    doubledActivation β = 1 - (Real.exp (-2 * β)) ^ 2 := by
  unfold doubledActivation
  rw [pow_two, ← Real.exp_add]
  congr 2
  ring

theorem doubledActivation_nonneg {β : ℝ} (hβ : 0 ≤ β) : 0 ≤ doubledActivation β := by
  unfold doubledActivation
  exact sub_nonneg.mpr (Real.exp_le_one_iff.mpr (by linarith))

theorem doubledActivation_le_four_mul (β : ℝ) : doubledActivation β ≤ 4 * β := by
  unfold doubledActivation
  linarith [Real.add_one_le_exp (-4 * β)]

/-- The degree-20 doubled-weight test is satisfied by `beta < 1/80`. -/
theorem doubled_degree_four_lt_one {β : ℝ} (hβ : β < 1 / 80) :
    20 * doubledActivation β < 1 := by
  have h := doubledActivation_le_four_mul β
  linarith

/-- Four-dimensional weighted path tail with constants independent of the torus volume. -/
theorem torus_four_pathWeight_tail_le (p : TorusPlaq 4 L)
    {β : ℝ} (hβ : 0 ≤ β) (hsmall : β < 1 / 80) (m : ℕ) :
    (∑' k : ℕ, pathWeight (plaqGraph 4 L) p (doubledActivation β) (m + k)) ≤
      doubledActivation β * (20 * doubledActivation β) ^ m /
        (1 - 20 * doubledActivation β) := by
  apply pathWeight_tail_le (plaqGraph 4 L) 20
  · intro v
    simpa using degree_le v
  · exact doubledActivation_nonneg hβ
  · exact doubled_degree_four_lt_one hsmall

example : pathCount (plaqGraph 2 3) originPlaq 0 = 1 := pathCount_zero _ _

/-- On the nine-plaquette torus, the sixteen two-step walks include four backtracks. -/
theorem torus_two_three_walkCount_two : walkCount (plaqGraph 2 3) originPlaq 2 = 16 := by
  decide

/-- Removing those backtracks leaves twelve genuine two-step simple paths. -/
theorem torus_two_three_pathCount_two : pathCount (plaqGraph 2 3) originPlaq 2 = 12 := by
  simp only [pathCount, SimpleGraph.Walk.isPath_def]
  decide

example : pathCount (plaqGraph 2 3) originPlaq 9 = 0 := by
  apply pathCount_eq_zero_of_card_le
  decide

example : 20 * doubledActivation (1 / 160) < 1 :=
  doubled_degree_four_lt_one (by norm_num)

example : (∑' k : ℕ, pathWeight (plaqGraph 2 3) originPlaq 0 k) = 0 := by simp

#check @torus_pathCount_le
#check @torus_four_pathWeight_tail_le

assert_pure_kernel walkCount_le_pow
assert_pure_kernel path_support_card
assert_pure_kernel backtrack_not_isPath
assert_pure_kernel pathCount_eq_zero_of_card_le
assert_pure_kernel summable_pathWeight_tail
assert_pure_kernel pathWeight_tail_le
assert_pure_kernel torus_pathCount_le
assert_pure_kernel torus_path_tuple_card
assert_pure_kernel pathWeight_length_zero
assert_pure_kernel doubledActivation_eq_union
assert_pure_kernel torus_four_pathWeight_tail_le
assert_pure_kernel torus_two_three_walkCount_two
assert_pure_kernel torus_two_three_pathCount_two

end Torus
end PhysProof.WilsonPlaquettePaths
