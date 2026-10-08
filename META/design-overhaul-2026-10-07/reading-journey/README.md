# Papers reading journey — published verification

The updated [Papers page](https://physproof.thisness.us/papers) is deployed.
The final independent full freshness check exits **0**, with **28 OK** rows
and no STALE, FIDELITY, REGRESSED, INCONCLUSIVE or instrument failures.

The page adds shareable text/topic filters, three curated reading paths and
contribution/scope notes for all twenty research papers. Paper chrome provides
return navigation, one table of contents, section jumps and related reading.
The Lean source dialog has keyboard containment, focus restoration, a scrollable
keyboard region, contiguous mouse targets, loading state and retry.

The activity tooltip now describes observed session coverage instead of
historical closeout scores. The historical score ledger was not backfilled.

## Evidence

- `freshness-final.json` / `.txt`: independent full-tier comparison, exit 0.
- `deploy.txt`: normal `make deploy`; 588 Lean files synced; 16/16 production
  smoke assertions; 11 API probes; Worker and Atlas publication.
- `published-layout.json`: eight public light/dark desktop/phone cases, zero
  failures, plus palette, graph filter, mobile-menu and reduced-motion checks.
- `published-interactions.json`: public filtering, reload, Back, source loading,
  focus return, related reading and reset.
- `interactions.json`: local empty results, section focus, native TOC reuse and
  injected HTTP 503 followed by a successful source retry.
- `reading-contract.txt`: all 20 research routes, complete guide metadata,
  registered path destinations, return/related links and 100 emitted scripts.
- `freshness-regressions.txt`: 54 regression tests pass.
- `header-regressions.txt`: 32 header regression checks pass.
- `release-build-tail.txt` and compressed full log: full wrapper build succeeds,
  8,898 jobs. This is a build receipt, not independent kernel replay.
- `heartbeat-publication.json`: public readback of authored heartbeat 710.

## Release inputs and resolved failures

Application changes are commit `a6feb55ce`. The isolated release included the
subsequent committed research records through `d3ef83b82`; those commits change
no application code, Lean source, papers, scripts or tests. The build cache was
a separate reflink copy, followed by a successful full build. The release also
captured the current odometer and append-only activity ledger; see
`release-inputs.json`. This is a bounded release snapshot, not a claim that the
shared working directory was clean or that its unrelated edits were reviewed.

The original deploy's final audit exited 1 because heartbeats 712 and 713 landed
publicly after the snapshot ending at 711. Its other 27 rows passed. The failure
is preserved in `freshness-first.json`. The authored heartbeat ledger was copied
into the release snapshot (`heartbeat-snapshot.json`), then the unmodified
`make dashboard-freshness` full-tier check passed. No gate was skipped, no older
heartbeat was republished, and no historical score was rewritten.

The journal publisher reported one timed-out historical batch. Independent
readback found all 15 affected journals (091–105) already present, with Markdown
exactly matching the local files; see `journal-readback.json`. The current journal
was also verified by deployment. The local smoke suite retains one existing
optional D3 fallback warning. These checks do not certify every assistive
technology, print layout, or the mathematical claims in the papers.

The authored technical account is
[session-922-reading-journey.md](../../../JOURNAL/session-922-reading-journey.md).
