# Session 909 — 2026-09-21 (the sharp bound and the task that must stay retired)

## Goal

Resume Claude's latest substantive spectral work and explain PhysProof's contribution to Mischa. Session 907 explicitly left the sharp bounded Borel calculus estimate as an available additive proof; the s908 commit repaired a release criterion that still requested the kernel-refuted `weighted_stepFun_L2_convergence`. This session completes the former and prevents recurrence of the latter. Existing public signatures, permanent admissions, publication claims and pending semantic decisions are preserved. The session number follows the s908 commit; the stale counter still said 906 and no session-908 journal was present.

**Outcome:** 11 additive lemmas, including the sharp operator bound, and an eight-test release-planning regression guard. No previously open sorry was discharged. This is established mathematics formalized at the correct measurable-set interface, not a new physical law.

## What we proved

The proof specialist worked in an isolated worktree on `PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean`; the root integrated the reviewed patch. A second specialist independently reviewed the source and found no actionable issues.

- `norm_offDiagIntegralB_le_sharp` proves the form bound `‖∫ f dμₓᵧ‖ ≤ C ‖x‖ ‖y‖`. Simple-function fibres give a finite sum. Their scalar spectral measures give Bessel's inequality; finite Cauchy–Schwarz supplies the coefficient one. Bounded simple approximants and dominated convergence transfer that estimate to a measurable symbol.
- `norm_offDiagRightCLMB_le_sharp`, `norm_offDiagSesqB_le_sharp`, `norm_offDiagOpB_apply_le_sharp`, and `norm_offDiagOpB_le_sharp` transfer the sharp estimate through the existing functional, form and operator. The old factor-two bounds and the objects they describe are unchanged.
- Six supporting lemmas establish the diagonal fibre sum, off-diagonal fibre sum, projection Bessel bound, simple-symbol estimate, and two convergence results. The additive block is about 250 lines including prose and inline examples. Every one of the 11 named additions has an `assert_pure_kernel` guard.

Inline controls cover indicator contraction, the zero symbol, and equality for the unit symbol on the complex numbers. An independent temporary control module also instantiated a concrete Dirac PVM, ruled out coefficient one-half, tested a complex phase, and checked the zero-dimensional Hilbert space. Its focused build completed 2928 jobs, exit 0. The printed headline axiom closures contained only `propext`, `Classical.choice`, and `Quot.sound`.

## What we advanced but didn't complete

`scripts/release-audit.py` now consults both live and retired names in `.refuted-axioms.json` before treating a construction criterion as work. A matching `mathlib_pr`, `mathlib_pr_series` or `infrastructure` criterion becomes an `invalid_criterion` blocker even if a ledger says it was filed or an in-house referent was proved. Passive `retired_blocker` records remain valid history. Missing or malformed registry input blocks the affected planning criteria rather than silently trusting them. This checks criterion names; arbitrary prose and cross-cutting ledger entries are outside its scope.

No pending semantic proposal was executed. The `horizontalLift_unique` interface remains underdetermined; retrying tactics would not repair it. The spectral-PVM existence-grade decision and the quantum-information region-capacity bridge remain separate research work. The current Yang–Mills release report remains byte-for-byte identical to its pre-change report, with the same three blockers; this guard does not relabel the existing release as ready.

## What worked / what didn't

The simple-function route preserves each fibre's `measurableSet_fiber` proof explicitly. It needs no all-subsets PVM, and the old polarisation estimate is used only to construct the already-existing continuous operator, not to derive the sharper inequality circularly.

The release tests failed before implementation, then passed against the public command's JSON and exit status. Independent review confirmed the registry check precedes both bypass opportunities. A missing registry and a valid empty registry are intentionally different cases.

The system `make` launcher refused to run because Xcode's license had not been accepted. The already-installed Command Line Tools launcher ran the full test umbrella successfully; no license was accepted or machine setting changed. Use `/Library/Developer/CommandLineTools/usr/bin/make` on this checkout while that environment issue persists.

The first dashboard deployment stopped at its startup gate because another local project, KT Kitchen, occupied the fixed port 8788. Its `/atlas` response was HTTP 200 but had the wrong title and content: status alone did not establish success. `deploy-dashboard.sh` now accepts `PHYSPROOF_SMOKE_PORT`, preserving 8788 as the default. The real deployment was rerun on 18788; the correct Worker answered both `/` and `/atlas`, and the full pre-deploy checks passed. The unrelated server was left running. Shell syntax validation also passed.

## Proof patterns discovered

- Carry measurability in the projection argument itself: the correct PVM interface makes an inadmissible set impossible to pass by accident.
- Prove a uniform estimate on finite simple-function fibres, then use a single bounded approximation and dominated convergence to preserve its constant.
- Validate a planning criterion against retired knowledge before consulting completion records; a ledger cannot rehabilitate a statement with a counterexample.

## Difficulty calibration

- `norm_offDiagIntegralB_le_sharp`: expected MEDIUM, actually MEDIUM — the all-sets proof supplied the route; fibre measurability and finite-measure bookkeeping were the main adaptation.
- `norm_offDiagOpB_le_sharp`: expected EASY after the form bound, actually EASY — existing inner-product characterisation and norm cancellation complete the transfer.
- Release-planning regression: expected EASY, actually MEDIUM — malformed inputs, qualified names and two apparent completion paths needed explicit negative controls.

## Literature

The bounded measurable functional calculus is established spectral theory. A modern primary treatment is Markus Haase, *The Functional Calculus Approach to the Spectral Theorem* (2020), [arXiv:2003.06130](https://arxiv.org/abs/2003.06130). That paper develops measurable calculi as the central object; this implementation starts with a Borel projection-valued measure and follows the repository's existing simple-fibre/Bessel/dominated-convergence proof. No historical priority or new theorem is claimed here.

For formalization context, [SpectralThm](https://oliver-butterley.github.io/SpectralThm/) is an existing Lean project for the bounded normal spectral theorem, and [Physlib](https://physlib.io/) is an existing formal physics library. PhysProof's breadth alone does not establish priority. The distinctive research opportunity is its integration of formal proofs, retained counterexamples, assumption audits, and physical interpretations.

## Formalization insights

The bound at `t = 0` already implies `C ≥ 0`; this uses the inhabited symbol domain, not a nonzero state. Consequently the proof also covers a trivial Hilbert space without strengthening its hypotheses. Orthogonal spectral fibres prevent the extra factor two introduced by the earlier polarisation estimate. The measurable-set restriction changes the interface but does not obstruct this proof.

The queue repair exposed a second kind of stale knowledge: a theorem can be correctly deleted and still survive as a future task. The new guard tests that interface between the proof history and the work plan. It makes no claim that name matching establishes the mathematical validity of every remaining criterion.

## In plain language

Imagine a signal split into independent channels. If each channel's gain is at most C, putting the channels back together cannot amplify the whole signal by more than C. Orthogonality is what makes that statement exact. The new proof replaces a safe but loose estimate of twice that amount with the exact limit.

Analogy confidence: 92/100

The picture is a finite-channel illustration; the theorem also handles a continuum of measurable spectral bands and complex gains.

## How this connects to the mass gap

Spectral calculus turns energy-dependent functions into operators and controls their size. Sharp bounds support later estimates on spectral cutoffs and evolution. This is reusable analytical infrastructure on the Yang–Mills construction road; it supplies neither a constructed four-dimensional interacting field theory nor a positive mass gap by itself.

## What should happen next

1. Add symbol additivity and homogeneity to `BorelGradeCalculus.lean`. Use the existing operator uniqueness theorem, linearity of each diagonal integral, and separate boundedness witnesses for the two symbols and their sum. This finishes more of the usable calculus API without changing its grade.
2. Present important claims alongside their exact premises, axiom closure, concrete witnesses, and known counterexamples. In particular, physical interpretations need more than the scanner's default genuine classification.
3. Build concrete quantum-information instances of the objectivity bound and derive the region-capacity premise from an actual embedding. The present conditional composition is informative; the physical bridge remains work.
4. Verify a fresh outsider build with public dependencies. The current package configuration still references a self-hosted dependency. Dependency migration and the pending always-load-document redesign are separate decisions, not silently included here.

### Previous predictions

- Session 907's sharp-bound route was viable: the measurable fibres were sufficient, and no stronger PVM structure was required.
- The s908 correction addressed the observed stale criterion. This session converts that concrete incident into a reusable guard without broadening the release claim.

### Predictions for next session

- Symbol additivity/homogeneity in `BorelGradeCalculus.lean`: MEDIUM, roughly 80–180 lines including examples and guards; proof-argument plumbing is the likely cost.
- Concrete region-capacity bridge: HARD, scope the physical model and establish inhabitation before estimating lines or claiming a theorem.

## Open questions

Which small physical model would most clearly separate the objectivity theorem's mathematical content from its assumed geometric capacity bound? A finite model with an explicit encoding would make a better first test than another abstract capstone.

## Sorry status changes

None. All 11 lemmas are additive, not closures of registered admissions. The documentation gate found 39 sorry tokens: 32 permanent exemptions and seven documented open admissions, zero bare admissions. The scan retains one orphaned open database record. After classification, the published done count remains 649: 554 genuine, 74 axiom-discharged and 21 specified. The scanner's raw 663 is not the published proof count.

## Session audit (22 dimensions)

No blanket 22/22 claim is made. The tag-based audit found zero CRITICAL/HIGH/MEDIUM/LOW/WEAK findings and 36 informational axiom-trace records. The sorry-documentation gate passed. The full test umbrella passed, including the eight new release-planning tests and existing gate/lifecycle controls. Two independent source reviews found no actionable findings.

Baseline and final integration builds: `Build completed successfully (8755 jobs).` The final root lint reports zero errors in 12776 declarations, plus 14414 generated declarations, with all six linters passing. Pre-existing telemetry and untracked configuration/instruction files were present on arrival and are outside this change.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean`: sharp estimates, helpers, inline controls and kernel guards; header brought up to date.
- `scripts/release-audit.py`, `tests/test-release-audit.py`, `Makefile`: guarded release planning and regression coverage in the existing test umbrella.
- `scripts/deploy-dashboard.sh`: configurable local smoke-test port, verified by the actual startup checks on 18788 after reproducing the collision on 8788.
- `.session-number`, this journal and its desktop/mobile SVGs: continuation record.
- Normal generated audit/state files may be refreshed by close-out; inspect them separately from the source changes.

## Activity log highlights

Recovered the s907 proof route and s908 retirement repair from source and history; reviewed novelty against primary literature; delegated the additive proof and independent reviews; integrated the patch without changing old theorem signatures; ran the project tests with the installed Command Line Tools launcher.

## Close-out

- Final full serialized library build: **8755 jobs, exit 0**; root lint: **0 errors in 12776 declarations**, all six linters passed.
- Full project test umbrella: **exit 0**, including all eight new release tests. Independent source reviews: no actionable findings.
- Sorry-documentation gate: **39 tokens, 32 permanent exemptions, seven documented open admissions, zero bare admissions**. The refreshed classifier preserves the 649 published done count.
- Tag-based audit: **zero CRITICAL/HIGH findings**, 36 informational axiom traces. This is not a claim that every mathematical specification or physical interpretation has been independently validated.
- Desktop/mobile SVGs: strict twin, sketch, contrast and layout checks passed; both rendered and visually inspected. Journal quality: **99/100**, without inventing an extra calibration entry to reach 100.
- No scratch modules or source-less build artifacts; whitespace validation passed.
- Scoped close-out retains the normal secret, bound-widening, documentation and build hooks. The broad `make end` staging sweep would absorb pre-existing non-Lean files; these remain outside this session's commit. No hooks are bypassed. Remote preflight matched the starting commit; publication is verified separately after the commit.
- Source continuation committed as `7d52ca2b1` and pushed; `git ls-remote` confirmed the exact SHA on SourceHut. The deployment port correction is a follow-up to that commit. Regenerated paper bundles differed only in source-mtime comments; that generated timestamp churn was discarded after checking their content was unchanged.
- Deployment port correction committed and pushed as `723581eed`. The normal deployment completed with exit 0: live JavaScript syntax passed, **16 browser checks passed / zero failed**, **six API routes passed**, the atlas binary returned **HTTP 200** with gzip and 355182 bytes, and session **909 was verified present** after the journal sync. No deployment gate was bypassed. The publisher's classification-history snapshot is retained with this final verification record.
