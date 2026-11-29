---
name: next_priority_and_codex_prompt_2026_10_12
description: "2026-10-12 — CLAUDE.md Next Priority fixed (shared NEXT_STEP_HEADINGS + next_priority.py), prop-2026-09-12-003 reopened+approved (scoped), Codex prompt for Oct 17 landed, M1 route study landed; DEPLOYED 04ab492d6 (stores c69bc04e4); reflect + Progress note DEPLOYED 25c70f8d3 (stores f965fdf84)"
metadata:
  node_type: memory
  type: project
  originSessionId: f9f63423-ab12-4c98-8527-89e42f1734ae
  modified: 2026-10-13T00:45:36.393Z
---

Thread "Briefing fix, proposal, Codex prompt" (Remote Control, worktree charming-easley-7facb6), integrator while the loop is stopped.

- **DEPLOYED 2026-10-13 01:1xZ** on Mischa's "yes": main checkout ff'ed to 04ab492d6, rebuilt 9036/9036, `make deploy` exit 0, Layers 1-5 pass, live /api/history 04ab492d6, /api/claude-md shows new Next Priority, /glossary shows 3 "needs renewal". Regenerated stores committed c69bc04e4 (both remotes; activity.log left out).
- **Landed on main `bd9c560a3`** (both remotes; registry task claude-next-priority-prop-reopen-2026-10-12 closed `integrate`, merge e0bfc8f68 of exact SHA 5cb2366d6). Main checkout NOT fast-forwarded and site NOT deployed (live still 5f8395978): both need Mischa's go typed in the thread. The change touches the site: /api/claude-md serves CLAUDE.md, and dashboard/src/html/glossary.js changed.
- **Next Priority**: `scripts/journal_utils.py` NEXT_STEP_HEADINGS (+ next_step_heading/next_step_sections/extract_next_steps/close_open_fence), `scripts/next_priority.py` renders newest journal's last next-step section (labelled prose) + that session's open continuity decisions (cap 5) + count of other pending. Never falls back to an older journal. tests/test-next-priority.py (34) is in `make test`. superend-session.sh and journal-quality.py still keep their own heading lists (integrator follow-up).
- **Trap**: adding ANY line to the Makefile staled the glossary reviews of supersession, integrity, obligations (they cite Makefile) → build-glossary.py outputs must be regenerated and committed in the same landing (bd9c560a3), else `--check` fails on main.
- **prop-2026-09-12-003**: status approved, resolved_at 2026-10-12T23:37:41Z, scoped: six filed defects + non-public siblings; NOT item 7 as written, NOT retiring stats.total, NOT choosing between the two "open" definitions (status-open vs total-orphaned, pinned by tests/session-vitals-regression.py:33-36); public siblings need Mischa's yes by name. If Mischa meant reopen-only → set back to open with fresh expiry.
- **Codex prompt**: META/claude-project/codex-prompt-2026-10-17.md (Part 1 card, Part 2 measured work list). Paste after 2026-10-17 22:07 MDT. Evidence: trimming existing META saves checkout bytes only, 0 B repo size (history keeps blobs); deletions need Mischa's yes (mass delete is L4).

- **M1 route study landed** (coordinator handoff from read-only thread "M1 route options"): META/claude-project/m1-route-options-2026-10-12.md + extracted -evidence/ (tarball excluded by .gitignore *.tar.gz), main 04ab492d6. Finding: U4b-iii needs all-rectangle positivity on side-4 torus, FALSE at evidence grade (W(5,5) = -β⁷/65536 + O(β⁹)); recommends "reflect" (close M1 at proven scope + reflection-positivity road, Stage A to Codex). If Mischa answers "reflect", add a Stage A addendum to the Codex prompt card.

- **M1 "reflect" landed 2026-10-13** (main c70fdcaca, both remotes, NOT deployed, main checkout still at c69bc04e4): road-2026-08-26-003 landed w/ scope_note (U4b-iii superseded, consumer NOT MET), new road-2026-10-13-001 (RP Stage A U0,A1-A4; B1 blocked; assigned to Codex ≥2026-10-18 04:07Z behind proof-writing gate), prop-2026-10-13-001 approved, LatticeGaugeTheory.lean WilsonLoopExpectation docstrings comment-only (staled glossary lattice-gauge + transfer-matrix; catalogue fingerprint refreshed). Codex card reposted with item 7. DEPLOYED 2026-10-13 ~02:40Z on Mischa's yes (Layers 1-5 pass, live c70fdcaca); stores 64a89fd8d both remotes. Progress frontier note (data/progress-evidence.json frontier[0].limits) corrected on Mischa's yes: merge of a44896010, main 25c70f8d3, deployed (Layers 1-5 pass, live /api/progress serves it), stores f965fdf84. Main checkout clean at f965fdf84 except activity.log. Nothing pending in this thread.

**Why:** a later thread would otherwise redo the research or deploy/ff without knowing it is pending. **How to apply:** before the next deploy, ff the main checkout to ≥ bd9c560a3; verify Codex replies by SHA vs `coordination.py status` head and `git ls-remote`. Related: [[codex_loop_2026_10_12]], [[claude_codex_coordination]].
