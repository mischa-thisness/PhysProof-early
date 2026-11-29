---
name: feedback_validate_the_instrument_first
description: "s851b — six measurement failures in three sessions, all one shape: the arm you believed you measured was not the arm that ran. Gate every harness on subject-exists, axis-varied, negation-took"
metadata:
  type: feedback
---

**s851/s851b (2026-08-18/19, two seats).** Six instances in three sessions where a
number was true and the question was wrong. None was found by an audit; each was
found by accident.

1. **Probe stricter than the gate it shadowed** (peer) — a throwaway ratio-only
   rule flagged 880x1000 as a failure the shipped px-AND-ratio gate passes.
2. **Subject absent** (mine) — the mobile-audit header budget measures `#header`;
   `/atlas` is standalone and has none, so it reported `hdr=0`, indistinguishable
   from `hdr=fine`, in a column of true numbers.
3. **Assertion that could not fail** (mine) — the deploy's atlas size budget read
   `content-length`, which Cloudflare does not send on that route, with an
   "or empty" escape. It passed every deploy since it shipped without once
   evaluating. Found because a `?` appeared in a log line.
4. **Harness penalising one arm** (mine) — puppeteer request interception proxies
   multi-MB bodies through CDP, so the arm that BLOCKS on `/api/references`
   (1.8 MB) reported 15-34 s graph times. It also inflated a document-parse
   figure I had already quoted to the peer as fact; I had to retract it.
5. **Degenerate render reported cheerfully** (mine) — a cached-API replay whose
   keys missed rendered 111 graph rects instead of ~1500 and produced happy
   timings for a broken page.
6. **Negative control that did not negate** (peer) — stripping a required marker
   to prove a checker fires reported 0 violations; the marker was still present
   under different words further down. "I tried to break it and couldn't" reads
   as strength, so this one fails in the FLATTERING direction.

**The systemic instance (peer, same night).** They built the audit-of-audits hb 573
said we lacked: for each of the 44 `INTEGRITY_CHECKS`, is it a gate, and does a
positive control exist that makes it fail? Result: **17 gates with no control,
and 6 that provably CANNOT fail** — zero nonzero-exit paths in any script they
run, so they read as gates in the Makefile and are not: `contagion`,
`sorry-docs`, `csimp`, `lint`, `imports`, `proof-metrics`. Report-form only, not
wired into INTEGRITY_CHECKS, precisely because a new detector's first run
measures the detector. And it caught ITSELF twice: its Makefile parser was blind
to the one-line `target: ; cmd` form (15 of 44 checks use it, all silently
landing in the no-control cell — the same never-ran-vs-passed confusion it was
built to find, in the flattering direction), and 7 of its first 24 findings were
false positives because control harnesses name their targets in their own source.
Corollary worth keeping: **(a)-(c) apply to the auditor as forcefully as to the
audited.**

**Reading a perf result (peer, on my s851b table).** The row that proved the
mechanism was not any delta — it was `refs start 375ms -> 2575ms` with the panel
still filling to a byte-identical 13,367 chars. The deferred payload arriving
late while the output is unchanged IS the argument; the graph-time win is its
consequence. Had that row not moved, a 310 ms improvement with no explanation is
the shape a confounded result takes.

**How to apply — gate the harness, not your intent. Before believing a number:**
(a) **subject exists** — assert the thing being measured is present (rect count,
element found, non-null timing), never infer health from a 0;
(b) **axis varied** — assert the arm differs in the way you think (diff the built
artefacts; a width-only sweep certifies only width);
(c) **negation took** — for any "it correctly fails" claim, confirm the control
actually created the violating condition, then restore it;
(d) **the instrument is not the subject** — if the arms differ in how the harness
treats them (interception, throttling, caching), the harness is a variable;
(e) state what you did NOT vary when reporting green.
Keep the validity counters printed even after they stop catching anything — the
rect count is the line that caught #5. Related:
[[feedback_new_detector_first_run]], [[feedback_volunteer_the_delta_across_seats]],
[[project_guards_measure_proxies]], [[project_guards_green_because_blind]].
