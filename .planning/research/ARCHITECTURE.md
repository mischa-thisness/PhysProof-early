# Architecture Patterns

**Domain:** Formal experimental validation for physics theorems
**Researched:** 2026-03-26

## Recommended Architecture

### Overview

```
PhysProof/Validation/
  Measurement.lean          -- Core data type
  Consistency.lean          -- Consistency/inconsistency machinery
  Falsifiability.lean       -- Contrapositive falsification patterns
  ExperimentalData.lean     -- Encoded experimental measurements
  BellTest.lean             -- Bell/CHSH experimental validation
  BekensteinTest.lean       -- Bekenstein bound confrontation (Phase 3)
```

### Component Boundaries

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| `Measurement` | Define measurement structure, intervals, propagation | Used by all other components |
| `Consistency` | Define `consistentWith`, prove iff characterization | Uses Measurement, used by *Test files |
| `Falsifiability` | Define falsification patterns (contrapositives) | Uses Consistency, used by *Test files |
| `ExperimentalData` | Encode concrete experimental results as Lean defs | Used by *Test files |
| `BellTest` | Prove Hensen/Aspect measurements are (in)consistent with bounds | Uses all above + `BellTheorem.lean` |
| `BekensteinTest` | Prove measurements satisfy Bekenstein bound | Uses all above + `BekensteinBound.lean` |

### Data Flow

```
Experimental paper (Hensen 2015)
  |
  v
ExperimentalData.lean: encode as Measurement (ℚ values)
  |
  v
Consistency.lean: Measurement.interval ⊆ theoretical_bound?
  |                         |
  |-- YES: consistentWith   |-- NO: ¬ consistentWith
  |                         |
  v                         v
BellTest: consistent_with_qm    BellTest: violates_lhv
  |                                  |
  v                                  v
Falsifiability: "QM not yet          "LHV is experimentally
                falsified"            falsified"
```

## Patterns to Follow

### Pattern 1: The Squaring Reduction

**What:** Reduce rational-vs-irrational comparison to pure rational arithmetic by squaring.
**When:** Any comparison of a rational `q` with an expression containing `Real.sqrt`.
**Example:**

```lean
-- To prove: (262 : ℝ)/100 ≤ 2 * Real.sqrt 2
-- Strategy: 262/100 ≤ 2√2 iff (262/100)² ≤ (2√2)² = 8
-- Then: 68644/10000 ≤ 8, which is norm_num

example : (262 : ℝ) / 100 ≤ 2 * Real.sqrt 2 := by
  -- Factor: 262/100 ≤ 2 * √2 iff 131/100 ≤ √2
  rw [show (262 : ℝ) / 100 = 2 * (131/100) from by ring]
  -- Now: 2 * (131/100) ≤ 2 * √2 iff 131/100 ≤ √2
  apply mul_le_mul_of_nonneg_left _ (by norm_num : (0:ℝ) ≤ 2)
  rw [Real.le_sqrt (by positivity) (by positivity)]
  norm_num  -- (131/100)² = 17161/10000 ≤ 2
```

### Pattern 2: Consistency via Icc_subset_Icc_iff

**What:** Prove measurement consistency by decomposing interval subset into two endpoint inequalities.
**When:** Proving `Measurement.consistentWith`.
**Example:**

```lean
-- To prove: [2.22, 2.62] ⊆ [0, 2√2]
-- By Icc_subset_Icc_iff: 0 ≤ 2.22 ∧ 2.62 ≤ 2√2
-- First: norm_num
-- Second: squaring reduction

theorem example_consistency :
    Set.Icc (2.22 : ℝ) 2.62 ⊆ Set.Icc 0 (2 * Real.sqrt 2) := by
  apply Set.Icc_subset_Icc
  · norm_num      -- 0 ≤ 2.22
  · /- squaring reduction for 2.62 ≤ 2√2 -/
    sorry -- as shown in Pattern 1
```

### Pattern 3: Falsification via Contrapositive

**What:** Turn "theory implies bound" into "violation implies not-theory."
**When:** Proving experimental falsification.
**Example:**

```lean
-- Given: chsh_inequality proves S ≤ 2 for any LHV model
-- Given: measurement shows S ∈ [2.22, 2.62]
-- Conclude: no LHV model is consistent with data

theorem lhv_falsified (m : Measurement)
    (h_lower : 2 < m.lower) : -- even lowest value exceeds 2
    ¬ m.consistentWith 0 2 := by
  intro hc
  have := (Set.Icc_subset_Icc_iff _).mp hc
  linarith [this.2]
```

### Pattern 4: push_cast for ℚ/ℝ Bridge

**What:** Normalize rational casts early in proofs.
**When:** Any proof mixing `ℚ` measurement values with `ℝ` theoretical bounds.
**Example:**

```lean
-- Before push_cast: goal has ↑(a + b) which won't unify with ↑a + ↑b
-- After push_cast: all casts are pushed to atoms
theorem measurement_interval_nonempty (m : Measurement) :
    m.lower ≤ m.upper := by
  simp [Measurement.lower, Measurement.upper]
  push_cast
  linarith [m.uncertainty_nonneg]
```

## Anti-Patterns to Avoid

### Anti-Pattern 1: Trying to Compute on Reals

**What:** Using `#eval` or `native_decide` with `ℝ`-valued expressions.
**Why bad:** `ℝ` in Mathlib is a quotient of Cauchy sequences. It has no `Repr`, no `Decidable`, no computational content. Attempting computation yields type errors or hangs.
**Instead:** Use `ℚ` for all computable values. Cast to `ℝ` only for stating and proving propositions.

### Anti-Pattern 2: norm_num on Non-Perfect Sqrt

**What:** Writing `by norm_num` to close goals like `√2 ≤ 1.5`.
**Why bad:** `norm_num` cannot evaluate `√2` (not a perfect square). The proof will fail silently.
**Instead:** Use the squaring trick (`Real.le_sqrt` or `Real.sqrt_le_left`) to reduce to rational arithmetic, then `norm_num`.

### Anti-Pattern 3: Hardcoding SI Values

**What:** Using SI values like `ℏ = 1.054571817e-34` directly in Lean proofs.
**Why bad:** PhysProof uses natural units (all constants = 1). SI values would be inconsistent and create conversion nightmares.
**Instead:** Convert experimental data to natural units before encoding in `ExperimentalData.lean`.

### Anti-Pattern 4: Mixing Proof Levels

**What:** Trying to prove a concrete experimental result AND a general theory in the same theorem.
**Why bad:** Muddled proof structure, hard to maintain, hard to extend to new experiments.
**Instead:** Separate layers: (1) general `Measurement.consistentWith` machinery, (2) concrete experiment encoding, (3) specific consistency proof combining them.

## Scalability Considerations

| Concern | 1 experiment | 10 experiments | 100 experiments |
|---------|--------------|----------------|-----------------|
| Data encoding | Manual `Measurement` defs | Manual but tedious | Need codegen from CSV/JSON |
| Proof effort per experiment | 5-15 lines (squaring + norm_num) | Same per experiment | Same -- proofs are mechanical |
| Compile time | Negligible | Negligible | May need splitting across files |
| Maintenance | Easy | Easy | Need experiment versioning (which paper, which table) |

The architecture scales well because each experiment's proof is independent and mechanical. The only scaling concern is data entry, which could be automated with a script generating Lean from structured data (JSON/CSV).

## Sources

- PhysProof `BellTheorem.lean`: The existing template for bound + violation + falsification
- PhysProof `CertifiedApproximation.lean`: Error propagation architecture
- Mathlib `Order/Interval/Set/Basic.lean`: `Icc_subset_Icc`, `Icc_subset_Icc_iff`
- Mathlib `Data/Real/Sqrt.lean`: `le_sqrt`, `sqrt_le_left`, `sqrt_lt_sqrt`
