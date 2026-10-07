# Review of github.com/openai/math for PhysProof (2026-10-06)

This directory holds the working record of a read-only review of OpenAI's
`openai/math` release (commit `adc7f12`, published 2026-10-06): 722 manuscripts
in 372 result families, plus a Lean 4 library of about 121,700 files on
`leanprover/lean4:v4.34.1`. Every family was judged against PhysProof's anchors,
open sorrys, axioms, construction charter and published claims.

Published report: https://claude.ai/artifact/4TzRxHhVFksmr1nXDgHsv4 (private to
the owner until shared). A local copy is `report/physproof-openai-math.html`.

## Result

| Tier | Families | Meaning |
|---|---|---|
| T1 | 20 | PhysProof can act now |
| T2 | 13 | Real connection, nothing to do yet |
| T3 | 61 | Context or citation only |
| T4 | 278 | No bearing |

No PhysProof sorry or axiom is discharged by the release. The value is a set of
statements it makes stale, a handful of small Mathlib-only Lean files that fit
the build queue, and the Comparator verification practice. The ranked action
list and the stale-statement table are in the report.

## What the labels mean

- **LEAN-CERTIFIED**: the statement in OpenAI's Comparator challenge file. Grep
  found no `sorry`, `axiom` or `native_decide` in the solution tree, and all 405
  challenge configurations permit only `propext`, `Quot.sound` and
  `Classical.choice`. **Nothing was compiled and Comparator was not run**, and
  OpenAI's own catalogue marks its review `unchecked`. "Certified" is OpenAI's
  claim, checked here only by reading.
- **MANUSCRIPT-CLAIM**: what a paper claims beyond the certified statement.
- Citations of PhysProof files are `file:line` as of 2026-10-06. Re-check a line
  before acting on it.

## Layout

| Path | Contents |
|---|---|
| `HANDOFF-ASTRA.md` | Handoff to ChatGPT Astra: start prompt, PhysProof orientation, this review's state and open decisions, Claude-side safeguards to replace |
| `INTEGRATION-PROMPT.md` | Paste-ready prompt for the session(s) that act on the review; it creates `INTEGRATION-LEDGER.md` |
| `CONTEXT.md` | Brief given to every reviewer, including two corrections made mid-review |
| `clusters.json` | Which reviewer unit owned which families (all 372 assigned once) |
| `units/<unit>/<unit>.jsonl` | One verdict per family (or per topic for J and K): tier, Lean scope, manuscript claim, PhysProof anchors, contribution, gaps, evidence |
| `units/<unit>/<unit>.summary.md` | Each reviewer's ranked summary |
| `units/J_methodology/scope_table.jsonl` | For all 235 Lean-backed families: whether Lean covers the headline claim fully, a sub-result, a weaker variant or a counterexample only |
| `challenge_family_map.json`, `family_challenge_counts.json` | All 405 Comparator challenges mapped to families via `lean/docs/NNN.md` |
| `families_merged.json` | The 372-row dataset behind the report |
| `merge.py`, `build.py` | Rebuild `families_merged.json` and the report from the files here |
| `raw/` | Parsed family catalogue from OpenAI's `overview.tex`, and a copy of `lean/formalization.yaml` |
| `report/` | Report template, fragments, and the built HTML |

Reviewer units: A QFT/Yang–Mills, B quantum many-body, C quantum information,
D gravity/kinetic/PDE, E statistical mechanics, F operator algebras and
functional analysis, G computation and complexity, H number theory and algebraic
geometry, I analysis/combinatorics/algebra/topology, J methodology and trust
(topics), K Lean infrastructure census against the Yang–Mills charter (topics).

Rebuild: `python3 -I merge.py && python3 -I build.py` from this directory.

## Not copied

The OpenAI clone itself (3.1 GB), reviewers' scratch scripts, extracted patch
text and PDF-trace extracts were left in the session scratchpad and are gone.
To re-check a citation into OpenAI's tree, clone `https://github.com/openai/math`
at `adc7f12`.

## Provenance

Coordinator: Claude (Opus 5.5), in a non-numbered conversation with Mischa. The
reviewers were Opus subagents (Fable credits were exhausted earlier that day,
s919). No PhysProof Lean, docs, papers or lifecycle state were changed by the
review. The load-bearing citations in the report were re-read in both
repositories by the coordinator after each reviewer reported.
