# Feature Landscape

**Domain:** Formal experimental validation for physics theorems
**Researched:** 2026-03-26

## Table Stakes

Features that must exist for the module to be useful and correct.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| `Measurement` structure | Core data type: value + uncertainty as rationals | Low | Pattern from `CertifiedApprox` |
| Interval from measurement | `[value - uncertainty, value + uncertainty]` as `Set.Icc` | Low | Direct definition |
| Consistency check | "Measurement interval is contained in theoretical bound" | Low | `Set.Icc_subset_Icc` |
| Inconsistency proof | "Measurement interval exceeds theoretical bound" | Low | Negation of consistency |
| Uncertainty propagation: addition | `δ(a+b) = δa + δb` | Low | Triangle inequality, already in `CertifiedApprox.add` |
| Uncertainty propagation: scalar multiply | `δ(c*a) = |c| * δa` | Low | Already in `CertifiedApprox.mulRat` |
| Concrete Bell/CHSH data | At least one encoded experiment (Hensen 2015) | Low | Just rational number definitions |
| CHSH consistency theorem | "Hensen 2015 is consistent with QM" | Medium | Needs squaring trick for `2*sqrt(2)` |
| CHSH violation theorem | "Hensen 2015 violates classical bound" | Low | Pure rational arithmetic (`2.22 > 2`) |
| Falsifiability pattern | "If measurement violates bound, theory is falsified" | Low | Contrapositive of consistency |

## Differentiators

Features that make this genuinely novel and valuable.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| First-ever formal experimental validation | No existing Lean/Coq/Isabelle project does this | N/A (meta) | Genuinely novel contribution |
| Multiple experiment encoding | Aspect 1982, Hensen 2015, Giustina 2015, Shalm 2015 | Low | Just data definitions |
| Bekenstein bound validation | Black hole entropy data vs `S <= 2piRE` | Medium | Needs pi comparison infrastructure |
| Theory falsification with uncertainty | "Even accounting for error bars, theory X is dead" | Medium | Requires careful interval reasoning |
| Uncertainty propagation: multiplication | `δ(a*b) = |a|*δb + |b|*δa + δa*δb` | Medium | Already proved in `CertifiedApprox.mul` but needs bound inputs |
| `TestablePrediction` typeclass | Reusable pattern for any "theory predicts bound" scenario | Medium | Design after concrete examples |
| Connection to `CertifiedApprox` | Bridge between computed predictions and experimental data | Medium | Unifies two approaches to uncertainty |
| Docstrings with physics context | Every definition explains the physics, not just the math | Low | Essential for PhysProof's educational mission |
| Dashboard integration | Validation results visible on physproof.thisness.us | Low | Follow existing `@dashboard` YAML pattern |

## Anti-Features

Features to explicitly NOT build.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| `Decidable` for `ℝ` comparisons | Impossible in Mathlib; `ℝ` is not computably ordered | Use `Prop`-valued statements proved by tactics |
| Statistical hypothesis testing | Too complex, orthogonal to formal verification | State consistency as interval containment, not p-values |
| Automatic unit conversion | Would require a general conversion framework | Manually convert to natural units in `ExperimentalData.lean` |
| Floating-point arithmetic | Unsound, not formally verified | Use `ℚ` (exact rational arithmetic) throughout |
| `native_decide` for real comparisons | Requires external ComputableReal dependency | Use squaring trick + `norm_num` + `linarith` |
| General numerical integration | Far beyond scope | Use `CertifiedApprox` for specific values if needed |
| Error bar visualization | Dashboard concern, not Lean concern | Let the dashboard render uncertainty intervals |

## Feature Dependencies

```
Measurement.lean → Consistency.lean → BellTest.lean
                 → Falsifiability.lean → BellTest.lean
                                       → BekensteinTest.lean
ExperimentalData.lean → BellTest.lean
                      → BekensteinTest.lean
BellTheorem.lean (existing) → BellTest.lean
BekensteinBound.lean (existing) → BekensteinTest.lean
```

## MVP Recommendation

Prioritize:
1. `Measurement` structure with `consistentWith` (table stakes)
2. Hensen 2015 CHSH data encoding (table stakes)
3. `hensen_consistent_with_qm` + `hensen_violates_lhv` (the showcase)
4. Falsifiability theorem connecting them (differentiator)

Defer:
- Bekenstein validation: requires pi-comparison work (Phase 3)
- `TestablePrediction` typeclass: generalize after concrete examples (Phase 4)
- Multiplication uncertainty propagation: not needed for Bell test (Phase 4)
- Connection to `CertifiedApprox`: bridge later (Phase 4)

## Sources

- PhysProof `BellTheorem.lean`: The template. CHSH inequality + QM violation + Bell's theorem.
- PhysProof `CertifiedApproximation.lean`: Error propagation proofs already done.
- [Hensen et al. 2015](https://doi.org/10.1038/nature15759): Loophole-free Bell test, S = 2.42 +/- 0.20
- [Aspect et al. 1982](https://doi.org/10.1103/PhysRevLett.49.1804): First CHSH violation, S = 2.70 +/- 0.015
