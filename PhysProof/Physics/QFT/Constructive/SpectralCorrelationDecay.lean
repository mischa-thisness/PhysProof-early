import PhysProof.Physics.QFT.Constructive.WickRotation
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-!
# Two-state spectral correlations and zero-energy subtraction

The bounded Borel calculus gives an exponential estimate for matrix
elements of the spectral Laplace operator on a gapped spectral band. Its diagonal
matrix elements equal the existing `spectralLaplaceB` (`correlation_diag`).

Nonnegative spectral support and an empty interval `(0, Δ)` identify the
complement of the zero-energy projection with the band `[Δ, ∞)`. Subtracting
the zero-energy contribution therefore gives a decaying two-state correlation.
Calling this a vacuum subtraction requires the separately stated identification
of the zero-energy projection with the vacuum line. No OS reconstruction,
pointwise Schwinger kernel, or Yang--Mills mass-gap construction is asserted.
In the general theorems the PVM `E` is arbitrary (`correlation_diag_eq_schwingerTwoPointB`
takes it from a given `WightmanTheory`), and nonnegative spectral support and the empty
interval `(0, Δ)` are hypotheses on it. For the PVM of a `WightmanTheory` on a nontrivial
space, nonnegative spectral support is the imported theorem
`WightmanTheory.spectralMeasureH_vanishes_below_zero`; the empty interval `(0, Δ)` is not
derived for it. The only PVM constructed in this file is the two-level model `TwoLevel.pvm`
below, which is not a lattice model, and it is the only PVM for which this file proves both
conditions (the gap with `Δ = 1`). No lattice or Wilson transfer operator is identified with
`laplaceOp`, and neither condition is derived for any lattice operator.
-/

/- PLAIN
Think of a signal split into a stationary background and channels that fade at
known rates. A lower limit on every remaining channel's fading rate controls
the overlap measured between any two signals. Removing the stationary channel
is essential: the two-level example keeps a unit background forever while its
other channel fades exponentially.
confidence: 85
breaks: The signal is a complex Hilbert-space vector, and the fading parameter
is Euclidean time. This proves a spectral matrix-element estimate, not a
pointwise field correlation or the existence of a physical mass gap.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.SpectralCorrelationDecay

open MeasureTheory Set
open BorelPVM
open ProjectionValuedMeasure (laplaceKernelC laplaceKernelC_continuous
  laplaceKernelC_uniformContinuous)

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The bounded spectral Laplace operator. The clamp below zero is irrelevant
on nonnegative spectra and keeps the symbol globally bounded. -/
def laplaceOp (E : BorelPVM H) (τ : ℝ) (hτ : 0 ≤ τ) : H →L[ℂ] H :=
  offDiagOpB E (laplaceKernelC τ) (laplaceKernelC_continuous τ).measurable
    (norm_laplaceKernelC_le_one hτ)

/-- The two-state matrix element of the same spectral Laplace operator used by
the earlier diagonal Schwinger form. Mathlib's inner product is linear in the
right argument. -/
def correlation (E : BorelPVM H) (u v : H) (τ : ℝ) (hτ : 0 ≤ τ) : ℂ :=
  inner ℂ u (laplaceOp E τ hτ v)

theorem correlation_diag (E : BorelPVM H) (v : H) (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation E v v τ hτ = spectralLaplaceB E v τ := by
  unfold correlation laplaceOp spectralLaplaceB
  rw [dif_pos hτ, integralBoundedB_eq_offDiagOpB]

/-- The diagonal of this two-state form is exactly the existing Wightman
spectral Schwinger form, using the very same Borel spectral measure. This is
an API identification, not an OS reconstruction or a pointwise kernel claim. -/
theorem correlation_diag_eq_schwingerTwoPointB {FieldIndex : Type*}
    [DecidableEq FieldIndex] [Fintype FieldIndex] (qft : WightmanTheory FieldIndex H)
    (v : H) (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation qft.spectralMeasureH.pvm v v τ hτ = schwingerTwoPointB qft v τ :=
  correlation_diag qft.spectralMeasureH.pvm v τ hτ

/-- Restricting the Laplace symbol to energies at least `Δ` supplies the bound
`exp (-Δ * τ)`, attained at `x = Δ` when `Δ ≥ 0`. This does not assume the desired
correlation estimate. -/
theorem restricted_symbol_bound {τ Δ : ℝ} (hτ : 0 ≤ τ) (x : ℝ) :
    ‖(Ici Δ).indicator (fun _ => (1 : ℂ)) x * laplaceKernelC τ x‖ ≤
      Real.exp (-Δ * τ) := by
  by_cases hx : x ∈ Ici Δ
  · rw [indicator_of_mem hx, one_mul]
    simp only [laplaceKernelC, Complex.norm_real, Real.norm_eq_abs, Real.abs_exp]
    apply Real.exp_le_exp.mpr
    have hm : Δ ≤ max x 0 := hx.trans (le_max_left _ _)
    nlinarith
  · rw [indicator_of_notMem hx, zero_mul, norm_zero]
    exact (Real.exp_pos _).le

/-- The vector estimate is stronger than the diagonal estimate: one right
state in the gapped band is enough. -/
theorem norm_laplaceOp_le_of_gapped (E : BorelPVM H) {τ Δ : ℝ} (hτ : 0 ≤ τ)
    {v : H} (hv : (E.proj (Ici Δ) measurableSet_Ici).toClm v = v) :
    ‖laplaceOp E τ hτ v‖ ≤ Real.exp (-Δ * τ) * ‖v‖ := by
  let g : ℝ → ℂ := fun x => (Ici Δ).indicator (fun _ => (1 : ℂ)) x * laplaceKernelC τ x
  have hm : Measurable g :=
    (measurable_const.indicator measurableSet_Ici).mul (laplaceKernelC_continuous τ).measurable
  have hb : ∀ x, ‖g x‖ ≤ 1 := by
    intro x
    by_cases hx : x ∈ Ici Δ
    · simpa only [g, indicator_of_mem hx, one_mul] using norm_laplaceKernelC_le_one hτ x
    · simp [g, indicator_of_notMem hx]
  have he := offDiagOpB_proj_right_of E (laplaceKernelC τ)
    (laplaceKernelC_continuous τ).measurable (norm_laplaceKernelC_le_one hτ)
    measurableSet_Ici hm hb
  have hv' : laplaceOp E τ hτ v = offDiagOpB E g hm hb v := by
    have h := congrArg (fun T : H →L[ℂ] H => T v) he
    simpa only [ContinuousLinearMap.comp_apply, hv, laplaceOp] using h
  rw [hv', offDiagOpB_bound_irrel E g hm hm hb (restricted_symbol_bound hτ)]
  exact norm_offDiagOpB_apply_le_sharp E g hm (restricted_symbol_bound hτ) v

/-- Off-diagonal spectral bound by `exp (-Δ * τ)`, with no spectral hypothesis on the left
state. The right state is explicitly supported at energies at least `Δ`; no sign of `Δ` is
assumed, so this is decay in `τ` only when `0 < Δ`. For `Δ = 1` the two-level model attains
the bound (`TwoLevel.correlation_excited` with `TwoLevel.excited_norm`). -/
theorem norm_correlation_le_of_gapped (E : BorelPVM H) {τ Δ : ℝ} (hτ : 0 ≤ τ)
    (u : H) {v : H} (hv : (E.proj (Ici Δ) measurableSet_Ici).toClm v = v) :
    ‖correlation E u v τ hτ‖ ≤ Real.exp (-Δ * τ) * ‖u‖ * ‖v‖ := by
  calc
    ‖correlation E u v τ hτ‖ ≤ ‖u‖ * ‖laplaceOp E τ hτ v‖ := norm_inner_le_norm _ _
    _ ≤ ‖u‖ * (Real.exp (-Δ * τ) * ‖v‖) :=
      mul_le_mul_of_nonneg_left (norm_laplaceOp_le_of_gapped E hτ hv) (norm_nonneg _)
    _ = _ := by ring

/-- Projection onto all zero-energy states; no one-dimensional vacuum claim
is built into this definition. -/
def zeroProjection (E : BorelPVM H) : H →L[ℂ] H :=
  (E.proj {0} (measurableSet_singleton 0)).toClm

/-- Remove the entire zero-energy spectral component of a state. -/
def centered (E : BorelPVM H) (v : H) : H := v - zeroProjection E v

/-- Below a positive gap, nonnegative spectral support leaves only energy zero. -/
theorem proj_below_gap (E : BorelPVM H) {Δ : ℝ} (hΔ : 0 < Δ)
    (hneg : E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero)
    (hgap : E.proj (Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero) (v : H) :
    (E.proj (Iio Δ) measurableSet_Iio).toClm v = zeroProjection E v := by
  have hs : Iio Δ = (Iio 0 ∪ ({0} : Set ℝ)) ∪ Ioo 0 Δ := by
    ext x
    simp only [mem_Iio, mem_union, mem_singleton_iff, mem_Ioo]
    constructor <;> intro h
    · rcases lt_trichotomy x 0 with hx | hx | hx
      · exact Or.inl (Or.inl hx)
      · exact Or.inl (Or.inr hx)
      · exact Or.inr ⟨hx, h⟩
    · rcases h with (h | h) | h
      · exact h.trans hΔ
      · simpa [h] using hΔ
      · exact h.2
  have hd0 : Disjoint (Iio (0 : ℝ)) {0} := by
    simp only [Set.disjoint_singleton_right, mem_Iio, lt_self_iff_false, not_false_eq_true]
  have hd : Disjoint (Iio 0 ∪ ({0} : Set ℝ)) (Ioo 0 Δ) := by
    rw [Set.disjoint_left]
    intro x hx hy
    rcases hx with hx | hx
    · exact (not_lt_of_ge hy.1.le) hx
    · have hx0 : x = 0 := hx
      simpa [hx0] using hy.1
  rw [E.proj_congr hs measurableSet_Iio
    ((measurableSet_Iio.union (measurableSet_singleton 0)).union measurableSet_Ioo)]
  rw [E.proj_pair_add (measurableSet_Iio.union (measurableSet_singleton 0))
    measurableSet_Ioo hd, E.proj_pair_add measurableSet_Iio (measurableSet_singleton 0) hd0,
    hneg, hgap]
  simp [OrthogonalProjection.zero, zeroProjection]

/-- The positive-energy band is exactly the complement of zero energy under
the stated support and gap assumptions. -/
theorem proj_gap_eq_centered (E : BorelPVM H) {Δ : ℝ} (hΔ : 0 < Δ)
    (hneg : E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero)
    (hgap : E.proj (Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero) (v : H) :
    (E.proj (Ici Δ) measurableSet_Ici).toClm v = centered E v := by
  have h := E.proj_compl (S := Iio Δ) measurableSet_Iio v
  rw [E.proj_congr (Set.compl_Iio) _ measurableSet_Ici] at h
  rw [proj_below_gap E hΔ hneg hgap] at h
  exact h

/-- Zero-energy subtraction puts the state into the actual gapped spectral band. -/
theorem centered_supported (E : BorelPVM H) {Δ : ℝ} (hΔ : 0 < Δ)
    (hneg : E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero)
    (hgap : E.proj (Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero) (v : H) :
    (E.proj (Ici Δ) measurableSet_Ici).toClm (centered E v) = centered E v := by
  rw [← proj_gap_eq_centered E hΔ hneg hgap v]
  exact (E.proj (Ici Δ) measurableSet_Ici).apply_apply v

/-- The Laplace operator acts as identity on every zero-energy state. -/
theorem laplaceOp_zeroProjection (E : BorelPVM H) (τ : ℝ) (hτ : 0 ≤ τ) (v : H) :
    laplaceOp E τ hτ (zeroProjection E v) = zeroProjection E v := by
  let s : Set ℝ := {0}
  have hs : MeasurableSet s := measurableSet_singleton 0
  have hm := (indicatorB_one_measurable hs).mul (laplaceKernelC_continuous τ).measurable
  have heq : (fun x => s.indicator (fun _ => (1 : ℂ)) x * laplaceKernelC τ x) =
      fun x => s.indicator (fun _ => (1 : ℂ)) x := by
    funext x
    by_cases hx : x ∈ s
    · have hx0 : x = 0 := hx
      simp [hx0, laplaceKernelC]
    · simp [indicator_of_notMem hx]
  have hb : ∀ x, ‖s.indicator (fun _ => (1 : ℂ)) x * laplaceKernelC τ x‖ ≤ 1 := by
    intro x
    rw [congrFun heq x]
    exact indicatorB_one_bdd s x
  have h := offDiagOpB_proj_right_of E (laplaceKernelC τ)
    (laplaceKernelC_continuous τ).measurable (norm_laplaceKernelC_le_one hτ) hs hm hb
  rw [offDiagOpB_congr E heq hm hb (indicatorB_one_measurable hs)
    (indicatorB_one_bdd s), offDiagOpB_indicator E hs] at h
  exact congrArg (fun T : H →L[ℂ] H => T v) h

/-- Spectral zero energy commutes with the heat operator. -/
theorem zeroProjection_laplaceOp (E : BorelPVM H) (τ : ℝ) (hτ : 0 ≤ τ) (v : H) :
    zeroProjection E (laplaceOp E τ hτ v) = zeroProjection E v := by
  have h := offDiagOpB_commutes_proj E (laplaceKernelC τ)
    (laplaceKernelC_continuous τ).measurable (norm_laplaceKernelC_le_one hτ)
    (measurableSet_singleton 0)
  exact (congrArg (fun T : H →L[ℂ] H => T v) h).trans
    (laplaceOp_zeroProjection E τ hτ v)

theorem zeroProjection_centered (E : BorelPVM H) (v : H) :
    zeroProjection E (centered E v) = 0 := by
  simp only [centered, map_sub, zeroProjection, (E.proj {0} _).apply_apply, sub_self]

/-- Exact subtraction of the complete zero-energy contribution; this identity
needs neither nonnegative spectral support nor a positive gap. -/
theorem sub_zeroEnergy_eq_centered (E : BorelPVM H) (u v : H) (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation E u v τ hτ - inner ℂ u (zeroProjection E v) =
      correlation E (centered E u) (centered E v) τ hτ := by
  have hz : inner ℂ (zeroProjection E u) (laplaceOp E τ hτ (centered E v)) = 0 := by
    rw [zeroProjection, (E.proj {0} _).self_adjoint]
    change inner ℂ u (zeroProjection E (laplaceOp E τ hτ (centered E v))) = 0
    rw [zeroProjection_laplaceOp, zeroProjection_centered, inner_zero_right]
  calc
    _ = inner ℂ u (laplaceOp E τ hτ (centered E v)) := by
      simp only [centered, map_sub, laplaceOp_zeroProjection, inner_sub_right, correlation]
    _ = _ := by
      change _ = inner ℂ (u - zeroProjection E u) _
      rw [inner_sub_left, hz, sub_zero]

/-- Exponential decay after removing the entire zero-energy part, with a
prefactor using both centered states. The assumptions state spectral support
and an empty interval, not the desired correlation bound. -/
theorem norm_sub_zeroEnergy_le (E : BorelPVM H) {Δ τ : ℝ} (hΔ : 0 < Δ) (hτ : 0 ≤ τ)
    (hneg : E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero)
    (hgap : E.proj (Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero) (u v : H) :
    ‖correlation E u v τ hτ - inner ℂ u (zeroProjection E v)‖ ≤
      Real.exp (-Δ * τ) * ‖centered E u‖ * ‖centered E v‖ := by
  rw [sub_zeroEnergy_eq_centered]
  exact norm_correlation_le_of_gapped E hτ _ (centered_supported E hΔ hneg hgap v)

/-- The usual rank-one vacuum subtraction is available only after explicitly
identifying the zero-energy spectral projection with that vacuum line. -/
theorem norm_sub_vacuum_le (E : BorelPVM H) (Ω : H) (_hΩnorm : ‖Ω‖ = 1)
    (hΩ : ∀ v, zeroProjection E v = (inner ℂ Ω v) • Ω)
    {Δ τ : ℝ} (hΔ : 0 < Δ) (hτ : 0 ≤ τ)
    (hneg : E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero)
    (hgap : E.proj (Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero) (u v : H) :
    ‖correlation E u v τ hτ - inner ℂ u Ω * inner ℂ Ω v‖ ≤
      Real.exp (-Δ * τ) * ‖u - (inner ℂ Ω u) • Ω‖ * ‖v - (inner ℂ Ω v) • Ω‖ := by
  simpa only [centered, hΩ, inner_smul_right, mul_comm (inner ℂ Ω v)] using
    norm_sub_zeroEnergy_le E hΔ hτ hneg hgap u v

/-! ## Semigroup law, half-step factorization, and decay at natural-number multiples of a time step

In this section `T(τ)` abbreviates `laplaceOp E τ hτ`, the bounded Borel calculus of the
given `BorelPVM` `E` applied to the symbol `laplaceKernelC τ`, that is
`λ ↦ exp (-τ * max λ 0)`; the first two lemmas concern that symbol alone. The letter `T`
does not refer to a transfer matrix. The PVM `E` is an input, not a construction, and
nothing in this section identifies `laplaceOp` with a lattice or Wilson transfer
operator. -/

/-- At Euclidean time `τ = 0`, the clamped Laplace symbol is identically `1`. -/
theorem laplaceKernelC_zero : laplaceKernelC 0 = fun _ : ℝ => (1 : ℂ) := by
  funext x
  simp [laplaceKernelC]

/-- Exact multiplicative semigroup law for the clamped Laplace symbol on all of `ℝ`. -/
theorem laplaceKernelC_add (τ₁ τ₂ : ℝ) :
    (fun x : ℝ => laplaceKernelC τ₂ x * laplaceKernelC τ₁ x) =
      laplaceKernelC (τ₁ + τ₂) := by
  funext x
  simp only [laplaceKernelC, ← Complex.ofReal_mul, ← Real.exp_add]
  congr 2
  ring

/-- At Euclidean time `τ = 0`, the Borel-grade Laplace operator is the identity `1`. -/
theorem laplaceOp_zero (E : BorelPVM H) :
    laplaceOp E 0 (le_refl 0) = 1 := by
  unfold laplaceOp
  rw [offDiagOpB_congr E laplaceKernelC_zero
    (laplaceKernelC_continuous 0).measurable (norm_laplaceKernelC_le_one (le_refl 0))
    measurable_const (C₂ := 1) (fun _ => by simp)]
  exact offDiagOpB_one E measurable_const (fun _ => by simp)

/-- **Borel-Grade Laplace Semigroup Composition (`T(τ₁) ∘ T(τ₂) = T(τ₁ + τ₂)`):**
By multiplicativity of the bounded Borel functional calculus (`offDiagOpB_mul`), composing
two Laplace operators adds their Euclidean times. -/
theorem laplaceOp_add (E : BorelPVM H) {τ₁ τ₂ : ℝ} (hτ₁ : 0 ≤ τ₁) (hτ₂ : 0 ≤ τ₂) :
    (laplaceOp E τ₁ hτ₁).comp (laplaceOp E τ₂ hτ₂) =
      laplaceOp E (τ₁ + τ₂) (add_nonneg hτ₁ hτ₂) := by
  unfold laplaceOp
  have hmp : Measurable (fun x : ℝ => laplaceKernelC τ₂ x * laplaceKernelC τ₁ x) :=
    (laplaceKernelC_continuous τ₂).measurable.mul (laplaceKernelC_continuous τ₁).measurable
  have hbp : ∀ x : ℝ, ‖laplaceKernelC τ₂ x * laplaceKernelC τ₁ x‖ ≤ 1 := by
    intro x
    rw [congrFun (laplaceKernelC_add τ₁ τ₂) x]
    exact norm_laplaceKernelC_le_one (add_nonneg hτ₁ hτ₂) x
  rw [offDiagOpB_mul E (laplaceKernelC τ₁) (laplaceKernelC τ₂)
    (laplaceKernelC_continuous τ₁).measurable (norm_laplaceKernelC_le_one hτ₁)
    (laplaceKernelC_continuous τ₂).measurable (norm_laplaceKernelC_le_one hτ₂)
    hmp hbp]
  exact offDiagOpB_congr E (laplaceKernelC_add τ₁ τ₂) hmp hbp
    (laplaceKernelC_continuous (τ₁ + τ₂)).measurable
    (norm_laplaceKernelC_le_one (add_nonneg hτ₁ hτ₂))

/-- Every Borel-grade Laplace operator is self-adjoint since `laplaceKernelC τ` is real-valued. -/
theorem laplaceOp_isSelfAdjoint (E : BorelPVM H) (τ : ℝ) (hτ : 0 ≤ τ) :
    IsSelfAdjoint (laplaceOp E τ hτ) := by
  unfold laplaceOp
  exact offDiagOpB_isSelfAdjoint E (laplaceKernelC τ)
    (laplaceKernelC_continuous τ).measurable (norm_laplaceKernelC_le_one hτ)
    (fun _ => Complex.conj_ofReal _)

/-- **Half-Step Factorization (`T(τ) = T(τ/2) ∘ T(τ/2)`):**
The operator `laplaceOp E (τ / 2) (div_nonneg hτ zero_le_two)`, self-adjoint by
`laplaceOp_isSelfAdjoint`, squares to `laplaceOp E τ hτ`; this is the only sense of
`sqrt` in the name, and positivity or uniqueness of this square root is not proved here.
The proof is `laplaceOp_add` at `τ / 2`: the factorization exists because the operator
is defined through the given PVM `E`, and it says nothing about operators that are not
presented this way. -/
theorem laplaceOp_eq_comp_sqrt (E : BorelPVM H) (τ : ℝ) (hτ : 0 ≤ τ) :
    laplaceOp E τ hτ =
      (laplaceOp E (τ / 2) (div_nonneg hτ zero_le_two)).comp
        (laplaceOp E (τ / 2) (div_nonneg hτ zero_le_two)) := by
  rw [laplaceOp_add E (div_nonneg hτ zero_le_two) (div_nonneg hτ zero_le_two)]
  congr 1
  ring

/-- **Power Identity (`(T(a))^n = T(n · a)`):**
The `n`-th power of the Laplace operator `laplaceOp E a ha` at Euclidean time step `a`
equals the Laplace operator at Euclidean time `(n : ℝ) * a`. Here `E` is an arbitrary
`BorelPVM`; `laplaceOp E a ha` is not identified with a lattice transfer operator. -/
theorem laplaceOp_pow_nat (E : BorelPVM H) {a : ℝ} (ha : 0 ≤ a) (n : ℕ) :
    (laplaceOp E a ha) ^ n =
      laplaceOp E ((n : ℝ) * a) (mul_nonneg (Nat.cast_nonneg n) ha) := by
  induction n with
  | zero =>
    simp only [pow_zero, Nat.cast_zero, zero_mul]
    exact (laplaceOp_zero E).symm
  | succ k ih =>
    rw [pow_succ', ih]
    change (laplaceOp E a ha).comp
      (laplaceOp E ((k : ℝ) * a) (mul_nonneg (Nat.cast_nonneg k) ha)) = _
    rw [laplaceOp_add E ha (mul_nonneg (Nat.cast_nonneg k) ha)]
    congr 1
    push_cast
    ring

/-- **Geometric Bound in `n` After Zero-Energy Subtraction:**
For a Euclidean time step `a ≥ 0`, the zero-energy-subtracted two-state matrix element
of `(laplaceOp E a ha) ^ n` is bounded by `(Real.exp (-Δ * a)) ^ n` times the norms of
the centered states; this is decay in `n` only when `0 < a` (at `a = 0` the factor is `1`).
Nonnegative spectral support (`hneg`), `0 < Δ` (`hΔ`) and the empty interval `(0, Δ)`
(`hgap`) are hypotheses of the theorem, not properties derived for any lattice operator. -/
theorem norm_sub_zeroEnergy_pow_nat_le (E : BorelPVM H) {Δ a : ℝ} (hΔ : 0 < Δ) (ha : 0 ≤ a)
    (hneg : E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero)
    (hgap : E.proj (Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero)
    (n : ℕ) (u v : H) :
    ‖inner ℂ u (((laplaceOp E a ha) ^ n) v) - inner ℂ u (zeroProjection E v)‖ ≤
      (Real.exp (-Δ * a)) ^ n * ‖centered E u‖ * ‖centered E v‖ := by
  rw [laplaceOp_pow_nat E ha n]
  have h := norm_sub_zeroEnergy_le E hΔ (mul_nonneg (Nat.cast_nonneg n) ha) hneg hgap u v
  unfold correlation at h
  have hexp : Real.exp (-Δ * ((n : ℝ) * a)) = (Real.exp (-Δ * a)) ^ n := by
    rw [← Real.exp_nat_mul]
    congr 1
    ring
  rwa [hexp] at h

/-- **Geometric Bound in `n` After Rank-One Vacuum Subtraction:**
For a Euclidean time step `a ≥ 0`, the vacuum-subtracted two-state matrix element of
`(laplaceOp E a ha) ^ n` is bounded by `(Real.exp (-Δ * a)) ^ n` times the norms of the
vacuum-subtracted states; this is decay in `n` only when `0 < a` (at `a = 0` the factor
is `1`). As in `norm_sub_vacuum_le`, identifying the zero-energy
projection with the line through `Ω` is the explicit hypothesis `hΩ`; nonnegative
spectral support (`hneg`), `0 < Δ` (`hΔ`) and the empty interval `(0, Δ)` (`hgap`) are
likewise hypotheses of the theorem. The normalization `hΩnorm` is not used by the
proof; it is kept only so that `hΩ` describes a rank-one projection (the sibling
`norm_sub_vacuum_le` marks the same binder `_hΩnorm`). -/
theorem norm_sub_vacuum_pow_nat_le (E : BorelPVM H) (Ω : H) (hΩnorm : ‖Ω‖ = 1)
    (hΩ : ∀ v, zeroProjection E v = (inner ℂ Ω v) • Ω)
    {Δ a : ℝ} (hΔ : 0 < Δ) (ha : 0 ≤ a)
    (hneg : E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero)
    (hgap : E.proj (Ioo 0 Δ) measurableSet_Ioo = OrthogonalProjection.zero)
    (n : ℕ) (u v : H) :
    ‖inner ℂ u (((laplaceOp E a ha) ^ n) v) - inner ℂ u Ω * inner ℂ Ω v‖ ≤
      (Real.exp (-Δ * a)) ^ n * ‖u - (inner ℂ Ω u) • Ω‖ * ‖v - (inner ℂ Ω v) • Ω‖ := by
  simpa only [centered, hΩ, inner_smul_right, mul_comm (inner ℂ Ω v)] using
    norm_sub_zeroEnergy_pow_nat_le E hΔ ha hneg hgap n u v

/-! ## A genuine two-level spectral model and a negative control

The model has orthogonal unit states at energies zero and one. All support and
gap hypotheses are proved for its constructed PVM. The connected correlation
is nonzero, while the unsubtracted zero-energy state violates exponential decay.
-/

namespace TwoLevel

open UnboundedOperator

abbrev Space := EuclideanSpace ℂ (Fin 2)

def basis : HilbertBasis (Fin 2) ℂ Space :=
  (EuclideanSpace.basisFun (Fin 2) ℂ).toHilbertBasis

def energy (i : Fin 2) : ℝ := if i = 0 then 0 else 1

def pvm : BorelPVM Space := (diagPVM basis energy).toBorelPVM

def vacuum : Space := basis 0

def excited : Space := basis 1

theorem proj_basis (S : Set ℝ) (hS : MeasurableSet S) (i : Fin 2) :
    (pvm.proj S hS).toClm (basis i) = indSymbol energy S i • basis i := by
  apply basis.repr.injective
  ext j
  simp only [pvm, ProjectionValuedMeasure.toBorelPVM_proj, diagPVM_proj,
    diagProj_repr_apply, map_smul, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
  rw [basis.repr_self]
  by_cases hij : j = i
  · subst j
    rfl
  · simp [lp.single_apply, hij]

theorem proj_eq_zero (S : Set ℝ) (hS : MeasurableSet S)
    (h : ∀ i, energy i ∉ S) : pvm.proj S hS = OrthogonalProjection.zero := by
  apply OrthogonalProjection.ext_toClm
  apply ContinuousLinearMap.ext
  intro v
  apply basis.repr.injective
  ext i
  simp [pvm, diagProj_repr_apply, indSymbol_apply_notMem (h i), OrthogonalProjection.zero]
  rfl

theorem nonnegative_support :
    pvm.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero := by
  apply proj_eq_zero
  intro i
  fin_cases i <;> norm_num [energy]

theorem open_gap :
    pvm.proj (Ioo 0 1) measurableSet_Ioo = OrthogonalProjection.zero := by
  apply proj_eq_zero
  intro i
  fin_cases i <;> norm_num [energy]

theorem vacuum_norm : ‖vacuum‖ = 1 := basis.orthonormal.norm_eq_one 0

theorem excited_norm : ‖excited‖ = 1 := basis.orthonormal.norm_eq_one 1

theorem excited_ne_zero : excited ≠ 0 := by
  intro h
  have hn := excited_norm
  rw [h, norm_zero] at hn
  exact zero_ne_one hn

theorem zeroProjection_vacuum : zeroProjection pvm vacuum = vacuum := by
  change (pvm.proj {0} _).toClm (basis 0) = basis 0
  rw [proj_basis, indSymbol_apply_mem (by simp [energy]), one_smul]

theorem zeroProjection_excited : zeroProjection pvm excited = 0 := by
  change (pvm.proj {0} _).toClm (basis 1) = 0
  rw [proj_basis, indSymbol_apply_notMem (by norm_num [energy]), zero_smul]

theorem excited_supported :
    (pvm.proj (Ici 1) measurableSet_Ici).toClm excited = excited := by
  change (pvm.proj (Ici 1) _).toClm (basis 1) = basis 1
  rw [proj_basis, indSymbol_apply_mem (by norm_num [energy]), one_smul]

/-- The example satisfies the repository's nonvacuous spectral-gap predicate,
including a nonzero positive-energy band. -/
theorem hasGap : pvm.HasGap 1 := by
  refine ⟨zero_lt_one, ?_, ?_⟩
  · intro S hS hsub
    apply proj_eq_zero S hS
    intro i hi
    have h := hsub hi
    fin_cases i <;> norm_num [energy] at h
  · intro h
    have he := excited_supported
    rw [h] at he
    exact excited_ne_zero he.symm

/-- The model's entire zero-energy space is precisely the normalized vacuum
line, so the vacuum-specific corollary has a concrete witness. -/
theorem zeroProjection_eq_vacuum (v : Space) :
    zeroProjection pvm v = (inner ℂ vacuum v) • vacuum := by
  apply basis.repr.injective
  ext i
  simp only [zeroProjection, pvm, ProjectionValuedMeasure.toBorelPVM_proj,
    diagPVM_proj, diagProj_repr_apply, map_smul, lp.coeFn_smul, Pi.smul_apply,
    smul_eq_mul, vacuum, basis.repr_self]
  rw [← basis.repr_apply_apply]
  fin_cases i <;> simp [indSymbol, energy, lp.single_apply]

theorem laplaceOp_basis (τ : ℝ) (hτ : 0 ≤ τ) (i : Fin 2) :
    laplaceOp pvm τ hτ (basis i) = laplaceKernelC τ (energy i) • basis i := by
  unfold laplaceOp pvm
  rw [← diagOnBasis_eq_offDiagOpB basis energy (laplaceKernelC τ)
    1 zero_le_one (norm_laplaceKernelC_le_one hτ) (laplaceKernelC_continuous τ)]
  apply basis.repr.injective
  ext j
  simp only [diagOnBasis_repr_apply, map_smul, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
  rw [basis.repr_self]
  by_cases hij : j = i
  · subst j
    rfl
  · simp [lp.single_apply, hij]

theorem correlation_excited (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation pvm excited excited τ hτ = (Real.exp (-τ) : ℂ) := by
  unfold correlation excited
  rw [laplaceOp_basis, inner_smul_right]
  have hb : inner ℂ (basis 1) (basis 1) = 1 := by
    simpa using (orthonormal_iff_ite.mp basis.orthonormal) 1 1
  rw [hb, mul_one]
  simp [energy, laplaceKernelC]

/-- The decaying connected correlation is genuinely nonzero at every finite
nonnegative time. -/
theorem connected_excited_ne_zero (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation pvm excited excited τ hτ - inner ℂ excited (zeroProjection pvm excited)
      ≠ 0 := by
  rw [zeroProjection_excited, inner_zero_right, sub_zero, correlation_excited]
  exact_mod_cast (Real.exp_pos (-τ)).ne'

theorem correlation_vacuum (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation pvm vacuum vacuum τ hτ = 1 := by
  unfold correlation
  rw [← zeroProjection_vacuum, laplaceOp_zeroProjection, zeroProjection_vacuum]
  simpa [vacuum] using (orthonormal_iff_ite.mp basis.orthonormal) 0 0

/-- Distinct states with nonzero vacuum and excited components give an explicit
off-diagonal connected correlation, with nonzero subtraction and nonzero result. -/
theorem connected_mixed (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation pvm (vacuum + excited) (vacuum + (2 : ℂ) • excited) τ hτ -
        inner ℂ (vacuum + excited) (zeroProjection pvm (vacuum + (2 : ℂ) • excited)) =
      2 * (Real.exp (-τ) : ℂ) := by
  rw [sub_zeroEnergy_eq_centered]
  have hu : centered pvm (vacuum + excited) = excited := by
    simp [centered, map_add, zeroProjection_vacuum, zeroProjection_excited]
  have hv : centered pvm (vacuum + (2 : ℂ) • excited) = (2 : ℂ) • excited := by
    simp [centered, map_add, map_smul, zeroProjection_vacuum, zeroProjection_excited]
  rw [hu, hv]
  unfold correlation
  rw [map_smul, inner_smul_right]
  change 2 * correlation pvm excited excited τ hτ = _
  rw [correlation_excited]

theorem mixed_zeroEnergy_eq_one :
    inner ℂ (vacuum + excited) (zeroProjection pvm (vacuum + (2 : ℂ) • excited)) = 1 := by
  rw [map_add, map_smul, zeroProjection_vacuum, zeroProjection_excited]
  simp only [smul_zero, add_zero, inner_add_left]
  have h00 : inner ℂ vacuum vacuum = 1 := by
    simpa [vacuum] using (orthonormal_iff_ite.mp basis.orthonormal) 0 0
  have h10 : inner ℂ excited vacuum = 0 :=
    basis.orthonormal.inner_eq_zero (by decide : (1 : Fin 2) ≠ 0)
  rw [h00, h10, add_zero]

/-- Negative control: even in the same nonnegative, genuinely gapped model,
the unsubtracted vacuum correlation does not decay. -/
theorem unsubtracted_decay_false {τ : ℝ} (hτ : 0 < τ) :
    ¬ ‖correlation pvm vacuum vacuum τ hτ.le‖ ≤
      Real.exp (-1 * τ) * ‖vacuum‖ * ‖vacuum‖ := by
  rw [correlation_vacuum, norm_one, vacuum_norm, mul_one, mul_one]
  exact not_le_of_gt (Real.exp_lt_one_iff.mpr (by linarith))

example (τ : ℝ) (hτ : 0 ≤ τ) :
    ‖correlation pvm excited excited τ hτ‖ ≤ Real.exp (-τ) := by
  simpa [excited_norm] using norm_correlation_le_of_gapped pvm hτ excited excited_supported

example (u v : Space) (τ : ℝ) (hτ : 0 ≤ τ) :
    ‖correlation pvm u v τ hτ - inner ℂ u (zeroProjection pvm v)‖ ≤
      Real.exp (-τ) * ‖centered pvm u‖ * ‖centered pvm v‖ := by
  simpa using norm_sub_zeroEnergy_le pvm zero_lt_one hτ nonnegative_support open_gap u v

example (u v : Space) (τ : ℝ) (hτ : 0 ≤ τ) :
    ‖correlation pvm u v τ hτ - inner ℂ u vacuum * inner ℂ vacuum v‖ ≤
      Real.exp (-τ) * ‖u - (inner ℂ vacuum u) • vacuum‖ *
        ‖v - (inner ℂ vacuum v) • vacuum‖ := by
  simpa using norm_sub_vacuum_le pvm vacuum vacuum_norm zeroProjection_eq_vacuum
    zero_lt_one hτ nonnegative_support open_gap u v

example (u v : Space) (n : ℕ) :
    ‖inner ℂ u (((laplaceOp pvm 1 zero_le_one) ^ n) v) - inner ℂ u vacuum * inner ℂ vacuum v‖ ≤
      (Real.exp (-1)) ^ n * ‖u - (inner ℂ vacuum u) • vacuum‖ *
        ‖v - (inner ℂ vacuum v) • vacuum‖ := by
  simpa using norm_sub_vacuum_pow_nat_le pvm vacuum vacuum_norm zeroProjection_eq_vacuum
    zero_lt_one zero_le_one nonnegative_support open_gap n u v

end TwoLevel

#check correlation_diag
#check correlation_diag_eq_schwingerTwoPointB
#check norm_correlation_le_of_gapped
#check centered_supported
#check norm_sub_zeroEnergy_le
#check norm_sub_vacuum_le
#check laplaceOp_zero
#check laplaceOp_add
#check laplaceOp_isSelfAdjoint
#check laplaceOp_eq_comp_sqrt
#check laplaceOp_pow_nat
#check norm_sub_zeroEnergy_pow_nat_le
#check norm_sub_vacuum_pow_nat_le
#check TwoLevel.connected_mixed
#check TwoLevel.unsubtracted_decay_false

assert_no_sorry laplaceOp_zero
assert_no_sorry laplaceOp_add
assert_no_sorry laplaceOp_isSelfAdjoint
assert_no_sorry laplaceOp_eq_comp_sqrt
assert_no_sorry laplaceOp_pow_nat
assert_no_sorry norm_sub_zeroEnergy_pow_nat_le
assert_no_sorry norm_sub_vacuum_pow_nat_le

assert_pure_kernel correlation_diag
assert_pure_kernel correlation_diag_eq_schwingerTwoPointB
assert_pure_kernel norm_laplaceOp_le_of_gapped
assert_pure_kernel norm_correlation_le_of_gapped
assert_pure_kernel proj_gap_eq_centered
assert_pure_kernel centered_supported
assert_pure_kernel laplaceOp_zeroProjection
assert_pure_kernel zeroProjection_laplaceOp
assert_pure_kernel sub_zeroEnergy_eq_centered
assert_pure_kernel norm_sub_zeroEnergy_le
assert_pure_kernel norm_sub_vacuum_le
assert_pure_kernel laplaceKernelC_zero
assert_pure_kernel laplaceKernelC_add
assert_pure_kernel laplaceOp_zero
assert_pure_kernel laplaceOp_add
assert_pure_kernel laplaceOp_isSelfAdjoint
assert_pure_kernel laplaceOp_eq_comp_sqrt
assert_pure_kernel laplaceOp_pow_nat
assert_pure_kernel norm_sub_zeroEnergy_pow_nat_le
assert_pure_kernel norm_sub_vacuum_pow_nat_le
assert_pure_kernel TwoLevel.nonnegative_support
assert_pure_kernel TwoLevel.open_gap
assert_pure_kernel TwoLevel.excited_supported
assert_pure_kernel TwoLevel.hasGap
assert_pure_kernel TwoLevel.zeroProjection_eq_vacuum
assert_pure_kernel TwoLevel.connected_excited_ne_zero
assert_pure_kernel TwoLevel.connected_mixed
assert_pure_kernel TwoLevel.mixed_zeroEnergy_eq_one
assert_pure_kernel TwoLevel.unsubtracted_decay_false

#print axioms norm_correlation_le_of_gapped
#print axioms norm_sub_zeroEnergy_le
#print axioms norm_sub_vacuum_le
#print axioms laplaceOp_add
#print axioms laplaceOp_eq_comp_sqrt
#print axioms laplaceOp_pow_nat
#print axioms norm_sub_zeroEnergy_pow_nat_le
#print axioms norm_sub_vacuum_pow_nat_le
#print axioms TwoLevel.hasGap
#print axioms TwoLevel.connected_mixed
#print axioms TwoLevel.unsubtracted_decay_false

end PhysProof.SpectralCorrelationDecay
