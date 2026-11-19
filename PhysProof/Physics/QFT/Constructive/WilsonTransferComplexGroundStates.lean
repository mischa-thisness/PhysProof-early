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
the rest of the tree uses (at `β ≥ 0` where two of them are defined, and for their
continuous-kernel versions at every real `β`); on both sides the gap gives geometric `n`-step
decay on the complement of the ground state; and each complex operator is Hilbert–Schmidt, with
Hilbert–Schmidt sum equal to the double integral of its squared Boltzmann weight.

The three operators (all on one finite volume):

* the temporal-gauge slice operator `WilsonTemporalTransfer.temporalTransfer N ds L hβ` on
  complex `L²` of `SU(N)` link configurations of the spatial torus `(ZMod L)^ds`, with real
  counterpart `WilsonTemporalGroundState.realTemporalTransfer N ds L β`;
* the slice transfer operator `TransferMatrixL2.transferL2 μ β S hS` with kernel `exp (-β S)` on
  configurations `Fin n → G` of `n` links, for a compact, second-countable Borel space `G` with a
  probability measure `μ` (in the tree's instances, `SU(N)` with Haar measure), with real
  counterpart `KernelTransferJentzsch.realTransferL2 μ β S hS`;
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
  `realTransferL2_pow_decay` (symmetric `S`, `G` Hausdorff) and `realKernelOperator_pow_decay`
  give, with the
  Jentzsch `v₀` and `δ`, `‖Tⁿ w‖ ≤ δⁿ ‖w‖` on `v₀ᗮ` and
  `|⟪f, Tⁿ g⟫ - ‖T‖ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖`; the `*_normalizedPow_tendsto` versions give a
  ratio `0 ≤ r < 1` with `|⟪f, Tⁿ g⟫ / ‖T‖ⁿ - ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ rⁿ ‖f‖ ‖g‖`, hence convergence
  of `⟪f, Tⁿ g⟫ / ‖T‖ⁿ` to `⟪f, v₀⟫ ⟪v₀, g⟫`. These are
  `ContinuousKernelJentzsch.kernelOperator_pow_decay_of_pos` and
  `kernelOperator_normalizedPow_tendsto` applied to the three positive symmetric kernels.
* **Complex `n`-step decay**: `temporalTransfer_pow_decay` (`0 ≤ β`), `transferL2_pow_decay`
  (every real `β`, symmetric `S`, `G` Hausdorff) and `wilsonTransfer_pow_decay` (`0 ≤ β`): the
  same `v₀` and `δ` as the real decay give
  `‖Tcⁿ w‖ ≤ δⁿ ‖w‖` whenever `⟪ι v₀, w⟫_ℂ = 0`, because `Tcⁿ` is the complexification of `Trⁿ`
  (a private lemma) and `complexified_uniformGap` applies to each power.
* **Hilbert–Schmidt.** `*_isHilbertSchmidt` for each complex operator and its every-`β`
  continuous-kernel version, `*_comp_self_isTraceClass` for the three complex operators
  (`PhysProof.Analysis.IsHilbertSchmidt`, `IsTraceClass`; `transferL2` needs `G : Type`), and,
  for every Hilbert basis `b`, `hasSum_norm_sq_*`: `∑ᵢ ‖Tc bᵢ‖² = ∫∫ K(x, y)² dy dx`. The squared Boltzmann weight is the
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
  `temporalTransfer` that is not a real multiple of `ι v₀`
  (`RealComplexL2.Controls.I_smul_topEigenvector` on this operator), and
  `temporalTransfer_not_realSimplicity` refutes the mutant for EVERY candidate real `v₀`. So the
  complex multiples in the simplicity clause are needed.
* **Mutant: the bridge at mismatched couplings.** False: `temporalTransfer` at `β > 0` is not the
  complexification of the real operator at `β = 0` (`SU(2)`, `ds ≠ 0`;
  `temporalTransfer_not_isComplexificationOf_zeroCoupling`).
* **Mutant: the complex gap bound without orthogonality.** False:
  `temporalTransfer_not_uniformBound` (no `δ < ‖Tc‖` bounds `Tc` on the whole space), and
  `temporalTransfer_not_powBound` (the same for the `n`-step bound).
* **Mutant: zero-coupling uniqueness without positivity.** False:
  `temporalTransfer_zero_uniqueness_needs_positivity` (`v = -realOne` is a unit top
  eigenvector with `ι v ≠ unitState`).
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
* **Degenerate models.** For the slice operator at `ds = 0` or `N ≤ 1`, for `transferL2` at
  `n = 0` or a one-point `G`, and for the Gram operator at `N ≤ 1`, the configuration space is a
  point, `L²` is one-dimensional and the gap clauses hold vacuously (see the scope notes of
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

/-- **Normalized powers of the slice operator converge to the ground-state projection in
matrix elements**, at every real `β`: some ratio `0 ≤ r < 1` with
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
projection in matrix elements**, every real `β`, symmetric continuous `S`, `G` Hausdorff: some `0 ≤ r < 1` with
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

/-! ## The link-reflection Gram operator `WilsonTransferL2.transfer` -/

section WilsonGram

open WilsonLinkHaar WilsonTransferL2

variable {N : ℕ} (ν : Fin 4)

/-- **The complex Wilson Gram kernel operator complexifies the real one**, at every real `β`:
the continuous-kernel operator of `kernelCMComplex ν β` is the complexification of
`realKernelOperator ν β`. Kernel values agree by `rfl`. -/
theorem wilsonKernelOperator_isComplexificationOf (β : ℝ) :
    IsComplexificationOf
      (ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β))
      (realKernelOperator (N := N) ν β) :=
  kernelOperator_ofReal_isComplexificationOf _ (kernelCM ν β) _ fun _ => rfl

/-- **`WilsonTransferL2.transfer` is the complexification of `realKernelOperator`**, at every
`β ≥ 0` (where the complex operator is defined). -/
theorem wilsonTransfer_isComplexificationOf {β : ℝ} (hβ : 0 ≤ β) :
    IsComplexificationOf (transfer (N := N) ν hβ) (realKernelOperator (N := N) ν β) := by
  rw [transfer_eq_kernelOperator]
  exact wilsonKernelOperator_isComplexificationOf ν β

/-- **Complex ground state with a gap for the Wilson Gram kernel operator**, at every real `β`
(including `β < 0`, where reflection positivity is not available): the full conclusion of
`RealComplexL2.complexified_jentzsch_uniformGap` for the continuous-kernel operator `Tc` of
`kernelCMComplex ν β` and `Tr = realKernelOperator ν β`. This is the link-reflection Gram
operator on the side-four torus, not a transfer matrix; its gap is not a mass gap; `δ` is not
estimated. -/
theorem wilsonKernelOperator_complexGroundState (β : ℝ) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧ (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      ‖ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β)‖ =
        ‖realKernelOperator (N := N) ν β‖ ∧ ‖ofRealL2 _ v₀‖ = 1 ∧
      ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β)
          (ofRealL2 _ v₀) =
        (‖ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β)‖ : ℂ) •
          ofRealL2 _ v₀ ∧
      (∀ w : State N ν,
        ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β) w =
          (‖ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β)‖ : ℂ) •
            w → ∃ c : ℂ, w = c • ofRealL2 _ v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧
        δ < ‖ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β)‖ ∧
        ∀ w : State N ν, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
          ‖ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β) w‖ ≤
            δ * ‖w‖ :=
  complexified_jentzsch_uniformGap _ (realKernelOperator_isCompactOperator ν β)
    (fun f g => realKernelOperator_isSymmetric ν β f g)
    (ContinuousKernelJentzsch.kernelOperator_ne_zero_of_pos _ fun p => kernel_pos ν β p.1 p.2)
    (ContinuousKernelJentzsch.kernelOperator_isPositivityImproving_of_pos _
      fun p => kernel_pos ν β p.1 p.2)
    _ (wilsonKernelOperator_isComplexificationOf ν β)

/-- **Complex ground state with a gap for the Wilson Gram operator `WilsonTransferL2.transfer`**,
at every `β ≥ 0`: the full conclusion of `RealComplexL2.complexified_jentzsch_uniformGap` for
`Tc = transfer ν hβ` and `Tr = realKernelOperator ν β`. The link-reflection Gram operator of
the raw Wilson weight on the side-four torus: not a transfer matrix, and its gap is not a mass
gap. `δ` is not estimated; nothing is uniform in the volume, `β` or `N`. -/
theorem wilsonGram_complexGroundState {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧ (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      ‖transfer (N := N) ν hβ‖ = ‖realKernelOperator (N := N) ν β‖ ∧ ‖ofRealL2 _ v₀‖ = 1 ∧
      transfer ν hβ (ofRealL2 _ v₀) = (‖transfer (N := N) ν hβ‖ : ℂ) • ofRealL2 _ v₀ ∧
      (∀ w : State N ν, transfer ν hβ w = (‖transfer (N := N) ν hβ‖ : ℂ) • w →
        ∃ c : ℂ, w = c • ofRealL2 _ v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖transfer (N := N) ν hβ‖ ∧
        ∀ w : State N ν, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 → ‖transfer ν hβ w‖ ≤ δ * ‖w‖ :=
  complexified_jentzsch_uniformGap _ (realKernelOperator_isCompactOperator ν β)
    (fun f g => realKernelOperator_isSymmetric ν β f g)
    (ContinuousKernelJentzsch.kernelOperator_ne_zero_of_pos _ fun p => kernel_pos ν β p.1 p.2)
    (ContinuousKernelJentzsch.kernelOperator_isPositivityImproving_of_pos _
      fun p => kernel_pos ν β p.1 p.2)
    _ (wilsonTransfer_isComplexificationOf ν hβ)

/-- **Real `n`-step decay for the Wilson Gram kernel operator**, at every real `β`: with the
Jentzsch `v₀` and some `0 ≤ δ < ‖T‖` (`T = realKernelOperator ν β`), `‖Tⁿ w‖ ≤ δⁿ ‖w‖` on `v₀ᗮ`
and `|⟪f, Tⁿ g⟫ - ‖T‖ⁿ ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ δⁿ ‖f‖ ‖g‖`. The kernel is positive (`kernel_pos`) and
symmetric (`kernel_symm`). Powers of a Gram operator, not a time evolution. -/
theorem realKernelOperator_pow_decay (β : ℝ) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧
      realKernelOperator ν β v₀ = ‖realKernelOperator (N := N) ν β‖ • v₀ ∧
      (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      (∀ w : Lp ℝ 2 (halfMeasure N ν),
        realKernelOperator ν β w = ‖realKernelOperator (N := N) ν β‖ • w →
          ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖realKernelOperator (N := N) ν β‖ ∧
        (∀ (n : ℕ) (w : Lp ℝ 2 (halfMeasure N ν)), ⟪v₀, w⟫_ℝ = 0 →
          ‖(realKernelOperator (N := N) ν β ^ n) w‖ ≤ δ ^ n * ‖w‖) ∧
        ∀ (n : ℕ) (f g : Lp ℝ 2 (halfMeasure N ν)),
          |⟪f, (realKernelOperator (N := N) ν β ^ n) g⟫_ℝ -
              ‖realKernelOperator (N := N) ν β‖ ^ n * (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)| ≤
            δ ^ n * (‖f‖ * ‖g‖) :=
  ContinuousKernelJentzsch.kernelOperator_pow_decay_of_pos _ (K := kernelCM ν β)
    (fun p => kernel_pos ν β p.1 p.2) fun X Y => kernel_symm ν β Y X

/-- **Normalized powers of the Wilson Gram kernel operator converge to the ground-state
projection in matrix elements**, at every real `β`: some `0 ≤ r < 1` with
`|⟪f, Tⁿ g⟫ / ‖T‖ⁿ - ⟪f, v₀⟫ ⟪v₀, g⟫| ≤ rⁿ ‖f‖ ‖g‖`. -/
theorem realKernelOperator_normalizedPow_tendsto (β : ℝ) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧
      realKernelOperator ν β v₀ = ‖realKernelOperator (N := N) ν β‖ • v₀ ∧
      (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      ∃ r : ℝ, 0 ≤ r ∧ r < 1 ∧
        (∀ (n : ℕ) (f g : Lp ℝ 2 (halfMeasure N ν)),
          |⟪f, (realKernelOperator (N := N) ν β ^ n) g⟫_ℝ /
              ‖realKernelOperator (N := N) ν β‖ ^ n - ⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ| ≤
            r ^ n * (‖f‖ * ‖g‖)) ∧
        ∀ f g : Lp ℝ 2 (halfMeasure N ν), Filter.Tendsto
          (fun n : ℕ => ⟪f, (realKernelOperator (N := N) ν β ^ n) g⟫_ℝ /
            ‖realKernelOperator (N := N) ν β‖ ^ n) Filter.atTop
          (nhds (⟪f, v₀⟫_ℝ * ⟪v₀, g⟫_ℝ)) :=
  ContinuousKernelJentzsch.kernelOperator_normalizedPow_tendsto _ (K := kernelCM ν β)
    (fun p => kernel_pos ν β p.1 p.2) fun X Y => kernel_symm ν β Y X

/-- **Complex `n`-step decay for the Wilson Gram operator**, at every `β ≥ 0`:
`‖Tcⁿ w‖ ≤ δⁿ ‖w‖` whenever `⟪ι v₀, w⟫_ℂ = 0`. -/
theorem wilsonTransfer_pow_decay {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧ (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      transfer ν hβ (ofRealL2 _ v₀) = (‖transfer (N := N) ν hβ‖ : ℂ) • ofRealL2 _ v₀ ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖transfer (N := N) ν hβ‖ ∧
        ∀ (n : ℕ) (w : State N ν), ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
          ‖(transfer (N := N) ν hβ ^ n) w‖ ≤ δ ^ n * ‖w‖ := by
  obtain ⟨v₀, h1, hT, hpos, -, δ, hδ0, hδT, hdec, -⟩ := realKernelOperator_pow_decay (N := N) ν β
  have h := wilsonTransfer_isComplexificationOf (N := N) ν hβ
  refine ⟨v₀, h1, hpos, ?_, δ, hδ0, by rw [h.norm_eq]; exact hδT, complex_pow_decay h hdec⟩
  rw [h.norm_eq, h.apply_ofRealL2_eq_smul_iff]
  exact hT

/-- The continuous-kernel Wilson Gram operator is Hilbert–Schmidt, at every real `β`. -/
theorem wilsonKernelOperator_isHilbertSchmidt (β : ℝ) :
    IsHilbertSchmidt
      (ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β)) :=
  ContinuousKernelHilbertSchmidt.kernelOperator_isHilbertSchmidt _ _

/-- **The Wilson Gram operator `WilsonTransferL2.transfer` is Hilbert–Schmidt**, at every
`β ≥ 0`. -/
theorem wilsonTransfer_isHilbertSchmidt {β : ℝ} (hβ : 0 ≤ β) :
    IsHilbertSchmidt (transfer (N := N) ν hβ) := by
  rw [transfer_eq_kernelOperator]
  exact wilsonKernelOperator_isHilbertSchmidt ν β

/-- `transfer ∘ transfer` is trace class (a product of two Hilbert–Schmidt operators). No trace
is computed, and nothing here is a partition function. -/
theorem wilsonTransfer_comp_self_isTraceClass {β : ℝ} (hβ : 0 ≤ β) :
    IsTraceClass ((transfer (N := N) ν hβ).comp (transfer (N := N) ν hβ)) := by
  rw [transfer_eq_kernelOperator]
  exact ContinuousKernelHilbertSchmidt.kernelOperator_comp_isTraceClass _ _ _

/-- The squared complex Wilson kernel is the Wilson weight at doubled coupling. -/
private theorem norm_kernelCMComplex_sq (β : ℝ) (X Y : HalfConfig N ν) :
    ‖kernelCMComplex ν β (X, Y)‖ ^ 2 =
      Real.exp (-(2 * β) * WilsonGibbs.wilsonGibbsAction
        (WilsonPlaquetteGraph.torusPlaquettes 4 4) (glue ν X Y)) := by
  change ‖((Real.exp (-β * WilsonGibbs.wilsonGibbsAction
    (WilsonPlaquetteGraph.torusPlaquettes 4 4) (glue ν X Y)) : ℝ) : ℂ)‖ ^ 2 = _
  rw [norm_ofReal_exp_sq]
  congr 1
  ring

/-- **The Hilbert–Schmidt sum of the Wilson Gram kernel operator**, at every real `β` and every
Hilbert basis `b`: `∑ᵢ ‖Tc bᵢ‖² = ∫∫ exp (-(2β) S(glue X Y)) dY dX`, an iterated integral over
normalized product Haar measure on half configurations. -/
theorem hasSum_norm_sq_wilsonKernelOperator (β : ℝ) {ι : Type*}
    (b : HilbertBasis ι ℂ (State N ν)) :
    HasSum (fun i =>
        ‖ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β) (b i)‖ ^ 2)
      (∫ X, ∫ Y, Real.exp (-(2 * β) * WilsonGibbs.wilsonGibbsAction
        (WilsonPlaquetteGraph.torusPlaquettes 4 4) (glue ν X Y)) ∂halfMeasure N ν
        ∂halfMeasure N ν) := by
  simpa only [norm_kernelCMComplex_sq] using
    ContinuousKernelHilbertSchmidt.hasSum_norm_sq_kernelOperator_eq_integral_kernel _ b
      (kernelCMComplex ν β)

/-- **The Hilbert–Schmidt sum of `WilsonTransferL2.transfer`**, at every `β ≥ 0`. -/
theorem hasSum_norm_sq_wilsonTransfer {β : ℝ} (hβ : 0 ≤ β) {ι : Type*}
    (b : HilbertBasis ι ℂ (State N ν)) :
    HasSum (fun i => ‖transfer (N := N) ν hβ (b i)‖ ^ 2)
      (∫ X, ∫ Y, Real.exp (-(2 * β) * WilsonGibbs.wilsonGibbsAction
        (WilsonPlaquetteGraph.torusPlaquettes 4 4) (glue ν X Y)) ∂halfMeasure N ν
        ∂halfMeasure N ν) := by
  rw [transfer_eq_kernelOperator]
  exact hasSum_norm_sq_wilsonKernelOperator ν β b

end WilsonGram

/-! ## Controls -/

section TemporalControls

open WilsonConfiguration LatticeRectangle WilsonTemporalTransfer WilsonTemporalGroundState

variable (N ds L : ℕ) [NeZero L]

/-- **Zero coupling, temporal operator: the complex ground state is `unitState`.** At `β = 0`,
`‖temporalTransfer‖ = 1`, `temporalTransfer` fixes `unitState`, and every unit, a.e. positive
real `v` whose complexification is an eigenvector for `‖temporalTransfer‖` has
`ι v = unitState`. Together with `temporalTransfer_complexGroundState` at `β = 0`, the complex
ground state there is `unitState`. -/
theorem temporalTransfer_zero_complexGroundState :
    ‖temporalTransfer N ds L (le_refl (0 : ℝ))‖ = 1 ∧
      temporalTransfer N ds L (le_refl (0 : ℝ)) (unitState N ds L) = unitState N ds L ∧
      ∀ v : RealSliceState N ds L, ‖v‖ = 1 → (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v U) →
        temporalTransfer N ds L (le_refl (0 : ℝ)) (ofRealL2 _ v) =
          (‖temporalTransfer N ds L (le_refl (0 : ℝ))‖ : ℂ) • ofRealL2 _ v →
        ofRealL2 _ v = unitState N ds L := by
  have hnorm := norm_temporalTransfer_zero N ds L
  have hfix : temporalTransfer N ds L (le_refl (0 : ℝ)) (unitState N ds L) = unitState N ds L := by
    rw [temporalTransfer_zero_eq_rankOne, InnerProductSpace.rankOne_apply,
      inner_self_eq_norm_sq_to_K, norm_unitState]
    simp
  have hone : ofRealL2 (configMeasure N (Edge ds L)) (realOne N ds L) = unitState N ds L :=
    ofRealL2_const_one
  have honepos : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < realOne N ds L U := by
    filter_upwards [realOne_ae_eq N ds L] with U hU
    rw [hU]
    norm_num
  refine ⟨hnorm, hfix, fun v hv1 hvpos hv => ?_⟩
  obtain ⟨v₀, h01, -, h0pos, hsimple, -⟩ := temporalSlice_groundState N ds L 0
  rw [← hone, eq_of_complex_topEigen (temporalTransfer_isComplexificationOf N ds L le_rfl)
    ⟨v₀, h01, h0pos, hsimple⟩ (norm_realOne N ds L) honepos
    (by rw [hone, hfix, hnorm]; simp) hv1 hvpos hv]

/-- **Negative control: positivity is load-bearing in the zero-coupling uniqueness.** Without the
hypothesis `v > 0` a.e., the uniqueness clause of `temporalTransfer_zero_complexGroundState`
is false: `v = -realOne` is a unit real vector with `ι v = -unitState` an eigenvector of
`temporalTransfer` for its norm, and `-unitState ≠ unitState`. -/
theorem temporalTransfer_zero_uniqueness_needs_positivity :
    ¬ ∀ v : RealSliceState N ds L, ‖v‖ = 1 →
        temporalTransfer N ds L (le_refl (0 : ℝ)) (ofRealL2 _ v) =
          (‖temporalTransfer N ds L (le_refl (0 : ℝ))‖ : ℂ) • ofRealL2 _ v →
        ofRealL2 _ v = unitState N ds L := by
  intro hall
  obtain ⟨hnorm, hfix, -⟩ := temporalTransfer_zero_complexGroundState N ds L
  have hone : ofRealL2 (configMeasure N (Edge ds L)) (realOne N ds L) = unitState N ds L :=
    ofRealL2_const_one
  have h := hall (-realOne N ds L) (by rw [norm_neg, norm_realOne])
    (by rw [map_neg, hone, map_neg, hfix, hnorm]; simp)
  rw [map_neg, hone] at h
  have h2 : (2 : ℂ) • unitState N ds L = 0 := by
    rw [two_smul]
    nth_rewrite 1 [← h]
    exact neg_add_cancel _
  rcases smul_eq_zero.1 h2 with h2 | h2
  · norm_num at h2
  · have h3 := norm_unitState N ds L
    rw [h2, norm_zero] at h3
    exact zero_ne_one h3

/-- **Zero coupling, temporal operator: Hilbert–Schmidt sum `1 = ‖Tc‖²`**, for every Hilbert
basis (the operator is the rank-one projection onto constants). -/
theorem hasSum_norm_sq_temporalTransfer_zero {ι : Type*} (b : HilbertBasis ι ℂ (State N ds L)) :
    HasSum (fun i => ‖temporalTransfer N ds L (le_refl (0 : ℝ)) (b i)‖ ^ 2) 1 ∧
      ‖temporalTransfer N ds L (le_refl (0 : ℝ))‖ ^ 2 = 1 := by
  refine ⟨?_, by rw [norm_temporalTransfer_zero, one_pow]⟩
  simpa [temporalKernel_zero] using
    hasSum_norm_sq_temporalTransfer N ds L (le_refl (0 : ℝ)) b

/-- **Negative control: complex top eigenvectors need not be real multiples of `ι v₀`.** For
every `β ≥ 0` there is a unit, a.e. positive real top eigenvector `v₀` of the real slice
operator such that `i • ι v₀` is an eigenvector of `temporalTransfer` for `‖temporalTransfer‖`
and is not a real multiple of `ι v₀` (`RealComplexL2.Controls.I_smul_topEigenvector`). So the
complex multiples in the simplicity clause of `temporalTransfer_complexGroundState` are
needed; the naive variant with real multiples is false. -/
theorem temporalTransfer_I_smul_groundState {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      temporalTransfer N ds L hβ (Complex.I • ofRealL2 _ v₀) =
        (‖temporalTransfer N ds L hβ‖ : ℂ) • (Complex.I • ofRealL2 _ v₀) ∧
      ¬ ∃ c : ℝ, Complex.I • ofRealL2 _ v₀ = (c : ℂ) • ofRealL2 _ v₀ := by
  obtain ⟨v₀, h1, hv, hpos, -⟩ := temporalSlice_groundState N ds L β
  have hv0 : v₀ ≠ 0 := by
    rintro rfl
    rw [norm_zero] at h1
    exact zero_ne_one h1
  obtain ⟨hI, hnot⟩ := RealComplexL2.Controls.I_smul_topEigenvector
    (temporalTransfer_isComplexificationOf N ds L hβ) hv hv0
  exact ⟨v₀, h1, hpos, hI, hnot⟩

/-- **Negative control, refuted for every candidate: no real vector spans the complex top
eigenspace over `ℝ`.** For every `β ≥ 0` and EVERY real `v₀`, it is false that every eigenvector
of `temporalTransfer` for its norm is a real multiple of `ι v₀`: for the Jentzsch vector `u`,
`i • ι u` is such an eigenvector, and its imaginary part `u ≠ 0` is not the imaginary part `0`
of any real multiple of `ι v₀`. This is the naive "real multiples" variant of the simplicity
clause of `temporalTransfer_complexGroundState`, refuted with `v₀` universally quantified. -/
theorem temporalTransfer_not_realSimplicity {β : ℝ} (hβ : 0 ≤ β) :
    ¬ ∃ v₀ : RealSliceState N ds L, ∀ w : State N ds L,
      temporalTransfer N ds L hβ w = (‖temporalTransfer N ds L hβ‖ : ℂ) • w →
        ∃ c : ℝ, w = (c : ℂ) • ofRealL2 _ v₀ := by
  rintro ⟨v₀, hall⟩
  obtain ⟨u, h1, hu, -⟩ := temporalSlice_groundState N ds L β
  have hu0 : u ≠ 0 := by
    rintro rfl
    rw [norm_zero] at h1
    exact zero_ne_one h1
  obtain ⟨hI, -⟩ := RealComplexL2.Controls.I_smul_topEigenvector
    (temporalTransfer_isComplexificationOf N ds L hβ) hu hu0
  obtain ⟨c, hc⟩ := hall _ hI
  have him := congrArg (imL2 (configMeasure N (Edge ds L))) hc
  rw [imL2_I_smul_ofRealL2, imL2_ofReal_smul, imL2_ofRealL2, smul_zero] at him
  exact hu0 him

/-- **Negative control: the complex gap bound needs the orthogonality restriction.** For every
`β ≥ 0`, no `δ < ‖temporalTransfer‖` bounds `‖temporalTransfer w‖ ≤ δ ‖w‖` on the whole space
(`RealComplexL2.Controls.uniformGap_needs_orthogonality`). -/
theorem temporalTransfer_not_uniformBound {β : ℝ} (hβ : 0 ≤ β) :
    ¬ ∃ δ : ℝ, δ < ‖temporalTransfer N ds L hβ‖ ∧
      ∀ w : State N ds L, ‖temporalTransfer N ds L hβ w‖ ≤ δ * ‖w‖ := by
  rintro ⟨δ, hδ, hall⟩
  obtain ⟨v₀, h1, hv, -⟩ := temporalSlice_groundState N ds L β
  have hv0 : v₀ ≠ 0 := by
    rintro rfl
    rw [norm_zero] at h1
    exact zero_ne_one h1
  exact RealComplexL2.Controls.uniformGap_needs_orthogonality
    (temporalTransfer_isComplexificationOf N ds L hβ) hv hv0 hδ hall

/-- **Negative control: the complex `n`-step decay needs the orthogonality restriction.** For
every `β ≥ 0`, no `δ < ‖temporalTransfer‖` bounds `‖Tcⁿ w‖ ≤ δⁿ ‖w‖` for every `n` and EVERY `w`:
its `n = 1` case is refuted by `temporalTransfer_not_uniformBound`. So the hypothesis
`⟪ι v₀, w⟫_ℂ = 0` in `temporalTransfer_pow_decay` does work. -/
theorem temporalTransfer_not_powBound {β : ℝ} (hβ : 0 ≤ β) :
    ¬ ∃ δ : ℝ, δ < ‖temporalTransfer N ds L hβ‖ ∧
      ∀ (n : ℕ) (w : State N ds L), ‖(temporalTransfer N ds L hβ ^ n) w‖ ≤ δ ^ n * ‖w‖ := by
  rintro ⟨δ, hδ, hall⟩
  exact temporalTransfer_not_uniformBound N ds L hβ ⟨δ, hδ, fun w => by simpa using hall 1 w⟩

/-- **The complex gap clause has content** (`SU(2)`, `ds ≠ 0`, every `L ≠ 0`, every `β ≥ 0`).
There is a unit, a.e. positive real `v₀` with `ι v₀` an eigenvector of `temporalTransfer` for its
norm, and a nonzero complex `w ⊥ ι v₀` with `‖Tc w‖ < ‖Tc‖ ‖w‖`, so the bound on `(ι v₀)ᗮ` in
`temporalTransfer_complexGroundState` is not satisfied vacuously by `(ι v₀)ᗮ = {0}`. -/
theorem temporalTransfer_complexGap_nonvacuous (ds L : ℕ) [NeZero L] [NeZero ds] {β : ℝ}
    (hβ : 0 ≤ β) :
    ∃ v₀ : RealSliceState 2 ds L, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂configMeasure 2 (Edge ds L), 0 < v₀ U) ∧
      temporalTransfer 2 ds L hβ (ofRealL2 _ v₀) =
        (‖temporalTransfer 2 ds L hβ‖ : ℂ) • ofRealL2 _ v₀ ∧
      ∃ w : State 2 ds L, w ≠ 0 ∧ ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 ∧
        ‖temporalTransfer 2 ds L hβ w‖ < ‖temporalTransfer 2 ds L hβ‖ * ‖w‖ := by
  obtain ⟨v₀, h1, hpos, -, -, heig, -, δ, -, hδ, hgap⟩ :=
    temporalTransfer_complexGroundState 2 ds L hβ
  obtain ⟨w, hw0, horth⟩ := exists_ne_zero_inner_eq_zero ds L v₀
  obtain ⟨hw0', horth'⟩ := ofRealL2_orthogonal hw0 horth
  exact ⟨v₀, h1, hpos, heig, _, hw0', horth',
    (hgap _ horth').trans_lt (mul_lt_mul_of_pos_right hδ (norm_pos_iff.mpr hw0'))⟩

/-- **Negative control: the bridge pairs the two operators at the same coupling.** For `SU(2)`,
`ds ≠ 0` and `β > 0`, `temporalTransfer` at `β` is NOT the complexification of the real slice
operator at `β = 0`: a complexification determines its real operator (`ι` is injective), and
`realTemporalTransfer_ne_zeroCoupling` separates the two real operators. So
`temporalTransfer_isComplexificationOf` is not satisfied by an unrelated real operator. -/
theorem temporalTransfer_not_isComplexificationOf_zeroCoupling (ds L : ℕ) [NeZero L] [NeZero ds]
    {β : ℝ} (hβ : 0 < β) :
    ¬ IsComplexificationOf (temporalTransfer 2 ds L hβ.le) (realTemporalTransfer 2 ds L 0) := by
  intro h0
  apply realTemporalTransfer_ne_zeroCoupling ds L hβ
  have h := temporalTransfer_isComplexificationOf 2 ds L hβ.le
  ext1 u
  apply ofRealL2_injective
  rw [← h u, ← h0 u]

end TemporalControls

section WilsonControls

open WilsonLinkHaar WilsonTransferL2

variable {N : ℕ} (ν : Fin 4)

/-- **Zero coupling, Wilson Gram operator: the complex ground state is `unitState`.** At
`β = 0`, `‖transfer‖ = 1`, `transfer` fixes `unitState`, and every unit, a.e. positive real `v`
whose complexification is an eigenvector of `transfer` for its norm has `ι v = unitState`.
Together with `wilsonGram_complexGroundState` at `β = 0`, the complex ground state there is
`unitState`. -/
theorem wilsonTransfer_zero_complexGroundState :
    ‖transfer (N := N) ν (le_refl (0 : ℝ))‖ = 1 ∧
      transfer (N := N) ν (le_refl (0 : ℝ)) (unitState ν) = unitState ν ∧
      ∀ v : Lp ℝ 2 (halfMeasure N ν), ‖v‖ = 1 → (∀ᵐ X ∂halfMeasure N ν, 0 < v X) →
        transfer (N := N) ν (le_refl (0 : ℝ)) (ofRealL2 _ v) =
          (‖transfer (N := N) ν (le_refl (0 : ℝ))‖ : ℂ) • ofRealL2 _ v →
        ofRealL2 _ v = unitState ν := by
  have hnorm := norm_transfer_zero (N := N) ν
  have hfix : transfer (N := N) ν (le_refl (0 : ℝ)) (unitState ν) = unitState ν := by
    rw [transfer_zero_eq_rankOne, InnerProductSpace.rankOne_apply, inner_self_eq_norm_sq_to_K,
      norm_unitState]
    simp
  have hone : ofRealL2 (halfMeasure N ν) (WilsonTransferL2Real.realOne ν) = unitState ν :=
    ofRealL2_const_one
  have honepos : ∀ᵐ X ∂halfMeasure N ν, 0 < WilsonTransferL2Real.realOne (N := N) ν X := by
    filter_upwards [WilsonTransferL2Real.realOne_ae_eq (N := N) ν] with X hX
    rw [hX]
    norm_num
  refine ⟨hnorm, hfix, fun v hv1 hvpos hv => ?_⟩
  obtain ⟨v₀, h01, -, h0pos, hsimple, -⟩ :=
    Constructive.KernelTransferJentzsch.realKernelOperator_groundState (N := N) ν 0
  rw [← hone, eq_of_complex_topEigen (wilsonTransfer_isComplexificationOf ν le_rfl)
    ⟨v₀, h01, h0pos, hsimple⟩ (WilsonTransferL2Real.norm_realOne ν) honepos
    (by rw [hone, hfix, hnorm]; simp) hv1 hvpos hv]

/-- **Zero coupling, Wilson Gram operator: Hilbert–Schmidt sum `1`**, for every Hilbert basis.
It equals `‖transfer‖²` and the square of the attained norm bound
`(μ(X) · ‖K₀‖∞)` of `WilsonTransferL2.norm_transfer_zero_eq_bound`. -/
theorem hasSum_norm_sq_wilsonTransfer_zero {ι : Type*} (b : HilbertBasis ι ℂ (State N ν)) :
    HasSum (fun i => ‖transfer (N := N) ν (le_refl (0 : ℝ)) (b i)‖ ^ 2) 1 ∧
      ‖transfer (N := N) ν (le_refl (0 : ℝ))‖ ^ 2 = 1 ∧
      ((halfMeasure N ν).real Set.univ * ‖kernelCMComplex (N := N) ν 0‖) ^ 2 = 1 := by
  refine ⟨?_, by rw [norm_transfer_zero, one_pow],
    by rw [← norm_transfer_zero_eq_bound, norm_transfer_zero, one_pow]⟩
  simpa using hasSum_norm_sq_wilsonTransfer (N := N) ν (le_refl (0 : ℝ)) b

end WilsonControls

/-! ## Checks, concrete instances and kernel guards -/

open WilsonConfiguration LatticeRectangle WilsonTemporalTransfer WilsonTemporalGroundState in
/-- `SU(2)` on the periodic `4 × 4 × 4` spatial torus at `β = 1`: the complex slice operator has a
ground state `ι v₀` with `v₀ > 0` and a gap clause with content (a nonzero `w ⊥ ι v₀` that is
strictly damped). -/
example : ∃ v₀ : RealSliceState 2 3 4, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂configMeasure 2 (Edge 3 4), 0 < v₀ U) ∧
    temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num) (ofRealL2 _ v₀) =
      (‖temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num)‖ : ℂ) • ofRealL2 _ v₀ ∧
    ∃ w : State 2 3 4, w ≠ 0 ∧ ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 ∧
      ‖temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num) w‖ <
        ‖temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num)‖ * ‖w‖ :=
  temporalTransfer_complexGap_nonvacuous 3 4 (by norm_num)

open WilsonConfiguration LatticeRectangle WilsonTemporalTransfer WilsonTemporalGroundState in
/-- The every-`β` complex slice kernel operator at negative coupling `β = -1`, where
`WilsonTemporalTransfer.temporalTransfer` is not defined and no quadratic-form positivity is
proved: the ground-state clause and the gap. -/
example : ∃ v₀ : RealSliceState 2 3 4, ‖v₀‖ = 1 ∧ ∃ δ : ℝ, δ <
    ‖ContinuousKernelCompact.kernelOperator (configMeasure 2 (Edge 3 4))
      (temporalKernelCMComplex (-1))‖ ∧
    ∀ w : State 2 3 4, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
      ‖ContinuousKernelCompact.kernelOperator (configMeasure 2 (Edge 3 4))
        (temporalKernelCMComplex (-1)) w‖ ≤ δ * ‖w‖ := by
  obtain ⟨v₀, h1, -, -, -, -, -, δ, -, hδ, hgap⟩ := temporalKernelOperator_complexGroundState 2 3 4 (-1)
  exact ⟨v₀, h1, δ, hδ, hgap⟩

open WilsonConfiguration LatticeRectangle WilsonTemporalTransfer WilsonTemporalGroundState in
/-- Zero coupling: the existence statement and the uniqueness control combine to `ι v₀ =
unitState` (`SU(2)`, `4 × 4 × 4`). -/
example : ∃ v₀ : RealSliceState 2 3 4, ofRealL2 _ v₀ = unitState 2 3 4 ∧ ∃ δ : ℝ, 0 ≤ δ ∧
    δ < ‖temporalTransfer 2 3 4 (le_refl (0 : ℝ))‖ ∧
    ∀ w : State 2 3 4, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
      ‖temporalTransfer 2 3 4 (le_refl (0 : ℝ)) w‖ ≤ δ * ‖w‖ := by
  obtain ⟨v₀, h1, hpos, -, -, heig, -, δ, hδ0, hδ, hgap⟩ :=
    temporalTransfer_complexGroundState 2 3 4 (le_refl (0 : ℝ))
  exact ⟨v₀, (temporalTransfer_zero_complexGroundState 2 3 4).2.2 v₀ h1 hpos heig, δ, hδ0, hδ,
    hgap⟩

open WilsonLinkHaar WilsonTransferL2 in
/-- The Wilson Gram operator for `SU(2)` at `β = 1`: complex ground state with a gap. -/
example : ∃ v₀ : Lp ℝ 2 (halfMeasure 2 (0 : Fin 4)), ‖v₀‖ = 1 ∧
    (∀ᵐ X ∂halfMeasure 2 (0 : Fin 4), 0 < v₀ X) ∧ ∃ δ : ℝ, δ <
      ‖transfer (N := 2) (0 : Fin 4) (show (0 : ℝ) ≤ 1 by norm_num)‖ ∧
    ∀ w : State 2 (0 : Fin 4), ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
      ‖transfer (N := 2) (0 : Fin 4) (show (0 : ℝ) ≤ 1 by norm_num) w‖ ≤ δ * ‖w‖ := by
  obtain ⟨v₀, h1, hpos, -, -, -, -, δ, -, hδ, hgap⟩ :=
    wilsonGram_complexGroundState (N := 2) (0 : Fin 4) (show (0 : ℝ) ≤ 1 by norm_num)
  exact ⟨v₀, h1, hpos, δ, hδ, hgap⟩

open WilsonLinkHaar WilsonTransferL2 in
/-- The Wilson Gram operator for `SU(2)` at `β = 1` is Hilbert–Schmidt, and its square is
trace class. -/
example : IsHilbertSchmidt (transfer (N := 2) (0 : Fin 4) (show (0 : ℝ) ≤ 1 by norm_num)) ∧
    IsTraceClass ((transfer (N := 2) (0 : Fin 4) (show (0 : ℝ) ≤ 1 by norm_num)).comp
      (transfer (N := 2) (0 : Fin 4) (show (0 : ℝ) ≤ 1 by norm_num))) :=
  ⟨wilsonTransfer_isHilbertSchmidt (0 : Fin 4) _, wilsonTransfer_comp_self_isTraceClass (0 : Fin 4) _⟩

open Constructive.TransferMatrixL2 WilsonConfiguration in
/-- The slice transfer operator of `SU(2)` with three links and the kinetic Wilson action at
`β = 1`: complex ground state with a gap, and Hilbert–Schmidt. -/
example : (∃ v₀ : Constructive.KernelTransferJentzsch.RealSliceState (suHaar 2) 3, ‖v₀‖ = 1 ∧
      ∃ δ : ℝ, δ < ‖transferL2 (suHaar 2) 1 (wilsonKineticAction 2 3)
        (continuous_wilsonKineticAction 2 3)‖ ∧
      ∀ w : SliceState (suHaar 2) 3, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
        ‖transferL2 (suHaar 2) 1 (wilsonKineticAction 2 3)
          (continuous_wilsonKineticAction 2 3) w‖ ≤ δ * ‖w‖) ∧
    IsHilbertSchmidt (transferL2 (suHaar 2) 1 (wilsonKineticAction 2 3)
      (continuous_wilsonKineticAction 2 3)) := by
  refine ⟨?_, transferL2_isHilbertSchmidt _ _ _⟩
  obtain ⟨v₀, h1, -, -, -, -, -, δ, -, hδ, hgap⟩ :=
    transferL2_complexGroundState (μ := suHaar 2) 1 (wilsonKineticAction 2 3)
      (continuous_wilsonKineticAction 2 3) (wilsonKineticAction_symm 2 3)
  exact ⟨v₀, h1, δ, hδ, hgap⟩

#check @temporalTransfer_isComplexificationOf
#check @temporalTransfer_complexGroundState
#check @transferL2_complexGroundState
#check @wilsonGram_complexGroundState
#check @realTemporalTransfer_pow_decay
#check @hasSum_norm_sq_wilsonTransfer

assert_pure_kernel temporalKernelOperator_isComplexificationOf
assert_pure_kernel temporalTransfer_isComplexificationOf
assert_pure_kernel temporalKernelOperator_complexGroundState
assert_pure_kernel temporalTransfer_complexGroundState
assert_pure_kernel realTemporalTransfer_pow_decay
assert_pure_kernel realTemporalTransfer_normalizedPow_tendsto
assert_pure_kernel temporalTransfer_pow_decay
assert_pure_kernel temporalKernelOperator_isHilbertSchmidt
assert_pure_kernel temporalTransfer_isHilbertSchmidt
assert_pure_kernel temporalTransfer_comp_self_isTraceClass
assert_pure_kernel hasSum_norm_sq_temporalKernelOperator
assert_pure_kernel hasSum_norm_sq_temporalTransfer
assert_pure_kernel transferL2_isComplexificationOf
assert_pure_kernel transferL2_complexGroundState
assert_pure_kernel realTransferL2_pow_decay
assert_pure_kernel realTransferL2_normalizedPow_tendsto
assert_pure_kernel transferL2_pow_decay
assert_pure_kernel transferL2_isHilbertSchmidt
assert_pure_kernel transferL2_comp_self_isTraceClass
assert_pure_kernel hasSum_norm_sq_transferL2
assert_pure_kernel wilsonKernelOperator_isComplexificationOf
assert_pure_kernel wilsonTransfer_isComplexificationOf
assert_pure_kernel wilsonKernelOperator_complexGroundState
assert_pure_kernel wilsonGram_complexGroundState
assert_pure_kernel realKernelOperator_pow_decay
assert_pure_kernel realKernelOperator_normalizedPow_tendsto
assert_pure_kernel wilsonTransfer_pow_decay
assert_pure_kernel wilsonKernelOperator_isHilbertSchmidt
assert_pure_kernel wilsonTransfer_isHilbertSchmidt
assert_pure_kernel wilsonTransfer_comp_self_isTraceClass
assert_pure_kernel hasSum_norm_sq_wilsonKernelOperator
assert_pure_kernel hasSum_norm_sq_wilsonTransfer
assert_pure_kernel temporalTransfer_zero_complexGroundState
assert_pure_kernel temporalTransfer_zero_uniqueness_needs_positivity
assert_pure_kernel hasSum_norm_sq_temporalTransfer_zero
assert_pure_kernel temporalTransfer_I_smul_groundState
assert_pure_kernel temporalTransfer_not_realSimplicity
assert_pure_kernel temporalTransfer_not_uniformBound
assert_pure_kernel temporalTransfer_not_powBound
assert_pure_kernel temporalTransfer_complexGap_nonvacuous
assert_pure_kernel temporalTransfer_not_isComplexificationOf_zeroCoupling
assert_pure_kernel wilsonTransfer_zero_complexGroundState
assert_pure_kernel hasSum_norm_sq_wilsonTransfer_zero

end PhysProof.WilsonTransferComplexGroundStates
