# Phase 2: Bell Test Showcase - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning

<domain>
## Phase Boundary

Encode four real loophole-free Bell test experiments as `Measurement` definitions in `PhysProof/Validation/BellTest.lean` and formally prove each is consistent with quantum mechanics (Tsirelson bound S ≤ 2√2) while violating local hidden variable models (CHSH bound S ≤ 2). This is the first dramatic demonstration of the Validation module connecting real experimental data to formal proofs.

</domain>

<decisions>
## Implementation Decisions

### Experiment Selection
- **D-01:** Four experiments, all with published CHSH S-parameter values:
  1. **Hensen 2015 (Delft):** S = 2.42 ± 0.20 — first loophole-free Bell test. DOI: 10.1038/nature15759
  2. **Aspect 1982:** S = 2.70 ± 0.015 — first convincing CHSH violation (not loophole-free but iconic). DOI: 10.1103/PhysRevLett.49.1804
  3. **Giustina 2015 (Vienna):** S = 2.36 ± 0.10 — loophole-free, photonic. DOI: 10.1103/PhysRevLett.115.250401
  4. **Shalm 2015 (NIST):** S = 2.37 ± 0.09 — loophole-free, photonic. DOI: 10.1103/PhysRevLett.115.250402

### Proof Structure
- **D-02:** Both reusable + named pattern:
  - Generic reusable lemma: "any measurement with lower bound > 2 violates LHV" and "any measurement with upper bound ≤ 2√2 is consistent with QM"
  - Named theorem aliases for each experiment: `hensen_consistent_with_qm := generic_qm_consistent hensen_data`
  - This gives DRY code + discoverable per-experiment names

### Docstring Tone
- **D-03:** Research paper tone — precise and cited. "Hensen et al. (Nature 526, 2015) report S = 2.42 ± 0.20 in a loophole-free configuration." Academic, not narrative.

### File Organization (carried from Phase 1)
- **D-04:** Single file: `PhysProof/Validation/BellTest.lean`
- **D-05:** Imports both `PhysProof.Validation.Measurement` AND `PhysProof.Validation.Consistency` AND `PhysProof.Physics.Quantum.BellTheorem`

### Claude's Discretion
- Import structure for BellTheorem.lean types
- Squaring trick implementation details (`Real.le_sqrt_of_sq_le` vs alternatives)
- `@dashboard` YAML metadata
- Whether to define the classical bound (S ≤ 2) and Tsirelson bound (S ≤ 2√2) as named `Set` values or inline
- Internal helper lemma naming

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 Infrastructure (now implemented)
- `PhysProof/Validation/Measurement.lean` — `Measurement` structure with all fields. READ THIS to see actual signatures.
- `PhysProof/Validation/Consistency.lean` — `consistentWith`, `consistentWith_Icc_iff`, `consistentWith_Icc`. READ THIS for the proof pattern.
- `PhysProof/Validation/Falsifiability.lean` — `falsifies` via `mt`. READ THIS for the falsification pattern.

### Existing Bell Theorem (sorry-free)
- `PhysProof/Physics/Quantum/BellTheorem.lean` — `chsh_inequality`, `tsirelson_bound`, `bells_theorem`. The formal bounds this phase validates against.

### Research
- `.planning/research/lean-validation-patterns.md` — Squaring trick details, Mathlib lemma inventory
- `.planning/phases/01-lean-core-infrastructure/01-RESEARCH.md` — End-to-end prototype compilation results

### Conventions
- `.planning/codebase/CONVENTIONS.md` — File header format, naming, `@dashboard` YAML

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Measurement` structure: `value : ℚ`, `uncertainty : ℚ`, `uncertainty_nonneg`, `experimentName`, `source`, `doi`, `year`, `dimension`
- `Measurement.consistentWith (bound : Set ℝ) : Prop` — `m.interval ⊆ bound`
- `Measurement.consistentWith_Icc_iff` — decomposes to `lo ≤ v-u ∧ v+u ≤ hi`
- `Measurement.consistentWith_Icc` — direct construction from two inequalities
- `Measurement.falsifies` — contrapositive via `mt`
- `chsh_inequality` — `|S| ≤ 2` for any LHV model (sorry-free)
- `tsirelson_bound` — `2 < 2 * Real.sqrt 2` (sorry-free)

### Key Pattern (from Phase 1 research)
The squaring trick for irrational bounds:
- To prove `q ≤ 2√2` (i.e., `↑q ≤ 2 * Real.sqrt 2`): show `q² ≤ 8` via `Real.le_sqrt_of_sq_le`
- To prove `q > 2`: pure rational arithmetic via `push_cast; norm_num`

### Integration Points
- `BellTest.lean` registers in `PhysProof.lean` root imports
- `@dashboard` block connects to sorry-db with `blockedBy: measurement, consistency`

</code_context>

<specifics>
## Specific Ideas

- Each `Measurement` definition should include the FULL citation in research paper style
- The four experiments span 1982-2015 — the docstring should note this is 33 years of progressively closing loopholes
- The generic lemma pattern means adding future Bell experiments (BIG Bell Test 2018, etc.) is a one-liner

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 02-bell-test-showcase*
*Context gathered: 2026-03-27*
