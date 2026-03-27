# Phase 3: Bekenstein & Spectral Validation - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning

<domain>
## Phase Boundary

Create two new Lean files — `BekensteinTest.lean` and `SpectralTest.lean` — encoding real astrophysical and atomic physics measurements as `Measurement` definitions and proving them consistent with formal bounds from the PhysProof codebase. This extends the validation module from quantum nonlocality (Phase 2) to black hole thermodynamics and atomic spectroscopy.

</domain>

<decisions>
## Implementation Decisions

### Bekenstein Data & Strategy
- **D-01:** Encode BOTH mass AND entropy for each black hole:
  - **Sgr A*:** Mass = 4.15 × 10⁶ M☉ ± 0.13 × 10⁶ M☉ (EHT 2022). DOI: 10.3847/2041-8213/ac6674
  - **M87*:** Mass = 6.5 × 10⁹ M☉ ± 0.7 × 10⁹ M☉ (EHT 2019). DOI: 10.3847/2041-8213/ab0ec7
- **D-02:** Derive entropy from mass: S_BH = 4πM² (in Planck units). Show the full chain: observed mass → derived entropy → Bekenstein bound saturation.
- **D-03:** Prove bound SATURATION for black holes: S_BH = 4πM² ≤ 2π·(2M)·M = 4πM² (equality holds because R_Schwarzschild = 2M, E = M). This is physically deep — black holes are the MOST information-dense objects in nature.

### Spectral Data & Strategy
- **D-04:** Encode BOTH Rydberg constant AND energy level ratios:
  - **Rydberg constant:** R∞ = 10973731.568157 ± 0.000012 m⁻¹ (CODATA 2018). Most precisely measured physical constant.
  - **1S-2S transition:** ν = 2466061413187018 ± 11 Hz (Parthey et al., 2011). DOI: 10.1103/PhysRevLett.107.203001
- **D-05:** Use the Rydberg formula E_n = -R∞/n² (simple algebra, no Hamiltonian needed) to derive energy level ratios and transition frequencies as formal predictions.
- **D-06:** Prove the 1S-2S energy difference from the Rydberg formula matches (is consistent with) the CODATA measurement. Show E₂/E₁ = 1/4 as a structural prediction.

### Pi Bounds
- **D-07:** Defer to research — let the researcher determine what Mathlib provides (pi_gt_three, pi_lt_four, tighter bounds?) and what's needed for the specific comparisons. If tight bounds are easy, use them. If hard, use what's available. The Bekenstein saturation proof only needs π > 0 (trivial).

### Claude's Discretion
- Exact unit conversion strategy (solar masses → Planck units)
- Whether to define helper functions for Schwarzschild radius, Bekenstein-Hawking entropy
- How to handle the 15-significant-figure precision of the 1S-2S measurement in ℚ
- `@dashboard` YAML metadata for both new files
- Internal naming conventions

</decisions>

<canonical_refs>
## Canonical References

### Phase 1-2 Infrastructure (implemented, sorry-free)
- `PhysProof/Validation/Measurement.lean` — Measurement structure
- `PhysProof/Validation/Consistency.lean` — consistentWith predicate
- `PhysProof/Validation/Falsifiability.lean` — falsifies pattern
- `PhysProof/Validation/BellTest.lean` — Template: reusable lemma + named alias pattern

### Existing Bekenstein (sorry-free)
- `PhysProof/Physics/Quantum/BekensteinBound.lean` — `bekensteinBound R E = 2 * π * R * E`, monotonicity, positivity

### Existing Spectral Theory
- `PhysProof/Physics/Quantum/SchrodingerEquation.lean` — hydrogen Hamiltonian (sorry placeholder), Rydberg formula mentioned

### Research
- `.planning/research/lean-validation-patterns.md` — Pi bounds, interval containment
- `.planning/research/physics-data-apis.md` — CODATA, NIST data sources

</canonical_refs>

<code_context>
## Existing Code Insights

### Key Signatures
- `bekensteinBound (R E : ℝ) : ℝ := 2 * Real.pi * R * E` (sorry-free)
- `bekensteinBound_pos` (sorry-free)
- `bekensteinBound_mono` (sorry-free)
- `Measurement.consistentWith_Icc` for direct construction from two ℚ→ℝ inequalities
- `consistent_qm_of_sq_le` pattern from BellTest.lean for irrational bound comparison

### Challenges
- Converting solar masses to Planck units involves very large numbers (M☉ ≈ 1.99 × 10³⁰ kg)
- The Rydberg constant has 12 significant figures — representing this in ℚ is exact but verbose
- Pi appears in the Bekenstein bound — need π comparison infrastructure
- The hydrogen 1S-2S transition frequency has 15 significant digits

</code_context>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 03-bekenstein-spectral-validation*
*Context gathered: 2026-03-27*
