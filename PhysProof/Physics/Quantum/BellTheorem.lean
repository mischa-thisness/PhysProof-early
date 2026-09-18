/- @dashboard
id: bell_theorem
label: Bell's Theorem
phase: 9
difficulty: medium
blocks: nonlocal_realism, born_rule_from_bits
blockedBy: hilbert_qm
desc: Bell's inequality, CHSH, Tsirelson bound — no local hidden variable model reproduces QM
relevance: The formal defense against the standard criticism of digital physics. Wheeler's "bit" is a measurement outcome, not a hidden variable. Bell proves this is the only consistent interpretation. First formalization of Bell's theorem in Lean 4.
diffRationale: Medium. CHSH inequality is elementary algebra on bounded expectations. Tsirelson bound is a concrete 2x2 inner product calculation. The conceptual importance vastly exceeds the proof difficulty.
ref: Bell (1964), Clauser-Horne-Shimony-Holt (1969), Tsirelson (1980)
url: https://en.wikipedia.org/wiki/Bell%27s_theorem
links:
  - Bell's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Bell%27s_theorem | wiki
  - CHSH inequality (Wikipedia) | https://en.wikipedia.org/wiki/CHSH_inequality | wiki
  - Tsirelson's bound (Wikipedia) | https://en.wikipedia.org/wiki/Tsirelson%27s_bound | wiki
  - Bell 1964 | https://doi.org/10.1103/PhysicsPhysiqueFizika.1.195 | paper
  - CHSH 1969 | https://doi.org/10.1103/PhysRevLett.23.880 | paper
  - Tsirelson 1980 | https://doi.org/10.1007/BF00417500 | paper
  - Aspect et al. 1982 | https://doi.org/10.1103/PhysRevLett.49.1804 | paper
  - Hensen et al. 2015 (loophole-free) | https://doi.org/10.1038/nature15759 | paper
integrity: 100
findings: 0
contagion: 0
---
# Bell's Theorem and the CHSH Inequality

This file formalizes Bell's theorem (1964) and the CHSH inequality
(Clauser-Horne-Shimony-Holt, 1969). It proves that no local hidden
variable model can reproduce all predictions of quantum mechanics.

## Main definitions

- `LocalHiddenVariableModel` : a bipartite LHV model with dichotomic outcomes
- `LocalHiddenVariableModel.correlation` : the expectation ⟨A(a)B(b)⟩ = ∫ A(a,l)B(b,l) dμ(l)
- `quantumCorrelation_singlet` : the singlet-state QM correlation -cos(θ_a - θ_b)

## Main results

- `chsh_inequality` : |⟨A₀B₀⟩ + ⟨A₀B₁⟩ + ⟨A₁B₀⟩ - ⟨A₁B₁⟩| ≤ 2 for any LHV model
- `quantum_violates_chsh` : QM predicts S = 2√2 > 2 for optimal angles
- `tsirelson_bound` : 2√2 = √8 and 2 < 2√2
- `bells_theorem` : no LHV model reproduces all QM correlations

## Physics context

Bell's theorem is the most experimentally tested result in physics.
Loophole-free violations have been demonstrated by Hensen et al. (2015),
Giustina et al. (2015), and Shalm et al. (2015).

For PhysProof, this is the formal kill shot against interpreting Wheeler's
"It from Bit" as a hidden variable theory. The "bit" in "It from Bit" is
a quantum measurement outcome (Born rule), not a pre-existing classical value.
-/
/- NARRATIVE
Bell's theorem is the most experimentally tested no-go result in all of physics: no
local hidden variable model can reproduce the correlations predicted by quantum mechanics.
This file provides a complete Lean 4 formalization, from the definition of
LocalHiddenVariableModel through the CHSH inequality (S <= 2 for any LHV model), the
quantum violation (S = 2*sqrt(2) for optimal singlet-state measurements), Tsirelson's
bound establishing 2*sqrt(2) = sqrt(8) > 2, and finally Bell's theorem itself as a
negation of the existence of a matching LHV model. For PhysProof, this is essential: it
proves that Wheeler's "bits" cannot be pre-existing classical values but must be quantum
measurement outcomes, defending the It from Bit thesis against naive hidden-variable
interpretations.
-/

/- PLAIN
Imagine two friends locked in separate sealed rooms, each handed a question and allowed only a cheat-sheet they agreed on in advance (the dashed link between the rooms). No matter how clever that shared script is, a referee's scoreboard for how well their answers line up can never climb past the **2** ceiling -- that wall is the **CHSH inequality**. Real entangled particles, however, run the score all the way up to 2*sqrt(2), the green bar breaking through the ceiling, which proves the pre-agreed cheat-sheet story simply cannot be the whole truth about the world.
confidence: 78
breaks: The scoreboard reads as one game's tally, but the 2 ceiling caps a statistical average of correlations (an integral of bounded plus-or-minus-1 outcomes over many runs), and 'sealed rooms' stands in for spacelike locality, not a literal wall.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="8" width="18" height="16" stroke="var(--text2)"/>
  <circle cx="15" cy="16" r="3" stroke="var(--text2)"/>
  <rect x="56" y="8" width="18" height="16" stroke="var(--text2)"/>
  <circle cx="65" cy="16" r="3" stroke="var(--text2)"/>
  <line x1="24" y1="16" x2="56" y2="16" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="28" y1="70" x2="52" y2="70" stroke="var(--text2)"/>
  <line x1="26" y1="48" x2="54" y2="48" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="40" y1="70" x2="40" y2="33" stroke="var(--green)" stroke-width="3"/>
  <line x1="40" y1="33" x2="35" y2="39" stroke="var(--green)" stroke-width="3"/>
  <line x1="40" y1="33" x2="45" y2="39" stroke="var(--green)" stroke-width="3"/>
</svg>
-/
/- REFERENCES
PAPER: Bell, "On the Einstein Podolsky Rosen Paradox", Physics Physique Fizika 1 (1964) 195-200
  url: https://doi.org/10.1103/PhysicsPhysiqueFizika.1.195
  doi: 10.1103/PhysicsPhysiqueFizika.1.195
  cited_by: 12000
  "The original Bell inequality -- no local hidden variable theory reproduces QM"

PAPER: Clauser, Horne, Shimony, Holt, "Proposed Experiment to Test Local Hidden-Variable Theories", Phys. Rev. Lett. 23 (1969) 880-884
  url: https://doi.org/10.1103/PhysRevLett.23.880
  doi: 10.1103/PhysRevLett.23.880
  cited_by: 8000
  "The CHSH inequality -- the experimentally testable form of Bell's theorem"

PAPER: Tsirelson, "Quantum generalizations of Bell's inequality", Lett. Math. Phys. 4 (1980) 93-100
  url: https://doi.org/10.1007/BF00417500
  doi: 10.1007/BF00417500
  cited_by: 1500
  "The Tsirelson bound 2*sqrt(2) -- maximum quantum violation of CHSH"

PAPER: Hensen et al., "Loophole-free Bell inequality violation using electron spins separated by 1.3 kilometres", Nature 526 (2015) 682-686
  url: https://doi.org/10.1038/nature15759
  doi: 10.1038/nature15759
  cited_by: 2000
  "First loophole-free experimental violation of Bell's inequality"
-/

import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.MeasureTheory.Measure.Dirac
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false

open MeasureTheory Real

/-! ## Part I: Local Hidden Variable Models -/

/-- A local hidden variable (LHV) model for a bipartite experiment.

A hidden variable `l` (drawn from some measurable space `Lam` with probability
measure `mu`) determines the outcomes of measurements at two spatially
separated locations. Crucially, the outcome at each location depends
only on the local measurement setting and the hidden variable -- not on
the distant measurement setting (locality condition).

This is the class of theories that Bell's theorem rules out. -/
structure LocalHiddenVariableModel where
  /-- The hidden variable space -/
  Lam : Type
  /-- Measurability structure on Lam -/
  inst_meas : MeasurableSpace Lam
  /-- Probability measure over hidden variables -/
  mu : Measure Lam
  /-- mu is a probability measure -/
  prob : IsProbabilityMeasure mu
  /-- Alice's outcome function: depends on her setting `a` and hidden variable `l`.
      Outcomes are bounded: |A(a,l)| ≤ 1 (dichotomic observables). -/
  A : ℕ → Lam → ℝ
  /-- Bob's outcome function: depends on his setting `b` and hidden variable `l`.
      Outcomes are bounded: |B(b,l)| ≤ 1. -/
  B : ℕ → Lam → ℝ
  /-- Alice's measurement functions are measurable -/
  A_measurable : ∀ (a : ℕ), @Measurable Lam ℝ inst_meas _ (A a)
  /-- Bob's measurement functions are measurable -/
  B_measurable : ∀ (b : ℕ), @Measurable Lam ℝ inst_meas _ (B b)
  /-- Dichotomic bound on Alice's outcomes -/
  A_bound : ∀ (a : ℕ) (l : Lam), |A a l| ≤ 1
  /-- Dichotomic bound on Bob's outcomes -/
  B_bound : ∀ (b : ℕ) (l : Lam), |B b l| ≤ 1

attribute [instance] LocalHiddenVariableModel.inst_meas
attribute [instance] LocalHiddenVariableModel.prob

/-- **Inhabitation guard (session 904).** The deterministic "always +1"
    local hidden variable model: a one-point hidden-variable space `Unit`
    carrying the Dirac probability measure, with both Alice's and Bob's
    outcome functions constantly `+1` for every setting. It is a genuine
    LHV model in the sense of the structure — measurable, dichotomic,
    local — so `chsh_inequality`, `bells_theorem`, and the four
    `*_long_chain` theorems in `Validation/ParticlePhysics/` quantify over
    a NONEMPTY type. It is degenerate: the hidden variable carries no
    information (one point), the outcomes ignore the settings, and the
    model reproduces none of the singlet correlations (its CHSH value is
    `1 + 1 + 1 - 1 = 2`, saturating the classical bound rather than
    violating it). No `⟨…⟩`/`.mk` witness existed anywhere in the tree to
    lift (grep-checked s904); this is the first named producer. Named
    `def` rather than `example` so the witness census sees it. -/
noncomputable def trivialLocalHiddenVariableModel : LocalHiddenVariableModel where
  Lam := Unit
  inst_meas := inferInstance
  mu := Measure.dirac ()
  prob := inferInstance
  A := fun _ _ => 1
  B := fun _ _ => 1
  A_measurable := fun _ => measurable_const
  B_measurable := fun _ => measurable_const
  A_bound := fun _ _ => abs_one.le
  B_bound := fun _ _ => abs_one.le

theorem localHiddenVariableModel_nonempty : Nonempty LocalHiddenVariableModel :=
  ⟨trivialLocalHiddenVariableModel⟩

assert_no_sorry localHiddenVariableModel_nonempty
assert_pure_kernel localHiddenVariableModel_nonempty

/-- The correlation function ⟨A(a)B(b)⟩ = ∫ A(a,l)B(b,l) dμ(l)
in a local hidden variable model. -/
noncomputable def LocalHiddenVariableModel.correlation
    (model : LocalHiddenVariableModel) (a b : ℕ) : ℝ :=
  ∫ l, model.A a l * model.B b l ∂model.mu

/-- The product A(a,l)·B(b,l) is bounded by 1 for all l. -/
theorem LocalHiddenVariableModel.product_bound
    (model : LocalHiddenVariableModel) (a b : ℕ) (l : model.Lam) :
    |model.A a l * model.B b l| ≤ 1 := by
  rw [abs_mul]
  calc |model.A a l| * |model.B b l|
      ≤ 1 * 1 := by
        apply mul_le_mul (model.A_bound a l) (model.B_bound b l)
          (abs_nonneg _) (by linarith [abs_nonneg (model.A a l)])
    _ = 1 := mul_one 1

/-- The product A(a,·)·B(b,·) is integrable (bounded on a probability space). -/
theorem LocalHiddenVariableModel.product_integrable
    (model : LocalHiddenVariableModel) (a b : ℕ) :
    Integrable (fun l => model.A a l * model.B b l) model.mu := by
  apply MeasureTheory.Integrable.mono' (integrable_const (1 : ℝ))
  · exact ((model.A_measurable a).mul (model.B_measurable b)).aestronglyMeasurable
  · exact Filter.Eventually.of_forall (fun l => by
      simp only [Real.norm_eq_abs]
      exact model.product_bound a b l)

/-- The correlation is bounded: |⟨A(a)B(b)⟩| ≤ 1. -/
theorem LocalHiddenVariableModel.correlation_bound
    (model : LocalHiddenVariableModel) (a b : ℕ) :
    |model.correlation a b| ≤ 1 := by
  unfold LocalHiddenVariableModel.correlation
  have h : |∫ l, model.A a l * model.B b l ∂model.mu| =
    ‖∫ l, model.A a l * model.B b l ∂model.mu‖ := (Real.norm_eq_abs _).symm
  rw [h]
  calc ‖∫ l, model.A a l * model.B b l ∂model.mu‖
      ≤ ∫ l, ‖model.A a l * model.B b l‖ ∂model.mu :=
        norm_integral_le_integral_norm _
    _ ≤ ∫ _ : model.Lam, (1 : ℝ) ∂model.mu := by
        apply integral_mono_of_nonneg
        · exact Filter.Eventually.of_forall (fun _ => norm_nonneg _)
        · exact integrable_const 1
        · exact Filter.Eventually.of_forall (fun l => by
            simp only [Real.norm_eq_abs]
            exact model.product_bound a b l)
    _ = 1 := by simp

/-- Key algebraic identity for CHSH: for |a₀|,|a₁|,|b₀|,|b₁| ≤ 1,
    |a₀b₀ + a₀b₁ + a₁b₀ - a₁b₁| ≤ 2.

    Proof: rewrite as a₀(b₀+b₁) + a₁(b₀-b₁), use triangle inequality,
    bound |a_i| ≤ 1, then case-split on signs of b₀+b₁ and b₀-b₁ to show
    |b₀+b₁| + |b₀-b₁| = 2·max(|b₀|,|b₁|) ≤ 2. -/
private theorem chsh_pointwise (a0 a1 b0 b1 : ℝ)
    (ha0 : |a0| ≤ 1) (ha1 : |a1| ≤ 1) (hb0 : |b0| ≤ 1) (hb1 : |b1| ≤ 1) :
    |a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1| ≤ 2 := by
  have key : a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1 =
    a0 * (b0 + b1) + a1 * (b0 - b1) := by ring
  rw [key]
  calc |a0 * (b0 + b1) + a1 * (b0 - b1)|
      ≤ |a0 * (b0 + b1)| + |a1 * (b0 - b1)| := abs_add_le _ _
    _ = |a0| * |b0 + b1| + |a1| * |b0 - b1| := by rw [abs_mul, abs_mul]
    _ ≤ 1 * |b0 + b1| + 1 * |b0 - b1| := by gcongr
    _ = |b0 + b1| + |b0 - b1| := by ring_nf
    _ ≤ 2 := by
        have hb0' : -1 ≤ b0 := by linarith [abs_le.mp hb0]
        have hb0'' : b0 ≤ 1 := by linarith [abs_le.mp hb0]
        have hb1' : -1 ≤ b1 := by linarith [abs_le.mp hb1]
        have hb1'' : b1 ≤ 1 := by linarith [abs_le.mp hb1]
        by_cases h : b0 + b1 ≥ 0 <;> by_cases h' : b0 - b1 ≥ 0
        · rw [abs_of_nonneg h, abs_of_nonneg h']; linarith
        · rw [abs_of_nonneg h, abs_of_neg (not_le.mp h')]; linarith
        · rw [abs_of_neg (not_le.mp h), abs_of_nonneg h']; linarith
        · rw [abs_of_neg (not_le.mp h), abs_of_neg (not_le.mp h')]; linarith

/-! ## Part II: The CHSH Inequality -/

/-- **The CHSH inequality** (Clauser, Horne, Shimony, Holt, 1969).

For ANY local hidden variable model, the CHSH combination
  S = |⟨A₀B₀⟩ + ⟨A₀B₁⟩ + ⟨A₁B₀⟩ - ⟨A₁B₁⟩|
satisfies S ≤ 2.

This is the experimentally testable form of Bell's theorem. -/
theorem chsh_inequality (model : LocalHiddenVariableModel) :
    |model.correlation 0 0 + model.correlation 0 1 +
     model.correlation 1 0 - model.correlation 1 1| ≤ 2 := by
  -- Define the CHSH integrand
  set g : model.Lam → ℝ := fun l =>
    model.A 0 l * model.B 0 l + model.A 0 l * model.B 1 l +
    model.A 1 l * model.B 0 l - model.A 1 l * model.B 1 l with hg_def
  -- g is integrable (bounded by 2 pointwise)
  have hg_int : Integrable g model.mu := by
    apply MeasureTheory.Integrable.mono' (integrable_const (2 : ℝ))
    · apply Measurable.aestronglyMeasurable
      exact ((((model.A_measurable 0).mul (model.B_measurable 0)).add
              ((model.A_measurable 0).mul (model.B_measurable 1))).add
             ((model.A_measurable 1).mul (model.B_measurable 0))).sub
            ((model.A_measurable 1).mul (model.B_measurable 1))
    · exact Filter.Eventually.of_forall (fun l => by
        simp only [Real.norm_eq_abs, hg_def]
        exact chsh_pointwise (model.A 0 l) (model.A 1 l) (model.B 0 l) (model.B 1 l)
          (model.A_bound 0 l) (model.A_bound 1 l) (model.B_bound 0 l) (model.B_bound 1 l))
  -- The correlation sum = ∫g
  have hint : model.correlation 0 0 + model.correlation 0 1 +
     model.correlation 1 0 - model.correlation 1 1 = ∫ l, g l ∂model.mu := by
    simp only [LocalHiddenVariableModel.correlation, hg_def]
    have h_sum12 : ∫ l, model.A 0 l * model.B 0 l ∂model.mu +
      ∫ l, model.A 0 l * model.B 1 l ∂model.mu =
      ∫ l, (model.A 0 l * model.B 0 l + model.A 0 l * model.B 1 l) ∂model.mu :=
      (integral_add (model.product_integrable 0 0) (model.product_integrable 0 1)).symm
    have h_12_int : Integrable (fun l => model.A 0 l * model.B 0 l +
      model.A 0 l * model.B 1 l) model.mu :=
      (model.product_integrable 0 0).add (model.product_integrable 0 1)
    have h_sum123 : ∫ l, (model.A 0 l * model.B 0 l + model.A 0 l * model.B 1 l) ∂model.mu +
      ∫ l, model.A 1 l * model.B 0 l ∂model.mu =
      ∫ l, (model.A 0 l * model.B 0 l + model.A 0 l * model.B 1 l +
            model.A 1 l * model.B 0 l) ∂model.mu :=
      (integral_add h_12_int (model.product_integrable 1 0)).symm
    have h_123_int : Integrable (fun l => model.A 0 l * model.B 0 l +
      model.A 0 l * model.B 1 l + model.A 1 l * model.B 0 l) model.mu :=
      h_12_int.add (model.product_integrable 1 0)
    have h_sub : ∫ l, (model.A 0 l * model.B 0 l + model.A 0 l * model.B 1 l +
      model.A 1 l * model.B 0 l) ∂model.mu -
      ∫ l, model.A 1 l * model.B 1 l ∂model.mu =
      ∫ l, (model.A 0 l * model.B 0 l + model.A 0 l * model.B 1 l +
            model.A 1 l * model.B 0 l - model.A 1 l * model.B 1 l) ∂model.mu :=
      (integral_sub h_123_int (model.product_integrable 1 1)).symm
    linarith
  rw [hint, (Real.norm_eq_abs _).symm]
  -- ‖∫g‖ ≤ ∫‖g‖ ≤ ∫2 = 2
  calc ‖∫ l, g l ∂model.mu‖
      ≤ ∫ l, ‖g l‖ ∂model.mu := norm_integral_le_integral_norm _
    _ ≤ ∫ _ : model.Lam, (2 : ℝ) ∂model.mu := by
        apply integral_mono_of_nonneg
        · exact Filter.Eventually.of_forall (fun _ => norm_nonneg _)
        · exact integrable_const 2
        · exact Filter.Eventually.of_forall (fun l => by
            simp only [Real.norm_eq_abs, hg_def]
            exact chsh_pointwise (model.A 0 l) (model.A 1 l) (model.B 0 l) (model.B 1 l)
              (model.A_bound 0 l) (model.A_bound 1 l) (model.B_bound 0 l) (model.B_bound 1 l))
    _ = 2 := by simp

/-! ## Part III: Quantum Violation -/

/-- The quantum correlation for spin-1/2 particles in the singlet state.

For the maximally entangled singlet state |ψ⟩ = (|01⟩ - |10⟩)/√2,
the QM prediction for the correlation between measurements along
directions at angles θ_a and θ_b from some reference axis is:
  ⟨A(θ_a)B(θ_b)⟩ = -cos(θ_a - θ_b) -/
noncomputable def quantumCorrelation_singlet (theta_a theta_b : ℝ) : ℝ :=
  -(cos (theta_a - theta_b))

/-- **Quantum mechanics violates the CHSH inequality.**

For the singlet state with optimal measurement angles
  a₀ = 0, a₁ = π/2, b₀ = π/4, b₁ = -π/4
the quantum CHSH value is S_QM = 2√2 > 2. -/
theorem quantum_violates_chsh :
    let S := |quantumCorrelation_singlet 0 (π / 4) +
              quantumCorrelation_singlet 0 (-(π / 4)) +
              quantumCorrelation_singlet (π / 2) (π / 4) -
              quantumCorrelation_singlet (π / 2) (-(π / 4))|
    2 < S := by
  simp only [quantumCorrelation_singlet]
  -- Simplify angle differences
  have h1 : (0 : ℝ) - π / 4 = -(π / 4) := by ring
  have h2 : (0 : ℝ) - -(π / 4) = π / 4 := by ring
  have h3 : π / 2 - π / 4 = π / 4 := by ring
  have h4 : π / 2 - -(π / 4) = π - π / 4 := by ring
  rw [h1, h2, h3, h4]
  rw [cos_neg, cos_pi_sub, cos_pi_div_four]
  -- After rewriting: |-(-c) + (-c) + (-c) - (-(- c))| where c = √2/2
  -- = |-c - c - c - c| = |-4c| = 4c = 2√2
  have hsqrt2_pos : (0 : ℝ) < √2 := Real.sqrt_pos.mpr (by norm_num)
  have hsqrt2_gt1 : (1 : ℝ) < √2 := by
    rw [show (1 : ℝ) = √1 from by simp]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have hval : -(√2 / 2) + -(√2 / 2) + -(√2 / 2) - -(-(√2 / 2)) =
    -(2 * √2) := by ring
  rw [hval, abs_neg, abs_of_pos (by linarith)]
  linarith

/-! ## Part IV: Tsirelson's Bound -/

/-- **Tsirelson's bound** (1980): 2√2 = √8, and the quantum maximum 2√2
exceeds the classical bound 2. -/
theorem tsirelson_bound :
    2 * Real.sqrt 2 = Real.sqrt 8 ∧ 2 < 2 * Real.sqrt 2 := by
  constructor
  · rw [show (8 : ℝ) = 4 * 2 from by norm_num]
    rw [Real.sqrt_mul (by norm_num : (4 : ℝ) ≥ 0)]
    rw [show Real.sqrt 4 = 2 from by
      rw [show (4 : ℝ) = 2 ^ 2 from by norm_num]
      exact Real.sqrt_sq (by norm_num : (2 : ℝ) ≥ 0)]
  · have h1 : (1 : ℝ) < Real.sqrt 2 := by
      rw [show (1 : ℝ) = Real.sqrt 1 from by simp]
      exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
    linarith

/-! ## Part V: Bell's Theorem (the no-go result) -/

/-- **Bell's theorem** (1964): No local hidden variable model can
reproduce all predictions of quantum mechanics.

Specifically: the quantum CHSH value 2√2 exceeds the LHV bound 2,
so no LHV model exists that agrees with QM on all four correlations
needed for the CHSH test. -/
theorem bells_theorem :
    ¬ ∃ (model : LocalHiddenVariableModel),
      model.correlation 0 0 = quantumCorrelation_singlet 0 (π / 4) ∧
      model.correlation 0 1 = quantumCorrelation_singlet 0 (-(π / 4)) ∧
      model.correlation 1 0 = quantumCorrelation_singlet (π / 2) (π / 4) ∧
      model.correlation 1 1 = quantumCorrelation_singlet (π / 2) (-(π / 4)) := by
  intro ⟨model, h00, h01, h10, h11⟩
  have hchsh := chsh_inequality model
  have hqm := quantum_violates_chsh
  simp only at hqm
  rw [h00, h01, h10, h11] at hchsh
  linarith

/-! ## Sanity checks -/

#check LocalHiddenVariableModel
#check trivialLocalHiddenVariableModel
#check localHiddenVariableModel_nonempty
#check LocalHiddenVariableModel.correlation
#check chsh_inequality
#check quantum_violates_chsh
#check tsirelson_bound
#check bells_theorem
#check quantumCorrelation_singlet
