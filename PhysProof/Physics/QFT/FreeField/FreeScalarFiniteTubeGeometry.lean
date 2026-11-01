import PhysProof.Physics.QFT.FreeField.FreeScalarSeparatedCovarianceNonzero

/-!
# Finite timelike tubes with growing invariant separation

The original Minkowski regions have increasing all-pairs Lorentz separation
from the unit box, while their strict endpoint diamonds contain a fixed remote
box. Chronological containment is proved; no timelike-envelope theorem or
operator approximation is asserted.
-/

noncomputable section
open Set Filter Metric
open scoped Topology
namespace PhysProof.FreeScalarFiniteTubeGeometry
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero
open FreeScalarMassiveJointSupport FreeScalarLocalityBoundaryMatching

/-- A thin finite tube whose center and time length grow together. -/
def tube (T : ℝ) : Set MinkowskiSpace :=
  {q | |q 0| < T ∧ |q 1 - (T + 16)| < 1 / 4 ∧ |q 2| < 1 / 4 ∧ |q 3| < 1 / 4}

def tubeCenter (T : ℝ) : MinkowskiSpace := ![0, T + 16, 0, 0]
def pastEndpoint (T : ℝ) : MinkowskiSpace := ![-(T - 1), T + 16, 0, 0]
def futureEndpoint (T : ℝ) : MinkowskiSpace := ![T - 1, T + 16, 0, 0]

theorem tube_open (T : ℝ) : IsOpen (tube T) :=
  (isOpen_lt (by fun_prop : Continuous (fun q : MinkowskiSpace => |q 0|)) continuous_const).inter
    ((isOpen_lt (by fun_prop : Continuous (fun q : MinkowskiSpace => |q 1 - (T + 16)|))
      continuous_const).inter
      ((isOpen_lt (by fun_prop : Continuous (fun q : MinkowskiSpace => |q 2|))
        continuous_const).inter
        (isOpen_lt (by fun_prop : Continuous (fun q : MinkowskiSpace => |q 3|)) continuous_const)))

theorem tube_bounded {T : ℝ} (hT : 8 ≤ T) : Bornology.IsBounded (tube T) := by
  apply (Metric.isBounded_ball (x := tubeCenter T) (r := T + 1)).subset
  intro q hq
  rw [mem_ball, dist_eq_norm, pi_norm_lt_iff (by linarith : 0 < T + 1)]
  have h0 := hq.1
  have h1 := hq.2.1
  have h2 := hq.2.2.1
  have h3 := hq.2.2.2
  intro i
  fin_cases i
  · change |q 0 - 0| < T + 1
    rw [sub_zero]
    linarith
  · change |q 1 - (T + 16)| < T + 1
    linarith
  · change |q 2 - 0| < T + 1
    rw [sub_zero]
    linarith
  · change |q 3 - 0| < T + 1
    rw [sub_zero]
    linarith

theorem center_mem_tube {T : ℝ} (hT : 8 ≤ T) : tubeCenter T ∈ tube T := by
  norm_num [tube, tubeCenter, Matrix.cons_val_two, Matrix.cons_val_three]
  linarith

theorem tube_nonempty {T : ℝ} (hT : 8 ≤ T) : (tube T).Nonempty :=
  ⟨tubeCenter T, center_mem_tube hT⟩

/-- The entire closed central segment, including both strict interior endpoints. -/
theorem vertical_segment_mem {T s : ℝ} (hs : s ∈ Icc (-(T - 1)) (T - 1)) :
    (![s, T + 16, 0, 0] : MinkowskiSpace) ∈ tube T := by
  have hab : |s| ≤ T - 1 := abs_le.mpr hs
  norm_num [tube, Matrix.cons_val_two, Matrix.cons_val_three]
  linarith

theorem endpoints_mem {T : ℝ} (hT : 8 ≤ T) :
    pastEndpoint T ∈ tube T ∧ futureEndpoint T ∈ tube T := by
  constructor
  · exact vertical_segment_mem ⟨le_refl _, by linarith⟩
  · exact vertical_segment_mem ⟨by linarith, le_refl _⟩

/-- Separation uses the original Lorentz form and original coordinate regions. -/
theorem tube_separation {T : ℝ} (hT : 8 ≤ T) :
    ∀ a ∈ box, ∀ q ∈ tube T, T < lorentzInner (a - q) (a - q) := by
  intro a ha q hq
  have ha0 := abs_lt.mp (ha 0)
  have ha1 := abs_lt.mp (ha 1)
  have hq0 := abs_lt.mp hq.1
  have hq1 := abs_lt.mp hq.2.1
  have ht : (a 0 - q 0) ^ 2 < (T + 1) ^ 2 := by nlinarith
  have hs : (T + 59 / 4) ^ 2 < (a 1 - q 1) ^ 2 := by nlinarith
  rw [lorentz_square]
  simp only [Pi.sub_apply]
  nlinarith [sq_nonneg (a 2 - q 2), sq_nonneg (a 3 - q 3)]

theorem tube_locality {T : ℝ} (hT : 8 ≤ T) : tube T ⊆ causalComplement box := by
  intro q hq a ha
  rw [FreeScalarLocalityNeighborhood.lorentz_sub_comm]
  exact lt_trans (by linarith : 0 < T) (tube_separation hT a ha q hq)

/-- The Euclidean spatial norm is bounded by the three-coordinate L1 norm. -/
theorem spatial_norm_le_l1 (q : MinkowskiSpace) :
    ‖spatialPart q‖ ≤ |q 1| + |q 2| + |q 3| := by
  have hs : ‖spatialPart q‖ ^ 2 = (q 1) ^ 2 + (q 2) ^ 2 + (q 3) ^ 2 := by
    simpa [spatialPart, Fin.sum_univ_three] using EuclideanSpace.real_norm_sq_eq (spatialPart q)
  nlinarith [norm_nonneg (spatialPart q), abs_nonneg (q 1), abs_nonneg (q 2),
    abs_nonneg (q 3), sq_abs (q 1), sq_abs (q 2), sq_abs (q 3),
    mul_nonneg (abs_nonneg (q 1)) (abs_nonneg (q 2)),
    mul_nonneg (abs_nonneg (q 1)) (abs_nonneg (q 3)),
    mul_nonneg (abs_nonneg (q 2)) (abs_nonneg (q 3))]

/-- The fixed remote box lies strictly inside the central endpoint diamond. -/
theorem diamond_margin {T : ℝ} (hT : 8 ≤ T) {a : MinkowskiSpace} (ha : a ∈ separatedBox) :
    |a 0| + ‖spatialPart (a - tubeCenter T)‖ < T - 1 := by
  have h0 := ha 0
  have h1 := ha 1
  have h2 := ha 2
  have h3 := ha 3
  norm_num [separatedCenter, Matrix.cons_val_two, Matrix.cons_val_three] at h0 h1 h2 h3
  have hb : |a 1 - (T + 16)| ≤ |a 1 - 24| + (T - 8) := by
    calc
      _ = |(a 1 - 24) + (8 - T)| := congrArg abs (by ring)
      _ ≤ |a 1 - 24| + |8 - T| := abs_add_le _ _
      _ = _ := by rw [abs_of_nonpos (show 8 - T ≤ 0 by linarith)]; ring
  have hn := spatial_norm_le_l1 (a - tubeCenter T)
  change ‖spatialPart (a - tubeCenter T)‖ ≤
    |a 1 - (T + 16)| + |a 2 - 0| + |a 3 - 0| at hn
  simp only [sub_zero] at hn
  linarith

/-- These are the actual strict future-timelike endpoint inequalities.
They do not assert membership in a timelike envelope of local algebras. -/
theorem separatedBox_in_diamond {T : ℝ} (hT : 8 ≤ T) :
    ∀ a ∈ separatedBox, FutureTimelike (a - pastEndpoint T) ∧
      FutureTimelike (futureEndpoint T - a) := by
  intro a ha
  have h := diamond_margin hT ha
  have hm : spatialPart (a - pastEndpoint T) = spatialPart (a - tubeCenter T) := by
    ext i; fin_cases i <;> simp [spatialPart, pastEndpoint, tubeCenter]
  have hp : spatialPart (futureEndpoint T - a) = -spatialPart (a - tubeCenter T) := by
    ext i; fin_cases i <;> simp [spatialPart, futureEndpoint, tubeCenter]
  constructor
  · change ‖spatialPart (a - pastEndpoint T)‖ < (a - pastEndpoint T) 0
    rw [hm]
    simp only [Pi.sub_apply, pastEndpoint, Matrix.cons_val_zero]
    linarith [neg_abs_le (a 0)]
  · change ‖spatialPart (futureEndpoint T - a)‖ < (futureEndpoint T - a) 0
    rw [hp, norm_neg]
    simp only [Pi.sub_apply, futureEndpoint, Matrix.cons_val_zero]
    linarith [le_abs_self (a 0)]

/-- Chronological containment does not imply inclusion in the thin tube itself. -/
theorem center_not_mem_tube {T : ℝ} (hT : 9 ≤ T) : separatedCenter ∉ tube T := by
  intro h
  have hh := abs_lt.mp h.2.1
  norm_num [separatedCenter] at hh
  linarith

def tubeSequence (n : ℕ) : Set MinkowskiSpace := tube ((n : ℝ) + 8)
def separation (n : ℕ) : ℝ := Real.sqrt ((n : ℝ) + 8)

theorem separation_pos (n : ℕ) : 0 < separation n := Real.sqrt_pos.mpr (by positivity)

theorem separation_sq (n : ℕ) : separation n ^ 2 = (n : ℝ) + 8 :=
  Real.sq_sqrt (by positivity)

theorem sequence_separation (n : ℕ) : ∀ a ∈ box, ∀ q ∈ tubeSequence n,
    separation n ^ 2 ≤ lorentzInner (a - q) (a - q) := by
  rw [separation_sq]
  have hn : 8 ≤ (n : ℝ) + 8 := by have := Nat.cast_nonneg (α := ℝ) n; linarith
  exact fun a ha q hq => (tube_separation hn a ha q hq).le

theorem separation_tendsto : Tendsto separation atTop atTop :=
  Real.tendsto_sqrt_atTop.comp
    (tendsto_atTop_add_const_right atTop 8 (tendsto_natCast_atTop_atTop (R := ℝ)))

theorem rate_tendsto_zero {Δ : ℝ} (hΔ : 0 < Δ) :
    Tendsto (fun n => Real.exp (-Δ * separation n)) atTop (𝓝 0) := by
  have ht := tendsto_neg_atTop_atBot.comp (separation_tendsto.const_mul_atTop hΔ)
  exact Real.tendsto_exp_atBot.comp (by simpa only [neg_mul] using! ht)

#check tube
#check separatedBox_in_diamond
example : tubeCenter 8 ∈ tube 8 := center_mem_tube (by norm_num)
example : separatedCenter ∉ tube 9 := center_not_mem_tube (by norm_num)

assert_pure_kernel tube
assert_pure_kernel tubeCenter
assert_pure_kernel pastEndpoint
assert_pure_kernel futureEndpoint
assert_pure_kernel tube_open
assert_pure_kernel tube_bounded
assert_pure_kernel center_mem_tube
assert_pure_kernel tube_nonempty
assert_pure_kernel vertical_segment_mem
assert_pure_kernel endpoints_mem
assert_pure_kernel tube_separation
assert_pure_kernel tube_locality
assert_pure_kernel spatial_norm_le_l1
assert_pure_kernel diamond_margin
assert_pure_kernel separatedBox_in_diamond
assert_pure_kernel center_not_mem_tube
assert_pure_kernel tubeSequence
assert_pure_kernel separation
assert_pure_kernel separation_pos
assert_pure_kernel separation_sq
assert_pure_kernel sequence_separation
assert_pure_kernel separation_tendsto
assert_pure_kernel rate_tendsto_zero
#print axioms tube_separation
#print axioms separatedBox_in_diamond
#print axioms center_not_mem_tube
#print axioms rate_tendsto_zero
end PhysProof.FreeScalarFiniteTubeGeometry
