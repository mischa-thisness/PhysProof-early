# Reviewed-bound fixture follow-up — 2026-10-13

The combined candidate at `b867fe83fbd8249263396a6f6ce792853e582e85`
contains upstream catalogue growth from 20 to 22 reviewed bounds. The header
regression still loaded the live catalogue and asserted its historical count
and four featured cards. Its baseline was 28 passing checks and one failure at
`/20 reviewed bound rows/`; the unrelated activity mutation controls correctly
rejected the unexpected second failure.

This follow-up adopts that exact reviewed candidate by a normal fast-forward
merge from the already published header worker branch. The only code change is
`tests/header-stats-regression.mjs`. Production scripts, dashboard modules,
catalogue data, and earlier evidence are unchanged.

The test now supplies explicit review records: three featured current reviews,
one unreviewed passing record, and one stale review. A second rendering adds a
current review outside the featured card set. The expected summary changes from
three to four while the displayed current review cards remain three. Expectations
come from the deliberately constructed current-review groups, independently of
the production status-filter predicate. Benchmark total 359 and name-marker
count 94 remain distinct and asserted. Stale claims and non-featured review prose
must not appear in the cards. Unavailable review status retains cached rows to
prove those rows cannot become current evidence; the unavailable notice and
name-marker count must still render.

Validation: all 29 header checks pass. The two existing controls still reject
a no-op activity refresh and broken deactivation, each with only the intended
C3 failure. Four new disposable-module controls reject reviewed counts taken
from naming markers, benchmark totals, all catalogue rows, or a fixed value.
Each fails only the reviewed-count distinction test. The fixed-value control
passes the three-row assertion and fails the second rendering's four-row
assertion, demonstrating that the fixture has not replaced one fixed census
with another.

Commands, final test hashes, and results are in `bounds-fixture-validation.json`
and `bounds-fixture-after.log`; the original failure is retained in
`bounds-fixture-before.log`. Reproduce the additional controls with
`node META/session-process-integration-2026-10-13/header/verify-bounds-mutations.mjs`.
No production data was rewritten, and no global lifecycle, heavy build,
publication, or real session was run. This remains an unassigned worker task;
the designated integrator owns combined validation and landing.
