import PhysProof.Physics.QFT.FreeField.ScalarJointSpectralConstruction
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.FreeField.FockCyclicity
import PhysProof.Physics.QFT.FreeField.FockImplementerRigidity
import PhysProof.Physics.QFT.FreeField.FockIsometricIntertwiner
import PhysProof.Physics.QFT.FreeField.FockStrongContinuity
import PhysProof.Physics.QFT.FreeField.FockWeakMixing
import PhysProof.Physics.QFT.FreeField.FockSecondQuantization
import PhysProof.Physics.QFT.FreeField.MassShellLorentz
import PhysProof.Physics.QFT.FreeField.PoincareFourierAction
import PhysProof.Analysis.UnboundedOperator.WeightedPhaseWeakMixing
import PhysProof.Analysis.UnboundedOperator.PhaseMultiplicationOnL2
import PhysProof.Physics.QFT.FreeField.PoincareActionLaw
import PhysProof.Analysis.UnboundedOperator.CyclicCovariance
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Foundations.PhysicalConstants
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import PhysProof.Linter
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Analysis.Distribution.GraphRestrictionDensity

/-!
# Positive Mass Shell, One-Particle Space, and Base Segal Field Infrastructure

This module provides the acyclic pure-kernel foundation for the free massive scalar
field of mass `m > 0` in `(3+1)` dimensions:

1. **Positive mass shell and Lorentz-invariant measure:** `massShell`, `onShellEnergy`,
   and `massShellMeasure` (`d^3p / (2 ω_p)`), together with smoothness, temperate growth,
   sigma-finiteness, open-positivity, and compact-finiteness.
2. **Inverse-Fourier mass-shell restriction:** `massShellEmbed`, `toComplexSchwartz`,
   `massShellRestrictionFn`, `massShellRestrictionSchwartz`, positive-energy coordinate
   translation phases, and ℝ-linearity in the Schwartz test function.
3. **One-particle and Fock Hilbert spaces:** `OneParticleSpace m hm` (`L^2(ℝ^3, dΩ_m)`),
   its separability and second countability, `massShellRestriction`, dense complex span
   of real test-function restrictions, nonvanishing (`massShellRestriction_nonzero`),
   `ScalarFockSpace m hm`, the finite-particle domain `scalarFPDomain m hm`, and the
   concrete Segal field map `segalFieldFn m hm`.

Separating this pure-kernel one-particle and Fock base from `ScalarField.lean` allows
the Pauli–Jordan causal-support chain (`PauliJordan` through `PauliJordanCausalSupport`)
to depend on `ScalarMassShell` without circularity, so `ScalarField.lean` discharges
spacelike locality directly in the pure Lean kernel (`[propext, Classical.choice, Quot.sound]`).

References:
  * Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II, §X.7.
  * Streater & Wightman, *PCT, Spin and Statistics, and All That*, §3.3.
  * Folland, *Quantum Field Theory: A Tourist Guide for Mathematicians*, Ch. 4–5.
-/

namespace PhysProof

/-! ### Mass shell measure -/

/-- The mass shell for mass m > 0.

    Ωₘ = {p ∈ ℝ³ | p₀ = √(|p|² + m²)} ⊆ ℝ⁴ (on-shell 3-momentum). -/
noncomputable def massShell (_m : ℝ) (_hm : 0 < _m) : Set (EuclideanSpace ℝ (Fin 3)) :=
  Set.univ  -- parametrised by 3-momentum p⃗ ∈ ℝ³

/-- The on-shell energy for momentum p⃗: ω_p = √(|p⃗|² + m²). -/
noncomputable def onShellEnergy (m : ℝ) (_hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  Real.sqrt (‖p‖ ^ 2 + m ^ 2)

theorem onShellEnergy_pos (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : 0 < onShellEnergy m hm p := by
  unfold onShellEnergy
  apply Real.sqrt_pos.mpr
  positivity

/-- The on-shell energy ω_p = √(|p|² + m²) is smooth as a function of p.
    This follows from smoothness of √ away from 0 and the fact that
    |p|² + m² > 0 for all p when m > 0. -/
theorem onShellEnergy_contDiff (m : ℝ) (hm : 0 < m) :
    ContDiff ℝ ⊤ (onShellEnergy m hm) := by
  unfold onShellEnergy
  exact ContDiff.sqrt ((contDiff_norm_sq ℝ).add contDiff_const) (fun p => by positivity)

/-- The on-shell energy satisfies ω_p² = ‖p‖² + m², the mass shell relation.
    This is the algebraic identity underlying the Klein-Gordon equation. -/
theorem onShellEnergy_sq (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    onShellEnergy m hm p ^ 2 = ‖p‖ ^ 2 + m ^ 2 := by
  unfold onShellEnergy
  rw [Real.sq_sqrt (by positivity)]

/-- The on-shell energy is at least m: ω_p = √(‖p‖² + m²) ≥ m.
    Equality holds when p = 0 (the particle at rest). This is the key
    inequality for the mass gap: single-particle energies are bounded
    below by the mass m. -/
theorem onShellEnergy_ge_mass (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : m ≤ onShellEnergy m hm p := by
  unfold onShellEnergy
  calc m = Real.sqrt (m ^ 2) := by rw [Real.sqrt_sq hm.le]
    _ ≤ Real.sqrt (‖p‖ ^ 2 + m ^ 2) := by
        apply Real.sqrt_le_sqrt; linarith [sq_nonneg ‖p‖]

/-- The on-shell energy at zero momentum equals the mass: ω_0 = m. -/
theorem onShellEnergy_zero (m : ℝ) (hm : 0 < m) :
    onShellEnergy m hm 0 = m := by
  unfold onShellEnergy
  simp [Real.sqrt_sq hm.le]

/-- The on-shell energy equals the mass if and only if the momentum vanishes:
    ω_p = m ↔ p = 0. This characterizes the rest frame of the particle.
    The mass gap is *exactly* m because the infimum of single-particle
    energies is achieved at p = 0. -/
theorem onShellEnergy_eq_mass_iff (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) :
    onShellEnergy m hm p = m ↔ p = 0 := by
  constructor
  · intro h
    -- ω_p = m means √(‖p‖² + m²) = m, so ‖p‖² + m² = m², so ‖p‖² = 0, so p = 0
    unfold onShellEnergy at h
    have hsq : ‖p‖ ^ 2 + m ^ 2 = m ^ 2 := by
      have : (Real.sqrt (‖p‖ ^ 2 + m ^ 2)) ^ 2 = m ^ 2 := by rw [h]
      rwa [Real.sq_sqrt (by positivity)] at this
    have : ‖p‖ ^ 2 = 0 := by linarith
    have : ‖p‖ = 0 := by nlinarith [norm_nonneg p]
    exact norm_eq_zero.mp this
  · intro h
    rw [h]
    exact onShellEnergy_zero m hm

/-- The total energy of n particles is at least n times the mass m.
    This is the key inequality for the mass gap: n-particle states have
    energy ≥ nm ≥ m (for n ≥ 1), so there is no spectrum in (0, m).

    For momenta p₁, ..., pₙ ∈ ℝ³:
      ∑ᵢ ω(pᵢ) ≥ ∑ᵢ m = n · m
    since each ω(pᵢ) ≥ m by `onShellEnergy_ge_mass`. -/
theorem multiParticle_energy_bound (m : ℝ) (hm : 0 < m) (n : ℕ)
    (momenta : Fin n → EuclideanSpace ℝ (Fin 3)) :
    (n : ℝ) * m ≤ ∑ i, onShellEnergy m hm (momenta i) := by
  calc (n : ℝ) * m = ∑ _i : Fin n, m := by simp [Finset.sum_const]
    _ ≤ ∑ i, onShellEnergy m hm (momenta i) := by
        apply Finset.sum_le_sum
        intro i _
        exact onShellEnergy_ge_mass m hm (momenta i)

/-- The mass shell density 1/(2ω_p) is positive for all p. -/
theorem massShellDensity_pos (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    0 < 1 / (2 * onShellEnergy m hm p) := by
  apply div_pos one_pos
  exact mul_pos two_pos (onShellEnergy_pos m hm p)

/-- The Lorentz-invariant mass shell measure: dΩ_m with density
    1/(2ω_p) relative to Lebesgue measure d³p on ℝ³,
    where ω_p = √(|p|² + m²) is the on-shell energy. -/
noncomputable def massShellMeasure (m : ℝ) (hm : 0 < m) :
    MeasureTheory.Measure (EuclideanSpace ℝ (Fin 3)) :=
  MeasureTheory.volume.withDensity
    (fun p => .ofReal (1 / (2 * onShellEnergy m hm p)))

/-- The mass shell density 1/(2ω_p) is bounded above by 1/(2m), since ω_p ≥ m. -/
theorem massShellDensity_le (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    (1 / (2 * onShellEnergy m hm p)) ≤ 1 / (2 * m) := by
  apply div_le_div_of_nonneg_left (by positivity) (by positivity)
  gcongr; unfold onShellEnergy
  calc m = Real.sqrt (m ^ 2) := by rw [Real.sqrt_sq (le_of_lt hm)]
    _ ≤ Real.sqrt (‖p‖ ^ 2 + m ^ 2) := by
        apply Real.sqrt_le_sqrt; linarith [sq_nonneg ‖p‖]

/-- The mass shell measure is sigma-finite. This follows from the fact that it has
    density `ENNReal.ofReal (1 / (2 * ω_p))` with respect to Lebesgue measure on ℝ³,
    and Lebesgue measure is sigma-finite. -/
noncomputable instance massShellMeasure_sigmaFinite (m : ℝ) (hm : 0 < m) :
    MeasureTheory.SigmaFinite (massShellMeasure m hm) := by
  unfold massShellMeasure
  exact MeasureTheory.SigmaFinite.withDensity_ofReal _

/-- The mass shell measure is bounded above by (1/(2m)) times Lebesgue measure.
    This follows from the density bound ω_p ≥ m, giving 1/(2ω_p) ≤ 1/(2m). -/
theorem massShellMeasure_le_smul_volume (m : ℝ) (hm : 0 < m) :
    massShellMeasure m hm ≤ ENNReal.ofReal (1 / (2 * m)) • MeasureTheory.volume := by
  rw [← MeasureTheory.withDensity_const]
  apply MeasureTheory.withDensity_mono
  filter_upwards with p
  apply ENNReal.ofReal_le_ofReal
  exact massShellDensity_le m hm p

/-- The mass shell measure has temperate growth: (1+‖p‖)^(-n) is integrable for
    some n. This follows from the density bound: massShellMeasure ≤ (1/(2m)) · volume,
    and volume on ℝ³ has temperate growth. -/
noncomputable instance massShellMeasure_hasTemperateGrowth (m : ℝ) (hm : 0 < m) :
    (massShellMeasure m hm).HasTemperateGrowth := by
  constructor
  obtain ⟨n, hn⟩ := (inferInstance : (MeasureTheory.volume :
    MeasureTheory.Measure (EuclideanSpace ℝ (Fin 3))).HasTemperateGrowth).exists_integrable
  exact ⟨n, hn.of_measure_le_smul ENNReal.ofReal_ne_top
    (massShellMeasure_le_smul_volume m hm)⟩

/-- The mass shell measure charges every nonempty open set. This follows from the
    positive density: 1/(2ω_p) > 0 everywhere, so the support of the density function
    is all of ℝ³, and the lintegral over any open nonempty set is positive. -/
noncomputable instance massShellMeasure_isOpenPosMeasure (m : ℝ) (hm : 0 < m) :
    (massShellMeasure m hm).IsOpenPosMeasure := by
  constructor
  intro U hU ⟨x₀, hx₀⟩
  unfold massShellMeasure
  rw [MeasureTheory.withDensity_apply _ hU.measurableSet]
  apply ne_of_gt
  set f := fun p => ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))
  have hf_meas : Measurable f :=
    Measurable.ennreal_ofReal (measurable_const.div (measurable_const.mul
      (onShellEnergy_contDiff m hm).continuous.measurable))
  have hf_support : Function.support f = Set.univ := by
    ext p; simp only [Function.mem_support, Set.mem_univ, iff_true]
    exact ne_of_gt (ENNReal.ofReal_pos.mpr (massShellDensity_pos m hm p))
  rw [MeasureTheory.setLIntegral_pos_iff hf_meas, hf_support, Set.univ_inter]
  exact hU.measure_pos MeasureTheory.volume ⟨x₀, hx₀⟩

/-! ### Mass shell embedding and Fourier restriction -/

/-- The mass shell embedding ι_m : ℝ³ → ℝ⁴, sending p⃗ ↦ (ω_p, p₁, p₂, p₃).
    This maps 3-momentum to the corresponding 4-momentum on the mass shell. -/
noncomputable def massShellEmbed (m : ℝ) (hm : 0 < m) :
    EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 4) :=
  fun p => (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun i =>
    match i with
    | 0 => onShellEnergy m hm p
    | ⟨n + 1, h⟩ => (WithLp.equiv 2 (Fin 3 → ℝ) p) ⟨n, Nat.lt_of_succ_lt_succ h⟩)

/-- The mass shell embedding is continuous. Each component is continuous:
    ω_p = √(‖p‖² + m²) is continuous, and the spatial components are projections. -/
theorem massShellEmbed_continuous (m : ℝ) (hm : 0 < m) :
    Continuous (massShellEmbed m hm) := by
  unfold massShellEmbed
  apply continuous_induced_rng.mpr
  apply continuous_pi; intro i; fin_cases i
  · change Continuous (fun p : EuclideanSpace ℝ (Fin 3) => onShellEnergy m hm p)
    unfold onShellEnergy
    exact Real.continuous_sqrt.comp (continuous_norm.pow 2 |>.add continuous_const)
  all_goals {
    change Continuous (fun p : EuclideanSpace ℝ (Fin 3) => WithLp.ofLp p _)
    exact PiLp.continuous_apply 2 (fun (_ : Fin 3) => ℝ) _
  }

/-- The mass shell embedding is smooth (C^∞). The on-shell energy ω_p = √(‖p‖² + m²)
    is smooth (since ‖p‖² + m² > 0), and spatial coordinate projections are linear. -/
theorem massShellEmbed_contDiff (m : ℝ) (hm : 0 < m) :
    ContDiff ℝ ⊤ (massShellEmbed m hm) := by
  change ContDiff ℝ ⊤ (fun p =>
    (EuclideanSpace.equiv (Fin 4) ℝ).symm (fun i =>
      match i with
      | 0 => onShellEnergy m hm p
      | ⟨n + 1, h⟩ => (EuclideanSpace.equiv (Fin 3) ℝ) p ⟨n, Nat.lt_of_succ_lt_succ h⟩))
  apply (EuclideanSpace.equiv (Fin 4) ℝ).symm.contDiff.comp
  apply contDiff_pi.mpr
  intro i; fin_cases i
  · exact onShellEnergy_contDiff m hm
  all_goals
    exact (contDiff_apply ℝ (fun _ : Fin 3 => ℝ) _).comp
      (EuclideanSpace.equiv (Fin 3) ℝ).contDiff

/-- Embed a real-valued Schwartz function into a complex-valued Schwartz function
    via Complex.ofReal. This is needed because the Fourier transform produces
    complex-valued functions, but SchwartzSpace4 is real-valued. -/
noncomputable def toComplexSchwartz (f : SchwartzSpace4) :
    SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ where
  toFun := Complex.ofRealCLM ∘ f
  smooth' := Complex.ofRealCLM.contDiff.comp f.smooth'
  decay' := by
    intro k n; rcases f.decay' k n with ⟨C, hC⟩
    refine ⟨‖Complex.ofRealCLM‖ * C, fun x => ?_⟩
    have hle : (↑n : WithTop ℕ∞) ≤ ↑(⊤ : ℕ∞) := WithTop.coe_le_coe.mpr le_top
    calc ‖x‖ ^ k * ‖iteratedFDeriv ℝ n (Complex.ofRealCLM ∘ ⇑f) x‖
        ≤ ‖x‖ ^ k * (‖Complex.ofRealCLM‖ * ‖iteratedFDeriv ℝ n f x‖) := by
          gcongr; exact Complex.ofRealCLM.norm_iteratedFDeriv_comp_left f.smooth'.contDiffAt hle
      _ = ‖Complex.ofRealCLM‖ * (‖x‖ ^ k * ‖iteratedFDeriv ℝ n f x‖) := by ring
      _ ≤ ‖Complex.ofRealCLM‖ * C := by gcongr; exact hC x

/-- The mass shell restriction as an explicit function ℝ³ → ℂ.

    For f ∈ S(ℝ⁴), this is the INVERSE Fourier transform of (Complex.ofReal ∘ f)
    evaluated on the forward mass shell:
      f̃(p⃗) = (𝓕⁻(f_ℂ))(ω_p, p₁, p₂, p₃) = ∫ e^{+2πi⟨x, (ω_p, p⃗)⟩} f(x) dx
    where 𝓕⁻ is Mathlib's inverse Fourier transform on Schwartz space (Euclidean
    pairing, 2π in the exponent) and f_ℂ is the complex embedding of f.

    **Sign convention (s919 repair).** The `+` in the exponent is load-bearing. A time
    shift `f ↦ f(· - t e₀)` multiplies f̃ by `exp(+2πi t ω_p)`
    (`massShellRestrictionFn_timeTranslation`). Covariance, vacuum invariance and the
    Stone tie of `freeScalarField` then make the time-translation generator act on
    a†(f̃)Ω as `a†(2π ω f̃)Ω`, with `Re⟨P₀ψ, ψ⟩ ≥ 2π m ‖f̃‖²`
    (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`). This is compatible with the
    spectral condition. Until s919 this definition used the forward transform 𝓕, which
    gives `exp(-2πi t ω_p)`, i.e. negative energy. With that sign the free-scalar axiom
    family was jointly inconsistent
    (`FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`). For real f, the old
    value was the complex conjugate of the current one
    (`FreeScalarSignDefect.fwdShellFn_eq_conj`). With Mathlib's 2π normalisation the
    one-particle energy is `2π ω_p`, so the sharp mass gap of the intended model is `2π m`. -/
noncomputable def massShellRestrictionFn (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    EuclideanSpace ℝ (Fin 3) → ℂ :=
  fun p => FourierTransform.fourierInv (toComplexSchwartz f) (massShellEmbed m hm p)

/-- The mass shell restriction function is continuous, being the composition of
    a Schwartz function (which is continuous) with the continuous mass shell embedding. -/
theorem massShellRestrictionFn_continuous (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    Continuous (massShellRestrictionFn m hm f) :=
  (FourierTransform.fourierInv (toComplexSchwartz f)).continuous.comp
    (massShellEmbed_continuous m hm)

set_option maxHeartbeats 800000 in
-- PiLp norm unfolding + nlinarith on sum-of-squares exceeds default heartbeats
theorem massShellEmbed_norm_le (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖massShellEmbed m hm p‖ ≤ m + 2 * ‖p‖ := by
  suffices h : ‖massShellEmbed m hm p‖ ^ 2 ≤ (m + 2 * ‖p‖) ^ 2 by
    exact (abs_le.mp (abs_le_of_sq_le_sq h (by positivity))).2
  unfold massShellEmbed
  rw [PiLp.norm_sq_eq_of_L2]
  simp only [Fin.sum_univ_four]
  -- (WithLp.equiv ..).symm f has .ofLp reducing to f, so the 4 components are
  -- ω_p, p₀, p₁, p₂ respectively
  change ‖onShellEnergy m hm p‖ ^ 2 + ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2 ≤
    (m + 2 * ‖p‖) ^ 2
  have hω_sq : ‖onShellEnergy m hm p‖ ^ 2 = ‖p‖ ^ 2 + m ^ 2 := by
    unfold onShellEnergy
    rw [Real.norm_of_nonneg (le_of_lt (Real.sqrt_pos.mpr (by positivity)))]
    rw [Real.sq_sqrt (by positivity)]
  rw [hω_sq]
  have hnorm_sq : ‖p‖ ^ 2 = ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2 := by
    rw [PiLp.norm_sq_eq_of_L2]; simp [Fin.sum_univ_three]
  -- LHS = 2‖p‖² + m². RHS = (m+2‖p‖)² = m² + 4m‖p‖ + 4‖p‖². Difference = 2m‖p‖ + 2‖p‖² ≥ 0.
  nlinarith [norm_nonneg p]

set_option maxHeartbeats 800000 in
-- PiLp norm unfolding + nlinarith on sum-of-squares exceeds default heartbeats
theorem massShellEmbed_norm_ge (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖p‖ ≤ ‖massShellEmbed m hm p‖ := by
  suffices h : ‖p‖ ^ 2 ≤ ‖massShellEmbed m hm p‖ ^ 2 by
    nlinarith [norm_nonneg p, norm_nonneg (massShellEmbed m hm p),
               sq_nonneg (‖massShellEmbed m hm p‖ - ‖p‖)]
  unfold massShellEmbed
  rw [PiLp.norm_sq_eq_of_L2, PiLp.norm_sq_eq_of_L2]
  simp only [Fin.sum_univ_three, Fin.sum_univ_four]
  -- (WithLp.equiv 2 ..).symm f has .ofLp reducing to f by definition
  change ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2 ≤
    ‖(onShellEnergy m hm p)‖ ^ 2 + ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2
  linarith [sq_nonneg ‖onShellEnergy m hm p‖]

/-- Helper: the on-shell energy ω_p = √(‖p‖² + m²) has temperate growth.
    Decompose: ω(p) = m · √(1 + ‖p/m‖²) = m · ((1 + ‖·‖²)^(1/2))(p/m).
    Then (1 + ‖·‖²)^(1/2) has temperate growth (Mathlib), composed with the CLM
    p ↦ p/m preserves temperate growth, and scaling by m preserves it too. -/
theorem onShellEnergy_hasTemperateGrowth (m : ℝ) (hm : 0 < m) :
    Function.HasTemperateGrowth (onShellEnergy m hm) := by
  -- Step 1: Show onShellEnergy equals m * ((1 + ‖·‖²)^(1/2) ∘ (m⁻¹ • ·))
  suffices heq : onShellEnergy m hm =
      fun p : EuclideanSpace ℝ (Fin 3) =>
        m * ((fun x : EuclideanSpace ℝ (Fin 3) =>
          (1 + ‖x‖ ^ 2) ^ ((1:ℝ)/2)) (m⁻¹ • p)) by
    rw [heq]
    -- m * (temperate ∘ CLM)(p) has temperate growth
    have htg : Function.HasTemperateGrowth
        (fun p : EuclideanSpace ℝ (Fin 3) =>
          ((fun x : EuclideanSpace ℝ (Fin 3) =>
            (1 + ‖x‖ ^ 2) ^ ((1:ℝ)/2)) (m⁻¹ • p))) := by
      change Function.HasTemperateGrowth
        ((fun x : EuclideanSpace ℝ (Fin 3) => (1 + ‖x‖ ^ 2) ^ ((1:ℝ)/2)) ∘
          (fun p : EuclideanSpace ℝ (Fin 3) => m⁻¹ • p))
      exact (Function.hasTemperateGrowth_one_add_norm_sq_rpow _ (1/2)).comp
        ((m⁻¹ • ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 3))).hasTemperateGrowth)
    exact (Function.HasTemperateGrowth.const m).mul htg
  -- Step 2: Prove the equality √(‖p‖² + m²) = m * √(1 + ‖m⁻¹ • p‖²)
  ext p
  simp only [onShellEnergy, norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hm.le)]
  -- Goal: √(‖p‖² + m²) = m * (1 + (m⁻¹ * ‖p‖)² )^(1/2)
  -- Use √(a*b) = √a * √b with a = m², b = 1 + ‖p‖²/m²
  rw [show ‖p‖ ^ 2 + m ^ 2 = m ^ 2 * (1 + (m⁻¹ * ‖p‖) ^ 2) from by
    rw [mul_pow, inv_pow]
    field_simp
    ring]
  rw [Real.sqrt_mul (by positivity : (0:ℝ) ≤ m ^ 2)]
  rw [Real.sqrt_sq hm.le]
  rw [Real.sqrt_eq_rpow]

/-- The mass shell embedding has temperate growth: it is smooth and all iterated
    derivatives are polynomially bounded.
    - The function itself is bounded by C * (1 + ‖p‖) (linear growth)
    - The first derivative has bounded operator norm (≤ √2 everywhere)
    - Higher derivatives decay (they involve derivatives of ω_p which are rational in p/ω_p) -/
theorem massShellEmbed_hasTemperateGrowth (m : ℝ) (hm : 0 < m) :
    Function.HasTemperateGrowth (massShellEmbed m hm) := by
  -- Decompose: embed(p) = spatial(p) + ω(p) • e₀
  -- where spatial is a CLM (temperate) and ω • e₀ is temperate (product of temperate functions).
  -- Define the spatial embedding as a CLM: ℝ³ → ℝ⁴, p ↦ (0, p₁, p₂, p₃)
  set spatial : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 4) :=
    { toFun := fun p => (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun i =>
        match i with
        | 0 => 0
        | ⟨n + 1, h⟩ => (WithLp.equiv 2 (Fin 3 → ℝ) p) ⟨n, Nat.lt_of_succ_lt_succ h⟩)
      map_add' := fun p q => by
        apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
        ext i; fin_cases i <;> simp [WithLp.equiv]
      map_smul' := fun c p => by
        apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
        ext i; fin_cases i <;> simp [WithLp.equiv]
      cont := by
        apply continuous_induced_rng.mpr
        apply continuous_pi; intro i; fin_cases i
        · exact continuous_const
        all_goals exact PiLp.continuous_apply 2 (fun (_ : Fin 3) => ℝ) _ } with spatial_def
  -- Define the basis vector e₀ in ℝ⁴
  set e₀ : EuclideanSpace ℝ (Fin 4) :=
    (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun i =>
      match i with | 0 => 1 | _ => 0) with e₀_def
  -- Prove the decomposition: embed(p) = spatial(p) + ω(p) • e₀
  have hdecomp : massShellEmbed m hm =
      fun p => spatial p + onShellEnergy m hm p • e₀ := by
    ext p i : 2
    fin_cases i <;>
      simp [massShellEmbed, spatial, e₀, onShellEnergy, WithLp.equiv]
  rw [hdecomp]
  exact spatial.hasTemperateGrowth.add
    ((onShellEnergy_hasTemperateGrowth m hm).smul (.const e₀))

/-- The mass shell embedding satisfies the polynomial lower bound needed for
    `SchwartzMap.compCLM`: `‖p‖ ≤ C * (1 + ‖massShellEmbed m hm p‖)^k`.
    This holds with k = 1 and C = 1 since the spatial components of the embedding
    are exactly the components of p. -/
theorem massShellEmbed_polynomialBound (m : ℝ) (hm : 0 < m) :
    ∃ (k : ℕ) (C : ℝ), ∀ p, ‖p‖ ≤ C * (1 + ‖massShellEmbed m hm p‖) ^ k := by
  refine ⟨1, 1, fun p => ?_⟩
  simp only [pow_one, one_mul]
  linarith [massShellEmbed_norm_ge m hm p, norm_nonneg p]

/-- The mass shell restriction as a Schwartz function on ℝ³.

    This is the composition of the inverse Fourier transform (a Schwartz map on ℝ⁴)
    with the mass shell embedding (a smooth function with temperate growth). By
    `SchwartzMap.compCLM`, the result is a Schwartz function on ℝ³.

    This is the key technical result connecting the mass shell restriction to the
    Schwartz function framework, enabling `SchwartzMap.eLpNorm_lt_top` to give
    the L² bound needed for the one-particle space construction. -/
noncomputable def massShellRestrictionSchwartz (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ :=
  SchwartzMap.compCLM ℂ
    (massShellEmbed_hasTemperateGrowth m hm)
    (massShellEmbed_polynomialBound m hm)
    (FourierTransform.fourierInv (toComplexSchwartz f))

/-- The mass shell restriction Schwartz function agrees with `massShellRestrictionFn`. -/
theorem massShellRestrictionSchwartz_eq (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionSchwartz m hm f p = massShellRestrictionFn m hm f p := by
  simp [massShellRestrictionSchwartz, massShellRestrictionFn, SchwartzMap.compCLM_apply]

/-! ### Time translations act with positive energy (s919 sign repair) -/

/-- The Poincaré action of the pure time translation `(t e₀, 1)` on a test function is
    the shift `f ↦ f(· - t e₀)`. -/
theorem poincareActTestFn_timeTranslation_apply (t : ℝ) (f : SchwartzSpace4)
    (x : EuclideanSpace ℝ (Fin 4)) :
    poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f x =
      f (x + -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))) := by
  have h1 : ((sl2c_to_lorentz (1 : SL2C))⁻¹ : RestrictedLorentzGroup).val = 1 := by
    rw [map_one, inv_one, RestrictedLorentzGroup.one_val]
  change f.toFun _ = f _
  simp only [h1, Matrix.one_mulVec]
  congr 1

/-- The Euclidean pairing of the time shift `-t e₀` with the mass-shell point
    `(ω_p, p⃗)` is `-t ω_p`. -/
theorem inner_timeTranslation_massShellEmbed (m : ℝ) (hm : 0 < m) (t : ℝ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ _ _ (-((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t)))
        (massShellEmbed m hm p) = -(t * onShellEnergy m hm p) := by
  rw [inner_neg_left]
  congr 1
  simp only [Fin.isValue, WithLp.equiv_symm_apply, PiLp.toLp_single, massShellEmbed,
    WithLp.equiv_apply, PiLp.inner_apply, PiLp.single_apply, Fin.sum_univ_four, ↓reduceIte,
    one_ne_zero, Fin.zero_eta, inner_zero_left, add_zero, Fin.reduceEq, Fin.mk_one,
    Fin.reduceFinMk]
  exact (RCLike.inner_apply' (𝕜 := ℝ) t _).trans (by simp)

/-- **Time translations act with positive energy (s919 sign repair).** Time-translating
    the test function by `t`, i.e. `f ↦ f(· - t e₀)`, multiplies its mass-shell
    restriction by `exp(+2πi t ω_p)`. The Fourier shift theorem for Mathlib's inverse
    kernel `e^{+2πi⟨x, ξ⟩}`, evaluated on the forward shell `ξ = (ω_p, p⃗)`, gives this.

    With the in-house Stone convention `U(t) = e^{itA}`, this phase makes the
    time-translation generator act on one-particle wave functions as multiplication by
    `+2π ω_p ≥ 2π m > 0`: positive energy, with gap `2π m` under Mathlib's 2π
    normalisation. Before s919 the forward transform gave `exp(-2πi t ω_p)` here, a
    negative-energy generator. That made the free-scalar axioms jointly inconsistent:
    `FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`. -/
theorem massShellRestrictionFn_timeTranslation (m : ℝ) (hm : 0 < m) (t : ℝ)
    (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionFn m hm
        (poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f) p =
      Complex.exp (Complex.I * ((2 * Real.pi * t * onShellEnergy m hm p : ℝ) : ℂ)) *
        massShellRestrictionFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))
  have hfun : (⇑(toComplexSchwartz
      (poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    change (Complex.ofRealCLM ∘
        ⇑(poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_timeTranslation_apply]
    rfl
  unfold massShellRestrictionFn
  rw [SchwartzMap.fourierInv_coe, SchwartzMap.fourierInv_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin 4)))
    (-innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [LinearMap.neg_apply, innerₗ_apply_apply]
  rw [inner_timeTranslation_massShellEmbed, Circle.smul_def, Real.fourierChar_apply,
    smul_eq_mul]
  congr 2
  push_cast
  ring

/-- Coordinate translations use the same positive inverse-Fourier phase in
    all four Minkowski coordinates. This is a pointwise analytic identity,
    independent of every free-field representation or generator assumption. -/
theorem massShellRestrictionFn_coordinateTranslation (m : ℝ) (hm : 0 < m)
    (μ : Fin 4) (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionFn m hm
        (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) p =
      Complex.exp (Complex.I * ((t * (2 * Real.pi * massShellEmbed m hm p μ) : ℝ) : ℂ)) *
        massShellRestrictionFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single μ t))
  have hfun : (⇑(toComplexSchwartz
      (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    change (Complex.ofRealCLM ∘
        ⇑(poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_translation_apply]
    congr 1
  have hinner : inner ℝ a' (massShellEmbed m hm p) =
      -(t * massShellEmbed m hm p μ) := by
    rw [show a' = -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single μ t)) from rfl,
      inner_neg_left]
    simp only [WithLp.equiv_symm_apply, PiLp.toLp_single]
    exact congrArg Neg.neg (by
      simpa only [conj_trivial] using
        EuclideanSpace.inner_single_left μ t (massShellEmbed m hm p))
  unfold massShellRestrictionFn
  rw [SchwartzMap.fourierInv_coe, SchwartzMap.fourierInv_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin 4)))
    (-innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [LinearMap.neg_apply, innerₗ_apply_apply]
  rw [hinner, Circle.smul_def, Real.fourierChar_apply, smul_eq_mul]
  congr 2
  push_cast
  ring

assert_pure_kernel massShellRestrictionFn_coordinateTranslation

/-! ### One-particle Hilbert space -/

/-- The one-particle Hilbert space: L²(ℝ³, dΩ_m).

    This is the Hilbert space of single-particle states with definite
    4-momentum on the mass shell. -/
noncomputable def OneParticleSpace (_m : ℝ) (_hm : 0 < _m) : Type :=
  MeasureTheory.Lp ℂ 2 (massShellMeasure _m _hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    NormedAddCommGroup (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact inferInstance

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InnerProductSpace ℂ (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact MeasureTheory.L2.innerProductSpace

noncomputable instance (m : ℝ) (hm : 0 < m) :
    CompleteSpace (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact MeasureTheory.Lp.instCompleteSpace

noncomputable instance (m : ℝ) (hm : 0 < m) :
    Star (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact inferInstance

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InvolutiveStar (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact inferInstance

/-- The one-particle space `L²(ℝ³, dΩ_m)` is second countable.

Chain (all Mathlib at this pin, no project axioms): `EuclideanSpace ℝ (Fin 3)`
is a proper space, hence second countable, hence its Borel σ-algebra is
countably generated (`BorelSpace.countablyGenerated`); the mass-shell measure
is σ-finite (`massShellMeasure_sigmaFinite`), so it is a separable measure
(`MeasureTheory.IsSeparable`); `ℂ` is separable; and
`MeasureTheory.Lp.SecondCountableTopology` then gives second countability of
`Lp ℂ 2 μ` for `1 ≤ 2 < ∞`. There is no global `Fact ((2 : ℝ≥0∞) ≠ ∞)`
instance at this pin, so it is supplied locally (never globally).

Free-field separability stage 1 (claude-lp-separable-2026-10-16): this is the
one-particle brick. The Fock-space brick is stage 2
(claude-lp-separable-stage2-2026-10-16), which retires
`freeScalarField_separable_axiom` further down in this file; this declaration
alone does not. -/
theorem OneParticleSpace.secondCountableTopology (m : ℝ) (hm : 0 < m) :
    SecondCountableTopology (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  haveI : Fact ((2 : ENNReal) ≠ ⊤) := ⟨ENNReal.ofNat_ne_top⟩
  exact MeasureTheory.Lp.SecondCountableTopology

/-- Instance form of `OneParticleSpace.secondCountableTopology`: instance search
finds second countability of the one-particle space `L²(ℝ³, dΩ_m)` directly on
the type synonym, so a downstream file (stage 2, the Fock space over it) needs
no `unfold`. -/
noncomputable instance (m : ℝ) (hm : 0 < m) :
    SecondCountableTopology (OneParticleSpace m hm) :=
  OneParticleSpace.secondCountableTopology m hm

/-- The one-particle space `L²(ℝ³, dΩ_m)` is separable: it is second countable
(`OneParticleSpace.secondCountableTopology`), and second countable spaces are
separable. This is the "separable Hilbert space" clause of the Wightman axioms
at the one-particle level; the Fock-space level is stage 2. -/
theorem OneParticleSpace.separableSpace (m : ℝ) (hm : 0 < m) :
    TopologicalSpace.SeparableSpace (OneParticleSpace m hm) :=
  TopologicalSpace.SecondCountableTopology.to_separableSpace

/-- Instance form of `OneParticleSpace.separableSpace`: the one-particle Hilbert
space is separable by instance search. Stage 2 feeds this into
`lp.separableSpace_of_countable` (`PhysProof.Mathlib.LpSeparable`) to reach the
Fock space; the retirement itself is the stage-2 private theorem
`freeScalarField_separable_axiom` below. -/
noncomputable instance (m : ℝ) (hm : 0 < m) :
    TopologicalSpace.SeparableSpace (OneParticleSpace m hm) :=
  OneParticleSpace.separableSpace m hm

-- Controls (claude-lp-separable-2026-10-16): the instances are found by
-- resolution, and they elaborate against the SAME NormedAddCommGroup
-- topology the instances above declare (no diamond).
example (m : ℝ) (hm : 0 < m) : TopologicalSpace.SeparableSpace (OneParticleSpace m hm) :=
  inferInstance
example (m : ℝ) (hm : 0 < m) : SecondCountableTopology (OneParticleSpace m hm) :=
  inferInstance
example (m : ℝ) (hm : 0 < m) :
    @TopologicalSpace.SeparableSpace (OneParticleSpace m hm)
      (@UniformSpace.toTopologicalSpace _ (@PseudoMetricSpace.toUniformSpace _
        (@SeminormedAddCommGroup.toPseudoMetricSpace _
          (@NormedAddCommGroup.toSeminormedAddCommGroup _ inferInstance)))) :=
  inferInstance

#print axioms OneParticleSpace.secondCountableTopology
#print axioms OneParticleSpace.separableSpace
assert_no_sorry OneParticleSpace.secondCountableTopology
assert_no_sorry OneParticleSpace.separableSpace
assert_pure_kernel OneParticleSpace.secondCountableTopology
assert_pure_kernel OneParticleSpace.separableSpace


/-! ### Free scalar Fock space -/

/-- The Fock space for the free scalar field:
    F_+(L²(dΩ_m)) = ⊕_{n=0}^∞ L²(dΩ_m)^{⊗_s n}. -/
noncomputable def ScalarFockSpace (m : ℝ) (hm : 0 < m) : Type :=
  BoseFockSpace (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    NormedAddCommGroup (ScalarFockSpace m hm) :=
  BoseFockSpace.instNormedAddCommGroup (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InnerProductSpace ℂ (ScalarFockSpace m hm) :=
  BoseFockSpace.instInnerProductSpace (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    CompleteSpace (ScalarFockSpace m hm) :=
  BoseFockSpace.instCompleteSpace (OneParticleSpace m hm)

/-! ### Field operators -/

/-- The mass shell restriction function is in L²(dΩ_m).

    The proof has two components:
    1. AEStronglyMeasurable: follows from continuity of massShellRestrictionFn.
    2. eLpNorm < ∞: the Fourier transform of a Schwartz function has rapid decay,
       and the mass shell measure has temperate growth, so the L² integral converges.

    In Lean both components come at once: the restriction is viewed as a Schwartz
    map on ℝ³ (`massShellRestrictionSchwartz`, identified with
    `massShellRestrictionFn` by `massShellRestrictionSchwartz_eq`), and
    `SchwartzMap.memLp` gives the result. -/
theorem massShellRestrictionFn_memLp (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    MeasureTheory.MemLp (massShellRestrictionFn m hm f) 2 (massShellMeasure m hm) := by
  -- The key insight: massShellRestrictionFn is a Schwartz function on ℝ³
  -- (via compCLM), and the mass shell measure has temperate growth.
  -- SchwartzMap.memLp then gives the result directly.
  set g := massShellRestrictionSchwartz m hm f with hg_def
  have heq : ⇑g = massShellRestrictionFn m hm f := by
    ext p; exact massShellRestrictionSchwartz_eq m hm f p
  rw [← heq]
  exact g.memLp 2 (massShellMeasure m hm)

/-- The (inverse) Fourier transform of f ∈ S(ℝ⁴) restricted to the forward mass shell.

    f̃(p⃗) = (𝓕⁻(f_ℂ))(ω_p, p₁, p₂, p₃)

    where 𝓕⁻ is the inverse Fourier transform on Schwartz space (the s919 sign repair;
    see `massShellRestrictionFn`) and f_ℂ = Complex.ofReal ∘ f
    is the complex embedding of f. The underlying function is `massShellRestrictionFn`,
    which is proved to be continuous (hence measurable). The Lp element is constructed
    via `MemLp.toLp` from the `massShellRestrictionFn_memLp` proof. -/
noncomputable def massShellRestriction (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4) :
    OneParticleSpace m hm :=
  (massShellRestrictionFn_memLp m hm f).toLp (massShellRestrictionFn m hm f)

/-- The real frequency associated with one coordinate of the mass shell. -/
noncomputable def massShellCoordinateFrequency (m : ℝ) (hm : 0 < m) (μ : Fin 4)
    (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  2 * Real.pi * massShellEmbed m hm p μ

/-- Every mass-shell coordinate frequency is measurable; boundedness is not needed. -/
theorem massShellCoordinateFrequency_measurable (m : ℝ) (hm : 0 < m) (μ : Fin 4) :
    Measurable (massShellCoordinateFrequency m hm μ) :=
  (continuous_const.mul ((EuclideanSpace.proj μ).continuous.comp
    (massShellEmbed_continuous m hm))).measurable

/-- A spatial coordinate frequency is exactly the nonzero linear frequency
    in that Euclidean coordinate; no energy-coordinate approximation is made. -/
theorem massShellCoordinateFrequency_spatial (m : ℝ) (hm : 0 < m) (i : Fin 3) :
    massShellCoordinateFrequency m hm i.succ =
      (fun p => 2 * Real.pi * inner ℝ p (EuclideanSpace.single i 1)) := by
  funext p
  change 2 * Real.pi * p i = 2 * Real.pi * inner ℝ p (EuclideanSpace.single i 1)
  congr 1
  simpa only [one_mul, conj_trivial] using (EuclideanSpace.inner_single_right i 1 p).symm

assert_pure_kernel massShellCoordinateFrequency_spatial

/-- Exact equality in the completed L² space between an actual translated test
    restriction and the phase multiplier. This is independent of the Fock model. -/
theorem massShellRestriction_coordinateTranslation_eq_phaseL2
    (m : ℝ) (hm : 0 < m) (μ : Fin 4) (t : ℝ) (f : SchwartzSpace4) :
    (massShellRestriction m hm
      (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) :
        MeasureTheory.Lp ℂ 2 (massShellMeasure m hm)) =
      UnboundedOperator.phaseL2 (massShellCoordinateFrequency m hm μ)
        (massShellCoordinateFrequency_measurable m hm μ) t (massShellRestriction m hm f) := by
  let u : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f
  let v : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)
  change v = UnboundedOperator.phaseL2 _ _ t u
  apply UnboundedOperator.eq_phaseL2_of_ae
  filter_upwards [(massShellRestrictionFn_memLp m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)).coeFn_toLp,
    (massShellRestrictionFn_memLp m hm f).coeFn_toLp] with p htrans hf
  change v p = massShellRestrictionFn m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) p at htrans
  change u p = massShellRestrictionFn m hm f p at hf
  rw [htrans, hf]
  exact massShellRestrictionFn_coordinateTranslation m hm μ t f p

assert_pure_kernel massShellCoordinateFrequency_measurable
assert_pure_kernel massShellRestriction_coordinateTranslation_eq_phaseL2

/-- Actual test restrictions have vanishing matrix coefficients along every
    nonzero spatial coordinate translation. The weighted L² amplitude is
    genuinely integrable, so the Riemann-Lebesgue argument is nonvacuous. -/
theorem massShellRestriction_spatialTranslation_weakMixing (m : ℝ) (hm : 0 < m)
    (i : Fin 3) (f g : SchwartzSpace4) :
    Filter.Tendsto (fun t : ℝ => inner ℂ (massShellRestriction m hm f)
      (massShellRestriction m hm
        (poincareActTestFn ((Pi.single i.succ t : MinkowskiSpace), (1 : SL2C)) g)))
      Filter.atTop (nhds 0) := by
  let ρ (p : EuclideanSpace ℝ (Fin 3)) := ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))
  have hρ : Measurable ρ :=
    Measurable.ennreal_ofReal (measurable_const.div (measurable_const.mul
      (onShellEnergy_contDiff m hm).continuous.measurable))
  have hfinite : ∀ᵐ p ∂MeasureTheory.volume, ρ p < ⊤ :=
    Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top
  have he : EuclideanSpace.single i (1 : ℝ) ≠ 0 := by simp
  let u : MeasureTheory.Lp ℂ 2 (MeasureTheory.volume.withDensity ρ) :=
    massShellRestriction m hm f
  let v : MeasureTheory.Lp ℂ 2 (MeasureTheory.volume.withDensity ρ) :=
    massShellRestriction m hm g
  have h := UnboundedOperator.tendsto_inner_phaseL2_atTop ρ hρ hfinite
    (EuclideanSpace.single i 1) he u v
  have hphase (t : ℝ) :
      (massShellRestriction m hm
        (poincareActTestFn ((Pi.single i.succ t : MinkowskiSpace), (1 : SL2C)) g) :
          MeasureTheory.Lp ℂ 2 (massShellMeasure m hm)) =
        UnboundedOperator.phaseL2 (fun p => 2 * Real.pi *
          inner ℝ p (EuclideanSpace.single i 1)) (by fun_prop) t v := by
    have hphase := massShellRestriction_coordinateTranslation_eq_phaseL2 m hm i.succ t g
    simp only [massShellCoordinateFrequency_spatial] at hphase
    exact hphase
  change Filter.Tendsto (fun t : ℝ => inner ℂ u
    (massShellRestriction m hm
      (poincareActTestFn ((Pi.single i.succ t : MinkowskiSpace), (1 : SL2C)) g) :
        MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))) _ _
  simp_rw [hphase]
  exact h

assert_pure_kernel massShellRestriction_spatialTranslation_weakMixing
#check massShellCoordinateFrequency
#check massShellRestriction_coordinateTranslation_eq_phaseL2
#check massShellRestriction_spatialTranslation_weakMixing

/-- Coordinate translations act continuously on every actual one-particle test
    vector. The phase has modulus one even though its frequency is unbounded;
    the L² dominated-convergence argument uses the fixed test vector as bound. -/
theorem massShellRestriction_coordinateTranslation_continuous (m : ℝ) (hm : 0 < m)
    (μ : Fin 4) (f : SchwartzSpace4) :
    Continuous (fun t : ℝ => massShellRestriction m hm
      (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)) := by
  let ω (p : EuclideanSpace ℝ (Fin 3)) := 2 * Real.pi * massShellEmbed m hm p μ
  have hω : Measurable ω :=
    (continuous_const.mul ((EuclideanSpace.proj μ).continuous.comp
      (massShellEmbed_continuous m hm))).measurable
  let u : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f
  let v (t : ℝ) : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)
  change Continuous v
  apply UnboundedOperator.continuous_of_phase_relation ω hω u v
  intro t
  filter_upwards [(massShellRestrictionFn_memLp m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)).coeFn_toLp,
    (massShellRestrictionFn_memLp m hm f).coeFn_toLp] with p htrans hf
  change v t p = massShellRestrictionFn m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) p at htrans
  change u p = massShellRestrictionFn m hm f p at hf
  rw [htrans, hf]
  exact massShellRestrictionFn_coordinateTranslation m hm μ t f p

assert_pure_kernel massShellRestriction_coordinateTranslation_continuous

/-! ### Density of real test-function mass-shell restrictions

The span is taken over ℂ: the spacetime test functions are real-valued,
while the one-particle Hilbert space is complex. Compact smooth wave packets
extend across the mass-shell graph, and Fourier inversion together with real
and imaginary parts expresses each such packet as two real-test restrictions.
No axiom of the free-field constructor enters this argument.
-/

open scoped ContDiff

/-- Separate the energy coordinate from the three spatial coordinates. -/
noncomputable def massShellCoordinates :
    EuclideanSpace ℝ (Fin 4) ≃L[ℝ] ℝ × EuclideanSpace ℝ (Fin 3) :=
  LinearEquiv.toContinuousLinearEquiv
    { toFun := fun x => (x 0, WithLp.toLp 2 (fun i : Fin 3 => x i.succ))
      invFun := fun z => WithLp.toLp 2 (Fin.cons z.1 (WithLp.ofLp z.2))
      left_inv := by
        intro x
        ext i
        refine Fin.cases ?_ (fun j => ?_) i <;> rfl
      right_inv := by intro z; rfl
      map_add' := by intros; rfl
      map_smul' := by intros; rfl }

@[simp] theorem massShellCoordinates_embed (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellCoordinates (massShellEmbed m hm p) = (onShellEnergy m hm p, p) := by
  rfl

/-- Extend a compact smooth spatial wave packet to a Schwartz function of all
    four momentum coordinates, with exactly the prescribed mass-shell values. -/
theorem exists_schwartz_massShell_extension (m : ℝ) (hm : 0 < m)
    (g : EuclideanSpace ℝ (Fin 3) → ℂ) (hg : HasCompactSupport g)
    (hgs : ContDiff ℝ ∞ g) :
    ∃ F : SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ,
      ∀ p, F (massShellEmbed m hm p) = g p := by
  obtain ⟨F, hF⟩ := GraphRestrictionDensity.exists_schwartz_extension
    (onShellEnergy m hm) (onShellEnergy_contDiff m hm).continuous g hg hgs
  refine ⟨SchwartzMap.compCLMOfContinuousLinearEquiv ℂ massShellCoordinates F, ?_⟩
  intro p
  change F (massShellCoordinates (massShellEmbed m hm p)) = g p
  rw [massShellCoordinates_embed]
  exact hF p

/-- A compact smooth complex wave packet is the complex linear combination of
    the restrictions of two real-valued Schwartz spacetime test functions. -/
theorem exists_real_massShellRestrictionFn_decomposition (m : ℝ) (hm : 0 < m)
    (g : EuclideanSpace ℝ (Fin 3) → ℂ) (hg : HasCompactSupport g)
    (hgs : ContDiff ℝ ∞ g) :
    ∃ f₁ f₂ : SchwartzSpace4, ∀ p,
      massShellRestrictionFn m hm f₁ p + Complex.I * massShellRestrictionFn m hm f₂ p = g p := by
  obtain ⟨F, hF⟩ := exists_schwartz_massShell_extension m hm g hg hgs
  let f := FourierTransform.fourier F
  let f₁ : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.reCLM f
  let f₂ : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.imCLM f
  have hdecomp : f = toComplexSchwartz f₁ + Complex.I • toComplexSchwartz f₂ := by
    change f = f₁.postcompCLM Complex.ofRealCLM + Complex.I • f₂.postcompCLM Complex.ofRealCLM
    ext x
    simp only [SchwartzMap.add_apply, SchwartzMap.postcompCLM_apply,
      Complex.ofRealCLM_apply, SchwartzMap.smul_apply, smul_eq_mul]
    rw [mul_comm]
    exact (Complex.re_add_im (f x)).symm
  have hInv : FourierTransform.fourierInv (toComplexSchwartz f₁) +
      Complex.I • FourierTransform.fourierInv (toComplexSchwartz f₂) = F := by
    rw [← FourierTransform.fourierInv_smul, ← FourierTransform.fourierInv_add, ← hdecomp]
    exact FourierTransform.fourierInv_fourier_eq F
  refine ⟨f₁, f₂, fun p => ?_⟩
  have h := congr_fun (congr_arg SchwartzMap.toFun hInv) (massShellEmbed m hm p)
  change massShellRestrictionFn m hm f₁ p +
    Complex.I * massShellRestrictionFn m hm f₂ p = F (massShellEmbed m hm p) at h
  exact h.trans (hF p)

/-- The bounded positive mass-shell density makes every compact spatial set
    finite in mass-shell measure. -/
noncomputable instance massShellMeasure_isFiniteMeasureOnCompacts (m : ℝ) (hm : 0 < m) :
    MeasureTheory.IsFiniteMeasureOnCompacts (massShellMeasure m hm) := by
  letI := MeasureTheory.IsFiniteMeasureOnCompacts.smul
    (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin 3)))
    (c := ENNReal.ofReal (1 / (2 * m))) ENNReal.ofReal_ne_top
  constructor
  intro K hK
  exact lt_of_le_of_lt (massShellMeasure_le_smul_volume m hm K) hK.measure_lt_top

/-- Every one-particle vector represented by a compact smooth function already
    lies in the algebraic complex span of real test-function restrictions. -/
theorem mem_span_massShellRestriction_of_compact_smooth (m : ℝ) (hm : 0 < m)
    (ψ : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))
    (g : EuclideanSpace ℝ (Fin 3) → ℂ)
    (hψ : ⇑ψ =ᵐ[massShellMeasure m hm] g)
    (hg : HasCompactSupport g) (hgs : ContDiff ℝ ∞ g) :
    ψ ∈ Submodule.span ℂ (Set.range (massShellRestriction m hm)) := by
  obtain ⟨f₁, f₂, hf⟩ := exists_real_massShellRestrictionFn_decomposition m hm g hg hgs
  let u₁ : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f₁
  let u₂ : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f₂
  have heq : ψ = massShellRestriction m hm f₁ + Complex.I • massShellRestriction m hm f₂ := by
    change ψ = u₁ + Complex.I • u₂
    apply MeasureTheory.Lp.ext
    filter_upwards [hψ, MeasureTheory.Lp.coeFn_add u₁ (Complex.I • u₂),
      MeasureTheory.Lp.coeFn_smul Complex.I u₂,
      (massShellRestrictionFn_memLp m hm f₁).coeFn_toLp,
      (massShellRestrictionFn_memLp m hm f₂).coeFn_toLp] with p hψp hadd hsmul h₁ h₂
    change u₁ p = massShellRestrictionFn m hm f₁ p at h₁
    change u₂ p = massShellRestrictionFn m hm f₂ p at h₂
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] at hadd hsmul
    calc
      ψ p = g p := hψp
      _ = massShellRestrictionFn m hm f₁ p + Complex.I *
        massShellRestrictionFn m hm f₂ p := (hf p).symm
      _ = u₁ p + Complex.I * u₂ p := by rw [h₁, h₂]
      _ = u₁ p + (Complex.I • u₂) p := by rw [hsmul]
      _ = (u₁ + Complex.I • u₂) p := hadd.symm
  rw [heq]
  let S : Submodule ℂ (OneParticleSpace m hm) :=
    Submodule.span ℂ (Set.range (massShellRestriction m hm))
  have h₁ : massShellRestriction m hm f₁ ∈ S := Submodule.subset_span ⟨f₁, rfl⟩
  have h₂ : massShellRestriction m hm f₂ ∈ S := Submodule.subset_span ⟨f₂, rfl⟩
  exact S.add_mem h₁ (S.smul_mem Complex.I h₂)

/-- The complex span of the mass-shell restrictions of real Schwartz test
    functions is dense in the actual one-particle Hilbert space. -/
theorem massShellRestriction_dense_span (m : ℝ) (hm : 0 < m) :
    (Submodule.span ℂ (Set.range (massShellRestriction m hm))).topologicalClosure = ⊤ := by
  apply Submodule.dense_iff_topologicalClosure_eq_top.mp
  have hd := MeasureTheory.Lp.dense_hasCompactSupport_contDiff
    (μ := massShellMeasure m hm) (F := ℂ) (p := 2) (by norm_num)
  apply hd.mono
  intro ψ hψ
  obtain ⟨g, hψg, hg, hgs⟩ := hψ
  exact mem_span_massShellRestriction_of_compact_smooth m hm ψ g hψg hg hgs

/-- Continuous complex-linear operators on the one-particle space are determined
    by their values on restrictions of real spacetime test functions. -/
theorem massShellRestriction_ext (m : ℝ) (hm : 0 < m)
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]
    {T S : OneParticleSpace m hm →L[ℂ] E}
    (h : ∀ f : SchwartzSpace4, T (massShellRestriction m hm f) =
      S (massShellRestriction m hm f)) : T = S := by
  apply ContinuousLinearMap.ext_on
    (Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm))
  rintro _ ⟨f, rfl⟩
  exact h f

/-- The Segal field operator as a plain function on Fock space:
    φ(f)(Ψ) = a(f̃_m) Ψ + a†(f̃_m) Ψ

    where f̃_m = massShellRestriction m hm f is the Fourier transform of f
    restricted to the mass shell, and a, a† are the Fock space annihilation
    and creation operators.

    This is the actual quantum field operator for the free scalar field.
    It maps n-particle states to superpositions of (n-1)- and (n+1)-particle
    states. It is the underlying function of `freeScalarField`'s `fieldMap` on the
    finite-particle domain (see `segalFieldFn_map_add`, `segalFieldFn_smul`).

    -- gemini-suggest: To rigorously define the `fieldMap`, prove that `segalFieldFn`
    -- is linear by showing that the `Memℓp` condition in `creation` and `annihilation`
    -- is always satisfied on the "finite particle" subspace $\bigoplus_{n=0}^\infty S^n(h)$.
    -- Promoted `fieldMap` to a `LinearMap` on this dense subspace. For commutation
    -- relations, prove that $[\phi(f), \phi(g)] = i \Delta_m(f, g) I$ by expanding
    -- $\phi(f) = a(f_{on}) + a^\dagger(f_{on})$ and using the Fock space CCR:
    -- $[a(f), a^\dagger(g)] = \langle f, g \rangle_{L^2(d\Omega_m)}$. Verify that the
    -- imaginary part of the inner product corresponds to the Pauli-Jordan propagator.
    -- STATUS: ACCEPTED — Correct, this is the path to making fieldMap work.

    **Physics:** φ(f) creates and annihilates a particle with wave packet f̃_m.
    The operator a(h) + a†(h) is self-adjoint for any h in the one-particle space,
    since the Fock space adjoint of a(h) is a†(h). This gives the correct two-point
    function ⟨Ω, φ(f)φ(g)Ω⟩ = ⟨f̃_m, g̃_m⟩_{L²(dΩ_m)}.

    **Convention note:** Earlier versions used a†(star f̃_m) (i.e., creation with the
    conjugated wavefunction), but this breaks self-adjointness for complex f̃ and
    gives the wrong two-point function. The correct convention per Reed & Simon Vol. II,
    §X.7 and Glimm & Jaffe Ch. 3 is a(h) + a†(h) with the SAME vector h.

    **Reference:** Reed & Simon Vol. II, §X.7; Glimm & Jaffe Ch. 3 -/
noncomputable def segalFieldFn (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    ScalarFockSpace m hm → ScalarFockSpace m hm :=
  fun Ψ =>
    BoseFockSpace.annihilation (OneParticleSpace m hm) (massShellRestriction m hm f) Ψ +
    BoseFockSpace.creation (OneParticleSpace m hm)
      (massShellRestriction m hm f) Ψ


/-- **The common domain of the free scalar field (session 904):** the
    finite-particle states, the natural dense domain on which the Segal field
    is genuinely linear.

    Until s904 the domain was `⊤`, carried by the private axiom
    `freeScalarField_fieldMap_map_add_axiom` asserting additivity of
    `segalFieldFn` on ALL of Fock space. That axiom was KERNEL-REFUTED
    (`freeScalarField_fieldMap_map_add_yields_false` below; `prop-2026-09-09-002`,
    Mischa's option (a)): additivity fails off the summable class because the
    `dite (Memℓp …)` guard inside `creation`/`annihilation` is homogeneous but
    not additive. The domain is now the one the old docstring itself named as
    "the natural finite-particle-state domain", and additivity there is the
    theorem `segalFieldFn_map_add`.

    A `def` (not an `abbrev`) so that the `ScalarFockSpace`/`BoseFockSpace`
    instance-path mismatch observed in s904 (`rw` fails across the two `SMul`
    paths; `exact` at default transparency works) is confined to one place. -/
noncomputable def scalarFPDomain (m : ℝ) (hm : 0 < m) : Submodule ℂ (ScalarFockSpace m hm) :=
  BoseFockSpace.finiteParticle (OneParticleSpace m hm)

/-- The Segal field preserves the finite-particle domain. -/
theorem segalFieldFn_mem_fp (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {Ψ : ScalarFockSpace m hm} (hΨ : Ψ ∈ scalarFPDomain m hm) :
    segalFieldFn m hm f Ψ ∈ scalarFPDomain m hm :=
  Submodule.add_mem _
    (BoseFockSpace.annihilation_mem_finiteParticle _ _ hΨ)
    (BoseFockSpace.creation_mem_finiteParticle _ _ hΨ)


/-- There exists a nonzero complex Schwartz function at any given point.
    Uses `exists_contDiff_tsupport_subset` to get a smooth bump function with value 1
    at the point, then embeds it into ℂ via `Complex.ofRealCLM`. -/
private lemma exists_schwartz_ne_zero_at (x₀ : EuclideanSpace ℝ (Fin 4)) :
    ∃ h : SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ, h x₀ ≠ 0 := by
  obtain ⟨g, _, hg_compact, hg_smooth, _, hg_one⟩ :=
    exists_contDiff_tsupport_subset (s := Set.univ) (x := x₀) (n := ⊤) (by exact Filter.univ_mem)
  refine ⟨(hg_compact.toSchwartzMap hg_smooth).postcompCLM Complex.ofRealCLM, ?_⟩
  simp only [SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply]
  change ¬(Complex.ofReal (g x₀) = 0); rw [hg_one]
  exact Complex.ofReal_ne_zero.mpr one_ne_zero

/-- If `massShellRestrictionFn` is nonzero at some point, then the L² element
    `massShellRestriction` is nonzero. Uses `Continuous.ae_eq_iff_eq` with
    `massShellMeasure_isOpenPosMeasure` to turn ae equality into pointwise equality. -/
private lemma massShellRestriction_ne_zero_of_fn_ne_zero (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    (p₀ : EuclideanSpace ℝ (Fin 3)) (hp₀ : massShellRestrictionFn m hm f p₀ ≠ 0) :
    massShellRestriction m hm f ≠ 0 := by
  intro heq; apply hp₀
  have hcont := massShellRestrictionFn_continuous m hm f
  have hae : massShellRestrictionFn m hm f =ᵐ[massShellMeasure m hm] 0 := by
    have h1 := MeasureTheory.MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm f)
    have h2 : (massShellRestriction m hm f :
        MeasureTheory.Lp ℂ 2 (massShellMeasure m hm)) = 0 := heq
    change (MeasureTheory.MemLp.toLp _ _) = 0 at h2
    rw [h2] at h1
    exact h1.symm.trans (MeasureTheory.Lp.coeFn_zero _ _ _)
  exact congr_fun
    ((Continuous.ae_eq_iff_eq (massShellMeasure m hm) hcont continuous_const).mp hae) p₀

/-- There exists a Schwartz test function whose mass shell restriction is nonzero.

    **Proof strategy:** The inverse Fourier transform is a bijection on Schwartz space.
    Pick any nonzero complex Schwartz function h at the mass shell point (m,0,0,0).
    Take g = 𝓕 h (so 𝓕⁻ g = h), decompose g into real + i·imaginary parts (both real
    Schwartz functions). By linearity of 𝓕⁻,
    𝓕⁻(toComplexSchwartz(Re g)) + i·𝓕⁻(toComplexSchwartz(Im g))
    evaluates to h at the mass shell point, which is nonzero. So at least one of the
    two real Schwartz functions has a nonzero mass shell restriction. (s919: the
    roles of 𝓕 and 𝓕⁻ swapped with the sign repair of `massShellRestrictionFn`.)

    **Reference:** Reed & Simon Vol. II, §X.7 -/
theorem massShellRestriction_nonzero (m : ℝ) (hm : 0 < m) :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 := by
  -- Step 1: Pick h nonzero at mass shell point x₀ = (m, 0, 0, 0)
  obtain ⟨h, hh⟩ := exists_schwartz_ne_zero_at (massShellEmbed m hm 0)
  -- Step 2: g = 𝓕 h, so 𝓕⁻ g = h
  set g := FourierTransform.fourier h
  -- Step 3: Decompose into real/imaginary Schwartz parts
  set g_re : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.reCLM g
  set g_im : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.imCLM g
  set a := toComplexSchwartz g_re
  set b := toComplexSchwartz g_im
  -- Decomposition: g = a + I • b  (since z = ofReal(re z) + I * ofReal(im z))
  have hdecomp : g = a + Complex.I • b := by
    change g = g_re.postcompCLM Complex.ofRealCLM + Complex.I • g_im.postcompCLM Complex.ofRealCLM
    ext x; simp [SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply]
    rw [mul_comm]; exact (Complex.re_add_im (g x)).symm
  -- Step 4: By linearity of 𝓕⁻, 𝓕⁻ a + I • 𝓕⁻ b = h
  have hFg : FourierTransform.fourierInv a + Complex.I • FourierTransform.fourierInv b = h := by
    have h1 : FourierTransform.fourierInv g = h := FourierTransform.fourierInv_fourier_eq h
    have h2 : FourierTransform.fourierInv g =
        FourierTransform.fourierInv a + Complex.I • FourierTransform.fourierInv b := by
      conv_lhs => rw [hdecomp]
      rw [FourierTransform.fourierInv_add, FourierTransform.fourierInv_smul]
    rw [← h1, h2]
  -- Step 5: Evaluate at mass shell point — at least one summand is nonzero
  have heval : (FourierTransform.fourierInv a) (massShellEmbed m hm 0) +
      Complex.I * (FourierTransform.fourierInv b) (massShellEmbed m hm 0) =
      h (massShellEmbed m hm 0) := by
    have := congr_fun (congr_arg SchwartzMap.toFun hFg) (massShellEmbed m hm 0)
    change (FourierTransform.fourierInv a) (massShellEmbed m hm 0) +
      Complex.I • (FourierTransform.fourierInv b) (massShellEmbed m hm 0) =
      h (massShellEmbed m hm 0) at this
    simpa only [smul_eq_mul] using this
  by_cases hre : (FourierTransform.fourierInv a) (massShellEmbed m hm 0) ≠ 0
  · exact ⟨g_re, massShellRestriction_ne_zero_of_fn_ne_zero m hm g_re 0 hre⟩
  · push_neg at hre
    have him : (FourierTransform.fourierInv b) (massShellEmbed m hm 0) ≠ 0 := fun h0 =>
      hh (by rw [← heval, hre, h0, mul_zero, zero_add])
    exact ⟨g_im, massShellRestriction_ne_zero_of_fn_ne_zero m hm g_im 0 him⟩


/-- **The segalFieldFn applied to the vacuum equals creation of the
    mass shell restriction applied to the vacuum.**

    This follows from annihilation killing the vacuum:
    φ(f)|0⟩ = (a(f̃) + a†(f̃))|0⟩ = 0 + a†(f̃)|0⟩ = a†(f̃)|0⟩. -/
theorem segalFieldFn_vacuum (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    segalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
    BoseFockSpace.creation (OneParticleSpace m hm)
      (massShellRestriction m hm f)
      (BoseFockSpace.vacuum (OneParticleSpace m hm)) := by
  exact BoseFockSpace.segalField_vacuum (massShellRestriction m hm f)


/-! ### Test-function ℝ-linearity of mass-shell restriction -/

/-- `toComplexSchwartz` maps the zero Schwartz function to zero. -/
theorem toComplexSchwartz_zero :
    toComplexSchwartz (0 : SchwartzSpace4) = 0 := by
  ext x
  change Complex.ofRealCLM ((0 : SchwartzSpace4) x) = 0
  simp

/-- `toComplexSchwartz` is additive. -/
theorem toComplexSchwartz_add (f g : SchwartzSpace4) :
    toComplexSchwartz (f + g) = toComplexSchwartz f + toComplexSchwartz g := by
  ext x
  change Complex.ofRealCLM ((f + g) x) =
    Complex.ofRealCLM (f x) + Complex.ofRealCLM (g x)
  simp

/-- `toComplexSchwartz` commutes with negation. -/
theorem toComplexSchwartz_neg (f : SchwartzSpace4) :
    toComplexSchwartz (-f) = -toComplexSchwartz f := by
  ext x
  change Complex.ofRealCLM ((-f) x) = -Complex.ofRealCLM (f x)
  simp

/-- `toComplexSchwartz` commutes with subtraction. -/
theorem toComplexSchwartz_sub (f g : SchwartzSpace4) :
    toComplexSchwartz (f - g) = toComplexSchwartz f - toComplexSchwartz g := by
  ext x
  change Complex.ofRealCLM ((f - g) x) =
    Complex.ofRealCLM (f x) - Complex.ofRealCLM (g x)
  simp

/-- `toComplexSchwartz` is ℝ-homogeneous (converting real scalar multiplication
    to `(r : ℂ) • ·`). -/
theorem toComplexSchwartz_smul (r : ℝ) (f : SchwartzSpace4) :
    toComplexSchwartz (r • f) = (r : ℂ) • toComplexSchwartz f := by
  ext x
  change Complex.ofRealCLM ((r • f) x) = (r : ℂ) * Complex.ofRealCLM (f x)
  simp

/-- The mass-shell restriction function of `0 : SchwartzSpace4` is identically zero. -/
theorem massShellRestrictionFn_zero (m : ℝ) (hm : 0 < m) :
    massShellRestrictionFn m hm (0 : SchwartzSpace4) = 0 := by
  ext p
  simp [massShellRestrictionFn, toComplexSchwartz_zero]

/-- The mass-shell restriction function is additive in the test function. -/
theorem massShellRestrictionFn_add (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestrictionFn m hm (f + g) =
      massShellRestrictionFn m hm f + massShellRestrictionFn m hm g := by
  ext p
  simp [massShellRestrictionFn, toComplexSchwartz_add, FourierTransform.fourierInv_add]

/-- The mass-shell restriction function commutes with negation of the test function. -/
theorem massShellRestrictionFn_neg (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestrictionFn m hm (-f) = -massShellRestrictionFn m hm f := by
  ext p
  have h := congr_fun (massShellRestrictionFn_add m hm f (-f)) p
  rw [add_neg_cancel, massShellRestrictionFn_zero] at h
  exact eq_neg_of_add_eq_zero_right h.symm

/-- The mass-shell restriction function commutes with subtraction of test functions. -/
theorem massShellRestrictionFn_sub (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestrictionFn m hm (f - g) =
      massShellRestrictionFn m hm f - massShellRestrictionFn m hm g := by
  rw [sub_eq_add_neg, massShellRestrictionFn_add, massShellRestrictionFn_neg, sub_eq_add_neg]

/-- The mass-shell restriction function is ℝ-homogeneous in the test function. -/
theorem massShellRestrictionFn_smul (m : ℝ) (hm : 0 < m) (r : ℝ) (f : SchwartzSpace4) :
    massShellRestrictionFn m hm (r • f) = (r : ℂ) • massShellRestrictionFn m hm f := by
  ext p
  unfold massShellRestrictionFn
  rw [toComplexSchwartz_smul, FourierTransform.fourierInv_smul]
  rfl

/-- The L² mass-shell restriction is additive in the test function. -/
theorem massShellRestriction_add (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestriction m hm (f + g) =
      massShellRestriction m hm f + massShellRestriction m hm g := by
  change (massShellRestrictionFn_memLp m hm (f + g)).toLp
      (massShellRestrictionFn m hm (f + g)) =
    ((massShellRestrictionFn_memLp m hm f).toLp (massShellRestrictionFn m hm f) +
     (massShellRestrictionFn_memLp m hm g).toLp (massShellRestrictionFn m hm g) :
      MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))
  rw [← MeasureTheory.MemLp.toLp_add]
  exact MeasureTheory.MemLp.toLp_congr _ _
    (Filter.EventuallyEq.of_eq (massShellRestrictionFn_add m hm f g))

/-- The L² mass-shell restriction of `0 : SchwartzSpace4` is the zero vector
    in `OneParticleSpace m hm`. -/
theorem massShellRestriction_zero (m : ℝ) (hm : 0 < m) :
    massShellRestriction m hm (0 : SchwartzSpace4) = 0 := by
  have h := massShellRestriction_add m hm 0 0
  rw [add_zero] at h
  exact add_left_cancel (h.symm.trans (add_zero _).symm)

/-- The L² mass-shell restriction commutes with negation of the test function. -/
theorem massShellRestriction_neg (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestriction m hm (-f) = -massShellRestriction m hm f := by
  have h := massShellRestriction_add m hm f (-f)
  rw [add_neg_cancel, massShellRestriction_zero] at h
  exact eq_neg_of_add_eq_zero_right h.symm

/-- The L² mass-shell restriction commutes with subtraction of test functions. -/
theorem massShellRestriction_sub (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestriction m hm (f - g) =
      massShellRestriction m hm f - massShellRestriction m hm g := by
  rw [sub_eq_add_neg, massShellRestriction_add, massShellRestriction_neg, sub_eq_add_neg]

/-- The L² mass-shell restriction is ℝ-homogeneous in the test function. -/
theorem massShellRestriction_smul (m : ℝ) (hm : 0 < m) (r : ℝ) (f : SchwartzSpace4) :
    massShellRestriction m hm (r • f) = (r : ℂ) • massShellRestriction m hm f := by
  change (massShellRestrictionFn_memLp m hm (r • f)).toLp
      (massShellRestrictionFn m hm (r • f)) =
    ((r : ℂ) • (massShellRestrictionFn_memLp m hm f).toLp (massShellRestrictionFn m hm f) :
      MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))
  rw [← MeasureTheory.MemLp.toLp_const_smul]
  exact MeasureTheory.MemLp.toLp_congr _ _
    (Filter.EventuallyEq.of_eq (massShellRestrictionFn_smul m hm r f))


#check @toComplexSchwartz_zero
#check @toComplexSchwartz_add
#check @toComplexSchwartz_neg
#check @toComplexSchwartz_sub
#check @toComplexSchwartz_smul
#check @massShellRestrictionFn_zero
#check @massShellRestrictionFn_add
#check @massShellRestrictionFn_neg
#check @massShellRestrictionFn_sub
#check @massShellRestrictionFn_smul
#check @massShellRestriction_zero
#check @massShellRestriction_add
#check @massShellRestriction_neg
#check @massShellRestriction_sub
#check @massShellRestriction_smul

example : massShellRestriction 1 one_pos (0 : SchwartzSpace4) = 0 :=
  massShellRestriction_zero 1 one_pos

assert_no_sorry OneParticleSpace
assert_no_sorry massShellMeasure
assert_no_sorry massShellEmbed_norm_le
assert_no_sorry massShellEmbed_norm_ge
assert_no_sorry massShellEmbed_polynomialBound
assert_no_sorry onShellEnergy_hasTemperateGrowth
assert_no_sorry massShellEmbed_hasTemperateGrowth
assert_no_sorry massShellRestrictionFn_memLp
assert_no_sorry onShellEnergy_sq
assert_no_sorry onShellEnergy_ge_mass
assert_no_sorry onShellEnergy_zero
assert_no_sorry onShellEnergy_eq_mass_iff
assert_no_sorry multiParticle_energy_bound
assert_no_sorry massShellDensity_pos
assert_no_sorry massShellMeasure_sigmaFinite
assert_no_sorry massShellMeasure_isOpenPosMeasure
assert_no_sorry massShellRestriction_nonzero
assert_no_sorry segalFieldFn_mem_fp
assert_pure_kernel segalFieldFn_mem_fp
assert_pure_kernel segalFieldFn_vacuum
assert_pure_kernel massShellRestriction_nonzero
assert_no_sorry toComplexSchwartz_zero
assert_no_sorry toComplexSchwartz_add
assert_no_sorry toComplexSchwartz_neg
assert_no_sorry toComplexSchwartz_sub
assert_no_sorry toComplexSchwartz_smul
assert_no_sorry massShellRestrictionFn_zero
assert_no_sorry massShellRestrictionFn_add
assert_no_sorry massShellRestrictionFn_neg
assert_no_sorry massShellRestrictionFn_sub
assert_no_sorry massShellRestrictionFn_smul
assert_no_sorry massShellRestriction_zero
assert_no_sorry massShellRestriction_add
assert_no_sorry massShellRestriction_neg
assert_no_sorry massShellRestriction_sub
assert_no_sorry massShellRestriction_smul
assert_pure_kernel toComplexSchwartz_zero
assert_pure_kernel toComplexSchwartz_add
assert_pure_kernel toComplexSchwartz_neg
assert_pure_kernel toComplexSchwartz_sub
assert_pure_kernel toComplexSchwartz_smul
assert_pure_kernel massShellRestrictionFn_zero
assert_pure_kernel massShellRestrictionFn_add
assert_pure_kernel massShellRestrictionFn_neg
assert_pure_kernel massShellRestrictionFn_sub
assert_pure_kernel massShellRestrictionFn_smul
assert_pure_kernel massShellRestriction_zero
assert_pure_kernel massShellRestriction_add
assert_pure_kernel massShellRestriction_neg
assert_pure_kernel massShellRestriction_sub
assert_pure_kernel massShellRestriction_smul
open scoped ContDiff

private def massShellControlBump : ContDiffBump (0 : EuclideanSpace ℝ (Fin 3)) :=
  ⟨1, 2, by norm_num, by norm_num⟩

/-- A concrete imaginary packet at mass one is reconstructed by real tests;
    its rest value is `I` and it vanishes outside the radius-two spatial ball. -/
theorem massShellRestriction_imaginary_packet_control :
    ∃ f₁ f₂ : SchwartzSpace4,
      (∀ p, massShellRestrictionFn 1 (by norm_num) f₁ p +
        Complex.I * massShellRestrictionFn 1 (by norm_num) f₂ p =
          Complex.I * (massShellControlBump p : ℂ)) ∧
      (massShellRestrictionFn 1 (by norm_num) f₁ 0 +
        Complex.I * massShellRestrictionFn 1 (by norm_num) f₂ 0 = Complex.I) ∧
      (∀ p, 2 ≤ ‖p‖ → massShellRestrictionFn 1 (by norm_num) f₁ p +
        Complex.I * massShellRestrictionFn 1 (by norm_num) f₂ p = 0) := by
  let g : EuclideanSpace ℝ (Fin 3) → ℂ := fun p =>
    Complex.I * (massShellControlBump p : ℂ)
  have hg : HasCompactSupport g := massShellControlBump.hasCompactSupport.comp_left
    (g := fun y : ℝ => Complex.I * (y : ℂ)) (by simp)
  have hgs : ContDiff ℝ ∞ g :=
    contDiff_const.mul (Complex.ofRealCLM.contDiff.comp massShellControlBump.contDiff)
  obtain ⟨f₁, f₂, hf⟩ := exists_real_massShellRestrictionFn_decomposition 1 (by norm_num) g hg hgs
  refine ⟨f₁, f₂, hf, ?_, ?_⟩
  · have hb : massShellControlBump 0 = 1 :=
      massShellControlBump.one_of_mem_closedBall (by
        simp [massShellControlBump, Metric.mem_closedBall])
    simpa [g, hb] using hf 0
  · intro p hp
    have hb : massShellControlBump p = 0 := massShellControlBump.zero_of_le_dist (by
      simpa [massShellControlBump, dist_zero_right] using hp)
    simpa [g, hb] using hf p

/-- At positive mass, agreement with the identity on every real test packet
    forces equality with the identity on the whole one-particle space. -/
example (T : OneParticleSpace 1 (by norm_num) →L[ℂ] OneParticleSpace 1 (by norm_num))
    (h : ∀ f, T (massShellRestriction 1 (by norm_num) f) =
      massShellRestriction 1 (by norm_num) f) : T = ContinuousLinearMap.id ℂ _ :=
  massShellRestriction_ext 1 (by norm_num) h

assert_pure_kernel massShellRestriction_imaginary_packet_control

#print axioms massShellRestriction_dense_span
assert_pure_kernel massShellMeasure_isFiniteMeasureOnCompacts
assert_pure_kernel mem_span_massShellRestriction_of_compact_smooth
assert_pure_kernel massShellRestriction_dense_span
assert_pure_kernel massShellRestriction_ext

#check massShellCoordinates
#check exists_schwartz_massShell_extension
#check exists_real_massShellRestrictionFn_decomposition
assert_pure_kernel massShellCoordinates_embed
assert_pure_kernel exists_schwartz_massShell_extension
assert_pure_kernel exists_real_massShellRestrictionFn_decomposition


end PhysProof
