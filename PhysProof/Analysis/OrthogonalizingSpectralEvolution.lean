import PhysProof.Analysis.UnboundedOperator.PhaseMultiplicationOnL2
import PhysProof.Analysis.MargolusLevitinBound
import PhysProof.Axioms.MathLibDebt
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import PhysProof.Util.AssertPureKernel

/-!
# Orthogonalizing evolution from a positive energy distribution

An arbitrary probability measure on the nonnegative energy axis, with finite
first moment, gives a normalized constant vector in its complex L² space.
Multiplication by `exp(-i t ε / ℏ)` is an actual strongly continuous unitary
group. Its survival overlap is the characteristic integral of that measure.
The finite first moment is the spectral mean energy; it does not impose the
stronger second-moment condition needed for the vector to belong to the
operator domain of the unbounded energy multiplier.

`Witness` records that this overlap vanishes at the indicated time. It does
not assume any energy-time bound. The equal two-level distribution below
provides a nonzero, exactly saturating example for every positive energy and
positive value of ℏ.
-/

noncomputable section
open MeasureTheory Filter Topology
open scoped InnerProductSpace ENNReal

namespace PhysProof.OrthogonalizingSpectralEvolution

/-- The Schrödinger phase, with energy measured above the ground state. -/
def phase (hbar t ε : ℝ) : ℂ :=
  Complex.exp (-Complex.I * ((t * ε / hbar : ℝ) : ℂ))

theorem phase_eq_phaseSymbol (hbar t ε : ℝ) :
    phase hbar t ε = UnboundedOperator.phaseSymbol (fun x : ℝ => -x / hbar) t ε := by
  unfold phase UnboundedOperator.phaseSymbol
  congr 1
  push_cast
  ring

@[simp] theorem phase_norm (hbar t ε : ℝ) : ‖phase hbar t ε‖ = 1 := by
  rw [phase_eq_phaseSymbol]
  exact UnboundedOperator.phaseSymbol_norm _ _ _

theorem measurable_phase (hbar t : ℝ) : Measurable (phase hbar t) := by
  unfold phase
  fun_prop

theorem integrable_phase (μ : Measure ℝ) [IsFiniteMeasure μ] (hbar t : ℝ) :
    Integrable (phase hbar t) μ := by
  apply (integrable_const (1 : ℝ)).mono' (measurable_phase hbar t).aestronglyMeasurable
  exact ae_of_all _ fun ε => (phase_norm hbar t ε).le

/-- The overlap amplitude for a spectral probability distribution. -/
def amplitude (μ : Measure ℝ) (hbar t : ℝ) : ℂ := ∫ ε, phase hbar t ε ∂μ

/-- A genuine spectral orthogonalization witness. The spectrum may be continuous
or unbounded; only its first moment is required to be finite. -/
def Witness (hbar E τ : ℝ) : Prop :=
  ∃ μ : Measure ℝ, IsProbabilityMeasure μ ∧ (∀ᵐ ε ∂μ, 0 ≤ ε) ∧
    Integrable (fun ε : ℝ => ε) μ ∧ (∫ ε, ε ∂μ) = E ∧ amplitude μ hbar τ = 0

section HilbertModel
variable (μ : Measure ℝ)

/-- The normalized constant vector in the spectral L² realization. -/
def state [IsProbabilityMeasure μ] : Lp ℂ 2 μ := Lp.const 2 μ 1

@[simp] theorem state_norm [IsProbabilityMeasure μ] : ‖state μ‖ = 1 := by
  simp [state, Lp.norm_const, measureReal_def]

/-- The actual bounded phase operator, defined on the whole completed L² space. -/
def evolution (hbar t : ℝ) : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ :=
  UnboundedOperator.phaseL2 (fun ε : ℝ => -ε / hbar) (by fun_prop) t

theorem evolution_coeFn (hbar t : ℝ) (f : Lp ℂ 2 μ) :
    evolution μ hbar t f =ᵐ[μ] fun ε => phase hbar t ε * f ε := by
  simpa only [evolution, phase_eq_phaseSymbol] using
    UnboundedOperator.phaseL2_coeFn (μ := μ) (fun ε : ℝ => -ε / hbar)
      (by fun_prop) t f

theorem evolution_isometry (hbar t : ℝ) : Isometry (evolution μ hbar t) :=
  UnboundedOperator.isometry_phaseL2 _ _ _

@[simp] theorem evolution_zero (hbar : ℝ) (f : Lp ℂ 2 μ) :
    evolution μ hbar 0 f = f := UnboundedOperator.phaseL2_zero _ _ _

theorem evolution_add (hbar s t : ℝ) (f : Lp ℂ 2 μ) :
    evolution μ hbar (s + t) f = evolution μ hbar s (evolution μ hbar t f) :=
  UnboundedOperator.phaseL2_add _ _ _ _ _

@[simp] theorem evolution_neg_apply (hbar t : ℝ) (f : Lp ℂ 2 μ) :
    evolution μ hbar (-t) (evolution μ hbar t f) = f :=
  UnboundedOperator.phaseL2_neg_apply _ _ _ _

theorem evolution_surjective (hbar t : ℝ) : Function.Surjective (evolution μ hbar t) := by
  intro f
  refine ⟨evolution μ hbar (-t) f, ?_⟩
  rw [← evolution_add, add_neg_cancel, evolution_zero]

/-- Each phase operator is a surjective complex linear isometry, hence unitary. -/
def unitaryEvolution (hbar t : ℝ) : Lp ℂ 2 μ ≃ₗᵢ[ℂ] Lp ℂ 2 μ :=
  LinearIsometryEquiv.ofSurjective
    { toLinearMap := (evolution μ hbar t).toLinearMap
      norm_map' := UnboundedOperator.phaseL2_norm _ _ _ }
    (evolution_surjective μ hbar t)

@[simp] theorem unitaryEvolution_apply (hbar t : ℝ) (f : Lp ℂ 2 μ) :
    unitaryEvolution μ hbar t f = evolution μ hbar t f := rfl

theorem evolution_stronglyContinuous (hbar : ℝ) (f : Lp ℂ 2 μ) :
    Continuous (fun t => evolution μ hbar t f) :=
  UnboundedOperator.continuous_phaseL2_apply _ _ _

/-- The Hilbert-space inner product is exactly the spectral phase integral. -/
theorem state_overlap [IsProbabilityMeasure μ] (hbar t : ℝ) :
    inner ℂ (state μ) (evolution μ hbar t (state μ)) = amplitude μ hbar t := by
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [Lp.coeFn_const 2 μ (1 : ℂ), evolution_coeFn μ hbar t (state μ)]
    with ε hc he
  change state μ ε = 1 at hc
  simp [he, hc]

/-- The first spectral moment is the energy expectation of the normalized state.
This statement deliberately uses the spectral quadratic form, not an unjustified
claim that the constant state is in the energy operator's domain. -/
theorem state_meanEnergy [IsProbabilityMeasure μ] :
    (∫ ε, ε * ‖state μ ε‖ ^ 2 ∂μ) = ∫ ε, ε ∂μ := by
  apply integral_congr_ae
  filter_upwards [Lp.coeFn_const 2 μ (1 : ℂ)] with ε hc
  change state μ ε = 1 at hc
  simp [hc]

end HilbertModel

@[simp] theorem amplitude_zero (μ : Measure ℝ) [IsProbabilityMeasure μ] (hbar : ℝ) :
    amplitude μ hbar 0 = 1 := by simp [amplitude, phase]

/-- Instantaneous orthogonalization is excluded by the actual unitary model,
without invoking the Margolus–Levitin bound. -/
theorem not_witness_zero_time (hbar E : ℝ) : ¬ Witness hbar E 0 := by
  rintro ⟨μ, hμ, _, _, _, horth⟩
  letI : IsProbabilityMeasure μ := hμ
  simp at horth

/-- Real and imaginary parts of the orthogonality condition are the cosine and
sine moment identities needed for the Margolus–Levitin integral argument. -/
theorem amplitude_re (μ : Measure ℝ) [IsFiniteMeasure μ] (hbar t : ℝ) :
    (amplitude μ hbar t).re = ∫ ε, Real.cos (t * ε / hbar) ∂μ := by
  calc
    _ = ∫ ε, (phase hbar t ε).re ∂μ :=
      (Complex.reCLM.integral_comp_comm (integrable_phase μ hbar t)).symm
    _ = _ := by
      apply integral_congr_ae
      exact ae_of_all _ fun ε => by
        simp [phase, Complex.exp_re, Complex.mul_re, Complex.mul_im]

theorem amplitude_im (μ : Measure ℝ) [IsFiniteMeasure μ] (hbar t : ℝ) :
    (amplitude μ hbar t).im = -(∫ ε, Real.sin (t * ε / hbar) ∂μ) := by
  calc
    _ = ∫ ε, (phase hbar t ε).im ∂μ :=
      (Complex.imCLM.integral_comp_comm (integrable_phase μ hbar t)).symm
    _ = _ := by
      rw [← integral_neg]
      apply integral_congr_ae
      exact ae_of_all _ fun ε => by
        simp [phase, Complex.exp_im, Complex.mul_re, Complex.mul_im]

theorem cosine_integral_eq_zero (μ : Measure ℝ) [IsFiniteMeasure μ] (hbar t : ℝ)
    (h : amplitude μ hbar t = 0) : (∫ ε, Real.cos (t * ε / hbar) ∂μ) = 0 := by
  rw [← amplitude_re, h]
  rfl

theorem sine_integral_eq_zero (μ : Measure ℝ) [IsFiniteMeasure μ] (hbar t : ℝ)
    (h : amplitude μ hbar t = 0) : (∫ ε, Real.sin (t * ε / hbar) ∂μ) = 0 := by
  have := amplitude_im μ hbar t
  rw [h] at this
  simpa using this.symm

/-- Equal mass at ground energy zero and excited energy `2E`. -/
def twoLevelMeasure (E : ℝ) : Measure ℝ :=
  (1 / 2 : ℝ≥0∞) • Measure.dirac 0 + (1 / 2 : ℝ≥0∞) • Measure.dirac (2 * E)

instance twoLevel_probability (E : ℝ) : IsProbabilityMeasure (twoLevelMeasure E) where
  measure_univ := by simpa [twoLevelMeasure] using ENNReal.inv_two_add_inv_two

theorem integrable_twoLevel {V : Type*} [NormedAddCommGroup V] (E : ℝ) (f : ℝ → V) :
    Integrable f (twoLevelMeasure E) := by
  unfold twoLevelMeasure
  apply Integrable.add_measure
  all_goals exact (integrable_dirac (by simp)).smul_measure (by norm_num)

theorem integral_twoLevel {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [CompleteSpace V]
    (E : ℝ) (f : ℝ → V) :
    (∫ ε, f ε ∂twoLevelMeasure E) = (1 / 2 : ℝ) • f 0 + (1 / 2 : ℝ) • f (2 * E) := by
  rw [twoLevelMeasure, integral_add_measure]
  · simp [integral_smul_measure]
  all_goals exact (integrable_dirac (by simp)).smul_measure (by norm_num)

theorem twoLevel_nonnegative (E : ℝ) (hE : 0 ≤ E) :
    ∀ᵐ ε ∂twoLevelMeasure E, 0 ≤ ε := by
  rw [twoLevelMeasure, ae_add_measure_iff]
  constructor
  all_goals apply Measure.ae_smul_measure; simp [show 0 ≤ 2 * E from mul_nonneg (by norm_num) hE]

@[simp] theorem twoLevel_mean (E : ℝ) : (∫ ε, ε ∂twoLevelMeasure E) = E := by
  rw [integral_twoLevel]
  simp only [smul_eq_mul]
  ring

theorem twoLevel_amplitude_zero (hbar E : ℝ) (hhbar : hbar ≠ 0) (hE : E ≠ 0) :
    amplitude (twoLevelMeasure E) hbar (Real.pi * hbar / (2 * E)) = 0 := by
  rw [amplitude, integral_twoLevel]
  have he : Real.pi * hbar / (2 * E) * (2 * E) / hbar = Real.pi := by
    field_simp [hhbar, hE]
  simp [phase, he, Complex.exp_neg, Complex.exp_pi_mul_I, mul_comm Complex.I]

/-- A genuine saturating spectral evolution, with no speed-limit assumption. -/
theorem twoLevel_witness (hbar E : ℝ) (hhbar : 0 < hbar) (hE : 0 < E) :
    Witness hbar E (Real.pi * hbar / (2 * E)) := by
  refine ⟨twoLevelMeasure E, inferInstance, twoLevel_nonnegative E hE.le,
    integrable_twoLevel E _, twoLevel_mean E, ?_⟩
  exact twoLevel_amplitude_zero hbar E (ne_of_gt hhbar) (ne_of_gt hE)

theorem twoLevel_action (hbar E : ℝ) (hE : E ≠ 0) :
    E * (Real.pi * hbar / (2 * E)) = Real.pi * hbar / 2 := by
  field_simp [hE]

/-- The saturated time is positive, so the witness is an actual later state. -/
theorem twoLevel_duration_pos (hbar E : ℝ) (hhbar : 0 < hbar) (hE : 0 < E) :
    0 < Real.pi * hbar / (2 * E) := by positivity

/-- The concrete normalized L² states are orthogonal at the saturated time. -/
theorem twoLevel_states_orthogonal (hbar E : ℝ) (hhbar : hbar ≠ 0) (hE : E ≠ 0) :
    inner ℂ (state (twoLevelMeasure E))
      (evolution (twoLevelMeasure E) hbar (Real.pi * hbar / (2 * E))
        (state (twoLevelMeasure E))) = 0 := by
  rw [state_overlap]
  exact twoLevel_amplitude_zero hbar E hhbar hE

/-- The evolution does not merely fix a zero vector: it moves the normalized state. -/
theorem twoLevel_state_moves (hbar E : ℝ) (hhbar : hbar ≠ 0) (hE : E ≠ 0) :
    evolution (twoLevelMeasure E) hbar (Real.pi * hbar / (2 * E))
      (state (twoLevelMeasure E)) ≠ state (twoLevelMeasure E) := by
  intro heq
  have horth := twoLevel_states_orthogonal hbar E hhbar hE
  rw [heq, inner_self_eq_zero] at horth
  have hn := state_norm (twoLevelMeasure E)
  rw [horth, norm_zero] at hn
  norm_num at hn

example : Witness 1 1 (Real.pi / 2) := by
  simpa using twoLevel_witness 1 1 (by norm_num) (by norm_num)

example : (1 : ℝ) * (Real.pi / 2) = Real.pi * 1 / 2 := by ring

example : ¬ Witness 1 1 0 := not_witness_zero_time 1 1

#check Witness
#check unitaryEvolution
#check state_overlap
assert_pure_kernel unitaryEvolution
assert_pure_kernel evolution_stronglyContinuous
assert_pure_kernel state_overlap
assert_pure_kernel state_meanEnergy
assert_pure_kernel cosine_integral_eq_zero
assert_pure_kernel sine_integral_eq_zero
assert_pure_kernel twoLevel_witness
assert_pure_kernel twoLevel_action
assert_pure_kernel not_witness_zero_time
assert_pure_kernel twoLevel_duration_pos
assert_pure_kernel twoLevel_states_orthogonal
assert_pure_kernel twoLevel_state_moves
#print axioms unitaryEvolution
#print axioms twoLevel_witness
#print axioms twoLevel_state_moves

end PhysProof.OrthogonalizingSpectralEvolution

/-! ## Public SI Carrier & Proved Margolus-Levitin Action Bound (`PhysProof.Axioms`)

Placed here in Layer L1 (`Analysis`, importing `PhysProof.Axioms.MathLibDebt` in L0
and `PhysProof.Analysis.MargolusLevitinBound` laterally in L1) so `MathLibDebt`
carries zero upward `L0 -> L1` imports while every downstream consumer sees the
exact same `PhysProof.Axioms` declarations and signatures. -/

namespace PhysProof.Axioms

/-- A normalized positive-energy spectral distribution whose actual unitary
phase evolution has zero overlap at time `τ` and finite mean energy `E`.

This replaces the historical opaque predicate with a construction, without
assuming an energy-time inequality. `OrthogonalizingSpectralEvolution` realizes
every witness in complex L², proves strong continuity and unitarity, identifies
its mean energy and overlap, and constructs an equal two-level witness for every
positive `E`. Continuous and unbounded spectra are allowed. Finite first moment
is enough; membership in the unbounded Hamiltonian's operator domain is not
silently imposed. Identifying a particular experimental system with this model
remains a separate physical premise. -/
def ArisesFromOrthogonalizingEvolution (E τ : ℝ) : Prop :=
  OrthogonalizingSpectralEvolution.Witness reducedPlanckJouleSeconds E τ

/-- Mean energy and positive orthogonalization time of a spectral unitary
quantum evolution. The `arises` field supplies actual spectral data, and the
Margolus-Levitin lower bound is proved from those data below.

Historical repairs remain relevant: s801 added the physical premise because
positivity alone implies a false bound; s919 corrected an upward-rounded
threshold to exact `h/4`. The counterexample to bare positivity is retained in
`PhysProof/Axioms/MathLibDebt.lean`.
The former unwitnessed-by-design marker is retired with the opaque predicate:
`OrthogonalizingEvolution.twoLevel` now constructs an inhabitant for every
positive mean energy. -/
structure OrthogonalizingEvolution where
  /-- Mean energy above ground state, in joules. -/
  meanEnergyJoules : ℝ
  /-- Orthogonalization time, in seconds. -/
  durationSeconds : ℝ
  /-- Mean energy is strictly positive. -/
  meanEnergyJoules_pos : 0 < meanEnergyJoules
  /-- Duration is strictly positive. -/
  durationSeconds_pos : 0 < durationSeconds
  /-- Actual spectral realization of the two parameters. -/
  arises : ArisesFromOrthogonalizingEvolution meanEnergyJoules durationSeconds

/-- The Margolus-Levitin action bound, now a theorem. The historical `_axiom`
name is retained for downstream source compatibility. Its proof integrates
`cos x ≥ 1 - (2/π)(x + sin x)` against the spectral probability measure and
uses the real and imaginary parts of the vanishing overlap. No speed-limit
inequality is included among the realization premises. -/
theorem margolus_levitin_action_lower_bound_axiom (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds := by
  rcases e.arises with ⟨μ, hμ, hpos, hint, hmean, horth⟩
  letI : MeasureTheory.IsProbabilityMeasure μ := hμ
  have hbound := Analysis.margolus_levitin_spectral_action_bound μ
    reducedPlanckJouleSeconds e.meanEnergyJoules e.durationSeconds
    reducedPlanckJouleSeconds_pos e.durationSeconds_pos.le hpos hint hmean
    (OrthogonalizingSpectralEvolution.cosine_integral_eq_zero μ _ _ horth)
    (OrthogonalizingSpectralEvolution.sine_integral_eq_zero μ _ _ horth)
  simpa only [pi_mul_reducedPlanck_div_two] using hbound

/-- Equal superposition of ground energy zero and excited energy `2E`.
This constructs actual orthogonalizing evolution, rather than requiring a
speed-limit witness as an input. -/
noncomputable def OrthogonalizingEvolution.twoLevel (E : ℝ) (hE : 0 < E) :
    OrthogonalizingEvolution where
  meanEnergyJoules := E
  durationSeconds := Real.pi * reducedPlanckJouleSeconds / (2 * E)
  meanEnergyJoules_pos := hE
  durationSeconds_pos := OrthogonalizingSpectralEvolution.twoLevel_duration_pos _ _
    reducedPlanckJouleSeconds_pos hE
  arises := OrthogonalizingSpectralEvolution.twoLevel_witness _ _
    reducedPlanckJouleSeconds_pos hE

/-- The existing threshold is attained for every positive mean energy. -/
theorem OrthogonalizingEvolution.twoLevel_action (E : ℝ) (hE : 0 < E) :
    (twoLevel E hE).meanEnergyJoules * (twoLevel E hE).durationSeconds =
      piHbarHalfJouleSeconds := by
  change E * (Real.pi * reducedPlanckJouleSeconds / (2 * E)) = _
  rw [OrthogonalizingSpectralEvolution.twoLevel_action _ _ hE.ne',
    pi_mul_reducedPlanck_div_two]

/-- Concrete nonvacuity of the carrier used by the public bound. -/
theorem orthogonalizingEvolution_nonempty : Nonempty OrthogonalizingEvolution :=
  ⟨OrthogonalizingEvolution.twoLevel 1 (by norm_num)⟩

example : (OrthogonalizingEvolution.twoLevel 1 (by norm_num)).meanEnergyJoules = 1 := rfl
example : ¬ ArisesFromOrthogonalizingEvolution 1 0 :=
  OrthogonalizingSpectralEvolution.not_witness_zero_time _ _

assert_no_sorry ArisesFromOrthogonalizingEvolution
assert_no_sorry margolus_levitin_action_lower_bound_axiom
assert_no_sorry OrthogonalizingEvolution.twoLevel
assert_no_sorry OrthogonalizingEvolution.twoLevel_action
assert_no_sorry orthogonalizingEvolution_nonempty
assert_pure_kernel ArisesFromOrthogonalizingEvolution
assert_pure_kernel margolus_levitin_action_lower_bound_axiom
assert_pure_kernel OrthogonalizingEvolution.twoLevel
assert_pure_kernel OrthogonalizingEvolution.twoLevel_action
assert_pure_kernel orthogonalizingEvolution_nonempty

end PhysProof.Axioms
end
