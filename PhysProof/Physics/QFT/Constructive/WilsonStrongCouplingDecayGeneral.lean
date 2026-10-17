import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecay
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

/-!
# General-dimension strong-coupling covariance decay

`WilsonStrongCouplingDecay` specialises the geometric covariance bound
`abs_covariance_geometric` to four dimensions, where the plaquette-graph degree
constant is `degreeBound 4 = 20` and the coupling thresholds `1/80` and `1/160`
are quoted as numerals. This module keeps the same finite-torus estimate but
lets the dimension `d ≥ 2` vary: the rate `decayRateGen d β` is
`-log (degreeBound d · activationBound (2β))`, and the two thresholds are
DERIVED from the uniform activity bound `activationBound β ≤ 2β` as
`β < 1/(4·degreeBound d)` (positive rate) and `β ≤ 1/(8·degreeBound d)`
(rate `log 2` with a prefactor independent of rank and volume). At `d = 4`
these are exactly `1/80` and `1/160`, and `decayRateGen 4 β = decayRate β`
is proved so that the four-dimensional rate and the general rate are one number.

What is claimed: for the Wilson Gibbs measure on the fixed finite torus
`TorusPlaq d L` with `d ≥ 2`, for measurable bounded observables whose supports
are disjoint edge sets at separation cutoff `m` in the extended plaquette-graph
metric, the covariance is bounded by an explicit prefactor times
`exp (-decayRateGen d β · m)`; on the fixed interval `[0, 1/(8·degreeBound d)]`
the rate is `log 2` and the prefactor is `2·K·(2(d-1))/degreeBound d`, which
at `d = 4` is the previous `3K/5`. The zero-coupling endpoint is included
through `covariance_zero_coupling`.

What is NOT claimed: no infinite-volume limit, no continuum limit, no spectral
or transfer-matrix statement, no mass gap, no positivity of any covariance, no
statement for `d ≤ 1`. The dimension restriction is not cosmetic: `degreeBound d`
is a truncated natural-number expression `4·(2(d-1)-1)` that equals `0` for
`d ≤ 1`, so `decayRateGen d β = -log 0 = 0` there; the control
`decayRateGen 1 β = 0` records this degeneracy explicitly and every positivity
statement carries `2 ≤ d` and `0 < β`.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonStrongCouplingDecayGeneral

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs ActivatedPlaquette
open LatticeRectangle WilsonPlaquetteGraph WilsonPlaquettePaths WilsonActivatedConnectivity
open WilsonActivatedConnectionBound WilsonCovarianceComparison WilsonTorusGauge
open WilsonStrongCouplingDecay
open scoped ENNReal

variable {N d L : ℕ} [NeZero L]

/-! ## The degree constant in dimension `d` -/

/-- For `d ≥ 2` the plaquette-graph degree constant `4·(2(d-1)-1)` is positive;
this is the only place where the natural-number truncation in `degreeBound` is
discharged, and it fails for `d ≤ 1`. -/
theorem degreeBound_pos_of_two_le (hd : 2 ≤ d) : 0 < degreeBound d := by
  unfold degreeBound
  omega

/-- Real-cast form of `degreeBound_pos_of_two_le`. -/
theorem degreeBound_real_pos_of_two_le (hd : 2 ≤ d) : (0 : ℝ) < degreeBound d := by
  exact_mod_cast degreeBound_pos_of_two_le hd

/-- The plaquette-graph degree constant in two dimensions: `4·(2·(2-1)-1) = 4`.
This is the smallest dimension where the constant is positive. -/
theorem degreeBound_two : degreeBound 2 = 4 := by decide
/-- The plaquette-graph degree constant in three dimensions: `4·(2·(3-1)-1) = 12`. -/
theorem degreeBound_three : degreeBound 3 = 12 := by decide
/-- The plaquette-graph degree constant in four dimensions: `4·(2·(4-1)-1) = 20`,
the numeral that `WilsonStrongCouplingDecay` pins into `decayRate` and the
thresholds `1/80 = 1/(4·20)` and `1/160 = 1/(8·20)`. -/
theorem degreeBound_four : degreeBound 4 = 20 := by decide

/-! ## The general exponential rate -/

/-- The exponential rate in dimension `d`: minus the logarithm of the product of
the degree constant with the union activity `activationBound (2β)`. Only
meaningful for `d ≥ 2` (see the module docstring). -/
def decayRateGen (d : ℕ) (β : ℝ) : ℝ :=
  -Real.log ((degreeBound d : ℝ) * activationBound (2 * β))

/-- In four dimensions the general rate is literally the previously defined
`decayRate`, so the two names denote one number. -/
theorem decayRateGen_four_eq_decayRate (β : ℝ) : decayRateGen 4 β = decayRate β := by
  unfold decayRateGen decayRate
  norm_num [degreeBound]

/-! ## Derived coupling thresholds -/

/-- Strict threshold: below `1/(4·degreeBound d)` the geometric ratio is below `1`.
Derived from `activationBound β ≤ 2β`, not asserted. -/
theorem small_coupling_of_lt_threshold (hd : 2 ≤ d) {β : ℝ} (_hβ : 0 ≤ β)
    (hβsmall : β < 1 / (4 * (degreeBound d : ℝ))) :
    (degreeBound d : ℝ) * activationBound (2 * β) < 1 := by
  have hD : (0 : ℝ) < degreeBound d := degreeBound_real_pos_of_two_le hd
  have hq : activationBound (2 * β) ≤ 4 * β := by
    have h := activationBound_le_two_mul (2 * β)
    linarith
  have h4 : β * (4 * (degreeBound d : ℝ)) < 1 := (lt_div_iff₀ (by positivity)).mp hβsmall
  have hDq : (degreeBound d : ℝ) * activationBound (2 * β) ≤ (degreeBound d : ℝ) * (4 * β) :=
    mul_le_mul_of_nonneg_left hq hD.le
  linarith

/-- Weak threshold: on `[0, 1/(8·degreeBound d)]` the geometric ratio is at most `1/2`.
Derived from `activationBound β ≤ 2β`, not asserted. -/
theorem small_coupling_half_of_le_threshold (hd : 2 ≤ d) {β : ℝ} (_hβ : 0 ≤ β)
    (hβsmall : β ≤ 1 / (8 * (degreeBound d : ℝ))) :
    (degreeBound d : ℝ) * activationBound (2 * β) ≤ 1 / 2 := by
  have hD : (0 : ℝ) < degreeBound d := degreeBound_real_pos_of_two_le hd
  have hq : activationBound (2 * β) ≤ 4 * β := by
    have h := activationBound_le_two_mul (2 * β)
    linarith
  have h8 : β * (8 * (degreeBound d : ℝ)) ≤ 1 := (le_div_iff₀ (by positivity)).mp hβsmall
  have hDq : (degreeBound d : ℝ) * activationBound (2 * β) ≤ (degreeBound d : ℝ) * (4 * β) :=
    mul_le_mul_of_nonneg_left hq hD.le
  linarith

/-- The geometric factor is exactly the exponential of the general rate whenever
the ratio is positive. -/
theorem geometric_eq_exp_rateGen {β : ℝ}
    (hpos : 0 < (degreeBound d : ℝ) * activationBound (2 * β)) (m : ℕ) :
    ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m =
      Real.exp (-decayRateGen d β * (m : ℝ)) := by
  have he : -decayRateGen d β * (m : ℝ) =
      (m : ℝ) * Real.log ((degreeBound d : ℝ) * activationBound (2 * β)) := by
    unfold decayRateGen
    ring
  rw [he, Real.exp_nat_mul, Real.exp_log hpos]

/-- Positive ratio at positive coupling in dimension `d ≥ 2`. -/
theorem ratio_pos (hd : 2 ≤ d) {β : ℝ} (hβ : 0 < β) :
    0 < (degreeBound d : ℝ) * activationBound (2 * β) :=
  mul_pos (degreeBound_real_pos_of_two_le hd) (union_activity_pos hβ)

/-- The general rate is strictly positive for `d ≥ 2`, `0 < β < 1/(4·degreeBound d)`. -/
theorem decayRateGen_pos (hd : 2 ≤ d) {β : ℝ} (hβ : 0 < β)
    (hβsmall : β < 1 / (4 * (degreeBound d : ℝ))) : 0 < decayRateGen d β :=
  neg_pos.mpr (Real.log_neg (ratio_pos hd hβ) (small_coupling_of_lt_threshold hd hβ.le hβsmall))

/-! ## Covariance decay in dimension `d ≥ 2` -/

/-- Finite-torus covariance decay with an explicit positive exponential rate in
dimension `d ≥ 2` at coupling `0 < β < 1/(4·degreeBound d)`. -/
theorem abs_covariance_general_exponential (hd : 2 ≤ d)
    (S T : Finset (Edge d L)) (hST : Disjoint S T)
    (m : ℕ) (hsep : SeparatedAt S T m)
    {β : ℝ} (hβ : 0 < β) (hβsmall : β < 1 / (4 * (degreeBound d : ℝ)))
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes d L) β)| ≤
      2 * MF * MG * (touching S).card * activationBound (2 * β) /
        (1 - (degreeBound d : ℝ) * activationBound (2 * β)) *
          Real.exp (-decayRateGen d β * (m : ℝ)) := by
  have hsmall := small_coupling_of_lt_threshold hd hβ.le hβsmall
  calc
    _ ≤ 2 * MF * MG * (touching S).card * activationBound (2 * β) *
        ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m /
          (1 - (degreeBound d : ℝ) * activationBound (2 * β)) :=
      abs_covariance_geometric S T hST m hsep hβ.le hsmall hF hG hFS hGT hMF hMG hFb hGb
    _ = _ := by
      rw [← geometric_eq_exp_rateGen (ratio_pos hd hβ) m]
      ring

/-- On `[0, 1/(8·degreeBound d)]` the prefactor is bounded by
`2·K·(2(d-1))/degreeBound d`, independent of the gauge rank and the torus side.
At `d = 4` this is `2·K·6/20 = 3K/5`, the previous four-dimensional constant. -/
theorem general_prefactor_le (hd : 2 ≤ d) (S : Finset (Edge d L)) {K : ℕ} (hK : S.card ≤ K)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / (8 * (degreeBound d : ℝ))) :
    2 * (touching S).card * activationBound (2 * β) /
        (1 - (degreeBound d : ℝ) * activationBound (2 * β)) ≤
      2 * K * ((2 * (d - 1) : ℕ) : ℝ) / degreeBound d := by
  have hD : (0 : ℝ) < degreeBound d := degreeBound_real_pos_of_two_le hd
  have hq0 : 0 ≤ activationBound (2 * β) := activationBound_nonneg (by linarith)
  have hhalf := small_coupling_half_of_le_threshold hd hβ hβsmall
  have hden : (1 / 2 : ℝ) ≤ 1 - (degreeBound d : ℝ) * activationBound (2 * β) := by linarith
  have hc : (touching S).card ≤ K * (2 * (d - 1)) :=
    (card_touching_le S).trans (Nat.mul_le_mul_right _ hK)
  have hcr : ((touching S).card : ℝ) ≤ (K : ℝ) * ((2 * (d - 1) : ℕ) : ℝ) := by
    exact_mod_cast hc
  have hq : activationBound (2 * β) ≤ 1 / (2 * (degreeBound d : ℝ)) := by
    rw [le_div_iff₀ (by positivity)]
    linarith
  calc
    2 * (touching S).card * activationBound (2 * β) /
        (1 - (degreeBound d : ℝ) * activationBound (2 * β)) ≤
        2 * (touching S).card * activationBound (2 * β) / (1 / 2) :=
      div_le_div_of_nonneg_left (by positivity) (by norm_num) hden
    _ = 4 * (touching S).card * activationBound (2 * β) := by ring
    _ ≤ 4 * ((K : ℝ) * ((2 * (d - 1) : ℕ) : ℝ)) * activationBound (2 * β) := by
      apply mul_le_mul_of_nonneg_right _ hq0
      exact mul_le_mul_of_nonneg_left hcr (by norm_num)
    _ ≤ 4 * ((K : ℝ) * ((2 * (d - 1) : ℕ) : ℝ)) * (1 / (2 * (degreeBound d : ℝ))) :=
      mul_le_mul_of_nonneg_left hq (by positivity)
    _ = 2 * K * ((2 * (d - 1) : ℕ) : ℝ) / degreeBound d := by
      field_simp
      ring

/-- Uniform constants on `[0, 1/(8·degreeBound d)]` in dimension `d ≥ 2`, with
rate `log 2` and a prefactor independent of rank and volume; the zero-coupling
endpoint is included. -/
theorem abs_covariance_general_uniform (hd : 2 ≤ d)
    (S T : Finset (Edge d L)) (hST : Disjoint S T)
    (m : ℕ) (hsep : SeparatedAt S T m) {K : ℕ} (hK : S.card ≤ K)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / (8 * (degreeBound d : ℝ)))
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes d L) β)| ≤
      MF * MG * (2 * K * ((2 * (d - 1) : ℕ) : ℝ) / degreeBound d) *
        Real.exp (-Real.log 2 * (m : ℝ)) := by
  by_cases hz : β = 0
  · subst β
    rw [covariance_zero_coupling S T hST hF hG hFS hGT hMF hMG hFb hGb, abs_zero]
    positivity
  have hq0 : 0 ≤ activationBound (2 * β) := activationBound_nonneg (by linarith)
  have hhalf := small_coupling_half_of_le_threshold hd hβ hβsmall
  have hsmall : (degreeBound d : ℝ) * activationBound (2 * β) < 1 := by linarith
  have hp : ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m ≤ (1 / 2 : ℝ) ^ m :=
    pow_le_pow_left₀ (by positivity) hhalf m
  have h := abs_covariance_geometric S T hST m hsep hβ hsmall hF hG hFS hGT hMF hMG hFb hGb
  apply h.trans
  rw [← half_pow_eq_exp]
  have hpre := general_prefactor_le hd S hK hβ hβsmall
  calc
    2 * MF * MG * (touching S).card * activationBound (2 * β) *
        ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m /
          (1 - (degreeBound d : ℝ) * activationBound (2 * β)) =
        MF * MG * (2 * (touching S).card * activationBound (2 * β) /
          (1 - (degreeBound d : ℝ) * activationBound (2 * β))) *
            ((degreeBound d : ℝ) * activationBound (2 * β)) ^ m := by ring
    _ ≤ MF * MG * (2 * K * ((2 * (d - 1) : ℕ) : ℝ) / degreeBound d) * (1 / 2 : ℝ) ^ m :=
      mul_le_mul (mul_le_mul_of_nonneg_left hpre (mul_nonneg hMF hMG)) hp
        (pow_nonneg (by positivity) _) (by positivity)

/-! ## Controls -/

#check @decayRateGen
#check @decayRateGen_four_eq_decayRate
#check @abs_covariance_general_exponential
#check @abs_covariance_general_uniform
#check @abs_covariance_general_exponential (d := 2)
#check @abs_covariance_general_exponential (d := 3)
#check @abs_covariance_general_uniform (d := 2)
#check @abs_covariance_general_uniform (d := 3)

/-- Four-dimensional rate agreement at a concrete coupling. -/
example : decayRateGen 4 (1 / 200) = decayRate (1 / 200) := decayRateGen_four_eq_decayRate _

/-- The four-dimensional thresholds are exactly the previous numerals. -/
example : (1 : ℝ) / (4 * (degreeBound 4 : ℝ)) = 1 / 80 := by norm_num [degreeBound]
example : (1 : ℝ) / (8 * (degreeBound 4 : ℝ)) = 1 / 160 := by norm_num [degreeBound]

/-- The four-dimensional uniform prefactor is the previous `3K/5`. -/
example (K : ℕ) : 2 * (K : ℝ) * ((2 * (4 - 1) : ℕ) : ℝ) / (degreeBound 4 : ℝ) = 3 * K / 5 := by
  norm_num [degreeBound]
  ring

/-- Positive rate in dimensions 2, 3, 4 at explicit couplings below threshold. -/
example : 0 < decayRateGen 2 (1 / 20) :=
  decayRateGen_pos (by norm_num) (by norm_num) (by norm_num [degreeBound])
example : 0 < decayRateGen 3 (1 / 50) :=
  decayRateGen_pos (by norm_num) (by norm_num) (by norm_num [degreeBound])
example : 0 < decayRateGen 4 (1 / 160) :=
  decayRateGen_pos (by norm_num) (by norm_num) (by norm_num [degreeBound])

/-- Degeneracy control: `d = 1` is excluded from every positivity statement because
`degreeBound 1 = 4·(2·0 - 1) = 0` by natural-number truncation, so the rate is
`-log 0 = 0`. A positivity proof that closed at `d = 1` would be a vacuity bug. -/
example (β : ℝ) : decayRateGen 1 β = 0 := by
  simp [decayRateGen, degreeBound]
example : degreeBound 1 = 0 := by decide
example : degreeBound 0 = 0 := by decide

/-- The geometric-to-exponential identity at a concrete dimension and coupling. -/
example : ((degreeBound 3 : ℝ) * activationBound (2 * (1 / 100 : ℝ))) ^ 2 =
    Real.exp (-decayRateGen 3 (1 / 100) * 2) := by
  have h := geometric_eq_exp_rateGen (d := 3)
    (ratio_pos (by norm_num) (by norm_num : (0 : ℝ) < 1 / 100)) 2
  rw [Nat.cast_ofNat] at h
  exact h

assert_no_sorry degreeBound_pos_of_two_le
assert_no_sorry degreeBound_real_pos_of_two_le
assert_no_sorry decayRateGen_four_eq_decayRate
assert_no_sorry small_coupling_of_lt_threshold
assert_no_sorry small_coupling_half_of_le_threshold
assert_no_sorry geometric_eq_exp_rateGen
assert_no_sorry ratio_pos
assert_no_sorry decayRateGen_pos
assert_no_sorry abs_covariance_general_exponential
assert_no_sorry general_prefactor_le
assert_no_sorry abs_covariance_general_uniform

assert_pure_kernel degreeBound_pos_of_two_le
assert_pure_kernel degreeBound_real_pos_of_two_le
assert_pure_kernel degreeBound_two
assert_pure_kernel degreeBound_three
assert_pure_kernel degreeBound_four
assert_pure_kernel decayRateGen_four_eq_decayRate
assert_pure_kernel small_coupling_of_lt_threshold
assert_pure_kernel small_coupling_half_of_le_threshold
assert_pure_kernel geometric_eq_exp_rateGen
assert_pure_kernel ratio_pos
assert_pure_kernel decayRateGen_pos
assert_pure_kernel abs_covariance_general_exponential
assert_pure_kernel general_prefactor_le
assert_pure_kernel abs_covariance_general_uniform

#print axioms decayRateGen_four_eq_decayRate
#print axioms decayRateGen_pos
#print axioms abs_covariance_general_exponential
#print axioms general_prefactor_le
#print axioms abs_covariance_general_uniform

end PhysProof.WilsonStrongCouplingDecayGeneral
