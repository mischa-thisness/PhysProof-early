/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTemporalGroundState
import PhysProof.Physics.QFT.Constructive.KernelTransferJentzsch
import PhysProof.Analysis.RealComplexL2Jentzsch
import PhysProof.Analysis.ContinuousKernelJentzsch
import PhysProof.Analysis.ContinuousKernelHilbertSchmidt
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The three Wilson kernel operators on complex `L²`: ground state, `n`-step decay, Hilbert–Schmidt

One-line answer: the positive ground state with a uniform gap that the tree proves on REAL `L²`
for three integral operators built from Wilson weights holds verbatim for the COMPLEX operators
the rest of the tree uses; on both sides the gap gives geometric `n`-step decay on the
complement of the ground state; and each complex operator is Hilbert–Schmidt, with
Hilbert–Schmidt sum equal to the double integral of its squared Boltzmann weight.

The three operators (all on one finite volume):

* the temporal-gauge slice operator `WilsonTemporalTransfer.temporalTransfer N ds L hβ` on
  complex `L²` of `SU(N)` link configurations of the spatial torus `(ZMod L)^ds`, with real
  counterpart `WilsonTemporalGroundState.realTemporalTransfer N ds L β`;
* the slice transfer operator `TransferMatrixL2.transferL2 μ β S hS` of a compact group `G`, with
  real counterpart `KernelTransferJentzsch.realTransferL2 μ β S hS`;
* the side-four link-reflection Gram operator `WilsonTransferL2.transfer ν hβ` of the glued
  Wilson kernel `exp (-β S(glue X Y))`, with real counterpart
  `WilsonTransferL2.realKernelOperator ν β`.

## Main results

The bridge, for each operator: the complex operator is the complexification
(`RealComplexL2.IsComplexificationOf`) of the real one. Each complex operator is the continuous
kernel operator of `(K : ℂ)` for the real kernel `K` of the real operator
(`temporalTransfer_eq_kernelOperator`, `KernelTransferJentzsch.transferL2_eq_kernelOperator`,
`WilsonTransferL2.transfer_eq_kernelOperator`), and
`RealComplexL2.kernelOperator_ofReal_isComplexificationOf` applies with kernel values equal by
`rfl`.

* `temporalKernelOperator_isComplexificationOf` (every real `β`) and
  `temporalTransfer_isComplexificationOf` (`0 ≤ β`); `transferL2_isComplexificationOf` (every
  real `β`, every jointly continuous `S`, symmetric or not); `wilsonKernelOperator_isComplexificationOf`
  (every real `β`) and `wilsonTransfer_isComplexificationOf` (`0 ≤ β`).
* **Complex ground state with a gap.** `temporalKernelOperator_complexGroundState` (every real
  `β`), `temporalTransfer_complexGroundState` (`0 ≤ β`), `transferL2_complexGroundState` (every
  real `β`, symmetric continuous `S`, `G` Hausdorff), `wilsonKernelOperator_complexGroundState`
  (every real `β`) and `wilsonGram_complexGroundState` (`0 ≤ β`). Each is the full conclusion of
  `RealComplexL2.complexified_jentzsch_uniformGap`: a unit real `v₀` with `v₀ > 0` a.e., the
  equality `‖Tc‖ = ‖Tr‖`, `Tc (ι v₀) = ‖Tc‖ • ι v₀`, every complex eigenvector of `Tc` for
  `‖Tc‖` a complex multiple of `ι v₀`, and some `0 ≤ δ < ‖Tc‖` with `‖Tc w‖ ≤ δ ‖w‖` for every
  `w` with `⟪ι v₀, w⟫_ℂ = 0`. Here `ι = RealComplexL2.ofRealL2`.
* **Real `n`-step decay** (every real `β`): `realTemporalTransfer_pow_decay`,
  `realTransferL2_pow_decay` (symmetric `S`) and `realKernelOperator_pow_decay` give, with the
  Jentzsch `v₀` and `δ`, `‖Tⁿ w‖ ≤ δⁿ ‖w‖` on `v₀ᗮ` and
  `|⟪f, Tⁿ g⟫ - ‖T‖ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖`; the `*_normalizedPow_tendsto` versions give a
  ratio `0 ≤ r < 1` with `|⟪f, Tⁿ g⟫ / ‖T‖ⁿ - ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ rⁿ ‖f‖ ‖g‖`, hence convergence
  of `⟪f, Tⁿ g⟫ / ‖T‖ⁿ` to `⟪f, v₀⟫ ⟪v₀, g⟫`. These are
  `ContinuousKernelJentzsch.kernelOperator_pow_decay_of_pos` and
  `kernelOperator_normalizedPow_tendsto` applied to the three positive symmetric kernels.
* **Complex `n`-step decay**: `temporalTransfer_pow_decay` (`0 ≤ β`), `transferL2_pow_decay`
  and `wilsonTransfer_pow_decay` (`0 ≤ β`): the same `v₀` and `δ` give
  `‖Tcⁿ w‖ ≤ δⁿ ‖w‖` whenever `⟪ι v₀, w⟫_ℂ = 0`, because `Tcⁿ` is the complexification of `Trⁿ`
  (a private lemma) and `complexified_uniformGap` applies to each power.
* **Hilbert–Schmidt.** `*_isHilbertSchmidt` and `*_comp_self_isTraceClass` for each complex
  operator (`PhysProof.Analysis.IsHilbertSchmidt`, `IsTraceClass`), and, for every Hilbert basis
  `b`, `hasSum_norm_sq_*`: `∑ᵢ ‖Tc bᵢ‖² = ∫∫ K(x, y)²`. The squared Boltzmann weight is the
  weight at doubled coupling: `temporalKernel (2β) U V`, `exp (-(2β) S U V)` and
  `exp (-(2β) S(glue X Y))` respectively.

## Controls

* **Zero coupling, both complex operators.** `temporalTransfer_zero_complexGroundState` and
  `wilsonTransfer_zero_complexGroundState`: at `β = 0`, `‖Tc‖ = 1`, `Tc` fixes `unitState`, and
  every unit, a.e. positive real `v` with `Tc (ι v) = ‖Tc‖ • ι v` has `ι v = unitState`. With the
  existence statements above, the complex ground state at `β = 0` is `unitState`.
  `hasSum_norm_sq_temporalTransfer_zero` and `hasSum_norm_sq_wilsonTransfer_zero`: the
  Hilbert–Schmidt sum is `1 = ‖Tc‖²`; for the Gram operator also
  `(μ(X) · ‖K₀‖∞)² = 1`, matching `WilsonTransferL2.norm_transfer_zero_eq_bound`.
* **Mutant: complex top eigenvectors are real multiples of `ι v₀`.** False:
  `temporalTransfer_I_smul_groundState` exhibits `i • ι v₀` as a top eigenvector of
  `temporalTransfer` that is not a real multiple of `ι v₀` (`RealComplexL2.Controls.I_smul_topEigenvector`
  on this operator). So the complex multiples in the simplicity clause are needed.
* **Mutant: the complex gap bound without orthogonality.** False:
  `temporalTransfer_not_uniformBound` (no `δ < ‖Tc‖` bounds `Tc` on the whole space).
* **Non-degeneracy** (`SU(2)`, `ds ≠ 0`, every `L ≠ 0`, `0 ≤ β`):
  `temporalTransfer_complexGap_nonvacuous` gives a nonzero complex `w ⊥ ι v₀` with
  `‖Tc w‖ < ‖Tc‖ ‖w‖`, so the complex gap clause is not vacuous there. Examples at `N = 2`,
  `ds = 3`, `L = 4`, `β = 1`, and Wilson Gram and slice-transfer instances at `SU(2)`.

## Where it breaks (what is not proved)

* **Not a Yang–Mills mass gap.** The Gram operator `WilsonTransferL2.transfer` is the
  link-reflection (Osterwalder–Seiler) Gram operator of the raw Wilson weight on the side-four
  torus; it is not a transfer matrix and its gap is not a mass gap. `temporalTransfer` has no
  Gauss-law projection: temporal links are fixed to `1` and it acts on all of `L²` of the slice,
  not on gauge-invariant states. `transferL2` is stated for an arbitrary symmetric continuous
  action `S`. Every statement is in one finite volume.
* **`δ` is existential and not estimated.** Nothing bounds `‖T‖ - δ` from below in terms of the
  kernel, and nothing is uniform in `L`, `ds`, `n`, `N`, `β` or the volume; the ratio
  `δ / ‖T‖` may tend to `1`. `log (‖T‖ / δ)` is not called a mass here and is not one.
* **Which decay.** The decay statements concern these lattice kernel operators and their powers
  only. Nothing here concerns `osTimeTranslate`, `OSPreHilbert`, a reconstructed Hamiltonian or a
  physical correlation function.
* **Trace class is a predicate only.** `IsTraceClass` means "a product of two Hilbert–Schmidt
  operators"; the tree has no trace functional, so nothing here equates a trace with a partition
  function or computes a trace. The Hilbert–Schmidt sum is an iterated integral, not an integral
  against the product measure.
* **Degenerate models.** At `ds = 0`, `n = 0`, or `N ≤ 1` the configuration space is a point,
  `L²` is one-dimensional and the gap clauses hold vacuously (see the scope notes of
  `WilsonTemporalGroundState` and `KernelTransferJentzsch`). Non-degeneracy of the complex gap is
  proved here only for the temporal operator at `SU(2)`, `ds ≠ 0`.
* **The ground state is identified only at `β = 0`.** At `β ≠ 0` nothing here says what `v₀` is.

Provenance: session 1062 wave 3 worker, task
`claude-wilson-transfer-complex-ground-states-decay-hs-2026-11-19`. Composes
`RealComplexL2Jentzsch`, `ContinuousKernelJentzsch`, `ContinuousKernelHilbertSchmidt`,
`KernelTransferJentzsch` and `WilsonTemporalGroundState` (session 1062 wave 2); no new analysis.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTransferComplexGroundStates

open MeasureTheory PhysProof.Analysis PhysProof.Analysis.RealComplexL2
open scoped InnerProductSpace

/-! ## Generic plumbing (private) -/

section Generic

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

/-- The powers of a complexification are the complexifications of the powers. -/
private theorem isComplexificationOf_pow {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ}
    {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (h : IsComplexificationOf Tc Tr) (n : ℕ) :
    IsComplexificationOf (Tc ^ n) (Tr ^ n) := by
  intro u
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ', pow_succ', mul_apply_eq_comp, mul_apply_eq_comp, ih, h]

/-- Complex `n`-step decay from real `n`-step decay, with the same `v₀` and `δ`. -/
private theorem complex_pow_decay {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ}
    {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (h : IsComplexificationOf Tc Tr) {v₀ : Lp ℝ 2 μ} {δ : ℝ}
    (hdecay : ∀ (n : ℕ) (w : Lp ℝ 2 μ), ⟪v₀, w⟫_ℝ = 0 → ‖(Tr ^ n) w‖ ≤ δ ^ n * ‖w‖)
    (n : ℕ) (w : Lp ℂ 2 μ) (hw : ⟪ofRealL2 μ v₀, w⟫_ℂ = 0) : ‖(Tc ^ n) w‖ ≤ δ ^ n * ‖w‖ :=
  complexified_uniformGap (isComplexificationOf_pow h n) (hdecay n) w hw

/-- **Uniqueness of the positive unit top eigenvector.** If every top eigenvector of `T` is a
real multiple of `v₀`, then a unit, a.e. positive top eigenvector `v` equals the unit, a.e.
positive `v₀`: `v = c • v₀` with `|c| = 1`, and positivity at one point of the nonzero measure
forces `c = 1`. -/
private theorem eq_of_pos_of_simple [NeZero μ] {T : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} {v₀ v : Lp ℝ 2 μ}
    (hsimple : ∀ w : Lp ℝ 2 μ, T w = ‖T‖ • w → ∃ c : ℝ, w = c • v₀) (hv₀1 : ‖v₀‖ = 1)
    (hv₀pos : ∀ᵐ x ∂μ, 0 < v₀ x) (hv1 : ‖v‖ = 1) (hvpos : ∀ᵐ x ∂μ, 0 < v x)
    (hv : T v = ‖T‖ • v) : v = v₀ := by
  obtain ⟨c, rfl⟩ := hsimple v hv
  have hc : |c| = 1 := by
    rw [norm_smul, hv₀1, mul_one, Real.norm_eq_abs] at hv1
    exact hv1
  have hcpos : 0 < c := by
    obtain ⟨x, hx0, hx1, hx2⟩ := (hv₀pos.and (hvpos.and (Lp.coeFn_smul c v₀))).exists
    rw [hx2, Pi.smul_apply, smul_eq_mul] at hx1
    exact (pos_iff_pos_of_mul_pos hx1).2 hx0
  rw [abs_of_pos hcpos] at hc
  rw [hc, one_smul]

/-- **Uniqueness through the complexification.** If `Tc` complexifies `Tr`, and `Tr` has a unit,
a.e. positive `v₀` spanning its top eigenvectors, then any two unit, a.e. positive real vectors
whose complexifications are top eigenvectors of `Tc` are equal. -/
private theorem eq_of_complex_topEigen [NeZero μ] {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ}
    {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (h : IsComplexificationOf Tc Tr)
    (hgs : ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      ∀ w : Lp ℝ 2 μ, Tr w = ‖Tr‖ • w → ∃ c : ℝ, w = c • v₀)
    {u v : Lp ℝ 2 μ} (hu1 : ‖u‖ = 1) (hupos : ∀ᵐ x ∂μ, 0 < u x)
    (hu : Tc (ofRealL2 μ u) = (‖Tc‖ : ℂ) • ofRealL2 μ u)
    (hv1 : ‖v‖ = 1) (hvpos : ∀ᵐ x ∂μ, 0 < v x)
    (hv : Tc (ofRealL2 μ v) = (‖Tc‖ : ℂ) • ofRealL2 μ v) : v = u := by
  obtain ⟨v₀, h01, h0pos, hsimple⟩ := hgs
  have hreal : ∀ w : Lp ℝ 2 μ, Tc (ofRealL2 μ w) = (‖Tc‖ : ℂ) • ofRealL2 μ w →
      Tr w = ‖Tr‖ • w := fun w hw => by
    rw [← h.norm_eq]
    exact (h.apply_ofRealL2_eq_smul_iff ‖Tc‖ w).1 hw
  rw [eq_of_pos_of_simple hsimple h01 h0pos hv1 hvpos (hreal v hv),
    eq_of_pos_of_simple hsimple h01 h0pos hu1 hupos (hreal u hu)]

/-- The real constant `1` complexifies to the complex constant `1`. -/
private theorem ofRealL2_const_one [IsFiniteMeasure μ] :
    ofRealL2 μ (Lp.const 2 μ (1 : ℝ)) = Lp.const 2 μ (1 : ℂ) := by
  apply Lp.ext
  filter_upwards [coeFn_ofRealL2 (Lp.const 2 μ (1 : ℝ)),
    Lp.coeFn_const (μ := μ) (p := 2) (c := (1 : ℝ)),
    Lp.coeFn_const (μ := μ) (p := 2) (c := (1 : ℂ))] with x h1 h2 h3
  rw [h1, h2, h3]
  simp

/-- A nonzero real vector orthogonal to `v₀` complexifies to a nonzero complex vector orthogonal
to `ι v₀`. -/
private theorem ofRealL2_orthogonal {v₀ w : Lp ℝ 2 μ} (hw : w ≠ 0) (horth : ⟪v₀, w⟫_ℝ = 0) :
    ofRealL2 μ w ≠ 0 ∧ ⟪ofRealL2 μ v₀, ofRealL2 μ w⟫_ℂ = 0 := by
  refine ⟨fun h => hw ?_, ?_⟩
  · rw [← norm_eq_zero, ← norm_ofRealL2, h, norm_zero]
  · rw [inner_ofRealL2_eq_zero_iff, reL2_ofRealL2, imL2_ofRealL2, inner_zero_right]
    exact ⟨horth, rfl⟩

/-- `‖(exp a : ℂ)‖² = exp (2a)`. -/
private theorem norm_ofReal_exp_sq (a : ℝ) : ‖((Real.exp a : ℝ) : ℂ)‖ ^ 2 = Real.exp (2 * a) := by
  rw [Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos a).le, sq, ← Real.exp_add, two_mul]

end Generic


/-! ## The temporal-gauge slice operator -/

section Temporal

open WilsonConfiguration LatticeRectangle WilsonTemporalTransfer WilsonTemporalGroundState

variable (N ds L : ℕ) [NeZero L]

/-- **The complex slice kernel operator complexifies the real one**, at every real `β`: the
continuous-kernel operator of `temporalKernelCMComplex β` is the complexification of
`realTemporalTransfer N ds L β`. The kernel values agree by `rfl`. -/
theorem temporalKernelOperator_isComplexificationOf (β : ℝ) :
    IsComplexificationOf
      (ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
        (temporalKernelCMComplex β))
      (realTemporalTransfer N ds L β) :=
  kernelOperator_ofReal_isComplexificationOf _ (temporalKernelCM β) _ fun _ => rfl

/-- **`temporalTransfer` is the complexification of `realTemporalTransfer`**, at every `β ≥ 0`
(where the complex operator `WilsonTemporalTransfer.temporalTransfer` is defined). -/
theorem temporalTransfer_isComplexificationOf {β : ℝ} (hβ : 0 ≤ β) :
    IsComplexificationOf (temporalTransfer N ds L hβ) (realTemporalTransfer N ds L β) := by
  rw [temporalTransfer_eq_kernelOperator]
  exact temporalKernelOperator_isComplexificationOf N ds L β

/-- **Complex ground state with a gap for the slice kernel operator**, at every real `β`
(including `β < 0`). Writing `Tc` for the continuous-kernel operator of
`temporalKernelCMComplex β` and `Tr = realTemporalTransfer N ds L β`: a unit real `v₀ > 0` a.e.
with `‖Tc‖ = ‖Tr‖`, `Tc (ι v₀) = ‖Tc‖ • ι v₀`, every complex top eigenvector a complex multiple
of `ι v₀`, and some `0 ≤ δ < ‖Tc‖` bounding `Tc` on `(ι v₀)ᗮ`. `δ` is not estimated. No
Gauss-law projection; finite volume; not a mass gap. -/
theorem temporalKernelOperator_complexGroundState (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      ‖ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
          (temporalKernelCMComplex β)‖ = ‖realTemporalTransfer N ds L β‖ ∧
      ‖ofRealL2 _ v₀‖ = 1 ∧
      ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
          (temporalKernelCMComplex β) (ofRealL2 _ v₀) =
        (‖ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
          (temporalKernelCMComplex β)‖ : ℂ) • ofRealL2 _ v₀ ∧
      (∀ w : State N ds L, ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
          (temporalKernelCMComplex β) w =
        (‖ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
          (temporalKernelCMComplex β)‖ : ℂ) • w → ∃ c : ℂ, w = c • ofRealL2 _ v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
          (temporalKernelCMComplex β)‖ ∧
        ∀ w : State N ds L, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
          ‖ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
            (temporalKernelCMComplex β) w‖ ≤ δ * ‖w‖ :=
  complexified_jentzsch_uniformGap _ (realTemporalTransfer_isCompactOperator N ds L β)
    (fun f g => realTemporalTransfer_isSymmetric N ds L β f g)
    (realTemporalTransfer_ne_zero N ds L β) (realTemporalTransfer_isPositivityImproving N ds L β)
    _ (temporalKernelOperator_isComplexificationOf N ds L β)

/-- **Complex ground state with a gap for `temporalTransfer`**, at every `β ≥ 0`: the full
conclusion of `RealComplexL2.complexified_jentzsch_uniformGap` for `Tc = temporalTransfer` and
`Tr = realTemporalTransfer`. A unit real `v₀ > 0` a.e. with `‖Tc‖ = ‖Tr‖`,
`Tc (ι v₀) = ‖Tc‖ • ι v₀`, every complex eigenvector of `Tc` for `‖Tc‖` a complex multiple of
`ι v₀`, and some `0 ≤ δ < ‖Tc‖` with `‖Tc w‖ ≤ δ ‖w‖` whenever `⟪ι v₀, w⟫_ℂ = 0`. `δ` is not
estimated and may depend on `N`, `ds`, `L` and `β`. No Gauss-law projection; finite volume; not
a mass gap. -/
theorem temporalTransfer_complexGroundState {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      ‖temporalTransfer N ds L hβ‖ = ‖realTemporalTransfer N ds L β‖ ∧ ‖ofRealL2 _ v₀‖ = 1 ∧
      temporalTransfer N ds L hβ (ofRealL2 _ v₀) =
        (‖temporalTransfer N ds L hβ‖ : ℂ) • ofRealL2 _ v₀ ∧
      (∀ w : State N ds L, temporalTransfer N ds L hβ w = (‖temporalTransfer N ds L hβ‖ : ℂ) • w →
        ∃ c : ℂ, w = c • ofRealL2 _ v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖temporalTransfer N ds L hβ‖ ∧
        ∀ w : State N ds L, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
          ‖temporalTransfer N ds L hβ w‖ ≤ δ * ‖w‖ :=
  complexified_jentzsch_uniformGap _ (realTemporalTransfer_isCompactOperator N ds L β)
    (fun f g => realTemporalTransfer_isSymmetric N ds L β f g)
    (realTemporalTransfer_ne_zero N ds L β) (realTemporalTransfer_isPositivityImproving N ds L β)
    _ (temporalTransfer_isComplexificationOf N ds L hβ)

/-- **Real `n`-step decay for the slice operator**, at every real `β`. With the Jentzsch ground
state `v₀` and some `0 ≤ δ < ‖T‖` (`T = realTemporalTransfer N ds L β`): `‖Tⁿ w‖ ≤ δⁿ ‖w‖` for
every `w ⊥ v₀`, and `|⟪f, Tⁿ g⟫ - ‖T‖ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖` for all `f`, `g`. The kernel
is positive (`temporalKernel_pos`) and symmetric (`temporalKernel_symm`). This is about powers
of the lattice slice operator only; `δ` is not estimated. -/
theorem realTemporalTransfer_pow_decay (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      (∀ w : RealSliceState N ds L,
        realTemporalTransfer N ds L β w = ‖realTemporalTransfer N ds L β‖ • w →
          ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖realTemporalTransfer N ds L β‖ ∧
        (∀ (n : ℕ) (w : RealSliceState N ds L), ⟪v₀, w⟫_ℝ = 0 →
          ‖(realTemporalTransfer N ds L β ^ n) w‖ ≤ δ ^ n * ‖w‖) ∧
        ∀ (n : ℕ) (f g : RealSliceState N ds L),
          |⟪f, (realTemporalTransfer N ds L β ^ n) g⟫_ℝ -
              ‖realTemporalTransfer N ds L β‖ ^ n * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)| ≤
            δ ^ n * (‖f‖ * ‖g‖) :=
  ContinuousKernelJentzsch.kernelOperator_pow_decay_of_pos _ (K := temporalKernelCM β)
    (fun p => temporalKernel_pos β p.1 p.2) fun U V => temporalKernel_symm β V U

/-- **Normalized powers of the slice operator converge to the ground-state projection**, at
every real `β`: some ratio `0 ≤ r < 1` with
`|⟪f, Tⁿ g⟫ / ‖T‖ⁿ - ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ rⁿ ‖f‖ ‖g‖`, hence convergence for all `f`, `g`. `r` is
`δ / ‖T‖` for an unestimated `δ`. -/
theorem realTemporalTransfer_normalizedPow_tendsto (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      ∃ r : ℝ, 0 ≤ r ∧ r < 1 ∧
        (∀ (n : ℕ) (f g : RealSliceState N ds L),
          |⟪f, (realTemporalTransfer N ds L β ^ n) g⟫_ℝ / ‖realTemporalTransfer N ds L β‖ ^ n -
              ⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ| ≤ r ^ n * (‖f‖ * ‖g‖)) ∧
        ∀ f g : RealSliceState N ds L, Filter.Tendsto
          (fun n : ℕ => ⟪f, (realTemporalTransfer N ds L β ^ n) g⟫_ℝ /
            ‖realTemporalTransfer N ds L β‖ ^ n) Filter.atTop (nhds (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)) :=
  ContinuousKernelJentzsch.kernelOperator_normalizedPow_tendsto _ (K := temporalKernelCM β)
    (fun p => temporalKernel_pos β p.1 p.2) fun U V => temporalKernel_symm β V U

/-- **Complex `n`-step decay for `temporalTransfer`**, at every `β ≥ 0`: with a unit real
`v₀ > 0` a.e. such that `ι v₀` is a top eigenvector, and some `0 ≤ δ < ‖Tc‖`,
`‖Tcⁿ w‖ ≤ δⁿ ‖w‖` for every `n` and every `w` with `⟪ι v₀, w⟫_ℂ = 0`. -/
theorem temporalTransfer_pow_decay {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      temporalTransfer N ds L hβ (ofRealL2 _ v₀) =
        (‖temporalTransfer N ds L hβ‖ : ℂ) • ofRealL2 _ v₀ ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖temporalTransfer N ds L hβ‖ ∧
        ∀ (n : ℕ) (w : State N ds L), ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
          ‖(temporalTransfer N ds L hβ ^ n) w‖ ≤ δ ^ n * ‖w‖ := by
  obtain ⟨v₀, h1, hT, hpos, -, δ, hδ0, hδT, hdec, -⟩ := realTemporalTransfer_pow_decay N ds L β
  have h := temporalTransfer_isComplexificationOf N ds L hβ
  refine ⟨v₀, h1, hpos, ?_, δ, hδ0, by rw [h.norm_eq]; exact hδT,
    complex_pow_decay h hdec⟩
  rw [h.norm_eq, h.apply_ofRealL2_eq_smul_iff]
  exact hT

/-- The continuous-kernel slice operator is Hilbert–Schmidt, at every real `β`. -/
theorem temporalKernelOperator_isHilbertSchmidt (β : ℝ) :
    IsHilbertSchmidt (ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
      (temporalKernelCMComplex β)) :=
  ContinuousKernelHilbertSchmidt.kernelOperator_isHilbertSchmidt _ _

/-- **`temporalTransfer` is Hilbert–Schmidt**, at every `β ≥ 0`. -/
theorem temporalTransfer_isHilbertSchmidt {β : ℝ} (hβ : 0 ≤ β) :
    IsHilbertSchmidt (temporalTransfer N ds L hβ) := by
  rw [temporalTransfer_eq_kernelOperator]
  exact temporalKernelOperator_isHilbertSchmidt N ds L β

/-- `temporalTransfer ∘ temporalTransfer` is trace class in the sense of
`PhysProof.Analysis.IsTraceClass` (a product of two Hilbert–Schmidt operators). No trace is
computed. -/
theorem temporalTransfer_comp_self_isTraceClass {β : ℝ} (hβ : 0 ≤ β) :
    IsTraceClass ((temporalTransfer N ds L hβ).comp (temporalTransfer N ds L hβ)) := by
  rw [temporalTransfer_eq_kernelOperator]
  exact ContinuousKernelHilbertSchmidt.kernelOperator_comp_isTraceClass _ _ _

/-- The squared complex slice kernel is the real kernel at doubled coupling. -/
private theorem norm_temporalKernelCMComplex_sq (β : ℝ) (U V : Slice N ds L) :
    ‖temporalKernelCMComplex β (U, V)‖ ^ 2 = temporalKernel (2 * β) U V := by
  change ‖((temporalKernel β U V : ℝ) : ℂ)‖ ^ 2 = _
  rw [temporalKernel_eq_exp, temporalKernel_eq_exp, norm_ofReal_exp_sq]
  congr 1
  ring

/-- **The Hilbert–Schmidt sum of the slice kernel operator**, at every real `β` and for every
Hilbert basis `b`: `∑ᵢ ‖Tc bᵢ‖² = ∫∫ K_{2β}(U, V) dU dV`, since `K_β² = K_{2β}`
(`temporalKernel_eq_exp`). The right side is an iterated Haar integral. -/
theorem hasSum_norm_sq_temporalKernelOperator (β : ℝ) {ι : Type*}
    (b : HilbertBasis ι ℂ (State N ds L)) :
    HasSum (fun i => ‖ContinuousKernelCompact.kernelOperator (configMeasure N (Edge ds L))
        (temporalKernelCMComplex β) (b i)‖ ^ 2)
      (∫ U, ∫ V, temporalKernel (2 * β) U V ∂configMeasure N (Edge ds L)
        ∂configMeasure N (Edge ds L)) := by
  simpa only [norm_temporalKernelCMComplex_sq] using
    ContinuousKernelHilbertSchmidt.hasSum_norm_sq_kernelOperator_eq_integral_kernel _ b
      (temporalKernelCMComplex β)

/-- **The Hilbert–Schmidt sum of `temporalTransfer`**, at every `β ≥ 0`. -/
theorem hasSum_norm_sq_temporalTransfer {β : ℝ} (hβ : 0 ≤ β) {ι : Type*}
    (b : HilbertBasis ι ℂ (State N ds L)) :
    HasSum (fun i => ‖temporalTransfer N ds L hβ (b i)‖ ^ 2)
      (∫ U, ∫ V, temporalKernel (2 * β) U V ∂configMeasure N (Edge ds L)
        ∂configMeasure N (Edge ds L)) := by
  rw [temporalTransfer_eq_kernelOperator]
  exact hasSum_norm_sq_temporalKernelOperator N ds L β b

end Temporal

/-! ## The slice transfer operator `transferL2` -/

section SliceTransfer

open Constructive.TransferMatrixL2 (sliceMeasure SliceState transferKernel transferKernel_apply
  transferL2)
open Constructive.KernelTransferJentzsch (RealSliceState realTransferL2
  transferL2_eq_kernelOperator realTransferL2_isCompactOperator realTransferL2_isSymmetric
  realTransferL2_ne_zero realTransferL2_isPositivityImproving)

variable {G : Type*} [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
  [SecondCountableTopology G] {μ : Measure G} [IsProbabilityMeasure μ] {n : ℕ}

/-- **`transferL2` is the complexification of `realTransferL2`**, for every real `β` and every
jointly continuous action `S` (symmetric or not). -/
theorem transferL2_isComplexificationOf (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) :
    IsComplexificationOf (transferL2 μ β S hS) (realTransferL2 μ β S hS) := by
  rw [transferL2_eq_kernelOperator]
  exact kernelOperator_ofReal_isComplexificationOf _ (transferKernel β S hS) _ fun _ => rfl

/-- **Complex ground state with a gap for the slice transfer operator `transferL2`**, for `G`
compact, Hausdorff and second countable with a Borel probability measure, every real `β` and
every jointly continuous symmetric action `S`: the full conclusion of
`RealComplexL2.complexified_jentzsch_uniformGap` for `Tc = transferL2 μ β S hS` and
`Tr = realTransferL2 μ β S hS`. No sign condition on `β` or `S`; `δ` is not estimated; nothing is
uniform in `n`. -/
theorem transferL2_complexGroundState [T2Space G] (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hsymm : ∀ U V, S U V = S V U) :
    ∃ v₀ : RealSliceState μ n, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂sliceMeasure μ n, 0 < v₀ U) ∧
      ‖transferL2 μ β S hS‖ = ‖realTransferL2 μ β S hS‖ ∧ ‖ofRealL2 _ v₀‖ = 1 ∧
      transferL2 μ β S hS (ofRealL2 _ v₀) = (‖transferL2 μ β S hS‖ : ℂ) • ofRealL2 _ v₀ ∧
      (∀ w : SliceState μ n, transferL2 μ β S hS w = (‖transferL2 μ β S hS‖ : ℂ) • w →
        ∃ c : ℂ, w = c • ofRealL2 _ v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖transferL2 μ β S hS‖ ∧
        ∀ w : SliceState μ n, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
          ‖transferL2 μ β S hS w‖ ≤ δ * ‖w‖ :=
  complexified_jentzsch_uniformGap _ (realTransferL2_isCompactOperator β S hS)
    (realTransferL2_isSymmetric β S hS hsymm) (realTransferL2_ne_zero β S hS)
    (realTransferL2_isPositivityImproving β S hS) _ (transferL2_isComplexificationOf β S hS)

/-- **Real `n`-step decay for the slice transfer operator**, every real `β`, symmetric continuous
`S`, `G` Hausdorff: with the Jentzsch `v₀` and some `0 ≤ δ < ‖T‖` (`T = realTransferL2 μ β S hS`),
`‖Tᵏ w‖ ≤ δᵏ ‖w‖` on `v₀ᗮ` and `|⟪f, Tᵏ g⟫ - ‖T‖ᵏ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δᵏ ‖f‖ ‖g‖`. -/
theorem realTransferL2_pow_decay [T2Space G] (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hsymm : ∀ U V, S U V = S V U) :
    ∃ v₀ : RealSliceState μ n, ‖v₀‖ = 1 ∧
      realTransferL2 μ β S hS v₀ = ‖realTransferL2 μ β S hS‖ • v₀ ∧
      (∀ᵐ U ∂sliceMeasure μ n, 0 < v₀ U) ∧
      (∀ w : RealSliceState μ n, realTransferL2 μ β S hS w = ‖realTransferL2 μ β S hS‖ • w →
        ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖realTransferL2 μ β S hS‖ ∧
        (∀ (k : ℕ) (w : RealSliceState μ n), ⟪v₀, w⟫_ℝ = 0 →
          ‖(realTransferL2 μ β S hS ^ k) w‖ ≤ δ ^ k * ‖w‖) ∧
        ∀ (k : ℕ) (f g : RealSliceState μ n),
          |⟪f, (realTransferL2 μ β S hS ^ k) g⟫_ℝ -
              ‖realTransferL2 μ β S hS‖ ^ k * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)| ≤
            δ ^ k * (‖f‖ * ‖g‖) :=
  ContinuousKernelJentzsch.kernelOperator_pow_decay_of_pos _ (K := transferKernel β S hS)
    (fun _ => Real.exp_pos _) fun U V => by simp only [transferKernel_apply, hsymm V U]

/-- **Normalized powers of the slice transfer operator converge to the ground-state
projection**, every real `β`, symmetric continuous `S`, `G` Hausdorff: some `0 ≤ r < 1` with
`|⟪f, Tᵏ g⟫ / ‖T‖ᵏ - ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ rᵏ ‖f‖ ‖g‖`. -/
theorem realTransferL2_normalizedPow_tendsto [T2Space G] (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S))
    (hsymm : ∀ U V, S U V = S V U) :
    ∃ v₀ : RealSliceState μ n, ‖v₀‖ = 1 ∧
      realTransferL2 μ β S hS v₀ = ‖realTransferL2 μ β S hS‖ • v₀ ∧
      (∀ᵐ U ∂sliceMeasure μ n, 0 < v₀ U) ∧
      ∃ r : ℝ, 0 ≤ r ∧ r < 1 ∧
        (∀ (k : ℕ) (f g : RealSliceState μ n),
          |⟪f, (realTransferL2 μ β S hS ^ k) g⟫_ℝ / ‖realTransferL2 μ β S hS‖ ^ k -
              ⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ| ≤ r ^ k * (‖f‖ * ‖g‖)) ∧
        ∀ f g : RealSliceState μ n, Filter.Tendsto
          (fun k : ℕ => ⟪f, (realTransferL2 μ β S hS ^ k) g⟫_ℝ /
            ‖realTransferL2 μ β S hS‖ ^ k) Filter.atTop (nhds (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)) :=
  ContinuousKernelJentzsch.kernelOperator_normalizedPow_tendsto _ (K := transferKernel β S hS)
    (fun _ => Real.exp_pos _) fun U V => by simp only [transferKernel_apply, hsymm V U]

/-- **Complex `n`-step decay for `transferL2`**, every real `β`, symmetric continuous `S`,
`G` Hausdorff: `‖Tcᵏ w‖ ≤ δᵏ ‖w‖` whenever `⟪ι v₀, w⟫_ℂ = 0`. -/
theorem transferL2_pow_decay [T2Space G] (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hsymm : ∀ U V, S U V = S V U) :
    ∃ v₀ : RealSliceState μ n, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂sliceMeasure μ n, 0 < v₀ U) ∧
      transferL2 μ β S hS (ofRealL2 _ v₀) = (‖transferL2 μ β S hS‖ : ℂ) • ofRealL2 _ v₀ ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖transferL2 μ β S hS‖ ∧
        ∀ (k : ℕ) (w : SliceState μ n), ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
          ‖(transferL2 μ β S hS ^ k) w‖ ≤ δ ^ k * ‖w‖ := by
  obtain ⟨v₀, h1, hT, hpos, -, δ, hδ0, hδT, hdec, -⟩ :=
    realTransferL2_pow_decay (μ := μ) β S hS hsymm
  have h := transferL2_isComplexificationOf (μ := μ) β S hS
  refine ⟨v₀, h1, hpos, ?_, δ, hδ0, by rw [h.norm_eq]; exact hδT, complex_pow_decay h hdec⟩
  rw [h.norm_eq, h.apply_ofRealL2_eq_smul_iff]
  exact hT

end SliceTransfer

section SliceTransferHS

open Constructive.TransferMatrixL2 (sliceMeasure SliceState transferKernel transferL2)
open Constructive.KernelTransferJentzsch (transferL2_eq_kernelOperator)

variable {G : Type} [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
  [SecondCountableTopology G] {μ : Measure G} [IsProbabilityMeasure μ] {n : ℕ}

/-- **`transferL2` is Hilbert–Schmidt**, every real `β`, every jointly continuous `S`
(`G : Type`, as `PhysProof.Analysis.IsHilbertSchmidt` requires). -/
theorem transferL2_isHilbertSchmidt (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : IsHilbertSchmidt (transferL2 μ β S hS) := by
  rw [transferL2_eq_kernelOperator]
  exact ContinuousKernelHilbertSchmidt.kernelOperator_isHilbertSchmidt _ _

/-- `transferL2 ∘ transferL2` is trace class (a product of two Hilbert–Schmidt operators). No
trace is computed. -/
theorem transferL2_comp_self_isTraceClass (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) :
    IsTraceClass ((transferL2 μ β S hS).comp (transferL2 μ β S hS)) := by
  rw [transferL2_eq_kernelOperator]
  exact ContinuousKernelHilbertSchmidt.kernelOperator_comp_isTraceClass _ _ _

/-- **The Hilbert–Schmidt sum of `transferL2`**, every real `β`, every jointly continuous `S`,
every Hilbert basis `b`: `∑ᵢ ‖T bᵢ‖² = ∫∫ exp (-(2β) S(U, V)) dμⁿ(V) dμⁿ(U)`. -/
theorem hasSum_norm_sq_transferL2 (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) {ι : Type*} (b : HilbertBasis ι ℂ (SliceState μ n)) :
    HasSum (fun i => ‖transferL2 μ β S hS (b i)‖ ^ 2)
      (∫ U, ∫ V, Real.exp (-(2 * β) * S U V) ∂sliceMeasure μ n ∂sliceMeasure μ n) := by
  have hK : ∀ U V : Fin n → G,
      ‖Constructive.KernelTransferJentzsch.ofRealKernel (transferKernel β S hS) (U, V)‖ ^ 2 =
        Real.exp (-(2 * β) * S U V) := by
    intro U V
    change ‖((Real.exp (-β * S U V) : ℝ) : ℂ)‖ ^ 2 = _
    rw [norm_ofReal_exp_sq]
    congr 1
    ring
  rw [transferL2_eq_kernelOperator]
  simpa only [hK] using
    ContinuousKernelHilbertSchmidt.hasSum_norm_sq_kernelOperator_eq_integral_kernel _ b
      (Constructive.KernelTransferJentzsch.ofRealKernel (transferKernel β S hS))

end SliceTransferHS

end PhysProof.WilsonTransferComplexGroundStates
