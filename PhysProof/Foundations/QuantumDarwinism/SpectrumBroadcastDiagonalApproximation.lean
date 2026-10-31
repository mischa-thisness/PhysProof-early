/- @dashboard
id: qd_spectrum_broadcast_diagonal_approximation
label: Quantitative Diagonal Spectrum Broadcast Approximation
phase: 9
difficulty: hard
blocks: qd_spectrum_broadcast
blockedBy: qd_spectrum_broadcast_diagonal_criterion
desc: Actual diagonal CQ states lie within sqrt(C/2) of their marginal-product reference.
relevance: Full conditional correlation controls an explicit SBS approximation with exact records.
diffRationale: Support-safe finite Pinsker and a direct matrix norm earn the natural-log constant.
ref: Feller et al. (2021); Le and Olaya-Castro reply (2021)
url: https://arxiv.org/abs/2101.09186
-/

import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastDiagonalCriterion
import Mathlib.Analysis.Convex.Deriv
import Mathlib.Analysis.Convex.Jensen

/-!
# Actual finite diagonal approximation by a spectrum-broadcast reference

The natural-log Pinsker constant is derived in the finite classical model.
The matrix distance is computed directly from diagonal entries. No admitted
quantum-relative-entropy or generic trace-norm triangle theorem is used.
Active orthogonality makes the explicit product reference SBS; the distance
bound itself requires no orthogonality. The original opaque proposition remains
unchanged. This is a finite diagonal, three-fragment, fixed-pointer result, not
a theorem about arbitrary quantum states or approximate record orthogonality.
-/

/- PLAIN
Replacing each conditional joint distribution by the product of its actual
fragment marginals changes the full state by at most sqrt(C/2), where C is
its weighted full conditional correlation in natural-log units. The distance
is the actual half trace norm of density matrices. If active local records
are orthogonal, the constructed reference broadcasts the pointer value.
confidence: 98
breaks: This covers finite diagonal states in a fixed pointer basis with three
fragments. General quantum states and approximate records require further work.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators Matrix ComplexOrder MatrixOrder
open PhysProof.InformationTheory
open PhysProof.QuantumDarwinism.SpectrumBroadcastIndependenceBoundary
open PhysProof.QuantumDarwinism.SpectrumBroadcastDiagonalCriterion

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastDiagonalApproximation

/-- The binary relative-entropy gap after subtracting the Pinsker quadratic. -/
def binaryGap (b x : ℝ) : ℝ :=
  x * Real.log x + (1 - x) * Real.log (1 - x) -
    x * Real.log b - (1 - x) * Real.log (1 - b) - 2 * (x - b)^2

def binaryGapDeriv (b x : ℝ) : ℝ :=
  Real.log x - Real.log (1 - x) - Real.log b + Real.log (1 - b) - 4 * (x - b)

theorem binaryGap_continuous (b : ℝ) : Continuous (binaryGap b) := by
  unfold binaryGap
  fun_prop

theorem binaryGap_hasDeriv (b x : ℝ) (hx : 0 < x) (hx1 : x < 1) :
    HasDerivAt (binaryGap b) (binaryGapDeriv b x) x := by
  have hsub := (hasDerivAt_const x (1 : ℝ)).sub (hasDerivAt_id x)
  have h := (((((Real.hasDerivAt_mul_log hx.ne').add
    ((Real.hasDerivAt_mul_log (sub_pos.mpr hx1).ne').comp x hsub)).sub
      ((hasDerivAt_id x).mul_const (Real.log b))).sub
        (hsub.mul_const (Real.log (1 - b)))).sub
          ((((hasDerivAt_id x).sub_const b).pow 2).const_mul 2))
  refine h.congr_deriv ?_
  dsimp [binaryGap, binaryGapDeriv]
  ring

theorem binaryGapDeriv_hasDeriv (b x : ℝ) (hx : 0 < x) (hx1 : x < 1) :
    HasDerivAt (binaryGapDeriv b) (x⁻¹ + (1-x)⁻¹ - 4) x := by
  have hsub := (hasDerivAt_const x (1 : ℝ)).sub (hasDerivAt_id x)
  have h := (((((Real.hasDerivAt_log hx.ne').sub
    ((Real.hasDerivAt_log (sub_pos.mpr hx1).ne').comp x hsub)).sub_const
      (Real.log b)).add_const (Real.log (1-b))).sub
        (((hasDerivAt_id x).sub_const b).const_mul 4))
  refine h.congr_deriv ?_
  ring

theorem binary_curvature_nonneg (x : ℝ) (hx : 0 < x) (hx1 : x < 1) :
    0 ≤ x⁻¹ + (1-x)⁻¹ - 4 := by
  have hpos : 0 < x * (1-x) := mul_pos hx (sub_pos.mpr hx1)
  apply (mul_nonneg_iff_of_pos_right hpos).mp
  have he : (x⁻¹ + (1-x)⁻¹ - 4) * (x * (1-x)) = (2*x-1)^2 := by
    field_simp [hx.ne', (sub_pos.mpr hx1).ne']
    ring
  rw [he]
  exact sq_nonneg _

theorem binaryGap_convex (b : ℝ) : ConvexOn ℝ (Set.Icc 0 1) (binaryGap b) := by
  apply convexOn_of_hasDerivWithinAt2_nonneg (f' := binaryGapDeriv b)
    (f'' := fun x => x⁻¹ + (1-x)⁻¹ - 4) (convex_Icc 0 1)
    (binaryGap_continuous b).continuousOn
  · intro x hx
    rw [interior_Icc] at hx
    exact (binaryGap_hasDeriv b x hx.1 hx.2).hasDerivWithinAt
  · intro x hx
    rw [interior_Icc] at hx
    exact (binaryGapDeriv_hasDeriv b x hx.1 hx.2).hasDerivWithinAt
  · intro x hx
    rw [interior_Icc] at hx
    exact binary_curvature_nonneg x hx.1 hx.2

/-- Binary KL dominates twice the squared probability difference, including endpoints. -/
theorem binary_pinsker (a b : ℝ) (ha : a ∈ Set.Icc 0 1) (hb : b ∈ Set.Icc 0 1)
    (hs0 : b = 0 → a = 0) (hs1 : b = 1 → a = 1) :
    2 * (a-b)^2 ≤ a * Real.log (a/b) + (1-a) * Real.log ((1-a)/(1-b)) := by
  by_cases hb0 : b = 0
  · simp [hb0, hs0 hb0]
  by_cases hb1 : b = 1
  · simp [hb1, hs1 hb1]
  have hbpos : 0 < b := lt_of_le_of_ne hb.1 (Ne.symm hb0)
  have hblt : b < 1 := lt_of_le_of_ne hb.2 hb1
  have hder : derivWithin (binaryGap b) (Set.Ioi b) b = 0 := by
    rw [(binaryGap_hasDeriv b b hbpos hblt).hasDerivWithinAt.derivWithin
      (uniqueDiffWithinAt_Ioi b)]
    simp [binaryGapDeriv]
  have hmin := (binaryGap_convex b).isMinOn_of_rightDeriv_eq_zero
    (by rw [interior_Icc]; exact ⟨hbpos, hblt⟩) hder ha
  have hbval : binaryGap b b = 0 := by simp [binaryGap]
  have hlog (x y : ℝ) (hy : y ≠ 0) :
      x * Real.log (x/y) = x * Real.log x - x * Real.log y := by
    by_cases hx : x = 0
    · simp [hx]
    · rw [Real.log_div hx hy]; ring
  rw [hlog a b hb0, hlog (1-a) (1-b) (sub_ne_zero.mpr (Ne.symm hb1))]
  rw [hbval] at hmin
  dsimp [binaryGap] at hmin
  linarith

/-- Direct diagonal trace norm; its positive square root is explicitly diagonal. -/
theorem traceNorm_diagonal_real {α : Type*} [Fintype α] [DecidableEq α] (f : α → ℝ) :
    (Matrix.diagonal (fun i => (f i : ℂ))).traceNorm = ∑ i, |f i| := by
  let A : Matrix α α ℂ := Matrix.diagonal (fun i => (f i : ℂ))
  let B : Matrix α α ℂ := Matrix.diagonal (fun i => ((|f i| : ℝ) : ℂ))
  have hb : 0 ≤ B := by
    apply Matrix.PosSemidef.nonneg
    apply Matrix.posSemidef_diagonal_iff.mpr
    intro i
    exact_mod_cast abs_nonneg (f i)
  have hs : B * B = Aᴴ * A := by
    simp only [A, B, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
    apply congrArg Matrix.diagonal
    funext k
    change ((|f k| : ℝ) : ℂ) * ((|f k| : ℝ) : ℂ) = star (f k : ℂ) * (f k : ℂ)
    rw [RCLike.star_def, Complex.conj_ofReal]
    exact_mod_cast (show |f k| * |f k| = f k * f k by nlinarith [sq_abs (f k)])
  have hroot := CFC.sqrt_unique hs hb
  change (A.traceNorm) = _
  rw [Matrix.traceNorm, hroot]
  simp [B]

/-- The actual matrix distance of diagonal states is exactly their half-L1 distance. -/
theorem traceDistance_classical {α : Type*} [Fintype α] [DecidableEq α]
    (p q : ProbDistribution α) :
    TrDistance (MState.ofClassical p) (MState.ofClassical q) =
      (∑ i, |(p i : ℝ) - (q i : ℝ)|) / 2 := by
  have hm : (MState.ofClassical p).m - (MState.ofClassical q).m =
      Matrix.diagonal (fun i => (((p i : ℝ) - (q i : ℝ) : ℝ) : ℂ)) := by
    ext i j
    simp only [Matrix.sub_apply, classical_apply, Matrix.diagonal_apply]
    split_ifs <;> simp
  rw [TrDistance, hm, traceNorm_diagonal_real]
  ring

/-- The finite log-sum inequality retains zero-mass coordinates through support domination. -/
theorem log_sum_le {α : Type*} (s : Finset α) (f g : α → ℝ)
    (hf : ∀ i ∈ s, 0 ≤ f i) (hg : ∀ i ∈ s, 0 ≤ g i)
    (hs : ∀ i ∈ s, g i = 0 → f i = 0) :
    (∑ i ∈ s, f i) * Real.log ((∑ i ∈ s, f i) / (∑ i ∈ s, g i)) ≤
      ∑ i ∈ s, f i * Real.log (f i / g i) := by
  by_cases hz : (∑ i ∈ s, g i) = 0
  · have hg0 := (Finset.sum_eq_zero_iff_of_nonneg hg).mp hz
    have hf0 : ∀ i ∈ s, f i = 0 := fun i hi => hs i hi (hg0 i hi)
    rw [Finset.sum_eq_zero hf0, zero_mul]
    exact Finset.sum_nonneg (fun i hi => by rw [hf0 i hi]; simp)
  · have hpos : 0 < ∑ i ∈ s, g i :=
      lt_of_le_of_ne (Finset.sum_nonneg hg) (Ne.symm hz)
    have hcancel (i) (hi : i ∈ s) : g i * (f i / g i) = f i := by
      by_cases h : g i = 0
      · rw [h, hs i hi h]; simp
      · field_simp
    have hsum : ∑ i ∈ s, g i * (f i / g i) = ∑ i ∈ s, f i :=
      Finset.sum_congr rfl hcancel
    have hsumlog : ∑ i ∈ s, g i * (f i / g i * Real.log (f i / g i)) =
        ∑ i ∈ s, f i * Real.log (f i / g i) := by
      apply Finset.sum_congr rfl
      intro i hi
      rw [← mul_assoc, hcancel i hi]
    have hj := Real.convexOn_mul_log.map_centerMass_le hg hpos
      (p := fun i => f i / g i) (fun i hi => div_nonneg (hf i hi) (hg i hi))
    simp only [Finset.centerMass, smul_eq_mul, Function.comp_apply, hsum, hsumlog,
      ← div_eq_inv_mul] at hj
    have h := (mul_le_mul_of_nonneg_right hj hpos.le)
    convert h using 1 <;> field_simp

/-- A zero regional mass in the reference forces zero regional mass in the dominated law. -/
theorem sum_zero_of_support {α : Type*} [Fintype α] (p q : FinDist α)
    (hs : ∀ i, q.prob i = 0 → p.prob i = 0) (s : Finset α)
    (hz : ∑ i ∈ s, q.prob i = 0) : ∑ i ∈ s, p.prob i = 0 := by
  have h := (Finset.sum_eq_zero_iff_of_nonneg (fun i _ => q.nonneg i)).mp hz
  exact Finset.sum_eq_zero (fun i hi => hs i (h i hi))

/-- Finite Pinsker in nats, with the half-L1 convention and earned support handling. -/
theorem finite_pinsker_sq {α : Type*} [Fintype α] (p q : FinDist α)
    (hs : ∀ i, q.prob i = 0 → p.prob i = 0) :
    ((∑ i, |p.prob i - q.prob i|) / 2)^2 ≤ klDivD p q / 2 := by
  classical
  let S := Finset.univ.filter (fun i => q.prob i ≤ p.prob i)
  let T := Finset.univ.filter (fun i => ¬ q.prob i ≤ p.prob i)
  let a := ∑ i ∈ S, p.prob i
  let b := ∑ i ∈ S, q.prob i
  have hparts (f : α → ℝ) : (∑ i ∈ S, f i) + (∑ i ∈ T, f i) = ∑ i, f i := by
    simp only [S, T, Finset.sum_filter]
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro i _
    by_cases h : q.prob i ≤ p.prob i <;> simp [h]
  have hpT : ∑ i ∈ T, p.prob i = 1-a := by
    have h := hparts p.prob
    rw [p.sum_one] at h
    change a + _ = 1 at h
    linarith
  have hqT : ∑ i ∈ T, q.prob i = 1-b := by
    have h := hparts q.prob
    rw [q.sum_one] at h
    change b + _ = 1 at h
    linarith
  have ha : a ∈ Set.Icc 0 1 := by
    exact ⟨Finset.sum_nonneg (fun i _ => p.nonneg i),
      by have h := Finset.sum_nonneg (s := T) (fun i _ => p.nonneg i); rw [hpT] at h; linarith⟩
  have hb : b ∈ Set.Icc 0 1 := by
    exact ⟨Finset.sum_nonneg (fun i _ => q.nonneg i),
      by have h := Finset.sum_nonneg (s := T) (fun i _ => q.nonneg i); rw [hqT] at h; linarith⟩
  have hs0 : b = 0 → a = 0 := fun h => sum_zero_of_support p q hs S h
  have hs1 : b = 1 → a = 1 := by
    intro h
    have hz : ∑ i ∈ T, q.prob i = 0 := by rw [hqT, h]; ring
    have hza := sum_zero_of_support p q hs T hz
    rw [hpT] at hza
    linarith
  have hcoarse : a * Real.log (a/b) + (1-a) * Real.log ((1-a)/(1-b)) ≤
      klDivD p q := by
    have hS := log_sum_le S p.prob q.prob (fun i _ => p.nonneg i)
      (fun i _ => q.nonneg i) (fun i _ => hs i)
    have hT := log_sum_le T p.prob q.prob (fun i _ => p.nonneg i)
      (fun i _ => q.nonneg i) (fun i _ => hs i)
    rw [hpT, hqT] at hT
    exact (add_le_add hS hT).trans_eq (hparts (fun i => p.prob i * Real.log (p.prob i / q.prob i)))
  have htv : (∑ i, |p.prob i - q.prob i|) / 2 = a-b := by
    rw [← hparts (fun i => |p.prob i - q.prob i|)]
    have hS : ∑ i ∈ S, |p.prob i-q.prob i| = a-b := by
      change _ = (∑ i ∈ S, p.prob i) - ∑ i ∈ S, q.prob i
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro i hi
      exact abs_of_nonneg (sub_nonneg.mpr (Finset.mem_filter.mp hi).2)
    have hT : ∑ i ∈ T, |p.prob i-q.prob i| = a-b := by
      have h : ∑ i ∈ T, |p.prob i-q.prob i| =
          (∑ i ∈ T, q.prob i) - ∑ i ∈ T, p.prob i := by
        rw [← Finset.sum_sub_distrib]
        apply Finset.sum_congr rfl
        intro i hi
        rw [abs_of_neg (sub_neg.mpr (lt_of_not_ge (Finset.mem_filter.mp hi).2))]
        ring
      rw [h, hpT, hqT]
      ring
    rw [hS, hT]
    ring
  rw [htv]
  have h := (binary_pinsker a b ha hb hs0 hs1).trans hcoarse
  linarith

/-- Square-root form of finite Pinsker, still requiring support domination. -/
theorem finite_pinsker {α : Type*} [Fintype α] (p q : FinDist α)
    (hs : ∀ i, q.prob i = 0 → p.prob i = 0) :
    (∑ i, |p.prob i - q.prob i|) / 2 ≤ Real.sqrt (klDivD p q / 2) := by
  exact Real.le_sqrt_of_sq_le (finite_pinsker_sq p q hs)

section Reference
variable {ι α β γ : Type*} [Fintype ι] [Fintype α] [Fintype β] [Fintype γ]
variable [DecidableEq ι] [DecidableEq α] [DecidableEq β] [DecidableEq γ]

/-- The actual CQ state with each conditional distribution replaced by its marginal product. -/
def productReference (p : ProbDistribution ι) (q : ι → ProbDistribution (α × β × γ)) :=
  cqState p (fun s => marginalProduct (q s))

/-- Its conditional states are exactly the product of the given actual marginal densities. -/
theorem marginalProduct_classical (q : ProbDistribution (α × β × γ)) :
    MState.ofClassical (marginalProduct q) = (MState.ofClassical q).traceRight.prod
      ((MState.ofClassical q).traceLeft.traceRight.prod
        (MState.ofClassical q).traceLeft.traceLeft) := by
  simp only [classical_traceRight, classical_traceLeft, classical_prod]
  rfl

/-- Exact active-record orthogonality makes the explicitly constructed reference SBS. -/
theorem productReference_sbs (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) (horth : ActiveOrthogonalRecords p q) :
    FixedPointerSBS3 p (productReference p q) := by
  refine ⟨fun s => (MState.ofClassical (q s)).traceRight,
    fun s => (MState.ofClassical (q s)).traceLeft.traceRight,
    fun s => (MState.ofClassical (q s)).traceLeft.traceLeft, horth, ?_⟩
  exact (cq_product_blocks_iff p (fun s => marginalProduct (q s)) _ _ _).mpr
    (fun s _ => marginalProduct_classical (q s))

omit [DecidableEq ι] in
/-- Full-joint support domination follows from the actual marginal support lemma. -/
theorem cq_product_support (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) (x : ι × (α × β × γ))
    (h : (cqDistribution p (fun s => marginalProduct (q s)) x : ℝ) = 0) :
    (cqDistribution p q x : ℝ) = 0 := by
  change (p x.1 : ℝ) * (marginalProduct (q x.1) x.2 : ℝ) = 0 at h
  change (p x.1 : ℝ) * (q x.1 x.2 : ℝ) = 0
  rcases mul_eq_zero.mp h with h | h
  · rw [h, zero_mul]
  · rw [marginalProduct_support (q x.1) x.2 h, mul_zero]

omit [DecidableEq ι] in
/-- The full joint KL is precisely the weighted conditional correlation, even at zero weights. -/
theorem cq_product_kl (p : ProbDistribution ι) (q : ι → ProbDistribution (α × β × γ)) :
    klDivD (toFinDist (cqDistribution p q))
      (toFinDist (cqDistribution p (fun s => marginalProduct (q s)))) =
        conditionalCorrelation p q := by
  have hpoint (s : ι) (e : α × β × γ) :
      ((p s : ℝ) * (q s e : ℝ)) * Real.log
        (((p s : ℝ) * (q s e : ℝ)) / ((p s : ℝ) * (marginalProduct (q s) e : ℝ))) =
      (p s : ℝ) * ((q s e : ℝ) * Real.log ((q s e : ℝ) / (marginalProduct (q s) e : ℝ))) := by
    by_cases hp : (p s : ℝ) = 0
    · simp [hp]
    · rw [mul_div_mul_left _ _ hp]
      ring
  simp only [conditionalCorrelation, diagonal_correlation_eq_kl, klDivD, toFinDist,
    Fintype.sum_prod_type, cqDistribution, ProbDistribution.mk', ProbDistribution.funlike_apply,
    hpoint, Finset.mul_sum]

/-- Actual trace-distance approximation; no record-orthogonality premise is needed. -/
theorem traceDistance_productReference_le (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) :
    TrDistance (cqState p q) (productReference p q) ≤
      Real.sqrt (conditionalCorrelation p q / 2) := by
  have h := finite_pinsker (toFinDist (cqDistribution p q))
    (toFinDist (cqDistribution p (fun s => marginalProduct (q s))))
    (cq_product_support p q)
  rw [cq_product_kl] at h
  simpa only [productReference, cqState, traceDistance_classical, toFinDist] using h

/-- The explicit reference satisfies SBS and the quantitative natural-log bound. -/
theorem diagonal_approximation (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) (horth : ActiveOrthogonalRecords p q) :
    FixedPointerSBS3 p (productReference p q) ∧
    TrDistance (cqState p q) (productReference p q) ≤
      Real.sqrt (conditionalCorrelation p q / 2) :=
  ⟨productReference_sbs p q horth, traceDistance_productReference_le p q⟩

theorem approximation_of_correlation_le (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) (horth : ActiveOrthogonalRecords p q)
    (δ : ℝ) (hδ : conditionalCorrelation p q ≤ δ) :
    FixedPointerSBS3 p (productReference p q) ∧
    TrDistance (cqState p q) (productReference p q) ≤ Real.sqrt (δ / 2) := by
  exact ⟨productReference_sbs p q horth, (traceDistance_productReference_le p q).trans
    (Real.sqrt_le_sqrt (div_le_div_of_nonneg_right hδ (by norm_num)))⟩

end Reference

/-- For diagonal CQ blocks, actual trace distance is the weighted conditional distance. -/
theorem cq_traceDistance {ι α β γ : Type*} [Fintype ι] [Fintype α] [Fintype β]
    [Fintype γ] [DecidableEq ι] [DecidableEq α] [DecidableEq β] [DecidableEq γ]
    (p : ProbDistribution ι) (q r : ι → ProbDistribution (α × β × γ)) :
    TrDistance (cqState p q) (cqState p r) =
      ∑ s, (p s : ℝ) * TrDistance (MState.ofClassical (q s)) (MState.ofClassical (r s)) := by
  simp only [cqState, traceDistance_classical]
  simp only [cqDistribution, ProbDistribution.mk',
    ProbDistribution.funlike_apply, Fintype.sum_prod_type, ← mul_sub, abs_mul,
    abs_of_nonneg (Prob.zero_le_coe), ← Finset.mul_sum]
  simp only [mul_div_assoc, Finset.sum_div]

/-- The parity conditional has exact distance one half from its actual marginal product. -/
theorem parity_half_distance : TrDistance parityState independentState = 1 / 2 := by
  simp only [parityState, independentState, recordState, classical_prod,
    traceDistance_classical]
  norm_num [parityDist, recordDist, parityProb, ProbDistribution.prod,
    ProbDistribution.mk', ProbDistribution.funlike_apply, Fintype.sum_prod_type,
    Fin.sum_univ_succ, Q, Fin.reduceFinMk]

theorem conditional_classical (s : Fin 2) :
    MState.ofClassical (conditionalDist s) = conditionalState s := by
  by_cases h : s = 0 <;> simp [conditionalDist, conditionalState, h, zeroState, parityState]

theorem marginalProduct_conditional (s : Fin 2) :
    marginalProduct (conditionalDist s) = referenceDist s := by
  apply classical_injective
  rw [marginalProduct_classical, conditional_classical, (conditional_singles s).1,
    (conditional_singles s).2.1, (conditional_singles s).2.2]
  exact (reference_product s).symm

theorem productReference_conditional (p : ProbDistribution (Fin 2)) :
    productReference p conditionalDist = cqState p referenceDist := by
  simp only [productReference, marginalProduct_conditional]

/-- These records are orthogonal for every choice of pointer probabilities. -/
theorem conditional_activeOrthogonal (p : ProbDistribution (Fin 2)) :
    ActiveOrthogonalRecords p conditionalDist := by
  intro s t _ _ hst
  simp only [conditional_classical, (conditional_singles s).1,
    (conditional_singles s).2.1, (conditional_singles s).2.2,
    (conditional_singles t).1, (conditional_singles t).2.1, (conditional_singles t).2.2]
  exact localRecord_activeOrthogonal s t (by simp) (by simp) hst

/-- Actual pointer probabilities are `(1-t,t)`, including both endpoints. -/
def tiltedWeights (t : Prob) : ProbDistribution (Fin 2) := ProbDistribution.coin (1 - t)

@[simp] theorem tiltedWeights_zero (t : Prob) : (tiltedWeights t 0 : ℝ) = 1 - (t : ℝ) := by
  simp [tiltedWeights, Prob.coe_one_minus]

@[simp] theorem tiltedWeights_one (t : Prob) : (tiltedWeights t 1 : ℝ) = (t : ℝ) := by
  simp [tiltedWeights]

/-- The conditional correlation decreases exactly linearly with the correlated branch weight. -/
theorem tilted_correlation (t : Prob) :
    conditionalCorrelation (tiltedWeights t) conditionalDist = (t : ℝ) * Real.log 2 := by
  simp only [conditionalCorrelation, Fin.sum_univ_two, tiltedWeights_zero, tiltedWeights_one]
  change (1 - (t : ℝ)) * totalCorrelation zeroState +
    (t : ℝ) * totalCorrelation parityState = _
  rw [zero_totalCorrelation, parity_totalCorrelation]
  ring

/-- The actual half-trace-norm distance is exactly `t/2`, not merely positive. -/
theorem tilted_distance (t : Prob) :
    TrDistance (cqState (tiltedWeights t) conditionalDist)
      (productReference (tiltedWeights t) conditionalDist) = (t : ℝ) / 2 := by
  rw [productReference_conditional, cq_traceDistance, Fin.sum_univ_two,
    tiltedWeights_zero, tiltedWeights_one]
  rw [show MState.ofClassical (referenceDist 1) = independentState from
    referenceConditional_eq 1]
  change (1 - (t : ℝ)) * TrDistance zeroState zeroState +
    (t : ℝ) * TrDistance parityState independentState = _
  rw [parity_half_distance]
  simp [TrDistance, Matrix.traceNorm_zero]
  ring

/-- Both a genuine SBS reference and the exact quantitative family are realized. -/
theorem tilted_approximation_control (t : Prob) :
    FixedPointerSBS3 (tiltedWeights t) (productReference (tiltedWeights t) conditionalDist) ∧
    TrDistance (cqState (tiltedWeights t) conditionalDist)
      (productReference (tiltedWeights t) conditionalDist) = (t : ℝ) / 2 ∧
    conditionalCorrelation (tiltedWeights t) conditionalDist = (t : ℝ) * Real.log 2 :=
  ⟨productReference_sbs _ _ (conditional_activeOrthogonal _), tilted_distance t,
    tilted_correlation t⟩

/-- The original displayed parity example has exact distance one quarter. -/
theorem parity_exact_quarter : TrDistance jointState jointReference = 1 / 4 := by
  change TrDistance (cqState fairWeights conditionalDist) (cqState fairWeights referenceDist) = _
  rw [cq_traceDistance, Fin.sum_univ_two]
  simp only [fairWeights_apply]
  rw [show MState.ofClassical (referenceDist 1) = independentState from
    referenceConditional_eq 1]
  change (1 / 2 : ℝ) * TrDistance zeroState zeroState +
    (1 / 2 : ℝ) * TrDistance parityState independentState = _
  rw [parity_half_distance]
  norm_num [TrDistance, Matrix.traceNorm_zero]

/-- A genuine product control has zero conditional correlation and zero actual distance. -/
theorem product_zero_control :
    conditionalCorrelation fairWeights referenceDist = 0 ∧
    TrDistance (cqState fairWeights referenceDist)
      (productReference fairWeights referenceDist) = 0 := by
  refine ⟨reference_criterion.2, le_antisymm ?_ ?_⟩
  · simpa only [reference_criterion.2, zero_div, Real.sqrt_zero] using
      traceDistance_productReference_le fairWeights referenceDist
  · exact mul_nonneg (by norm_num) (Matrix.traceNorm_nonneg _)

/-- An inactive parity branch is allowed; its weight and its contribution are both zero. -/
theorem zero_weight_approximation_control :
    TrDistance (cqState (tiltedWeights 0) conditionalDist)
      (productReference (tiltedWeights 0) conditionalDist) = 0 ∧
    conditionalCorrelation (tiltedWeights 0) conditionalDist = 0 ∧
    ¬ ∃ a b c : MState Q, MState.ofClassical (conditionalDist 1) = a.prod (b.prod c) := by
  exact ⟨by simp [tilted_distance], by simp [tilted_correlation], parity_not_product⟩

/-- Totalized real KL without support domination cannot control even classical trace distance. -/
theorem unsupported_distance_control :
    TrDistance (MState.ofClassical (ProbDistribution.constant (0 : Fin 2)))
      (MState.ofClassical (ProbDistribution.constant (1 : Fin 2))) = 1 ∧
    klDivD (toFinDist (ProbDistribution.constant (0 : Fin 2)))
      (toFinDist (ProbDistribution.constant (1 : Fin 2))) = 0 := by
  refine ⟨?_, kl_support_essential.1⟩
  rw [traceDistance_classical]
  norm_num [Fin.sum_univ_two, ProbDistribution.constant]

#check productReference
#check diagonal_approximation
example : TrDistance jointState jointReference = 1 / 4 := parity_exact_quarter

assert_pure_kernel binary_pinsker
assert_pure_kernel traceNorm_diagonal_real
assert_pure_kernel traceDistance_classical
assert_pure_kernel log_sum_le
assert_pure_kernel finite_pinsker_sq
assert_pure_kernel finite_pinsker
assert_pure_kernel productReference_sbs
assert_pure_kernel cq_product_support
assert_pure_kernel cq_product_kl
assert_pure_kernel traceDistance_productReference_le
assert_pure_kernel diagonal_approximation
assert_pure_kernel approximation_of_correlation_le
assert_pure_kernel cq_traceDistance
assert_pure_kernel parity_half_distance
assert_pure_kernel marginalProduct_conditional
assert_pure_kernel conditional_activeOrthogonal
assert_pure_kernel tilted_correlation
assert_pure_kernel tilted_distance
assert_pure_kernel tilted_approximation_control
assert_pure_kernel parity_exact_quarter
assert_pure_kernel product_zero_control
assert_pure_kernel zero_weight_approximation_control
assert_pure_kernel unsupported_distance_control
#print axioms binary_pinsker
#print axioms traceNorm_diagonal_real
#print axioms traceDistance_classical
#print axioms finite_pinsker
#print axioms cq_product_kl
#print axioms diagonal_approximation
#print axioms cq_traceDistance
#print axioms tilted_approximation_control
#print axioms parity_exact_quarter
#print axioms product_zero_control
#print axioms zero_weight_approximation_control
#print axioms unsupported_distance_control
end PhysProof.QuantumDarwinism.SpectrumBroadcastDiagonalApproximation
