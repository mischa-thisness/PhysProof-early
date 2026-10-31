# Claude worker report: free-scalar-locality-neighborhood-2026-10-26

Author: Claude Code worker (Opus 5.5). Branch claude/free-scalar-locality-neighborhood-2026-10-26 at preservation commit 485603b5e, on Codex's reviewed predecessor efb399faa0f9f66f49db739c5f47f2b2afc8d175. Module: PhysProof/Physics/QFT/FreeField/FreeScalarLocalityNeighborhood.lean (645 lines, imports FreeScalarTubeBoundaryGluing).

## What the leaf proves
Signature (-,+,+,+). The norm on Minkowski coordinates is the sup norm. rho = neighborhoodRadius d M = min 1 (d^2/(16(M+1))).
- `lorentz_add_lower`: if ||q|| <= M, then eta(q+h,q+h) >= eta(q,q) - 8M||h|| - 4||h||^2. This is the proposal's key estimate.
- `closedBall_subset_localityDomain` and `ball_subset_localityDomain`: assume all-pairs separation d^2 <= eta(x-y,x-y) with d > 0, and ||y-x|| <= M. Then the closed ball and the open ball of radius rho about 0 lie in the actual localityDomain O V. `half_separation_of_mem_closedBall` shows every translate keeps a square of at least d^2/2.
- `zero_mem_interior_localityDomain`: if O and V are bounded and separated, 0 is in the interior of the domain.
- `direction`: u0=(1,0,0,0), u1=(1,1/2,0,0), u2=(1,0,1/2,0), u3=(1,0,0,1/2). They are linearly independent, span the space, are strictly future timelike, and each has sup norm exactly 1.
- Headline `locality_neighborhood_directional_data`. The geometry (d, M) fixes rho and one open set U = collarDomain(3rho/4) before any other choice. U contains closedBall 0 (rho/2). Then for every center x in closedBall 0 (rho/4), every direction i and every local pair A in regionAlgebra O, B in regionAlgebra V:
  - the real slice values equal the actual connected correlation;
  - gluedSlice is AnalyticOnNhd on U;
  - ||gluedSlice w|| <= ||A|| ||B|| for every w;
  - ||iteratedDeriv n gluedSlice c|| <= n! ||A|| ||B|| / (rho/4)^n for every n and every c in closedBall 0 (rho/4).
- `hasSum_directional_taylor`: the one-variable Taylor series at 0 converges to gluedSlice on ball 0 (3rho/4).
- `hyperbola_control` (negative control). Take O={0} and V the unit spacelike hyperbola branch. Every square is exactly 1, and 0 is in the domain. For every s>0 the shift s e0 has norm s, makes hyperbolaPoint s null, and leaves the domain. So 0 is not interior, no coordinate bound M exists, and V is unbounded. This limits the arbitrary-set inference only. It is not a counterexample to the correlations or to HK.
- `obstruction_neighborhood_control`: the predecessor's bounded two-point obstruction gets radius 1/36, yet it still has no unit-timelike radius-one collar.
- `local_pair_neighborhood_control` (positive control). The earned box/rightBox pair is centered, has positive variance and is nonscalar. It meets the hypotheses with d=5, M=10 and radius 25/176. 0 is interior to the domain, and in all four directions the slice is analytic with the Cauchy bounds at 0. No separated cross covariance is asserted nonzero.

## Codex's work and Claude's changes
- Codex draft sha256: none. No Lean draft existed. Commit 485603b5e adds only Codex's proposal.md and setup.json. Both are unchanged (`sha256sum -c` against codex-meta-manifest.txt: OK).
- An earlier Claude worker left an untracked 606-line draft, sha256 9ea0cdabd715dc4cf9d2b992c78ae3d23eff3d0b0403d874aa7f36d472b03838 (snapshot claude-attempts/build-01.lean). The resuming worker made these changes:
  - repaired one failing example by adding Matrix.cons_val_two and Matrix.cons_val_three;
  - added two examples;
  - strengthened `hyperbola_control` with exact unit squares, membership and the null-shift conjunct;
  - added docstrings and expanded the header.
- No declaration was deleted, renamed or weakened. Codex wrote none.
- Final sha256: 7c9e7f3c92b475fcda9547143693307c4bcd5352f048042fa11fb8e8724a790d. This equals the source_sha256 of the last receipt (build-04).

## Validation
All builds used claude-build.py (LAKE_NO_EMIT=1, 2 Lean threads, taskset 14,15), 8399 jobs each: build-01 (not fresh) exit 1 in 23.03 s, one error in an example at line 549 (unsolved goals); build-02 (not fresh) exit 0, 15.59 s; build-03 (fresh) exit 0, 14.02 s, the implementer's final run; build-04 (fresh) exit 0, 12.93 s, run independently by the kernel reviewer.
- Final fresh build: build-04. It deleted 8 of the module's own outputs first and re-elaborated the module ("Built ... (10s)"). The predecessor was replayed.
- Own diagnostics in the final build: 14 info lines (4 #check, 10 #print axioms), 0 warnings, 0 errors. The log also carries one pre-existing upstream `sorry` warning, at Axioms/Reconstruction.lean:2068. It is not in this module and is not in any printed closure.
- Guards: 43 assert_pure_kernel lines, the same set as the 43 public declarations. Each guard rejects any axiom outside {propext, Classical.choice, Quot.sound}.
- #print axioms: all 10 headline results show [propext, Classical.choice, Quot.sound].
- Inline tests: 4 #check and 8 examples. The implementation summary said 9 examples; the source has 8.
- Detectors (run by the kernel reviewer): conditional-form 39/0/0; exfalso-vacuous 0; axiom-discharge 0; unused-hypothesis 6 low-confidence (see below).
- Forbidden-token grep: no hits.

## Adversarial review
There was one round, round 1, with status verified. No earlier claude-report.md existed, so there are no prior rounds. The lenses were honesty, kernel and preservation. None refuted the work and none had a blocking issue.
- Honesty lens: re-elaborated a copy of the module. A mutation probe shows an M-free radius min 1 (d^2/16) is false even for a bounded singleton V, so M is load-bearing. It checked satisfiability with nonempty bounded regions, confirmed iteratedDeriv is complex, and checked every constant by hand.
- Kernel lens: ran build-04 itself and read AssertPureKernel.lean. It ran the four detectors. Of the 6 unused-hypothesis hits, 5 are false positives. The sixth, hM in `neighborhoodRadius_mul_le`, really is superfluous; that is harmless.
- Preservation lens: no Codex declaration was touched, and the scope is the single untracked module. The lens result handed to this step was truncated during its eighth non-blocking item.

Non-blocking issues, recorded and not fixed (the source is frozen for this evidence step): "Cauchy estimate of radius one quarter" means radius rho/4; the positive control's docstring says "spatial translate" but the statement drops the translate conjunct local_pair_control supplies, and its analytic clauses are stated only at x=0, c=0; "translated covariances" are connected correlations; "runs off to infinity along the light cone" is descriptive (only unboundedness is proved); some helper lemmas lack docstrings; two missing spaces after colons (lines 183, 468); no root import.

Deviations from the proposal, all strengthenings or additions: closed balls for the locality ball and the centers; the explicit collar U containing closedBall 0 (rho/2); the Cauchy estimate at every c in closedBall 0 (rho/4); extra declarations hasSum_directional_taylor, obstruction_neighborhood_control, span_direction, half_separation_of_mem_closedBall, neighborhoodRadius_boxes; extra hyperbola clauses. Process difference: the proposal named CPU22-23; the runner pinned CPUs 14,15.

## Honest limits
- The data is one-variable and directional. There is no joint several-variable extension and no multivariate power series.
- rho needs the coordinate bound M, and it is local, not the invariant distance.
- The positive control certifies genuine observables, not a nonzero cross covariance or nontrivial analytic data.

## Not delivered
- The root PhysProof.lean import. That file is outside the owned paths, and the predecessor is not imported there either. Requested from the integrator.
- A joint several-complex-variable or multivariate certificate. The proposal excludes it.
- Fixes for the wording, translate-conjunct and typo items above. The source is frozen.

## Stage
This is a worker branch, not integrated or published. The module is untracked and uncommitted; the orchestrator commits it. The root PhysProof.lean import is requested from the integrator. Evidence: claude-validation.json and claude-attempts/ (build-01..04: .json, .lean, .log.gz made with gzip -9 -n).

## Orchestrator follow-up

Edits after the verified round, made by the orchestrating Claude session to close nonblocking reviewer points. (1) local_pair_neighborhood_control is strengthened by one conjunct, action m hm spaceElement (embed m hm box A) = embed m hm rightBox B, taken from FreeScalarLocalityBoundaryMatching.local_pair_control; its docstring and the header call the pair 'the earned bounded mode and its spatial translate', which the statement now proves. (2) Wording: the Cauchy estimate is described as having radius neighborhoodRadius d M / 4 (not 'radius one quarter'), the headline's real-slice clause is described as the vacuum-subtracted correlation, and hyperbolaPoint's docstring no longer claims motion 'along the light cone'. (3) Two missing spaces after colons. No other statement changed.

Final receipt after the follow-up: build-05 (fresh, exit 0, 8399 jobs, 0 warnings or errors from this file), source sha256 a2305f33665b427ae6500e14b7e59ce7553e299327024293f78cf43cb6c1db3b. It supersedes the final sha256 and attempt given above. The three-lens adversarial review ran on the build-04 bytes. An independent read-only reviewer then compared build-04.lean with the build-05 bytes, confirmed that only the claimed conjunct and wording changed and that each matches its statement, and checked the build-05 receipt and log; verdict: not refuted. Its one nonblocking wording note (hyperbolaPoint lies on the hyperbola only for s ≠ 0, since Lean sets 0⁻¹ = 0) was fixed together with a line rewrap in build-06, a doc-comment-only change.

Final receipt: build-06 (fresh, exit 0, 8399 jobs, 0 warnings or errors from this file), source sha256 93116e8477d0c3a718c93b5455efe2cd24a7d4f689657ff76e76e69eb7ecc4b4.
