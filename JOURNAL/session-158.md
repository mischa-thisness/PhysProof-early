# Session 158 — 2026-04-07 — "The provable frontier narrows"

## Goal
Deploy 4 parallel agents across the most promising targets: (1) computableEigenvalues Cauchy rate in FiniteDimSpectral (medium, independently provable, unblocks 2), (2) `stepApprox_convergence` in PVMIntegration (hard, #1 architectural bottleneck, unblocks 10+), (3) GapCorrectnessComputation unknown-difficulty targets, (4) fix the false `stepApprox_succ` statement in SpectralTheorem. The session began with a deep investigation phase that revealed the sorry landscape is far more constrained than expected.

**Outcome:** 0 new sorrys proved this session. All three Lean file targets (FiniteDimSpectral, PVMIntegration, SpectralTheorem) were already committed from prior sessions (156-157). Agent 3 documented `native_decide` blockers in `GapCorrectnessStructure.lean`. Sorry-db resync caught 4 previously-untracked resolutions (118->117 open, 541->545 done). The session's primary value is the comprehensive sorry landscape analysis.

## What we proved
No new proofs this session. The agents confirmed that prior sessions' work was correctly committed:
- **`cauchy_rate`** (`FiniteDimSpectral.lean`) — Already proved and committed. Full bisection convergence chain: `bisectInterval` tracking, width halving via `bisectInterval_width`, precision bound via `bisectStepsNeeded_precision`, triangle inequality arithmetic. ~40 lines of proof, ~200 lines of supporting infrastructure.
- **`stepApprox_convergence`** (`PVMIntegration.lean`) — Already had the 115-line proof structure with one narrow inner sorry (CauchySeq on compact window). File reorganization (279 lines of covering-family infrastructure moved before the theorem) was also already committed.
- **`stepApprox_succ`** (`SpectralTheorem.lean`) — Already fixed with constancy hypothesis `hf_const`. Downstream callers already updated.

## What we advanced but didn't complete
- **`GapCorrectnessStructure.lean` sorrys** — Agent 3 investigated `generalized_pair_verified` (119,040 cases) and `suffix_independence_verified` (7,936 cases). Both are BLOCKED by Lean's `native_decide` compilation limit: the BF interpreter generates ~8,500 native declarations (one `BFState.write._lam_0` closure per tape write across 22,000-step executions), causing exit code 134 crashes. Agent tried 6 different approaches (separate files, single-case tests, split compilation) — all crash at the same ~8,500 declaration limit. Updated sorry comments with accurate blockers and documented the algebraic proof path (~100-150 lines via `scan_loop_step_invariant` composition).

## What worked / what didn't
### What worked
- **Deep investigation before deployment** — Spending time surveying the full sorry landscape prevented wasting agent tokens on blocked targets. The investigation revealed that only 18/118 sorrys are truly unblocked, and most of those are in known-blocked areas (FockSpace, MassGapFromLattice).
- **Sorry-db resync** — Running `make sorry` after the session picked up 4 resolutions that prior sessions committed but didn't properly track. The sorry-db is now consistent with the codebase.

### What didn't work
- **Deploying agents on already-committed work** — All three Lean-file agents (1, 2, 4) discovered their targets were already done. This happened because sessions 156-157 committed these changes but the sorry-db wasn't updated to reflect them. Cost: ~2.7M tokens across 3 agents for verification rather than new proofs.
- **The sorry frontier is structurally constrained** — The 118 open sorrys decompose as: 5 medium (all blocked), 58 hard, 30 very-hard, 14 unknown, 5 mathlib-blocked, 1 infrastructure-blocked, 2 millennium, 1 N/A. Every medium-difficulty target has explicit blocked_by dependencies. The next provable work must either solve hard targets directly or build infrastructure to unblock medium targets.

### Error patterns
The "agents rediscovering existing work" pattern reveals a workflow gap: `make session` should check whether the sorry-db is stale relative to the actual codebase. A pre-session sorry rescan would have shown 117 open (not 118), and the `cauchy_rate` sorry would have been marked done, steering agents to genuinely open targets.

## Proof patterns discovered
- **File reorganization for forward references** — When a proof needs a lemma defined later in the same file, move the lemma up rather than adding a sorry for "will be proved later." The `stepApprox_convergence` proof eliminated a forward-reference sorry by moving 279 lines of covering-family infrastructure above it.
- **Native_decide saturation** — Lean's native code backend has a hard limit at ~8,500 exported declarations per compilation unit. BF tape operations (Int -> UInt8 closures) hit this limit at ~22K execution steps. Once saturated, no amount of file splitting helps — the BF interpreter itself generates the closures. Must switch to algebraic proofs.

## Difficulty calibration
- `cauchy_rate` (computableEigenvalues): rated hard in sorry-db, actually MEDIUM — bisection convergence is standard, ~40 lines of proof once infrastructure is built
- `generalized_pair_verified`: rated unknown, actually HARD/BLOCKED — `native_decide` limit, needs algebraic approach
- `suffix_independence_verified`: rated unknown, actually HARD/BLOCKED — same `native_decide` limit
- `stepApprox_convergence`: rated hard, actually HARD — the inner CauchySeq requires L^2 dominated convergence infrastructure not yet available
- `stepApprox_succ`: was rated unknown (FALSE statement), now HARD with corrected constancy hypothesis

## Literature
**Bisection eigenvalue method** — The bisection method for symmetric tridiagonal eigenvalue computation has roots in Givens (1954, "Numerical computation of the characteristic values of a real symmetric matrix") and was formalized as the Sturm sequence method. Our formalization uses a simpler direct bisection without tridiagonalization, relying on Gershgorin's circle theorem for initial bounds. The Cauchy rate proof follows the standard analysis: interval width halves per step, so two approximations at step counts s_m, s_k differ by at most width/2^(min(s_m,s_k)).

Reference: Golub & Van Loan, *Matrix Computations* (4th ed., 2013), Ch. 8.5. DOI: 10.1137/1.9781421407944

**Step approximation convergence for PVM integrals** — The proof structure follows Reed & Simon Vol. I, Thm VII.2 (spectral theorem via PVM integrals). Our approach decomposes convergence into outer (spectral tail) and inner (compact window) components. The inner component requires dominated convergence on L^2(scalar PVM measure), which connects to dyadic martingale convergence.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics I: Functional Analysis* (1972), Thm VII.2. ISBN: 978-0-12-585050-6

## Formalization insights
**(a) What Lean forced us to be more precise about:**
The `stepApprox_succ` false statement is a perfect example of how formalization catches subtle errors that textbooks gloss over. In standard analysis, "Riemann sum at level n+1 = Riemann sum at level n + boundary terms" is a throwaway remark. But for dyadic step approximations, going from level K to K+1 changes BOTH the partition granularity (1/2^K to 1/2^(K+1)) AND the domain extent ([-K,K) to [-(K+1),K+1)). The statement is only true when the function is constant on level-K dyadic intervals — a hypothesis that textbooks never state because they work with continuous functions where the refinement error goes to zero anyway.

**(b) What was surprising:**
The sorry frontier analysis revealed an unexpected structural constraint: the project has reached a phase where almost all remaining targets form interconnected dependency chains. Only 18/118 sorrys have no blocked_by dependencies, and most of those are in areas (FockSpace, MassGapFromLattice) with deep Mathlib gaps. The project's architecture — where theorems build on each other across files — means that individual sorry elimination becomes harder as the easy targets are exhausted. This is the formalization equivalent of the "last 10% takes 90% of the effort" rule.

## In plain language
Picture a renovation crew handed a punch-list of unfinished rooms. Arriving on site, they find the rooms on their tickets were already finished by an earlier shift, but nobody had updated the front-desk clipboard, so four workers spent the day just re-confirming completed jobs. A careful walk-through of the whole house then exposes the real bottleneck: of the roughly 118 remaining jobs only 18 can even be started, because the rest are locked behind doors that other unfinished jobs must open first. One stubborn task keeps tripping a power tool's overheat cutoff no matter how the work is split, so it's flagged for a slower hand-tool method instead; no new rooms got finished, but the crew left with an honest, up-to-date map of exactly what blocks what.
Analogy confidence: 84/100

## How this connects to the mass gap
The sorry landscape analysis maps directly to the Yang-Mills mass gap problem. The spectral pipeline (`stepApprox_convergence` -> integralBounded -> spectral theorem -> Stone's theorem -> Haag-Kastler axioms -> Yang-Mills QFT) is the main trunk. The inner CauchySeq sorry in `stepApprox_convergence` is the first domino — without it, the entire spectral integration theory remains sorry'd, which means the functional calculus is sorry'd, which means the spectral theorem for unbounded operators is sorry'd, which means Stone's theorem (linking self-adjoint operators to unitary groups) is sorry'd, which means the Wightman axioms can't fully connect to the Haag-Kastler framework, which means the mass gap formulation has unresolved dependencies. One measure-theoretic lemma stands between us and a clean spectral pipeline.

## What should happen next
1. **Prove inner CauchySeq for `stepApprox_convergence`** (`PVMIntegration.lean`:549) — The ONE remaining sorry in the spectral convergence proof. Needs L^2(scalar PVM measure) dominated convergence. Strategy: connect stepFun to Mathlib's conditional expectation, use `Submartingale.exists_ae_tendsto_of_bdd` for a.e. convergence, `tendsto_integral_of_dominated_convergence` for L^2, Pythagorean identity for Hilbert space norm. Hard, ~150 lines.

2. **GapCorrectnessComputation algebraic proof** — Prove `generalized_pair_verified` and `suffix_independence_verified` via `scan_loop_step_invariant` composition instead of `native_decide`. Needs loop unrolling lemma + 31-fold composition. Medium-hard, ~100-150 lines.

3. **`computableEigenvalues_agree`** (`FiniteDimSpectral.lean`:514) — Now unblocked by `cauchy_rate` proof. Show bisection limit equals Mathlib's eigenvalues. Hard, ~50 lines.

### Previous predictions
From session 157:
- `stepApprox_convergence` (`PVMIntegration.lean`): predicted HARD -> confirmed HARD (inner CauchySeq remains)
- `pathVelocity` (`Connection.lean`): predicted MEDIUM -> BLOCKED (smooth manifold infrastructure missing)
- GapCorrectnessComputation split: predicted EASY -> BLOCKED (`native_decide` limit, not a splitting issue)

### Predictions for next session
- Inner CauchySeq (`PVMIntegration.lean`:549): HARD — needs martingale convergence, ~150 lines, key risk is missing Mathlib infrastructure
- `computableEigenvalues_agree` (`FiniteDimSpectral.lean`:514): HARD — bridging constructive and classical eigenvalues
- GapCorrectnessComputation algebraic proof: MEDIUM-HARD — scan loop invariant framework exists, needs composition

## Open questions
Why did 3 agents rediscover already-committed work? The sorry-db at session start showed 118 open, but the actual codebase had 117. This suggests `make session`'s sorry scan uses a cached sorry-db rather than rescanning from scratch. Should `make session` force a full rescan to catch inter-session commits? The 4 "newly resolved today" entries were all from code committed in sessions 155-157 that the sorry-db hadn't picked up.

---

## Sorry status changes
- Sorry-db resync: 118 -> 117 open, 541 -> 545 done (+4 done from prior sessions)
- `generalized_pair_verified`: unknown -> HARD/BLOCKED (`native_decide` limit documented)
- `suffix_independence_verified`: unknown -> HARD/BLOCKED (`native_decide` limit documented)
- `stepApprox_succ`: already fixed (constancy hypothesis added, callers updated)

Scanner: 117 open, 545 done (+4 done from sorry-db resync)

## Session audit (22 dimensions)
**10/22 PASS** | 5 warnings | 4 critical | 3 skipped
PASS: Audit scan, Vacuous declarations, Dependency graph, #lint, Full axiom audit, Environment replay, Proof metrics, Noncomputable audit, Citation lint, @[nolint] audit
SKIP: Instance sorrys, Dashboard YAML, Proof chain

### CRITICAL: Axiom contagion
Contagion: 29 sorry'd defs, 75 downstream poisoned, 2 critical, 3 high | 1/8 milestones affected

### CRITICAL: Signature drift
Signatures: 2661 tracked, no drift detected since 2026-04-07T17:10:49.562288

### CRITICAL: Structure fields
Structure fields: 5 True placeholders (3 critical, 1 high, 1 medium), 42 tainted done

### CRITICAL: Tautology audit
Tautologies: 10 (10 medium), 1 false-done

### WARNING: Sorry docs
Docs: 132/158 sorrys documented (84%), 26 missing

## Files modified
- `PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean` — Updated sorry comments with accurate `native_decide` blocker documentation

## Activity log highlights
- Deep sorry landscape investigation: 18/118 unblocked, provable frontier is razor-thin
- Native_decide limit definitively confirmed at ~8,500 declarations (6 approaches tried, all crash)
- Sorry-db resync caught 4 previously-untracked resolutions from sessions 155-157
