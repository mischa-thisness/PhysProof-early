/- @dashboard
id: classical_hom_phase_bound
label: Phase-randomized classical HOM bound
domain: quantum_info
phase: 10
difficulty: medium
blocks: hom_dip_test
blockedBy:
desc: Derives the one-half coincidence visibility ceiling for finite mixtures of nonnegative pulse energies with conditionally randomized effective phase at a balanced lossless splitter.
relevance: Makes the classical comparison model explicit. First-order incoherence alone is insufficient; a phase-controlled counterexample reaches unit visibility. Applicability to a measured apparatus requires independent phase, overlap, normalization and detector calibration.
ref: Sadana et al., Phys. Rev. A 100, 013839 (2019), equations 2-3 and Appendix A
url: https://arxiv.org/abs/1810.01297
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Two fluctuating input beams share their energy between two output ports. Randomizing the relative phase in each pulse class limits how much their joint output can fall. Averaging different pulse energies preserves the half-visibility ceiling. A phase switch restricted to two opposite settings can evade that ceiling, even though each output has the same average brightness.
confidence: 92
breaks: This is a finite classical field-response model with a specified reference setting and product-energy coincidence rule. It does not identify a laboratory source or detector with that model.
-/

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Classical HOM visibility with explicit phase assumptions

For integrated input energies X,Y and squared mode overlap q in [0,1], the
balanced lossless field-response model is I±=(X+Y)/2 ± sqrt(XYq) cos φ.
The phase φ is the EFFECTIVE interference phase, including the argument of
the mode overlap. This response law and the product-energy coincidence rule
are the model, not a derivation of Maxwell dynamics or photodetection.

A finite phase law is attached to each pulse class. Conditional first cosine
moment zero preserves the mean output normalization; conditional squared
cosine moment 1/2 bounds the dip. These are moments, not a claim that a finite
law is a continuous uniform distribution. No independence of X and Y is used.

The reference uses the same energy ensemble, integration gates and weights,
with overlap zero. C and D are mean products of integrated output energies,
not themselves normalized correlations or observed photon counts. Their
visibility agrees with normalized-correlation visibility when the common
mean-output denominator is nonzero, as proved below. Detector identification,
background subtraction and source calibration remain separate obligations.

Sadana et al., "Near-100% two-photon-like coincidence-visibility dip with classical
light and the role of complementarity", PRA 100, 013839 (2019),
https://doi.org/10.1103/PhysRevA.100.013839, equations 2-3 and Appendix A,
provide the equal-energy phase-controlled counterexample to an unrestricted
classical 50% bound. The finite unequal-energy mixture extension here is our
algebraic derivation, not an experimental value attributed to that paper.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Quantum.ClassicalHOM

open scoped BigOperators

/-- One pulse class: nonnegative integrated energies and squared mode overlap. -/
structure Pulse where
  x : ℝ
  y : ℝ
  q : ℝ
  x_nonneg : 0 ≤ x
  y_nonneg : 0 ≤ y
  q_nonneg : 0 ≤ q
  q_le_one : q ≤ 1

/-- Energy at either output without the interference term. -/
noncomputable def Pulse.center (p : Pulse) : ℝ := (p.x + p.y) / 2

/-- Squared interference amplitude; overlap is an independently supplied input. -/
noncomputable def Pulse.mixing (p : Pulse) : ℝ := p.x * p.y * p.q

/-- Integrated energy at the plus output of the balanced splitter. -/
noncomputable def Pulse.plus (p : Pulse) (φ : ℝ) : ℝ :=
  p.center + Real.sqrt p.mixing * Real.cos φ

/-- Integrated energy at the minus output of the balanced splitter. -/
noncomputable def Pulse.minus (p : Pulse) (φ : ℝ) : ℝ :=
  p.center - Real.sqrt p.mixing * Real.cos φ

#check Pulse.plus
#check Pulse.minus

theorem Pulse.mixing_nonneg (p : Pulse) : 0 ≤ p.mixing :=
  mul_nonneg (mul_nonneg p.x_nonneg p.y_nonneg) p.q_nonneg

theorem Pulse.center_nonneg (p : Pulse) : 0 ≤ p.center :=
  div_nonneg (add_nonneg p.x_nonneg p.y_nonneg) (by norm_num)

/-- Energy imbalance and imperfect overlap are both nonnegative deficits. -/
theorem Pulse.deficit_identity (p : Pulse) :
    4 * (p.center ^ 2 - p.mixing) =
      (p.x - p.y) ^ 2 + 4 * p.x * p.y * (1 - p.q) := by
  dsimp [Pulse.center, Pulse.mixing]
  ring

/-- The interference amplitude never exceeds the mean output energy. -/
theorem Pulse.mixing_le_center_sq (p : Pulse) : p.mixing ≤ p.center ^ 2 := by
  have h := mul_nonneg (mul_nonneg p.x_nonneg p.y_nonneg) (sub_nonneg.mpr p.q_le_one)
  nlinarith [p.deficit_identity, sq_nonneg (p.x - p.y)]

/-- Both output energies are nonnegative, including at maximal interference. -/
theorem Pulse.outputs_nonneg (p : Pulse) (φ : ℝ) :
    0 ≤ p.plus φ ∧ 0 ≤ p.minus φ := by
  have hc := p.center_nonneg
  have hs := Real.sq_sqrt p.mixing_nonneg
  have hs0 := Real.sqrt_nonneg p.mixing
  have hsc : Real.sqrt p.mixing ≤ p.center := by
    nlinarith [p.mixing_le_center_sq]
  have hu := mul_le_mul_of_nonneg_left (Real.cos_le_one φ) hs0
  have hl := mul_le_mul_of_nonneg_left (Real.neg_one_le_cos φ) hs0
  dsimp [Pulse.plus, Pulse.minus]
  constructor <;> nlinarith

/-- The balanced splitter preserves the total integrated input energy. -/
theorem Pulse.outputs_sum (p : Pulse) (φ : ℝ) :
    p.plus φ + p.minus φ = p.x + p.y := by
  dsimp [Pulse.plus, Pulse.minus, Pulse.center]
  ring

/-- Product-energy coincidence is derived by multiplying the two outputs. -/
theorem Pulse.outputs_product (p : Pulse) (φ : ℝ) :
    p.plus φ * p.minus φ = p.center ^ 2 - p.mixing * Real.cos φ ^ 2 := by
  have hs := Real.sq_sqrt p.mixing_nonneg
  dsimp [Pulse.plus, Pulse.minus]
  nlinarith [sq_nonneg (Real.sqrt p.mixing * Real.cos φ)]

/-- At zero overlap the product is the reference energy product, at every phase. -/
theorem Pulse.zero_overlap_product (p : Pulse) (hq : p.q = 0) (φ : ℝ) :
    p.plus φ * p.minus φ = p.center ^ 2 := by
  rw [p.outputs_product]
  simp [Pulse.mixing, hq]

/-- A normalized finite distribution of effective interference phases. -/
structure PhaseLaw (κ : Type*) [Fintype κ] where
  weight : κ → ℝ
  weight_nonneg : ∀ j, 0 ≤ weight j
  sum_weight : ∑ j, weight j = 1
  phase : κ → ℝ

variable {ι κ : Type*} [Fintype ι] [Fintype κ]

/-- Expectation with respect to the phase law. -/
noncomputable def PhaseLaw.mean (μ : PhaseLaw κ) (f : ℝ → ℝ) : ℝ :=
  ∑ j, μ.weight j * f (μ.phase j)

/-- The two moments needed here; both concern the effective overlap phase. -/
def PhaseLaw.Randomized (μ : PhaseLaw κ) : Prop :=
  μ.mean Real.cos = 0 ∧ μ.mean (fun φ => Real.cos φ ^ 2) = 1 / 2

/-- First-moment incoherence preserves the plus-port mean. -/
theorem PhaseLaw.mean_plus (μ : PhaseLaw κ) (p : Pulse)
    (h : μ.mean Real.cos = 0) : μ.mean p.plus = p.center := by
  calc
    μ.mean p.plus = (∑ j, μ.weight j) * p.center +
        Real.sqrt p.mixing * μ.mean Real.cos := by
      simp only [mean, Pulse.plus, Finset.sum_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl
      intro j _
      ring
    _ = p.center := by rw [μ.sum_weight, h]; ring

/-- First-moment incoherence preserves the minus-port mean. -/
theorem PhaseLaw.mean_minus (μ : PhaseLaw κ) (p : Pulse)
    (h : μ.mean Real.cos = 0) : μ.mean p.minus = p.center := by
  calc
    μ.mean p.minus = (∑ j, μ.weight j) * p.center -
        Real.sqrt p.mixing * μ.mean Real.cos := by
      simp only [mean, Pulse.minus, Finset.sum_mul, Finset.mul_sum, ← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro j _
      ring
    _ = p.center := by rw [μ.sum_weight, h]; ring

/-- Arbitrary phase law: coincidence depends on its second cosine moment. -/
theorem PhaseLaw.mean_product (μ : PhaseLaw κ) (p : Pulse) :
    μ.mean (fun φ => p.plus φ * p.minus φ) =
      p.center ^ 2 - p.mixing * μ.mean (fun φ => Real.cos φ ^ 2) := by
  calc
    μ.mean (fun φ => p.plus φ * p.minus φ) =
        (∑ j, μ.weight j) * p.center ^ 2 -
          p.mixing * μ.mean (fun φ => Real.cos φ ^ 2) := by
      simp only [mean, p.outputs_product, Finset.sum_mul, Finset.mul_sum,
        ← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro j _
      ring
    _ = _ := by rw [μ.sum_weight]; ring

/-- A finite classical ensemble, retaining energy-phase correlations explicitly. -/
structure Mixture (ι κ : Type*) [Fintype ι] [Fintype κ] where
  weight : ι → ℝ
  weight_nonneg : ∀ i, 0 ≤ weight i
  sum_weight : ∑ i, weight i = 1
  pulse : ι → Pulse
  phaseLaw : ι → PhaseLaw κ

/-- Same-ensemble reference at zero mode overlap. -/
noncomputable def Mixture.baseline (m : Mixture ι κ) : ℝ :=
  ∑ i, m.weight i * (m.pulse i).center ^ 2

/-- Mean product of output energies at the overlapping setting. -/
noncomputable def Mixture.coincidence (m : Mixture ι κ) : ℝ :=
  ∑ i, m.weight i * (m.phaseLaw i).mean
    (fun φ => (m.pulse i).plus φ * (m.pulse i).minus φ)

/-- Weighted energy-overlap term, before phase averaging. -/
noncomputable def Mixture.overlapEnergy (m : Mixture ι κ) : ℝ :=
  ∑ i, m.weight i * (m.pulse i).mixing

/-- Dip visibility; meaningful only for a positive baseline. -/
noncomputable def Mixture.visibility (m : Mixture ι κ) : ℝ :=
  (m.baseline - m.coincidence) / m.baseline

/-- Randomization is conditional on each pulse class, not merely marginal. -/
def Mixture.Randomized (m : Mixture ι κ) : Prop :=
  ∀ i, (m.phaseLaw i).Randomized

#check Mixture.coincidence
#check Mixture.Randomized

/-- Averaging the output product yields D minus one half the overlap energy. -/
theorem Mixture.coincidence_eq (m : Mixture ι κ) (h : m.Randomized) :
    m.coincidence = m.baseline - m.overlapEnergy / 2 := by
  unfold coincidence baseline overlapEnergy
  simp only [PhaseLaw.mean_product, (h _).2, Finset.sum_div,
    ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro i _
  ring

/-- Pulse-wise energy inequalities survive any nonnegative finite mixture. -/
theorem Mixture.overlapEnergy_bounds (m : Mixture ι κ) :
    0 ≤ m.overlapEnergy ∧ m.overlapEnergy ≤ m.baseline := by
  constructor
  · exact Finset.sum_nonneg fun i _ => mul_nonneg (m.weight_nonneg i) (m.pulse i).mixing_nonneg
  · exact Finset.sum_le_sum fun i _ =>
      mul_le_mul_of_nonneg_left (m.pulse i).mixing_le_center_sq (m.weight_nonneg i)

/-- The randomized coincidence lies between half the reference and the reference. -/
theorem Mixture.coincidence_bounds (m : Mixture ι κ) (h : m.Randomized) :
    m.baseline / 2 ≤ m.coincidence ∧ m.coincidence ≤ m.baseline := by
  rw [m.coincidence_eq h]
  have hb := m.overlapEnergy_bounds
  constructor <;> linarith [hb.1, hb.2]

/-- Algebraic visibility identity, including Lean's totalized zero division.
Physical visibility statements below require a positive reference. -/
theorem Mixture.visibility_eq (m : Mixture ι κ) (h : m.Randomized) :
    m.visibility = m.overlapEnergy / (2 * m.baseline) := by
  rw [visibility, m.coincidence_eq h]
  ring

/-- Classical half-visibility ceiling for the specified conditionally randomized model. -/
theorem Mixture.visibility_bounds (m : Mixture ι κ) (h : m.Randomized)
    (hD : 0 < m.baseline) : 0 ≤ m.visibility ∧ m.visibility ≤ 1 / 2 := by
  rw [m.visibility_eq h]
  have hb := m.overlapEnergy_bounds
  constructor
  · exact div_nonneg hb.1 (by positivity)
  · apply (div_le_iff₀ (by positivity : 0 < 2 * m.baseline)).2
    linarith [hb.2]

/-- Equal first moments give one shared mean-output energy for both ports. -/
theorem Mixture.mean_outputs (m : Mixture ι κ)
    (h : ∀ i, (m.phaseLaw i).mean Real.cos = 0) :
    (∑ i, m.weight i * (m.phaseLaw i).mean (m.pulse i).plus) =
      (∑ i, m.weight i * (m.pulse i).center) ∧
    (∑ i, m.weight i * (m.phaseLaw i).mean (m.pulse i).minus) =
      (∑ i, m.weight i * (m.pulse i).center) := by
  constructor <;> apply Finset.sum_congr rfl <;> intro i _
  · rw [(m.phaseLaw i).mean_plus (m.pulse i) (h i)]
  · rw [(m.phaseLaw i).mean_minus (m.pulse i) (h i)]

/-- Remove overlap while retaining both input energies. -/
def Pulse.withoutOverlap (p : Pulse) : Pulse :=
  { p with q := 0, q_nonneg := le_refl 0, q_le_one := by norm_num }

/-- The control setting preserves the full ensemble and changes only overlap. -/
def Mixture.reference (m : Mixture ι κ) : Mixture ι κ :=
  { m with pulse := fun i => (m.pulse i).withoutOverlap }

/-- The reference coincidence is exactly D, for every conditional phase law. -/
theorem Mixture.reference_coincidence (m : Mixture ι κ) :
    m.reference.coincidence = m.baseline := by
  unfold coincidence baseline reference
  simp only [PhaseLaw.mean_product]
  simp [Pulse.withoutOverlap, Pulse.mixing, Pulse.center]

/-- The reference mean energies use the same singles denominator at both ports. -/
theorem Mixture.reference_mean_outputs (m : Mixture ι κ) :
    (∑ i, m.reference.weight i * (m.reference.phaseLaw i).mean
      (m.reference.pulse i).plus) = (∑ i, m.weight i * (m.pulse i).center) ∧
    (∑ i, m.reference.weight i * (m.reference.phaseLaw i).mean
      (m.reference.pulse i).minus) = (∑ i, m.weight i * (m.pulse i).center) := by
  constructor <;> apply Finset.sum_congr rfl <;> intro i _ <;>
    simp [reference, Pulse.withoutOverlap, PhaseLaw.mean, Pulse.plus, Pulse.minus,
      Pulse.mixing, Pulse.center, ← Finset.sum_mul, (m.phaseLaw i).sum_weight]

/-- A common nonzero singles normalization cancels from the two-setting visibility.
The normalized reference need not equal one for a fluctuating energy ensemble. -/
theorem Mixture.normalized_visibility (m : Mixture ι κ) (hD : m.baseline ≠ 0)
    (N : ℝ) (hN : N ≠ 0) :
    (m.baseline / N - m.coincidence / N) / (m.baseline / N) = m.visibility := by
  unfold visibility
  field_simp

/-- Positive reference coincidence implies a positive mean output energy. -/
theorem Mixture.mean_center_pos (m : Mixture ι κ) (hD : 0 < m.baseline) :
    0 < ∑ i, m.weight i * (m.pulse i).center := by
  have hn i (_ : i ∈ Finset.univ) : 0 ≤ m.weight i * (m.pulse i).center ^ 2 :=
    mul_nonneg (m.weight_nonneg i) (sq_nonneg _)
  obtain ⟨i, hi, hp⟩ := (Finset.sum_pos_iff_of_nonneg hn).mp hD
  have hiw : 0 < m.weight i := by
    rcases mul_pos_iff.mp hp with h | h
    · exact h.1
    · linarith [m.weight_nonneg i]
  have hic : 0 < (m.pulse i).center := by
    rcases mul_pos_iff.mp hp with h | h
    · nlinarith [(m.pulse i).center_nonneg]
    · linarith [m.weight_nonneg i]
  apply (Finset.sum_pos_iff_of_nonneg
    (fun j _ => mul_nonneg (m.weight_nonneg j) (m.pulse j).center_nonneg)).2
  exact ⟨i, hi, mul_pos hiw hic⟩

/-- Algebraic normalization by the squared mean center energy, positive whenever D is.
Identification with actual singles requires the first-moment premise below. -/
theorem Mixture.normalized_visibility_of_positive_baseline (m : Mixture ι κ)
    (hD : 0 < m.baseline) :
    let N := (∑ i, m.weight i * (m.pulse i).center) ^ 2
    0 < N ∧ (m.baseline / N - m.coincidence / N) / (m.baseline / N) =
      m.visibility := by
  have hp := sq_pos_of_pos (m.mean_center_pos hD)
  exact ⟨hp, m.normalized_visibility (ne_of_gt hD) _ (ne_of_gt hp)⟩

/-- Actual product of the two mean output energies, as in normalized correlation. -/
noncomputable def Mixture.singlesProduct (m : Mixture ι κ) : ℝ :=
  (∑ i, m.weight i * (m.phaseLaw i).mean (m.pulse i).plus) *
    (∑ i, m.weight i * (m.phaseLaw i).mean (m.pulse i).minus)

/-- The zero-overlap reference and dip have identical actual singles normalization. -/
theorem Mixture.singlesProduct_eq (m : Mixture ι κ)
    (h : ∀ i, (m.phaseLaw i).mean Real.cos = 0) :
    m.singlesProduct = (∑ i, m.weight i * (m.pulse i).center) ^ 2 ∧
    m.reference.singlesProduct = (∑ i, m.weight i * (m.pulse i).center) ^ 2 := by
  have hm := m.mean_outputs h
  have hr := m.reference_mean_outputs
  unfold singlesProduct
  rw [hm.1, hm.2, hr.1, hr.2]
  constructor <;> ring

/-- Operational normalization bridge: compute each correlation with its actual
mean-output product, then form visibility. Only the first phase moment is needed
for this equality; the second moment is used separately for the half bound. -/
theorem Mixture.correlation_visibility_eq (m : Mixture ι κ)
    (h : ∀ i, (m.phaseLaw i).mean Real.cos = 0) (hD : 0 < m.baseline) :
    0 < m.singlesProduct ∧ 0 < m.reference.singlesProduct ∧
    ((m.reference.coincidence / m.reference.singlesProduct) -
      (m.coincidence / m.singlesProduct)) /
      (m.reference.coincidence / m.reference.singlesProduct) = m.visibility := by
  have hn := m.singlesProduct_eq h
  have hp := m.normalized_visibility_of_positive_baseline hD
  rw [hn.1, hn.2, m.reference_coincidence]
  exact ⟨hp.1, hp.1, hp.2⟩

/-! ## Concrete models and necessity controls -/

/-- Equal-energy, fully overlapping pulse; unit energies are a normalization choice. -/
def unitPulse : Pulse := ⟨1, 1, 1, by norm_num, by norm_num, by norm_num, by norm_num⟩

/-- Four equiprobable cardinal phases realize both required conditional moments. -/
noncomputable def fourPhases : PhaseLaw (Fin 4) where
  weight := fun _ => 1 / 4
  weight_nonneg := by intro _; norm_num
  sum_weight := by norm_num [Fin.sum_univ_succ]
  phase := ![0, Real.pi / 2, Real.pi, Real.pi / 2 + Real.pi]

theorem fourPhases_randomized : fourPhases.Randomized := by
  norm_num [PhaseLaw.Randomized, PhaseLaw.mean, fourPhases, Fin.sum_univ_succ,
    Real.cos_add_pi]

/-- One pulse class with an arbitrary finite phase law. -/
def singlePulse (p : Pulse) (μ : PhaseLaw κ) : Mixture (Fin 1) κ where
  weight := fun _ => 1
  weight_nonneg := by intro _; norm_num
  sum_weight := by simp
  pulse := fun _ => p
  phaseLaw := fun _ => μ

/-- Nonvacuity and sharpness: the half-visibility ceiling is attained. -/
theorem fourPhases_attains_half :
    (singlePulse unitPulse fourPhases).Randomized ∧
    (singlePulse unitPulse fourPhases).baseline = 1 ∧
    (singlePulse unitPulse fourPhases).visibility = 1 / 2 := by
  have hr : (singlePulse unitPulse fourPhases).Randomized := fun _ => fourPhases_randomized
  refine ⟨hr, ?_, ?_⟩
  · norm_num [Mixture.baseline, singlePulse, unitPulse, Pulse.center]
  · rw [Mixture.visibility_eq _ hr]
    norm_num [Mixture.overlapEnergy, Mixture.baseline, singlePulse, unitPulse,
      Pulse.mixing, Pulse.center]

/-- Opposite phases: first-order incoherence with maximal second cosine moment. -/
noncomputable def oppositePhases : PhaseLaw (Fin 2) where
  weight := fun _ => 1 / 2
  weight_nonneg := by intro _; norm_num
  sum_weight := by norm_num [Fin.sum_univ_two]
  phase := ![0, Real.pi]

theorem oppositePhases_moments : oppositePhases.mean Real.cos = 0 ∧
    oppositePhases.mean (fun φ => Real.cos φ ^ 2) = 1 := by
  norm_num [PhaseLaw.mean, oppositePhases, Fin.sum_univ_two]

/-- Dropping the second moment permits unit visibility in the same classical model. -/
theorem first_moment_alone_counterexample :
    oppositePhases.mean Real.cos = 0 ∧
    ¬ oppositePhases.Randomized ∧
    (singlePulse unitPulse oppositePhases).baseline = 1 ∧
    (singlePulse unitPulse oppositePhases).visibility = 1 := by
  refine ⟨oppositePhases_moments.1, ?_, ?_, ?_⟩
  · intro h
    linarith [h.2, oppositePhases_moments.2]
  · norm_num [Mixture.baseline, singlePulse, unitPulse, Pulse.center]
  · norm_num [Mixture.visibility, Mixture.baseline, Mixture.coincidence,
      singlePulse, PhaseLaw.mean_product, oppositePhases_moments.2,
      unitPulse, Pulse.center, Pulse.mixing]

/-- Orthogonal cardinal phases have zero second cosine moment. -/
noncomputable def quadraturePhases : PhaseLaw (Fin 2) where
  weight := fun _ => 1 / 2
  weight_nonneg := by intro _; norm_num
  sum_weight := by norm_num [Fin.sum_univ_two]
  phase := ![Real.pi / 2, Real.pi / 2 + Real.pi]

theorem quadraturePhases_moments : quadraturePhases.mean Real.cos = 0 ∧
    quadraturePhases.mean (fun φ => Real.cos φ ^ 2) = 0 := by
  norm_num [PhaseLaw.mean, quadraturePhases, Fin.sum_univ_two, Real.cos_add_pi]

/-- Correlated pulse energies and phase laws, with uniform cardinal phase marginal. -/
noncomputable def energyPhaseCorrelated : Mixture (Fin 2) (Fin 2) where
  weight := fun _ => 1 / 2
  weight_nonneg := by intro _; norm_num
  sum_weight := by norm_num [Fin.sum_univ_two]
  pulse := ![unitPulse, ⟨1 / 2, 1 / 2, 1, by norm_num, by norm_num, by norm_num, by norm_num⟩]
  phaseLaw := ![oppositePhases, quadraturePhases]

/-- Marginal phase moments do not suffice when phase and energy are correlated. -/
theorem marginal_randomization_counterexample :
    (∑ i, energyPhaseCorrelated.weight i *
      (energyPhaseCorrelated.phaseLaw i).mean Real.cos) = 0 ∧
    (∑ i, energyPhaseCorrelated.weight i *
      (energyPhaseCorrelated.phaseLaw i).mean (fun φ => Real.cos φ ^ 2)) = 1 / 2 ∧
    energyPhaseCorrelated.baseline = 5 / 8 ∧
    energyPhaseCorrelated.coincidence = 1 / 8 ∧
    energyPhaseCorrelated.visibility = 4 / 5 := by
  norm_num [Mixture.visibility, Mixture.baseline, Mixture.coincidence,
    energyPhaseCorrelated, Fin.sum_univ_two, PhaseLaw.mean_product,
    oppositePhases_moments.1, oppositePhases_moments.2,
    quadraturePhases_moments.1, quadraturePhases_moments.2,
    unitPulse, Pulse.center, Pulse.mixing]

/-- A dark ensemble has zero reference; the positive-baseline theorem does not apply. -/
example : (singlePulse
    ⟨0, 0, 0, by norm_num, by norm_num, by norm_num, by norm_num⟩ fourPhases).baseline = 0 := by
  norm_num [Mixture.baseline, singlePulse, Pulse.center]

#check Mixture.visibility_bounds
#check fourPhases_attains_half
#check first_moment_alone_counterexample
#check marginal_randomization_counterexample

end PhysProof.Quantum.ClassicalHOM

assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Pulse.outputs_nonneg
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Pulse.outputs_product
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Mixture.visibility_bounds
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Mixture.mean_outputs
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Mixture.reference_coincidence
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Mixture.reference_mean_outputs
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Mixture.normalized_visibility
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Mixture.mean_center_pos
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.Mixture.correlation_visibility_eq
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.fourPhases_attains_half
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.first_moment_alone_counterexample
assert_pure_kernel PhysProof.Quantum.ClassicalHOM.marginal_randomization_counterexample
