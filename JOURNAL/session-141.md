# Session 141 — 2026-04-03 (Parallel: 12 agents)

## Goal
Autonomous overnight parallel proof session targeting 35+ sorrys across 13 files. Focus on high-impact targets from `AUDIT-ACTIONS.md` and top proof targets ranked by dependency score.

## What we proved

### Agent 2: CPTTheorem.lean
- `CPTOperator.preserves_norm` — 5 lines. Antiunitary gives inner(Θx,Θx)=inner(x,x), then `inner_self_eq_norm_sq_to_K` converts to ℂ, `exact_mod_cast` to ℝ, `pow_left_inj₀` extracts equality.

### Agent 6: WightmanAxioms.lean
- `isNonGaussian_implies_field_nonzero` — NEW THEOREM (correcting buggy `isNonGaussian_implies_isNontrivial`). Contrapositive: if all fields annihilate vacuum → W_n=0 for n≥1 by induction+linearity → W4^c=0, contradicting non-Gaussian. Sorry-free (#print axioms clean).
- `applyFieldOps_vacuum_zero` — supporting lemma
- `smearedWightman_vanishes_of_fields_annihilate` — supporting lemma

### Agent 11: `WickRotation.lean`
- `wick_rotation_wightman_to_schwinger` — 5 lines. Factors through `Wightman_massGap_implies_OS_massGap` from `Reconstruction.lean`. Note: transitively depends on sorry'd upstream theorem.

### Agent 5 (salvaged): ThermodynamicLimit.lean
- `geometric_cauchy_bound` — 29 lines. Telescoping via `dist_le_Ico_sum_dist` + geometric partial sum bound via `geom_sum_Ico_le_of_lt_one`. Key: exp(-mk) = exp(-m)^k via `exp_nsmul` factoring.

### Agent 9 (salvaged): FiniteDimSpectral.lean
- Added computable eigenvalue infrastructure: `leadingMinorSeq`, `signChanges`, `countEigsBelow`, `gershRadius`, `eigLowerBound`, `eigUpperBound`, `bisectNth`, `eigApprox`. All computable definitions (no sorry in bodies).

### Agent 1 (salvaged): SpectralMeasure.lean
- Documented `norm_sq_stepApprox_diff_le` statement bug (RHS only measures annular contribution, but LHS includes inner refinement term)
- Expanded assert_no_sorry guards for 15+ additional proved lemmas

## What we advanced but didn't complete

### Statement bugs found (3)
- `isNonGaussian_implies_isNontrivial` (`WightmanAxioms.lean`:826) — FALSE. Counterexample: 1-dim Hilbert space with `fieldMap`=scalar mult. Non-Gaussian but trivial.
- `massGap_equivalence` (`WickRotation.lean`:252) — FALSE. Takes unrelated (wightman, os) as independent params with no Wick rotation link.
- `norm_sq_stepApprox_diff_le` (SpectralMeasure.lean:640) — FALSE. RHS 4C²(‖E_m x‖² - ‖E_n x‖²) insufficient for inner refinement term.

### Infrastructure gaps found (2)
- `exponential_decay_implies_spectral_gap` — needs Lieb-Robinson bounds, local observable construction (Hastings-Koma 2006)
- `logSobolev_implies_spectral_gap` — `LogSobInequality` disconnected from Ham/E, needs enrichment

### Rate-limited agents (8 of 12)
Agents 1, 3, 4, 5, 8, 9, 10, 12 hit API rate limits (~8 min into work). Salvaged uncommitted work from agents 1, 5, 9 (ThermodynamicLimit proof, FiniteDimSpectral infrastructure, SpectralMeasure documentation).

### PVMBridge (Agent 12) — partial
- Corrected `bounded_spectral_theorem` statement (old version incorrectly implied T=I)
- Added `id_bdd_on_spectrum` helper
- Build errors in corrected version — not merged

## Session audit (21 dimensions)

From session briefing:
1. **Audit scan**: 25 findings (0 critical, 0 high, 4 medium)
2. **Vacuous declarations**: 44 (41 high, 3 medium) — intentional placeholders
3. **Axiom traces**: All 5 milestone theorems CLEAN (no sorryAx)
4. **Axiom contagion**: 28 sorry'd defs, 55 downstream poisoned, 2 critical
5. **Dependency graph**: 2296 issues (mostly dangling refs from short names)
6. **Signature drift**: 0 drift detected
7. **Sorry docs**: 85% coverage (160/188)
8. **@[csimp] scan**: 1 declaration, 71 `native_decide`
9. **#lint**: 236 errors in 3202 declarations (17 linters)
10. **Import hygiene**: 42 nuclear imports
11. **Full axiom audit**: 7212 declarations, 125 sorry in proof term, 0 false-done
12. **Environment replay**: 0 errors
13. **Proof metrics**: 3605 proved, avg depth 31
14. **Noncomputable audit**: L1=0, L2=40, L3=352
15. **Structure field audit**: 5 True placeholders (3 critical)
16. **Tautology audit**: 11 (2 high, 9 medium), 1 false-done
17. **Instance sorry audit**: 5 instances, 15 sorry'd fields (4 critical)
18. **Vacuous axiom audit**: 9 structures, 25 bare Prop fields (5 critical)
19. **Citation lint**: 69% coverage (126/182)
20. **Dashboard YAML lint**: 135/140 valid
21. **Proof chain lint**: 4 mismatches

## Sorry status changes
- `CPTOperator.preserves_norm`: open → **done** (Agent 2)
- `isNonGaussian_implies_field_nonzero`: NEW → **done** (Agent 6, replaces buggy isNonGaussian_implies_isNontrivial)
- `wick_rotation_wightman_to_schwinger`: open → **done** (Agent 11)
- `geometric_cauchy_bound`: open → **done** (Agent 5, salvaged)

Scanner: 130 open, 504 done (was 133/501)

## In plain language
Picture a night shift where a dozen locksmiths each grab one stuck lock from a big bin and try to cut a working key. A few succeed and hand back opened locks, but the more valuable discovery is that three of the locks have no keyhole at all: they were mislabeled as fixable, so no key could ever open them, and catching that spares everyone from filing keys for them in future shifts. Most of the crew runs out of daylight partway through and has to down tools, yet the foreman rescues one nearly-finished key by swapping a single wrong file for the right one.
Analogy confidence: 80/100

## What should happen next
1. **Fix the 3 statement bugs**: `isNonGaussian_implies_isNontrivial` needs replacement (done — new theorem added), `massGap_equivalence` needs `WickRotation` link hypothesis, `norm_sq_stepApprox_diff_le` needs correct RHS formulation
2. **AUDIT-ACTIONS C1-C6 remain critical**: adjoint contagion (34 downstream), freeScalarField milestone, FockSpace CompleteSpace instances, SU(3)/SU(5) instances, True placeholder smoothness fields, vacuous axiom structures
3. **SpectralMeasure top priority**: `integralDomain_dense` and `cauchySeq_truncIntegrals` (each unblocks 6) — statement bug in `norm_sq_stepApprox_diff_le` is now documented, work can proceed via alternative bounds
4. **FiniteDimSpectral correctness proofs**: computable infrastructure is in place, now prove `computableEigenvalues_agree` and `gapDetector_agrees`

## What worked / what didn't
**Worked:**
- Parallel agents found 3 statement bugs — high-value findings that prevent wasted effort in future sessions
- Salvaging uncommitted worktree work recovered 1 additional proof (geometric_cauchy_bound) and valuable infrastructure
- File-disjoint agent partition meant zero merge conflicts (except CPTTheorem which was untracked → added)
- Agent 6's contrapositive approach for isNonGaussian_implies_field_nonzero is elegant — avoids the broken original statement

**Didn't work:**
- 8/12 agents hit rate limits (~8 min in). The 20x subscription budget was exhausted faster than expected with 12 parallel agents. Future: use 6-8 agents instead of 12 to stay within limits.
- Agent 7 (CorrelationDecay) found infrastructure gaps making both sorrys impossible — these need upstream structure enrichment, not proof attempts

## Proof patterns discovered
- **exp_nsmul factoring for geometric series**: exp(-mk) = exp(-m)^k via `show (↑k : ℝ) * (-m) = ↑k • (-m) from (nsmul_eq_mul k (-m)).symm` then `Real.exp_nsmul`. Apply: any exponential decay Cauchy argument.
- **Contrapositive for non-Gaussian nontriviality**: If all fields annihilate vacuum → all W_n = 0 → W4^c = 0, contradicting non-Gaussian. Apply: any QFT nontriviality argument from correlation properties.
- **Antiunitary norm preservation**: inner(Θx,Θx) = inner(x,x) from antiunitary property, then `inner_self_eq_norm_sq_to_K` + `exact_mod_cast` + `pow_left_inj₀`. Apply: any antiunitary operator isometry proof.

## Difficulty calibration
- `CPTOperator.preserves_norm`: rated easy, actually easy — 5 lines, straightforward
- `isNonGaussian_implies_isNontrivial`: rated trivial, actually false — statement bug, needed new theorem
- `wick_rotation_wightman_to_schwinger`: rated hard, actually easy — factors through existing upstream
- `geometric_cauchy_bound`: rated medium, actually medium — 29 lines, needed exp_nsmul factoring
- `massGap_equivalence`: rated hard, actually false — statement bug, missing hypothesis
- `norm_sq_stepApprox_diff_le`: rated unknown, actually false — statement bug, incorrect bound
- `exponential_decay_implies_spectral_gap`: rated hard, actually blocked — infrastructure gap
- `logSobolev_implies_spectral_gap`: rated hard, actually blocked — structure disconnected from spectrum

## Literature
- Jost, R. (1957). "Eine Bemerkung zum CTP Theorem." *Helv. Phys. Acta* 30, 409-416. — CPT theorem, our preserves_norm is one consequence of antiunitary structure.
- Reed, M. & Simon, B. (1972). *Methods of Modern Mathematical Physics*, Vol. I. Academic Press. — SpectralMeasure convergence, the norm_sq_stepApprox_diff_le statement bug reveals a subtlety in the decomposition of PVM step approximation errors.
- Osterwalder, K. & Schrader, R. (1973). "Axioms for Euclidean Green's functions." *Comm. Math. Phys.* 31, 83-112. — Wick rotation bridge, our proof factors through OS reconstruction.
- Parlett, B.N. (1998). *The Symmetric Eigenvalue Problem*. SIAM Classics. — Bisection via leading principal minor sign changes for FiniteDimSpectral.
- Hastings, M.B. & Koma, T. (2006). "Spectral gap and exponential decay of correlations." *Comm. Math. Phys.* 265, 781-804. — Required for exponential_decay_implies_spectral_gap, not yet formalized.

## Formalization vs. textbook
- **CPT norm preservation**: Textbooks treat this as obvious from antiunitarity. Lean requires explicit chain: antiunitary → inner product identity → norm_sq equality → cast to ℝ → square root extraction. The cast chain (ℂ → ℝ) is the non-trivial part.
- **Non-Gaussian nontriviality**: The textbook statement "non-Gaussian implies nontrivial" is FALSE in full generality. The counterexample (1-dim Hilbert space with scalar multiplication as field map) is trivial but violates the informal assumption that "nontrivial" means "not proportional to identity." Lean forces the distinction between `isNontrivial` (field operators not proportional to vacuum) and `field_nonzero` (field operators not all annihilating vacuum).
- **Wick rotation**: The equivalence of mass gap across formulations requires a WickRotation structure linking the theories — you can't state it for arbitrary unrelated theories.

## Formalization insights
- **Statement bugs are high-value finds.** 3 of 35 targeted sorrys turned out to have false statements. Each saves future sessions from attempting impossible proofs. The rate (~8%) suggests systematic statement review should precede proof campaigns.
- **Rate limit management matters for parallel sessions.** 12 agents × deep mathematical reasoning exhausted the budget fast. The sweet spot seems to be 6-8 agents for a 5-hour 20x subscription budget.
- **Salvaging uncommitted worktree work is worthwhile.** The geometric_cauchy_bound proof was 90% complete when the rate limit hit — fixing the one broken lemma reference (`exp_natCast_mul` → `exp_nsmul`) took 5 minutes and recovered a real proof.
