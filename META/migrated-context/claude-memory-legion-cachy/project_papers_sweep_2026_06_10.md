---
name: project-papers-sweep-2026-06-10
description: "Interesting-Papers fleet audit + fix sweep (65 findings) — versions now live, the one-directional drift pattern, and workflow/concurrency gotchas"
metadata: 
  node_type: memory
  type: project
  originSessionId: 073c8619-01d3-4b14-a153-edaf89530c70
---

**Papers sweep, 2026-06-10 (concurrent with session 647).** Fleet audit of all
6 "Interesting Papers" (dashboard dropdown) + Lean anchors + dashboard/docs:
8 auditors → 65 adversarially-verified findings → 7 disjoint-ownership fix
lanes + orchestrator Lean batch. Commits `a5de38960` + `f8d78991b` + heartbeat
345 (`32667b475`).

**Versions now published:** awareness **V3.2** (genuine-since-s340 story,
Appendix A re-synced, V2.1 stats ported to html, blueprint v1.3, 95→102);
in-verse **V1.2.1** (V1.2 ported to html, s340 retired-axiom erratum);
chiang-reply **V1.2** (Appendix B quote re-sourced to heartbeats.md —
the CRITICAL fix); cyclic-universe v2 footer/nine-modules; compression +
validation refreshed to s646 figures.

**The load-bearing pattern:** ALL drift ran one direction — Lean got stronger
(axioms retired s314/s340, sorrys closed s258/s309) while published surfaces
kept the weaker story. Zero overclaim-by-staleness found; the 2 critical
overclaims were original phrasing (K_not_computable = length-independence
only; misattributed blockquote). Under-claiming staleness accumulates
silently because nobody audits modesty.

**Standing detector landed 2026-06-11** (`bb4c8545d`):
`scripts/detect-modesty-drift.py` + `make modesty-audit` (standalone
advisory, STRICT=1 gates, NOT in INTEGRITY_CHECKS per the s611
convention) + `.modesty-allowlist.json` (reason-required; 5 entries:
StonesTheorem postmortem + 4× yang-mills V0.1 pin, refresh at V0.2).
Three checks: dead-axiom narration / closed-sorry advertising / stale
discharge stories. Design pivots on VERB TENSE: "retired" = history,
"retires via" = drift. Gotchas: theorems keeping legacy `*_axiom` names
(CPT s344/s346 convention) are live; cross-file sorry claims can be
true (suppress when window names an open .sorry-db entry); follow-ups
to compression V1.1 + pillar docs landed same day (`361e25b0d`). Its
first sweep fixed 25 more spots incl. ROADMAP (~300 sessions stale) and
the YM charter's cleared Tier-2 queue. Calibration: HEAD=0, pre-sweep
tree=72, 11/12 mandatory catches (12th = passing negative control).

**Gotchas:**
- Verifier-cited file paths can be wrong even in "verified" findings — I had
  to correct `Validation/BekensteinBound.lean`→`Physics/Quantum/BekensteinBound.lean`,
  `Validation/LandauerLimit.lean`→`Validation/LandauerTest.lean`. Always
  re-verify cited paths before writing them into docstrings.
- Workflow rate-window deaths mid-run: `resumeFromRunId` replays cached
  agents free and re-runs only failures; fix-lane prompts MUST instruct
  "re-verify against live file state" so re-runs are idempotent over
  partially-applied edits.
- Concurrent session swept my lanes' finished files into its own commit
  (`9c4604373`, shared index) mid-run — harmless because lanes verified
  final state afterward, but commit scoping must be re-derived from
  `git status` at commit time, never from the planned file list.
- `.sorry-db` difficulty/strategy edits survive `sorry-scan.sh` (the
  preserve-annotations block keys on file+name). 5 permanent sorrys
  (compression trio + chiang pair) now carry `difficulty: permanent` +
  `DO_NOT_DISCHARGE` like the HonestGaps trio — all 8 land in
  `_sorry_classify.py`'s permanent bucket.
- `.papers-db` module-paper prose can be hand-patched (json load/replace/
  dump) then `scripts/export-papers-html.py` regenerates `Papers/modules/`;
  no need for the LLM regenerator for wording fixes.
- KolmogorovComplexity.lean internally mixes "95" (AST-length bound, the
  proved `gapDetectorLength ≤ 95`) and "102-character string" — the dual
  formulation "AST length ≤ 95, rendered as a 102-character BF string" is
  the honest phrasing (s448). The K-bound statements themselves stay 95.

Related: [[project-doc-count-traps]], [[project-concurrent-committer-main]],
[[feedback-budget-paced-loop]].
