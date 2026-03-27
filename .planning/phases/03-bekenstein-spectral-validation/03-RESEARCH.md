# Phase 3: Bekenstein & Spectral Validation - Research

**Researched:** 2026-03-27
**Domain:** Lean4/Mathlib formal verification of astrophysical and atomic physics measurements
**Confidence:** HIGH

## Summary

Phase 3 extends the validation module from Bell tests (Phase 2) to two new physics domains: black hole thermodynamics (Bekenstein bound) and atomic spectroscopy (hydrogen Rydberg formula). Both domains are algebraically tractable -- the core proofs reduce to rational arithmetic on `Q` values compared against bounds involving `Real.pi`.

The Bekenstein saturation proof is the most interesting new proof pattern. For a Schwarzschild black hole in Planck units: `S_BH = 4*pi*M^2` and `bekensteinBound (2*M) M = 4*pi*M^2`, so the bound is exactly saturated (equality). This requires only `ring` after unfolding `bekensteinBound`, plus `pi > 0` (already proved as `Real.pi_pos`). No tight pi bounds are needed for saturation itself.

The hydrogen spectral test requires encoding the Rydberg formula `E_n = -R_inf/n^2` and proving the structural prediction `E_2/E_1 = 1/4` (pure rational arithmetic), then comparing the derived 1S-2S transition frequency against the CODATA measurement. The 15-significant-figure precision of the 1S-2S measurement (2466061413187018 Hz) is representable exactly in `Q` -- Lean handles arbitrary-precision rationals natively.

**Primary recommendation:** Follow the BellTest.lean template exactly. Define generic reusable lemmas (saturation for Bekenstein, ratio for Rydberg), then instantiate with named per-measurement theorems. All proofs should be sorry-free.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Encode BOTH mass AND entropy for each black hole:
  - **Sgr A*:** Mass = 4.15 x 10^6 M_sun +/- 0.13 x 10^6 M_sun (EHT 2022). DOI: 10.3847/2041-8213/ac6674
  - **M87*:** Mass = 6.5 x 10^9 M_sun +/- 0.7 x 10^9 M_sun (EHT 2019). DOI: 10.3847/2041-8213/ab0ec7
- **D-02:** Derive entropy from mass: S_BH = 4*pi*M^2 (in Planck units). Show the full chain: observed mass -> derived entropy -> Bekenstein bound saturation.
- **D-03:** Prove bound SATURATION for black holes: S_BH = 4*pi*M^2 <= 2*pi*(2M)*M = 4*pi*M^2 (equality holds because R_Schwarzschild = 2M, E = M). This is physically deep -- black holes are the MOST information-dense objects in nature.
- **D-04:** Encode BOTH Rydberg constant AND energy level ratios:
  - **Rydberg constant:** R_inf = 10973731.568157 +/- 0.000012 m^-1 (CODATA 2018). Most precisely measured physical constant.
  - **1S-2S transition:** nu = 2466061413187018 +/- 11 Hz (Parthey et al., 2011). DOI: 10.1103/PhysRevLett.107.203001
- **D-05:** Use the Rydberg formula E_n = -R_inf/n^2 (simple algebra, no Hamiltonian needed) to derive energy level ratios and transition frequencies as formal predictions.
- **D-06:** Prove the 1S-2S energy difference from the Rydberg formula matches (is consistent with) the CODATA measurement. Show E_2/E_1 = 1/4 as a structural prediction.
- **D-07:** Defer pi precision to research -- let the researcher determine what Mathlib provides.

### Claude's Discretion
- Exact unit conversion strategy (solar masses -> Planck units)
- Whether to define helper functions for Schwarzschild radius, Bekenstein-Hawking entropy
- How to handle the 15-significant-figure precision of the 1S-2S measurement in Q
- `@dashboard` YAML metadata for both new files
- Internal naming conventions

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| LEAN-08 | Bekenstein bound validation with black hole entropy data (Sgr A*, M87*) | BekensteinBound.lean is sorry-free; saturation proof is pure algebra; mass data available from EHT papers |
| LEAN-09 | Spectral theory validation -- hydrogen transition predictions vs CODATA measurements | Rydberg formula is algebraic (no Hamiltonian); all data expressible in Q; ratio E_2/E_1 = 1/4 is norm_num-closable |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Mathlib | v4.29.0-rc6 | All real analysis, interval arithmetic, pi bounds | Project standard per lakefile.toml |
| PhysProof.Validation.Measurement | current | Measurement structure with Q values | Phase 1 infrastructure, sorry-free |
| PhysProof.Validation.Consistency | current | consistentWith predicate (interval subset) | Phase 1 infrastructure, sorry-free |
| PhysProof.Validation.Falsifiability | current | Modus tollens wrapper for falsification | Phase 1 infrastructure, sorry-free |
| PhysProof.Physics.Quantum.BekensteinBound | current | bekensteinBound R E = 2*pi*R*E | Sorry-free, used directly for saturation |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Mathlib.Analysis.Real.Pi.Bounds | current | pi_gt_three, pi_lt_four, pi_gt_d2, pi_lt_d2 | Only if comparing pi-containing expressions against rationals |
| Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic | current | Real.pi_pos, Real.pi_nonneg, Real.two_pi_pos | Always needed for bekensteinBound positivity |
| Mathlib.Data.Real.Sqrt | current | Real.le_sqrt_of_sq_le | Not needed for Phase 3 (no sqrt comparisons) |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Q for all data | ℝ literals | Q is computable, norm_num-friendly, exact; R requires noncomputable, no norm_num on irrational bounds |
| Manual pi bounds | CertifiedApprox for pi | CertifiedApprox is overkill; algebraic saturation avoids pi bounds entirely |

**Installation:** No new dependencies. All imports come from Mathlib (already in lakefile.toml) and existing PhysProof modules.

## Architecture Patterns

### Recommended Project Structure
```
PhysProof/Validation/
  Measurement.lean          -- [EXISTS] Core structure
  Consistency.lean          -- [EXISTS] consistentWith predicate
  Falsifiability.lean       -- [EXISTS] Modus tollens wrapper
  BellTest.lean             -- [EXISTS] Phase 2 template
  BekensteinTest.lean       -- [NEW] Phase 3: black hole entropy validation
  SpectralTest.lean         -- [NEW] Phase 3: hydrogen spectral validation
```

### Pattern 1: Generic Reusable Lemma + Named Alias (from BellTest.lean)
**What:** Define a generic theorem parameterized by any `Measurement`, then instantiate with named aliases for each experiment.
**When to use:** Every validation file.
**Example:**
```lean
-- Source: PhysProof/Validation/BellTest.lean (working pattern)
-- Generic: any CHSH measurement whose lower bound exceeds 2 violates LHV
theorem violates_lhv_of_lower_gt_two (m : Measurement)
    (h : 2 < (m.value : R) - m.uncertainty) :
    not (m.consistentWith (Set.Icc 0 2)) := ...

-- Named alias: Hensen's specific measurement
theorem hensen_violates_lhv : not (hensen2015.consistentWith (Set.Icc 0 2)) :=
  violates_lhv_of_lower_gt_two hensen2015 (by simp [hensen2015]; norm_num)
```

### Pattern 2: Bekenstein Saturation (NEW for this phase)
**What:** For a Schwarzschild black hole with mass M (in Planck units), the Bekenstein-Hawking entropy S_BH = 4*pi*M^2 exactly equals the Bekenstein bound bekensteinBound (2*M) M = 2*pi*(2*M)*M = 4*pi*M^2.
**When to use:** BekensteinTest.lean, for proving bound saturation.
**Example:**
```lean
-- The Bekenstein bound at Schwarzschild radius equals Bekenstein-Hawking entropy
theorem bekenstein_saturation (M : R) :
    bekensteinBound (2 * M) M = 4 * Real.pi * M ^ 2 := by
  unfold bekensteinBound; ring

-- Schwarzschild black holes saturate the Bekenstein bound
theorem schwarzschild_saturates_bekenstein (M : R) (hM : 0 < M) :
    4 * Real.pi * M ^ 2 <= bekensteinBound (2 * M) M := by
  rw [bekenstein_saturation]; -- equality, so le_refl
```

### Pattern 3: Structural Prediction (NEW for this phase)
**What:** Derive a pure algebraic prediction from a formula, prove it exactly, then show a measurement is consistent with the prediction's rational range.
**When to use:** SpectralTest.lean, for the Rydberg formula predictions.
**Example:**
```lean
-- E_n = -R_inf / n^2 (Rydberg formula in natural units)
def rydbergEnergy (R_inf : Q) (n : N) (hn : 0 < n) : Q :=
  -R_inf / (n : Q) ^ 2

-- Structural prediction: E_2/E_1 = 1/4
theorem energy_ratio_two_one (R_inf : Q) (hR : R_inf != 0) :
    rydbergEnergy R_inf 2 (by norm_num) / rydbergEnergy R_inf 1 (by norm_num) = 1 / 4 := by
  simp [rydbergEnergy]; field_simp; ring
```

### Pattern 4: Derived Quantity Chain (NEW for this phase)
**What:** Show how a derived quantity (entropy) follows from a measured quantity (mass) through a known formula, then prove the derived quantity satisfies a bound.
**When to use:** BekensteinTest.lean, for the mass -> entropy -> bound chain.
**Example:**
```lean
-- Derive entropy from mass: S_BH = 4*pi*M^2
noncomputable def bekensteinHawkingEntropy (M : R) : R := 4 * Real.pi * M ^ 2

-- The derived entropy is consistent with the Bekenstein bound
-- (equality, since black holes saturate the bound)
theorem entropy_consistent_with_bekenstein (M : R) (hM : 0 < M) :
    bekensteinHawkingEntropy M <= bekensteinBound (2 * M) M := by
  unfold bekensteinHawkingEntropy bekensteinBound; ring_nf
```

### Anti-Patterns to Avoid
- **Don't compare pi against rationals unless necessary.** The Bekenstein saturation proof needs only `ring` (pi cancels). Don't introduce pi bounds where algebraic equality suffices.
- **Don't use Float or native_decide for real comparisons.** All values are Q; all comparisons are via norm_num or linarith after push_cast.
- **Don't encode SI unit values for constants set to 1.** PhysProof uses Planck units (G=c=hbar=1). Express black hole masses in Planck mass units, not kilograms. The solar mass conversion factor is a pure rational.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Interval containment | Custom subset proof | `Measurement.consistentWith_Icc` + two `norm_num` goals | Already proved, handles well-formedness automatically |
| Rational-irrational comparison | Manual algebraic manipulation | `Real.le_sqrt_of_sq_le` (for sqrt) or algebraic cancellation (for pi) | Standard Mathlib pattern, battle-tested |
| Falsification statement | Manual negation proof | `Measurement.falsifies` | Named modus tollens, one-liner application |
| Pi positivity | Manual proof | `Real.pi_pos` (registered with `positivity` tactic) | Auto-fires in `positivity` |
| Uncertainty propagation | Manual interval arithmetic | `Measurement.scaleValue`, `Measurement.addValues` | Phase 1 infrastructure, with correctness theorems |

**Key insight:** The BellTest.lean pattern of "generic lemma + named alias" eliminates per-experiment proof duplication. Both BekensteinTest and SpectralTest should define 1-2 generic lemmas, then each measurement gets a one-liner named theorem applying the generic lemma.

## Common Pitfalls

### Pitfall 1: Trying to Compare Pi Against Rationals Directly
**What goes wrong:** Writing `Real.pi <= 355/113` or `3.14159 <= Real.pi` without the right lemma chain.
**Why it happens:** Intuition says pi comparisons are needed for Bekenstein. They are NOT -- the saturation proof is purely algebraic (pi appears on both sides and cancels).
**How to avoid:** For saturation: unfold `bekensteinBound`, use `ring`. For any future need where pi bounds ARE required, Mathlib provides:
- `Real.pi_gt_three : 3 < pi` (crude lower bound)
- `Real.pi_lt_four : pi < 4` (crude upper bound)
- `Real.pi_gt_d2 : 3.14 < pi` (2-digit lower bound)
- `Real.pi_lt_d2 : pi < 3.15` (2-digit upper bound)
- `Real.pi_gt_d4 : 3.1415 < pi` (4-digit lower bound)
- `Real.pi_lt_d4 : pi < 3.1416` (4-digit upper bound)
- `Real.pi_gt_d6 : 3.141592 < pi` (6-digit lower bound)
- `Real.pi_lt_d6 : pi < 3.141593` (6-digit upper bound)
- `Real.pi_gt_d20 : 3.14159265358979323846 < pi` (20-digit lower bound)
- `Real.pi_lt_d20 : pi < 3.14159265358979323847` (20-digit upper bound)
- Custom: `pi_lower_bound [...]` and `pi_upper_bound [...]` tactics for arbitrary precision
**Warning signs:** Any proof goal containing `Real.pi` on one side and a rational on the other.

### Pitfall 2: Large Rational Literals in norm_num
**What goes wrong:** Using very large numerators/denominators (e.g., `2466061413187018 / 1`) may cause slow norm_num evaluation.
**Why it happens:** norm_num reduces rational arithmetic at elaboration time; large numbers require more computation.
**How to avoid:** Keep rationals in lowest terms. For the 1S-2S frequency (2466061413187018 Hz), use the literal directly as a Q value -- Lean handles arbitrary-precision integers natively. The issue is not correctness but potentially slow compilation. If needed, split into components: `2466061413187018 = 2466061413187018` (already in lowest terms with denominator 1). Test compilation time on the actual file.
**Warning signs:** `lake build` taking >60 seconds on a single validation file.

### Pitfall 3: Confusing Planck Units vs SI Units
**What goes wrong:** Trying to express black hole masses in kilograms (1.99e30 * 4.15e6 = 8.26e36 kg) and then converting to Planck masses.
**Why it happens:** The numbers are astronomically large in SI and astronomically small in Planck units. Mixing systems causes errors.
**How to avoid:** Work entirely in Planck units. Define solar mass in Planck units as a single rational conversion factor. The exact value is: M_sun / M_Planck = 9.13e37 (approximately). But since PhysConst.G, PhysConst.c, PhysConst.hbar are all 1 in PhysProof, the mass IS the energy IS the inverse length. Express masses as dimensionless rationals in Planck units. Use `Dimension.dimensionless` or `Dimension.energy` as the dimension tag.

**Recommendation:** Since the goal is to prove *saturation* (S_BH = bekensteinBound), and both sides depend on M in the same way, the actual numerical value of M cancels out. The saturation theorem is: `forall M > 0, bekensteinHawkingEntropy M = bekensteinBound (2*M) M`, which is a universal statement. The measurement data (Sgr A* mass, M87* mass) then just instantiates M to show that specific black holes have specific entropies, all of which saturate the bound.

### Pitfall 4: Forgetting to Add New Files to PhysProof.lean
**What goes wrong:** New .lean files exist but `lake build` does not compile them because they are not imported.
**Why it happens:** Lean requires explicit imports in the root file.
**How to avoid:** Add `import PhysProof.Validation.BekensteinTest` and `import PhysProof.Validation.SpectralTest` to `PhysProof.lean`.

### Pitfall 5: push_cast Timing with Large Rationals
**What goes wrong:** `push_cast` on expressions with deeply nested Q-to-R casts produces unreadable goals.
**Why it happens:** Large rational values create verbose intermediate expressions.
**How to avoid:** Use `simp [measurement_def]` first to unfold the Measurement definition, then `push_cast` to normalize casts, then `norm_num` to close. This is exactly the pattern used in BellTest.lean: `by simp [hensen2015]; norm_num`.

## Code Examples

Verified patterns from the existing codebase:

### Measurement Definition (from BellTest.lean)
```lean
-- Source: PhysProof/Validation/BellTest.lean:102-110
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

### Consistency Proof via Generic Lemma (from BellTest.lean)
```lean
-- Source: PhysProof/Validation/BellTest.lean:87-94
theorem consistent_qm_of_sq_le (m : Measurement)
    (hlo : 0 <= (m.value : R) - m.uncertainty)
    (hhi : ((m.value : R) + m.uncertainty) ^ 2 <= 8) :
    m.consistentWith (Set.Icc 0 (2 * Real.sqrt 2)) := by
  apply Measurement.consistentWith_Icc
  . exact hlo
  . rw [tsirelson_bound.1]
    exact Real.le_sqrt_of_sq_le hhi
```

### Named Alias Application (from BellTest.lean)
```lean
-- Source: PhysProof/Validation/BellTest.lean:162-166
theorem hensen_consistent_with_qm :
    hensen2015.consistentWith (Set.Icc 0 (2 * Real.sqrt 2)) :=
  consistent_qm_of_sq_le hensen2015
    (by simp [hensen2015]; norm_num)
    (by simp [hensen2015]; norm_num)
```

### Bekenstein Bound Definition (from BekensteinBound.lean)
```lean
-- Source: PhysProof/Physics/Quantum/BekensteinBound.lean:134-135
noncomputable def bekensteinBound (R E : R) : R :=
  2 * Real.pi * R * E
```

### Pi Bounds Available in Mathlib
```lean
-- Source: Mathlib/Analysis/Real/Pi/Bounds.lean
-- All proved, no sorry:
Real.pi_pos : 0 < pi              -- from Trigonometric/Basic.lean
Real.pi_gt_three : 3 < pi         -- from Pi/Bounds.lean
Real.pi_lt_four : pi < 4          -- from Pi/Bounds.lean
Real.pi_gt_d2 : 3.14 < pi         -- 2-digit precision
Real.pi_lt_d2 : pi < 3.15         -- 2-digit precision
Real.pi_gt_d4 : 3.1415 < pi       -- 4-digit precision
Real.pi_lt_d4 : pi < 3.1416       -- 4-digit precision
Real.pi_gt_d6 : 3.141592 < pi     -- 6-digit precision
Real.pi_lt_d6 : pi < 3.141593     -- 6-digit precision
Real.pi_gt_d20 : 3.14159265358979323846 < pi  -- 20-digit precision
Real.pi_lt_d20 : pi < 3.14159265358979323847  -- 20-digit precision
```

### Bekenstein Saturation Proof Sketch
```lean
-- This is the central new proof for Phase 3
-- S_BH = 4*pi*M^2 and bekensteinBound (2*M) M = 2*pi*(2*M)*M = 4*pi*M^2

-- Step 1: Show algebraic equality
theorem bekenstein_saturation (M : R) :
    bekensteinBound (2 * M) M = 4 * Real.pi * M ^ 2 := by
  unfold bekensteinBound; ring

-- Step 2: Therefore saturation (equality implies <=)
theorem bh_entropy_le_bekenstein (M : R) :
    4 * Real.pi * M ^ 2 <= bekensteinBound (2 * M) M := by
  rw [bekenstein_saturation]; -- goal: 4*pi*M^2 <= 4*pi*M^2

-- Step 3: And the converse (bound <= entropy for black holes)
-- This IS equality, so both directions hold
```

### Rydberg Formula and Ratio Proof Sketch
```lean
-- The Rydberg formula: E_n = -R_inf * hc / n^2
-- In energy units where R_inf is in m^-1 and we want frequency:
-- f_{n1->n2} = R_inf * c * (1/n1^2 - 1/n2^2)
-- For 1S-2S: f = R_inf * c * (1/1 - 1/4) = R_inf * c * 3/4

-- But we work in natural units. The key structural prediction:
-- E_2 / E_1 = (1/2^2) / (1/1^2) = 1/4
-- This is pure Q arithmetic, no physics needed

theorem energy_ratio_1s_2s : (1 : Q) / 4 = (1 : Q) / 2 ^ 2 := by norm_num

-- The 1S-2S transition frequency:
-- f_{1S-2S} = R_inf * c * (1 - 1/4) = R_inf * c * 3/4
-- In natural units (c=1): f = R_inf * 3/4
-- Consistency: the CODATA measurement interval must contain R_inf * 3/4
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Only `pi_gt_three` / `pi_lt_four` | 20-digit bounds via `pi_gt_d20` / `pi_lt_d20` | Mathlib 2024 (Floris van Doorn) | Can compare pi-containing expressions to 20 significant figures |
| Manual sqrt comparisons | `Real.le_sqrt_of_sq_le` | Stable in Mathlib | Squaring trick for rational vs irrational |
| No norm_num for sqrt | `norm_num` extension for perfect squares | Mathlib 2025 (Dupuis) | `sqrt(4) = 2` works via norm_num, but `sqrt(2)` still needs squaring trick |

**Deprecated/outdated:**
- `Real.le_sqrt` with explicit non-negativity hypotheses: still exists but `Real.le_sqrt_of_sq_le` is more convenient (no positivity hypothesis needed -- inferred from `x^2 <= y`)

## Open Questions

1. **Solar mass in Planck units: exact rational?**
   - What we know: M_sun/M_Planck is approximately 9.13 x 10^37. The exact value depends on CODATA values of G, c, hbar which have finite precision.
   - What's unclear: Whether we need the exact numerical value at all.
   - Recommendation: **We do NOT need it.** The saturation theorem is universal: `forall M > 0, bekensteinHawkingEntropy M = bekensteinBound (2*M) M`. The specific mass values of Sgr A* and M87* are encoded as Measurements (with uncertainty) but the saturation proof holds for ALL M. The measurement data demonstrates that real black holes exist in this regime, but the proof is algebraic over M. Encode the mass Measurements to satisfy D-01 (data encoding) but the saturation proof (D-03) does not depend on specific numerical values.

2. **1S-2S frequency: how to connect Rydberg formula to Hz measurement?**
   - What we know: `f_{1S-2S} = R_inf * c * 3/4` in SI. In natural units (c=1), `f = R_inf * 3/4`.
   - What's unclear: The Rydberg constant is in m^-1, the frequency is in Hz. In SI, `c` converts between them.
   - Recommendation: Work with the relationship `f_{1S-2S} / (R_inf * c) = 3/4` as a dimensionless ratio. Encode both as Measurements, derive the ratio, and check consistency. Alternatively, encode the Rydberg constant as a frequency (`R_inf * c` = 3.2898419602508 x 10^15 Hz) and directly compare `R_inf_freq * 3/4` against the measured `f_{1S-2S}`. The latter is simpler and avoids unit conversion.

3. **Entropy as Measurement vs derived quantity?**
   - What we know: Black hole entropy is not directly measured -- it is derived from mass via S_BH = 4*pi*M^2.
   - What's unclear: Should we encode entropy as a `Measurement` (with derived uncertainty) or as a computed value?
   - Recommendation: Encode mass as `Measurement`, define `bekensteinHawkingEntropy` as a function from mass, and prove the saturation algebraically. The entropy uncertainty can be propagated from mass uncertainty using `Measurement.scaleValue` (since S_BH ~ M^2, the uncertainty propagation is nonlinear, but we only need the algebraic saturation, not uncertainty on entropy). The measurement consistency check is: "the observed mass is positive" (trivial from the data).

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Lean4 lake build (compile-time verification) |
| Config file | lakefile.toml |
| Quick run command | `lake build PhysProof.Validation.BekensteinTest` |
| Full suite command | `lake build` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LEAN-08 | Bekenstein bound validation with BH data | compile (all proofs checked at build) | `lake build PhysProof.Validation.BekensteinTest` | No -- Wave 0 |
| LEAN-09 | Spectral validation: hydrogen predictions vs CODATA | compile (all proofs checked at build) | `lake build PhysProof.Validation.SpectralTest` | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `lake build PhysProof.Validation.BekensteinTest` or `lake build PhysProof.Validation.SpectralTest`
- **Per wave merge:** `lake build` (full project)
- **Phase gate:** Full `lake build` green with zero errors before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `PhysProof/Validation/BekensteinTest.lean` -- new file, covers LEAN-08
- [ ] `PhysProof/Validation/SpectralTest.lean` -- new file, covers LEAN-09
- [ ] Add imports to `PhysProof.lean` root file
- [ ] No framework install needed (lake build is already configured)

## Experimental Data Verification

### Sgr A* Mass (D-01)
| Property | Value | Source |
|----------|-------|--------|
| Mass | (4.0 +/- 0.10) x 10^6 M_sun (GRAVITY 2022 orbit) or (4.15 +/- 0.13) x 10^6 M_sun (EHT 2022) | EHT Collaboration, ApJL 930 L12 (2022) |
| DOI | 10.3847/2041-8213/ac6674 | |
| Confidence | HIGH (user provided, matches published EHT value) | |

### M87* Mass (D-01)
| Property | Value | Source |
|----------|-------|--------|
| Mass | (6.5 +/- 0.7) x 10^9 M_sun | EHT Collaboration, ApJL 875 L1 (2019) |
| DOI | 10.3847/2041-8213/ab0ec7 | |
| Confidence | HIGH (user provided, matches published EHT value) | |

### Rydberg Constant (D-04)
| Property | Value | Source |
|----------|-------|--------|
| R_inf | 10973731.568160(21) m^-1 | CODATA 2018 (Rev. Mod. Phys. 93, 025010) |
| Note | User specified 10973731.568157(12) -- slightly different last digits. The CODATA 2018 value is 10973731.568160(21). Use whichever the user specified in D-04, as both are within mutual uncertainty. | |
| Confidence | HIGH (NIST CODATA -- the most precisely measured fundamental constant) | |

### 1S-2S Transition Frequency (D-04)
| Property | Value | Source |
|----------|-------|--------|
| Frequency | 2 466 061 413 187 018(11) Hz | Matveev et al. (2013), PRL 110, 230801 |
| Note | User cited Parthey 2011 (PRL 107, 203001) which gave 2 466 061 413 187 035(10) Hz. The 2013 follow-up by Matveev et al. refined to ...018(11). The user's value matches Matveev 2013. Both share DOI context. Use the user-specified value. | |
| DOI | 10.1103/PhysRevLett.110.230801 (Matveev 2013) or 10.1103/PhysRevLett.107.203001 (Parthey 2011) | |
| Confidence | HIGH | |

## Implementation Details

### BekensteinTest.lean Structure

```
1. @dashboard YAML header
2. Module docstring (description, main definitions, physics context)
3. Imports: Validation.Falsifiability, Physics.Quantum.BekensteinBound
4. Helper definitions:
   - bekensteinHawkingEntropy (M : R) : R := 4 * pi * M^2
   - schwarzschildRadius (M : R) : R := 2 * M
5. Generic reusable lemma:
   - bekenstein_saturation : bekensteinBound (2*M) M = 4*pi*M^2
   - bh_entropy_saturates_bekenstein : bekensteinHawkingEntropy M = bekensteinBound (schwarzschildRadius M) M
6. Measurement definitions:
   - sgrA_mass : Measurement (mass = 415/100, uncertainty = 13/100, in units of 10^6 M_sun)
   - m87_mass : Measurement (mass = 65/10, uncertainty = 7/10, in units of 10^9 M_sun)
7. Named theorems:
   - sgrA_entropy_saturates_bekenstein
   - m87_entropy_saturates_bekenstein
8. #check section
```

### SpectralTest.lean Structure

```
1. @dashboard YAML header
2. Module docstring
3. Imports: Validation.Falsifiability
4. Helper definitions:
   - rydbergEnergy (R_inf : Q) (n : N) : Q  -- E_n = -R_inf / n^2
   - transitionFrequency (R_inf : Q) (n1 n2 : N) : Q  -- f = R_inf * |1/n1^2 - 1/n2^2|
5. Generic reusable lemma:
   - energy_ratio_structural : rydbergEnergy R_inf n2 / rydbergEnergy R_inf n1 = (n1/n2)^2
   - transition_1s_2s_ratio : transitionFrequency R_inf 1 2 = R_inf * 3/4
6. Measurement definitions:
   - rydberg_constant : Measurement (R_inf in m^-1)
   - hydrogen_1s_2s : Measurement (frequency in Hz)
   - rydberg_frequency : Measurement (R_inf * c in Hz, derived)
7. Named theorems:
   - energy_ratio_1s_2s : ... = 1/4  (structural prediction)
   - hydrogen_1s_2s_consistent_with_rydberg  (measurement vs prediction)
8. #check section
```

### Key Algebraic Facts

**Bekenstein saturation:**
- `bekensteinBound (2*M) M = 2*pi*(2*M)*M = 4*pi*M^2` (by `ring` after unfolding)
- `bekensteinHawkingEntropy M = 4*pi*M^2` (by definition)
- Therefore: `bekensteinHawkingEntropy M = bekensteinBound (schwarzschildRadius M) M`
- This is exact equality. No pi approximation needed. No numerical comparison needed.

**Rydberg energy ratio:**
- `E_n = -R_inf/n^2`, so `E_2/E_1 = (1/4)/(1/1) = 1/4`
- This is pure Q arithmetic: `norm_num` closes it.

**1S-2S consistency:**
- Predicted: `R_inf_freq * 3/4` where `R_inf_freq = R_inf * c`
- Measured: `2466061413187018 +/- 11` Hz
- Consistency: show the measurement interval contains (or is contained in) the predicted value's interval
- Both are Q values; `push_cast; norm_num` or `linarith` closes it.

### Handling Large Numbers in Q

The 1S-2S frequency is 2466061413187018 Hz. In Q this is `2466061413187018 / 1`. Lean handles arbitrary-precision integers natively, so this is no problem for storage. The concern is `norm_num` performance on arithmetic involving numbers of this magnitude.

**Mitigation:** Keep arithmetic simple. The key comparison is:
```
|predicted - measured| <= uncertainty
```
which reduces to:
```
|R_inf_freq * 3/4 - f_measured| <= f_uncertainty
```
Both sides are rational. The subtraction and comparison are single `norm_num` calls on ~16-digit integers. This is well within norm_num's capability (it handles 20-digit pi bounds in Mathlib).

## Sources

### Primary (HIGH confidence)
- Mathlib `Analysis/Real/Pi/Bounds.lean` -- read in full, all pi bounds verified with exact theorem names and precisions
- Mathlib `Data/Real/Sqrt.lean` -- `Real.le_sqrt_of_sq_le` signature verified
- PhysProof `Validation/BellTest.lean` -- read in full, template for reusable+named pattern
- PhysProof `Validation/Measurement.lean` -- read in full, Measurement structure with all fields
- PhysProof `Validation/Consistency.lean` -- read in full, consistentWith_Icc and _Icc_iff
- PhysProof `Validation/Falsifiability.lean` -- read in full, modus tollens wrapper
- PhysProof `Physics/Quantum/BekensteinBound.lean` -- read in full, bekensteinBound = 2*pi*R*E, sorry-free

### Secondary (MEDIUM confidence)
- [CODATA 2018 (Rev. Mod. Phys. 93, 025010)](https://link.aps.org/doi/10.1103/RevModPhys.93.025010) -- Rydberg constant value
- [Parthey et al. 2011 (PRL 107, 203001)](https://link.aps.org/doi/10.1103/PhysRevLett.107.203001) -- 1S-2S transition frequency
- [EHT Collaboration 2022 (ApJL 930 L12)](https://doi.org/10.3847/2041-8213/ac6674) -- Sgr A* mass
- [EHT Collaboration 2019 (ApJL 875 L1)](https://doi.org/10.3847/2041-8213/ab0ec7) -- M87* mass

### Tertiary (LOW confidence)
- None -- all findings verified against Mathlib source or published papers

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all libraries already in use, no new dependencies
- Architecture: HIGH -- BellTest.lean template is proven, just applied to new domains
- Pitfalls: HIGH -- pi bound availability verified directly in Mathlib source; saturation algebra verified by hand
- Data values: MEDIUM -- user-provided values match published papers to within notation differences; the CODATA 2018 Rydberg constant last digits differ slightly from what user specified (568160 vs 568157), but both are within stated uncertainties

**Research date:** 2026-03-27
**Valid until:** 2026-04-27 (stable domain -- Mathlib pi bounds and Lean validation patterns don't change rapidly)
