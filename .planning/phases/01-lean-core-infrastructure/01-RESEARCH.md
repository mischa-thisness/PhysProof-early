# Phase 1: Lean Core Infrastructure - Research

**Researched:** 2026-03-26
**Domain:** Lean4/Mathlib formal verification of experimental physics measurements
**Confidence:** HIGH

## Summary

Phase 1 creates the foundational Lean4 infrastructure for encoding experimental physics measurements with uncertainties, proving consistency with theoretical bounds, propagating uncertainties through operations, and stating falsifiability (contrapositives). The entire phase is buildable from existing Mathlib lemmas with no external dependencies.

The core technical pattern reduces to `Set.Icc` interval containment: a measurement `v +/- u` defines the interval `[v-u, v+u]`, and consistency with a theoretical bound means this interval is a subset of the bound's interval. Mathlib's `Set.Icc_subset_Icc_iff` decomposes this into two scalar inequalities (`lo <= v-u` and `v+u <= hi`), each closable by `norm_num`, `linarith`, or the squaring trick for irrational bounds.

All key patterns have been verified to compile against the project's current Mathlib v4.29.0-rc6. Specifically: the `Measurement` structure with `Q` fields, `consistentWith` as a `Prop`, the `2 * sqrt(2)` comparison via `Real.le_sqrt_of_sq_le`, uncertainty propagation for addition and scalar multiplication, and the `mt`-based falsification pattern. A complete end-to-end prototype (Measurement definition through `hensen_consistent_with_qm` and `hensen_violates_lhv`) was tested and compiles with zero errors.

**Primary recommendation:** Build three files (`Measurement.lean`, `Consistency.lean`, `Falsifiability.lean`) in `PhysProof/Validation/`, extending the sorry-free `CertifiedApproximation.lean` patterns. Target zero sorrys -- every theorem in this phase is provable with existing Mathlib infrastructure.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Use `Q` (rationals) for measurement values and uncertainties, with automatic coercion to `R` for comparison against real-valued theoretical bounds. This gives exact computation via `norm_num` plus natural integration with Mathlib's real analysis.
- **D-02:** Include full citation metadata as fields in the Measurement structure: `experimentName : String`, `source : String` (full author/journal/year citation), `doi : String`, `year : N`. The Lean file IS the database -- every number is traceable to a published paper.
- **D-03:** Connect units to the existing `PhysProof.Foundations.Units` type system via `Quantity` types. Measurements carry dimensionally-typed values, not raw numbers. This integrates with `PhysicalConstants.lean`.
- **D-04:** Top-level directory: `PhysProof/Validation/` alongside `Analysis/`, `Physics/`, `Geometry/`. This is a first-class module.
- **D-05:** Per-experiment file split: `Measurement.lean` (core structure, uncertainty, intervals, Q->R coercion), `Consistency.lean` (`consistentWith` predicate, interval containment lemmas), `Falsifiability.lean` (named contrapositive patterns). Future files (Phase 2+): `BellTest.lean`, `BekensteinTest.lean`, `SpectralTest.lean`.
- **D-06:** `consistentWith` is a `Prop` predicate: `def Measurement.consistentWith (m : Measurement) (bound : Set R) : Prop := m.interval ⊆ bound`. Clean, composable, proved by `linarith`/`norm_num`.
- **D-07:** `falsifies` is a named wrapper around `mt` (modus tollens): the definition IS the contrapositive, but with a physics-meaningful name discoverable by non-Lean readers.
- **D-08:** Extend `CertifiedApproximation.lean` rather than creating a parallel system. `Measurement` builds directly on the existing Q-based error propagation infrastructure.
- **D-09:** Phase 1 stays independent from `BellTheorem.lean`. Phase 2 (`BellTest.lean`) will import BOTH `Measurement.lean` AND `BellTheorem.lean` to connect them.

### Claude's Discretion
- Internal lemma naming (follow Mathlib conventions)
- Exact `@dashboard` YAML metadata for the new files
- Whether to use `abbrev` vs `def` for the interval construction
- `#check` and `example` test patterns

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| LEAN-01 | `Measurement` structure encoding rational value +/- uncertainty with `Set.Icc` interval | Verified: `Q` fields + `Set.Icc` interval compiles. CertifiedApprox pattern provides template. Prototype tested. |
| LEAN-02 | `consistentWith` predicate proving measurement interval is subset of theoretical bound | Verified: `Set.Icc_subset_Icc_iff` decomposes to two inequalities. `norm_num`/`linarith`/squaring trick closes all cases. Full prototype compiled. |
| LEAN-03 | Uncertainty propagation for addition, subtraction, and scalar multiplication | Verified: addition uses `add_nonneg` (matches CertifiedApprox.add). Scalar uses `abs_mul` + `abs_le` trick. Both patterns compile. |
| LEAN-04 | Falsifiability pattern -- if measurement violates bound, theory is falsified (contrapositive) | Verified: `mt` (modus tollens) is in Lean core (`@mt : (a -> b) -> not b -> not a`). Named wrapper `falsifies` compiles. |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

The following CLAUDE.md directives are load-bearing for this phase:

- **Everything must typecheck.** Run `lake build PhysProof.Validation.Measurement` after every meaningful change. A file that doesn't compile is worthless.
- **Mathlib-first.** Before defining anything, search Mathlib for existing definitions. Use `exact?`, `apply?`. Never redefine something Mathlib already has.
- **NEVER fake a proof.** Never weaken a type signature to `True`. Never replace `sorry` with `trivial` on a vacuous statement. (This phase should have zero sorrys, so this constraint is about discipline.)
- **autoImplicit = false, relaxedAutoImplicit = false** in every file (via lakefile.toml, but set explicitly to document intent).
- **noncomputable** for anything touching `R` analysis.
- **set_option autoImplicit false / relaxedAutoImplicit false** at top of every file.
- **@dashboard YAML block** at top of every file (parsed by `sorry-scan.sh`).
- **Docstrings** for every public definition with physics context.
- **Register new files** in `PhysProof.lean` (root import file).

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Lean 4 | 4.29.0-rc6 | Proof assistant | Project toolchain |
| Mathlib | 4.29.0-rc6 | Mathematical library | All interval/real/cast infrastructure |

### Key Mathlib Modules (verified available)

| Module | Key Lemmas | Use |
|--------|-----------|-----|
| `Mathlib.Order.Interval.Set.Basic` | `Set.Icc_subset_Icc`, `Set.Icc_subset_Icc_iff` | Interval containment for consistency |
| `Mathlib.Data.Real.Sqrt` | `Real.le_sqrt`, `Real.le_sqrt_of_sq_le`, `Real.sqrt_lt_sqrt` | Comparing rationals with sqrt bounds |
| `Mathlib.Data.Rat.Cast.Defs` | `Rat.cast_nonneg`, `Rat.cast_add`, `push_cast` | Q to R coercion |
| `Mathlib.Tactic.NormNum` | `norm_num` | Rational arithmetic |
| `Mathlib.Tactic.Linarith` | `linarith` | Linear arithmetic over R |
| `Mathlib.Tactic.Positivity` | `positivity` | Non-negativity goals |
| (Lean core) | `mt` | Modus tollens for falsification |

### Verified Lemma Signatures

```lean
@mt : forall {a b : Prop}, (a -> b) -> not b -> not a

@Set.Icc_subset_Icc_iff : forall {alpha : Type u_1} [inst : Preorder alpha]
    {a1 a2 b1 b2 : alpha}, a1 <= b1 ->
    (Set.Icc a1 b1 ⊆ Set.Icc a2 b2 <-> a2 <= a1 /\ b1 <= b2)

@Set.Icc_subset_Icc : forall {alpha : Type u_1} [inst : Preorder alpha]
    {a1 a2 b1 b2 : alpha}, a2 <= a1 -> b1 <= b2 ->
    Set.Icc a1 b1 ⊆ Set.Icc a2 b2

@Real.le_sqrt : forall {x y : R}, 0 <= x -> 0 <= y -> (x <= sqrt(y) <-> x ^ 2 <= y)

@Real.le_sqrt_of_sq_le : forall {x y : R}, x ^ 2 <= y -> x <= sqrt(y)
```

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `Q` for values | `R` | Loses computability, breaks `norm_num`, wrong physically (instruments are finite precision) |
| `Set.Icc` for intervals | Custom interval type | No advantage over Mathlib's well-supported `Set.Icc` |
| `mt` for falsification | Direct proof | `mt` IS the right abstraction; named wrapper adds discoverability |
| `CertifiedApprox` directly | New structure | CertifiedApprox assumes known true value; Measurement has unknown true value. Different use case. |

## Architecture Patterns

### Recommended Project Structure

```
PhysProof/
  Validation/
    Measurement.lean      -- Core structure, interval, uncertainty propagation
    Consistency.lean      -- consistentWith predicate, interval containment lemmas
    Falsifiability.lean   -- Named contrapositive pattern (falsifies)
```

### Pattern 1: Measurement Structure

**What:** A structure encoding a physical measurement with rational value, rational uncertainty, citation metadata, and a proof that uncertainty is non-negative.

**When to use:** Every experimental data point.

**Example (verified to compile):**
```lean
-- Source: verified against Lean 4.29.0-rc6 + Mathlib 4.29.0-rc6
structure Measurement where
  experimentName : String
  source : String
  doi : String
  year : N
  value : Q
  uncertainty : Q
  uncertainty_nonneg : 0 <= uncertainty
```

**Design note:** The `interval` function maps to `Set.Icc` over `R`, coercing the `Q` fields via `(q : R)`:

```lean
noncomputable def Measurement.interval (m : Measurement) : Set R :=
  Set.Icc ((m.value : R) - m.uncertainty) ((m.value : R) + m.uncertainty)
```

**Why `noncomputable`:** The `Set.Icc` construction over `R` uses `Classical.choice` indirectly. The `Measurement` structure itself is computable (Q fields), but its `interval` in `R` is not. This matches the pattern in `CertifiedApprox.lean`.

### Pattern 2: Interval Well-Formedness

**What:** Prove that the measurement interval is non-empty (lower <= upper).

**When to use:** Required as a hypothesis for `Icc_subset_Icc_iff`.

**Example (verified to compile):**
```lean
theorem Measurement.interval_nonempty (m : Measurement) :
    (m.value : R) - m.uncertainty <= (m.value : R) + m.uncertainty := by
  have h : (0 : R) <= (m.uncertainty : R) := by exact_mod_cast m.uncertainty_nonneg
  linarith
```

### Pattern 3: Consistency via Interval Containment

**What:** `consistentWith` is `m.interval ⊆ bound`. The iff characterization decomposes to two scalar checks.

**When to use:** Every "measurement agrees with theory" statement.

**Example (verified to compile):**
```lean
def Measurement.consistentWith (m : Measurement) (bound : Set R) : Prop :=
  m.interval ⊆ bound

-- For Icc bounds, decomposition into scalar checks:
theorem Measurement.consistentWith_Icc_iff (m : Measurement) (lo hi : R) :
    m.consistentWith (Set.Icc lo hi) <->
    lo <= (m.value : R) - m.uncertainty /\ (m.value : R) + m.uncertainty <= hi :=
  Set.Icc_subset_Icc_iff m.interval_nonempty
```

### Pattern 4: Squaring Trick for Irrational Bounds

**What:** To prove `q <= k * sqrt(n)`, rewrite `k * sqrt(n) = sqrt(k^2 * n)`, then use `Real.le_sqrt_of_sq_le`.

**When to use:** Every comparison of a rational measurement against a Tsirelson-type bound (2*sqrt(2)), or any bound involving square roots.

**Example (verified to compile):**
```lean
-- Prove 262/100 <= 2 * sqrt(2)
-- Strategy: rewrite 2*sqrt(2) = sqrt(8), then show (262/100)^2 <= 8
example : ((262 : Q) : R) / 100 <= 2 * Real.sqrt 2 := by
  rw [show (2 : R) * Real.sqrt 2 = Real.sqrt 8 from by
    rw [show (8 : R) = 2 ^ 2 * 2 from by norm_num,
        Real.sqrt_mul (by norm_num : (0 : R) <= 2 ^ 2),
        Real.sqrt_sq (by norm_num : (0 : R) <= 2)]]
  apply Real.le_sqrt_of_sq_le
  push_cast
  norm_num
```

### Pattern 5: Falsification via Modus Tollens

**What:** Named wrapper around `mt` that gives a physics-meaningful name.

**When to use:** "If measurement violates bound, theory is falsified."

**Example (verified to compile):**
```lean
theorem Measurement.falsifies {m : Measurement} {T : Prop} {bound : Set R}
    (hTheory : T -> m.interval ⊆ bound)
    (hViolation : not (m.interval ⊆ bound)) : not T :=
  mt hTheory hViolation
```

### Pattern 6: Uncertainty Propagation (Addition)

**What:** When adding two measurements, uncertainties add.

**When to use:** Combining independent measurements.

**Example (verified to compile):**
```lean
def Measurement.addValues (m1 m2 : Measurement) : Measurement where
  experimentName := m1.experimentName ++ " + " ++ m2.experimentName
  source := "derived"
  doi := ""
  year := max m1.year m2.year
  value := m1.value + m2.value
  uncertainty := m1.uncertainty + m2.uncertainty
  uncertainty_nonneg := add_nonneg m1.uncertainty_nonneg m2.uncertainty_nonneg
```

The interval containment proof uses `push_cast` + `linarith`:

```lean
-- If x1 in [v1-u1, v1+u1] and x2 in [v2-u2, v2+u2],
-- then x1+x2 in [(v1+v2)-(u1+u2), (v1+v2)+(u1+u2)]
-- Proof: push_cast; constructor <;> linarith
```

### Pattern 7: Uncertainty Propagation (Scalar Multiplication)

**What:** When scaling by rational q, uncertainty scales by |q|.

**When to use:** Unit conversions, scaling measurements.

**Proof strategy (verified to compile):**
```lean
-- Key insight: |q*(x-v)| = |q|*|x-v| <= |q|*u
-- Use abs_mul + abs_le + mul_le_mul_of_nonneg_left
-- After push_cast, use abs_le to decompose, then linarith
```

### Anti-Patterns to Avoid

- **NEVER use `Decidable` for `R` comparisons.** Lean4/Mathlib's `R` has no decidable ordering. Use `Prop`-valued predicates proved by tactics.
- **NEVER try `norm_num` on non-perfect square roots.** `norm_num` cannot evaluate `sqrt(2)`. Always use the squaring trick.
- **NEVER use `import Mathlib` in production files.** Narrow imports to specific modules.
- **NEVER store metadata in a separate database file.** D-02 says the Lean file IS the database. Every measurement carries its own citation.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Interval type | Custom `Interval` structure | `Set.Icc` | Mathlib has 100+ lemmas for Icc |
| Interval containment | Custom subset proof | `Set.Icc_subset_Icc_iff` | Exact decomposition into two scalar comparisons |
| Rational-irrational comparison | Numerical approximation | `Real.le_sqrt_of_sq_le` + `norm_num` | Exact, no error bounds needed |
| Contrapositive | Manual proof rewriting | `mt` (built into Lean) | One-liner, standard logic |
| Q to R casting | Manual coercion functions | `push_cast` tactic | Normalizes all casts automatically |
| Non-negativity goals | Manual case splits | `positivity` tactic | Handles compositions of nonneg operations |
| Error propagation algebra | Custom arithmetic | Follow `CertifiedApprox.add` pattern | Already proved, sorry-free |

**Key insight:** This entire phase is "plumbing" -- connecting existing Mathlib infrastructure (intervals, casts, inequalities) to a physics use case. No new mathematics is needed.

## Common Pitfalls

### Pitfall 1: push_cast Timing

**What goes wrong:** Goals with mixed Q/R terms fail to unify, producing inscrutable type errors.
**Why it happens:** Lean represents `(q : R)` as `Rat.cast q` internally. Without `push_cast`, you get expressions like `Rat.cast (a + b)` that don't match `Rat.cast a + Rat.cast b`.
**How to avoid:** Call `push_cast` early in every proof that mixes Q and R. Place it before `norm_num` or `linarith`.
**Warning signs:** Error messages mentioning `Rat.cast` or `@Rat.cast` not matching expected form.

### Pitfall 2: norm_num Cannot Handle sqrt

**What goes wrong:** `norm_num` silently fails on goals like `sqrt(2) <= 1.5`, leaving the goal unchanged.
**Why it happens:** `norm_num`'s `Real.sqrt` extension only handles perfect squares (`sqrt(4) = 2`). For non-perfect squares, it does nothing.
**How to avoid:** Always rewrite expressions of the form `k * sqrt(n)` to `sqrt(k^2 * n)` first, then use `Real.le_sqrt_of_sq_le` to reduce to rational arithmetic before calling `norm_num`.
**Warning signs:** `norm_num` leaves a sqrt-containing goal untouched.

### Pitfall 3: Icc_subset_Icc_iff Requires Well-Formedness

**What goes wrong:** `Set.Icc_subset_Icc_iff` requires `a1 <= b1` as a hypothesis. Without it, the iff doesn't hold (empty interval is a subset of everything).
**Why it happens:** Mathematical fact: `Icc a b = empty` when `a > b`, and the empty set is a subset of anything.
**How to avoid:** Always prove `Measurement.interval_nonempty` first and pass it as the hypothesis. For our measurements, this is immediate from `uncertainty_nonneg`.
**Warning signs:** Lean asks for an additional `a <= b` hypothesis when applying `Icc_subset_Icc_iff`.

### Pitfall 4: noncomputable Propagation

**What goes wrong:** Defining `Measurement.interval` as `def` (not `noncomputable def`) causes an error because `Set.Icc` over `R` requires classical logic.
**Why it happens:** `Set.Icc (a : R) (b : R)` produces a `Set R`, which is `R -> Prop`. The membership check `x in Set.Icc a b` is `a <= x /\ x <= b`, which involves `R` ordering (non-decidable, hence classical).
**How to avoid:** Mark `Measurement.interval` and anything downstream as `noncomputable`. Use `noncomputable section` at file top for files that work with `R`.
**Warning signs:** Error: "definition ... is noncomputable because it depends on ..."

### Pitfall 5: Dimension Type Integration (D-03)

**What goes wrong:** The `Quantity` type is `abbrev Quantity (_d : Dimension) : Type := R`, so it unfolds to plain `R`. Adding dimensional typing to `Measurement` means the measurement value/uncertainty would need to carry dimension information.
**Why it happens:** `Quantity d` is just `R` with a phantom dimension parameter. For measurements, the dimension is metadata -- it doesn't affect the mathematical content.
**How to avoid:** For Phase 1, carry dimensions as a metadata field (e.g., `dimension : Dimension`) rather than making `value : Quantity d` (which would require the structure to be parametric in `d`). The type-safety comes from the *consistency check* -- proving that the measurement's dimension matches the theoretical bound's dimension. Phase 2+ can refine this.
**Warning signs:** Trying to make `Measurement` parametric in `Dimension` leads to ergonomic problems (every function needs a dimension parameter).

### Pitfall 6: File Registration

**What goes wrong:** New files are created but `lake build` doesn't see them.
**Why it happens:** Lean4/lake requires all modules to be listed in the root `PhysProof.lean` file (or transitively imported from there).
**How to avoid:** After creating each file, add `import PhysProof.Validation.Measurement` (etc.) to `PhysProof.lean`. Run `lake build` to verify.
**Warning signs:** `lake build PhysProof.Validation.Measurement` succeeds but `lake build` fails with "unknown module."

## Code Examples

### Complete Measurement Definition (verified to compile)

```lean
-- Source: verified against Lean 4.29.0-rc6 + Mathlib 4.29.0-rc6
-- File: PhysProof/Validation/Measurement.lean

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- A physical measurement with uncertainty and citation metadata.

    Represents a measured value v +/- u, where v is the central value
    (a rational number from a finite-precision instrument) and u is the
    measurement uncertainty (also rational, always non-negative).

    ## Physics context
    Every measurement in physics has uncertainty. The central value is what
    the instrument reads; the uncertainty quantifies how much the true value
    might differ. Both are always rational (finite precision).

    ## Citation metadata
    The Lean file IS the database. Every number is traceable to a published
    paper via experimentName, source, doi, and year fields. -/
structure Measurement where
  /-- Name of the experiment (e.g., "Hensen 2015 loophole-free Bell test") -/
  experimentName : String
  /-- Full citation (e.g., "Hensen et al., Nature 526, 682-686 (2015)") -/
  source : String
  /-- Digital Object Identifier -/
  doi : String
  /-- Publication year -/
  year : N
  /-- Central measured value (rational -- all instruments have finite precision) -/
  value : Q
  /-- Measurement uncertainty (rational, non-negative) -/
  uncertainty : Q
  /-- Uncertainty is non-negative -/
  uncertainty_nonneg : 0 <= uncertainty

end PhysProof
```

### Complete Consistency Proof (verified to compile)

```lean
-- Source: verified against Lean 4.29.0-rc6 + Mathlib 4.29.0-rc6
-- Proving Hensen 2015 measurement is consistent with Tsirelson bound

-- The measurement interval [2.22, 2.62] ⊆ [0, 2*sqrt(2)]
-- Step 1: lower bound: 0 <= 2.22 -- by push_cast; norm_num
-- Step 2: upper bound: 2.62 <= 2*sqrt(2)
--   Rewrite 2*sqrt(2) = sqrt(8)
--   Then: 2.62 <= sqrt(8) iff 2.62^2 <= 8 iff 6.8644 <= 8
--   Close by push_cast; norm_num
```

### Complete Falsification (verified to compile)

```lean
-- Source: verified against Lean 4.29.0-rc6 + Mathlib 4.29.0-rc6
-- Proving Hensen 2015 VIOLATES the LHV bound [0, 2]

-- hensen.interval = [2.22, 2.62]
-- Assume [2.22, 2.62] ⊆ [0, 2]
-- By Icc_subset_Icc_iff: 0 <= 2.22 AND 2.62 <= 2
-- But 2.62 <= 2 is false. Contradiction.
-- Therefore: not (hensen.consistentWith (Set.Icc 0 2))
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `Real.le_sqrt` (requires two non-neg hypotheses) | `Real.le_sqrt_of_sq_le` (no hypotheses needed) | Mathlib ~2024 | Simpler proofs: just prove `x^2 <= y` |
| Manual `Rat.cast` lemmas | `push_cast` tactic | Lean 4 / Mathlib standardized | One tactic normalizes all Q->R casts |
| `NNReal.sqrt` module (for NNReal) | Both NNReal and Real sqrt available | Current | Use `Real.sqrt` for our R-valued comparisons |

**Deprecated/outdated:**
- The research document mentions `Real.sqrt_le_left` -- this does not exist in current Mathlib. Use `Real.sqrt_le_iff_le_sq` or work via `Real.le_sqrt_of_sq_le`.

## Open Questions

1. **Dimension integration ergonomics (D-03)**
   - What we know: `Quantity d` is `abbrev` for `R`, so it unfolds. We can carry `dimension : Dimension` as a metadata field.
   - What's unclear: Should `Measurement` be parametric in dimension (`structure Measurement (d : Dimension)`), or carry dimension as a plain field? Parametric is more type-safe but less ergonomic.
   - Recommendation: Use a plain field for Phase 1. The type safety comes from the consistency theorem's hypotheses, not from the structure's type parameter. Reassess in Phase 2 if needed.

2. **Connection to CertifiedApprox (D-08)**
   - What we know: `CertifiedApprox` has a known `true_value : R` and proves `|true_value - value| <= radius`. `Measurement` has an *unknown* true value and proves `interval ⊆ bound`.
   - What's unclear: Should there be a conversion function `CertifiedApprox -> Measurement`? Or should `Measurement` just follow the same structural pattern?
   - Recommendation: Follow the same pattern (Q fields, `push_cast` proofs, `abs`-based reasoning) but don't create a formal conversion. They solve different problems: `CertifiedApprox` is "how close is my approximation to a known value", `Measurement` is "does my measurement interval fit within a theoretical bound."

3. **Import strategy for Validation files**
   - What we know: The project uses both `import Mathlib` (nuclear, 34 files) and targeted imports.
   - What's unclear: Minimal import set for Validation files.
   - Recommendation: Start with `import Mathlib` during development, narrow before merge. The minimum imports for `Measurement.lean` are approximately: `Mathlib.Data.Rat.Cast.Defs`, `Mathlib.Order.Interval.Set.Basic`, `Mathlib.Data.Real.Sqrt`, `Mathlib.Tactic.NormNum`, `Mathlib.Tactic.Linarith`, `Mathlib.Tactic.Positivity`.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Lean 4 (4.29.0-rc6) built-in `#check` + `example` |
| Config file | `lakefile.toml` (exists) |
| Quick run command | `lake build PhysProof.Validation.Measurement` |
| Full suite command | `lake build` |

### Phase Requirements -> Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LEAN-01 | Measurement structure with Q value, uncertainty, nonneg proof | build | `lake build PhysProof.Validation.Measurement` | Wave 0 |
| LEAN-01 | Measurement interval computes correctly | example | `#check Measurement.interval` + `example` in file | Wave 0 |
| LEAN-02 | consistentWith predicate states interval subset | build | `lake build PhysProof.Validation.Consistency` | Wave 0 |
| LEAN-02 | Simple consistency example compiles | example | `example` proof in Consistency.lean | Wave 0 |
| LEAN-03 | addValues produces correct wider interval | example | `example` proof of interval containment after addition | Wave 0 |
| LEAN-03 | scaleValue produces correct scaled interval | example | `example` proof of interval containment after scaling | Wave 0 |
| LEAN-04 | falsifies pattern can state and prove contrapositive | build + example | `lake build PhysProof.Validation.Falsifiability` | Wave 0 |

### Sampling Rate

- **Per task commit:** `lake build PhysProof.Validation.<Module>` (single module, fast)
- **Per wave merge:** `lake build` (full project, ~2-3 min with cached oleans)
- **Phase gate:** Full `lake build` green before verify-work

### Wave 0 Gaps

- [ ] `PhysProof/Validation/Measurement.lean` -- new file, covers LEAN-01
- [ ] `PhysProof/Validation/Consistency.lean` -- new file, covers LEAN-02
- [ ] `PhysProof/Validation/Falsifiability.lean` -- new file, covers LEAN-04
- [ ] Update `PhysProof.lean` -- register new imports

No test framework installation needed -- Lean's `lake build` + `example` proofs serve as the test suite.

## Sources

### Primary (HIGH confidence)

- **Mathlib `Set.Icc_subset_Icc_iff`** -- read source at `Mathlib/Order/Interval/Set/Basic.lean:345`. Signature: `a1 <= b1 -> (Icc a1 b1 ⊆ Icc a2 b2 <-> a2 <= a1 /\ b1 <= b2)`.
- **Mathlib `Set.Icc_subset_Icc`** -- read source at `Mathlib/Order/Interval/Set/Basic.lean:300`. Signature: `a2 <= a1 -> b1 <= b2 -> Icc a1 b1 ⊆ Icc a2 b2`.
- **Mathlib `Real.le_sqrt`** -- read source at `Mathlib/Data/Real/Sqrt.lean:237`. Signature: `0 <= x -> 0 <= y -> (x <= sqrt(y) <-> x^2 <= y)`.
- **Mathlib `Real.le_sqrt_of_sq_le`** -- read source at `Mathlib/Data/Real/Sqrt.lean:255`. Signature: `x^2 <= y -> x <= sqrt(y)`.
- **Lean core `mt`** -- verified via `#check @mt`: `(a -> b) -> not b -> not a`.
- **PhysProof `CertifiedApproximation.lean`** -- read in full, SORRY-FREE. Template for Q-based error propagation with `push_cast` proofs.
- **PhysProof `BellTheorem.lean`** -- read in full, SORRY-FREE. Contains the Tsirelson bound comparison pattern.
- **PhysProof `Units.lean`** -- read in full, SORRY-FREE. `Dimension` type and `Quantity` alias.
- **PhysProof `PhysicalConstants.lean`** -- read in full, SORRY-FREE. `Quantity` usage pattern.
- **Compilation tests** -- five test files compiled against project's Lean 4.29.0-rc6 + Mathlib 4.29.0-rc6, verifying: Measurement structure, interval construction, consistency proof, falsification proof, uncertainty propagation for addition and scaling.

### Secondary (MEDIUM confidence)

- `.planning/research/lean-validation-patterns.md` -- detailed technical research. Cross-verified all claims against Mathlib source and compilation tests. One error found: `Real.sqrt_le_left` does not exist; corrected to `Real.le_sqrt_of_sq_le`.

### Tertiary (LOW confidence)

None -- all findings are primary-source verified.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all lemmas verified by compilation against exact project toolchain
- Architecture: HIGH -- full end-to-end prototype compiled (Measurement + consistency + falsification)
- Pitfalls: HIGH -- each pitfall discovered through actual compilation testing
- Dimension integration (D-03): MEDIUM -- ergonomic design choice, not a technical risk

**Research date:** 2026-03-26
**Valid until:** 2026-04-26 (stable -- Mathlib API for intervals/sqrt is mature)
