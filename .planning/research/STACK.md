# Technology Stack

**Project:** PhysProof Data Verifier (Experimental Validation Patterns)
**Researched:** 2026-03-26

## Recommended Stack

### Core Framework
| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Lean 4 | (project toolchain) | Proof assistant | Already the PhysProof foundation |
| Mathlib | v4.29.0-rc6 | Mathematical library | Provides `Set.Icc`, `Real.sqrt`, `norm_num`, `linarith` |

### Key Mathlib Modules
| Module | Version | Purpose | Why |
|--------|---------|---------|-----|
| `Mathlib.Order.Interval.Set.Basic` | current | `Set.Icc`, `Icc_subset_Icc` | Core interval containment lemmas |
| `Mathlib.Order.Interval.Set.Defs` | current | `mem_Icc` | Interval membership decomposition |
| `Mathlib.Data.Real.Sqrt` | current | `Real.le_sqrt`, `Real.sqrt_le_left` | Rational-vs-irrational comparison via squaring |
| `Mathlib.Tactic.NormNum.RealSqrt` | current | `norm_num` for perfect square roots | Evaluates `sqrt(4)=2`, `sqrt(9/4)=3/2` |
| `Mathlib.Tactic.Linarith` | current | Linear arithmetic | Closes most numerical inequalities |
| `Mathlib.Tactic.Positivity` | current | Positivity certification | Proves `0 < 2*pi*R*E` etc. |
| `Mathlib.Data.Rat.Cast.Order` | current | `ℚ -> ℝ` cast preserving order | Bridges rational data to real bounds |
| `Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic` | current | `pi_pos`, `pi_gt_three` | Pi comparisons for Bekenstein |

### PhysProof Internal Dependencies
| Module | Purpose | Why |
|--------|---------|-----|
| `PhysProof.Physics.Quantum.BellTheorem` | CHSH inequality, Tsirelson bound | Provides the theoretical bounds to validate against |
| `PhysProof.Physics.Quantum.BekensteinBound` | Bekenstein bound | Provides `bekensteinBound` definition |
| `PhysProof.Foundations.ComputableAnalysis.CertifiedApproximation` | Error-certified rationals | Model for the `Measurement` structure |
| `PhysProof.Foundations.Units` | Dimensional analysis | Type-safe quantities |
| `PhysProof.Foundations.PhysicalConstants` | Physical constants | Constants for unit conversion |

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Real comparison | Squaring trick + `norm_num` | ComputableReal (`native_decide`) | External dependency, not in Mathlib, maintenance risk |
| Measurement type | Custom `Measurement` structure | Reuse `CertifiedApprox` | CertifiedApprox assumes the true value is known; measurements have unknown true values |
| Unit system | PhysProof's own `Units.lean` | PhysLean/PhysLib units | Different project, different conventions, unnecessary dependency |
| Pi bounds | Mathlib's `pi_gt_three`/`pi_lt_four` + manual tightening | CertifiedApprox for pi | Overkill for the initial validation module |

## No Additional Dependencies Required

The validation module needs ZERO new dependencies beyond what PhysProof already has. Everything is built from Lean4 + Mathlib + existing PhysProof infrastructure.

## Sources

- Mathlib source files: `Order/Interval/Set/Basic.lean`, `Data/Real/Sqrt.lean`, `Tactic/NormNum/RealSqrt.lean` (verified by direct reading)
- PhysProof source files: `BellTheorem.lean`, `CertifiedApproximation.lean`, `Units.lean` (verified by direct reading)
