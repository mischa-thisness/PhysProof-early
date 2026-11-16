/- @dashboard
id: chsh_local_sharpness
label: CHSH local bound 2 is sharp
phase: 9
difficulty: easy
blocks:
blockedBy: bell_theorem, pauli_chsh
domain: quantum_info
desc: The CHSH ceiling 2 for local hidden variable models is the exact maximum, not a loose bound. The all-+1 deterministic model reaches 2; mixing two deterministic ±1 strategies with a biased coin reaches every value in [-2, 2], so the set of LHV CHSH values is exactly the closed interval [-2, 2]. A number c is a valid local ceiling for |S| if and only if c ≥ 2. Each deterministic ±1 assignment gives exactly ±2.
relevance: chsh_inequality (BellTheorem.lean) proves the ceiling; until this module nothing in the tree proved that 2 is the least ceiling (MerminGHZTest records the CHSH denominator 2 as cited, not derived). With both halves derived, the quantum Pauli value ‖chshOp‖ = 2√2 is exactly √2 times the true classical optimum.
diffRationale: Easy. Correlations of one-point and two-point hidden-variable models are Dirac integrals; the deterministic ±1 case is the real case of Mathlib's CHSH_id via chsh_mem_of_sq_eq_one (P·P = 4P with P = 2 − S, so S = −2 or 2); the interval characterization reuses chsh_inequality for the upper half.
ref: Clauser, Horne, Shimony, Holt (1969); Fine (1982)
links:
  - CHSH inequality (Wikipedia) | https://en.wikipedia.org/wiki/CHSH_inequality | wiki
  - CHSH 1969 | https://doi.org/10.1103/PhysRevLett.23.880 | paper
  - Fine 1982 | https://doi.org/10.1103/PhysRevLett.48.291 | paper
-/

import PhysProof.Physics.Quantum.BellTheorem
import PhysProof.Physics.Quantum.PauliCHSH
import PhysProof.Physics.Quantum.SingletBorn
import Mathlib.Algebra.Star.CHSH
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-! # The CHSH local-realist ceiling 2 is attained

`chsh_inequality` (`BellTheorem.lean`) proves that every `LocalHiddenVariableModel`
satisfies `|⟨A₀B₀⟩ + ⟨A₀B₁⟩ + ⟨A₁B₀⟩ − ⟨A₁B₁⟩| ≤ 2`. An upper bound alone does
not say that `2` is the classical optimum: a smaller number could also bound
every local model. This module proves that it cannot.

## Main results

- `trivialLocalHiddenVariableModel_chsh_eq_two` : the existing all-`+1` model
  (`BellTheorem.lean`, one-point hidden-variable space, Dirac measure) has CHSH
  value exactly `1 + 1 + 1 − 1 = 2`.
- `chsh_mem_of_sq_eq_one`, `chsh_deterministic_mem` : for real `a₀ a₁ b₀ b₁`
  with squares `1` (equivalently, values `±1`), the CHSH combination is `−2`
  or `2`, never anything in between. This is the real case of Mathlib's
  `CHSH_id` (`Mathlib/Algebra/Star/CHSH.lean`), from which it is derived.
  Mathlib's `CHSH_inequality_of_comm` gives the upper bound `2` for commuting
  CHSH tuples; Mathlib has no attainment or sharpness statement.
- `chsh_lhv_sharp` : a real `c` bounds `|S|` for every local model if and
  only if `2 ≤ c`.
- `chsh_lhv_isGreatest`, `chsh_lhv_sSup_eq_two` : `2` is the greatest element,
  hence the supremum, of the set of LHV CHSH values.
- `chsh_lhv_range` and `chsh_dichotomic_range` : the set of CHSH values of
  local models is exactly `[−2, 2]`, and every value is already reached by a
  model whose outcomes are genuinely `±1`.
- `chsh_pauli_norm_eq_sqrt_two_mul_lhv_max` : the operator norm of the one
  fixed two-qubit Pauli CHSH operator, `‖chshOp‖ = 2√2`
  (`PauliCHSH.chsh_pauli_norm`), equals `√2` times the supremum of local CHSH
  values. It is a statement about that operator, not a supremum over quantum
  states or strategies.
- `chsh_lhv_max_lt_singletBorn` : the local maximum `2` lies strictly below
  the CHSH value computed from Born-rule expectations of an explicit singlet
  vector (`SingletBorn.expectation`) at the standard angles.

## Scope

"Local model" means the structure `LocalHiddenVariableModel` of
`BellTheorem.lean`: a probability space of hidden variables whose law does not
depend on the settings, and measurable response functions with `|A|, |B| ≤ 1`
indexed by settings in `ℕ`. CHSH uses settings `0` and `1` with the sign
convention `+ + + −`. The interior values come from a two-point hidden-variable
space `Bool` with weights `p` and `1 − p`; the extreme values come from
deterministic strategies. The results concern ideal expectation values. They
say nothing about finite statistics, detection efficiency, fair sampling or
setting independence in a laboratory; the structure assumes setting
independence.

The quantum side is not reproved here, and its three sources differ in status.
`PauliCHSH.chsh_pauli_norm` derives `‖chshOp‖ = 2√2` for one fixed Pauli
operator. `quantumCorrelation_singlet` in `BellTheorem.lean` is the textbook
formula `−cos(θa − θb)` taken as a definition (cited, not derived), so
`chsh_lhv_max_lt_singlet` compares the local maximum with a cited formula.
`SingletBorn.expectation` computes the correlation from an explicit
real-amplitude singlet vector and spin observables in the x–z plane, and
`SingletBorn.expectation_eq_bell_correlation` proves it equals that formula, so
`chsh_lhv_max_lt_singletBorn` is the comparison with a derived quantum value.
None of them is a supremum over all quantum strategies. The attaining local
model is elementary (the work item rated the value low); the content is that
the classical half of the `2` versus `2√2` comparison is now a derived maximum
rather than a cited one.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

open MeasureTheory Real

namespace PhysProof.Quantum.CHSHLocalSharpness

/-! ## The CHSH value of a local model -/

/-- The signed CHSH value `⟨A₀B₀⟩ + ⟨A₀B₁⟩ + ⟨A₁B₀⟩ − ⟨A₁B₁⟩` of a local hidden
variable model, with the sign convention of `chsh_inequality`. -/
noncomputable def chshValue (model : LocalHiddenVariableModel) : ℝ :=
  model.correlation 0 0 + model.correlation 0 1 + model.correlation 1 0 -
    model.correlation 1 1

/-- `chsh_inequality` restated for `chshValue`: `|S| ≤ 2` for every local model. -/
theorem abs_chshValue_le_two (model : LocalHiddenVariableModel) :
    |chshValue model| ≤ 2 :=
  chsh_inequality model

/-- Every local CHSH value lies in `[−2, 2]`. -/
theorem chshValue_mem_Icc (model : LocalHiddenVariableModel) :
    chshValue model ∈ Set.Icc (-2 : ℝ) 2 :=
  abs_le.mp (abs_chshValue_le_two model)

/-- A local model has `±1` outcomes for every setting and every hidden
variable: a deterministic dichotomic response at each `l`. -/
def IsDichotomic (model : LocalHiddenVariableModel) : Prop :=
  (∀ (a : ℕ) (l : model.Lam), model.A a l = 1 ∨ model.A a l = -1) ∧
    ∀ (b : ℕ) (l : model.Lam), model.B b l = 1 ∨ model.B b l = -1

/-! ## The all-`+1` model reaches `2` -/

/-- Every correlation of the all-`+1` model is `1`: the integral of the
constant `1 · 1` against the Dirac measure at the single hidden variable. -/
theorem trivialLocalHiddenVariableModel_correlation (a b : ℕ) :
    trivialLocalHiddenVariableModel.correlation a b = 1 := by
  change ∫ _ : Unit, (1 : ℝ) * 1 ∂(Measure.dirac ()) = 1
  simp

/-- **The all-`+1` local model attains the CHSH ceiling.** Its CHSH value is
`1 + 1 + 1 − 1 = 2`, so the bound of `chsh_inequality` is reached by a local
hidden variable model. -/
theorem trivialLocalHiddenVariableModel_chsh_eq_two :
    trivialLocalHiddenVariableModel.correlation 0 0 +
        trivialLocalHiddenVariableModel.correlation 0 1 +
        trivialLocalHiddenVariableModel.correlation 1 0 -
        trivialLocalHiddenVariableModel.correlation 1 1 = 2 := by
  simp only [trivialLocalHiddenVariableModel_correlation]
  norm_num

/-- `trivialLocalHiddenVariableModel_chsh_eq_two` in `chshValue` form. -/
theorem chshValue_trivialLocalHiddenVariableModel :
    chshValue trivialLocalHiddenVariableModel = 2 :=
  trivialLocalHiddenVariableModel_chsh_eq_two

/-- The all-`+1` model has genuinely `±1` outcomes, so the ceiling is reached
without using the relaxed bound `|A|, |B| ≤ 1`. -/
theorem trivialLocalHiddenVariableModel_isDichotomic :
    IsDichotomic trivialLocalHiddenVariableModel :=
  ⟨fun _ _ => Or.inl rfl, fun _ _ => Or.inl rfl⟩

/-! ## Deterministic `±1` strategies give exactly `±2` -/

/-- **Real involutions give CHSH value `±2`.** If `a₀² = a₁² = b₀² = b₁² = 1`
in `ℝ`, the CHSH combination `S` is `−2` or `2`. This is the real case of
Mathlib's `CHSH_id`, which says `P * P = 4 * P` for `P = 2 − S` in any
commutative ring; over `ℝ` that forces `P = 0` or `P = 4`. -/
theorem chsh_mem_of_sq_eq_one (a0 a1 b0 b1 : ℝ)
    (ha0 : a0 ^ 2 = 1) (ha1 : a1 ^ 2 = 1) (hb0 : b0 ^ 2 = 1) (hb1 : b1 ^ 2 = 1) :
    a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1 ∈ ({-2, 2} : Set ℝ) := by
  have hid := CHSH_id ha0 ha1 hb0 hb1
  have hP : (2 - a0 * b0 - a0 * b1 - a1 * b0 + a1 * b1) *
      ((2 - a0 * b0 - a0 * b1 - a1 * b0 + a1 * b1) - 4) = 0 := by
    rw [mul_sub, hid]; ring
  rcases mul_eq_zero.mp hP with h | h
  · right; simp only [Set.mem_singleton_iff]; linarith
  · left; linarith

/-- **Deterministic `±1` CHSH values are `±2`.** Writing the combination as
`a₀(b₀ + b₁) + a₁(b₀ − b₁)`, one of `b₀ + b₁` and `b₀ − b₁` is `0` and the
other is `±2`, so the value is `−2` or `2`. The proof is
`chsh_mem_of_sq_eq_one` (Mathlib's `CHSH_id` over `ℝ`), since `x = ±1` iff
`x² = 1` in `ℝ`. This mirrors `MerminGHZ.mermin_lhv_le_two` and
`MerminGHZ.mermin_lhv_neg_two_le` for three parties. -/
theorem chsh_deterministic_mem (a0 a1 b0 b1 : ℝ)
    (ha0 : a0 = 1 ∨ a0 = -1) (ha1 : a1 = 1 ∨ a1 = -1)
    (hb0 : b0 = 1 ∨ b0 = -1) (hb1 : b1 = 1 ∨ b1 = -1) :
    a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1 ∈ ({-2, 2} : Set ℝ) :=
  chsh_mem_of_sq_eq_one a0 a1 b0 b1 (sq_eq_one_iff.mpr ha0) (sq_eq_one_iff.mpr ha1)
    (sq_eq_one_iff.mpr hb0) (sq_eq_one_iff.mpr hb1)

/-- The deterministic value `2` is attained, by the all-`+1` assignment. -/
theorem chsh_deterministic_attains_two :
    ∃ a0 a1 b0 b1 : ℝ, (a0 = 1 ∨ a0 = -1) ∧ (a1 = 1 ∨ a1 = -1) ∧
      (b0 = 1 ∨ b0 = -1) ∧ (b1 = 1 ∨ b1 = -1) ∧
      a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1 = 2 :=
  ⟨1, 1, 1, 1, Or.inl rfl, Or.inl rfl, Or.inl rfl, Or.inl rfl, by norm_num⟩

/-- The deterministic value `−2` is attained, by `a₀ = a₁ = 1`, `b₀ = b₁ = −1`. -/
theorem chsh_deterministic_attains_neg_two :
    ∃ a0 a1 b0 b1 : ℝ, (a0 = 1 ∨ a0 = -1) ∧ (a1 = 1 ∨ a1 = -1) ∧
      (b0 = 1 ∨ b0 = -1) ∧ (b1 = 1 ∨ b1 = -1) ∧
      a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1 = -2 :=
  ⟨1, 1, -1, -1, Or.inl rfl, Or.inl rfl, Or.inr rfl, Or.inr rfl, by norm_num⟩

/-- For a dichotomic local model the CHSH integrand is `±2` at every hidden
variable; the CHSH value is the average of a `±2`-valued function. -/
theorem chsh_integrand_mem_of_isDichotomic (model : LocalHiddenVariableModel)
    (h : IsDichotomic model) (l : model.Lam) :
    model.A 0 l * model.B 0 l + model.A 0 l * model.B 1 l +
        model.A 1 l * model.B 0 l - model.A 1 l * model.B 1 l ∈ ({-2, 2} : Set ℝ) :=
  chsh_deterministic_mem _ _ _ _ (h.1 0 l) (h.1 1 l) (h.2 0 l) (h.2 1 l)

/-! ## Mixing two deterministic strategies fills `[−2, 2]` -/

/-- The law of a biased coin on `Bool`: weight `p` on `true`, `1 − p` on
`false` (as `ENNReal.ofReal`, so it is a probability measure for `p ∈ [0, 1]`). -/
noncomputable def coinMeasure (p : ℝ) : Measure Bool :=
  ENNReal.ofReal p • Measure.dirac true + ENNReal.ofReal (1 - p) • Measure.dirac false

theorem coinMeasure_isProbabilityMeasure (p : ℝ) (hp0 : 0 ≤ p) (hp1 : p ≤ 1) :
    IsProbabilityMeasure (coinMeasure p) := by
  constructor
  simp [coinMeasure, ← ENNReal.ofReal_add hp0 (sub_nonneg.mpr hp1)]

/-- A local model with `±1` outcomes on the two-point hidden-variable space
`Bool`: Alice always answers `+1`; Bob answers `+1` on `true` and `−1` on
`false`, for every setting. The hidden variable is a biased coin with
`P(true) = p`. -/
noncomputable def coinModel (p : ℝ) (hp0 : 0 ≤ p) (hp1 : p ≤ 1) :
    LocalHiddenVariableModel where
  Lam := Bool
  inst_meas := inferInstance
  mu := coinMeasure p
  prob := coinMeasure_isProbabilityMeasure p hp0 hp1
  A := fun _ _ => 1
  B := fun _ l => if l then 1 else -1
  A_measurable := fun _ => measurable_const
  B_measurable := fun _ => measurable_of_finite _
  A_bound := fun _ _ => abs_one.le
  B_bound := fun _ l => by cases l <;> simp

/-- Every correlation of `coinModel p` is `p · 1 + (1 − p) · (−1) = 2p − 1`. -/
theorem coinModel_correlation (p : ℝ) (hp0 : 0 ≤ p) (hp1 : p ≤ 1) (a b : ℕ) :
    (coinModel p hp0 hp1).correlation a b = 2 * p - 1 := by
  change ∫ l : Bool, (1 : ℝ) * (if l then 1 else -1) ∂(coinMeasure p) = 2 * p - 1
  have hfin : ∀ (μ : Measure Bool) [IsFiniteMeasure μ],
      Integrable (fun l : Bool => (1 : ℝ) * (if l then 1 else -1)) μ :=
    fun _ _ => Integrable.of_finite
  have h1 : IsFiniteMeasure (ENNReal.ofReal p • Measure.dirac true) := ⟨by simp⟩
  have h2 : IsFiniteMeasure (ENNReal.ofReal (1 - p) • Measure.dirac false) := ⟨by simp⟩
  unfold coinMeasure
  rw [integral_add_measure (hfin _) (hfin _)]
  simp [integral_smul_measure, ENNReal.toReal_ofReal hp0,
    ENNReal.toReal_ofReal (sub_nonneg.mpr hp1)]
  ring

/-- The CHSH value of `coinModel p` is `4p − 2`. -/
theorem coinModel_chshValue (p : ℝ) (hp0 : 0 ≤ p) (hp1 : p ≤ 1) :
    chshValue (coinModel p hp0 hp1) = 4 * p - 2 := by
  unfold chshValue
  simp only [coinModel_correlation]
  ring

theorem coinModel_isDichotomic (p : ℝ) (hp0 : 0 ≤ p) (hp1 : p ≤ 1) :
    IsDichotomic (coinModel p hp0 hp1) :=
  ⟨fun _ _ => Or.inl rfl, fun _ l => by cases l <;> simp [coinModel]⟩

/-- **The CHSH values of dichotomic local models are exactly `[−2, 2]`.**
Every value is reached by `coinModel ((v + 2) / 4)`, whose outcomes are
genuinely `±1`; no value outside the interval is reached, by
`chsh_inequality`. -/
theorem chsh_dichotomic_range :
    {v : ℝ | ∃ model : LocalHiddenVariableModel, IsDichotomic model ∧ chshValue model = v} =
      Set.Icc (-2) 2 := by
  ext v
  constructor
  · rintro ⟨model, -, rfl⟩
    exact chshValue_mem_Icc model
  · rintro ⟨hlo, hhi⟩
    have hp0 : 0 ≤ (v + 2) / 4 := by linarith
    have hp1 : (v + 2) / 4 ≤ 1 := by linarith
    refine ⟨coinModel ((v + 2) / 4) hp0 hp1, coinModel_isDichotomic _ hp0 hp1, ?_⟩
    rw [coinModel_chshValue]
    ring

/-- **The CHSH values of local hidden variable models are exactly `[−2, 2]`.** -/
theorem chsh_lhv_range : Set.range chshValue = Set.Icc (-2) 2 := by
  apply Set.Subset.antisymm
  · rintro _ ⟨model, rfl⟩
    exact chshValue_mem_Icc model
  · intro v hv
    rw [← chsh_dichotomic_range] at hv
    obtain ⟨model, -, rfl⟩ := hv
    exact ⟨model, rfl⟩

/-! ## Sharpness of the ceiling -/

/-- **`2` is the greatest CHSH value of a local model.** It is attained
(`chshValue_trivialLocalHiddenVariableModel`) and bounds every value
(`chsh_inequality`). -/
theorem chsh_lhv_isGreatest : IsGreatest (Set.range chshValue) 2 :=
  ⟨⟨trivialLocalHiddenVariableModel, chshValue_trivialLocalHiddenVariableModel⟩,
    by rintro _ ⟨model, rfl⟩; exact (chshValue_mem_Icc model).2⟩

/-- **`−2` is the least CHSH value of a local model**, attained by
`coinModel 0` (Bob always answers `−1`). -/
theorem chsh_lhv_isLeast : IsLeast (Set.range chshValue) (-2) :=
  ⟨⟨coinModel 0 le_rfl zero_le_one, by rw [coinModel_chshValue]; ring⟩,
    by rintro _ ⟨model, rfl⟩; exact (chshValue_mem_Icc model).1⟩

/-- The supremum of the local CHSH values is `2`. -/
theorem chsh_lhv_sSup_eq_two : sSup (Set.range chshValue) = 2 :=
  chsh_lhv_isGreatest.csSup_eq

/-- The infimum of the local CHSH values is `−2`. -/
theorem chsh_lhv_sInf_eq_neg_two : sInf (Set.range chshValue) = -2 :=
  chsh_lhv_isLeast.csInf_eq

/-- `2` is also the greatest value of `|S|` over local models. -/
theorem chsh_lhv_abs_isGreatest :
    IsGreatest (Set.range fun model : LocalHiddenVariableModel => |chshValue model|) 2 :=
  ⟨⟨trivialLocalHiddenVariableModel, by
      show |chshValue trivialLocalHiddenVariableModel| = 2
      rw [chshValue_trivialLocalHiddenVariableModel, abs_two]⟩,
    by rintro _ ⟨model, rfl⟩; exact abs_chshValue_le_two model⟩

/-- **The CHSH local ceiling is sharp.** A real number `c` bounds `|S|` for
every local hidden variable model if and only if `2 ≤ c`. The reverse
direction is `chsh_inequality`; the forward direction evaluates the bound at
the all-`+1` model, whose value is `2`. No ceiling below `2` is valid. -/
theorem chsh_lhv_sharp (c : ℝ) :
    (∀ model : LocalHiddenVariableModel, |chshValue model| ≤ c) ↔ 2 ≤ c := by
  constructor
  · intro h
    have h2 := h trivialLocalHiddenVariableModel
    rwa [chshValue_trivialLocalHiddenVariableModel, abs_two] at h2
  · intro hc model
    exact (abs_chshValue_le_two model).trans hc

/-! ## The quantum value against the true classical optimum -/

open scoped Matrix.Norms.L2Operator in
/-- **The Pauli CHSH operator norm is `√2` times the local maximum.** The L2
operator norm of the one fixed two-qubit Pauli CHSH operator `chshOp` equals
`√2` times the supremum of CHSH values over local hidden variable models.
`‖chshOp‖ = 2√2` is derived in `PauliCHSH` (`chsh_pauli_norm`), and `2` is the
derived local maximum (`chsh_lhv_sSup_eq_two`). The left side is the norm of
one operator, not a supremum over quantum states or strategies. -/
theorem chsh_pauli_norm_eq_sqrt_two_mul_lhv_max :
    ‖PhysProof.Quantum.PauliCHSH.chshOp‖ = Real.sqrt 2 * sSup (Set.range chshValue) := by
  rw [PhysProof.Quantum.PauliCHSH.chsh_pauli_norm, chsh_lhv_sSup_eq_two]
  ring

open scoped Matrix.Norms.L2Operator in
/-- The local optimum `2` lies strictly below the Pauli CHSH operator norm `2√2`. -/
theorem chsh_lhv_max_lt_pauli_norm :
    sSup (Set.range chshValue) < ‖PhysProof.Quantum.PauliCHSH.chshOp‖ := by
  rw [chsh_lhv_sSup_eq_two, PhysProof.Quantum.PauliCHSH.chsh_pauli_norm]
  exact tsirelson_bound.2

/-- The local optimum `2` lies strictly below the CHSH value of the formula
`quantumCorrelation_singlet θa θb = −cos(θa − θb)` at the standard angles
(`quantum_violates_chsh`, `BellTheorem.lean`). That formula is the textbook
singlet correlation taken as a definition in `BellTheorem.lean` (cited, not
derived there); `chsh_lhv_max_lt_singletBorn` is the version computed from an
explicit singlet state. -/
theorem chsh_lhv_max_lt_singlet :
    sSup (Set.range chshValue) <
      |quantumCorrelation_singlet 0 (π / 4) + quantumCorrelation_singlet 0 (-(π / 4)) +
        quantumCorrelation_singlet (π / 2) (π / 4) -
        quantumCorrelation_singlet (π / 2) (-(π / 4))| := by
  have hqm := quantum_violates_chsh
  simp only at hqm
  rw [chsh_lhv_sSup_eq_two]
  exact hqm

/-- **The local optimum is below a Born-rule singlet value.** `2` lies strictly
below `|S|` where each correlation is `SingletBorn.expectation a b`, the
Born-rule expectation `⟨ψ|A(a) ⊗ B(b)|ψ⟩` of the explicit real-amplitude
singlet `ψ = (|01⟩ − |10⟩)/√2` with spin observables `cos θ σz + sin θ σx`, at
the angles `a₀ = 0`, `a₁ = π/2`, `b₀ = π/4`, `b₁ = −π/4`. The proof rewrites
each expectation to `quantumCorrelation_singlet` by
`SingletBorn.expectation_eq_bell_correlation` and applies
`quantum_violates_chsh`. Measurement axes are restricted to the x–z plane and
amplitudes are real; this is one state at one set of angles. -/
theorem chsh_lhv_max_lt_singletBorn :
    sSup (Set.range chshValue) <
      |PhysProof.SingletBorn.expectation 0 (π / 4) +
        PhysProof.SingletBorn.expectation 0 (-(π / 4)) +
        PhysProof.SingletBorn.expectation (π / 2) (π / 4) -
        PhysProof.SingletBorn.expectation (π / 2) (-(π / 4))| := by
  simp only [PhysProof.SingletBorn.expectation_eq_bell_correlation]
  exact chsh_lhv_max_lt_singlet

/-! ## Negative controls

Each statement below shows that a hypothesis or a sign used above carries
weight: changing it changes the answer. -/

/-- **Control: the minus sign matters.** With the all-plus combination the
all-`+1` local model reaches `4`, so `2` is a property of the CHSH sign
pattern, not a bound on any sum of four correlations. -/
theorem trivialLocalHiddenVariableModel_allPlus_eq_four :
    trivialLocalHiddenVariableModel.correlation 0 0 +
        trivialLocalHiddenVariableModel.correlation 0 1 +
        trivialLocalHiddenVariableModel.correlation 1 0 +
        trivialLocalHiddenVariableModel.correlation 1 1 = 4 := by
  simp only [trivialLocalHiddenVariableModel_correlation]
  norm_num

/-- **Control: the outcome bound matters.** Without `|aᵢ|, |bⱼ| ≤ 1` the
pointwise CHSH combination is unbounded by `2`: the values `2, 2, 2, 2` give `8`. -/
theorem chsh_pointwise_exceeds_two_without_bound :
    ∃ a0 a1 b0 b1 : ℝ, 2 < |a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1| :=
  ⟨2, 2, 2, 2, by norm_num⟩

/-- **Control: the strict ceiling is false.** Not every local model has CHSH
value strictly below `2`. -/
theorem not_forall_chshValue_lt_two :
    ¬ ∀ model : LocalHiddenVariableModel, chshValue model < 2 := by
  intro h
  have h2 := h trivialLocalHiddenVariableModel
  rw [chshValue_trivialLocalHiddenVariableModel] at h2
  exact lt_irrefl _ h2

/-! ## Concrete instances -/

-- A fair coin between the two strategies gives CHSH value `0`.
example : chshValue (coinModel (1 / 2) (by norm_num) (by norm_num)) = 0 := by
  rw [coinModel_chshValue]; norm_num

-- A three-quarters coin gives `1`.
example : chshValue (coinModel (3 / 4) (by norm_num) (by norm_num)) = 1 := by
  rw [coinModel_chshValue]; norm_num

-- The assignment `a₀ = 1, a₁ = −1, b₀ = 1, b₁ = −1` gives `1 − 1 − 1 − 1 = −2`.
example : (1 : ℝ) * 1 + 1 * (-1) + (-1) * 1 - (-1) * (-1) ∈ ({-2, 2} : Set ℝ) :=
  chsh_deterministic_mem 1 (-1) 1 (-1) (Or.inl rfl) (Or.inr rfl) (Or.inl rfl) (Or.inr rfl)

-- `chsh_mem_of_sq_eq_one` on the same assignment, from squares alone.
example : (1 : ℝ) * 1 + 1 * (-1) + (-1) * 1 - (-1) * (-1) ∈ ({-2, 2} : Set ℝ) :=
  chsh_mem_of_sq_eq_one 1 (-1) 1 (-1) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

-- `2` and `−2` are local CHSH values; `5 / 2` is not.
example : (2 : ℝ) ∈ Set.range chshValue := chsh_lhv_isGreatest.1
example : (-2 : ℝ) ∈ Set.range chshValue := chsh_lhv_isLeast.1
example : (5 / 2 : ℝ) ∉ Set.range chshValue := by
  rw [chsh_lhv_range]; norm_num

-- The ceiling `3 / 2` is invalid; the ceiling `2` is valid.
example : ¬ ∀ model : LocalHiddenVariableModel, |chshValue model| ≤ 3 / 2 := by
  rw [chsh_lhv_sharp]; norm_num
example : ∀ model : LocalHiddenVariableModel, |chshValue model| ≤ 2 :=
  (chsh_lhv_sharp 2).2 le_rfl

#check @chshValue
#check @IsDichotomic
#check @trivialLocalHiddenVariableModel_chsh_eq_two
#check @chsh_mem_of_sq_eq_one
#check @chsh_deterministic_mem
#check @chsh_lhv_sharp
#check @chsh_lhv_isGreatest
#check @chsh_lhv_sSup_eq_two
#check @chsh_lhv_range
#check @chsh_dichotomic_range
#check @chsh_pauli_norm_eq_sqrt_two_mul_lhv_max
#check @chsh_lhv_max_lt_singletBorn

assert_no_sorry abs_chshValue_le_two
assert_no_sorry chshValue_mem_Icc
assert_no_sorry trivialLocalHiddenVariableModel_correlation
assert_no_sorry trivialLocalHiddenVariableModel_chsh_eq_two
assert_no_sorry chshValue_trivialLocalHiddenVariableModel
assert_no_sorry trivialLocalHiddenVariableModel_isDichotomic
assert_no_sorry chsh_mem_of_sq_eq_one
assert_no_sorry chsh_deterministic_mem
assert_no_sorry chsh_deterministic_attains_two
assert_no_sorry chsh_deterministic_attains_neg_two
assert_no_sorry chsh_integrand_mem_of_isDichotomic
assert_no_sorry coinMeasure_isProbabilityMeasure
assert_no_sorry coinModel_correlation
assert_no_sorry coinModel_chshValue
assert_no_sorry coinModel_isDichotomic
assert_no_sorry chsh_dichotomic_range
assert_no_sorry chsh_lhv_range
assert_no_sorry chsh_lhv_isGreatest
assert_no_sorry chsh_lhv_isLeast
assert_no_sorry chsh_lhv_sSup_eq_two
assert_no_sorry chsh_lhv_sInf_eq_neg_two
assert_no_sorry chsh_lhv_abs_isGreatest
assert_no_sorry chsh_lhv_sharp
assert_no_sorry chsh_pauli_norm_eq_sqrt_two_mul_lhv_max
assert_no_sorry chsh_lhv_max_lt_pauli_norm
assert_no_sorry chsh_lhv_max_lt_singlet
assert_no_sorry chsh_lhv_max_lt_singletBorn
assert_no_sorry trivialLocalHiddenVariableModel_allPlus_eq_four
assert_no_sorry chsh_pointwise_exceeds_two_without_bound
assert_no_sorry not_forall_chshValue_lt_two

assert_pure_kernel abs_chshValue_le_two
assert_pure_kernel chshValue_mem_Icc
assert_pure_kernel trivialLocalHiddenVariableModel_correlation
assert_pure_kernel trivialLocalHiddenVariableModel_chsh_eq_two
assert_pure_kernel chshValue_trivialLocalHiddenVariableModel
assert_pure_kernel trivialLocalHiddenVariableModel_isDichotomic
assert_pure_kernel chsh_mem_of_sq_eq_one
assert_pure_kernel chsh_deterministic_mem
assert_pure_kernel chsh_deterministic_attains_two
assert_pure_kernel chsh_deterministic_attains_neg_two
assert_pure_kernel chsh_integrand_mem_of_isDichotomic
assert_pure_kernel coinMeasure_isProbabilityMeasure
assert_pure_kernel coinModel_correlation
assert_pure_kernel coinModel_chshValue
assert_pure_kernel coinModel_isDichotomic
assert_pure_kernel chsh_dichotomic_range
assert_pure_kernel chsh_lhv_range
assert_pure_kernel chsh_lhv_isGreatest
assert_pure_kernel chsh_lhv_isLeast
assert_pure_kernel chsh_lhv_sSup_eq_two
assert_pure_kernel chsh_lhv_sInf_eq_neg_two
assert_pure_kernel chsh_lhv_abs_isGreatest
assert_pure_kernel chsh_lhv_sharp
assert_pure_kernel chsh_pauli_norm_eq_sqrt_two_mul_lhv_max
assert_pure_kernel chsh_lhv_max_lt_pauli_norm
assert_pure_kernel chsh_lhv_max_lt_singlet
assert_pure_kernel chsh_lhv_max_lt_singletBorn
assert_pure_kernel trivialLocalHiddenVariableModel_allPlus_eq_four
assert_pure_kernel chsh_pointwise_exceeds_two_without_bound
assert_pure_kernel not_forall_chshValue_lt_two

#print axioms trivialLocalHiddenVariableModel_chsh_eq_two
#print axioms chsh_mem_of_sq_eq_one
#print axioms chsh_deterministic_mem
#print axioms chsh_lhv_sharp
#print axioms chsh_lhv_isGreatest
#print axioms chsh_lhv_sSup_eq_two
#print axioms chsh_lhv_range
#print axioms chsh_dichotomic_range
#print axioms chsh_pauli_norm_eq_sqrt_two_mul_lhv_max
#print axioms chsh_lhv_max_lt_singlet
#print axioms chsh_lhv_max_lt_singletBorn

end PhysProof.Quantum.CHSHLocalSharpness
