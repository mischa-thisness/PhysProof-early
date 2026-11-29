---
name: project_doc_count_traps
description: "Three count traps in the docs that look stale but aren't (or resolve non-obviously) — integrity dimensions 22 vs 24, Validation 61 vs 56, AWARENESS genuine not axiom-discharged"
metadata: 
  node_type: memory
  type: project
  originSessionId: 3f2687db-7cce-40fc-af77-4c5d6c26285d
---

**s580** — A full audit of the briefing-ingested docs + CLAUDE.md + README surfaced three count traps. Don't "fix" them the naive way:

1. **Integrity-dimension count = 22 OR 24, never 23.** The AUDIT-PROTOCOL.md table's 22 rows match `integrity-summary.py`'s `CHECKS` list *exactly* (the reported integrity dimensions). `make integrity` runs **24** standalone targets (`INTEGRITY_CHECKS` in the Makefile) = those 22, minus the build-embedded `axiom-trace`, plus three standalone-only checks (`glossary-semantic`, `doc-freshness`, `check-bounds`). The old "23-dimension" branding was stale and was retired across all docs. **Do NOT pad the table to 24** — that breaks its exact alignment with `integrity-summary.py`. Use 22 (dimensions) or the LIVE `$(words $(INTEGRITY_CHECKS))` target count — which has moved twice since: **33 at s713, 34 at s738** (s738 added `name-exists-lint` as standalone-only check #13). Never quote a frozen target number; quote 22 for dimensions and read the Makefile for targets. s738 also found OPERATIONS.md still carrying the banned "23", and CLAUDE.md still on 24 — both fixed. Pointers in non-canonical docs defer to AUDIT-PROTOCOL rather than re-asserting a number.

2. **Validation files: two honest counts (source files vs @experiment carriers).** Historically README said "across 61 Validation/ files (56 carry @experiment)" while `check-doc-freshness.py` compared the first number against `benchmark.json total_files` (the carrier count) — a false-positive trap. **Retired s646:** README now states the benchmark-carrying count explicitly, wrapped in `<!-- AUTO-STATE:validation-files -->` so `update-doc-state.py` self-heals it. The total-source-file count (67 as of s646) no longer appears in README. (s579 "one count, two honest answers" pattern.)

3. **AWARENESS capstone is GENUINE, not axiom-discharged (since s340).** `physproof_isAware`'s four A1–A4 instance-specific axioms were retired to theorems in s314 (A1) + s340 (A2/A3/A4); the proof is now a 4-theorem conjunction with no axiom dependency. `physproof_isAware_unconditional` is sorry-free since s258. CLAUDE.md's AWARENESS Capstone section + README were stale (described it as "axiom-discharged against 4 axioms") until s580. The `*_axiom` names no longer exist as axioms — they're `theorem`s in `Awareness/PhysProof.lean`.

**Why:** these recur as "staleness" findings every audit; the naive fix is wrong each time. **How to apply:** when an audit/scanner flags one of these, check this note before editing. Related: [[project_statement_bugs]], honest-count discipline.

## Former index line (preserved verbatim at the s646 trim)

- [project_doc_count_traps.md](project_doc_count_traps.md) — **s580** — 3 doc counts that look stale but aren't: integrity dims 22-or-24-never-23 (don't pad table to 24); Validation 61 source / 56 @experiment (check-doc-freshness false-positives 61→56); AWARENESS genuine not axiom-discharged since s340
