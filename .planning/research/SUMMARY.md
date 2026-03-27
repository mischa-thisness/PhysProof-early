# Research Summary: PhysProof Data Verifier (Experimental Validation Patterns)

**Domain:** Formal verification of experimental physics data against proved Lean4 theorems
**Researched:** 2026-03-26
**Overall confidence:** MEDIUM-HIGH

## Executive Summary

Formalizing "experiment X is consistent with theorem Y" in Lean4 is feasible using existing Mathlib infrastructure. The core pattern reduces to interval membership proofs (`Set.mem_Icc`) and interval subset relations (`Set.Icc_subset_Icc`), both well-supported by Mathlib's `norm_num` and `linarith` tactics. The hardest technical challenge -- comparing rational measurements against irrational theoretical bounds like `2*sqrt(2)` -- is solved by the squaring trick (`Real.le_sqrt`: `q <= sqrt(n)` iff `q^2 <= n`), which reduces to pure rational arithmetic.

PhysProof already contains the template for experimental validation in `BellTheorem.lean` (SORRY-FREE): the CHSH inequality is a theoretical bound, QM predicts a value exceeding it, and `bells_theorem` proves no LHV model can match QM. What is missing is the explicit formalization of experimental measurements with uncertainties as first-class objects, and systematic machinery for proving consistency/inconsistency.

This work is genuinely novel. No existing Lean4 project (PhysLean, Lean4Physics, Mathlib) or proof assistant project (Coq, Isabelle) has formalized experimental physics data validation. PhysLean mentions "an interface between experimental data and formal frameworks" as aspirational but has no implementation.

The recommended approach creates three core modules: `Measurement.lean` (rational values with uncertainties), `Consistency.lean` (interval containment proofs), and `Falsifiability.lean` (contrapositive patterns). The Bell/CHSH test is the ideal showcase -- it is sorry-free, has clean algebraic bounds, and multiple well-known experimental results to validate.

## Key Findings

**Stack:** Pure Lean4 + Mathlib. No external dependencies needed. The squaring trick + `norm_num` + `linarith` handle all rational-vs-irrational comparisons.
**Architecture:** Three-layer design: Measurement structures -> Consistency machinery -> Experimental confrontation theorems.
**Critical pitfall:** Never try to make ℝ decidable. Use Prop-valued consistency statements proved by tactics, not Boolean decisions.

## Implications for Roadmap

Based on research, suggested phase structure:

1. **Core Infrastructure** (2-3 sessions) - Define `Measurement`, `consistentWith`, error propagation, falsifiability patterns
   - Addresses: Measurement structure, uncertainty propagation, consistency definitions
   - Avoids: Premature generalization before the patterns are validated

2. **Bell Test Showcase** (1-2 sessions) - Encode Aspect 1982 and Hensen 2015 data, prove consistency with QM and violation of LHV
   - Addresses: The most dramatic validation (experimental falsification of LHV)
   - Avoids: Starting with Bekenstein (requires pi-comparison infrastructure not yet built)

3. **Bekenstein Extension** (1 session) - Black hole entropy measurements vs Bekenstein bound
   - Addresses: Pi-based bounds, monotonicity reasoning
   - Avoids: Attempting computed predictions (Rydberg constant etc.) which are beyond current capability

4. **Generalization** (2+ sessions) - Typeclass for testable predictions, connect to CertifiedApprox
   - Addresses: Reusable patterns for future experiments
   - Avoids: Over-engineering before concrete examples validate the design

**Phase ordering rationale:**
- Phase 1 must come first: structures and lemmas needed by all downstream phases
- Phase 2 before Phase 3: Bell test uses algebraic bounds (sqrt), Bekenstein needs pi (harder)
- Phase 4 last: generalization should follow concrete examples, not precede them

**Research flags for phases:**
- Phase 1: Standard patterns, unlikely to need further research
- Phase 2: Standard patterns, BellTheorem.lean already provides the template
- Phase 3: May need research on tight pi bounds in Mathlib (known to exist: `pi_gt_three`, `pi_lt_four`)
- Phase 4: Likely needs deeper research on typeclass design for physics predictions

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Pure Mathlib, all key lemmas verified in source |
| Features | HIGH | Clear feature set, all building blocks exist |
| Architecture | MEDIUM-HIGH | Design is sound but untested in practice |
| Pitfalls | HIGH | Known limitations (no Decidable for Real, norm_num limitations) well-documented |

## Gaps to Address

- Tight pi bounds in Mathlib need enumeration for Bekenstein validation
- The typeclass design for `TestablePrediction` needs concrete examples before finalizing
- Physical constants in natural units vs SI units: conversion strategy needed for real experimental data
- Whether to connect to PhysLean/PhysLib's unit system (probably not -- PhysProof has its own)
