---
name: feedback_publish_path_measures_nothing
description: "s902/2026-09-07 — nothing on the data-publishing path re-measures; and an aggregate's own `generated` stamp can be a sum of months-old inputs, which looks fresh"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 993dec7f-1f66-4839-8a12-27f955b86a69
  modified: 2026-09-07T20:23:59.325Z
---

**Two freshness illusions, one audit.**

**1. The publish path measures nothing.** `push-dashboard.sh` and
`deploy-dashboard.sh` ship whatever is on disk. Only `end-session.sh`
regenerates. So the age of a published number is not a property of the data —
it is a property of whether somebody happened to run `make end`. s902 closed by
hand, and five days later the public headline still read 657 for a tree that
supports 656 (two declarations deleted in `5089961c6`, still counted as
proved). Same cause: the rigor pill a month stale (127 actionable / 2 critical
against a true 35 / 0), and the Imports overlay missing 34 modules because
`export-module-import-graph.py` was wired only into `superend` — a 0.05 s walk.

**2. A fresh stamp on an aggregate says nothing about its inputs.**
`rigor-summary.py` only ADDS UP nine detector reports; it never re-runs them.
Wiring it into the close-out makes `generated` current while the sum can still
be of July files. Four of the nine had `files_scanned` at 342 against 421 live
— they had never seen a fifth of the tree. Fixed by making the aggregate carry
an `inputs` block (`oldest_generated`, `files_scanned_min`, `stale_detectors`)
so the staleness is on the payload rather than only visible to someone who goes
looking. **Whenever you wire an aggregator into a lifecycle, ask whether you
just made a stale thing look fresh.**

**Why:** the fix that matters is not the number, it is the wiring. Correcting
657→656 by hand lasts until the next hand close-out; adding the regeneration
step to `end-session.sh` lasts.

**How to apply.** When a dashboard number looks wrong, do not diff live JSON
against local JSON — they match, because the sync is faithful and the *source*
is stale. Instead re-derive from the primary source (the `.lean` files, git),
and ask which lifecycle script writes the store: `grep -n <script> \
scripts/{start,end,superend}-session.sh scripts/session-loop.sh Makefile`. A
store nothing writes on the ordinary path will drift again next week.

**The cheapest instrument is two counts of the same quantity.** The
`private axiom` blind spot (`sorry-scan.sh` matched `^axiom\s+`, column zero
only, so 13 nodes shipped `axiom_count: 0` while carrying up to 16) surfaced
only because the per-file totals were put beside `.axiom-stratification.json`
and disagreed by 37. The correct pattern already existed 40 lines further down
in the same file, used by a different code path. Nobody wrote a wrong regex;
a narrow early one was never told a better one had grown beside it.

**3. s906: the same bug one layer down, in a script whose own header denied
it.** `sync-heartbeats.sh` — documented as "their dedicated fast path so the
live dashboard's HEARTBEATS frame updates on every heartbeat", with a header
line reading "Regenerate heartbeats.json first (extract-heartbeats.py) if
stale" — regenerated only when the artifact was MISSING:
`if [ ! -f "$HB_FILE" ]`. It never checked staleness. So it faithfully
published whatever was on disk, and a freshly written heartbeat reached the
dashboard only if some *other* caller had regenerated first. Found by using it:
wrote heartbeat 667, published, read `latest_label` back — 666. The extractor
costs 0.1 s on all 666 entries, so the staleness test was the only thing
between correct and cheap. Fixed to regenerate when `heartbeats.md` is newer,
and validated BOTH ways (source newer → regenerates; artifact newer → skips).
**A docstring that describes the behaviour you want is not evidence the code
has it** ([[docstring_is_a_proposition]]).

Related: [[check_the_other_axis]], [[a_gate_audits_its_scanner]],
[[project_dashboard_published_from_absent_clone]],
[[make_end_never_deploys_code]], [[project_lifecycle_blind_integrity_checks]].
