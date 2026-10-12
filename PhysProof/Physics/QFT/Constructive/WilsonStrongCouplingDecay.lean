import PhysProof.Physics.QFT.Constructive.WilsonCovarianceComparison
import PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectionBound
import PhysProof.Physics.QFT.Constructive.WilsonTorusGauge
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# Finite-volume strong-coupling covariance decay

The actual Wilson covariance comparison and actual union-mark connection tail
combine into a geometric estimate in the extended plaquette-graph separation
cutoff. In four dimensions the constants are uniform in the gauge rank and
torus side length when the source support cardinality is bounded. A positive
coupling below `1/80` gives an explicit positive exponential rate; the fixed
interval `[0,1/160]` admits rate `log 2`, including zero coupling.

The concrete side-four two-dimensional SU(2) controls use full gauge-invariant
plaquette observables and their four-link supports. Their starting touching set
has five plaquettes, giving connection bound `1/72` and covariance bound `1/36`.
No positive cross-covariance, infinite-volume limit, continuum limit, or mass gap
is asserted.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonStrongCouplingDecay

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs ActivatedPlaquette
open LatticeRectangle WilsonPlaquetteGraph WilsonPlaquettePaths WilsonActivatedConnectivity
open WilsonActivatedConnectionBound WilsonCovarianceComparison WilsonTorusGauge
open scoped ENNReal

variable {N d L : ℕ} [NeZero L]

/-- Real-valued form of the actual connection probability estimate. -/
theorem connection_probability_real_le {β : ℝ} (hβ : 0 ≤ β)
    (hsmall : (degreeBound d : ℝ) * activationBound (2 * β) < 1)
    (S T : Finset (Edge d L)) (hST : Disjoint S T) (m : ℕ) (hsep : SeparatedAt S T m) :
    (unionJoint (N := N) (torusPlaquettes d L) β).real
      (Set.univ ×ˢ {C | Connected C S T}) ≤
        (touching S).card * activationBound (2 * β) *
          ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m /
            (1 - (degreeBound d : ℝ) * activationBound (2 * β)) := by
  have hq : 0 ≤ activationBound (2 * β) := activationBound_nonneg (by linarith)
  have hden : 0 ≤ 1 - (degreeBound d : ℝ) * activationBound (2 * β) := by linarith
  exact ENNReal.toReal_le_of_le_ofReal (by positivity)
    (unionJoint_connection_probability_le hβ hsmall S T hST m hsep)

/-- Geometric decay for actual Wilson covariance at an actual separation cutoff. -/
theorem abs_covariance_geometric (S T : Finset (Edge d L)) (hST : Disjoint S T)
    (m : ℕ) (hsep : SeparatedAt S T m) {β : ℝ} (hβ : 0 ≤ β)
    (hsmall : (degreeBound d : ℝ) * activationBound (2 * β) < 1)
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes d L) β)| ≤
      2 * MF * MG * (touching S).card * activationBound (2 * β) *
        ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m /
          (1 - (degreeBound d : ℝ) * activationBound (2 * β)) := by
  calc
    _ ≤ 2 * MF * MG * (unionJoint (N := N) (torusPlaquettes d L) β).real
        (Set.univ ×ˢ {C | Connected C S T}) :=
      abs_covariance_le_connection S T hβ hF hG hFS hGT hMF hMG hFb hGb
    _ ≤ 2 * MF * MG * ((touching S).card * activationBound (2 * β) *
        ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m /
          (1 - (degreeBound d : ℝ) * activationBound (2 * β))) :=
      mul_le_mul_of_nonneg_left (connection_probability_real_le hβ hsmall S T hST m hsep)
        (by positivity)
    _ = _ := by ring

/-- Four-dimensional incidence gives a prefactor independent of rank and volume. -/
theorem abs_covariance_four_geometric (S T : Finset (Edge 4 L)) (hST : Disjoint S T)
    (m : ℕ) (hsep : SeparatedAt S T m) {K : ℕ} (hK : S.card ≤ K)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β < 1 / 80)
    {F G : ConfigSpace N (Edge 4 L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      MF * MG * (12 * K * activationBound (2 * β) /
        (1 - 20 * activationBound (2 * β))) * (20 * activationBound (2 * β)) ^ m := by
  let q := activationBound (2 * β)
  have hq : 0 ≤ q := activationBound_nonneg (by linarith)
  have hs : 20 * q < 1 := by
    simpa [q, activationBound_two_mul, doubledActivation] using doubled_degree_four_lt_one hβsmall
  have hc : (touching S).card ≤ K * 6 := by
    apply (card_touching_le S).trans
    simpa using Nat.mul_le_mul_right 6 hK
  have hcr : ((touching S).card : ℝ) ≤ (K : ℝ) * 6 := by exact_mod_cast hc
  have h := abs_covariance_geometric S T hST m hsep hβ
    (by simpa [degreeBound, q] using hs) hF hG hFS hGT hMF hMG hFb hGb
  apply h.trans
  change 2 * MF * MG * (touching S).card * q * (20 * q) ^ m / (1 - 20 * q) ≤ _
  calc
    _ ≤ 2 * MF * MG * ((K : ℝ) * 6) * q * (20 * q) ^ m / (1 - 20 * q) := by
      apply div_le_div_of_nonneg_right _ (by linarith)
      apply mul_le_mul_of_nonneg_right _ (pow_nonneg (by positivity) _)
      apply mul_le_mul_of_nonneg_right _ hq
      exact mul_le_mul_of_nonneg_left hcr (by positivity)
    _ = _ := by dsimp [q]; ring

/-- The explicit exponential rate for the four-dimensional union activity. -/
def decayRate (β : ℝ) : ℝ := -Real.log (20 * activationBound (2 * β))

/-- Strictly positive coupling supplies a positive union activity. -/
theorem union_activity_pos {β : ℝ} (hβ : 0 < β) : 0 < activationBound (2 * β) := by
  rw [activationBound_two_mul]
  have h : Real.exp (-4 * β) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  linarith

theorem decayRate_pos {β : ℝ} (hβ : 0 < β) (hβsmall : β < 1 / 80) : 0 < decayRate β := by
  have hq := union_activity_pos hβ
  have hs : 20 * activationBound (2 * β) < 1 := by
    simpa [activationBound_two_mul, doubledActivation] using doubled_degree_four_lt_one hβsmall
  exact neg_pos.mpr (Real.log_neg (by positivity) hs)

/-- The geometric factor is exactly the exponential at this positive coupling. -/
theorem geometric_eq_exp_rate {β : ℝ} (hβ : 0 < β) (m : ℕ) :
    (20 * activationBound (2 * β)) ^ m = Real.exp (-decayRate β * (m : ℝ)) := by
  have hr : 0 < 20 * activationBound (2 * β) := by
    have := union_activity_pos hβ
    positivity
  have he : -decayRate β * (m : ℝ) = (m : ℝ) * Real.log (20 * activationBound (2 * β)) := by
    unfold decayRate
    ring
  rw [he, Real.exp_nat_mul, Real.exp_log hr]

/-- Actual four-dimensional covariance with an explicit positive exponential rate. -/
theorem abs_covariance_four_exponential (S T : Finset (Edge 4 L)) (hST : Disjoint S T)
    (m : ℕ) (hsep : SeparatedAt S T m) {K : ℕ} (hK : S.card ≤ K)
    {β : ℝ} (hβ : 0 < β) (hβsmall : β < 1 / 80)
    {F G : ConfigSpace N (Edge 4 L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      MF * MG * (12 * K * activationBound (2 * β) /
        (1 - 20 * activationBound (2 * β))) * Real.exp (-decayRate β * (m : ℝ)) := by
  rw [← geometric_eq_exp_rate hβ]
  exact abs_covariance_four_geometric S T hST m hsep hK hβ.le hβsmall
    hF hG hFS hGT hMF hMG hFb hGb

/-- The fixed subinterval gives a uniform prefactor for all support bounds K. -/
theorem four_prefactor_le {β : ℝ} (_hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) (K : ℕ) :
    12 * K * activationBound (2 * β) / (1 - 20 * activationBound (2 * β)) ≤
      3 * K / 5 := by
  let q := activationBound (2 * β)
  have hq : q ≤ 1 / 40 := by
    have h := activationBound_le_two_mul (2 * β)
    dsimp [q]
    linarith
  have hden : 0 < 1 - 20 * q := by linarith
  have hKq : (K : ℝ) * q ≤ (K : ℝ) / 40 := by
    nlinarith [mul_le_mul_of_nonneg_left hq (Nat.cast_nonneg K : (0 : ℝ) ≤ K)]
  change 12 * K * q / (1 - 20 * q) ≤ 3 * K / 5
  apply (div_le_iff₀ hden).mpr
  nlinarith

/-- The fixed comparison rate is strictly positive. -/
theorem log_two_pos : 0 < Real.log 2 := Real.log_pos (by norm_num)

theorem half_pow_eq_exp (m : ℕ) :
    (1 / 2 : ℝ) ^ m = Real.exp (-Real.log 2 * (m : ℝ)) := by
  rw [mul_comm, Real.exp_nat_mul, Real.exp_neg, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
  simp

/-- Uniform constants on [0,1/160], including the zero-coupling endpoint. -/
theorem abs_covariance_four_uniform (S T : Finset (Edge 4 L)) (hST : Disjoint S T)
    (m : ℕ) (hsep : SeparatedAt S T m) {K : ℕ} (hK : S.card ≤ K)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160)
    {F G : ConfigSpace N (Edge 4 L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      MF * MG * (3 * K / 5) * Real.exp (-Real.log 2 * (m : ℝ)) := by
  by_cases hz : β = 0
  · subst β
    rw [covariance_zero_coupling S T hST hF hG hFS hGT hMF hMG hFb hGb, abs_zero]
    positivity
  have hq : 0 ≤ activationBound (2 * β) := activationBound_nonneg (by linarith)
  have hhalf : 20 * activationBound (2 * β) ≤ 1 / 2 := by
    have h := activationBound_le_two_mul (2 * β)
    linarith
  have hp : (20 * activationBound (2 * β)) ^ m ≤ (1 / 2 : ℝ) ^ m :=
    pow_le_pow_left₀ (by positivity) hhalf m
  have h := abs_covariance_four_geometric S T hST m hsep hK hβ (by linarith)
    hF hG hFS hGT hMF hMG hFb hGb
  apply h.trans
  rw [← half_pow_eq_exp]
  exact mul_le_mul
    (mul_le_mul_of_nonneg_left (four_prefactor_le hβ hβsmall K) (mul_nonneg hMF hMG))
    hp (pow_nonneg (by positivity) _) (by positivity)

/-! ## Full plaquette-observable controls on the actual side-four torus -/

/-- The full supports from the gauge module have a genuine positive separation cutoff. -/
theorem square_separated_one :
    SeparatedAt (plaqEdges originSquare) (plaqEdges displacedSquare) 1 := by
  intro p hp r hr
  have hpr : p ≠ r := by
    intro h
    subst r
    exact Finset.disjoint_left.mp square_touching_disjoint hp hr
  exact Order.one_le_iff_pos.mpr ((plaqGraph 2 4).edist_pos_of_ne hpr)

/-- Five starting plaquettes give this actual connection bound, rather than a single-link bound. -/
theorem square_connection_le_one_over_72 :
    unionJoint (N := 2) (torusPlaquettes 2 4) (1 / 160)
      (Set.univ ×ˢ {C | Connected C (plaqEdges originSquare) (plaqEdges displacedSquare)}) ≤
        ENNReal.ofReal (1 / 72) := by
  let q := activationBound (2 * (1 / 160 : ℝ))
  have hq0 : 0 ≤ q := activationBound_nonneg (by norm_num)
  have hq : q ≤ 1 / 40 := by
    dsimp [q]
    exact (activationBound_le_two_mul _).trans (by norm_num)
  have hs : 4 * q < 1 := by linarith
  have hden : 0 < 1 - 4 * q := by linarith
  have h := unionJoint_connection_probability_le (N := 2) (by norm_num : (0 : ℝ) ≤ 1 / 160)
    (by simpa [degreeBound, q] using hs) (plaqEdges originSquare) (plaqEdges displacedSquare)
    square_supports_disjoint 1 square_separated_one
  apply h.trans (ENNReal.ofReal_le_ofReal ?_)
  rw [square_touching_card.1]
  change 5 * q * (4 * q) ^ 1 / (1 - 4 * q) ≤ 1 / 72
  rw [pow_one]
  apply (div_le_iff₀ hden).mpr
  have hq2 : q * q ≤ (1 / 40 : ℝ) * (1 / 40) := mul_self_le_mul_self hq0 hq
  nlinarith

/-- The actual gauge-invariant SU(2) plaquette pair satisfies a nontrivial covariance bound. -/
theorem square_covariance_le_one_over_36 :
    |covariance originObservable displacedObservable
      (wilsonGibbs (torusPlaquettes 2 4) (1 / 160))| ≤ 1 / 36 := by
  have hc : (unionJoint (N := 2) (torusPlaquettes 2 4) (1 / 160)).real
      (Set.univ ×ˢ {C | Connected C (plaqEdges originSquare) (plaqEdges displacedSquare)}) ≤
        1 / 72 :=
    ENNReal.toReal_le_of_le_ofReal (by norm_num) square_connection_le_one_over_72
  have h := abs_covariance_le_connection (plaqEdges originSquare) (plaqEdges displacedSquare)
    (by norm_num : (0 : ℝ) ≤ 1 / 160) continuous_originObservable.measurable
    continuous_displacedObservable.measurable originObservable_dependsOn
    displacedObservable_dependsOn
    (by norm_num : (0 : ℝ) ≤ 1) (by norm_num : (0 : ℝ) ≤ 1)
    abs_originObservable_le_one abs_displacedObservable_le_one
  norm_num at h
  linarith

/-- The same genuine observable pair has zero covariance at zero coupling. -/
theorem square_covariance_zero :
    covariance originObservable displacedObservable (wilsonGibbs (torusPlaquettes 2 4) 0) = 0 :=
  covariance_zero_coupling _ _ square_supports_disjoint continuous_originObservable.measurable
    continuous_displacedObservable.measurable originObservable_dependsOn
    displacedObservable_dependsOn
    (by norm_num : (0 : ℝ) ≤ 1) (by norm_num : (0 : ℝ) ≤ 1)
    abs_originObservable_le_one abs_displacedObservable_le_one

#check @abs_covariance_geometric
#check @abs_covariance_four_exponential
#check @abs_covariance_four_uniform
#check @square_covariance_le_one_over_36

example : 0 < decayRate (1 / 160) := decayRate_pos (by norm_num) (by norm_num)
example : (20 * activationBound (2 * (1 / 160 : ℝ))) ^ 3 =
    Real.exp (-decayRate (1 / 160) * 3) := by
  simpa using geometric_eq_exp_rate (by norm_num : (0 : ℝ) < 1 / 160) 3
example : (1 / 2 : ℝ) ^ 0 = Real.exp (-Real.log 2 * (0 : ℝ)) := by
  norm_num
example : (touching (plaqEdges originSquare)).card = 5 := square_touching_card.1

assert_no_sorry abs_covariance_geometric
assert_no_sorry abs_covariance_four_geometric
assert_no_sorry abs_covariance_four_exponential
assert_no_sorry abs_covariance_four_uniform
assert_no_sorry square_connection_le_one_over_72
assert_no_sorry square_covariance_le_one_over_36

assert_pure_kernel connection_probability_real_le
assert_pure_kernel abs_covariance_geometric
assert_pure_kernel abs_covariance_four_geometric
assert_pure_kernel union_activity_pos
assert_pure_kernel decayRate_pos
assert_pure_kernel geometric_eq_exp_rate
assert_pure_kernel abs_covariance_four_exponential
assert_pure_kernel four_prefactor_le
assert_pure_kernel log_two_pos
assert_pure_kernel half_pow_eq_exp
assert_pure_kernel abs_covariance_four_uniform
assert_pure_kernel square_separated_one
assert_pure_kernel square_connection_le_one_over_72
assert_pure_kernel square_covariance_le_one_over_36
assert_pure_kernel square_covariance_zero

#print axioms abs_covariance_four_exponential
#print axioms abs_covariance_four_uniform
#print axioms square_covariance_le_one_over_36

end PhysProof.WilsonStrongCouplingDecay
