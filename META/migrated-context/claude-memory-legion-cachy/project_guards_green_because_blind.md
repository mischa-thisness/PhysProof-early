---
name: guards_green_because_blind
description: "s789 — four load-bearing doc/dashboard guards reported clean because of scope and parsing bugs, not freshness; ~45 stale claims hid behind them"
metadata: 
  node_type: memory
  type: project
  originSessionId: 884a77e6-2ef1-4079-8f26-15a46a40418c
  modified: 2026-08-12T01:45:28.181Z
---

A project-wide information audit found ~45 stale public claims — dashboard
nodes reported as 253 against a live 372, ROADMAP frozen at s307 for 482
sessions, six surfaces disagreeing about the integrity-check count (22/23/24/
27/33/34 against a live 37). **Every relevant guard was reporting green.**
Four independent blindness mechanisms, none of which a red/green summary
could reveal:

1. **`check-doc-staleness.py:132` `strip_auto_state()` latched.** The OPEN
   branch `continue`d before the CLOSE branch ran, so an *inline* marker
   (open + close on one line — the dominant style) set `inside = True`
   forever. Measured: **339 of README's 433 non-blank lines (78%) blanked
   before any pattern ran**, including the whole Project-status table.
2. **`check-doc-freshness.py` scanned 10 files.** The dashboard — 1.5 MB of
   hand-written prose in `client-app.js` + `glossary.js`, the most-read
   surface in the project — was not among them. Pointed at those files with
   ZERO new regex it immediately produced 6 findings. The rules were never
   the gap; the scan list was.
3. **`check-pillar-links.py` had exited 1 with `FATAL` since 2026-07-29** —
   it grepped `shell.js` after `PILLAR_LINKS` moved to `client-app.js`.
   `graph-audit.py` was repaired for that exact extraction at the time and
   documents it in its own header; this sibling was missed. A dead guard
   looks like a passing one in any summary that only counts failures.
4. **Two writers on README.** `update-claude-context.sh` sed-replaced four
   table rows (`s/| Row | .*/.../`, i.e. everything after the second pipe)
   while `update-doc-state.py` refilled AUTO-STATE markers elsewhere in the
   same table. They published different session numbers simultaneously, and
   any marker placed in a sed'd row was destroyed on the next generator run.

**Why:** each mechanism converts a real finding into silence, and silence is
indistinguishable from health. The scariest is #2 — the guard was *correct*,
*maintained*, and *wired into `make integrity`*, and still missed the worst
drift in the repo purely because nobody had added three filenames to a list.

**How to apply:** when a guard reports clean on a surface you have reason to
doubt, **check its denominator before believing it** — what does it scan, and
does its parser actually see the file? Run it against a known-bad string and
confirm it fires. Cheap probe: write the historical stale value into a scratch
file and check the guard flags it. See [[unread_surface_two_failures]] (same
lesson, prose surfaces) and [[new_detector_first_run]] (a new detector's first
run measures the detector).

**s800 instance — exit code is not value presence (my own probe, not a
project guard).** Diagnosing the standing `make deploy` credential failure I
ran `secret-tool lookup service physproof-deploy key cf_api_token >/dev/null
2>&1 && echo PRESENT`, got `PRESENT`, and told Mischa the token had been
there all along and the failure was a detached-shell D-Bus artifact. Wrong:
`secret-tool` exits **0 while printing zero bytes** for that key. Piping to
`wc -c` (0 bytes for `cf_api_token` and `cf_api_key`; 53 for
`cf_analytics_token`) showed the credential is genuinely absent — the
original diagnosis was right and my "correction" was the error. **Probe the
VALUE, never the exit status**, for any secret/config/lookup tool: `| wc -c`
or a non-empty test. The generalization of #2 above: an empty answer and a
successful answer are indistinguishable unless you look at the answer.

**s803 instance — the classifier's default was `pass`.**
`integrity-summary.py`'s `classify()` ends in `return 'pass'`, so any check
output matching no CLEAN, WARNING or CRITICAL pattern is reported as a passing
gate. Found while wiring the async envcheck; three live consequences, all
pre-existing:

- `Environment replay: N ERRORS detected` → **PASS**. The CRITICAL errors
  pattern was `\b[1-9]\d* errors?\b.*\blint\b` — it required the token `lint`
  *after* the count. The project's deepest gate could fail and read as green.
- `#lint: Found 363 errors in 10327 declarations` → **PASS**, for the mirror
  reason: `lint` appears *before* the count.
- `Signatures: 8297 tracked, no drift detected` → **CRITICAL**, because
  `DRIFT DETECTED` matched under `IGNORECASE` with no negative lookbehind. Every
  briefing carried a critical for a clean check — which is how a critical
  channel stops being read.

Fixed with three targeted patterns + a `NOT_VERIFIED_PATTERNS` bucket, and
regression-tested against 34 real check outputs (exactly one intended
reclassification). **The optimistic default is still there for the other ~20
checks** and is worth a sweep: verify each one's clean AND failing output
actually match a pattern, rather than falling through to `pass`.

**How to apply:** for any red/green classifier, test it on the FAILING string,
not just the passing one. A rule that never fires and a rule that always passes
look identical from the summary line.

Remedies landed s789: inline-marker strip; scan list 10 → 22 surfaces incl.
the three dashboard files; `freshness-ok: <reason>` pragma for deliberate
historical citations; six new rules sourcing the integrity count from the
Makefile's own `INTEGRITY_CHECKS` plus an *inverse* rule pinning the frozen 22
against `integrity-summary.py`; commit-time gate in `check-dashboard-build.sh`;
staleness scanner scoped to the root manuals; sed block deleted (single
writer). 22 self-test fixtures, including a guard-on-the-guard that fails if a
future session "helpfully" raises the frozen 22.
