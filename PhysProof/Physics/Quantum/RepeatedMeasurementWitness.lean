/- @dashboard
id: repeated_measurement_witness
label: Independent repeated POVM trials and fixed all-success tests
domain: quantum_info
phase: 3
difficulty: medium
blocks: qd_repeated_witness_bridge
blockedBy: finite_ensemble_witness
desc: Constructs a normalized product law from an actual binary Born measurement and derives exact finite all-success probability.
relevance: A witness expectation requires a sampling model before it yields a finite-data decision guarantee.
ref: Bourennane et al. (2004), witness Eq.1; finite repeated-test extension derived here
url: https://arxiv.org/html/quant-ph/0309043
-/
/- PLAIN
Measure independent, identically prepared copies with a fixed yes-or-no test.
Accept the entire block only when every outcome is yes. The probability of
accepting the block is derived from the product of actual Born distributions.
This conservative procedure can have low power even for entangled states.
confidence: 100
breaks: Independence, fixed trial count, preselected measurement and calibration remain model assumptions.
-/
import PhysProof.Physics.Quantum.FiniteEnsembleWitness

/-!
A finite, normalized operational sampling law. Independence is represented by
`ProbDistribution.prod`, not asserted of laboratory data. These are separate
identically prepared copies, not repeated disturbance of one physical system.
The all-success rule is fixed before the data. A null false-positive bound is
not a posterior probability and does not make an accepted sample infallible.
-/
set_option linter.style.longLine false
set_option autoImplicit false
set_option relaxedAutoImplicit false
open scoped BigOperators RealInnerProductSpace
noncomputable section
namespace PhysProof.RepeatedMeasurementWitness

def Sample : ℕ → Type
  | 0 => Unit
  | n+1 => Bool × Sample n

instance sampleFintype : (n : ℕ) → Fintype (Sample n)
  | 0 => inferInstanceAs (Fintype Unit)
  | n+1 => letI := sampleFintype n; inferInstanceAs (Fintype (Bool × Sample n))

instance sampleDecidableEq : (n : ℕ) → DecidableEq (Sample n)
  | 0 => inferInstanceAs (DecidableEq Unit)
  | n+1 => letI := sampleDecidableEq n; inferInstanceAs (DecidableEq (Bool × Sample n))

def constantSample : (n : ℕ) → Bool → Sample n
  | 0, _ => ()
  | n+1, b => (b, constantSample n b)

/-- The empty experiment has one outcome; each fresh copy adds its Born law. -/
def trials (D : ProbDistribution Bool) : (n : ℕ) → ProbDistribution (Sample n)
  | 0 => ProbDistribution.constant ()
  | n+1 => D.prod (trials D n)

def eventMass {α : Type*} [Fintype α] (D : ProbDistribution α) (E : α → Prop) : ℝ := by
  classical
  exact ∑ s, (D s : ℝ) * (if E s then 1 else 0)

theorem eventMass_singleton {α : Type*} [Fintype α] (D : ProbDistribution α) (x : α) :
    eventMass D (fun s => s = x) = (D x : ℝ) := by
  classical
  simp [eventMass]

theorem trials_normalized (D : ProbDistribution Bool) (n : ℕ) :
    ∑ s, (trials D n s : ℝ) = 1 := (trials D n).normalized

theorem constant_probability (D : ProbDistribution Bool) (b : Bool) (n : ℕ) :
    (trials D n (constantSample n b) : ℝ) = (D b : ℝ)^n := by
  induction n with
  | zero =>
    change ((ProbDistribution.constant () : ProbDistribution Unit) () : ℝ) = 1
    simp
  | succ n ih =>
    change (D b : ℝ) * (trials D n (constantSample n b) : ℝ) = (D b : ℝ)^(n+1)
    rw [ih, pow_succ]
    ring

def allSuccess (D : ProbDistribution Bool) (n : ℕ) : ℝ :=
  eventMass (trials D n) (fun s => s = constantSample n true)

theorem allSuccess_eq (D : ProbDistribution Bool) (n : ℕ) :
    allSuccess D n = (D true : ℝ)^n := by
  rw [allSuccess, eventMass_singleton, constant_probability]

theorem allSuccess_bound (D : ProbDistribution Bool) (n : ℕ) (c : ℝ)
    (hc : (D true : ℝ) ≤ c) : allSuccess D n ≤ c^n := by
  rw [allSuccess_eq]
  exact pow_le_pow_left₀ Prob.zero_le_coe hc n

/-- A declared absolute calibration error transfers a true ideal null ceiling. -/
theorem calibrated_bound (D : ProbDistribution Bool) (n : ℕ) (ideal c delta : ℝ)
    (hideal : ideal ≤ c) (hcal : |(D true : ℝ) - ideal| ≤ delta) :
    allSuccess D n ≤ (c+delta)^n := by
  apply allSuccess_bound
  have h := (abs_le.mp hcal).2
  linarith

theorem positive_accepted_sample (D : ProbDistribution Bool) (n : ℕ)
    (hp : 0 < (D true : ℝ)) :
    0 < (trials D n (constantSample n true) : ℝ) := by
  rw [constant_probability]
  exact pow_pos hp n

/-- A normalized law copying a single outcome; independence deliberately fails. -/
def copiedLaw (D : ProbDistribution Bool) (n : ℕ) : ProbDistribution (Sample (n+1)) :=
  ProbDistribution.mk'
    (fun s => (D true : ℝ) * (if s = constantSample (n+1) true then 1 else 0) +
      (D false : ℝ) * (if s = constantSample (n+1) false then 1 else 0))
    (by
      intro s
      apply add_nonneg
      · exact mul_nonneg Prob.zero_le_coe (by split_ifs <;> norm_num)
      · exact mul_nonneg Prob.zero_le_coe (by split_ifs <;> norm_num))
    (by
      classical
      simp only [Finset.sum_add_distrib]
      simp
      simpa using D.normalized)

theorem copied_allSuccess (D : ProbDistribution Bool) (n : ℕ) :
    eventMass (copiedLaw D n) (fun s => s = constantSample (n+1) true) = (D true : ℝ) := by
  rw [eventMass_singleton]
  have hne : constantSample (n+1) true ≠ constantSample (n+1) false := by
    intro h
    have hf : (true : Bool) = false := congrArg Prod.fst h
    cases hf
  simp [copiedLaw, ProbDistribution.mk', hne]

theorem copied_two_exceeds_independent (D : ProbDistribution Bool)
    (hp : 0 < (D true : ℝ)) (hp1 : (D true : ℝ) < 1) :
    allSuccess D 2 < eventMass (copiedLaw D 1)
      (fun s => s = constantSample 2 true) := by
  rw [allSuccess_eq, copied_allSuccess]
  nlinarith [mul_pos hp (sub_pos.mpr hp1)]

/-- Two chances to accept a block are a different protocol than one fixed block. -/
theorem two_block_probability (D : ProbDistribution Bool) (n : ℕ) :
    eventMass ((trials D n).prod (trials D n))
      (fun s => s.1 = constantSample n true ∨ s.2 = constantSample n true) =
      2*allSuccess D n-(allSuccess D n)^2 := by
  classical
  let x := constantSample n true
  have hind (s t : Sample n) :
      (if s = x ∨ t = x then (1 : ℝ) else 0) =
      (if s=x then 1 else 0)+(if t=x then 1 else 0)-
        (if s=x then 1 else 0)*(if t=x then 1 else 0) := by
    by_cases hs : s=x <;> by_cases ht : t=x <;> simp [hs,ht]
  simp only [eventMass, Fintype.sum_prod_type, ProbDistribution.prod_def, Prob.coe_mul]
  simp_rw [show constantSample n true = x from rfl, hind]
  simp [mul_sub, mul_add, Finset.sum_sub_distrib, Finset.sum_add_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, allSuccess,
    eventMass_singleton, pow_two, x]
  ring

theorem two_chances_increase (D : ProbDistribution Bool) (n : ℕ)
    (hq : 0 < allSuccess D n) (hq1 : allSuccess D n < 1) :
    allSuccess D n < eventMass ((trials D n).prod (trials D n))
      (fun s => s.1 = constantSample n true ∨ s.2 = constantSample n true) := by
  rw [two_block_probability]
  nlinarith [mul_pos hq (sub_pos.mpr hq1)]

variable {d : Type*} [Fintype d] [DecidableEq d]

def measuredTrials (Λ : POVM Bool d) (ρ : MState d) (n : ℕ) := trials (Λ.measure ρ) n

theorem measured_allSuccess (Λ : POVM Bool d) (ρ : MState d) (n : ℕ) :
    eventMass (measuredTrials Λ ρ n) (fun s => s = constantSample n true) =
      (Λ.measure ρ true : ℝ)^n := allSuccess_eq (Λ.measure ρ) n

/-- A valid but completely miscalibrated yes/no instrument. -/
def alwaysYes : POVM Bool d where
  mats b := if b then 1 else 0
  nonneg b := by cases b <;> simp
  normalized := by simp

theorem alwaysYes_probability (ρ : MState d) : (alwaysYes.measure ρ true : ℝ) = 1 := by
  change ⟪(1 : HermitianMat d ℂ), ρ.M⟫ = 1
  simp [ρ.tr]

#check measured_allSuccess
#check calibrated_bound
assert_pure_kernel trials_normalized
assert_pure_kernel constant_probability
assert_pure_kernel allSuccess_eq
assert_pure_kernel allSuccess_bound
assert_pure_kernel calibrated_bound
assert_pure_kernel positive_accepted_sample
assert_pure_kernel copied_allSuccess
assert_pure_kernel copied_two_exceeds_independent
assert_pure_kernel two_block_probability
assert_pure_kernel two_chances_increase
assert_pure_kernel measured_allSuccess
assert_pure_kernel alwaysYes_probability
end PhysProof.RepeatedMeasurementWitness
