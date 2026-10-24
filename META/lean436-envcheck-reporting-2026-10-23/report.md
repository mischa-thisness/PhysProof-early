# Replay summary and failure classification follow-up

The bundled replay summary now preserves its actual scope in fresh and cached
results: selected safe non-partial project declarations were replayed, imports
remain trusted, and project/native axioms are permitted. The `Environment replay:
CLEAN (` prefix remains compatible with existing cache and status readers.

A nonzero checker process exit is now reported separately from the number of
recognized diagnostic lines. Exit 3 with no recognized diagnostics produces
`Environment replay: FAILED (process exit 3; 0 diagnosed errors) — NOT verified`.
Normal cached and uncached invocations fail; summary callers retain their existing
exit-zero text protocol, and the integrity classifier marks the verdict critical.
The classifier also rejects the old erroneous `0 ERRORS detected` failure text.
An artifact change during replay is classified as unverified/warning even when
the accepted snapshot's text contains CLEAN; such results still are not cached.

The replay algorithm, selected compiled-module census, imported-environment trust,
timeouts, locking and fingerprint inputs are unchanged. The fingerprint already
includes the wrapper source, so this edit invalidates old cached summary text.
No Lean source, theorem statements, admissions or dependency pins changed.

## Ownership and isolation

Parent `/root` explicitly assigned the reporting and classifier repairs. The
existing submitted `lean436-envcheck-2026-10-23` task was normally handed off from
`codex/handoff/kernel/lean436-trust-review` at exact signed/pushed
`89f602a2db8649954d213fb27f89a7e55cd3f26a` to a separate checkout and branch
`codex/handoff/kernel/lean436-envcheck-reporting`, retaining its history.
New task `lean436-envcheck-reporting-2026-10-23` owns this evidence directory and
`scripts/integrity-summary.py`, with the envcheck task as a recorded dependency.
No token is included in tracked evidence.

The long ScanChecks build remains in its own copied private preview. Before and
after the brief original-owner branch restoration for handoff, all 906 frozen
source/configuration hashes matched and runtime wrapper files were identical.
The Scan branch was restored and its process was not interrupted. The selected
six-kernel certification worktree was not edited.

## Validation and review

See `validation.json`, `verdict-examples.json` and the retained test logs for exact
commands, hashes and outcomes. The bundled and legacy suites use fake checker
processes through the actual wrapper. They verify fresh and cached failure
classification, unchanged non-summary failure exit, scope preservation and
moving-artifact no-cache behavior. Three new regression controls fail against
the exact old source as expected; `baseline-control.json` records that negative
control. These are tooling controls, not a real project kernel replay.

The initial bundled test harness combined progress stderr with summary stdout;
the progress line contains the word timeout and correctly triggered the existing
unverified marker. The retained `bundled-tests01.log` records this harness failure.
The final harness classifies summary stdout, matching the summary-text interface.

Distinct child reviewer `/root/kernel_semantics/kernel_sidecar_fix` independently
reviewed the four-file diff. That reviewer reproduced the pre-existing moving-tree
false-PASS and requested the narrowly scoped correction included here. No other
semantic, cache or parser blockers were found. Exact reviewed hashes are recorded
in the validation follow-up. Integration, final project replay and publication
remain with the coordinator; this worker submits an exact signed branch only.
