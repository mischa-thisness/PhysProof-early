/- @dashboard
id: classical_teleportation_bound
label: Classical Teleportation — Sharp Two-Thirds Ceiling
domain: quantum_info
phase: 10
difficulty: medium
blocks: teleportation_test
desc: Every finite measure-and-prepare qubit channel has average fidelity at most 2/3 over the six Pauli eigenstates. An explicit six-outcome channel attains 2/3 on every pure input, with its CPTP realization proved from its Choi matrix.
relevance: Derives the classical benchmark used by the Micius teleportation validation from arbitrary positive POVM effects and normalized prepared states. It proves a six-state average and a universal fidelity guarantee ceiling; it does not identify postselected laboratory data with this deterministic channel model or formalize a Haar integral.
ref: Massar and Popescu, Phys. Rev. Lett. 74, 1259 (1995); Ren et al., Nature 549, 70 (2017)
url: https://doi.org/10.1103/PhysRevLett.74.1259
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine receiving one unfamiliar object, measuring it, sending only a written description, and asking a distant workshop to rebuild it. For a qubit, six equally weighted test objects put a two-thirds ceiling on the average reconstruction score of every such strategy. We also construct a strategy that reaches two-thirds on every pure qubit input, so the ceiling is exact.
confidence: 85
breaks: The objects are quantum states and the score is a projector-test probability. The theorem uses a finite, normalized measurement followed by state preparation. A postselected optical experiment needs a separate sampling and apparatus argument before its measured average can be identified with this deterministic channel score.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="12" cy="40" r="7" stroke="var(--green)"/>
  <path d="M19 40H28M49 40H59"/>
  <rect x="28" y="29" width="21" height="22" rx="2"/>
  <path d="M33 35H44M33 40H44M33 45H40" stroke="var(--text2)"/>
  <circle cx="66" cy="40" r="7" stroke="var(--green)"/>
  <path d="M8 62H73" stroke="var(--amber)"/>
  <text x="31" y="72" font-size="9" fill="var(--amber)" stroke="none">2/3</text>
</svg>
-/

/- REFERENCES
PAPER: Massar and Popescu, "Optimal Extraction of Information from Finite Quantum Ensembles", Physical Review Letters 74, 1259 (1995)
  url: https://doi.org/10.1103/PhysRevLett.74.1259
  doi: 10.1103/PhysRevLett.74.1259
PAPER: Ren et al., "Ground-to-satellite quantum teleportation", Nature 549, 70-73 (2017)
  url: https://arxiv.org/abs/1707.00934
  doi: 10.1038/nature23675
-/

import PhysProof.Physics.Quantum.UniversalCloningBound
import PhysProof.Util.AssertPureKernel

/-!
# Sharp classical qubit teleportation benchmark

The arbitrary channel data are finite positive POVM effects summing to identity
and positive trace-one prepared states. Complete positivity and trace preservation
are proved, rather than supplied as unsupported names. The finite Pauli second
moment gives an upper bound on their six-state average; a uniform lower guarantee
on all pure inputs therefore obeys the same bound. The constructed Pauli protocol
attains that bound for every pure input.

There is no symmetry assumption on the arbitrary measurement or prepared states.
The result does not assert a pointwise upper bound for each input: a classical
strategy can reproduce a known input perfectly. No Haar measure integration or
identification of postselected experimental data with deterministic channels is
claimed.
-/
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false
namespace PhysProof.Quantum.ClassicalTeleportation
noncomputable section
open Matrix
open scoped ComplexOrder MatrixOrder Matrix.Norms.Elementwise Kronecker
open UniversalCloning (QMatrix IsPureInput pauliInput pauliInput_pure)

/-- A finite measure-and-prepare qubit channel. The measurement is an arbitrary
POVM; each classical outcome chooses an arbitrary normalized density matrix. -/
structure Channel (ι : Type*) [Fintype ι] where
  effect : ι → QMatrix
  effect_pos : ∀ i, (effect i).PosSemidef
  effect_sum : ∑ i, effect i = 1
  prepared : ι → QMatrix
  prepared_state : ∀ i, IdentityChannel.IsState (prepared i)

/-- The channel acts by Born probabilities followed by preparation. -/
def Channel.map {ι : Type*} [Fintype ι] (C : Channel ι) (P : QMatrix) : QMatrix :=
  ∑ i, (C.effect i * P).trace • C.prepared i

set_option backward.isDefEq.respectTransparency false in
/-- Born weights for positive effects and positive inputs are nonnegative real
complex numbers, without requiring the two matrices to commute. -/
theorem trace_product_nonneg {A B : QMatrix}
    (hA : A.PosSemidef) (hB : B.PosSemidef) : (0 : ℂ) ≤ (A * B).trace := by
  letI := Matrix.IsHermitian.instContinuousFunctionalCalculus (n := Fin 2) (𝕜 := ℂ)
  letI := Matrix.instNonnegSpectrumClass (n := Fin 2) (𝕜 := ℂ)
  obtain ⟨X, hX⟩ : ∃ X : QMatrix, B = star X * X :=
    CStarAlgebra.nonneg_iff_eq_star_mul_self.mp hB.nonneg
  have h := (hA.mul_mul_conjTranspose_same X).trace_nonneg
  rw [Matrix.trace_mul_cycle] at h
  rw [hX, Matrix.star_eq_conjTranspose]
  simpa only [Matrix.trace_mul_comm (Xᴴ * X) A] using h

/-- The finite measurement is normalized on every input matrix. -/
theorem Channel.map_trace {ι : Type*} [Fintype ι] (C : Channel ι) (P : QMatrix) :
    (C.map P).trace = P.trace := by
  simp only [Channel.map, Matrix.trace_sum, Matrix.trace_smul, smul_eq_mul,
    fun i => (C.prepared_state i).2, mul_one]
  rw [← Matrix.trace_sum, ← Matrix.sum_mul, C.effect_sum, Matrix.one_mul]

/-- Every allowed input state is sent to an allowed output state. -/
theorem Channel.map_state {ι : Type*} [Fintype ι] (C : Channel ι) (P : QMatrix)
    (hP : IdentityChannel.IsState P) : IdentityChannel.IsState (C.map P) := by
  refine ⟨?_, (C.map_trace P).trans hP.2⟩
  apply Matrix.posSemidef_sum
  intro i _
  exact PosSemidef.smul (C.prepared_state i).1 (trace_product_nonneg (C.effect_pos i) hP.1)

/-- Choi matrix of the actual measure-and-prepare map. -/
def Channel.choi {ι : Type*} [Fintype ι] (C : Channel ι) :
    Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ :=
  ∑ i, C.prepared i ⊗ₖ (C.effect i).transpose

/-- Every finite measure-and-prepare construction is completely positive. -/
theorem Channel.choi_pos {ι : Type*} [Fintype ι] (C : Channel ι) :
    C.choi.PosSemidef := by
  apply Matrix.posSemidef_sum
  intro i _
  exact (C.prepared_state i).1.PosSemidef_kronecker (C.effect_pos i).transpose

/-- The Choi matrix has the normalization required by trace preservation. -/
theorem Channel.choi_traceLeft {ι : Type*} [Fintype ι] (C : Channel ι) :
    C.choi.traceLeft = 1 := by
  ext a b
  simp only [Channel.choi, Matrix.traceLeft, Matrix.sum_apply,
    Matrix.kronecker_apply, Matrix.transpose_apply, Matrix.of_apply]
  rw [Finset.sum_comm]
  simp_rw [← Finset.sum_mul]
  change (∑ i, (C.prepared i).trace * C.effect i b a) = (1 : QMatrix) a b
  simp only [fun i => (C.prepared_state i).2, one_mul]
  have h := congrFun (congrFun C.effect_sum b) a
  simpa only [Matrix.sum_apply, Matrix.one_apply, eq_comm] using h

/-- The same finite construction packaged as a physical CPTP map. -/
def Channel.toCPTP {ι : Type*} [Fintype ι] (C : Channel ι) : CPTPMap (Fin 2) (Fin 2) :=
  CPTPMap.CPTP_of_choi_PSD_Tr C.choi_pos C.choi_traceLeft

/-- Packaging as a CPTP map preserves the Born measurement-and-preparation action. -/
theorem Channel.toCPTP_map {ι : Type*} [Fintype ι] (C : Channel ι) (P : QMatrix) :
    C.toCPTP.map P = C.map P := by
  change (MatrixMap.of_choi_matrix C.choi) P = C.map P
  ext a b
  simp only [MatrixMap.of_choi_matrix, Channel.choi, Channel.map,
    LinearMap.coe_mk, AddHom.coe_mk, Matrix.sum_apply, Matrix.smul_apply,
    smul_eq_mul, Matrix.kronecker_apply, Matrix.transpose_apply,
    Matrix.trace, Matrix.diag, Matrix.mul_apply, Fin.sum_univ_two,
    Finset.mul_sum]
  simp_rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  ring

/-- Probability of passing the pure-input projector test. -/
def fidelity {ι : Type*} [Fintype ι] (C : Channel ι) (P : QMatrix) : ℝ :=
  (C.map P * P).trace.re

/-- Uniform average over the six Pauli eigenstate inputs. -/
def sixStateFidelity {ι : Type*} [Fintype ι] (C : Channel ι) : ℝ :=
  (∑ s : Fin 6, fidelity C (pauliInput s)) / 6

/-- Exact finite second moment of the six Pauli projectors. -/
theorem pauli_second_moment (A B : QMatrix) :
    ∑ s : Fin 6, (A * pauliInput s).trace * (B * pauliInput s).trace =
      A.trace * B.trace + (A * B).trace := by
  apply Complex.ext <;>
    simp [pauliInput, Matrix.trace, Matrix.diag, Matrix.mul_apply,
      Fin.sum_univ_succ, Complex.mul_re, Complex.mul_im] <;> ring

/-- The finite average reduces to the overlaps of each POVM effect and prepared state. -/
theorem sixStateFidelity_formula {ι : Type*} [Fintype ι] (C : Channel ι) :
    sixStateFidelity C =
      (∑ i, ((C.effect i).trace.re + (C.effect i * C.prepared i).trace.re)) / 6 := by
  unfold sixStateFidelity fidelity Channel.map
  simp only [Matrix.sum_mul, Matrix.trace_sum, Matrix.smul_mul,
    Matrix.trace_smul, smul_eq_mul, Complex.re_sum]
  rw [Finset.sum_comm]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  rw [← Complex.re_sum, pauli_second_moment, (C.prepared_state i).2]
  simp

/-- Every finite measure-and-prepare channel has six-state average fidelity at most two-thirds. -/
theorem sixStateFidelity_le {ι : Type*} [Fintype ι] (C : Channel ι) :
    sixStateFidelity C ≤ 2/3 := by
  have h := Finset.sum_le_sum (s := Finset.univ) (fun i _ =>
    add_le_add_left (IdentityChannel.state_measurement_prob_le_trace
      (C.prepared_state i) (C.effect_pos i)) (C.effect i).trace.re)
  have ht : ∑ i, (C.effect i).trace.re = 2 := by
    rw [← Complex.re_sum, ← Matrix.trace_sum, C.effect_sum]
    norm_num [Matrix.trace, Matrix.diag, Fin.sum_univ_two]
  rw [sixStateFidelity_formula]
  simp only [Finset.sum_add_distrib, ht] at h
  rw [Finset.sum_add_distrib, ht]
  linarith

/-- A fidelity guarantee on every pure input is bounded by the six-state ceiling. -/
theorem universal_fidelity_le {ι : Type*} [Fintype ι] (C : Channel ι) (F : ℝ)
    (hF : ∀ P : QMatrix, IsPureInput P → F ≤ fidelity C P) : F ≤ 2/3 := by
  have hs := Finset.sum_le_sum (s := Finset.univ)
    (fun s _ => hF (pauliInput s) (pauliInput_pure s))
  have hb := sixStateFidelity_le C
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at hs
  unfold sixStateFidelity at hb
  norm_num at hs
  linarith

/-- The six Pauli effects, scaled by one-third, sum to identity. -/
theorem pauli_effect_sum : ∑ s : Fin 6, (1/3 : ℂ) • pauliInput s = (1 : QMatrix) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [pauliInput, Matrix.sum_apply, Matrix.smul_apply, Fin.sum_univ_succ,
      Matrix.one_apply] <;> ring

/-- Choose a Pauli basis uniformly, measure it, and prepare the observed eigenstate. -/
def pauliChannel : Channel (Fin 6) where
  effect s := (1/3 : ℂ) • pauliInput s
  effect_pos s := PosSemidef.smul (pauliInput_pure s).1 (by
    change (0 : ℂ) ≤ 1/3
    norm_num [Complex.nonneg_iff])
  effect_sum := pauli_effect_sum
  prepared := pauliInput
  prepared_state s := ⟨(pauliInput_pure s).1, (pauliInput_pure s).2.1⟩

/-- The actual finite measurement construction has this depolarizing action. -/
theorem pauliChannel_map (P : QMatrix) :
    pauliChannel.map P = (1/3 : ℂ) • (P + P.trace • (1 : QMatrix)) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Channel.map, pauliChannel, pauliInput, Matrix.trace, Matrix.diag,
      Matrix.mul_apply, Matrix.sum_apply, Matrix.smul_apply, Matrix.one_apply,
      Fin.sum_univ_succ, Complex.ext_iff, Complex.mul_re, Complex.mul_im] <;>
    constructor <;> ring

/-- The finite measure-and-prepare construction attains two-thirds on every pure input. -/
theorem pauliChannel_fidelity (P : QMatrix) (hP : IsPureInput P) :
    fidelity pauliChannel P = 2/3 := by
  unfold fidelity
  rw [pauliChannel_map, hP.2.1]
  norm_num [Matrix.smul_mul, Matrix.add_mul, hP.2.2, Matrix.trace_add,
    Matrix.trace_smul, hP.2.1, Complex.mul_re]

/-- Sharpness of the same six-state score used in the upper bound. -/
theorem pauliChannel_sixStateFidelity : sixStateFidelity pauliChannel = 2/3 := by
  unfold sixStateFidelity
  simp only [fun s => pauliChannel_fidelity (pauliInput s) (pauliInput_pure s)]
  norm_num

/-- A legitimate strategy that ignores the input and prepares the known Z+ state. -/
def fixedOutputChannel : Channel Unit where
  effect _ := 1
  effect_pos _ := Matrix.PosSemidef.one
  effect_sum := by simp
  prepared _ := pauliInput 0
  prepared_state _ := ⟨(pauliInput_pure 0).1, (pauliInput_pure 0).2.1⟩

/-- Negative control: two-thirds is not a pointwise ceiling for every input.
A classical channel can reproduce one known input perfectly. -/
theorem fixedOutputChannel_known_input : fidelity fixedOutputChannel (pauliInput 0) = 1 := by
  norm_num [fidelity, Channel.map, fixedOutputChannel, pauliInput, Matrix.trace,
    Matrix.diag, Matrix.mul_apply, Fin.sum_univ_two]

/-- Explicit nonvacuous counterexample to the pointwise misreading of the bound. -/
theorem individual_input_can_exceed_ceiling :
    ∃ (C : Channel Unit) (P : QMatrix), IsPureInput P ∧ (2/3 : ℝ) < fidelity C P := by
  refine ⟨fixedOutputChannel, pauliInput 0, pauliInput_pure 0, ?_⟩
  rw [fixedOutputChannel_known_input]
  norm_num

/-- An explicit state shows that lowering the ceiling to 0.66 is false. -/
theorem ceiling_below_two_thirds_rejected :
    ¬ fidelity pauliChannel (pauliInput 0) ≤ (66/100 : ℝ) := by
  rw [pauliChannel_fidelity _ (pauliInput_pure 0)]
  norm_num

/-- The sharp ceiling excludes a classical uniform 0.80 guarantee. -/
theorem fidelity_eighty_percent_rejected {ι : Type*} [Fintype ι] (C : Channel ι) :
    ¬ (∀ P : QMatrix, IsPureInput P → (80/100 : ℝ) ≤ fidelity C P) := by
  intro h
  have hb := universal_fidelity_le C (80/100) h
  norm_num at hb

/-- Sharp operational statement: every finite classical strategy obeys the
six-state ceiling and a concrete strategy attains it on every pure input. -/
theorem classical_teleportation_optimal :
    (∀ (ι : Type) [Fintype ι] (C : Channel ι), sixStateFidelity C ≤ 2/3) ∧
    (∀ P : QMatrix, IsPureInput P → fidelity pauliChannel P = 2/3) :=
  ⟨fun _ _ C => sixStateFidelity_le C, pauliChannel_fidelity⟩

example : IdentityChannel.IsState (pauliChannel.map (pauliInput 0)) :=
  pauliChannel.map_state _ ⟨(pauliInput_pure 0).1, (pauliInput_pure 0).2.1⟩

example : sixStateFidelity pauliChannel = 2/3 := pauliChannel_sixStateFidelity

assert_pure_kernel individual_input_can_exceed_ceiling
assert_pure_kernel Channel.map_state
assert_pure_kernel Channel.toCPTP
assert_pure_kernel Channel.toCPTP_map
assert_pure_kernel classical_teleportation_optimal
assert_pure_kernel ceiling_below_two_thirds_rejected
assert_pure_kernel fidelity_eighty_percent_rejected
#print axioms classical_teleportation_optimal
assert_pure_kernel sixStateFidelity_le
assert_pure_kernel universal_fidelity_le
assert_pure_kernel pauliChannel_fidelity
#check Channel
#check pauli_second_moment
#check pauliChannel
#check sixStateFidelity_le
end
end PhysProof.Quantum.ClassicalTeleportation
