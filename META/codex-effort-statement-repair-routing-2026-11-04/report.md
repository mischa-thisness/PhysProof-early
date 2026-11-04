# Statement-repair routing in effort checks

Active exact declaration/file matches in the approved statement-repair registry
now receive the same `statement_finding` classification in the shared effort
classifier as in ordinary proof dispatch. A later precision-correction failure
can no longer mask that registry route. This implements the existing s920
specification-work routing; it neither changes a theorem nor closes an admission.

The classifier reuses `_statement_repairs.active_repairs` and `repair_for`.
Permanent, orphaned and fatigued classification precedence remains intact.
Closed/migrated projects and unmatched declarations retain the existing latest
failed-attempt and corroboration rules. Registry reads are fresh on each call;
the refused-escape opt-out does not disable this separate registry. The planner
retains the explicit repair ID and decision ID in its skip reason.

Review found an uncovered failure path in the first candidate: registry errors
were caught by the effort audit, but strict mode ignored that error and summary
mode could say `clean`. An isolated reproduction is retained. Under the separate
companion claim, the audit now displays `red_rot.error` in full and summary
reports and returns nonzero in strict mode. No historical report is overwritten.

## Scope and ownership

The worktree is `codex-effort-statement-repair-routing-2026-11-04` and the branch
is `codex/effort-statement-repair-routing-2026-11-04`, based on exact release
`5e0ee4a493d0442c54e725e0ce25963dbad2839f`.
The main task owns the classifier, planner, two regression files and this META
directory. Companion task `codex-effort-statement-repair-audit-error-2026-11-04`
owns `scripts/effort-session-audit.py` on the same branch. The parent coordinates
both claims and submissions; no tokens are retained here.

No theorem, original area-law target, `.sorry-db`, statement-repair registry,
refused-escape registry or historical session record was edited. No session was
borrowed or reserved, no attempt was logged, and no production lifecycle,
Lean build or deploy was run.
Temporary test fixtures have explicit synthetic session numbers only.

## Validation and boundaries

Candidate 1 passed both complete affected suites (27 governance and 24 repository
maintenance tests), but review then found the uncovered strict-error failure.
Candidate 2 adds that error handling and the real CLI regression. Both complete
affected suites pass: 28 governance tests and 24 repository maintenance tests.
The new CLI cases exercise missing/malformed registry data in plain, summary and
JSON modes, plus a valid-registry genuine ordinary-attempt success control.
Active/inactive transitions, exact matching, later errata, partial history,
precedence, old corroboration semantics, refused-escape independence, genuine
done-target proof credit and the remaining strict RED obligation are covered.
`git diff --check` passes. Raw outputs, exits, exact source snapshots and diffs
are retained for both candidates.

Five existing proof-claims concurrency tests and the statement-repair registry
wiring check also pass. The latter checks registry/guard wiring only, not Lean
compilation or the mathematical truth of a replacement statement.

The broader `make test-session` run **failed** at the unchanged Atlas fixture
`AtlasStageOneRootModule.test_control_current_root_passes_and_keys_the_cache_on_it`.
Later suite commands were not reached. The same single test fails when executed
against exact release scripts/test bytes in an isolated temporary root: its stub
census does not satisfy the current complete-pair freshness contract. This is
retained as a pre-existing aggregate-suite limitation, not hidden or repaired
outside the claim. The passing focused suites do not establish an all-session
suite pass.

## Exact release and later snapshot observations

`compare-frozen-inputs.py` runs the real rot and strict-audit CLIs on temporary
copies of exact release runtime inputs, once with the release classifier/audit
and once with the changed classifier/audit. The committed release `.sorry-db`
has SHA256 `74f4e5d621a7b88c313042b72cdd9e225fbafa2d7aecc18e62f51971bcc43c88`.
A separately frozen later canonical DB observation has SHA256
`892669d0890c6b78d2a87a573d2d9ff2b1f65d4b92a87a92cade2ca01416a597`.
Both use the exact committed release activity log and explicit session 1054;
the later DB comparison is a later-input observation, not release evidence.

For both DB snapshots the baseline attackable pool is `horizontalLift_unique`
and `uniform_area_law_unconditional`; the fixed pool contains only the latter.
Both baseline and fixed strict CLI executions return **1**, with
`advanced_red_this_session = false` and `violation = true`. All touched targets
are logged, so the remaining failure is the genuine area-law RED obligation.
The s1054 strict gate remains waived; this fix cannot retroactively certify it.
Frozen inputs and output hashes are in `final-frozen-input-comparison.json`.

This evidence is source review and local Python fixture/CLI execution. It is not
Lean compilation, external-kernel validation, canonical integration, publication
or a successful production lifecycle run. The parent alone performs handoff and
integration coordination after the fixed signed tip is reviewed.
