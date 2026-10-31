/- @dashboard
id: qd_spectrum_broadcast_diagonal_criterion
label: Full Diagonal Independence Characterizes Fixed-Pointer SBS
phase: 9
difficulty: hard
blocks: qd_spectrum_broadcast
blockedBy: qd_spectrum_broadcast_independence_boundary
desc: Zero full conditional correlation earns actual product blocks, with orthogonal active records.
relevance: Supplies a content-bearing exact finite diagonal SBS criterion for specification review.
diffRationale: Support-sensitive Gibbs equality connects spectral entropy to actual matrix products.
ref: Feller et al. (2021); Le and Olaya-Castro reply (2021)
url: https://arxiv.org/abs/2101.09186
-/

import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastIndependenceBoundary
import PhysProof.Foundations.InformationTheory.CrossEntropyKL

/-!
# An actual finite diagonal independence criterion

Zero total correlation characterizes the product of the actual marginals for
finite diagonal density states. Zero probability coordinates are retained:
support domination is earned, not replaced by a full-support assumption.
The weighted conditional correlation vanishes exactly when every active branch
is a full product. Together with orthogonality of the actual marginal records,
this is equivalent to full SBS matrix reconstruction in the fixed pointer basis.
The general noncommuting quantum problem and the old opaque SBS interface are
distinct. No admitted quantum-relative-entropy identity is used.
-/

/- PLAIN
After fixing the system value, no information shared across all three records
means their actual joint state is the product of the three local states.
Distinct system values must also leave distinguishable records. We prove both
conditions exactly for diagonal finite states, including zero-weight branches.
confidence: 98
breaks: This does not optimize pointer bases, cover arbitrary noncommuting states,
or prove an approximation rate. The old opaque proposition remains unchanged.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators Matrix ComplexOrder

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastDiagonalCriterion
open SpectrumBroadcastIndependenceBoundary
open PhysProof.InformationTheory

variable {α β γ : Type*} [Fintype α] [Fintype β] [Fintype γ]

/-- The same finite distribution in the in-house Gibbs-inequality representation. -/
def toFinDist (p : ProbDistribution α) : FinDist α where
  prob a := p a
  nonneg _ := Prob.zero_le_coe
  sum_one := p.normalized

theorem toFinDist_injective : Function.Injective (toFinDist (α := α)) := by
  intro p q h
  apply ProbDistribution.ext
  intro a
  apply Subtype.ext
  exact congrArg (fun d : FinDist α => d.prob a) h

@[simp] theorem entropy_toFinDist (p : ProbDistribution α) : H (toFinDist p) = Hₛ p := rfl

/-- Gibbs' pointwise slack also covers coordinates where both masses vanish. -/
theorem gibbs_slack_support {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hs : b = 0 → a = 0) : a - b ≤ a * Real.log (a / b) := by
  by_cases h : b = 0
  · simp [h, hs h]
  · exact sub_le_mul_log_div ha (lt_of_le_of_ne hb (Ne.symm h))

/-- Finite KL nonnegativity with genuine support domination instead of full support. -/
theorem kl_nonneg_support (p q : FinDist α) (hs : ∀ a, q.prob a = 0 → p.prob a = 0) :
    0 ≤ klDivD p q := by
  have h := Finset.sum_le_sum (s := Finset.univ) (fun a _ =>
    gibbs_slack_support (p.nonneg a) (q.nonneg a) (hs a))
  simpa [Finset.sum_sub_distrib, p.sum_one, q.sum_one, klDivD] using h

/-- Equality in Gibbs' inequality earns equality of the entire finite distributions. -/
theorem kl_zero_iff_support (p q : FinDist α)
    (hs : ∀ a, q.prob a = 0 → p.prob a = 0) : klDivD p q = 0 ↔ p = q := by
  constructor
  · intro hzero
    have hsum : ∑ a, (p.prob a * Real.log (p.prob a / q.prob a) -
        (p.prob a - q.prob a)) = 0 := by
      simp only [Finset.sum_sub_distrib, p.sum_one, q.sum_one, sub_self, sub_zero]
      exact hzero
    have hall := (Finset.sum_eq_zero_iff_of_nonneg (fun a _ =>
      sub_nonneg.mpr (gibbs_slack_support (p.nonneg a) (q.nonneg a) (hs a)))).mp hsum
    apply FinDist.ext
    intro a
    by_cases hq : q.prob a = 0
    · rw [hs a hq, hq]
    · have hqp : 0 < q.prob a := lt_of_le_of_ne (q.nonneg a) (Ne.symm hq)
      have he := hall a (Finset.mem_univ a)
      by_cases hp : p.prob a = 0
      · simp only [hp, zero_mul, zero_sub, neg_neg] at he
        exact False.elim (hq he)
      · by_contra hn
        have hlt := sub_lt_mul_log_div
          (lt_of_le_of_ne (p.nonneg a) (Ne.symm hp)) hqp hn
        linarith
  · rintro rfl
    exact klDivD_self p

/-- Cross entropy splits into Shannon entropy and KL on its actual support. -/
theorem crossEntropy_eq_add_kl_support (p q : FinDist α)
    (hs : ∀ a, q.prob a = 0 → p.prob a = 0) :
    crossEntropy p q = H p + klDivD p q := by
  unfold crossEntropy H klDivD
  rw [← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro a _
  by_cases hp : p.prob a = 0
  · simp [hp, Real.negMulLog]
  · have hq : q.prob a ≠ 0 := fun h => hp (hs a h)
    rw [Real.negMulLog, Real.log_div hp hq]
    ring

section Marginals
variable [DecidableEq α] [DecidableEq β] [DecidableEq γ]

omit [DecidableEq α] in
/-- A deterministic readout accumulates every mass mapped to its outcome. -/
theorem mass_le_push (p : ProbDistribution α) (f : α → β) (a : α) :
    (p a : ℝ) ≤ (push p f (f a) : ℝ) := by
  classical
  rw [push_apply]
  have h := Finset.single_le_sum (s := Finset.univ) (a := a)
    (f := fun x => if f x = f a then (p x : ℝ) else 0)
    (fun x _ => by split <;> first | exact Prob.zero_le_coe | exact le_rfl)
    (Finset.mem_univ a)
  simpa using h

omit [DecidableEq α] in
/-- Finite expectations commute with deterministic readout. -/
theorem push_expectation (p : ProbDistribution α) (f : α → β) (g : β → ℝ) :
    ∑ b, (push p f b : ℝ) * g b = ∑ a, (p a : ℝ) * g (f a) := by
  simp only [push_apply, Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a _
  simp [ite_mul]

/-- The first, second and third actual classical marginals. -/
def marginal1 (q : ProbDistribution (α × β × γ)) : ProbDistribution α := push q Prod.fst
def marginal2 (q : ProbDistribution (α × β × γ)) : ProbDistribution β :=
  push (push q Prod.snd) Prod.fst
def marginal3 (q : ProbDistribution (α × β × γ)) : ProbDistribution γ :=
  push (push q Prod.snd) Prod.snd

/-- The product of all three actual marginals, with no joint independence assumed. -/
def marginalProduct (q : ProbDistribution (α × β × γ)) : ProbDistribution (α × β × γ) :=
  (marginal1 q).prod ((marginal2 q).prod (marginal3 q))

theorem mass_le_marginals (q : ProbDistribution (α × β × γ)) (x : α × β × γ) :
    (q x : ℝ) ≤ marginal1 q x.1 ∧ (q x : ℝ) ≤ marginal2 q x.2.1 ∧
      (q x : ℝ) ≤ marginal3 q x.2.2 := by
  refine ⟨mass_le_push q Prod.fst x, ?_, ?_⟩
  · exact (mass_le_push q Prod.snd x).trans (mass_le_push (push q Prod.snd) Prod.fst x.2)
  · exact (mass_le_push q Prod.snd x).trans (mass_le_push (push q Prod.snd) Prod.snd x.2)

/-- Support domination is a theorem about actual marginals, including their zeros. -/
theorem marginalProduct_support (q : ProbDistribution (α × β × γ)) (x : α × β × γ)
    (h : (marginalProduct q x : ℝ) = 0) : (q x : ℝ) = 0 := by
  change (marginal1 q x.1 : ℝ) *
    ((marginal2 q x.2.1 : ℝ) * (marginal3 q x.2.2 : ℝ)) = 0 at h
  rcases mul_eq_zero.mp h with h | h
  · exact le_antisymm (by simpa only [h] using (mass_le_marginals q x).1) Prob.zero_le_coe
  · rcases mul_eq_zero.mp h with h | h
    · exact le_antisymm (by simpa only [h] using (mass_le_marginals q x).2.1) Prob.zero_le_coe
    · exact le_antisymm (by simpa only [h] using (mass_le_marginals q x).2.2) Prob.zero_le_coe

/-- All product factors are positive wherever the actual joint mass is positive. -/
theorem marginal_positive_of_mass (q : ProbDistribution (α × β × γ)) (x : α × β × γ)
    (h : 0 < (q x : ℝ)) : 0 < (marginal1 q x.1 : ℝ) ∧
      0 < (marginal2 q x.2.1 : ℝ) ∧ 0 < (marginal3 q x.2.2 : ℝ) :=
  ⟨h.trans_le (mass_le_marginals q x).1,
    h.trans_le (mass_le_marginals q x).2.1, h.trans_le (mass_le_marginals q x).2.2⟩

/-- The cross entropy against the marginal product is the sum of marginal entropies. -/
theorem crossEntropy_marginalProduct (q : ProbDistribution (α × β × γ)) :
    crossEntropy (toFinDist q) (toFinDist (marginalProduct q)) =
      Hₛ (marginal1 q) + Hₛ (marginal2 q) + Hₛ (marginal3 q) := by
  have ht (x : α × β × γ) :
      (q x : ℝ) * Real.log (marginalProduct q x : ℝ) =
        (q x : ℝ) * Real.log (marginal1 q x.1 : ℝ) +
        (q x : ℝ) * Real.log (marginal2 q x.2.1 : ℝ) +
        (q x : ℝ) * Real.log (marginal3 q x.2.2 : ℝ) := by
    by_cases h : (q x : ℝ) = 0
    · simp [h]
    · have hp := marginal_positive_of_mass q x (lt_of_le_of_ne Prob.zero_le_coe (Ne.symm h))
      change (q x : ℝ) * Real.log ((marginal1 q x.1 : ℝ) *
        ((marginal2 q x.2.1 : ℝ) * (marginal3 q x.2.2 : ℝ))) = _
      rw [Real.log_mul hp.1.ne' (mul_pos hp.2.1 hp.2.2).ne',
        Real.log_mul hp.2.1.ne' hp.2.2.ne']
      ring
  have h1 := push_expectation q Prod.fst (fun a => Real.log (marginal1 q a : ℝ))
  have h2 := push_expectation (push q Prod.snd) Prod.fst
    (fun a => Real.log (marginal2 q a : ℝ))
  rw [push_expectation q Prod.snd] at h2
  have h3 := push_expectation (push q Prod.snd) Prod.snd
    (fun a => Real.log (marginal3 q a : ℝ))
  rw [push_expectation q Prod.snd] at h3
  simp only [crossEntropy, toFinDist, ht, Finset.sum_add_distrib]
  rw [← h1, ← h2, ← h3]
  simp only [Hₛ, H₁, Real.negMulLog, neg_mul, Finset.sum_neg_distrib,
    neg_add, marginal1, marginal2, marginal3]

/-- The full three-party correlation uses actual quantum partial traces and entropy. -/
def totalCorrelation (τ : MState (α × β × γ)) : ℝ :=
  Sᵥₙ τ.traceRight + Sᵥₙ τ.traceLeft.traceRight + Sᵥₙ τ.traceLeft.traceLeft - Sᵥₙ τ

theorem diagonal_correlation_eq_kl (q : ProbDistribution (α × β × γ)) :
    totalCorrelation (MState.ofClassical q) =
      klDivD (toFinDist q) (toFinDist (marginalProduct q)) := by
  have h := crossEntropy_eq_add_kl_support (toFinDist q) (toFinDist (marginalProduct q))
    (marginalProduct_support q)
  rw [crossEntropy_marginalProduct, entropy_toFinDist] at h
  simp only [totalCorrelation, classical_traceRight, classical_traceLeft, Sᵥₙ_ofClassical]
  change Hₛ (marginal1 q) + Hₛ (marginal2 q) + Hₛ (marginal3 q) - Hₛ q = _
  linarith

theorem diagonal_totalCorrelation_nonneg (q : ProbDistribution (α × β × γ)) :
    0 ≤ totalCorrelation (MState.ofClassical q) := by
  rw [diagonal_correlation_eq_kl]
  exact kl_nonneg_support _ _ (marginalProduct_support q)

theorem classical_injective : Function.Injective (MState.ofClassical (d := α)) := by
  intro p q h
  apply ProbDistribution.ext
  intro a
  apply Subtype.ext
  have he := congrArg (fun τ : MState α => τ.m a a) h
  simpa only [classical_apply, ite_true, Complex.ofReal_inj] using he

/-- Zero spectral total correlation earns the actual tensor product of the marginals. -/
theorem diagonal_totalCorrelation_eq_zero_iff (q : ProbDistribution (α × β × γ)) :
    totalCorrelation (MState.ofClassical q) = 0 ↔
      MState.ofClassical q = (MState.ofClassical q).traceRight.prod
        ((MState.ofClassical q).traceLeft.traceRight.prod
          (MState.ofClassical q).traceLeft.traceLeft) := by
  rw [diagonal_correlation_eq_kl, kl_zero_iff_support _ _ (marginalProduct_support q)]
  simp only [classical_traceRight, classical_traceLeft, classical_prod]
  change toFinDist q = toFinDist (marginalProduct q) ↔
    MState.ofClassical q = MState.ofClassical (marginalProduct q)
  exact toFinDist_injective.eq_iff.trans classical_injective.eq_iff.symm

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Full conditional correlation averages actual three-fragment spectral gaps. -/
def conditionalCorrelation (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) : ℝ :=
  ∑ s, (p s : ℝ) * totalCorrelation (MState.ofClassical (q s))

omit [DecidableEq ι] in
theorem conditionalCorrelation_nonneg (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) : 0 ≤ conditionalCorrelation p q :=
  Finset.sum_nonneg (fun s _ =>
    mul_nonneg Prob.zero_le_coe (diagonal_totalCorrelation_nonneg (q s)))

omit [DecidableEq ι] in
/-- Only positive-weight branches must factor when full conditional correlation vanishes. -/
theorem conditionalCorrelation_zero_iff (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) : conditionalCorrelation p q = 0 ↔
    ∀ s, 0 < (p s : ℝ) → MState.ofClassical (q s) =
      (MState.ofClassical (q s)).traceRight.prod
        ((MState.ofClassical (q s)).traceLeft.traceRight.prod
          (MState.ofClassical (q s)).traceLeft.traceLeft) := by
  rw [conditionalCorrelation, Finset.sum_eq_zero_iff_of_nonneg (fun s _ =>
    mul_nonneg Prob.zero_le_coe (diagonal_totalCorrelation_nonneg (q s)))]
  simp only [Finset.mem_univ, forall_true_left]
  constructor
  · intro h s hs
    apply (diagonal_totalCorrelation_eq_zero_iff (q s)).mp
    exact (mul_eq_zero.mp (h s)).resolve_left hs.ne'
  · intro h s
    by_cases hs : 0 < (p s : ℝ)
    · rw [(diagonal_totalCorrelation_eq_zero_iff (q s)).mpr (h s hs), mul_zero]
    · have hz : (p s : ℝ) = 0 := le_antisymm (not_lt.mp hs) Prob.zero_le_coe
      rw [hz, zero_mul]

/-- The actual joint classical distribution, with arbitrary normalized pointer weights. -/
def cqDistribution (p : ProbDistribution ι) (q : ι → ProbDistribution (α × β × γ)) :
    ProbDistribution (ι × (α × β × γ)) :=
  .mk' (fun x => (p x.1 : ℝ) * (q x.1 x.2 : ℝ))
    (fun _ => mul_nonneg Prob.zero_le_coe Prob.zero_le_coe)
    (by simp [Fintype.sum_prod_type, ← Finset.mul_sum])

/-- An actual density matrix with classical pointer labels and diagonal conditional states. -/
def cqState (p : ProbDistribution ι) (q : ι → ProbDistribution (α × β × γ)) :
    MState (ι × (α × β × γ)) := MState.ofClassical (cqDistribution p q)

@[simp] private theorem mk'_coe {X : Type*} [Fintype X] (f : X → ℝ) (h1 h2) (x : X) :
    ((ProbDistribution.mk' f h1 h2) x : ℝ) = f x := rfl

theorem cq_blocks (p : ProbDistribution ι) (q : ι → ProbDistribution (α × β × γ))
    (s t : ι) (e f : α × β × γ) :
    (cqState p q).m (s,e) (t,f) =
      if s = t then (p s : ℂ) * (MState.ofClassical (q s)).m e f else 0 := by
  simp only [cqState, classical_apply, cqDistribution, mk'_coe]
  split_ifs <;> simp_all

/-- Orthogonality of all actual local density records on positive-weight branches. -/
def ActiveOrthogonal (p : ProbDistribution ι)
    (a : ι → MState α) (b : ι → MState β) (c : ι → MState γ) : Prop :=
  ∀ s t, 0 < (p s : ℝ) → 0 < (p t : ℝ) → s ≠ t →
    (a s).m * (a t).m = 0 ∧ (b s).m * (b t).m = 0 ∧ (c s).m * (c t).m = 0

/-- Orthogonal records computed from the given actual conditional density matrices. -/
def ActiveOrthogonalRecords (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) : Prop :=
  ActiveOrthogonal p (fun s => (MState.ofClassical (q s)).traceRight)
    (fun s => (MState.ofClassical (q s)).traceLeft.traceRight)
    (fun s => (MState.ofClassical (q s)).traceLeft.traceLeft)

/-- Content-bearing SBS at a fixed system basis: actual full matrix reconstruction,
normalized factor states and orthogonal local records. Zero-weight slots are ignored. -/
def FixedPointerSBS3 (p : ProbDistribution ι) (ρ : MState (ι × (α × β × γ))) : Prop :=
  ∃ (a : ι → MState α) (b : ι → MState β) (c : ι → MState γ),
    ActiveOrthogonal p a b c ∧ ∀ s t (e f : α × β × γ),
      ρ.m (s,e) (t,f) =
        if s = t then (p s : ℂ) * ((a s).prod ((b s).prod (c s))).m e f else 0

/-- Equality of actual full blocks is equivalent to conditional products on active branches. -/
theorem cq_product_blocks_iff (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ))
    (a : ι → MState α) (b : ι → MState β) (c : ι → MState γ) :
    (∀ s t (e f : α × β × γ), (cqState p q).m (s,e) (t,f) =
      if s = t then (p s : ℂ) * ((a s).prod ((b s).prod (c s))).m e f else 0) ↔
    ∀ s, 0 < (p s : ℝ) → MState.ofClassical (q s) = (a s).prod ((b s).prod (c s)) := by
  constructor
  · intro h s hs
    apply MState.ext_m
    ext e f
    have he := h s s e f
    rw [cq_blocks, if_pos rfl, if_pos rfl] at he
    have hp : (p s : ℂ) ≠ 0 := by exact_mod_cast hs.ne'
    exact mul_left_cancel₀ hp he
  · intro h s t e f
    rw [cq_blocks]
    by_cases hst : s = t
    · subst t
      simp only [ite_true]
      by_cases hs : 0 < (p s : ℝ)
      · rw [h s hs]
      · have hz : (p s : ℝ) = 0 := le_antisymm (not_lt.mp hs) Prob.zero_le_coe
        have hz' : (p s : ℂ) = 0 := by exact_mod_cast hz
        rw [hz', zero_mul, zero_mul]
    · simp [hst]

/-- An exact finite diagonal SBS criterion. Entropy zero earns the missing full product;
in the reverse direction the actual blocks determine the local factors by partial trace. -/
theorem diagonal_sbs_iff (p : ProbDistribution ι)
    (q : ι → ProbDistribution (α × β × γ)) :
    FixedPointerSBS3 p (cqState p q) ↔
      ActiveOrthogonalRecords p q ∧ conditionalCorrelation p q = 0 := by
  constructor
  · rintro ⟨a, b, c, horth, hblocks⟩
    have hf := (cq_product_blocks_iff p q a b c).mp hblocks
    have h1 (s) (hs : 0 < (p s : ℝ)) :
        (MState.ofClassical (q s)).traceRight = a s := by rw [hf s hs]; simp
    have h2 (s) (hs : 0 < (p s : ℝ)) :
        (MState.ofClassical (q s)).traceLeft.traceRight = b s := by rw [hf s hs]; simp
    have h3 (s) (hs : 0 < (p s : ℝ)) :
        (MState.ofClassical (q s)).traceLeft.traceLeft = c s := by rw [hf s hs]; simp
    constructor
    · intro s t hs ht hst
      simpa only [h1 s hs, h1 t ht, h2 s hs, h2 t ht, h3 s hs, h3 t ht] using
        horth s t hs ht hst
    · apply (conditionalCorrelation_zero_iff p q).mpr
      intro s hs
      rw [h1 s hs, h2 s hs, h3 s hs]
      exact hf s hs
  · rintro ⟨horth, hzero⟩
    refine ⟨fun s => (MState.ofClassical (q s)).traceRight,
      fun s => (MState.ofClassical (q s)).traceLeft.traceRight,
      fun s => (MState.ofClassical (q s)).traceLeft.traceLeft, horth, ?_⟩
    exact (cq_product_blocks_iff p q _ _ _).mpr
      ((conditionalCorrelation_zero_iff p q).mp hzero)

end Marginals

/-- Both pointer outcomes have strictly positive probability in the main controls. -/
def fairWeights : ProbDistribution (Fin 2) := ProbDistribution.uniform

@[simp] theorem fairWeights_apply (s : Fin 2) : (fairWeights s : ℝ) = 1 / 2 := by
  simp [fairWeights, ProbDistribution.uniform]

theorem cqState_fair (q : Fin 2 → ProbDistribution E) :
    cqState fairWeights q = MState.ofClassical (broadcastDist q) := by
  rfl

theorem zero_totalCorrelation : totalCorrelation zeroState = 0 := by
  apply (diagonal_totalCorrelation_eq_zero_iff (ProbDistribution.constant (0,0,0))).mpr
  change zeroState = zeroState.traceRight.prod
    (zeroState.traceLeft.traceRight.prod zeroState.traceLeft.traceLeft)
  rw [zero_product]
  simp

theorem parity_totalCorrelation : totalCorrelation parityState = Real.log 2 := by
  simp only [totalCorrelation, parity_singles.1, parity_singles.2.1,
    parity_singles.2.2, record_entropy, parity_entropy]
  ring

/-- The parity counterexample has a strictly positive full conditional correlation. -/
theorem parity_conditionalCorrelation :
    conditionalCorrelation fairWeights conditionalDist = (1 / 2 : ℝ) * Real.log 2 := by
  simp only [conditionalCorrelation, Fin.sum_univ_two, fairWeights_apply]
  change (1 / 2 : ℝ) * totalCorrelation zeroState +
    (1 / 2 : ℝ) * totalCorrelation parityState = _
  rw [zero_totalCorrelation, parity_totalCorrelation]
  ring

theorem parity_conditionalCorrelation_pos :
    0 < conditionalCorrelation fairWeights conditionalDist := by
  rw [parity_conditionalCorrelation]
  exact mul_pos (by norm_num) (Real.log_pos (by norm_num))

theorem records_orthogonal_reverse : recordState.m * zeroRecord.m = 0 := by
  have h := congrArg Matrix.conjTranspose records_orthogonal
  simpa only [Matrix.conjTranspose_mul, zeroRecord.Hermitian.eq, recordState.Hermitian.eq,
    Matrix.conjTranspose_zero] using h

theorem localRecord_activeOrthogonal :
    ActiveOrthogonal fairWeights localRecord localRecord localRecord := by
  intro s t _ _ hst
  fin_cases s <;> fin_cases t
  · exact (hst rfl).elim
  · change zeroRecord.m * recordState.m = 0 ∧ zeroRecord.m * recordState.m = 0 ∧
      zeroRecord.m * recordState.m = 0
    exact ⟨records_orthogonal, records_orthogonal, records_orthogonal⟩
  · change recordState.m * zeroRecord.m = 0 ∧ recordState.m * zeroRecord.m = 0 ∧
      recordState.m * zeroRecord.m = 0
    exact ⟨records_orthogonal_reverse, records_orthogonal_reverse, records_orthogonal_reverse⟩
  · exact (hst rfl).elim

/-- The conditional-product reference meets the full criterion with two active records. -/
theorem reference_sbs : FixedPointerSBS3 fairWeights jointReference := by
  change FixedPointerSBS3 fairWeights (MState.ofClassical (broadcastDist referenceDist))
  rw [← cqState_fair referenceDist]
  refine ⟨localRecord, localRecord, localRecord, localRecord_activeOrthogonal, ?_⟩
  apply (cq_product_blocks_iff _ _ _ _ _).mpr
  intro s _
  exact reference_product s

theorem reference_criterion : ActiveOrthogonalRecords fairWeights referenceDist ∧
    conditionalCorrelation fairWeights referenceDist = 0 := by
  apply (diagonal_sbs_iff _ _).mp
  simpa only [cqState_fair, jointReference] using reference_sbs

/-- No choice of three product factors in this pointer basis repairs the parity state. -/
theorem parity_not_sbs : ¬ FixedPointerSBS3 fairWeights jointState := by
  intro h
  have hz := ((diagonal_sbs_iff fairWeights conditionalDist).mp
    (by simpa only [cqState_fair, jointState] using h)).2
  exact parity_conditionalCorrelation_pos.ne' hz

/-- A correlated conditional state at a zero-weight pointer value does not obstruct SBS. -/
theorem zero_weight_control :
    FixedPointerSBS3 (ProbDistribution.constant (0 : Fin 2))
      (cqState (ProbDistribution.constant 0) conditionalDist) ∧
    (ProbDistribution.constant (0 : Fin 2) 1 : ℝ) = 0 ∧
    ¬ ∃ a b c : MState Q, MState.ofClassical (conditionalDist 1) = a.prod (b.prod c) := by
  refine ⟨?_, by simp [ProbDistribution.constant], parity_not_product⟩
  apply (diagonal_sbs_iff _ _).mpr
  constructor
  · intro s t hs ht hst
    have hs0 : s = 0 := by
      by_contra h
      simp [ProbDistribution.constant, Ne.symm h] at hs
    have ht0 : t = 0 := by
      by_contra h
      simp [ProbDistribution.constant, Ne.symm h] at ht
    exact (hst (hs0.trans ht0.symm)).elim
  · apply (conditionalCorrelation_zero_iff _ _).mpr
    intro s hs
    have hs0 : s = 0 := by
      by_contra h
      simp [ProbDistribution.constant, Ne.symm h] at hs
    subst s
    apply (diagonal_totalCorrelation_eq_zero_iff _).mp
    exact zero_totalCorrelation

/-- Two active labels can have independent but identical records, so they are not SBS. -/
theorem indistinguishable_active_control :
    conditionalCorrelation fairWeights (fun _ => ProbDistribution.constant ((0,0,0) : E)) = 0 ∧
    ¬ FixedPointerSBS3 fairWeights
      (cqState fairWeights (fun _ => ProbDistribution.constant ((0,0,0) : E))) := by
  have hz : conditionalCorrelation fairWeights
      (fun _ => ProbDistribution.constant ((0,0,0) : E)) = 0 := by
    change ∑ s, (fairWeights s : ℝ) * totalCorrelation zeroState = 0
    simp [zero_totalCorrelation]
  refine ⟨hz, ?_⟩
  intro h
  have ho := ((diagonal_sbs_iff _ _).mp h).1 0 1
    (by simp) (by simp) (by decide)
  have he := congrArg (fun m : Matrix Q Q ℂ => m 0 0) ho.1
  change (zeroState.traceRight.m * zeroState.traceRight.m) 0 0 = 0 at he
  rw [zero_product] at he
  simp only [MState.traceRight_prod_eq, zeroRecord, classical_apply, Matrix.mul_apply] at he
  simp [ProbDistribution.constant] at he

/-- Both labels occur and the actual reference marginal is read by the explicit POVM. -/
theorem positive_reference_control : FixedPointerSBS3 fairWeights jointReference ∧
    (∀ s, 0 < (fairWeights s : ℝ)) ∧
    ∀ s, recordPOVM.measure (MState.ofClassical (referenceDist s)).traceRight =
      ProbDistribution.constant s := by
  refine ⟨reference_sbs, by intro s; simp, ?_⟩
  intro s
  change recordPOVM.measure (referenceConditional s).traceRight = _
  rw [reference_product]
  simpa using local_readout s

/-- The real logarithm's totalization makes support domination mathematically essential. -/
theorem kl_support_essential :
    klDivD (toFinDist (ProbDistribution.constant (0 : Fin 2)))
      (toFinDist (ProbDistribution.constant (1 : Fin 2))) = 0 ∧
    ProbDistribution.constant (0 : Fin 2) ≠ ProbDistribution.constant (1 : Fin 2) := by
  constructor
  · norm_num [klDivD, toFinDist, Fin.sum_univ_two, ProbDistribution.constant]
  · intro h
    have he := congrArg (fun p : ProbDistribution (Fin 2) => (p 0 : ℝ)) h
    norm_num [ProbDistribution.constant] at he

#check FixedPointerSBS3
#check diagonal_totalCorrelation_eq_zero_iff
assert_pure_kernel gibbs_slack_support
assert_pure_kernel kl_nonneg_support
assert_pure_kernel kl_zero_iff_support
assert_pure_kernel crossEntropy_eq_add_kl_support
assert_pure_kernel marginalProduct_support
assert_pure_kernel crossEntropy_marginalProduct
assert_pure_kernel diagonal_correlation_eq_kl
assert_pure_kernel diagonal_totalCorrelation_nonneg
assert_pure_kernel diagonal_totalCorrelation_eq_zero_iff
assert_pure_kernel conditionalCorrelation_nonneg
assert_pure_kernel conditionalCorrelation_zero_iff
assert_pure_kernel cq_blocks
assert_pure_kernel cq_product_blocks_iff
assert_pure_kernel diagonal_sbs_iff
assert_pure_kernel parity_conditionalCorrelation_pos
assert_pure_kernel reference_sbs
assert_pure_kernel parity_not_sbs
assert_pure_kernel zero_weight_control
assert_pure_kernel indistinguishable_active_control
assert_pure_kernel positive_reference_control
assert_pure_kernel kl_support_essential
#print axioms kl_zero_iff_support
#print axioms marginalProduct_support
#print axioms diagonal_correlation_eq_kl
#print axioms diagonal_totalCorrelation_eq_zero_iff
#print axioms conditionalCorrelation_zero_iff
#print axioms diagonal_sbs_iff
#print axioms positive_reference_control
#print axioms parity_not_sbs
#print axioms zero_weight_control
#print axioms indistinguishable_active_control
#print axioms kl_support_essential

end PhysProof.QuantumDarwinism.SpectrumBroadcastDiagonalCriterion
