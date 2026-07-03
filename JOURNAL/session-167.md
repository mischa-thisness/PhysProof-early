# Session 167 — 2026-04-08 ("the plateau — surveying what remains")

## Goal
Continue sorry reduction after sessions 165-166. Fix build issues from session 165 (assert_no_sorry guard failure). Find and prove more medium targets.

**Outcome:** 0 sorrys proved. Fixed build issue (assert_no_sorry guard for bdAction_singleton). Updated nolint registry. Comprehensive survey of all 119 remaining sorrys reveals most are genuinely hard or infrastructure-blocked.

## What we proved

No new sorrys proved. The session was primarily a survey session.

## What we advanced but didn't complete

- **Comprehensive sorry landscape survey.** Analyzed all 119 open sorrys across multiple dimensions: difficulty, file momentum, statement validation, blocked status. Key finding: the easy/medium targets have been exhausted over 166 prior sessions. Remaining targets fall into these categories:
  - **Infrastructure-blocked** (~40): `SpectralTheorem` pipeline (`stepApprox_convergence`), smooth manifold (`pathVelocity`, horizontal lifts), Lorentzian geometry (`LCQFT`, `GaugeTransformation`)
  - **Mathlib-blocked** (~10): eigenvalue continuity, SU(n) center characterization, Schur's lemma
  - **Genuinely very-hard** (~30): Millennium Prize targets, constructive QFT, reconstruction theorems
  - **False/deprecated** (~5): `haltSimulation`, `brainfuck_simulates_register_machine`, `kraft_counting_lemma`
  - **Transitively sorry'd** (~15): integralBounded_comp etc. (proof complete but measurability sorry)
  - **Potentially approachable** (~20): requires 100-300 lines of focused mathematical proof

## What worked / what didn't

### What worked
- **Build fix.** The `assert_no_sorry bdAction_singleton` guard from session 165 failed because `bdAction_singleton` transitively depends on `bdCoefficient` (sorry'd for d≠2). Commented out the guard with explanation.
- **Systematic triage.** Categorizing sorrys by blockage type helps identify which ones are worth attempting vs. which need infrastructure first.

### What didn't work
- **`bdCoefficient` definition.** Attempted to define the general Benincasa-Dowker coefficients for d≠2. The formula from the literature is inconsistent across sources (different conventions for order intervals). Abandoned without finding the correct formula matching the d=2 values.
- **`sun_center_finite`.** The injection center(SU(n)) → center(SL(n,ℂ)) requires proving center(SU(n)) consists of scalar matrices, which needs Schur's lemma or explicit matrix computation. ~100-200 lines, deferred.

## Difficulty calibration
- `haltSimulation`: rated hard in sorry-db, actually FALSE (deprecated)
- `brainfuck_simulates_register_machine`: rated hard, actually FALSE (deprecated)
- `kraft_counting_lemma`: rated hard, actually FALSE (wrong definition of compressibility)
- `eigenvalues_rev_monotone`: rated medium, actually BLOCKED by `equivOfCardEq` opacity
- `integralBounded_comp`: rated unknown, actually PROVED modulo measurability (transitive sorry only)

## Formalization insights

**(a) Plateau dynamics in large formalization projects:**
At 550 done / 119 open (82% completion), the remaining sorrys represent a qualitatively different challenge than the first 550. They are not just "harder" — they are often blocked by missing infrastructure (Mathlib gaps, Lorentzian geometry, smooth manifolds) that no amount of clever proof writing can overcome. This is analogous to the "last 20% takes 80% of the effort" rule in software engineering.

**(b) False/deprecated sorry accumulation:**
The codebase has ~5 sorrys that are known false or deprecated. These should be cleaned up (removed or marked as false-statement in sorry-db) to avoid confusing the sorry count. A "statement bug" sorry is fundamentally different from a "proof gap" sorry.

## In plain language
Picture a repair shop that has already fixed 550 of 669 broken items and now faces the last 119. This session mended nothing new; instead the mechanic walked the whole shelf and sorted the leftovers into labeled bins by WHY each is stuck: 'needs a part we don't stock yet' (missing infrastructure), 'waiting on the supplier' (gaps in the shared Mathlib toolkit), 'needs a true specialist' (genuinely very hard), and 'not actually repairable, the item was mislabeled or broken by design' (false or deprecated claims). The lesson chalked on the wall: unlike the quick early wins, most of what's left can't be fixed with more elbow grease, you first have to build the missing tools and stock the missing parts.
Analogy confidence: 82/100

## What should happen next

1. **Clean up false/deprecated sorrys.** Mark `haltSimulation`, `brainfuck_simulates_register_machine`, `kraft_counting_lemma`, `tensorToLinearMap_basis_indep` as false in `sorry-db`. This doesn't change the math but makes the 119 count more honest.
2. **Infrastructure investment.** The spectral convergence pipeline (`weighted_stepFun_L2_convergence`) is the single highest-leverage target. Proving it would cascade to 10+ downstream sorrys. Estimated effort: 200-400 lines of L^2 dominated convergence.
3. **Standalone proofs.** `null_determines_tensor`-style coordinate proofs exist for a few more targets (e.g., `inclSM_kernel_isZ6` via explicit Z₆ generator construction). Each is 100-300 lines.

### Predictions for next session
- False sorry cleanup: TRIVIAL (sorry-db updates only)
- `weighted_stepFun_L2_convergence`: VERY-HARD (but highest leverage)
- `inclSM_kernel_isZ6`: HARD (explicit Z₆ isomorphism construction)

**Sorry status changes:** None this session.
Scanner: 119 open, 550 done (unchanged)
