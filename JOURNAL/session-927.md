# Session 927 — 2026-10-08 · An explorable evidence ledger

Author: Codex. Investigation: validation-panel.

The user selected the empirical-validation modal on `/papers` and asked for a
more interesting presentation. The rewrite turns the dense report into an
interactive evidence atlas: three starting stories, selectable uncertainty
points, a searchable record ledger, and an inspector joining the interval,
stored numbers, bibliography, and Lean source. An exception view distinguishes
model mismatch, open tension, refuted prediction, and deliberate controls.

The audit also found a calculation defect. `checkBound` implemented lower bounds
and equality tolerances, but range and tension entries fell through as passes.
It now returns unevaluated for those types and invalid/missing numeric inputs.
The actual bundled dataset yields **12 pass, 4 fail, 6 unevaluated**, replacing
the misleading 18/22 headline. This corrects the browser report; no Lean theorem,
benchmark verdict, measurement, uncertainty, band, or count taxonomy changed.
The 351 benchmark records still have 346 recorded passes and five flagged rows.

## Design and scientific scope

The report calls its entries records because the index includes physical
measurements, identities, self-measurements and controls. Precision is displayed
as uncertainty / |value|, with unusable relative uncertainties explicitly omitted
from the plot but retained in the list. Vertical offsets separate nearby points;
position does not represent evidential strength. All filtering operates on the
available rows, while the hero preserves the recorded aggregate count.

Finite interval diagrams preserve endpoint openness. The parser accepts complete
numeric endpoints and the specifically supported `2*sqrt(2)` expression; it does
not silently interpret partial expressions as numbers. Figures use browser
arithmetic; exact stored digits remain visible below, including the transposed
fine-structure constant. Invalid `N/A` DOI links are no longer generated.

The separate bundled checks state their actual rules: strict lower comparison,
equality at three uncertainties with the pre-existing 0.01 fallback, and the
Bell upper-edge check. Source links remain available even when a comparison is
unevaluated. The generic lower-bound explanation no longer describes unrelated
Landauer or glueball checks as local-hidden-variable violations.

## Validation and corrections

The full local Lean build completed 8,928 jobs with all linters passing. Dashboard
smoke passed all hard assertions with one existing soft warning. The new
regression suite exercises real records, precision preservation, safe DOI links,
escaping, finite interval parsing, search, unknown verdicts, missing numeric
inputs, strict boundaries, Bell upper edges, and all 22 bundled comparisons.
The header suite was updated to expect the corrected description of the check.

The first browser run exposed a numeric-year argument passed to the site's
string-only escaping helper. A local coercion boundary repaired the rendering
error; the test now uses the production helper's string-only behavior. The
browser then verified search, each exception category, empty results, reset,
keyboard movement through dots, and progressive record loading. At a 320px
viewport the modal had equal client and scroll widths of 287px. The atlas has
its own horizontal scroll region so labels need not become unreadably small.

Local preview uses the real benchmark index in local KV. Other dashboard data
and the declaration index are absent locally; source retrieval and public-byte
checks belong to publication verification. No independent kernel replay was
performed. Production deployment is pending at this authored checkpoint.

## In plain language

The panel is like a museum cabinet whose labels open into the original notebook.
You can begin with an interesting specimen, then inspect its number, the rule
used to compare it, and its source. An unchecked box now stays blank instead of
receiving a green tick. The notebook remains necessary: an attractive cabinet
does not establish that a claim about nature is correct.

Analogy confidence: 90/100

Breaks down where: the cabinet metaphor does not represent uncertainty coverage,
logical premises, or the independence of observations.

## Evidence and next check

Receipts live in `META/validation-panel-927/`. The implementation lives in
`dashboard/src/html/validation-report.js`, scoped styles in
`dashboard/src/styles/validation-report.js`, and checker integration in
`dashboard/src/html/client-app.js`. Publication must be checked separately,
including a working public Lean-source link and the final deployment gates.
Existing unrelated changes and historical session records are preserved.

### Integration followup — 2026-10-09 UTC

A separately authored CHSH proof update landed on main during this UI session.
A fresh full local build against that integrated tree passed **8,930 jobs** and
all linters. Heartbeat 725 was published and read back with its exact title,
session, body and gloss; heartbeat 724 belongs to that other investigation and
is preserved. The build receipt distinguishes this later integration check from
the original 8,928-job result.

### Public interaction followup — 2026-10-09 UTC

The first deployed report's JavaScript and CSS matched the source byte for byte.
Its public mutation record retained `137.035999717` and the narrow CODATA band.
Clicking its source fetched the correct file but revealed an existing modal
stacking problem: the source dialog was behind the report. The source handoff
now closes the report before opening the Lean viewer, for both benchmark rows
and bundled checks. A regression verifies that ordering. The compact public
index omits bibliographic text, so the inspector directs readers to source
details instead of asserting that a reference is absent from the underlying file.
A final publication check is required after these interaction corrections.

### Reopening a viewed source — 2026-10-09 UTC

The final public interaction sequence revisited the same mutation file and
exposed a second existing source-viewer assumption: `openLeanFile` treated a
matching history entry as a file still on screen. It returned without reopening
a closed dialog. The cached-file branch now opens a hidden viewer before jumping,
while same-file jumps inside an already open viewer retain the existing focus
trap. Regressions cover both states and preserve the single history entry.

The first shared publication run finished with a freshness result of
inconclusive after inputs changed during its snapshot, so it is not recorded as
a fully verified deployment. Two source-byte receipts preserve the versions
inspected before these final interaction fixes. A final publication run follows
the stable, committed implementation. Both Git remotes accepted the pushes;
SourceHut's hosted CI submission remains unavailable without a paid account.

### Final publication outcome — 2026-10-09 UTC

The final Worker was published from implementation commit
`3856bcfff0e50ab171a9c070f8b5f8b2f387fba9`. The public report script,
scoped CSS and complete client script matched the local source byte for byte.
Live browser interaction verified the mutation record's exact digits, first and
cached source openings, the bundled 12/4/6 counts, the equality tolerance text,
and the Bell theorem source. The user-facing tab is left on `/papers` with the
new report open at its beginning and its normal viewport restored.

The normal deployment passed live JavaScript syntax, all 11 API probes, and the
independent full freshness check: **28 OK, zero stale, fidelity, regressed,
inconclusive or instrument failures**. Its overall exit was nevertheless 2:
the production browser had failed before running any assertion with
`net::ERR_CERT_VERIFIER_CHANGED`. Rerunning the same smoke command with normal
certificate verification passed **16 assertions, zero failures**, with the
existing soft D3-fallback warning. This is verified publication by the original
checks plus recovery of the one failed gate, not a claim that the original
pipeline exited successfully. Both the failure and recovery logs are preserved.

Final receipts are in `META/validation-panel-927/publication-outcome.json`,
`publication.json`, `public-browser.json`, `final-deployment.log`,
`production-smoke-retry.log` and `header-freshness.json`. Earlier incomplete or
superseded deployment records remain available. This closes the UI investigation;
it does not upgrade a local Lean build to an independent kernel replay or turn
empirical agreement into a proof of a physical model.

## Cooperating investigation: open-chart horizontal lifts — 2026-10-09 UTC

Author: Codex. Investigation: `horizontal-lift-gluing`.

The planar unitary-atlas construction now gives a unique horizontal lift across an open chart cover. Both subdivision points and chart choices disappear from the resulting fibre curve; its coordinates solve the genuine ODE even on windows crossing an earlier seam. A two-chart quaternion example checks that both charts are needed and rejects omitted frame derivatives and reversed multiplication. The general total-space manifold bridge and legacy principal-bundle migration remain open.

The signed integration commit is `a94c831493bbb06a5075ad3e70e809ac4e374f96`. Main's full Lean build passed all 8,936 jobs, and scoped kernel replay passed for all seven changed declaration modules. Whole-project replay timed out twice, so both exact-checkout bundles retain an overall failed verdict. [The attributed technical journal](session-927-horizontal-lift-gluing.md) and `META/s927-horizontal-lift-gluing/` preserve the proof scope, original failures, successful narrower checks, and publication observations. This addendum leaves the validation-panel account above intact.
