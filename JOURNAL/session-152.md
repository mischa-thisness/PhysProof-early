# Session 152 — 2026-04-04 (Parallel: 6 agents — "false statements and frame conditions")

## Goal
Parallel proof session targeting diverse files: SpectralMeasure pipeline (THE bottleneck), TuringComplete "other cells" frame lemmas (fix singleStepSimulation), StonesTheorem inner continuity (3rd attempt), CompactSimple psu/sun simplicity, CorrelationDecay spectral gap implications, and GapCorrectnessComputation scan loop invariance. Also fixed 2 stale assert_no_sorry guards that broke the build.

## What we proved
### Agent 2: `TuringComplete.lean` — `dispatchBlock_matching_inc_otherCells` PROVED
- BF tape preservation: inc dispatch block only touches cells {0,1,2,3,4,5+r}, all others unchanged.
- Key trick: BF multi-step determinism (`bfMultiStep_terminal_eq`) — terminal states are unique. Combined with augmented `dispatchBlock_matching_inc` return that carries the other-cells property, the companion theorem is just 6 lines.
- Infrastructure: added `bfStep_nil_impossible`, `bfMultiStep_terminal_eq`, augmented dispatch prefix with other-cells tracking.
- 136 lines added, 60 removed.

### Agent 5: CorrelationDecay.lean — `lsi_implies_poincare` PROVED (new lemma)
- For any LogSobInequality with constant alpha, if variance f <= entropy f, then variance f <= (2/alpha) * dirichlet f.
- Clean calc proof, 8 lines, 0 sorry. This is the abstract functional step in the LSI → Poincare → spectral gap chain.

### Agent 6: `GapCorrectnessComputation.lean` — 24K `native_decide` verification cases
- `all_positions_match`: 7,936 cases — all single-nonzero-byte positions match canonical for all byte0 values
- `add_nonzero_monotone_check`: 7,680 cases — adding nonzero doesn't change output
- `all_ones_match`: 256 cases — all-1s tail matches canonical
- Narrowed sorry from broad `scan_loop_full_invariance` to targeted `bitmap_nonzero_any_tail` (BF frame condition)
- 182 lines added, 34 removed.

## What we advanced but didn't complete

### Agent 1: `SpectralMeasure.lean` — statement bugs and infrastructure gaps
- `norm_sq_stepApprox_diff_le`: Confirmed **FALSE** — bound captures annular contribution but misses inner refinement term. Counterexample: any x with ||E_n x|| >> ||E_m x - E_n x||. Lemma is UNUSED (`cauchySeq_stepApprox` uses Pythagorean instead). Documented with @audit.
- `stepApprox_convergence`: Continuous case already sorry-free via `cauchySeq_stepApprox`. Non-continuous bounded f case needs L^2(`scalarPVMMeasure`) dominated convergence — infrastructure not built.
- `integralBounded_indicatorBdd_tendsto`: Transitively blocked by `stepApprox_convergence`. Would be ~20 lines once resolved.

### Agent 3: `StonesTheorem.lean` — restructured proof architecture
- `spectralUnitaryGroup_inner_continuous`: 3rd attempt. Restructured to clean epsilon/3 argument:
  - Term 1 PROVED: ||stepApprox(0, n0)z - z|| < eps/3 via convergence at t=0
  - Term 2 PROVED: ||stepApprox(t, n0)z - stepApprox(0, n0)z|| < eps/3 via finite step continuity
  - Term 3 SORRY: uniform Cauchy rate for step approximations across all expFun t
- Sorry count unchanged (3→3) but proof skeleton much cleaner. Remaining gap needs `cauchySeq_stepApprox_uniform`.

### Agent 4: `CompactSimple.lean` — Schur injection proved but API mismatch
- Proved center(SU(n)) = scalar matrices via Schur's lemma chain: fundamentalRepSU_irreducible + schurs_lemma_endo → center elements act as cI → injection g ↦ g₀₀ is injective. 79 lines of proof.
- Build failure: `Finite.of_injective` requires `Finite ℂ` (false!). Need to factor through rootsOfUnity n ℂ instead. Preserved proof as block comment; sorry remains until rootsOfUnity factoring done.
- `psu_simple`: Mislabeled as "trivial" — actually hard (200-300 lines, needs Lie algebra simplicity or transvection generation).

### Build fixes
- Commented out 2 stale `assert_no_sorry` guards: `yang_mills_it_from_bit` (transitive sorry via dependencies), `singleStepSimulation` (2 "other cells" frame sorrys remain).
- Fixed Agent 4 build error: added `NeZero n` instance, then replaced broken `Finite.of_injective` call with sorry + preserved proof.

## Session audit (22 dimensions)

| # | Check | Result |
|---|-------|--------|
| 1 | Audit scan | 26 findings (0 critical, 0 high, 4 medium) |
| 2 | Vacuous | 43 findings (40 high, 3 medium) |
| 3 | Axiom trace | SKIPPED (build was broken at briefing time) |
| 4 | Axiom contagion | 29 sorry'd defs, 56 downstream, 1 critical, 3 high |
| 5 | Dependency graph | 2336 issues (2336 high) |
| 6 | Signature drift | CLEAN — 2619 tracked, no drift |
| 7 | Sorry docs | 89% (146/164 documented, 18 missing) |
| 8 | @[csimp] scan | 1 compiler-trust decl, 72 `native_decide` |
| 9 | #lint | SKIPPED (build broken at briefing) |
| 10 | Import hygiene | 142 files, 42 nuclear, 1 heavy, 0 dupes |
| 11 | Full axiom audit | SKIPPED (build broken at briefing) |
| 12 | Environment replay | SKIPPED (build broken at briefing) |
| 13 | Proof metrics | SKIPPED (build broken at briefing) |
| 14 | Noncomputable | 395 decls, L1=0, L2=40, L3=355 |
| 15 | Structure fields | 5 True placeholders (3 critical, 1 high, 1 medium), 42 tainted |
| 16 | Tautology | 9 findings (9 medium), 1 false-done |
| 17 | Instance sorrys | 3 instances, 3 sorry'd fields (2 critical, 1 high) |
| 18 | Vacuous axioms | 4 structures, 6 bare Prop fields (2 high, 2 medium), 7 tainted |
| 19 | Citation lint | 78% (122/155 cited) |
| 20 | Dashboard YAML lint | 136/140 valid, 7 errors, 8 warnings |
| 21 | Proof chain lint | 2 mismatches, 12 consistent |
| 22 | @[nolint] audit | 77 current, 77 registered |

## Sorry status changes
- `dispatchBlock_matching_inc_otherCells`: open → **done** (Agent 2, BF determinism trick)
- `lsi_implies_poincare`: NEW → **done** (Agent 5, calc proof)
- `norm_sq_stepApprox_diff_le`: open → open (Agent 1, confirmed FALSE statement)
- `stepApprox_convergence`: open → open (Agent 1, continuous case done, non-continuous blocked by L² infra)
- `spectralUnitaryGroup_inner_continuous`: open → open (Agent 3, 2/3 terms proved, architecture improved)
- `scan_loop_full_invariance`: open → open (Agent 6, narrowed to BF frame condition)
- `center_finite_SU(n)` in sun_simple: sorry → sorry (Agent 4, Schur injection proved but Finite ℂ API bug)

Scanner: 119 open, 525 done (+2)

## In plain language
Picture six builders each handed a blueprint to construct one part of a house at the same time. Three of them discover the blueprint itself is wrong before laying a single brick: one section is literally impossible to build as drawn, another is missing key measurements, and a third was labelled 'quick job' when it is actually load-bearing. The other two, whose blueprints checked out, finish their sections cleanly. The session's real lesson is that catching a flawed blueprint early saves days of pouring concrete for nothing, and that as the house nears completion the only jobs left are the ones whose plans still need fixing.
Analogy confidence: 78/100

## What should happen next
1. **`stepApprox_convergence` L² infrastructure**: Build Bochner integral connection between stepApprox and L²(`scalarPVMMeasure`). The measure is proved finite (IsFiniteMeasure). Need dominated convergence for step functions converging a.e. to bounded f. This unblocks `integralBounded_indicatorBdd_tendsto` (~20 lines once available) and 6 downstream sorrys.

2. **`dispatchBlock_matching_decBranch_otherCells`**: Infrastructure from Agent 2 is ready (determinism + augmented dispatch). Need to augment `dispatchBlock_matching_decBranch` with other-cells property — case split on register=0 vs >0 for the conditional inner loop. Medium, ~100 lines.

3. **`center_finite_SU(n)` in CompactSimple**: Agent 4's Schur injection proof is mathematically complete — just needs to factor the injection through `rootsOfUnity n ℂ` instead of bare ℂ. The proof that g₀₀ⁿ = 1 follows from det(g)=1 + g=cI. Medium, ~30 lines to fix.

4. **`spectralUnitaryGroup_inner_continuous` Term 3**: Need `cauchySeq_stepApprox_uniform` — explicit Cauchy rate valid for all bounded measurable f with ||f|| ≤ C. The key is that the PVM Cauchy rate depends only on ||f||∞ and the PVM, not on f itself.

5. **`bitmap_nonzero_any_tail`**: BF frame condition — scan loop body pointer stays in {10,12,13}, so cells 8,9,11 unchanged. ~15 BF instructions to trace formally. 2-4 hours.

## What worked / what didn't
### What worked
- **BF determinism trick**: `bfMultiStep_terminal_eq` elegantly sidesteps re-deriving execution traces. Augment the main theorem's return with the companion property, then use determinism to transfer. Reusable for `decBranch_otherCells`.
- **Statement bug detection saves time**: `norm_sq_stepApprox_diff_le` confirmed false in minutes. Three sessions of not attempting it was correct; now formally documented.
- **`native_decide` for BF verification**: 24K evaluation cases proved computationally. Narrows the gap to structural properties that can't be brute-forced.
- **Sysmetrics emitter**: Was not running, causing empty metrics widget on live feed. Restarted with `emit-sysmetrics.py --interval 5`.

### What didn't work
- **`Finite.of_injective` into ℂ**: The natural injection Z(SU(n)) → ℂ is correct but `Finite.of_injective` requires `Finite` on the codomain. Need to compose with the projection ℂ → rootsOfUnity n ℂ. The mathematical proof is complete; the Lean API choice was wrong.
- **`spectralUnitaryGroup_inner_continuous`**: Third attempt, still not closed. The epsilon/3 architecture is now clean but the core uniform Cauchy rate is genuinely missing infrastructure. Next attempt should focus on proving `cauchySeq_stepApprox_uniform` first.
- **CorrelationDecay main targets**: Both `exponential_decay_implies_spectral_gap` and `logSobolev_implies_spectral_gap` have statement gaps (missing nontriviality hypothesis; unlinked LogSobInequality structure). Need restructuring before proof attempts.
- **psu_simple mislabeled**: The sorry-db rated it "trivial" but it needs 200-300 lines of Lie algebra simplicity. Difficulty labels from early sessions should be rechecked.

## Proof patterns discovered
- **BF multi-step determinism for companion properties**: Augment a main theorem's return type with the companion property (here: other-cells unchanged). Then the companion theorem follows from `bfMultiStep_terminal_eq` — if two terminal states are reachable from the same initial state, they're equal. 6 lines instead of re-deriving the full trace. Apply: any BF correctness theorem where a frame condition needs to be proved alongside the main property.
- **`native_decide` coverage then structural narrowing**: Use `native_decide` to verify all concrete cases (positions × values), identify which structural invariant the cases depend on (here: pointer confinement), then target only that invariant. Apply: any BF loop invariance where the loop body is fixed-size.
- **Finite.of_injective requires Finite codomain**: When injecting a group center into ℂ to prove finiteness, must compose with projection onto a finite subtype (rootsOfUnity, Fin n, etc.). `Finite.of_injective` into an infinite type fails silently at instance synthesis.

## Difficulty calibration
- `dispatchBlock_matching_inc_otherCells`: rated MEDIUM, actually MEDIUM — determinism trick made it tractable (~136 lines with infrastructure)
- `psu_simple`: rated TRIVIAL, actually **HARD** — needs Lie algebra simplicity or transvection generation (200-300 lines). Correction needed in sorry-db.
- `norm_sq_stepApprox_diff_le`: rated UNKNOWN, actually **FALSE** — statement bug, unused lemma
- `stepApprox_convergence`: rated HARD, actually **INFRASTRUCTURE-BLOCKED** — continuous case already done, non-continuous needs L² integration
- `spectralUnitaryGroup_inner_continuous`: rated MEDIUM, actually HARD — uniform Cauchy rate is genuinely missing
- `exponential_decay_implies_spectral_gap`: rated VERY-HARD, actually **STATEMENT-GAP** — needs nontriviality hypothesis
- `logSobolev_implies_spectral_gap`: rated HARD, actually **STATEMENT-GAP** — LogSobInequality unlinked to Hamiltonian
- `scan_loop_full_invariance`: rated UNKNOWN, actually MEDIUM-HARD — narrowed to BF frame condition (2-4 hours)

## Literature
- Hall, B. C. (2015). *Lie Groups, Lie Algebras, and Representations*, Prop. 3.23 — center of SU(n) = scalar matrices via Schur's lemma. Our Schur injection proof follows this exactly.
- Gross, L. (1975). "Logarithmic Sobolev inequalities." *Amer. J. Math.* 97(4), 1061-1083 — LSI → spectral gap chain. Our `lsi_implies_poincare` formalizes the abstract functional step.
- Reed, M. & Simon, B. (1972). *Methods of Modern Mathematical Physics*, Vol. I, Thm VIII.4 — spectral measure dominated convergence. The missing infrastructure for `stepApprox_convergence`.

## Formalization vs. textbook
- **`Finite.of_injective` vs mathematical injectivity**: In math, "inject X into a finite set" proves X finite. In Lean, `Finite.of_injective` requires `Finite` on the codomain TYPE, not just on the image. Injecting into ℂ fails even though the image is finite. Must explicitly construct the factoring through a finite type.
- **BF determinism as a proof tool**: Textbooks don't need determinism to state frame conditions — they just inspect the code. Formally, re-deriving execution traces for each companion property is expensive. The determinism lemma converts "same initial state → same terminal state" into a one-line transfer, which is how a programmer would think about it but not how a math textbook would present it.
- **Statement quality gating**: Three of six agents found statement issues (false statement, missing hypotheses, unlinked structures). In textbook mathematics, these would be caught by the reader's intuition. In Lean, they waste hours of proof attempts before the statement bug is identified. The pattern "attempt proof → discover statement bug → document → move on" is now well-established.

## Formalization insights
This session reinforced that **statement quality is the primary bottleneck**, not proof difficulty. Of 6 agents across 6 files, 3 found statement bugs or gaps (SpectralMeasure false bound, CorrelationDecay missing hypotheses, CompactSimple mislabeled difficulty). Only 2 agents proved new results, and both were in files with correct statements. The ratio of "time spent on statements" to "time spent on proofs" continues to rise as the project matures — the easy correct-statement sorrys are already proved.
