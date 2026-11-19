/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTemporalTransfer
import PhysProof.Analysis.ContinuousKernelCompact
import PhysProof.Analysis.JentzschSimplicity
import Mathlib.Topology.Order.Compact
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# One positive ground state, and a gap below it, for the temporal-gauge slice operator

One-line answer: on one finite periodic spatial torus `(ZMod L)^ds`, the real integral operator
of the temporal-gauge `SU(N)` Wilson slice kernel `K_β(U, V)` of `WilsonTemporalTransfer` has,
at every real coupling `β`, a ground state that is unique up to scalar multiples: a unit vector
`v₀ > 0` almost everywhere with `T v₀ = ‖T‖ • v₀`, the `‖T‖`-eigenspace is the line through
`v₀`, and some `δ < ‖T‖` (not estimated) bounds `‖T w‖ ≤ δ ‖w‖` on every `w ⊥ v₀`. "Uniform"
below means one `δ` for all of `v₀ᗮ`; it does not mean uniform in the volume or the coupling.

## Main definitions

* `temporalKernelCM β`: the kernel `K_β(U, V) = temporalKernel β U V` as a continuous real
  function on pairs of slices (every real `β`); `temporalKernelCMComplex β`, the same kernel
  with complex values.
* `realTemporalTransfer N ds L β`: the integral operator `(T f)(U) = ∫ K_β(U, V) f(V) dV` on
  real `L²(configMeasure N (Edge ds L))`, built as
  `ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L)) (temporalKernelCM β)`.
  It is defined at every real `β`, including `β < 0`.

## Main results

* `realTemporalTransfer_isCompactOperator`, `realTemporalTransfer_isSymmetric` (every real
  `β`): from the continuous-kernel layer `ContinuousKernelCompact` and the kernel symmetry
  `temporalKernel_symm`.
* `temporalKernel_ge_of_compact`: a uniform positive lower bound `c ≤ K_β(U, V)`, from the
  minimum of the continuous, strictly positive kernel on the compact space of slice pairs.
  `c` is not computed.
* `realTemporalTransfer_isPositivityImproving` (every real `β`): a nonnegative nonzero `f` is
  mapped to an almost-everywhere strictly positive `T f`, since `(T f)(U) ≥ c ∫ f > 0` at every
  slice `U`. `realTemporalTransfer_ne_zero` follows.
* `temporalSlice_groundState` (every real `β`, every `N`, `ds` and `L ≠ 0`): the conclusion of
  `PhysProof.Analysis.jentzsch_uniformGap_of_positivityImproving` for this operator: a unit,
  almost-everywhere strictly positive eigenvector `v₀` for `‖T‖`, simplicity of `‖T‖`, and the
  existence of some `δ` with `0 ≤ δ < ‖T‖` and `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`.
  `temporalSlice_eigenvalue_le` restates the last item for eigenvectors: every eigenvalue of an
  eigenvector orthogonal to `v₀` has `|ev| ≤ δ`.
* `temporalTransfer_eq_kernelOperator`, `temporalTransfer_isCompactOperator` (`0 ≤ β`): the
  complex operator `WilsonTemporalTransfer.temporalTransfer` of session 1061 is the
  continuous-kernel operator of `temporalKernelCMComplex β`, hence compact.
* `norm_realTemporalTransfer_le_one` (`0 ≤ β`) and `norm_realTemporalTransfer_pos`.
* `temporalSlice_groundState_gap_nonvacuous` (`SU(2)`, `ds ≠ 0`, every `L ≠ 0`, every real
  `β`): the ground state together with a nonzero state `w ⊥ v₀` that is damped,
  `‖T w‖ < ‖T‖ ‖w‖`. It rests on `realSliceState_not_line` (real `L²` of the `SU(2)` slice space
  is not a line) and `exists_ne_zero_inner_eq_zero` (every vector has a nonzero orthogonal
  vector), so the gap clause of `temporalSlice_groundState` is not vacuous there.
* `no_second_groundState` restates the simplicity clause of `temporalSlice_groundState` for the
  Jentzsch vector `v₀` (no nonzero eigenvector for `‖T‖` is orthogonal to `v₀`). It is a
  corollary of that clause, not an independent control.
* Controls: `not_isPositivityImproving_zero` (the predicate is not vacuous on this measure
  space); `not_uniformBound_without_orthogonality` (the bound by `δ` fails on the whole space,
  so the restriction to `v₀ᗮ` does work); `no_orthogonal_topEigenvectors` (the negation of the
  mutant "there are two orthogonal nonzero eigenvectors for `‖T‖`", for every pair, not only
  pairs containing `v₀`); `not_negative_gapBound` against `negative_gapBound_of_ds_zero` (the
  mutant "some `δ < 0` bounds `T` on `v₀ᗮ`" is false for `SU(2)` with `ds ≠ 0` and true in the
  one-point model `ds = 0`, so this control tells the two apart);
  `avgOp_eq_realTemporalTransfer_zero` and `realTemporalTransfer_zero_groundState` (at `β = 0`
  the operator is the rank-one averaging operator, the constant state is the ground state and
  `δ = 0` works); `realTemporalTransfer_ne_zeroCoupling` (for `SU(2)`, `ds ≠ 0`, `β > 0` the
  operator is not that rank-one operator); `slice_subsingleton_of_ds_zero` (the degenerate
  model, see below); and examples at `N = 2`, `ds = 3`, `L = 4`, at `β = 1` and at `β = -1`.

## Why this matters

Jentzsch's theorem in `PhysProof.Analysis.JentzschSimplicity` is abstract operator theory on
`L²(X, μ)`. `WilsonGramPerronFrobenius` applies its quadratic-form-positive version to the
link-reflection Gram operator at `β ≥ 0`. This module applies the uniform-gap version, which
needs no quadratic-form positivity, to the temporal-gauge slice operator: one step of
slice-to-slice transfer on a finite spatial torus has one positive ground state, and every
state orthogonal to it is damped by a fixed factor `δ / ‖T‖ < 1` relative to it. Quadratic-form
positivity is proved in `WilsonTemporalTransfer` only for `0 ≤ β` (on complex `L²`); the
statement here also covers `β < 0`.

## Where it breaks (what is not proved)

* **Not a Yang–Mills mass gap.** There is no Gauss-law projection: temporal links are fixed to
  `1`, and the operator acts on all of `L²` of the slice, not on gauge-invariant states. The
  volume is finite. `δ` is not estimated, and nothing is uniform in `L`, `β` or `N`: `δ` and the
  ratio `δ / ‖T‖` may depend on all of them, and nothing here excludes the ratio tending to `1`
  as `L` grows.
* **Which operator.** `realTemporalTransfer` is neither `WilsonTransferL2.transfer` (the
  side-four link-reflection Gram operator on half-torus configurations, whose ground state is
  `WilsonGramPerronFrobenius.wilsonGram_groundState`) nor `Constructive.transferMatrix`, nor
  `PhysProof.transferMatrix` of `Targets/MassGapFromLattice.lean`. It is the real-scalar
  integral operator of the kernel `temporalKernel` of `WilsonTemporalTransfer`. That module's
  complex operator `temporalTransfer` is tied here to the continuous-kernel layer
  (`temporalTransfer_eq_kernelOperator`), but no statement relates the real operator to the
  complex one (for example through complexification), and no ground state of the complex
  operator is stated.
* **Quadratic-form positivity is not used**, and is not proved here for the real operator.
  Whether `⟪T f, f⟫ ≥ 0` holds for `β < 0` is not decided; the eigenvalues of `T` on `v₀ᗮ` may
  be negative, and the bound `|ev| ≤ δ` covers both signs.
* **Degenerate cases.** For `ds = 0` the torus has no edges and the slice space is one point
  (`slice_subsingleton_of_ds_zero`); for `N ≤ 1` the gauge group is one point
  (`WilsonTransferL2Real.gaugeGroup_zero_subsingleton`, `…_one_subsingleton`). In both cases
  real `L²` is one-dimensional and the statement is about a positive scalar: `v₀ᗮ = {0}`, so
  the gap clause holds for every `δ`, even a negative one (`negative_gapBound_of_ds_zero`, for
  `ds = 0` and the constant state). Non-degeneracy is proved here only for `SU(2)` with `ds ≠ 0`
  and any `L ≠ 0` (`realSliceState_not_line`, `exists_ne_zero_inner_eq_zero`,
  `temporalSlice_groundState_gap_nonvacuous`); that covers the examples at `N = 2`, `ds = 3`,
  `L = 4`. For `N ≥ 3` with `ds ≥ 1` it is expected by the same argument, from a non-identity
  element of `SU(N)`, but it is not proved here.
* **The ground state is not identified.** At `β = 0` it is the constant state
  (`realTemporalTransfer_zero_groundState`). At `β ≠ 0` nothing here says what `v₀` is, in
  particular not whether it is the constant state, and `‖T‖` has no closed form here.
* `temporalKernel_ge_of_compact` repeats, for this kernel, the compact-minimum argument of
  `WilsonTransferL2Real.kernel_ge_of_compact`; a shared lemma for continuous positive kernels on
  compact spaces would replace both.
* Nothing here says that a power or trace of the operator reproduces a `(ds + 1)`-dimensional
  Wilson partition function; see the scope notes of `WilsonTemporalTransfer`.

Provenance: session 1062 wave 2 worker, task `claude-wilson-temporal-ground-state-2026-11-16`,
following continuity follow-up 2f169613 (transfer-gap work).
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTemporalGroundState

open MeasureTheory WilsonConfiguration LatticeRectangle WilsonTemporalTransfer PhysProof.Analysis
open scoped InnerProductSpace

/-! ## The kernel as a continuous map -/

section Kernel

variable {N ds L : ℕ} [NeZero L]

/-- The temporal-gauge slice kernel `K_β(U, V) = temporalKernel β U V` as a continuous real
function on pairs of slices, for every real `β` (`continuous_temporalKernel`). -/
def temporalKernelCM (β : ℝ) : C(Slice N ds L × Slice N ds L, ℝ) :=
  ⟨fun p => temporalKernel β p.1 p.2, continuous_temporalKernel β⟩

@[simp] theorem temporalKernelCM_apply (β : ℝ) (p : Slice N ds L × Slice N ds L) :
    temporalKernelCM β p = temporalKernel β p.1 p.2 := rfl

/-- The same kernel with complex values. -/
def temporalKernelCMComplex (β : ℝ) : C(Slice N ds L × Slice N ds L, ℂ) :=
  ⟨fun p => (temporalKernel β p.1 p.2 : ℂ),
    Complex.continuous_ofReal.comp (continuous_temporalKernel β)⟩

/-- The sup norm of the kernel is at most one at nonnegative coupling (`temporalKernel_le_one`).
At `β < 0` the kernel can exceed one (`not_forall_temporalKernel_le_one`). -/
theorem norm_temporalKernelCM_le_one {β : ℝ} (hβ : 0 ≤ β) :
    ‖temporalKernelCM (N := N) (ds := ds) (L := L) β‖ ≤ 1 :=
  (ContinuousMap.norm_le _ zero_le_one).2 fun p => by
    change ‖temporalKernel β p.1 p.2‖ ≤ 1
    rw [Real.norm_eq_abs, abs_of_pos (temporalKernel_pos β p.1 p.2)]
    exact temporalKernel_le_one hβ p.1 p.2

/-- **Uniform positive lower bound on the slice kernel**, for every real `β`: the continuous
kernel attains its minimum on the compact space of slice pairs, and that minimum is a value of
the kernel, hence positive (`temporalKernel_pos`). The constant `c` is not computed. -/
theorem temporalKernel_ge_of_compact (β : ℝ) :
    ∃ c > 0, ∀ U V : Slice N ds L, c ≤ temporalKernel β U V := by
  obtain ⟨p, -, hp⟩ := (isCompact_univ (X := Slice N ds L × Slice N ds L)).exists_isMinOn
    Set.univ_nonempty (continuous_temporalKernel β).continuousOn
  exact ⟨temporalKernel β p.1 p.2, temporalKernel_pos β p.1 p.2,
    fun U V => isMinOn_iff.mp hp (U, V) (Set.mem_univ _)⟩

omit [NeZero L] in
/-- **Degenerate model.** With `ds = 0` the spatial torus has no edges, so a slice is the empty
assignment and the slice space is a single point. -/
theorem slice_subsingleton_of_ds_zero : Subsingleton (Slice N 0 L) := by
  have : IsEmpty (Edge 0 L) := by
    unfold Edge
    infer_instance
  infer_instance

end Kernel

/-! ## The complex operator of session 1061 is a continuous-kernel operator -/

section Complex

variable (N ds L : ℕ) [NeZero L]

/-- The complex temporal-gauge slice operator `temporalTransfer N ds L hβ` of
`WilsonTemporalTransfer` is the integral operator of its continuous kernel in the sense of
`ContinuousKernelCompact`: both act by `f ↦ (U ↦ ∫ K_β(U, V) f(V) dV)`. -/
theorem temporalTransfer_eq_kernelOperator {β : ℝ} (hβ : 0 ≤ β) :
    temporalTransfer N ds L hβ =
      ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
        (temporalKernelCMComplex β) :=
  ContinuousKernelCompact.eq_kernelOperator_of_coeFn _ _ _ fun f =>
    (temporalTransfer_coeFn N ds L hβ f).trans
      (Filter.Eventually.of_forall fun U => applyFn_eq_integral N ds L hβ f U)

/-- **The complex temporal-gauge slice operator is compact**, at every `β ≥ 0`. -/
theorem temporalTransfer_isCompactOperator {β : ℝ} (hβ : 0 ≤ β) :
    IsCompactOperator (temporalTransfer N ds L hβ) := by
  rw [temporalTransfer_eq_kernelOperator]
  exact ContinuousKernelCompact.kernelOperator_isCompactOperator _ _

end Complex

/-! ## The real operator: compact, symmetric, positivity-improving, at every real `β` -/

section Real

variable (N ds L : ℕ) [NeZero L]

/-- Real `L²` of the slice configurations with the normalized product Haar measure. -/
abbrev RealSliceState := Lp ℝ 2 (configMeasure N (Edge ds L))

/-- **The real temporal-gauge slice operator** `(T f)(U) = ∫ K_β(U, V) f(V) dV` on real
`L²(configMeasure N (Edge ds L))`, for every real `β`. It is the continuous-kernel integral
operator of `temporalKernelCM β`. It is not `WilsonTransferL2.transfer` and not
`Constructive.transferMatrix`. -/
def realTemporalTransfer (β : ℝ) : RealSliceState N ds L →L[ℝ] RealSliceState N ds L :=
  ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L)) (temporalKernelCM β)

/-- The real operator acts by the slice integral, almost everywhere. -/
theorem realTemporalTransfer_coeFn (β : ℝ) (f : RealSliceState N ds L) :
    realTemporalTransfer N ds L β f =ᵐ[configMeasure N (Edge ds L)]
      fun U => ∫ V, temporalKernel β U V * f V ∂configMeasure N (Edge ds L) :=
  ContinuousKernelCompact.kernelOperator_coeFn _ _ f

/-- **The real slice operator is compact**, at every real `β`. -/
theorem realTemporalTransfer_isCompactOperator (β : ℝ) :
    IsCompactOperator (realTemporalTransfer N ds L β) :=
  ContinuousKernelCompact.kernelOperator_isCompactOperator _ _

/-- **The real slice operator is symmetric**, at every real `β`, from the kernel symmetry
`temporalKernel_symm` and Fubini. -/
theorem realTemporalTransfer_isSymmetric (β : ℝ) :
    (realTemporalTransfer N ds L β).toLinearMap.IsSymmetric :=
  ContinuousKernelCompact.kernelOperator_isSymmetric _ _ fun U V => by
    change temporalKernel β V U = starRingEnd ℝ (temporalKernel β U V)
    rw [temporalKernel_symm β V U]
    rfl

/-- The real operator is a contraction at nonnegative coupling. -/
theorem norm_realTemporalTransfer_le_one {β : ℝ} (hβ : 0 ≤ β) :
    ‖realTemporalTransfer N ds L β‖ ≤ 1 := by
  refine (ContinuousKernelCompact.norm_kernelOperator_le _ _).trans ?_
  simpa using norm_temporalKernelCM_le_one (N := N) (ds := ds) (L := L) hβ

/-- Every real L² state is integrable for the normalized Haar probability measure. -/
theorem realSliceState_integrable (f : RealSliceState N ds L) :
    Integrable f (configMeasure N (Edge ds L)) :=
  MemLp.integrable (by norm_num) (Lp.memLp f)

/-- A kernel row times an L² state is integrable, at every real `β`. -/
theorem integrable_temporalKernel_mul (β : ℝ) (f : RealSliceState N ds L) (U : Slice N ds L) :
    Integrable (fun V => temporalKernel β U V * f V) (configMeasure N (Edge ds L)) :=
  (realSliceState_integrable N ds L f).bdd_mul (f := fun V => temporalKernel β U V)
    (c := ‖temporalKernelCM (N := N) (ds := ds) (L := L) β‖)
    ((continuous_temporalKernel β).comp
      (continuous_const.prodMk continuous_id)).aestronglyMeasurable
    (Filter.Eventually.of_forall fun V => (temporalKernelCM β).norm_coe_le_norm (U, V))

/-- Any kernel lower bound `c` gives `c * ∫ f ≤ ∫ K_β(U, V) f(V) dV` at every slice `U`, for a
real L² state with `0 ≤ f` almost everywhere. -/
theorem mul_integral_le_integral_temporalKernel_mul {β c : ℝ}
    (hc : ∀ U V : Slice N ds L, c ≤ temporalKernel β U V)
    {f : RealSliceState N ds L} (hf : ∀ᵐ V ∂configMeasure N (Edge ds L), 0 ≤ f V)
    (U : Slice N ds L) :
    c * ∫ V, f V ∂configMeasure N (Edge ds L) ≤
      ∫ V, temporalKernel β U V * f V ∂configMeasure N (Edge ds L) := by
  rw [← integral_const_mul]
  apply integral_mono_ae ((realSliceState_integrable N ds L f).const_mul c)
    (integrable_temporalKernel_mul N ds L β f U)
  filter_upwards [hf] with V hV
  exact mul_le_mul_of_nonneg_right (hc U V) hV

/-- A nonnegative nonzero real L² class has strictly positive Haar integral. -/
theorem integral_pos_of_nonneg_of_ne_zero {f : RealSliceState N ds L}
    (hf : ∀ᵐ V ∂configMeasure N (Edge ds L), 0 ≤ f V) (hne : f ≠ 0) :
    0 < ∫ V, f V ∂configMeasure N (Edge ds L) := by
  have h0 : 0 ≤ ∫ V, f V ∂configMeasure N (Edge ds L) := integral_nonneg_of_ae hf
  refine h0.lt_of_ne fun h => hne ?_
  rw [Lp.eq_zero_iff_ae_eq_zero]
  exact (integral_eq_zero_iff_of_nonneg_ae hf (realSliceState_integrable N ds L f)).mp h.symm

/-- **The real slice operator is positivity-improving**
(`PhysProof.Analysis.IsPositivityImproving`), at every real `β`: if `0 ≤ f` almost everywhere
and `f ≠ 0`, then `(T f)(U) ≥ c ∫ f > 0` for every slice `U`, with `c` the kernel minimum of
`temporalKernel_ge_of_compact`; so `T f > 0` almost everywhere. -/
theorem realTemporalTransfer_isPositivityImproving (β : ℝ) :
    IsPositivityImproving (configMeasure N (Edge ds L)) ⇑(realTemporalTransfer N ds L β) := by
  intro f hf hne
  obtain ⟨c, hc0, hc⟩ := temporalKernel_ge_of_compact (N := N) (ds := ds) (L := L) β
  have hint := integral_pos_of_nonneg_of_ne_zero N ds L hf hne
  filter_upwards [realTemporalTransfer_coeFn N ds L β f] with U hU
  rw [hU]
  exact (mul_pos hc0 hint).trans_le (mul_integral_le_integral_temporalKernel_mul N ds L hc hf U)

/-- The constant state `1` in real L². -/
def realOne : RealSliceState N ds L := Lp.const 2 (configMeasure N (Edge ds L)) (1 : ℝ)

/-- The constant state is almost everywhere the constant function `1`. -/
theorem realOne_ae_eq :
    realOne N ds L =ᵐ[configMeasure N (Edge ds L)] fun _ => (1 : ℝ) :=
  Lp.coeFn_const (μ := configMeasure N (Edge ds L)) (p := 2) (c := (1 : ℝ))

/-- The constant state has norm one under the Haar probability measure. -/
theorem norm_realOne : ‖realOne N ds L‖ = 1 := by
  unfold realOne
  rw [Lp.norm_const' (μ := configMeasure N (Edge ds L)) (p := 2) (c := (1 : ℝ))
    (by norm_num) (by norm_num)]
  simp

/-- The constant state is nonzero. -/
theorem realOne_ne_zero : realOne N ds L ≠ 0 := by
  intro h
  have := norm_realOne N ds L
  rw [h, norm_zero] at this
  exact zero_ne_one this

/-- An almost-everywhere false statement is impossible under the Haar probability measure. -/
theorem not_ae_false : ¬ ∀ᵐ _U ∂configMeasure N (Edge ds L), False := by
  intro h
  rw [Filter.eventually_false_iff_eq_bot, ae_eq_bot] at h
  exact IsProbabilityMeasure.ne_zero _ h

/-- **Non-vacuity control.** The zero operator is not positivity-improving on this measure
space, so `IsPositivityImproving (configMeasure N (Edge ds L))` is not trivially true. -/
theorem not_isPositivityImproving_zero :
    ¬ IsPositivityImproving (configMeasure N (Edge ds L))
      (fun _ : RealSliceState N ds L => (0 : RealSliceState N ds L)) := by
  intro h
  have h1 := h (realOne N ds L) (by
    filter_upwards [realOne_ae_eq N ds L] with U hU
    rw [hU]; norm_num) (realOne_ne_zero N ds L)
  apply not_ae_false N ds L
  filter_upwards [h1, Lp.coeFn_zero ℝ 2 (configMeasure N (Edge ds L))] with U h1 h2
  rw [h2] at h1
  exact lt_irrefl _ h1

/-- The real slice operator is not zero, at every real `β`: a positivity-improving operator
cannot be the zero operator (`not_isPositivityImproving_zero`). -/
theorem realTemporalTransfer_ne_zero (β : ℝ) : realTemporalTransfer N ds L β ≠ 0 := by
  intro h
  apply not_isPositivityImproving_zero N ds L
  have hpi := realTemporalTransfer_isPositivityImproving N ds L β
  rw [h] at hpi
  exact hpi

/-- The operator norm is strictly positive, at every real `β`. -/
theorem norm_realTemporalTransfer_pos (β : ℝ) : 0 < ‖realTemporalTransfer N ds L β‖ :=
  norm_pos_iff.mpr (realTemporalTransfer_ne_zero N ds L β)

end Real

/-! ## The ground state -/

section GroundState

variable (N ds L : ℕ) [NeZero L]

/-- **One positive ground state, and a gap below it**, at every real `β`. For the real
temporal-gauge slice operator `T = realTemporalTransfer N ds L β` there is a unit vector `v₀`
with

* `T v₀ = ‖T‖ • v₀`;
* `v₀ > 0` almost everywhere;
* every eigenvector of `T` for `‖T‖` is a real multiple of `v₀`;
* some `δ` with `0 ≤ δ < ‖T‖` satisfies `‖T w‖ ≤ δ ‖w‖` for every `w` orthogonal to `v₀`.

`δ` is existential: one `δ` serves all of `v₀ᗮ`, but it is not estimated, and it may depend on
`N`, `ds`, `L` and `β`.
Proof: `jentzsch_uniformGap_of_positivityImproving` applied to the compactness, symmetry,
non-vanishing and positivity improvement proved above. Quadratic-form positivity of `T` is
not used. This is finite-volume operator theory on the ungauged slice space, not a Yang–Mills
mass gap. -/
theorem temporalSlice_groundState (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      (∀ w : RealSliceState N ds L,
        realTemporalTransfer N ds L β w = ‖realTemporalTransfer N ds L β‖ • w →
          ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖realTemporalTransfer N ds L β‖ ∧
        ∀ w : RealSliceState N ds L, ⟪v₀, w⟫_ℝ = 0 →
          ‖realTemporalTransfer N ds L β w‖ ≤ δ * ‖w‖ :=
  jentzsch_uniformGap_of_positivityImproving _ (realTemporalTransfer_isCompactOperator N ds L β)
    (fun f g => realTemporalTransfer_isSymmetric N ds L β f g)
    (realTemporalTransfer_ne_zero N ds L β)
    (realTemporalTransfer_isPositivityImproving N ds L β)

/-- **The eigenvalue form of the gap**, at every real `β`. With `v₀` the ground state, there is
some `δ < ‖T‖` such that every eigenvalue `ev` of a nonzero eigenvector orthogonal to `v₀`
satisfies `|ev| ≤ δ`. Negative eigenvalues are covered: quadratic-form positivity is not
assumed. -/
theorem temporalSlice_eigenvalue_le (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      ∃ δ : ℝ, δ < ‖realTemporalTransfer N ds L β‖ ∧
        ∀ w : RealSliceState N ds L, w ≠ 0 → ⟪v₀, w⟫_ℝ = 0 →
          ∀ ev : ℝ, realTemporalTransfer N ds L β w = ev • w → |ev| ≤ δ := by
  obtain ⟨v₀, h1, hv, hpos, -, δ, -, hδ, hw⟩ := temporalSlice_groundState N ds L β
  refine ⟨v₀, h1, hv, hpos, δ, hδ, fun w hw0 horth ev hev => ?_⟩
  have h := hw w horth
  rw [hev, norm_smul, Real.norm_eq_abs] at h
  exact le_of_mul_le_mul_right h (norm_pos_iff.mpr hw0)

/-- **Control: the orthogonality restriction does work.** No `δ < ‖T‖` bounds `‖T w‖ ≤ δ ‖w‖`
on the whole space, since the ground state itself has `‖T v₀‖ = ‖T‖ ‖v₀‖`. -/
theorem not_uniformBound_without_orthogonality (β : ℝ) :
    ¬ ∃ δ : ℝ, δ < ‖realTemporalTransfer N ds L β‖ ∧
      ∀ w : RealSliceState N ds L, ‖realTemporalTransfer N ds L β w‖ ≤ δ * ‖w‖ := by
  rintro ⟨δ, hδ, hw⟩
  obtain ⟨v₀, h1, hv, -⟩ := temporalSlice_groundState N ds L β
  have h := hw v₀
  rw [hv, norm_smul, h1, norm_norm, mul_one, mul_one] at h
  linarith

/-- **Corollary of simplicity: no ground state orthogonal to `v₀`.** For the unit,
almost-everywhere positive ground state `v₀`, no nonzero eigenvector for `‖T‖` is orthogonal to
`v₀`. This restates the simplicity clause of `temporalSlice_groundState` and cannot fail
independently of it, so it is not a control; the control for this clause is
`no_orthogonal_topEigenvectors`. -/
theorem no_second_groundState (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      ¬ ∃ w : RealSliceState N ds L, w ≠ 0 ∧ ⟪v₀, w⟫_ℝ = 0 ∧
        realTemporalTransfer N ds L β w = ‖realTemporalTransfer N ds L β‖ • w := by
  obtain ⟨v₀, h1, hv, hpos, hsimple, -⟩ := temporalSlice_groundState N ds L β
  refine ⟨v₀, h1, hv, hpos, ?_⟩
  rintro ⟨w, hw0, horth, hw⟩
  obtain ⟨c, rfl⟩ := hsimple w hw
  rw [inner_smul_right, real_inner_self_eq_norm_sq, h1] at horth
  have hc : c = 0 := by simpa using horth
  rw [hc, zero_smul] at hw0
  exact hw0 rfl

/-- **Control: no two orthogonal ground states**, at every real `β`. This is the negation of the
mutant "there are nonzero eigenvectors `v`, `w` for `‖T‖` with `⟪v, w⟫ = 0`", for every pair,
not only pairs containing the Jentzsch vector `v₀`. Proof: by simplicity `v = a • v₀` and
`w = b • v₀` with `a, b ≠ 0`, and then `⟪v, w⟫ = a b ‖v₀‖² = a b ≠ 0`. -/
theorem no_orthogonal_topEigenvectors (β : ℝ) :
    ¬ ∃ v w : RealSliceState N ds L,
      realTemporalTransfer N ds L β v = ‖realTemporalTransfer N ds L β‖ • v ∧ v ≠ 0 ∧
      w ≠ 0 ∧ ⟪v, w⟫_ℝ = 0 ∧
      realTemporalTransfer N ds L β w = ‖realTemporalTransfer N ds L β‖ • w := by
  rintro ⟨v, w, hv, hv0, hw0, horth, hw⟩
  obtain ⟨v₀, h1, -, -, hsimple, -⟩ := temporalSlice_groundState N ds L β
  obtain ⟨a, rfl⟩ := hsimple v hv
  obtain ⟨b, rfl⟩ := hsimple w hw
  rw [inner_smul_left, inner_smul_right, real_inner_self_eq_norm_sq, h1] at horth
  have ha : a ≠ 0 := by rintro rfl; exact hv0 (zero_smul _ _)
  have hb : b ≠ 0 := by rintro rfl; exact hw0 (zero_smul _ _)
  simp [ha, hb] at horth

end GroundState

/-! ## Zero coupling: the rank-one case, where `δ = 0` -/

section ZeroCoupling

variable (N ds L : ℕ) [NeZero L]

/-- **Positive control at `β = 0`.** The kernel is identically one, so the real slice operator is
the rank-one averaging operator `f ↦ ⟪1, f⟫ • 1` of `JentzschSimplicity`
(`JentzschControls.avgOp`). -/
theorem avgOp_eq_realTemporalTransfer_zero :
    JentzschControls.avgOp (configMeasure N (Edge ds L)) = realTemporalTransfer N ds L 0 :=
  ContinuousKernelCompact.eq_kernelOperator_of_coeFn _ _ _ fun f => by
    rw [JentzschControls.avgOp_apply, JentzschControls.inner_oneL2]
    filter_upwards [Lp.coeFn_smul (∫ x, f x ∂configMeasure N (Edge ds L))
      (JentzschControls.oneL2 (configMeasure N (Edge ds L))),
      JentzschControls.coeFn_oneL2 (configMeasure N (Edge ds L))] with U h1 h2
    rw [h1, Pi.smul_apply, h2, smul_eq_mul, mul_one]
    simp [temporalKernel_zero]

/-- **At `β = 0` the ground state is the constant state and `δ = 0` works.** The operator has
norm one, fixes the constant state, and annihilates every state orthogonal to it. -/
theorem realTemporalTransfer_zero_groundState :
    ‖realTemporalTransfer N ds L 0‖ = 1 ∧
      realTemporalTransfer N ds L 0 (realOne N ds L) = realOne N ds L ∧
      ∀ w : RealSliceState N ds L, ⟪realOne N ds L, w⟫_ℝ = 0 →
        realTemporalTransfer N ds L 0 w = 0 := by
  have hone : JentzschControls.oneL2 (configMeasure N (Edge ds L)) = realOne N ds L := rfl
  rw [← avgOp_eq_realTemporalTransfer_zero]
  refine ⟨?_, ?_, fun w hw => ?_⟩
  · rw [JentzschControls.norm_avgOp, hone, norm_realOne, mul_one]
  · rw [JentzschControls.avgOp_apply, hone, real_inner_self_eq_norm_sq, norm_realOne, one_pow,
      one_smul]
  · rw [JentzschControls.avgOp_apply, hone, hw, zero_smul]

end ZeroCoupling

/-! ## Non-degeneracy at `β > 0` (`SU(2)`, `ds ≠ 0`) -/

section NonDegeneracy

/-- The vacuum-to-vacuum matrix element of the real operator is the total kernel mass
`∫∫ K_β(U, V) dU dV`, at every real `β`. -/
theorem inner_realOne_realTemporalTransfer_realOne (N ds L : ℕ) [NeZero L] (β : ℝ) :
    ⟪realOne N ds L, realTemporalTransfer N ds L β (realOne N ds L)⟫_ℝ =
      ∫ p : Slice N ds L × Slice N ds L, temporalKernel β p.1 p.2
        ∂(configMeasure N (Edge ds L)).prod (configMeasure N (Edge ds L)) := by
  rw [realTemporalTransfer, ContinuousKernelCompact.inner_kernelOperator_eq_integral]
  apply integral_congr_ae
  have hu := realOne_ae_eq N ds L
  filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp hu,
    Measure.quasiMeasurePreserving_snd.ae_eq_comp hu] with p h1 h2
  change (realOne N ds L : Slice N ds L → ℝ) p.1 = 1 at h1
  change (realOne N ds L : Slice N ds L → ℝ) p.2 = 1 at h2
  rw [h1, h2]
  simp

/-- **At `β > 0` the real operator is not the zero-coupling projection** (`SU(2)`, `ds ≠ 0`):
its vacuum-to-vacuum matrix element is the total kernel mass, which is `< 1`
(`WilsonTemporalTransfer.integral_temporalKernel_lt_one`), while at `β = 0` it is `1`. So the
ground-state theorem at `β > 0` is not the rank-one case of
`realTemporalTransfer_zero_groundState`. Whether the constant state is an eigenvector at `β > 0`
is not decided. -/
theorem realTemporalTransfer_ne_zeroCoupling (ds L : ℕ) [NeZero L] [NeZero ds] {β : ℝ}
    (hβ : 0 < β) : realTemporalTransfer 2 ds L β ≠ realTemporalTransfer 2 ds L 0 := by
  intro h
  have h1 := inner_realOne_realTemporalTransfer_realOne 2 ds L β
  rw [h, inner_realOne_realTemporalTransfer_realOne] at h1
  simp only [temporalKernel_zero, integral_const, probReal_univ, smul_eq_mul, mul_one] at h1
  linarith [integral_temporalKernel_lt_one ds L hβ]

end NonDegeneracy

/-! ## The gap clause is not vacuous (`SU(2)`, `ds ≠ 0`); it is vacuous at `ds = 0` -/

section GapContent

variable (ds L : ℕ) [NeZero L] [NeZero ds]

omit [NeZero L] in
/-- The `SU(2)` center slice (every link `-1`) is not the identity slice once the torus has an
edge (`ds ≠ 0`). -/
theorem centerSlice_ne_one : centerSlice ds L ≠ (1 : Slice 2 ds L) := by
  intro h
  obtain ⟨e⟩ : Nonempty (Edge ds L) := inferInstance
  have h2 := congrArg (fun g : GaugeGroup 2 => ((g : Matrix (Fin 2) (Fin 2) ℂ) 0 0))
    (congrFun h e)
  simp [centerSlice] at h2
  norm_num at h2

/-- **Real `L²` of the `SU(2)` slice space is not a line** (`ds ≠ 0`, any `L ≠ 0`): no single
vector has every state as a real multiple. Proof: the identity slice and the center slice have
disjoint open neighbourhoods `u`, `u'`, both of positive Haar measure; if both indicators were
multiples of one vector `v`, then `b • 1_u = a • 1_{u'}` almost everywhere, a point of `u' \ u`
forces `a = 0`, and then `1_u = a • v = 0`, against `μ u > 0`. -/
theorem realSliceState_not_line :
    ¬ ∃ v : RealSliceState 2 ds L, ∀ w : RealSliceState 2 ds L, ∃ a : ℝ, w = a • v := by
  rintro ⟨v, hdecomp⟩
  have : (suHaar 2).IsOpenPosMeasure := by unfold suHaar; infer_instance
  obtain ⟨u, u', hu, hu', h1u, hcu', huu'⟩ := t2_separation (centerSlice_ne_one ds L).symm
  have hμu : configMeasure 2 (Edge ds L) u ≠ 0 :=
    (hu.measure_pos (configMeasure 2 (Edge ds L)) ⟨_, h1u⟩).ne'
  have hμu' : configMeasure 2 (Edge ds L) u' ≠ 0 :=
    (hu'.measure_pos (configMeasure 2 (Edge ds L)) ⟨_, hcu'⟩).ne'
  let fA : RealSliceState 2 ds L :=
    indicatorConstLp 2 hu.measurableSet (measure_ne_top _ u) (1 : ℝ)
  let fB : RealSliceState 2 ds L :=
    indicatorConstLp 2 hu'.measurableSet (measure_ne_top _ u') (1 : ℝ)
  have eA : (fA : Slice 2 ds L → ℝ) =ᵐ[configMeasure 2 (Edge ds L)]
      u.indicator fun _ => (1 : ℝ) := indicatorConstLp_coeFn
  have eB : (fB : Slice 2 ds L → ℝ) =ᵐ[configMeasure 2 (Edge ds L)]
      u'.indicator fun _ => (1 : ℝ) := indicatorConstLp_coeFn
  obtain ⟨a, ha⟩ := hdecomp fA
  obtain ⟨b, hb⟩ := hdecomp fB
  have hAB : b • fA = a • fB := by rw [ha, hb, smul_smul, smul_smul, mul_comm]
  have hae : ∀ᵐ U ∂configMeasure 2 (Edge ds L),
      b * u.indicator (fun _ => (1 : ℝ)) U = a * u'.indicator (fun _ => (1 : ℝ)) U := by
    filter_upwards [Lp.coeFn_smul b fA, Lp.coeFn_smul a fB, eA, eB] with U h1 h2 h3 h4
    have hU := congrArg (fun g : RealSliceState 2 ds L => (g : Slice 2 ds L → ℝ) U) hAB
    rw [h1, h2, Pi.smul_apply, Pi.smul_apply, h3, h4, smul_eq_mul, smul_eq_mul] at hU
    exact hU
  obtain ⟨W, hWu', hW⟩ :=
    Measure.exists_mem_of_measure_ne_zero_of_ae hμu' (ae_restrict_of_ae hae)
  have hWu : W ∉ u := Set.disjoint_right.mp huu' hWu'
  rw [Set.indicator_of_mem hWu', Set.indicator_of_notMem hWu, mul_one, mul_zero] at hW
  have hfA : fA = 0 := by rw [ha, ← hW, zero_smul]
  have hz : ∀ᵐ U ∂configMeasure 2 (Edge ds L), u.indicator (fun _ => (1 : ℝ)) U = 0 := by
    filter_upwards [eA, Lp.coeFn_zero ℝ 2 (configMeasure 2 (Edge ds L))] with U h3 h0
    rw [← h3, hfA, h0]
    rfl
  obtain ⟨X, hXu, hX⟩ :=
    Measure.exists_mem_of_measure_ne_zero_of_ae hμu (ae_restrict_of_ae hz)
  rw [Set.indicator_of_mem hXu] at hX
  exact one_ne_zero hX

/-- **Every vector has a nonzero orthogonal vector** in real `L²` of the `SU(2)` slice space
(`ds ≠ 0`). Otherwise every `w` would equal `(⟪v₀, w⟫ / ‖v₀‖²) • v₀`, against
`realSliceState_not_line`. -/
theorem exists_ne_zero_inner_eq_zero (v₀ : RealSliceState 2 ds L) :
    ∃ w : RealSliceState 2 ds L, w ≠ 0 ∧ ⟪v₀, w⟫_ℝ = 0 := by
  by_contra hcon
  push Not at hcon
  apply realSliceState_not_line ds L
  refine ⟨v₀, fun w => ⟨⟪v₀, w⟫_ℝ / ‖v₀‖ ^ 2, ?_⟩⟩
  by_contra hne
  apply hcon _ (sub_ne_zero.mpr hne)
  rw [inner_sub_right, inner_smul_right, real_inner_self_eq_norm_sq]
  rcases eq_or_ne v₀ 0 with rfl | hv
  · simp
  · have : ‖v₀‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.mpr hv)
    field_simp
    ring

/-- **The ground state with a gap clause that has content** (`SU(2)`, `ds ≠ 0`, every `L ≠ 0`,
every real `β`). There is a unit, almost-everywhere positive eigenvector `v₀` for `‖T‖` and a
nonzero state `w` orthogonal to it with `‖T w‖ < ‖T‖ ‖w‖`. So the bound on `v₀ᗮ` in
`temporalSlice_groundState` is not satisfied vacuously by `v₀ᗮ = {0}`. -/
theorem temporalSlice_groundState_gap_nonvacuous (β : ℝ) :
    ∃ v₀ : RealSliceState 2 ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer 2 ds L β v₀ = ‖realTemporalTransfer 2 ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure 2 (Edge ds L), 0 < v₀ U) ∧
      ∃ w : RealSliceState 2 ds L, w ≠ 0 ∧ ⟪v₀, w⟫_ℝ = 0 ∧
        ‖realTemporalTransfer 2 ds L β w‖ < ‖realTemporalTransfer 2 ds L β‖ * ‖w‖ := by
  obtain ⟨v₀, h1, hv, hpos, -, δ, -, hδ, hw⟩ := temporalSlice_groundState 2 ds L β
  obtain ⟨w, hw0, horth⟩ := exists_ne_zero_inner_eq_zero ds L v₀
  exact ⟨v₀, h1, hv, hpos, w, hw0, horth,
    (hw w horth).trans_lt (mul_lt_mul_of_pos_right hδ (norm_pos_iff.mpr hw0))⟩

/-- **Control: a negative `δ` is impossible** (`SU(2)`, `ds ≠ 0`, every real `β`). For no vector
`v₀` does some `δ < 0` satisfy `‖T w‖ ≤ δ ‖w‖` on all of `v₀ᗮ`, because `v₀ᗮ` contains a nonzero
`w`. The same mutant is true at `ds = 0` (`negative_gapBound_of_ds_zero`), so this control
separates the non-degenerate case from the one-point model. -/
theorem not_negative_gapBound (β : ℝ) :
    ¬ ∃ v₀ : RealSliceState 2 ds L, ∃ δ : ℝ, δ < 0 ∧
      ∀ w : RealSliceState 2 ds L, ⟪v₀, w⟫_ℝ = 0 →
        ‖realTemporalTransfer 2 ds L β w‖ ≤ δ * ‖w‖ := by
  rintro ⟨v₀, δ, hδ, hw⟩
  obtain ⟨w, hw0, horth⟩ := exists_ne_zero_inner_eq_zero ds L v₀
  have h := hw w horth
  have hpos : 0 < ‖w‖ := norm_pos_iff.mpr hw0
  nlinarith [norm_nonneg (realTemporalTransfer 2 ds L β w)]

end GapContent

/-- **Degenerate model: the gap clause is vacuous at `ds = 0`** (every `N`, every real `β`).
The slice space is one point (`slice_subsingleton_of_ds_zero`), so every state orthogonal to the
constant state is zero, and the bound on that orthogonal complement holds even with `δ = -1`.
This is the model in which the mutant refuted by `not_negative_gapBound` is true. -/
theorem negative_gapBound_of_ds_zero (N L : ℕ) [NeZero L] (β : ℝ) :
    ∃ v₀ : RealSliceState N 0 L, ‖v₀‖ = 1 ∧ ∃ δ : ℝ, δ < 0 ∧
      ∀ w : RealSliceState N 0 L, ⟪v₀, w⟫_ℝ = 0 →
        ‖realTemporalTransfer N 0 L β w‖ ≤ δ * ‖w‖ := by
  refine ⟨realOne N 0 L, norm_realOne N 0 L, -1, by norm_num, fun w hw => ?_⟩
  have hw0 : w = 0 := by
    have hone : JentzschControls.oneL2 (configMeasure N (Edge 0 L)) = realOne N 0 L := rfl
    rw [← hone, JentzschControls.inner_oneL2] at hw
    have := slice_subsingleton_of_ds_zero (N := N) (L := L)
    have hconst : ∀ U : Slice N 0 L, w U = w 1 := fun U => congrArg _ (Subsingleton.elim U 1)
    have hint : ∫ U, w U ∂configMeasure N (Edge 0 L) = w 1 := by
      rw [integral_congr_ae (Filter.Eventually.of_forall hconst), integral_const, probReal_univ,
        one_smul]
    rw [hint] at hw
    rw [Lp.eq_zero_iff_ae_eq_zero]
    exact Filter.Eventually.of_forall fun U => by
      rw [hconst U, hw]
      rfl
  rw [hw0, map_zero, norm_zero, mul_zero]

/-! ## Checks, concrete instances and kernel guards -/

#check @temporalKernelCM
#check @realTemporalTransfer
#check @realTemporalTransfer_isPositivityImproving
#check @temporalSlice_groundState
#check @temporalTransfer_isCompactOperator

/-- `SU(2)` on the periodic `4 × 4 × 4` spatial torus at `β = 1`: one positive ground state and
a uniform gap on its orthogonal complement. -/
example : ∃ v₀ : RealSliceState 2 3 4, ‖v₀‖ = 1 ∧
    (∀ᵐ U ∂configMeasure 2 (Edge 3 4), 0 < v₀ U) ∧
    ∃ δ : ℝ, δ < ‖realTemporalTransfer 2 3 4 1‖ ∧
      ∀ w : RealSliceState 2 3 4, ⟪v₀, w⟫_ℝ = 0 →
        ‖realTemporalTransfer 2 3 4 1 w‖ ≤ δ * ‖w‖ := by
  obtain ⟨v₀, h1, -, hpos, -, δ, -, hδ, hw⟩ := temporalSlice_groundState 2 3 4 1
  exact ⟨v₀, h1, hpos, δ, hδ, hw⟩

/-- The same at negative coupling `β = -1`, where the kernel exceeds one
(`WilsonTemporalTransfer.one_lt_temporalKernel_one_centerSlice`) and `WilsonTemporalTransfer`
proves no quadratic-form positivity (its `temporalTransfer_isPositive` needs `0 ≤ β`). -/
example : ∃ v₀ : RealSliceState 2 3 4, ‖v₀‖ = 1 ∧
    (∀ᵐ U ∂configMeasure 2 (Edge 3 4), 0 < v₀ U) ∧
    ∃ δ : ℝ, δ < ‖realTemporalTransfer 2 3 4 (-1)‖ ∧
      ∀ w : RealSliceState 2 3 4, ⟪v₀, w⟫_ℝ = 0 →
        ‖realTemporalTransfer 2 3 4 (-1) w‖ ≤ δ * ‖w‖ := by
  obtain ⟨v₀, h1, -, hpos, -, δ, -, hδ, hw⟩ := temporalSlice_groundState 2 3 4 (-1)
  exact ⟨v₀, h1, hpos, δ, hδ, hw⟩

/-- The complex operator of session 1061 is compact for `SU(2)` on the `4 × 4 × 4` torus. -/
example : IsCompactOperator (temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num)) :=
  temporalTransfer_isCompactOperator 2 3 4 (by norm_num)

/-- At negative coupling the kernel's sup norm exceeds one, so the route of
`norm_realTemporalTransfer_le_one` (through `‖K‖∞ ≤ 1`) is unavailable at `β < 0`. Whether
`‖T‖ ≤ 1` itself fails there is not proved here. The ground-state theorem uses no norm bound. -/
example : ¬ ‖temporalKernelCM (N := 2) (ds := 1) (L := 2) (-1)‖ ≤ 1 := by
  intro h
  have h1 := (temporalKernelCM (N := 2) (ds := 1) (L := 2) (-1)).norm_coe_le_norm
    (1, centerSlice 1 2)
  have h2 := one_lt_temporalKernel_one_centerSlice 1 2 (show (-1 : ℝ) < 0 by norm_num)
  rw [temporalKernelCM_apply, Real.norm_eq_abs,
    abs_of_pos (temporalKernel_pos _ _ _)] at h1
  linarith

/-- At `β = 1` the `SU(2)` operator on the `4 × 4 × 4` torus is not the rank-one zero-coupling
operator. -/
example : realTemporalTransfer 2 3 4 1 ≠ realTemporalTransfer 2 3 4 0 :=
  realTemporalTransfer_ne_zeroCoupling 3 4 one_pos

/-- The degenerate model has a one-point slice space. -/
example : Subsingleton (Slice 2 0 4) := slice_subsingleton_of_ds_zero

/-- The gap clause at `N = 2`, `ds = 3`, `L = 4` has content at `β = 1` and at `β = -1`: some
nonzero state orthogonal to the ground state is damped strictly below `‖T‖`. -/
example : (∃ v₀ : RealSliceState 2 3 4, ‖v₀‖ = 1 ∧
      ∃ w : RealSliceState 2 3 4, w ≠ 0 ∧ ⟪v₀, w⟫_ℝ = 0 ∧
        ‖realTemporalTransfer 2 3 4 1 w‖ < ‖realTemporalTransfer 2 3 4 1‖ * ‖w‖) ∧
    (∃ v₀ : RealSliceState 2 3 4, ‖v₀‖ = 1 ∧
      ∃ w : RealSliceState 2 3 4, w ≠ 0 ∧ ⟪v₀, w⟫_ℝ = 0 ∧
        ‖realTemporalTransfer 2 3 4 (-1) w‖ < ‖realTemporalTransfer 2 3 4 (-1)‖ * ‖w‖) := by
  constructor
  · obtain ⟨v₀, h1, -, -, hw⟩ := temporalSlice_groundState_gap_nonvacuous 3 4 1
    exact ⟨v₀, h1, hw⟩
  · obtain ⟨v₀, h1, -, -, hw⟩ := temporalSlice_groundState_gap_nonvacuous 3 4 (-1)
    exact ⟨v₀, h1, hw⟩

/-- The negative-`δ` mutant is false at `N = 2`, `ds = 3`, `L = 4` and true at `ds = 0`. -/
example : (¬ ∃ v₀ : RealSliceState 2 3 4, ∃ δ : ℝ, δ < 0 ∧
      ∀ w : RealSliceState 2 3 4, ⟪v₀, w⟫_ℝ = 0 →
        ‖realTemporalTransfer 2 3 4 1 w‖ ≤ δ * ‖w‖) ∧
    (∃ v₀ : RealSliceState 2 0 4, ∃ δ : ℝ, δ < 0 ∧
      ∀ w : RealSliceState 2 0 4, ⟪v₀, w⟫_ℝ = 0 →
        ‖realTemporalTransfer 2 0 4 1 w‖ ≤ δ * ‖w‖) := by
  refine ⟨not_negative_gapBound 3 4 1, ?_⟩
  obtain ⟨v₀, -, h⟩ := negative_gapBound_of_ds_zero 2 4 1
  exact ⟨v₀, h⟩

assert_no_sorry temporalTransfer_eq_kernelOperator
assert_no_sorry temporalTransfer_isCompactOperator
assert_no_sorry realTemporalTransfer_isCompactOperator
assert_no_sorry realTemporalTransfer_isSymmetric
assert_no_sorry realTemporalTransfer_isPositivityImproving
assert_no_sorry realTemporalTransfer_ne_zero
assert_no_sorry temporalSlice_groundState
assert_no_sorry temporalSlice_eigenvalue_le
assert_no_sorry not_uniformBound_without_orthogonality
assert_no_sorry no_second_groundState
assert_no_sorry avgOp_eq_realTemporalTransfer_zero
assert_no_sorry realTemporalTransfer_zero_groundState
assert_no_sorry realTemporalTransfer_ne_zeroCoupling
assert_no_sorry no_orthogonal_topEigenvectors
assert_no_sorry realSliceState_not_line
assert_no_sorry exists_ne_zero_inner_eq_zero
assert_no_sorry temporalSlice_groundState_gap_nonvacuous
assert_no_sorry not_negative_gapBound
assert_no_sorry negative_gapBound_of_ds_zero

assert_pure_kernel temporalKernelCM
assert_pure_kernel temporalKernelCM_apply
assert_pure_kernel temporalKernelCMComplex
assert_pure_kernel norm_temporalKernelCM_le_one
assert_pure_kernel temporalKernel_ge_of_compact
assert_pure_kernel slice_subsingleton_of_ds_zero
assert_pure_kernel temporalTransfer_eq_kernelOperator
assert_pure_kernel temporalTransfer_isCompactOperator
assert_pure_kernel RealSliceState
assert_pure_kernel realTemporalTransfer
assert_pure_kernel realTemporalTransfer_coeFn
assert_pure_kernel realTemporalTransfer_isCompactOperator
assert_pure_kernel realTemporalTransfer_isSymmetric
assert_pure_kernel norm_realTemporalTransfer_le_one
assert_pure_kernel realSliceState_integrable
assert_pure_kernel integrable_temporalKernel_mul
assert_pure_kernel mul_integral_le_integral_temporalKernel_mul
assert_pure_kernel integral_pos_of_nonneg_of_ne_zero
assert_pure_kernel realTemporalTransfer_isPositivityImproving
assert_pure_kernel realOne
assert_pure_kernel realOne_ae_eq
assert_pure_kernel norm_realOne
assert_pure_kernel realOne_ne_zero
assert_pure_kernel not_ae_false
assert_pure_kernel not_isPositivityImproving_zero
assert_pure_kernel realTemporalTransfer_ne_zero
assert_pure_kernel norm_realTemporalTransfer_pos
assert_pure_kernel temporalSlice_groundState
assert_pure_kernel temporalSlice_eigenvalue_le
assert_pure_kernel not_uniformBound_without_orthogonality
assert_pure_kernel no_second_groundState
assert_pure_kernel avgOp_eq_realTemporalTransfer_zero
assert_pure_kernel realTemporalTransfer_zero_groundState
assert_pure_kernel inner_realOne_realTemporalTransfer_realOne
assert_pure_kernel realTemporalTransfer_ne_zeroCoupling
assert_pure_kernel no_orthogonal_topEigenvectors
assert_pure_kernel centerSlice_ne_one
assert_pure_kernel realSliceState_not_line
assert_pure_kernel exists_ne_zero_inner_eq_zero
assert_pure_kernel temporalSlice_groundState_gap_nonvacuous
assert_pure_kernel not_negative_gapBound
assert_pure_kernel negative_gapBound_of_ds_zero

#print axioms temporalTransfer_isCompactOperator
#print axioms realTemporalTransfer_isPositivityImproving
#print axioms temporalSlice_groundState
#print axioms temporalSlice_eigenvalue_le
#print axioms not_uniformBound_without_orthogonality
#print axioms no_second_groundState
#print axioms realTemporalTransfer_zero_groundState
#print axioms realTemporalTransfer_ne_zeroCoupling
#print axioms no_orthogonal_topEigenvectors
#print axioms realSliceState_not_line
#print axioms temporalSlice_groundState_gap_nonvacuous
#print axioms not_negative_gapBound
#print axioms negative_gapBound_of_ds_zero

end PhysProof.WilsonTemporalGroundState
