# Phase 4: TestablePrediction Generalization - Research

**Researched:** 2026-03-27
**Domain:** Lean4 typeclass design for abstracting theory-vs-experiment validation pattern
**Confidence:** HIGH

## Summary

This phase extracts a `TestablePrediction` typeclass from the concrete patterns already implemented in BellTest.lean, BekensteinTest.lean, and SpectralTest.lean. The code is already written and working -- this is pure abstraction, not new functionality.

The three existing test files share a common structure: each pairs a `Measurement` (or set of measurements) with a theoretical bound (`Set R`), proves consistency (`m.interval subset bound`), and provides a falsification chain (`mt`). The typeclass captures these two fields (`theoreticalBound`, `measurement`) and derives `isConsistent` and `falsify` generically.

**Critical finding:** BekensteinTest.lean does NOT use `consistentWith` at all. It proves algebraic saturation equalities (`bekenstein_saturation : bekensteinBound (2*M) M = 4*pi*M^2`) rather than interval containment. The typeclass design must still accommodate this file, but the natural `TestablePrediction` instance for BekensteinTest will express consistency differently than Bell/Spectral. See the Architecture Patterns section for the recommended approach.

**Primary recommendation:** Define a minimal `class TestablePrediction` with two fields (`theoreticalBound : Set R` and `measurement : Measurement`), derive `isConsistent` as a def (not a field), prove one generic `falsify` theorem via `mt`, and add instances in the existing three test files. Total new code: approximately 40-60 lines in TestablePrediction.lean plus 15-25 lines per instance file.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** `class TestablePrediction` with minimal fields: `theoreticalBound : Set R` and `measurement : Measurement`. Consistency is derived: `def isConsistent [tp : TestablePrediction] : Prop := tp.measurement.consistentWith tp.theoreticalBound`.
- **D-02:** Keep the typeclass minimal -- don't add `experimentName` or citation fields (those are already in `Measurement`).
- **D-03:** Instances go in the existing test files (BellTest.lean, BekensteinTest.lean, SpectralTest.lean), not in a separate file. This keeps data near its typeclass instantiation.
- **D-04:** One `theorem TestablePrediction.falsify` proved once using `mt`, works for all instances. Pattern: `(T -> isConsistent) -> not isConsistent -> not T`.
- **D-05:** New file `PhysProof/Validation/TestablePrediction.lean` defines the typeclass and generic theorems. Test files import it and provide instances.

### Claude's Discretion
- Whether `TestablePrediction` uses `outParam` for bound type
- Whether to add `theoreticalBound_nonempty` as a field or derive it
- Internal naming conventions
- `@dashboard` YAML metadata
- Whether to add convenience lemmas beyond `falsify`

### Deferred Ideas (OUT OF SCOPE)
None
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| LEAN-10 | `TestablePrediction` typeclass for reusable theory-vs-experiment pattern | All three existing test files analyzed; common pattern extracted; typeclass design validated against Lean4 conventions; generic `falsify` theorem is trivially `mt`; instances shown to be mechanical |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Lean4 | v4.29.0-rc6 | Proof assistant | Project toolchain |
| Mathlib | v4.29.0-rc6 | Mathematical library | Project dependency |

### Supporting
No additional libraries needed. This phase uses only existing project infrastructure.

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Typeclass | Structure + explicit params | Typeclass enables generic theorems; structure would require passing instance manually everywhere |
| `Set R` bound | `lo hi : R` pair | `Set R` is more general (handles non-interval bounds), matches existing `consistentWith` signature |

## Architecture Patterns

### Recommended Project Structure
```
PhysProof/Validation/
  Measurement.lean           # (existing) Core structure
  Consistency.lean           # (existing) consistentWith predicate
  Falsifiability.lean        # (existing) falsifies pattern
  TestablePrediction.lean    # (NEW) Typeclass + generic theorems
  BellTest.lean              # (existing, ADD instance)
  BekensteinTest.lean        # (existing, ADD instance)
  SpectralTest.lean          # (existing, ADD instance)
```

### Pattern 1: TestablePrediction Typeclass Definition

**What:** A minimal typeclass pairing a measurement with a theoretical bound.

**When to use:** Any situation where experimental data is compared against a formally proved bound.

**Design:**
```lean
/-- A testable prediction pairs a measurement with a theoretical bound.
    Consistency and falsification are derived, not fields. -/
class TestablePrediction (alpha : Type*) where
  /-- The theoretical bound on the observable quantity -/
  theoreticalBound : Set R
  /-- The experimental measurement to compare against the bound -/
  measurement : Measurement
```

**Key design decisions:**

1. **Type parameter `alpha`:** The typeclass is parameterized by a phantom type that identifies the experiment/prediction. This is standard Lean4 practice for typeclasses that don't depend on the type's values -- the type serves as a label. Each experiment defines a unit type (or reuses an existing type) as its identifier.

2. **No `outParam`:** Since both fields return concrete types (`Set R` and `Measurement`), there is no type to infer. `outParam` is not needed and would not help.

3. **`theoreticalBound_nonempty` -- derive, don't add as a field:** The bound being nonempty is only needed when proving consistency via `Icc_subset_Icc_iff`. Since `Measurement.interval_nonempty` already exists and `Icc_subset_Icc` does not require nonemptiness of the target, adding it as a field would be unnecessary boilerplate. If a specific proof needs it, the instance can provide it as a separate lemma.

4. **Consistency as a derived def, not a field:**
```lean
noncomputable def TestablePrediction.isConsistent [inst : TestablePrediction alpha] : Prop :=
  inst.measurement.consistentWith inst.theoreticalBound
```

This follows D-01 exactly. It reuses `Measurement.consistentWith` (which is `m.interval subset bound`).

### Pattern 2: Generic Falsification Theorem

**What:** A single theorem that works for all `TestablePrediction` instances.

**When to use:** Whenever a measurement violates its theoretical bound.

**Design:**
```lean
theorem TestablePrediction.falsify [inst : TestablePrediction alpha]
    {T : Prop}
    (hTheory : T -> TestablePrediction.isConsistent (alpha := alpha))
    (hViolation : not (TestablePrediction.isConsistent (alpha := alpha))) :
    not T :=
  mt hTheory hViolation
```

This is literally `mt` with a physics-meaningful name. The proof is one line. The key is that it works generically -- you never need to write a falsification theorem per-experiment again.

### Pattern 3: BellTest Instance

**What:** Instantiate `TestablePrediction` for each Bell test experiment.

**Approach:** Each experiment gets its own phantom type and instance. Since D-01 specifies one `measurement` field (singular), and BellTest has 4 experiments, we need either (a) 4 instances with 4 phantom types, or (b) one "primary" instance.

**Recommended: One instance per experiment, using inductive phantom types:**
```lean
-- In BellTest.lean, after existing code:
inductive HensenBellTest
instance : TestablePrediction HensenBellTest where
  theoreticalBound := Set.Icc 0 (2 * Real.sqrt 2)  -- QM Tsirelson bound
  measurement := hensen2015

inductive AspectBellTest
instance : TestablePrediction AspectBellTest where
  theoreticalBound := Set.Icc 0 (2 * Real.sqrt 2)
  measurement := aspect1982
```

The empty inductive type is the lightest possible phantom type -- it adds zero runtime cost and clearly labels the instance.

### Pattern 4: BekensteinTest Instance

**Critical nuance:** BekensteinTest does not use `consistentWith`. Its pattern is algebraic equality (saturation), not interval containment. The `TestablePrediction` instance will need to express the bound in a way that `consistentWith` makes sense.

**Approach:** For Bekenstein, the "prediction" is that the entropy of a black hole with mass M lies in the interval determined by the Bekenstein bound. We can define a measurement-compatible bound:

```lean
-- The Bekenstein prediction for Sgr A*: entropy lies in the saturation region
-- Since the measurement IS the mass, and the bound IS the entropy formula,
-- the "consistency" statement is that the mass measurement lies in a physically
-- reasonable range (positive mass).
inductive SgrABekensteinTest
instance : TestablePrediction SgrABekensteinTest where
  theoreticalBound := Set.Ioi 0  -- positive mass region, or a specific interval
  measurement := sgrA_mass
```

However, this is somewhat forced. The more natural BekensteinTest pattern is algebraic equality, not interval containment. The planner should decide whether to (a) create a natural-but-slightly-awkward `TestablePrediction` instance using a mass interval, or (b) acknowledge that BekensteinTest's pattern is algebraic saturation and use a wider mass-positive interval as the bound.

**Recommendation:** Use the mass measurement with a "physically reasonable mass" interval as the bound (e.g., `Set.Icc 0 1000` in units of 10^6 solar masses for Sgr A*). This is honest: the measurement IS consistent with the bound (the mass is positive and finite), and the saturation theorem is a separate, stronger result. The `TestablePrediction` instance captures the weaker statement, while the existing saturation theorems capture the algebraic content.

### Pattern 5: SpectralTest Instance

**Approach:** Straightforward -- the hydrogen 1S-2S measurement with the Rydberg prediction interval:

```lean
inductive Hydrogen1S2STest
instance : TestablePrediction Hydrogen1S2STest where
  theoreticalBound := Set.Icc 2465000000000000 2468000000000000
  measurement := hydrogen_1s_2s
```

This directly matches the existing `hydrogen_1s_2s_consistent_with_rydberg` theorem.

### Anti-Patterns to Avoid

- **Over-engineering the typeclass:** Adding fields for `consistency_proof`, `experiment_name`, or `physical_interpretation` would bloat the typeclass without adding typecheck value. Keep it minimal per D-02.
- **Using `Inhabited` instead of phantom types:** `Inhabited` adds a default instance, which is misleading for a label type. Empty inductives are cleaner.
- **Making `isConsistent` a field instead of a def:** This would force each instance to prove consistency at instantiation time, which is wrong -- you want to be able to instantiate a prediction and then separately prove (or disprove) consistency.
- **Putting instances in a separate file:** D-03 explicitly says instances go in the existing test files. This keeps data near its instantiation.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Falsification logic | Custom proof per experiment | `TestablePrediction.falsify` (generic `mt`) | One proof serves all instances |
| Consistency check | Custom subset proof per experiment | `Measurement.consistentWith` + `consistentWith_Icc_iff` | Already exists and works |
| Measurement intervals | Manual `Set.Icc` construction | `Measurement.interval` | Already handles cast from Q to R |

**Key insight:** This entire phase is about NOT hand-rolling. The three test files already have the pattern duplicated -- the typeclass is the de-duplication.

## Common Pitfalls

### Pitfall 1: Import Ordering
**What goes wrong:** TestablePrediction.lean must be imported by all three test files, but the test files currently import only Falsifiability.lean (and BellTest additionally imports BellTheorem.lean). Adding a new import could create unexpected transitive import chains.
**Why it happens:** Lean4 import resolution is sensitive to order and transitivity.
**How to avoid:** TestablePrediction.lean should import only Consistency.lean (which transitively imports Measurement.lean). It does NOT need Falsifiability.lean since `falsify` uses `mt` directly, not `Measurement.falsifies`. Each test file adds `import PhysProof.Validation.TestablePrediction` alongside its existing imports.
**Warning signs:** Build errors mentioning "unknown identifier `TestablePrediction`" in test files.

### Pitfall 2: Phantom Type Universe Issues
**What goes wrong:** Empty inductive types live in `Prop` by default in Lean4, but typeclass parameters expect `Type*`.
**Why it happens:** Lean4 infers the universe of an inductive from its constructors. An empty inductive or one with no data constructors may be placed in `Prop`.
**How to avoid:** Declare phantom types as `inductive FooTest : Type where` or add a dummy constructor `| mk` to force `Type`. Alternatively, use `structure FooTest` (structures default to `Type`).
**Warning signs:** Universe mismatch errors at instance declaration.

### Pitfall 3: noncomputable Propagation
**What goes wrong:** `isConsistent` is `noncomputable` (because `consistentWith` is `noncomputable`), and any def that uses it inherits `noncomputable`.
**Why it happens:** `Measurement.consistentWith` involves `Set.Icc` over R, which uses classical logic.
**How to avoid:** Mark `isConsistent` as `noncomputable` explicitly. Since all proofs about consistency are `Prop`-valued, the `noncomputable` marker does not affect proof terms -- only definitions.
**Warning signs:** "declaration depends on 'sorryAx'" errors if noncomputable is missing.

### Pitfall 4: Typeclass Instance Resolution Ambiguity
**What goes wrong:** If two experiments share the same phantom type, Lean cannot resolve which instance to use.
**Why it happens:** Typeclass resolution is by type, not by value. Two instances for the same type are ambiguous.
**How to avoid:** Each experiment MUST have a unique phantom type. Never reuse a phantom type for two different measurements.
**Warning signs:** "typeclass instance problem is stuck" or "maximum class instance resolution depth reached."

### Pitfall 5: BekensteinTest Mismatch
**What goes wrong:** Trying to prove `TestablePrediction.isConsistent` for a Bekenstein instance where the theoretical bound is an interval the mass "should" lie in, but the existing theorems prove algebraic saturation (equality), not interval containment.
**Why it happens:** BekensteinTest's mathematical pattern is fundamentally different from Bell/Spectral.
**How to avoid:** Choose the Bekenstein bound interval to match what the existing mass measurements actually satisfy. Use `Measurement.consistentWith_Icc` with appropriate bounds. The saturation theorem is a separate, stronger result -- the `TestablePrediction` captures only the interval containment aspect.
**Warning signs:** Getting stuck trying to connect `bekenstein_saturation` to `consistentWith`.

## Code Examples

### Example 1: Complete TestablePrediction.lean File

```lean
import PhysProof.Validation.Consistency

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- A testable prediction pairs an experimental measurement with a theoretical bound.

    ## Physics context
    Every scientific theory makes predictions about observable quantities. A
    testable prediction encodes: (1) the theoretical bound on the quantity,
    and (2) the experimental measurement of that quantity. Consistency and
    falsification are derived from these two pieces of data.

    ## Usage
    Define an empty type to label each experiment, then provide an instance:
    ```
    inductive MyExperiment
    instance : TestablePrediction MyExperiment where
      theoreticalBound := Set.Icc 0 (2 * Real.sqrt 2)
      measurement := myMeasurement
    ``` -/
class TestablePrediction (alpha : Type*) where
  /-- The theoretical bound on the observable quantity (as a set of reals) -/
  theoreticalBound : Set R
  /-- The experimental measurement to compare against the bound -/
  measurement : Measurement

/-- A testable prediction is consistent if the measurement interval lies
    entirely within the theoretical bound. -/
noncomputable def TestablePrediction.isConsistent
    [inst : TestablePrediction alpha] : Prop :=
  inst.measurement.consistentWith inst.theoreticalBound

/-- Generic falsification: if a theory T implies consistency of a testable
    prediction, but the prediction is NOT consistent, then T is false.

    This is modus tollens (mt) with a physics-meaningful name. It works
    for ALL TestablePrediction instances -- you never need to write a
    per-experiment falsification theorem again. -/
theorem TestablePrediction.falsify [inst : TestablePrediction alpha]
    {T : Prop}
    (hTheory : T -> TestablePrediction.isConsistent (alpha := alpha))
    (hViolation : not (TestablePrediction.isConsistent (alpha := alpha))) :
    not T :=
  mt hTheory hViolation

end PhysProof
```

### Example 2: BellTest Instance (addition to existing file)

```lean
-- At the end of BellTest.lean, after existing code:

/-! ## TestablePrediction instances -/

/-- Phantom type identifying the Hensen 2015 Bell test experiment. -/
inductive HensenBellTest : Type

/-- The Hensen 2015 loophole-free Bell test is a testable prediction:
    the measurement S = 2.42 +/- 0.20 is compared against the QM
    Tsirelson bound [0, 2*sqrt(2)]. -/
noncomputable instance : TestablePrediction HensenBellTest where
  theoreticalBound := Set.Icc 0 (2 * Real.sqrt 2)
  measurement := hensen2015

/-- The Hensen Bell test prediction is consistent with quantum mechanics. -/
theorem hensenBellTest_consistent :
    TestablePrediction.isConsistent (alpha := HensenBellTest) :=
  hensen_consistent_with_qm
```

### Example 3: Generic Falsification Usage

```lean
-- Using the generic falsify theorem with an LHV Bell test instance:

/-- Phantom type for testing Hensen data against LHV bound. -/
inductive HensenLHVTest : Type

/-- Hensen data against the classical LHV bound [0, 2]. -/
noncomputable instance : TestablePrediction HensenLHVTest where
  theoreticalBound := Set.Icc 0 2
  measurement := hensen2015

/-- LHV theories are falsified by Hensen 2015 via the generic pattern. -/
theorem lhv_falsified_generic (T : Prop)
    (hT : T -> TestablePrediction.isConsistent (alpha := HensenLHVTest)) :
    not T :=
  TestablePrediction.falsify hT hensen_violates_lhv
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Per-experiment falsification theorems | Generic `TestablePrediction.falsify` | This phase | Eliminates boilerplate, ensures uniform pattern |
| Ad-hoc bound + measurement pairing | Typeclass-based pairing | This phase | Enables generic reasoning across experiments |

**Deprecated/outdated:**
- None -- this is new infrastructure, not replacing deprecated patterns.

## Open Questions

1. **BekensteinTest instance design**
   - What we know: BekensteinTest uses algebraic saturation (equality), not interval containment. The `TestablePrediction` pattern requires a `Set R` bound.
   - What's unclear: What is the most meaningful `theoreticalBound` for the Bekenstein instance? Options: (a) `Set.Ioi 0` (positive mass), (b) a specific mass range like `Set.Icc 1 100` for Sgr A*, (c) skip BekensteinTest instance entirely since its pattern is fundamentally different.
   - Recommendation: Use option (b) -- a physically reasonable mass range. This gives a meaningful `isConsistent` that is provable from existing code, while the saturation theorem remains available as a stronger separate result. The planner should specify exact interval bounds.

2. **How many instances per test file?**
   - What we know: BellTest has 4 experiments, SpectralTest has 2 measurements, BekensteinTest has 2 black holes.
   - What's unclear: Does each experiment get its own instance, or just one "primary" instance per file?
   - Recommendation: Start with one instance per file (the most iconic experiment: Hensen for Bell, Sgr A* for Bekenstein, hydrogen 1S-2S for Spectral). Additional instances can be added later without any infrastructure changes.

3. **Root import update**
   - What we know: `PhysProof.lean` must import `PhysProof.Validation.TestablePrediction`.
   - What's unclear: Import ordering relative to other Validation files.
   - Recommendation: Place after `Falsifiability` import, before `BellTest` import. This matches the dependency chain.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Lean4 type checker (lake build) |
| Config file | lakefile.toml |
| Quick run command | `lake build PhysProof.Validation.TestablePrediction` |
| Full suite command | `lake build` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LEAN-10 | TestablePrediction typeclass exists and compiles | unit | `lake build PhysProof.Validation.TestablePrediction` | No -- Wave 0 |
| LEAN-10 | BellTest instantiates TestablePrediction | unit | `lake build PhysProof.Validation.BellTest` | Yes (modify) |
| LEAN-10 | BekensteinTest instantiates TestablePrediction | unit | `lake build PhysProof.Validation.BekensteinTest` | Yes (modify) |
| LEAN-10 | SpectralTest instantiates TestablePrediction | unit | `lake build PhysProof.Validation.SpectralTest` | Yes (modify) |
| LEAN-10 | Generic falsify works across instances | unit | `lake build PhysProof.Validation.BellTest` (includes usage of falsify) | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `lake build PhysProof.Validation.TestablePrediction` (fast single-file check)
- **Per wave merge:** `lake build` (full project build)
- **Phase gate:** Full `lake build` green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `PhysProof/Validation/TestablePrediction.lean` -- new file, covers LEAN-10 typeclass definition
- [ ] `#check TestablePrediction` statements in TestablePrediction.lean for type verification
- [ ] `#check TestablePrediction.falsify` to verify generic theorem signature

## Sources

### Primary (HIGH confidence)
- `PhysProof/Validation/BellTest.lean` -- read in full, 231 lines, sorry-free. Contains the concrete pattern to abstract: generic lemmas (`violates_lhv_of_lower_gt_two`, `consistent_qm_of_sq_le`), per-experiment theorems, falsification chain.
- `PhysProof/Validation/BekensteinTest.lean` -- read in full, 283 lines, sorry-free. Uses algebraic saturation pattern (not `consistentWith`). Critical difference from Bell/Spectral.
- `PhysProof/Validation/SpectralTest.lean` -- read in full, 302 lines, sorry-free. Uses `consistentWith` with `Set.Icc` for interval containment. Matches Bell pattern.
- `PhysProof/Validation/Measurement.lean` -- read in full, 293 lines, sorry-free. Defines `Measurement` structure with `interval`, `value_mem_interval`, uncertainty propagation.
- `PhysProof/Validation/Consistency.lean` -- read in full, 158 lines, sorry-free. Defines `consistentWith` as `m.interval subset bound`, provides `Icc_iff` decomposition.
- `PhysProof/Validation/Falsifiability.lean` -- read in full, 133 lines, sorry-free. Defines `falsifies` as `mt`. The `TestablePrediction.falsify` follows the same pattern.
- `.planning/research/lean-validation-patterns.md` -- earlier research confirming feasibility and recommending typeclass approach.

### Secondary (MEDIUM confidence)
- Lean4 typeclass documentation -- standard patterns for phantom-type-parameterized typeclasses verified against existing PhysProof typeclasses (`CompactSimpleLieGroup`, `CausalSet`, `NaturalUnits`).

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- no new dependencies, pure Lean4/Mathlib
- Architecture: HIGH -- pattern is clearly visible in existing code; typeclass design is straightforward Lean4
- Pitfalls: HIGH -- pitfalls identified from direct code analysis (especially BekensteinTest mismatch)

**Research date:** 2026-03-27
**Valid until:** 2026-04-27 (stable -- this is Lean4 typeclass design, not a moving target)
