# Claude worker report: finite POVM decoding

The leaf `PhysProof/Foundations/QuantumDarwinism/FiniteQuantumPOVMDecoding.lean` (1030 lines, 65 declarations) turns measured Born information into readout bounds. It builds a zero-safe posterior and a maximum-posterior (MAP) decoder, then compares the MAP error with the information deficit `Hₛ p - measuredInformation p ρ Λ`, in nats. Headline declarations:
- `mapDecoder_optimal`: among deterministic postprocessors of the outcome, the MAP decoder has the least error.
- `mapDecoder_error_le_deficit`, `mapPOVM_error_le_deficit`: the MAP error, and the error of the actual coarse-grained label POVM, are at most the deficit. The proof uses the exact chain `posterior_entropy_chain` and t(1-t) ≤ -t log t, not Fano.
- `mapDecoder_error_lt_deficit`: if the deficit is positive, the MAP error is strictly below it. `mapDecoder_error_eq_deficit_iff`: error = deficit exactly when measuredInformation = Hₛ p. `mapDecoder_error_eq_zero_iff`: error 0 exactly then too.
- `decodingError_maxPosterior`: every decoder that picks a maximum-posterior label at every outcome has exactly the MAP decoder's error, so the error does not depend on tie-breaking.
- `weighted_pair_trace_bound`, `fairBinary_helstrom_error`: min(p i, p j)·(1 - T(ρ i, ρ j)) ≤ deficit, with no division and zero priors allowed, and its fair-binary Helstrom corollary.
- Controls. `halfZX_decoding_control` (error 1/4, deficit log 2 / 2), `halfZX_error_lt_deficit` (1/4 < log 2 / 2), `halfZX_posterior` (posterior 1/2 for both labels on the X-basis outcomes) and `halfZX_decoding_tie_independent` (every maximum-posterior decoder has error 1/4). `noisyBinary_mapDecoder_error` (error min t (1-t)) and `noisyBinary_error_lt_deficit` (strict for 0 < t < 1). `small_deficit_full_support`: for every ε > 0, some noisy pair has deficit below ε while both supports are the identity. Also `impossible_outcome_control`, `inactive_decoding_control`, `coordinate_exact_control`, the identical-record family and `nearlyDeterministic_identical_control`/`_tendsto`.

## Codex versus Claude
Codex wrote 35 declarations and the two META records (scope.json, setup.json). Its draft (`codex-original.lean`, sha256 4e57a780c8b645cc9bd69b9937cadf1b3c15517536a9ebf4dfb876cce097d8bd) had 6 error sites. The final source has sha256 7e83e329671e7a0d6d141455e5ad718f140eb089a6167e7150b2078496b27263. Claude's changes:
- Repair round: the six failing Codex proofs were repaired. Three relied on names that do not resolve (`Prob.coe_one_sub` and `Sᵥₙ_uniform` do not exist; `cqState` was not opened). `omit` lines went on 14 Codex theorems, plus one whitespace fix and some rewrapping. 21 declarations were added (impossible-outcome, identical-record, exact and noisy controls, `small_deficit_full_support`), with guards, `#print axioms`, a module doc and an `@dashboard` block.
- Fix round 1 (9d213aea... to 3d32e700...): two docstrings rewritten to match their statements, and one conjunct added to Claude's `impossible_outcome_control`.
- Polish round (3d32e700... to 7e83e329...): 9 new declarations (`quadratic_lt_negMulLog`, `maxLabel_error_lt_entropy`, `mapDecoder_error_lt_deficit`, `mapDecoder_error_eq_deficit_iff`, `noisyBinary_error_lt_deficit`, `halfZX_error_lt_deficit`, `decodingError_maxPosterior`, `halfZX_posterior`, `halfZX_decoding_tie_independent`). Docstrings were corrected on two Codex declarations: `halfZX_decoding_control` now cites the tie lemmas, and `noisyBinary` states the 0 < t < 1 range. The same corrections went into the module doc, the dashboard text and earlier Claude docstrings: `noisyBinary_born`, `noisyBinary_mapDecoder_error`, `identical_mapDecoder_success_isGreatest`, `nearlyDeterministic_identical_control` (with a new docstring on `_tendsto`) and the halfZX example. Two examples and two `#check` lines were added. Compared with build 10, only docstring and comment lines were removed.
- No Codex declaration was renamed, deleted or weakened. All 35 are present with identical statements apart from `omit` lines and the one whitespace fix.

## Validation
- 12 receipts. All exited 0 with "Build completed successfully (8336 jobs)", and in every one the source was unchanged during the build. Attempt 1 was not fresh. Attempts 2-12 were fresh, and the leaf was re-elaborated (`Built`) in each.
- Final build: attempt 12, fresh, 10.99 s, exit 0, 8336 jobs, run by the kernel reviewer of verification 2. Its source is 7e83e329..., which equals the current file. The worker's own last build was attempt 11 (fresh, 10.94 s, exit 0) on the same bytes.
- Own diagnostics in builds 11 and 12 (raw logs): 0 warnings and 0 errors; 27 info lines (6 `#check`, 21 `#print axioms`). Attempt 1 had 5 own linter warnings; attempts 2-10 have 0.
- Guards: 65 `assert_pure_kernel` lines for 65 def/theorem declarations, with no missing, extra or duplicate names, and none failed.
- `#print axioms`: all 21 give [propext, Classical.choice, Quot.sound].
- Detectors (verification 2, on a byte copy of the final leaf): conditional-form found 59 theorems, 0 conditional and 0 tautological; exfalso-vacuous 0; axiom-discharge 0. unused-hypothesis raised 1 low-confidence finding (`h` in `maxLabel_error_lt_entropy`), which the reviewer judged a false positive.
- Every log carries the same 99 inherited warning lines from quantumInfo, among them 19 `sorry` warnings and 5 PANIC lines.

## Adversarial review
Verification 1 ran on earlier bytes and ended "unresolved" after 4 rounds.
- Round 1: the honesty lens refuted, with two blocking docstring issues, which fix round 1 fixed. The kernel lens did not refute.
- Round 2: two blocking issues, `.module-header-report.json` and `.name-claim-report.json` dirty. Both are now clean.
- Rounds 3-4: scratch evidence only.
- Its four nonblocking wording points ("not tight", "tie-independent", the noisyBinary range, "small") were handled in the polish round: two by proof, two by rewording.

Verification 2 ran on the final bytes, status "verified" after 1 round. Its lenses were honesty, kernel and preservation.
- Honesty and kernel: not refuted, with 0 blocking issues. Both accepted every earlier point as fixed.
- Preservation: its text is cut off in the result given to this step.
- Nonblocking items:
  - Stale META files: resolved by this record.
  - Three citation notes on halfZX, noisyBinary and noisyBinary_deficit_tendsto: left, see Honest limits.
  - Missing root import: requested from the integrator.
  - The runner summary misreads `#check` lines: all counts here come from the raw logs.
- Probes show that the new hypotheses can be met, and that the maximum-posterior hypothesis is load-bearing.

## Honest limits
- Codex's limits still hold: no support near-orthogonality inference, no new simultaneous orthogonal-state construction, no approximate spectrum-broadcast conclusion. The original interfaces and axioms are unchanged.
- The gap is strict whenever the deficit is positive, but no quantitative bound on its size is proved.
- Three docstring citation notes remain:
  - "nonprojective, noncommuting" for halfZX is not cited (it is proved in `FiniteQuantumPOVMInformation.halfZX_operator_control`).
  - The noisyBinary diagonal weight cites `noisyBinary_born` indirectly.
  - The `noisyBinary_deficit_tendsto` docstring names a derivation that `small_deficit_full_support` does not use.
- The dashboard numbers were written by hand. The leaf and its predecessor are not imported by `PhysProof.lean`. Base 4a7161abb is not an ancestor of main.
- All builds are private and incremental: 8321 modules were replayed from cache, and there is no cache-free replay. Detector zeros carry no planted-mutant control. lint-name-claim and check-module-header were run on the 3d32e700 bytes only.

## Not delivered
- the root import (requested from the integrator)
- the three citation fixes (the Lean file is frozen for this step)
- a quantitative gap bound
- a cache-free replay
- commit, integration and publication

## Stage
This is a worker branch only (`claude/finite-quantum-povm-decoding-2026-10-26`, preservation commit 5b4e76951 on Codex's predecessor 4a7161abb). It is not integrated or published, and the orchestrator commits. The root import in `PhysProof.lean` is requested from the integrator.

## Orchestrator follow-up

Docstring-only edits after the verified round, made by the orchestrating Claude session to close three nonblocking reviewer points: the noisyBinary docstring no longer cites noisyBinary_born for the diagonal shape (it follows from the definition; noisyBinary_born is the Born table), and the halfZX_decoding_control docstring and the module-doc Controls line now cite FiniteQuantumPOVMInformation.halfZX_operator_control for 'nonprojective, noncommuting'. No statement, definition or proof changed.

Final receipt after the follow-up: build-13 (fresh, exit 0, 8336 jobs, 0 warnings or errors from this file), source sha256 77ab95020de84e43bba8185c44b97f9e75c8d17e8499bce2b009b8493f4a01cb. It supersedes the final sha256 and attempt given above. The three-lens adversarial review ran on the previous bytes. An independent read-only reviewer then compared build-12.lean with these bytes, confirmed that only the three doc comments changed and that each new sentence matches the cited declarations, and checked the build-13 receipt and log; verdict: not refuted.
