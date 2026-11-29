---
name: project_journal_sweep_2026_06_14
description: full-history journal sweep (strict reformat-only) + journal-quality.py scorer quirks + honest-ceiling finding
metadata: 
  node_type: memory
  type: project
  originSessionId: 96bec6d1-fde5-4fbf-b886-95e26c6b0245
---

**2026-06-14** — full-history journal sweep across all 554 live journals
(579 files, 25 pre-banner-excluded). User escalated: fix latest → check
previous → full-history sweep. Result: **386 improved, 36 newly ≥95, 0
content regressions, avg 70.1→74.4, ≥95 count 51→88.** Audit:
`META/journal-sweep-2026-06-14.md`.

**Method that worked: STRICT reformat-only, pilot-first.** First pilot used
loose rules → agents over-reached (invented calibration sections with
*inferred* ratings, duplicated sentences to hit counts). Reverted it. Tightened
to **six allowed edits only**: (A) rename synonym header→canonical slot, (B) fix
verb/format of an *existing* calibration line, (C) add known year to an
*already-named* citation, (D) backtick an existing identifier, (E) convert an
existing list to dash bullets, (F) delete an unfilled template placeholder line.
FORBIDDEN: new sections, new entries, duplication, inferred ratings, any
fact/number not already in the file. Re-piloted → unimpeachable → ran full.
3 background Workflows (Opus, batches 6–8). For mass historical edits, **always
pilot + review actual diffs before fanning out**; agents WILL author to hit a
metric unless explicitly forbidden.

**journal-quality.py scorer quirks** (the gaps were almost all FORMAT, not
missing content):
- calibration regex needs `rated|predicted|expected <word> … actual…` (or
  `DIFF→DIFF`) **on ONE line**, bare difficulty word. `was`/`labeled X, actual`,
  quoted ratings (`rated "phrase"`), and line-wraps all defeat it though the
  content is genuine. Fixing the verb/format is the single biggest honest lever.
- literature needs a 4-digit year / DOI / arXiv / URL; real citations w/o a year
  score 5/10 not 10.
- removing a template placeholder RAISES originality but can LOWER density (if it
  was a section's only content) → honest cleanup can dip the score 2–5 pts
  (s162, s164). Density = sections >100 clean bytes; coverage counts a slot if
  the canonical header substring exists (content can be empty).
- **non-proof sessions (housekeeping/craft/infra/no-calibration-recorded) have an
  honest ceiling BELOW 95** — by genre, not neglect. Do NOT fabricate to clear
  the floor. ~hundreds of journals legitimately sit 55–94; 23 stay <40 (mostly
  real-but-structurally-thin, orig=15; ~3 genuine stubs e.g. s10="(no record)").

**Gotcha — activity.log is rotated to ~session 649 only.** Old sessions cannot be
reconstructed from event logs; only their own committed text is available. So a
"sweep" of old journals can only reformat what's there, never recover lost detail.

**Concurrent-loop collision (reinforces [[project_concurrent_committer_main]]).**
An autonomous loop (s653→654, car_axiom discharge) ran in parallel; its
`make end`/deploy-sync commits swept ~391 of my uncommitted sweep journals into
ITS commits (f59414d10, cd751873f), and a `git add`→`git commit` race left only
the last-staged file in my own commit. Lesson confirmed: when a loop is live,
commit own work with explicit paths immediately; expect the shared index to
sweep uncommitted edits; never amend/rebase to "fix" attribution.
Related: [[feedback_journal_standard]].
