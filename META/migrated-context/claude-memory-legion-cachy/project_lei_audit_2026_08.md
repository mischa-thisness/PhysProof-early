---
name: lei_audit_2026_08
description: "s889 (2026-08-29) — the LEI audit (legibility · educational value · interestingness): report-only instrument landed (make lei), the proxy reversal (1/399 vs 242/399), the anchored rater pass, and the 16-item decision package filed as prop-2026-08-30-001 (L3) + -002 (L2)"
metadata:
  type: project
---

**What exists now.** `scripts/lei-audit.py` + `scripts/lei_lib.py` (stdlib; six
collectors; every sub-score `{raw, score, map}`; axes null unless complete;
mechanical and judged layers never blended; declared v1 maps flagged
`calibrated: false`); `make lei` / `make lei-run` / `make lei-selftest`
(standalone, NOT in INTEGRITY_CHECKS); fixtures `tests/fixtures/lei/`;
`.lei-audit.json` + `.lei-audit-shards/`; `reports/lei-audit-2026-08-29*`
(RUBRIC, PROMPT-TEMPLATE, shards, adjudication); `META/lei-audit-2026-08-29.md`
+ `META/lei-audit/<surface>.json` + `META/lei-package-2026-08-29.md`;
proposals **prop-2026-08-30-001** (LEI-A, L3 per-item package) and **-002**
(LEI-B, L2 tooling batch, executes next session under s837).

**The lesson worth carrying.** The planning survey's headline — "1 of 399
Lean files opens with a module doc, median first `/-!` at line 142" — was a
proxy artifact: 270 files carry their exposition inside the `@dashboard`
block after a `---` line (median line 24); read for any exposition,
242/399 open within 40 lines and only 2 have none. The instrument's first
run measured the instrument (9 bug classes fixed before a number was
recorded), and **the correction came from reading the top of the hit list,
not from the number** — WilsonGibbsMeasure.lean topped the "no module doc"
list an hour after I had praised its header. A count without its hit list
cannot contradict you. Both readings stay in the report because hover and
doc-gen show only `/-!`/`/--`.

**Other measured facts (s889):** 4,822 insider tokens in Lean prose, 43 %
inside `/--`; densest files are the newest road units; 107 files without any
example/#check/#eval; PLAIN confidences 55–94 (370 "good", 11 faithful,
2 lossy); docs contract 814 KB ≈ 203 k tokens; glossary 531/531 analogies +
SVGs, **6** breaks clauses; feed: 217 explain / 10,480 cognitive, surprise 14,
deadend 13; `emit.sh` explain depth default 2 vs renderer 1 (verified);
journals PLG present 814/815, valid 736; heartbeats ≥ #400: 105/224 with a
recognized marker, #611–#622 none (heartbeat-lint's "18 missing" is its
recent window only); 6 duplicated heartbeat numbers (1, 2, 3, 31, 92, 208).

**Reproducibility is a per-surface claim:** docs/papers/svg/prose hashes
matched across runs on frozen inputs; lean differed in the one file a live
peer seat (`physproof-validation-axioms`) edited; web cannot be byte-stable
within a session (its feed collector reads the live activity.log).

**How to apply:** re-run `make lei-run` after any header lift or glossary
pass and compare per-surface hashes; never gate on LEI scores (the
journal-quality saturation is the standing warning); when a new proxy
disagrees with a re-read, the proxy is the suspect
([[feedback_new_detector_first_run]], [[feedback_verify_off_the_pointed_path]]).
See [[process_reform_s887]] for the roads that own the newest, densest files.
