import PhysProof.Physics.QFT.Constructive.WilsonBlockOperator

/-!
# Finite mixtures of actual Wilson block averages

Each summand is the actual Wilson conditional-expectation operator on real L2.
Nonnegative weights with sum one give a positive self-adjoint contraction that
fixes constants and preserves the Wilson mean, for every real inverse coupling.
The generator is `I - K`; its Dirichlet energy is the weighted sum of the squared
block residuals. Zero energy is equivalent to fixedness under every block with
positive weight, and also to fixedness under the mixture.

The Dirichlet form `⟪f, (I - K) f⟫` is not in general the one-step squared-norm
loss `‖f‖² - ‖K f‖²`. A concrete equal mixture of empty and whole blocks on the four-dimensional
side-four SU(2) torus proves both distinctions on a nonzero mean-zero state.
No spectral gap, strict contraction, mixing or continuum limit is asserted.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonBlockDynamics

open MeasureTheory WilsonConfiguration WilsonGibbs WilsonBlockOperator
open scoped BigOperators

variable {N : ℕ} {E ι : Type*} [Fintype E] [Fintype ι]

/-- A finite weighted mixture of the actual Wilson block operators. -/
def mixture (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E) (β : ℝ)
    (w : ι → ℝ) : State (N := N) P β →L[ℝ] State (N := N) P β :=
  ∑ i, w i • blockOperator P (B i) β

/-- The mixture acts by the weighted sum of the individual block averages. -/
theorem mixture_apply (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E) (β : ℝ)
    (w : ι → ℝ) (f : State (N := N) P β) :
    mixture P B β w f = ∑ i, w i • blockOperator P (B i) β f := by
  simp [mixture, ContinuousLinearMap.sum_apply]

/-- Real weighted block averages are self-adjoint even before normalization. -/
theorem mixture_selfAdjoint (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) : IsSelfAdjoint (mixture (N := N) P B β w) := by
  exact isSelfAdjoint_sum _ fun i _ =>
    (IsSelfAdjoint.all (w i)).smul (blockOperator_selfAdjoint P (B i) β)

/-- Nonnegative weights preserve positivity of the actual block operators. -/
theorem mixture_positive (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) :
    (mixture (N := N) P B β w).IsPositive := by
  exact ContinuousLinearMap.isPositive_sum _ fun i _ =>
    (blockOperator_positive P (B i) β).smul_of_nonneg (hw i)

/-- A normalized nonnegative mixture has operator norm at most one. -/
theorem norm_mixture_le_one (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) (hsum : ∑ i, w i = 1) :
    ‖mixture (N := N) P B β w‖ ≤ 1 := by
  calc
    ‖mixture (N := N) P B β w‖ ≤ ∑ i, ‖w i • blockOperator (N := N) P (B i) β‖ :=
      norm_sum_le _ _
    _ = ∑ i, w i := by
      apply Finset.sum_congr rfl
      intro i _
      rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (hw i), norm_blockOperator, mul_one]
    _ = 1 := hsum

/-- The mixture cannot increase the norm of any real Wilson L2 observable. -/
theorem norm_mixture_apply_le (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) (hsum : ∑ i, w i = 1)
    (f : State (N := N) P β) : ‖mixture P B β w f‖ ≤ ‖f‖ := by
  calc
    ‖mixture P B β w f‖ ≤ ‖mixture P B β w‖ * ‖f‖ :=
      (mixture P B β w).le_opNorm f
    _ ≤ 1 * ‖f‖ := mul_le_mul_of_nonneg_right
      (norm_mixture_le_one P B β w hw hsum) (norm_nonneg f)
    _ = ‖f‖ := one_mul _

/-- Normalized mixtures fix all constant observables. -/
@[simp] theorem mixture_constant (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hsum : ∑ i, w i = 1) (c : ℝ) :
    mixture (N := N) P B β w (constant P β c) = constant P β c := by
  simp only [mixture_apply, blockOperator_constant, ← Finset.sum_smul, hsum, one_smul]

/-- Fixed nonzero constants make the contraction bound sharp. -/
theorem norm_mixture (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) (hsum : ∑ i, w i = 1) :
    ‖mixture (N := N) P B β w‖ = 1 := by
  apply le_antisymm (norm_mixture_le_one P B β w hw hsum)
  have h := (mixture (N := N) P B β w).le_opNorm (constant P β 1)
  simpa only [mixture_constant P B β w hsum, norm_constant, abs_one, mul_one] using h

/-- Pairing with constant one computes the actual Wilson mean. -/
theorem inner_constant_one (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (f : State (N := N) P β) :
    inner ℝ (constant P β 1) f = ∫ U, f U ∂wilsonGibbs P β := by
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [constant_ae (N := N) P β 1] with U hU
  rw [hU]
  change f U * 1 = f U
  exact mul_one _

/-- A normalized mixture preserves the actual Wilson expectation on all L2. -/
theorem integral_mixture (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hsum : ∑ i, w i = 1) (f : State (N := N) P β) :
    (∫ U, mixture P B β w f U ∂wilsonGibbs P β) = ∫ U, f U ∂wilsonGibbs P β := by
  rw [← inner_constant_one, mixture_apply, inner_sum]
  simp_rw [inner_smul_right, inner_constant_one, integral_blockOperator]
  rw [← Finset.sum_mul, hsum, one_mul]

/-- The discrete block-dynamics generator `I - K`. -/
def generator (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E) (β : ℝ)
    (w : ι → ℝ) : State (N := N) P β →L[ℝ] State (N := N) P β :=
  ContinuousLinearMap.id ℝ (State P β) - mixture P B β w

/-- For normalized weights, the generator is the weighted sum of block residuals. -/
theorem generator_apply (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E) (β : ℝ)
    (w : ι → ℝ) (hsum : ∑ i, w i = 1) (f : State (N := N) P β) :
    generator P B β w f = ∑ i, w i • (f - blockOperator P (B i) β f) := by
  simp only [generator, ContinuousLinearMap.sub_apply, ContinuousLinearMap.id_apply,
    mixture_apply, smul_sub, Finset.sum_sub_distrib, ← Finset.sum_smul, hsum, one_smul]

/-- The Dirichlet form of actual finite block dynamics. -/
def energy (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E) (β : ℝ)
    (w : ι → ℝ) (f : State (N := N) P β) : ℝ :=
  inner ℝ f (generator P B β w f)

/-- Projection orthogonality identifies a single block's generator energy. -/
theorem inner_residual (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ)
    (f : State (N := N) P β) :
    inner ℝ f (f - blockOperator P B β f) = ‖f - blockOperator P B β f‖ ^ 2 := by
  rw [inner_sub_right, real_inner_self_eq_norm_sq, real_inner_comm (blockOperator P B β f) f,
    inner_blockOperator_self]
  linarith [norm_sq_decomposition P B β f]

/-- The Dirichlet energy is exactly the weighted squared-residual sum. -/
theorem energy_eq_sum_residual (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hsum : ∑ i, w i = 1) (f : State (N := N) P β) :
    energy P B β w f = ∑ i, w i * ‖f - blockOperator P (B i) β f‖ ^ 2 := by
  simp only [energy, generator_apply P B β w hsum, inner_sum, inner_smul_right,
    inner_residual]

/-- Nonnegative normalized weights give a nonnegative Dirichlet form. -/
theorem energy_nonneg (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) (hsum : ∑ i, w i = 1)
    (f : State (N := N) P β) : 0 ≤ energy P B β w f := by
  rw [energy_eq_sum_residual P B β w hsum]
  exact Finset.sum_nonneg fun i _ => mul_nonneg (hw i) (sq_nonneg _)

/-- The generator is self-adjoint. -/
theorem generator_selfAdjoint (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) : IsSelfAdjoint (generator (N := N) P B β w) := by
  exact (ContinuousLinearMap.isPositive_id.isSelfAdjoint).sub
    (mixture_selfAdjoint P B β w)

/-- The normalized nonnegative dynamics generator is positive. -/
theorem generator_positive (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) (hsum : ∑ i, w i = 1) :
    (generator (N := N) P B β w).IsPositive := by
  apply (ContinuousLinearMap.isPositive_iff' _).mpr
  refine ⟨generator_selfAdjoint P B β w, fun f => ?_⟩
  rw [real_inner_comm]
  exact energy_nonneg P B β w hw hsum f

/-- Zero energy means precisely that every positive-weight block fixes the state. -/
theorem energy_eq_zero_iff (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) (hsum : ∑ i, w i = 1)
    (f : State (N := N) P β) :
    energy P B β w f = 0 ↔ ∀ i, 0 < w i → blockOperator P (B i) β f = f := by
  rw [energy_eq_sum_residual P B β w hsum]
  constructor
  · intro h i hi
    have hall := (Finset.sum_eq_zero_iff_of_nonneg
      (fun j (_ : j ∈ Finset.univ) => mul_nonneg (hw j) (sq_nonneg _))).mp h
    have hz := (mul_eq_zero.mp (hall i (Finset.mem_univ i))).resolve_left (ne_of_gt hi)
    exact (sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hz))).symm
  · intro h
    apply Finset.sum_eq_zero
    intro i _
    by_cases hi : w i = 0
    · simp only [hi, zero_mul]
    · simp only [h i (lt_of_le_of_ne (hw i) (Ne.symm hi)), sub_self, norm_zero,
        zero_pow (by decide : (2 : ℕ) ≠ 0), mul_zero]

/-- Fixed states of the mixture are exactly common fixed states of its supported blocks. -/
theorem mixture_eq_self_iff (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i) (hsum : ∑ i, w i = 1)
    (f : State (N := N) P β) :
    mixture P B β w f = f ↔ ∀ i, 0 < w i → blockOperator P (B i) β f = f := by
  constructor
  · intro h
    apply (energy_eq_zero_iff P B β w hw hsum f).mp
    simp [energy, generator, h]
  · intro h
    rw [mixture_apply]
    calc
      ∑ i, w i • blockOperator P (B i) β f = ∑ i, w i • f := by
        apply Finset.sum_congr rfl
        intro i _
        by_cases hi : w i = 0
        · simp [hi]
        · rw [h i (lt_of_le_of_ne (hw i) (Ne.symm hi))]
      _ = f := by rw [← Finset.sum_smul, hsum, one_smul]

/-- Zero generator energy is equivalent to being stationary under the mixture. -/
theorem energy_eq_zero_iff_mixture_eq_self (P : Finset (Fin 4 → E × Bool))
    (B : ι → Finset E) (β : ℝ) (w : ι → ℝ) (hw : ∀ i, 0 ≤ w i)
    (hsum : ∑ i, w i = 1) (f : State (N := N) P β) :
    energy P B β w f = 0 ↔ mixture P B β w f = f :=
  (energy_eq_zero_iff P B β w hw hsum f).trans
    (mixture_eq_self_iff P B β w hw hsum f).symm

/-- Constants have zero Dirichlet energy. -/
theorem energy_constant (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hsum : ∑ i, w i = 1) (c : ℝ) :
    energy (N := N) P B β w (constant P β c) = 0 := by
  simp [energy, generator, mixture_constant P B β w hsum]

/-- A single block with unit weight recovers the existing block operator. -/
theorem mixture_singleton (P : Finset (Fin 4 → E × Bool)) (B : Finset E) (β : ℝ) :
    mixture (N := N) P (fun _ : Unit => B) β (fun _ => 1) = blockOperator P B β := by
  simp [mixture]

/-- Subtracting any constant leaves the block-dynamics Dirichlet energy unchanged. -/
theorem energy_sub_constant (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (hsum : ∑ i, w i = 1) (f : State (N := N) P β) (c : ℝ) :
    energy P B β w (f - constant P β c) = energy P B β w f := by
  rw [energy_eq_sum_residual P B β w hsum, energy_eq_sum_residual P B β w hsum]
  apply Finset.sum_congr rfl
  intro i _
  congr 2
  rw [map_sub, blockOperator_constant]
  abel

/-- The exact relation between Dirichlet energy and one-step squared-norm loss.
The residual correction prevents identifying these two quantities for mixtures. -/
theorem norm_loss_identity (P : Finset (Fin 4 → E × Bool)) (B : ι → Finset E)
    (β : ℝ) (w : ι → ℝ) (f : State (N := N) P β) :
    ‖f‖ ^ 2 - ‖mixture P B β w f‖ ^ 2 =
      2 * energy P B β w f - ‖f - mixture P B β w f‖ ^ 2 := by
  simp only [energy, generator, ContinuousLinearMap.sub_apply,
    ContinuousLinearMap.id_apply, inner_sub_right, real_inner_self_eq_norm_sq,
    norm_sub_sq_real]
  ring

/-! ## A genuine mixture that is not a projection -/

open LatticeRectangle WilsonPlaquetteGraph WilsonTorusNondegenerate

/-- Empty-block versus whole-block update, used as an explicit mixture control. -/
def refreshBlock (b : Bool) : Finset E := if b then Finset.univ else ∅

/-- Equal weights form a genuine probability distribution on the two updates. -/
theorem refresh_weights : (∀ _ : Bool, 0 ≤ (1 / 2 : ℝ)) ∧
    (∑ _ : Bool, (1 / 2 : ℝ)) = 1 := by
  norm_num [Fintype.sum_bool]

/-- A half identity, half whole-block Wilson refresh operator. -/
def lazyRefresh (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    State (N := N) P β →L[ℝ] State (N := N) P β :=
  mixture P refreshBlock β (fun _ : Bool => 1 / 2)

/-- Whole-block averaging removes the centered concrete origin plaquette state. -/
theorem wholeBlock_centeredOriginState (β : ℝ) :
    blockOperator (torusPlaquettes 4 4) Finset.univ β (centeredOriginState β) = 0 := by
  have horigin : blockOperator (torusPlaquettes 4 4) Finset.univ β (originState β) =
      constant (torusPlaquettes 4 4) β
        (∫ U, fourOriginObservable U ∂wilsonGibbs (torusPlaquettes 4 4) β) := by
    apply Lp.ext
    exact (blockOperator_univ_ae (torusPlaquettes 4 4) β
      continuous_fourOriginObservable.measurable zero_le_one
      abs_fourOriginObservable_le_one).trans (constant_ae _ _ _).symm
  simp only [centeredOriginState, map_sub, horigin, blockOperator_constant, sub_self]

/-- This genuine mixture scales a nonzero mean-zero state by exactly one half. -/
theorem lazyRefresh_centeredOriginState (β : ℝ) :
    lazyRefresh (torusPlaquettes 4 4) β (centeredOriginState β) =
      (1 / 2 : ℝ) • centeredOriginState β := by
  simp [lazyRefresh, mixture_apply, refreshBlock,
    wholeBlock_centeredOriginState, blockOperator_empty]

/-- Convex mixtures of the actual block projections need not be idempotent. -/
theorem lazyRefresh_not_idempotent (β : ℝ) :
    ¬ IsIdempotentElem (lazyRefresh (N := 2) (torusPlaquettes 4 4) β) := by
  intro h
  have heq := congrArg (fun T : State (N := 2) (torusPlaquettes 4 4) β →L[ℝ]
    State (N := 2) (torusPlaquettes 4 4) β => T (centeredOriginState β)) h
  change lazyRefresh _ β (lazyRefresh _ β (centeredOriginState β)) =
    lazyRefresh _ β (centeredOriginState β) at heq
  rw [lazyRefresh_centeredOriginState, map_smul, lazyRefresh_centeredOriginState,
    smul_smul] at heq
  have hn := congrArg norm heq
  simp only [norm_smul, Real.norm_eq_abs] at hn
  norm_num at hn
  exact centeredOriginState_ne_zero β hn

/-- An explicit actual Wilson example separates energy from squared-norm loss. -/
theorem lazyRefresh_energy_ne_norm_loss (β : ℝ) :
    energy (torusPlaquettes 4 4) refreshBlock β (fun _ : Bool => 1 / 2)
        (centeredOriginState β) ≠
      ‖centeredOriginState β‖ ^ 2 -
        ‖lazyRefresh (torusPlaquettes 4 4) β (centeredOriginState β)‖ ^ 2 := by
  have heigen := lazyRefresh_centeredOriginState β
  have henergy : energy (torusPlaquettes 4 4) refreshBlock β
      (fun _ : Bool => 1 / 2) (centeredOriginState β) =
      (1 / 2 : ℝ) * ‖centeredOriginState β‖ ^ 2 := by
    change inner ℝ (centeredOriginState β)
      (centeredOriginState β - lazyRefresh _ β (centeredOriginState β)) = _
    rw [heigen, inner_sub_right, inner_smul_right, real_inner_self_eq_norm_sq]
    ring
  rw [henergy, heigen, norm_smul]
  norm_num
  have hp := norm_pos_iff.mpr (centeredOriginState_ne_zero β)
  nlinarith [sq_pos_of_pos hp]

example : ‖mixture (N := 2) (∅ : Finset (Fin 4 → Unit × Bool))
    (fun _ : Bool => ∅) 0 (fun _ => (1 / 2 : ℝ))‖ = 1 := by
  apply norm_mixture
  · intro i; norm_num
  · norm_num [Fintype.sum_bool]

example : IsSelfAdjoint (mixture (N := 2) (∅ : Finset (Fin 4 → Unit × Bool))
    (fun _ : Unit => Finset.univ) (-1) (fun _ => 1)) := mixture_selfAdjoint _ _ _ _

#check @mixture
#check @norm_mixture
#check @integral_mixture
#check @energy_eq_sum_residual
#check @energy_eq_zero_iff
#check @mixture_eq_self_iff

assert_no_sorry energy_eq_sum_residual
assert_no_sorry energy_eq_zero_iff
assert_no_sorry mixture_eq_self_iff
assert_pure_kernel mixture_apply
assert_pure_kernel mixture_selfAdjoint
assert_pure_kernel mixture_positive
assert_pure_kernel norm_mixture_le_one
assert_pure_kernel norm_mixture_apply_le
assert_pure_kernel mixture_constant
assert_pure_kernel norm_mixture
assert_pure_kernel inner_constant_one
assert_pure_kernel integral_mixture
assert_pure_kernel generator_apply
assert_pure_kernel inner_residual
assert_pure_kernel energy_eq_sum_residual
assert_pure_kernel energy_nonneg
assert_pure_kernel generator_selfAdjoint
assert_pure_kernel generator_positive
assert_pure_kernel energy_eq_zero_iff
assert_pure_kernel mixture_eq_self_iff
assert_pure_kernel energy_eq_zero_iff_mixture_eq_self
assert_pure_kernel energy_constant
assert_pure_kernel mixture_singleton
assert_pure_kernel energy_sub_constant
assert_pure_kernel norm_loss_identity
assert_pure_kernel refresh_weights
assert_pure_kernel wholeBlock_centeredOriginState
assert_pure_kernel lazyRefresh_centeredOriginState
assert_pure_kernel lazyRefresh_not_idempotent
assert_pure_kernel lazyRefresh_energy_ne_norm_loss
#print axioms norm_mixture
#print axioms integral_mixture
#print axioms energy_eq_sum_residual
#print axioms energy_eq_zero_iff
#print axioms mixture_eq_self_iff
#print axioms lazyRefresh_not_idempotent
#print axioms lazyRefresh_energy_ne_norm_loss

end PhysProof.WilsonBlockDynamics
