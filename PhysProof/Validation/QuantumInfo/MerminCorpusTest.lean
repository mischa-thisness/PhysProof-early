/- @dashboard
id: mermin_corpus_test
label: Mermin experiments — finite classical mixtures excluded
phase: 10
difficulty: medium
blocks:
blockedBy: testable_prediction, mermin_ghz_operator
witness_level: intended
domain: quantum_info
desc: Two primary-source three-photon measurements inside the derived Mermin window (2, 4]. Finite probabilistic local models inherit the deterministic bound by a proved convex-mixture argument. Their predicted absolute correlations lie outside both recorded uncertainty intervals. Measurements and fair-sampling assumptions remain external inputs.
relevance: Extends the in-house Pauli/GHZ operator derivation to a tested prediction for arbitrary finite mixtures of local deterministic assignments. Interval exclusion is stronger than failure of whole-interval containment; neither implies that the measurements themselves follow from axioms.
diffRationale: Finite probability averaging, exact rational interval arithmetic, and the existing Mermin operator norm theorem. No new physical axioms.
ref: Erven et al., Nature Photonics 8, 292 (2014); Hamel et al., Nature Photonics 8, 801 (2014)
url: https://doi.org/10.1038/nphoton.2014.50
-/

/- @experiment
- name: erven2014_mermin
  display_name: "Three-photon Mermin test under strict locality (Erven 2014)"
  lean_def: erven2014_mermin
  value: 2.77
  uncertainty: 0.08
  unit: "dimensionless (absolute Mermin parameter)"
  theory_bound: "(2, 4]"
  theory_bound_name: "Classical finite-mixture ceiling 2 and derived Pauli Mermin norm 4"
  pass: true
  reference: "Erven et al., Nature Photonics 8, 292-296 (2014), Fig. 2; arXiv:1309.1379"
  doi: "10.1038/nphoton.2014.50"
  year: 2014
  lab: "Waterloo / Bristol / Innsbruck"
  witness_level: intended
  note: "Reported one-standard-deviation Poisson counting error. Locality and freedom-of-choice loopholes addressed; detection/fair-sampling assumptions remain. (2,4] is a nonclassical witness window, not a prediction that every quantum state violates Mermin."
- name: hamel2014_mermin
  display_name: "Direct photon-triplet Mermin test (Hamel 2014)"
  lean_def: hamel2014_mermin
  value: 3.04
  uncertainty: 0.10
  unit: "dimensionless (absolute Mermin parameter)"
  theory_bound: "(2, 4]"
  theory_bound_name: "Classical finite-mixture ceiling 2 and derived Pauli Mermin norm 4"
  pass: true
  reference: "Hamel et al., Nature Photonics 8, 801-807 (2014); arXiv:1404.7131v1, Table I"
  doi: "10.1038/nphoton.2014.218"
  year: 2014
  lab: "Waterloo / NIST / Stockholm"
  witness_level: intended
  note: "Table I gives 3.04 ± 0.10 for Mermin, distinct from 4.88 ± 0.16 for Svetlichny. This comparison retains detection and apparatus assumptions; Mermin violation alone does not exclude all hybrid nonlocal models."
-/

/- NARRATIVE
The Mermin operator has norm four in the repo's three-qubit Pauli model.
Its classical counterpart cannot exceed two, even when the deterministic
assignments are mixed with arbitrary nonnegative probabilities adding to one.
The entire reported intervals of Erven 2014 and Hamel 2014 lie between these
limits. The proofs therefore rule out every finite classical mixture whose
predicted absolute correlation is required to lie in those intervals. They
do not derive the observations, close the detection loophole, or assign a
frequentist significance to an interval. The signed and absolute parameters
are distinguished explicitly, matching the experimental convention.
-/

/- PLAIN
Mixing recipes that each make at most two portions cannot produce more than
two portions on average. The classical Mermin models obey that rule; the
quantum operator permits four. Both laboratory intervals sit above two and
below four, so no classical recipe mixture can hit them.
confidence: 85
breaks: Portions stand for signed correlations and their absolute value. Experimental error bars and fair sampling are assumptions about the apparatus, not guarantees supplied by this averaging argument.
-/

/- REFERENCES
PAPER: Erven et al., "Experimental three-photon quantum nonlocality under strict locality conditions", Nature Photonics 8, 292-296 (2014)
  url: https://arxiv.org/abs/1309.1379
  doi: 10.1038/nphoton.2014.50
  "Figure 2 and the abstract report M = 2.77 ± 0.08."
PAPER: Hamel et al., "Direct generation of three-photon polarization entanglement", Nature Photonics 8, 801-807 (2014)
  url: https://arxiv.org/abs/1404.7131
  doi: 10.1038/nphoton.2014.218
  "Table I separates Mermin 3.04 ± 0.10 from Svetlichny 4.88 ± 0.16."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.Quantum.MerminGHZ
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

open scoped BigOperators Matrix.Norms.L2Operator

namespace PhysProof

/-- A finite local hidden-variable model with setting-independent weights.
Each party preassigns a dichotomic response to each of its two settings.
The model does not include detector selection or setting-dependent sampling. -/
structure FiniteMerminModel (n : ℕ) where
  weight : Fin n → ℝ
  weight_nonneg : ∀ i, 0 ≤ weight i
  weight_sum : ∑ i, weight i = 1
  x : Fin n → Fin 3 → ℝ
  y : Fin n → Fin 3 → ℝ
  x_dichotomic : ∀ i j, x i j = 1 ∨ x i j = -1
  y_dichotomic : ∀ i j, y i j = 1 ∨ y i j = -1

/-- The signed Mermin correlation of the finite probability mixture. -/
noncomputable def FiniteMerminModel.correlation {n : ℕ} (m : FiniteMerminModel n) : ℝ :=
  ∑ i, m.weight i * (m.x i 0 * m.y i 1 * m.y i 2 +
    m.y i 0 * m.x i 1 * m.y i 2 + m.y i 0 * m.y i 1 * m.x i 2 -
    m.x i 0 * m.x i 1 * m.x i 2)

/-- Averaging the in-house pointwise Mermin inequality preserves its upper bound. -/
theorem FiniteMerminModel.correlation_le_two {n : ℕ} (m : FiniteMerminModel n) :
    m.correlation ≤ 2 := by
  calc
    m.correlation ≤ ∑ i, m.weight i * 2 := by
      apply Finset.sum_le_sum
      intro i _
      exact mul_le_mul_of_nonneg_left
        (Quantum.MerminGHZ.mermin_lhv_le_two _ _ _ _ _ _
          (m.x_dichotomic i 0) (m.x_dichotomic i 1) (m.x_dichotomic i 2)
          (m.y_dichotomic i 0) (m.y_dichotomic i 1) (m.y_dichotomic i 2))
        (m.weight_nonneg i)
    _ = 2 := by rw [← Finset.sum_mul, m.weight_sum, one_mul]

/-- The lower bound is needed because the papers report an absolute parameter. -/
theorem FiniteMerminModel.neg_two_le_correlation {n : ℕ} (m : FiniteMerminModel n) :
    -2 ≤ m.correlation := by
  calc
    (-2 : ℝ) = ∑ i, m.weight i * (-2) := by
      rw [← Finset.sum_mul, m.weight_sum, one_mul]
    _ ≤ m.correlation := by
      apply Finset.sum_le_sum
      intro i _
      exact mul_le_mul_of_nonneg_left
        (Quantum.MerminGHZ.mermin_lhv_neg_two_le _ _ _ _ _ _
          (m.x_dichotomic i 0) (m.x_dichotomic i 1) (m.x_dichotomic i 2)
          (m.y_dichotomic i 0) (m.y_dichotomic i 1) (m.y_dichotomic i 2))
        (m.weight_nonneg i)

/-- Every finite probabilistic local model obeys the absolute Mermin inequality. -/
theorem FiniteMerminModel.abs_correlation_le_two {n : ℕ} (m : FiniteMerminModel n) :
    |m.correlation| ≤ 2 :=
  abs_le.mpr ⟨m.neg_two_le_correlation, m.correlation_le_two⟩

/-- An inhabited model attains the bound: the assumptions are satisfiable. -/
def merminAllPlus : FiniteMerminModel 1 where
  weight := fun _ => 1
  weight_nonneg := by intros; norm_num
  weight_sum := by simp
  x := fun _ _ => 1
  y := fun _ _ => 1
  x_dichotomic := by intros; exact Or.inl rfl
  y_dichotomic := by intros; exact Or.inl rfl

example : merminAllPlus.correlation = 2 := by
  norm_num [FiniteMerminModel.correlation, merminAllPlus]

/-- The published Fig. 2 Mermin parameter and its Poisson counting uncertainty. -/
def erven2014_mermin : Measurement where
  experimentName := "Erven 2014 three-photon Mermin parameter"
  source := "Erven et al., Nature Photonics 8, 292 (2014), Fig. 2"
  doi := "10.1038/nphoton.2014.50"
  year := 2014
  value := 277 / 100
  uncertainty := 8 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The Mermin (not Svetlichny) entry of Hamel's Table I. -/
def hamel2014_mermin : Measurement where
  experimentName := "Hamel 2014 directly generated photon-triplet Mermin parameter"
  source := "Hamel et al., Nature Photonics 8, 801 (2014), Table I"
  doi := "10.1038/nphoton.2014.218"
  year := 2014
  value := 304 / 100
  uncertainty := 10 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

inductive Erven2014MerminTest : Type
inductive Hamel2014MerminTest : Type

noncomputable instance : TestablePrediction Erven2014MerminTest where
  theoreticalBound := Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖
  measurement := erven2014_mermin

noncomputable instance : TestablePrediction Hamel2014MerminTest where
  theoreticalBound := Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖
  measurement := hamel2014_mermin

/-- The full Erven interval fits the operator-derived nonclassical witness window. -/
theorem erven2014MerminTest_consistent :
    TestablePrediction.isConsistent (alpha := Erven2014MerminTest) := by
  change erven2014_mermin.interval ⊆ Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖
  rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
  intro v hv
  norm_num [Measurement.interval, erven2014_mermin] at hv
  constructor <;> linarith [hv.1, hv.2]

/-- The full Hamel interval fits the same independently derived window. -/
theorem hamel2014MerminTest_consistent :
    TestablePrediction.isConsistent (alpha := Hamel2014MerminTest) := by
  change hamel2014_mermin.interval ⊆ Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖
  rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
  intro v hv
  norm_num [Measurement.interval, hamel2014_mermin] at hv
  constructor <;> linarith [hv.1, hv.2]

/-- The two external observations used in this certificate. -/
def merminExpansionCorpus : List Measurement := [erven2014_mermin, hamel2014_mermin]

theorem merminExpansionCorpus_length : merminExpansionCorpus.length = 2 := rfl

/-- A shared bound whose upper endpoint actually depends on the operator theorem. -/
theorem mermin_expansion_matches_derived :
    ∀ d ∈ merminExpansionCorpus, d.consistentWith
      (Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖) := by
  intro d hd
  simp only [merminExpansionCorpus, List.mem_cons, List.not_mem_nil, or_false] at hd
  rcases hd with rfl | rfl
  · exact erven2014MerminTest_consistent
  · exact hamel2014MerminTest_consistent

/-- Strong model exclusion: no permitted prediction is anywhere in either interval.
This is a mathematical consequence conditional on the encoded data and model's
applicability, not a proof of fair sampling or a statistical hypothesis test. -/
theorem mermin_expansion_excludes_finite_local_models :
    ∀ d ∈ merminExpansionCorpus, ∀ n (m : FiniteMerminModel n),
      |m.correlation| ∉ d.interval := by
  intro d hd n m hmem
  exact (not_lt_of_ge m.abs_correlation_le_two)
    ((mermin_expansion_matches_derived d hd hmem).1)

theorem erven2014_mermin_refutes_classical :
    ¬ erven2014_mermin.consistentWith (Set.Iic 2) := by
  intro h
  have hh := h erven2014_mermin.value_mem_interval
  norm_num [erven2014_mermin] at hh

theorem hamel2014_mermin_refutes_classical :
    ¬ hamel2014_mermin.consistentWith (Set.Iic 2) := by
  intro h
  have hh := h hamel2014_mermin.value_mem_interval
  norm_num [hamel2014_mermin] at hh

/-- The precise scope exported into the unified theorem. -/
def MerminExpansionCertificate : Prop :=
  ‖Quantum.MerminGHZ.merminOp‖ = 4 ∧
  (∀ n (m : FiniteMerminModel n), |m.correlation| ≤ 2) ∧
  (∀ d ∈ merminExpansionCorpus, d.consistentWith
    (Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖)) ∧
  ∀ d ∈ merminExpansionCorpus, ∀ n (m : FiniteMerminModel n),
    |m.correlation| ∉ d.interval

theorem mermin_expansion_certificate : MerminExpansionCertificate :=
  ⟨Quantum.MerminGHZ.norm_merminOp_eq_four,
    fun _ m => m.abs_correlation_le_two,
    mermin_expansion_matches_derived, mermin_expansion_excludes_finite_local_models⟩

#check FiniteMerminModel.abs_correlation_le_two
#check erven2014MerminTest_consistent
#check hamel2014MerminTest_consistent
#check mermin_expansion_certificate

example : |merminAllPlus.correlation| ∉ erven2014_mermin.interval :=
  mermin_expansion_excludes_finite_local_models _ (by simp [merminExpansionCorpus]) 1 _

assert_no_sorry mermin_expansion_certificate
assert_pure_kernel mermin_expansion_certificate
assert_pure_kernel erven2014_mermin_refutes_classical
assert_pure_kernel hamel2014_mermin_refutes_classical

/-- **Derived GHZ eigenvalue and all-versus-nothing operator lock for the Mermin corpus.**
    (1) `Matrix.mulVec merminOp ghzState = (4 : ℂ) • ghzState` — the three-qubit GHZ state is an
    exact eigenstate of `merminOp` with eigenvalue `4` (`mermin_ghz_value`);
    (2) `XYY * YXY * YYX = -XXX` — the all-versus-nothing algebraic sign conflict
    (`mermin_all_versus_nothing`);
    (3) `‖merminOp‖ = 4`, and both `erven2014_mermin` and `hamel2014_mermin` are
    consistent with `Set.Ioc 2 4`. -/
theorem mermin_corpus_ghz_eigenvalue_matches_derived :
    Matrix.mulVec Quantum.MerminGHZ.merminOp Quantum.MerminGHZ.ghzState =
      (4 : ℂ) • Quantum.MerminGHZ.ghzState ∧
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.YXY * Quantum.MerminGHZ.YYX =
      -Quantum.MerminGHZ.XXX ∧
    ‖Quantum.MerminGHZ.merminOp‖ = 4 ∧
    erven2014_mermin.consistentWith (Set.Ioc 2 4) ∧
    hamel2014_mermin.consistentWith (Set.Ioc 2 4) := by
  refine ⟨Quantum.MerminGHZ.mermin_ghz_value, Quantum.MerminGHZ.mermin_all_versus_nothing,
    Quantum.MerminGHZ.norm_merminOp_eq_four, ?_, ?_⟩
  · rw [← Quantum.MerminGHZ.norm_merminOp_eq_four]
    exact erven2014MerminTest_consistent
  · rw [← Quantum.MerminGHZ.norm_merminOp_eq_four]
    exact hamel2014MerminTest_consistent

/-- **Derived classical mixture ceiling and interval separation for the Mermin corpus.**
    (1) `merminAllPlus.correlation = 2` — the concrete deterministic model attains the
    classical upper bound;
    (2) every finite convex local mixture `m : FiniteMerminModel n` satisfies
    `|m.correlation| ≤ merminAllPlus.correlation`;
    (3) every `d ∈ merminExpansionCorpus` is consistent with
    `Set.Ioc merminAllPlus.correlation ‖merminOp‖` and excludes `|m.correlation|`
    from `d.interval` for every `FiniteMerminModel n`. -/
theorem mermin_corpus_classical_ceiling_matches_derived :
    merminAllPlus.correlation = 2 ∧
    (∀ n (m : FiniteMerminModel n), |m.correlation| ≤ merminAllPlus.correlation) ∧
    (∀ d ∈ merminExpansionCorpus,
      d.consistentWith (Set.Ioc merminAllPlus.correlation ‖Quantum.MerminGHZ.merminOp‖)) ∧
    ∀ d ∈ merminExpansionCorpus, ∀ n (m : FiniteMerminModel n),
      |m.correlation| ∉ d.interval := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨hplus, ?_, ?_, mermin_expansion_excludes_finite_local_models⟩
  · intro n m
    rw [hplus]
    exact m.abs_correlation_le_two
  · rw [hplus]
    exact mermin_expansion_matches_derived

example : hamel2014_mermin.consistentWith
    (Set.Ioc merminAllPlus.correlation ‖Quantum.MerminGHZ.merminOp‖) :=
  mermin_corpus_classical_ceiling_matches_derived.2.2.1 _ (by simp [merminExpansionCorpus])

#check mermin_corpus_ghz_eigenvalue_matches_derived
#check mermin_corpus_classical_ceiling_matches_derived

/-- **Derived four-observable GHZ stabilizer decomposition and product lock.**
    (1) `XYY * YXY * YYX * XXX = -1` — the symmetric four-observable all-versus-nothing
    product (`mermin_product_eq_neg_one`);
    (2) `XYY`, `YXY`, and `YYX` each stabilize `ghzState` with eigenvalue `+1` while `XXX`
    flips `ghzState` to `-ghzState`;
    (3) both `erven2014_mermin` and `hamel2014_mermin` lie inside
    `Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖`. -/
theorem mermin_corpus_four_observable_product_matches_derived :
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.YXY *
      Quantum.MerminGHZ.YYX * Quantum.MerminGHZ.XXX = -1 ∧
    Matrix.mulVec Quantum.MerminGHZ.XYY Quantum.MerminGHZ.ghzState =
      Quantum.MerminGHZ.ghzState ∧
    Matrix.mulVec Quantum.MerminGHZ.YXY Quantum.MerminGHZ.ghzState =
      Quantum.MerminGHZ.ghzState ∧
    Matrix.mulVec Quantum.MerminGHZ.YYX Quantum.MerminGHZ.ghzState =
      Quantum.MerminGHZ.ghzState ∧
    Matrix.mulVec Quantum.MerminGHZ.XXX Quantum.MerminGHZ.ghzState =
      -Quantum.MerminGHZ.ghzState ∧
    erven2014_mermin.consistentWith (Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖) ∧
    hamel2014_mermin.consistentWith (Set.Ioc 2 ‖Quantum.MerminGHZ.merminOp‖) :=
  ⟨Quantum.MerminGHZ.mermin_product_eq_neg_one,
    Quantum.MerminGHZ.XYY_mulVec_ghz,
    Quantum.MerminGHZ.YXY_mulVec_ghz,
    Quantum.MerminGHZ.YYX_mulVec_ghz,
    Quantum.MerminGHZ.XXX_mulVec_ghz,
    erven2014MerminTest_consistent,
    hamel2014MerminTest_consistent⟩

/-- **Derived finite-mixture separation margins and quantum ceiling headroom.**
    For every finite probabilistic local model `m : FiniteMerminModel n`:
    (1) `|m.correlation| + 69 / 100 ≤ (erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty`
    (the Erven 2014 1σ lower edge `2.69` exceeds every classical mixture by at least `0.69`);
    (2) `|m.correlation| + 94 / 100 ≤ (hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty`
    (the Hamel 2014 1σ lower edge `2.94` exceeds every classical mixture by at least `0.94`);
    (3) the 1σ upper edges of both measurements have positive headroom `115/100` and `86/100`
    below the derived quantum operator norm `‖merminOp‖ = 4`. -/
theorem mermin_corpus_mixture_gap_matches_derived :
    (∀ n (m : FiniteMerminModel n),
      |m.correlation| + 69 / 100 ≤
        (erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty) ∧
    (∀ n (m : FiniteMerminModel n),
      |m.correlation| + 94 / 100 ≤
        (hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) ∧
    (erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty + 115 / 100 =
      ‖Quantum.MerminGHZ.merminOp‖ ∧
    (hamel2014_mermin.value : ℝ) + hamel2014_mermin.uncertainty + 86 / 100 =
      ‖Quantum.MerminGHZ.merminOp‖ := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro n m
    have hle := m.abs_correlation_le_two
    have he : (erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty = 269 / 100 := by
      norm_num [erven2014_mermin]
    linarith
  · intro n m
    have hle := m.abs_correlation_le_two
    have hh : (hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty = 294 / 100 := by
      norm_num [hamel2014_mermin]
    linarith
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    norm_num [erven2014_mermin]
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
    norm_num [hamel2014_mermin]

#check mermin_corpus_four_observable_product_matches_derived
#check mermin_corpus_mixture_gap_matches_derived

/-- **Derived four-observable joint measurability, involution squares, and classical refutations.**
    Connects the pairwise commutativity (`XYY_YXY_commute`, ..., `YYX_XXX_commute`) and
    dichotomic involution squares (`XYY_sq`, `YXY_sq`, `YYX_sq`, `XXX_sq`) of the four
    three-qubit Mermin observables to the operator-norm sandwich `‖merminOp‖ ≤ 4 ∧ 4 ≤ ‖merminOp‖`
    and the experimental refutations of the classical half-line `Set.Iic 2`. -/
theorem mermin_corpus_joint_measurability_and_involution_matches_derived :
    Commute Quantum.MerminGHZ.XYY Quantum.MerminGHZ.YXY ∧
    Commute Quantum.MerminGHZ.XYY Quantum.MerminGHZ.YYX ∧
    Commute Quantum.MerminGHZ.YXY Quantum.MerminGHZ.YYX ∧
    Commute Quantum.MerminGHZ.XYY Quantum.MerminGHZ.XXX ∧
    Commute Quantum.MerminGHZ.YXY Quantum.MerminGHZ.XXX ∧
    Commute Quantum.MerminGHZ.YYX Quantum.MerminGHZ.XXX ∧
    Quantum.MerminGHZ.XYY * Quantum.MerminGHZ.XYY = 1 ∧
    Quantum.MerminGHZ.YXY * Quantum.MerminGHZ.YXY = 1 ∧
    Quantum.MerminGHZ.YYX * Quantum.MerminGHZ.YYX = 1 ∧
    Quantum.MerminGHZ.XXX * Quantum.MerminGHZ.XXX = 1 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ≤ 4 ∧
    (4 : ℝ) ≤ ‖Quantum.MerminGHZ.merminOp‖ ∧
    ¬ erven2014_mermin.consistentWith (Set.Iic 2) ∧
    ¬ hamel2014_mermin.consistentWith (Set.Iic 2) :=
  ⟨Quantum.MerminGHZ.XYY_YXY_commute,
    Quantum.MerminGHZ.XYY_YYX_commute,
    Quantum.MerminGHZ.YXY_YYX_commute,
    Quantum.MerminGHZ.XYY_XXX_commute,
    Quantum.MerminGHZ.YXY_XXX_commute,
    Quantum.MerminGHZ.YYX_XXX_commute,
    Quantum.MerminGHZ.XYY_sq,
    Quantum.MerminGHZ.YXY_sq,
    Quantum.MerminGHZ.YYX_sq,
    Quantum.MerminGHZ.XXX_sq,
    Quantum.MerminGHZ.norm_merminOp_le_four,
    Quantum.MerminGHZ.four_le_norm_merminOp,
    erven2014_mermin_refutes_classical,
    hamel2014_mermin_refutes_classical⟩

/-- **Derived signed finite-mixture bracket, factor-two quantum ceiling, and interval ordering.**
    (1) for every finite probabilistic local model `m : FiniteMerminModel n`,
    `-merminAllPlus.correlation ≤ m.correlation ∧ m.correlation ≤ merminAllPlus.correlation`;
    (2) the derived quantum operator norm doubles the classical ceiling:
    `‖merminOp‖ = 2 * merminAllPlus.correlation`;
    (3) the 1σ upper edge of `erven2014_mermin` (`285/100`) lies strictly below the 1σ lower
    edge of `hamel2014_mermin` (`294/100`), with both intervals contained in
    `Set.Ioc merminAllPlus.correlation ‖merminOp‖`. -/
theorem mermin_corpus_signed_mixture_bounds_and_ordering_matches_derived :
    (∀ n (m : FiniteMerminModel n),
      -merminAllPlus.correlation ≤ m.correlation ∧
      m.correlation ≤ merminAllPlus.correlation) ∧
    ‖Quantum.MerminGHZ.merminOp‖ = 2 * merminAllPlus.correlation ∧
    (erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty <
      (hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty ∧
    ∀ d ∈ merminExpansionCorpus,
      d.consistentWith (Set.Ioc merminAllPlus.correlation ‖Quantum.MerminGHZ.merminOp‖) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨?_, ?_, by norm_num [erven2014_mermin, hamel2014_mermin],
    mermin_corpus_classical_ceiling_matches_derived.2.2.1⟩
  · intro n m
    rw [hplus]
    exact ⟨m.neg_two_le_correlation, m.correlation_le_two⟩
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]
    norm_num

/-- **Derived Hermiticity/self-adjointness of the four Mermin observables and GHZ visibility ratios.**
    (1) all four three-qubit Mermin observables are Hermitian and self-adjoint
    (`XYY_isHermitian`, `YXY_isHermitian`, `YYX_isHermitian`, `XXX_isHermitian`,
    `XYY_isSelfAdjoint`, `YXY_isSelfAdjoint`, `YYX_isSelfAdjoint`, `XXX_isSelfAdjoint`);
    (2) the normalized GHZ visibility ratios relative to `‖merminOp‖ = 4` evaluate to
    `(erven2014_mermin.value : ℝ) / ‖merminOp‖ = 277 / 400` and
    `(hamel2014_mermin.value : ℝ) / ‖merminOp‖ = 19 / 25`, both strictly exceeding the
    classical visibility threshold `merminAllPlus.correlation / ‖merminOp‖ = 1 / 2`;
    (3) both experimental 1σ intervals satisfy tight bilateral `.consistentWith` bounds. -/
theorem mermin_corpus_hermitian_observables_and_visibility_matches_derived :
    (Quantum.MerminGHZ.XYY.IsHermitian ∧
     Quantum.MerminGHZ.YXY.IsHermitian ∧
     Quantum.MerminGHZ.YYX.IsHermitian ∧
     Quantum.MerminGHZ.XXX.IsHermitian ∧
     IsSelfAdjoint Quantum.MerminGHZ.XYY ∧
     IsSelfAdjoint Quantum.MerminGHZ.YXY ∧
     IsSelfAdjoint Quantum.MerminGHZ.YYX ∧
     IsSelfAdjoint Quantum.MerminGHZ.XXX) ∧
    merminAllPlus.correlation / ‖Quantum.MerminGHZ.merminOp‖ = 1 / 2 ∧
    (erven2014_mermin.value : ℝ) / ‖Quantum.MerminGHZ.merminOp‖ = 277 / 400 ∧
    (hamel2014_mermin.value : ℝ) / ‖Quantum.MerminGHZ.merminOp‖ = 19 / 25 ∧
    erven2014_mermin.consistentWith (Set.Icc (269 / 100 : ℝ) (285 / 100)) ∧
    hamel2014_mermin.consistentWith (Set.Icc (294 / 100 : ℝ) (314 / 100)) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨⟨Quantum.MerminGHZ.XYY_isHermitian,
    Quantum.MerminGHZ.YXY_isHermitian,
    Quantum.MerminGHZ.YYX_isHermitian,
    Quantum.MerminGHZ.XXX_isHermitian,
    Quantum.MerminGHZ.XYY_isSelfAdjoint,
    Quantum.MerminGHZ.YXY_isSelfAdjoint,
    Quantum.MerminGHZ.YYX_isSelfAdjoint,
    Quantum.MerminGHZ.XXX_isSelfAdjoint⟩, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hplus, Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [erven2014_mermin]
  · rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [hamel2014_mermin]
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [erven2014_mermin]) (by norm_num [erven2014_mermin])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [hamel2014_mermin]) (by norm_num [hamel2014_mermin])

/-- **Derived cascaded-SPDC Mermin gain, inter-experiment separation, and quantum ceiling deficit.**
    (1) the central-value improvement from four-photon SPDC (`erven2014_mermin`) to
    cascaded SPDC (`hamel2014_mermin`) is `27 / 100`, with 1σ edge separation `9 / 100`;
    (2) the remaining deficits below the derived quantum norm `‖merminOp‖ = 4` at the 1σ upper
    edges are `23 / 20` (`Erven`) and `43 / 50` (`Hamel`);
    (3) the two experimental intervals are disjoint (`erven2014_mermin.disjointFrom hamel2014_mermin`)
    and both are consistent with `Set.Icc merminAllPlus.correlation ‖merminOp‖`. -/
theorem mermin_corpus_cascade_gain_and_quantum_deficit_matches_derived :
    (hamel2014_mermin.value : ℝ) - (erven2014_mermin.value : ℝ) = 27 / 100 ∧
    ((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) -
      ((erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty) = 9 / 100 ∧
    ‖Quantum.MerminGHZ.merminOp‖ -
      ((erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty) = 23 / 20 ∧
    ‖Quantum.MerminGHZ.merminOp‖ -
      ((hamel2014_mermin.value : ℝ) + hamel2014_mermin.uncertainty) = 43 / 50 ∧
    erven2014_mermin.disjointFrom hamel2014_mermin ∧
    erven2014_mermin.consistentWith
      (Set.Icc merminAllPlus.correlation ‖Quantum.MerminGHZ.merminOp‖) ∧
    hamel2014_mermin.consistentWith
      (Set.Icc merminAllPlus.correlation ‖Quantum.MerminGHZ.merminOp‖) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨by norm_num [erven2014_mermin, hamel2014_mermin],
    by norm_num [erven2014_mermin, hamel2014_mermin],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [erven2014_mermin],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [hamel2014_mermin],
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [erven2014_mermin, hamel2014_mermin]),
    ?_, ?_⟩
  · rw [hplus, Quantum.MerminGHZ.norm_merminOp_eq_four]
    exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [erven2014_mermin]) (by norm_num [erven2014_mermin])
  · rw [hplus, Quantum.MerminGHZ.norm_merminOp_eq_four]
    exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [hamel2014_mermin]) (by norm_num [hamel2014_mermin])

open Matrix in
open scoped Kronecker in
/-- **Derived Bell-singlet eigenvalue, pairwise Bell orthogonality, and exact σ-significance of Erven/Hamel
    (`mermin_corpus_sigma_significance_and_bell_singlet_matches_derived`):**
    (1) `(σZ ⊗ₖ σZ) *ᵥ singletState = (-1 : ℂ) • singletState` (`ZZ_mulVec_singlet`) and the four
    Bell basis vectors are pairwise orthogonal (`bell_basis_pairwise_orthogonal`);
    (2) relative to the derived finite-mixture ceiling `merminAllPlus.correlation = 2`, the Erven 2014
    violation significance is `((erven2014_mermin.value : ℝ) - merminAllPlus.correlation) / erven2014_mermin.uncertainty = 77 / 8 ∈ (9, 10)`
    and the Hamel 2014 violation significance is `((hamel2014_mermin.value : ℝ) - merminAllPlus.correlation) / hamel2014_mermin.uncertainty = 52 / 5 ∈ (10, 11)`;
    (3) both `Erven2014MerminTest` and `Hamel2014MerminTest` satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_corpus_sigma_significance_and_bell_singlet_matches_derived :
    (Quantum.Pauli.σZ ⊗ₖ Quantum.Pauli.σZ) *ᵥ
      Quantum.MerminGHZ.singletState = (-1 : ℂ) • Quantum.MerminGHZ.singletState ∧
    ((star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPsiPlus = 0 ∧
     (star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPhiMinus = 0 ∧
     (star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0 ∧
     (star Quantum.MerminGHZ.bellPsiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPhiMinus = 0 ∧
     (star Quantum.MerminGHZ.bellPsiPlus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0 ∧
     (star Quantum.MerminGHZ.bellPhiMinus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0) ∧
    ((erven2014_mermin.value : ℝ) - merminAllPlus.correlation) /
      erven2014_mermin.uncertainty = 77 / 8 ∧
    ((hamel2014_mermin.value : ℝ) - merminAllPlus.correlation) /
      hamel2014_mermin.uncertainty = 52 / 5 ∧
    TestablePrediction.isConsistent (alpha := Erven2014MerminTest) ∧
    TestablePrediction.isConsistent (alpha := Hamel2014MerminTest) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨Quantum.MerminGHZ.ZZ_mulVec_singlet,
    Quantum.MerminGHZ.bell_basis_pairwise_orthogonal,
    by rw [hplus]; norm_num [erven2014_mermin],
    by rw [hplus]; norm_num [hamel2014_mermin],
    erven2014MerminTest_consistent,
    hamel2014MerminTest_consistent⟩

/-- **Derived squared Mermin operator-norm ratio (`16 = 4 × 4`) and corpus squared-endpoint separation
    (`mermin_corpus_squared_window_and_normalized_excess_matches_derived`):**
    (1) `‖merminOp‖ ^ 2 = 4 * merminAllPlus.correlation ^ 2` (`16 = 4 * 4`) and
    `‖merminOp‖ ^ 2 - merminAllPlus.correlation ^ 2 = 12`;
    (2) for every `d ∈ merminExpansionCorpus`, the squared 1σ lower edge strictly exceeds
    `merminAllPlus.correlation ^ 2 = 4` and the squared 1σ upper edge lies strictly below
    `‖merminOp‖ ^ 2 = 16`;
    (3) both `erven2014_mermin` and `hamel2014_mermin` satisfy tight bilateral `.consistentWith`
    bounds on `Set.Icc (269 / 100 : ℝ) (285 / 100)` and `Set.Icc (294 / 100 : ℝ) (314 / 100)`. -/
theorem mermin_corpus_squared_window_and_normalized_excess_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ ^ 2 = 4 * merminAllPlus.correlation ^ 2 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 2 - merminAllPlus.correlation ^ 2 = 12 ∧
    (∀ d ∈ merminExpansionCorpus,
      merminAllPlus.correlation ^ 2 < ((d.value : ℝ) - d.uncertainty) ^ 2 ∧
      ((d.value : ℝ) + d.uncertainty) ^ 2 < ‖Quantum.MerminGHZ.merminOp‖ ^ 2) ∧
    erven2014_mermin.consistentWith (Set.Icc (269 / 100 : ℝ) (285 / 100)) ∧
    hamel2014_mermin.consistentWith (Set.Icc (294 / 100 : ℝ) (314 / 100)) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num,
    ?_,
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [erven2014_mermin]) (by norm_num [erven2014_mermin]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [hamel2014_mermin]) (by norm_num [hamel2014_mermin])⟩
  intro d hd
  rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]
  simp only [merminExpansionCorpus, List.mem_cons, List.not_mem_nil, or_false] at hd
  rcases hd with rfl | rfl <;>
    constructor <;> norm_num [erven2014_mermin, hamel2014_mermin]

/-- **Derived quantum-over-classical Mermin corridor width (`= 2`) and normalized quantum-advantage fractions
    (`mermin_corpus_normalized_excess_fraction_and_corridor_width_matches_derived`):**
    (1) `‖merminOp‖ - merminAllPlus.correlation = 2`, `‖merminOp‖ / merminAllPlus.correlation = 2`,
    and for every `n : ℕ` and `m : FiniteMerminModel n`, `2 ≤ ‖merminOp‖ - |m.correlation|`;
    (2) the normalized quantum-advantage fractions `((d.value : ℝ) - merminAllPlus.correlation) / (‖merminOp‖ - merminAllPlus.correlation)`
    evaluate to `77 / 200` (`Erven 2014`) and `13 / 25` (`Hamel 2014`, exceeding the `1 / 2` corridor midpoint);
    (3) both `erven2014_mermin` and `hamel2014_mermin` satisfy tight bilateral `.consistentWith` witnesses. -/
theorem mermin_corpus_normalized_excess_fraction_and_corridor_width_matches_derived :
    ‖Quantum.MerminGHZ.merminOp‖ - merminAllPlus.correlation = 2 ∧
    ‖Quantum.MerminGHZ.merminOp‖ / merminAllPlus.correlation = 2 ∧
    (∀ (n : ℕ) (m : FiniteMerminModel n),
      2 ≤ ‖Quantum.MerminGHZ.merminOp‖ - |m.correlation|) ∧
    ((erven2014_mermin.value : ℝ) - merminAllPlus.correlation) /
      (‖Quantum.MerminGHZ.merminOp‖ - merminAllPlus.correlation) = 77 / 200 ∧
    ((hamel2014_mermin.value : ℝ) - merminAllPlus.correlation) /
      (‖Quantum.MerminGHZ.merminOp‖ - merminAllPlus.correlation) = 13 / 25 ∧
    erven2014_mermin.consistentWith (Set.Icc (269 / 100 : ℝ) (285 / 100)) ∧
    hamel2014_mermin.consistentWith (Set.Icc (294 / 100 : ℝ) (314 / 100)) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num,
    fun n m => by
      have habs := m.abs_correlation_le_two
      rw [Quantum.MerminGHZ.norm_merminOp_eq_four]
      linarith,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num [erven2014_mermin],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num [hamel2014_mermin],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [erven2014_mermin]) (by norm_num [erven2014_mermin]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [hamel2014_mermin]) (by norm_num [hamel2014_mermin])⟩

/-- **Derived finite-mixture squared ceiling (`m.correlation² ≤ 4`), squared 1σ lower margins, and 1σ lower-edge significances
    (`mermin_corpus_squared_deficit_and_sigma_lower_margins_matches_derived`):**
    (1) for every `n : ℕ` and `m : FiniteMerminModel n`, `m.correlation ^ 2 ≤ 4`, so the squared 1σ
    lower edges of `erven2014_mermin` and `hamel2014_mermin` exceed `m.correlation ^ 2` by at least
    `32361 / 10000` and `11609 / 2500`;
    (2) the worst-case 1σ lower-edge significances `(((d.value : ℝ) - d.uncertainty) - merminAllPlus.correlation) / d.uncertainty`
    equal `69 / 8` (`Erven 2014`) and `47 / 5` (`Hamel 2014`);
    (3) both `Erven2014MerminTest` and `Hamel2014MerminTest` satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_corpus_squared_deficit_and_sigma_lower_margins_matches_derived :
    (∀ (n : ℕ) (m : FiniteMerminModel n),
      m.correlation ^ 2 ≤ 4 ∧
      (32361 / 10000 : ℝ) ≤
        ((erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty) ^ 2 -
          m.correlation ^ 2 ∧
      (11609 / 2500 : ℝ) ≤
        ((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) ^ 2 -
          m.correlation ^ 2) ∧
    (((erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty) -
      merminAllPlus.correlation) / erven2014_mermin.uncertainty = 69 / 8 ∧
    (((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) -
      merminAllPlus.correlation) / hamel2014_mermin.uncertainty = 47 / 5 ∧
    TestablePrediction.isConsistent (alpha := Erven2014MerminTest) ∧
    TestablePrediction.isConsistent (alpha := Hamel2014MerminTest) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨?_,
    by rw [hplus]; norm_num [erven2014_mermin],
    by rw [hplus]; norm_num [hamel2014_mermin],
    erven2014MerminTest_consistent,
    hamel2014MerminTest_consistent⟩
  intro n m
  have hlo := m.neg_two_le_correlation
  have hhi := m.correlation_le_two
  have hsq : m.correlation ^ 2 ≤ 4 := by nlinarith
  have herv : ((erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty) ^ 2 = 72361 / 10000 := by
    norm_num [erven2014_mermin]
  have hham : ((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) ^ 2 = 21609 / 2500 := by
    norm_num [hamel2014_mermin]
  exact ⟨hsq, by linarith, by linarith⟩

/-- **Derived normalized GHZ visibility intervals, LHV visibility ceiling `1/2`, and uncertainty ratio
    (`mermin_corpus_normalized_visibility_corridor_and_uncertainty_ratio_matches_derived`):**
    (1) for every `n : ℕ` and `m : FiniteMerminModel n`, the normalized correlation
    `m.correlation / ‖merminOp‖` lies in `Set.Icc (-1 / 2 : ℝ) (1 / 2)`, with
    `merminAllPlus.correlation / ‖merminOp‖ = 1 / 2`;
    (2) the 1σ normalized visibility endpoints of `erven2014_mermin` and `hamel2014_mermin` evaluate
    to `(269 / 400, 57 / 80)` and `(147 / 200, 157 / 200)`, and the uncertainty ratio is
    `(hamel2014_mermin.uncertainty : ℝ) / erven2014_mermin.uncertainty = 5 / 4`;
    (3) `erven2014_mermin` and `hamel2014_mermin` are disjoint and satisfy tight bilateral
    `.consistentWith` bounds. -/
theorem mermin_corpus_normalized_visibility_corridor_and_uncertainty_ratio_matches_derived :
    (∀ (n : ℕ) (m : FiniteMerminModel n),
      m.correlation / ‖Quantum.MerminGHZ.merminOp‖ ∈ Set.Icc (-1 / 2 : ℝ) (1 / 2)) ∧
    merminAllPlus.correlation / ‖Quantum.MerminGHZ.merminOp‖ = 1 / 2 ∧
    (((erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 269 / 400 ∧
     ((erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 57 / 80) ∧
    (((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 147 / 200 ∧
     ((hamel2014_mermin.value : ℝ) + hamel2014_mermin.uncertainty) /
      ‖Quantum.MerminGHZ.merminOp‖ = 157 / 200) ∧
    (hamel2014_mermin.uncertainty : ℝ) / erven2014_mermin.uncertainty = 5 / 4 ∧
    erven2014_mermin.disjointFrom hamel2014_mermin ∧
    erven2014_mermin.consistentWith (Set.Icc (269 / 100 : ℝ) (285 / 100)) ∧
    hamel2014_mermin.consistentWith (Set.Icc (294 / 100 : ℝ) (314 / 100)) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨?_,
    by rw [hplus, Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num,
    ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [erven2014_mermin],
     by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [erven2014_mermin]⟩,
    ⟨by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [hamel2014_mermin],
     by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num [hamel2014_mermin]⟩,
    by norm_num [hamel2014_mermin, erven2014_mermin],
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [erven2014_mermin, hamel2014_mermin]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [erven2014_mermin]) (by norm_num [erven2014_mermin]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [hamel2014_mermin]) (by norm_num [hamel2014_mermin])⟩
  intro n m
  rw [Quantum.MerminGHZ.norm_merminOp_eq_four, Set.mem_Icc]
  have hlo := m.neg_two_le_correlation
  have hhi := m.correlation_le_two
  constructor <;> linarith

/-- **Derived fourth-power LHV ceiling `M⁴ ≤ 16`, quantum fourth-power `‖merminOp‖⁴ = 256`, and 1σ inter-node gap
    (`mermin_corpus_fourth_power_lhv_ceiling_and_inter_node_gap_matches_derived`):**
    (1) for every `n : ℕ` and `m : FiniteMerminModel n`, `m.correlation ^ 4 ≤ 16`, while
    `‖merminOp‖ ^ 4 = 256 = 16 * merminAllPlus.correlation ^ 4`;
    (2) the fourth powers of `erven2014_mermin.value` and `hamel2014_mermin.value` evaluate to
    `5887339441 / 100000000` and `33362176 / 390625` (both strictly above `16`), and the 1σ inter-node
    gap is `((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) - ((erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty) = 9 / 100`;
    (3) both `Erven2014MerminTest` and `Hamel2014MerminTest` satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_corpus_fourth_power_lhv_ceiling_and_inter_node_gap_matches_derived :
    (∀ (n : ℕ) (m : FiniteMerminModel n), m.correlation ^ 4 ≤ 16) ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 4 = 256 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 4 = 16 * merminAllPlus.correlation ^ 4 ∧
    (erven2014_mermin.value : ℝ) ^ 4 = 5887339441 / 100000000 ∧
    (hamel2014_mermin.value : ℝ) ^ 4 = 33362176 / 390625 ∧
    ((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) -
      ((erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty) = 9 / 100 ∧
    TestablePrediction.isConsistent (alpha := Erven2014MerminTest) ∧
    TestablePrediction.isConsistent (alpha := Hamel2014MerminTest) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨?_,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num,
    by norm_num [erven2014_mermin],
    by norm_num [hamel2014_mermin],
    by norm_num [hamel2014_mermin, erven2014_mermin],
    erven2014MerminTest_consistent,
    hamel2014MerminTest_consistent⟩
  intro n m
  have hlo := m.neg_two_le_correlation
  have hhi := m.correlation_le_two
  have hsq : m.correlation ^ 2 ≤ 4 := by nlinarith
  have hsq0 : 0 ≤ m.correlation ^ 2 := sq_nonneg m.correlation
  nlinarith

/-- **Derived LHV squared-headroom floor `(4 - M)(4 + M) ≥ 12`, 1σ endpoint products, and headroom-to-excess ratios
    (`mermin_corpus_1sigma_prod_matches_derived`):**
    (1) for every `n : ℕ` and `m : FiniteMerminModel n`, `(4 - m.correlation) * (4 + m.correlation) ≥ 12`;
    (2) the 1σ endpoint products evaluate to `15333 / 2000` for `erven2014_mermin` and `23079 / 2500`
    for `hamel2014_mermin`, and the quantum-headroom-to-LHV-excess ratios equal `123 / 77` and `12 / 13`;
    (3) `erven2014_mermin` and `hamel2014_mermin` satisfy tight bilateral `.consistentWith` bounds. -/
theorem mermin_corpus_1sigma_prod_matches_derived :
    (∀ (n : ℕ) (m : FiniteMerminModel n),
      12 ≤ (4 - m.correlation) * (4 + m.correlation)) ∧
    ((erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty) *
      ((erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty) = 15333 / 2000 ∧
    ((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) *
      ((hamel2014_mermin.value : ℝ) + hamel2014_mermin.uncertainty) = 23079 / 2500 ∧
    (‖Quantum.MerminGHZ.merminOp‖ - (erven2014_mermin.value : ℝ)) /
      ((erven2014_mermin.value : ℝ) - merminAllPlus.correlation) = 123 / 77 ∧
    (‖Quantum.MerminGHZ.merminOp‖ - (hamel2014_mermin.value : ℝ)) /
      ((hamel2014_mermin.value : ℝ) - merminAllPlus.correlation) = 12 / 13 ∧
    erven2014_mermin.consistentWith (Set.Icc (269 / 100 : ℝ) (285 / 100)) ∧
    hamel2014_mermin.consistentWith (Set.Icc (294 / 100 : ℝ) (314 / 100)) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨?_,
    by norm_num [erven2014_mermin],
    by norm_num [hamel2014_mermin],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num [erven2014_mermin],
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num [hamel2014_mermin],
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [erven2014_mermin]) (by norm_num [erven2014_mermin]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [hamel2014_mermin]) (by norm_num [hamel2014_mermin])⟩
  intro n m
  have hlo := m.neg_two_le_correlation
  have hhi := m.correlation_le_two
  nlinarith

/-- **Derived sixth-power LHV ceiling `M⁶ ≤ 64`, quantum sixth-power `‖merminOp‖⁶ = 4096`, and 1σ squared spans
    (`mermin_corpus_sixth_power_matches_derived`):**
    (1) for every `n : ℕ` and `m : FiniteMerminModel n`, `m.correlation ^ 6 ≤ 64`, while
    `‖merminOp‖ ^ 6 = 4096` and `‖merminOp‖ ^ 6 / merminAllPlus.correlation ^ 6 = 64`;
    (2) the squared 1σ endpoint spans `((m.value : ℝ) + m.uncertainty) ^ 2 - ((m.value : ℝ) - m.uncertainty) ^ 2`
    evaluate to `554 / 625` for `erven2014_mermin` and `152 / 125` for `hamel2014_mermin`;
    (3) both `Erven2014MerminTest` and `Hamel2014MerminTest` satisfy `TestablePrediction.isConsistent`. -/
theorem mermin_corpus_sixth_power_matches_derived :
    (∀ (n : ℕ) (m : FiniteMerminModel n), m.correlation ^ 6 ≤ 64) ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 6 = 4096 ∧
    ‖Quantum.MerminGHZ.merminOp‖ ^ 6 / merminAllPlus.correlation ^ 6 = 64 ∧
    ((erven2014_mermin.value : ℝ) + erven2014_mermin.uncertainty) ^ 2 -
      ((erven2014_mermin.value : ℝ) - erven2014_mermin.uncertainty) ^ 2 = 554 / 625 ∧
    ((hamel2014_mermin.value : ℝ) + hamel2014_mermin.uncertainty) ^ 2 -
      ((hamel2014_mermin.value : ℝ) - hamel2014_mermin.uncertainty) ^ 2 = 152 / 125 ∧
    TestablePrediction.isConsistent (alpha := Erven2014MerminTest) ∧
    TestablePrediction.isConsistent (alpha := Hamel2014MerminTest) := by
  have hplus : merminAllPlus.correlation = 2 := by
    norm_num [FiniteMerminModel.correlation, merminAllPlus]
  refine ⟨?_,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four]; norm_num,
    by rw [Quantum.MerminGHZ.norm_merminOp_eq_four, hplus]; norm_num,
    by norm_num [erven2014_mermin],
    by norm_num [hamel2014_mermin],
    erven2014MerminTest_consistent,
    hamel2014MerminTest_consistent⟩
  intro n m
  have hlo := m.neg_two_le_correlation
  have hhi := m.correlation_le_two
  have hsq : m.correlation ^ 2 ≤ 4 := by nlinarith
  have hsq0 : 0 ≤ m.correlation ^ 2 := sq_nonneg m.correlation
  have hq4 : m.correlation ^ 4 ≤ 16 := by nlinarith
  nlinarith

#check mermin_corpus_joint_measurability_and_involution_matches_derived
#check mermin_corpus_signed_mixture_bounds_and_ordering_matches_derived
#check mermin_corpus_hermitian_observables_and_visibility_matches_derived
#check mermin_corpus_cascade_gain_and_quantum_deficit_matches_derived
#check mermin_corpus_sigma_significance_and_bell_singlet_matches_derived
#check mermin_corpus_squared_window_and_normalized_excess_matches_derived
#check mermin_corpus_normalized_excess_fraction_and_corridor_width_matches_derived
#check mermin_corpus_squared_deficit_and_sigma_lower_margins_matches_derived
#check mermin_corpus_normalized_visibility_corridor_and_uncertainty_ratio_matches_derived
#check mermin_corpus_fourth_power_lhv_ceiling_and_inter_node_gap_matches_derived
#check mermin_corpus_1sigma_prod_matches_derived
#check mermin_corpus_sixth_power_matches_derived
assert_no_sorry mermin_corpus_ghz_eigenvalue_matches_derived
assert_no_sorry mermin_corpus_classical_ceiling_matches_derived
assert_no_sorry mermin_corpus_four_observable_product_matches_derived
assert_no_sorry mermin_corpus_mixture_gap_matches_derived
assert_no_sorry mermin_corpus_joint_measurability_and_involution_matches_derived
assert_no_sorry mermin_corpus_signed_mixture_bounds_and_ordering_matches_derived
assert_no_sorry mermin_corpus_hermitian_observables_and_visibility_matches_derived
assert_no_sorry mermin_corpus_cascade_gain_and_quantum_deficit_matches_derived
assert_no_sorry mermin_corpus_sigma_significance_and_bell_singlet_matches_derived
assert_no_sorry mermin_corpus_squared_window_and_normalized_excess_matches_derived
assert_no_sorry mermin_corpus_normalized_excess_fraction_and_corridor_width_matches_derived
assert_no_sorry mermin_corpus_squared_deficit_and_sigma_lower_margins_matches_derived
assert_no_sorry mermin_corpus_normalized_visibility_corridor_and_uncertainty_ratio_matches_derived
assert_no_sorry mermin_corpus_fourth_power_lhv_ceiling_and_inter_node_gap_matches_derived
assert_no_sorry mermin_corpus_1sigma_prod_matches_derived
assert_no_sorry mermin_corpus_sixth_power_matches_derived
assert_pure_kernel mermin_corpus_ghz_eigenvalue_matches_derived
assert_pure_kernel mermin_corpus_classical_ceiling_matches_derived
assert_pure_kernel mermin_corpus_four_observable_product_matches_derived
assert_pure_kernel mermin_corpus_mixture_gap_matches_derived
assert_pure_kernel mermin_corpus_joint_measurability_and_involution_matches_derived
assert_pure_kernel mermin_corpus_signed_mixture_bounds_and_ordering_matches_derived
assert_pure_kernel mermin_corpus_hermitian_observables_and_visibility_matches_derived
assert_pure_kernel mermin_corpus_cascade_gain_and_quantum_deficit_matches_derived
assert_pure_kernel mermin_corpus_sigma_significance_and_bell_singlet_matches_derived
assert_pure_kernel mermin_corpus_squared_window_and_normalized_excess_matches_derived
assert_pure_kernel mermin_corpus_normalized_excess_fraction_and_corridor_width_matches_derived
assert_pure_kernel mermin_corpus_squared_deficit_and_sigma_lower_margins_matches_derived
assert_pure_kernel mermin_corpus_normalized_visibility_corridor_and_uncertainty_ratio_matches_derived
assert_pure_kernel mermin_corpus_fourth_power_lhv_ceiling_and_inter_node_gap_matches_derived
assert_pure_kernel mermin_corpus_1sigma_prod_matches_derived
assert_pure_kernel mermin_corpus_sixth_power_matches_derived

end PhysProof
