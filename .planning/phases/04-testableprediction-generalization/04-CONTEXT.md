# Phase 4: TestablePrediction Generalization - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning
**Source:** Auto-mode (recommended defaults selected)

<domain>
## Phase Boundary

Create a `TestablePrediction` typeclass that abstracts the theory-vs-experiment pattern from BellTest and BekensteinTest into a reusable structure. Instantiate it for existing experiments. Prove a generic `falsify` theorem that works across all instances.

</domain>

<decisions>
## Implementation Decisions

### Typeclass Design
- **D-01:** `class TestablePrediction` with minimal fields: `theoreticalBound : Set ℝ` and `measurement : Measurement`. Consistency is derived: `def isConsistent [tp : TestablePrediction] : Prop := tp.measurement.consistentWith tp.theoreticalBound`.
- **D-02:** Keep the typeclass minimal — don't add `experimentName` or citation fields (those are already in `Measurement`).

### Instance Location
- **D-03:** Instances go in the existing test files (BellTest.lean, BekensteinTest.lean, SpectralTest.lean), not in a separate file. This keeps data near its typeclass instantiation.

### Generic Falsification
- **D-04:** One `theorem TestablePrediction.falsify` proved once using `mt`, works for all instances. Pattern: `(T → isConsistent) → ¬isConsistent → ¬T`.

### File Organization
- **D-05:** New file `PhysProof/Validation/TestablePrediction.lean` defines the typeclass and generic theorems. Test files import it and provide instances.

### Claude's Discretion
- Whether `TestablePrediction` uses `outParam` for bound type
- Whether to add `theoreticalBound_nonempty` as a field or derive it
- Internal naming conventions
- `@dashboard` YAML metadata
- Whether to add convenience lemmas beyond `falsify`

</decisions>

<canonical_refs>
## Canonical References

### Phase 1-3 Infrastructure (implemented)
- `PhysProof/Validation/Measurement.lean` — Measurement structure
- `PhysProof/Validation/Consistency.lean` — consistentWith predicate
- `PhysProof/Validation/Falsifiability.lean` — falsifies pattern
- `PhysProof/Validation/BellTest.lean` — Concrete example to generalize from
- `PhysProof/Validation/BekensteinTest.lean` — Second concrete example
- `PhysProof/Validation/SpectralTest.lean` — Third concrete example

### Research
- `.planning/research/lean-validation-patterns.md` — TestablePrediction typeclass design notes

</canonical_refs>

<code_context>
## Existing Code Insights

### Pattern to Abstract
All three test files follow the same pattern:
1. Define `Measurement` values with data
2. Define a theoretical bound as `Set.Icc lo hi` or similar `Set ℝ`
3. Prove `measurement.consistentWith bound`
4. Prove `measurement.falsifies` for the contrapositive

The typeclass captures steps 2-4 generically.

### Integration Points
- TestablePrediction.lean imports Consistency.lean and Falsifiability.lean
- BellTest, BekensteinTest, SpectralTest import TestablePrediction.lean and provide instances
- PhysProof.lean root imports updated

</code_context>

<deferred>
## Deferred Ideas

None

</deferred>

---

*Phase: 04-testableprediction-generalization*
*Context gathered: 2026-03-27 via auto-mode*
