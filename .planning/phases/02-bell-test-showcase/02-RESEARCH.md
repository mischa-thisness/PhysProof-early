# Phase 2: Bell Test Showcase - Research

**Researched:** 2026-03-27
**Domain:** Lean4 formal verification of experimental Bell test data against proved CHSH/Tsirelson bounds
**Confidence:** HIGH

## Summary

Phase 2 creates `PhysProof/Validation/BellTest.lean` -- the first dramatic demonstration of PhysProof's Validation module connecting real experimental physics data to formal proofs. Four Bell test experiments (Hensen 2015, Aspect 1982, Giustina 2015, Shalm 2015) are encoded as `Measurement` definitions and formally proved consistent with quantum mechanics (Tsirelson bound S <= 2*sqrt(2)) while violating local hidden variable models (CHSH bound S <= 2).

All proof patterns have been **verified end-to-end in Lean** during this research. The full file with all four experiments compiles with zero errors against the existing Phase 1 infrastructure (`Measurement`, `consistentWith`, `falsifies`) and the sorry-free `BellTheorem.lean`. The key technical challenge -- comparing rational measurement values against the irrational Tsirelson bound 2*sqrt(2) -- is solved by the squaring trick: `q <= 2*sqrt(2)` iff `q^2 <= 8`, using `Real.le_sqrt_of_sq_le` which requires NO positivity preconditions.

The architecture uses two generic reusable lemmas (`violates_lhv_of_lower_gt_two` and `consistent_qm_of_sq_le`) plus named per-experiment theorem aliases, giving both DRY code and discoverable names. Adding future Bell experiments is a one-liner: define the `Measurement`, then apply the generic lemmas with `norm_num` proofs.

**Primary recommendation:** Implement exactly the verified patterns from this research. The file is essentially complete in prototype form. The planner should structure tasks around (1) generic lemmas + helper, (2) four experiment definitions, (3) per-experiment theorems, (4) dashboard integration + root import.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Four experiments, all with published CHSH S-parameter values:
  1. **Hensen 2015 (Delft):** S = 2.42 +/- 0.20 -- first loophole-free Bell test. DOI: 10.1038/nature15759
  2. **Aspect 1982:** S = 2.70 +/- 0.015 -- first convincing CHSH violation (not loophole-free but iconic). DOI: 10.1103/PhysRevLett.49.1804
  3. **Giustina 2015 (Vienna):** S = 2.36 +/- 0.10 -- loophole-free, photonic. DOI: 10.1103/PhysRevLett.115.250401
  4. **Shalm 2015 (NIST):** S = 2.37 +/- 0.09 -- loophole-free, photonic. DOI: 10.1103/PhysRevLett.115.250402
- **D-02:** Both reusable + named pattern:
  - Generic reusable lemma: "any measurement with lower bound > 2 violates LHV" and "any measurement with upper bound <= 2*sqrt(2) is consistent with QM"
  - Named theorem aliases for each experiment: `hensen_consistent_with_qm := generic_qm_consistent hensen_data`
  - This gives DRY code + discoverable per-experiment names
- **D-03:** Research paper tone -- precise and cited. "Hensen et al. (Nature 526, 2015) report S = 2.42 +/- 0.20 in a loophole-free configuration." Academic, not narrative.
- **D-04:** Single file: `PhysProof/Validation/BellTest.lean`
- **D-05:** Imports both `PhysProof.Validation.Measurement` AND `PhysProof.Validation.Consistency` AND `PhysProof.Physics.Quantum.BellTheorem`

### Claude's Discretion
- Import structure for BellTheorem.lean types
- Squaring trick implementation details (`Real.le_sqrt_of_sq_le` vs alternatives)
- `@dashboard` YAML metadata
- Whether to define the classical bound (S <= 2) and Tsirelson bound (S <= 2*sqrt(2)) as named `Set` values or inline
- Internal helper lemma naming

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| LEAN-05 | Bell/CHSH experimental data encoded (Hensen 2015, Aspect 1982, Giustina 2015, Shalm 2015) | All four experiments verified as compilable `Measurement` definitions with exact rational values and DOIs |
| LEAN-06 | `hensen_consistent_with_qm` -- Hensen 2015 S=2.42+/-0.20 is consistent with Tsirelson bound 2*sqrt(2) | Verified: `consistentWith_Icc` + squaring trick via `Real.le_sqrt_of_sq_le` compiles with zero errors |
| LEAN-07 | `hensen_violates_lhv` -- Hensen 2015 S=2.42+/-0.20 violates classical bound S<=2 | Verified: `consistentWith_Icc_iff` + `push_neg` + `norm_num` compiles with zero errors |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- Everything must typecheck -- run `lake build` after every meaningful change
- Mathlib-first -- search Mathlib before defining anything new
- `set_option autoImplicit false` and `set_option relaxedAutoImplicit false` in every file
- Every public definition needs a docstring
- Every `sorry` must have a structured comment (though this phase targets zero sorrys)
- NEVER fake a proof -- never weaken type signatures to `True`
- Use `#check` and `example` to verify types after definitions
- Follow Mathlib naming conventions: `CamelCase` for types, `camelCase` with dots for lemmas
- Hypothesis arguments use `h`-prefix

## Standard Stack

### Core (already in project)

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Mathlib | v4.29.0-rc6 | `Set.Icc`, `Real.sqrt`, `norm_num`, `linarith`, `push_cast` | Project dependency, all lemmas verified |
| PhysProof.Validation.Measurement | Phase 1 | `Measurement` structure with `interval`, `value_mem_interval` | Phase 1 output, sorry-free |
| PhysProof.Validation.Consistency | Phase 1 | `consistentWith`, `consistentWith_Icc_iff`, `consistentWith_Icc` | Phase 1 output, sorry-free |
| PhysProof.Validation.Falsifiability | Phase 1 | `falsifies` via `mt` | Phase 1 output, sorry-free |
| PhysProof.Physics.Quantum.BellTheorem | Existing | `chsh_inequality`, `tsirelson_bound`, `bells_theorem` | Sorry-free, the formal bounds |

### Supporting Mathlib Lemmas

| Lemma | Signature | Use |
|-------|-----------|-----|
| `Real.le_sqrt_of_sq_le` | `(h : x ^ 2 <= y) : x <= sqrt y` | THE key lemma for QM consistency proofs. No positivity preconditions. |
| `Real.le_sqrt` | `(hx : 0 <= x) (hy : 0 <= y) : x <= sqrt y <-> x ^ 2 <= y` | Iff version when you have positivity |
| `Set.Icc_subset_Icc_iff` | `a1 <= b1 -> (Icc a1 b1 <= Icc a2 b2 <-> a2 <= a1 /\ b1 <= b2)` | Used by `consistentWith_Icc_iff` |
| `Set.Icc_subset_Icc` | `a2 <= a1 -> b1 <= b2 -> Icc a1 b1 <= Icc a2 b2` | Used by `consistentWith_Icc` |
| `tsirelson_bound.1` | `2 * Real.sqrt 2 = Real.sqrt 8` | Reusable from BellTheorem.lean -- avoids re-proving |

**No installation needed.** All dependencies are already in the project.

## Architecture Patterns

### File Structure
```
PhysProof/Validation/
  Measurement.lean       -- [Phase 1, exists] Structure + interval + propagation
  Consistency.lean       -- [Phase 1, exists] consistentWith + Icc decomposition
  Falsifiability.lean    -- [Phase 1, exists] falsifies via mt
  BellTest.lean          -- [THIS PHASE] Four experiments + proofs
```

### Pattern 1: The Helper Lemma (2*sqrt(2) = sqrt(8))
**What:** A reusable lemma converting `2 * Real.sqrt 2` to `Real.sqrt 8`, enabling the squaring trick.
**When to use:** Every QM consistency proof for Bell tests.
**Verified implementation:**
```lean
-- Option A: Re-derive (self-contained)
private lemma two_mul_sqrt_two_eq_sqrt_eight : 2 * Real.sqrt 2 = Real.sqrt 8 := by
  rw [show (8 : R) = 2 ^ 2 * 2 from by norm_num]
  rw [Real.sqrt_mul (by norm_num : (2 : R) ^ 2 >= 0)]
  simp [Real.sqrt_sq (by norm_num : (2 : R) >= 0)]

-- Option B: Reuse from BellTheorem.lean (RECOMMENDED -- avoids duplication)
private lemma two_mul_sqrt_two_eq_sqrt_eight : 2 * Real.sqrt 2 = Real.sqrt 8 :=
  tsirelson_bound.1
```
**Recommendation:** Use Option B (`tsirelson_bound.1`). Since D-05 requires importing BellTheorem.lean, this is already available and maintains a direct connection between the experimental validation and the theoretical proof.

### Pattern 2: Generic LHV Violation Lemma
**What:** Any measurement whose lower bound exceeds 2 violates the classical CHSH bound.
**Verified implementation:**
```lean
/-- Any CHSH measurement whose lower bound exceeds 2 is inconsistent with local
    hidden variable models. The CHSH inequality (Clauser et al., 1969) bounds
    the S-parameter by |S| <= 2 for any LHV model. A measurement with
    value - uncertainty > 2 rules out all such models. -/
theorem violates_lhv_of_lower_gt_two (m : Measurement)
    (h : 2 < (m.value : R) - m.uncertainty) :
    not (m.consistentWith (Set.Icc 0 2)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff m 0 2).mp hc
  linarith [this.2, m.interval_nonempty]
```
**Key insight:** We use `linarith` with `this.2` (which gives `v + u <= 2`) and `m.interval_nonempty` (which gives `v - u <= v + u`). Combined with `h : 2 < v - u`, we get `2 < v - u <= v + u <= 2`, contradiction.

### Pattern 3: Generic QM Consistency Lemma (Squaring Trick)
**What:** Any measurement whose lower bound is non-negative and upper bound squared is at most 8 is consistent with the Tsirelson bound.
**Verified implementation:**
```lean
/-- Any CHSH measurement with non-negative lower bound and upper bound squared
    at most 8 is consistent with quantum mechanics. The Tsirelson bound (1980)
    gives S <= 2*sqrt(2) for any quantum strategy; since (2*sqrt(2))^2 = 8,
    the condition (value + uncertainty)^2 <= 8 suffices. -/
theorem consistent_qm_of_sq_le (m : Measurement)
    (hlo : 0 <= (m.value : R) - m.uncertainty)
    (hhi : ((m.value : R) + m.uncertainty) ^ 2 <= 8) :
    m.consistentWith (Set.Icc 0 (2 * Real.sqrt 2)) := by
  apply Measurement.consistentWith_Icc
  . exact hlo
  . rw [tsirelson_bound.1]
    exact Real.le_sqrt_of_sq_le hhi
```
**Key insight:** The squaring trick pushes the irrational `2*sqrt(2)` into the HYPOTHESIS via `Real.le_sqrt_of_sq_le`, converting `v + u <= sqrt(8)` to `(v + u)^2 <= 8`. After that, both sides are rational and `norm_num` closes the goal.

### Pattern 4: Per-Experiment Named Aliases
**What:** Each experiment gets named theorem aliases that are one-line applications of the generic lemmas.
**Verified implementation:**
```lean
theorem hensen_violates_lhv : not (hensen2015.consistentWith (Set.Icc 0 2)) :=
  violates_lhv_of_lower_gt_two hensen2015 (by simp [hensen2015]; norm_num)

theorem hensen_consistent_with_qm :
    hensen2015.consistentWith (Set.Icc 0 (2 * Real.sqrt 2)) :=
  consistent_qm_of_sq_le hensen2015
    (by simp [hensen2015]; norm_num)
    (by simp [hensen2015]; norm_num)
```
**Key insight:** Each proof obligation reduces to `simp [experiment_def]; norm_num` -- pure rational arithmetic. This pattern is identical for all four experiments, making the code extremely DRY.

### Pattern 5: Experiment Definitions
**What:** Each experiment is a `Measurement` with rational value, uncertainty, and full citation metadata.
**Verified implementation:**
```lean
/-- Hensen et al. (Nature 526, 682-686, 2015) report S = 2.42 +/- 0.20 in the
    first loophole-free Bell test. The experiment simultaneously closed the
    locality, detection, and freedom-of-choice loopholes using entangled
    nitrogen-vacancy center electron spins separated by 1.3 km. -/
def hensen2015 : Measurement where
  experimentName := "Hensen 2015 loophole-free Bell test"
  source := "Hensen et al., Nature 526, 682-686 (2015)"
  doi := "10.1038/nature15759"
  year := 2015
  value := 242 / 100       -- S = 2.42
  uncertainty := 20 / 100  -- +/- 0.20
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless
```

### Anti-Patterns to Avoid
- **Do not use `push_cast` unnecessarily.** Testing showed `simp [def_name]` already handles the rational-to-real casts for Measurement fields. Adding `push_cast` produces linter warnings.
- **Do not re-prove `2 * sqrt 2 = sqrt 8`.** Use `tsirelson_bound.1` from BellTheorem.lean directly.
- **Do not use `Decidable` instances for real comparisons.** Everything is `Prop`-valued, proved by tactics.
- **Do not define experiment data inline in theorems.** Each experiment is a named `def` for reusability and discoverability.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Rational-irrational comparison | Custom cast/conversion logic | `Real.le_sqrt_of_sq_le` + `norm_num` | Mathlib's approach is standard, no preconditions needed |
| Interval subset checks | Manual set membership proofs | `Measurement.consistentWith_Icc` | Phase 1 infrastructure already wraps `Set.Icc_subset_Icc` |
| 2*sqrt(2) = sqrt(8) | New proof of this identity | `tsirelson_bound.1` | Already proved sorry-free in BellTheorem.lean |
| Falsification logic | Custom contrapositive | `Measurement.falsifies` | Phase 1 wraps `mt` with physics-meaningful name |
| Interval well-formedness | Manual `v-u <= v+u` proofs | `m.interval_nonempty` | Phase 1 proves this from `uncertainty_nonneg` |

**Key insight:** Phase 1 + BellTheorem.lean provide ALL the infrastructure. Phase 2 should define data and apply lemmas, not build new proof machinery.

## Common Pitfalls

### Pitfall 1: Unnecessary `push_cast`
**What goes wrong:** Adding `push_cast` after `simp [experiment_def]` produces a linter warning "`push_cast` tactic does nothing."
**Why it happens:** `simp` already normalizes the `(value : R)` and `(uncertainty : R)` casts when unfolding the Measurement definition.
**How to avoid:** Use `simp [def_name]; norm_num` as the standard discharge pattern. Only add `push_cast` if `simp` alone leaves un-normalized casts.
**Warning signs:** Linter warning about unused tactic.

### Pitfall 2: Wrong `linarith` arguments in generic LHV violation
**What goes wrong:** `linarith` alone cannot close the goal in `violates_lhv_of_lower_gt_two` because it needs the interval nonemptiness fact.
**Why it happens:** The goal after `push_neg` and `intro` contains `v + u <= 2` (from consistency) and `2 < v - u` (hypothesis), but `linarith` doesn't know `v - u <= v + u` without `m.interval_nonempty`.
**How to avoid:** Always provide `linarith [this.2, m.interval_nonempty]` in the generic lemma. In the per-experiment aliases, `simp` unfolds the definition so `linarith` works without extra hints.
**Warning signs:** `linarith failed to find a contradiction`.

### Pitfall 3: Rational value representation
**What goes wrong:** Using `2.42` instead of `242 / 100` in Lean -- Lean 4 does not support decimal literals for `Q`.
**Why it happens:** Confusion between mathematical notation and Lean syntax.
**How to avoid:** Always use rational fraction notation: `242 / 100` for 2.42, `15 / 1000` for 0.015, etc.
**Warning signs:** Parse error or type mismatch.

### Pitfall 4: Named bounds as `noncomputable def` vs inline
**What goes wrong:** Defining `noncomputable def tsirelonBound := Set.Icc 0 (2 * Real.sqrt 2)` adds an extra `unfold` step in proofs.
**Why it happens:** `Set.Icc` over `R` is `noncomputable` due to `Real.sqrt`.
**How to avoid:** Use named `abbrev` (transparent) if you want named bounds, or just inline `Set.Icc 0 (2 * Real.sqrt 2)` in theorem statements. For this phase, inlining is simpler and matches Phase 1 examples.
**Warning signs:** Extra `unfold` or `simp` steps needed in proofs.

## Code Examples

### Complete Verified QM Consistency Proof (Hensen 2015)
```lean
-- Source: verified compilation during research (see /tmp/bell_test_fix.lean)
theorem hensen_consistent_with_qm :
    hensen2015.consistentWith (Set.Icc 0 (2 * Real.sqrt 2)) :=
  consistent_qm_of_sq_le hensen2015
    (by simp [hensen2015]; norm_num)  -- 0 <= 242/100 - 20/100 = 222/100
    (by simp [hensen2015]; norm_num)  -- (242/100 + 20/100)^2 = (262/100)^2 = 68644/10000 <= 8
```

### Complete Verified LHV Violation Proof (Hensen 2015)
```lean
-- Source: verified compilation during research
theorem hensen_violates_lhv : not (hensen2015.consistentWith (Set.Icc 0 2)) :=
  violates_lhv_of_lower_gt_two hensen2015
    (by simp [hensen2015]; norm_num)  -- 2 < 242/100 - 20/100 = 222/100
```

### Complete Verified Falsification Chain
```lean
-- Source: verified compilation during research
theorem lhv_falsified_by_hensen (T : Prop)
    (hT : T -> hensen2015.consistentWith (Set.Icc 0 2)) : not T :=
  Measurement.falsifies hT hensen_violates_lhv
```

### Arithmetic Verification for All Four Experiments
```
Experiment      | value    | uncert  | v-u      | v+u      | (v+u)^2      | <= 8?  | v-u > 2?
Hensen 2015     | 242/100  | 20/100  | 222/100  | 262/100  | 68644/10000  | YES    | YES (2.22 > 2)
Aspect 1982     | 270/100  | 15/1000 | 2685/1000| 2715/1000| 7371225/1e6  | YES    | YES (2.685 > 2)
Giustina 2015   | 236/100  | 10/100  | 226/100  | 246/100  | 60516/10000  | YES    | YES (2.26 > 2)
Shalm 2015      | 237/100  | 9/100   | 228/100  | 246/100  | 60516/10000  | YES    | YES (2.28 > 2)
```

All four pass both checks: `(v+u)^2 <= 8` (= 80000/10000) and `v-u > 2`. Verified by `norm_num`.

## Discretion Recommendations

Based on the Claude's Discretion items from CONTEXT.md:

### Import structure
**Recommendation:** Import `Consistency` (which transitively imports `Measurement`) and `Falsifiability` (which transitively imports `Consistency`). Also import `BellTheorem` directly. Minimal imports:
```lean
import PhysProof.Validation.Falsifiability
import PhysProof.Physics.Quantum.BellTheorem
```
This gives access to `Measurement`, `consistentWith`, `consistentWith_Icc`, `falsifies`, `tsirelson_bound`, `chsh_inequality`, and `bells_theorem`.

### Squaring trick implementation
**Recommendation:** Use `Real.le_sqrt_of_sq_le` (not `Real.le_sqrt`). It has NO positivity preconditions -- just `x ^ 2 <= y` implies `x <= sqrt y`. This is cleaner than `Real.le_sqrt` which requires two separate positivity proofs. Combine with `tsirelson_bound.1` to rewrite `2 * sqrt 2` as `sqrt 8`.

### @dashboard YAML metadata
**Recommendation:**
```yaml
id: bell_test
label: Bell Test Showcase
phase: 2
difficulty: easy
blocks:
blockedBy: measurement, consistency, falsifiability, bell_theorem
desc: Four Bell test experiments formally proved consistent with QM and violating LHV
```
Difficulty is `easy` because all proofs are mechanical applications of verified patterns.

### Named bounds vs inline
**Recommendation:** Inline `Set.Icc 0 2` and `Set.Icc 0 (2 * Real.sqrt 2)` in theorem statements. Named `abbrev`s add an unnecessary layer. The inline versions are perfectly readable and match Phase 1 examples. However, DO add section-level doc comments naming them "CHSH classical bound" and "Tsirelson bound" for discoverability.

### Internal helper naming
**Recommendation:**
- Generic lemmas: `violates_lhv_of_lower_gt_two`, `consistent_qm_of_sq_le` (Mathlib naming style: conclusion_of_hypothesis)
- Per-experiment: `{name}_violates_lhv`, `{name}_consistent_with_qm` where name is `hensen2015`, `aspect1982`, `giustina2015`, `shalm2015`
- Helper: `two_mul_sqrt_two_eq_sqrt_eight` (only needed if not using `tsirelson_bound.1`)

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Lean 4 / lake build (type checking IS the test) |
| Config file | `lakefile.toml` |
| Quick run command | `lake env lean PhysProof/Validation/BellTest.lean` |
| Full suite command | `lake build` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LEAN-05 | Four experiments encoded as Measurement defs | type-check | `lake env lean PhysProof/Validation/BellTest.lean` | Wave 0 |
| LEAN-06 | hensen_consistent_with_qm proof | type-check | `lake env lean PhysProof/Validation/BellTest.lean` | Wave 0 |
| LEAN-07 | hensen_violates_lhv proof | type-check | `lake env lean PhysProof/Validation/BellTest.lean` | Wave 0 |

### Sampling Rate
- **Per task commit:** `lake env lean PhysProof/Validation/BellTest.lean`
- **Per wave merge:** `lake build`
- **Phase gate:** `lake build` with zero errors + all four experiments have both proofs

### Wave 0 Gaps
None -- the test infrastructure (lake build) already exists. The file being created IS the test (Lean type checking verifies correctness). The `#check` statements at the end of the file serve as additional verification.

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `Real.le_sqrt (hx) (hy)` with two positivity proofs | `Real.le_sqrt_of_sq_le` with zero preconditions | Mathlib v4.x (current) | Cleaner squaring trick, fewer proof obligations |
| Manual `Set.Icc_subset_Icc` | `Measurement.consistentWith_Icc` wrapper | Phase 1 (this project) | Physics-meaningful API |

**No deprecated patterns apply.** All Mathlib lemmas used are current in v4.29.0-rc6.

## Open Questions

1. **Should the file also prove `classical_subset_tsirelson : Set.Icc 0 2 <= Set.Icc 0 (2 * sqrt 2)`?**
   - What we know: This compiles (verified during research) and is a nice structural result.
   - What's unclear: Whether it's within phase scope or gold-plating.
   - Recommendation: Include it as a bonus -- it's one line and connects the two bounds formally.

2. **Should we connect to `bells_theorem` from BellTheorem.lean explicitly?**
   - What we know: We import it and can reference it in docstrings.
   - What's unclear: Whether to write a theorem like "Bell's theorem + Hensen data = LHV is experimentally falsified."
   - Recommendation: A docstring reference is sufficient. The connection is conceptual, not formal (BellTheorem works with `LocalHiddenVariableModel` correlations, not `Measurement` intervals).

## Sources

### Primary (HIGH confidence)
- `Mathlib/Data/Real/Sqrt.lean` lines 237-256 -- `Real.le_sqrt`, `Real.le_sqrt_of_sq_le` signatures verified by direct file read
- `PhysProof/Validation/Measurement.lean` -- full source read, verified `Measurement` structure fields and `interval` definition
- `PhysProof/Validation/Consistency.lean` -- full source read, verified `consistentWith`, `consistentWith_Icc_iff`, `consistentWith_Icc`
- `PhysProof/Validation/Falsifiability.lean` -- full source read, verified `falsifies` via `mt`
- `PhysProof/Physics/Quantum/BellTheorem.lean` -- full source read, verified `tsirelson_bound.1` gives `2 * sqrt 2 = sqrt 8`
- **Prototype compilation** -- complete file with all four experiments compiles with zero errors (tested via `lake env lean`)

### Experimental Physics Papers (exact values used)
- Hensen et al., Nature 526, 682-686 (2015). DOI: 10.1038/nature15759. S = 2.42 +/- 0.20
- Aspect et al., Phys. Rev. Lett. 49, 1804 (1982). DOI: 10.1103/PhysRevLett.49.1804. S = 2.70 +/- 0.015
- Giustina et al., Phys. Rev. Lett. 115, 250401 (2015). DOI: 10.1103/PhysRevLett.115.250401. S = 2.36 +/- 0.10
- Shalm et al., Phys. Rev. Lett. 115, 250402 (2015). DOI: 10.1103/PhysRevLett.115.250402. S = 2.37 +/- 0.09

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all libraries already in project, all lemma signatures verified
- Architecture: HIGH -- complete file prototype compiled with zero errors
- Pitfalls: HIGH -- discovered and resolved all pitfalls during prototype testing (push_cast warnings, linarith hints, rational notation)
- Proof patterns: HIGH -- every proof pattern verified end-to-end in Lean

**Research date:** 2026-03-27
**Valid until:** Indefinite (Mathlib API is stable, Phase 1 infrastructure is frozen)
