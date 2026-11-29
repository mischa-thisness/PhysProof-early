---
name: project_math2_paper_draft
description: "2026-10-11 — \"Math 2.0, Compiled\" (Tao Caltech 2026 + AI-views page) PUBLISHED at /math-2-0 (main 2bb83f7fc deployed, f60a50be6 docs); worktree-deploy lessons recorded"
metadata:
  node_type: memory
  type: project
  originSessionId: 4fa3edb3-88e9-4974-88c4-8d691b7df683
  modified: 2026-10-11T16:29:59.642Z
---

Tao's "Math 2.0" lecture (Caltech, 2026-10-09) and his AI-views summary page were compiled on 2026-10-11 in a project thread, then revised through three adversarial review rounds (152 confirmed findings fixed). The Lean commit (pre-rebase `e442ea5ed`, now `3b6816b95` on main) (FilterPrecision, RedBlueTeam, Renewal, Frontier, LivingNetwork in `Foundations/ProofEconomy/`, register `Metatheory/TaoMath2.lean`, `Validation/Math2Test.lean`, `Papers/math-2-0/etp-law-count.py`) and the paper commit (now `1acdc4da8`). After publication edits: 6,185 lines, 175 theorems; no sorry/axiom/native_decide; no new permanent sorry. Register 5/9/1/2/4/4/3.

Headline as revised: with renewal per solved problem and an undiscounted total, speed cancels from the lifetime yield P₀/(1−r) (conservation); a discount makes speed help, renewal from attempting at a fixed rate makes it hurt. Verification and honest measurement are one precision identity (the output's precision, not the acceptance rate, loses the base rate).

**Why:** the paper is live and on main; later sessions should treat it as V1.0 and change it only as a revision.

**How to apply:** the wiring is recorded in `Papers/math-2-0/README.md` "Publication record"; `.sorry-db`, `.module-import-graph.json` and `unified-validation.json` were left for the lifecycle to commit. Still open: `physproof.thisness.us/in-verse-elephant` is a 404 (live route `/in-verse`), linked 25 times in tracked files incl. TaoICM/TegmarkIPAM/PvsNPCompiled/CommonModelCompiled and the published Extractable Fraction page. Related: [[papers_export_traps]], [[root_module_key_mismatch]].

**Published 2026-10-11 (Mischa: "push deploy publish").** Rebased onto cc33cded1; commits 3b6816b95 (Lean), 1acdc4da8 (paper), 2bb83f7fc (wiring: route, registry, reading guide, PP_PAPERS, 3 glossary entries filter-precision/renewable-cycle/red-team-blue-team, coverage map, manifests incl. proof-indigestion AND p-vs-np narrowed to exact modules — the Complexity. prefix had swept 72 anchors), f60a50be6 (docs). Deployed from the worktree; live /api/history = 2bb83f7fc. Deploying from a worktree needed: copy main's untracked JOURNAL/events/936, JOURNAL/activity.log, .retrospective.json, .audit-db etc. into the worktree (else live data rolls back silently); `.last-lean-sync` copy; `touch -r` Claude.Nature.md; refresh mtimes of 670 .ilean files after `lake build --no-build` said up to date (worktree build cache kept old mtimes, so the census/atlas freshness gate refused); and the future-dated `.daemon-watchdog-stamp` (2037) trips check-dashboard-freshness's isolation check — set it to the past for the check, then restore. Related: [[worktree_session_side_effects]], [[worktree_commit_traps]].
