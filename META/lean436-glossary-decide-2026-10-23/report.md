# Lean 4.36 decide glossary review

The `decide / native_decide` entry now names the project's pinned Lean 4.36.0-rc1 implementation and explains its trust boundary. Ordinary `decide` constructs a proof checked by the kernel. `native_decide` compiles and evaluates a closed Boolean and adds a generated axiom when the result is true. The kernel checks the proof using that axiom without replaying the native computation, so the compiler and native evaluator remain additional trust dependencies.

This is a one-entry source review and local reader validation. It establishes no new theorem, full Lean build, independent kernel replay, integrated release, or public readback.

## Authorship and source

- Worker: Codex glossary kernel wording worker.
- Task: `lean436-glossary-decide-2026-10-23`; no session assigned.
- Branch: `codex/lean436-glossary-decide-2026-10-23`.
- Reviewed dependency base: `5c79255e03100e7eae9dbfc7bcc2299566e06fc8`, the combined upgrade revision explicitly selected by the coordinator. This dependency base supplies the Lean 4.36 pin and preserves the concurrently running kernel worker's frozen inputs.
- Owned deliverables: `dashboard/src/data/glossary-entries.json`, `dashboard/src/html/glossary.js`, `dashboard/src/lib/glossary-index.js`, `docs/generated/dashboard-glossary.md`, and this receipt directory.

[tactic-decide-review.json](tactic-decide-review.json) binds the exact entry wording to retained primary source snapshots and hashes. The installed Lean 4.36 toolchain reports commit `c9afcddf514a6772bd4d649f7cfc04eff0b9f15e`; its `Decide.lean` and `Native.lean` sources were read directly. Source URLs use that exact commit, with no live web fetch claimed. The project `lean-toolchain` pin is also hash-bound, so changing it makes this review stale.

The comparison with the installed 4.30.0-rc1 `Native.lean` changes only two `evalutes` comment spellings to `evaluates`. [native-source-comparison.diff](native-source-comparison.diff) retains the complete comparison. This repair does not claim that the generated-axiom mechanism began in 4.36. The October 11 historical receipt remains byte-for-byte unchanged.

## Scope of regeneration

[scope-check.json](scope-check.json) records the exact source and generated-reader comparison. Exactly one of the 631 authored entry records changes; all other 630 records remain identical to the fixed base. No unrelated definition changes. The 232 heading pictographs remain present.

The standard deterministic glossary generator also refreshes derived source-review warnings. At the fixed base it computes 299 stale reviews, while the inherited generated readers display 267. Regeneration adds 32 stale warnings and changes the source descriptions of five existing warnings: 37 unrelated generated metadata changes in total. Those entries have not been reviewed or recertified. The earlier 35 estimate came from inspecting a moving combined checkout; the 32 figure is the verified fixed-base result. Atlas does not whitelist `tactic-decide`, so its generated excerpts need no change.

## Validation and limits

[validation.json](validation.json) lists commands, exit codes, source hashes and retained logs. The existing generation regression passes for all 631 entries, including `build-glossary.py --check`, shared embedded/popup definitions, preserved qualifications, pictographs and inline JavaScript parsing. Tooltip interaction regressions, both changed-JavaScript syntax checks, the semantic-link check and dashboard JavaScript validation pass. The baseline and final local dashboard smoke runs both pass every hard assertion, with the same D3 fallback soft warning.

The smoke bundles use the documented local `SKIP_PREBUILD=1` switch to keep unrelated manuscript/data generation outside this validation step. They are explicitly unsuitable for deployment. Normal commit hooks and signing remain required separately.

The full command `python3 scripts/check-glossary-coverage.py --gate --require-reviewed --corpus` exits **1**. It reports **36 existing `new-module-review` coverage gaps and 299 stale source reviews**. Both structural-error lists are empty, and generated IDs match the authored IDs. [baseline-coverage-comparison.json](baseline-coverage-comparison.json) recomputes the fixed-base glossary inputs and proves the mapping-error and stale-review ID sets are exactly unchanged. The repaired entry has a current evidence-bound review. [coverage.json](coverage.json) and [coverage.log](coverage.log) preserve the failing full-corpus result; it is not a passing whole-glossary certification.

No Lean source, theorem signature, axiom, admission, toolchain pin, lifecycle state or published data was changed by this worker. Integration, the required combined Lean build, main/SourceHut publication and public readback remain with the named integrator. Rerun deterministic glossary generation at the final integrated tip because concurrent source edits can alter computed stale-review warnings.

## Commit-hook checkpoint

The normal signed commit attempt is blocked before commit creation. Gitleaks initially matched the public base Git SHA in the `revision_or_access_date` field. That field now gives the inspection date, while explicit revision fields retain the SHA; the second normal hook run passes gitleaks without an allowlist or skip flag. Its full dashboard prebuild then rejects the inherited Materials Technology review because `PhysProof/Targets/GridAreaLaw.lean` changed. The paper was not recertified by this worker. [hook-output-accounting.json](hook-output-accounting.json) records both attempts; the retained [full prebuild failure](full-prebuild-failure.log) identifies the gate. No incidental unowned tracked changes resulted from these attempts. Integration requires that reviewed dependency to be resolved before normal hooks can complete.

## Reviewed dependency advance (2026-10-23 continuation)

The coordinator explicitly authorized advancing this worker to combined checkpoint `5f91241f9d0a57df30a5faef747b3d055d30cff5` and the separately reviewed Materials Technology refresh `c4f363fd4e596ac9f328811181ceb0377f5b7b0a`. The original staged patch was preserved and restored byte-for-byte around a fast-forward and signed merge; both dependencies are ancestors of `45c70394f5b070ba54dafa242340964b0e32a1ea`. [dependency-integration.json](dependency-integration.json) records the exact revisions and Materials receipt hash. The earlier checkpoint and hook failure above remain historical evidence.

After normal glossary regeneration, the new fixed dependency computes **303 stale reviews**. Relative to its inherited readers (267 stale labels), this produces **36 newly stale labels and 9 updates to existing warning text**, or **45 unrelated computed metadata changes**. [dependency-scope-check.json](dependency-scope-check.json) verifies that only `tactic-decide` has authored changes, all other 630 records and unrelated rendered bodies remain unchanged, the historical October 11 receipt is intact, and all 232 heading pictographs remain. No additional entries were recertified.

The glossary generation, tooltip, syntax, semantic, dashboard JavaScript, and local dashboard smoke checks all pass at this dependency. The strict full-corpus command still exits 1 with 36 mapping gaps, 303 stale reviews, and 305 advisories; [dependency-coverage-comparison.json](dependency-coverage-comparison.json) proves the exact mapping-error and stale-ID sets equal the untouched merged dependency baseline. The target review remains current and evidence-bound. [dependency-validation.json](dependency-validation.json) and the dependency-prefixed logs retain this validation. Normal commit-hook validation follows this checkpoint and is recorded separately.

## Normal-hook completion at the fixed dependency

Normal hooks and signing passed for source commit `ff018e2088cf6a181a572d2b86b6a287a7c2b76b` (verified good signature). [source-commit-03.log](source-commit-03.log) records secret scanning, the validation-bound gate, dashboard source validation, a complete dashboard prebuild, and the prose-freshness check. The full prebuild bundle also passed dashboard smoke, with the existing D3 fallback soft warning. No hook bypass was used. The owned glossary input hashes remained unchanged during the hook, and the subsequent deterministic generation check passes.

The prebuild changed one unowned tracked output, `dashboard/src/data/unified-validation.json`. Its exact patch is retained compressed with before/after hashes in [dependency-hook-output-accounting.json](dependency-hook-output-accounting.json). The generated data changed the reviewed count from 365 to 0 and the source-audited count from 10 to 9, reflecting stale review bindings at this checkpoint. That output was restored to its clean baseline after accounting, as authorized; it was neither staged nor delivered by this glossary lane. Canonical regeneration must retain the appropriate freshness disclosures rather than imply renewed source review.

[final-receipt.json](final-receipt.json) summarizes the source commit and evidence. The coordinator has since identified a later GridEdgeCircuit edit outside the fixed dependencies recorded here. That later source change requires another bounded paper review and glossary regeneration at final integration. This worker receipt does not establish freshness at the moving combined checkout or any published site.
