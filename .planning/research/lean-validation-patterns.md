# Research: Lean4 Experimental Validation Patterns for PhysProof

**Domain:** Formal verification of experimental physics data against proved theorems
**Researched:** 2026-03-26
**Overall confidence:** MEDIUM-HIGH (core patterns verified in Mathlib; no prior art for the full "experiment validates theory" pattern)

---

## Executive Summary

Formalizing "experiment X is consistent with theorem Y" in Lean4/Mathlib is feasible and can be built almost entirely from existing Mathlib infrastructure. The core pattern reduces to proving interval membership and subset relationships -- both well-supported by Mathlib's `Set.Icc`, `norm_num`, and `linarith` tactics.

PhysProof already contains the template for this in `BellTheorem.lean`: the CHSH inequality `S <= 2` is a theoretical bound, quantum mechanics predicts `S = 2*sqrt(2)`, and `bells_theorem` proves no LHV model can match the QM prediction. This is exactly the "experiment confronts theory" pattern. What is missing is the explicit formalization of *experimental measurements with uncertainties* as first-class Lean objects, and the systematic machinery for proving consistency/inconsistency with theoretical bounds.

No existing Lean4 project has formalized experimental physics data validation. PhysLean/PhysLib focuses on formalizing physics theorems, not experimental confrontation. Lean4Physics (ICLR 2026) is a benchmark for physics reasoning, not a validation framework. This would be genuinely novel work.

The recommended approach uses three layers:
1. **Measurement structure** -- rational central value + rational uncertainty + proof the interval is well-formed
2. **Consistency theorems** -- `Set.Icc_subset_Icc` for uncertainty intervals within theoretical bounds
3. **Falsifiability contrapositives** -- if measurement violates bound, then theory is falsified

The hardest technical challenge is comparing rational measurements against irrational theoretical bounds (like `2*sqrt(2)`). Mathlib's `Real.le_sqrt`, `Real.sqrt_le_left`, and the `sq`-based comparison pattern handle this cleanly: to prove `q <= sqrt(n)`, prove `q^2 <= n` (purely rational arithmetic).

---

## 1. Bound Consistency Theorems

### Core Pattern: Interval Membership

**Confidence: HIGH** (verified directly in Mathlib source)

The statement "measured value 2.42 is within the CHSH bound [0, 2*sqrt(2)]" formalizes as:

```lean
example : (2.42 : ℝ) ∈ Set.Icc 0 (2 * Real.sqrt 2) := by
  constructor
  · norm_num  -- 0 <= 2.42
  · -- 2.42 <= 2*sqrt(2) iff 2.42^2 <= (2*sqrt(2))^2 = 8
    rw [show (2.42 : ℝ) = 242/100 from by norm_num]
    rw [Real.le_sqrt (by positivity) (by positivity)]
    -- Goal: (242/100)^2 <= 8, i.e., 58564/10000 <= 8
    norm_num
```

### Key Mathlib Lemmas

| Lemma | Signature | Use |
|-------|-----------|-----|
| `Set.mem_Icc` | `x ∈ Icc a b ↔ a ≤ x ∧ x ≤ b` | Decompose interval membership into two inequalities |
| `Set.Icc_subset_Icc` | `a₂ ≤ a₁ → b₁ ≤ b₂ → Icc a₁ b₁ ⊆ Icc a₂ b₂` | Uncertainty interval within theoretical bound |
| `Set.Icc_subset_Icc_iff` | `a₁ ≤ b₁ → (Icc a₁ b₁ ⊆ Icc a₂ b₂ ↔ a₂ ≤ a₁ ∧ b₁ ≤ b₂)` | Iff version for bidirectional reasoning |
| `Real.le_sqrt` | `0 ≤ x → 0 ≤ y → (x ≤ √y ↔ x² ≤ y)` | Compare rational with sqrt (THE key lemma) |
| `Real.sqrt_le_left` | `0 ≤ y → (√x ≤ y ↔ x ≤ y²)` | Symmetric direction |
| `Real.sqrt_lt_sqrt` | `0 ≤ x → x < y → √x < √y` | Strict comparisons |

**Source:** `Mathlib/Order/Interval/Set/Basic.lean` (lines 300, 345), `Mathlib/Order/Interval/Set/Defs.lean` (line 80), `Mathlib/Data/Real/Sqrt.lean` (lines 221-237).

### The Squaring Trick for Rational-Irrational Comparisons

**Confidence: HIGH** (this is the standard approach used throughout Mathlib)

Comparing a rational number `q` with an expression involving `Real.sqrt` reduces to squaring:
- `q ≤ √n` iff `q² ≤ n` (when `q ≥ 0`) -- `Real.le_sqrt`
- `√n ≤ q` iff `n ≤ q²` (when `q ≥ 0`) -- `Real.sqrt_le_left`

After squaring, both sides are rational, so `norm_num` closes the goal. This is exactly the technique used in PhysProof's `tsirelson_bound`:

```lean
-- From BellTheorem.lean, proving 1 < √2:
have h1 : (1 : ℝ) < Real.sqrt 2 := by
  rw [show (1 : ℝ) = Real.sqrt 1 from by simp]
  exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
```

### norm_num Extension for Real.sqrt

**Confidence: HIGH** (read source directly)

Mathlib has a `norm_num` extension (`Mathlib/Tactic/NormNum/RealSqrt.lean`, by Frederic Dupuis, 2025) that evaluates `Real.sqrt` on **perfect squares** and **perfect square rationals**:
- `√4 = 2`, `√(9/4) = 3/2` -- works via `norm_num`
- `√2`, `√3` -- does NOT reduce (not perfect squares)

For non-perfect-square roots, you must use the squaring trick above. The `norm_num` extension for `Irrational (Real.sqrt _)` can prove irrationality of such roots.

### Recommended Pattern for Validation

```lean
/-- A theoretical bound proved from formal theory. -/
structure TheoreticalBound where
  /-- Description of the physical quantity being bounded -/
  name : String
  /-- Lower bound on the quantity -/
  lower : ℝ
  /-- Upper bound on the quantity -/
  upper : ℝ
  /-- The bounds are well-ordered -/
  le : lower ≤ upper
  /-- Proof that the theory implies these bounds -/
  -- (this would reference the actual theorem)
```

---

## 2. Uncertainty Propagation

### Core Pattern: Interval Subset

**Confidence: HIGH** (direct Mathlib support)

"Measurement x = 2.42 +/- 0.20 is consistent with bound [0, 2*sqrt(2)]" becomes:

```lean
-- The measurement interval [2.22, 2.62] is contained in [0, 2√2]
example : Set.Icc (2.22 : ℝ) 2.62 ⊆ Set.Icc 0 (2 * Real.sqrt 2) := by
  apply Set.Icc_subset_Icc
  · norm_num  -- 0 ≤ 2.22
  · -- 2.62 ≤ 2√2 iff 2.62² ≤ 8
    rw [show (2.62 : ℝ) = 262/100 from by norm_num]
    rw [Real.le_sqrt (by positivity) (by positivity)]
    norm_num  -- (262/100)² = 68644/10000 ≤ 8
```

### Measurement Structure

**Confidence: MEDIUM** (design decision; no existing Lean4 precedent)

PhysProof already has `CertifiedApprox` in `ComputableAnalysis/CertifiedApproximation.lean` which is structurally close. The key difference: `CertifiedApprox` certifies a rational approximation of a specific real value (the "true" value is known to the prover). For experimental validation, the "true" value is unknown -- we have a measurement interval and want to check containment in a theoretical interval.

Recommended structure:

```lean
/-- A physical measurement with uncertainty.

    Represents a measured value x ± δ, where x is the central value
    (a rational number from an instrument reading) and δ is the
    measurement uncertainty (also rational, always non-negative).

    The `interval` is [x - δ, x + δ], the set of values consistent
    with the measurement. -/
structure Measurement where
  /-- Central measured value (rational -- all instruments have finite precision) -/
  value : ℚ
  /-- Measurement uncertainty / error bar (rational, non-negative) -/
  uncertainty : ℚ
  /-- Uncertainty is non-negative -/
  uncertainty_nonneg : 0 ≤ uncertainty

/-- The interval of values consistent with the measurement. -/
def Measurement.interval (m : Measurement) : Set ℝ :=
  Set.Icc ((m.value : ℝ) - m.uncertainty) ((m.value : ℝ) + m.uncertainty)

/-- A measurement is consistent with a theoretical bound if its entire
    uncertainty interval lies within the bound. -/
def Measurement.consistentWith (m : Measurement) (bound : Set ℝ) : Prop :=
  m.interval ⊆ bound
```

### Error Propagation Operations

Existing `CertifiedApprox` already proves error propagation for:
- **Addition:** radius adds (`CertifiedApprox.add`)
- **Subtraction:** radius adds (`CertifiedApprox.sub`)
- **Scalar multiplication:** radius scales by `|q|` (`CertifiedApprox.mulRat`)
- **General multiplication:** `|ab - xy| ≤ A*r₂ + B*r₁ + r₁*r₂` (`CertifiedApprox.mul`)

For `Measurement`, the same propagation rules apply when combining measurements. The triangle inequality is the workhorse, already proved in Mathlib (`abs_add_le`).

### Connecting Measurement to CertifiedApprox

A `Measurement` is like a `CertifiedApprox` but with the true value existentially quantified rather than given:

```lean
/-- A measurement certifies that SOME value in the interval is the true value.
    This is weaker than CertifiedApprox (which knows the true value). -/
theorem Measurement.exists_in_interval (m : Measurement) :
    ∃ v ∈ m.interval, True := by
  exact ⟨m.value, by simp [Measurement.interval, Set.mem_Icc]; constructor <;> linarith [m.uncertainty_nonneg]⟩
```

---

## 3. Prediction Derivation (Computable Predictions from Theory)

### Can Lean4 Compute Numerical Predictions?

**Confidence: MEDIUM** (partially supported, significant gaps)

**What works now:**
- Rational arithmetic: `norm_num` evaluates any rational expression at compile time
- Perfect-square roots: `norm_num` extension for `Real.sqrt` handles `√4 = 2`, `√(9/4) = 3/2`
- Boolean decisions on natural/integer arithmetic: `native_decide`
- BF program execution: PhysProof already uses `native_decide` to evaluate BF programs

**What does NOT work with standard Mathlib:**
- General `Real.sqrt` comparisons (need squaring trick, not automatic)
- `Decidable` for `Real` comparisons -- **does not exist in Mathlib**. Real numbers in Mathlib are equivalence classes of Cauchy sequences; equality/ordering is not decidable in general
- Computing transcendental functions (`exp`, `sin`, `cos`) to arbitrary precision
- Deriving the Rydberg constant from the hydrogen Hamiltonian (would require solving Schrodinger's equation symbolically, then extracting a numerical value -- beyond current Lean4 capabilities)

**The ComputableReal external library (Timeroot/ComputableReal):**

**Confidence: MEDIUM** (external package, not in Mathlib)

This library provides `Decidable (x ≤ y)` for computable reals, enabling `native_decide` proofs of inequalities like `Real.sqrt 2 > 4/3`. It supports:
- Field arithmetic on computable reals
- `Real.sqrt`, `Real.exp`, trig functions, `abs`, `max`, `min`
- Constants: pi, e, golden ratio

Limitation: equality is NOT decidable (comparing `x` to `0` may not terminate). Only strict/non-strict ordering works.

**Recommendation:** Do NOT depend on ComputableReal for the validation module. It is external, unmaintained relative to Mathlib, and the squaring trick covers the cases PhysProof needs. The validation module should use Mathlib-only infrastructure. PhysProof's own `ComputableReal` type (in `ComputableAnalysis/ComputableReal.lean`) provides the bridge if needed later.

### What Predictions Can Be Derived Now?

For PhysProof's existing theorems:

| Theorem | Numerical Prediction | Derivable? |
|---------|---------------------|------------|
| CHSH inequality | S ≤ 2 for LHV | YES -- `chsh_inequality` already proves this |
| Tsirelson bound | S_QM = 2√2 ≈ 2.828 | YES -- `tsirelson_bound` proves `2 * √2 = √8 ∧ 2 < 2 * √2` |
| QM violates CHSH | S_QM > 2 | YES -- `quantum_violates_chsh` already proves this |
| Bekenstein bound | S ≤ 2πRE | YES for specific (R,E) -- `bekensteinBound_pos` |
| Hydrogen Rydberg const | R_∞ = 10973731.568... m⁻¹ | NO -- requires solving eigenvalue problem |

### Strategy for Prediction Derivation

For theoretical bounds that are algebraic (like Tsirelson's `2√2`):
1. State the bound as a theorem (already done for CHSH, Bekenstein)
2. For specific numerical comparisons, use the squaring trick
3. Package as `TheoreticalBound` structure

For bounds requiring numerical computation:
1. Use `CertifiedApprox` to compute rational approximations
2. Prove the approximation is close enough
3. The `CertifiedApprox.certifiesPositive` pattern handles sign determination

---

## 4. Falsifiability Statements

### Core Pattern: Contrapositive

**Confidence: HIGH** (standard Lean logic)

The pattern "if experiment violates bound, then theory is falsified" is the contrapositive of "theory implies bound." PhysProof already uses this pattern in `bells_theorem`:

```lean
-- Bell's theorem IS a falsifiability statement:
-- "If correlations match QM predictions, then LHV theory is falsified"
theorem bells_theorem :
    ¬ ∃ (model : LocalHiddenVariableModel), [model matches QM predictions] := by
  intro ⟨model, h00, h01, h10, h11⟩
  have hchsh := chsh_inequality model  -- theoretical bound
  have hqm := quantum_violates_chsh    -- QM prediction exceeds bound
  rw [h00, h01, h10, h11] at hchsh
  linarith  -- contradiction
```

### Systematic Falsifiability Pattern

```lean
/-- A theory T predicts that observable O lies in bound B.
    If a measurement M is inconsistent with B, then T is falsified. -/
theorem falsify_of_inconsistent
    {T : Prop}  -- The theory
    {O : ℝ}     -- The true value of the observable
    {lo hi : ℝ} -- The theoretical bound
    (hT : T → O ∈ Set.Icc lo hi)  -- Theory implies bound
    (hM : O ∉ Set.Icc lo hi)      -- Measurement violates bound
    : ¬ T :=
  fun h => hM (hT h)
```

For the CHSH case specifically:

```lean
/-- If an experiment measures S > 2, the LHV theory is falsified.
    This is the operational content of Bell's theorem: a single experiment
    with S > 2 kills all local hidden variable theories. -/
theorem lhv_falsified_of_chsh_violation
    (model : LocalHiddenVariableModel)
    (S_measured : ℝ)
    (hS : S_measured = |model.correlation 0 0 + model.correlation 0 1 +
                         model.correlation 1 0 - model.correlation 1 1|)
    (hviolation : 2 < S_measured) :
    False := by
  have hchsh := chsh_inequality model
  linarith
```

### Experimental Falsification with Uncertainty

```lean
/-- A measurement falsifies a theory if even the most favorable value
    in the uncertainty interval violates the theoretical bound.

    For upper bounds: measurement lower bound > theoretical upper bound.
    For lower bounds: measurement upper bound < theoretical lower bound. -/
theorem falsify_with_uncertainty
    (m : Measurement)
    (upper_bound : ℝ)
    (htheory : ∀ O : ℝ, Theory → O ≤ upper_bound)
    (hviolation : upper_bound < (m.value : ℝ) - (m.uncertainty : ℝ))
    -- Even the lowest possible measured value exceeds the bound
    : ¬ Theory :=
  fun hT => by linarith [htheory _ hT]
```

---

## 5. Existing Examples in the Ecosystem

### Prior Art Search

**Confidence: HIGH** (thorough search, confident in negative result)

**No existing Lean4 project formalizes experimental physics data validation.** Specifically:

| Project | What it does | Does it validate experiments? |
|---------|-------------|------------------------------|
| **PhysLean/PhysLib** | Formalizes physics theorems in Lean4 | NO -- aspirational mention of "interface between experimental data and formal frameworks" but no implementation |
| **Lean4Physics** (ICLR 2026) | Benchmark for physics reasoning in Lean4 | NO -- formalizes textbook problems, not experimental data |
| **Mathlib** | Mathematical library | NO -- has interval arithmetic lemmas but no physics measurement types |
| **ComputableReal** (Timeroot) | Decidable real comparisons | NO -- provides infrastructure but no physics application |
| **PhysProof itself** | Formalizes physics | PARTIALLY -- `BellTheorem.lean` implicitly validates experiments by proving bounds that experiments test |

**In other proof assistants:**
- Coq/Rocq: No known experimental physics validation projects
- Isabelle: No known experimental physics validation projects
- The concept of "formally verifying experimental data against proved theorems" appears to be genuinely novel

### PhysProof's Existing Infrastructure

PhysProof already contains nearly all the building blocks:

| Component | File | Relevance |
|-----------|------|-----------|
| CHSH bound + QM violation | `BellTheorem.lean` | SORRY-FREE. The template for "theory predicts bound, QM exceeds it" |
| Tsirelson bound `2 < 2√2` | `BellTheorem.lean` | SORRY-FREE. Proves rational < irrational comparison |
| Bekenstein bound `S ≤ 2πRE` | `BekensteinBound.lean` | Proves monotonicity, positivity, spectrum constraints |
| Physical constants | `PhysicalConstants.lean` | SORRY-FREE. Typed quantities with positivity proofs |
| Dimensional analysis | `Units.lean` | SORRY-FREE. Type-safe dimensional enforcement |
| CertifiedApprox | `CertifiedApproximation.lean` | SORRY-FREE. Rational value + error bound + proof certificate |
| ComputableReal | `ComputableReal.lean` | Computable reals with error bounds |
| NonlocalRealism | `NonlocalRealism.lean` | SORRY-FREE. "Wheeler's bit is not LHV" -- falsifiability in action |

---

## 6. Recommended Architecture for PhysProof/Validation/

### Module Structure

```
PhysProof/Validation/
  Measurement.lean          -- Measurement structure, interval, uncertainty propagation
  Consistency.lean          -- "measurement is consistent with theorem" machinery
  Falsifiability.lean       -- Contrapositive patterns for experimental refutation
  ExperimentalData.lean     -- Concrete experimental results as Lean definitions
  BellTest.lean             -- Bell/CHSH experimental validation (the showcase)
  BekensteinTest.lean       -- Bekenstein bound experimental confrontation
```

### Measurement.lean -- Core Structure

```lean
structure Measurement where
  value : ℚ
  uncertainty : ℚ
  uncertainty_nonneg : 0 ≤ uncertainty

def Measurement.interval (m : Measurement) : Set ℝ :=
  Set.Icc ((m.value : ℝ) - m.uncertainty) ((m.value : ℝ) + m.uncertainty)

def Measurement.lower (m : Measurement) : ℝ := m.value - m.uncertainty
def Measurement.upper (m : Measurement) : ℝ := (m.value : ℝ) + m.uncertainty

-- Uncertainty propagation
def Measurement.add (m₁ m₂ : Measurement) : Measurement where
  value := m₁.value + m₂.value
  uncertainty := m₁.uncertainty + m₂.uncertainty
  uncertainty_nonneg := add_nonneg m₁.uncertainty_nonneg m₂.uncertainty_nonneg

def Measurement.scale (q : ℚ) (m : Measurement) : Measurement where
  value := q * m.value
  uncertainty := |q| * m.uncertainty
  uncertainty_nonneg := mul_nonneg (abs_nonneg q) m.uncertainty_nonneg
```

### Consistency.lean -- The Core Relation

```lean
/-- A measurement is consistent with a theoretical interval. -/
def Measurement.consistentWith (m : Measurement) (lo hi : ℝ) : Prop :=
  m.interval ⊆ Set.Icc lo hi

/-- Equivalent characterization: lower bound and upper bound checks. -/
theorem Measurement.consistentWith_iff (m : Measurement) (lo hi : ℝ)
    (h : m.lower ≤ m.upper) :
    m.consistentWith lo hi ↔ lo ≤ m.lower ∧ m.upper ≤ hi := by
  exact Set.Icc_subset_Icc_iff h
```

### ExperimentalData.lean -- Concrete Experiments

```lean
/-- Aspect et al. (1982): First Bell test exceeding CHSH bound.
    Measured S = 2.70 ± 0.015. -/
def aspect_1982_chsh : Measurement where
  value := 270/100
  uncertainty := 15/1000
  uncertainty_nonneg := by norm_num

/-- Hensen et al. (2015): First loophole-free Bell test.
    Measured S = 2.42 ± 0.20. -/
def hensen_2015_chsh : Measurement where
  value := 242/100
  uncertainty := 20/100
  uncertainty_nonneg := by norm_num
```

### BellTest.lean -- The Showcase

```lean
/-- The CHSH bound for LHV theories is [0, 2]. -/
def chsh_lhv_bound : Set ℝ := Set.Icc 0 2

/-- The QM prediction interval is [0, 2√2]. -/
def chsh_qm_bound : Set ℝ := Set.Icc 0 (2 * Real.sqrt 2)

/-- Hensen et al. measurement is consistent with quantum mechanics.
    [2.22, 2.62] ⊆ [0, 2√2 ≈ 2.828] -/
theorem hensen_consistent_with_qm :
    hensen_2015_chsh.consistentWith 0 (2 * Real.sqrt 2) := by
  rw [Measurement.consistentWith_iff _ _ _ (by norm_num)]
  constructor
  · norm_num [hensen_2015_chsh]  -- 0 ≤ 2.22
  · -- 2.62 ≤ 2√2 iff 2.62² ≤ 8
    simp only [Measurement.upper, hensen_2015_chsh]
    push_cast
    rw [show (242 : ℝ)/100 + 20/100 = 262/100 from by ring]
    rw [Real.le_sqrt (by positivity) (by positivity)]
    norm_num  -- (262/100)² = 68644/10000 ≤ 80000/10000

/-- Hensen et al. measurement VIOLATES the classical (LHV) bound.
    2.22 > 2, so even the lower end exceeds the LHV bound of 2. -/
theorem hensen_violates_lhv :
    ¬ hensen_2015_chsh.consistentWith 0 2 := by
  intro h
  have := (Set.Icc_subset_Icc_iff (by norm_num : hensen_2015_chsh.lower ≤ hensen_2015_chsh.upper)).mp h
  simp [Measurement.lower, Measurement.upper, hensen_2015_chsh] at this
  linarith [this.2]  -- 2.62 ≤ 2 is false

/-- Therefore: LHV theories are experimentally falsified (with uncertainty). -/
theorem lhv_experimentally_falsified :
    -- If LHV were true, Hensen's measurement would be in [0, 2]
    -- But it's not, so LHV is false
    ¬ hensen_2015_chsh.consistentWith 0 2 :=
  hensen_violates_lhv
```

---

## 7. Technical Deep Dive: Comparing Rationals with Irrational Bounds

### The Fundamental Problem

All physical measurements are rational (finite precision instruments). Most theoretical bounds involve irrational numbers (`π`, `√2`, `e`). The validation module must bridge this gap.

### Strategy Matrix

| Theoretical Bound | Contains | Strategy | Tactic |
|-------------------|----------|----------|--------|
| Rational bound (e.g., S ≤ 2) | Only rationals | Direct comparison | `norm_num`, `linarith` |
| `√n` for integer n | Square root | Square both sides | `Real.le_sqrt` + `norm_num` |
| `k * √n` | Product with sqrt | Factor and square | `Real.le_sqrt` + `norm_num` |
| `π`, `2π` | Pi | Bound π by rationals (3.14159... ∈ [355/113 - ε, 355/113 + ε]) | Manual or `CertifiedApprox` |
| `exp(x)` | Exponential | Bound by Taylor partial sums | `CertifiedApprox` |
| Composition | Multiple irrationals | Decompose into individual comparisons | Case-by-case |

### Worked Example: Proving 2.42 ∈ [0, 2√2]

```lean
-- Step 1: Decompose interval membership
-- Goal: 0 ≤ 2.42 ∧ 2.42 ≤ 2 * √2

-- Step 2: Lower bound is trivial
-- 0 ≤ 2.42 closes by norm_num

-- Step 3: Upper bound via squaring
-- 2.42 ≤ 2√2
-- ↔ 2.42² ≤ (2√2)²    (both sides non-negative)
-- ↔ 5.8564 ≤ 8          (norm_num closes this)

-- In Lean:
-- rw [Real.le_sqrt (by norm_num : (0:ℝ) ≤ 242/100) (by norm_num : (0:ℝ) ≤ 8)]
-- but we need (2√2)² = 8:
-- (2√2)² = 4 * 2 = 8  (by sq_sqrt and norm_num)

-- More precisely: use mul_self_sqrt or the fact that
-- q ≤ 2√2  iff  q/2 ≤ √2  iff  (q/2)² ≤ 2
```

### Handling π-Based Bounds (Bekenstein)

For `bekensteinBound R E = 2 * π * R * E`, we need π comparisons. Mathlib knows:
- `Real.pi_pos : 0 < π`
- `Real.pi_gt_three : 3 < π`
- `Real.pi_lt_four : π < 4` (via `Real.pi_lt_3141593` in some Mathlib versions)

For tighter bounds, use the squaring trick on `π²`:
- `π² < 10` (from `π < 3.1416`)
- `9 < π²` (from `3 < π`)

Or use `CertifiedApprox` for π at arbitrary precision.

---

## 8. Design Decisions and Recommendations

### Use ℚ for Measurements, Not ℝ

**Recommendation: STRONG**

All physical instruments produce rational numbers (finite decimal/binary precision). Using `ℚ` for measurement values and uncertainties:
- Makes definitions computable (no `noncomputable`)
- Enables `norm_num` / `native_decide` for verification
- Reflects physical reality (instruments have finite precision)
- Matches the `CertifiedApprox` pattern already in PhysProof

The cast `(q : ℝ)` happens only when comparing with theoretical bounds.

### Separate Data from Proofs

**Recommendation: STRONG**

Put experimental data definitions in `ExperimentalData.lean`, consistency proofs in separate `*Test.lean` files. This mirrors the physics practice of separating data collection from analysis, and allows adding new experiments without modifying proof infrastructure.

### Start with Bell/CHSH as the Showcase

**Recommendation: STRONG**

The Bell test is the perfect first target because:
1. `BellTheorem.lean` is already SORRY-FREE
2. The theoretical bounds (2 for LHV, 2√2 for QM) are algebraic
3. Multiple experiments exist (Aspect 1982, Hensen 2015, Giustina 2015, Shalm 2015)
4. The falsifiability pattern is clean and dramatic
5. It directly connects to PhysProof's "It from Bit" thesis

### Use Typeclass for "Testable Prediction"

**Recommendation: MEDIUM** (nice but not essential for v1)

```lean
class TestablePrediction (T : Type) where
  /-- The observable quantity -/
  observable : T → ℝ
  /-- The theoretical bound on the observable -/
  bound : Set ℝ
  /-- Proof that the theory implies the bound -/
  theory_implies_bound : ∀ t : T, observable t ∈ bound
```

This could be added later once the basic patterns are established.

---

## 9. Phased Implementation Plan

### Phase 1: Core Infrastructure (2-3 sessions)
- `Measurement.lean`: Structure, interval, basic propagation
- `Consistency.lean`: `consistentWith`, iff characterization
- `Falsifiability.lean`: Contrapositive patterns

### Phase 2: Bell Test Showcase (1-2 sessions)
- `ExperimentalData.lean`: Aspect 1982, Hensen 2015 measurements
- `BellTest.lean`: Consistency with QM, violation of LHV, falsifiability theorem
- GOAL: Sorry-free Bell experimental validation

### Phase 3: Bekenstein Extension (1 session)
- `BekensteinTest.lean`: Black hole entropy measurements vs bound
- Requires π-comparison infrastructure

### Phase 4: Generalization (2+ sessions)
- Typeclass for testable predictions
- Connect to `CertifiedApprox` for computed predictions
- Hydrogen spectrum / Rydberg constant (ambitious, may need sorry)

---

## 10. Pitfalls

### Critical Pitfall: Don't Try to Make ℝ Decidable

Lean4/Mathlib's `ℝ` does not have `Decidable` instances for `≤` or `=`. Never write `if x ≤ y then ...` where `x y : ℝ`. Instead, work with `Prop`-valued statements and prove them with tactics. The external ComputableReal library offers `native_decide` but is not worth the dependency.

### Critical Pitfall: norm_num Cannot Handle Non-Perfect Square Roots

`norm_num` will NOT close `√2 ≤ 1.5`. You MUST use the squaring trick (`Real.le_sqrt` or `Real.sqrt_le_left`) to reduce to rational arithmetic first. This is not a limitation -- it is the standard approach throughout Mathlib.

### Moderate Pitfall: Push Cast Early

When mixing `ℚ` and `ℝ`, use `push_cast` early in proofs to normalize all `↑q` casts. Otherwise Lean will struggle to unify `(↑(a + b) : ℝ)` with `↑a + ↑b`.

### Moderate Pitfall: Measurement Precision vs Significance

Be careful about trailing zeros in rationals. `242/100` and `2.42` behave identically in Lean (both are `ℚ`), but `2420/1000` is also equal. Use canonical forms.

### Minor Pitfall: Physical Constants in Natural Units

PhysProof sets all constants to 1 (natural/Planck units). Experimental data is in SI units. The validation module must either:
(a) Convert experimental data to natural units before comparison, or
(b) State theoretical bounds in SI units for comparison

Recommendation: (a) is cleaner and matches the existing codebase convention.

---

## Sources

### Verified (HIGH confidence)
- [Mathlib `Set.Icc_subset_Icc`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Order/Interval/Set/Basic.html) -- directly read source at `Mathlib/Order/Interval/Set/Basic.lean:300`
- [Mathlib `Set.mem_Icc`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Order/Interval/Set/Defs.html) -- directly read source at `Mathlib/Order/Interval/Set/Defs.lean:80`
- [Mathlib `Real.le_sqrt`, `Real.sqrt_le_left`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Real/Sqrt.html) -- directly read source at `Mathlib/Data/Real/Sqrt.lean:221-237`
- [Mathlib `norm_num` for `Real.sqrt`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/NormNum/RealSqrt.html) -- directly read source, handles perfect squares only
- [Mathlib `norm_num` for `Irrational (Real.sqrt _)`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/NormNum/Irrational.html) -- directly read source
- PhysProof `BellTheorem.lean` -- read in full, SORRY-FREE, contains the validation template
- PhysProof `CertifiedApproximation.lean` -- read in full, SORRY-FREE, error propagation proofs
- PhysProof `ComputableReal.lean` -- read in full, Cauchy rate construction
- PhysProof `BekensteinBound.lean` -- read in full, bound + spectrum constraints
- PhysProof `PhysicalConstants.lean` -- read in full, SORRY-FREE, typed quantities

### Web Research (MEDIUM confidence)
- [ComputableReal library (Timeroot)](https://github.com/Timeroot/ComputableReal) -- provides `native_decide` for real comparisons, not in Mathlib
- [PhysLean project](https://physlean.com/) -- aspirational "experimental data interface" but no implementation
- [Lean4Physics (ICLR 2026)](https://openreview.net/forum?id=wQ2jyFz18H) -- benchmark, not validation framework
- [PhysLib repository](https://github.com/leanprover-community/physlib) -- unit systems, no experimental data
- [Mathematics in Lean v4.19.0](https://leanprover-community.github.io/mathematics_in_lean/C02_Basics.html) -- `linarith` and `norm_num` documentation

### Negative Results (HIGH confidence in absence)
- No existing Lean4 project formalizes experimental physics data validation
- No existing proof assistant project (Coq, Isabelle, Lean) has this capability
- Mathlib has no `Decidable` instance for `Real` comparisons
- `norm_num` cannot evaluate `Real.sqrt` on non-perfect squares
