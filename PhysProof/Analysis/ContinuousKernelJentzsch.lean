import PhysProof.Analysis.ContinuousKernelCompact
import PhysProof.Analysis.JentzschSimplicity
import PhysProof.Util.AssertPureKernel

/-! # Jentzsch's theorem for continuous, everywhere-positive, symmetric kernels

One-line answer: on a compact Hausdorff, second-countable space with a nonzero finite Borel
measure, the integral operator of a real kernel that is continuous, symmetric and strictly
positive at every point has exactly one ground state up to scale, which is almost everywhere
positive, and its powers suppress every direction orthogonal to it, relative to the ground state,
by a fixed factor `δ / ‖T‖ < 1` per step.

## Main definitions

None of substance. `deltaKernel`, `asymKernel` and `affineKernel` are concrete kernels used as
controls.

## Main results

Operator-generic (any real inner product space `H`, any bounded `T` with `⟪T f, g⟫ = ⟪f, T g⟫`,
any eigenvector `T v₀ = ev₀ • v₀`; no compactness):

* `Jentzsch.pow_apply_le_of_orthogonal`: if `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`, then
  `‖Tⁿ w‖ ≤ δⁿ ‖w‖` for every `w ⊥ v₀` and every `n`. The orthogonal complement `v₀ᗮ` is
  invariant because `⟪v₀, T w⟫ = ⟪T v₀, w⟫ = ev₀ ⟪v₀, w⟫`. No sign condition on `δ` is needed.
* `Jentzsch.inner_pow_sub_le`: if moreover `‖v₀‖ = 1` and `0 ≤ δ`, then for all `f`, `g`,
  `|⟪f, Tⁿ g⟫ - ev₀ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖`. Here `0 ≤ δ` is used
  (`inner_pow_sub_le_fails_without_nonneg`).

For a kernel `K : C(X × X, ℝ)` on a compact space `X` with finite measure `μ`, writing
`T = kernelOperator μ K` from `PhysProof.ContinuousKernelCompact`:

* `exists_pos_le_kernel`: `K > 0` everywhere gives a single `c > 0` with `c ≤ K (x, y)` for all
  `x`, `y` (the minimum on the compact `X × X`; an empty `X` is allowed).
* `kernelOperator_apply_pos`: if `0 ≤ f` a.e. and `f ≠ 0` in `L²`, the continuous representative
  `toCont μ K f` of `T f` (`kernelOperator_coeFn_toCont`) is strictly positive at **every** point,
  being at least `c ∫ f > 0` (`toCont_ge_mul_integral`).
* `kernelOperator_isPositivityImproving_of_pos`: `T` is positivity-improving in the sense of
  `PhysProof.Analysis.IsPositivityImproving`. With `0 ≤ K` instead, `T` is positivity-preserving
  (`kernelOperator_isPositivityPreserving_of_nonneg`).
* `kernelOperator_ne_zero_of_pos`: `T ≠ 0` when `μ ≠ 0` (`[NeZero μ]`).
* `kernelOperator_groundState_of_pos`: with `[T2Space X] [SecondCountableTopology X]`,
  `[NeZero μ]` and `K (y, x) = K (x, y)`, the full conclusion of
  `PhysProof.Analysis.jentzsch_uniformGap_of_positivityImproving`: a unit `v₀` with
  `T v₀ = ‖T‖ • v₀`, `v₀ > 0` a.e., every eigenvector for `‖T‖` a multiple of `v₀`, and some
  `0 ≤ δ < ‖T‖` with `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`.
* `kernelOperator_pow_decay_of_pos`: the same `v₀` and `δ` also satisfy, for every `n`,
  `‖Tⁿ w‖ ≤ δⁿ ‖w‖` on `v₀ᗮ` and `|⟪f, Tⁿ g⟫ - ‖T‖ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖`.
* `kernelOperator_normalizedPow_tendsto`: with `r = δ / ‖T‖ ∈ [0, 1)`,
  `|⟪f, Tⁿ g⟫ / ‖T‖ⁿ - ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ rⁿ ‖f‖ ‖g‖`, so `⟪f, Tⁿ g⟫ / ‖T‖ⁿ` converges to
  `⟪f, v₀⟫ ⟪v₀, g⟫` for every `f`, `g`.

Controls, all kernel-checked:

* Positive control, the constant kernel `1` (rank one): for any top eigenvector `v₀ ≠ 0`,
  `T` vanishes on `v₀ᗮ` (`oneKernel_apply_eq_zero_of_orthogonal`), so `δ = 0` is admissible
  (`oneKernel_groundState_gap_zero`).
* Instance: the non-constant kernel `1 + x y` on `[0, 1]` with Lebesgue measure satisfies every
  hypothesis (`affineKernel_pos`, `affineKernel_symm`, and the example after them).
* Mutant (`0 < K` weakened to `0 ≤ K`): the Kronecker kernel on two points is continuous,
  symmetric and nonnegative, and its operator is the identity (`kernelOperator_deltaKernel`).
  The identity is the counterexample of `JentzschControls.simplicity_fails_for_positivityPreserving`;
  here it refutes the kernel-level claim directly (`groundState_fails_for_nonneg_kernel`,
  `isPositivityImproving_fails_for_nonneg_kernel`).
* Mutant (drop symmetry): the everywhere-positive kernel `[[1,4],[1,1]]` on two points has no
  unit `v` with `T v = ‖T‖ • v` (`groundState_fails_without_symmetry`).
* Mutant (drop `μ ≠ 0`): on the zero measure every kernel operator is `0`
  (`ne_zero_fails_for_zero_measure`).
* Mutant (drop `0 ≤ δ` from `Jentzsch.inner_pow_sub_le`): false on `ℝ` with `T = id`,
  `δ = -1`, `n = 1` (`inner_pow_sub_le_fails_without_nonneg`).

## Why this matters

`JentzschSimplicity` proves the uniform gap for any compact, self-adjoint,
positivity-improving operator, and `ContinuousKernelCompact` proves compactness and symmetry for
continuous kernels. Positivity improvement had been proved in the tree for the Wilson Gram
operator (`WilsonTransferL2Real.realTransfer_isPositivityImproving`) and for the control
operators of `JentzschControls` (the averaging operator, which is the constant kernel, and two
`2 × 2` matrices). This module proves it for every continuous kernel that is positive
everywhere on a compact space, so the three pieces compose into one statement with hypotheses
on the kernel alone. The power estimates turn the one-step gap into the
statement that `Tⁿ / ‖T‖ⁿ` approaches the projection onto `v₀` at the geometric rate `δ / ‖T‖`.
The same invariance-and-induction argument appears for one specific filter operator in
`PhysProof.Targets.GridAGSP` (`richardsonFilterCLM_pow_norm_le_orthogonal`).

## Where it breaks

* Real `L²` only. A complex version is not stated here.
* `δ` is existential. Nothing here bounds `‖T‖ - δ` from below in terms of `K`, `X` or `μ`, and
  no rate is computed for any kernel other than the rank-one control (`δ = 0`).
* Second countability of `X` is inherited from `kernelOperator_isSymmetric` (measurability of a
  continuous kernel for the product σ-algebra); Hausdorffness from
  `kernelOperator_isCompactOperator`. Neither is shown necessary.
* Strict positivity of `K` at every point is used for positivity improvement and cannot be
  weakened to `0 ≤ K` (the Kronecker mutant). Weaker conditions (positivity of some power of
  `T`, irreducibility) are not treated.
* No physical operator is instantiated. The Wilson Gram kernel of `WilsonTransferL2` is
  continuous and positive on a compact space, but applying this module to it, or to any transfer
  operator, is not done here. The closest in-tree instance is
  `PhysProof.WilsonGramPerronFrobenius.wilsonGram_groundState` (session 1061), which reaches
  that operator by another route (`realTransfer = realKernelOperator` plus the positivity
  improvement proved in `WilsonTransferL2Real`) and gives the per-eigenvalue form of Jentzsch
  (`perronFrobenius_gap_of_positivityImproving`: each other eigenvalue is below `‖T‖`), not the
  uniform `δ` or the power decay proved here.

## References

* R. Jentzsch, *Über Integralgleichungen mit positivem Kern*, J. reine angew. Math. 141 (1912)
  235-244.
* M. Reed and B. Simon, *Methods of Modern Mathematical Physics IV*, Thm XIII.43-44.

Provenance: session 1062, task `claude-continuous-kernel-jentzsch-2026-11-16`; builds on
`ContinuousKernelCompact` and `JentzschSimplicity` (session 1061).
-/

noncomputable section

namespace PhysProof.ContinuousKernelJentzsch

open MeasureTheory PhysProof.ContinuousKernelCompact PhysProof.Analysis
open scoped InnerProductSpace

/-! ### Powers of a self-adjoint operator on the complement of an eigenvector -/

namespace Jentzsch

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- For a self-adjoint `T` and an eigenvector `v₀`, `T` maps `v₀ᗮ` into itself:
`⟪v₀, T w⟫ = ⟪T v₀, w⟫ = ev₀ ⟪v₀, w⟫`. -/
theorem inner_apply_eq_zero_of_orthogonal (T : H →L[ℝ] H)
    (hsa : ∀ f g : H, ⟪T f, g⟫_ℝ = ⟪f, T g⟫_ℝ) {v₀ : H} {ev₀ : ℝ} (hv₀ : T v₀ = ev₀ • v₀)
    {w : H} (hw : ⟪v₀, w⟫_ℝ = 0) : ⟪v₀, T w⟫_ℝ = 0 := by
  rw [← hsa, hv₀, real_inner_smul_left, hw, mul_zero]

/-- Every power `Tⁿ` maps `v₀ᗮ` into itself. -/
theorem inner_pow_apply_eq_zero_of_orthogonal (T : H →L[ℝ] H)
    (hsa : ∀ f g : H, ⟪T f, g⟫_ℝ = ⟪f, T g⟫_ℝ) {v₀ : H} {ev₀ : ℝ} (hv₀ : T v₀ = ev₀ • v₀)
    {w : H} (hw : ⟪v₀, w⟫_ℝ = 0) (n : ℕ) : ⟪v₀, (T ^ n) w⟫_ℝ = 0 := by
  induction n with
  | zero => simpa using hw
  | succ n ih =>
    rw [pow_succ', mul_apply_eq_comp]
    exact inner_apply_eq_zero_of_orthogonal T hsa hv₀ ih

/-- `T v₀ = ev₀ • v₀` gives `Tⁿ v₀ = ev₀ⁿ • v₀`. -/
theorem pow_apply_eigen (T : H →L[ℝ] H) {v₀ : H} {ev₀ : ℝ} (hv₀ : T v₀ = ev₀ • v₀) (n : ℕ) :
    (T ^ n) v₀ = ev₀ ^ n • v₀ := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ', mul_apply_eq_comp, ih, map_smul, hv₀, smul_smul, pow_succ]

/-- **`n`-step decay on the orthogonal complement.** Let `T` be self-adjoint on a real inner
product space, `T v₀ = ev₀ • v₀`, and `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`. Then
`‖Tⁿ w‖ ≤ δⁿ ‖w‖` for every `w ⊥ v₀` and every `n`.

Proof: `v₀ᗮ` is `T`-invariant (`inner_pow_apply_eq_zero_of_orthogonal`), so the one-step bound
applies to `Tⁿ w` and induction finishes. If `δ < 0` the hypothesis forces every `w ⊥ v₀` to be
`0`, so no sign condition on `δ` is assumed. Neither compactness nor completeness is used. -/
theorem pow_apply_le_of_orthogonal (T : H →L[ℝ] H)
    (hsa : ∀ f g : H, ⟪T f, g⟫_ℝ = ⟪f, T g⟫_ℝ) {v₀ : H} {ev₀ : ℝ} (hv₀ : T v₀ = ev₀ • v₀)
    {δ : ℝ} (hδ : ∀ w : H, ⟪v₀, w⟫_ℝ = 0 → ‖T w‖ ≤ δ * ‖w‖)
    {w : H} (hw : ⟪v₀, w⟫_ℝ = 0) (n : ℕ) :
    ‖(T ^ n) w‖ ≤ δ ^ n * ‖w‖ := by
  rcases le_or_gt 0 δ with hδ0 | hδ0
  · induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ', mul_apply_eq_comp, pow_succ]
      calc ‖T ((T ^ n) w)‖ ≤ δ * ‖(T ^ n) w‖ :=
            hδ _ (inner_pow_apply_eq_zero_of_orthogonal T hsa hv₀ hw n)
        _ ≤ δ * (δ ^ n * ‖w‖) := mul_le_mul_of_nonneg_left ih hδ0
        _ = δ ^ n * δ * ‖w‖ := by ring
  · have h1 := hδ w hw
    have hw0 : ‖w‖ = 0 := le_antisymm (by nlinarith [norm_nonneg (T w), norm_nonneg w])
      (norm_nonneg w)
    rw [norm_eq_zero.1 hw0, map_zero, norm_zero, mul_zero]

/-- **Matrix elements of powers.** Let `T` be self-adjoint on a real inner product space, `v₀` a
unit vector with `T v₀ = ev₀ • v₀`, `0 ≤ δ`, and `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`. Then for
all `f`, `g` and `n`,

  `|⟪f, Tⁿ g⟫ - ev₀ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖`.

Proof: split `g = ⟪v₀, g⟫ v₀ + w` with `w ⊥ v₀` and `‖w‖ ≤ ‖g‖`; the `v₀` part contributes
exactly `ev₀ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫`, and `pow_apply_le_of_orthogonal` bounds the rest. The hypothesis
`0 ≤ δ` is needed: `inner_pow_sub_le_fails_without_nonneg` refutes the statement without it. -/
theorem inner_pow_sub_le (T : H →L[ℝ] H)
    (hsa : ∀ f g : H, ⟪T f, g⟫_ℝ = ⟪f, T g⟫_ℝ) {v₀ : H} (hv₀1 : ‖v₀‖ = 1) {ev₀ : ℝ}
    (hv₀ : T v₀ = ev₀ • v₀) {δ : ℝ} (hδ0 : 0 ≤ δ)
    (hδ : ∀ w : H, ⟪v₀, w⟫_ℝ = 0 → ‖T w‖ ≤ δ * ‖w‖) (n : ℕ) (f g : H) :
    |⟪f, (T ^ n) g⟫_ℝ - ev₀ ^ n * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)| ≤ δ ^ n * (‖f‖ * ‖g‖) := by
  set w := g - ⟪v₀, g⟫_ℝ • v₀ with hw_def
  have hv₀sq : ⟪v₀, v₀⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hv₀1, one_pow]
  have hw : ⟪v₀, w⟫_ℝ = 0 := by
    rw [hw_def, inner_sub_right, real_inner_smul_right, hv₀sq, mul_one, sub_self]
  have hTw : (T ^ n) w = (T ^ n) g - (⟪v₀, g⟫_ℝ * ev₀ ^ n) • v₀ := by
    rw [hw_def, map_sub, map_smul, pow_apply_eigen T hv₀, smul_smul]
  have hkey : ⟪f, (T ^ n) g⟫_ℝ - ev₀ ^ n * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ) = ⟪f, (T ^ n) w⟫_ℝ := by
    rw [hTw, inner_sub_right, real_inner_smul_right]; ring
  have hg : g = ⟪v₀, g⟫_ℝ • v₀ + w := by rw [hw_def]; abel
  have hsq : ‖g‖ ^ 2 = ⟪v₀, g⟫_ℝ ^ 2 + ‖w‖ ^ 2 := by
    conv_lhs => rw [hg]
    rw [norm_add_sq_real, norm_smul, hv₀1, real_inner_smul_left, hw, Real.norm_eq_abs, mul_one,
      sq_abs]
    ring
  have hwle : ‖w‖ ≤ ‖g‖ :=
    (pow_le_pow_iff_left₀ (norm_nonneg w) (norm_nonneg g) two_ne_zero).1
      (by rw [hsq]; nlinarith [sq_nonneg ⟪v₀, g⟫_ℝ])
  rw [hkey]
  calc |⟪f, (T ^ n) w⟫_ℝ| ≤ ‖f‖ * ‖(T ^ n) w‖ := abs_real_inner_le_norm _ _
    _ ≤ ‖f‖ * (δ ^ n * ‖w‖) :=
        mul_le_mul_of_nonneg_left (pow_apply_le_of_orthogonal T hsa hv₀ hδ hw n) (norm_nonneg _)
    _ ≤ ‖f‖ * (δ ^ n * ‖g‖) :=
        mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hwle (pow_nonneg hδ0 n))
          (norm_nonneg _)
    _ = δ ^ n * (‖f‖ * ‖g‖) := by ring

end Jentzsch

/-! ### Positivity improvement from a positive continuous kernel -/

section Kernel

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
variable (μ : Measure X) [IsFiniteMeasure μ]

omit [MeasurableSpace X] [BorelSpace X] in
/-- **A uniform floor under a positive kernel.** A continuous kernel that is strictly positive
at every point of the compact space `X × X` is bounded below by one constant `c > 0`: its
minimum. For empty `X` any `c` works. -/
theorem exists_pos_le_kernel {K : C(X × X, ℝ)} (hK : ∀ p, 0 < K p) :
    ∃ c > 0, ∀ x y, c ≤ K (x, y) := by
  rcases isEmpty_or_nonempty X with hX | hX
  · exact ⟨1, one_pos, fun x => isEmptyElim x⟩
  · obtain ⟨p, -, hp⟩ := (isCompact_univ (X := X × X)).exists_isMinOn Set.univ_nonempty
      K.continuous.continuousOn
    exact ⟨K p, hK p, fun x y => isMinOn_iff.mp hp (x, y) (Set.mem_univ _)⟩

/-- Each kernel section times an `L²` class is integrable (the section is bounded by `‖K‖`, and
`L² ⊆ L¹` for a finite measure). -/
theorem integrable_kernel_mul (K : C(X × X, ℝ)) (f : Lp ℝ 2 μ) (x : X) :
    Integrable (fun y => K (x, y) * f y) μ := by
  have hf : Integrable f μ := (Lp.memLp f).integrable (by norm_num)
  refine hf.bdd_mul (c := ‖K‖)
    (K.continuous.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable
    (Filter.Eventually.of_forall fun y => K.norm_coe_le_norm (x, y))

omit [TopologicalSpace X] [CompactSpace X] [BorelSpace X] in
/-- A real `L²` class that is nonnegative almost everywhere and nonzero has positive integral
(finite measure). -/
theorem integral_pos_of_nonneg_of_ne_zero {f : Lp ℝ 2 μ} (hf : ∀ᵐ y ∂μ, 0 ≤ f y)
    (hne : f ≠ 0) : 0 < ∫ y, f y ∂μ := by
  have hint : Integrable f μ := (Lp.memLp f).integrable (by norm_num)
  refine (integral_nonneg_of_ae hf).lt_of_ne fun h => hne ?_
  rw [Lp.eq_zero_iff_ae_eq_zero]
  exact (integral_eq_zero_iff_of_nonneg_ae hf hint).mp h.symm

/-- The continuous function `toCont μ K f` is `x ↦ ∫ K(x, y) f(y) dμ(y)` at every point. -/
theorem toCont_apply_eq_integral (K : C(X × X, ℝ)) (f : Lp ℝ 2 μ) (x : X) :
    toCont μ K f x = ∫ y, K (x, y) * f y ∂μ :=
  applyFn_eq_integral μ K f x

/-- `toCont μ K f` is a continuous representative of the `L²` class `kernelOperator μ K f`. -/
theorem kernelOperator_coeFn_toCont (K : C(X × X, ℝ)) (f : Lp ℝ 2 μ) :
    kernelOperator μ K f =ᵐ[μ] toCont μ K f :=
  ContinuousMap.coeFn_toLp (E := ℝ) (p := 2) μ (𝕜 := ℝ) (toCont μ K f)

/-- A kernel lower bound `c` gives `c ∫ f ≤ (T f)(x)` at every point `x`, for every `f ≥ 0`
almost everywhere. -/
theorem toCont_ge_mul_integral {K : C(X × X, ℝ)} {c : ℝ} (hc : ∀ x y, c ≤ K (x, y))
    {f : Lp ℝ 2 μ} (hf : ∀ᵐ y ∂μ, 0 ≤ f y) (x : X) :
    c * ∫ y, f y ∂μ ≤ toCont μ K f x := by
  rw [toCont_apply_eq_integral, ← integral_const_mul]
  apply integral_mono_ae (((Lp.memLp f).integrable (by norm_num)).const_mul c)
    (integrable_kernel_mul μ K f x)
  filter_upwards [hf] with y hy
  exact mul_le_mul_of_nonneg_right (hc x y) hy

/-- **Strict positivity at every point.** If `K > 0` everywhere, `0 ≤ f` almost everywhere and
`f ≠ 0` in `L²`, then the continuous representative `toCont μ K f` of `kernelOperator μ K f`
(`kernelOperator_coeFn_toCont`) is strictly positive at every `x ∈ X`, not only almost
everywhere: it is at least `c ∫ f`, with `c > 0` from `exists_pos_le_kernel`. -/
theorem kernelOperator_apply_pos {K : C(X × X, ℝ)} (hK : ∀ p, 0 < K p) {f : Lp ℝ 2 μ}
    (hf : ∀ᵐ y ∂μ, 0 ≤ f y) (hne : f ≠ 0) (x : X) : 0 < toCont μ K f x := by
  obtain ⟨c, hc0, hc⟩ := exists_pos_le_kernel hK
  exact (mul_pos hc0 (integral_pos_of_nonneg_of_ne_zero μ hf hne)).trans_le
    (toCont_ge_mul_integral μ hc hf x)

/-- **The integral operator of an everywhere-positive continuous kernel is
positivity-improving** (`PhysProof.Analysis.IsPositivityImproving`, Reed–Simon IV
Def. XIII.43). No symmetry, Hausdorffness or second countability is used here. -/
theorem kernelOperator_isPositivityImproving_of_pos {K : C(X × X, ℝ)} (hK : ∀ p, 0 < K p) :
    IsPositivityImproving μ ⇑(kernelOperator μ K) := by
  intro f hf hne
  filter_upwards [kernelOperator_coeFn_toCont μ K f] with x hx
  rw [hx]
  exact kernelOperator_apply_pos μ hK hf hne x

/-- The weak companion: a nonnegative continuous kernel gives a positivity-preserving operator.
`isPositivityImproving_fails_for_nonneg_kernel` shows it need not be positivity-improving. -/
theorem kernelOperator_isPositivityPreserving_of_nonneg {K : C(X × X, ℝ)}
    (hK : ∀ p, 0 ≤ K p) : IsPositivityPreserving μ ⇑(kernelOperator μ K) := by
  intro f hf
  filter_upwards [kernelOperator_coeFn_toCont μ K f] with x hx
  rw [hx]
  simpa using toCont_ge_mul_integral μ (c := 0) (fun x y => hK (x, y)) hf x

/-- The constant function `1` is a nonzero `L²` class when `μ ≠ 0`. -/
theorem incl_one_ne_zero [NeZero μ] : incl ℝ μ (1 : C(X, ℝ)) ≠ 0 := by
  intro h
  have h1 := norm_incl_one_sq (𝕜 := ℝ) μ
  rw [h, norm_zero] at h1
  have h2 := measureReal_univ_pos (μ := μ)
  rw [← h1] at h2
  norm_num at h2

/-- An everywhere-positive kernel gives a nonzero operator when `μ ≠ 0`: `T 1 > 0` almost
everywhere. The hypothesis `[NeZero μ]` is needed (`ne_zero_fails_for_zero_measure`). -/
theorem kernelOperator_ne_zero_of_pos [NeZero μ] {K : C(X × X, ℝ)} (hK : ∀ p, 0 < K p) :
    kernelOperator μ K ≠ 0 := by
  intro h0
  have hnn : ∀ᵐ x ∂μ, (incl ℝ μ (1 : C(X, ℝ)) : X → ℝ) x ≥ 0 := by
    filter_upwards [ContinuousMap.coeFn_toLp (E := ℝ) (p := 2) μ (𝕜 := ℝ) (1 : C(X, ℝ))]
      with x hx
    rw [hx]; simp
  have hpos := kernelOperator_isPositivityImproving_of_pos μ hK _ hnn (incl_one_ne_zero μ)
  rw [h0, zero_apply] at hpos
  have hfalse : ∀ᵐ x ∂μ, False := by
    filter_upwards [hpos, Lp.coeFn_zero ℝ 2 μ] with x h1 h2
    rw [h2] at h1
    exact lt_irrefl _ h1
  rw [Filter.eventually_false_iff_eq_bot, ae_eq_bot] at hfalse
  exact NeZero.ne μ hfalse

/-- **Jentzsch's theorem with a uniform gap for continuous positive symmetric kernels.**

Let `X` be compact, Hausdorff and second countable with its Borel σ-algebra, `μ ≠ 0` a finite
measure, and `K : C(X × X, ℝ)` with `K (x, y) > 0` and `K (y, x) = K (x, y)` for all `x`, `y`.
Then `T = kernelOperator μ K` on real `L²(μ)` has a unit vector `v₀` with

* `T v₀ = ‖T‖ • v₀`;
* `v₀ > 0` μ-almost everywhere;
* every eigenvector for `‖T‖` a real multiple of `v₀`;
* some `δ` with `0 ≤ δ < ‖T‖` and `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`.

This is `jentzsch_uniformGap_of_positivityImproving` with all four operator hypotheses
discharged from the kernel: compactness (`kernelOperator_isCompactOperator`), symmetry
(`kernelOperator_isSymmetric`), `T ≠ 0` (`kernelOperator_ne_zero_of_pos`) and positivity
improvement (`kernelOperator_isPositivityImproving_of_pos`). `δ` is not estimated. -/
theorem kernelOperator_groundState_of_pos [T2Space X] [SecondCountableTopology X] [NeZero μ]
    {K : C(X × X, ℝ)} (hK : ∀ p, 0 < K p) (hsymm : ∀ x y, K (y, x) = K (x, y)) :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ kernelOperator μ K v₀ = ‖kernelOperator μ K‖ • v₀ ∧
      (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      (∀ w : Lp ℝ 2 μ, kernelOperator μ K w = ‖kernelOperator μ K‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖kernelOperator μ K‖ ∧
        ∀ w : Lp ℝ 2 μ, ⟪v₀, w⟫_ℝ = 0 → ‖kernelOperator μ K w‖ ≤ δ * ‖w‖ :=
  jentzsch_uniformGap_of_positivityImproving _ (kernelOperator_isCompactOperator μ K)
    (kernelOperator_isSymmetric μ K fun x y => by simpa using hsymm x y)
    (kernelOperator_ne_zero_of_pos μ hK) (kernelOperator_isPositivityImproving_of_pos μ hK)

/-- A symmetric real kernel gives `⟪T f, g⟫ = ⟪f, T g⟫` (`kernelOperator_isSymmetric` over `ℝ`). -/
theorem kernelOperator_inner_symm [SecondCountableTopology X] {K : C(X × X, ℝ)}
    (hsymm : ∀ x y, K (y, x) = K (x, y)) (f g : Lp ℝ 2 μ) :
    ⟪kernelOperator μ K f, g⟫_ℝ = ⟪f, kernelOperator μ K g⟫_ℝ :=
  kernelOperator_isSymmetric μ K (fun x y => by simpa using hsymm x y) f g

/-- **Ground state with `n`-step decay.** Under the hypotheses of
`kernelOperator_groundState_of_pos`, the same `v₀` and `δ` (`0 ≤ δ < ‖T‖`) satisfy, for every
`n`,

* `‖Tⁿ w‖ ≤ δⁿ ‖w‖` for every `w ⊥ v₀`;
* `|⟪f, Tⁿ g⟫ - ‖T‖ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖` for all `f`, `g`.

`δ` is existential and not estimated in terms of `K`. -/
theorem kernelOperator_pow_decay_of_pos [T2Space X] [SecondCountableTopology X] [NeZero μ]
    {K : C(X × X, ℝ)} (hK : ∀ p, 0 < K p) (hsymm : ∀ x y, K (y, x) = K (x, y)) :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ kernelOperator μ K v₀ = ‖kernelOperator μ K‖ • v₀ ∧
      (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      (∀ w : Lp ℝ 2 μ, kernelOperator μ K w = ‖kernelOperator μ K‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖kernelOperator μ K‖ ∧
        (∀ (n : ℕ) (w : Lp ℝ 2 μ), ⟪v₀, w⟫_ℝ = 0 →
          ‖(kernelOperator μ K ^ n) w‖ ≤ δ ^ n * ‖w‖) ∧
        ∀ (n : ℕ) (f g : Lp ℝ 2 μ),
          |⟪f, (kernelOperator μ K ^ n) g⟫_ℝ -
              ‖kernelOperator μ K‖ ^ n * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)| ≤ δ ^ n * (‖f‖ * ‖g‖) := by
  obtain ⟨v₀, hv₀1, hv₀T, hv₀pos, hsimple, δ, hδ0, hδT, hδ⟩ :=
    kernelOperator_groundState_of_pos μ hK hsymm
  have hsa := kernelOperator_inner_symm μ hsymm
  exact ⟨v₀, hv₀1, hv₀T, hv₀pos, hsimple, δ, hδ0, hδT,
    fun n w hw => Jentzsch.pow_apply_le_of_orthogonal _ hsa hv₀T hδ hw n,
    fun n f g => Jentzsch.inner_pow_sub_le _ hsa hv₀1 hv₀T hδ0 hδ n f g⟩

/-- **Normalized powers converge to the ground-state projection at a geometric rate.** Under
the hypotheses of `kernelOperator_groundState_of_pos` there are a unit `v₀ > 0` a.e. with
`T v₀ = ‖T‖ • v₀` and a ratio `r` with `0 ≤ r < 1` such that, for all `f`, `g` and `n`,

  `|⟪f, Tⁿ g⟫ / ‖T‖ⁿ - ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ rⁿ ‖f‖ ‖g‖`,

and hence `⟪f, Tⁿ g⟫ / ‖T‖ⁿ → ⟪f, v₀⟫ ⟪v₀, g⟫`. The ratio is `r = δ / ‖T‖` for the `δ` of
`kernelOperator_pow_decay_of_pos`; its value is not computed. -/
theorem kernelOperator_normalizedPow_tendsto [T2Space X] [SecondCountableTopology X] [NeZero μ]
    {K : C(X × X, ℝ)} (hK : ∀ p, 0 < K p) (hsymm : ∀ x y, K (y, x) = K (x, y)) :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ kernelOperator μ K v₀ = ‖kernelOperator μ K‖ • v₀ ∧
      (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      ∃ r : ℝ, 0 ≤ r ∧ r < 1 ∧
        (∀ (n : ℕ) (f g : Lp ℝ 2 μ),
          |⟪f, (kernelOperator μ K ^ n) g⟫_ℝ / ‖kernelOperator μ K‖ ^ n -
              ⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ| ≤ r ^ n * (‖f‖ * ‖g‖)) ∧
        ∀ f g : Lp ℝ 2 μ, Filter.Tendsto (fun n : ℕ => ⟪f, (kernelOperator μ K ^ n) g⟫_ℝ /
          ‖kernelOperator μ K‖ ^ n) Filter.atTop (nhds (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)) := by
  obtain ⟨v₀, hv₀1, hv₀T, hv₀pos, -, δ, hδ0, hδT, -, hinner⟩ :=
    kernelOperator_pow_decay_of_pos μ hK hsymm
  set T := kernelOperator μ K with hT
  have hTpos : 0 < ‖T‖ := hδ0.trans_lt hδT
  have hr0 : 0 ≤ δ / ‖T‖ := div_nonneg hδ0 hTpos.le
  have hr1 : δ / ‖T‖ < 1 := (div_lt_one hTpos).2 hδT
  have hbound : ∀ (n : ℕ) (f g : Lp ℝ 2 μ),
      |⟪f, (T ^ n) g⟫_ℝ / ‖T‖ ^ n - ⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ| ≤ (δ / ‖T‖) ^ n * (‖f‖ * ‖g‖) := by
    intro n f g
    have hpow : 0 < ‖T‖ ^ n := pow_pos hTpos n
    have heq : ⟪f, (T ^ n) g⟫_ℝ / ‖T‖ ^ n - ⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ =
        (⟪f, (T ^ n) g⟫_ℝ - ‖T‖ ^ n * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)) / ‖T‖ ^ n := by
      field_simp
    rw [heq, abs_div, abs_of_pos hpow, div_le_iff₀ hpow, div_pow,
      div_mul_eq_mul_div, div_mul_cancel₀ _ hpow.ne']
    exact hinner n f g
  refine ⟨v₀, hv₀1, hv₀T, hv₀pos, δ / ‖T‖, hr0, hr1, hbound, fun f g => ?_⟩
  have hlim : Filter.Tendsto (fun n : ℕ => (δ / ‖T‖) ^ n * (‖f‖ * ‖g‖)) Filter.atTop
      (nhds 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hr0 hr1).mul_const (‖f‖ * ‖g‖)
  refine tendsto_iff_norm_sub_tendsto_zero.2
    (squeeze_zero (fun n => norm_nonneg _) (fun n => ?_) hlim)
  rw [Real.norm_eq_abs]
  exact hbound n f g

end Kernel

/-! ### Positive control: the constant kernel (rank one, `δ = 0`) -/

section ConstantKernel

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
variable (μ : Measure X) [IsFiniteMeasure μ]

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
/-- The constant kernel `1` is positive everywhere. -/
theorem oneKernel_pos : ∀ p : X × X, 0 < (1 : C(X × X, ℝ)) p := fun p => by simp

/-- The constant kernel acts as `f ↦ ⟪1, f⟫ • 1`. -/
theorem kernelOperator_one_apply (f : Lp ℝ 2 μ) :
    kernelOperator μ (1 : C(X × X, ℝ)) f = ⟪incl ℝ μ (1 : C(X, ℝ)), f⟫_ℝ • incl ℝ μ 1 := by
  have h1 : (1 : C(X × X, ℝ)) = prodKernel 1 1 := by
    ext p
    simp
  rw [h1, kernelOperator_prodKernel, ContinuousLinearMap.smulRight_apply, innerSL_apply_apply,
    star_one]

/-- The constant function is a top eigenvector of the constant kernel: `T 1 = ‖T‖ • 1`. -/
theorem kernelOperator_one_incl_one_eq_norm_smul :
    kernelOperator μ (1 : C(X × X, ℝ)) (incl ℝ μ 1) =
      ‖kernelOperator μ (1 : C(X × X, ℝ))‖ • incl ℝ μ 1 := by
  rw [kernelOperator_one_incl_one (𝕜 := ℝ), norm_kernelOperator_one]
  simp

/-- For the constant kernel, `T` vanishes on the orthogonal complement of **any** nonzero top
eigenvector `v₀`. Simplicity (`IsPositivityImproving.topEigenspace_simple`) makes `1` a multiple
of `v₀`, so `w ⊥ v₀` gives `⟪1, w⟫ = 0` and `T w = ⟪1, w⟫ • 1 = 0`. -/
theorem oneKernel_apply_eq_zero_of_orthogonal {v₀ : Lp ℝ 2 μ}
    (hv₀ : kernelOperator μ (1 : C(X × X, ℝ)) v₀ = ‖kernelOperator μ (1 : C(X × X, ℝ))‖ • v₀)
    (hv₀0 : v₀ ≠ 0) {w : Lp ℝ 2 μ} (hw : ⟪v₀, w⟫_ℝ = 0) :
    kernelOperator μ (1 : C(X × X, ℝ)) w = 0 := by
  obtain ⟨c, hc⟩ := (kernelOperator_isPositivityImproving_of_pos μ (oneKernel_pos (X := X))
    ).topEigenspace_simple hv₀ hv₀0 _ (kernelOperator_one_incl_one_eq_norm_smul μ)
  rw [kernelOperator_one_apply, hc, real_inner_smul_left, hw, mul_zero, zero_smul]

/-- **Positive control: `δ = 0` is admissible for the rank-one kernel.** For the constant kernel
`1` and `μ ≠ 0`, the normalized constant `v₀ = 1 / ‖1‖` is a unit top eigenvector, positive
almost everywhere, and `‖T w‖ ≤ 0 · ‖w‖` for every `w ⊥ v₀`. Here `‖T‖ = μ(X) > 0`, so the gap
of `kernelOperator_groundState_of_pos` is as large as it can be. -/
theorem oneKernel_groundState_gap_zero [NeZero μ] :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧
      kernelOperator μ (1 : C(X × X, ℝ)) v₀ = ‖kernelOperator μ (1 : C(X × X, ℝ))‖ • v₀ ∧
      (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      ∀ w : Lp ℝ 2 μ, ⟪v₀, w⟫_ℝ = 0 → ‖kernelOperator μ (1 : C(X × X, ℝ)) w‖ ≤ 0 * ‖w‖ := by
  set u := incl ℝ μ (1 : C(X, ℝ)) with hu
  have hu0 : u ≠ 0 := incl_one_ne_zero μ
  have hnorm : 0 < ‖u‖ := norm_pos_iff.2 hu0
  have hv₀ : kernelOperator μ (1 : C(X × X, ℝ)) (‖u‖⁻¹ • u) =
      ‖kernelOperator μ (1 : C(X × X, ℝ))‖ • (‖u‖⁻¹ • u) := by
    rw [map_smul, kernelOperator_one_incl_one_eq_norm_smul, smul_comm]
  refine ⟨‖u‖⁻¹ • u, ?_, hv₀, ?_, ?_⟩
  · rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hnorm.ne']
  · filter_upwards [Lp.coeFn_smul ‖u‖⁻¹ u,
      ContinuousMap.coeFn_toLp (E := ℝ) (p := 2) μ (𝕜 := ℝ) (1 : C(X, ℝ))] with x h1 h2
    rw [h1, Pi.smul_apply, hu, h2]
    simpa using hnorm
  · intro w hw
    have hv₀0 : ‖u‖⁻¹ • u ≠ 0 := smul_ne_zero (inv_ne_zero hnorm.ne') hu0
    rw [oneKernel_apply_eq_zero_of_orthogonal μ hv₀ hv₀0 hw, norm_zero, zero_mul]

end ConstantKernel

/-! ### Negative controls (mutants), refuted in the kernel -/

section Mutants

/-- The Kronecker kernel `δᵢⱼ` on two points: continuous, symmetric, nonnegative, not positive. -/
def deltaKernel : C(Fin 2 × Fin 2, ℝ) :=
  ⟨fun p => if p.1 = p.2 then 1 else 0, continuous_of_discreteTopology⟩

theorem deltaKernel_nonneg : ∀ p, 0 ≤ deltaKernel p := fun p => by
  change 0 ≤ (if p.1 = p.2 then (1 : ℝ) else 0)
  split_ifs <;> norm_num

theorem deltaKernel_symm : ∀ x y, deltaKernel (y, x) = deltaKernel (x, y) := fun x y => by
  change (if y = x then (1 : ℝ) else 0) = if x = y then 1 else 0
  simp [eq_comm]

theorem deltaKernel_not_pos : ¬ ∀ p, 0 < deltaKernel p := fun h => by
  have := h (0, 1)
  change 0 < (if (0 : Fin 2) = 1 then (1 : ℝ) else 0) at this
  simp at this

/-- The Kronecker kernel with counting measure gives the identity on `L²(Fin 2)`: the operator
that `JentzschControls.simplicity_fails_for_positivityPreserving` uses as its counterexample. -/
theorem kernelOperator_deltaKernel :
    kernelOperator Measure.count deltaKernel =
      ContinuousLinearMap.id ℝ (Lp ℝ 2 (Measure.count : Measure (Fin 2))) := by
  symm
  apply eq_kernelOperator_of_coeFn
  intro f
  refine Filter.Eventually.of_forall fun x => ?_
  change f x = ∫ y, deltaKernel (x, y) * f y ∂Measure.count
  rw [integral_count]
  change f x = ∑ y, (if x = y then (1 : ℝ) else 0) * f y
  simp

/-- The Kronecker kernel operator is positivity-preserving
(`kernelOperator_isPositivityPreserving_of_nonneg`). -/
theorem deltaKernel_isPositivityPreserving :
    IsPositivityPreserving Measure.count ⇑(kernelOperator Measure.count deltaKernel) :=
  kernelOperator_isPositivityPreserving_of_nonneg _ deltaKernel_nonneg

/-- **Mutant (`0 < K` weakened to `0 ≤ K`), positivity level.** The nonnegative Kronecker kernel
does not give a positivity-improving operator. -/
theorem isPositivityImproving_fails_for_nonneg_kernel :
    ¬ IsPositivityImproving Measure.count ⇑(kernelOperator Measure.count deltaKernel) := by
  rw [kernelOperator_deltaKernel]
  exact JentzschControls.id_not_isPositivityImproving

/-- **Mutant (`0 < K` weakened to `0 ≤ K`), simplicity level.** For continuous, symmetric,
nonnegative kernels the top eigenspace need not be one-dimensional: the Kronecker kernel on two
points gives the identity, whose eigenspace for `‖id‖ = 1` contains both point indicators. -/
theorem groundState_fails_for_nonneg_kernel :
    ¬ ∀ K : C(Fin 2 × Fin 2, ℝ), (∀ p, 0 ≤ K p) → (∀ x y, K (y, x) = K (x, y)) →
      ∃ v₀ : Lp ℝ 2 (Measure.count : Measure (Fin 2)),
        kernelOperator Measure.count K v₀ = ‖kernelOperator Measure.count K‖ • v₀ ∧
        ∀ w : Lp ℝ 2 (Measure.count : Measure (Fin 2)),
          kernelOperator Measure.count K w = ‖kernelOperator Measure.count K‖ • w →
            ∃ c : ℝ, w = c • v₀ := by
  intro h
  obtain ⟨v₀, -, hsimple⟩ := h deltaKernel deltaKernel_nonneg deltaKernel_symm
  rw [kernelOperator_deltaKernel, JentzschControls.norm_id_two] at hsimple
  have hid : ∀ f : Lp ℝ 2 (Measure.count : Measure (Fin 2)),
      ContinuousLinearMap.id ℝ _ f = (1 : ℝ) • f := fun f => by rw [one_smul]; rfl
  exact JentzschControls.e_not_both_multiples v₀ ⟨hsimple _ (hid _), hsimple _ (hid _)⟩

/-- On the zero measure every kernel operator is `0` (its `L²` space is trivial). -/
theorem kernelOperator_zeroMeasure {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] (K : C(X × X, ℝ)) :
    kernelOperator (0 : Measure X) K = 0 := by
  ext1 f
  refine Lp.ext ?_
  have h0 : ae (0 : Measure X) = ⊥ := ae_eq_bot.2 rfl
  change ∀ᶠ x in ae (0 : Measure X), _ = _
  rw [h0]
  exact Filter.eventually_bot

/-- **Mutant (drop `[NeZero μ]`).** `kernelOperator_ne_zero_of_pos` is false on the zero
measure, even for the constant kernel `1`. -/
theorem ne_zero_fails_for_zero_measure :
    ¬ ∀ K : C(Unit × Unit, ℝ), (∀ p, 0 < K p) → kernelOperator (0 : Measure Unit) K ≠ 0 :=
  fun h => h 1 oneKernel_pos (kernelOperator_zeroMeasure 1)

/-- **Mutant (drop `0 ≤ δ` from `Jentzsch.inner_pow_sub_le`).** On `ℝ` with `T = id`, `v₀ = 1`
and `δ = -1`, the orthogonal complement of `v₀` is `{0}`, so the one-step hypothesis holds, but
at `n = 1`, `f = g = 1` the claimed bound reads `0 ≤ -1`. -/
theorem inner_pow_sub_le_fails_without_nonneg :
    ¬ ∀ (T : ℝ →L[ℝ] ℝ), (∀ f g : ℝ, ⟪T f, g⟫_ℝ = ⟪f, T g⟫_ℝ) → ∀ v₀ : ℝ, ‖v₀‖ = 1 →
      ∀ ev₀ : ℝ, T v₀ = ev₀ • v₀ → ∀ δ : ℝ, (∀ w : ℝ, ⟪v₀, w⟫_ℝ = 0 → ‖T w‖ ≤ δ * ‖w‖) →
        ∀ (n : ℕ) (f g : ℝ),
          |⟪f, (T ^ n) g⟫_ℝ - ev₀ ^ n * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)| ≤ δ ^ n * (‖f‖ * ‖g‖) := by
  intro h
  have hδ : ∀ w : ℝ, ⟪(1 : ℝ), w⟫_ℝ = 0 → ‖ContinuousLinearMap.id ℝ ℝ w‖ ≤ (-1) * ‖w‖ := by
    intro w hw
    simp at hw
    simp [hw]
  have := h (ContinuousLinearMap.id ℝ ℝ) (fun f g => rfl) 1 (by simp) 1 (by simp) (-1) hδ 1 1 1
  norm_num at this

/-- On two points with counting measure the kernel operator is the matrix product. -/
theorem kernelOperator_two_apply (K : C(Fin 2 × Fin 2, ℝ))
    (f : Lp ℝ 2 (Measure.count : Measure (Fin 2))) (i : Fin 2) :
    kernelOperator Measure.count K f i = K (i, 0) * f 0 + K (i, 1) * f 1 := by
  rw [JentzschControls.ae_apply (kernelOperator_coeFn Measure.count K f) i]
  change ∫ y, K (i, y) * f y ∂Measure.count = _
  rw [integral_count, Fin.sum_univ_two]

/-- The everywhere-positive, non-symmetric kernel `[[1,4],[1,1]]` on two points. -/
def asymKernel : C(Fin 2 × Fin 2, ℝ) :=
  ⟨fun p => if p.1 = 0 ∧ p.2 = 1 then 4 else 1, continuous_of_discreteTopology⟩

theorem asymKernel_pos : ∀ p, 0 < asymKernel p := fun p => by
  change 0 < (if p.1 = 0 ∧ p.2 = 1 then (4 : ℝ) else 1)
  split_ifs <;> norm_num

theorem asymKernel_not_symm : ¬ ∀ x y, asymKernel (y, x) = asymKernel (x, y) := fun h => by
  have := h 0 1
  change (if (1 : Fin 2) = 0 ∧ (0 : Fin 2) = 1 then (4 : ℝ) else 1) =
    if (0 : Fin 2) = 0 ∧ (1 : Fin 2) = 1 then 4 else 1 at this
  simp at this

/-- **Mutant (drop symmetry).** Without `K (y, x) = K (x, y)` the equation `T v = ‖T‖ • v` can
have no unit solution, even for an everywhere-positive kernel. For `[[1,4],[1,1]]`,
`‖T‖² ≥ ‖T e₁‖² = 17`, while the eigen-equations force `((‖T‖ - 1)² - 4) · v 1 = 0` and
`v 0 = (‖T‖ - 1) · v 1`, hence `v = 0`. -/
theorem groundState_fails_without_symmetry :
    ¬ ∀ K : C(Fin 2 × Fin 2, ℝ), (∀ p, 0 < K p) →
      ∃ v₀ : Lp ℝ 2 (Measure.count : Measure (Fin 2)), ‖v₀‖ = 1 ∧
        kernelOperator Measure.count K v₀ = ‖kernelOperator Measure.count K‖ • v₀ := by
  intro h
  obtain ⟨v, hv1, hv⟩ := h asymKernel asymKernel_pos
  set T := kernelOperator Measure.count asymKernel with hT
  have hK00 : asymKernel (0, 0) = 1 := rfl
  have hK01 : asymKernel (0, 1) = 4 := rfl
  have hK10 : asymKernel (1, 0) = 1 := rfl
  have hK11 : asymKernel (1, 1) = 1 := rfl
  -- `‖T‖² ≥ ‖T e₁‖² = 17`
  have he1 : ‖(JentzschControls.e 1 : Lp ℝ 2 (Measure.count : Measure (Fin 2)))‖ = 1 := by
    have h2 := JentzschControls.norm_sq_two (JentzschControls.e 1)
    rw [JentzschControls.e_apply, JentzschControls.e_apply] at h2
    norm_num at h2
    have h0 := norm_nonneg (JentzschControls.e 1 : Lp ℝ 2 (Measure.count : Measure (Fin 2)))
    rcases h2 with h | h
    · exact h
    · linarith
  have hTe1 := T.le_opNorm (JentzschControls.e 1)
  rw [he1, mul_one] at hTe1
  have hTe1sq : ‖T (JentzschControls.e 1)‖ ^ 2 = 17 := by
    rw [JentzschControls.norm_sq_two, hT, kernelOperator_two_apply, kernelOperator_two_apply,
      JentzschControls.e_apply, JentzschControls.e_apply, hK00, hK01, hK10, hK11]
    norm_num
  have hTsq : 17 ≤ ‖T‖ ^ 2 := by
    rw [← hTe1sq]
    exact pow_le_pow_left₀ (norm_nonneg _) hTe1 2
  have hTnn := norm_nonneg T
  -- the eigen-equations in coordinates
  have h0 := congrArg (fun g : Lp ℝ 2 (Measure.count : Measure (Fin 2)) => g 0) hv
  have h1 := congrArg (fun g : Lp ℝ 2 (Measure.count : Measure (Fin 2)) => g 1) hv
  simp only [hT, kernelOperator_two_apply, JentzschControls.two_smul_apply, hK00, hK01, hK10,
    hK11] at h0 h1
  have hn := JentzschControls.norm_sq_two v
  rw [hv1] at hn
  -- `((‖T‖ - 1)² - 4) v₁ = 0` and `(‖T‖ - 1)² > 4`, so `v₁ = 0`, then `v₀ = 0`.
  have hv1' : v 1 = 0 := by
    have hlam : 4 < (‖T‖ - 1) ^ 2 := by nlinarith
    have heq : ((‖T‖ - 1) ^ 2 - 4) * v 1 = 0 := by
      have e1 : v 0 = (‖T‖ - 1) * v 1 := by linarith
      have e2 : (‖T‖ - 1) * v 0 = 4 * v 1 := by linarith
      rw [e1] at e2
      linear_combination e2
    rcases mul_eq_zero.1 heq with h | h
    · linarith
    · exact h
  have hv0' : v 0 = 0 := by rw [hv1'] at h1; linarith
  rw [hv0', hv1'] at hn
  norm_num at hn

end Mutants

/-! ### An infinite-dimensional instance: the kernel `1 + x y` on `[0, 1]` -/

/-- The kernel `(x, y) ↦ 1 + x y` on the unit interval: continuous, symmetric, at least `1`. -/
def affineKernel : C(unitInterval × unitInterval, ℝ) :=
  ⟨fun p => 1 + (p.1 : ℝ) * p.2, by fun_prop⟩

theorem affineKernel_pos : ∀ p, 0 < affineKernel p := fun p => by
  change 0 < 1 + (p.1 : ℝ) * p.2
  have := mul_nonneg (unitInterval.nonneg p.1) (unitInterval.nonneg p.2)
  linarith

theorem affineKernel_symm : ∀ x y, affineKernel (y, x) = affineKernel (x, y) := fun x y => by
  change 1 + (y : ℝ) * x = 1 + (x : ℝ) * y
  ring

/-! ### Checks -/

#check @Jentzsch.pow_apply_le_of_orthogonal
#check @Jentzsch.inner_pow_sub_le
#check @exists_pos_le_kernel
#check @kernelOperator_apply_pos
#check @kernelOperator_isPositivityImproving_of_pos
#check @kernelOperator_ne_zero_of_pos
#check @kernelOperator_groundState_of_pos
#check @kernelOperator_pow_decay_of_pos
#check @kernelOperator_normalizedPow_tendsto

-- The hypotheses are satisfiable on an infinite-dimensional `L²`: real `L²([0, 1])` with Lebesgue
-- measure and the non-constant kernel `1 + x y`.
example : ∃ v₀ : Lp ℝ 2 (volume : Measure unitInterval), ‖v₀‖ = 1 ∧
    (∀ᵐ x ∂(volume : Measure unitInterval), 0 < v₀ x) ∧
    ∃ r : ℝ, 0 ≤ r ∧ r < 1 ∧ ∀ f g : Lp ℝ 2 (volume : Measure unitInterval),
      Filter.Tendsto (fun n : ℕ => ⟪f, (kernelOperator volume affineKernel ^ n) g⟫_ℝ /
        ‖kernelOperator volume affineKernel‖ ^ n) Filter.atTop
        (nhds (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)) := by
  obtain ⟨v₀, h1, -, hpos, r, hr0, hr1, -, hlim⟩ :=
    kernelOperator_normalizedPow_tendsto (volume : Measure unitInterval) affineKernel_pos
      affineKernel_symm
  exact ⟨v₀, h1, hpos, r, hr0, hr1, hlim⟩

-- Positive control on `[0, 1]`: for the constant kernel, `δ = 0`.
example : ∃ v₀ : Lp ℝ 2 (volume : Measure unitInterval), ‖v₀‖ = 1 ∧
    ∀ w, ⟪v₀, w⟫_ℝ = 0 →
      ‖kernelOperator volume (1 : C(unitInterval × unitInterval, ℝ)) w‖ ≤ 0 * ‖w‖ := by
  obtain ⟨v₀, h1, -, -, h⟩ := oneKernel_groundState_gap_zero (X := unitInterval) volume
  exact ⟨v₀, h1, h⟩

-- The constant kernel also falls under the general theorem.
example : ∃ v₀ : Lp ℝ 2 (volume : Measure unitInterval), ‖v₀‖ = 1 ∧
    (∀ᵐ x ∂(volume : Measure unitInterval), 0 < v₀ x) := by
  obtain ⟨v₀, h1, -, hpos, -⟩ := kernelOperator_groundState_of_pos (volume : Measure unitInterval)
    (oneKernel_pos (X := unitInterval)) (fun x y => rfl)
  exact ⟨v₀, h1, hpos⟩

-- The Kronecker kernel is a genuine nonnegative, symmetric, continuous kernel, not positive.
example : (∀ p, 0 ≤ deltaKernel p) ∧ (∀ x y, deltaKernel (y, x) = deltaKernel (x, y)) ∧
    ¬ ∀ p, 0 < deltaKernel p :=
  ⟨deltaKernel_nonneg, deltaKernel_symm, deltaKernel_not_pos⟩

-- The non-symmetric kernel is genuinely positive and genuinely non-symmetric.
example : (∀ p, 0 < asymKernel p) ∧ ¬ ∀ x y, asymKernel (y, x) = asymKernel (x, y) :=
  ⟨asymKernel_pos, asymKernel_not_symm⟩

#print axioms exists_pos_le_kernel
#print axioms kernelOperator_apply_pos
#print axioms kernelOperator_isPositivityImproving_of_pos
#print axioms kernelOperator_ne_zero_of_pos
#print axioms kernelOperator_groundState_of_pos
#print axioms Jentzsch.pow_apply_le_of_orthogonal
#print axioms Jentzsch.inner_pow_sub_le
#print axioms kernelOperator_pow_decay_of_pos
#print axioms kernelOperator_normalizedPow_tendsto
#print axioms oneKernel_groundState_gap_zero
#print axioms groundState_fails_for_nonneg_kernel
#print axioms isPositivityImproving_fails_for_nonneg_kernel
#print axioms groundState_fails_without_symmetry
#print axioms ne_zero_fails_for_zero_measure
#print axioms inner_pow_sub_le_fails_without_nonneg

end PhysProof.ContinuousKernelJentzsch

end

/-! ### Kernel-purity guards -/

namespace PhysProof.ContinuousKernelJentzsch
assert_pure_kernel Jentzsch.inner_apply_eq_zero_of_orthogonal
assert_pure_kernel Jentzsch.inner_pow_apply_eq_zero_of_orthogonal
assert_pure_kernel Jentzsch.pow_apply_eigen
assert_pure_kernel Jentzsch.pow_apply_le_of_orthogonal
assert_pure_kernel Jentzsch.inner_pow_sub_le
assert_pure_kernel exists_pos_le_kernel
assert_pure_kernel integrable_kernel_mul
assert_pure_kernel integral_pos_of_nonneg_of_ne_zero
assert_pure_kernel toCont_apply_eq_integral
assert_pure_kernel kernelOperator_coeFn_toCont
assert_pure_kernel toCont_ge_mul_integral
assert_pure_kernel kernelOperator_apply_pos
assert_pure_kernel kernelOperator_isPositivityImproving_of_pos
assert_pure_kernel kernelOperator_isPositivityPreserving_of_nonneg
assert_pure_kernel incl_one_ne_zero
assert_pure_kernel kernelOperator_ne_zero_of_pos
assert_pure_kernel kernelOperator_groundState_of_pos
assert_pure_kernel kernelOperator_inner_symm
assert_pure_kernel kernelOperator_pow_decay_of_pos
assert_pure_kernel kernelOperator_normalizedPow_tendsto
assert_pure_kernel oneKernel_pos
assert_pure_kernel kernelOperator_one_apply
assert_pure_kernel kernelOperator_one_incl_one_eq_norm_smul
assert_pure_kernel oneKernel_apply_eq_zero_of_orthogonal
assert_pure_kernel oneKernel_groundState_gap_zero
assert_pure_kernel deltaKernel_nonneg
assert_pure_kernel deltaKernel_symm
assert_pure_kernel deltaKernel_not_pos
assert_pure_kernel kernelOperator_deltaKernel
assert_pure_kernel deltaKernel_isPositivityPreserving
assert_pure_kernel isPositivityImproving_fails_for_nonneg_kernel
assert_pure_kernel groundState_fails_for_nonneg_kernel
assert_pure_kernel kernelOperator_zeroMeasure
assert_pure_kernel ne_zero_fails_for_zero_measure
assert_pure_kernel inner_pow_sub_le_fails_without_nonneg
assert_pure_kernel kernelOperator_two_apply
assert_pure_kernel asymKernel_pos
assert_pure_kernel asymKernel_not_symm
assert_pure_kernel groundState_fails_without_symmetry
assert_pure_kernel affineKernel_pos
assert_pure_kernel affineKernel_symm
end PhysProof.ContinuousKernelJentzsch
